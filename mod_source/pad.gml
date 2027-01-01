// ---- controller: it acts like a second keyboard and mouse, so everything in the game understands it ----
global.mp_pad = -1;
global.mp_pad_on = false;
// A B X Y LB RB LT RT select start L3 R3 up down left right, then the stick: up down left right
global.mp_bh = array_create(20, false);
global.mp_be = array_create(20, false);
global.mp_vh = array_create(256, false);
global.mp_vp = array_create(256, false);
global.mp_vmh = array_create(10, false);
global.mp_vmp = array_create(10, false);
global.mp_lx = 0;
global.mp_ly = 0;
global.mp_pcx = 640;
global.mp_pcy = 360;
global.mp_pc_show = 0;
global.mp_pc_real = [0, 0];
global.mp_aim = 0;
global.mp_rep = array_create(4, 0);
global.mp_rep_ls = [0, 0];
global.mp_rum = 0;
global.mp_rum_hp = -1;
// phones: the web page has buttons on it that act like a controller (web/touch.html).
// we tell it what to show with lines in the console
global.mp_phone = false;
global.mp_touch_said = "";
global.mp_typing = ["", 0, -9];
global.mp_steps = 0;

global.mp_touch_tell = function()
{
    var _say = "menu";
    if ((global.mp_steps - global.mp_typing[2]) < 4)
    {
        _say = "type|" + string(global.mp_typing[1]) + "|" + global.mp_typing[0];
        if (string_copy(global.mp_touch_said, 1, 4 + 1 + string_length(string(global.mp_typing[1])) + 1) == ("type|" + string(global.mp_typing[1]) + "|"))
        {
            // the same box, only the text is different
            exit;
        }
    }
    else if (mode == "off" && instance_exists(obj_player) && !wipe_on && !mp_esc && !mp_over && !(global.mp_on && mp_paused))
    {
        if (global.mp_on && global.mp_down)
        {
            _say = "ghost";
        }
        else if (global.mp_on && global.mp_guns)
        {
            _say = "guns";
        }
        else if (global.mp_on && global.mp_side)
        {
            _say = "jump";
        }
        else
        {
            _say = "play|" + string(global.mp_on ? mp_who() : 0);
        }
    }
    if (_say != global.mp_touch_said)
    {
        global.mp_touch_said = _say;
        show_debug_message("HUSSUI|" + _say + "|HUSSEND");
    }
};

global.mp_pad_read = function(arg0)
{
    var _ids = [gp_face1, gp_face2, gp_face3, gp_face4, gp_shoulderl, gp_shoulderr, gp_shoulderlb, gp_shoulderrb, gp_select, gp_start, gp_stickl, gp_stickr, gp_padu, gp_padd, gp_padl, gp_padr];
    var _b = array_create(16, false);
    var _any = false;
    for (var i = 0; i < 16; i++)
    {
        _b[i] = gamepad_button_check(arg0, _ids[i]) || ((i == 6 || i == 7) && gamepad_button_value(arg0, _ids[i]) > 0.35);
        _any = _any || _b[i];
    }
    var _a = [gamepad_axis_value(arg0, gp_axislh), gamepad_axis_value(arg0, gp_axislv), gamepad_axis_value(arg0, gp_axisrh), gamepad_axis_value(arg0, gp_axisrv)];
    for (var i = 0; i < 4; i++)
    {
        _any = _any || abs(_a[i]) > 0.5;
    }
    return [_b, _a, _any];
};

// the controller that is used right now, or undefined
global.mp_pad_raw = function()
{
    if (os_type != 24 && !window_has_focus())
    {
        return undefined;
    }
    var _old = undefined;
    if (global.mp_pad >= 0)
    {
        if (gamepad_is_connected(global.mp_pad))
        {
            _old = global.mp_pad_read(global.mp_pad);
            if (_old[2])
            {
                return _old;
            }
        }
        else
        {
            global.mp_pad = -1;
        }
    }
    for (var i = 0; i < gamepad_get_device_count(); i++)
    {
        if (i != global.mp_pad && gamepad_is_connected(i))
        {
            var _new = global.mp_pad_read(i);
            if (_new[2])
            {
                global.mp_pad = i;
                return _new;
            }
        }
    }
    return _old;
};

// button arg0 works like key arg1. from 1000 on its a mouse button
global.mp_btn = function(arg0, arg1)
{
    if (arg1 >= 1000)
    {
        if (arg1 <= 1003)
        {
            global.mp_vmh[arg1 - 1000] = global.mp_vmh[arg1 - 1000] || global.mp_bh[arg0];
            global.mp_vmp[arg1 - 1000] = global.mp_vmp[arg1 - 1000] || global.mp_be[arg0];
        }
        exit;
    }
    global.mp_vh[arg1] = global.mp_vh[arg1] || global.mp_bh[arg0];
    global.mp_vp[arg1] = global.mp_vp[arg1] || global.mp_be[arg0];
};

// menus: a held direction or shoulder button repeats
global.mp_again = function(arg0, arg1)
{
    var _list = global.mp_rep;
    if (arg1)
    {
        _list = global.mp_rep_ls;
    }
    var _a = arg1 ? (4 + arg0) : (12 + arg0);
    var _held = global.mp_bh[_a] || (!arg1 && global.mp_bh[16 + arg0]);
    if (!_held)
    {
        _list[@ arg0] = 0;
        return false;
    }
    _list[@ arg0] += 1 / 60;
    if (_list[arg0] > 0.42)
    {
        _list[@ arg0] -= 0.1;
        return true;
    }
    return false;
};

global.mp_pad_poll = function()
{
    global.mp_vh = array_create(256, false);
    global.mp_vp = array_create(256, false);
    global.mp_vmh = array_create(10, false);
    global.mp_vmp = array_create(10, false);
    global.mp_steps++;
    global.mp_lx = 0;
    global.mp_ly = 0;
    var _was = global.mp_pad_on;
    var _r = global.mp_pad_raw();
    var _rx = device_mouse_x_to_gui(0);
    var _ry = device_mouse_y_to_gui(0);
    if (os_type == 24 && !global.mp_phone && _r != undefined && _r[0][4] && _r[0][5] && _r[0][10] && _r[0][11])
    {
        // the page of a phone holds these 4 until we answer
        global.mp_phone = true;
        _r = undefined;
    }
    if (global.mp_phone && _r == undefined)
    {
        _r = [array_create(16, false), [0, 0, 0, 0], true];
    }
    if (global.mp_phone)
    {
        // a finger on the screen is the cursor, and the buttons keep working
        global.mp_pad_on = true;
        _r[2] = true;
        if (mouse_check_button(mb_left) || (abs(_rx - global.mp_pc_real[0]) + abs(_ry - global.mp_pc_real[1])) > 1)
        {
            global.mp_pcx = _rx;
            global.mp_pcy = _ry;
        }
    }
    else if (keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_any) || (abs(_rx - global.mp_pc_real[0]) + abs(_ry - global.mp_pc_real[1])) > 5)
    {
        global.mp_pad_on = false;
    }
    global.mp_pc_real = [_rx, _ry];
    if (_r == undefined)
    {
        global.mp_bh = array_create(20, false);
        global.mp_be = array_create(20, false);
        global.mp_pad_on = false;
    }
    else
    {
        if (_r[2])
        {
            global.mp_pad_on = true;
        }
        var _lx = _r[1][0];
        var _ly = _r[1][1];
        var _len = point_distance(0, 0, _lx, _ly);
        var _out = _len > 0.3;
        for (var i = 0; i < 20; i++)
        {
            var _h = false;
            if (i < 16)
            {
                _h = _r[0][i];
            }
            else if (_out)
            {
                var _part = ((i == 16) ? -_ly : ((i == 17) ? _ly : ((i == 18) ? -_lx : _lx))) / _len;
                _h = _part > 0.42;
            }
            global.mp_be[i] = _h && !global.mp_bh[i];
            global.mp_bh[i] = _h;
        }
        if (_out)
        {
            global.mp_lx = _lx / _len;
            global.mp_ly = _ly / _len;
        }
    }
    if (_was != global.mp_pad_on)
    {
        window_set_cursor(global.mp_pad_on ? cr_none : cr_default);
        if (global.mp_pad_on)
        {
            global.mp_pcx = clamp(_rx, 0, display_get_gui_width());
            global.mp_pcy = clamp(_ry, 0, display_get_gui_height());
        }
    }
    if (global.mp_pad_on)
    {
        global.mp_pad_keys(_r[1][2], _r[1][3]);
    }
    global.mp_pad_shake();
    if (global.mp_phone)
    {
        global.mp_touch_tell();
    }
};

global.mp_pad_keys = function(arg0, arg1)
{
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _k = global.keys;
    var _in = mode == "off" && instance_exists(obj_player) && !wipe_on && !mp_esc && !mp_over && mp_chsel == undefined;
    var _guns = _in && global.mp_on && global.mp_guns;
    var _vote = global.mp_on && !mp_esc && !mp_over && mp_vote != undefined && mp_vote.won == -1 && mp_vote.time >= mp_vote_open;
    // ---- the cursor: right stick ----
    global.mp_pc_show = max(0, global.mp_pc_show - (1 / 60));
    var _len = point_distance(0, 0, arg0, arg1);
    var _susie = _in && global.mp_on && mp_ab_ok() && mp_who() == 2;
    if (_susie && _len <= 0.35 && mp_charge <= 0 && (global.mp_lx != 0 || global.mp_ly != 0))
    {
        // nobody aims: straight ahead
        global.mp_aim = point_direction(0, 0, global.mp_lx, global.mp_ly);
    }
    if ((_guns || (_susie && (mp_charge > 0 || global.mp_be[0]))) && !_vote)
    {
        if (_len > 0.35)
        {
            global.mp_aim = point_direction(0, 0, arg0, arg1);
        }
        var _cam = global.game_camera;
        global.mp_pcx = (((obj_player.x - camera_get_view_x(_cam)) / camera_get_view_width(_cam)) * _gw) + lengthdir_x(230, global.mp_aim);
        global.mp_pcy = (((obj_player.y - camera_get_view_y(_cam)) / camera_get_view_height(_cam)) * _gh) + lengthdir_y(230, global.mp_aim);
        global.mp_pc_show = 1;
    }
    else if (_len > 0.2)
    {
        var _fast = power(min(1, (_len - 0.2) / 0.75), 1.7) * 19;
        global.mp_pcx = clamp(global.mp_pcx + ((arg0 / _len) * _fast), 0, _gw);
        global.mp_pcy = clamp(global.mp_pcy + ((arg1 / _len) * _fast), 0, _gh);
        global.mp_pc_show = 3;
    }
    if (bind_row != -1)
    {
        global.mp_btn(1, 27);
        exit;
    }
    for (var i = 0; i < 16; i++)
    {
        global.mp_vp[1] = global.mp_vp[1] || global.mp_be[i];
    }
    global.mp_btn(7, _guns ? 1002 : 1001);
    if (_vote)
    {
        global.mp_pad_vote(_gw, _gh);
        global.mp_btn(9, mp_host ? 80 : 27);
        global.mp_btn(8, 27);
        // u can still walk with the stick
        global.mp_btn(16, _k.up);
        global.mp_btn(17, _k.down);
        global.mp_btn(18, _k.left);
        global.mp_btn(19, _k.right);
        exit;
    }
    if (!_in || (global.mp_on && mp_paused))
    {
        // ---- menus ----
        global.mp_lx = 0;
        global.mp_ly = 0;
        var _dirs = [38, 40, 37, 39];
        for (var i = 0; i < 4; i++)
        {
            global.mp_btn(12 + i, _dirs[i]);
            global.mp_btn(16 + i, _dirs[i]);
            if (global.mp_again(i, false))
            {
                global.mp_vp[_dirs[i]] = true;
            }
        }
        global.mp_btn(0, 13);
        global.mp_btn(1, 27);
        global.mp_btn(4, 81);
        global.mp_btn(5, 69);
        global.mp_btn(6, 1002);
        if (mode == "custom")
        {
            global.mp_btn(2, 90);
        }
        if (mp_maps != undefined)
        {
            global.mp_btn(2, 67);
            global.mp_btn(3, 82);
        }
        else if (mp_mdp != undefined && mp_mk == undefined)
        {
            global.mp_btn(2, 77);
        }
        else if (!mp_chat_on && mp_chat_can())
        {
            global.mp_btn(3, 84);
        }
        if (instance_exists(obj_uded))
        {
            global.mp_btn(0, 82);
        }
        if (mode == "off" && global.mp_on)
        {
            global.mp_btn(9, (mp_host && mp_paused) ? 80 : 27);
        }
        else
        {
            global.mp_btn(9, (mode == "pause") ? 27 : 13);
        }
        exit;
    }
    // ---- playing ----
    global.mp_btn(9, (global.mp_on && mp_host) ? 80 : 27);
    global.mp_btn(8, 27);
    global.mp_btn(16, _k.up);
    global.mp_btn(17, _k.down);
    global.mp_btn(18, _k.left);
    global.mp_btn(19, _k.right);
    if (mp_rd != undefined)
    {
        global.mp_btn(6, 1002);
    }
    if (global.mp_down)
    {
        global.mp_btn(2, 67);
        global.mp_btn(4, 37);
        global.mp_btn(5, 39);
        global.mp_btn(3, 9);
    }
    var _cups = false;
    with (obj_mp_femme)
    {
        _cups = _cups || (variable_instance_exists(id, "st") && st == 3);
    }
    if (_cups)
    {
        global.mp_btn(14, 49);
        global.mp_btn(12, 50);
        global.mp_btn(15, 51);
    }
    else
    {
        global.mp_btn(12, _k.up);
        global.mp_btn(13, _k.down);
        global.mp_btn(14, _k.left);
        global.mp_btn(15, _k.right);
    }
    with (obj_pink)
    {
        if (state == "question")
        {
            for (var i = 0; i < 2; i++)
            {
                if (global.mp_be[4 + i])
                {
                    global.mp_pcx = (_gw / 2) + ((i == 0) ? -140 : 140) + options_offset_x;
                    global.mp_pcy = _gh - 60;
                    global.mp_vmp[1] = true;
                }
            }
        }
    }
    // quick time: A B X Y are the letters
    with (obj_mp_qte)
    {
        if (variable_instance_exists(id, "st") && st == 2 && at < array_length(keys))
        {
            for (var i = 0; i < 4; i++)
            {
                if (global.mp_be[i])
                {
                    if (i == (keys[at] % 4))
                    {
                        global.mp_vp[keys[at]] = true;
                    }
                    else
                    {
                        var _can = other.mp_qte_letters();
                        for (var j = 0; j < array_length(_can); j++)
                        {
                            if (_can[j] != keys[at])
                            {
                                global.mp_vp[_can[j]] = true;
                                break;
                            }
                        }
                    }
                }
            }
            exit;
        }
    }
    global.mp_btn(0, _k.dash);
    global.mp_btn(0, 13);
    if (_guns)
    {
        global.mp_btn(0, 32);
        global.mp_btn(6, 1002);
    }
    else if (global.mp_on && global.mp_side)
    {
        global.mp_btn(0, _k.up);
    }
    global.mp_btn(1, _k.parry);
    global.mp_btn(2, _k.taunt);
    global.mp_btn(10, 9);
    global.mp_btn(11, 9);
    if (!global.mp_down)
    {
        global.mp_btn(3, _k.vent);
    }
};

// votes: the d-pad jumps from card to card, A takes it
global.mp_pad_vote = function(arg0, arg1)
{
    var _at = [];
    for (var i = 0; i < mp_vote.n; i++)
    {
        if (mp_vote.evil == 2)
        {
            array_push(_at, mp_grid(i, arg0, arg1));
        }
        else
        {
            array_push(_at, [mp_card_x(i), arg1 * 0.52]);
        }
    }
    var _x = global.mp_pcx;
    var _y = global.mp_pcy;
    var _to = -1;
    if (mp_vote.over == -1 || global.mp_pc_show <= 0)
    {
        if (global.mp_pc_show <= 0)
        {
            _to = (mp_vote.evil == 2) ? 0 : ((mp_vote.n - 1) div 2);
        }
    }
    var _dx = [0, 0, -1, 1];
    var _dy = [-1, 1, 0, 0];
    for (var i = 0; i < 4; i++)
    {
        if (global.mp_be[12 + i] || global.mp_again(i, false))
        {
            var _best = 999999;
            for (var k = 0; k < array_length(_at); k++)
            {
                var _far = ((_at[k][0] - _x) * _dx[i]) + ((_at[k][1] - _y) * _dy[i]);
                var _off = abs((_at[k][0] - _x) * _dy[i]) + abs((_at[k][1] - _y) * _dx[i]);
                if (_far > 8 && (_far + (_off * 2.5)) < _best)
                {
                    _best = _far + (_off * 2.5);
                    _to = k;
                }
            }
        }
    }
    if (_to >= 0 && _to < array_length(_at))
    {
        global.mp_pcx = _at[_to][0];
        global.mp_pcy = _at[_to][1];
    }
    global.mp_pc_show = 1;
    global.mp_btn(0, 1001);
};

global.mp_pad_shake = function()
{
    var _hp = instance_exists(obj_player) ? obj_player.player_health : -1;
    if (_hp >= 0 && _hp < global.mp_rum_hp && global.mp_pad_on)
    {
        global.mp_rum = 0.28;
    }
    global.mp_rum_hp = _hp;
    if (global.mp_rum > 0)
    {
        global.mp_rum -= 1 / 60;
        if (global.mp_pad >= 0)
        {
            var _p = (global.mp_rum > 0 && global.mp_pad_on) ? 0.6 : 0;
            gamepad_set_vibration(global.mp_pad, _p, _p);
        }
    }
};

global.mp_kh = function(arg0)
{
    return keyboard_check(arg0) || (arg0 >= 2 && arg0 < 256 && global.mp_vh[arg0]);
};

global.mp_mh = function(arg0)
{
    return mouse_check_button(arg0) || (arg0 >= 1 && arg0 < 6 && global.mp_vmh[arg0]);
};

global.mp_mx = function(arg0)
{
    return global.mp_pad_on ? global.mp_pcx : device_mouse_x_to_gui(arg0);
};

global.mp_my2 = function(arg0)
{
    return global.mp_pad_on ? global.mp_pcy : device_mouse_y_to_gui(arg0);
};

// what to press, in controller words
global.mp_hint = function(arg0)
{
    if (!global.mp_pad_on)
    {
        return arg0;
    }
    var _t = arg0;
    var _swap = ["HOLD RIGHT CLICK: SHOOT", "R STICK: AIM   HOLD RT: SHOOT", "W OR SPACE", "A", "ARROWS OR MOUSE", "STICK", "ENTER OR CLICK THE PICTURE", "A OR RT ON THE PICTURE", "RIGHT CLICK", "LT", "MOUSE: DRAW", "R STICK + RT: DRAW", "ARROWS", "STICK", "ENTER", "A", "ESC", "B", "WASD", "STICK", "W/S", "STICK", "A/D", "STICK", "Q/E", "LB/RB", "SPACE", "A", "press space", "press A", "Z: UNDO", "X: UNDO", "S: GO DOWN", "DOWN: GO DOWN", "D: DISCORD", "RIGHT: DISCORD", "P: KEEP", "START: KEEP", "T: CHAT", "Y: CHAT"];
    for (var i = 0; i < array_length(_swap); i += 2)
    {
        if (string_pos(_swap[i], _t) > 0)
        {
            _t = string_replace_all(_t, _swap[i], _swap[i + 1]);
        }
    }
    return _t;
};

global.mp_pad_name = function(arg0)
{
    switch (arg0)
    {
        case "dash":
            return "A";
        case "parry":
            return "B";
        case "taunt":
            return "X";
        case "vent":
            return "Y";
    }
    return string_upper(arg0);
};

global.mp_qte_name = function(arg0)
{
    return global.mp_pad_on ? string_char_at("ABXY", 1 + (arg0 % 4)) : chr(arg0);
};

// writing without a keyboard. LB and RB change the last letter, X adds one, Y takes one away
global.mp_pad_type = function(arg0, arg1)
{
    global.mp_typing = [arg0, arg1, global.mp_steps];
    if (!global.mp_pad_on || global.mp_hold || global.mp_phone)
    {
        return arg0;
    }
    var _all = (arg1 == 45) ? "0123456789." : ((arg1 == 60) ? "ABCDEFGHIJKLMNOPQRSTUVWXYZ" : "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ");
    var _n = string_length(arg0);
    if (global.mp_be[2] && _n < ((arg1 == 60) ? 5 : arg1))
    {
        blip(snd_menuclick, 1.2);
        return arg0 + string_char_at(_all, 1);
    }
    if (global.mp_be[3] && _n > 0)
    {
        blip(snd_menuclick, 0.8);
        return string_copy(arg0, 1, _n - 1);
    }
    var _way = ((global.mp_be[5] || global.mp_again(1, true)) ? 1 : 0) - ((global.mp_be[4] || global.mp_again(0, true)) ? 1 : 0);
    if (_way != 0)
    {
        blip(snd_menuclick, 1);
        if (_n == 0)
        {
            return string_char_at(_all, 1);
        }
        var _p = max(1, string_pos(string_upper(string_char_at(arg0, _n)), _all)) - 1;
        _p = (_p + _way + string_length(_all)) % string_length(_all);
        return string_copy(arg0, 1, _n - 1) + string_char_at(_all, _p + 1);
    }
    return arg0;
};

global.mp_pad_draw = function(arg0, arg1)
{
    if (!global.mp_pad_on || (global.mp_phone && !(mp_charge > 0 || mp_sn_hold > 0.3 || global.mp_guns)))
    {
        exit;
    }
    draw_set_font(fnt_pink);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if (mode == "off" && !wipe_on && !mp_esc)
    {
        with (obj_pink)
        {
            if (state == "question")
            {
                other.menu_text((arg0 / 2) - 140 + options_offset_x, arg1 - 100, "LB", 24, 5298175);
                other.menu_text((arg0 / 2) + 140 + options_offset_x, arg1 - 100, "RB", 24, 5298175);
            }
        }
        if (global.mp_on && mp_vote != undefined && mp_vote.won == -1 && mp_vote.time >= mp_vote_open)
        {
            menu_text(arg0 / 2, arg1 - 24, "D-PAD: CHOOSE     A: VOTE", 22, 14997463);
        }
    }
    if (mode == "mp" && mp_chsel == undefined && mp_maps == undefined && !(mp_browse && mp_phase == "off"))
    {
        var _rows = mp_rows();
        if (mp_pick_row >= 0 && mp_pick_row < array_length(_rows) && array_contains(["name", "code", "ip", "lname"], _rows[mp_pick_row][0]))
        {
            draw_set_halign(fa_left);
            menu_text(920, mp_row_y(mp_pick_row), "LB/RB: LETTER   X: ADD   Y: ERASE", 18, 5298175);
        }
    }
    if (global.mp_pc_show > 0)
    {
        var _x = global.mp_pcx;
        var _y = global.mp_pcy;
        draw_set_alpha(min(1, global.mp_pc_show * 2));
        if (mode == "off" && global.mp_on && (global.mp_guns || mp_charge > 0 || mp_sn_hold > 0) && mp_vote == undefined)
        {
            draw_circle_color(_x, _y, 13, c_black, c_black, true);
            draw_circle_color(_x, _y, 12, c_white, c_white, true);
            draw_circle_color(_x, _y, 3, #FF3C3C, #FF3C3C, false);
        }
        else
        {
            draw_triangle_color(_x - 3, _y - 5, _x - 3, _y + 29, _x + 22, _y + 20, c_black, c_black, c_black, false);
            draw_triangle_color(_x, _y, _x, _y + 23, _x + 16, _y + 17, c_white, c_white, c_white, false);
        }
        draw_set_alpha(1);
    }
    draw_set_halign(fa_left);
};
