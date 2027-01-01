// ================= VERSION 9: NEW FOES, EVENTS, GREATER CURSES, MAPS THAT CHANGE =================
mp_mini = -4;
mp_short = undefined;
mp_short_wait = 40;
mp_visit = undefined;
mp_visit_wait = 28;
mp_hurry = 0;
mp_still = 0;
mp_still_x = 0;
mp_still_y = 0;
mp_pocket = 0;
mp_husk_look = undefined;

// a normal moment where things are allowed to happen to u
mp_live = function()
{
    if (!global.mp_on || mp_over || mp_paused || room != Skeld || mp_vote != undefined || mp_intro != undefined || global.mp_arena || global.mp_down)
    {
        return false;
    }
    if (!instance_exists(obj_player) || !instance_exists(obj_amogu_ui))
    {
        return false;
    }
    return obj_player.intro_freeze <= 0 && obj_player.player_health > 0 && obj_amogu_ui.foe_transition == 0;
};

// one heart, a taunt doesnt help (the bubble does)
mp_ow = function(arg0)
{
    if (global.mp_down || !instance_exists(obj_player) || obj_player.player_health <= 0 || global.mp_block())
    {
        exit;
    }
    if (obj_player.player_health <= 1 && obj_player.in_vent)
    {
        // dont die inside of a vent
        with (obj_vents)
        {
            if (state != "out" && now >= 0)
            {
                // on the floor, not in the walls between two vents
                obj_player.x = floors[now][0];
                obj_player.y = floors[now][1];
            }
            state = "out";
        }
        obj_player.in_vent = false;
    }
    with (obj_player)
    {
        heart_fall_index = player_health;
        player_health = max(0, player_health - 1);
        global.killer = arg0;
        damage_cooldown = max(damage_cooldown, damage_cooldown_max);
        heart_shake = 1;
        heart_fall = 0.6;
        global.damage_flash = 0;
        global.damage_flash_target = 0.65;
        global.damage_flash_timer = 0.25;
    }
    global.fx_shake(22, 0.25);
    audio_play_sound(snd_heart, 1, false);
};

// only one thing at a time that needs ur mouse or keyboard
mp_mini_free = function()
{
    if (instance_exists(mp_mini))
    {
        return false;
    }
    var _free = true;
    with (obj_pink)
    {
        if (state != "hidden")
        {
            _free = false;
        }
    }
    return _free;
};

// femme soule is waiting for her turn: nobody else may start before her
mp_femme_due = function()
{
    var _due = false;
    with (obj_mp_femme)
    {
        if (variable_instance_exists(id, "st") && st == 0 && wait <= 0)
        {
            _due = true;
        }
    }
    return _due;
};

// pinks box is in the same place as the cups, so she stays away until its done
mp_pink_hold = function()
{
    if (instance_exists(mp_mini) || mp_femme_due())
    {
        with (obj_pink)
        {
            if (state == "hidden")
            {
                appear_timer = max(appear_timer, 2);
            }
        }
    }
};

// ================= FEMME SOULE =================
global.mp_femme_step = function(arg0)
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
            wait = random_range(2, 3.5);
            visits = 0;
            at = [0, 1, 2];
            good = 0;
            left = 0;
            a = 0;
            b = 1;
            sw = 0;
            long = 1;
            pick = -1;
            over = -1;
        }
        if (!_live)
        {
            if (st != 0)
            {
                st = 0;
                wait = 2.5;
            }
            if (_m.mp_mini == id)
            {
                _m.mp_mini = -4;
            }
            exit;
        }
        t += _dt;
        switch (st)
        {
            case 0:
                wait -= _dt;
                if (wait <= 0 && _m.mp_mini_free())
                {
                    _m.mp_mini = id;
                    st = 1;
                    t = 0;
                    at = [0, 1, 2];
                    good = irandom(2);
                    pick = -1;
                    left = global.by_mode(4, 6, 8) + min(4, visits);
                    long = global.by_mode(0.68, 0.54, 0.44) * _m.mp_cup_time();
                    visits++;
                    audio_sound_pitch(audio_play_sound(snd_huh, 1, false), 1.5);
                }
                break;
            case 1:
                // the cup goes up so u can see it, then down again
                if (t > 1.9)
                {
                    st = 2;
                    t = 0;
                    sw = 1;
                }
                break;
            case 2:
                sw += (_dt / long);
                if (sw >= 1)
                {
                    if (t > 0.1)
                    {
                        var _old = at[a];
                        at[a] = at[b];
                        at[b] = _old;
                    }
                    if (left <= 0)
                    {
                        st = 3;
                        t = 0;
                        break;
                    }
                    left--;
                    sw = 0;
                    t = 0.2;
                    long = max(0.2 * _m.mp_cup_time(), long * 0.93);
                    a = irandom(2);
                    b = (a + 1 + irandom(1)) % 3;
                    audio_sound_pitch(audio_play_sound(snd_cut, 1, false, 0.5), random_range(1.2, 1.5));
                }
                break;
            case 3:
                var _time = global.by_mode(6, 4.5, 3.5);
                over = -1;
                var _gw = display_get_gui_width();
                var _gh = display_get_gui_height();
                for (var i = 0; i < 3; i++)
                {
                    if (abs(global.mouse_gx() - _m.mp_cup_x(at[i], _gw)) < 62 && abs(global.mouse_gy() - (_gh - 112)) < 70)
                    {
                        over = i;
                    }
                    if (keyboard_check_pressed(ord("1") + at[i]) || keyboard_check_pressed(vk_numpad1 + at[i]))
                    {
                        pick = i;
                    }
                }
                if (over != -1 && global.click(1))
                {
                    pick = over;
                }
                if (pick != -1 || t > _time)
                {
                    st = 4;
                    t = 0;
                    if (pick == good)
                    {
                        audio_play_sound(snd_ding, 1, false);
                    }
                    else
                    {
                        audio_play_sound(snd_DUMBASS, 1, false, 0.5);
                        _m.mp_ow("FEMME SOULE");
                    }
                }
                break;
            case 4:
                if (t > 1.7)
                {
                    st = 0;
                    wait = random_range(15, 25) * global.by_mode(1.3, 1, 0.75);
                    _m.mp_mini = -4;
                }
                break;
        }
    }
};

mp_cup_x = function(arg0, arg1)
{
    return (arg1 / 2) + ((arg0 - 1) * 146);
};

// upside down cup. arg0 middle, arg1 where it stands, arg2 the colour
mp_cup = function(arg0, arg1, arg2)
{
    // the same cup as on the info page
    var _w = 48;
    var _h = 49;
    var _y = arg1 - _h;
    global.ink_poly([arg0 - (_w * 0.68), _y - _h, arg0 + (_w * 0.68), _y - _h, arg0 + _w, _y + _h, arg0 - _w, _y + _h], arg2, 6, 0);
    global.ink_poly([arg0 - (_w * 0.84), _y - (_h * 0.1), arg0 + (_w * 0.84), _y - (_h * 0.1), arg0 + (_w * 0.93), _y + (_h * 0.45), arg0 - (_w * 0.93), _y + (_h * 0.45)], 16777215);
};

mp_femme_draw = function(arg0, arg1)
{
    with (obj_mp_femme)
    {
        if (!variable_instance_exists(id, "st") || st == 0)
        {
            continue;
        }
        var _m = other;
        var _in = (st == 1) ? (1 - power(1 - clamp(t / 0.35, 0, 1), 3)) : 1;
        var _out = (st == 4) ? clamp((t - 1.4) / 0.3, 0, 1) : 0;
        var _base = (arg1 - 56) + ((1 - _in) * 330) + (_out * 330);
        var _mid = arg0 / 2;
        draw_set_alpha(0.8);
        draw_roundrect_color_ext(_mid - 330, _base - 148, _mid + 238, _base + 14, 22, 22, #2A0A1E, #2A0A1E, false);
        draw_set_alpha(1);
        gpu_set_tex_filter(true);
        _m.mp_fit(spr_femmesoule, _mid - 270, (_base - 84) + (sin(t * 5) * 3), 150);
        for (var i = 0; i < 3; i++)
        {
            var _x = _m.mp_cup_x(at[i], arg0);
            var _y = _base;
            if (st == 2 && sw < 1 && (i == a || i == b))
            {
                // the two that switch go around each other
                var _k = sw * sw * (3 - (2 * sw));
                _x = lerp(_x, _m.mp_cup_x(at[(i == a) ? b : a], arg0), _k);
                _y += (sin(_k * pi) * ((i == a) ? 26 : -30));
            }
            var _up = 0;
            if (st == 1 && i == good)
            {
                _up = clamp((t - 0.4) * 4, 0, 1) * clamp((1.75 - t) * 4, 0, 1);
            }
            else if (st == 4 && (i == good || i == pick))
            {
                _up = clamp(t * 5, 0, 1);
            }
            if (i == good && _up > 0.02)
            {
                _m.mp_fit(spr_amogu, _x, _y - 40, 72);
            }
            if (st == 3 && over == i)
            {
                _m.mp_cup(_x, _y - 4, #FF96CD);
            }
            else
            {
                _m.mp_cup(_x, _y - (_up * 74), #FF5AAA);
            }
            if (st == 3)
            {
                _m.menu_text(_x, _y - 41, string(at[i] + 1), 30, 11164415);
            }
        }
        gpu_set_tex_filter(false);
        var _word = "WATCH THE AMOGU";
        var _col = 16777215;
        if (st == 2)
        {
            _word = "KEEP LOOKING DARLING~";
        }
        else if (st == 3)
        {
            var _time = global.by_mode(6, 4.5, 3.5);
            _word = ((global.mp_pad_on && !global.mp_phone) ? "WHICH CUP?  D-PAD LEFT, UP OR RIGHT    " : "WHICH CUP?  CLICK IT OR PRESS 1, 2, 3    ") + string(max(0, ceil(_time - t)));
            _col = 5298175;
        }
        else if (st == 4)
        {
            _word = (pick == good) ? "GOOD JOB DARLING~" : ((pick == -1) ? "TOO SLOW" : "WRONG CUP");
            _col = (pick == good) ? 7922175 : 3984895;
        }
        draw_set_halign(fa_center);
        _m.menu_text(_mid + 20, _base - 168, _word, 26, _col);
    }
};

// ================= SIMON SAYS =================
// walks the whole map from one spot, a bit every frame, so we know how far every place is
mp_way_new = function(arg0, arg1)
{
    var _size = 10;
    var _w = ceil(room_width / _size);
    var _h = ceil(room_height / _size);
    return
    {
        size: _size,
        w: _w,
        h: _h,
        far: array_create(_w * _h, -1),
        todo: [(round(arg1 / _size) * _w) + round(arg0 / _size)],
        at: 0,
        done: false
    };
};

mp_way_free = function(arg0, arg1)
{
    return collision_rectangle(arg0 - 7, arg1 + 1, arg0 + 7, arg1 + 11, obj_collider, true, false) == -4;
};

mp_way_run = function(arg0, arg1)
{
    var _w = arg0.w;
    if (arg0.at == 0)
    {
        arg0.far[arg0.todo[0]] = 0;
    }
    repeat (arg1)
    {
        if (arg0.at >= array_length(arg0.todo))
        {
            arg0.done = true;
            exit;
        }
        var _c = arg0.todo[arg0.at];
        arg0.at++;
        var _x = _c % _w;
        var _y = _c div _w;
        for (var i = 0; i < 4; i++)
        {
            var _nx = _x + ((i == 0) - (i == 1));
            var _ny = _y + ((i == 2) - (i == 3));
            if (_nx < 0 || _ny < 0 || _nx >= _w || _ny >= arg0.h)
            {
                continue;
            }
            var _n = (_ny * _w) + _nx;
            if (arg0.far[_n] != -1)
            {
                continue;
            }
            if (mp_way_free(_nx * arg0.size, _ny * arg0.size))
            {
                arg0.far[_n] = arg0.far[_c] + 1;
                array_push(arg0.todo, _n);
            }
            else
            {
                arg0.far[_n] = -2;
            }
        }
    }
};

// how many steps it is from here, -1 when we cant know
mp_way_far = function(arg0, arg1, arg2)
{
    var _cx = round(arg1 / arg0.size);
    var _cy = round(arg2 / arg0.size);
    var _best = -1;
    for (var i = -2; i <= 2; i++)
    {
        for (var j = -2; j <= 2; j++)
        {
            var _x = _cx + i;
            var _y = _cy + j;
            if (_x < 0 || _y < 0 || _x >= arg0.w || _y >= arg0.h)
            {
                continue;
            }
            var _f = arg0.far[(_y * arg0.w) + _x];
            if (_f >= 0 && (_best == -1 || _f < _best))
            {
                _best = _f;
            }
        }
    }
    return _best;
};

// a place in the middle of a room where u can stand
mp_room_spot = function(arg0)
{
    var _l = obj_skeld_fx.lamps[arg0];
    for (var _r = 0; _r < (_l[2] * 0.45); _r += 12)
    {
        for (var _d = 0; _d < 360; _d += 30)
        {
            var _x = _l[0] + lengthdir_x(_r, _d);
            var _y = _l[1] + lengthdir_y(_r, _d);
            if (mp_way_free(_x, _y))
            {
                return [_x, _y];
            }
        }
    }
    return undefined;
};

global.mp_simon_step = function(arg0)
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
            wait = random_range(3, 6);
            goal = 0;
            last = -1;
            left = 0;
            full = 1;
            won = false;
            way = undefined;
            ax = 0;
            ay = 0;
        }
        if (!_live)
        {
            st = 0;
            way = undefined;
            wait = max(wait, 5);
            exit;
        }
        t += _dt;
        var _p = obj_player;
        switch (st)
        {
            case 0:
                wait -= _dt;
                if (wait > 0)
                {
                    break;
                }
                if (way == undefined)
                {
                    goal = irandom(array_length(obj_skeld_fx.room_names) - 1);
                    var _l = obj_skeld_fx.lamps[goal];
                    if (goal == last || point_distance(_p.x, _p.y, _l[0], _l[1]) < max(230, _l[2]))
                    {
                        break;
                    }
                    var _s = _m.mp_room_spot(goal);
                    if (_s == undefined)
                    {
                        break;
                    }
                    way = _m.mp_way_new(_s[0], _s[1]);
                }
                _m.mp_way_run(way, 700);
                if (way.done)
                {
                    var _far = _m.mp_way_far(way, _p.x, _p.y) * way.size;
                    // too far is no fun, and somewhere we cant walk to is mean
                    if (_far <= 0 || _far > 1900)
                    {
                        way = undefined;
                        wait = 0.1;
                        break;
                    }
                    last = goal;
                    full = ((_far / max(60, _p.move_speed * 60)) * global.by_mode(1.7, 1.35, 1.15)) + global.by_mode(5, 3, 2);
                    full *= _m.mp_game_time();
                    // the smoke rooms take a while
                    full += (global.mp_map == 2) ? 4 : 0;
                    left = full;
                    st = 1;
                    t = 0;
                    ax = _p.x;
                    ay = _p.y;
                    audio_play_sound(snd_warning, 1, false);
                }
                break;
            case 1:
                left -= _dt;
                var _l = obj_skeld_fx.lamps[goal];
                won = point_distance(_p.x, _p.y, _l[0], _l[1]) < (_l[2] * 0.55);
                if (won || left <= 0)
                {
                    st = 2;
                    t = 0;
                    if (won)
                    {
                        audio_play_sound(snd_ding, 1, false);
                    }
                    else
                    {
                        _m.mp_ow("SIMON SAYS");
                    }
                    break;
                }
                // the arrow shows the real way, around the walls
                var _far = _m.mp_way_far(way, _p.x, _p.y);
                if (_far > 0)
                {
                    var _x = clamp(round(_p.x / way.size), 2, way.w - 3);
                    var _y = clamp(round(_p.y / way.size), 2, way.h - 3);
                    repeat (9)
                    {
                        var _bx = _x;
                        var _by = _y;
                        var _best = 999999;
                        for (var i = -1; i <= 1; i++)
                        {
                            for (var j = -1; j <= 1; j++)
                            {
                                var _f = way.far[(clamp(_y + j, 0, way.h - 1) * way.w) + clamp(_x + i, 0, way.w - 1)];
                                if (_f >= 0 && _f < _best)
                                {
                                    _best = _f;
                                    _bx = clamp(_x + i, 0, way.w - 1);
                                    _by = clamp(_y + j, 0, way.h - 1);
                                }
                            }
                        }
                        _x = _bx;
                        _y = _by;
                    }
                    ax = lerp(ax, _x * way.size, 0.25);
                    ay = lerp(ay, _y * way.size, 0.25);
                }
                if (floor(left) != floor(left + _dt) && left < 5)
                {
                    _m.blip(snd_menuclick, 1.6);
                }
                break;
            case 2:
                if (t > 1.6)
                {
                    st = 0;
                    way = undefined;
                    wait = random_range(14, 24) * global.by_mode(1.3, 1, 0.75);
                }
                break;
        }
    }
};

// the round toy with 4 colours
mp_simon_toy = function(arg0, arg1, arg2, arg3)
{
    var _cols = [ #32D25A, #FF3C46, #3C8CFF, #FFD732];
    draw_circle_color(arg0, arg1, arg2 + 4, c_black, c_black, false);
    for (var q = 0; q < 4; q++)
    {
        var _c = (q == arg3) ? merge_color(_cols[q], c_white, 0.45) : merge_color(_cols[q], c_black, 0.25);
        for (var i = 0; i < 6; i++)
        {
            var _a = (q * 90) + 5 + (i * 13.3);
            draw_triangle_color(arg0, arg1, arg0 + lengthdir_x(arg2, _a), arg1 + lengthdir_y(arg2, _a), arg0 + lengthdir_x(arg2, _a + 13.4), arg1 + lengthdir_y(arg2, _a + 13.4), _c, _c, _c, false);
        }
    }
    draw_circle_color(arg0, arg1, arg2 * 0.42, c_black, c_black, false);
    draw_circle_color(arg0 - (arg2 * 0.15), arg1 - (arg2 * 0.05), arg2 * 0.09, c_white, c_white, false);
    draw_circle_color(arg0 + (arg2 * 0.15), arg1 - (arg2 * 0.05), arg2 * 0.09, c_white, c_white, false);
    draw_line_width_color(arg0 - (arg2 * 0.16), arg1 + (arg2 * 0.17), arg0 + (arg2 * 0.16), arg1 + (arg2 * 0.17), 3, c_white, c_white);
};

mp_simon_draw = function(arg0, arg1)
{
    var _row = 0;
    with (obj_mp_simon)
    {
        if (!variable_instance_exists(id, "st") || st == 0)
        {
            continue;
        }
        var _m = other;
        var _in = 1 - power(1 - clamp(t / 0.3, 0, 1), 3);
        var _y = lerp(-90, (arg1 * 0.15) + (_row * 92), (st == 2) ? (1 - clamp((t - 1.3) / 0.3, 0, 1)) : _in);
        var _x = arg0 / 2;
        _row++;
        draw_set_alpha(0.82);
        draw_roundrect_color_ext(_x - 300, _y - 42, _x + 300, _y + 42, 24, 24, #14121E, #14121E, false);
        draw_set_alpha(1);
        _m.mp_simon_toy(_x - 300, _y, 46, floor(t * 5) % 4);
        draw_set_halign(fa_center);
        if (st == 2)
        {
            _m.menu_text(_x + 24, _y, won ? "SIMON IS HAPPY" : "SIMON IS NOT HAPPY", 38, won ? 7922175 : 3984895);
            continue;
        }
        var _k = clamp(left / full, 0, 1);
        _m.menu_text(_x + 24, _y - 18, "SIMON SAYS: GO TO " + string_upper(obj_skeld_fx.room_names[goal]), 30, 16777215);
        var _c = merge_color(#FF3C3C, #50DC78, _k);
        draw_roundrect_color_ext(_x - 230, _y + 6, _x + 278, _y + 30, 10, 10, c_black, c_black, false);
        draw_roundrect_color_ext(_x - 227, _y + 9, (_x - 227) + max(8, 502 * _k), _y + 27, 8, 8, _c, _c, false);
        _m.menu_text(_x + 24, _y + 18, string(ceil(left)), 22, 16777215);
        // which way
        var _cam = global.game_camera;
        var _z = arg0 / camera_get_view_width(_cam);
        var _px = (obj_player.x - camera_get_view_x(_cam)) * _z;
        var _py = (obj_player.y - camera_get_view_y(_cam)) * _z;
        var _d = point_direction(obj_player.x, obj_player.y, ax, ay);
        var _o = 96 + (sin(t * 8) * 6);
        for (var i = 0; i < 2; i++)
        {
            var _b = (i == 0) ? 40 : 29;
            var _tx = _px + lengthdir_x(_o + ((i == 0) ? 8 : 0), _d);
            var _ty = _py + lengthdir_y(_o + ((i == 0) ? 8 : 0), _d);
            var _q = (i == 0) ? c_black : #50DC78;
            draw_triangle_color(_tx, _ty, _tx + lengthdir_x(_b, _d + 148), _ty + lengthdir_y(_b, _d + 148), _tx + lengthdir_x(_b, _d - 148), _ty + lengthdir_y(_b, _d - 148), _q, _q, _q, false);
        }
    }
};

// ================= QUICK TIME =================
// letters that arent already used for something
mp_qte_letters = function()
{
    var _used = [];
    var _names = variable_struct_get_names(global.keys);
    for (var i = 0; i < array_length(_names); i++)
    {
        array_push(_used, variable_struct_get(global.keys, _names[i]));
    }
    var _out = [];
    var _all = "RTGZXCVBYH";
    for (var i = 1; i <= string_length(_all); i++)
    {
        var _k = ord(string_char_at(_all, i));
        if (!array_contains(_used, _k))
        {
            array_push(_out, _k);
        }
    }
    return _out;
};

global.mp_qte_step = function(arg0)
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
            wait = random_range(5, 9);
            keys = [];
            at = 0;
            lim = 1;
            left = 1;
            bad = 0;
            won = false;
            visits = 0;
        }
        if (!_live)
        {
            if (st != 0)
            {
                st = 0;
                wait = 6;
            }
            if (_m.mp_mini == id)
            {
                _m.mp_mini = -4;
            }
            exit;
        }
        t += _dt;
        bad = max(0, bad - (_dt * 4));
        switch (st)
        {
            case 0:
                wait -= _dt;
                if (wait <= 0 && !_m.mp_femme_due() && _m.mp_mini_free())
                {
                    var _can = _m.mp_qte_letters();
                    if (array_length(_can) < 2)
                    {
                        wait = 20;
                        break;
                    }
                    _m.mp_mini = id;
                    st = 1;
                    t = 0;
                    at = 0;
                    keys = [];
                    var _n = global.by_mode(4, 6, 8) + min(3, visits div 2);
                    visits++;
                    for (var i = 0; i < _n; i++)
                    {
                        var _k = _can[irandom(array_length(_can) - 1)];
                        while (i > 0 && _k == keys[i - 1])
                        {
                            _k = _can[irandom(array_length(_can) - 1)];
                        }
                        keys[i] = _k;
                    }
                    audio_sound_pitch(audio_play_sound(snd_warning, 1, false), 1.7);
                }
                break;
            case 1:
                if (t > 1.1)
                {
                    st = 2;
                    t = 0;
                    lim = global.by_mode(1.5, 1.05, 0.8) * _m.mp_game_time();
                    left = lim + 0.35;
                }
                break;
            case 2:
                left -= _dt;
                var _hit = keyboard_check_pressed(keys[at]);
                if (!_hit)
                {
                    var _can = _m.mp_qte_letters();
                    for (var i = 0; i < array_length(_can); i++)
                    {
                        if (keyboard_check_pressed(_can[i]))
                        {
                            left -= 0.25;
                            bad = 1;
                            _m.blip(snd_huh, 1.4);
                        }
                    }
                }
                else
                {
                    audio_sound_pitch(audio_play_sound(snd_ding, 1, false, 0.7), 1 + (at * 0.07));
                    at++;
                    lim = max(global.by_mode(1.1, 0.72, 0.55) * _m.mp_game_time(), lim * 0.95);
                    left = lim;
                }
                if (at >= array_length(keys) || left <= 0)
                {
                    won = at >= array_length(keys);
                    st = 3;
                    t = 0;
                    if (won)
                    {
                        audio_play_sound(snd_parry, 1, false);
                    }
                    else
                    {
                        _m.mp_ow("QUICK TIME");
                    }
                }
                break;
            case 3:
                if (t > 1.2)
                {
                    st = 0;
                    wait = random_range(15, 26) * global.by_mode(1.3, 1, 0.75);
                    _m.mp_mini = -4;
                }
                break;
        }
    }
};

mp_keycap = function(arg0, arg1, arg2, arg3, arg4)
{
    var _r = arg2 / 2;
    draw_roundrect_color_ext(arg0 - _r - 4, arg1 - _r - 4, arg0 + _r + 4, arg1 + _r + 10, 14, 14, c_black, c_black, false);
    draw_roundrect_color_ext(arg0 - _r, arg1 - _r, arg0 + _r, arg1 + _r + 6, 12, 12, merge_color(arg4, c_black, 0.45), merge_color(arg4, c_black, 0.45), false);
    draw_roundrect_color_ext(arg0 - _r, arg1 - _r, arg0 + _r, arg1 + _r - 3, 12, 12, arg4, arg4, false);
    menu_text(arg0, arg1 - 1, arg3, arg2 * 0.62, 16777215);
};

mp_qte_draw = function(arg0, arg1)
{
    with (obj_mp_qte)
    {
        if (!variable_instance_exists(id, "st") || st == 0)
        {
            continue;
        }
        var _m = other;
        var _x = arg0 / 2;
        var _y = arg1 * 0.71;
        draw_set_halign(fa_center);
        if (st == 1)
        {
            _m.menu_text(_x, _y, "QUICK!! PRESS THE KEYS", 54 + (sin(t * 24) * 4), 5298175);
            continue;
        }
        if (st == 3)
        {
            _m.menu_text(_x, _y, won ? "FAST!!" : "TOO SLOW", 72 * (1 + max(0, 0.4 - (t * 2))), won ? 7922175 : 3984895);
            continue;
        }
        var _j = bad * 10;
        for (var i = at; i < min(array_length(keys), at + 5); i++)
        {
            var _now = i == at;
            var _kx = _x + ((i - at) * 96) + ((i > at) ? 34 : 0);
            draw_set_alpha(_now ? 1 : (0.85 - ((i - at) * 0.16)));
            _m.mp_keycap(_kx + (_now ? random_range(-_j, _j) : 0), _y, _now ? 96 : 60, global.mp_qte_name(keys[i]), _now ? ((bad > 0.2) ? #E62832 : #7846E6) : #464155);
            draw_set_alpha(1);
        }
        // the ring closes in on the key
        var _k = clamp(left / lim, 0, 1);
        global.ink_ring(_x, _y, 62 + (70 * _k), 6, merge_color(#FF3232, #50FF8C, _k), 1.4, 8);
        _m.menu_text(_x, _y - 74, string(at) + "/" + string(array_length(keys)), 26, 16777215);
    }
};

// ================= A SHORT =================
mp_short_names = [["@sussyclips", "TINKY WINKY CAUGHT IN 4K"], ["@amogusfacts", "wait for it..."], ["@hussgaming", "he did NOT see that coming"], ["@crewmate.daily", "POV: ur the last one"], ["@realflowery", "day 47 of hitting people"], ["@ventlife", "3 vents u didnt know about"]];
mp_short_go = function()
{
    var _w = mp_short_names[irandom(array_length(mp_short_names) - 1)];
    mp_short =
    {
        time: 0,
        long: 12,
        win: false,
        who: _w[0],
        what: _w[1],
        likes: irandom_range(12, 980),
        talk: irandom_range(100, 9900),
        liked: 0
    };
    audio_sound_pitch(audio_play_sound(snd_ding, 1, false), 1.6);
};

mp_short_tick = function(arg0)
{
    if (mp_short != undefined)
    {
        mp_short.time += arg0;
        if (mp_vote != undefined || mp_intro != undefined || global.mp_arena || mp_over)
        {
            mp_short.time = max(mp_short.time, mp_short.long - 0.3);
        }
        if (mp_short.time >= mp_short.long)
        {
            mp_short = undefined;
            mp_short_wait = random_range(80, 130);
        }
        exit;
    }
    if (mp_live() && mp_round >= 3 && global.mp_sp != 1)
    {
        mp_short_wait -= (arg0 * mp_opt_ev());
        if (mp_short_wait <= 0)
        {
            if (irandom(1) == 0)
            {
                mp_short_go();
            }
            else
            {
                mp_win_go();
            }
        }
    }
};

// the short covers everything but these: kreekcraft, the soul box and femme soule
mp_short_over = function(arg0, arg1)
{
    if (mp_short.win)
    {
        exit;
    }
    var _photo = global.whip_photo;
    global.whip_photo = true;
    with (obj_kreekcraft)
    {
        event_perform(ev_draw, ev_gui);
    }
    with (obj_popups)
    {
        // only the box, the ads stay behind the short
        var _ads = popups;
        popups = [];
        event_perform(ev_draw, ev_gui);
        popups = _ads;
    }
    global.whip_photo = _photo;
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_font(fnt_pink);
    draw_set_valign(fa_middle);
    mp_femme_draw(arg0, arg1);
    mp_pause_draw(arg0, arg1);
    draw_set_halign(fa_left);
};

mp_short_draw = function(arg0, arg1)
{
    if (mp_short == undefined)
    {
        exit;
    }
    var _s = mp_short;
    if (_s.win)
    {
        if (_s.time > 0.3 && _s.time < 3)
        {
            draw_set_halign(fa_center);
            menu_text(arg0 / 2, 170, "NO MORE FULLSCREEN", 40, 5298175);
        }
        exit;
    }
    var _k = clamp(_s.time / 0.4, 0, 1) * clamp((_s.long - _s.time) / 0.3, 0, 1);
    _k = 1 - power(1 - _k, 3);
    var _half = ((arg1 * 9) / 16) / 2;
    var _l = lerp(-10, (arg0 / 2) - _half, _k);
    var _r = lerp(arg0 + 10, (arg0 / 2) + _half, _k);
    draw_rectangle_color(-60, -60, _l, arg1 + 60, #0F0F0F, #0F0F0F, #0F0F0F, #0F0F0F, false);
    draw_rectangle_color(_r, -60, arg0 + 60, arg1 + 60, #0F0F0F, #0F0F0F, #0F0F0F, #0F0F0F, false);
    if (_k < 0.98)
    {
        exit;
    }
    // darker at the bottom, so the text is readable
    draw_set_alpha(0.5);
    draw_rectangle_color(_l, arg1 - 230, _r, arg1 - 110, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    // top
    draw_set_halign(fa_left);
    menu_text(_l + 16, 30, "Shorts", 26, 16777215);
    draw_circle_color(_r - 60, 28, 9, c_white, c_white, true);
    draw_line_width_color(_r - 54, 35, _r - 47, 42, 3, c_white, c_white);
    for (var i = 0; i < 3; i++)
    {
        draw_circle_color(_r - 20, 20 + (i * 9), 2.6, c_white, c_white, false);
    }
    // u still have to see ur hearts
    gpu_set_tex_filter(true);
    for (var i = 0; i < obj_player.player_health; i++)
    {
        draw_sprite_ext(spr_heart, 0, _l + 28 + (i * 40), 70, 0.13, 0.13, 0, c_white, 1);
    }
    gpu_set_tex_filter(false);
    // the buttons on the side
    var _words = [string(_s.likes + ((_s.time > 5) ? 1 : 0)) + "K", "Dislike", string(_s.talk), "Share", "Remix"];
    draw_set_halign(fa_center);
    for (var i = 0; i < 5; i++)
    {
        var _x = _r - 34;
        var _y = (arg1 * 0.34) + (i * 68);
        var _on = i == 0 && _s.time > 5;
        draw_set_alpha(0.55);
        draw_circle_color(_x, _y, 23, _on ? c_white : #323232, _on ? c_white : #323232, false);
        draw_set_alpha(1);
        var _c = _on ? #0F0F0F : c_white;
        switch (i)
        {
            case 0:
            case 1:
                var _f = (i == 0) ? 1 : -1;
                draw_rectangle_color(_x - 11, _y - 2, _x - 6, _y + 10, _c, _c, _c, _c, false);
                draw_roundrect_color_ext(_x - 3, _y - 3, _x + 11, _y + 10, 5, 5, _c, _c, false);
                draw_triangle_color(_x - 3, _y - (3 * _f), _x + 6, _y - (3 * _f), _x + 3, _y - (14 * _f), _c, _c, _c, false);
                break;
            case 2:
                draw_roundrect_color_ext(_x - 12, _y - 10, _x + 12, _y + 6, 6, 6, _c, _c, false);
                draw_triangle_color(_x - 6, _y + 5, _x + 4, _y + 5, _x - 7, _y + 13, _c, _c, _c, false);
                break;
            case 3:
                draw_line_width_color(_x - 11, _y + 8, _x, _y - 1, 5, _c, _c);
                draw_triangle_color(_x - 2, _y - 11, _x - 2, _y + 9, _x + 13, _y - 1, _c, _c, _c, false);
                break;
            case 4:
                draw_circle_color(_x - 5, _y + 6, 5, _c, _c, false);
                draw_line_width_color(_x, _y + 6, _x, _y - 11, 3, _c, _c);
                draw_line_width_color(_x, _y - 10, _x + 9, _y - 7, 4, _c, _c);
                break;
        }
        menu_text(_x, _y + 35, _words[i], 13, 16777215);
    }
    // who made it
    draw_set_halign(fa_left);
    var _y = arg1 - 196;
    draw_circle_color(_l + 32, _y, 18, #FF3C46, #FF3C46, false);
    mp_fit(spr_crewmate, _l + 32, _y, 28);
    menu_text(_l + 58, _y, _s.who, 18, 16777215);
    var _bx = _l + 66 + (string_length(_s.who) * 11);
    draw_roundrect_color_ext(_bx, _y - 14, _bx + 92, _y + 14, 26, 26, c_white, c_white, false);
    draw_set_font(fnt_pink);
    draw_set_halign(fa_center);
    draw_set_color(#0F0F0F);
    var _z = 13 / string_height("A");
    draw_text_transformed(_bx + 46, _y, "Subscribe", _z, _z, 0);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    menu_text(_l + 16, _y + 36, _s.what, 17, 16777215);
    menu_text(_l + 16, _y + 60, "#amogus #fyp #shorts", 14, 16768110);
    // how far the video is
    var _p = clamp(_s.time / _s.long, 0, 1);
    draw_rectangle_color(_l, arg1 - 6, _r, arg1, #5A5A5A, #5A5A5A, #5A5A5A, #5A5A5A, false);
    draw_rectangle_color(_l, arg1 - 6, lerp(_l, _r, _p), arg1, c_red, c_red, c_red, c_red, false);
};

// ================= EVIL SCARY, ON THE MAP =================
mp_scream = -1;
global.mp_big_hit = false;
mp_scary = function(arg0)
{
    if (mp_scream != -1)
    {
        audio_stop_sound(mp_scream);
    }
    mp_scream = audio_play_sound(snd_evilscary, 1, false);
    audio_sound_pitch(mp_scream, arg0);
};

mp_e_begin = function()
{
    var _d = random(360);
    mp_b.x = clamp(obj_player.x + lengthdir_x(330, _d), 60, room_width - 60);
    mp_b.y = clamp(obj_player.y + lengthdir_y(330, _d), 60, room_height - 60);
    mp_b.rx = mp_b.x;
    mp_b.ry = mp_b.y;
    mp_b.tx = mp_b.x;
    mp_b.ty = mp_b.y;
    mp_b.tail = [];
    instance_create_depth(0, 0, 330, obj_mp_boss);
    audio_sound_pitch(mus_cacophony, 0.72);
};

mp_e_end = function()
{
    mp_b_clean();
    if (global.mp_down)
    {
        mp_revive(9, "U ARE BACK");
    }
    with (obj_player)
    {
        player_health = max_health;
        heart_gain = 0;
    }
    mp_tired = 0;
    audio_play_sound(snd_heal, 1, false);
    mp_say("U SURVIVED EVIL SCARY! ROUND " + string(mp_round) + " DONE");
};

// who it wants. walking goes for the closest one, a charge picks anybody
mp_e_prey = function(arg0)
{
    var _best = undefined;
    var _can = [];
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (_p.ok && _p.seen && (_p.flags & 2) == 0)
        {
            array_push(_can, _p);
            if (_best == undefined || point_distance(_p.px, _p.py, mp_b.x, mp_b.y) < point_distance(_best.px, _best.py, mp_b.x, mp_b.y))
            {
                _best = _p;
            }
        }
    }
    if (arg0 && array_length(_can) > 1)
    {
        _best = _can[irandom(array_length(_can) - 1)];
    }
    return _best;
};

// it flies up and comes down on the closest one
mp_e_aim = function(arg0)
{
    var _b = mp_b;
    _b.st = 4;
    _b.wait = arg0;
    _b.prey = mp_e_prey(false);
    _b.vx = 0;
    _b.vy = 0;
    if (_b.prey != undefined)
    {
        _b.lx = _b.prey.px;
        _b.ly = _b.prey.py;
    }
};

// like in die of death: 6 slow bounces, a stall alarm, 8 or 9 quick bounces that get faster.
// the time after that it flies up and blitzes 8 times instead, then the quick bounces again
// st: 0 slow bounces, 1 alarm, 2 blitz, 3 quick bounces, 4 up in the air, 5 stunned
mp_b_evil = function(arg0)
{
    var _b = mp_b;
    var _hard = global.by_mode(0.8, 1, 1.15) * (1 + (0.1 * mp_have[47]) + (0.08 * max(0, (mp_round - 25) div 30)));
    // it gets angrier when there are less amogus left
    var _rage = clamp(1 - (global.amongu / max(1, global.amogu_total)), 0, 1);
    _b.wait -= arg0;
    _b.z = clamp(_b.z + (((_b.st == 4) ? 6 : -8) * arg0), 0, 1);
    if (_b.st == 4)
    {
        // it follows u until right before it goes, and it knows where u are running
        var _p = _b.prey;
        if (_p == undefined || !_p.ok || (_p.flags & 2) != 0)
        {
            _p = mp_e_prey(false);
            _b.prey = _p;
            if (_p != undefined)
            {
                _b.lx = _p.px;
                _b.ly = _p.py;
            }
        }
        if (_p != undefined && _b.wait > 0.2 && arg0 > 0)
        {
            var _k = min(1, arg0 * 7);
            _b.vx = lerp(_b.vx, clamp((_p.px - _b.lx) / arg0, -450, 450), _k);
            _b.vy = lerp(_b.vy, clamp((_p.py - _b.ly) / arg0, -450, 450), _k);
            _b.lx = _p.px;
            _b.ly = _p.py;
            var _far = min(500, point_distance(_b.x, _b.y, _p.px, _p.py));
            var _lead = (0.2 + (_far / 1150)) * 0.6;
            var _dir = point_direction(_b.x, _b.y, _p.px + (_b.vx * _lead), _p.py + (_b.vy * _lead));
            var _go = clamp(_far + 150, 280, 620);
            _b.tx = clamp(_b.x + lengthdir_x(_go, _dir), 30, room_width - 30);
            _b.ty = clamp(_b.y + lengthdir_y(_go, _dir), 30, room_height - 30);
        }
    }
    if (_b.st == 2)
    {
        var _step = 1150 * _hard * (1 + (0.04 * (8 - _b.n))) * arg0;
        if (point_distance(_b.x, _b.y, _b.tx, _b.ty) > _step)
        {
            var _dir = point_direction(_b.x, _b.y, _b.tx, _b.ty);
            _b.x += lengthdir_x(_step, _dir);
            _b.y += lengthdir_y(_step, _dir);
            exit;
        }
        _b.x = _b.tx;
        _b.y = _b.ty;
        _b.n--;
        if (_b.n > 0)
        {
            mp_e_aim(max(0.3, 0.56 - (0.03 * (8 - _b.n)) - (0.06 * _rage)));
        }
        else
        {
            _b.st = 0;
            _b.wait = 1;
        }
        exit;
    }
    if (_b.wait > 0)
    {
        exit;
    }
    switch (_b.st)
    {
        case 0:
        case 3:
            var _p = mp_e_prey(false);
            var _tx = (_p == undefined) ? obj_player.x : _p.px;
            var _ty = (_p == undefined) ? obj_player.y : _p.py;
            var _dir = point_direction(_b.x, _b.y, _tx, _ty);
            var _far = min((_b.st == 3) ? 86 : 70, point_distance(_b.x, _b.y, _tx, _ty));
            _b.x += lengthdir_x(_far, _dir);
            _b.y += lengthdir_y(_far, _dir);
            if (_b.st == 3)
            {
                _b.n--;
                _b.wait = lerp(0.14, 0.3, clamp(_b.n / 8, 0, 1)) / _hard;
                if (_b.n <= 0)
                {
                    _b.st = 0;
                    _b.wait = 1;
                }
                break;
            }
            _b.turn++;
            // u run 210 a second, it stays a tiny bit under or over that
            _b.wait = 70 / min(230, 185 * _hard * (1 + (0.2 * _rage)));
            if (_b.turn >= 6)
            {
                _b.turn = 0;
                _b.back++;
                if ((_b.back % 2) == 1)
                {
                    _b.st = 1;
                    _b.wait = 1.2;
                }
                else
                {
                    _b.n = 8;
                    mp_e_aim(0.8);
                }
            }
            break;
        case 1:
            _b.st = 3;
            _b.n = irandom_range(8, 9);
            break;
        case 4:
            _b.st = 2;
            break;
        case 5:
            // that only made it angry
            _b.turn = 0;
            _b.st = 1;
            _b.wait = 0.8;
            break;
    }
};

// the real pictures in pieces: ball, eyes, mouth and 2 hands that grab
// x, y, size, where it looks, how far it reaches (0-1), how open the mouth is (0-1), color
mp_es_draw = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6 = c_white)
{
    var _t = current_time / 1000;
    var _al = draw_get_alpha();
    var _cx = lengthdir_x(1, arg3);
    var _cy = lengthdir_y(1, arg3);
    // the hands are made for looking left
    var _f = (_cx > 0) ? -1 : 1;
    var _turn = angle_difference(arg3, (_f == 1) ? 180 : 0) * arg4;
    var _hand = (floor(_t * lerp(2.5, 9, arg4)) % 2);
    var _s = arg2;
    var _jx = random_range(-1.6, 1.6) * _s;
    var _jy = random_range(-1.6, 1.6) * _s;
    var _far = arg4 * (34 + (10 * sin(_t * 17)));
    var _bob = 5 * sin(_t * 5);
    draw_sprite_ext(spr_es_left, _hand, arg0 + ((_f * (-48 + (4 * sin(_t * 4)))) * _s) + (_cx * _far * _s) + _jx, arg1 + ((44 + _bob) * _s) + (_cy * _far * _s) + _jy, _s * _f, _s, _turn + (6 * sin(_t * 6)), arg6, _al);
    draw_sprite_ext(spr_es_ball, 0, arg0, arg1, _s * (1 + (0.03 * sin(_t * 8))), _s * (1 - (0.03 * sin(_t * 8))), 0, arg6, _al);
    // the face slides over the ball to look at u
    var _shake = arg5 * 2.5 * _s;
    var _fx = arg0 + (_cx * 24 * _s) + random_range(-_shake, _shake);
    var _fy = arg1 + (_cy * 17 * _s) + random_range(-_shake, _shake);
    draw_sprite_ext(spr_es_eyes, 0, _fx, _fy - ((13 + (arg5 * 9)) * _s), _s * _f * (1 + (arg5 * 0.3)), _s * (1 + (arg5 * 0.9)), 0, arg6, _al);
    draw_sprite_ext(spr_es_mouth, 0, _fx, _fy + ((29 - (arg5 * 3)) * _s), _s * _f * (1 + (arg5 * 0.5)), _s * (1 + (arg5 * (1.1 + (0.35 * sin(_t * 31))))), 0, arg6, _al);
    draw_sprite_ext(spr_es_right, (_hand + 1) % 2, arg0 - ((_f * -78) * _s) + (_cx * _far * 1.5 * _s) - _jx, arg1 + ((34 - _bob) * _s) + (_cy * _far * 1.3 * _s) + _jy, _s * _f * (1 + (arg4 * 0.2)), _s * (1 + (arg4 * 0.2)), (_turn * 0.6) - (7 * sin(_t * 5)), arg6, _al);
};

mp_e_tick = function(arg0)
{
    var _b = mp_b;
    if (global.amongu <= 0)
    {
        mp_e_end();
        exit;
    }
    if (mp_host && mp_vote == undefined)
    {
        mp_b_evil(arg0);
    }
    if (_b.old_st != _b.st)
    {
        switch (_b.st)
        {
            case 0:
                _b.side = 0;
                break;
            case 1:
                audio_play_sound(snd_es_stall, 1, false, 0.9);
                break;
            case 2:
                audio_sound_pitch(audio_play_sound(snd_dash, 1, false), 0.55);
                global.fx_shake(8, 0.2);
                break;
            case 3:
                mp_scary(0.85);
                break;
            case 4:
                _b.side++;
                audio_sound_pitch(audio_play_sound(snd_es_strum, 1, false, 0.9), 0.94 + (0.06 * _b.side));
                break;
        }
        _b.old_st = _b.st;
    }
    if ((_b.st == 0 || _b.st == 3) && point_distance(_b.rx, _b.ry, _b.x, _b.y) > 30 && _b.old_far <= 30)
    {
        var _near = clamp(1 - (point_distance(obj_player.x, obj_player.y, _b.x, _b.y) / 700), 0, 1);
        audio_sound_pitch(audio_play_sound(snd_hit2, 1, false, 0.5 * _near), 0.6 + (_near * 0.8));
    }
    _b.old_far = point_distance(_b.rx, _b.ry, _b.x, _b.y);
    var _ox = _b.rx;
    var _oy = _b.ry;
    var _k = (_b.st == 2) ? 0.7 : ((_b.st == 3) ? 0.5 : 0.3);
    _b.rx = lerp(_b.rx, _b.x, _k);
    _b.ry = lerp(_b.ry, _b.y, _k);
    _b.rz = lerp(_b.rz, _b.z, 0.4);
    if (_b.st == 2 || (_b.st == 3 && _b.old_far > 12))
    {
        array_push(_b.tail, [_b.rx, _b.ry, 1]);
    }
    for (var i = array_length(_b.tail) - 1; i >= 0; i--)
    {
        _b.tail[i][2] -= (arg0 * 3.5);
        if (_b.tail[i][2] <= 0)
        {
            array_delete(_b.tail, i, 1);
        }
    }
    var _p = obj_player;
    // its fast, so check the whole way it went and not only where it is now
    var _len = max(0.01, sqr(_b.rx - _ox) + sqr(_b.ry - _oy));
    var _at = clamp((((_p.x - _ox) * (_b.rx - _ox)) + ((_p.y - _oy) * (_b.ry - _oy))) / _len, 0, 1);
    if (_b.st != 5 && _b.st != 4 && _b.rz < 0.6 && point_distance(_p.x, _p.y, lerp(_ox, _b.rx, _at), lerp(_oy, _b.ry, _at)) < 42)
    {
        if (mp_hit("EVIL SCARY"))
        {
            // a third of the max hearts, and the blitz always takes 2
            global.mp_big_hit = _b.st == 2 || _p.max_health > 3;
            if (_p.taunt_timer > (_p.taunt_duration - _p.parry_window_time))
            {
                // a good taunt stuns it
                mp_b_deal(0, true);
            }
            else
            {
                mp_scare = 0.55;
                mp_scary(1.3);
            }
        }
    }
};

mp_e_draw = function()
{
    var _b = mp_b;
    var _look = point_direction(_b.rx, _b.ry, obj_player.x, obj_player.y);
    if (_b.st == 2 || _b.st == 4)
    {
        _look = point_direction(_b.rx, _b.ry, _b.tx, _b.ty);
        // it goes here
        draw_set_alpha((_b.st == 2) ? 0.12 : (0.28 + (0.16 * sin(_b.clock * 30))));
        draw_line_width_color(_b.rx, _b.ry, _b.tx, _b.ty, 64, #FF1420, #640008);
        draw_set_alpha(1);
        global.ink_dash(_b.rx, _b.ry, _b.tx, _b.ty, 3, 255, 26, current_time * 0.1);
    }
    var _hop = min(18, point_distance(_b.rx, _b.ry, _b.x, _b.y) * 0.3);
    var _y = _b.ry - (_b.rz * 70) - ((_b.st == 2) ? 0 : _hop);
    var _small = 1 - (0.4 * _b.rz);
    draw_set_alpha(0.45);
    draw_ellipse_color(_b.rx - (30 * _small), _b.ry + 18, _b.rx + (30 * _small), _b.ry + 34, c_black, c_black, false);
    draw_set_alpha(1);
    gpu_set_tex_filter(true);
    for (var i = 0; i < array_length(_b.tail); i++)
    {
        draw_sprite_ext(spr_es_ball, 0, _b.tail[i][0], _b.tail[i][1], 0.33 * _b.tail[i][2], 0.33 * _b.tail[i][2], 0, c_white, _b.tail[i][2] * 0.6);
    }
    global.mp_add();
    draw_circle_color(_b.rx, _y, 105 + (9 * sin(_b.clock * 9)), (_b.st == 1) ? #FF0A0A : #960000, c_black, false);
    gpu_set_blendmode(bm_normal);
    var _mad = (_b.st == 0 || _b.st == 5) ? 0 : 1;
    var _reach = (_b.st == 0) ? 0.35 : ((_b.st == 5) ? 0 : 1);
    var _j = (_b.st == 1) ? 3 : 0;
    mp_es_draw(_b.rx + random_range(-_j, _j), _y + random_range(-_j, _j), 0.36, (_b.st == 5) ? (_b.clock * 700) : _look, _reach, _mad, (_b.st == 5) ? #8C8CB4 : c_white);
    gpu_set_tex_filter(false);
};

// curse: it only runs past
mp_visit_tick = function(arg0)
{
    if (mp_visit != undefined)
    {
        var _v = mp_visit;
        _v.time += arg0;
        if (_v.time > 1.1)
        {
            _v.far += (820 * arg0);
            _v.x = _v.sx + lengthdir_x(_v.far, _v.dir);
            _v.y = _v.sy + lengthdir_y(_v.far, _v.dir);
            if (instance_exists(obj_player) && point_distance(_v.x, _v.y, obj_player.x, obj_player.y) < 34 && mp_hit("EVIL SCARY"))
            {
                mp_scare = 0.55;
            }
        }
        if (_v.far > 1000 || mp_vote != undefined)
        {
            mp_visit = undefined;
        }
        exit;
    }
    if (mp_have[49] <= 0 || mp_b != undefined || !mp_live())
    {
        exit;
    }
    mp_visit_wait -= arg0;
    if (mp_visit_wait <= 0)
    {
        mp_visit_wait = random_range(24, 34);
        var _d = random(360);
        mp_visit =
        {
            time: 0,
            far: 0,
            dir: _d,
            sx: obj_player.x - lengthdir_x(430, _d),
            sy: obj_player.y - lengthdir_y(430, _d),
            x: obj_player.x - lengthdir_x(430, _d),
            y: obj_player.y - lengthdir_y(430, _d)
        };
        mp_scary(1.4);
    }
};

// in the world, on top of the lights
mp_world_draw = function()
{
    if (!mp_win_into)
    {
        mp_dc_smoke();
        mp_snow_draw();
    }
    if (mp_visit == undefined)
    {
        exit;
    }
    var _v = mp_visit;
    if (_v.time < 1.1)
    {
        draw_set_alpha(0.28 + (0.16 * sin(_v.time * 30)));
        draw_line_width_color(_v.sx, _v.sy, _v.sx + lengthdir_x(900, _v.dir), _v.sy + lengthdir_y(900, _v.dir), 56, #FF1420, #640008);
        draw_set_alpha(1);
    }
    gpu_set_tex_filter(true);
    mp_es_draw(_v.x, _v.y, 0.36, _v.dir, 1, 1);
    gpu_set_tex_filter(false);
};

// ================= GREATER CURSES =================
mp_new_round = function()
{
    var _all = max(1, global.amogu_total);
    mp_hurry = 40 + ((_all * 0.8) / (1 + (0.4 * (mp_count() - 1))));
    if (global.mp_map != 0)
    {
        mp_hurry *= 1.25;
    }
    mp_hurry *= global.mp_zoom;
    mp_still = 0;
    mp_visit_wait = max(mp_visit_wait, 10);
};

mp_curse_tick = function(arg0)
{
    mp_snow_time += arg0;
    mp_dc_tick(arg0);
    mp_pocket = max(0, mp_pocket - arg0);
    mp_visit_tick(arg0);
    if (!mp_live())
    {
        mp_still = 0;
        exit;
    }
    mp_nap_tick(arg0);
    if (mp_have[44] > 0)
    {
        mp_hurry -= arg0;
        if (mp_hurry <= 0)
        {
            mp_hurry = 15;
            mp_ow("BEING SLOW");
            mp_say("HURRY UP!!");
        }
    }
    if (mp_have[45] > 0)
    {
        var _p = obj_player;
        var _busy = _p.in_vent || _p.cutscene_frozen || _p.taunt_timer > 0;
        with (obj_pink)
        {
            if (state != "hidden")
            {
                _busy = true;
            }
        }
        if (_busy || point_distance(_p.x, _p.y, mp_still_x, mp_still_y) > 14)
        {
            mp_still = 0;
            mp_still_x = _p.x;
            mp_still_y = _p.y;
        }
        mp_still += arg0;
        if (mp_still >= 4)
        {
            mp_still = 0;
            mp_ow("LAVA SHOES");
        }
    }
};

mp_curse_draw = function(arg0, arg1)
{
    if (!mp_live())
    {
        exit;
    }
    draw_set_halign(fa_center);
    if (mp_have[44] > 0)
    {
        var _red = mp_hurry < 15;
        menu_text(arg0 / 2, 62, string(ceil(mp_hurry)), _red ? (44 + (4 * sin(menu_time * 12))) : 34, _red ? 3984895 : 16777215);
    }
    if (mp_have[45] > 0 && mp_still > 1.5)
    {
        menu_text(arg0 / 2, arg1 * 0.62, "KEEP MOVING!!  " + string(ceil(4 - mp_still)), 40 + (mp_still * 4), 4227327);
    }
};

// lose a level of the 2 cards we have the most of
mp_tax = function()
{
    var _lost = "";
    var _done = -1;
    repeat (2)
    {
        var _best = -1;
        for (var i = 0; i < array_length(mp_deck); i++)
        {
            if (mp_deck[i].when == 0 && i != _done && mp_have[i] > 0 && (_best == -1 || mp_have[i] > mp_have[_best]))
            {
                _best = i;
            }
        }
        if (_best == -1)
        {
            break;
        }
        _done = _best;
        mp_have[_best]--;
        if (_best == 7)
        {
            mp_lives = max(0, mp_lives - 1);
        }
        if (_best == 8)
        {
            mp_less = -1;
        }
        _lost += (((_lost == "") ? "" : " AND ") + mp_deck[_best].name);
    }
    mp_say("TAXES TOOK " + _lost);
};

// curse: somebody extra comes along, just for this round
mp_guests = function(arg0)
{
    if (mp_have[42] <= 0 || global.mp_sp >= 0)
    {
        exit;
    }
    global.mp_seed(11);
    var _who = [];
    repeat (min(6, mp_have[42]))
    {
        repeat (20)
        {
            var _f = arg0.foes[irandom(array_length(arg0.foes) - 1)].enemy;
            if (!mp_foe_banned(_f))
            {
                array_push(_who, _f);
                break;
            }
        }
    }
    global.mp_unseed();
    for (var i = 0; i < array_length(_who); i++)
    {
        arg0.make_foe(_who[i], random(360), false);
    }
};

// ================= THE MAP CAN CHANGE WHILE WE PLAY =================
mp_skeld_walls = [];
global.mp_zoom = 1;
global.mp_amogu_all = 172;

// the walls of the real skeld, before anything touches them
mp_map_keep = function()
{
    if (array_length(mp_skeld_walls) > 0)
    {
        exit;
    }
    var _all = [];
    with (obj_collider)
    {
        array_push(_all, [x, y, image_xscale, image_yscale, image_angle, object_index]);
    }
    mp_skeld_walls = _all;
};

// copy of a list where the first arg1 numbers of everything got bigger
mp_grow = function(arg0, arg1)
{
    var _out = [];
    for (var i = 0; i < array_length(arg0); i++)
    {
        var _one = [];
        for (var j = 0; j < array_length(arg0[i]); j++)
        {
            _one[j] = arg0[i][j] * ((j < arg1) ? global.mp_zoom : 1);
        }
        _out[i] = _one;
    }
    return _out;
};

mp_map_walls = function()
{
    with (obj_collider)
    {
        instance_destroy();
    }
    var _all = (global.mp_map == 2) ? mp_polus_walls : ((global.mp_map == 1) ? mp_mira_walls : mp_skeld_walls);
    var _z = global.mp_zoom;
    for (var i = 0; i < array_length(_all); i++)
    {
        var _w = _all[i];
        var _c = instance_create_layer(_w[0] * _z, _w[1] * _z, "Instances", (array_length(_w) > 5) ? _w[5] : obj_collider);
        _c.image_xscale = _w[2] * _z;
        _c.image_yscale = _w[3] * _z;
        _c.image_angle = _w[4];
    }
};

mp_map_back = function()
{
    var _bg = layer_background_get_id("Background");
    if (_bg != -1)
    {
        layer_background_alpha(_bg, (global.mp_map != 0) ? 0 : 1);
        layer_background_xscale(_bg, global.mp_zoom);
        layer_background_yscale(_bg, global.mp_zoom);
    }
};

// between 2 rounds. everybody gets here with the same map and size
mp_map_now = function(arg0)
{
    var _z = power(1.25, min(3, mp_have[41]));
    if (arg0 == global.mp_map && abs(_z - global.mp_zoom) < 0.01)
    {
        exit;
    }
    var _new = arg0 != global.mp_map;
    var _grow = _z / global.mp_zoom;
    global.mp_map = arg0;
    global.mp_zoom = _z;
    room_width = ceil(mp_map_wide[arg0] * _z);
    room_height = ceil(mp_map_tall[arg0] * _z);
    mp_map_walls();
    mp_map_back();
    if (_new)
    {
        // the skeld has fewer amogu spots than mira
        global.mp_amogu_all = mp_map_many[arg0];
        obj_player.x = mp_map_from[arg0][0] * _z;
        obj_player.y = mp_map_from[arg0][1] * _z;
    }
    else
    {
        obj_player.x *= _grow;
        obj_player.y *= _grow;
    }
    global.amogu_spots = [];
    mp_map_spots = global.mp_map;
    with (obj_skeld_fx)
    {
        instance_destroy();
    }
    instance_create_depth(0, 0, 350, obj_skeld_fx);
    with (obj_vents)
    {
        instance_destroy();
    }
    instance_create_depth(0, 0, 340, obj_vents);
    obj_player.in_vent = false;
    with (obj_events)
    {
        clear_events();
        cup_on = false;
        trap_on = false;
        camel_state = 0;
    }
    with (obj_npc_dead)
    {
        instance_destroy();
    }
    global.find_spots();
    var _all = global.amogu_spots;
    if (array_length(_all) > 0)
    {
        var _list = [obj_npcs, obj_gooby, obj_messibro];
        for (var i = 0; i < 3; i++)
        {
            with (_list[i])
            {
                var _s = _all[irandom(array_length(_all) - 1)];
                x = _s[0];
                y = _s[1];
            }
        }
    }
    mp_look_at(obj_player.x, obj_player.y);
    mp_trail_reset();
    mp_say(_new ? ("NEW MAP: " + mp_map_names[arg0]) : ((_grow > 1) ? "THE MAP GOT BIGGER" : "THE MAP IS SMALLER AGAIN"));
};

// after round 50 it changes, and then every 50 rounds
mp_map_pick = function(arg0)
{
    if (arg0 <= 50 || (arg0 % 50) != 1)
    {
        return global.mp_map;
    }
    var _n = array_length(mp_map_names);
    return (global.mp_map + 1 + irandom(_n - 2)) % _n;
};

// amogu_positions are from when the run started, so they are wrong after the map changes or grows
global.mp_gooby_spot = function()
{
    if (array_length(global.amogu_spots) == 0)
    {
        global.find_spots();
    }
    var _all = (array_length(global.amogu_spots) > 0) ? global.amogu_spots : global.amogu_positions;
    return _all[irandom(array_length(_all) - 1)];
};

global.mp_gooby_time = function()
{
    return global.mp_map_slow[global.mp_map] * global.mp_zoom;
};

// runs once at the start of the room: more amogus than the room has
global.mp_amogu_pad = function()
{
    var _n = array_length(global.amogu_positions);
    global.mp_amogu_all = _n;
    for (var i = _n; i < 420; i++)
    {
        global.amogu_positions[i] = global.amogu_positions[i % _n];
    }
};

mp_foes_tick = function(arg0)
{
    mp_curse_tick(arg0);
    mp_pink_hold();
    mp_short_tick(arg0);
};

mp_foes_draw = function(arg0, arg1)
{
    mp_curse_draw(arg0, arg1);
    mp_femme_draw(arg0, arg1);
    mp_simon_draw(arg0, arg1);
    mp_qte_draw(arg0, arg1);
};

mp_foes_reset = function()
{
    mp_mini = -4;
    mp_short = undefined;
    mp_short_wait = random_range(45, 70);
    mp_visit = undefined;
    mp_visit_wait = 28;
    mp_pocket = 0;
    mp_still = 0;
};

// ================= NO MORE FULLSCREEN =================
// the game turns into a small window on ur desktop, but the foes dont care about the window
mp_win_forced = false;
mp_win_safe = false;
mp_win_surf = -1;
mp_win_glow = -1;
mp_win_into = false;
mp_win_x = 683;
mp_win_y = 384;

mp_win_go = function()
{
    mp_short =
    {
        time: 0,
        long: 14,
        win: true
    };
    mp_win_x = 683;
    mp_win_y = 384;
    if (os_type != 24 && !window_get_fullscreen() && !mp_win_safe)
    {
        mp_win_forced = true;
        window_set_fullscreen(true);
    }
    audio_sound_pitch(audio_play_sound(snd_huh, 1, false), 0.8);
};

// after the event the players own setting comes back
mp_win_on = function()
{
    var _on = mp_short != undefined && mp_short.win && mode == "off" && !mp_paused && room == Skeld && instance_exists(obj_player);
    if (mp_win_forced && (mp_short == undefined || !mp_short.win))
    {
        mp_win_forced = false;
        window_set_fullscreen(fullscreen);
    }
    return _on;
};

mp_win_desk = function()
{
    // a desktop that looks like windows
    draw_rectangle_color(0, 0, 1366, 768, #00101F, #0A3F70, #0B4F86, #001A33, false);
    gpu_set_blendmode(bm_add);
    for (var i = 0; i < 5; i++)
    {
        var _to = -120 + (i * 230);
        draw_triangle_color(930, 250 + (i * 55), 930, 300 + (i * 55), -60, _to, #0F4B78, #0F4B78, c_black, false);
    }
    draw_circle_color(1080, 384, 420, #0F5A8C, c_black, false);
    gpu_set_blendmode(bm_normal);
    for (var i = 0; i < 4; i++)
    {
        var _x = 940 + ((i % 2) * 142);
        var _y = 250 + ((i div 2) * 138);
        draw_rectangle_color(_x, _y, _x + 132, _y + 128, #50BEE6, #A0EBFF, #82D7F8, #3CA0D2, false);
    }
    draw_rectangle_color(0, 728, 1366, 768, #14161E, #14161E, #14161E, #14161E, false);
    for (var i = 0; i < 4; i++)
    {
        var _x = 14 + ((i % 2) * 10);
        var _y = 739 + ((i div 2) * 10);
        draw_rectangle_color(_x, _y, _x + 8, _y + 8, #5AC8FF, #5AC8FF, #5AC8FF, #5AC8FF, false);
    }
    draw_rectangle_color(48, 730, 92, 767, #32343E, #32343E, #32343E, #32343E, false);
    draw_rectangle_color(48, 765, 92, 767, #5AC8FF, #5AC8FF, #5AC8FF, #5AC8FF, false);
    mp_fit(spr_amogu, 70, 747, 28);
};

// arg0-3: where the picture is on the screen
mp_win_post = function(arg0, arg1, arg2, arg3)
{
    var _cam = view_camera[1];
    var _cw = camera_get_view_width(_cam);
    var _ch = camera_get_view_height(_cam);
    var _aw = surface_get_width(application_surface);
    var _ah = surface_get_height(application_surface);
    var _k = clamp(mp_short.time / 0.6, 0, 1) * clamp((mp_short.long - mp_short.time) / 0.5, 0, 1);
    _k = _k * _k * (3 - (2 * _k));
    var _hw = lerp(683, 310, _k);
    var _hh = lerp(384, 195, _k);
    // the window follows the player around the desktop
    var _px = ((obj_player.x - camera_get_view_x(_cam)) / _cw) * 1366;
    var _py = ((obj_player.y - camera_get_view_y(_cam)) / _ch) * 768;
    mp_win_x = lerp(mp_win_x, _px, 0.12);
    mp_win_y = lerp(mp_win_y, _py, 0.12);
    var _x = clamp(mp_win_x, _hw, 1366 - _hw);
    var _y = clamp(mp_win_y, _hh + (30 * _k), 768 - _hh);
    if (!surface_exists(mp_win_surf) || surface_get_width(mp_win_surf) != _aw || surface_get_height(mp_win_surf) != _ah)
    {
        if (surface_exists(mp_win_surf))
        {
            surface_free(mp_win_surf);
        }
        mp_win_surf = surface_create(_aw, _ah);
    }
    // every foe again, without the map behind them
    mp_win_into = true;
    surface_set_target(mp_win_surf);
    draw_clear_alpha(c_black, 0);
    camera_apply(_cam);
    draw_set_alpha(1);
    draw_set_color(c_white);
    var _who = [obj_mp_fountain, obj_hammer, obj_gooby, obj_events, obj_flowery, obj_yharon, obj_eyeofcthulu, obj_eyeofcthuluMAD, obj_tenna, obj_pink, obj_mp_husk, obj_mp_ron, obj_mp_cadence, obj_mp_mod0, obj_mp_mod1, obj_mp_mod2, obj_mp_mod3, obj_mp_mod4, obj_mp_mod5, obj_mp_mod6, obj_mp_mod7, obj_mp_remote, obj_tinkywinky];
    for (var i = 0; i < array_length(_who); i++)
    {
        with (_who[i])
        {
            if (visible)
            {
                event_perform(ev_draw, ev_draw_normal);
            }
        }
    }
    with (obj_hammer)
    {
        event_perform(ev_draw, ev_draw_end);
    }
    with (obj_events)
    {
        event_perform(ev_draw, ev_draw_end);
    }
    if (mp_b != undefined && mp_b.kind == 100)
    {
        mp_e_draw();
    }
    mp_world_draw();
    gpu_set_blendmode(bm_normal);
    gpu_set_blendenable(true);
    draw_set_alpha(1);
    draw_set_color(c_white);
    surface_reset_target();
    mp_win_into = false;
    var _was = matrix_get(matrix_world);
    matrix_set(matrix_world, matrix_build(arg0, arg1, 0, 0, 0, 0, arg2 / 1366, arg3 / 768, 1));
    gpu_set_tex_filter(true);
    mp_win_desk();
    var _l = _x - _hw;
    var _t = _y - _hh;
    if (_k > 0.02)
    {
        draw_set_alpha(0.35 * _k);
        draw_rectangle_color(_l - 8, _t - 32, _l + (_hw * 2) + 10, _t + (_hh * 2) + 12, c_black, c_black, c_black, c_black, false);
        draw_set_alpha(1);
        draw_rectangle_color(_l - 2, _t - (30 * _k), _l + (_hw * 2) + 1, _t + (_hh * 2) + 1, #F0F0F0, #F0F0F0, #F0F0F0, #F0F0F0, false);
    }
    gpu_set_blendenable(false);
    draw_surface_part_ext(application_surface, (_l / 1366) * _aw, (_t / 768) * _ah, ((_hw * 2) / 1366) * _aw, ((_hh * 2) / 768) * _ah, _l, _t, 1366 / _aw, 768 / _ah, c_white, 1);
    if (global.glow_on && !global.potato)
    {
        // the same glow as without the window
        if (!surface_exists(mp_win_glow))
        {
            mp_win_glow = surface_create(114, 64);
        }
        surface_set_target(mp_win_glow);
        matrix_set(matrix_world, matrix_build_identity());
        draw_surface_stretched(application_surface, 0, 0, 114, 64);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext(bm_dest_color, bm_zero);
        draw_surface_stretched(application_surface, 0, 0, 114, 64);
        draw_surface_stretched(application_surface, 0, 0, 114, 64);
        surface_reset_target();
        matrix_set(matrix_world, matrix_build(arg0, arg1, 0, 0, 0, 0, arg2 / 1366, arg3 / 768, 1));
        gpu_set_blendmode(bm_add);
        draw_surface_part_ext(mp_win_glow, (_l / 1366) * 114, (_t / 768) * 64, ((_hw * 2) / 1366) * 114, ((_hh * 2) / 768) * 64, _l, _t, 1366 / 114, 768 / 64, c_white, 0.12);
        gpu_set_blendmode(bm_normal);
    }
    gpu_set_blendenable(true);
    if (_k > 0.9)
    {
        var _r = _l + (_hw * 2);
        var _b = _t - 15;
        mp_fit(spr_amogu, _l + 16, _b, 22);
        draw_set_font(fnt_pink);
        draw_set_halign(fa_left);
        draw_set_valign(fa_middle);
        var _size = 15 / max(1, string_height("A"));
        draw_text_transformed_color(_l + 32, _b, "Among Huss", _size, _size, 0, c_black, c_black, c_black, c_black, 1);
        draw_rectangle_color(_r - 44, _t - 30, _r + 1, _t - 1, #E81123, #E81123, #E81123, #E81123, false);
        draw_line_width_color(_r - 27, _b - 5, _r - 17, _b + 5, 2, c_white, c_white);
        draw_line_width_color(_r - 27, _b + 5, _r - 17, _b - 5, 2, c_white, c_white);
        draw_rectangle_color(_r - 73, _b - 5, _r - 63, _b + 5, c_black, c_black, c_black, c_black, true);
        draw_line_width_color(_r - 119, _b, _r - 108, _b, 2, c_black, c_black);
    }
    // the foes go over everything, also over the edge of the window
    gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
    draw_surface_stretched_ext(mp_win_surf, 0, 0, 1366, 768, merge_color(c_black, c_white, _k), _k);
    gpu_set_blendmode(bm_normal);
    gpu_set_tex_filter(false);
    matrix_set(matrix_world, _was);
};

// glows may not make black spots on the see-through picture
global.mp_add = function()
{
    if (mp_win_into)
    {
        gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_one, bm_zero, bm_one);
    }
    else
    {
        gpu_set_blendmode(bm_add);
    }
};
