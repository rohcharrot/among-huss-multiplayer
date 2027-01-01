// ================= SANS: SHORTCUT AND BLUE MAGIC =================
// everything he does costs the same energy he dodges with. energy = 100 - mp_tired
// tap the ability key: teleport to the cursor. hold it: pull amogus over
mp_sn_hold = 0;
mp_sn_wind = 0;
mp_sn_to = undefined;
mp_sn_chain = 0;
mp_sn_chain_t = 0;
mp_sn_quiet = 0;
mp_sn_gap = 0;
mp_sn_safe = 0;
mp_sn_grab = 0;
mp_sn_parry = 0;
mp_sn_flash = 0;
mp_sn_blue = [];
mp_sn_fx = [];

mp_sn_reset = function()
{
    mp_sn_hold = 0;
    mp_sn_wind = 0;
    mp_sn_to = undefined;
    mp_sn_chain = 0;
    mp_sn_chain_t = 0;
    mp_sn_quiet = 0;
    mp_sn_gap = 0;
    mp_sn_blue = [];
    mp_sn_fx = [];
};

mp_sn_oldreset = mp_chars_reset;
mp_chars_reset = function()
{
    mp_sn_oldreset();
    mp_sn_reset();
};

mp_sn_range = function()
{
    return clamp(((room == BOSS) ? 100 : 170) * power(1.2, mp_have[3]) * power(0.75, mp_have[17]), 20, 700);
};
mp_sn_cost = function()
{
    return 10 + (5 * mp_sn_chain);
};
mp_sn_can = function()
{
    return mp_ab_ok() && mp_who() == 3 && mp_vote == undefined && mp_intro == undefined && instance_exists(obj_player) && !obj_player.in_vent && !obj_player.cutscene_frozen && obj_player.player_health > 0;
};
mp_sn_hasfor = function(arg0)
{
    return (100 - mp_tired) >= arg0;
};
mp_sn_poor = function()
{
    blip(snd_huh, 1.4);
    mp_say("NOT ENOUGH ENERGY");
};

// the cursor in the world, but never further than arg0 away
mp_sn_aim = function(arg0, arg1)
{
    var _cam = global.game_camera;
    var _p = obj_player;
    var _tx = camera_get_view_x(_cam) + ((global.mouse_gx() / display_get_gui_width()) * camera_get_view_width(_cam));
    var _ty = camera_get_view_y(_cam) + ((global.mouse_gy() / display_get_gui_height()) * camera_get_view_height(_cam));
    var _dir = point_direction(_p.x, _p.y - 4, _tx, _ty);
    // a stick only has a direction
    var _far = global.mp_pad_on ? arg1 : min(arg0, point_distance(_p.x, _p.y - 4, _tx, _ty));
    return [_p.x + lengthdir_x(_far, _dir), _p.y + lengthdir_y(_far, _dir), _dir, _far];
};

// closed decontamination doors stop him too
mp_sn_door = function(arg0, arg1)
{
    for (var i = 0; i < array_length(mp_dc_walls); i++)
    {
        if (instance_exists(mp_dc_walls[i]) && collision_line(obj_player.x, obj_player.y + 6, arg0, arg1 + 6, mp_dc_walls[i], false, false) != -4)
        {
            return true;
        }
    }
    return false;
};

// where a shortcut would put him: the furthest good place on the way to the cursor
mp_sn_spot = function()
{
    var _r = mp_sn_range();
    var _a = mp_sn_aim(_r, _r);
    var _p = obj_player;
    if (room == BOSS)
    {
        var _best = undefined;
        for (var _d = 6; _d <= _a[3]; _d += 6)
        {
            var _x = _p.x + lengthdir_x(_d, _a[2]);
            var _y = _p.y + lengthdir_y(_d, _a[2]);
            if (!mp_way_free(_x, _y))
            {
                break;
            }
            _best = [_x, _y];
        }
        return _best;
    }
    if (mp_safe == undefined || !mp_safe.done)
    {
        return undefined;
    }
    for (var _d = _a[3]; _d >= 24; _d -= 8)
    {
        var _x = _p.x + lengthdir_x(_d, _a[2]);
        var _y = _p.y + lengthdir_y(_d, _a[2]);
        if (mp_way_free(_x, _y) && mp_safe_ok(_x, _y) && !mp_sn_door(_x, _y))
        {
            return [_x, _y];
        }
    }
    return undefined;
};

mp_sn_tell = function(arg0, arg1, arg2, arg3, arg4)
{
    var _m =
    {
        t: "sh",
        k: arg0,
        x: round(arg1),
        y: round(arg2),
        a: round(arg3),
        b: round(arg4),
        i: mp_me
    };
    if (mp_host)
    {
        mp_all(_m);
    }
    else
    {
        mp_send(mp_sock, _m);
    }
};

// what everybody sees. kind 0: shortcut from a,b to x,y. kind 1: blue magic at x,y going to a,b
mp_sn_show = function(arg0, arg1, arg2, arg3, arg4)
{
    if (array_length(mp_sn_fx) > 12)
    {
        exit;
    }
    array_push(mp_sn_fx, { k: arg0, x: arg1, y: arg2, a: arg3, b: arg4, t: 0 });
    var _loud = instance_exists(obj_player) ? clamp(1.3 - (point_distance(obj_player.x, obj_player.y, arg1, arg2) / 420), 0, 1) : 0;
    if (_loud > 0)
    {
        audio_sound_pitch(audio_play_sound((arg0 == 0) ? snd_dash : snd_wall, 1, false, 0.8 * _loud), (arg0 == 0) ? 0.7 : 1.5);
    }
    with (obj_skeld_fx)
    {
        burst(arg1, arg2, 14, #5A96FF, 200);
    }
};

// a teammate did it
mp_sn_heard = function(arg0)
{
    var _x = mp_num(arg0.x, 0, -500, 9000);
    var _y = mp_num(arg0.y, 0, -500, 9000);
    var _k = (arg0.k == 1) ? 1 : 0;
    mp_sn_show(_k, _x, _y, mp_num(arg0.a, 0, -500, 9000), mp_num(arg0.b, 0, -500, 9000));
    var _p = mp_find(arg0.i);
    if (_k == 0 && _p != undefined)
    {
        // no sliding over there
        _p.px = _x;
        _p.py = _y;
        with (obj_mp_remote)
        {
            if (pid == arg0.i)
            {
                x = _x;
                y = _y;
            }
        }
    }
};

mp_sn_fromc = mp_from_client;
mp_from_client = function(arg0, arg1)
{
    if (is_struct(arg1) && variable_struct_exists(arg1, "t") && arg1.t == "sh")
    {
        if (arg0.ok && global.mp_on && arg0.who == 3 && (arg0.flags & 2) == 0)
        {
            arg0.heard = current_time;
            arg1.i = arg0.pid;
            mp_sn_heard(arg1);
            mp_all({ t: "sh", k: (arg1.k == 1) ? 1 : 0, x: mp_num(arg1.x, 0, -500, 9000), y: mp_num(arg1.y, 0, -500, 9000), a: mp_num(arg1.a, 0, -500, 9000), b: mp_num(arg1.b, 0, -500, 9000), i: arg0.pid });
        }
        exit;
    }
    mp_sn_fromc(arg0, arg1);
};

mp_sn_fromh = mp_from_host;
mp_from_host = function(arg0)
{
    if (is_struct(arg0) && variable_struct_exists(arg0, "t") && arg0.t == "sh")
    {
        if (global.mp_on && arg0.i != mp_me)
        {
            mp_sn_heard(arg0);
        }
        exit;
    }
    mp_sn_fromh(arg0);
};

mp_sn_pull = function()
{
    if (!mp_sn_hasfor(20))
    {
        mp_sn_poor();
        exit;
    }
    var _a = mp_sn_aim(mp_sn_range(), 90);
    var _got = [];
    with (obj_amogu)
    {
        if (!collected && !variable_instance_exists(id, "mp_blue"))
        {
            var _d = point_distance(x, y, _a[0], _a[1]);
            if (_d <= 70)
            {
                array_push(_got, [_d, id]);
            }
        }
    }
    if (array_length(_got) == 0)
    {
        // nothing in there, so it costs nothing
        blip(snd_huh, 1.4);
        mp_say("NO AMOGUS IN THE CIRCLE");
        exit;
    }
    array_sort(_got, function(arg0, arg1)
    {
        return sign(arg0[0] - arg1[0]);
    });
    for (var i = 0; i < min(6, array_length(_got)); i++)
    {
        var _it = _got[i][1];
        _it.mp_blue = true;
        array_push(mp_sn_blue, { it: _it, x: _it.x, y: _it.float_origin, t: -0.04 * i });
    }
    mp_tired = min(100, mp_tired + 20);
    mp_sn_quiet = 1;
    mp_sn_gap = (mp_have[39] > 0) ? 2.5 : 0.25;
    mp_sn_flash = 0.5;
    mp_sn_show(1, _a[0], _a[1], obj_player.x, obj_player.y);
    mp_sn_tell(1, _a[0], _a[1], obj_player.x, obj_player.y);
};

mp_sn_jump = function()
{
    var _p = obj_player;
    var _x = _p.x;
    var _y = _p.y;
    _p.x = mp_sn_to[0];
    _p.y = mp_sn_to[1];
    mp_tired = min(100, mp_tired + mp_sn_cost());
    mp_sn_chain = min(6, mp_sn_chain + 1);
    mp_sn_chain_t = 3;
    mp_sn_quiet = 1;
    mp_sn_gap = (mp_have[39] > 0) ? 2.5 : 0.15;
    mp_sn_flash = 0.5;
    if (mp_have[22] > 0 && mp_sn_safe <= 0)
    {
        mp_sn_safe = 3;
        _p.damage_cooldown = max(_p.damage_cooldown, 0.25);
    }
    mp_sn_show(0, _p.x, _p.y, _x, _y);
    mp_sn_tell(0, _p.x, _p.y, _x, _y);
};

// how fast energy comes back, a second. it doesnt matter if he moves
mp_rest_speed = function()
{
    return ((room == BOSS) ? 0.5 : clamp(1.2 - (0.02 * mp_round), 0.8, 1.2)) * mp_sn_poorer();
};
mp_sn_poorer = function()
{
    return ((mp_have[15] > 0) ? 0.8 : 1) * ((mp_have[68] > 0) ? 0.85 : 1);
};

// he picked one up by walking to it
mp_sn_took = function(arg0)
{
    if (mp_who() != 3 || global.mp_down || mp_sn_grab > 0 || mp_rest_wait > 0 || mp_sn_quiet > 0 || variable_instance_exists(arg0, "mp_blue"))
    {
        exit;
    }
    mp_sn_grab = 1;
    mp_tired = max(0, mp_tired - mp_sn_poorer());
};

mp_sn_oldparry = global.mp_parried;
global.mp_parried = function()
{
    mp_sn_oldparry();
    if (room == BOSS && mp_who() == 3 && !global.mp_down && mp_sn_parry <= 0)
    {
        mp_sn_parry = 6;
        mp_tired = max(0, mp_tired - 6);
    }
};

mp_sn_oldpower = mp_power;
mp_power = function()
{
    if (mp_who() != 3)
    {
        mp_sn_oldpower();
        exit;
    }
    if (mp_sn_can() && mp_sn_gap <= 0 && mp_sn_hold <= 0 && mp_sn_wind <= 0)
    {
        mp_sn_hold = 0.001;
    }
};

mp_sn_tick = function(arg0)
{
    mp_sn_gap = max(0, mp_sn_gap - arg0);
    mp_sn_quiet = max(0, mp_sn_quiet - arg0);
    mp_sn_safe = max(0, mp_sn_safe - arg0);
    mp_sn_grab = max(0, mp_sn_grab - arg0);
    mp_sn_parry = max(0, mp_sn_parry - arg0);
    mp_sn_flash = max(0, mp_sn_flash - arg0);
    mp_sn_chain_t = max(0, mp_sn_chain_t - arg0);
    if (mp_sn_chain_t <= 0)
    {
        mp_sn_chain = 0;
    }
    for (var i = array_length(mp_sn_fx) - 1; i >= 0; i--)
    {
        mp_sn_fx[i].t += arg0;
        if (mp_sn_fx[i].t > 0.6)
        {
            array_delete(mp_sn_fx, i, 1);
        }
    }
    // amogus on their way over
    for (var i = array_length(mp_sn_blue) - 1; i >= 0; i--)
    {
        var _b = mp_sn_blue[i];
        _b.t += arg0;
        if (!instance_exists(_b.it) || _b.it.collected)
        {
            array_delete(mp_sn_blue, i, 1);
            continue;
        }
        if (global.mp_down || obj_player.in_vent || _b.t > 3)
        {
            // it stays where it is and is a normal one again
            variable_instance_set(_b.it, "x", _b.x);
            _b.it.float_origin = _b.y;
            array_delete(mp_sn_blue, i, 1);
            continue;
        }
        var _k = sqr(clamp(_b.t / 0.6, 0, 1));
        _b.it.x = lerp(_b.x, obj_player.x, _k);
        _b.it.float_origin = lerp(_b.y, obj_player.y, _k);
    }
    if (!mp_sn_can())
    {
        // that doesnt cost anything
        mp_sn_hold = 0;
        mp_sn_wind = 0;
        exit;
    }
    if (mp_rest_wait <= 0 && mp_sn_quiet <= 0 && mp_sn_hold <= 0)
    {
        mp_tired = max(0, mp_tired - (arg0 * mp_rest_speed()));
    }
    if (mp_sn_wind > 0)
    {
        mp_sn_wind -= arg0;
        if (mp_sn_wind <= 0)
        {
            mp_sn_jump();
        }
        exit;
    }
    if (mp_sn_hold <= 0)
    {
        exit;
    }
    if (global.key_down("dash"))
    {
        var _was = mp_sn_hold;
        mp_sn_hold += arg0;
        if (_was < 0.5 && mp_sn_hold >= 0.5 && room != BOSS)
        {
            blip(snd_ding, 0.7);
        }
        if (mp_sn_hold > 0.3 && room != BOSS)
        {
            global.mp_slow_me = 0.6;
        }
        exit;
    }
    var _t = mp_sn_hold;
    mp_sn_hold = 0;
    if (_t < 0.3)
    {
        if (!mp_sn_hasfor(mp_sn_cost()))
        {
            mp_sn_poor();
            exit;
        }
        mp_sn_to = mp_sn_spot();
        if (mp_sn_to == undefined)
        {
            blip(snd_huh, 1.4);
            mp_say("U CANT GO THERE");
            exit;
        }
        mp_sn_wind = 0.12;
    }
    else if (_t >= 0.5 && room != BOSS)
    {
        mp_sn_pull();
    }
};

mp_sn_oldtick = mp_ab_tick;
mp_ab_tick = function(arg0)
{
    mp_sn_oldtick(arg0);
    mp_sn_tick(arg0);
};

mp_sn_oldworld = mp_ab_world;
mp_ab_world = function()
{
    for (var i = 0; i < array_length(mp_sn_fx); i++)
    {
        var _f = mp_sn_fx[i];
        var _k = 1 - (_f.t / 0.6);
        if (_f.k == 0)
        {
            // he folds into a thin line there, and out of one here
            var _w = 9 * sqr(_k);
            draw_set_alpha(0.85 * _k);
            draw_rectangle_color(_f.a - _w, _f.b - 26, _f.a + _w, _f.b + 12, #28145A, #28145A, #28145A, #28145A, false);
            draw_rectangle_color(_f.x - _w, _f.y - 26, _f.x + _w, _f.y + 12, #5A96FF, #5A96FF, #5A96FF, #5A96FF, false);
            draw_set_alpha(1);
            global.ink_ring(_f.x, _f.y, 8 + ((1 - _k) * 26), 3 * _k, #5A96FF, 1.2 * _k, 3);
        }
        else
        {
            draw_set_alpha(0.35 * _k);
            draw_circle_color(_f.x, _f.y, 70 * _k, #5A96FF, #1428C8, false);
            draw_set_alpha(1);
            global.ink_ring(_f.x, _f.y, 70 * _k, 3 * _k, #5A96FF, 1.2 * _k, 5);
        }
    }
    for (var i = 0; i < array_length(mp_sn_blue); i++)
    {
        var _b = mp_sn_blue[i];
        if (instance_exists(_b.it) && !_b.it.collected)
        {
            with (_b.it)
            {
                draw_set_alpha(0.4);
                draw_circle_color(x, y, 13, #5A96FF, #1428C8, false);
                draw_set_alpha(1);
                draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, _b.t * 500, #4678FF, 1);
            }
        }
    }
    if (mp_sn_hold > 0 && mp_sn_can())
    {
        if (mp_sn_hold < 0.3 || room == BOSS)
        {
            var _to = mp_sn_spot();
            if (_to != undefined)
            {
                global.ink_ring(_to[0], _to[1] + 4, 11, 2, #5A96FF, 1.2, 3);
            }
        }
        else
        {
            var _a = mp_sn_aim(mp_sn_range(), 90);
            var _on = mp_sn_hold >= 0.5;
            var _r = 70 * clamp((mp_sn_hold - 0.3) / 0.2, 0.2, 1);
            draw_set_alpha(_on ? 0.22 : 0.1);
            draw_circle_color(_a[0], _a[1], _r, #5A96FF, #1428C8, false);
            draw_set_alpha(1);
            global.ink_ring(_a[0], _a[1], _r, _on ? 2.6 : 1.5, _on ? #5A96FF : #828291, 1.2, 5);
        }
    }
    draw_set_color(c_white);
    mp_sn_oldworld();
};
