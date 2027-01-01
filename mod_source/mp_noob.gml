// ================= THE NOOB AND HIS KART =================
// press the ability key: a kart. friends can ride on it. press it again: jump out, and the kart goes on alone
mp_kt = undefined;
mp_rd = undefined;
mp_rd_wait = 0;
mp_ks = undefined;
mp_nb_fly = undefined;
mp_nb_br = [];
mp_nb_sk = [];
mp_nb_key = "";
global.mp_kt_mag = 1;
global.mp_kt_pull = 0;
global.mp_kt_busy = false;
// these arent the kart getting hit
mp_nb_games = ["FEMME SOULE", "SIMON SAYS", "QUICK TIME", "BEING SLOW", "LAVA SHOES", "OPERATOR", "THE IMPOSTER"];

mp_nb_oldreset = mp_chars_reset;
mp_chars_reset = function()
{
    mp_nb_oldreset();
    mp_kt = undefined;
    mp_rd = undefined;
    mp_rd_wait = 0;
    mp_ks = undefined;
    mp_nb_fly = undefined;
    mp_nb_br = [];
    mp_nb_sk = [];
    global.mp_kt_mag = 1;
    global.mp_kt_pull = 0;
    global.mp_kt_busy = false;
};

// the kart everybody sees right now, or undefined
mp_nb_kart = function()
{
    if (mp_kt != undefined && instance_exists(obj_player))
    {
        return { x: obj_player.x, y: obj_player.y, hd: mp_kt.hd, sp: point_distance(0, 0, mp_kt.vx, mp_kt.vy) };
    }
    var _out = undefined;
    with (obj_mp_remote)
    {
        var _p = other.mp_find(pid);
        if (_p != undefined && _p.who == 4 && (_p.flags & 256) != 0 && (_p.flags & 2) == 0 && variable_instance_exists(id, "mp_an") && variable_struct_exists(mp_an, "hd"))
        {
            _out = { x: x, y: y, hd: mp_an.hd, sp: 300 };
        }
    }
    return _out;
};

mp_nb_riders = function()
{
    var _n = 0;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].ok && mp_list[i].pid != mp_me && (mp_list[i].flags & 512) != 0)
        {
            _n++;
        }
    }
    return _n;
};

// the lowest number sits closest to the driver
mp_nb_rank = function(arg0)
{
    var _n = 0;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (_p.ok && _p.pid < arg0 && (((_p.pid == mp_me) ? (mp_rd != undefined) : ((_p.flags & 512) != 0))))
        {
            _n++;
        }
    }
    return _n;
};

mp_nb_seat = function(arg0, arg1)
{
    var _c = lengthdir_x(1, arg1);
    if (abs(_c) > 0.5)
    {
        var _s = (_c < 0) ? -1 : 1;
        return (arg0 == 0) ? [-_s * 13, -19] : [-_s * 24, -13];
    }
    var _x = (arg0 == 0) ? -8 : 8;
    return [_x, (lengthdir_y(1, arg1) > 0) ? -21 : -13];
};

// only for drawing, they really stand where the kart is
mp_nb_lift = function(arg0, arg1, arg2)
{
    var _s = mp_nb_seat(arg1, arg2);
    if (!variable_instance_exists(arg0, "mp_ox"))
    {
        arg0.mp_ox = 0;
        arg0.mp_oy = 0;
    }
    arg0.mp_ox = lerp(arg0.mp_ox, _s[0], 0.25);
    arg0.mp_oy = lerp(arg0.mp_oy, _s[1], 0.25);
};
// everybody on the kart gets drawn right after it, or it covers the ones who joined before the driver
global.mp_kt_again = false;
mp_nb_top = function()
{
    if (global.mp_kt_again)
    {
        exit;
    }
    global.mp_kt_again = true;
    with (obj_mp_remote)
    {
        var _p = other.mp_find(pid);
        if (_p != undefined && (_p.flags & 512) != 0 && (_p.flags & 2) == 0)
        {
            global.mp_remote_draw(id);
        }
    }
    if (mp_rd != undefined)
    {
        with (obj_player)
        {
            event_perform(ev_draw, 0);
        }
    }
    global.mp_kt_again = false;
};
global.mp_seat = function(arg0, arg1)
{
    if (!arg1 && mp_kt != undefined)
    {
        mp_nb_top();
    }
    if (arg1)
    {
        var _k = (mp_rd == undefined) ? undefined : mp_nb_kart();
        if (_k == undefined)
        {
            arg0.mp_ox = 0;
            arg0.mp_oy = 0;
            exit;
        }
        mp_nb_lift(arg0, min(1, mp_nb_rank(mp_me)), _k.hd);
        arg0.x += arg0.mp_ox;
        arg0.y += arg0.mp_oy;
        arg0.mp_seated = true;
    }
    else if (variable_instance_exists(arg0, "mp_seated") && arg0.mp_seated)
    {
        arg0.x -= arg0.mp_ox;
        arg0.y -= arg0.mp_oy;
        arg0.mp_seated = false;
    }
};

// ---- bricks and smoke ----
mp_nb_boom = function(arg0, arg1, arg2)
{
    var _cols = [ #D21E14, #E1E1E1, #5A5A6E, #F0C814, #D21E14];
    repeat (arg2)
    {
        if (array_length(mp_nb_br) > 70)
        {
            break;
        }
        var _d = random(360);
        var _v = random_range(50, 210);
        array_push(mp_nb_br, { x: arg0, y: arg1, h: random_range(2, 12), vx: lengthdir_x(_v, _d), vy: lengthdir_y(_v, _d) * 0.7, vh: random_range(70, 190), t: 0, c: _cols[irandom(4)], r: random(360), vr: random_range(-500, 500), w: random_range(2.5, 5) });
    }
    var _loud = instance_exists(obj_player) ? clamp(1.3 - (point_distance(obj_player.x, obj_player.y, arg0, arg1) / 420), 0, 1) : 0;
    if (_loud > 0)
    {
        audio_sound_pitch(audio_play_sound(snd_wall, 1, false, _loud), 0.8);
        audio_sound_pitch(audio_play_sound(snd_hit3, 1, false, _loud * 0.7), 1.25);
        global.fx_shake(9 * _loud, 0.22);
    }
    with (obj_skeld_fx)
    {
        burst(arg0, arg1, 18, 12632256, 200);
    }
};

mp_nb_tell = function(arg0)
{
    arg0.t = "ko";
    arg0.i = mp_me;
    if (mp_host)
    {
        mp_all(arg0);
    }
    else
    {
        mp_send(mp_sock, arg0);
    }
};

// a foe gets run over
mp_nb_apply = function(arg0, arg1, arg2, arg3, arg4, arg5)
{
    var _e = arg5;
    if (!mp_su_own(arg0))
    {
        if (!mp_host)
        {
            return false;
        }
        _e = instance_nearest(arg1, arg2, mp_su_types[arg0]);
        if (_e == -4 || point_distance(_e.x, _e.y, arg1, arg2) > 170)
        {
            return false;
        }
    }
    if (_e == -4 || !instance_exists(_e))
    {
        return false;
    }
    if (global.mp_stunnable(_e))
    {
        mp_stun(_e, 1.2);
        if (!mp_su_own(arg0))
        {
            mp_all({ t: "sn", k: arg0, x: round(_e.x), y: round(_e.y), z: 12 });
        }
    }
    if (array_length(mp_su_fly) < 10)
    {
        array_push(mp_su_fly, { k: arg0, x: _e.x, y: _e.y, d: arg3, far: arg4, long: 0.38, t: 0, n: 0, it: _e, big: true });
    }
    return true;
};

// ---- getting in and out ----
mp_nb_safe = function()
{
    var _t = (mp_have[22] > 0) ? 2 : 1.2;
    if (instance_exists(obj_player) && global.mp_field < _t)
    {
        global.mp_field_go(obj_player, _t);
    }
};

mp_nb_end = function()
{
    if (mp_kt == undefined)
    {
        exit;
    }
    if (mp_kt.npc != -4 && instance_exists(mp_kt.npc) && instance_exists(obj_player))
    {
        variable_instance_set(mp_kt.npc, "x", obj_player.x);
        variable_instance_set(mp_kt.npc, "y", obj_player.y);
        with (mp_kt.npc)
        {
            idle_time = 1;
            show_emote(choose("lol", "again!!", "WHAT", "my bad"), 1.2);
        }
    }
    mp_kt = undefined;
};

// f: 0 falls apart, 1 crash, 2 he jumped out, 3 a rider got hit, 4 the empty kart hit something
mp_nb_crash = function(arg0, arg1, arg2)
{
    if (mp_kt == undefined)
    {
        exit;
    }
    var _p = obj_player;
    var _k = mp_kt;
    var _d = _k.hd;
    var _kind = arg1;
    var _e = arg2;
    if (arg0 == 1 && _kind < 0)
    {
        // whoever it was is close
        var _best = 46;
        for (var k = 0; k < array_length(mp_su_types); k++)
        {
            for (var i = instance_number(mp_su_types[k]) - 1; i >= 0; i--)
            {
                var _w = instance_find(mp_su_types[k], i);
                if ((k != 1 || (variable_instance_exists(_w, "here") && _w.here)) && mp_su_far(_w) < _best)
                {
                    _best = mp_su_far(_w);
                    _kind = k;
                    _e = _w;
                }
            }
        }
    }
    var _m = { f: arg0, k: -1, x: round(_p.x), y: round(_p.y), d: round(_d), s: 130 };
    if (_kind >= 0 && _e != -4)
    {
        _d = point_direction(_p.x, _p.y, _e.x, _e.y);
        mp_nb_apply(_kind, _e.x, _e.y, _d, 130, _e);
        _m.k = _kind;
        _m.x = round(_e.x);
        _m.y = round(_e.y);
        _m.d = round(_d);
    }
    mp_nb_end();
    mp_nb_boom(_p.x, _p.y, 26);
    mp_cool_go(15);
    if (arg0 == 1)
    {
        mp_nb_safe();
        mp_nb_fly = { d: _d + 180, t: 0.24 };
        mp_su_say(_p.x, _p.y - 34, "OOF", #FFD23C);
    }
    mp_nb_tell(_m);
};

mp_nb_off = function(arg0)
{
    if (mp_rd == undefined)
    {
        exit;
    }
    mp_rd = undefined;
    mp_rd_wait = 1;
    if (arg0 != undefined && instance_exists(obj_player))
    {
        mp_nb_fly = { d: arg0, t: 0.16 };
        audio_sound_pitch(audio_play_sound(snd_dash, 1, false, 0.5), 1.4);
    }
};

mp_nb_oldpower = mp_power;
mp_power = function()
{
    if (mp_who() != 4)
    {
        mp_nb_oldpower();
        exit;
    }
    if (!mp_ab_ok() || mp_vote != undefined || mp_intro != undefined || !instance_exists(obj_player) || obj_player.in_vent || obj_player.cutscene_frozen)
    {
        exit;
    }
    var _p = obj_player;
    if (mp_kt == undefined)
    {
        if (mp_cool > 0)
        {
            exit;
        }
        var _dir = (_p.image_xscale < 0) ? 180 : 0;
        if (mp_me_an != undefined)
        {
            _dir = (mp_me_an.face == 0) ? 270 : ((mp_me_an.face == 3) ? 90 : _dir);
        }
        mp_kt = { build: 0.4, t: 0, hd: _dir, vx: 0, vy: 0, ramp: 0, fuel: 8, got: 0, boost: 0, bwait: 0, dr: 0, drgo: 0, stun: 0, cracks: 0, bump: 0, kn: false, npc: -4, sk: 0 };
        audio_sound_pitch(audio_play_sound(snd_wall, 1, false, 0.7), 1.6);
        audio_sound_pitch(audio_play_sound(snd_windup1, 1, false, 0.5), 1.3);
        with (obj_skeld_fx)
        {
            burst(_p.x, _p.y + 8, 16, 14737632, 150);
        }
        exit;
    }
    if (mp_kt.build > 0 || mp_kt.t < 0.6)
    {
        exit;
    }
    // out he goes, and the kart doesnt stop
    var _k = mp_kt;
    var _v = max(380, point_distance(0, 0, _k.vx, _k.vy));
    var _m = { f: 2, k: -1, x: round(_p.x), y: round(_p.y), d: round(_k.hd), s: round(_v) };
    mp_ks = { x: _p.x, y: _p.y, d: _k.hd, v: _v, t: 0, mine: true };
    mp_nb_end();
    mp_cool_go(15);
    if (mp_have[22] > 0)
    {
        global.mp_field_go(_p, 1.2);
    }
    mp_nb_fly = { d: _m.d + 180, t: 0.14 };
    audio_sound_pitch(audio_play_sound(snd_dash, 1, false), 1.2);
    mp_nb_tell(_m);
};

// ---- driving. called from the players step ----
mp_nb_input = function(arg0)
{
    if (arg0.taunt_timer > 0)
    {
        return [0, 0];
    }
    var _x = global.key_down("right") - global.key_down("left");
    var _y = global.key_down("down") - global.key_down("up");
    if (global.mp_lx != 0 || global.mp_ly != 0)
    {
        _x = global.mp_lx;
        _y = global.mp_ly;
    }
    return [_x * global.mp_flip, _y * global.mp_flip * global.mp_side_y];
};

global.mp_kt_step = function(arg0, arg1)
{
    global.mp_seat(arg0, false);
    if (mp_nb_fly != undefined)
    {
        mp_nb_fly.t -= arg1;
        arg0.move_walls(lengthdir_x(3.2, mp_nb_fly.d), lengthdir_y(3.2, mp_nb_fly.d));
        if (mp_nb_fly.t <= 0)
        {
            mp_nb_fly = undefined;
        }
    }
    if (mp_rd != undefined)
    {
        mp_nb_ride(arg0, arg1);
        exit;
    }
    var _k = mp_kt;
    if (_k == undefined)
    {
        exit;
    }
    if (_k.build > 0)
    {
        _k.build -= arg1;
        exit;
    }
    _k.t += arg1;
    _k.fuel -= arg1;
    if (_k.fuel <= 0)
    {
        mp_su_say(arg0.x, arg0.y - 34, "OUT OF GAS", #FFFFFF);
        mp_nb_crash(0, -1, -4);
        exit;
    }
    _k.bump = max(0, _k.bump - arg1);
    _k.bwait = max(0, _k.bwait - arg1);
    _k.boost = max(0, _k.boost - ((60 / 0.7) * arg1));
    _k.stun = max(0, _k.stun - arg1);
    var _in = (_k.stun > 0) ? [0, 0] : mp_nb_input(arg0);
    var _push = min(1, point_distance(0, 0, _in[0], _in[1]));
    var _mul = (arg0.move_speed / 3.5) * global.cheat_speed * ((arg0.slow_time > 0) ? 0.55 : 1);
    var _walk = arg0.move_speed * (1 + arg0.combo_boost) * 60 * global.cheat_speed * ((arg0.slow_time > 0) ? 0.55 : 1);
    var _top = min(440, 378 * _mul);
    var _low = min(_top, max(252 * _mul, _walk));
    var _sp = point_distance(0, 0, _k.vx, _k.vy);
    var _want = 0;
    if (_push > 0.2)
    {
        var _diff = angle_difference(point_direction(0, 0, _in[0], _in[1]), _k.hd);
        var _rate = (_sp < 130) ? 800 : lerp(420, 275, clamp((_sp - 252) / 126, 0, 1));
        _k.hd = (_k.hd + clamp(_diff, -_rate * arg1, _rate * arg1) + 360) % 360;
        _k.ramp = (_sp > 120) ? min(1, _k.ramp + (arg1 / 4)) : max(0, _k.ramp - arg1);
        _want = min(440, lerp(_low, _top, _k.ramp) + _k.boost) * ((abs(_diff) > 110) ? 0.45 : 1);
    }
    // forward and sideways. sideways goes away slower when its fast, thats the drift
    var _cx = lengthdir_x(1, _k.hd);
    var _cy = lengthdir_y(1, _k.hd);
    var _f = (_k.vx * _cx) + (_k.vy * _cy);
    var _l = (_k.vy * _cx) - (_k.vx * _cy);
    _l *= exp(-lerp(12, 5, clamp((_sp - 210) / 168, 0, 1)) * arg1);
    if (_push > 0.2)
    {
        _f = (_f < _want) ? min(_want, _f + (760 * arg1)) : max(_want, _f - (900 * arg1));
    }
    else
    {
        _f = (_f > 0) ? max(0, _f - (250 * arg1)) : min(0, _f + (600 * arg1));
    }
    _k.vx = (_f * _cx) - (_l * _cy);
    _k.vy = (_f * _cy) + (_l * _cx);
    _sp = point_distance(0, 0, _k.vx, _k.vy);
    // long enough sideways gives a boost when it grips again
    if (_sp > 190 && abs(_l) > (_sp * 0.3))
    {
        _k.dr += arg1;
        _k.drgo = 0.1;
        _k.sk -= arg1;
        if (_k.sk <= 0)
        {
            _k.sk = 0.03;
            array_push(mp_nb_sk, [arg0.x - (_cx * 11), arg0.y + 11 - (_cy * 7), 1.4, _k.hd]);
        }
    }
    else if (_k.dr > 0)
    {
        _k.drgo -= arg1;
        if (_k.drgo <= 0)
        {
            if (_k.dr >= 0.16 && _k.bwait <= 0)
            {
                _k.boost = 60;
                _k.bwait = 1.2;
                audio_sound_pitch(audio_play_sound(snd_dash, 1, false, 0.7), 1.35);
                var _bx = arg0.x - (_cx * 16);
                var _by = arg0.y + 4 - (_cy * 10);
                with (obj_skeld_fx)
                {
                    burst(_bx, _by, 12, 3316991, 170);
                }
            }
            _k.dr = 0;
        }
    }
    // moving by 0 makes the wall code slide him along, so dont even ask
    if (_sp < 3)
    {
        exit;
    }
    var _x = arg0.x;
    var _y = arg0.y;
    var _sx = _k.vx / 60;
    var _sy = _k.vy / 60;
    arg0.move_walls(_sx, _sy);
    var _hx = abs(_sx) > 0.3 && abs(arg0.x - _x) < (abs(_sx) * 0.5);
    var _hy = abs(_sy) > 0.3 && abs(arg0.y - _y) < (abs(_sy) * 0.5);
    if (_hx || _hy)
    {
        var _into = point_distance(0, 0, _hx ? _k.vx : 0, _hy ? _k.vy : 0);
        if (_into < 150 || _k.bump > 0)
        {
            // only sliding along it
            _k.vx = _hx ? 0 : _k.vx;
            _k.vy = _hy ? 0 : _k.vy;
        }
        else
        {
            var _hard = _into > 300;
            var _back = _hard ? -0.45 : -0.35;
            var _keep = _hard ? 0.3 : 0.55;
            _k.vx *= _hx ? _back : _keep;
            _k.vy *= _hy ? _back : _keep;
            _k.ramp *= _hard ? 0 : 0.5;
            _k.bump = 0.5;
            global.fx_shake(_hard ? 7 : 3, 0.15);
            audio_sound_pitch(audio_play_sound(snd_m_bump, 1, false, _hard ? 0.9 : 0.5), _hard ? 0.8 : 1.2);
            if (_hard)
            {
                _k.stun = 0.25;
                _k.cracks++;
                mp_nb_crumbs(arg0.x, arg0.y, 5);
                if (_k.cracks >= 3)
                {
                    mp_su_say(arg0.x, arg0.y - 34, "TOTALED", #FF6450);
                    mp_nb_crash(0, -1, -4);
                }
            }
        }
    }
};

mp_nb_crumbs = function(arg0, arg1, arg2)
{
    repeat (arg2)
    {
        var _d = random(360);
        array_push(mp_nb_br, { x: arg0, y: arg1, h: 6, vx: lengthdir_x(90, _d), vy: lengthdir_y(60, _d), vh: random_range(60, 120), t: 0.3, c: choose(#D21E14, #E1E1E1), r: random(360), vr: 300, w: 2.5 });
    }
};

// no walking and dashing in there
global.mp_kart_on = function(arg0)
{
    if (mp_rd == undefined && mp_kt == undefined && mp_nb_fly == undefined)
    {
        return false;
    }
    arg0.is_dashing = false;
    arg0.image_speed = 0;
    arg0.image_index = 0;
    return true;
};

mp_nb_ride = function(arg0, arg1)
{
    var _k = mp_nb_kart();
    var _r = mp_rd;
    _r.t += arg1;
    if (_k == undefined)
    {
        _r.gone += arg1;
        if (_r.gone > 0.3)
        {
            mp_nb_off(undefined);
        }
        exit;
    }
    _r.gone = 0;
    if (_r.t > 0.1 && point_distance(arg0.x, arg0.y, _r.x, _r.y) > 30)
    {
        // teleported away
        mp_nb_off(undefined);
        exit;
    }
    var _in = mp_nb_input(arg0);
    var _push = point_distance(0, 0, _in[0], _in[1]) > 0.3;
    if (!_push)
    {
        _r.free = true;
    }
    if ((_push && _r.free && _r.t > 0.25) || mp_nb_rank(mp_me) > 1)
    {
        mp_nb_off(_push ? point_direction(0, 0, _in[0], _in[1]) : undefined);
        exit;
    }
    var _soft = min(1, 0.25 + (_r.t * 3));
    arg0.x = lerp(arg0.x, _k.x, _soft);
    arg0.y = lerp(arg0.y, _k.y, _soft);
    _r.x = arg0.x;
    _r.y = arg0.y;
};

// one hit for everybody on it
mp_nb_oldblock = mp_ab_block;
mp_ab_block = function()
{
    if (!global.mp_on || global.mp_down || (mp_kt == undefined && mp_rd == undefined) || mp_star > 0)
    {
        return mp_nb_oldblock();
    }
    if (obj_player.pending_hit && is_string(global.hit_by) && array_contains(mp_nb_games, global.hit_by))
    {
        return mp_nb_oldblock();
    }
    if (mp_kt != undefined)
    {
        mp_nb_crash(1, -1, -4);
        return true;
    }
    var _k = mp_nb_kart();
    mp_nb_tell({ f: 3, k: -1, x: round(obj_player.x), y: round(obj_player.y), d: 0, s: 0 });
    mp_nb_off((_k == undefined) ? random(360) : (_k.hd + 120));
    mp_nb_safe();
    return true;
};

mp_nb_oldflags = mp_flags;
mp_flags = function()
{
    return mp_nb_oldflags() | ((mp_kt != undefined) ? 256 : 0) | ((mp_rd != undefined) ? 512 : 0);
};

mp_nb_oldtook = mp_sn_took;
mp_sn_took = function(arg0)
{
    mp_nb_oldtook(arg0);
    if (mp_kt != undefined && mp_kt.got < 30)
    {
        mp_kt.got++;
        mp_kt.fuel += 0.2;
    }
};

// ---- every frame ----
mp_nb_ram = function()
{
    var _k = mp_kt;
    var _sp = point_distance(0, 0, _k.vx, _k.vy);
    var _p = obj_player;
    if (_k.build > 0 || _sp < 120)
    {
        exit;
    }
    var _star = mp_star > 0;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        _star = _star || (mp_list[i].ok && mp_list[i].pid != mp_me && (mp_list[i].flags & 576) == 576);
    }
    for (var k = 0; k < array_length(mp_su_types); k++)
    {
        for (var i = instance_number(mp_su_types[k]) - 1; i >= 0; i--)
        {
            var _e = instance_find(mp_su_types[k], i);
            if (global.mp_stunned(_e) || (k == 1 && (!variable_instance_exists(_e, "here") || !_e.here || _e.under)) || (k == 2 && (_e.spawn_timer > 0 || _e.rage_time >= 0)) || (k == 6 && (!variable_instance_exists(_e, "st") || _e.st != 2)))
            {
                continue;
            }
            if (((k == 1) ? (point_distance(_p.x, _p.y, _e.x, _e.y) - 14) : mp_su_far(_e)) > 13 || (variable_instance_exists(_e, "mp_sv") && _e.mp_sv > 0))
            {
                continue;
            }
            if (!_star)
            {
                mp_nb_crash(1, k, _e);
                exit;
            }
            // with a star on board nothing stops it
            _e.mp_sv = 2;
            var _d = point_direction(_p.x, _p.y, _e.x, _e.y);
            mp_nb_apply(k, _e.x, _e.y, _d, 130, _e);
            mp_nb_tell({ f: 5, k: k, x: round(_e.x), y: round(_e.y), d: round(_d), s: 130 });
            mp_su_say(_e.x, _e.y - 30, "BONK", #FFD23C);
            global.fx_shake(6, 0.15);
        }
    }
    if (room == BOSS && !_k.kn && _sp > 150)
    {
        with (obj_knight)
        {
            if (fight_active && point_distance(x, y, _p.x, _p.y) < 70)
            {
                _k.kn = true;
                hurt_knight(25, false, true);
                other.mp_su_say(x, y - 50, "BONK", #FFD23C);
            }
        }
    }
};

mp_nb_missile = function(arg0)
{
    var _s = mp_ks;
    _s.t += arg0;
    repeat (3)
    {
        _s.x += lengthdir_x((_s.v * arg0) / 3, _s.d);
        _s.y += lengthdir_y((_s.v * arg0) / 3, _s.d);
        if (!mp_way_free(_s.x, _s.y))
        {
            _s.t = 9;
            break;
        }
    }
    if (_s.mine && _s.t < 1)
    {
        for (var k = 0; k < array_length(mp_su_types); k++)
        {
            for (var i = instance_number(mp_su_types[k]) - 1; i >= 0; i--)
            {
                var _e = instance_find(mp_su_types[k], i);
                if ((k == 1 && (!variable_instance_exists(_e, "here") || !_e.here)) || (k == 6 && !variable_instance_exists(_e, "st")))
                {
                    continue;
                }
                if (point_distance(_s.x, _s.y, clamp(_s.x, _e.bbox_left, _e.bbox_right), clamp(_s.y, _e.bbox_top, _e.bbox_bottom)) < 18)
                {
                    mp_nb_apply(k, _e.x, _e.y, _s.d, 160, _e);
                    mp_nb_tell({ f: 4, k: k, x: round(_e.x), y: round(_e.y), d: round(_s.d), s: 160 });
                    mp_su_say(_e.x, _e.y - 30, "GET RUN OVER", #FFD23C);
                    mp_nb_boom(_s.x, _s.y, 26);
                    mp_ks = undefined;
                    exit;
                }
            }
        }
        if (room == BOSS)
        {
            var _hit = false;
            with (obj_knight)
            {
                if (fight_active && point_distance(x, y, _s.x, _s.y) < 70)
                {
                    hurt_knight(25, false, true);
                    _hit = true;
                }
            }
            _s.t = _hit ? 9 : _s.t;
        }
    }
    if (_s.t >= 1)
    {
        mp_nb_boom(_s.x, _s.y, 22);
        mp_ks = undefined;
    }
};

mp_nb_tick = function(arg0)
{
    mp_rd_wait = max(0, mp_rd_wait - arg0);
    var _p = obj_player;
    var _key = string(mp_round) + "/" + string(room) + "/" + string(global.mp_arena);
    if (_key != mp_nb_key)
    {
        if (mp_nb_key != "" && mp_who() == 4)
        {
            mp_cool = 0;
        }
        mp_nb_end();
        mp_nb_off(undefined);
        mp_ks = undefined;
        mp_nb_key = _key;
    }
    if (mp_kt != undefined && (!mp_ab_ok() || mp_who() != 4 || _p.in_vent || _p.player_health <= 0))
    {
        // a meeting or another boss: he gets a new one right after
        mp_nb_end();
        mp_cool = 0;
    }
    if (mp_rd != undefined && (!global.mp_on || global.mp_down || global.mp_side || global.mp_guns || mp_meet != undefined || _p.in_vent || _p.player_health <= 0))
    {
        mp_nb_off(undefined);
    }
    // step on it to ride along
    if (mp_rd == undefined && mp_rd_wait <= 0 && mp_kt == undefined && global.mp_on && !global.mp_down && !global.mp_side && !global.mp_guns && mp_who() != 4 && !_p.in_vent && !_p.cutscene_frozen && _p.player_health > 0 && mp_vote == undefined && mp_intro == undefined)
    {
        var _k = mp_nb_kart();
        if (_k != undefined && point_distance(_k.x, _k.y, _p.x, _p.y) < 24 && mp_nb_riders() < 2)
        {
            mp_rd = { t: 0, free: false, x: _p.x, y: _p.y, gone: 0 };
            audio_sound_pitch(audio_play_sound(snd_m_jump, 1, false, 0.6), 1.2);
            mp_su_say(_p.x, _p.y - 40, string_upper(global.key_text("dash")) + ": HOP OFF   " + (global.mp_pad_on ? "LT" : "RIGHT CLICK") + ": POWER", #FFFFFF);
        }
    }
    global.mp_kt_busy = mp_kt != undefined || mp_rd != undefined;
    global.mp_kt_mag = 1;
    global.mp_kt_pull = 0;
    if (mp_kt != undefined)
    {
        var _n = mp_nb_riders() + ((mp_kt.npc != -4) ? 1 : 0);
        global.mp_kt_mag = 1.26 + (0.26 * min(2, _n));
        global.mp_kt_pull = (point_distance(0, 0, mp_kt.vx, mp_kt.vy) / 60) * 0.6;
    }
    else if (mp_rd != undefined)
    {
        global.mp_kt_pull = 3;
    }
    // alone: one of the crewmates from the map comes along
    if (mp_kt != undefined && mp_count() < 2 && mp_kt.build <= 0)
    {
        var _n = mp_kt.npc;
        if (_n == -4)
        {
            with (obj_npcs)
            {
                if (point_distance(x, y, _p.x, _p.y) < 60)
                {
                    _n = id;
                }
            }
            if (_n != -4)
            {
                mp_kt.npc = _n;
                with (_n)
                {
                    show_emote(choose("WEEEE", "shotgun!!", "GO GO GO", "taxi"), 1.4);
                }
                audio_sound_pitch(audio_play_sound(snd_m_jump, 1, false, 0.6), 1.3);
            }
        }
        else if (instance_exists(_n))
        {
            var _s = mp_nb_seat(0, mp_kt.hd);
            _n.idle_time = 1;
            variable_instance_set(_n, "x", lerp(_n.x, _p.x + _s[0], 0.4));
            variable_instance_set(_n, "y", lerp(_n.y, _p.y + _s[1], 0.4));
        }
        else
        {
            mp_kt.npc = -4;
        }
    }
    if (mp_me_an != undefined && mp_who() == 4)
    {
        mp_nb_an(mp_me_an, mp_kt != undefined, (mp_kt == undefined) ? 0 : mp_kt.hd, (mp_kt == undefined) ? 0 : clamp(mp_kt.build / 0.4, 0, 1), 1, arg0);
        mp_me_an.fl = mp_nb_fly != undefined;
    }
    with (obj_mp_remote)
    {
        var _q = other.mp_find(pid);
        if (_q != undefined && _q.who == 4 && variable_instance_exists(id, "mp_an"))
        {
            other.mp_nb_an(mp_an, (_q.flags & 256) != 0, _q.aim, 0, 0.35, arg0);
        }
    }
    if (mp_kt != undefined)
    {
        mp_nb_ram();
    }
    if (mp_ks != undefined)
    {
        mp_nb_missile(arg0);
    }
    for (var i = array_length(mp_nb_br) - 1; i >= 0; i--)
    {
        var _b = mp_nb_br[i];
        _b.t += arg0;
        _b.x += _b.vx * arg0;
        _b.y += _b.vy * arg0;
        _b.vh -= 420 * arg0;
        _b.h += _b.vh * arg0;
        _b.r += _b.vr * arg0;
        if (_b.h < 0)
        {
            _b.h = 0;
            _b.vh *= -0.4;
            _b.vx *= 0.5;
            _b.vy *= 0.5;
            _b.vr *= 0.3;
        }
        if (_b.t > 1.3)
        {
            array_delete(mp_nb_br, i, 1);
        }
    }
    for (var i = array_length(mp_nb_sk) - 1; i >= 0; i--)
    {
        mp_nb_sk[i][2] -= arg0;
        if (mp_nb_sk[i][2] <= 0)
        {
            array_delete(mp_nb_sk, i, 1);
        }
    }
};
mp_nb_an = function(arg0, arg1, arg2, arg3, arg4, arg5)
{
    if (!variable_struct_exists(arg0, "hd"))
    {
        arg0.hd = arg2;
        arg0.kx = 1;
        arg0.kt = false;
        arg0.ka = 0;
        arg0.fl = false;
    }
    if (arg1 && !arg0.kt)
    {
        arg0.hd = arg2;
        arg0.ka = 0;
        arg0.kx = (lengthdir_x(1, arg2) < 0) ? -1 : 1;
    }
    arg0.kt = arg1;
    if (arg1)
    {
        arg0.ka = min(1, arg0.ka + (arg5 / 0.35));
        arg0.hd = (arg0.hd + (angle_difference(arg2, arg0.hd) * arg4) + 360) % 360;
        arg0.kx = lerp(arg0.kx, (lengthdir_x(1, arg0.hd) < 0) ? -1 : 1, 0.28);
    }
};
mp_nb_oldtick = mp_ab_tick;
mp_ab_tick = function(arg0)
{
    mp_nb_oldtick(arg0);
    mp_nb_tick(arg0);
};

// ---- online ----
mp_nb_oldremote = global.mp_remote_step;
global.mp_remote_step = function(arg0)
{
    var _x = arg0.x;
    var _y = arg0.y;
    mp_nb_oldremote(arg0);
    if (!instance_exists(arg0))
    {
        // they just left
        exit;
    }
    var _p = mp_find(arg0.pid);
    if (_p == undefined)
    {
        exit;
    }
    if ((_p.flags & 512) != 0)
    {
        // glued to the kart, so they dont shake around behind it
        var _k = mp_nb_kart();
        if (_k != undefined && point_distance(_k.x, _k.y, _p.px, _p.py) < 120)
        {
            arg0.x = _k.x;
            arg0.y = _k.y;
            mp_nb_lift(arg0, min(1, mp_nb_rank(arg0.pid)), _k.hd);
        }
        exit;
    }
    arg0.mp_ox = 0;
    arg0.mp_oy = 0;
    if (_p.who != 4 || (_p.flags & 256) == 0)
    {
        arg0.mp_ev = undefined;
        exit;
    }
    // guess where it is between 2 messages, or it stutters
    if (!variable_instance_exists(arg0, "mp_ev") || arg0.mp_ev == undefined)
    {
        arg0.mp_ev = [_p.px, _p.py, 0, 0, 0];
    }
    var _e = arg0.mp_ev;
    _e[4] += min(delta_time / 1000000, 0.05);
    if (_p.px != _e[0] || _p.py != _e[1])
    {
        var _far = point_distance(_p.px, _p.py, _e[0], _e[1]);
        var _t = max(0.04, _e[4]);
        _e[2] = (_far > 130) ? 0 : lerp(_e[2], clamp((_p.px - _e[0]) / _t, -460, 460), 0.6);
        _e[3] = (_far > 130) ? 0 : lerp(_e[3], clamp((_p.py - _e[1]) / _t, -460, 460), 0.6);
        _e[0] = _p.px;
        _e[1] = _p.py;
        _e[4] = 0;
    }
    else if (_e[4] > 0.15)
    {
        _e[2] *= 0.8;
        _e[3] *= 0.8;
    }
    arg0.mp_ev = _e;
    var _tx = _p.px + (_e[2] * min(0.12, _e[4]));
    var _ty = _p.py + (_e[3] * min(0.12, _e[4]));
    if (point_distance(_x, _y, _tx, _ty) < 220)
    {
        arg0.x = lerp(_x, _tx, 0.35);
        arg0.y = lerp(_y, _ty, 0.35);
    }
};
mp_nb_oldrdraw = global.mp_remote_draw;
global.mp_remote_draw = function(arg0)
{
    var _ox = variable_instance_exists(arg0, "mp_ox") ? arg0.mp_ox : 0;
    var _oy = variable_instance_exists(arg0, "mp_oy") ? arg0.mp_oy : 0;
    arg0.x += _ox;
    arg0.y += _oy;
    mp_nb_oldrdraw(arg0);
    arg0.x -= _ox;
    arg0.y -= _oy;
    var _p = mp_find(arg0.pid);
    if (_p != undefined && _p.who == 4 && (_p.flags & 256) != 0 && (_p.flags & 2) == 0)
    {
        mp_nb_top();
    }
};

mp_nb_read = function(arg0, arg1)
{
    return { t: "ko", f: floor(mp_num(arg0.f, 0, 0, 5)), k: floor(mp_num(arg0.k, -1, -1, 14)), x: mp_num(arg0.x, 0, -500, 9000), y: mp_num(arg0.y, 0, -500, 9000), d: mp_num(arg0.d, 0, -360, 720), s: mp_num(arg0.s, 130, 0, 460), i: arg1 };
};
mp_nb_got = function(arg0)
{
    if (arg0.f == 3)
    {
        // somebody on our kart got hit
        if (mp_kt != undefined)
        {
            mp_nb_crash(1, -1, -4);
        }
        exit;
    }
    if (arg0.f == 2)
    {
        mp_ks = { x: arg0.x, y: arg0.y, d: arg0.d, v: arg0.s, t: 0, mine: false };
        mp_nb_off(undefined);
        exit;
    }
    if (arg0.f == 5)
    {
        exit;
    }
    if (arg0.f == 4)
    {
        mp_ks = undefined;
    }
    mp_nb_boom(arg0.x, arg0.y, 26);
    if (mp_rd != undefined && arg0.f < 2)
    {
        mp_nb_off(arg0.d + 180 + random_range(-50, 50));
        if (arg0.f == 1)
        {
            mp_nb_safe();
        }
    }
};
mp_nb_fromc = mp_from_client;
mp_from_client = function(arg0, arg1)
{
    if (is_struct(arg1) && variable_struct_exists(arg1, "t") && arg1.t == "ko")
    {
        if (arg0.ok && global.mp_on && (arg0.flags & 2) == 0 && instance_exists(obj_player))
        {
            arg0.heard = current_time;
            var _m = mp_nb_read(arg1, arg0.pid);
            if (arg0.who == 4)
            {
                if (_m.k >= 0 && _m.f != 2 && _m.f != 3 && !mp_su_own(_m.k))
                {
                    mp_nb_apply(_m.k, _m.x, _m.y, _m.d, min(160, _m.s), -4);
                }
                mp_all(_m);
                mp_nb_got(_m);
            }
            else if (_m.f == 3 && (arg0.flags & 512) != 0)
            {
                mp_all(_m);
                mp_nb_got(_m);
            }
        }
        exit;
    }
    mp_nb_fromc(arg0, arg1);
};
mp_nb_fromh = mp_from_host;
mp_from_host = function(arg0)
{
    if (is_struct(arg0) && variable_struct_exists(arg0, "t") && arg0.t == "ko")
    {
        if (global.mp_on && instance_exists(obj_player) && arg0.i != mp_me)
        {
            mp_nb_got(mp_nb_read(arg0, arg0.i));
        }
        exit;
    }
    mp_nb_fromh(arg0);
};

// ---- how it looks ----
// heading, x, feet, smooth side, size, who sits in it (false = nobody)
mp_nb_draw_kart = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7)
{
    var _z = 0.27 * arg4;
    var _n = 0.75 * arg4;
    var _u = sign(mp_char_ys) * abs(mp_char_ys);
    var _c = lengthdir_x(1, arg0);
    var _s = lengthdir_y(1, arg0);
    var _jig = sin(current_time / 28) * 0.35;
    var _view = (abs(_c) > 0.5) ? 0 : ((_s > 0) ? 1 : 2);
    if (_view == 0)
    {
        // his picture looks to the left
        var _side = (abs(arg3) < 0.3) ? (0.3 * ((arg3 < 0) ? -1 : 1)) : arg3;
        var _tilt = -_s * 16 * sign(_side) * sign(_u);
        if (arg5)
        {
            mp_spr(mp_cl, 4, spr_mp_noobsit, 2, arg1 - (1.3 * _side), arg2 + ((_jig - (11 * arg4)) * _u), _n * _side, _n * _u, _tilt, arg6, arg7);
        }
        draw_sprite_ext(spr_mp_kartside, 0, arg1, arg2 + (_jig * _u), -_z * _side, _z * _u, _tilt, arg6, arg7);
        exit;
    }
    var _lean = _c * 14 * ((_view == 1) ? 1 : -1) * sign(_u);
    if (arg5)
    {
        mp_spr(mp_cl, 4, spr_mp_noobsit, _view - 1, arg1, arg2 + ((_jig - (((_view == 1) ? 13 : 15) * arg4)) * _u), _n, _n * _u, _lean, arg6, arg7);
    }
    draw_sprite_ext((_view == 1) ? spr_mp_kartfront : spr_mp_kartback, 0, arg1, arg2 + (_jig * _u), _z, _z * _u, _lean, arg6, arg7);
};

mp_nb_olddraw = mp_char_draw;
mp_char_draw = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9)
{
    if (arg0 != 4)
    {
        mp_nb_olddraw(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9);
        exit;
    }
    var _filter = gpu_get_tex_filter();
    gpu_set_tex_filter(true);
    var _feet = arg3 + 12;
    if (variable_struct_exists(arg1, "kt") && arg1.kt)
    {
        // pops up when its built
        var _a = arg1.ka;
        mp_nb_draw_kart(arg1.hd, arg2, _feet, arg1.kx, (_a < 1) ? (_a * (1.3 - (_a * 0.3))) : 1, true, arg5, arg4);
        gpu_set_tex_filter(_filter);
        exit;
    }
    gpu_set_tex_filter(false);
    var _f = 0;
    if (variable_struct_exists(arg1, "fl") && arg1.fl)
    {
        _f = 9;
    }
    else if (arg9 > 1)
    {
        _f = 8;
    }
    else
    {
        _f = ((arg1.face == 3) ? 4 : 0) + ((arg1.move > 0) ? (floor(arg1.t * 9) % 4) : 0);
    }
    mp_spr(mp_cl, 4, spr_mp_noob, _f, arg2, _feet, 0.75 * arg9 * arg1.side, 0.75 * arg9 * mp_char_ys, 0, arg5, arg4);
    gpu_set_tex_filter(_filter);
};

mp_nb_oldbody = mp_body_who;
mp_body_who = function(arg0)
{
    if (arg0.who != 4)
    {
        mp_nb_oldbody(arg0);
        exit;
    }
    gpu_set_tex_filter(false);
    mp_spr(arg0.look, 4, spr_mp_noob, 10, arg0.bx, arg0.by + 10, 0.75, 0.75, 0, #C8C8D2, 1);
    gpu_set_tex_filter(true);
};

mp_nb_oldworld = mp_ab_world;
mp_ab_world = function()
{
    for (var i = 0; i < array_length(mp_nb_sk); i++)
    {
        var _s = mp_nb_sk[i];
        draw_set_alpha(min(0.4, _s[2] * 0.4));
        for (var j = -1; j < 2; j += 2)
        {
            var _x = _s[0] + lengthdir_x(7 * j, _s[3] + 90);
            var _y = _s[1] + lengthdir_y(5 * j, _s[3] + 90);
            draw_circle_color(_x, _y, 1.8, c_black, c_black, false);
        }
    }
    draw_set_alpha(1);
    mp_nb_oldworld();
    if (mp_ks != undefined)
    {
        var _was = gpu_get_tex_filter();
        gpu_set_tex_filter(true);
        mp_nb_draw_kart(mp_ks.d, mp_ks.x, mp_ks.y + 12, (lengthdir_x(1, mp_ks.d) < 0) ? -1 : 1, 1, false, c_white, 1);
        gpu_set_tex_filter(_was);
    }
    for (var i = 0; i < array_length(mp_nb_br); i++)
    {
        var _b = mp_nb_br[i];
        var _a = clamp((1.3 - _b.t) * 3, 0, 1);
        var _cx = _b.x;
        var _cy = _b.y + 8 - _b.h;
        // a little brick
        var _x1 = lengthdir_x(_b.w, _b.r);
        var _y1 = lengthdir_y(_b.w, _b.r);
        draw_set_alpha(_a);
        draw_line_width_color(_cx - _x1 - 0.5, _cy - _y1, _cx + _x1 + 0.5, _cy + _y1, (_b.w * 1.1) + 1.2, c_black, c_black);
        draw_line_width_color(_cx - _x1, _cy - _y1, _cx + _x1, _cy + _y1, _b.w * 1.1, _b.c, _b.c);
    }
    draw_set_alpha(1);
};
