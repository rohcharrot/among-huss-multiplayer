// Among Huss relay: keeps the server list and passes messages between a host and their players.
// Nobody needs open ports, and players never see each other's IP.
// It also keeps the leaderboards and the progress of linked devices in DATA_FILE.
const http = require('http');
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');
const crypto = require('crypto');
const { WebSocketServer } = require('ws');

const PORT = Number(process.env.PORT) || 8787;
const PROXY = process.env.TRUST_PROXY === '1'; // only behind Caddy, nginx or Cloudflare
const MAX_ROOMS = 200, MAX_PLAYERS = 8, MAX_PER_IP = 12, MAX_ALL = 1500;
const MAX_MSG = 200 * 1024, MSGS_PER_SEC = 1500, BYTES_PER_SEC = 1024 * 1024, MAX_WAITING = 4 * 1024 * 1024;
const WEB_ROOT = path.resolve(__dirname, 'public', 'play');

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.wasm': 'application/wasm',
  '.unx': 'application/octet-stream',
  '.data': 'application/octet-stream',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.ogg': 'audio/ogg',
  '.mp3': 'audio/mpeg',
  '.wav': 'audio/wav',
};

const SMALL = new Set(['.html', '.js', '.css', '.wasm', '.json', '.svg']); // the game file itself is already compressed
const zipped = new Map(); // etag+path -> gzipped file

const rooms = new Map(); // id -> { id, code, host, guests: Map(cid -> ws), next, info }
const codes = new Map(); // lobby code -> room
const perIp = new Map();
let nextRoom = 1;

// ---- leaderboards and linked devices ----
// every game has a secret key (never shown to anybody). devices that share a key share one profile.
// if the file gets lost (like on a host without a disk), it fills up again when people open the leaderboards
const DATA_FILE = process.env.DATA_FILE || path.resolve(__dirname, 'data', 'profiles.json');
const MAX_PROFILES = 20000, MAX_SAVE = 90 * 1024, MAX_SAVES = 40 * 1024 * 1024, LINK_TIME = 10 * 60 * 1000;
const profiles = new Map(); // key -> { n, s, sm, m, mm, o, c: Map(device -> [amogus, hits, misses]), t, p, a: since when they have the name, g: tag }
const links = new Map(); // code -> { key, until }
const badCodes = new Map(); // ip -> wrong link codes
const KEY = /^[0-9a-f]{32}$/, DEVICE = /^[A-Z]{12}$/;
const BOARDS = ['solo', 'multi', 'amogus', 'hits', 'misses'];
let dirty = false, saving = false, savedBytes = 0, ranking = null, rankedAt = 0, shown = (prof) => prof.n;

const whole = (v, hi) => (Number.isFinite(v) ? Math.min(hi, Math.max(0, Math.floor(v))) : 0);
const plainName = (v) => String(v ?? '').replace(/[^\x20-\x7e]|#/g, '').slice(0, 12).trim() || 'NOBODY';

// a name belongs to the first profile that used it. names that only look the same (0/O, 1/I, spaces) count as the same
const ALIKE = { 0: 'o', 1: 'i', l: 'i', '|': 'i', '!': 'i', 3: 'e', 4: 'a', '@': 'a', 5: 's', $: 's', 7: 't', 8: 'b' };
const nameKey = (n) => n.toLowerCase().replace(/[01l|!34@5$78]/g, (c) => ALIKE[c]).replace(/[^a-z0-9]/g, '') || n;
const tags = new Map(); // tag -> key
const TAG = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
// everybody has a tag that comes from their secret key, so it stays the same and cant be typed in
function tagOf(key) {
  for (let i = 0; ; i++) {
    const h = crypto.createHash('sha256').update('huss-tag-' + i + key).digest();
    const tag = TAG[h[0] % 32] + TAG[h[1] % 32] + TAG[h[2] % 32] + TAG[h[3] % 32];
    if (!tags.has(tag) || tags.get(tag) === key) { tags.set(tag, key); return tag; }
  }
}

function addTo(prof, d) {
  const name = plainName(d.n);
  if (!prof.a || nameKey(name) !== nameKey(prof.n)) prof.a = Date.now();
  prof.n = name;
  prof.o = d.o ? 1 : 0;
  const s = whole(d.s, 999), m = whole(d.m, 999);
  if (s > prof.s) { prof.s = s; prof.sm = whole(d.sm, 2); }
  if (m > prof.m) { prof.m = m; prof.mm = whole(d.mm, 2); }
  for (const [dev, nums] of Object.entries(d.c && typeof d.c === 'object' ? d.c : {}).slice(0, 8)) {
    if (!DEVICE.test(dev) || !Array.isArray(nums) || (!prof.c.has(dev) && prof.c.size >= 8)) continue;
    const old = prof.c.get(dev) || [0, 0, 0];
    prof.c.set(dev, old.map((v, i) => Math.max(v, whole(nums[i], 1e7))));
  }
}
const setSave = (prof, text) => {
  savedBytes += (text ? text.length : 0) - (prof.p ? prof.p.length : 0);
  prof.p = text;
};
const dropProfile = (key) => {
  const prof = profiles.get(key);
  if (prof) { setSave(prof, null); profiles.delete(key); tags.delete(prof.g); }
};
function trim() {
  // the ones nobody used for the longest time go first. a Map keeps its order, and every update moves a profile to the end
  for (const key of profiles.keys()) {
    if (profiles.size <= MAX_PROFILES) break;
    dropProfile(key);
  }
  if (savedBytes > MAX_SAVES) for (const prof of profiles.values()) { if (savedBytes <= MAX_SAVES) break; setSave(prof, null); }
}
function profileOf(key) {
  const prof = profiles.get(key) || { n: 'NOBODY', s: 0, sm: 1, m: 0, mm: 1, o: 0, c: new Map(), t: 0, p: null, a: 0, g: tagOf(key) };
  profiles.delete(key);
  profiles.set(key, prof);
  prof.t = Date.now();
  return prof;
}
function ranks() {
  if (ranking && Date.now() - rankedAt < 3000) return ranking;
  const rows = [];
  // who has every name. hidden players keep theirs too
  const sums = (prof) => [...prof.c.values()].reduce((t, nums) => t + nums[0], 0);
  const owner = new Map();
  for (const prof of profiles.values()) {
    const k = nameKey(prof.n), old = owner.get(k);
    if (!old || prof.a < old.a || (prof.a === old.a && sums(prof) > sums(old))) owner.set(k, prof);
  }
  shown = (prof) => (owner.get(nameKey(prof.n)) === prof ? prof.n : prof.n.slice(0, 7).trim() + '#' + prof.g);
  for (const [key, prof] of profiles) {
    if (!prof.o) continue;
    const sum = [0, 0, 0];
    for (const nums of prof.c.values()) nums.forEach((v, i) => { sum[i] += v; });
    rows.push({ key, n: shown(prof), g: prof.g, v: [prof.s, prof.m, ...sum], h: [prof.sm, prof.mm, 1, 1, 1] });
  }
  ranking = {};
  BOARDS.forEach((name, i) => {
    const order = rows.filter((r) => r.v[i] > 0).sort((a, b) => b.v[i] - a.v[i]);
    const place = new Map();
    order.forEach((r, at) => place.set(r.key, (at > 0 && order[at - 1].v[i] === r.v[i]) ? place.get(order[at - 1].key) : at + 1));
    ranking[name] = { place, top: order.slice(0, 50).map((r) => [r.n, r.v[i], r.h[i], r.g]) };
  });
  rankedAt = Date.now();
  return ranking;
}
const newLink = () => {
  for (;;) {
    let c = '';
    while (c.length < 8) c += 'ABCDEFGHJKLMNPQRSTUVWXYZ'[crypto.randomInt(24)];
    if (!links.has(c)) return c;
  }
};

// true = the message was for this part
function progress(ws, what, rest) {
  switch (what) {
    case 'TOP': {
      const all = ranks();
      send(ws, 'B|' + JSON.stringify(Object.fromEntries(BOARDS.map((b) => [b, all[b].top]))));
      return true;
    }
    case 'GET': {
      const prof = KEY.test(rest) && profiles.get(rest);
      send(ws, 'Y|' + (prof ? JSON.stringify({ s: prof.s, sm: prof.sm, m: prof.m, mm: prof.mm, c: Object.fromEntries(prof.c), p: prof.p || '' }) : '{}'));
      return true;
    }
    case 'ME': {
      let d = null;
      try { d = JSON.parse(rest); } catch { /* not for us */ }
      if (!d || typeof d !== 'object' || !KEY.test(String(d.k))) return true;
      const prof = profileOf(d.k);
      addTo(prof, d);
      if (typeof d.p === 'string' && d.p.length > 0 && d.p.length <= MAX_SAVE) setSave(prof, d.p);
      trim();
      dirty = true;
      const all = ranks();
      send(ws, 'R|' + JSON.stringify({ ...Object.fromEntries(BOARDS.map((b) => [b, all[b].place.get(d.k) || 0])), id: prof.g, name: shown(prof) }));
      return true;
    }
    case 'LINK': {
      if (!KEY.test(rest) || !profiles.has(rest) || links.size > 2000) return true;
      for (const [c, l] of links) if (l.key === rest || l.until < Date.now()) links.delete(c);
      const code = newLink();
      links.set(code, { key: rest, until: Date.now() + LINK_TIME });
      send(ws, 'K|' + code);
      return true;
    }
    case 'USE': {
      const [code, old] = rest.toUpperCase().split('|');
      const link = links.get(code);
      const wrong = badCodes.get(ws.ip) || 0;
      if (!link || link.until < Date.now() || wrong > 20) {
        badCodes.set(ws.ip, wrong + 1); // no guessing
        send(ws, 'W|');
        return true;
      }
      links.delete(code);
      // this device joins the other profile, so its own one would be counted twice
      const oldKey = String(old || '').toLowerCase();
      if (KEY.test(oldKey) && oldKey !== link.key) dropProfile(oldKey);
      ranking = null;
      dirty = true;
      send(ws, 'W|' + link.key);
      return true;
    }
  }
  return false;
}

function loadProfiles() {
  try {
    for (const [key, d] of Object.entries(JSON.parse(fs.readFileSync(DATA_FILE, 'utf8')))) {
      if (!KEY.test(key)) continue;
      const prof = profileOf(key);
      addTo(prof, d);
      prof.t = whole(d.t, 1e15);
      prof.a = whole(d.a, 1e15) || 1;
      if (typeof d.p === 'string' && d.p.length <= MAX_SAVE) setSave(prof, d.p || null);
    }
  } catch (e) { if (e.code !== 'ENOENT') console.log('could not read the saved profiles: ' + e.message); }
}
const packProfiles = () => JSON.stringify(Object.fromEntries([...profiles].map(([k, v]) => [k, { ...v, c: Object.fromEntries(v.c) }])));
function saveProfiles(now) {
  if (!dirty || (saving && !now)) return;
  dirty = false;
  const text = packProfiles(), next = DATA_FILE + '.new';
  if (now) {
    try { fs.mkdirSync(path.dirname(DATA_FILE), { recursive: true }); fs.writeFileSync(next + '2', text); fs.renameSync(next + '2', DATA_FILE); } catch (e) { console.log('could not save: ' + e.message); }
    return;
  }
  saving = true;
  fs.promises.mkdir(path.dirname(DATA_FILE), { recursive: true }).then(() => fs.promises.writeFile(next, text)).then(() => fs.promises.rename(next, DATA_FILE))
    .catch((e) => console.log('could not save: ' + e.message)).finally(() => { saving = false; });
}

const http_ = http.createServer((req, res) => {
  const urlPath = (req.url || '/').split('?')[0];

  if (urlPath === '/play') {
    res.writeHead(301, { Location: '/play/' });
    return res.end();
  }

  if (urlPath.startsWith('/play/')) {
    const rel = urlPath.slice('/play/'.length) || 'index.html';
    const filePath = path.resolve(WEB_ROOT, rel);

    if (!filePath.startsWith(WEB_ROOT + path.sep) && filePath !== WEB_ROOT) {
      res.writeHead(403, { 'content-type': 'text/plain' });
      return res.end('Forbidden\n');
    }

    fs.stat(filePath, (err, stat) => {
      const target = (!err && stat.isDirectory()) ? path.join(filePath, 'index.html') : filePath;
      fs.stat(target, (statErr, file) => {
        if (statErr || !file.isFile()) {
          res.writeHead(404, { 'content-type': 'text/plain' });
          return res.end('Not found\n');
        }
        // the etag lets browsers keep their copy, so nobody downloads the 95 MB game again until it changes
        const etag = '"' + file.size.toString(16) + '-' + Math.floor(file.mtimeMs).toString(16) + '"';
        const headers = { 'cache-control': 'no-cache', etag };
        if (String(req.headers['if-none-match'] || '').includes(etag)) {
          res.writeHead(304, headers);
          return res.end();
        }
        const ext = path.extname(target).toLowerCase();
        headers['content-type'] = MIME[ext] || 'application/octet-stream';
        if (SMALL.has(ext)) {
          headers.vary = 'accept-encoding';
          if (/\bgzip\b/.test(String(req.headers['accept-encoding'] || '')) && file.size < 20e6) {
            const reply = (body) => {
              res.writeHead(200, { ...headers, 'content-encoding': 'gzip', 'content-length': body.length });
              res.end(req.method === 'HEAD' ? undefined : body);
            };
            const key = etag + target;
            if (zipped.has(key)) return reply(zipped.get(key));
            return fs.readFile(target, (readErr, raw) => {
              if (readErr) return res.destroy();
              zlib.gzip(raw, { level: 9 }, (zipErr, body) => {
                if (zipErr) return res.destroy();
                zipped.set(key, body);
                reply(body);
              });
            });
          }
        }
        headers['content-length'] = file.size;
        res.writeHead(200, headers);
        if (req.method === 'HEAD') return res.end();
        // send it in small pieces instead of loading the whole file into memory for every visitor
        const stream = fs.createReadStream(target);
        stream.on('error', () => res.destroy());
        res.on('close', () => stream.destroy());
        stream.pipe(res);
      });
    });
    return;
  }

  res.writeHead(200, { 'content-type': 'text/plain' });
  res.end('Among Huss relay is running. Games: ' + rooms.size + '\n');
});
const wss = new WebSocketServer({ server: http_, maxPayload: MAX_MSG, perMessageDeflate: false });

// the game reads strings that end with a zero
const send = (ws, text) => {
  if (!ws || ws.readyState !== 1) return;
  if (ws.bufferedAmount > MAX_WAITING) return ws.terminate();
  ws.send(text + '\0');
};
const num = (v, lo, hi, def) => (Number.isFinite(v) ? Math.min(hi, Math.max(lo, Math.floor(v))) : def);
const clean = (text) => {
  let d = {};
  try { d = JSON.parse(text) || {}; } catch { /* use the defaults */ }
  return {
    n: String(d.n ?? '').replace(/[^\x20-\x7e]/g, '').slice(0, 12) || 'NOBODY',
    v: num(d.v, 0, 9999, 0), m: num(d.m, 0, 2, 1), w: num(d.w, -1, 20, -1),
    r: num(d.r, 0, 9999, 0), o: d.o ? 1 : 0, p: num(d.p, 1, 8, 1),
    l: String(d.l ?? '').replace(/[^\x20-\x7e]/g, '').slice(0, 20), x: num(d.x, 2, MAX_PLAYERS, MAX_PLAYERS), h: d.h ? 1 : 0,
  };
};
const list = () => JSON.stringify([...rooms.values()].filter((r) => !r.info.h).slice(-100).map((r) =>
  ({ ...r.info, id: r.id, p: Math.max(r.info.p, r.guests.size + 1) })));

const newCode = () => {
  for (;;) {
    let c = '';
    while (c.length < 5) c += 'ABCDEFGHJKLMNPQRSTUVWXYZ'[crypto.randomInt(24)];
    if (!codes.has(c)) return c;
  }
};

function enter(ws, to) {
  if (to.guests.size + 1 >= to.info.x) return send(ws, 'NO|the game is full');
  ws.cid = to.next++;
  ws.room = to;
  to.guests.set(ws.cid, ws);
  send(to.host, 'J|' + ws.cid);
  return send(ws, 'OK|');
}

function leave(ws) {
  const room = ws.room;
  ws.room = null;
  if (!room) return;
  if (room.host === ws) {
    // the next player in the list takes over (the game can do that since version 10)
    const next = room.info.v >= 10 && [...room.guests.values()].find((g) => g.readyState === 1);
    if (next) {
      room.guests.delete(next.cid);
      room.host = next;
      send(next, 'M|' + JSON.stringify({ id: room.id, g: [...room.guests.keys()], c: room.code, i: room.info }));
      return;
    }
    rooms.delete(room.id);
    codes.delete(room.code);
    for (const g of room.guests.values()) { g.room = null; send(g, 'X|the host is gone'); }
  } else if (room.guests.get(ws.cid) === ws) {
    room.guests.delete(ws.cid);
    send(room.host, 'Q|' + ws.cid);
  }
}

function handle(ws, msg) {
  const cut = msg.indexOf('|');
  const what = cut < 0 ? msg : msg.slice(0, cut);
  const rest = cut < 0 ? '' : msg.slice(cut + 1);
  if (progress(ws, what, rest)) return;
  const room = ws.room, hosting = room && room.host === ws;
  switch (what) {
    case 'LIST': return send(ws, 'L|' + list());
    case 'PING': return send(ws, 'P|' + rest.slice(0, 20));
    case 'HOST':
      leave(ws);
      if (rooms.size >= MAX_ROOMS) return send(ws, 'F|the server list is full');
      ws.room = { id: nextRoom++, code: newCode(), host: ws, guests: new Map(), next: 1, info: clean(rest) };
      rooms.set(ws.room.id, ws.room);
      codes.set(ws.room.code, ws.room);
      send(ws, 'H|' + ws.room.id);
      return send(ws, 'C|' + ws.room.code);
    case 'INFO': if (hosting) room.info = clean(rest); return;
    case 'JOIN': {
      leave(ws);
      const to = rooms.get(Number(rest));
      if (!to) return send(ws, 'NO|that game is gone');
      if (to.info.h) return send(ws, 'NO|that game is private, u need the code');
      return enter(ws, to);
    }
    case 'CODE': {
      leave(ws);
      const to = codes.get(rest.trim().toUpperCase());
      if (to) return enter(ws, to);
      if (++ws.wrong > 25) return ws.terminate(); // no guessing
      return send(ws, 'NO|no game has that code');
    }
    case 'LEAVE': return leave(ws);
    case 'UP': if (room && !hosting) send(room.host, 'D|' + ws.cid + '|' + rest); return;
    case 'TO': {
      if (!hosting) return;
      const c = rest.indexOf('|');
      if (c < 0) return;
      const body = 'D|' + rest.slice(c + 1);
      for (const id of new Set(rest.slice(0, c).split(',').slice(0, MAX_PLAYERS))) send(room.guests.get(Number(id)), body);
      return;
    }
    case 'KICK': {
      const g = hosting && room.guests.get(Number(rest));
      if (g) { room.guests.delete(g.cid); g.room = null; send(g, 'X|u got disconnected'); }
    }
  }
}

wss.on('connection', (ws, req) => {
  const ip = (PROXY && (req.headers['cf-connecting-ip'] || String(req.headers['x-forwarded-for'] || '').split(',').pop().trim())) || req.socket.remoteAddress;
  const n = (perIp.get(ip) || 0) + 1;
  if (n > MAX_PER_IP || wss.clients.size > MAX_ALL) return ws.close(1013);
  perIp.set(ip, n);
  ws.alive = true; ws.room = null; ws.cid = 0; ws.count = 0; ws.bytes = 0; ws.wrong = 0; ws.ip = ip;
  ws._socket.setNoDelay(true);
  ws.on('pong', () => { ws.alive = true; });
  ws.on('error', () => {});
  ws.on('message', (data) => {
    ws.alive = true; ws.bytes += data.length;
    if (++ws.count > MSGS_PER_SEC || ws.bytes > BYTES_PER_SEC) return ws.terminate();
    handle(ws, data.toString('utf8').replace(/\0+$/, ''));
  });
  ws.on('close', () => {
    leave(ws);
    const left = perIp.get(ip) - 1;
    if (left > 0) perIp.set(ip, left); else perIp.delete(ip);
  });
});
setInterval(() => { for (const ws of wss.clients) { ws.count = 0; ws.bytes = 0; } }, 1000);
setInterval(() => { for (const ws of wss.clients) { if (!ws.alive) { ws.terminate(); continue; } ws.alive = false; ws.ping(); } }, 10000); // quick, so a crashed host gets replaced fast
setInterval(() => saveProfiles(false), 20000);
setInterval(() => badCodes.clear(), LINK_TIME);
for (const sig of ['SIGTERM', 'SIGINT']) process.on(sig, () => { saveProfiles(true); process.exit(0); });
loadProfiles();
http_.listen(PORT, () => console.log('Among Huss relay on port ' + PORT));
