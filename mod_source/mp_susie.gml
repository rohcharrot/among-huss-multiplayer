// ================= SUSIE: TP, AXE AND RUDE BUSTER =================
// like in deltarune: almost getting hit gives tp, and rude buster costs tp
// press the ability key: she swings her axe right away. keep holding it: rude buster
mp_charge_top = 1.5;
mp_charge_min = 0.6;
mp_tp_cost = 75;
mp_tp = 75;
mp_tp_show = 75;
mp_tp_was = 75;
mp_tp_key = "";
mp_tp_off = 0;
mp_su_hold = 0;
mp_su_told = false;
mp_su_wait = 0;
mp_su_sw = 0;
mp_su_side = 1;
mp_su_gap = 0;
mp_su_walk = 99;
mp_su_px = 0;
mp_su_py = 0;
mp_su_parry = 0;
mp_su_flash = 0;
mp_su_ready = 0;
mp_su_fly = [];
mp_su_eat = [];
mp_su_txt = [];
// 0, 1 and 6 are everybodys own, the host has the others
mp_su_types = [obj_flowery, obj_mp_husk, obj_tinkywinky, obj_yharon, obj_eyeofcthulu, obj_eyeofcthuluMAD, obj_mp_ron, obj_mp_mod0, obj_mp_mod1, obj_mp_mod2, obj_mp_mod3, obj_mp_mod4, obj_mp_mod5, obj_mp_mod6, obj_mp_mod7];
mp_su_own = function(arg0)
{
    return arg0 < 2 || arg0 >= 6;
};

mp_su_reset = function()
{
    mp_tp = mp_tp_cost;
    mp_tp_show = mp_tp;
    mp_tp_was = mp_tp;
    mp_tp_off = 0;
    mp_su_hold = 0;
    mp_su_wait = 0;
    mp_su_sw = 0;
    mp_su_gap = 0;
    mp_su_walk = 99;
    mp_su_parry = 0;
    mp_su_flash = 0;
    mp_su_fly = [];
    mp_su_eat = [];
    mp_su_txt = [];
};
mp_su_oldreset = mp_chars_reset;
mp_chars_reset = function()
{
    mp_su_oldreset();
    mp_su_reset();
};

mp_su_can = function()
{
    return mp_ab_ok() && mp_who() == 2 && mp_vote == undefined && mp_intro == undefined && instance_exists(obj_player) && !obj_player.in_vent && !obj_player.cutscene_frozen && obj_player.player_health > 0;
};

mp_su_say = function(arg0, arg1, arg2, arg3)
{
    if (array_length(mp_su_txt) < 10)
    {
        array_push(mp_su_txt, [arg0, arg1, 0.9, arg2, arg3]);
    }
};

// how long it stuns. arg0 is the charge, 40 to 100
mp_charge_stun = function(arg0)
{
    return lerp(4, 8, clamp((arg0 - 40) / 60, 0, 1));
};

// after waking up they cant be stunned for twice as long
global.mp_stunnable = function(arg0)
{
    return !global.mp_stunned(arg0) && (!variable_instance_exists(arg0, "mp_im") || arg0.mp_im <= 0);
};
mp_su_oldstun = mp_stun;
mp_stun = function(arg0, arg1)
{
    mp_su_oldstun(arg0, arg1);
    arg0.mp_im = arg1 * 3;
    arg0.mp_wk = false;
};

// ---- tp ----
mp_tp_add = function(arg0)
{
    if (!mp_su_can() || mp_tp_off > 0 || mp_tp >= 100)
    {
        return false;
    }
    var _was = mp_tp;
    mp_tp = min(100, mp_tp + (arg0 * power(1.18, mp_have[3]) * power(0.83, mp_have[17])));
    if (_was < mp_tp_cost && mp_tp >= mp_tp_cost)
    {
        mp_su_ready = 1;
        blip(snd_ding, 1.15);
    }
    return true;
};

mp_su_wow = function(arg0)
{
    if (!mp_tp_add(arg0))
    {
        return false;
    }
    mp_su_flash = 1;
    audio_sound_pitch(audio_play_sound(snd_parry, 1, false, 0.35), 1.9);
    mp_su_say(obj_player.x, obj_player.y - 34, "+" + string(arg0) + " TP", #FF8C28);
    return true;
};

// something almost got her
mp_su_graze = function(arg0, arg1)
{
    if (!mp_su_can() || mp_su_gap > 0 || mp_su_walk < 60 || global.mp_field > 0 || mp_star > 0 || obj_player.damage_cooldown > 0 || obj_player.pending_hit)
    {
        exit;
    }
    if (arg0 != -4)
    {
        if (variable_instance_exists(arg0, "mp_gz") && arg0.mp_gz > 0)
        {
            exit;
        }
    }
    if (mp_su_wow(arg1))
    {
        mp_su_gap = 1;
        mp_su_walk = 0;
        if (arg0 != -4)
        {
            arg0.mp_gz = 4;
        }
    }
};
global.mp_su_hammer = function()
{
    mp_su_graze(-4, 10);
};

// how far the player is from the outside of something
mp_su_far = function(arg0)
{
    var _x = obj_player.x;
    var _y = obj_player.y + 4;
    return point_distance(_x, _y, clamp(_x, arg0.bbox_left, arg0.bbox_right), clamp(_y, arg0.bbox_top, arg0.bbox_bottom));
};

mp_su_look = function(arg0)
{
    var _p = obj_player;
    mp_su_walk = min(99, mp_su_walk + point_distance(_p.x, _p.y, mp_su_px, mp_su_py));
    mp_su_px = _p.x;
    mp_su_py = _p.y;
    for (var k = 0; k < array_length(mp_su_types); k++)
    {
        for (var i = instance_number(mp_su_types[k]) - 1; i >= 0; i--)
        {
            var _e = instance_find(mp_su_types[k], i);
            if (!variable_instance_exists(_e, "mp_gz"))
            {
                _e.mp_gz = 0;
                _e.mp_gx = _e.x;
                _e.mp_gy = _e.y;
                _e.mp_gp = false;
            }
            _e.mp_gz = max(0, _e.mp_gz - arg0);
            // clients only see them move, so look at how fast that is
            var _v = point_distance(_e.x, _e.y, _e.mp_gx, _e.mp_gy) / max(0.001, arg0);
            _e.mp_gx = _e.x;
            _e.mp_gy = _e.y;
            if (k == 0)
            {
                // his punch always follows u, so only a parry counts
                if (_e.parried && !_e.mp_gp && mp_su_can() && _e.mp_gz <= 0 && mp_su_wow(10))
                {
                    _e.mp_gz = 4;
                }
                _e.mp_gp = _e.parried;
                continue;
            }
            if (global.mp_stunned(_e))
            {
                continue;
            }
            switch (k)
            {
                case 1:
                    if (variable_instance_exists(_e, "here") && _e.here && !_e.under && point_distance(_e.x, _e.y, _p.x, _p.y) < 44)
                    {
                        mp_su_graze(_e, 4);
                    }
                    break;
                case 2:
                    if (_e.spawn_timer <= 0 && _e.rage_time < 0 && mp_su_far(_e) < 30)
                    {
                        mp_su_graze(_e, 4);
                    }
                    break;
                case 6:
                    if (variable_instance_exists(_e, "st") && _e.st == 2 && _e.t > 0.45 && point_distance(_e.x, _e.y, _p.x, _p.y) < 58)
                    {
                        mp_su_graze(_e, 10);
                    }
                    break;
                default:
                    if (_v > 170 && mp_su_far(_e) < 36)
                    {
                        mp_su_graze(_e, 10);
                    }
                    break;
            }
        }
    }
    if (mp_b != undefined && mp_b.kind == 100 && mp_b.over < 0 && point_distance(mp_b.rx, mp_b.ry, _p.x, _p.y) < 78)
    {
        if (mp_su_parry <= 0)
        {
            var _w = mp_tp;
            mp_su_graze(-4, 10);
            if (mp_tp > _w)
            {
                mp_su_parry = 4;
            }
        }
    }
    if (room == BOSS && mp_su_parry <= 0)
    {
        var _near = false;
        with (obj_bullet)
        {
            if (image_alpha > 0.7 && point_distance(x, y, _p.x, _p.y) < 32)
            {
                _near = true;
            }
        }
        with (obj_sword)
        {
            if (image_alpha > 0.7 && !waiting && collision_circle(_p.x, _p.y, 24, id, false, false) != -4)
            {
                _near = true;
            }
        }
        with (obj_star)
        {
            if (point_distance(x, y, _p.x, _p.y) < 32)
            {
                _near = true;
            }
        }
        with (obj_knight)
        {
            for (var i = 0; i < array_length(bolts); i++)
            {
                if (bolts[i].warn <= 0 && !bolts[i].hit && point_distance(bolts[i].px, bolts[i].py, _p.x, _p.y) < 36)
                {
                    _near = true;
                }
            }
        }
        if (_near)
        {
            var _w = mp_tp;
            mp_su_graze(-4, 5);
            if (mp_tp > _w)
            {
                mp_su_parry = 2;
            }
        }
    }
};

mp_su_oldparry = global.mp_parried;
global.mp_parried = function()
{
    mp_su_oldparry();
    if (room == BOSS && mp_su_can() && mp_su_parry <= 0 && mp_su_wow(6))
    {
        mp_su_parry = 3;
    }
};

mp_su_oldtook = mp_sn_took;
mp_sn_took = function(arg0)
{
    mp_su_oldtook(arg0);
    if (mp_who() == 2)
    {
        mp_tp_add(0.5);
    }
};

// ---- the axe ----
mp_su_tell = function(arg0, arg1, arg2, arg3, arg4)
{
    var _m = { t: "sw", f: arg0, k: arg1, x: round(arg2), y: round(arg3), d: round(arg4), i: mp_me };
    if (mp_host)
    {
        mp_all(_m);
    }
    else
    {
        mp_send(mp_sock, _m);
    }
};

// somebody goes flying. arg4: 1 = like a bowling ball, 2 = only a push
mp_su_launch = function(arg0, arg1, arg2, arg3, arg4, arg5)
{
    if (array_length(mp_su_fly) > 10)
    {
        exit;
    }
    array_push(mp_su_fly, { k: arg0, x: arg1, y: arg2, d: arg3, far: (arg4 == 1) ? 180 : 40, long: (arg4 == 1) ? 0.42 : 0.22, t: 0, n: (arg4 == 1) ? 2 : 0, it: arg5, big: arg4 == 1 });
    if (arg4 == 1)
    {
        var _loud = clamp(1.3 - (point_distance(obj_player.x, obj_player.y, arg1, arg2) / 420), 0, 1);
        if (_loud > 0)
        {
            audio_sound_pitch(audio_play_sound(snd_rb_stun, 1, false, _loud), 1.25);
            global.fx_shake(9 * _loud, 0.2);
        }
        with (obj_skeld_fx)
        {
            burst(arg1, arg2, 26, 16777215, 340);
        }
    }
};

// the host moves the ones that belong to everybody
mp_su_host = function(arg0, arg1, arg2, arg3, arg4)
{
    var _e = mp_su_own(arg0) ? -4 : instance_nearest(arg1, arg2, mp_su_types[arg0]);
    if (_e != -4)
    {
        if (point_distance(_e.x, _e.y, arg1, arg2) > 160)
        {
            return false;
        }
        if (arg4 == 1)
        {
            if (!global.mp_stunned(_e) || _e.mp_wk)
            {
                return false;
            }
            _e.mp_wk = true;
        }
        else
        {
            if (arg0 != 2 || global.mp_stunned(_e) || (variable_instance_exists(_e, "mp_sv") && _e.mp_sv > 0))
            {
                return false;
            }
            _e.mp_sv = 2;
        }
        mp_su_launch(arg0, _e.x, _e.y, arg3, arg4, _e);
        return true;
    }
    if (!mp_su_own(arg0))
    {
        return false;
    }
    mp_su_launch(arg0, arg1, arg2, arg3, arg4, -4);
    return true;
};

mp_su_swing = function()
{
    var _p = obj_player;
    var _dir = mp_charge_dir();
    mp_su_wait = 1.2;
    mp_su_sw = 0.36;
    mp_su_side = (lengthdir_x(1, _dir) < 0) ? -1 : 1;
    audio_sound_pitch(audio_play_sound(snd_dash, 1, false, 0.8), random_range(0.78, 0.9));
    mp_su_tell(0, 0, _p.x, _p.y, _dir);
    for (var k = 0; k < array_length(mp_su_types); k++)
    {
        for (var i = instance_number(mp_su_types[k]) - 1; i >= 0; i--)
        {
            var _e = instance_find(mp_su_types[k], i);
            if (k == 1 && (!variable_instance_exists(_e, "here") || !_e.here || _e.under))
            {
                continue;
            }
            var _d = min(point_distance(_p.x, _p.y, _e.x, _e.y), mp_su_far(_e) + 12);
            var _to = point_direction(_p.x, _p.y, _e.x, _e.y);
            if (_d > 54 || (_d > 20 && abs(angle_difference(_to, _dir)) > 55))
            {
                continue;
            }
            if (global.mp_stunned(_e))
            {
                if (_e.mp_wk)
                {
                    continue;
                }
                _e.mp_wk = true;
                mp_su_say(_e.x, _e.y - 30, "WHACK!", #FFD23C);
                if (mp_su_own(k) || mp_host)
                {
                    mp_su_launch(k, _e.x, _e.y, _dir, 1, _e);
                }
                mp_su_tell(1, k, _e.x, _e.y, _dir);
            }
            else if ((k == 1 || k == 2) && (!variable_instance_exists(_e, "mp_sv") || _e.mp_sv <= 0))
            {
                _e.mp_sv = 2;
                if (k == 1)
                {
                    _e.zlag += 0.3;
                }
                else
                {
                    if (mp_host)
                    {
                        mp_su_launch(k, _e.x, _e.y, _to, 2, _e);
                    }
                    mp_su_tell(2, k, _e.x, _e.y, _to);
                }
                audio_sound_pitch(audio_play_sound(snd_wall, 1, false, 0.7), 1.3);
                var _x = _e.x;
                var _y = _e.y;
                with (obj_skeld_fx)
                {
                    burst(_x, _y, 12, 16736210, 200);
                }
                if (!variable_instance_exists(_e, "mp_gz") || _e.mp_gz <= 0)
                {
                    if (mp_su_wow(4))
                    {
                        _e.mp_gz = 4;
                    }
                }
            }
        }
    }
    if (room == BOSS)
    {
        exit;
    }
    // she eats what was in the way
    var _got = [];
    with (obj_amogu)
    {
        if (!collected && !variable_instance_exists(id, "mp_blue"))
        {
            var _d = point_distance(x, y, _p.x, _p.y);
            if (_d <= 54 && (_d < 16 || abs(angle_difference(point_direction(_p.x, _p.y, x, y), _dir)) <= 55))
            {
                array_push(_got, [_d, id]);
            }
        }
    }
    array_sort(_got, function(arg0, arg1)
    {
        return sign(arg0[0] - arg1[0]);
    });
    for (var i = 0; i < min(2, array_length(_got)); i++)
    {
        var _it = _got[i][1];
        _it.mp_blue = true;
        array_push(mp_su_eat, { it: _it, x: _it.x, y: _it.float_origin, t: -0.05 * i });
    }
};

// ---- the key ----
mp_su_oldpower = mp_power;
mp_power = function()
{
    if (mp_who() != 2)
    {
        mp_su_oldpower();
        exit;
    }
    if (!mp_su_can() || mp_su_hold > 0)
    {
        exit;
    }
    mp_su_hold = 0.001;
    mp_su_told = false;
    if (mp_su_wait <= 0)
    {
        mp_su_swing();
    }
};

mp_charge_tick = function(arg0)
{
    global.mp_slow_me = (mp_who() == 2 && (mp_charge > 0 || mp_cast > 0.3)) ? 0.6 : 1;
    if (mp_su_hold <= 0)
    {
        mp_charge = 0;
        exit;
    }
    if (!mp_su_can())
    {
        // that doesnt cost anything
        mp_charge = 0;
        mp_su_hold = 0;
        exit;
    }
    var _dir = mp_charge_dir();
    if (global.key_down("dash"))
    {
        mp_su_hold += arg0;
        if (mp_su_hold < 0.24)
        {
            exit;
        }
        if (mp_tp < mp_tp_cost || mp_cool > 0)
        {
            if (!mp_su_told && mp_su_hold > 0.45)
            {
                mp_su_told = true;
                blip(snd_huh, 1.4);
                mp_say((mp_tp < mp_tp_cost) ? ("RUDE BUSTER NEEDS " + string(mp_tp_cost) + " TP") : "RUDE BUSTER ISNT READY YET");
            }
            exit;
        }
        if (mp_me_an != undefined)
        {
            mp_me_an.side = (lengthdir_x(1, _dir) < 0) ? -1 : 1;
        }
        if (mp_charge <= 0)
        {
            mp_charge = 0.24;
            audio_sound_pitch(audio_play_sound(snd_warning, 1, false, 0.5), 0.7);
            exit;
        }
        var _was = mp_charge;
        mp_charge = min(mp_charge_top, mp_charge + arg0);
        if (_was < mp_charge_min && mp_charge >= mp_charge_min)
        {
            blip(snd_ding, 0.9);
        }
        if (_was < mp_charge_top && mp_charge >= mp_charge_top)
        {
            audio_sound_pitch(audio_play_sound(snd_ding, 1, false), 1.3);
        }
        exit;
    }
    var _full = mp_charge;
    mp_su_hold = 0;
    mp_charge = 0;
    if (_full < mp_charge_min)
    {
        // it was only the axe
        exit;
    }
    var _c = round((_full / mp_charge_top) * 100);
    mp_cast = 0.6;
    mp_tp = max(0, mp_tp - mp_tp_cost);
    mp_cool_go(12);
    mp_tp_off = (mp_have[39] > 0) ? 2.5 : 0;
    if (mp_have[22] > 0)
    {
        global.mp_field_go(obj_player, 1.2);
    }
    var _x = obj_player.x;
    var _y = obj_player.y - 4;
    mp_rb_fire(_x, _y, _dir, mp_me, _c);
    global.fx_shake(6, 0.2);
    var _m = { t: "rb", x: round(_x), y: round(_y), d: round(_dir), c: _c, i: mp_me };
    if (mp_host)
    {
        mp_all(_m);
    }
    else
    {
        mp_send(mp_sock, _m);
    }
};

// ---- every frame ----
mp_su_bump = function(arg0, arg1, arg2)
{
    // who does it roll into
    for (var k = 0; k < array_length(mp_su_types) && arg0.n > 0; k++)
    {
        if (!mp_su_own(k) && global.mp_client)
        {
            continue;
        }
        for (var i = instance_number(mp_su_types[k]) - 1; i >= 0 && arg0.n > 0; i--)
        {
            var _e = instance_find(mp_su_types[k], i);
            if (_e == arg0.it || !global.mp_stunnable(_e) || (k == 1 && (!variable_instance_exists(_e, "here") || !_e.here)))
            {
                continue;
            }
            if (point_distance(_e.x, _e.y, arg1, arg2) > 40)
            {
                continue;
            }
            arg0.n--;
            mp_stun(_e, 4);
            mp_su_say(_e.x, _e.y - 30, "STRIKE!", #FFD23C);
            if (!mp_su_own(k))
            {
                mp_all({ t: "sn", k: k, x: round(_e.x), y: round(_e.y), z: 40 });
            }
        }
    }
};

mp_su_tick = function(arg0)
{
    mp_su_wait = max(0, mp_su_wait - arg0);
    mp_su_sw = max(0, mp_su_sw - arg0);
    mp_su_gap = max(0, mp_su_gap - arg0);
    mp_su_parry = max(0, mp_su_parry - arg0);
    mp_tp_off = max(0, mp_tp_off - arg0);
    mp_su_flash = max(0, mp_su_flash - (arg0 * 3));
    mp_su_ready = max(0, mp_su_ready - (arg0 * 1.6));
    // the bar slides, and the part that went away stays red for a moment
    mp_tp_show = lerp(mp_tp_show, mp_tp, 1 - power(0.0005, arg0));
    mp_tp_was = (mp_tp_was < mp_tp_show) ? mp_tp_show : max(mp_tp_show, mp_tp_was - (arg0 * 70));
    if (mp_me_an != undefined)
    {
        mp_me_an.sw = mp_su_sw;
        if (mp_su_sw > 0)
        {
            mp_me_an.side = mp_su_side;
        }
        mp_me_an.ch = mp_charge > 0;
    }
    with (obj_mp_remote)
    {
        if (variable_instance_exists(id, "mp_an") && variable_struct_exists(mp_an, "sw"))
        {
            mp_an.sw = max(0, mp_an.sw - arg0);
        }
    }
    for (var k = 0; k < array_length(mp_su_types); k++)
    {
        with (mp_su_types[k])
        {
            if (variable_instance_exists(id, "mp_im"))
            {
                mp_im = max(0, mp_im - arg0);
            }
            if (variable_instance_exists(id, "mp_sv"))
            {
                mp_sv = max(0, mp_sv - arg0);
            }
        }
    }
    for (var i = array_length(mp_su_txt) - 1; i >= 0; i--)
    {
        mp_su_txt[i][2] -= arg0;
        if (mp_su_txt[i][2] <= 0)
        {
            array_delete(mp_su_txt, i, 1);
        }
    }
    for (var i = array_length(mp_su_fly) - 1; i >= 0; i--)
    {
        var _f = mp_su_fly[i];
        _f.t += arg0;
        var _k = clamp(_f.t / _f.long, 0, 1);
        var _far = _f.far * (1 - power(1 - _k, 3));
        var _x = clamp(_f.x + lengthdir_x(_far, _f.d), 20, room_width - 20);
        var _y = clamp(_f.y + lengthdir_y(_far, _f.d), 20, room_height - 20);
        if (_f.it != -4 && instance_exists(_f.it))
        {
            variable_instance_set(_f.it, "x", _x);
            variable_instance_set(_f.it, "y", _y);
        }
        if (_f.n > 0)
        {
            mp_su_bump(_f, _x, _y);
        }
        if (_k >= 1)
        {
            array_delete(mp_su_fly, i, 1);
        }
    }
    for (var i = array_length(mp_su_eat) - 1; i >= 0; i--)
    {
        var _b = mp_su_eat[i];
        _b.t += arg0;
        if (!instance_exists(_b.it) || _b.it.collected)
        {
            array_delete(mp_su_eat, i, 1);
            continue;
        }
        if (global.mp_down || obj_player.in_vent || _b.t > 2)
        {
            variable_instance_set(_b.it, "x", _b.x);
            _b.it.float_origin = _b.y;
            array_delete(mp_su_eat, i, 1);
            continue;
        }
        var _k = sqr(clamp((_b.t - 0.06) / 0.22, 0, 1));
        _b.it.x = lerp(_b.x, obj_player.x, _k);
        _b.it.float_origin = lerp(_b.y, obj_player.y, _k);
    }
    if (mp_who() != 2)
    {
        exit;
    }
    // a new round or boss always starts with one ready
    var _key = string(mp_round) + "/" + string(room) + "/" + string(global.mp_arena) + "/" + ((mp_b == undefined) ? "" : string(mp_b.kind));
    if (_key != mp_tp_key)
    {
        if (mp_tp_key != "")
        {
            mp_tp = mp_tp_cost;
            mp_cool = 0;
        }
        mp_tp_key = _key;
    }
    if (instance_exists(obj_player))
    {
        mp_su_look(arg0);
    }
    // it went through somebody who just woke up
    for (var i = 0; i < array_length(mp_rb); i++)
    {
        var _s = mp_rb[i];
        if (!_s.mine || variable_struct_exists(_s, "no"))
        {
            continue;
        }
        for (var k = 0; k < array_length(mp_su_types); k++)
        {
            with (mp_su_types[k])
            {
                if (!global.mp_stunned(id) && !global.mp_stunnable(id) && point_distance(x, y, _s.x, _s.y) < 46)
                {
                    _s.no = true;
                    other.mp_su_say(x, y - 30, "RESIST", #BEBEBE);
                }
            }
        }
    }
};
mp_su_oldtick = mp_ab_tick;
mp_ab_tick = function(arg0)
{
    mp_su_oldtick(arg0);
    mp_su_tick(arg0);
};

// ---- online ----
mp_su_anim = function(arg0, arg1)
{
    with (obj_mp_remote)
    {
        if (pid == arg0 && variable_instance_exists(id, "mp_an"))
        {
            mp_an.sw = 0.36;
            mp_an.side = (lengthdir_x(1, arg1) < 0) ? -1 : 1;
        }
    }
};
mp_su_read = function(arg0, arg1)
{
    return { t: "sw", f: floor(mp_num(arg0.f, 0, 0, 2)), k: floor(mp_num(arg0.k, 0, 0, 14)), x: mp_num(arg0.x, 0, -500, 9000), y: mp_num(arg0.y, 0, -500, 9000), d: mp_num(arg0.d, 0, 0, 360), i: arg1 };
};
mp_su_fromc = mp_from_client;
mp_from_client = function(arg0, arg1)
{
    if (is_struct(arg1) && variable_struct_exists(arg1, "t") && arg1.t == "sw")
    {
        if (arg0.ok && global.mp_on && arg0.who == 2 && (arg0.flags & 2) == 0 && instance_exists(obj_player))
        {
            arg0.heard = current_time;
            var _m = mp_su_read(arg1, arg0.pid);
            if (_m.f == 0)
            {
                mp_su_anim(_m.i, _m.d);
                mp_all(_m);
            }
            else if (mp_su_host(_m.k, _m.x, _m.y, _m.d, _m.f))
            {
                mp_all(_m);
            }
        }
        exit;
    }
    mp_su_fromc(arg0, arg1);
};
mp_su_fromh = mp_from_host;
mp_from_host = function(arg0)
{
    if (is_struct(arg0) && variable_struct_exists(arg0, "t") && arg0.t == "sw")
    {
        if (global.mp_on && instance_exists(obj_player))
        {
            var _m = mp_su_read(arg0, arg0.i);
            if (_m.f == 0)
            {
                if (_m.i != mp_me)
                {
                    mp_su_anim(_m.i, _m.d);
                }
            }
            else if (_m.f == 1 && (_m.i != mp_me || !mp_su_own(_m.k)))
            {
                // the host moves them, here it only rolls into our own ones
                mp_su_launch(_m.k, _m.x, _m.y, _m.d, 1, -4);
            }
        }
        exit;
    }
    mp_su_fromh(arg0);
};

// ---- how it looks ----
mp_su_olddraw = mp_char_draw;
mp_char_draw = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9)
{
    if (arg0 == 2)
    {
        var _sw = variable_struct_exists(arg1, "sw") ? arg1.sw : 0;
        var _ch = variable_struct_exists(arg1, "ch") && arg1.ch;
        if (_sw > 0 || _ch)
        {
            var _filter = gpu_get_tex_filter();
            gpu_set_tex_filter(false);
            var _z = 0.8 * arg9;
            if (_sw > 0)
            {
                var _at = 0.36 - _sw;
                var _n = (_at < 0.07) ? 0 : ((_at < 0.15) ? 1 : ((_at < 0.26) ? 2 : 3));
                mp_spr(mp_cl, 2, spr_mp_susieaxe, _n, arg2, arg3 + 12, _z * arg1.side, _z * mp_char_ys, 0, arg5, arg4);
            }
            else
            {
                mp_spr(mp_cl, 2, spr_mp_susiehold, floor(current_time / 90) % 4, arg2, arg3 + 12, _z * arg1.side, _z * mp_char_ys, 0, arg5, arg4);
            }
            gpu_set_tex_filter(_filter);
            exit;
        }
    }
    mp_su_olddraw(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9);
};

mp_su_oldworld = mp_ab_world;
mp_ab_world = function()
{
    for (var i = 0; i < array_length(mp_su_fly); i++)
    {
        var _f = mp_su_fly[i];
        if (!_f.big)
        {
            continue;
        }
        var _k = clamp(_f.t / _f.long, 0, 1);
        var _far = _f.far * (1 - power(1 - _k, 3));
        for (var j = 1; j < 5; j++)
        {
            var _d = max(0, _far - (j * 16));
            draw_set_alpha((1 - _k) * (0.5 - (j * 0.1)));
            draw_circle_color(_f.x + lengthdir_x(_d, _f.d), _f.y + lengthdir_y(_d, _f.d), 17 - (j * 3), c_white, #FF8C28, false);
        }
        draw_set_alpha(1);
    }
    if (mp_su_flash > 0 && mp_who() == 2 && instance_exists(obj_player))
    {
        global.ink_ring(obj_player.x, obj_player.y - 4, 16 + ((1 - mp_su_flash) * 18), 3 * mp_su_flash, c_white, 1.2 * mp_su_flash, 3);
    }
    mp_su_oldworld();
    if (array_length(mp_su_txt) == 0)
    {
        exit;
    }
    draw_set_font(fnt_pink);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _t = 12 / string_height("A");
    for (var i = 0; i < array_length(mp_su_txt); i++)
    {
        var _m = mp_su_txt[i];
        var _y = _m[1] - (sin(min(1, (0.9 - _m[2]) * 3) * pi * 0.5) * 12);
        var _a = min(1, _m[2] * 4);
        draw_text_transformed_color(_m[0] + 1, _y + 1, _m[3], _t, _t, 0, c_black, c_black, c_black, c_black, _a);
        draw_text_transformed_color(_m[0], _y, _m[3], _t, _t, 0, _m[4], _m[4], _m[4], _m[4], _a);
    }
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(-1);
};

// the tp bar from deltarune
mp_tp_part = function(arg0, arg1, arg2, arg3, arg4, arg5)
{
    // only from arg3 to arg4 percent, from the bottom
    var _top = round(5 + ((1 - (arg4 / 100)) * 187));
    var _bot = round(5 + ((1 - (arg3 / 100)) * 187));
    if (_bot > _top)
    {
        draw_sprite_part_ext(spr_mp_tpbar, arg0, 0, _top, 25, _bot - _top, arg1, arg2 + (_top * arg5), arg5, arg5, c_white, 1);
    }
};
mp_su_oldhud = mp_ab_hud;
mp_ab_hud = function(arg0, arg1)
{
    mp_su_oldhud(arg0, arg1);
    if (mp_who() != 2 || !mp_ab_ok() || mp_vote != undefined || mp_intro != undefined || !instance_exists(obj_player))
    {
        exit;
    }
    var _show = 1;
    var _y = arg1 - 74;
    if (room == Skeld)
    {
        with (obj_amogu_ui)
        {
            _show = hud_show;
        }
        _y = (arg1 - 157) + ((1 - _show) * 260);
    }
    if (_show < 0.02)
    {
        exit;
    }
    var _z = 0.72;
    var _x = ((room == BOSS) ? (arg0 - 120) : (arg0 / 2)) - 96;
    _y = (_y + 56) - (196 * _z);
    var _was = gpu_get_tex_filter();
    gpu_set_tex_filter(false);
    draw_sprite_ext(spr_mp_tpbar, 0, _x, _y, _z, _z, 0, c_white, 1);
    mp_tp_part(2, _x, _y, mp_tp_show, mp_tp_was, _z);
    mp_tp_part(1, _x, _y, 0, mp_tp_show, _z);
    if (mp_su_flash > 0 || mp_su_ready > 0)
    {
        gpu_set_blendmode(bm_add);
        draw_set_alpha(1);
        var _a = max(mp_su_flash, mp_su_ready) * 0.6;
        draw_sprite_part_ext(spr_mp_tpbar, 3, 0, 5 + round((1 - (mp_tp_show / 100)) * 187), 25, max(1, round(mp_tp_show * 1.87)), _x, _y + ((5 + round((1 - (mp_tp_show / 100)) * 187)) * _z), _z, _z, c_white, _a);
        gpu_set_blendmode(bm_normal);
    }
    // from here on there is enough for a rude buster
    var _ly = _y + ((5 + ((1 - (mp_tp_cost / 100)) * 187)) * _z);
    draw_rectangle_color(_x + 2, _ly - 1, _x + (22 * _z), _ly + 1, c_white, c_white, c_white, c_white, false);
    draw_sprite_ext(spr_mp_tpword, 0, _x - 34, _y + 26, 1.2, 1.2, 0, c_white, 1);
    gpu_set_tex_filter(_was);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    menu_text(_x - 21, _y + 94, (mp_tp >= 100) ? "MAX" : (string(floor(mp_tp)) + "%"), (mp_tp >= 100) ? 18 : 20, (mp_tp >= mp_tp_cost) ? 65535 : 16777215);
    draw_set_halign(fa_left);
};
