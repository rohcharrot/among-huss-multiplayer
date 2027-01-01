
// ================= SPECIAL ROUNDS =================
// kind: -1 normal round, 0-6 special round, 100 evil scary, 101 king dice, 102 mario
mp_specials = [
["TEN FLOWERYS", "OH GOD THERES SO MANY", spr_flowerynonono, #FFE628],
["CHILL", "no entities for this round!", spr_heart, #FF5A5A],
["CONGA LINE", "8 HUSKS WALK WHERE U WALKED", spr_mp_husk, #B464FF],
["TINKY FAMILY", "HE BROUGHT HIS BROTHERS", spr_tinkywinky, #C878FF],
["POWER OUTAGE", "WHO TURNED OFF THE LIGHTS", spr_eye, #DC3C3C],
["SUGAR RUSH", "EVERYBODY IS WAY TOO FAST", spr_yharon, #FF9628],
["EYE CONTACT", "DONT LOOK BACK", spr_eyeMAD, #FF4646]];
mp_sp_bag = [];
mp_intro = undefined;
global.mp_sp = -1;
global.mp_flip = 1;
global.mp_guns = false;
global.mp_arena = false;

mp_was_boss = function(arg0)
{
    return arg0 == 16 || arg0 == 25 || arg0 == 35 || (arg0 >= 45 && (arg0 % 10) == 5);
};

// evil scary comes to the map, so that round still has amogus
mp_is_evil = function(arg0)
{
    return arg0 >= 25 && (arg0 % 10) == 5 && (((arg0 - 25) div 10) % 3) == 0;
};

mp_foe_banned = function(arg0)
{
    return array_contains(mp_ban_foes, arg0) || (arg0 == obj_eyeofcthuluMAD && array_contains(mp_ban_foes, obj_eyeofcthulu));
};

// host: what kind of round is this
mp_kind = function(arg0)
{
    // 25 evil scary, 35 king dice, 45 mario, then again from the start but harder
    if (arg0 >= 25 && (arg0 % 10) == 5)
    {
        return 100 + (((arg0 - 25) div 10) % 3);
    }
    if (arg0 < 10 || (arg0 % 10) != 0)
    {
        return -1;
    }
    var _needs = [obj_flowery, -1, obj_mp_husk, obj_tinkywinky, obj_tinkywinky, obj_yharon, obj_eyeofcthulu];
    repeat (2)
    {
        for (var i = array_length(mp_sp_bag) - 1; i >= 0; i--)
        {
            var _need = _needs[mp_sp_bag[i]];
            if (_need != -1 && mp_foe_banned(_need))
            {
                array_delete(mp_sp_bag, i, 1);
            }
        }
        if (array_length(mp_sp_bag) == 0)
        {
            mp_sp_bag = array_shuffle([0, 1, 2, 3, 4, 5, 6]);
        }
    }
    return array_pop(mp_sp_bag);
};

// the round starts: normal ones show the foe card, the others get their own intro
global.mp_intro_go = function()
{
    if (!global.mp_on || global.mp_sp < 0)
    {
        return 1;
    }
    mp_intro = 
    {
        time: 0,
        step: 0,
        long: (global.mp_sp == 101) ? 13.8 : ((global.mp_sp >= 100) ? 4 : 5)
    };
    return 5;
};

mp_round_heal = function()
{
    if (mp_who() == 3 && !global.mp_down && !global.mp_no_snacks())
    {
        mp_tired = max(0, mp_tired - 15);
    }
    with (obj_player)
    {
        if (!global.mp_down && player_health > 0 && player_health < max_health && !global.mp_no_snacks())
        {
            player_health = min(max_health, player_health + 1);
            heart_gain = 0;
            audio_play_sound(snd_heal, 1, false);
        }
    }
};

// things that happen at the start of every round that has amogus in it
mp_round_extras = function()
{
    mp_trail_reset();
    mp_new_round();
    mp_cold = (mp_have[34] > 0) ? 5 : 0;
    mp_flip_wait = 14;
    mp_napped = false;
    if (global.mp_down)
    {
        exit;
    }
    if (mp_who() == 3)
    {
        mp_tired = clamp(mp_tired - (10 * mp_have[30]), 0, 100);
        if (mp_have[38] > 0)
        {
            mp_tired = max(mp_tired, min(mp_dodge_room(), mp_tired + 15));
        }
    }
    with (obj_player)
    {
        if (other.mp_have[30] > 0 && player_health < max_health)
        {
            player_health = min(max_health, player_health + other.mp_have[30]);
            heart_gain = 0;
        }
        if (other.mp_have[38] > 0 && player_health > 1)
        {
            player_health--;
            heart_shake = 1;
            audio_play_sound(snd_heart, 1, false);
            other.mp_say("BLOOD PRICE: -1 HEART");
        }
        if (other.mp_have[51] > 0)
        {
            global.mp_field_go(id, 3 * other.mp_have[51]);
        }
    }
};

// after the normal foes got placed
global.mp_spawned = function(arg0)
{
    if (!global.mp_on)
    {
        exit;
    }
    mp_round_extras();
    if (mp_have[35] > 0 && !mp_foe_banned(obj_tinkywinky))
    {
        arg0.make_foe(obj_tinkywinky, random(360), false);
    }
    if (mp_have[37] > 0 && !instance_exists(obj_mp_husk) && !mp_foe_banned(obj_mp_husk))
    {
        arg0.make_foe(obj_mp_husk, 0, false);
    }
    mp_guests(arg0);
};

mp_sp_start = function()
{
    var _ui = instance_find(obj_amogu_ui, 0);
    if (_ui == -4 || !instance_exists(obj_player))
    {
        exit;
    }
    _ui.foe_transition = 0;
    _ui.foe_x = 0;
    _ui.foe_time = 0;
    with (obj_player)
    {
        damage_cooldown = max(damage_cooldown, 2);
    }
    mp_round_heal();
    if (global.mp_sp >= 100)
    {
        if (global.mp_sp == 100)
        {
            mp_round_extras();
        }
        mp_b_begin(global.mp_sp);
        exit;
    }
    mp_round_extras();
    global.mp_voting = true;
    var _list = [];
    switch (global.mp_sp)
    {
        case 0:
            _list = array_create(10, obj_flowery);
            break;
        case 2:
            _list = array_create(8, obj_mp_husk);
            break;
        case 3:
            _list = array_create(4, obj_tinkywinky);
            break;
        case 4:
            _list = mp_foe_banned(obj_eyeofcthulu) ? [obj_tinkywinky] : [obj_tinkywinky, obj_eyeofcthulu];
            break;
        case 5:
            _list = array_create(3, obj_yharon);
            break;
        case 6:
            _list = array_create(5, obj_eyeofcthulu);
            break;
    }
    var _n = array_length(_list);
    for (var i = 0; i < _n; i++)
    {
        _ui.make_foe(_list[i], (i * 360) / _n, false);
    }
    global.fx_shake(16, 0.5);
};

mp_intro_tick = function(arg0)
{
    if (mp_intro == undefined)
    {
        exit;
    }
    var _i = mp_intro;
    _i.time += arg0;
    if (global.mp_sp == 101)
    {
        mp_kd_talk(_i);
        exit;
    }
    var _at = (global.mp_sp >= 100) ? [0, 1.1, 2.6] : [0, 1.7, 99];
    if (_i.step < 3 && _i.time >= _at[_i.step])
    {
        if (global.mp_sp == 100)
        {
            if (_i.step == 1)
            {
                mp_scary(1);
            }
            else if (_i.step == 0)
            {
                audio_sound_pitch(audio_play_sound(snd_warning, 1, false), 0.6);
            }
        }
        else
        {
            audio_sound_pitch(audio_play_sound((_i.step == 0) ? snd_ANEWFOE : snd_parry, 1, false), (_i.step == 0) ? 1.15 : 0.9);
        }
        global.fx_shake(14, 0.3);
        _i.step++;
    }
    if (_i.time >= _i.long)
    {
        mp_intro = undefined;
        mp_sp_start();
    }
};

mp_jag = function(arg0, arg1, arg2, arg3)
{
    // black banner with bent white sides, like the drawing
    var _hw = arg2 / 2;
    var _hh = arg3 / 2;
    var _dx = [1, 0.95, 0.865, 0.94, 0.99];
    var _dy = [-1, -0.67, -0.17, 0.55, 1];
    for (var i = 0; i < 4; i++)
    {
        var _a = _hw * _dx[i];
        var _b = _hw * _dx[i + 1];
        var _y1 = arg1 + (_hh * _dy[i]);
        var _y2 = arg1 + (_hh * _dy[i + 1]);
        draw_triangle_color(arg0 - _a, _y1, arg0 + _a, _y1, arg0 - _b, _y2, c_black, c_black, c_black, false);
        draw_triangle_color(arg0 + _a, _y1, arg0 + _b, _y2, arg0 - _b, _y2, c_black, c_black, c_black, false);
        draw_line_width_color(arg0 - _a, _y1, arg0 - _b, _y2, 5, c_white, c_white);
        draw_line_width_color(arg0 + _a, _y1, arg0 + _b, _y2, 5, c_white, c_white);
    }
    draw_line_width_color(arg0 - _hw, arg1 - _hh, arg0 + _hw, arg1 - _hh, 5, c_white, c_white);
    draw_line_width_color(arg0 - (_hw * 0.99), arg1 + _hh, arg0 + (_hw * 0.99), arg1 + _hh, 5, c_white, c_white);
};

mp_intro_draw = function(arg0, arg1)
{
    if (mp_intro == undefined)
    {
        exit;
    }
    var _t = mp_intro.time;
    var _out = clamp((_t - (mp_intro.long - 0.35)) / 0.35, 0, 1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_alpha(((global.mp_sp >= 100) ? 0.93 : 0.7) * min(1, _t * 5) * (1 - _out));
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1 - _out);
    var _mx = arg0 / 2;
    if (global.mp_sp == 100)
    {
        var _k = clamp((_t - 1.1) / 0.25, 0, 1);
        var _j = 5 * _k;
        if (_k > 0)
        {
            var _s = lerp(4, 1.9, _k) + (_t * 0.08);
            draw_circle_color(_mx, arg1 * 0.42, 420 * _k, #5A0000, c_black, false);
            gpu_set_tex_filter(true);
            mp_es_draw(_mx + random_range(-_j, _j), (arg1 * 0.4) + random_range(-_j, _j), _s, 240 + (60 * sin(_t * 1.3)), clamp(_t - 2, 0, 1), clamp((_t - 1.8) * 2, 0, 1));
            gpu_set_tex_filter(false);
        }
        menu_text(_mx, arg1 * 0.8, "IT IS EVIL AND SCARY", 84 + (4 * sin(_t * 20)), 255);
        if (_t > 2)
        {
            menu_text(_mx, arg1 * 0.92, "ROUND " + string(mp_round) + ": GET EVERY AMOGU. run when u hear the alarm, step aside when it flies up", 28, 16777215);
        }
        draw_set_alpha(1);
        exit;
    }
    if (global.mp_sp == 101)
    {
        mp_kd_scene(arg0, arg1, _t);
        draw_set_alpha(1);
        exit;
    }
    if (global.mp_sp == 102)
    {
        // same black screen as the old game
        draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
        menu_text(_mx, arg1 * 0.32, "WORLD " + string(mp_round div 10) + "-" + string(mp_round % 10), 52, 16777215);
        draw_sprite_ext(spr_mp_mario, 0, _mx - 90, (arg1 * 0.5) + 30, 5, 5, 0, c_white, 1);
        menu_text(_mx + 50, arg1 * 0.5, "x  " + string(max(1, 3 + ((mp_count() - 1) div 2) + global.by_mode(-1, 0, 1) + max(0, (mp_round - 25) div 30))), 52, 16777215);
        menu_text(_mx, arg1 * 0.7, "U ARE THE GOOMBA", 60, 3984895);
        menu_text(_mx, arg1 * 0.8, "dont get jumped on. run into his SIDE when he is on the ground", 28, 5298175);
        draw_set_alpha(1);
        exit;
    }
    // SPECIL ROND first, then the gamemode comes in under it
    var _w = min(arg0 * 0.83, 1135);
    var _s = _w / 1135;
    var _in = 1 - power(1 - clamp(_t / 0.3, 0, 1), 3);
    var _up = clamp((_t - 1.5) / 0.3, 0, 1);
    _up = _up * _up * (3 - (2 * _up));
    var _big = _s * lerp(2.2, lerp(1, 0.62, _up), _in);
    gpu_set_tex_filter(true);
    draw_sprite_ext(spr_mp_special, 0, _mx, lerp(arg1 * 0.5, arg1 * 0.2, _up) - (_out * 500), _big, _big, sin(_t * 3) * 1.2, c_white, 1);
    gpu_set_tex_filter(false);
    if (_t > 1.7)
    {
        var _go = 1 - power(1 - clamp((_t - 1.7) / 0.35, 0, 1), 3);
        var _x = lerp(arg0 * 1.7, _mx, _go) - (_out * arg0 * 1.4);
        var _y = arg1 * 0.64;
        draw_set_alpha(1);
        if (global.mp_sp < 2)
        {
            gpu_set_tex_filter(true);
            draw_sprite_ext(spr_mp_special, 1 + global.mp_sp, _x, _y, _s, _s, 0, c_white, 1);
            gpu_set_tex_filter(false);
        }
        else
        {
            var _m = mp_specials[global.mp_sp];
            mp_jag(_x, _y, _w, 370 * _s);
            for (var i = -3; i <= 3; i++)
            {
                draw_set_alpha(0.85);
                mp_fit(_m[2], _x + (i * _w * 0.115), _y + (sin((_t * 7) + i) * 10), 175 * _s);
            }
            draw_set_alpha(1);
            global.ink_text(_x, _y - (105 * _s), _m[0], 84 * _s, _m[3], 0, 6);
            global.ink_text(_x, _y + (115 * _s), _m[1], 46 * _s, 16777215, 0, 5);
        }
    }
    draw_set_alpha(1);
};

// ================= STATS =================
// everything is worked out from the cards we have, so removing one just works
mp_cold = 0;
mp_wind = 0;
mp_hp_old = 3;
mp_flip_wait = 14;
mp_flip_time = 0;
mp_dash_wait = 0;
mp_juice = 0;
// is a living teammate close?
mp_buddy = function(arg0)
{
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (_p.pid != mp_me && _p.ok && (_p.flags & 2) == 0 && point_distance(_p.px, _p.py, obj_player.x, obj_player.y) < arg0)
        {
            return true;
        }
    }
    return false;
};

mp_wob = 0;
mp_nap = 0;
mp_napped = false;
mp_pack = 0;
global.mp_combo_long = 1.6;
global.mp_often = 1;
// more or less time for simon says and quick time, and how slow the cups go
mp_game_time = function()
{
    return power(1.3, mp_have[56]) * power(0.75, mp_have[63]);
};
mp_cup_time = function()
{
    return power(1.25, mp_have[57]) * power(0.75, mp_have[64]);
};

global.mp_parried = function()
{
    if (global.mp_on && mp_have[60] > 0)
    {
        mp_wind = max(mp_wind, 2.5);
    }
};

// curse: the vents arent free
global.mp_toll = function()
{
    if (!global.mp_on || mp_have[69] <= 0 || global.mp_down)
    {
        exit;
    }
    if (mp_who() == 3)
    {
        mp_tired = max(mp_tired, min(mp_dodge_room(), mp_tired + 20));
        exit;
    }
    with (obj_player)
    {
        if (player_health > 1)
        {
            player_health--;
            other.mp_hp_old = player_health;
            heart_shake = 1;
            audio_play_sound(snd_heart, 1, false);
            other.mp_say("VENT TOLL: -1 HEART");
        }
    }
};

mp_nap_tick = function(arg0)
{
    if (mp_have[54] <= 0 || mp_napped || !obj_player.in_vent)
    {
        mp_nap = 0;
        exit;
    }
    mp_nap += arg0;
    if (mp_nap >= 3 && mp_who() == 3 && mp_tired > 0)
    {
        mp_napped = true;
        mp_tired = max(0, mp_tired - 20);
        audio_play_sound(snd_heal, 1, false);
        mp_say("GOOD NAP: +20% ENERGY");
        exit;
    }
    if (mp_nap >= 3 && obj_player.player_health < obj_player.max_health)
    {
        mp_napped = true;
        obj_player.player_health++;
        obj_player.heart_gain = 0;
        audio_play_sound(snd_heal, 1, false);
        mp_say("GOOD NAP: +1 HEART");
    }
};

mp_stats = function(arg0)
{
    var _h = mp_have;
    global.mp_magnet = (46 + (_h[2] * 16)) * ((_h[19] > 0) ? 0.65 : 1);
    global.mp_magnet = clamp(global.mp_magnet * mp_md_mul("magnet"), 16, 220);
    var _mh = floor(mp_md_sum("hearts"));
    var _md = mp_md_mul("dash");
    var _ma = mp_md_sum("air");
    var _ms = mp_md_sum("safe");
    global.mp_tired = clamp(mp_md_mul("tinky") * power(0.8, _h[5]) * power(1.3, _h[14]) * ((global.mp_sp == 3) ? 0.6 : 1), 0.05, 6);
    var _run = power(1.12, _h[1]) * power(0.8, _h[12]);
    mp_cold = max(0, mp_cold - arg0);
    mp_wind = max(0, mp_wind - arg0);
    mp_dash_wait = max(0, mp_dash_wait - arg0);
    if (mp_pocket > 0 && _h[46] > 0)
    {
        _run *= 0.75;
    }
    if (mp_cold > 0)
    {
        _run *= 0.55;
    }
    if (mp_wind > 0)
    {
        _run *= 1.4;
    }
    mp_wob = max(0, mp_wob - arg0);
    if (mp_wob > 0)
    {
        _run *= 0.6;
    }
    if (_h[70] > 0)
    {
        _run *= 0.9;
    }
    if (room == Skeld && instance_exists(obj_player) && !global.mp_arena && !global.mp_side)
    {
        if ((mp_who() == 3) ? (mp_tired > 70) : (obj_player.player_health == 1 && obj_player.max_health > 1))
        {
            _run *= (1 + (0.15 * _h[52]));
        }
        if (global.amongu <= 15 && global.amogu_total > 15)
        {
            _run *= ((1 + (0.2 * _h[53])) * power(0.8, _h[66]));
        }
        if (_h[55] > 0 && mp_buddy(150))
        {
            _run *= (1 + (0.12 * _h[55]));
        }
        if (_h[65] > 0 && !mp_solo && !mp_buddy(300))
        {
            _run *= 0.85;
        }
    }
    // everything together still has to be playable
    _run = clamp(_run * mp_md_mul("speed"), 0.4, 2);
    global.mp_combo_long = max(0.15, mp_md_mul("combo") * (1.6 + (0.5 * _h[50])) * power(0.6, _h[61]));
    global.mp_often = clamp(mp_md_mul("events") * power(0.75, _h[59]) * power(1.4, _h[62]), 0.02, 8);
    if (global.mp_sp == 5)
    {
        _run *= 1.55;
    }
    with (obj_player)
    {
        if (player_health < other.mp_hp_old && other.mp_have[29] > 0 && player_health > 0)
        {
            other.mp_wind = 3;
        }
        if (player_health < other.mp_hp_old && other.mp_have[67] > 0 && player_health > 0)
        {
            other.mp_wob = 3;
        }
        other.mp_hp_old = player_health;
        move_speed = 3.5 * _run;
        dash_speed = 7.5 * _run;
        dash_duration = clamp(0.4 * _md * power(1.35, _h[3]) * power(0.6, _h[17]), 0.05, 2.5);
        taunt_duration = (_h[6] > 0) ? 0.4 : 0.3;
        parry_window_time = (_h[6] > 0) ? 0.38 : 0.22;
        taunt_delay = ((_h[6] > 0) ? 0.55 : 0.8) + (_h[18] * 2);
        damage_cooldown_max = max(0.35, 1 + _ms + (0.8 * _h[23]) - (0.5 * _h[33]));
        if (other.mp_who() == 3)
        {
            damage_cooldown_max = clamp(1 + _ms + (0.4 * _h[23]) - (0.5 * _h[33]), 0.35, 1.8);
        }
        combo_boost_max = (_h[70] > 0) ? 0 : (0.35 + (0.2 * _h[24]));
        max_health = max((room == BOSS) ? 2 : 1, (other.mp_opt.h + _mh + _h[0] + ((room == BOSS) ? 1 : 0)) - _h[13]);
        if (other.mp_who() == 3)
        {
            max_health = 1;
        }
        player_health = min(player_health, max_health);
    }
    with (obj_vents)
    {
        air_max = max(2.5, (7 + _ma + (5 * _h[9])) - (4 * _h[16]));
        air = min(air, air_max);
    }
    // backwards controls
    global.mp_flip = 1;
    if (_h[40] > 0 && !global.mp_arena && room == Skeld && mp_vote == undefined && !global.mp_down)
    {
        mp_flip_wait -= arg0;
        if (mp_flip_wait <= 0)
        {
            mp_flip_wait = 20;
            mp_flip_time = 4;
            blip(snd_warning, 1.5);
        }
        mp_flip_time = max(0, mp_flip_time - arg0);
        // the first second is only the warning
        global.mp_flip = (mp_flip_time > 0 && mp_flip_time < 3) ? -1 : 1;
    }
    else
    {
        mp_flip_time = 0;
    }
};

global.mp_dash_ok = function()
{
    if (!global.mp_on)
    {
        return true;
    }
    if (mp_who() > 0 && !global.mp_down && !global.mp_side && !global.mp_guns)
    {
        mp_power();
        return false;
    }
    if (global.mp_guns || mp_dash_wait > 0)
    {
        return false;
    }
    if (mp_have[39] > 0)
    {
        mp_dash_wait = 2.5;
    }
    return true;
};

global.mp_ouch = function(arg0)
{
    if (global.mp_on && arg0 == 1 && random(1) < (0.25 * mp_have[36]))
    {
        mp_say("BIG OUCH");
        return 2;
    }
    return arg0;
};

global.mp_pink_time = function()
{
    var _t = global.by_mode(9, 6, 4.5);
    if (global.mp_on)
    {
        _t = max(2.5, (_t + (4 * mp_have[26])) - (2 * mp_have[32]));
    }
    return _t;
};

global.mp_pink_wait = function()
{
    return global.mp_on ? (((mp_have[26] > 0) ? 1.8 : 1) * ((mp_have[32] > 0) ? 0.5 : 1)) : 1;
};

global.mp_pink_bar = function(arg0, arg1, arg2)
{
    var _k = clamp(arg0.mp_left / max(0.1, arg0.mp_full), 0, 1);
    var _col = merge_color(#FF3C3C, #FF96C3, _k);
    var _w = 250;
    var _y = arg0.box_y - 34;
    var _j = (_k < 0.35) ? 3 : 0;
    var _x = (arg1 / 2) + random_range(-_j, _j);
    draw_set_color(c_black);
    draw_roundrect_ext(_x - _w - 4, _y - 13, _x + _w + 4, _y + 13, 8, 8, false);
    draw_set_color(_col);
    draw_roundrect_ext(_x - _w, _y - 9, (_x - _w) + max(6, 2 * _w * _k), _y + 9, 6, 6, false);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    global.fx_text(_x, _y, "ANSWER HER!  " + string(ceil(arg0.mp_left)), 22, 16777215);
};

// ================= REMOVE A CARD OR A FOE FOREVER =================
// items: 0+ = card, 1000+ = foe from the list, 1099 = tinky winky
mp_ban_list = function()
{
    var _out = [];
    var _ui = instance_find(obj_amogu_ui, 0);
    if (!mp_foe_banned(obj_tinkywinky))
    {
        array_push(_out, 1099);
    }
    if (_ui != -4)
    {
        for (var i = 0; i < array_length(_ui.foes); i++)
        {
            if (!mp_foe_banned(_ui.foes[i].enemy))
            {
                array_push(_out, 1000 + i);
            }
        }
    }
    for (var k = 1; k >= 0; k--)
    {
        for (var i = 0; i < array_length(mp_deck); i++)
        {
            if ((mp_deck[i].when != 3 || mp_have[i] > 0) && !mp_ban_cards[i] && (mp_deck[i].when > 0) == (k == 1) && (mp_have[i] > 0 || mp_can(i)))
            {
                array_push(_out, i);
            }
        }
    }
    return _out;
};

mp_item_name = function(arg0)
{
    if (arg0 == 1099)
    {
        return "TINKY WINKY";
    }
    if (arg0 >= 1000)
    {
        return obj_amogu_ui.foes[arg0 - 1000].title;
    }
    return mp_deck[arg0].name;
};

mp_item_pic = function(arg0)
{
    if (arg0 == 1099)
    {
        return spr_tinkywinky;
    }
    if (arg0 >= 1000)
    {
        var _pics = [spr_flowerynonono, spr_yharon, spr_gerson, spr_eye, spr_cutefemboy, spr_tennaenter, spr_spamton, spr_pinkquestion, spr_mp_husk, spr_femmesoule, spr_mp_simon, spr_mp_qte, spr_mp_ron, spr_mp_cadence, spr_mp_operator];
        if (arg0 >= 1015)
        {
            return mp_md_foe[clamp(arg0 - 1015, 0, array_length(mp_md_foe) - 1)].spr;
        }
        return _pics[clamp(arg0 - 1000, 0, 14)];
    }
    return mp_deck[arg0].a;
};

mp_ban = function(arg0)
{
    if (arg0 < 1000)
    {
        mp_ban_cards[arg0] = true;
        mp_have[arg0] = 0;
        if (arg0 == 7)
        {
            mp_lives = 0;
        }
        if (arg0 == 8)
        {
            mp_less = -1;
        }
        if (arg0 == 4)
        {
            mp_shield = 0;
        }
        exit;
    }
    var _what = (arg0 == 1099) ? obj_tinkywinky : obj_amogu_ui.foes[arg0 - 1000].enemy;
    array_push(mp_ban_foes, _what);
    with (obj_amogu_ui)
    {
        for (var i = array_length(foes_here) - 1; i >= 0; i--)
        {
            if (foes_here[i] == _what || (_what == obj_eyeofcthulu && foes_here[i] == obj_eyeofcthuluMAD))
            {
                array_delete(foes_here, i, 1);
            }
        }
    }
    // curses and cards that are only about that foe go too
    var _gone = [];
    switch (_what)
    {
        case obj_tinkywinky:
            _gone = [5, 14, 35];
            break;
        case obj_mp_husk:
            _gone = [28, 37];
            break;
        case obj_pink:
            _gone = [26, 32];
            break;
        case obj_mp_femme:
            _gone = [57, 64];
            break;
    }
    for (var i = 0; i < array_length(_gone); i++)
    {
        mp_have[_gone[i]] = 0;
    }
};

mp_grid = function(arg0, arg1, arg2)
{
    // [x, y, wide, tall] of tile arg0
    var _cols = (mp_vote.n > 50) ? 12 : 10;
    var _rows = max(4, ceil(mp_vote.n / _cols));
    var _w = (arg1 - 60) / _cols;
    var _h = (arg2 - 190) / _rows;
    return [30 + (_w * ((arg0 % _cols) + 0.5)), 150 + (_h * ((arg0 div _cols) + 0.5)), _w - 8, _h - 8];
};

mp_ban_draw = function(arg0, arg1)
{
    var _v = mp_vote;
    var _in = clamp(_v.time / 0.3, 0, 1);
    draw_set_alpha(0.86 * _in);
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if (_v.won == -1)
    {
        menu_text(arg0 / 2, 54, "REMOVE ONE FOREVER", 56, 3984895);
        menu_text(arg0 / 2, 102, "click a foe, a curse or a card. it can never come back   " + string(max(0, ceil((mp_vote_open + _v.long) - _v.time))), 22, 5298175);
    }
    for (var i = 0; i < _v.n; i++)
    {
        if (_v.won != -1 && i != _v.won)
        {
            continue;
        }
        var _g = mp_grid(i, arg0, arg1);
        var _it = _v.cards[i];
        var _pop = clamp((_v.time - (i * 0.02)) / 0.25, 0, 1);
        var _foe = _it >= 1000;
        var _bad = !_foe && mp_deck[_it].when > 0;
        var _col = _foe ? #5A2878 : (_bad ? #78141E : #1E5032);
        var _x = _g[0];
        var _y = _g[1];
        var _s = _pop;
        if (_v.won != -1)
        {
            var _go = 1 - power(1 - clamp(_v.won_time / 0.4, 0, 1), 3);
            _x = lerp(_x, arg0 / 2, _go);
            _y = lerp(_y, arg1 * 0.5, _go);
            _s = 1 + (_go * 1.6);
            if (_v.won_time > 1.2)
            {
                _x += random_range(-4, 4);
                _s *= max(0, 1 - ((_v.won_time - 1.6) * 1.2));
            }
        }
        var _hw = (_g[2] / 2) * _s;
        var _hh = (_g[3] / 2) * _s;
        if (_hw < 4)
        {
            continue;
        }
        var _hot = _v.over == i && _v.won == -1;
        slab(_x - _hw, _y - _hh, _x + _hw, _y + _hh, 5, _hot ? 16777215 : _col, _hot ? 16777215 : _col);
        gpu_set_tex_filter(true);
        mp_fit(mp_item_pic(_it), _x, _y - (_hh * 0.28), _hh * 1.15);
        gpu_set_tex_filter(false);
        var _name = mp_item_name(_it);
        menu_text(_x, _y + (_hh * 0.5), _name, min(17, (_g[2] * 1.75) / max(6, string_length(_name))) * _s, _hot ? 5298175 : 16777215);
        menu_text(_x, _y + (_hh * 0.8), _foe ? "FOE" : ((mp_have[_it] > 0) ? ((_bad ? "CURSE" : "CARD") + "  WE HAVE IT") : (_bad ? "CURSE" : "CARD")), 11 * _s, 14141640);
        var _n = mp_vote_count(i);
        if (_n > 0 && _v.won == -1)
        {
            draw_circle_color((_x + _hw) - 10, (_y - _hh) + 10, 15, #FF2846, #FF2846, false);
            menu_text((_x + _hw) - 10, (_y - _hh) + 10, string(_n), 22, 16777215);
        }
        if (_v.won != -1 && _v.won_time > 0.8)
        {
            draw_line_width_color(_x - _hw, _y - _hh, _x + _hw, _y + _hh, 14, #FF1E32, #FF1E32);
            draw_line_width_color(_x + _hw, _y - _hh, _x - _hw, _y + _hh, 14, #FF1E32, #FF1E32);
        }
    }
    if (_v.won != -1)
    {
        menu_text(arg0 / 2, 90, mp_item_name(_v.cards[_v.won]) + " IS GONE FOREVER", 50, 5298175);
    }
    draw_set_halign(fa_left);
};

// ================= HUSK =================
mp_trail = [];
mp_trail_time = 0;
mp_trail_on = false;
mp_trail_sx = 0;
mp_trail_sy = 0;
mp_trail_reset = function()
{
    mp_trail = [];
    mp_trail_time = 0;
    mp_trail_on = false;
    if (instance_exists(obj_player))
    {
        mp_trail_sx = obj_player.x;
        mp_trail_sy = obj_player.y;
    }
};

mp_trail_tick = function(arg0)
{
    if (!instance_exists(obj_mp_husk) || mp_vote != undefined)
    {
        exit;
    }
    // nothing happens until u move
    if (!mp_trail_on)
    {
        mp_trail_on = point_distance(obj_player.x, obj_player.y, mp_trail_sx, mp_trail_sy) > 8;
        if (!mp_trail_on)
        {
            exit;
        }
    }
    mp_trail_time += arg0;
    array_push(mp_trail, [mp_trail_time, obj_player.x, obj_player.y, sign(obj_player.image_xscale), obj_player.in_vent]);
};

global.mp_husk_step = function(arg0)
{
    if (mp_husk_look == undefined)
    {
        // the same look as the "..?" color
        mp_husk_look = mp_new(-1, -1);
        mp_dress(mp_husk_look, "HUSK", mp_husk_col, "", "", 0, 0);
    }
    with (arg0)
    {
        if (!variable_instance_exists(id, "no"))
        {
            no = instance_number(obj_mp_husk) - 1;
            at = 0;
            here = false;
            moved = 0;
            swing = random(10);
        }
        if (!variable_instance_exists(id, "zlag"))
        {
            zlag = 0;
        }
        if (global.mp_stunned(id))
        {
            zlag += (min(delta_time, 50000) / 1000000);
            exit;
        }
        zlag = max(0, zlag - (min(delta_time, 50000) / 2000000));
        swing += 0.2;
        var _m = other;
        var _gap = (global.mp_sp == 2) ? 0.5 : 1;
        wait = max(0.7, ((global.by_mode(1.9, 1.3, 1.05) + (1.2 * _m.mp_have[28])) - (0.6 * _m.mp_have[37]))) + (no * _gap);
        var _t = _m.mp_trail_time - wait - zlag;
        var _n = array_length(_m.mp_trail);
        if (_n == 0 || at >= _n)
        {
            at = 0;
        }
        if (_n == 0 || _t < 0 || global.mp_down)
        {
            here = false;
            exit;
        }
        if (!here)
        {
            here = true;
            audio_sound_pitch(audio_play_sound(snd_huh, 1, false, 0.7), 0.5);
        }
        while (at < (_n - 1) && _m.mp_trail[at + 1][0] <= _t)
        {
            at++;
        }
        var _s = _m.mp_trail[at];
        // it walks like a crewmate, so remember if it moves
        moved = (point_distance(x, y, _s[1], _s[2]) > 0.3) ? 6 : max(0, moved - 1);
        x = _s[1];
        y = _s[2];
        image_xscale = (_s[3] < 0) ? -1 : 1;
        under = _s[4];
        if (!under && point_distance(x, y, obj_player.x, obj_player.y) < 17)
        {
            if (_m.mp_hit("HUSK"))
            {
                audio_play_sound(snd_husk, 1, false);
            }
        }
    }
};

global.mp_husk_draw = function(arg0)
{
    with (arg0)
    {
        if (!variable_instance_exists(id, "no") || global.mp_down)
        {
            exit;
        }
        var _m = other;
        var _l = _m.mp_husk_look;
        if (_l == undefined || !sprite_exists(_l.spr) || !sprite_exists(_l.wlk))
        {
            exit;
        }
        gpu_set_tex_filter(true);
        if (!here)
        {
            // shows where it is about to come out
            var _left = wait - _m.mp_trail_time;
            if (_left < 1.3 && array_length(_m.mp_trail) > 0)
            {
                var _s = _m.mp_trail[0];
                global.ink_ring(_s[1], _s[2] + 6, 8 + (_left * 14), 3, #B43CFF, 1.4, 6);
                draw_sprite_ext(_l.spr, 0, _s[1], _s[2], 0.208, 0.208, 0, c_black, 0.5 * (1.3 - _left));
            }
        }
        else if (!under)
        {
            global.mp_add();
            draw_circle_color(x, y + 2, 26, #500F82, c_black, false);
            gpu_set_blendmode(bm_normal);
            if (moved > 0)
            {
                draw_sprite_ext(_l.wlk, floor(swing * 5) % 4, x, y, 0.239 * image_xscale, 0.239, 0, c_white, 1);
            }
            else
            {
                draw_sprite_ext(_l.spr, 0, x, y, 0.208 * image_xscale, 0.208, 0, c_white, 1);
            }
        }
        gpu_set_tex_filter(false);
    }
};

// ================= BOSSES IN THEIR OWN ARENA =================
mp_ax = 6600;
mp_ay = 900;
mp_b = undefined;
mp_bp = [];
mp_shots = [];
mp_walls = [];
mp_gun_wait = 0;
mp_gun_dmg = 0;
mp_gun_tell = 0;
mp_gun_boost = 0;
mp_gun_dir = 90;
mp_scare = 0;
mp_home_x = 0;
mp_home_y = 0;
mp_b_bag = [];

// one heart, unless we are safe right now
mp_hit = function(arg0)
{
    var _did = false;
    if (!global.mp_down && instance_exists(obj_player))
    {
        with (obj_player)
        {
            if (!in_vent && damage_cooldown <= 0 && player_health > 0)
            {
                pending_hit = true;
                global.hit_by = arg0;
                _did = true;
            }
        }
    }
    return _did;
};

mp_b_begin = function(arg0)
{
    mp_b_clean();
    var _again = max(0, (mp_round - 25) div 30);
    var _many = 1 + (0.8 * (mp_count() - 1));
    var _hp = round(((arg0 == 100) ? 330 : 680) * _many * global.by_mode(0.65, 1, 1.3) * (1 + (0.4 * _again)) * (1 + (0.4 * mp_have[47])));
    mp_b = 
    {
        kind: arg0,
        x: mp_ax,
        y: mp_ay - ((arg0 == 100) ? 220 : 165),
        rx: mp_ax,
        ry: mp_ay - ((arg0 == 100) ? 220 : 165),
        z: 0,
        rz: 0,
        hp: _hp,
        top: _hp,
        show: 1,
        clock: 0,
        st: 0,
        old_st: 0,
        at: 0,
        side: 0,
        back: 0,
        floor: 0,
        left: 0,
        right: 0,
        old_far: 0,
        atk: -1,
        n: 0,
        turn: 0,
        wait: 1.6,
        hurt: 0,
        over: -1,
        tx: 0,
        ty: 0,
        prey: undefined,
        lx: 0,
        ly: 0,
        vx: 0,
        vy: 0,
        w: (arg0 == 100) ? 1180 : 456,
        h: (arg0 == 100) ? 700 : 600
    };
    mp_bp = [];
    mp_shots = [];
    mp_b_bag = [];
    if (arg0 == 100)
    {
        global.mp_voting = true;
        mp_e_begin();
        exit;
    }
    global.mp_arena = true;
    global.mp_guns = arg0 == 101;
    global.mp_voting = true;
    mp_gun_dmg = 0;
    mp_gun_boost = 0;
    with (obj_amogu)
    {
        instance_destroy();
    }
    global.amongu = 1;
    global.amogu_total = 1;
    with (obj_amogu_ui)
    {
        clear_foes();
        hud_last = 1;
        hud_shown = 1;
    }
    with (obj_vents)
    {
        if (state != "out")
        {
            state = "out";
            obj_player.in_vent = false;
        }
    }
    var _w = mp_b.w / 2;
    var _h = mp_b.h / 2;
    var _boxes = [[-_w - 64, -_h - 64, _w * 2 + 128, 64], [-_w - 64, _h, _w * 2 + 128, 64], [-_w - 64, -_h, 64, _h * 2], [_w, -_h, 64, _h * 2]];
    for (var i = 0; i < 4; i++)
    {
        var _c = instance_create_layer(mp_ax + _boxes[i][0], mp_ay + _boxes[i][1], "Instances", obj_collider);
        _c.image_xscale = _boxes[i][2] / 64;
        _c.image_yscale = _boxes[i][3] / 64;
        array_push(mp_walls, _c);
    }
    instance_create_depth(mp_ax, mp_ay, 330, obj_mp_boss);
    with (obj_skeld_fx)
    {
        visible = false;
    }
    mp_home_x = obj_player.x;
    mp_home_y = obj_player.y;
    with (obj_player)
    {
        x = other.mp_ax + (((other.mp_me % 8) - 3.5) * 40);
        y = other.mp_ay + 130;
        damage_cooldown = 2.5;
        is_dashing = false;
    }
    mp_bx = -9999;
    mp_look_at(obj_player.x, obj_player.y);
    audio_sound_gain(mus_cacophony, 0, 300);
    audio_sound_pitch(audio_play_sound(mus_universalcollapse, 100, true), (arg0 == 100) ? 0.78 : ((arg0 == 102) ? 1.25 : 1.1));
    if (arg0 >= 101)
    {
        mp_side_begin();
    }
};

mp_look_at = function(arg0, arg1)
{
    var _cam = global.game_camera;
    camera_set_view_pos(_cam, arg0 - (camera_get_view_width(_cam) / 2), arg1 - (camera_get_view_height(_cam) / 2));
};

// take the arena down again
mp_kd_in = false;

mp_b_clean = function()
{
    mp_kd_in = false;
    mp_side_end();
    for (var i = 0; i < array_length(mp_walls); i++)
    {
        if (instance_exists(mp_walls[i]))
        {
            instance_destroy(mp_walls[i]);
        }
    }
    mp_walls = [];
    with (obj_mp_boss)
    {
        instance_destroy();
    }
    if (mp_b != undefined && mp_b.kind == 100)
    {
        audio_sound_pitch(mus_cacophony, 1);
    }
    mp_b = undefined;
    mp_bp = [];
    mp_shots = [];
    mp_scare = 0;
    global.mp_guns = false;
    if (global.mp_arena)
    {
        global.mp_arena = false;
        audio_sound_pitch(mus_universalcollapse, 1);
        audio_stop_sound(mus_universalcollapse);
        with (obj_skeld_fx)
        {
            visible = true;
        }
    }
};

mp_b_end = function()
{
    var _name = mp_b_name();
    mp_b_clean();
    if (!mp_lms)
    {
        mp_music(1);
    }
    global.mp_down = false;
    mp_medic = 0;
    mp_bx = -9999;
    mp_by = -9999;
    with (obj_player)
    {
        x = other.mp_home_x;
        y = other.mp_home_y;
        player_health = max_health;
        image_alpha = 1;
        heart_gain = 0;
        damage_cooldown = 3;
        pending_hit = false;
    }
    mp_look_at(mp_home_x, mp_home_y);
    mp_trail_reset();
    global.amongu = 0;
    with (obj_amogu_ui)
    {
        hud_last = 0;
        foe_transition = 0;
    }
    audio_play_sound(snd_heal, 1, false);
    mp_say("U BEAT " + _name + "! ROUND " + string(mp_round) + " DONE");
};

mp_b_target = function()
{
    var _can = [];
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].ok && mp_list[i].seen && (mp_list[i].flags & 2) == 0)
        {
            array_push(_can, mp_list[i]);
        }
    }
    if (array_length(_can) == 0)
    {
        return [obj_player.x, obj_player.y];
    }
    var _best = _can[irandom(array_length(_can) - 1)];
    if (mp_b.kind != 101)
    {
        for (var i = 0; i < array_length(_can); i++)
        {
            if (point_distance(_can[i].px, _can[i].py, mp_b.x, mp_b.y) < point_distance(_best.px, _best.py, mp_b.x, mp_b.y))
            {
                _best = _can[i];
            }
        }
    }
    return [_best.px, _best.py];
};

// kind, when it starts to move, seconds of warning, place, speed, size, how long it lives
mp_shot = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8)
{
    return 
    {
        k: arg0,
        born: arg1,
        warn: arg2,
        x: arg3,
        y: arg4,
        vx: arg5,
        vy: arg6,
        r: arg7,
        life: arg8,
        pink: false,
        a: 0,
        ra: 0,
        num: 0
    };
};

mp_shot_at = function(arg0, arg1)
{
    arg1 = max(0, arg1);
    return [arg0.x + (arg0.vx * arg1), arg0.y + (arg0.vy * arg1)];
};

// damage from us to the boss
mp_b_deal = function(arg0, arg1)
{
    if (mp_b == undefined || mp_b.over >= 0)
    {
        exit;
    }
    if (mp_host)
    {
        mp_b_take(arg0, arg1);
    }
    else
    {
        mp_send(mp_sock, 
        {
            t: "bh",
            d: arg0,
            p: arg1 ? 1 : 0
        });
    }
    mp_b.hurt = 1;
};

mp_b_take = function(arg0, arg1)
{
    if (mp_b == undefined || mp_b.over >= 0)
    {
        exit;
    }
    if (mp_b.kind == 102)
    {
        mp_m_take(arg0, arg1);
        exit;
    }
    if (mp_b.kind == 100)
    {
        if (arg1 && mp_b.st != 5)
        {
            mp_b.st = 5;
            mp_b.wait = 1.4;
        }
        exit;
    }
    mp_b.hp = max(0, mp_b.hp - arg0);
    mp_b.hurt = 1;
    if (mp_b.hp <= 0)
    {
        mp_all(
        {
            t: "be"
        });
        mp_b_die();
    }
};

mp_b_die = function()
{
    if (mp_b == undefined || mp_b.over >= 0)
    {
        exit;
    }
    mp_b.over = 0;
    mp_b.hp = 0;
    mp_bp = [];
    global.fx_shake(30, 1);
    audio_play_sound((mp_b.kind == 101) ? snd_kd_death : snd_m_dead, 1, false);
};

mp_slay = function(arg0)
{
    return arg0 * (1 + (0.1 * mp_have[27]));
};

// taunting and parrying, called by the player
global.mp_b_hurt = function(arg0, arg1)
{
    if (global.mp_on && mp_b != undefined && mp_b.kind == 102 && arg1 && !global.mp_down)
    {
        mp_b_tell(1, 1);
    }
};

mp_b_tick = function(arg0)
{
    mp_scare = max(0, mp_scare - arg0);
    if (mp_b == undefined)
    {
        exit;
    }
    var _b = mp_b;
    _b.clock += arg0;
    if (_b.kind == 100)
    {
        mp_e_tick(arg0);
        exit;
    }
    _b.hurt = max(0, _b.hurt - (arg0 * 5));
    _b.show = lerp(_b.show, _b.hp / _b.top, 0.12);
    global.amongu = max(1, global.amongu);
    mp_side_tick(arg0);
    if (_b.over >= 0)
    {
        _b.over += arg0;
        with (obj_player)
        {
            damage_cooldown = max(damage_cooldown, 0.5);
        }
        if (_b.over > 3)
        {
            mp_b_end();
        }
        exit;
    }
    if (mp_host)
    {
        if (_b.kind == 101)
        {
            mp_b_dice(arg0);
        }
        else
        {
            mp_b_mario(arg0);
        }
        if (mp_b == undefined || mp_b.over >= 0)
        {
            exit;
        }
    }
    var _was = _b.old_st;
    if (_was != _b.st)
    {
        if (_b.kind == 101)
        {
            _b.at = _b.clock;
            _b.back = (_was >= 2) ? 1 : 0;
            if (_b.st >= 2)
            {
                _b.side = _b.st - 2;
            }
        }
        if (_b.st >= 2 && _b.kind == 101)
        {
            audio_play_sound(choose(snd_kd_laugh1, snd_kd_laugh2, snd_kd_laugh3, snd_kd_laugh4), 1, false);
        }
        _b.old_st = _b.st;
    }
    var _k = (_b.kind == 102 && mp_host) ? 1 : ((_b.kind == 102 && point_distance(_b.rx, _b.ry, _b.x, _b.y) > 90) ? 1 : 0.4);
    _b.rx = lerp(_b.rx, _b.x, _k);
    _b.ry = lerp(_b.ry, _b.y, _k);
    _b.rz = lerp(_b.rz, _b.z, 0.5);
    var _p = obj_player;
    if (_b.kind == 102)
    {
        mp_m_tick(arg0);
    }
    for (var i = array_length(mp_bp) - 1; i >= 0; i--)
    {
        var _s = mp_bp[i];
        var _age = _b.clock - _s.born;
        if (_age > _s.life)
        {
            array_delete(mp_bp, i, 1);
            continue;
        }
        if (_age < 0)
        {
            continue;
        }
        if (_s.k == 6)
        {
            mp_card_hit(_s, _s.x + (_s.vx * _age));
            continue;
        }
        var _at = mp_shot_at(_s, _age);
        if (point_distance(_at[0], _at[1], _p.x, _p.y + 2) < (_s.r + 6))
        {
            mp_hit("KING DICE");
        }
    }
    if (global.mp_guns)
    {
        mp_gun_tick(arg0);
    }
};

// ---- finger guns ----
mp_gun_tick = function(arg0)
{
    var _cam = global.game_camera;
    var _tx = camera_get_view_x(_cam) + ((global.mouse_gx() / display_get_gui_width()) * camera_get_view_width(_cam));
    var _ty = camera_get_view_y(_cam) + ((global.mouse_gy() / display_get_gui_height()) * camera_get_view_height(_cam));
    mp_gun_dir = point_direction(obj_player.x, obj_player.y, _tx, _ty);
    mp_gun_wait -= arg0;
    mp_gun_boost = max(0, mp_gun_boost - arg0);
    mp_shooting = mouse_check_button(mb_right) && !global.mp_down && !mp_esc;
    if (mp_shooting && mp_gun_wait <= 0)
    {
        mp_gun_wait = 0.13;
        mp_gun_fire(obj_player.x, obj_player.y, mp_gun_dir, true, mp_gun_boost > 0);
        audio_sound_pitch(audio_play_sound(snd_menuclick, 1, false, 0.5), random_range(1.5, 1.8));
    }
    with (obj_mp_remote)
    {
        var _p = other.mp_find(pid);
        if (_p != undefined && (_p.flags & 32) != 0)
        {
            gun = variable_instance_exists(id, "gun") ? (gun - arg0) : 0;
            if (gun <= 0)
            {
                gun = 0.13;
                other.mp_gun_fire(x, y, _p.aim, false, false);
            }
        }
    }
    for (var i = array_length(mp_shots) - 1; i >= 0; i--)
    {
        var _s = mp_shots[i];
        _s.x += lengthdir_x(760 * arg0, _s.dir);
        _s.y += lengthdir_y(760 * arg0, _s.dir);
        _s.life -= arg0;
        var _hit = abs(_s.x - mp_b.rx) < ((mp_b.st >= 2) ? 74 : 46) && abs(_s.y - mp_b.ry) < 62;
        if (_hit && _s.mine)
        {
            mp_gun_dmg += mp_slay(_s.big ? 2 : 1);
            mp_b.hurt = max(mp_b.hurt, 0.5);
        }
        if (_hit || _s.life <= 0)
        {
            array_delete(mp_shots, i, 1);
        }
    }
    mp_gun_tell -= arg0;
    if (mp_gun_tell <= 0 && mp_gun_dmg > 0)
    {
        mp_gun_tell = 0.2;
        var _d = mp_gun_dmg;
        mp_gun_dmg = 0;
        mp_b_deal(_d, false);
    }
};
mp_shooting = false;

mp_gun_fire = function(arg0, arg1, arg2, arg3, arg4)
{
    array_push(mp_shots, 
    {
        x: arg0 + lengthdir_x(20, arg2),
        y: arg1 + lengthdir_y(20, arg2),
        dir: arg2 + random_range(-2, 2),
        mine: arg3,
        big: arg4,
        life: 1.1
    });
};

mp_hand_draw = function(arg0, arg1, arg2, arg3)
{
    // the finger points a bit up on the picture, so turn it back
    var _left = abs(angle_difference(arg2, 180)) < 90;
    var _kick = 7 - (arg3 ? random(3) : 0);
    gpu_set_tex_filter(true);
    draw_sprite_ext(spr_mp_hand, 0, arg0 + lengthdir_x(_kick, arg2), arg1 + 3 + lengthdir_y(_kick, arg2), 0.12, _left ? -0.12 : 0.12, arg2 + (_left ? 16 : -16), c_white, 1);
    gpu_set_tex_filter(false);
};

// the floor
global.mp_b_floor = function()
{
    if (mp_b == undefined || mp_b.kind == 100)
    {
        exit;
    }
    if (global.mp_side)
    {
        mp_side_floor();
        exit;
    }
    var _w = mp_b.w / 2;
    var _h = mp_b.h / 2;
    var _x = mp_ax;
    var _y = mp_ay;
    draw_rectangle_color(_x - 1500, _y - 1100, _x + 1500, _y + 1100, c_black, c_black, c_black, c_black, false);
    {
        var _r = merge_color(#1E0204, #460408, 0.5 + (0.5 * sin(mp_b.clock * 2)));
        draw_rectangle_color(_x - _w, _y - _h, _x + _w, _y + _h, _r, _r, #0A0204, #0A0204, false);
        for (var i = 1; i < 12; i++)
        {
            var _lx = (_x - _w) + ((i * _w * 2) / 12);
            draw_line_width_color(_lx, _y - _h, _lx, _y + _h, 1.5, #5A0A10, #280408);
        }
        for (var i = 1; i < 8; i++)
        {
            var _ly = (_y - _h) + ((i * _h * 2) / 8);
            draw_line_width_color(_x - _w, _ly, _x + _w, _ly, 1.5, #460A10, #460A10);
        }
        draw_rectangle_color(_x - _w, _y - _h, _x + _w, _y + _h, c_red, c_red, c_red, c_red, true);
    }
};

global.mp_b_draw = function()
{
    if (mp_b == undefined)
    {
        exit;
    }
    if (mp_b.kind == 100)
    {
        mp_e_draw();
        exit;
    }
    if (global.mp_side)
    {
        mp_side_draw();
        exit;
    }
    var _b = mp_b;
    gpu_set_tex_filter(true);
    var _hurt = merge_color(c_white, #FF5050, clamp(_b.hurt, 0, 1) * 0.7);
    var _die = max(0, _b.over);
    var _j = (_b.st == 1 && _b.kind == 100) ? 5 : ((_die > 0) ? 7 : (_b.hurt * 2));
    var _x = _b.rx + random_range(-_j, _j);
    var _y = _b.ry + random_range(-_j, _j);
    var _left = clamp(1 - ((_die - 1.6) / 1.2), 0, 1);
    draw_set_alpha(0.45);
    draw_ellipse_color(_b.rx - 48, _b.ry + 26, _b.rx + 48, _b.ry + 52, c_black, c_black, false);
    draw_set_alpha(1);
    if (_b.kind == 100)
    {
        if (_b.st == 3)
        {
            // it lands here
            global.ink_ring(_b.rx, _b.ry, 50, 4, 255, 1.4, 5);
        }
        draw_circle_color(_x, _y - (_b.rz * 330), 95 + (10 * sin(_b.clock * 9)), #780000, c_black, false);
        var _s = (0.36 + (_b.rz * 0.12)) * (1 + (0.05 * sin(_b.clock * 11))) * _left;
        draw_sprite_ext(spr_mp_evil, 0, _x, _y - (_b.rz * 330), _s, _s, _die * 200, _hurt, 1);
    }
    gpu_set_tex_filter(false);
    for (var i = 0; i < array_length(mp_bp); i++)
    {
        var _p = mp_bp[i];
        var _age = _b.clock - _p.born;
        if (_age < -_p.warn)
        {
            continue;
        }
        var _at = mp_shot_at(_p, _age);
        var _px = _at[0];
        var _py = _at[1];
        switch (_p.k)
        {
            case 0:
                draw_circle_color(_px, _py, _p.r + 5, #FF1414, #500000, false);
                draw_circle_color(_px, _py, _p.r, c_black, c_black, false);
                break;
        }
    }
    draw_set_color(c_white);
};

mp_b_hud = function(arg0, arg1)
{
    if (mp_scare > 0)
    {
        draw_set_alpha(min(1, mp_scare * 4));
        draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, #640000, #640000, c_black, c_black, false);
        var _s = 4.2 + ((0.55 - mp_scare) * 3);
        gpu_set_tex_filter(true);
        mp_es_draw((arg0 / 2) + random_range(-14, 14), (arg1 / 2) + random_range(-14, 14), _s, 270, 1, 1);
        gpu_set_tex_filter(false);
        draw_set_alpha(1);
    }
    if (mp_flip_time > 0)
    {
        draw_set_halign(fa_center);
        menu_text(arg0 / 2, arg1 * 0.3, (mp_flip_time > 3) ? "UR CONTROLS ARE ABOUT TO FLIP" : "UR CONTROLS ARE BACKWARDS", 40, 3984895);
    }
    if (mp_b == undefined)
    {
        exit;
    }
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if (mp_b.kind == 100)
    {
        if (mp_b.clock < 6 && mp_vote == undefined)
        {
            menu_text(arg0 / 2, arg1 * 0.24, "GET EVERY AMOGU BEFORE IT GETS U", 34, 5298175);
        }
        exit;
    }
    if (mp_b.kind == 102)
    {
        mp_m_hud(arg0, arg1);
        if (mp_b.clock < 7 && mp_b.over < 0)
        {
            menu_text(arg0 / 2, arg1 * 0.3, "W OR UP: JUMP    RUN INTO HIS SIDE TO HURT HIM", 28, 5298175);
        }
        exit;
    }
    if (mp_b.kind == 101 && mp_b.clock > 0.5 && mp_b.clock < 3.1)
    {
        var _go = (mp_b.clock < 1.9) ? 0 : 1;
        var _age = mp_b.clock - ((_go == 0) ? 0.5 : 1.9);
        var _pop = 1 + (1.4 * sqr(max(0, 1 - (_age / 0.16))));
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_kd_shout, _go, arg0 / 2, arg1 * 0.36, _pop, _pop, (_go == 0) ? 0 : (3 * sin(_age * 40) * max(0, 1 - (_age * 2))), c_white, clamp(((_go == 0) ? 1.4 - _age : 1.2 - _age) * 6, 0, 1));
        gpu_set_tex_filter(false);
    }
    var _w = 330;
    var _y = (mp_b.kind == 101) ? 34 : (arg1 - 46);
    var _x = (arg0 / 2) + ((mp_b.kind == 101) ? 0 : (random_range(-3, 3) * mp_b.hurt));
    var _col = (mp_b.kind == 100) ? #D21420 : #9646E6;
    draw_roundrect_color_ext(_x - _w - 5, _y - 17, _x + _w + 5, _y + 17, 10, 10, c_black, c_black, false);
    draw_roundrect_color_ext(_x - _w, _y - 12, (_x - _w) + max(8, 2 * _w * mp_b.show), _y + 12, 8, 8, _col, merge_color(_col, c_white, 0.3), false);
    menu_text(_x, _y, mp_b_name() + "   " + string(ceil((100 * mp_b.hp) / mp_b.top)) + "%", 24, 16777215);
    if (mp_b.clock < 8 && mp_b.over < 0)
    {
        menu_text(arg0 / 2, (mp_b.kind == 100) ? (_y - 44) : (arg1 * 0.6), (mp_b.kind == 100) ? "TAUNT CLOSE TO IT TO HURT IT" : global.mp_hint("HOLD RIGHT CLICK: SHOOT    W OR SPACE: JUMP, AND AGAIN ON PINK HEARTS"), 28, 5298175);
    }
    if (mp_gun_boost > 0 && global.mp_guns)
    {
        menu_text(arg0 / 2, 74, "DOUBLE DAMAGE", 24, #FF78C8);
    }
    if (mp_b.over >= 0)
    {
        var _k = 1 - power(1 - clamp(mp_b.over / 0.3, 0, 1), 3);
        if (mp_b.kind == 101)
        {
            // everything freezes, then the letters shake like in the real one
            var _w = floor(mp_b.over * 12);
            var _z = (arg0 * 0.8) / 637;
            var _jx = ((_w % 3) - 1) * 5;
            var _jy = (((_w * 2) % 5) - 2) * 3;
            gpu_set_tex_filter(true);
            draw_sprite_ext(spr_mp_ko, 0, (arg0 / 2) + _jx + 7, (arg1 * 0.45) + _jy + 8, _z, _z, 0, c_black, 0.8 * clamp((3 - mp_b.over) * 3, 0, 1));
            draw_sprite_ext(spr_mp_ko, 0, (arg0 / 2) + _jx, (arg1 * 0.45) + _jy, _z, _z, 0, c_white, clamp((3 - mp_b.over) * 3, 0, 1));
            gpu_set_tex_filter(false);
        }
    }
};

// ================= MAPS =================
global.mp_map = 0;
mp_map_spots = 0;
mp_map_names = ["THE SKELD", "MIRA HQ", "POLUS"];
// how big, where u start, amogus in round 1 and at most (same space between them on every map)
mp_map_wide = [1366, 1366 * 1.8, 1659];
mp_map_tall = [768, 768 * 1.8, 1148];
mp_map_from = [[668, 173], mp_mira_start, mp_polus_start];
mp_map_few = [80, 133, 146];
mp_map_many = [172, 286, 314];
global.mp_map_slow = [1, 1.5, 1.5];
global.mp_map_few = mp_map_few;

// runs at the start of the room, before anything counts the amogus
global.mp_map_room = function()
{
    mp_map_keep();
    if (mp_map_spots != global.mp_map)
    {
        global.amogu_spots = [];
        mp_map_spots = global.mp_map;
    }
    if (global.mp_map == 0)
    {
        exit;
    }
    mp_map_walls();
    var _some = (global.mp_map == 1) ? mp_mira_amogus : mp_polus_amogus;
    with (obj_amogu)
    {
        instance_destroy();
    }
    // they all get a random spot right after this
    for (var i = 0; i < mp_map_many[global.mp_map]; i++)
    {
        var _s = _some[i % array_length(_some)];
        var _a = instance_create_layer(_s[0], _s[1], "real", obj_amogu);
        _a.image_xscale = 0.02108963;
        _a.image_yscale = 0.018094089;
    }
    var _at = 0;
    with (obj_npcs)
    {
        var _s = _some[(_at * 23) % array_length(_some)];
        x = _s[0];
        y = _s[1];
        _at++;
    }
    with (obj_player)
    {
        x = other.mp_map_from[global.mp_map][0];
        y = other.mp_map_from[global.mp_map][1];
    }
    // the map is drawn right after the sky, smooth
    mp_map_back();
};

// lamps, vents and all the small things on the map
global.mp_map_fx = function(arg0)
{
    if (global.mp_map == 0)
    {
        if (global.mp_zoom != 1)
        {
            arg0.lamps = mp_grow(arg0.lamps, 3);
            arg0.engines = mp_grow(arg0.engines, 3);
            arg0.panels = mp_grow(arg0.panels, 3);
            arg0.vents = mp_grow(arg0.vents, 2);
            arg0.fog = mp_grow(arg0.fog, 3);
        }
        exit;
    }
    var _polus = global.mp_map == 2;
    var _lamps = mp_grow(_polus ? mp_polus_lamps : mp_mira_lamps, 3);
    var _panels = mp_grow(_polus ? mp_polus_panels : mp_mira_panels, 3);
    var _vents = mp_grow(_polus ? mp_polus_vents : mp_mira_vents, 2);
    var _fx = (mp_map_wide[global.mp_map] / 1366) * global.mp_zoom;
    var _fy = (mp_map_tall[global.mp_map] / 768) * global.mp_zoom;
    with (arg0)
    {
        // dark blue like skeld, so the walls throw real shadows
        ambient = 7355962;
        room_names = _polus ? other.mp_polus_rooms : other.mp_mira_rooms;
        lamps = [];
        // same kind of colors as the skeld lamps, one per room. weaker, because the floors here are white
        var _cols = [ #8C96AA, #A55F2D, #3C96AA, #A58C32, #96876E, #2D7D50, #3C82AA, #96785A, #46965A, #32A078, #96876E, #6E8C5A, #A56E46, #A0505A, #7D7864, #5A6478, #3C5AA0, #3C5AA0, #3C5AA0, #7D7864, #468C50, #78504B, #4B5A73];
        for (var i = 0; i < array_length(_lamps); i++)
        {
            var _l = _lamps[i];
            var _q = _polus ? _l[3] : _cols[i % array_length(_cols)];
            var _r = color_get_red(_q);
            var _g = color_get_green(_q);
            var _b = color_get_blue(_q);
            var _mid = (_r + _g + _b) / 3;
            lamps[i] = [_l[0], _l[1], _l[2] * 1.15, make_color_rgb(clamp((_mid + ((_r - _mid) * 1.45)) * 0.85, 0, 255), clamp((_mid + ((_g - _mid) * 1.45)) * 0.85, 0, 255), clamp((_mid + ((_b - _mid) * 1.45)) * 0.85, 0, 255)), _l[4]];
        }
        engines = [[-4000, -4000, 0.1]];
        for (var i = 0; i < array_length(fog); i++)
        {
            fog[i] = [fog[i][0] * _fx, fog[i][1] * _fy, fog[i][2] * _fx, fog[i][3]];
        }
        panels = _panels;
        vents = _vents;
    }
};

global.mp_map_vents = function(arg0)
{
    if (global.mp_map == 0)
    {
        if (global.mp_zoom != 1)
        {
            arg0.floors[10] = [1024 * global.mp_zoom, 165 * global.mp_zoom];
            arg0.floors[14] = [868 * global.mp_zoom, 646 * global.mp_zoom];
        }
        exit;
    }
    with (arg0)
    {
        names = (global.mp_map == 2) ? other.mp_polus_names : other.mp_mira_names;
        floors = [];
        for (var i = 0; i < array_length(spots); i++)
        {
            floors[i] = [spots[i][0], spots[i][1] - 6];
        }
    }
};

// mira floats in space too. drawn right after the stars
global.mp_mira_draw = function()
{
    if (global.mp_map == 0)
    {
        exit;
    }
    gpu_set_tex_filter(true);
    draw_sprite_stretched((global.mp_map == 2) ? spr_mp_polus : spr_mp_mira, 0, 0, 0, mp_map_wide[global.mp_map] * global.mp_zoom, mp_map_tall[global.mp_map] * global.mp_zoom);
    mp_dc_draw();
    gpu_set_tex_filter(false);
};

// mira is bigger than the skeld, so the room has to be too. runs right before going there

// every spot u can walk to with room to spare. the normal one also finds closed off corners
global.mp_mira_find = function()
{
    var _size = 8;
    var _wide = ceil(room_width / _size);
    var _tall = ceil(room_height / _size);
    var _seen = array_create(_wide * _tall, false);
    var _from = mp_map_from[global.mp_map];
    var _todo = [[round((_from[0] * global.mp_zoom) / _size), round((_from[1] * global.mp_zoom) / _size)]];
    global.amogu_spots = [];
    for (var _at = 0; _at < array_length(_todo); _at++)
    {
        var _cx = _todo[_at][0];
        var _cy = _todo[_at][1];
        if (_cx < 0 || _cy < 0 || _cx >= _wide || _cy >= _tall || _seen[(_cy * _wide) + _cx])
        {
            continue;
        }
        _seen[(_cy * _wide) + _cx] = true;
        var _x = _cx * _size;
        var _y = _cy * _size;
        if (collision_rectangle(_x - 11, _y - 3, _x + 11, _y + 15, obj_collider, true, false) != -4)
        {
            continue;
        }
        array_push(_todo, [_cx + 1, _cy], [_cx - 1, _cy], [_cx, _cy + 1], [_cx, _cy - 1]);
        array_push(global.amogu_spots, [_x, _y]);
    }
};
global.mp_map_size = function()
{
    // a new run always starts at the normal size
    if (global.mp_zoom != 1)
    {
        global.amogu_spots = [];
    }
    global.mp_zoom = 1;
    room_set_width(Skeld, ceil(mp_map_wide[global.mp_map]));
    room_set_height(Skeld, ceil(mp_map_tall[global.mp_map]));
};

// ---- the screen where u pick one ----
mp_maps = undefined;
mp_solo = false;
mp_solo_cards = true;
mp_maps_open = function(arg0)
{
    mp_maps = 
    {
        solo: arg0,
        pick: global.mp_map,
        time: 0,
        zoom: [0, 0, 0]
    };
    if (arg0)
    {
        mode = "mp";
        warp = 0.5;
    }
};

mp_maps_solo = function()
{
    mp_maps_open(true);
};

mp_maps_go = function()
{
    var _solo = mp_maps.solo;
    global.mp_map = mp_maps.pick;
    mp_maps = undefined;
    blip(snd_sword, 1.2);
    if (!_solo)
    {
        mp_start();
        exit;
    }
    mp_stop_listen();
    if (!mp_solo_cards)
    {
        // the game how it was before the mod, just on this map
        mode = "main";
        start_wipe("play");
        blip(snd_dash, 0.7);
        warp = 1;
        exit;
    }
    mp_close();
    mp_solo = true;
    mp_host = true;
    mp_me = 0;
    mp_mode = global.lunatic ? 2 : (global.baby_mode ? 0 : 1);
    var _p = mp_new(0, -1);
    _p.ok = true;
    mp_dress(_p, mp_name, global.skin_color, save_drawing, mp_my_body(), mp_hat, mp_tint);
    _p.look = mp_my_look;
    mp_list = [_p];
    mp_ch_open(true);
};

mp_maps_box = function(arg0, arg1, arg2)
{
    return [arg1 * (0.18 + (arg0 * 0.32)), arg2 * 0.45, arg1 * 0.143, arg1 * 0.1];
};

mp_maps_update = function(arg0)
{
    var _m = mp_maps;
    _m.time += arg0;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _old = _m.pick;
    var _click = false;
    for (var i = 0; i < 3; i++)
    {
        var _b = mp_maps_box(i, _gw, _gh);
        if (abs(_mx - _b[0]) < _b[2] && abs(_my - _b[1]) < _b[3])
        {
            if (_mx != mp_mx || _my != mp_my)
            {
                _m.pick = i;
            }
            _click = _click || (global.click(1) && _m.time > 0.25);
            if (global.click(1))
            {
                _m.pick = i;
            }
        }
        _m.zoom[i] = lerp(_m.zoom[i], (_m.pick == i) ? 1 : 0, 0.2);
    }
    mp_mx = _mx;
    mp_my = _my;
    if (global.tap(37) || global.tap(39))
    {
        _m.pick = (_m.pick + (global.tap(39) ? 1 : 2)) % 3;
    }
    if (_m.pick != _old)
    {
        blip(snd_menuclick, 1);
    }
    if (_m.solo && (keyboard_check_pressed(ord("C")) || (global.click(1) && abs(_my - (_gh * 0.87)) < 22 && abs(_mx - ((_gw / 2) - 190)) < 330)))
    {
        mp_solo_cards = !mp_solo_cards;
        blip(snd_menuclick, mp_solo_cards ? 1.4 : 0.8);
    }
    if (_m.solo && _m.time > 0.25 && (keyboard_check_pressed(ord("R")) || (global.click(1) && abs(_my - (_gh * 0.87)) < 22 && abs(_mx - ((_gw / 2) + 350)) < 190)))
    {
        mp_rule_solo();
        exit;
    }
    if (global.tap(27))
    {
        var _solo = _m.solo;
        mp_maps = undefined;
        blip(snd_close, 1.1);
        if (_solo)
        {
            mode = "main";
            go_page("main", 0);
            warp = 0.4;
        }
        exit;
    }
    if (_click || (global.tap(13) && _m.time > 0.25))
    {
        mp_maps_go();
    }
};

mp_maps_draw = function(arg0, arg1)
{
    var _m = mp_maps;
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, #14122A, #14122A, #2A1440, #2A1440, false);
    draw_set_font(fnt_pink);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    menu_text(arg0 / 2, arg1 * 0.085, "WHERE DO U WANNA PLAY", 60, 16777215);
    var _info = ["the normal one", "the big one", "the snowy one"];
    for (var i = 0; i < 3; i++)
    {
        var _b = mp_maps_box(i, arg0, arg1);
        var _z = 1 + (_m.zoom[i] * 0.07);
        var _hw = _b[2] * _z;
        var _hh = _b[3] * _z;
        var _x = lerp((i == 0) ? -500 : ((i == 1) ? _b[0] : (arg0 + 500)), _b[0], 1 - power(1 - clamp(_m.time / 0.3, 0, 1), 3));
        var _on = _m.pick == i;
        slab(_x - _hw - 12, _b[1] - _hh - 12, _x + _hw + 12, _b[1] + _hh + 76, 10, _on ? 11813400 : 2624528, _on ? 11813400 : 2624528);
        draw_rectangle_color(_x - _hw, _b[1] - _hh, _x + _hw, _b[1] + _hh, #0A0A1E, #0A0A1E, #0A0A1E, #0A0A1E, false);
        var _spr = [spr_skeld, spr_mp_mira, spr_mp_polus];
        var _fit = min((_hw * 2) / mp_map_wide[i], (_hh * 2) / mp_map_tall[i]);
        gpu_set_tex_filter(i > 0);
        draw_sprite_stretched_ext(_spr[i], 0, _x - (mp_map_wide[i] * _fit * 0.5), _b[1] - (mp_map_tall[i] * _fit * 0.5), mp_map_wide[i] * _fit, mp_map_tall[i] * _fit, _on ? c_white : #9696A0, 1);
        gpu_set_tex_filter(false);
        menu_text(_x, _b[1] + _hh + 24, mp_map_names[i], _on ? 42 : 36, _on ? 16777215 : 11179670);
        menu_text(_x, _b[1] + _hh + 56, _info[i], 20, 5298175);
    }
    if (_m.solo)
    {
        slab((arg0 / 2) - 520, (arg1 * 0.87) - 22, (arg0 / 2) + 140, (arg1 * 0.87) + 22, 10, mp_solo_cards ? 5206060 : 2624528, mp_solo_cards ? 5206060 : 2624528);
        menu_text((arg0 / 2) - 190, arg1 * 0.87, "C: CARDS, CURSES AND NEW BOSSES " + (mp_solo_cards ? "ON" : "OFF"), 28, 16777215);
        var _ch = mp_solo_cards && !mp_opt_same(mp_opt_solo);
        slab((arg0 / 2) + 160, (arg1 * 0.87) - 22, (arg0 / 2) + 540, (arg1 * 0.87) + 22, 10, _ch ? 5206060 : 2624528, _ch ? 5206060 : 2624528);
        menu_text((arg0 / 2) + 350, arg1 * 0.87, global.mp_pad_on ? (_ch ? "Y: RULES CHANGED" : "Y: GAME RULES") : (_ch ? "R: RULES CHANGED" : "R: GAME RULES"), 28, 16777215);
        menu_text(arg0 / 2, arg1 * 0.92, mp_solo_cards ? "it goes on forever, like multiplayer" : "the original game, it ends at the knight", 20, 14141640);
    }
    menu_text(arg0 / 2, arg1 - 26, global.mp_hint("ARROWS OR MOUSE: PICK   ENTER: PLAY   ESC: BACK"), 20, 14997463);
    draw_set_halign(fa_left);
};

mp_press_before = press_item;
press_item = function(arg0)
{
    if (arg0 == "PLAY" && mode == "main" && !save_bad && !kick_on)
    {
        blip(snd_sword, 1.2);
        press_time = 0;
        start_swipe("MAPS", mp_maps_solo);
        exit;
    }
    mp_press_before(arg0);
};

mp_extra_reset = function()
{
    mp_b_clean();
    mp_intro = undefined;
    mp_sp_bag = [];
    global.mp_sp = -1;
    global.mp_flip = 1;
    mp_unpause = 0;
    mp_cold = 0;
    mp_wind = 0;
    mp_wob = 0;
    mp_nap = 0;
    mp_napped = false;
    mp_pack = 0;
    global.mp_combo_long = 1.6;
    global.mp_often = 1;
    mp_flip_time = 0;
    mp_flip_wait = 14;
    mp_dash_wait = 0;
    mp_juice = 0;
    mp_hp_old = 3;
    mp_shooting = false;
    mp_trail_reset();
};
