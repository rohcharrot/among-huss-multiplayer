// ================= MINIMAP: hold TAB =================
mp_mm_time = 0;
mp_mm_in = 0;
mp_mm_short = false;
// where the picture is compared to the real map: size, x, y. in pixels of the full picture
mp_mm_fit = [[1.88, -185, -5, 2351], [1.19, -478, -192, 1994], [1.257, -35, -7, 1994]];

mp_mm_can = function()
{
    if (room != Skeld || mode != "off" || wipe_on || !instance_exists(obj_player) || instance_exists(obj_uded))
    {
        return false;
    }
    if (variable_global_exists("intro_active") && global.intro_active)
    {
        return false;
    }
    if (global.mp_on)
    {
        return !global.mp_arena && !global.mp_side && !mp_over && !mp_esc && !mp_paused && mp_vote == undefined && mp_intro == undefined;
    }
    return true;
};

// red = body, blue = shade, green = visor, like the picture from the real game
mp_head = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6)
{
    if (arg4 > 0)
    {
        var _spr = [-1, spr_mp_luigi, spr_mp_susie, spr_mp_sans, spr_mp_noob];
        var _k = (arg3 * 46) / sprite_get_height(_spr[arg4]);
        gpu_set_tex_filter(false);
        draw_sprite_ext(_spr[arg4], 0, arg0, arg1 + (arg3 * 23), _k * arg5, _k, 0, c_white, arg6);
        exit;
    }
    var _c = skin_colors[clamp(floor(arg2), 0, array_length(skin_colors) - 1)];
    gpu_set_tex_filter(true);
    draw_sprite_ext(spr_mp_head, 0, arg0, arg1, arg3 * arg5, arg3, 0, c_white, arg6);
    draw_sprite_ext(spr_mp_head, 1, arg0, arg1, arg3 * arg5, arg3, 0, _c[1], arg6);
    draw_sprite_ext(spr_mp_head, 2, arg0, arg1, arg3 * arg5, arg3, 0, _c[2], arg6);
    draw_sprite_ext(spr_mp_head, 3, arg0, arg1, arg3 * arg5, arg3, 0, #95CADC, arg6);
    gpu_set_tex_filter(false);
};

mp_mm_draw = function(arg0, arg1)
{
    var _can = mp_mm_can();
    var _hold = _can && keyboard_check(9);
    var _dt = min(delta_time / 1000000, 0.05);
    // ghosts use a short press to follow somebody
    var _ghost = global.mp_on && global.mp_down;
    if (_hold)
    {
        mp_mm_time += _dt;
    }
    else
    {
        if (_ghost && _can && mp_mm_time > 0 && mp_mm_time <= 0.25)
        {
            mp_mm_short = true;
        }
        mp_mm_time = 0;
    }
    var _open = _hold && (!_ghost || mp_mm_time > 0.25);
    mp_mm_in = lerp(mp_mm_in, _open ? 1 : 0, 1 - power(0.0001, _dt * 3));
    if (!_can || mp_mm_in < 0.03)
    {
        exit;
    }
    var _fit = mp_mm_fit[global.mp_map];
    var _spr = [spr_mp_mm0, spr_mp_mm1, spr_mp_mm2];
    _spr = _spr[global.mp_map];
    var _w = sprite_get_width(_spr);
    var _h = sprite_get_height(_spr);
    var _k = min((arg0 * 0.8) / _w, (arg1 * 0.86) / _h);
    var _x = (arg0 - (_w * _k)) / 2;
    var _y = ((arg1 - (_h * _k)) / 2) + ((1 - mp_mm_in) * arg1);
    draw_set_alpha(0.45 * mp_mm_in);
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    gpu_set_tex_filter(true);
    draw_sprite_ext(_spr, 0, _x, _y, _k, _k, 0, c_white, 0.8);
    gpu_set_tex_filter(false);
    // from the room to the screen
    var _s = (_fit[0] * _k * _w) / (_fit[3] * global.mp_zoom);
    var _ox = _x + ((_fit[1] * _k * _w) / _fit[3]);
    var _oy = _y + ((_fit[2] * _k * _w) / _fit[3]);
    draw_set_font(fnt_pink);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if (instance_exists(obj_skeld_fx))
    {
        var _names = obj_skeld_fx.room_names;
        for (var i = 0; i < array_length(_names); i++)
        {
            var _l = obj_skeld_fx.lamps[i];
            menu_text(_ox + (_l[0] * _s), _oy + (_l[1] * _s), string_upper(_names[i]), 15, 16777215);
        }
    }
    if (global.mp_on)
    {
        for (var i = 0; i < array_length(mp_list); i++)
        {
            var _p = mp_list[i];
            if (!_p.ok || !_p.seen || _p.wait || _p.pid == mp_me || (_p.flags & 2) != 0)
            {
                continue;
            }
            mp_head(_ox + (_p.px * _s), _oy + (_p.py * _s), _p.col, 0.6, _p.who, 1, 1);
            menu_text(_ox + (_p.px * _s), _oy + (_p.py * _s) - 23, _p.name, 15, 16777215);
        }
    }
    var _me = global.mp_on ? mp_find(mp_me) : undefined;
    mp_head(_ox + (obj_player.x * _s), _oy + (obj_player.y * _s), (_me == undefined) ? global.skin_color : _me.col, 0.8 + (0.08 * sin(current_time / 150)), (_me == undefined) ? 0 : _me.who, 1, _ghost ? 0.5 : 1);
    draw_set_halign(fa_left);
};

// ================= CHAT =================
mp_chat = [];
mp_chat_on = false;
mp_chat_text = "";
mp_chat_new = 0;
mp_chat_up = 0;
mp_chat_in = 0;
mp_chat_last = 0;
mp_chat_pop = 0;

mp_chat_reset = function()
{
    mp_chat = [];
    mp_chat_on = false;
    mp_chat_text = "";
    mp_chat_new = 0;
    mp_chat_up = 0;
    mp_chat_pop = 0;
};

mp_chat_can = function()
{
    if (mp_solo || wipe_on || mp_chsel != undefined || mp_maps != undefined)
    {
        return false;
    }
    return (mode == "mp" && mp_phase == "lobby") || (global.mp_on && mp_over && mp_over_time > 2.6);
};

mp_chat_add = function(arg0, arg1, arg2, arg3, arg4)
{
    var _text = mp_clean(arg4, 100);
    if (string_replace_all(_text, " ", "") == "")
    {
        exit;
    }
    draw_set_font(fnt_pink);
    var _say =
    {
        pid: arg0,
        name: mp_clean(arg1, 12),
        col: floor(arg2),
        who: floor(arg3),
        text: _text,
        tall: 0
    };
    array_push(mp_chat, _say);
    if (array_length(mp_chat) > 50)
    {
        array_delete(mp_chat, 0, 1);
    }
    if (!mp_chat_on)
    {
        mp_chat_new++;
        mp_chat_pop = 5;
    }
    if (mp_chat_up > 0)
    {
        mp_chat_up = min(mp_chat_up + 1, array_length(mp_chat) - 1);
    }
    blip(snd_ding, (arg0 == mp_me) ? 1.5 : 1.15);
};

// host: from a friend or from me, then to everybody
mp_chat_tell = function(arg0, arg1)
{
    var _text = mp_clean(arg1, 100);
    if (string_replace_all(_text, " ", "") == "")
    {
        exit;
    }
    mp_all(
    {
        t: "ct",
        i: arg0.pid,
        n: arg0.name,
        c: arg0.col,
        w: arg0.who,
        m: _text
    });
    mp_chat_add(arg0.pid, arg0.name, arg0.col, arg0.who, _text);
};

mp_chat_heard = function(arg0, arg1)
{
    var _at = variable_struct_exists(arg0, "said") ? arg0.said : -99999;
    // nobody can fill the whole chat
    if (!arg0.ok || (current_time - _at) < 350)
    {
        exit;
    }
    arg0.said = current_time;
    mp_chat_tell(arg0, variable_struct_get(arg1, "m"));
};

mp_chat_send = function()
{
    var _p = mp_find(mp_me);
    if (_p == undefined || string_replace_all(mp_chat_text, " ", "") == "" || (current_time - mp_chat_last) < 450)
    {
        blip(snd_huh, 1.2);
        exit;
    }
    mp_chat_last = current_time;
    mp_chat_up = 0;
    if (mp_host)
    {
        mp_chat_tell(_p, mp_chat_text);
    }
    else
    {
        mp_send(mp_sock,
        {
            t: "ct",
            m: mp_chat_text
        });
    }
    mp_chat_text = "";
};

mp_chat_open = function()
{
    mp_chat_on = true;
    mp_chat_new = 0;
    mp_chat_up = 0;
    mp_chat_pop = 0;
    keyboard_string = "";
    mp_typed = "";
    blip(snd_menuclick, 1.3);
};

mp_chat_icon = function()
{
    return [display_get_gui_width() - 66, display_get_gui_height() * (mp_over ? 0.075 : 0.225)];
};

// where the tablet is: x, y, size
mp_chat_spot = function()
{
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _k = min((_gh * 0.94) / 581, (_gw * 0.94) / 856);
    return [(_gw - (856 * _k)) / 2, ((_gh - (581 * _k)) / 2) + ((1 - mp_chat_in) * _gh), _k];
};

// true while the chat takes the keys and the mouse
mp_chat_update = function(arg0)
{
    mp_chat_pop = max(0, mp_chat_pop - arg0);
    mp_chat_in = lerp(mp_chat_in, mp_chat_on ? 1 : 0, 0.22);
    if (!mp_chat_can())
    {
        mp_chat_on = false;
        return false;
    }
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    if (!mp_chat_on)
    {
        var _i = mp_chat_icon();
        var _rows = mp_over ? [] : mp_rows();
        var _name = !mp_over && mp_pick_row < array_length(_rows) && _rows[mp_pick_row][0] == "lname";
        if ((global.click(1) && point_distance(_mx, _my, _i[0], _i[1]) < 40) || (!_name && global.tap(84)))
        {
            mp_chat_open();
            return true;
        }
        return false;
    }
    mp_chat_text = mp_type(mp_chat_text, 100, false);
    var _s = mp_chat_spot();
    var _tx = (_mx - _s[0]) / _s[2];
    var _ty = (_my - _s[1]) / _s[2];
    if (mouse_wheel_up() || global.tap(38))
    {
        mp_chat_up = clamp(mp_chat_up + 1, 0, max(0, array_length(mp_chat) - 1));
    }
    if (mouse_wheel_down() || global.tap(40))
    {
        mp_chat_up = max(0, mp_chat_up - 1);
    }
    var _click = global.click(1) && mp_chat_in > 0.8;
    if (global.tap(13) || (_click && abs(_tx - 660) < 34 && abs(_ty - 499) < 32))
    {
        mp_chat_send();
    }
    // the x, the bubble, or next to the tablet
    if (global.tap(27) || (_click && (_tx < 0 || _ty < 0 || _tx > 856 || _ty > 581 || point_distance(_tx, _ty, 14, 14) < 36 || point_distance(_tx, _ty, 741, 67) < 34)))
    {
        mp_chat_on = false;
        blip(snd_close, 1.1);
    }
    return true;
};

mp_chat_line = function(arg0, arg1, arg2, arg3, arg4)
{
    var _k = arg3 / string_height("A");
    draw_set_color(arg4);
    draw_text_ext_transformed(arg0, arg1, arg2, string_height("A") * 1.1, 390 / _k, _k, _k, 0);
};

mp_chat_draw = function(arg0, arg1)
{
    draw_set_font(fnt_pink);
    draw_set_valign(fa_middle);
    if (mp_chat_can())
    {
        var _i = mp_chat_icon();
        var _z = 1 + ((mp_chat_new > 0) ? (0.08 * abs(sin(current_time / 180))) : 0);
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_mp_bubble, 0, _i[0], _i[1], _z, _z, 0, c_white, 1);
        gpu_set_tex_filter(false);
        if (mp_chat_new > 0)
        {
            draw_circle_color(_i[0] + 24, _i[1] - 22, 14, c_black, c_black, false);
            draw_circle_color(_i[0] + 24, _i[1] - 22, 12, #FF2828, #FF2828, false);
            draw_set_halign(fa_center);
            menu_text(_i[0] + 24, _i[1] - 22, string(min(9, mp_chat_new)), 17, 16777215);
        }
        if (mp_chat_pop > 0 && !mp_chat_on && array_length(mp_chat) > 0)
        {
            var _l = mp_chat[array_length(mp_chat) - 1];
            var _t = _l.name + ": " + ((string_length(_l.text) > 40) ? (string_copy(_l.text, 1, 38) + "...") : _l.text);
            var _long = (string_width(_t) * 20) / string_height("A");
            draw_set_alpha(min(1, mp_chat_pop));
            slab(_i[0] - 62 - _long, _i[1] - 19, _i[0] - 40, _i[1] + 19, 6, 2624528, 2624528);
            draw_set_halign(fa_right);
            menu_text(_i[0] - 50, _i[1], _t, 20, 16777215);
            draw_set_alpha(1);
        }
    }
    if (mp_chat_in < 0.02)
    {
        draw_set_halign(fa_left);
        exit;
    }
    draw_set_alpha(0.6 * mp_chat_in);
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    var _s = mp_chat_spot();
    // everything on the tablet is in its own pixels
    var _old = matrix_get(matrix_world);
    matrix_set(matrix_world, matrix_multiply(matrix_build(_s[0], _s[1], 0, 0, 0, 0, _s[2], _s[2], 1), _old));
    gpu_set_tex_filter(true);
    draw_sprite(spr_mp_tablet, 0, 0, 0);
    draw_sprite(spr_mp_bubble, 0, 741, 67);
    draw_sprite_stretched(spr_mp_panel, 0, 41, 39, 700, 500);
    draw_sprite_ext(spr_mp_x, 0, 14, 14, 0.8, 0.8, 0, c_white, 1);
    // newest at the bottom, up to where the panel starts
    var _y = 456;
    var _k = 17 / string_height("A");
    for (var i = array_length(mp_chat) - 1 - mp_chat_up; i >= 0; i--)
    {
        var _m = mp_chat[i];
        if (_m.tall == 0)
        {
            _m.tall = max(62, 41 + (string_height_ext(_m.text, string_height("A") * 1.1, 390 / _k) * _k));
        }
        _y -= _m.tall;
        if (_y < 45)
        {
            break;
        }
        var _mine = _m.pid == mp_me;
        var _x = _mine ? 99 : 53;
        gpu_set_tex_filter(true);
        draw_sprite_stretched_ext(spr_mp_say, 0, _x, _y, 552, _m.tall, #EDF4FD, 1);
        mp_head(_mine ? (_x + 516) : (_x + 36), _y + 31, _m.col, 1, _m.who, _mine ? -1 : 1, 1);
        draw_set_halign(_mine ? fa_right : fa_left);
        draw_set_valign(fa_top);
        var _tx = _mine ? (_x + 476) : (_x + 87);
        // white name with a dark edge
        for (var j = 0; j < 8; j++)
        {
            mp_chat_line(_tx + lengthdir_x(1.6, j * 45), _y + 8 + lengthdir_y(1.6, j * 45), _m.name, 18, #232D32);
        }
        mp_chat_line(_tx, _y + 8, _m.name, 18, c_white);
        mp_chat_line(_tx, _y + 31, _m.text, 17, #232D32);
        draw_set_valign(fa_middle);
        _y -= 14;
    }
    draw_set_halign(fa_center);
    if (array_length(mp_chat) == 0)
    {
        mp_chat_line(370, 240, "say something", 22, #465564);
    }
    gpu_set_tex_filter(true);
    draw_sprite_stretched_ext(spr_mp_input, 0, 48, 467, 640, 64, #EDF4FD, 1);
    draw_sprite(spr_mp_send, 0, 660, 499);
    gpu_set_tex_filter(false);
    draw_set_halign(fa_right);
    mp_chat_line(684, 456, string(string_length(mp_chat_text)) + "/100", 13, #232D32);
    draw_set_halign(fa_left);
    var _typed = mp_chat_text + ((frac(current_time / 700) < 0.5) ? "|" : " ");
    var _c = 18 / string_height("A");
    draw_set_color(#232D32);
    draw_text_ext_transformed(62, 499, _typed, string_height("A") * 1.05, 560 / _c, _c, _c, 0);
    if (global.mp_pad_on && !global.mp_phone)
    {
        mp_chat_line(62, 456, "LB/RB: LETTER   X: ADD   Y: ERASE   A: SEND", 13, #232D32);
    }
    matrix_set(matrix_world, _old);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
};

// ================= THE MULTIPLAYER TAB =================
mp_tab_art = function(arg0, arg1, arg2, arg3)
{
    sound_ring(arg0, arg1, 262, 120, accent);
    var _z = 1 + (arg2 * 0.03);
    gpu_set_tex_filter(true);
    draw_sprite_ext(spr_mp_disc, 0, arg0, arg1, _z, _z, 0, c_white, 1);
    draw_sprite_ext(spr_mp_discring, 0, arg0, arg1, _z, _z, 0, c_white, 1);
    // they come in from the sides, then talk to each other
    var _in = bounce_in((theme_time - 0.12) / 0.4);
    var _low = arg1 + 150;
    var _turn = floor(menu_time / 1.6) % 2;
    var _hop = abs(sin(menu_time * 7)) * 9;
    draw_sprite_ext(spr_mp_orange, 0, arg0 - 108 - ((1 - _in) * 420), _low - ((_turn == 0) ? _hop : 0), 1.12, 1.12 * (1 + (arg2 * 0.04)), 0, c_white, 1);
    draw_sprite_ext(spr_mp_green, 0, arg0 + 112 + ((1 - _in) * 420), _low - ((_turn == 1) ? _hop : 0), 1.12, 1.12 * (1 + (arg2 * 0.04)), 0, c_white, 1);
    var _pop = bounce_in(clamp(frac(menu_time / 1.6) * 5, 0, 1)) * clamp((theme_time - 0.5) * 4, 0, 1);
    if (_pop > 0.02)
    {
        draw_sprite_ext(spr_mp_bubble, 0, arg0 + ((_turn == 0) ? -70 : 70), _low - 262, 1.5 * _pop * ((_turn == 0) ? -1 : 1), 1.5 * _pop, sin(menu_time * 5) * 5, c_white, 1);
    }
    gpu_set_tex_filter(false);
};
