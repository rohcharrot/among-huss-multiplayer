// ================= VERSION 14: RON, CADENCE, TRIPMINES, MEETINGS, SETTINGS WHILE PLAYING =================
global.mp_halt = false;
mp_meet = undefined;

// like mp_live, but it doesnt matter if we are dead: the host runs things for everybody
mp_going = function()
{
    if (!global.mp_on || mp_over || mp_paused || room != Skeld || mp_vote != undefined || mp_intro != undefined || global.mp_arena || mp_meet != undefined || wipe_on)
    {
        return false;
    }
    return instance_exists(obj_player) && instance_exists(obj_amogu_ui) && obj_player.intro_freeze <= 0 && obj_amogu_ui.foe_transition == 0;
};

mp_new_live = mp_live;
mp_live = function()
{
    return mp_meet == undefined && mp_new_live();
};

// a hit that takes 2 hearts
mp_hit2 = function(arg0)
{
    if (!mp_hit(arg0))
    {
        return false;
    }
    global.mp_big_hit = true;
    return true;
};

// everybody who can be chased
mp_prey = function(arg0, arg1)
{
    var _best = undefined;
    var _far = 999999;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (!_p.ok || !_p.seen || _p.wait || (_p.flags & 3) != 0)
        {
            continue;
        }
        var _d = point_distance(arg0, arg1, _p.px, _p.py);
        if (_d < _far)
        {
            _far = _d;
            _best = _p;
        }
    }
    return _best;
};

// ================= RON =================
global.mp_ron_step = function(arg0)
{
    var _dt = min(delta_time / 1000000, 0.05);
    var _m = id;
    var _live = mp_live();
    with (arg0)
    {
        if (!variable_instance_exists(id, "st"))
        {
            st = 0;
            t = 0;
            ang = random(360);
            way = choose(-1, 1);
            tick = 0;
            tock = 0;
            cool = 3;
            clock = 0;
        }
        clock += _dt;
        if (!_live)
        {
            if (st == 2)
            {
                st = 1;
                t = 0;
            }
            cool = max(cool, 1.5);
            exit;
        }
        if (global.mp_stunned(id))
        {
            exit;
        }
        cool = max(0, cool - _dt);
        t += _dt;
        var _p = obj_player;
        var _d = point_distance(x, y, _p.x, _p.y);
        switch (st)
        {
            case 0:
                // around and around, and u can hear it
                ang += way * _dt * global.by_mode(75, 100, 125);
                var _r = 96 + (sin(clock * 2.2) * 16);
                var _k = 1 - power(0.02, _dt);
                x = lerp(x, _p.x + lengthdir_x(_r, ang), _k);
                y = lerp(y, _p.y + lengthdir_y(_r, ang), _k);
                tick -= _dt;
                if (tick <= 0)
                {
                    tick = 0.42;
                    tock = 1 - tock;
                    audio_sound_pitch(audio_play_sound(snd_menuclick, 1, false, clamp(1.3 - (_d / 420), 0.15, 1)), (tock == 0) ? 1.7 : 1.25);
                }
                if (t >= 5)
                {
                    st = 1;
                    t = 0;
                }
                break;
            case 1:
                if (t >= 2)
                {
                    st = 0;
                    t = 0;
                    way = choose(-1, 1);
                    ang = point_direction(_p.x, _p.y, x, y);
                }
                break;
            case 2:
                if (t < 0.45)
                {
                    break;
                }
                var _go = _p.move_speed * 60 * global.by_mode(1.04, 1.13, 1.22) * _dt;
                var _dir = point_direction(x, y, _p.x, _p.y);
                x += lengthdir_x(min(_go, _d), _dir);
                y += lengthdir_y(min(_go, _d), _dir);
                if (_d < 28 && _m.mp_hit2("RON"))
                {
                    st = 1;
                    t = 0;
                    cool = 3.5;
                }
                else if (t > 5.45)
                {
                    st = 1;
                    t = 0;
                    cool = 3;
                }
                break;
        }
        if (st != 2 && cool <= 0 && !_p.in_vent && _d < 30)
        {
            st = 2;
            t = 0;
            audio_sound_pitch(audio_play_sound(snd_enrage, 1, false, 0.7), 1.25);
            global.fx_shake(10, 0.3);
            _m.mp_say("U TOUCHED RON. RUN!!");
            var _x = x;
            var _y = y;
            with (obj_skeld_fx)
            {
                burst(_x, _y, 26, 2631935, 300);
            }
        }
    }
};

global.mp_ron_draw = function(arg0)
{
    if (global.mp_down)
    {
        exit;
    }
    with (arg0)
    {
        if (!variable_instance_exists(id, "st"))
        {
            exit;
        }
        var _y = y + (sin(clock * 3.4) * ((st == 0) ? 4 : 1.5));
        draw_set_alpha(0.3);
        draw_ellipse_color(x - 20, y + 31, x + 20, y + 40, c_black, c_black, false);
        draw_set_alpha(1);
        gpu_set_tex_filter(true);
        if (st == 2)
        {
            var _s = (t < 0.45) ? 3 : 1.2;
            var _z = 0.31 * (1 + (0.5 * sqr(max(0, 1 - (t / 0.3)))));
            draw_sprite_ext(spr_mp_ronmad, 0, x + random_range(-_s, _s), _y + random_range(-_s, _s), _z, _z, 0, c_white, 1);
        }
        else
        {
            draw_sprite_ext(spr_mp_ron, (st == 0) ? 0 : 1, x, _y, 0.33, 0.33, (st == 0) ? (sin(clock * 7.4) * 6) : 0, c_white, 1);
        }
        gpu_set_tex_filter(false);
    }
};

// ================= CADENCE =================
// a clock with chains. she puts instruments on the map, and with 2 of them left there her time runs out.
// then she breaks out and hunts whoever is closest, until enough of them are collected
mp_cd = undefined;
mp_cd_got = [];
mp_cd_loops = array_create(4, -1);
mp_cd_what = array_create(4, -1);

mp_cd_top = function()
{
    return global.by_mode(26, 20, 16);
};
mp_cd_many = function()
{
    return global.by_mode(3, 2, 1);
};

mp_cd_new = function()
{
    var _from = mp_map_from[global.mp_map];
    var _x = _from[0] * global.mp_zoom;
    var _y = _from[1] * global.mp_zoom;
    var _bx = _x;
    var _by = _y;
    var _best = 99999;
    repeat (120)
    {
        var _s = global.mp_gooby_spot();
        var _d = abs(point_distance(_s[0], _s[1], _x, _y) - 90);
        if (_d < _best)
        {
            _best = _d;
            _bx = _s[0];
            _by = _s[1];
        }
    }
    mp_cd_got = [];
    mp_cd =
    {
        x: _bx,
        y: _by,
        rx: _bx,
        ry: _by,
        st: 0,
        old: -1,
        t: mp_cd_top(),
        at: 0,
        clock: 0,
        next: 2.5,
        n: 0,
        ins: [],
        near: 0,
        said: false
    };
};

mp_cd_put = function()
{
    var _c = mp_cd;
    var _all = [];
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (_p.ok && _p.seen && !_p.wait && (_p.flags & 2) == 0)
        {
            array_push(_all, _p);
        }
    }
    if (array_length(_all) == 0)
    {
        exit;
    }
    var _who = _all[irandom(array_length(_all) - 1)];
    var _spot = undefined;
    repeat (90)
    {
        var _s = global.mp_gooby_spot();
        var _d = point_distance(_s[0], _s[1], _who.px, _who.py);
        if (_d < 140 || _d > 430)
        {
            continue;
        }
        var _ok = true;
        for (var i = 0; i < array_length(_c.ins); i++)
        {
            if (point_distance(_s[0], _s[1], _c.ins[i][2], _c.ins[i][3]) < 90)
            {
                _ok = false;
            }
        }
        if (_ok)
        {
            _spot = _s;
            break;
        }
    }
    if (_spot == undefined)
    {
        _spot = global.mp_gooby_spot();
    }
    _c.n++;
    array_push(_c.ins, [_c.n, _c.n % 2, round(_spot[0]), round(_spot[1])]);
};

mp_cd_take = function(arg0)
{
    if (mp_cd == undefined)
    {
        exit;
    }
    for (var i = 0; i < array_length(mp_cd.ins); i++)
    {
        if (mp_cd.ins[i][0] == arg0)
        {
            array_delete(mp_cd.ins, i, 1);
            exit;
        }
    }
};

mp_cd_rest = function()
{
    if (mp_cd != undefined && mp_cd.st == 2)
    {
        mp_cd.st = 3;
        mp_cd.at = 0;
    }
};

mp_cd_pack = function()
{
    var _c = mp_cd;
    return [round(_c.x), round(_c.y), _c.st, round(_c.t * 10) / 10, _c.ins];
};
mp_cd_read = function(arg0)
{
    if (!is_array(arg0) || array_length(arg0) < 5 || !is_array(arg0[4]))
    {
        exit;
    }
    if (mp_cd == undefined)
    {
        mp_cd_new();
        mp_cd.rx = mp_num(arg0[0], 0, -500, 9000);
        mp_cd.ry = mp_num(arg0[1], 0, -500, 9000);
    }
    var _c = mp_cd;
    _c.x = mp_num(arg0[0], _c.x, -500, 9000);
    _c.y = mp_num(arg0[1], _c.y, -500, 9000);
    var _st = floor(mp_num(arg0[2], 0, 0, 3));
    if (_st != _c.st)
    {
        _c.at = 0;
    }
    _c.st = _st;
    _c.t = mp_num(arg0[3], _c.t, 0, 60);
    _c.ins = [];
    for (var i = 0; i < min(array_length(arg0[4]), 8); i++)
    {
        var _i = arg0[4][i];
        if (is_array(_i) && array_length(_i) >= 4)
        {
            array_push(_c.ins, [mp_num(_i[0], 0, 0, 100000), floor(mp_num(_i[1], 0, 0, 1)), mp_num(_i[2], 0, -500, 9000), mp_num(_i[3], 0, -500, 9000)]);
            _c.n = max(_c.n, mp_num(_i[0], 0, 0, 100000));
        }
    }
};

// one looping sound per slot, louder when its close
mp_cd_loop = function(arg0, arg1, arg2)
{
    if (mp_cd_what[arg0] != arg1)
    {
        if (mp_cd_loops[arg0] != -1)
        {
            audio_stop_sound(mp_cd_loops[arg0]);
        }
        mp_cd_loops[arg0] = -1;
        mp_cd_what[arg0] = arg1;
        if (arg1 != -1)
        {
            mp_cd_loops[arg0] = audio_play_sound(arg1, 1, true, arg2);
        }
    }
    if (mp_cd_loops[arg0] != -1)
    {
        audio_sound_gain(mp_cd_loops[arg0], arg2, 60);
    }
};
mp_cd_quiet = function()
{
    for (var i = 0; i < 4; i++)
    {
        mp_cd_loop(i, -1, 0);
    }
};

global.mp_cadence_step = function(arg0)
{
    var _dt = min(delta_time / 1000000, 0.05);
    if (!mp_going())
    {
        exit;
    }
    if (mp_cd == undefined)
    {
        if (!mp_host)
        {
            exit;
        }
        mp_cd_new();
    }
    var _c = mp_cd;
    var _need = mp_cd_many();
    var _p = obj_player;
    _c.clock += _dt;
    _c.at += _dt;
    if (mp_host)
    {
        var _n = array_length(_c.ins);
        switch (_c.st)
        {
            case 0:
                _c.next -= _dt;
                if (_c.next <= 0 && _n < 6)
                {
                    mp_cd_put();
                    _c.next = ((_n >= 1) ? 12 : 9) / (1 + (0.25 * (mp_count() - 1)));
                }
                _c.t = (_n >= _need) ? max(0, _c.t - _dt) : min(mp_cd_top(), _c.t + _dt);
                if (_c.t <= 0)
                {
                    _c.st = 1;
                    _c.at = 0;
                }
                break;
            case 1:
                if (_c.at > 0.95)
                {
                    _c.st = 2;
                    _c.at = 0;
                }
                break;
            case 2:
                var _w = mp_prey(_c.x, _c.y);
                if (_w != undefined)
                {
                    var _go = global.by_mode(165, 200, 225) * _dt;
                    var _dir = point_direction(_c.x, _c.y, _w.px, _w.py);
                    _go = min(_go, point_distance(_c.x, _c.y, _w.px, _w.py));
                    _c.x += lengthdir_x(_go, _dir);
                    _c.y += lengthdir_y(_go, _dir);
                }
                break;
            case 3:
                if (_c.at > 1.6)
                {
                    _c.st = 2;
                    _c.at = 0;
                }
                break;
        }
        if (_c.st >= 2 && _n < _need)
        {
            // enough of them are gone, back into the clock
            _c.st = 0;
            _c.t = mp_cd_top() * 0.4;
            _c.next = 6;
            _c.at = 0;
        }
    }
    _c.rx = lerp(_c.rx, _c.x, mp_host ? 1 : 0.35);
    _c.ry = lerp(_c.ry, _c.y, mp_host ? 1 : 0.35);
    arg0.x = _c.rx;
    arg0.y = _c.ry;
    if (_c.old != _c.st)
    {
        var _was = _c.old;
        _c.old = _c.st;
        var _x = _c.rx;
        var _y = _c.ry;
        if (_was == -1)
        {
            audio_play_sound(snd_cd_alarm, 1, false, 0.7);
        }
        if (_c.st == 1)
        {
            audio_play_sound(snd_cd_impact, 1, false, 0.8);
            global.fx_shake(16, 0.6);
            mp_say("CADENCE BROKE OUT! GRAB HER INSTRUMENTS");
            with (obj_skeld_fx)
            {
                burst(_x, _y, 60, 14474460, 420);
            }
        }
        if (_c.st == 0 && _was >= 2)
        {
            mp_say("CADENCE IS BACK IN HER CLOCK");
            with (obj_skeld_fx)
            {
                burst(_x, _y, 30, 14474460, 260);
            }
        }
    }
    // a new instrument
    if (array_length(_c.ins) > 0)
    {
        var _last = _c.ins[array_length(_c.ins) - 1];
        if (_last[0] > _c.near)
        {
            _c.near = _last[0];
            audio_play_sound(snd_cd_ins, 1, false, clamp(1.2 - (point_distance(_p.x, _p.y, _last[2], _last[3]) / 900), 0.2, 0.9));
        }
    }
    if (!global.mp_down && !_p.in_vent && _p.player_health > 0)
    {
        for (var i = array_length(_c.ins) - 1; i >= 0; i--)
        {
            var _i = _c.ins[i];
            if (array_contains(mp_cd_got, _i[0]) || point_distance(_p.x, _p.y, _i[2], _i[3]) > 26)
            {
                continue;
            }
            array_push(mp_cd_got, _i[0]);
            audio_play_sound((_i[1] == 0) ? snd_cd_harpget : snd_cd_violinget, 1, false, 0.8);
            var _x = _i[2];
            var _y = _i[3];
            with (obj_skeld_fx)
            {
                burst(_x, _y, 24, 16777215, 260);
            }
            if (mp_host)
            {
                mp_cd_take(_i[0]);
            }
            else
            {
                mp_send(mp_sock, { t: "ct", n: _i[0] });
            }
        }
        if (_c.st == 2 && point_distance(_p.x, _p.y, _c.rx, _c.ry) < 36 && mp_hit2("CADENCE"))
        {
            if (mp_host)
            {
                mp_cd_rest();
            }
            else
            {
                mp_send(mp_sock, { t: "ch" });
            }
        }
    }
};

// the sounds keep going without the object, so this looks after them
mp_cd_tick = function()
{
    if (!instance_exists(obj_mp_cadence))
    {
        mp_cd = undefined;
    }
    if (mp_cd == undefined || !mp_going())
    {
        mp_cd_quiet();
        exit;
    }
    var _c = mp_cd;
    var _p = obj_player;
    var _d = point_distance(_p.x, _p.y, _c.rx, _c.ry);
    var _full = clamp(_c.t / mp_cd_top(), 0, 1);
    var _lv = (_full > 0.75) ? snd_cd_lv1 : ((_full > 0.5) ? snd_cd_lv2 : ((_full > 0.25) ? snd_cd_lv3 : snd_cd_lv4));
    var _loud = lerp(0.75, 0.1, clamp(_d / 700, 0, 1));
    mp_cd_loop(0, (_c.st == 0) ? _lv : -1, _loud);
    mp_cd_loop(1, (_c.st >= 2) ? snd_cd_chase : -1, lerp(0.85, 0.35, clamp(_d / 800, 0, 1)));
    var _far = [9999, 9999];
    for (var i = 0; i < array_length(_c.ins); i++)
    {
        var _i = _c.ins[i];
        if (!array_contains(mp_cd_got, _i[0]))
        {
            _far[_i[1]] = min(_far[_i[1]], point_distance(_p.x, _p.y, _i[2], _i[3]));
        }
    }
    mp_cd_loop(2, (_far[0] < 320) ? snd_cd_harp : -1, 0.6 * (1 - clamp(_far[0] / 320, 0, 1)));
    mp_cd_loop(3, (_far[1] < 320) ? snd_cd_violin : -1, 0.6 * (1 - clamp(_far[1] / 320, 0, 1)));
};

// one picture per piece, and only the pieces u can see
mp_cd_chain = function(arg0, arg1, arg2, arg3)
{
    var _cam = global.game_camera;
    var _l = camera_get_view_x(_cam) - 60;
    var _t = camera_get_view_y(_cam) - 60;
    var _r = _l + camera_get_view_width(_cam) + 120;
    var _b = _t + camera_get_view_height(_cam) + 120;
    if (max(arg0, arg2) < _l || min(arg0, arg2) > _r || (max(arg1, arg3) + 40) < _t || (min(arg1, arg3) - 40) > _b)
    {
        exit;
    }
    var _long = point_distance(arg0, arg1, arg2, arg3);
    var _n = max(1, round(_long / 44));
    var _sag = min(24, _long * 0.06) * (1 + (0.18 * sin((current_time / 700) + arg2)));
    var _zap = global.potato ? 0 : floor(current_time / 90);
    var _x = arg0;
    var _y = arg1;
    for (var i = 1; i <= _n; i++)
    {
        var _k = i / _n;
        var _nx = lerp(arg0, arg2, _k);
        var _ny = lerp(arg1, arg3, _k) + (sin(_k * pi) * _sag);
        if (max(_x, _nx) > _l && min(_x, _nx) < _r && max(_y, _ny) > _t && min(_y, _ny) < _b)
        {
            draw_sprite_ext(spr_mp_chain, (((_zap + (i * 3)) % 4) * 3) + ((i - 1) % 3), _x, _y, (point_distance(_x, _y, _nx, _ny) / 88) + 0.012, 0.5, point_direction(_x, _y, _nx, _ny), c_white, 1);
        }
        _x = _nx;
        _y = _ny;
    }
};

global.mp_cadence_draw = function(arg0)
{
    if (mp_cd == undefined)
    {
        exit;
    }
    var _c = mp_cd;
    var _x = _c.rx;
    var _y = _c.ry;
    gpu_set_tex_filter(true);
    for (var i = 0; i < array_length(_c.ins); i++)
    {
        if (!array_contains(mp_cd_got, _c.ins[i][0]))
        {
            mp_cd_chain(_x, _y, _c.ins[i][2], _c.ins[i][3]);
        }
    }
    gpu_set_tex_filter(true);
    for (var i = 0; i < array_length(_c.ins); i++)
    {
        var _i = _c.ins[i];
        if (!array_contains(mp_cd_got, _i[0]))
        {
            var _bob = sin((current_time / 300) + _i[0]) * 3;
            draw_set_alpha(0.3 + (0.12 * sin(current_time / 160)));
            draw_circle_color(_i[2], _i[3], 26, #C8BEFF, #3C286E, false);
            draw_set_alpha(1);
            draw_sprite_ext(spr_mp_instr, 1 - _i[1], _i[2], _i[3] + _bob, 0.36, 0.36, sin((current_time / 420) + _i[0]) * 8, c_white, 1);
        }
    }
    if (_c.st == 0)
    {
        draw_sprite_ext(spr_mp_cadence, floor(_c.clock * 1.4) % 12, _x, _y, 0.46, 0.46, 0, c_white, 1);
    }
    else
    {
        for (var i = 0; i < 9; i++)
        {
            var _d = (i * 40) + (current_time / 14);
            var _r = 26 + (7 * sin((current_time / 170) + (i * 2)));
            draw_set_alpha(0.5);
            draw_circle_color(_x + lengthdir_x(_r, _d), _y + lengthdir_y(_r, _d), 17, c_black, c_black, false);
        }
        draw_set_alpha(1);
        if (_c.st == 1)
        {
            draw_circle_color(_x, _y, 34, c_black, c_black, false);
            draw_sprite_ext(spr_mp_cadopen, clamp(floor((_c.at / 0.95) * 10), 0, 9), _x + random_range(-2, 2), _y + random_range(-2, 2), 0.36, 0.36, 0, c_white, 1);
        }
        else
        {
            draw_sprite_ext(spr_mp_cadmad, floor(current_time / 100) % 24, _x, _y, 0.52, 0.52, 0, (_c.st == 3) ? #A0A0AA : c_white, 1);
        }
    }
    gpu_set_tex_filter(false);
};

mp_cd_hud = function(arg0, arg1)
{
    if (mp_cd == undefined || !mp_going() || global.mp_down)
    {
        exit;
    }
    var _n = array_length(mp_cd.ins);
    draw_set_halign(fa_center);
    // no countdown: nobody knows how much time is left
    if (mp_cd.st > 0)
    {
        menu_text(arg0 / 2, 98, "CADENCE IS OUT! GRAB " + string(max(1, (_n - mp_cd_many()) + 1)) + " INSTRUMENT" + ((_n > mp_cd_many()) ? "S" : ""), 24 + (2 * sin(current_time / 90)), 5921535);
    }
    // the closest one
    var _best = undefined;
    var _far = 99999;
    for (var i = 0; i < _n; i++)
    {
        var _d = point_distance(obj_player.x, obj_player.y, mp_cd.ins[i][2], mp_cd.ins[i][3]);
        if (_d < _far)
        {
            _far = _d;
            _best = mp_cd.ins[i];
        }
    }
    if (_best != undefined && _far > 150)
    {
        var _dir = point_direction(obj_player.x, obj_player.y, _best[2], _best[3]);
        var _x = (arg0 / 2) + lengthdir_x(210, _dir);
        var _y = (arg1 / 2) + lengthdir_y(210, _dir);
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_mp_instr, 1 - _best[1], _x, _y, 0.42, 0.42, 0, c_white, 0.9);
        gpu_set_tex_filter(false);
        draw_triangle_color(_x + lengthdir_x(52, _dir), _y + lengthdir_y(52, _dir), _x + lengthdir_x(34, _dir + 22), _y + lengthdir_y(34, _dir + 22), _x + lengthdir_x(34, _dir - 22), _y + lengthdir_y(34, _dir - 22), c_white, c_white, c_white, false);
    }
    draw_set_halign(fa_left);
};

// ================= SUBSPACE TRIPMINES =================
mp_tm = undefined;
mp_tm_done = -1;
mp_tm_fx = undefined;
mp_tm_booms = [];

mp_tm_tell = function()
{
    mp_all({ t: "tm", r: mp_tm.r, a: mp_tm.a });
};

mp_tm_place = function()
{
    var _can = [];
    with (obj_amogu)
    {
        if (!collected && variable_instance_exists(id, "mp_id"))
        {
            var _ok = true;
            for (var i = 0; i < array_length(other.mp_list); i++)
            {
                var _p = other.mp_list[i];
                if (_p.ok && _p.seen && point_distance(x, y, _p.px, _p.py) < 150)
                {
                    _ok = false;
                }
            }
            if (_ok)
            {
                array_push(_can, [mp_id, round(x), round(float_origin)]);
            }
        }
    }
    _can = array_shuffle(_can);
    // only 1 to 3 in a round
    var _n = min(array_length(_can), irandom_range(1, 2) + (mp_have[72] > 1));
    var _a = [];
    for (var i = 0; i < _n; i++)
    {
        array_push(_a, [i, _can[i][1], _can[i][2]]);
        // the mine is there instead of the amogu
        mp_host_take(_can[i][0], -1, true);
    }
    mp_tm = { r: mp_round, a: _a, clock: 4.6, tell: 0 };
    mp_tm_tell();
};

mp_tm_boom = function(arg0, arg1)
{
    if (mp_tm == undefined)
    {
        exit;
    }
    for (var i = 0; i < array_length(mp_tm.a); i++)
    {
        var _a = mp_tm.a[i];
        if (_a[0] != arg0)
        {
            continue;
        }
        array_delete(mp_tm.a, i, 1);
        array_push(mp_tm_booms, [_a[1], _a[2], 0]);
        var _d = point_distance(obj_player.x, obj_player.y, _a[1], _a[2]);
        audio_sound_pitch(audio_play_sound(snd_rb_stun, 1, false, clamp(1.2 - (_d / 700), 0.1, 1)), 0.55);
        if (_d < 600)
        {
            global.fx_shake(20, 0.45);
        }
        if (arg1 == mp_me)
        {
            mp_tm_fx = { t: 0, long: 7, big: 1 };
            mp_hit2("SUBSPACE TRIPMINE");
        }
        else if (!global.mp_down && _d < 130)
        {
            mp_tm_fx = { t: 0, long: 3.5, big: 0.6 };
            mp_hit("SUBSPACE TRIPMINE");
        }
        exit;
    }
};

mp_tm_tick = function(arg0)
{
    for (var i = array_length(mp_tm_booms) - 1; i >= 0; i--)
    {
        mp_tm_booms[i][2] += arg0;
        if (mp_tm_booms[i][2] > 0.6)
        {
            array_delete(mp_tm_booms, i, 1);
        }
    }
    if (mp_tm_fx != undefined)
    {
        mp_tm_fx.t += arg0;
        if (mp_tm_fx.t > mp_tm_fx.long)
        {
            mp_tm_fx = undefined;
        }
    }
    if (!mp_going())
    {
        exit;
    }
    if (mp_host && mp_have[72] > 0 && global.mp_sp < 0 && mp_tm_done != mp_round && global.amongu > 20)
    {
        mp_tm_done = mp_round;
        mp_tm_place();
    }
    if (mp_tm == undefined || mp_tm.r != mp_round)
    {
        exit;
    }
    mp_tm.clock += arg0;
    if (mp_host)
    {
        // again and again, for the ones who join late
        mp_tm.tell += arg0;
        if (mp_tm.tell > 4)
        {
            mp_tm.tell = 0;
            mp_tm_tell();
        }
    }
    var _p = obj_player;
    if (global.mp_down || _p.in_vent || _p.player_health <= 0 || _p.damage_cooldown > 0)
    {
        exit;
    }
    for (var i = 0; i < array_length(mp_tm.a); i++)
    {
        if (point_distance(_p.x, _p.y, mp_tm.a[i][1], mp_tm.a[i][2]) < 14)
        {
            var _n = mp_tm.a[i][0];
            if (mp_host)
            {
                mp_all({ t: "tx", i: _n, p: mp_me });
            }
            else
            {
                mp_send(mp_sock, { t: "ts", i: _n });
            }
            mp_tm_boom(_n, mp_me);
            exit;
        }
    }
};

mp_tm_draw = function()
{
    for (var i = 0; i < array_length(mp_tm_booms); i++)
    {
        var _b = mp_tm_booms[i];
        var _k = _b[2] / 0.6;
        draw_set_alpha((1 - _k) * 0.85);
        draw_circle_color(_b[0], _b[1], 130 * (1 - sqr(1 - _k)), #F05AFF, #A000FF, false);
        draw_set_alpha(1);
    }
    if (mp_tm == undefined || mp_tm.r != mp_round || !global.mp_on)
    {
        exit;
    }
    // 5 seconds hidden, 1 second there
    var _t = mp_tm.clock % 6;
    var _a = (_t < 5) ? 0 : min(1, min(_t - 5, 6 - _t) * 7);
    if (_a <= 0)
    {
        exit;
    }
    for (var i = 0; i < array_length(mp_tm.a); i++)
    {
        var _x = mp_tm.a[i][1];
        var _y = mp_tm.a[i][2];
        draw_set_alpha(_a * 0.35);
        draw_circle_color(_x, _y - 3, 17 + (2 * sin(current_time / 60)), #F05AFF, #7800C8, false);
        draw_set_alpha(_a);
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_mp_mine, 0, _x, _y - 4 + (1.5 * sin((current_time / 250) + i)), 0.2, 0.2, 0, c_white, _a);
        gpu_set_tex_filter(false);
    }
    draw_set_alpha(1);
};

mp_tm_screen = function(arg0, arg1)
{
    if (mp_tm_fx == undefined)
    {
        exit;
    }
    var _f = mp_tm_fx;
    // everything u see turns purple for a while
    var _s = _f.big * clamp((_f.long - _f.t) / 1.5, 0, 1);
    var _c = merge_color(c_white, #B43CFF, _s);
    gpu_set_blendmode_ext(bm_dest_color, bm_zero);
    draw_set_alpha(1);
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, _c, _c, _c, _c, false);
    gpu_set_blendmode(bm_normal);
    // the picture hits hard first, then only a bit of it stays
    var _a = _s * max(0.22, 0.9 * lerp(0.6, 1, global.flash_power) * clamp(1 - ((_f.t - 0.35) / 0.9), 0, 1));
    var _z = 60 + (min(1, _f.t / 2) * 200);
    gpu_set_tex_filter(true);
    draw_sprite_stretched_ext(spr_mp_subspace, 0, -_z, -_z, arg0 + (_z * 2), arg1 + (_z * 2), c_white, _a);
    gpu_set_tex_filter(false);
};

// ================= EMERGENCY MEETING =================
mp_meet_wait = 70;
mp_meet_rooms = ["electrical", "medbay", "admin", "storage", "weapons", "navigation", "the cafeteria"];
mp_meet_slips = ["i vented", "i vented by accident", "the vents are so comfy today", "i only killed like 1 guy", "my kill cooldown is- i mean hi", "how do i fake a task again", "i turned the lights off for fun", "nobody saw me do it right", "they were alive when i left. mostly", "why did u report MY body"];
mp_meet_talk = ["im not it!", "where was the body", "i was doing wires", "skip?", "maybe %?", "% is kinda sus", "i was swiping my card for 5 minutes", "can we hurry i have tasks", "idk i was in %2", "who called this", "% was following me", "i did the trash", "its always %"];

mp_meet_make = function()
{
    var _all = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
    _all = array_shuffle(_all);
    var _c = [];
    for (var i = 0; i < 5; i++)
    {
        _c[i] = _all[i];
    }
    // 0 is the bad one here, the order gets mixed at the end
    var _n = [];
    for (var i = 0; i < 5; i++)
    {
        _n[i] = skin_colors[_c[i]][0];
    }
    var _rooms = array_shuffle(variable_clone(mp_meet_rooms));
    var _l = [];
    var _kind = (mp_round < 8 && irandom(2) > 0) ? 0 : irandom(3);
    switch (_kind)
    {
        case 0:
            // they say something they shouldnt
            var _talk = array_shuffle(variable_clone(mp_meet_talk));
            for (var i = 1; i < 5; i++)
            {
                var _t = string_replace(_talk[i], "%2", _rooms[i]);
                _t = string_replace(_t, "%", _n[(i % 4) + 1]);
                array_push(_l, [i, _t]);
            }
            array_push(_l, [0, mp_meet_slips[irandom(array_length(mp_meet_slips) - 1)]]);
            _l = array_shuffle(_l);
            break;
        case 1:
            // a lie, and somebody saw where they really were
            _l = [[0, "i was with " + _n[1] + " in " + _rooms[0]], [1, "what? i was alone in " + _rooms[1]], [2, "yeah " + _n[1] + " was in " + _rooms[1] + ", i saw it"], [3, "i did tasks with " + _n[4]], [4, "yep " + _n[3] + " was with me"]];
            break;
        case 2:
            // everybody is safe, except one
            _l = array_shuffle([[1, _n[2] + " is safe, i saw the scan"], [2, _n[3] + " was with me all round"], [3, _n[4] + " is clear, we did the trash"], [4, "it cant be " + _n[1] + ", we were in " + _rooms[0]], [0, "its " + _n[1 + irandom(3)] + ". trust me"]]);
            break;
        case 3:
            var _k = irandom(1);
            _l = [[1, "i saw " + _n[0] + " go in a vent!!"], [0, "no " + _n[1] + " vented, not me"], [2, (_k == 0) ? (_n[1] + " was with me the whole time") : ("i saw " + _n[0] + " vent too")], [3, "i was in " + _rooms[1] + ", saw nothing"], [4, "same, i was with " + _n[3]]];
            break;
    }
    var _mix = array_shuffle([0, 1, 2, 3, 4]);
    var _who = [];
    for (var i = 0; i < 5; i++)
    {
        _who[_mix[i]] = _c[i];
    }
    for (var i = 0; i < array_length(_l); i++)
    {
        _l[i][0] = _mix[_l[i][0]];
    }
    return { t: "mb", c: _who, l: _l, b: _mix[0] };
};

mp_meet_begin = function(arg0)
{
    if (mp_meet != undefined || !instance_exists(obj_player) || room != Skeld || mp_vote != undefined || global.mp_arena || !is_array(arg0.c) || !is_array(arg0.l) || array_length(arg0.c) < 5)
    {
        exit;
    }
    var _l = [];
    for (var i = 0; i < min(6, array_length(arg0.l)); i++)
    {
        array_push(_l, [floor(mp_num(arg0.l[i][0], 0, 0, 4)), string_copy(string(arg0.l[i][1]), 1, 60)]);
    }
    var _c = [];
    for (var i = 0; i < 5; i++)
    {
        _c[i] = floor(mp_num(arg0.c[i], 0, 0, 17));
    }
    mp_meet =
    {
        time: 0,
        c: _c,
        l: _l,
        bad: floor(mp_num(arg0.b, 0, 0, 4)),
        my: -1,
        at: 0,
        said: 0,
        done: -1,
        long: 1.6 + (array_length(_l) * 0.8) + global.by_mode(11, 8, 6),
        votes: [],
        sel: -1,
        lucky: false,
        right: false
    };
    global.mp_halt = true;
    mp_esc = false;
    mp_short = undefined;
    obj_player.cutscene_frozen = true;
    audio_play_sound(snd_warning, 1, false);
    audio_sound_pitch(audio_play_sound(snd_wall, 1, false), 0.7);
    global.fx_shake(14, 0.4);
};

mp_meet_stop = function()
{
    if (mp_meet == undefined)
    {
        exit;
    }
    mp_meet = undefined;
    global.mp_halt = false;
    mp_meet_wait = random_range(95, 150);
    if (instance_exists(obj_player) && room == Skeld)
    {
        obj_player.cutscene_frozen = false;
    }
};

mp_meet_done = function()
{
    if (mp_meet == undefined || mp_meet.done >= 0)
    {
        exit;
    }
    mp_meet.done = 0;
    mp_meet.right = mp_meet.my == mp_meet.bad;
    mp_meet.lucky = mp_meet.my == 5 && random(1) < 0.5;
    if (global.mp_down)
    {
        exit;
    }
    mp_st_add(mp_meet.right ? "found" : "fooled", 1);
    if (mp_meet.right || mp_meet.lucky)
    {
        audio_play_sound(snd_ding, 1, false);
    }
    else
    {
        audio_play_sound(snd_DUMBASS, 1, false, 0.5);
        mp_ow("THE IMPOSTER");
    }
};

// where everything on the tablet is: x, y of the screen, and one card
mp_meet_row = function(arg0, arg1, arg2)
{
    var _sx = (arg1 / 2) - 501;
    if (arg0 == 5)
    {
        return [_sx + 18, 632, 176, 40];
    }
    return [_sx + 16, 136 + (arg0 * 97), 400, 86];
};

mp_meet_vote = function(arg0)
{
    mp_meet.my = arg0;
    blip(snd_sword, 1.2);
    if (mp_host)
    {
        array_push(mp_meet.votes, mp_me);
    }
    else
    {
        mp_send(mp_sock, { t: "mv" });
    }
};

mp_meet_tick = function(arg0)
{
    if (mp_meet == undefined)
    {
        global.mp_halt = false;
        if (mp_host && mp_going() && mp_round >= 3 && global.mp_sp != 1)
        {
            mp_meet_wait -= (arg0 * mp_opt_ev());
            // not in the last seconds of a round, and not on top of something else
            if (mp_meet_wait <= 0 && mp_short == undefined && !instance_exists(mp_mini) && global.amongu > 12)
            {
                var _m = mp_meet_make();
                mp_all(_m);
                mp_meet_begin(_m);
            }
        }
        exit;
    }
    var _t = mp_meet;
    _t.time += arg0;
    if (mp_over || mp_vote != undefined || global.mp_arena || !instance_exists(obj_player))
    {
        mp_meet_stop();
        exit;
    }
    with (obj_player)
    {
        cutscene_frozen = true;
        if (other.mp_meet.done < 0)
        {
            damage_cooldown = max(damage_cooldown, 0.3);
        }
    }
    if (_t.done >= 0)
    {
        _t.done += arg0;
        if (_t.done > 2.4)
        {
            mp_meet_stop();
            if (!global.mp_down)
            {
                global.mp_field_go(obj_player, 1.5);
            }
        }
        exit;
    }
    var _say = clamp(floor((_t.time - 1.6) / 0.8) + 1, 0, array_length(_t.l));
    if (_say > _t.said)
    {
        _t.said = _say;
        blip(snd_menuclick, random_range(1.2, 1.6));
    }
    if (_t.time > 1.6 && _t.my == -1 && !global.mp_down && !mp_esc)
    {
        var _gw = display_get_gui_width();
        for (var i = 0; i < 6; i++)
        {
            var _r = mp_meet_row(i, _gw, 0);
            var _on = global.mouse_gx() > _r[0] && global.mouse_gx() < (_r[0] + _r[2]) && global.mouse_gy() > _r[1] && global.mouse_gy() < (_r[1] + _r[3]);
            if (_on && (global.mouse_gx() != mp_mx || global.mouse_gy() != mp_my))
            {
                _t.at = i;
            }
            if (i < 5 && (keyboard_check_pressed(ord("1") + i) || keyboard_check_pressed(vk_numpad1 + i)))
            {
                _t.at = i;
                mp_meet_vote(i);
                break;
            }
            if (_on && global.click(1))
            {
                _t.at = i;
                if (_t.sel != i)
                {
                    // first pick, then the green check (or the same card again)
                    _t.sel = i;
                    blip(snd_menuclick, 1.2);
                }
                else if (i < 5 && global.mouse_gx() > (_r[0] + 336))
                {
                    _t.sel = -1;
                    blip(snd_menuclick, 0.8);
                }
                else
                {
                    mp_meet_vote(i);
                }
                break;
            }
        }
        mp_mx = global.mouse_gx();
        mp_my = global.mouse_gy();
        if (_t.my == -1)
        {
            if (global.tap(38) || global.tap(87))
            {
                _t.at = (_t.at + 5) % 6;
                blip(snd_menuclick, 1);
            }
            if (global.tap(40) || global.tap(83))
            {
                _t.at = (_t.at + 1) % 6;
                blip(snd_menuclick, 1);
            }
            if (global.tap(13) || global.tap(32))
            {
                mp_meet_vote(_t.at);
            }
        }
    }
    if (mp_host)
    {
        var _need = 0;
        var _have = 0;
        for (var i = 0; i < array_length(mp_list); i++)
        {
            var _p = mp_list[i];
            if (_p.ok && !_p.wait && (_p.flags & 2) == 0)
            {
                _need++;
                _have += (array_contains(_t.votes, _p.pid) ? 1 : 0);
            }
        }
        if (_t.time >= _t.long || (_need > 0 && _have >= _need))
        {
            mp_all({ t: "me" });
            mp_meet_done();
        }
    }
    else if (_t.time > (_t.long + 2.5))
    {
        // the host went away
        mp_meet_done();
    }
};

mp_meet_draw = function(arg0, arg1)
{
    if (mp_meet == undefined || mp_esc)
    {
        exit;
    }
    var _t = mp_meet;
    draw_set_font(fnt_pink);
    draw_set_valign(fa_middle);
    draw_set_halign(fa_center);
    var _in = clamp(_t.time / 0.16, 0, 1);
    draw_set_alpha(0.6 * _in);
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    var _call = _t.c[_t.l[0][0]];
    if (_t.time < 1.6)
    {
        // somebody hits the button
        var _open = _in * clamp((1.6 - _t.time) / 0.12, 0, 1);
        var _s = arg0 / 1366;
        var _kx = (arg0 + 120) / 943;
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_mp_emback, 0, arg0 / 2, arg1 / 2, _kx, 1.5 * _open, 0, c_white, 1);
        if (_open > 0.9)
        {
            var _jump = sqr(max(0, 1 - ((_t.time - 0.14) / 0.16)));
            var _sh = max(0, 0.5 - _t.time) * 14;
            var _ox = (arg0 / 2) - 683 + random_range(-_sh, _sh);
            var _oy = (arg1 / 2) - 384 + random_range(-_sh, _sh);
            // once everything has landed it keeps sliding, very slowly
            var _slow = max(0, _t.time - 0.3);
            var _bx = _ox - (240 * _jump) + (13 * _slow);
            var _c = skin_colors[_call];
            var _cols = [c_white, _c[1], _c[2], #95CADC];
            for (var i = 0; i < 4; i++)
            {
                draw_sprite_ext(spr_mp_embody, i, _bx + 500, _oy + 92, 0.86, 0.86, 0, _cols[i], 1);
            }
            draw_sprite_ext(spr_mp_emtable, 0, _bx + 480, _oy + 176, 0.86, 0.86, 0, c_white, 1);
            for (var i = 0; i < 3; i++)
            {
                draw_sprite_ext(spr_mp_emhand, i, _bx + 660, _oy + 206 - (70 * _jump), 0.86, 0.86, 0, _cols[i], 1);
            }
            var _big = 1.55 + (1.2 * _jump) + (0.025 * _slow);
            draw_sprite_ext(spr_mp_emword, 0, _ox + 683 - (13 * _slow), _oy + 478, _big, _big, 0, c_white, 1);
        }
        gpu_set_tex_filter(false);
        draw_set_halign(fa_left);
        exit;
    }
    // the tablet slides in from below
    var _up = 1 - clamp((_t.time - 1.6) / 0.2, 0, 1);
    var _old = matrix_get(matrix_world);
    matrix_set(matrix_world, matrix_multiply(matrix_build(0, 780 * _up * _up, 0, 0, 0, 0, 1, 1, 1), _old));
    var _sx = (arg0 / 2) - 501;
    gpu_set_tex_filter(true);
    draw_sprite_ext(spr_mp_tablet, 0, (arg0 / 2) - 548, 12, 1.28, 1.28, 0, c_white, 1);
    gpu_set_tex_filter(false);
    mp_meet_text((arg0 / 2) - 32, 92, "Who Is The Imposter?", 48);
    var _left = max(0, _t.long - _t.time);
    var _open = _t.my == -1 && _t.done < 0 && !global.mp_down;
    for (var i = 0; i < 5; i++)
    {
        var _r = mp_meet_row(i, arg0, arg1);
        var _bad = _t.done >= 0 && i == _t.bad;
        var _on = (_open && _t.at == i) || _t.my == i || _bad;
        var _grey = _t.done >= 0 && i != _t.bad;
        draw_roundrect_color_ext(_r[0] + 3, _r[1] + 4, _r[0] + _r[2] + 3, _r[1] + _r[3] + 4, 12, 12, #6E8296, #6E8296, false);
        if (_on)
        {
            var _line = _bad ? #E62832 : ((_t.my == i) ? #28A046 : #2878DC);
            draw_roundrect_color_ext(_r[0] - 4, _r[1] - 4, _r[0] + _r[2] + 4, _r[1] + _r[3] + 4, 16, 16, _line, _line, false);
        }
        var _fill = _bad ? #FFD2D2 : (_grey ? #A0AAB4 : #EDF4FD);
        draw_roundrect_color_ext(_r[0], _r[1], _r[0] + _r[2], _r[1] + _r[3], 12, 12, _fill, _fill, false);
        mp_head(_r[0] + 54, _r[1] + 45, _t.c[i], 1.5, 0, 1, _grey ? 0.6 : 1);
        gpu_set_tex_filter(true);
        if (_bad)
        {
            draw_sprite_ext(spr_mp_vdead, 0, _r[0] + 54, _r[1] + 45, 1.3, 1.3, 0, c_white, 1);
        }
        // the crewmates vote too
        if (_t.time > (1.6 + ((_t.long - 1.6) * (0.4 + (0.11 * ((i * 3) % 5))))))
        {
            draw_sprite_ext(spr_mp_vvoted, 0, _r[0] + 8, _r[1] + 12, 1.1, 1.1, 0, c_white, 1);
        }
        draw_set_halign(fa_left);
        mp_meet_text(_r[0] + 108, _r[1] + 32, skin_colors[_t.c[i]][0], 28);
        if (_t.my == i)
        {
            mp_chat_line(_r[0] + 110, _r[1] + 50, "UR VOTE", 18, #1E8232);
        }
        else if (_open && !global.mp_phone && !global.mp_pad_on)
        {
            mp_chat_line(_r[0] + 110, _r[1] + 50, "press " + string(i + 1), 16, #78879B);
        }
        gpu_set_tex_filter(true);
        if (_open && _t.sel == i)
        {
            draw_sprite_ext(spr_mp_vyes, 0, _r[0] + 306, _r[1] + 43, 1.25, 1.25, 0, c_white, 1);
            draw_sprite_ext(spr_mp_vno, 0, _r[0] + 364, _r[1] + 43, 1, 1, 0, c_white, 1);
        }
        else if (_t.c[i] == _call)
        {
            draw_sprite_ext(spr_mp_vhorn, 0, _r[0] + 356, _r[1] + 44, 1, 1, 0, c_white, 0.75);
        }
        gpu_set_tex_filter(false);
        draw_set_halign(fa_center);
    }
    // what they say
    var _cx = _sx + 440;
    draw_roundrect_color_ext(_cx, 130, _cx + 480, 618, 14, 14, #465564, #465564, false);
    draw_roundrect_color_ext(_cx + 3, 133, _cx + 477, 615, 12, 12, #6C7886, #6C7886, false);
    draw_set_halign(fa_left);
    for (var i = 0; i < _t.said; i++)
    {
        var _l = _t.l[i];
        var _new = clamp((_t.time - 1.6 - (i * 0.8)) / 0.12, 0, 1);
        var _x = _cx + 12 - ((1 - _new) * 40);
        var _y = 138 + (i * 80);
        gpu_set_tex_filter(true);
        draw_sprite_stretched_ext(spr_mp_say, 0, _x, _y, 456, 74, #EDF4FD, _new);
        mp_head(_x + 38, _y + 37, _t.c[_l[0]], 1.05, 0, 1, _new);
        draw_set_valign(fa_middle);
        mp_meet_text(_x + 78, _y + 18, skin_colors[_t.c[_l[0]]][0], 19);
        // long lines get a second one
        draw_set_valign(fa_top);
        draw_set_color(#232D32);
        var _k = 19 / string_height("A");
        var _w = 370;
        if ((string_height_ext(_l[1], string_height("A"), _w / _k) * _k) > 42)
        {
            _k = 15 / string_height("A");
        }
        draw_text_ext_transformed(_x + 78, _y + 31, _l[1], string_height("A"), _w / _k, _k, _k, 0);
        draw_set_valign(fa_middle);
    }
    gpu_set_tex_filter(false);
    draw_set_color(c_white);
    // the bottom of the tablet
    var _r = mp_meet_row(5, arg0, arg1);
    var _hot = (_open && _t.at == 5) || _t.my == 5;
    gpu_set_tex_filter(true);
    draw_sprite_ext(spr_mp_vskip, 0, _r[0] + 88, _r[1] + 20, _hot ? 1.7 : 1.6, _hot ? 1.7 : 1.6, 0, _open ? c_white : #A0A0AA, 1);
    if (_t.my == 5)
    {
        draw_sprite_ext(spr_mp_vskipped, 0, _r[0] + 226, _r[1] + 20, 1.1, 1.1, 0, c_white, 1);
    }
    gpu_set_tex_filter(false);
    draw_set_halign(fa_left);
    if (_open)
    {
        mp_meet_text(_r[0] + 196, _r[1] + 20, (_t.sel == 5) ? "press it again" : "50/50 he gets u", 20);
    }
    draw_set_halign(fa_right);
    if (_t.done < 0)
    {
        mp_meet_text(_sx + 920, _r[1] + 20, global.mp_down ? "U Are Ded, No Voting" : ((_t.my != -1) ? "Waiting For The Others" : ("Voting Ends In: " + string(ceil(_left)) + "s")), 27, (_open && _left < 4) ? #FF5A5A : c_white);
    }
    matrix_set(matrix_world, _old);
    draw_set_halign(fa_center);
    if (_t.done >= 0)
    {
        var _z = 1 + sqr(max(0, 1 - (_t.done / 0.2)));
        slab(-80, (arg1 * 0.5) - 75, arg0 + 80, (arg1 * 0.5) + 75, 20, 1315860, 1315860);
        menu_text(arg0 / 2, (arg1 * 0.5) - 20, string_upper(skin_colors[_t.c[_t.bad]][0]) + " WAS THE IMPOSTER", 58 * _z, 16777215);
        var _word = _t.right ? "U GOT IT" : ((_t.my == -1) ? "TOO SLOW" : ((_t.my == 5) ? (_t.lucky ? "U SKIPPED AND GOT LUCKY" : "U SKIPPED AND HE GOT U") : "WRONG ONE LOL"));
        menu_text(arg0 / 2, (arg1 * 0.5) + 38, global.mp_down ? "" : _word, 32, (_t.right || _t.lucky) ? 8453970 : 5921535);
    }
    draw_set_halign(fa_left);
};

// white letters with a dark rim, like in among us
mp_meet_text = function(arg0, arg1, arg2, arg3, arg4 = c_white)
{
    var _k = arg3 / string_height("A");
    var _o = max(1.4, arg3 * 0.06);
    draw_set_color(#232D32);
    for (var j = 0; j < 8; j++)
    {
        draw_text_transformed(arg0 + lengthdir_x(_o, j * 45), arg1 + lengthdir_y(_o, j * 45), arg2, _k, _k, 0);
    }
    draw_set_color(arg4);
    draw_text_transformed(arg0, arg1, arg2, _k, _k, 0);
    draw_set_color(c_white);
};

// ================= PUT IT ALL IN =================
mp_new_trail = mp_trail_tick;
mp_trail_tick = function(arg0)
{
    if (mp_meet == undefined)
    {
        mp_new_trail(arg0);
    }
};

mp_new_foes = mp_foes_tick;
mp_foes_tick = function(arg0)
{
    mp_meet_tick(arg0);
    mp_cd_tick();
    mp_tm_tick(arg0);
    if (mp_meet == undefined)
    {
        mp_new_foes(arg0);
    }
};

mp_new_fdraw = mp_foes_draw;
mp_foes_draw = function(arg0, arg1)
{
    mp_new_fdraw(arg0, arg1);
    mp_cd_hud(arg0, arg1);
};

mp_new_world = mp_world_draw;
mp_world_draw = function()
{
    mp_tm_draw();
    mp_new_world();
};

mp_new_vdraw = mp_vote_draw;
mp_vote_draw = function(arg0, arg1)
{
    mp_tm_screen(arg0, arg1);
    mp_meet_draw(arg0, arg1);
    mp_new_vdraw(arg0, arg1);
};

mp_new_freset = mp_more_reset;
mp_more_reset = function()
{
    mp_new_freset();
    mp_meet_stop();
    mp_cd_quiet();
    mp_cd = undefined;
    mp_tm = undefined;
    mp_tm_done = -1;
    mp_tm_fx = undefined;
    mp_tm_booms = [];
    mp_meet_wait = random_range(55, 85);
    mp_lent = 0;
};

// curse: every round starts somewhere else
mp_new_extras = mp_round_extras;
mp_round_extras = function()
{
    mp_new_extras();
    if (mp_have[73] <= 0 || global.mp_down)
    {
        exit;
    }
    var _s = global.mp_gooby_spot();
    obj_player.x = _s[0];
    obj_player.y = _s[1];
    with (obj_vents)
    {
        state = "out";
    }
    obj_player.in_vent = false;
    mp_look_at(_s[0], _s[1]);
    mp_trail_reset();
    global.mp_field_go(obj_player, 1.5);
    mp_say("RANDOM SPAWN");
};

mp_new_fromc = mp_from_client;
mp_from_client = function(arg0, arg1)
{
    if (is_struct(arg1) && variable_struct_exists(arg1, "t") && arg0.ok && global.mp_on)
    {
        switch (arg1.t)
        {
            case "ct":
                mp_cd_take(mp_num(arg1.n, -1, -1, 100000));
                exit;
            case "ch":
                mp_cd_rest();
                exit;
            case "mv":
                if (mp_meet != undefined && !array_contains(mp_meet.votes, arg0.pid))
                {
                    array_push(mp_meet.votes, arg0.pid);
                }
                exit;
            case "ts":
                var _i = floor(mp_num(arg1.i, -1, -1, 1000));
                mp_all({ t: "tx", i: _i, p: arg0.pid });
                mp_tm_boom(_i, arg0.pid);
                exit;
        }
    }
    mp_new_fromc(arg0, arg1);
};

mp_new_fromh = mp_from_host;
mp_from_host = function(arg0)
{
    if (is_struct(arg0) && variable_struct_exists(arg0, "t"))
    {
        switch (arg0.t)
        {
            case "st":
                if (global.mp_on && variable_struct_exists(arg0, "c") && instance_exists(obj_mp_cadence))
                {
                    mp_cd_read(arg0.c);
                }
                break;
            case "mb":
                if (global.mp_on && !mp_paused && !wipe_on)
                {
                    mp_meet_begin(arg0);
                }
                exit;
            case "me":
                mp_meet_done();
                exit;
            case "tm":
                if (global.mp_on && is_array(arg0.a))
                {
                    var _new = mp_tm == undefined || mp_tm.r != arg0.r;
                    var _a = [];
                    for (var i = 0; i < min(20, array_length(arg0.a)); i++)
                    {
                        array_push(_a, [mp_num(arg0.a[i][0], 0, 0, 1000), mp_num(arg0.a[i][1], 0, -500, 9000), mp_num(arg0.a[i][2], 0, -500, 9000)]);
                    }
                    mp_tm = { r: arg0.r, a: _a, clock: _new ? 4.6 : mp_tm.clock, tell: 0 };
                }
                exit;
            case "tx":
                if (global.mp_on && instance_exists(obj_player))
                {
                    mp_tm_boom(mp_num(arg0.i, -1, -1, 1000), arg0.p);
                }
                exit;
        }
    }
    mp_new_fromh(arg0);
};

// ================= LUIGIS STAR =================
mp_lent = 0;
mp_star_wait = 0;
mp_new_ab = mp_ab_tick;
mp_ab_tick = function(arg0)
{
    mp_new_ab((mp_meet == undefined) ? arg0 : 0);
    if (mp_meet != undefined || !instance_exists(obj_player))
    {
        exit;
    }
    var _p = obj_player;
    // touching luigi gives it to u too, until his runs out
    if (mp_who() != 1 && !global.mp_down && !global.mp_guns)
    {
        if (mp_lent == 0)
        {
            for (var i = 0; i < array_length(mp_list); i++)
            {
                var _l = mp_list[i];
                if (_l.pid != mp_me && _l.ok && _l.seen && _l.who == 1 && (_l.flags & 64) != 0 && (_l.flags & 3) == 0 && !_p.in_vent && point_distance(_p.x, _p.y, _l.px, _l.py) < 30)
                {
                    mp_lent = _l.pid;
                    mp_star = 0.4;
                    audio_play_sound(snd_m_grow, 1, false);
                    mp_say("STAR POWER FROM " + _l.name);
                    break;
                }
            }
        }
        else
        {
            var _l = mp_find(mp_lent);
            if (_l != undefined && (_l.flags & 64) != 0)
            {
                mp_star = 0.4;
            }
            else
            {
                mp_lent = 0;
            }
        }
    }
    else
    {
        mp_lent = 0;
    }
    mp_star_wait = max(0, mp_star_wait - arg0);
    if (mp_star <= 0 || mp_star_wait > 0 || global.mp_down)
    {
        exit;
    }
    // walk into a boss with the star
    var _did = false;
    if (room == BOSS)
    {
        with (obj_knight)
        {
            if (fight_active && point_distance(x, y, _p.x, _p.y) < 64)
            {
                hurt_knight(12, false, true);
                _did = true;
            }
        }
        mp_star_wait = _did ? 0.55 : 0;
    }
    else if (mp_b != undefined && mp_b.kind == 100 && mp_b.over < 0 && mp_b.st != 5 && point_distance(mp_b.rx, mp_b.ry, _p.x, _p.y) < 56)
    {
        mp_b_deal(0, true);
        mp_star_wait = 1.8;
        _did = true;
    }
    if (_did)
    {
        audio_sound_pitch(audio_play_sound(snd_hit2, 1, false), 1.3);
        global.fx_shake(12, 0.25);
        with (obj_skeld_fx)
        {
            burst(_p.x, _p.y, 20, 3985151, 320);
        }
    }
};

// ================= SETTINGS WHILE PLAYING =================
mp_set_open = function()
{
    mp_set_on = true;
    mp_esc = false;
    mode = "pause";
    resuming = false;
    settings_tab = 0;
    go_page("settings", 0);
    open_amount = 0;
    card = 1;
    panel_extra = 330;
    blip(snd_sword, 1.1);
};

mp_set_close = function()
{
    mp_set_on = false;
    if (mode == "pause")
    {
        mode = "off";
    }
    keyboard_clear(vk_escape);
    keyboard_clear(vk_enter);
    mouse_clear(mb_left);
};

mp_new_tick = mp_tick;
mp_tick = function()
{
    if (mp_set_on && (page != "settings" || mode != "pause" || !global.mp_on || mp_over || wipe_on || mp_cont != undefined || mp_unpause > 0 || (room != Skeld && room != BOSS)))
    {
        mp_set_close();
    }
    if (mp_meet != undefined && (!global.mp_on || room != Skeld))
    {
        mp_meet_stop();
    }
    if (mp_cd != undefined && (!global.mp_on || room != Skeld || mp_over))
    {
        mp_cd_quiet();
        mp_cd = undefined;
    }
    mp_new_tick();
};

mp_new_items = get_items;
get_items = function()
{
    var _items = mp_new_items();
    if (mp_set_on && page == "settings")
    {
        // no changing how hard it is in the middle of a run
        var _i = array_get_index(_items, "BABY MODE");
        if (_i >= 0)
        {
            array_delete(_items, _i, 1);
        }
    }
    return _items;
};

mp_new_gotab = go_tab;
go_tab = function(arg0)
{
    if (mp_set_on && ((arg0 + 4) % 4) == 3)
    {
        if (arg0 == 3 && settings_tab != 2)
        {
            blip(snd_wall, 0.7);
            exit;
        }
        arg0 = (settings_tab == 2) ? 0 : 2;
    }
    mp_new_gotab(arg0);
};

// ================= NOBODY LEAVES THE MAP =================
// the whole map gets walked once from the start, so we know every place u can really be.
// anybody who ends up somewhere else (falling out of a vent, getting up in a wall) goes back in
mp_safe = undefined;
mp_safe_key = "";
mp_safe_wait = 0;
mp_safe_bad = 0;

mp_safe_ok = function(arg0, arg1)
{
    var _s = mp_safe;
    var _cx = round(arg0 / _s.size);
    var _cy = round(arg1 / _s.size);
    for (var _r = 0; _r <= 2; _r++)
    {
        for (var i = -_r; i <= _r; i++)
        {
            for (var j = -_r; j <= _r; j++)
            {
                if (max(abs(i), abs(j)) != _r)
                {
                    continue;
                }
                var _x = _cx + i;
                var _y = _cy + j;
                if (_x < 0 || _y < 0 || _x >= _s.w || _y >= _s.h || _s.far[(_y * _s.w) + _x] < 0)
                {
                    continue;
                }
                // close, but not when a wall is in between
                if (collision_line(arg0, arg1 + 6, _x * _s.size, (_y * _s.size) + 6, obj_collider, true, false) == -4)
                {
                    return true;
                }
            }
        }
    }
    return false;
};

mp_safe_near = function(arg0, arg1)
{
    var _s = mp_safe;
    var _best = undefined;
    var _far = 999999;
    for (var i = 0; i < array_length(_s.todo); i++)
    {
        var _x = (_s.todo[i] % _s.w) * _s.size;
        var _y = (_s.todo[i] div _s.w) * _s.size;
        var _d = point_distance(arg0, arg1, _x, _y);
        if (_d < _far)
        {
            _far = _d;
            _best = [_x, _y];
        }
    }
    return _best;
};

mp_safe_tick = function(arg0)
{
    if (!global.mp_on || room != Skeld || global.mp_arena || global.mp_side || !instance_exists(obj_player) || !instance_exists(obj_amogu_ui) || wipe_on)
    {
        exit;
    }
    var _key = string(global.mp_map) + "/" + string(global.mp_zoom) + "/" + string(room_width);
    if (mp_safe == undefined || mp_safe_key != _key)
    {
        var _from = mp_map_from[global.mp_map];
        mp_safe_key = _key;
        mp_safe = mp_way_new(_from[0] * global.mp_zoom, _from[1] * global.mp_zoom);
        mp_safe_bad = 0;
    }
    if (!mp_safe.done)
    {
        mp_way_run(mp_safe, 260);
        if (mp_safe.done && array_length(mp_safe.todo) >= 500)
        {
            // a vent that lets u out behind a wall gets a better place
            with (obj_vents)
            {
                for (var i = 0; i < array_length(floors); i++)
                {
                    if (!other.mp_safe_ok(floors[i][0], floors[i][1]) || !other.mp_way_free(floors[i][0], floors[i][1]))
                    {
                        floors[i] = other.mp_safe_near(floors[i][0], floors[i][1]);
                    }
                }
            }
        }
        exit;
    }
    // if the start was in a wall this knows nothing, so leave everybody alone
    if (array_length(mp_safe.todo) < 500 || global.mp_down || obj_player.in_vent || mp_paused || obj_player.player_health <= 0)
    {
        mp_safe_bad = 0;
        exit;
    }
    mp_safe_wait -= arg0;
    if (mp_safe_wait > 0)
    {
        exit;
    }
    mp_safe_wait = 0.1;
    if (mp_safe_ok(obj_player.x, obj_player.y))
    {
        mp_safe_bad = 0;
        exit;
    }
    mp_safe_bad++;
    if (mp_safe_bad >= 2)
    {
        mp_safe_bad = 0;
        var _to = mp_safe_near(obj_player.x, obj_player.y);
        obj_player.x = _to[0];
        obj_player.y = _to[1];
        obj_player.is_dashing = false;
        global.mp_field_go(obj_player, 1);
    }
};

mp_safe_foes = mp_foes_tick;
mp_foes_tick = function(arg0)
{
    mp_safe_tick(arg0);
    mp_safe_foes(arg0);
};
