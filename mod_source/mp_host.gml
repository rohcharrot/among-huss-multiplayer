// ================= 2.6: ONE KEY, ONE THING =================
// space also skips and gets u off a kart, and then it shouldnt use ur power too
mp_kl = false;
mp_kl_rawdown = global.key_down;
global.key_down = function(arg0)
{
    // on somebodys kart the power is on the right mouse button, so holding works with that one
    if (arg0 == "dash" && mp_rd != undefined && global.keys.dash != 1002)
    {
        return mouse_check_button(mb_right);
    }
    return mp_kl_rawdown(arg0);
};

mp_kl_oldok = global.mp_dash_ok;
global.mp_dash_ok = function()
{
    if (global.mp_on && instance_exists(obj_amogu_ui) && (obj_amogu_ui.foe_transition == 1 || obj_amogu_ui.foe_transition == 2))
    {
        mp_kl = true;
    }
    if (mp_kl || (mode == "off" && mp_chsel != undefined))
    {
        return false;
    }
    if (mp_rd != undefined)
    {
        if (mp_rd.t > 0.2)
        {
            mp_kl = true;
            var _in = mp_nb_input(obj_player);
            var _k = mp_nb_kart();
            mp_nb_off((point_distance(0, 0, _in[0], _in[1]) > 0.3) ? point_direction(0, 0, _in[0], _in[1]) : ((_k == undefined) ? random(360) : (_k.hd + 120)));
        }
        return false;
    }
    return mp_kl_oldok();
};

mp_kl_tick = function()
{
    if (mp_kl && !mp_kl_rawdown("dash"))
    {
        mp_kl = false;
    }
    if (mp_rd != undefined && global.keys.dash != 1002 && global.click(2) && !mp_paused && !mp_esc && mp_vote == undefined && mp_intro == undefined && instance_exists(obj_player))
    {
        mp_power();
    }
};

// ================= PICK SOMEBODY WHILE WAITING =================
// joined in the middle of a round: u watch until its over, and now u can pick in that time
mp_gp_on = false;
mp_gp_want = false;
mp_gp_who = 0;
mp_gp_shut = 0;

mp_gp_oldghost = mp_go_ghost;
mp_go_ghost = function()
{
    mp_gp_oldghost();
    mp_gp_on = true;
    mp_gp_who = mp_who();
    if (mp_gp_want)
    {
        // was still looking at the characters when the game let them in
        mp_ch_open(false);
    }
    mp_gp_want = false;
};

mp_gp_oldgo = mp_ch_go;
mp_ch_go = function()
{
    var _pick = mp_chsel.pick;
    mp_gp_oldgo();
    if (mode == "off" && mp_chsel == undefined)
    {
        mp_say("U ARE " + mp_char_names[_pick] + " IN THE NEXT ROUND");
    }
};

// host: remember who just came in
mp_gp_oldlate = mp_late_tick;
mp_late_tick = function()
{
    var _was = [];
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].wait)
        {
            array_push(_was, mp_list[i]);
        }
    }
    mp_gp_oldlate();
    for (var i = 0; i < array_length(_was); i++)
    {
        if (!_was[i].wait)
        {
            variable_struct_set(_was[i], "fresh", mp_round);
        }
    }
};

mp_gp_tick = function()
{
    if (mp_gp_shut > 0)
    {
        mp_gp_shut--;
        mp_esc = false;
    }
    if (!mp_gp_on)
    {
        exit;
    }
    if (!global.mp_on || !global.mp_down || mp_over)
    {
        mp_gp_on = false;
        mp_chsel = undefined;
        if (global.mp_on && !global.mp_down && !mp_over && instance_exists(obj_player))
        {
            // their first round, so all the hearts of whoever they picked
            obj_player.player_health = obj_player.max_health;
        }
        exit;
    }
    if (mp_who() != mp_gp_who)
    {
        mp_gp_who = mp_who();
        mp_chars_reset();
    }
    if (mode != "off" || mp_paused)
    {
        exit;
    }
    if (mp_chsel != undefined)
    {
        var _esc = global.tap(27);
        mp_ch_update(min(delta_time / 1000000, 0.05));
        if (_esc)
        {
            // that esc was for this, not for the menu
            mp_gp_shut = 2;
        }
    }
    else if (!mp_esc && !mp_chat_on && global.tap(67))
    {
        mp_ch_open(false);
    }
};

// ================= RULES: NO MAX, AND ENEMIES FROM THE START =================
mp_fs = [];
mp_rf = undefined;

// object, name, can there be more of them
mp_fs_all = function()
{
    var _l = [[obj_tinkywinky, "TINKY WINKY (ONE MORE)", true], [obj_flowery, "FLOWERY", true], [obj_yharon, "YHARON", true], [obj_eyeofcthulu, "EYE OF CTHULHU", true], [obj_mp_husk, "HUSK", true], [obj_mp_ron, "RON", true], [obj_gerson, "GERSON", false], [obj_ralsei, "RALSEI", false], [obj_tenna, "TENNA", false], [obj_spamton, "SPAMTON", false], [obj_pink, "PINK", false], [obj_mp_femme, "FEMME SOULE", false], [obj_mp_simon, "SIMON SAYS", false], [obj_mp_qte, "QUICK TIME", false], [obj_mp_cadence, "CADENCE", false], [obj_mp_operator, "OPERATOR", false]];
    for (var i = 0; i < array_length(mp_md_foe); i++)
    {
        array_push(_l, [mp_md_objs[i], mp_md_foe[i].name, true]);
    }
    return _l;
};

mp_fs_expand = function(arg0)
{
    var _all = mp_fs_all();
    var _out = [];
    for (var i = 0; i < array_length(arg0); i++)
    {
        for (var k = 0; k < array_length(_all); k++)
        {
            if (object_get_name(_all[k][0]) == arg0[i][0])
            {
                repeat (_all[k][2] ? arg0[i][1] : 1)
                {
                    array_push(_out, _all[k][0]);
                }
            }
        }
    }
    return _out;
};

mp_hr_oldnew = mp_opt_new;
mp_opt_new = function()
{
    var _o = mp_hr_oldnew();
    _o.f = [];
    return _o;
};

mp_hr_oldread = mp_opt_read;
mp_opt_read = function(arg0)
{
    var _o = mp_hr_oldread(arg0);
    _o.f = [];
    var _f = is_struct(arg0) ? variable_struct_get(arg0, "f") : undefined;
    if (is_array(_f))
    {
        var _seen = [];
        for (var i = 0; i < min(array_length(_f), 40); i++)
        {
            if (!is_array(_f[i]) || array_length(_f[i]) < 2)
            {
                continue;
            }
            var _id = mp_foe_known(_f[i][0]);
            if (_id == -1 || _id == obj_eyeofcthuluMAD || array_contains(_seen, _id))
            {
                continue;
            }
            array_push(_seen, _id);
            array_push(_o.f, [object_get_name(_id), floor(mp_num(_f[i][1], 1, 1, 20))]);
        }
    }
    return _o;
};
mp_opt = mp_opt_new();
mp_opt_set = mp_opt_read(mp_opt_json);

mp_hr_oldwords = mp_opt_words;
mp_opt_words = function(arg0)
{
    var _s = mp_hr_oldwords(arg0);
    var _n = array_length(mp_fs_expand(arg0.f));
    if (_n > 0)
    {
        _s += (((_s == "") ? "" : ", ") + string(_n) + ((_n == 1) ? " enemy from the start" : " enemies from the start"));
    }
    return _s;
};

array_insert(mp_rule_info, 8, "enemies that are there in round 1 already, and they stay");
mp_hr_oldrows = mp_rule_rows;
mp_rule_rows = function()
{
    var _r = mp_hr_oldrows();
    var _n = array_length(mp_fs_expand(mp_opt_set.f));
    array_insert(_r, 8, ["f", "STARTING ENEMIES", (_n == 0) ? "NONE" : string(_n)]);
    return _r;
};

mp_hr_oldopen = mp_rule_open;
mp_rule_open = function()
{
    mp_rf = undefined;
    mp_hr_oldopen();
};

mp_hr_oldchange = mp_rule_change;
mp_rule_change = function(arg0, arg1)
{
    if (arg0 == "f")
    {
        mp_rf = { at: 0 };
        blip(snd_sword, 1.2);
        exit;
    }
    mp_hr_oldchange(arg0, arg1);
};

mp_rf_n = function(arg0)
{
    var _name = object_get_name(arg0);
    for (var i = 0; i < array_length(mp_opt_set.f); i++)
    {
        if (mp_opt_set.f[i][0] == _name)
        {
            return mp_opt_set.f[i][1];
        }
    }
    return 0;
};

mp_rf_change = function(arg0, arg1)
{
    var _name = object_get_name(arg0[0]);
    var _all = arg0[2] ? 21 : 2;
    var _n = (mp_rf_n(arg0[0]) + arg1 + _all) % _all;
    for (var i = array_length(mp_opt_set.f) - 1; i >= 0; i--)
    {
        if (mp_opt_set.f[i][0] == _name)
        {
            array_delete(mp_opt_set.f, i, 1);
        }
    }
    if (_n > 0)
    {
        array_push(mp_opt_set.f, [_name, _n]);
    }
    blip(snd_ding, 0.9 + (0.05 * _n));
};

mp_rf_spot = function(arg0, arg1, arg2)
{
    return [62 + ((arg0 div 12) * (arg1 * 0.47)), (arg2 * 0.19) + ((arg0 % 12) * 44)];
};

mp_hr_oldupdate = mp_rule_update;
mp_rule_update = function(arg0)
{
    if (mp_rf == undefined)
    {
        mp_hr_oldupdate(arg0);
        exit;
    }
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _moved = _mx != mp_mx || _my != mp_my || global.click(1) || global.click(2);
    mp_mx = _mx;
    mp_my = _my;
    var _l = mp_fs_all();
    var _n = array_length(_l);
    var _over = -1;
    for (var i = 0; i < _n; i++)
    {
        var _s = mp_rf_spot(i, _gw, _gh);
        if (_mx > (_s[0] - 16) && _mx < (_s[0] + (_gw * 0.44)) && abs(_my - _s[1]) < 21)
        {
            _over = i;
        }
    }
    var _was = mp_rf.at;
    if (_over >= 0 && _moved)
    {
        mp_rf.at = _over;
    }
    if (global.tap(40))
    {
        mp_rf.at = (mp_rf.at + 1) % _n;
    }
    if (global.tap(38))
    {
        mp_rf.at = ((mp_rf.at + _n) - 1) % _n;
    }
    mp_rf.at = clamp(mp_rf.at, 0, _n - 1);
    if (mp_rf.at != _was)
    {
        blip(snd_menuclick, 1);
    }
    if (global.tap(27) || (global.click(1) && _my > (_gh * 0.93) && _mx < 260))
    {
        mp_rf = undefined;
        blip(snd_close, 1.1);
    }
    else if (global.tap(13) || global.tap(39) || (global.click(1) && _over >= 0))
    {
        mp_rf_change(_l[mp_rf.at], 1);
    }
    else if (global.tap(37) || (global.click(2) && _over >= 0))
    {
        mp_rf_change(_l[mp_rf.at], -1);
    }
};

mp_hr_olddraw = mp_rule_draw;
mp_rule_draw = function(arg0, arg1)
{
    if (mp_rf == undefined)
    {
        mp_hr_olddraw(arg0, arg1);
        exit;
    }
    mp_page_back(arg0, arg1);
    menu_text(62, arg1 * 0.09, "STARTING ENEMIES", 60, 16777215);
    var _l = mp_fs_all();
    for (var i = 0; i < array_length(_l); i++)
    {
        var _s = mp_rf_spot(i, arg0, arg1);
        var _n = mp_rf_n(_l[i][0]);
        var _me = i == mp_rf.at;
        if (_me)
        {
            slab(_s[0] - 16, _s[1] - 20, _s[0] + (arg0 * 0.44), _s[1] + 20, 8, 11813400, 11813400);
        }
        menu_text(_s[0], _s[1], _l[i][1], 27, (_n > 0) ? 5298175 : (_me ? 16777215 : 11179670));
        draw_set_halign(fa_right);
        menu_text(_s[0] + (arg0 * 0.42), _s[1], (_n == 0) ? "-" : (_l[i][2] ? ("x" + string(_n)) : "ON"), 27, (_n > 0) ? 5298175 : 11179670);
        draw_set_halign(fa_left);
    }
    menu_text(62, arg1 * 0.9, "they are there from round 1. more can still show up later", 23, 14141640);
    menu_text(62, arg1 * 0.955, "BACK", 30, 5298175);
    draw_set_halign(fa_right);
    menu_text(arg0 - 30, arg1 - 26, global.mp_hint("ENTER OR CLICK: ONE MORE   RIGHT CLICK: ONE LESS   ESC: BACK"), 20, 14997463);
    draw_set_halign(fa_left);
};

mp_hr_oldbegin = mp_begin;
mp_begin = function(arg0, arg1, arg2)
{
    mp_hr_oldbegin(arg0, arg1, arg2);
    mp_fs = mp_fs_expand(mp_opt.f);
    mp_gp_on = false;
    mp_rf = undefined;
};

mp_hr_oldin = mp_late_in;
mp_late_in = function(arg0)
{
    var _open = mp_chsel != undefined;
    mp_hr_oldin(arg0);
    mp_gp_want = _open;
    mp_fs = [];
    if (mp_num(arg0.r, 1, 0, 99999) <= 1)
    {
        // the first one is the tinky winky every run starts with
        mp_fs = mp_foe_read(arg0.f);
        if (array_length(mp_fs) > 0)
        {
            array_delete(mp_fs, 0, 1);
        }
    }
};

// nobody rests when the host picked the enemies
global.mp_foes_most = function()
{
    return global.mp_on ? ((array_length(mp_opt.f) > 0) ? 99 : global.by_mode(4, 99, 99)) : global.by_mode(3, 4, 99);
};

mp_fs_tick = function()
{
    if (array_length(mp_fs) == 0)
    {
        exit;
    }
    if (!global.mp_on || mp_round > 1)
    {
        mp_fs = [];
        exit;
    }
    if (mode != "off" || wipe_on || mp_lj != undefined || room != Skeld || global.intro_active || !instance_exists(obj_amogu_ui) || !instance_exists(obj_player))
    {
        exit;
    }
    var _ui = instance_find(obj_amogu_ui, 0);
    if (obj_player.intro_freeze > 0 || _ui.foe_transition != 0 || _ui.round_number != 1 || global.amongu <= 0)
    {
        exit;
    }
    var _n = array_length(mp_fs);
    var _from = random(360);
    for (var i = 0; i < _n; i++)
    {
        _ui.make_foe(mp_fs[i], _from + ((360 * (i + 1)) / (_n + 1)), false);
        array_push(_ui.foes_here, mp_fs[i]);
    }
    mp_fs = [];
    obj_player.damage_cooldown = max(obj_player.damage_cooldown, 2);
};

// lots of hearts still have to fit on the screen
mp_hr_oldheart = global.mp_heart_draw;
global.mp_heart_draw = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8)
{
    var _max = instance_exists(obj_player) ? obj_player.max_health : 3;
    if (_max > 8)
    {
        arg2 = 50 + (((arg2 - 50) * 7) / (_max - 1));
    }
    mp_hr_oldheart(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8);
};

mp_hr_oldtick = mp_md_tick;
mp_md_tick = function()
{
    mp_hr_oldtick();
    mp_kl_tick();
    mp_gp_tick();
    mp_fs_tick();
};

mp_hr_oldhud = mp_hud;
mp_hud = function(arg0, arg1)
{
    var _ghost = mp_gp_on && mode == "off" && !mp_paused && !mp_over && !mp_esc;
    if (_ghost && mp_chsel != undefined)
    {
        mp_ch_draw(arg0, arg1);
        exit;
    }
    mp_hr_oldhud(arg0, arg1);
    if (_ghost && mp_vote == undefined && mp_intro == undefined)
    {
        draw_set_font(fnt_pink);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        menu_text(arg0 / 2, 56, (global.mp_pad_on ? "X" : "C") + ": PICK UR CHARACTER", 28, 5298175);
        draw_set_halign(fa_left);
    }
};

// ================= RULES WHEN U PLAY ALONE =================
// solo has its own rules. the rules screen always edits mp_opt_set, so they trade places while its open
mp_rule_mine = false;
mp_opt_keep = undefined;
mp_opt_solo = mp_opt_new();
try
{
    mp_opt_solo = mp_opt_read(json_parse(read_text("mp_rules_solo.txt")));
}
catch (_bad)
{
    mp_opt_solo = mp_opt_new();
}

mp_rule_solo = function()
{
    mp_solo_cards = true; // the original game has no rules to change
    mp_opt_keep = mp_opt_set;
    mp_opt_set = mp_opt_read(mp_opt_solo);
    mp_rule_mine = true;
    mp_rule_open();
    blip(snd_sword, 1.2);
};

mp_hr_olddone = mp_rule_done;
mp_rule_done = function()
{
    if (!mp_rule_mine)
    {
        mp_hr_olddone();
        exit;
    }
    mp_opt_solo = mp_opt_read(mp_opt_set);
    mp_opt_set = mp_opt_keep;
    mp_rule_mine = false;
    mp_rule = undefined;
    mp_rf = undefined;
    write_text("mp_rules_solo.txt", json_stringify(mp_opt_solo));
    blip(snd_close, 1.1);
};

// ================= EVERY AMOGU THAT COUNTS IS REALLY THERE =================
// round 1 only moves the ones the room has, and cards from the start can ask for a lot more
global.mp_amogu_more = function(arg0, arg1)
{
    for (var i = arg0; i < global.amogu_total; i++)
    {
        var _p = global.amogu_positions[i];
        var _s = (i < array_length(arg1)) ? arg1[i] : _p;
        var _a = instance_create_layer(_s[0], _s[1], "Instances", obj_amogu);
        _a.mp_id = i;
        _a.image_xscale = _p[2];
        _a.image_yscale = _p[3];
    }
};

// and if some ever get lost anyway, the round still ends
mp_none_time = 0;
mp_hr_oldlate = mp_late_tick;
mp_late_tick = function()
{
    mp_hr_oldlate();
    if (!mp_host || !mp_calm())
    {
        mp_none_time = 0;
        exit;
    }
    with (obj_amogu)
    {
        if (!collected)
        {
            other.mp_none_time = 0;
            exit;
        }
    }
    mp_none_time += delta_time / 1000000;
    if (mp_none_time > 2)
    {
        mp_none_time = 0;
        global.amongu = 0;
    }
};
