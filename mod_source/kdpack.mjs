// packs the king dice animation frames: crops, drops doubles, fewer colors, one palette png per page
import fs from 'fs'; import zlib from 'zlib'; import crypto from 'crypto'; import {execFileSync as run} from 'child_process';
const FF='C:/ytdl/ffmpeg.exe', R='ref/kdf/';
const crcT=[...Array(256)].map((_,n)=>{for(let k=0;k<8;k++)n=n&1?0xEDB88320^(n>>>1):n>>>1;return n>>>0});
const crc=b=>{let c=~0;for(const x of b)c=crcT[(c^x)&255]^(c>>>8);return ~c>>>0};
const ch=(t,d)=>{const b=Buffer.concat([Buffer.from(t),d]),l=Buffer.alloc(4),c=Buffer.alloc(4);l.writeUInt32BE(d.length);c.writeUInt32BE(crc(b));return Buffer.concat([l,b,c])};
const only=process.argv[2]; const COL=+(process.argv[3]||160);
const sets={
 a:[['idle',R+'King Dice/Idle/kd_idle_%04d.png',1561,1016],['intro',R+'King Dice/Intro/kd_intro_%04d.png',1561,1016],['death',R+'King Dice/Death/kd_death_%04d.png',1561,1016]],
 b:[['clap',R+'King Dice/Clap/kd_reveal_%04d.png',1561,1016]],
 c:[['body',R+'King Dice/Attack/Right Side/kd_attack_body_%04d.png',1561,1016],['arm',R+'King Dice/Attack/Right Arm/kd_attack_arms_%04d.png',1561,1016]],
 d:[...['club','diamond','spade','heart'].flatMap(s=>{const D={club:'Clubs',diamond:'Diamonds',spade:'Spades',heart:'Hearts'}[s];return [[s,R+`Cards/${D}/Walk/kingdice_card_${s}_walk_%04d.png`,243,255],[s+'_in',R+`Cards/${D}/Intro/kingdice_card_${s}_intro_%04d.png`,243,255]]}),['pop',R+'Cards/Parry Heart A/king_dice_card_heart_a_%04d.png',102,203]]};
const out=[],uniq=[],hist=new Map();
for(const [name,pat,W,H] of sets[only]){
 const d=run(FF,['-loglevel','error','-start_number','1','-i',pat,'-fps_mode','passthrough','-f','rawvideo','-pix_fmt','rgba','-'],{maxBuffer:1e9}); const n=d.length/(W*H*4); const seen={},seq=[]; let al=[1e9,1e9,-1,-1];
 for(let f=0;f<n;f++){const o=f*W*H*4;let a=1e9,b=1e9,c=-1,e=-1;for(let y=0;y<H;y++)for(let x=0;x<W;x++)if(d[o+(y*W+x)*4+3]>8){if(x<a)a=x;if(x>c)c=x;if(y<b)b=y;e=y}
  if(c<0){seq.push(-1);continue}
  const w=c-a+1,h=e-b+1,p=Buffer.alloc(w*h*4);for(let y=0;y<h;y++)d.copy(p,y*w*4,o+((y+b)*W+a)*4,o+((y+b)*W+a+w)*4);
  for(let i=0;i<p.length;i+=4)if(p[i+3]<=8)p.fill(0,i,i+4);
  al=[Math.min(al[0],a),Math.min(al[1],b),Math.max(al[2],c),Math.max(al[3],e)];
  const k=crypto.createHash('md5').update(p).digest('hex')+a+','+b; if(!(k in seen)){seen[k]=uniq.length;uniq.push({p,w,h,a,b,name})} seq.push(seen[k]);}
 out.push({name,W,H,seq,al}); console.log(name,'frames',n,'unique',Object.keys(seen).length,'box',al.join(','));
}
const key=(p,i)=>((p[i]>>2)<<17)|((p[i+1]>>2)<<11)|((p[i+2]>>2)<<5)|(p[i+3]>>3);
for(const u of uniq)for(let i=0;i<u.p.length;i+=4){const k=key(u.p,i);hist.set(k,(hist.get(k)||0)+1)}
const pts=[...hist].map(([k,n])=>({c:[(k>>17&63)*4+2,(k>>11&63)*4+2,(k>>5&63)*4+2,(k&31)*8+7],n:Math.sqrt(n),k}));
let boxes=[pts]; const stat=b=>{let best=0,ax=0;for(let j=0;j<4;j++){let s=0,s2=0,n=0;for(const q of b){s+=q.c[j]*q.n;s2+=q.c[j]*q.c[j]*q.n;n+=q.n}const v=s2-s*s/n;if(v>best){best=v;ax=j}}b.v=best;b.ax=ax;return b};stat(pts);
while(boxes.length<COL){boxes.sort((a,b)=>b.v-a.v);const b=boxes.shift();if(b.length<2){boxes.push(b);break}b.sort((x,y)=>x.c[b.ax]-y.c[b.ax]);let t=0,h=0;for(const q of b)t+=q.n;let i=0;for(;i<b.length-1&&h+b[i].n<=t/2;i++)h+=b[i].n;i=Math.max(1,i);boxes.push(stat(b.slice(0,i)),stat(b.slice(i)))}
const pal=[[0,0,0,0]],map=new Map([[0,0]]);
for(const b of boxes){const c=[0,0,0,0];let n=0;for(const q of b){for(let j=0;j<4;j++)c[j]+=q.c[j]*q.n;n+=q.n}pal.push(c.map(v=>Math.min(255,Math.round(v/n))))}
for(const p of pal){if(p[3]>246)p[3]=255;if(Math.min(...p.slice(0,3))>248)p[0]=p[1]=p[2]=255}
for(const q of pts){if(q.k===0)continue;let bd=1e9,bi=1;for(let i=1;i<pal.length;i++){let s=0;for(let j=0;j<4;j++){const e=q.c[j]-pal[i][j];s+=e*e}if(s<bd){bd=s;bi=i}}map.set(q.k,bi)}
// shelves
const S=4096,ord=[...uniq].sort((a,b)=>b.h-a.h);const pages=[];const place=u=>{for(const p of pages){for(const s of p.sh)if(s.x+u.w+3<=S&&u.h<=s.h){u.x=s.x;u.y=s.y;s.x+=u.w+3;u.pg=pages.indexOf(p);return}if(p.y+u.h+3<=S){const s={x:2+u.w+3,y:p.y,h:u.h};p.sh.push(s);u.x=2;u.y=p.y;p.y+=u.h+3;u.pg=pages.indexOf(p);return}}pages.push({y:2,sh:[]});place(u)};ord.forEach(place);
let tot=0;pages.forEach((p,i)=>{const H=[256,512,1024,2048,4096].find(v=>v>=p.y);const raw=Buffer.alloc((S+1)*H);for(const u of uniq)if(u.pg===i)for(let y=0;y<u.h;y++)for(let x=0;x<u.w;x++)raw[(u.y+y)*(S+1)+1+u.x+x]=map.get(key(u.p,(y*u.w+x)*4))||0;
 const h=Buffer.alloc(13);h.writeUInt32BE(S,0);h.writeUInt32BE(H,4);h.set([8,3,0,0,0],8);const z=zlib.deflateSync(raw,{level:9,memLevel:9});
 const f=Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ch('IHDR',h),ch('PLTE',Buffer.from(pal.flatMap(c=>c.slice(0,3)))),ch('tRNS',Buffer.from(pal.map(c=>c[3]))),ch('IDAT',z),ch('IEND',Buffer.alloc(0))]);
 fs.writeFileSync(`mod/kda_${only}${i}.png`,f);tot+=f.length;console.log(`page ${only}${i} ${S}x${H} ${(f.length/1048576).toFixed(2)} MB`)});
fs.writeFileSync(`mod/kda_${only}.txt`,out.map(o=>o.name+' '+o.W+' '+o.H+' '+o.seq.map(q=>q<0?'-':[uniq[q].pg,uniq[q].x,uniq[q].y,uniq[q].w,uniq[q].h,uniq[q].a,uniq[q].b].join(',')).join(' ')).join('\n'));
