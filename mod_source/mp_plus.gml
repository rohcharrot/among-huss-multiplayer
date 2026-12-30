// ================= COLOURS FOR LUIGI, SUSIE AND SANS =================
// 6 letters: the tint of all 3, then the glow of all 3. a = none
mp_look_names = ["NONE", "RED", "ORANGE", "YELLOW", "GREEN", "CYAN", "BLUE", "PURPLE", "PINK", "BROWN", "GRAY", "BLACK"];
mp_look_cols = [ #FFFFFF, #FF4646, #FF9632, #FFE63C, #50E650, #46E6FF, #4678FF, #AA50FF, #FF78D2, #A06E3C, #A0A0AA, #28282D];

mp_look_ok = function(arg0)
{
    var _out = "";
    for (var i = 1; i <= 6; i++)
    {
        var _c = (is_string(arg0) && i <= string_length(arg0)) ? ord(string_char_at(arg0, i)) : 97;
        _out += chr((_c >= 97 && _c < 109) ? _c : 97);
    }
    return _out;
};

mp_look_at_i = function(arg0, arg1)
{
    return clamp(ord(string_char_at(arg0, arg1 + 1)) - 97, 0, 11);
};

ini_open("multiplayer.ini");
mp_my_look = mp_look_ok(ini_read_string("look", "chars", "aaaaaa"));
ini_close();
mp_cl = mp_my_look;

mp_mul = function(arg0, arg1)
{
    return make_color_rgb((color_get_red(arg0) * color_get_red(arg1)) / 255, (color_get_green(arg0) * color_get_green(arg1)) / 255, (color_get_blue(arg0) * color_get_blue(arg1)) / 255);
};

// look, who, and then the same as draw_sprite_ext
mp_spr = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10)
{
    var _t = mp_look_at_i(arg0, arg1 - 1);
    var _g = mp_look_at_i(arg0, arg1 + 2);
    if (_g > 0)
    {
        var _o = max(0.8, abs(arg6));
        gpu_set_fog(true, mp_look_cols[_g], 0, 0);
        draw_sprite_ext(arg2, arg3, arg4 - _o, arg5, arg6, arg7, arg8, c_white, arg10 * 0.9);
        draw_sprite_ext(arg2, arg3, arg4 + _o, arg5, arg6, arg7, arg8, c_white, arg10 * 0.9);
        draw_sprite_ext(arg2, arg3, arg4, arg5 - _o, arg6, arg7, arg8, c_white, arg10 * 0.9);
        draw_sprite_ext(arg2, arg3, arg4, arg5 + _o, arg6, arg7, arg8, c_white, arg10 * 0.9);
        gpu_set_fog(false, c_white, 0, 0);
    }
    if (_t == 0)
    {
        draw_sprite_ext(arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10);
        exit;
    }
    draw_sprite_ext(arg2, arg3, arg4, arg5, arg6, arg7, arg8, mp_mul(arg9, merge_color(mp_look_cols[_t], c_white, 0.25)), arg10);
    gpu_set_fog(true, mp_mul(arg9, mp_look_cols[_t]), 0, 0);
    draw_sprite_ext(arg2, arg3, arg4, arg5, arg6, arg7, arg8, c_white, arg10 * 0.22);
    gpu_set_fog(false, c_white, 0, 0);
};

// ================= GAME RULES (host) =================
mp_opt_new = function()
{
    return { h: 3, l: 0, c: 1, e: 2, b: 1, s: 1, u: 1, k: [] };
};

mp_opt_read = function(arg0)
{
    var _o = mp_opt_new();
    if (!is_struct(arg0))
    {
        return _o;
    }
    _o.h = floor(mp_num(variable_struct_get(arg0, "h"), 3, 1, 8));
    _o.l = floor(mp_num(variable_struct_get(arg0, "l"), 0, 0, 5));
    _o.c = floor(mp_num(variable_struct_get(arg0, "c"), 1, 0, 2));
    _o.e = floor(mp_num(variable_struct_get(arg0, "e"), 2, 0, 3));
    _o.b = floor(mp_num(variable_struct_get(arg0, "b"), 1, 0, 1));
    _o.s = floor(mp_num(variable_struct_get(arg0, "s"), 1, 0, 1));
    _o.u = floor(mp_num(variable_struct_get(arg0, "u"), 1, 0, 1));
    var _k = variable_struct_get(arg0, "k");
    if (is_array(_k))
    {
        var _seen = [];
        for (var i = 0; i < min(array_length(_k), array_length(mp_deck)); i++)
        {
            if (!is_array(_k[i]) || array_length(_k[i]) < 2)
            {
                continue;
            }
            var _id = floor(mp_num(_k[i][0], -1, -1, array_length(mp_deck) - 1));
            if (_id < 0 || _id == 43 || array_contains(_seen, _id))
            {
                continue;
            }
            array_push(_seen, _id);
            array_push(_o.k, [_id, floor(mp_num(_k[i][1], 1, 1, mp_deck[_id].cap))]);
        }
    }
    return _o;
};

mp_opt_same = function(arg0)
{
    return json_stringify(mp_opt_read(arg0)) == json_stringify(mp_opt_new());
};

mp_opt_json = undefined;
try
{
    mp_opt_json = json_parse(read_text("mp_rules.txt"));
}
catch (_bad)
{
    mp_opt_json = undefined;
}
// mp_opt: the run right now. mp_opt_set: what we picked in the lobby
mp_opt_set = mp_opt_read(mp_opt_json);
mp_opt = mp_opt_new();
mp_opt_said = "";
mp_opt_go = false;

mp_opt_c = ["OFF", "1 PER 25 ROUNDS", "ALWAYS"];
mp_opt_e = ["OFF", "LESS", "NORMAL", "WAY TOO MANY"];
mp_opt_words = function(arg0)
{
    var _w = [];
    if (arg0.h != 3)
    {
        array_push(_w, string(arg0.h) + ((arg0.h == 1) ? " heart" : " hearts"));
    }
    if (arg0.l > 0)
    {
        array_push(_w, string(arg0.l) + ((arg0.l == 1) ? " extra life" : " extra lives"));
    }
    if (arg0.c != 1)
    {
        array_push(_w, (arg0.c == 0) ? "no continues" : "always continue");
    }
    if (arg0.e != 2)
    {
        array_push(_w, (arg0.e == 0) ? "no events" : ((arg0.e == 1) ? "less events" : "too many events"));
    }
    if (arg0.b == 0)
    {
        array_push(_w, "no bosses");
    }
    if (arg0.s == 0)
    {
        array_push(_w, "no special rounds");
    }
    if (arg0.u == 0)
    {
        array_push(_w, "no curses");
    }
    var _n = 0;
    for (var i = 0; i < array_length(arg0.k); i++)
    {
        _n += arg0.k[i][1];
    }
    if (_n > 0)
    {
        array_push(_w, string(_n) + ((_n == 1) ? " card from the start" : " cards from the start"));
    }
    var _s = "";
    for (var i = 0; i < array_length(_w); i++)
    {
        _s += ((i > 0) ? ", " : "") + _w[i];
    }
    return _s;
};

mp_opt_ev = function()
{
    var _all = [0, 0.5, 1, 2.2];
    return global.mp_on ? _all[mp_opt.e] : 1;
};

global.mp_opt_boss = function()
{
    return !global.mp_on || mp_opt.b == 1;
};

mp_plus_begin = mp_begin;
mp_begin = function(arg0, arg1, arg2)
{
    mp_plus_begin(arg0, arg1, arg2);
    mp_cont = undefined;
    mp_cont_back = false;
    mp_cont_no = false;
    mp_cont_used = [];
    mp_opt_go = true;
    for (var i = 0; i < array_length(mp_opt.k); i++)
    {
        var _k = mp_opt.k[i];
        mp_have[_k[0]] = _k[1];
        if (_k[0] == 8)
        {
            mp_less = 1;
        }
    }
    mp_lives = mp_opt.l + mp_have[7];
    mp_shield = mp_have[4];
};

mp_plus_start = mp_start;
mp_start = function()
{
    mp_opt = mp_solo ? mp_opt_new() : mp_opt_read(mp_opt_set);
    mp_plus_start();
};

mp_plus_kind = mp_kind;
mp_kind = function(arg0)
{
    var _k = mp_plus_kind(arg0);
    if ((_k >= 100 && mp_opt.b == 0) || (_k >= 0 && _k < 100 && mp_opt.s == 0))
    {
        return -1;
    }
    return _k;
};

mp_plus_was = mp_was_boss;
mp_was_boss = function(arg0)
{
    return mp_opt.b == 1 && mp_plus_was(arg0);
};

mp_plus_stats = mp_stats;
mp_stats = function(arg0)
{
    mp_plus_stats(arg0);
    global.mp_often *= mp_opt_ev();
    if (mp_opt_go && instance_exists(obj_player))
    {
        // the run starts with all the hearts we picked
        mp_opt_go = false;
        with (obj_player)
        {
            player_health = max_health;
            heart_gain = 0;
            other.mp_hp_old = max_health;
        }
    }
};

// ---- the rules screen ----
mp_rule = undefined;
mp_rule_open = function()
{
    mp_rule = { row: 0, cards: false, at: 0, time: 0 };
    warp = 0.4;
};

mp_rule_done = function()
{
    write_text("mp_rules.txt", json_stringify(mp_opt_set));
    mp_tell_list();
    mp_rule = undefined;
    blip(snd_close, 1.1);
};

mp_rule_rows = function()
{
    var _o = mp_opt_set;
    var _n = 0;
    for (var i = 0; i < array_length(_o.k); i++)
    {
        _n += _o.k[i][1];
    }
    return [["h", "STARTING HEARTS", string(_o.h)], ["l", "EXTRA LIVES", string(_o.l)], ["c", "CONTINUES", mp_opt_c[_o.c]], ["e", "RANDOM EVENTS", mp_opt_e[_o.e]], ["b", "BOSSES", (_o.b == 1) ? "ON" : "OFF"], ["s", "SPECIAL ROUNDS", (_o.s == 1) ? "ON" : "OFF"], ["u", "CURSES", (_o.u == 1) ? "ON" : "OFF"], ["k", "STARTING CARDS", (_n == 0) ? "NONE" : string(_n)], ["r", "NORMAL RULES", ""], ["x", "BACK", ""]];
};

mp_rule_info = ["how many hearts everybody starts with. sans always has 1", "how often u get up again by urself", "after everybody dies, vote if u want to keep going", "pepsi cat, ads, the bee and all that. kreekcraft still comes", "knight, evil scary, king dice, mario", "every 10 rounds", "curses and greater curses", "upgrades and curses the whole team has from the start", "put everything back", ""];

mp_rule_change = function(arg0, arg1)
{
    var _o = mp_opt_set;
    switch (arg0)
    {
        case "h":
            _o.h = 1 + ((_o.h - 1 + arg1 + 8) % 8);
            break;
        case "l":
            _o.l = (_o.l + arg1 + 6) % 6;
            break;
        case "c":
            _o.c = (_o.c + arg1 + 3) % 3;
            break;
        case "e":
            _o.e = (_o.e + arg1 + 4) % 4;
            break;
        case "b":
            _o.b = 1 - _o.b;
            break;
        case "s":
            _o.s = 1 - _o.s;
            break;
        case "u":
            _o.u = 1 - _o.u;
            break;
        case "r":
            mp_opt_set = mp_opt_new();
            break;
    }
    blip(snd_menuclick, 1.2);
};

mp_rule_n = function(arg0)
{
    for (var i = 0; i < array_length(mp_opt_set.k); i++)
    {
        if (mp_opt_set.k[i][0] == arg0)
        {
            return mp_opt_set.k[i][1];
        }
    }
    return 0;
};

mp_rule_card = function(arg0, arg1)
{
    if (arg0 == 43)
    {
        blip(snd_huh, 1);
        exit;
    }
    var _all = mp_deck[arg0].cap + 1;
    var _n = (mp_rule_n(arg0) + arg1 + _all) % _all;
    for (var i = array_length(mp_opt_set.k) - 1; i >= 0; i--)
    {
        if (mp_opt_set.k[i][0] == arg0)
        {
            array_delete(mp_opt_set.k, i, 1);
        }
    }
    if (_n > 0)
    {
        array_push(mp_opt_set.k, [arg0, _n]);
    }
    blip(snd_ding, 0.9 + (0.1 * _n));
};

// upgrades first, then curses, then greater curses
mp_rule_list = [];
for (var k = 0; k < 4; k++)
{
    for (var i = 0; i < array_length(mp_deck); i++)
    {
        if (mp_deck[i].when == k && i != 43)
        {
            array_push(mp_rule_list, i);
        }
    }
}

mp_rule_spot = function(arg0, arg1, arg2)
{
    var _tall = ceil(array_length(mp_rule_list) / 4);
    return [(arg1 * 0.045) + ((arg0 div _tall) * arg1 * 0.235), (arg2 * 0.18) + ((arg0 % _tall) * ((arg2 * 0.66) / _tall))];
};

mp_rule_update = function(arg0)
{
    var _r = mp_rule;
    _r.time += arg0;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _moved = _mx != mp_mx || _my != mp_my || global.click(1) || global.click(2);
    var _over = -1;
    mp_mx = _mx;
    mp_my = _my;
    if (_r.cards)
    {
        var _n = array_length(mp_rule_list);
        var _tall = ceil(_n / 4);
        for (var i = 0; i < _n; i++)
        {
            var _s = mp_rule_spot(i, _gw, _gh);
            if (_mx > _s[0] - 8 && _mx < (_s[0] + (_gw * 0.225)) && abs(_my - _s[1]) < (((_gh * 0.66) / _tall) / 2))
            {
                _over = i;
            }
        }
        var _old = _r.at;
        if (_over >= 0 && _moved)
        {
            _r.at = _over;
        }
        if (global.tap(40))
        {
            _r.at = (_r.at + 1) % _n;
        }
        if (global.tap(38))
        {
            _r.at = (_r.at + _n - 1) % _n;
        }
        if (global.tap(39))
        {
            _r.at = (_r.at + _tall < _n) ? (_r.at + _tall) : (_r.at % _tall);
        }
        if (global.tap(37))
        {
            _r.at = (_r.at >= _tall) ? (_r.at - _tall) : min(_n - 1, (_r.at % _tall) + (_tall * 3));
        }
        if (_r.at != _old)
        {
            blip(snd_menuclick, 1);
        }
        if (global.tap(27) || (global.click(1) && _my > (_gh * 0.93) && _mx < 260))
        {
            _r.cards = false;
            blip(snd_close, 1.1);
        }
        else if (global.tap(13) || (global.click(1) && _over >= 0))
        {
            mp_rule_card(mp_rule_list[_r.at], 1);
        }
        else if (global.click(2) && _over >= 0)
        {
            mp_rule_card(mp_rule_list[_r.at], -1);
        }
        exit;
    }
    var _rows = mp_rule_rows();
    var _all = array_length(_rows);
    for (var i = 0; i < _all; i++)
    {
        if (_mx > 30 && _mx < 960 && abs(_my - ((_gh * 0.2) + (i * 52))) < 25)
        {
            _over = i;
        }
    }
    var _was = _r.row;
    if (_over >= 0 && _moved)
    {
        _r.row = _over;
    }
    if (global.tap(40))
    {
        _r.row = (_r.row + 1) % _all;
    }
    if (global.tap(38))
    {
        _r.row = (_r.row + _all - 1) % _all;
    }
    if (_r.row != _was)
    {
        blip(snd_menuclick, 1);
    }
    var _now = _rows[_r.row][0];
    if (global.tap(27))
    {
        mp_rule_done();
        exit;
    }
    var _yes = global.tap(13) || (global.click(1) && _over >= 0);
    if (_now == "x")
    {
        if (_yes)
        {
            mp_rule_done();
        }
    }
    else if (_now == "k")
    {
        if (_yes && _r.time > 0.2)
        {
            _r.cards = true;
            blip(snd_sword, 1.2);
        }
    }
    else if (_yes || (_now != "r" && global.tap(39)))
    {
        mp_rule_change(_now, 1);
    }
    else if (_now != "r" && (global.tap(37) || (global.click(2) && _over >= 0)))
    {
        mp_rule_change(_now, -1);
    }
};

mp_page_back = function(arg0, arg1)
{
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, #14122A, #14122A, #2A1440, #2A1440, false);
    draw_set_font(fnt_pink);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_alpha(1);
};

mp_rule_draw = function(arg0, arg1)
{
    var _r = mp_rule;
    var _gold = 5298175;
    mp_page_back(arg0, arg1);
    menu_text(62, arg1 * 0.09, _r.cards ? "STARTING CARDS" : "GAME RULES", 60, 16777215);
    if (_r.cards)
    {
        for (var i = 0; i < array_length(mp_rule_list); i++)
        {
            var _id = mp_rule_list[i];
            var _s = mp_rule_spot(i, arg0, arg1);
            var _n = mp_rule_n(_id);
            var _me = i == _r.at;
            if (_me)
            {
                draw_set_color(#B43C64);
                draw_rectangle(_s[0] - 8, _s[1] - 13, _s[0] + (arg0 * 0.222), _s[1] + 13, false);
            }
            menu_text(_s[0], _s[1], ((mp_deck[_id].when > 0) ? "- " : "") + mp_deck[_id].name + ((_n > 0) ? ("  x" + string(_n)) : ""), 19, (_n > 0) ? _gold : (_me ? 16777215 : merge_color(mp_deck[_id].tint, #787882, 0.35)));
        }
        var _d = mp_deck[mp_rule_list[_r.at]];
        menu_text(62, arg1 * 0.885, _d.line1 + " " + _d.line2 + "   (max " + string(_d.cap) + ")", 24, 16777215);
        menu_text(62, arg1 * 0.955, "BACK", 30, _gold);
        draw_set_halign(fa_right);
        menu_text(arg0 - 30, arg1 - 26, global.mp_hint("ENTER OR CLICK: ONE MORE   RIGHT CLICK: ONE LESS   ESC: BACK"), 20, 14997463);
        draw_set_halign(fa_left);
        exit;
    }
    var _rows = mp_rule_rows();
    for (var i = 0; i < array_length(_rows); i++)
    {
        var _y = (arg1 * 0.2) + (i * 52);
        var _me = i == _r.row;
        if (_me)
        {
            slab(40, _y - 25, 480, _y + 25, 12, 11813400, 11813400);
        }
        menu_text(66, _y, _rows[i][1], _me ? 38 : 34, _me ? 16777215 : 11179670);
        if (_rows[i][2] != "")
        {
            slab(510, _y - 21, 960, _y + 21, 8, 2624528, 2624528);
            menu_text(532, _y, "<  " + _rows[i][2] + "  >", 28, _me ? _gold : 14141640);
        }
    }
    menu_text(66, arg1 * 0.9, mp_rule_info[_r.row], 24, 14141640);
    if (!mp_opt_same(mp_opt_set))
    {
        menu_text(66, arg1 * 0.945, "with changed rules, the round u reach doesnt count for the leaderboards", 21, 5921535);
    }
};

// ================= CONTINUE: everybody died, but u can vote to keep going =================
mp_cont = undefined;
mp_cont_back = false;
mp_cont_no = false;
mp_cont_used = [];
mp_cont_long = 15;

mp_cont_block = function()
{
    return (mp_round - 1) div 25;
};

// host. true = dont end the run now
mp_cont_ask = function()
{
    if (mp_cont_no || mp_opt.c == 0 || (mp_opt.c == 1 && array_contains(mp_cont_used, mp_cont_block())))
    {
        return false;
    }
    if (wipe_on || global.mp_coming_back || (room != Skeld && room != BOSS))
    {
        // the room changes right now, ask in a moment
        return true;
    }
    mp_all(
    {
        t: "cn"
    });
    mp_cont_open();
    return true;
};

mp_cont_open = function()
{
    mp_esc = false;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        mp_list[i].cv = -1;
    }
    mp_pause(true);
    mp_unpause = 0;
    mp_cont = { time: 0, pick: 0 };
    audio_play_sound(snd_wall, 1, false);
};

mp_cont_set = function(arg0, arg1)
{
    if (mp_cont == undefined || arg0 == undefined)
    {
        exit;
    }
    arg0.cv = arg1;
    var _v = [];
    for (var i = 0; i < array_length(mp_list); i++)
    {
        array_push(_v, [mp_list[i].pid, mp_list[i].cv]);
    }
    mp_all(
    {
        t: "cs",
        v: _v
    });
};

mp_cont_pick = function(arg0)
{
    blip(snd_sword, (arg0 == 1) ? 1.2 : 0.8);
    var _me = mp_find(mp_me);
    if (mp_host)
    {
        mp_cont_set(_me, arg0);
    }
    else
    {
        if (_me != undefined)
        {
            _me.cv = arg0;
        }
        mp_send(mp_sock,
        {
            t: "cv",
            s: arg0
        });
    }
};

mp_cont_end = function(arg0)
{
    mp_cont = undefined;
    if (arg0)
    {
        array_push(mp_cont_used, mp_cont_block());
        mp_cont_back = true;
        mp_esc = false;
        mp_unpause_go();
        exit;
    }
    mp_cont_no = true;
    mp_pause(false);
};

mp_cont_tick = function(arg0)
{
    if (mp_cont == undefined)
    {
        exit;
    }
    if (!mp_paused || !global.mp_on || mp_over)
    {
        mp_cont = undefined;
        exit;
    }
    mp_cont.time += arg0;
    if (!mp_esc && mp_cont.time > 0.6)
    {
        var _gw = display_get_gui_width();
        var _gh = display_get_gui_height();
        for (var i = 0; i < 2; i++)
        {
            if (abs(global.mouse_gx() - ((_gw / 2) + ((i == 0) ? -190 : 190))) < 165 && abs(global.mouse_gy() - (_gh * 0.56)) < 46)
            {
                if (mp_cont.pick != i && (global.mouse_gx() != mp_mx || global.mouse_gy() != mp_my))
                {
                    mp_cont.pick = i;
                    blip(snd_menuclick, 1);
                }
                if (global.click(1))
                {
                    mp_cont.pick = i;
                    mp_cont_pick(1 - i);
                }
            }
        }
        mp_mx = global.mouse_gx();
        mp_my = global.mouse_gy();
        if (mp_cont != undefined && (global.tap(37) || global.tap(39)))
        {
            mp_cont.pick = global.tap(37) ? 0 : 1;
            blip(snd_menuclick, 1);
        }
        if (mp_cont != undefined && global.tap(13))
        {
            mp_cont_pick(1 - mp_cont.pick);
        }
    }
    if (!mp_host || mp_cont == undefined)
    {
        exit;
    }
    var _yes = 0;
    var _no = 0;
    var _all = 0;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (!_p.ok || _p.wait)
        {
            continue;
        }
        _all++;
        _yes += ((_p.cv == 1) ? 1 : 0);
        _no += ((_p.cv == 0) ? 1 : 0);
    }
    if ((_yes + _no) >= _all || (mp_cont.time > mp_cont_long && !mp_solo))
    {
        // same amount of votes: keep going. nobody voted: its over
        var _go = _yes > 0 && _yes >= _no;
        mp_all(
        {
            t: "ce",
            y: _go ? 1 : 0
        });
        mp_cont_end(_go);
    }
};

mp_plus_unpause = mp_unpause_tick;
mp_unpause_tick = function(arg0)
{
    mp_plus_unpause(arg0);
    mp_cont_tick(arg0);
};

mp_plus_keys = mp_pause_keys;
mp_pause_keys = function()
{
    if (mp_cont != undefined)
    {
        // no unpausing while everybody votes
        if (global.tap(27))
        {
            mp_esc = !mp_esc;
        }
        exit;
    }
    mp_plus_keys();
};

mp_plus_pause = mp_pause;
mp_pause = function(arg0)
{
    var _was = mp_paused;
    mp_plus_pause(arg0);
    if (_was && !arg0 && mp_cont_back)
    {
        // awake again: everybody gets up
        mp_cont_back = false;
        if (global.mp_on && !mp_over && instance_exists(obj_player))
        {
            mp_revive(9, "ONE MORE TRY");
            mp_tired = 0;
            with (obj_kreekcraft)
            {
                // or his timer ends the run again right away
                if (state == "failure")
                {
                    state = "success";
                }
            }
            with (obj_player)
            {
                player_health = max_health;
                global.mp_field_go(id, 3);
            }
            mp_hp_old = obj_player.max_health;
        }
    }
};

mp_plus_reset = mp_more_reset;
mp_more_reset = function()
{
    mp_cont = undefined;
    mp_cont_back = false;
    mp_plus_reset();
};

mp_plus_pdraw = mp_pause_draw;
mp_pause_draw = function(arg0, arg1)
{
    if (mp_cont == undefined)
    {
        mp_plus_pdraw(arg0, arg1);
        exit;
    }
    if (sprite_exists(mp_pause_pic))
    {
        draw_sprite_stretched(mp_pause_pic, 0, 0, 0, arg0, arg1);
    }
    draw_set_alpha(0.78);
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, #140008, #140008, #000000, #000000, false);
    draw_set_alpha(1);
    if (mp_esc)
    {
        exit;
    }
    var _c = mp_cont;
    draw_set_halign(fa_center);
    menu_text(arg0 / 2, arg1 * 0.2, mp_solo ? "U ARE DED" : "EVERYBODY IS DED", 74, 3984895);
    menu_text(arg0 / 2, arg1 * 0.33, "CONTINUE?", 96 + (4 * sin(current_time / 200)), 5298175);
    menu_text(arg0 / 2, arg1 * 0.43, (mp_opt.c == 2) ? ("round " + string(mp_round)) : ("round " + string(mp_round) + ". u only get 1 of these until round " + string(((mp_cont_block() + 1) * 25) + 1)), 25, 14141640);
    for (var i = 0; i < 2; i++)
    {
        var _x = (arg0 / 2) + ((i == 0) ? -190 : 190);
        var _y = arg1 * 0.56;
        var _on = _c.pick == i;
        var _col = (i == 0) ? #2DA046 : #B42D3C;
        slab(_x - 165, _y - 46, _x + 165, _y + 46, 14, _on ? _col : 2624528, _on ? _col : 2624528);
        menu_text(_x, _y, (i == 0) ? "KEEP GOING" : "GIVE UP", _on ? 40 : 34, _on ? 16777215 : 11179670);
        // who wants what
        var _n = 0;
        for (var k = 0; k < array_length(mp_list); k++)
        {
            var _p = mp_list[k];
            if (_p.ok && _p.cv == (1 - i) && sprite_exists(_p.spr))
            {
                gpu_set_tex_filter(true);
                mp_draw_who(_p, _x - 140 + (_n * 40), _y + 82, 0.4, 0, c_white, 1);
                gpu_set_tex_filter(false);
                _n++;
            }
        }
    }
    if (!mp_solo)
    {
        menu_text(arg0 / 2, arg1 * 0.8, string(max(0, ceil(mp_cont_long - _c.time))), 44, 16777215);
    }
    menu_text(arg0 / 2, arg1 * 0.9, global.mp_hint("ARROWS OR MOUSE: CHOOSE   ENTER: VOTE   ESC: LEAVE"), 22, 14997463);
};

mp_plus_client = mp_from_client;
mp_from_client = function(arg0, arg1)
{
    if (arg1.t == "cv")
    {
        arg0.heard = current_time;
        if (arg0.ok && !arg0.wait)
        {
            mp_cont_set(arg0, (mp_num(variable_struct_get(arg1, "s"), 0, 0, 1) >= 1) ? 1 : 0);
        }
        exit;
    }
    mp_plus_client(arg0, arg1);
};

mp_plus_host = mp_from_host;
mp_from_host = function(arg0)
{
    switch (arg0.t)
    {
        case "cn":
            mp_heard = current_time;
            if (global.mp_on && !mp_over && !wipe_on && instance_number(obj_player) > 0)
            {
                mp_cont_open();
            }
            exit;
        case "cs":
            mp_heard = current_time;
            for (var i = 0; i < min(array_length(arg0.v), 16); i++)
            {
                var _p = mp_find(arg0.v[i][0]);
                if (_p != undefined)
                {
                    _p.cv = floor(mp_num(arg0.v[i][1], -1, -1, 1));
                }
            }
            exit;
        case "ce":
            mp_heard = current_time;
            if (global.mp_on && !mp_over)
            {
                mp_cont_end(arg0.y == 1);
            }
            exit;
        case "go":
        case "lj":
            mp_opt = mp_opt_read(variable_struct_get(arg0, "o"));
            break;
        case "pz":
            // a new host takes over and asks again if it has to
            mp_cont = undefined;
            break;
        case "over":
            mp_cont = undefined;
            break;
    }
    mp_plus_host(arg0);
};

mp_plus_heir = mp_heir_tick;
mp_heir_tick = function()
{
    if (mp_heir != undefined && mp_paused)
    {
        mp_cont = undefined;
    }
    mp_plus_heir();
};

// ================= PROGRESS: the numbers for the leaderboards =================
mp_pg_letters = function(arg0)
{
    // 32 random numbers and letters
    return md5_string_utf8(arg0 + string(get_timer()) + "-" + string(irandom(2000000000)) + "-" + string(irandom(2000000000)) + "-" + string(date_current_datetime() * 100000) + "-" + string(delta_time) + "-" + string(display_get_width() * window_get_x()));
};

mp_pg_new = function()
{
    randomize();
    var _md = mp_pg_letters("device");
    var _dev = "";
    for (var i = 1; i <= 12; i++)
    {
        _dev += chr(65 + ((string_pos(string_char_at(_md, i), "0123456789abcdef") - 1) + (((i * 7) % 11) div 2)));
    }
    return { dev: _dev, key: mp_pg_letters("key"), linked: false, seen: false, show: true, solo: 0, sm: 1, multi: 0, mm: 1, c: {}, rev: 0 };
};

mp_pg_three = function(arg0)
{
    var _out = [0, 0, 0];
    if (is_array(arg0))
    {
        for (var i = 0; i < min(3, array_length(arg0)); i++)
        {
            _out[i] = floor(mp_num(arg0[i], 0, 0, 10000000));
        }
    }
    return _out;
};

mp_pg = mp_pg_new();
try
{
    var _in = json_parse(read_text("mp_progress.txt"));
    if (is_struct(_in) && string_length(_in.dev) == 12 && string_length(_in.key) == 32)
    {
        mp_pg.dev = _in.dev;
        mp_pg.key = _in.key;
        mp_pg.linked = _in.linked == true;
        mp_pg.seen = _in.seen == true;
        mp_pg.show = _in.show == true;
        mp_pg.solo = floor(mp_num(_in.solo, 0, 0, 999));
        mp_pg.sm = floor(mp_num(_in.sm, 1, 0, 2));
        mp_pg.multi = floor(mp_num(_in.multi, 0, 0, 999));
        mp_pg.mm = floor(mp_num(_in.mm, 1, 0, 2));
        mp_pg.rev = floor(mp_num(_in.rev, 0, 0, 1000000000));
        var _names = variable_struct_get_names(_in.c);
        for (var i = 0; i < min(8, array_length(_names)); i++)
        {
            variable_struct_set(mp_pg.c, _names[i], mp_pg_three(variable_struct_get(_in.c, _names[i])));
        }
    }
}
catch (_bad)
{
    // the first time, or a broken file
}
mp_pg_dirty = false;
mp_pg_wait = 0;
mp_pg_last = -1;

mp_pg_save = function()
{
    mp_pg_dirty = false;
    mp_pg_wait = 0;
    write_text("mp_progress.txt", json_stringify(mp_pg));
};

mp_pg_cheat = function()
{
    return dev_mode || dev_cheat || global.whip_on;
};

// 0 amogus, 1 taunts that worked, 2 missed taunts
mp_pg_add = function(arg0, arg1)
{
    if (mp_pg_cheat() || arg1 <= 0)
    {
        exit;
    }
    var _a = mp_pg_three(variable_struct_get(mp_pg.c, mp_pg.dev));
    _a[arg0] += arg1;
    variable_struct_set(mp_pg.c, mp_pg.dev, _a);
    mp_pg_dirty = true;
};

mp_pg_sum = function(arg0)
{
    var _n = 0;
    var _names = variable_struct_get_names(mp_pg.c);
    for (var i = 0; i < array_length(_names); i++)
    {
        var _a = mp_pg_three(variable_struct_get(mp_pg.c, _names[i]));
        _n += _a[arg0];
    }
    return _n;
};

mp_plus_score = mp_score_add;
mp_score_add = function(arg0)
{
    mp_plus_score(arg0);
    if (arg0 == mp_me)
    {
        mp_pg_add(0, 1);
    }
};

mp_pg_taunt = false;
global.mp_pg_taunt = function()
{
    if (mp_pg_taunt)
    {
        mp_pg_add(2, 1);
    }
    mp_pg_taunt = true;
};

mp_plus_award = award_add;
award_add = function(arg0)
{
    if (arg0 == "parries")
    {
        mp_pg_add(1, 1);
        mp_pg_taunt = false;
    }
    mp_plus_award(arg0);
};

mp_pg_stage = function(arg0, arg1)
{
    if (mp_pg_cheat())
    {
        exit;
    }
    if (arg1 && arg0 > mp_pg.solo)
    {
        mp_pg.solo = min(999, arg0);
        mp_pg.sm = global.by_mode(0, 1, 2);
        mp_pg_dirty = true;
    }
    if (!arg1 && arg0 > mp_pg.multi)
    {
        mp_pg.multi = min(999, arg0);
        mp_pg.mm = global.by_mode(0, 1, 2);
        mp_pg_dirty = true;
    }
};

// ---- outfits ----
mp_fits = array_create(6, 0);
mp_fit_ok = function(arg0)
{
    if (!is_struct(arg0) || !is_string(variable_struct_get(arg0, "dr")) || !is_string(variable_struct_get(arg0, "bo")))
    {
        return 0;
    }
    return { col: floor(mp_num(variable_struct_get(arg0, "col"), 0, 0, array_length(skin_colors) - 1)), dr: string_copy(arg0.dr, 1, 5000), bo: mp_body_pack(mp_body_unpack(arg0.bo)), ha: floor(mp_num(variable_struct_get(arg0, "ha"), 0, 0, 4)), ti: floor(mp_num(variable_struct_get(arg0, "ti"), 0, 0, array_length(mp_tints) - 1)) };
};
try
{
    var _in = json_parse(read_text("mp_outfits.txt"));
    for (var i = 0; i < min(6, array_length(_in)); i++)
    {
        mp_fits[i] = mp_fit_ok(_in[i]);
    }
}
catch (_bad)
{
    // none saved yet
}

mp_fit_now = function()
{
    if (mode == "custom")
    {
        save_visor();
    }
    var _part = mp_part;
    mp_part_set(0);
    var _o = { col: global.skin_color, dr: save_drawing, bo: mp_body_pack(mp_body_cells), ha: mp_hat, ti: mp_tint };
    mp_part_set(_part);
    return _o;
};

mp_fit_wear = function(arg0)
{
    var _part = mp_part;
    mp_part_set(0);
    global.skin_color = arg0.col;
    visor = mp_visor_unpack(arg0.dr);
    mp_visor_cells = visor;
    mp_body_cells = mp_body_unpack(arg0.bo);
    mp_hat = arg0.ha;
    mp_tint = arg0.ti;
    save_visor();
    write_text("mp_body.txt", mp_body_pack(mp_body_cells));
    ini_open("multiplayer.ini");
    ini_write_real("look", "hat", mp_hat);
    ini_write_real("look", "visor", mp_tint);
    ini_close();
    custom_undo = [];
    skin_dirty = true;
    custom_jump = 0;
    mp_part_set(_part);
};

mp_look_save = function()
{
    ini_open("multiplayer.ini");
    ini_write_string("look", "chars", mp_my_look);
    ini_close();
    mp_cl = mp_my_look;
};

// ---- everything that goes to another device ----
mp_pg_pack = function()
{
    var _kills = [];
    for (var i = 0; i < array_length(killer_list); i++)
    {
        array_push(_kills, variable_struct_get(kill_count, killer_list[i]));
    }
    return json_stringify({ v: mp_pg.rev, br: best_round, rk: best_rank, kn: knight_state, df: diff_state, aw: award_got, ac: [award_count.parries, award_count.vents, award_count.deaths], ki: _kills, me: mp_fit_now(), lo: mp_my_look, fi: mp_fits });
};

mp_pg_unpack = function(arg0)
{
    var _d = undefined;
    try
    {
        _d = json_parse(arg0);
    }
    catch (_bad)
    {
        exit;
    }
    if (!is_struct(_d) || save_bad)
    {
        exit;
    }
    // numbers only go up
    best_round = max(best_round, floor(mp_num(variable_struct_get(_d, "br"), 0, 0, 9999)));
    knight_state = max(knight_state, floor(mp_num(variable_struct_get(_d, "kn"), 0, 0, 2)));
    diff_state = max(diff_state, floor(mp_num(variable_struct_get(_d, "df"), 0, 0, 2)));
    var _rk = mp_clean(variable_struct_get(_d, "rk"), 1);
    var _order = "DCBASP";
    if (_rk != "" && string_pos(_rk, _order) > ((best_rank == "") ? 0 : string_pos(best_rank, _order)))
    {
        best_rank = _rk;
    }
    var _aw = variable_struct_get(_d, "aw");
    if (is_array(_aw))
    {
        for (var i = 0; i < min(array_length(award_got), array_length(_aw)); i++)
        {
            award_got[i] = max(award_got[i], floor(mp_num(_aw[i], 0, 0, 1)));
        }
    }
    var _ac = mp_pg_three(variable_struct_get(_d, "ac"));
    award_count.parries = max(award_count.parries, _ac[0]);
    award_count.vents = max(award_count.vents, _ac[1]);
    award_count.deaths = max(award_count.deaths, _ac[2]);
    var _ki = variable_struct_get(_d, "ki");
    if (is_array(_ki))
    {
        for (var i = 0; i < min(array_length(killer_list), array_length(_ki)); i++)
        {
            variable_struct_set(kill_count, killer_list[i], max(variable_struct_get(kill_count, killer_list[i]), floor(mp_num(_ki[i], 0, 0, 1000000))));
        }
    }
    // the newest look wins. not while somebody is drawing
    var _v = floor(mp_num(variable_struct_get(_d, "v"), 0, 0, 1000000000));
    if (_v > mp_pg.rev && mode != "custom")
    {
        mp_pg.rev = _v;
        var _me = mp_fit_ok(variable_struct_get(_d, "me"));
        if (is_struct(_me))
        {
            mp_fit_wear(_me);
        }
        mp_my_look = mp_look_ok(variable_struct_get(_d, "lo"));
        mp_look_save();
        var _fi = variable_struct_get(_d, "fi");
        if (is_array(_fi))
        {
            for (var i = 0; i < min(6, array_length(_fi)); i++)
            {
                mp_fits[i] = mp_fit_ok(_fi[i]);
            }
            write_text("mp_outfits.txt", json_stringify(mp_fits));
        }
    }
    save_settings();
    mp_pg_save();
};

mp_look_changed = function()
{
    mp_pg.rev++;
    mp_pg_save();
    mp_sy_ask();
};

// ================= TALKING TO THE SERVER ABOUT IT =================
mp_sy_want = 0;
mp_sy_was = false;
mp_sy_got = false;
mp_sy_all = undefined;
mp_sy_rank = undefined;
// our own tag and the name the others see. the server decides those, not what somebody types
mp_sy_id = "";
mp_sy_name = "";
mp_sy_at = 0;
mp_sy_code = "";
mp_sy_code_at = 0;
mp_sy_in = "";
mp_sy_msg = "";
mp_sy_msg_time = 0;
mp_lbd = undefined;

mp_sy_on = function()
{
    // nothing gets sent before u opened the leaderboards or linked a device
    return mp_pg.linked || mp_pg.seen;
};

mp_sy_ask = function()
{
    if (mp_sy_on() && mp_rl_url != "")
    {
        mp_sy_want = 15;
        if (mp_rl_ok)
        {
            mp_sy_go();
        }
    }
};

// first get what the server knows, then send everything together
mp_sy_go = function()
{
    if (!mp_sy_on() || !mp_rl_ok)
    {
        exit;
    }
    mp_sy_got = false;
    mp_sy_at = current_time;
    mp_rl_send("GET|" + mp_pg.key);
};

mp_sy_tell = function()
{
    var _d = { k: mp_pg.key, n: mp_name, o: mp_pg.show ? 1 : 0, s: mp_pg.solo, sm: mp_pg.sm, m: mp_pg.multi, mm: mp_pg.mm, c: mp_pg.c };
    if (mp_pg.linked)
    {
        _d.p = mp_pg_pack();
        if (string_length(_d.p) > 88000)
        {
            variable_struct_remove(_d, "p");
        }
    }
    mp_rl_send("ME|" + json_stringify(_d));
    // after our own numbers, so they are already in it
    if (mp_lbd != undefined)
    {
        mp_rl_send("TOP|");
    }
};

mp_sy_say = function(arg0)
{
    mp_sy_msg = arg0;
    mp_sy_msg_time = 6;
};

mp_plus_rl_msg = mp_rl_msg;
mp_rl_msg = function(arg0)
{
    var _cut = string_pos("|", arg0);
    var _rest = string_delete(arg0, 1, _cut);
    switch (string_copy(arg0, 1, max(0, _cut - 1)))
    {
        case "Y":
            var _d = json_parse(_rest);
            mp_sy_got = true;
            if (is_struct(_d) && variable_struct_exists(_d, "c"))
            {
                if (_d.s > mp_pg.solo)
                {
                    mp_pg.solo = floor(mp_num(_d.s, 0, 0, 999));
                    mp_pg.sm = floor(mp_num(_d.sm, 1, 0, 2));
                }
                if (_d.m > mp_pg.multi)
                {
                    mp_pg.multi = floor(mp_num(_d.m, 0, 0, 999));
                    mp_pg.mm = floor(mp_num(_d.mm, 1, 0, 2));
                }
                var _names = variable_struct_get_names(_d.c);
                for (var i = 0; i < min(8, array_length(_names)); i++)
                {
                    var _a = mp_pg_three(variable_struct_get(_d.c, _names[i]));
                    var _b = mp_pg_three(variable_struct_get(mp_pg.c, _names[i]));
                    variable_struct_set(mp_pg.c, _names[i], [max(_a[0], _b[0]), max(_a[1], _b[1]), max(_a[2], _b[2])]);
                }
                if (mp_pg.linked && mode != "off" && is_string(_d.p) && _d.p != "")
                {
                    mp_pg_unpack(_d.p);
                }
                mp_pg_save();
            }
            mp_sy_tell();
            exit;
        case "R":
            mp_sy_rank = json_parse(_rest);
            mp_sy_id = variable_struct_exists(mp_sy_rank, "id") ? mp_clean(mp_sy_rank.id, 4) : "";
            mp_sy_name = variable_struct_exists(mp_sy_rank, "name") ? mp_clean(mp_sy_rank.name, 12) : "";
            mp_sy_want = 0;
            exit;
        case "B":
            mp_sy_all = json_parse(_rest);
            exit;
        case "K":
            mp_sy_code = mp_clean(_rest, 8);
            mp_sy_code_at = current_time;
            blip(snd_ding, 1);
            exit;
        case "W":
            if (string_length(_rest) == 32)
            {
                mp_pg.key = _rest;
                mp_pg.linked = true;
                mp_pg.seen = true;
                // the look of the other device wins the first time
                mp_pg.rev = -1;
                mp_sy_in = "";
                mp_pg_save();
                mp_sy_say("LINKED! ur progress is together now");
                blip(snd_heal, 1);
                mp_sy_go();
            }
            else
            {
                mp_sy_say("that code is wrong or too old");
                blip(snd_huh, 1);
            }
            exit;
    }
    mp_plus_rl_msg(arg0);
};

mp_plus_wait = 2;
mp_plus_tick = function()
{
    var _dt = min(delta_time / 1000000, 0.05);
    mp_sy_want = max(0, mp_sy_want - _dt);
    mp_sy_msg_time = max(0, mp_sy_msg_time - _dt);
    if (mp_plus_wait > 0)
    {
        // linked devices look for news once when the game starts
        mp_plus_wait -= _dt;
        if (mp_plus_wait <= 0 && mp_pg.linked)
        {
            mp_sy_ask();
        }
    }
    if (mp_rl_ok && !mp_sy_was)
    {
        mp_sy_go();
    }
    mp_sy_was = mp_rl_ok;
    // a taunt that is over and hit nothing
    if (mp_pg_taunt && instance_exists(obj_player) && obj_player.taunt_timer <= 0)
    {
        mp_pg_taunt = false;
        mp_pg_add(2, 1);
    }
    if (mode == "off" && global.mp_on && !mp_over && !wipe_on)
    {
        if (mp_opt_same(mp_opt) && mp_lj == undefined && mp_round > (mp_solo ? mp_pg.solo : mp_pg.multi))
        {
            mp_pg_stage(mp_round, mp_solo);
        }
        mp_pg_last = -1;
    }
    else if (mode == "off" && !global.mp_on && room == Skeld && instance_exists(obj_amogu_ui))
    {
        // the original game without cards
        mp_pg_stage(obj_amogu_ui.round_number, true);
        if (mp_pg_last > global.amongu)
        {
            mp_pg_add(0, mp_pg_last - global.amongu);
        }
        mp_pg_last = global.amongu;
    }
    else
    {
        mp_pg_last = -1;
    }
    if (mp_pg_dirty)
    {
        mp_pg_wait += _dt;
        if (mp_pg_wait > 10 || mode != "off")
        {
            mp_pg_save();
        }
    }
};

mp_plus_finish = mp_finish;
mp_finish = function(arg0)
{
    var _new = !mp_over;
    mp_plus_finish(arg0);
    if (_new)
    {
        if (mp_pg_dirty)
        {
            mp_pg_save();
        }
        mp_sy_ask();
    }
};

// ================= THE LEADERBOARDS SCREEN =================
mp_lb_tabs = [["solo", "SOLO", "highest round alone"], ["multi", "MULTIPLAYER", "highest round with friends"], ["amogus", "AMOGUS", "all the amogus u ever collected"], ["hits", "GOOD TAUNTS", "taunts that blocked something"], ["misses", "MISSED TAUNTS", "taunts that blocked nothing"]];
mp_lb_mine = function(arg0)
{
    switch (arg0)
    {
        case 0:
            return mp_pg.solo;
        case 1:
            return mp_pg.multi;
    }
    return mp_pg_sum(arg0 - 2);
};

mp_lb_open = function()
{
    mode = "mp";
    mp_lbd = { tab: 0, top: 0, row: 0, link: false, time: 0 };
    warp = 0.5;
    mp_sy_all = undefined;
    mp_sy_rank = undefined;
    mp_sy_at = current_time;
    mp_pg.seen = true;
    mp_pg_save();
    mp_rl_at = min(mp_rl_at, current_time - 5000);
    if (mp_rl_ok)
    {
        mp_sy_go();
    }
};

mp_lb_close = function()
{
    mp_lbd = undefined;
    mode = "main";
    go_page("main", 4);
    blip(snd_close, 1.1);
    warp = 0.4;
};

mp_lb_rows = function()
{
    if (mp_lbd.link)
    {
        return [["show", (mp_sy_code == "") ? "MAKE A CODE" : "NEW CODE"], ["type", "TYPE A CODE"], ["back", "BACK"]];
    }
    return [["me", "SHOW ME HERE"], ["link", "LINK A DEVICE"], ["back", "BACK"]];
};

mp_lb_do = function(arg0)
{
    blip(snd_sword, 1.2);
    switch (arg0)
    {
        case "me":
            mp_pg.show = !mp_pg.show;
            mp_pg_save();
            mp_sy_go();
            break;
        case "link":
            mp_lbd.link = true;
            mp_lbd.row = 0;
            mp_sy_code = "";
            break;
        case "back":
            if (mp_lbd.link)
            {
                mp_lbd.link = false;
                mp_lbd.row = 1;
            }
            else
            {
                mp_lb_close();
            }
            break;
        case "show":
            if (!mp_rl_ok)
            {
                mp_sy_say("not connected to the server yet");
                break;
            }
            mp_pg.linked = true;
            mp_pg_save();
            mp_sy_tell();
            mp_rl_send("LINK|" + mp_pg.key);
            break;
        case "type":
            if (string_length(mp_sy_in) != 8)
            {
                mp_sy_say("a code has 8 letters");
                break;
            }
            if (!mp_rl_ok)
            {
                mp_sy_say("not connected to the server yet");
                break;
            }
            mp_rl_send("USE|" + mp_sy_in + "|" + mp_pg.key);
            break;
    }
};

mp_lb_update = function(arg0)
{
    var _l = mp_lbd;
    _l.time += arg0;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _moved = _mx != mp_mx || _my != mp_my || global.click(1);
    mp_mx = _mx;
    mp_my = _my;
    var _rows = mp_lb_rows();
    var _n = array_length(_rows);
    var _over = -1;
    for (var i = 0; i < _n; i++)
    {
        if (_mx > (_gw * 0.66) && abs(_my - ((_gh * 0.66) + (i * 62))) < 28)
        {
            _over = i;
        }
    }
    var _old = _l.row;
    if (_over >= 0 && _moved)
    {
        _l.row = _over;
    }
    if (global.tap(40))
    {
        _l.row = (_l.row + 1) % _n;
    }
    if (global.tap(38))
    {
        _l.row = (_l.row + _n - 1) % _n;
    }
    if (_l.row != _old)
    {
        blip(snd_menuclick, 1);
    }
    var _tab = _l.tab;
    if (global.tap(39))
    {
        _l.tab = (_l.tab + 1) % 5;
    }
    if (global.tap(37))
    {
        _l.tab = (_l.tab + 4) % 5;
    }
    for (var i = 0; i < 5; i++)
    {
        if (global.click(1) && abs(_mx - (_gw * (0.12 + (i * 0.19)))) < (_gw * 0.09) && abs(_my - (_gh * 0.19)) < 24)
        {
            _l.tab = i;
        }
    }
    if (_l.tab != _tab)
    {
        _l.top = 0;
        blip(snd_ding, 1.1);
    }
    if (mp_sy_all != undefined)
    {
        var _list = variable_struct_get(mp_sy_all, mp_lb_tabs[_l.tab][0]);
        var _most = is_array(_list) ? max(0, array_length(_list) - 10) : 0;
        _l.top = clamp(_l.top + (mouse_wheel_down() ? 1 : 0) - (mouse_wheel_up() ? 1 : 0) + (keyboard_check_pressed(vk_pagedown) ? 10 : 0) - (keyboard_check_pressed(vk_pageup) ? 10 : 0), 0, _most);
        // phones have no wheel
        if (global.click(1) && _mx < (_gw * 0.6) && abs(_my - (_gh * 0.93)) < 22)
        {
            _l.top = (_l.top >= _most) ? 0 : min(_most, _l.top + 10);
        }
    }
    if (_rows[_l.row][0] == "type")
    {
        mp_sy_in = string_copy(string_upper(string_letters(mp_type(mp_sy_in, 12, true))), 1, 8);
    }
    if (global.tap(27))
    {
        mp_lb_do("back");
    }
    else if (global.tap(13) || (_over >= 0 && global.click(1)))
    {
        mp_lb_do(_rows[_l.row][0]);
    }
};

mp_lb_draw = function(arg0, arg1)
{
    var _l = mp_lbd;
    var _gold = 5298175;
    mp_page_back(arg0, arg1);
    menu_text(62, arg1 * 0.08, "LEADERBOARDS", 64, 16777215);
    draw_set_halign(fa_center);
    for (var i = 0; i < 5; i++)
    {
        var _x = arg0 * (0.12 + (i * 0.19));
        var _on = i == _l.tab;
        slab(_x - (arg0 * 0.088), (arg1 * 0.19) - 22, _x + (arg0 * 0.088), (arg1 * 0.19) + 22, 8, _on ? 11813400 : 2624528, _on ? 11813400 : 2624528);
        menu_text(_x, arg1 * 0.19, mp_lb_tabs[i][1], 24, _on ? 16777215 : 11179670);
    }
    draw_set_halign(fa_left);
    menu_text(66, arg1 * 0.255, mp_lb_tabs[_l.tab][2], 21, 14141640);
    var _list = (mp_sy_all == undefined) ? undefined : variable_struct_get(mp_sy_all, mp_lb_tabs[_l.tab][0]);
    if (!is_array(_list))
    {
        var _long = (current_time - mp_sy_at) > 9000;
        menu_text(66, arg1 * 0.4, (mp_rl_url == "") ? "there is no server set up (server.txt)" : (_long ? (mp_rl_ok ? "the server is old and has no leaderboards yet" : "cant reach the server") : "loading..."), 28, _gold);
    }
    else if (array_length(_list) == 0)
    {
        menu_text(66, arg1 * 0.4, "nobody is here yet. be the first!", 28, _gold);
    }
    else
    {
        var _place = 1;
        for (var i = 0; i < array_length(_list); i++)
        {
            var _e = _list[i];
            if (i > 0 && _e[1] < _list[i - 1][1])
            {
                _place = i + 1;
            }
            if (i < _l.top || i >= (_l.top + 10))
            {
                continue;
            }
            var _y = (arg1 * 0.32) + ((i - _l.top) * 45);
            var _tint = (_place == 1) ? #FFD23C : ((_place == 2) ? #D2DCE6 : ((_place == 3) ? #E69650 : #9696AA));
            draw_set_alpha(0.16);
            draw_set_color(_tint);
            draw_rectangle(56, _y - 19, arg0 * 0.62, _y + 19, false);
            draw_set_alpha(1);
            var _tag = (array_length(_e) > 3) ? mp_clean(_e[3], 4) : "";
            var _mine = _tag != "" && _tag == mp_sy_id;
            if (_mine)
            {
                draw_set_color(#50DC78);
                draw_rectangle(48, _y - 19, 55, _y + 19, false);
            }
            draw_set_color(c_white);
            menu_text(66, _y, "#" + string(_place), 26, _tint);
            // a name somebody else already has is grey, with the tag right behind it
            var _name = mp_clean(_e[0], 12);
            var _copy = string_pos("#", _name) > 0;
            _name = _copy ? string_copy(_name, 1, string_pos("#", _name) - 1) : _name;
            menu_text(150, _y, _name, 28, _mine ? 7920720 : (_copy ? 11179670 : 16777215));
            if (_tag != "")
            {
                menu_text(382, _y + 2, "#" + _tag, 18, 9868950);
            }
            if (_mine)
            {
                menu_text(462, _y + 1, "YOU", 22, 7920720);
            }
            draw_set_halign(fa_right);
            menu_text((arg0 * 0.62) - 14, _y, string(floor(mp_num(_e[1], 0, 0, 1000000000))), 30, _tint);
            if (_l.tab < 2 && _e[2] != 1)
            {
                menu_text((arg0 * 0.62) - 110, _y, (_e[2] == 2) ? "LUNATIC" : "BABY", 18, (_e[2] == 2) ? 5921535 : 16764108);
            }
            draw_set_halign(fa_left);
        }
        if (array_length(_list) > 10)
        {
            menu_text(66, arg1 * 0.93, string(_l.top + 1) + "-" + string(min(array_length(_list), _l.top + 10)) + " OF " + string(array_length(_list)) + "   CLICK HERE OR SCROLL FOR MORE", 20, 14997463);
        }
    }
    // the right side: u
    var _rx = arg0 * 0.665;
    if (_l.link)
    {
        menu_text(_rx, arg1 * 0.3, "SAME PROGRESS ON 2 DEVICES", 24, 16777215);
        menu_text(_rx, arg1 * 0.345, "1. press MAKE A CODE on one", 20, 14141640);
        menu_text(_rx, arg1 * 0.38, "2. type it in on the other one", 20, 14141640);
        menu_text(_rx, arg1 * 0.425, "only link ur own stuff. it cant", 20, 5921535);
        menu_text(_rx, arg1 * 0.46, "be undone!", 20, 5921535);
        if (mp_sy_code != "")
        {
            var _left = 600 - ((current_time - mp_sy_code_at) div 1000);
            if (_left <= 0)
            {
                mp_sy_code = "";
            }
            menu_text(_rx, arg1 * 0.525, mp_sy_code, 52, _gold);
            menu_text(_rx, arg1 * 0.58, "works for " + string(max(1, ceil(_left / 60))) + " more minutes", 18, 14141640);
        }
    }
    else
    {
        menu_text(_rx, arg1 * 0.3, mp_name, 34, _gold);
        if (mp_sy_id != "")
        {
            draw_set_halign(fa_right);
            menu_text(arg0 - 40, arg1 * 0.3, "#" + mp_sy_id, 22, 14141640);
            draw_set_halign(fa_left);
            if (string_pos("#", mp_sy_name) > 0 && mp_pg.show)
            {
                menu_text(_rx, arg1 * 0.255, "somebody already has that name", 18, 5921535);
            }
        }
        for (var i = 0; i < 5; i++)
        {
            var _y = (arg1 * 0.355) + (i * 34);
            menu_text(_rx, _y, mp_lb_tabs[i][1], 20, (i == _l.tab) ? 16777215 : 11179670);
            var _where = (mp_sy_rank == undefined || !mp_pg.show) ? 0 : mp_num(variable_struct_get(mp_sy_rank, mp_lb_tabs[i][0]), 0, 0, 1000000);
            draw_set_halign(fa_right);
            menu_text(arg0 - 40, _y, string(mp_lb_mine(i)) + ((_where > 0) ? ("   #" + string(_where)) : ""), 22, (i == _l.tab) ? _gold : 14141640);
            draw_set_halign(fa_left);
        }
    }
    var _rows = mp_lb_rows();
    for (var i = 0; i < array_length(_rows); i++)
    {
        var _y = (arg1 * 0.66) + (i * 62);
        var _me = i == _l.row;
        slab(_rx - 14, _y - 26, arg0 - 30, _y + 26, 10, _me ? 11813400 : 2624528, _me ? 11813400 : 2624528);
        var _w = _rows[i][1];
        if (_rows[i][0] == "me")
        {
            _w += (mp_pg.show ? ": YES" : ": NO");
        }
        if (_rows[i][0] == "type")
        {
            _w = (mp_sy_in == "" && !_me) ? _w : ("CODE: " + mp_sy_in + ((_me && frac(menu_time * 1.6) < 0.5) ? "|" : ""));
        }
        menu_text(_rx + 6, _y, _w, 28, _me ? 16777215 : 14141640);
    }
    if (mp_sy_msg_time > 0)
    {
        menu_text(_rx, arg1 * 0.905, mp_sy_msg, 19, _gold);
    }
    draw_set_halign(fa_right);
    menu_text(arg0 - 30, arg1 - 26, global.mp_hint("LEFT, RIGHT: LIST   ENTER: PICK   ESC: BACK"), 20, 14997463);
    draw_set_halign(fa_left);
};

// ---- put both screens in front of the multiplayer tab ----
mp_plus_update = mp_update;
mp_update = function(arg0)
{
    if (mp_lbd != undefined)
    {
        mp_lb_update(arg0);
        exit;
    }
    if (mp_rule != undefined)
    {
        if (mp_phase == "lobby" && mp_host)
        {
            mp_rule_update(arg0);
            exit;
        }
        mp_rule = undefined;
    }
    mp_plus_update(arg0);
};

mp_plus_draw = mp_draw;
mp_draw = function(arg0, arg1)
{
    if (mp_lbd != undefined)
    {
        mp_lb_draw(arg0, arg1);
        exit;
    }
    if (mp_rule != undefined)
    {
        mp_rule_draw(arg0, arg1);
        exit;
    }
    mp_plus_draw(arg0, arg1);
};

variable_struct_set(item_info, "LEADERBOARDS", "who is the best at this");
mp_plus_items = get_items;
get_items = function()
{
    var _items = mp_plus_items();
    if (page == "main")
    {
        array_insert(_items, 4, "LEADERBOARDS");
    }
    return _items;
};

mp_plus_press = press_item;
press_item = function(arg0)
{
    var _main = mode == "main";
    mp_plus_press(arg0);
    if (arg0 == "LEADERBOARDS" && _main && !save_bad && !kick_on)
    {
        start_swipe("WHO WON", mp_lb_open);
    }
    else if (arg0 == "BACK" && _main && page == "main")
    {
        go_page("main", 5);
    }
};

// ================= CUSTOMIZATION: outfits and the other characters =================
mp_cu = "";
mp_cu_at = 0;
mp_cu_sure = -1;
mp_cu_time = 0;
mp_fit_spr = array_create(6, -1);
mp_cu_over = -1;

mp_fit_clean = function()
{
    for (var i = 0; i < 6; i++)
    {
        if (sprite_exists(mp_fit_spr[i]))
        {
            sprite_delete(mp_fit_spr[i]);
        }
        mp_fit_spr[i] = -1;
    }
};

mp_cu_open = function(arg0)
{
    mp_cu = arg0;
    mp_cu_at = 0;
    mp_cu_sure = -1;
    mp_cu_time = 0;
    mp_fit_clean();
    blip(snd_sword, 1.2);
};

mp_cu_close = function()
{
    mp_cu = "";
    mp_fit_clean();
    blip(snd_close, 1.1);
};

mp_fit_x = function(arg0, arg1)
{
    return arg1 * (0.2 + ((arg0 % 3) * 0.3));
};

mp_fit_y = function(arg0, arg1)
{
    return arg1 * (0.33 + ((arg0 div 3) * 0.375));
};

// slot * 2, +1 is the save button
mp_fit_do = function(arg0)
{
    var _i = arg0 div 2;
    if ((arg0 % 2) == 0)
    {
        if (!is_struct(mp_fits[_i]))
        {
            blip(snd_huh, 1);
            exit;
        }
        mp_fit_wear(mp_fits[_i]);
        blip(snd_parry, 1);
        mp_cu_close();
        exit;
    }
    if (is_struct(mp_fits[_i]) && mp_cu_sure != _i)
    {
        mp_cu_sure = _i;
        blip(snd_warning, 1.2);
        exit;
    }
    mp_cu_sure = -1;
    mp_fits[_i] = mp_fit_now();
    write_text("mp_outfits.txt", json_stringify(mp_fits));
    mp_fit_clean();
    blip(snd_ding, 1.1);
};

mp_cu_change = function(arg0, arg1)
{
    var _i = mp_look_at_i(mp_my_look, arg0);
    _i = (_i + arg1 + 12) % 12;
    mp_my_look = string_copy(mp_my_look, 1, arg0) + chr(97 + _i) + string_delete(mp_my_look, 1, arg0 + 1);
    mp_look_save();
    blip(snd_ding, 1 + (_i * 0.03));
};

mp_cu_update = function(arg0)
{
    mp_cu_time += arg0;
    custom_time += arg0;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _moved = _mx != mp_mx || _my != mp_my || global.click(1) || global.click(2);
    mp_mx = _mx;
    mp_my = _my;
    var _old = mp_cu_at;
    var _over = -1;
    if (global.tap(27) || (global.click(1) && abs(_mx - 104) < 74 && abs(_my - (_gh * 0.94)) < 26))
    {
        mp_cu_close();
        exit;
    }
    if (mp_cu == "fits")
    {
        for (var i = 0; i < 12; i++)
        {
            if (abs(_mx - (mp_fit_x(i div 2, _gw) + (((i % 2) == 0) ? -78 : 78))) < 74 && abs(_my - (mp_fit_y(i div 2, _gh) + 96)) < 24)
            {
                _over = i;
            }
        }
        if (_over >= 0 && _moved)
        {
            mp_cu_at = _over;
        }
        mp_cu_at = (mp_cu_at + (global.tap(39) ? 1 : 0) - (global.tap(37) ? 1 : 0) + ((global.tap(40) || global.tap(38)) ? 6 : 0) + 12) % 12;
        if (mp_cu_at != _old)
        {
            mp_cu_sure = -1;
            blip(snd_menuclick, 1);
        }
        if (mp_cu_time > 0.2 && (global.tap(13) || (_over >= 0 && global.click(1))))
        {
            mp_fit_do(mp_cu_at);
        }
        exit;
    }
    // 0-5: tint and glow of every character
    for (var i = 0; i < 6; i++)
    {
        if (abs(_mx - (_gw * (0.2 + ((i div 2) * 0.3)))) < 170 && abs(_my - (_gh * (0.68 + ((i % 2) * 0.1)))) < 30)
        {
            _over = i;
        }
    }
    if (_over >= 0 && _moved)
    {
        mp_cu_at = _over;
    }
    if (global.tap(40))
    {
        mp_cu_at = (mp_cu_at + 1) % 6;
    }
    if (global.tap(38))
    {
        mp_cu_at = (mp_cu_at + 5) % 6;
    }
    if (mp_cu_at != _old)
    {
        blip(snd_menuclick, 1);
    }
    var _where = (mp_cu_at div 2) + ((mp_cu_at % 2) * 3);
    if (global.tap(39) || global.tap(13) || (_over >= 0 && global.click(1)))
    {
        mp_cu_change(_where, 1);
    }
    else if (global.tap(37) || (_over >= 0 && global.click(2)))
    {
        mp_cu_change(_where, -1);
    }
};

mp_cu_draw = function(arg0, arg1)
{
    var _gold = 5298175;
    mp_page_back(arg0, arg1);
    draw_set_halign(fa_center);
    menu_text(arg0 / 2, arg1 * 0.08, (mp_cu == "fits") ? "OUTFITS" : "OTHER CHARACTERS", 60, 16777215);
    if (mp_cu == "fits")
    {
        for (var i = 0; i < 6; i++)
        {
            var _x = mp_fit_x(i, arg0);
            var _y = mp_fit_y(i, arg1);
            var _has = is_struct(mp_fits[i]);
            slab(_x - 165, _y - 118, _x + 165, _y + 126, 12, 2624528, 2624528);
            if (_has)
            {
                if (!sprite_exists(mp_fit_spr[i]))
                {
                    var _two = mp_bake_stand(mp_fits[i].col, mp_visor_unpack(mp_fits[i].dr), mp_body_unpack(mp_fits[i].bo), mp_fits[i].ha, mp_fits[i].ti);
                    sprite_delete(_two[0]);
                    mp_fit_spr[i] = _two[1];
                }
                gpu_set_tex_filter(true);
                draw_sprite_ext(mp_fit_spr[i], 0, _x, _y - 22, 1.35, 1.35, sin((mp_cu_time * 2) + i) * 4, c_white, 1);
                gpu_set_tex_filter(false);
            }
            else
            {
                menu_text(_x, _y - 22, "EMPTY", 30, 11179670);
            }
            for (var k = 0; k < 2; k++)
            {
                var _bx = _x + ((k == 0) ? -78 : 78);
                var _on = mp_cu_at == ((i * 2) + k);
                slab(_bx - 72, _y + 74, _bx + 72, _y + 118, 8, _on ? 11813400 : 4074544, _on ? 11813400 : 4074544);
                menu_text(_bx, _y + 96, (k == 0) ? "WEAR" : ((mp_cu_sure == i) ? "REPLACE?" : "SAVE"), (mp_cu_sure == i && k == 1) ? 21 : 25, (k == 0 && !_has) ? 8026746 : (_on ? 16777215 : 14141640));
            }
        }
        menu_text(arg0 / 2, arg1 * 0.945, "SAVE puts what u wear right now in that spot", 22, 14141640);
    }
    else
    {
        var _spr = [spr_mp_luigi, spr_mp_susie, spr_mp_sans];
        for (var i = 0; i < 3; i++)
        {
            var _x = arg0 * (0.2 + (i * 0.3));
            slab(_x - 175, arg1 * 0.16, _x + 175, arg1 * 0.62, 12, 2624528, 2624528);
            var _k = 230 / sprite_get_height(_spr[i]);
            mp_spr(mp_my_look, i + 1, _spr[i], floor(mp_cu_time * 6) % 4, _x, arg1 * 0.54, _k, _k, 0, c_white, 1);
            menu_text(_x, arg1 * 0.585, mp_char_names[i + 1], 30, 16777215);
            for (var k = 0; k < 2; k++)
            {
                var _y = arg1 * (0.68 + (k * 0.1));
                var _on = mp_cu_at == ((i * 2) + k);
                var _c = mp_look_at_i(mp_my_look, i + (k * 3));
                slab(_x - 170, _y - 27, _x + 170, _y + 27, 8, _on ? 11813400 : 4074544, _on ? 11813400 : 4074544);
                draw_set_halign(fa_left);
                menu_text(_x - 154, _y, ((k == 0) ? "COLOR: " : "GLOW: ") + mp_look_names[_c], 24, _on ? 16777215 : 14141640);
                if (_c > 0)
                {
                    draw_circle_color(_x + 142, _y, 17, c_black, c_black, false);
                    draw_circle_color(_x + 142, _y, 14, mp_look_cols[_c], mp_look_cols[_c], false);
                }
                draw_set_halign(fa_center);
            }
        }
        menu_text(arg0 / 2, arg1 * 0.88, "everybody in the lobby sees this. the super star still flashes in its own colors", 21, 14141640);
    }
    slab(30, (arg1 * 0.94) - 26, 178, (arg1 * 0.94) + 26, 8, 4074544, 4074544);
    menu_text(104, arg1 * 0.94, "BACK", 28, _gold);
    draw_set_halign(fa_right);
    menu_text(arg0 - 30, arg1 - 26, global.mp_hint((mp_cu == "fits") ? "ARROWS: MOVE   ENTER: PICK" : "UP, DOWN: PICK   LEFT, RIGHT: CHANGE"), 20, 14997463);
    draw_set_halign(fa_left);
};

mp_cu_btns = [["fits", "OUTFITS", 656], ["chars", "CHARACTERS", 712]];
mp_plus_cupd = custom_update;
custom_update = function(arg0)
{
    if (mp_cu != "")
    {
        mp_cu_update(arg0);
        exit;
    }
    var _old = mp_cu_over;
    mp_cu_over = -1;
    for (var i = 0; i < 2; i++)
    {
        if (abs(global.mouse_gx() - 522) < 84 && abs(global.mouse_gy() - mp_cu_btns[i][2]) < 25)
        {
            mp_cu_over = i;
        }
    }
    if (mp_cu_over != _old && mp_cu_over >= 0)
    {
        blip(snd_menuclick, 1.15);
    }
    if (!custom_drawing && ((mp_cu_over >= 0 && global.click(1)) || global.tap(79) || global.tap(67)))
    {
        // O and C on the keyboard
        mp_cu_open((mp_cu_over >= 0 && global.click(1)) ? mp_cu_btns[mp_cu_over][0] : (global.tap(79) ? "fits" : "chars"));
        exit;
    }
    mp_plus_cupd(arg0);
};

mp_plus_cdraw = custom_draw;
custom_draw = function(arg0, arg1)
{
    if (mp_cu != "")
    {
        mp_cu_draw(arg0, arg1);
        exit;
    }
    mp_plus_cdraw(arg0, arg1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    for (var i = 0; i < 2; i++)
    {
        var _on = mp_cu_over == i;
        var _y = mp_cu_btns[i][2];
        slab(438, _y - 23, 606, _y + 23, 8, _on ? accent : 4074544, _on ? accent : 4074544);
        menu_text(522, _y, mp_cu_btns[i][1], 24, _on ? 16777215 : 12823215);
    }
    draw_set_halign(fa_left);
};

mp_plus_cclose = close_custom;
close_custom = function()
{
    mp_cu = "";
    mp_fit_clean();
    mp_plus_cclose();
    mp_look_changed();
};
