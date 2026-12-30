// ================= POLUS: DECONTAMINATION AND SNOW =================
// the only 2 ways to the specimen room. u walk in, it closes, smoke, the other side opens
mp_dc_k = 1659 / 2880;
// inside of the room, then its 2 doors: [walls x1, y1, x2, y2], [picture x, y, w, h (pixels of the map picture)], lying down?
mp_dc_rooms = [
{
    box: [1488, 438, 1598, 504],
    doors: [
    {
        hit: [1478, 438, 1488, 488],
        pic: [2561, 731, 21, 107],
        flat: false
    },
    {
        hit: [1498, 506, 1552, 538],
        pic: [2603, 871, 87, 64],
        flat: true
    }]
},
{
    box: [903, 1006, 1000, 1067],
    doors: [
    {
        hit: [919, 970, 969, 1005],
        pic: [1596, 1681, 87, 64],
        flat: true
    },
    {
        hit: [1001, 1020, 1011, 1058],
        pic: [1736, 1727, 21, 107],
        flat: false
    }]
}];
// st: 0 closed, 1 a door is open, 2 smoke
mp_dc = [
{
    st: 0,
    d: 1,
    t: 0,
    open: [0, 0]
},
{
    st: 0,
    d: 0,
    t: 0,
    open: [0, 0]
}];
mp_dc_spray = 3;
mp_dc_host = 0;
mp_dc_beat = 0;
mp_dc_walls = [];

mp_dc_on = function()
{
    return global.mp_on && global.mp_map == 2 && room == Skeld && !global.mp_arena && !global.mp_side;
};

mp_dc_reset = function()
{
    for (var i = 0; i < 2; i++)
    {
        mp_dc[i].st = 0;
        mp_dc[i].t = 0;
        mp_dc[i].open = [0, 0];
        variable_struct_remove(mp_dc[i], "out");
        variable_struct_remove(mp_dc[i], "smoke");
    }
    mp_dc_host = 0;
};

// how many living players are in here. arg1 makes it bigger
mp_dc_count = function(arg0, arg1)
{
    var _z = global.mp_zoom;
    var _n = 0;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (!_p.ok || (_p.flags & 3) != 0)
        {
            continue;
        }
        var _me = _p.pid == mp_me && instance_exists(obj_player);
        if (!_me && !_p.seen)
        {
            continue;
        }
        var _x = (_me ? obj_player.x : _p.px) / _z;
        var _y = ((_me ? obj_player.y : _p.py) + 6) / _z;
        if (_x > (arg0[0] - arg1) && _x < (arg0[2] + arg1) && _y > (arg0[1] - arg1) && _y < (arg0[3] + arg1))
        {
            _n++;
        }
    }
    return _n;
};

mp_dc_set = function(arg0, arg1, arg2)
{
    var _s = mp_dc[arg0];
    if (_s.st == arg1 && _s.d == arg2)
    {
        exit;
    }
    _s.st = arg1;
    _s.d = arg2;
    _s.t = 0;
    var _b = mp_dc_rooms[arg0].box;
    var _far = point_distance(obj_player.x, obj_player.y, ((_b[0] + _b[2]) / 2) * global.mp_zoom, ((_b[1] + _b[3]) / 2) * global.mp_zoom);
    var _loud = clamp(1.3 - (_far / 420), 0, 1);
    if (_loud > 0)
    {
        audio_sound_pitch(audio_play_sound(snd_wall, 1, false, 0.45 * _loud), (arg1 == 1) ? 1.5 : 1.2);
        if (arg1 == 2)
        {
            audio_play_sound(snd_decon, 1, false, 0.9 * _loud);
        }
    }
};

mp_dc_send = function()
{
    if (mp_host && mp_count() > 1)
    {
        mp_all(
        {
            t: "dc",
            a: [mp_dc[0].st, mp_dc[0].d, mp_dc[1].st, mp_dc[1].d]
        });
    }
};

// what the host says about the doors
mp_dc_read = function(arg0)
{
    if (!is_array(arg0) || array_length(arg0) < 4 || !mp_dc_on() || !instance_exists(obj_player))
    {
        exit;
    }
    mp_dc_host = 3;
    for (var i = 0; i < 2; i++)
    {
        variable_struct_remove(mp_dc[i], "out");
        mp_dc_set(i, floor(mp_num(arg0[i * 2], 0, 0, 2)), floor(mp_num(arg0[(i * 2) + 1], 0, 0, 1)));
    }
};

mp_dc_tick = function(arg0)
{
    if (!mp_dc_on() || !instance_exists(obj_player))
    {
        exit;
    }
    mp_dc_host = max(0, mp_dc_host - arg0);
    var _news = false;
    for (var i = 0; i < 2; i++)
    {
        var _s = mp_dc[i];
        var _r = mp_dc_rooms[i];
        _s.t += arg0;
        // a friend with an old version cant tell us, then every pc does its own doors
        if (mp_host || mp_dc_host <= 0)
        {
            var _in = mp_dc_count(_r.box, 0);
            var _old = _s.st;
            if (_s.st == 0)
            {
                if (_in > 0)
                {
                    // smoke first
                    mp_dc_set(i, 2, _s.d);
                }
                else if (_s.t > 0.4)
                {
                    for (var k = 0; k < 2; k++)
                    {
                        if (mp_dc_count(_r.doors[k].hit, 26) > 0)
                        {
                            mp_dc_set(i, 1, k);
                            break;
                        }
                    }
                }
            }
            else if (_s.st == 1)
            {
                // never close it on top of somebody. on the way in it closes as soon as u are inside
                var _stuck = mp_dc_count(_r.doors[_s.d].hit, 5) > 0;
                var _near = mp_dc_count(_r.doors[_s.d].hit, 26) > 0;
                if (!_stuck && _s.t > 0.4 && !variable_struct_exists(_s, "out") && _in > 0)
                {
                    mp_dc_set(i, 2, _s.d);
                }
                else if (!_near && _in == 0 && _s.t > 0.9)
                {
                    variable_struct_remove(_s, "out");
                    mp_dc_set(i, 0, _s.d);
                }
                else if (variable_struct_exists(_s, "out") && !_stuck && _in > 0 && _s.t > 6)
                {
                    // still in here? then it starts again
                    variable_struct_remove(_s, "out");
                    mp_dc_set(i, 2, _s.d);
                }
            }
            else if (_s.t >= mp_dc_spray)
            {
                if (_in > 0)
                {
                    mp_dc_set(i, 1, 1 - _s.d);
                    _s.out = true;
                }
                else
                {
                    mp_dc_set(i, 0, _s.d);
                }
            }
            if (_old != _s.st)
            {
                _news = true;
            }
        }
        for (var k = 0; k < 2; k++)
        {
            var _to = (_s.st == 1 && _s.d == k) ? 1 : 0;
            _s.open[k] += clamp(_to - _s.open[k], -arg0 * 4, arg0 * 4);
        }
        // locked in with foes that walk through walls would be mean, so the smoke keeps u safe
        if (_s.st == 2 && !global.mp_down)
        {
            var _z = global.mp_zoom;
            var _b = _r.box;
            with (obj_player)
            {
                if (x > (_b[0] * _z) && x < (_b[2] * _z) && (y + 6) > (_b[1] * _z) && (y + 6) < (_b[3] * _z))
                {
                    damage_cooldown = max(damage_cooldown, 0.2);
                }
            }
        }
    }
    mp_dc_beat -= arg0;
    if (_news || mp_dc_beat <= 0)
    {
        mp_dc_beat = 1;
        mp_dc_send();
    }
};

// closed doors stop everybody who is alive. arg0 to arg3 is the box of the feet
global.mp_door_hit = function(arg0, arg1, arg2, arg3)
{
    if (!mp_dc_on())
    {
        return false;
    }
    var _z = global.mp_zoom;
    for (var i = 0; i < 2; i++)
    {
        for (var k = 0; k < 2; k++)
        {
            if (mp_dc[i].st == 1 && mp_dc[i].d == k)
            {
                continue;
            }
            var _h = mp_dc_rooms[i].doors[k].hit;
            if (arg2 > (_h[0] * _z) && arg0 < (_h[2] * _z) && arg3 > (_h[1] * _z) && arg1 < (_h[3] * _z))
            {
                return true;
            }
        }
    }
    return false;
};

// the lights only know real walls, so closed doors are one while the shadows are drawn
global.mp_door_dark = function(arg0)
{
    if (arg0 && !mp_dc_on())
    {
        exit;
    }
    var _z = global.mp_zoom;
    for (var i = 0; i < 4; i++)
    {
        if (i >= array_length(mp_dc_walls) || !instance_exists(mp_dc_walls[i]))
        {
            if (!arg0)
            {
                continue;
            }
            mp_dc_walls[i] = instance_create_depth(-9999, -9999, 0, obj_collider);
        }
        var _s = mp_dc[i div 2];
        var _h = mp_dc_rooms[i div 2].doors[i % 2].hit;
        var _here = arg0 && _s.open[i % 2] < 0.5;
        with (mp_dc_walls[i])
        {
            x = _here ? (_h[0] * _z) : -9999;
            y = _here ? (_h[1] * _z) : -9999;
            image_xscale = ((_h[2] - _h[0]) * _z) / 64;
            image_yscale = ((_h[3] - _h[1]) * _z) / 64;
            visible = false;
        }
    }
};

// right after the map picture
mp_dc_draw = function()
{
    if (!mp_dc_on())
    {
        exit;
    }
    var _k = mp_dc_k * global.mp_zoom;
    for (var i = 0; i < 2; i++)
    {
        for (var k = 0; k < 2; k++)
        {
            var _d = mp_dc_rooms[i].doors[k];
            var _spr = _d.flat ? spr_mp_doorh : spr_mp_doorv;
            draw_sprite_ext(_spr, clamp(round(mp_dc[i].open[k] * 7), 0, 7), _d.pic[0] * _k, _d.pic[1] * _k, (_d.pic[2] * _k) / sprite_get_width(_spr), (_d.pic[3] * _k) / sprite_get_height(_spr), 0, c_white, 1);
        }
    }
};

// white smoke, comes out of the walls and fills the room
mp_dc_smoke = function()
{
    if (!mp_dc_on())
    {
        exit;
    }
    var _z = global.mp_zoom;
    var _filter = gpu_get_tex_filter();
    gpu_set_tex_filter(true);
    for (var i = 0; i < 2; i++)
    {
        var _s = mp_dc[i];
        var _t = _s.t;
        var _a = 0;
        if (_s.st == 2)
        {
            _a = clamp((_t - 0.25) / 0.5, 0, 1);
        }
        else if (_s.st == 1 && variable_struct_exists(_s, "smoke"))
        {
            // the rest of it goes away
            _a = clamp(1 - (_t / 1.1), 0, 1);
            _t += mp_dc_spray;
        }
        _s.smoke = _s.st == 2 || (_s.st == 1 && variable_struct_exists(_s, "smoke") && _a > 0);
        if (!_s.smoke)
        {
            variable_struct_remove(_s, "smoke");
        }
        if (_a <= 0)
        {
            continue;
        }
        var _b = mp_dc_rooms[i].box;
        var _w = _b[2] - _b[0];
        var _h = _b[3] - _b[1];
        for (var k = 0; k < 16; k++)
        {
            // 4 pipes, 2 on each side
            var _left = (k % 2) == 0;
            var _life = frac((_t * 0.55) + (k * 0.317));
            var _go = 1 - sqr(1 - _life);
            var _x = _left ? (_b[0] + (_go * _w * 0.62)) : (_b[2] - (_go * _w * 0.62));
            var _y = _b[1] + (_h * (((k div 2) % 2) ? 0.3 : 0.75)) + (sin((k * 2.4) + (_t * 1.3)) * 12) - (_life * 8);
            var _big = (0.16 + (_go * 0.42)) * _z;
            draw_sprite_ext(spr_mp_smoke, 0, _x * _z, _y * _z, _left ? _big : -_big, _big, (k * 40) + (_t * 25), c_white, _a * min(1, _life * 6) * (1 - _life) * 0.85);
        }
    }
    gpu_set_tex_filter(_filter);
};

// ---- snow. it doesnt fall inside of the buildings
mp_snow_roofs = [[80, 395, 466, 490], [80, 490, 285, 590], [205, 590, 275, 800], [30, 630, 185, 775], [30, 775, 303, 960], [30, 940, 205, 1048], [412, 652, 545, 800], [415, 795, 480, 838], [500, 862, 562, 920], [395, 915, 580, 1078], [685, 472, 906, 612], [552, 10, 780, 330], [627, 678, 1137, 812], [627, 812, 1012, 880], [690, 875, 1012, 1080], [1118, 325, 1275, 440], [1275, 285, 1610, 540], [972, 408, 1275, 522], [1490, 538, 1558, 825], [1318, 778, 1560, 985], [1012, 838, 1320, 905], [1012, 905, 1130, 1065]];
mp_snow_time = 0;

mp_snow_draw = function()
{
    if (!mp_dc_on())
    {
        exit;
    }
    var _cam = view_camera[1];
    var _vx = camera_get_view_x(_cam);
    var _vy = camera_get_view_y(_cam);
    var _vw = camera_get_view_width(_cam);
    var _vh = camera_get_view_height(_cam);
    var _z = global.mp_zoom;
    var _tt = mp_snow_time;
    // only the roofs we can see
    var _roofs = [];
    for (var i = 0; i < array_length(mp_snow_roofs); i++)
    {
        var _r = mp_snow_roofs[i];
        if ((_r[2] * _z) > _vx && (_r[0] * _z) < (_vx + _vw) && (_r[3] * _z) > _vy && (_r[1] * _z) < (_vy + _vh))
        {
            array_push(_roofs, [_r[0] * _z, _r[1] * _z, _r[2] * _z, _r[3] * _z]);
        }
    }
    var _many = array_length(_roofs);
    var _n = global.super_potato ? 40 : (global.potato ? 90 : 260);
    draw_primitive_begin(pr_trianglelist);
    for (var i = 0; i < _n; i++)
    {
        // no random, every flake is just numbers made from its own number
        var _a = frac(i * 0.61803);
        var _b = frac(i * 0.75488);
        var _near = frac(i * 0.56984);
        var _fast = 26 + (_near * 44);
        var _px = (_a * _vw * 1.1) - (_tt * _fast * 0.75) + (sin((_tt * 1.4) + (i * 1.7)) * 6);
        var _py = (_b * _vh * 1.1) + (_tt * _fast);
        var _x = _px - _vx;
        var _y = _py - _vy;
        _x = _vx + (_x - (floor(_x / _vw) * _vw));
        _y = _vy + (_y - (floor(_y / _vh) * _vh));
        // not in space either
        var _in = _x < 0 || _y < 0 || _x > (mp_map_wide[2] * _z) || _y > (mp_map_tall[2] * _z);
        for (var k = 0; k < _many; k++)
        {
            var _r = _roofs[k];
            if (_x > _r[0] && _x < _r[2] && _y > _r[1] && _y < _r[3])
            {
                _in = true;
                break;
            }
        }
        if (_in)
        {
            continue;
        }
        var _s = 1 + (_near * 1.6);
        var _al = 0.6 + (_near * 0.4);
        draw_vertex_color(_x, _y - _s, c_white, _al);
        draw_vertex_color(_x + _s, _y, c_white, _al);
        draw_vertex_color(_x - _s, _y, c_white, _al);
        draw_vertex_color(_x - _s, _y, c_white, _al);
        draw_vertex_color(_x + _s, _y, c_white, _al);
        draw_vertex_color(_x, _y + _s, c_white, _al);
    }
    draw_primitive_end();
};
