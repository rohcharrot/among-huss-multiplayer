// ================= CHARACTERS =================
// 0 is ur own crewmate. everybody can be one, but there is only 1 of each of the others
mp_char_names = ["CREWMATE", "LUIGI", "SUSIE", "SANS", "NOOB"];
mp_char_tints = [ #5AC8FF, #5AE650, #D25AFF, #5A96FF, #F0D21E];
mp_char_power = ["DASH", "SUPER STAR", "RUDE BUSTER", "BLUE MAGIC", "KART"];
mp_char_info = [["ur own character.", "SPACE: dash"], ["SPACE: a super star.", "nothing can hurt u for 5s"], ["SPACE: axe. hold: rude buster", "almost get hit to fill ur TP"], ["tap SPACE: teleport. hold it:", "pull amogus. dodges hits too"], ["SPACE: a kart. friends can", "ride it. again: jump out"]];
mp_chsel = undefined;
mp_star = 0;
mp_cast = 0;
// susie: seconds she charges already, and the most she can
mp_charge = 0;
mp_charge_top = 2;
mp_star_top = 5;
// letting go before this does nothing
mp_charge_min = 1;
global.mp_slow_me = 1;
mp_cool = 0;
mp_cool_all = 1;
mp_tired = 0;
mp_miss = [];
mp_rb = [];
mp_me_an = undefined;
global.mp_ab_lift = 0;

mp_rest_wait = 0;
global.mp_hit_size = 1;
mp_who = function()
{
    if (!global.mp_on)
    {
        return 0;
    }
    var _p = mp_find(mp_me);
    return (_p == undefined) ? 0 : _p.who;
};

// can we use powers right now
mp_ab_ok = function()
{
    return global.mp_on && mp_who() > 0 && !global.mp_down && !global.mp_guns && (!global.mp_side || mp_who() == 1) && !mp_over && mp_meet == undefined;
};

mp_chars_reset = function()
{
    mp_star = 0;
    mp_cast = 0;
    mp_charge = 0;
    global.mp_slow_me = 1;
    mp_cool = 0;
    mp_tired = 0;
    mp_rest_wait = 0;
    mp_miss = [];
    mp_rb = [];
    mp_me_an = undefined;
};

mp_an_new = function(arg0, arg1)
{
    return
    {
        x: arg0,
        y: arg1,
        face: 0,
        side: 1,
        move: 0,
        t: 0
    };
};

mp_an_step = function(arg0, arg1, arg2, arg3)
{
    var _dx = arg1 - arg0.x;
    var _dy = arg2 - arg0.y;
    arg0.x = arg1;
    arg0.y = arg2;
    arg0.move = max(0, arg0.move - arg3);
    if ((abs(_dx) + abs(_dy)) > 0.25)
    {
        arg0.move = 0.09;
        if (abs(_dx) > (abs(_dy) * 0.8))
        {
            arg0.face = (_dx < 0) ? 1 : 2;
            arg0.side = (_dx < 0) ? -1 : 1;
        }
        else
        {
            arg0.face = (_dy < 0) ? 3 : 0;
        }
    }
    arg0.t = (arg0.move > 0) ? (arg0.t + arg3) : 0;
};

// 1 normally, less than 0 upside down for reflections
mp_char_ys = 1;

// who, how they move, place, alpha, colour, star seconds, cast seconds, asleep, size
mp_char_draw = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9)
{
    var _filter = gpu_get_tex_filter();
    gpu_set_tex_filter(false);
    var _feet = arg3 + 12;
    var _step = floor(arg1.t * 8) % 4;
    switch (arg0)
    {
        case 1:
            // the colours change fast, and slower when its almost over
            var _pal = (arg6 > 0) ? (floor(current_time / ((arg6 < 1.2) ? 130 : 45)) % 4) : 0;
            var _pose = (arg1.move > 0) ? (1 + (floor(arg1.t * 12) % 3)) : 0;
            mp_spr((arg6 > 0) ? "aaaaaa" : mp_cl, 1, spr_mp_luigi, (_pal * 4) + _pose, arg2, _feet, arg9 * arg1.side, arg9 * mp_char_ys, 0, arg5, arg4);
            break;
        case 2:
            if (arg7 > 0)
            {
                mp_spr(mp_cl, 2, spr_mp_susiecast, clamp(floor((1 - (arg7 / 0.6)) * 9), 0, 8), arg2, _feet, 0.8 * arg9 * arg1.side, 0.8 * arg9 * mp_char_ys, 0, arg5, arg4);
            }
            else
            {
                mp_spr(mp_cl, 2, spr_mp_susie, (arg1.face * 4) + _step, arg2, _feet, 0.8 * arg9, 0.8 * arg9 * mp_char_ys, 0, arg5, arg4);
            }
            break;
        case 3:
            mp_spr(mp_cl, 3, spr_mp_sans, arg8 ? (16 + (floor(current_time / 700) % 2)) : ((arg1.face * 4) + _step), arg2, _feet, arg9, arg9 * mp_char_ys, 0, arg5, arg4);
            break;
    }
    gpu_set_tex_filter(_filter);
};

// instead of the normal crewmate drawing
global.mp_body_draw = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7)
{
    var _w = mp_who();
    if (mp_star > 0 && (_w != 1 || global.mp_side))
    {
        // star power flashes in every colour
        arg6 = make_color_hsv((current_time / 2) % 255, 130, 255);
    }
    if (_w == 0 || global.mp_side)
    {
        global.skin_draw(arg1, arg2, arg3, arg4, arg5, arg6, arg7);
        exit;
    }
    if (mp_me_an == undefined)
    {
        mp_me_an = mp_an_new(arg0.x, arg0.y);
    }
    mp_cl = mp_my_look;
    mp_char_draw(_w, mp_me_an, arg0.x, arg0.y, arg7, arg6, mp_star, (mp_charge > 0) ? 0.45 : mp_cast, _w == 3 && mp_tired > mp_dodge_room() && mp_me_an.move <= 0, (arg0.taunt_timer > 0) ? 1.2 : 1);
};

global.mp_body_mirror = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7)
{
    if (mp_who() == 0 || global.mp_side)
    {
        global.skin_draw(arg1, arg2, arg3, arg4, arg5, arg6, arg7);
        exit;
    }
    mp_char_ys = -0.7;
    global.mp_body_draw(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7);
    mp_char_ys = 1;
};

// the trail behind somebody fast. true = drawn
global.mp_trail = function(arg0)
{
    var _w = mp_who();
    if (_w == 0 || global.mp_side || mp_me_an == undefined || !instance_exists(obj_player))
    {
        return false;
    }
    if (arg0.sprite_index != spr_crewmate && arg0.sprite_index != obj_player.sprite_index)
    {
        return false;
    }
    if (!variable_instance_exists(arg0, "mp_pose"))
    {
        arg0.mp_pose = variable_clone(mp_me_an);
    }
    mp_cl = mp_my_look;
    mp_char_draw(_w, arg0.mp_pose, arg0.x, arg0.y, arg0.image_alpha, arg0.image_blend, 0, 0, false, 1);
    return true;
};

// a small picture of somebody: lobby, hearts, votes, results
mp_draw_who = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6)
{
    if (arg0.who > 0)
    {
        var _filter = gpu_get_tex_filter();
        gpu_set_tex_filter(false);
        var _spr = [-1, spr_mp_luigi, spr_mp_susie, spr_mp_sans, spr_mp_noob];
        var _k = (arg3 * 88) / sprite_get_height(_spr[arg0.who]);
        mp_spr(arg0.look, arg0.who, _spr[arg0.who], 0, arg1, arg2 + (arg3 * 44), _k, _k, arg4, arg5, arg6);
        gpu_set_tex_filter(_filter);
        exit;
    }
    draw_sprite_ext(arg0.spr, 0, arg1, arg2, arg3, arg3, arg4, arg5, arg6);
};

mp_body_who = function(arg0)
{
    var _spr = [-1, spr_mp_luigi, spr_mp_susie, spr_mp_sans, spr_mp_noob];
    var _tall = [0, 16, 18, 16];
    gpu_set_tex_filter(false);
    mp_spr(arg0.look, arg0.who, _spr[arg0.who], 0, arg0.bx + _tall[arg0.who], arg0.by + 6, (arg0.who == 2) ? 0.8 : 1, (arg0.who == 2) ? 0.8 : 1, 90, #A0A0AA, 1);
    gpu_set_tex_filter(true);
};

// ---- the powers ----
mp_cool_go = function(arg0)
{
    // the dash cards work on these too
    mp_cool = (arg0 * power(0.85, mp_have[3]) * power(1.2, mp_have[17])) + ((mp_have[39] > 0) ? 2.5 : 0);
    mp_cool_all = mp_cool;
};

mp_power = function()
{
    var _w = mp_who();
    if (!mp_ab_ok() || mp_cool > 0 || (mp_star > 0 && _w == 1) || _w == 3)
    {
        exit;
    }
    if (_w == 1)
    {
        mp_star_top = 5 + ((mp_have[22] > 0) ? 1.5 : 0);
        mp_star = mp_star_top;
        audio_play_sound(snd_m_grow, 1, false);
        mp_cool_go(27);
        exit;
    }
    // susie: hold to charge, let go to throw. mp_charge_tick does the rest
    if (mp_charge <= 0 && mp_cast <= 0)
    {
        mp_charge = 0.001;
        audio_sound_pitch(audio_play_sound(snd_warning, 1, false, 0.5), 0.7);
    }
};

mp_charge_dir = function()
{
    var _cam = global.game_camera;
    var _tx = camera_get_view_x(_cam) + ((global.mouse_gx() / display_get_gui_width()) * camera_get_view_width(_cam));
    var _ty = camera_get_view_y(_cam) + ((global.mouse_gy() / display_get_gui_height()) * camera_get_view_height(_cam));
    return point_direction(obj_player.x, obj_player.y - 4, _tx, _ty);
};

// charge 0 to 100: how long it stuns
mp_charge_stun = function(arg0)
{
    return lerp(1.5, 7, arg0 / 100);
};

mp_charge_tick = function(arg0)
{
    global.mp_slow_me = (mp_who() == 2 && (mp_charge > 0 || mp_cast > 0)) ? 0.45 : 1;
    if (mp_charge <= 0)
    {
        exit;
    }
    if (!mp_ab_ok() || mp_who() != 2 || mp_vote != undefined || obj_player.in_vent || obj_player.cutscene_frozen)
    {
        // that doesnt cost anything
        mp_charge = 0;
        exit;
    }
    var _dir = mp_charge_dir();
    if (mp_me_an != undefined)
    {
        mp_me_an.side = (lengthdir_x(1, _dir) < 0) ? -1 : 1;
    }
    if (global.key_down("dash"))
    {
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
    if (mp_charge < mp_charge_min)
    {
        mp_charge = 0;
        blip(snd_huh, 1.4);
        mp_say("HOLD IT LONGER TO CHARGE");
        exit;
    }
    var _c = round((mp_charge / mp_charge_top) * 100);
    mp_charge = 0;
    mp_cast = 0.6;
    mp_cool_go(28);
    if (mp_have[22] > 0)
    {
        global.mp_field_go(obj_player, 1.5);
    }
    var _x = obj_player.x;
    var _y = obj_player.y - 4;
    mp_rb_fire(_x, _y, _dir, mp_me, _c);
    var _m =
    {
        t: "rb",
        x: round(_x),
        y: round(_y),
        d: round(_dir),
        c: _c,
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

mp_rb_fire = function(arg0, arg1, arg2, arg3, arg4)
{
    if (array_length(mp_rb) > 8)
    {
        exit;
    }
    array_push(mp_rb,
    {
        x: arg0,
        y: arg1,
        d: arg2,
        t: 0,
        c: arg4,
        hit: false,
        mine: arg3 == mp_me
    });
    audio_play_sound(snd_rb_swing, 1, false);
};

global.mp_stunned = function(arg0)
{
    return variable_instance_exists(arg0, "mp_zz") && arg0.mp_zz > 0;
};

// touching a stunned foe does nothing
global.mp_touch = function(arg0, arg1)
{
    var _hit = false;
    with (arg1)
    {
        if (!global.mp_stunned(id) && place_meeting(x, y, arg0))
        {
            _hit = true;
        }
    }
    return _hit;
};

mp_stun = function(arg0, arg1)
{
    arg0.mp_zz = arg1;
    if (arg0.object_index == obj_flowery)
    {
        // he forgets about his punch. before, he just finished it when he woke up
        with (arg0)
        {
            state = "idle";
            sprite_index = spr_flowerynonono;
            image_index = 0;
            image_speed = 0;
            hit_player = true;
            attack_timer = random_range(attack_min_time, attack_max_time);
        }
    }
    var _x = arg0.x;
    var _y = arg0.y;
    with (obj_skeld_fx)
    {
        burst(_x, _y, 30, 16736210, 260);
    }
    audio_play_sound(snd_rb_stun, 1, false);
    global.fx_shake(10, 0.25);
};

mp_rb_tick = function(arg0)
{
    var _types = [obj_flowery, obj_mp_husk, obj_tinkywinky, obj_yharon, obj_eyeofcthulu, obj_eyeofcthuluMAD, obj_mp_ron, obj_mp_mod0, obj_mp_mod1, obj_mp_mod2, obj_mp_mod3, obj_mp_mod4, obj_mp_mod5, obj_mp_mod6, obj_mp_mod7];
    for (var i = array_length(mp_rb) - 1; i >= 0; i--)
    {
        var _s = mp_rb[i];
        _s.t += arg0;
        _s.x += lengthdir_x(560 * arg0, _s.d);
        _s.y += lengthdir_y(560 * arg0, _s.d);
        var _done = _s.t > 0.95;
        for (var k = 0; k < array_length(_types) && !_done; k++)
        {
            if (k > 0 && _s.hit)
            {
                break;
            }
            var _who = -4;
            with (_types[k])
            {
                if (object_index == obj_mp_husk && (!variable_instance_exists(id, "here") || !here))
                {
                    continue;
                }
                if (point_distance(x, y, _s.x, _s.y) < (((k == 0) ? 46 : 36) + (_s.c * 0.2)) && global.mp_stunnable(id))
                {
                    _who = id;
                }
            }
            if (_who == -4)
            {
                continue;
            }
            // it goes on after the first one, but only for flowerys. they stand behind the others
            _s.hit = _s.hit || (k > 0);
            if (k < 2 || k >= 6)
            {
                // everybody has their own flowery, husk and ron
                mp_stun(_who, mp_charge_stun(_s.c));
                if (k == 0)
                {
                    // more flowerys at once: the blast gets all the close ones
                    with (obj_flowery)
                    {
                        if (id != _who && global.mp_stunnable(id) && point_distance(x, y, _who.x, _who.y) < 110)
                        {
                            other.mp_stun(id, other.mp_charge_stun(_s.c));
                        }
                    }
                }
            }
            else if (!global.mp_client)
            {
                mp_stun(_who, mp_charge_stun(_s.c));
                mp_all(
                {
                    t: "sn",
                    k: k,
                    x: round(_who.x),
                    y: round(_who.y),
                    z: round(mp_charge_stun(_s.c) * 10)
                });
            }
        }
        if (!_done && mp_b != undefined && mp_b.kind == 100 && mp_b.over < 0 && point_distance(mp_b.rx, mp_b.ry, _s.x, _s.y) < 50)
        {
            _done = true;
            if (_s.mine)
            {
                mp_b_deal(0, true);
            }
        }
        if (!_done && room == BOSS)
        {
            with (obj_knight)
            {
                if (fight_active && point_distance(x, y, _s.x, _s.y) < 70)
                {
                    _done = true;
                    if (_s.mine)
                    {
                        hurt_knight(round(lerp(40, 75, clamp((_s.c - 40) / 60, 0, 1))), false, true);
                    }
                }
            }
        }
        if (_done)
        {
            array_delete(mp_rb, i, 1);
        }
    }
};

mp_ab_tick = function(arg0)
{
    mp_star = max(0, mp_star - arg0);
    mp_cast = max(0, mp_cast - arg0);
    if (mp_star <= 0 || mp_who() != 1)
    {
        mp_cool = max(0, mp_cool - arg0);
    }
    if (mp_me_an == undefined)
    {
        mp_me_an = mp_an_new(obj_player.x, obj_player.y);
    }
    mp_an_step(mp_me_an, obj_player.x, obj_player.y, arg0);
    with (obj_mp_remote)
    {
        if (!variable_instance_exists(id, "mp_an"))
        {
            mp_an = other.mp_an_new(x, y);
            mp_starred = 0;
            mp_casting = 0;
        }
        other.mp_an_step(mp_an, x, y, arg0);
        var _p = other.mp_find(pid);
        var _f = (_p == undefined) ? 0 : _p.flags;
        mp_starred = ((_f & 64) != 0) ? 2 : 0;
        mp_casting = ((_f & 128) != 0) ? ((mp_casting > 0) ? max(0.01, mp_casting - arg0) : 0.6) : 0;
    }
    var _types = [obj_flowery, obj_mp_husk, obj_tinkywinky, obj_yharon, obj_eyeofcthulu, obj_eyeofcthuluMAD, obj_mp_ron, obj_mp_mod0, obj_mp_mod1, obj_mp_mod2, obj_mp_mod3, obj_mp_mod4, obj_mp_mod5, obj_mp_mod6, obj_mp_mod7];
    for (var i = 0; i < array_length(_types); i++)
    {
        with (_types[i])
        {
            if (variable_instance_exists(id, "mp_zz"))
            {
                var _was = mp_zz;
                mp_zz = max(0, mp_zz - arg0);
                if (_was > 0 && mp_zz <= 0 && object_index == obj_flowery)
                {
                    image_speed = 1;
                }
            }
        }
    }
    mp_charge_tick(arg0);
    mp_rb_tick(arg0);
    for (var i = array_length(mp_miss) - 1; i >= 0; i--)
    {
        mp_miss[i][2] -= arg0;
        if (mp_miss[i][2] <= 0)
        {
            array_delete(mp_miss, i, 1);
        }
    }
    mp_kr = max(100 - mp_tired, mp_kr - (arg0 * 14));
    mp_rest_wait = max(0, mp_rest_wait - arg0);
};

// true = that hit didnt count
// sans only has 1 heart, so heart cards change how tired he gets
mp_dodge_cost = function()
{
    // 4 dodges with full energy
    return 25 * power(0.9, mp_have[0]) * power(1.25, mp_have[13]);
};
// the most tired u can be and still dodge once
mp_dodge_room = function()
{
    return max(0, 100 - mp_dodge_cost()) + 0.01;
};

// what a card says for ur own character, if its different
mp_card_text = function(arg0)
{
    var _c = mp_deck[arg0];
    var _w = mp_who();
    var _t = undefined;
    if (_w == 1 || _w == 2)
    {
        switch (arg0)
        {
            case 3: _t = (_w == 2) ? ["u fill ur TP faster, and rude", "buster is ready 15% sooner"] : ["ur ability recharges", "15% faster"]; break;
            case 17: _t = (_w == 2) ? ["u fill ur TP slower, and rude", "buster takes 20% longer"] : ["ur ability recharges", "20% slower"]; break;
            case 39: _t = (_w == 2) ? ["no TP for 2.5 seconds after a", "rude buster, and it waits longer"] : ["ur ability takes 2.5 seconds", "longer to recharge"]; break;
            case 22: _t = (_w == 1) ? ["the super star lasts", "1.5 seconds longer"] : ["nothing can hurt u for 1.2", "seconds after a rude buster"]; break;
        }
    }
    else if (_w == 3)
    {
        switch (arg0)
        {
            case 0: _t = ["dodging costs 10% less,", "and full energy right now"]; break;
            case 3: _t = ["ur shortcuts go", "20% further"]; break;
            case 13: _t = ["dodging costs 25% more", ""]; break;
            case 15: _t = ["energy comes back", "20% slower"]; break;
            case 17: _t = ["ur shortcuts go", "25% less far"]; break;
            case 22: _t = ["safe for a moment after a", "shortcut, every 3 seconds"]; break;
            case 23: _t = ["after a dodge u are safe", "for 0.4 seconds longer"]; break;
            case 25: _t = ["every 40 amogus u grab", "give 10% energy back"]; break;
            case 29: _t = ["after a dodge u run", "40% faster for 3 seconds"]; break;
            case 30: _t = ["10% energy back", "after every round"]; break;
            case 33: _t = ["after a dodge u are safe for", "half a second less"]; break;
            case 36: _t = ["25% chance that a dodge", "costs double"]; break;
            case 38: _t = ["every round starts with", "15% less energy"]; break;
            case 39: _t = ["2.5 seconds between", "ur abilities"]; break;
            case 52: _t = ["with under 30% energy left", "u run 15% faster"]; break;
            case 54: _t = ["3 seconds in a vent give 20%", "energy back, once a round"]; break;
            case 67: _t = ["after a dodge u are 40%", "slower for 3 seconds"]; break;
            case 68: _t = ["energy comes back", "15% slower"]; break;
            case 69: _t = ["every vent trip costs", "20% energy"]; break;
        }
    }
    return (_t == undefined) ? [_c.line1, _c.line2] : _t;
};

mp_ab_block = function()
{
    if (!global.mp_on || global.mp_down)
    {
        return false;
    }
    if (mp_star > 0)
    {
        return true;
    }
    if (mp_who() != 3)
    {
        return false;
    }
    if (mp_tired > mp_dodge_room())
    {
        // not enough energy for one more
        return false;
    }
    var _cost = mp_dodge_cost();
    if (random(1) < (0.25 * mp_have[36]))
    {
        _cost *= 2;
        mp_say("BIG OUCH");
    }
    if (global.mp_hit_size > 1)
    {
        // tinky winky and evil scary's charge hit twice as hard
        _cost *= 2;
    }
    mp_tired = min(100, mp_tired + _cost);
    // no resting while nothing can hit him anyway
    mp_rest_wait = obj_player.damage_cooldown_max + ((mp_round <= 5) ? 0.5 : 1.5);
    // the cards that do something after a hit
    if (mp_have[29] > 0)
    {
        mp_wind = 3;
    }
    if (mp_have[67] > 0)
    {
        mp_wob = 3;
    }
    array_push(mp_miss, [obj_player.x, obj_player.y - 30, 0.9]);
    audio_sound_pitch(audio_play_sound(snd_dash, 1, false), 1.5);
    if (mp_tired > mp_dodge_room())
    {
        mp_say("UR TIRED. THE NEXT HIT KILLS U, GRAB AMOGUS FOR ENERGY");
    }
    return true;
};

// things in the world that belong to the powers
mp_ab_world = function()
{
    var _filter = gpu_get_tex_filter();
    gpu_set_tex_filter(false);
    for (var i = 0; i < array_length(mp_rb); i++)
    {
        var _s = mp_rb[i];
        var _a = min(1, (0.95 - _s.t) * 6);
        for (var k = 3; k >= 0; k--)
        {
            draw_sprite_ext(spr_mp_buster, (floor(_s.t * 24) + k) % 7, _s.x - lengthdir_x(k * 12, _s.d), _s.y - lengthdir_y(k * 12, _s.d), (0.9 - (k * 0.1)) * (0.75 + (_s.c * 0.008)), (0.9 - (k * 0.1)) * (0.75 + (_s.c * 0.008)), _s.d, c_white, _a * (1 - (k * 0.25)));
        }
    }
    if (mp_charge > 0 && instance_exists(obj_player))
    {
        // where it will fly, and how strong it is
        var _dir = mp_charge_dir();
        var _c = mp_charge / mp_charge_top;
        var _px = obj_player.x;
        var _py = obj_player.y - 4;
        var _col = (_c >= 1) ? #FFD23C : ((mp_charge >= mp_charge_min) ? #DC5AFF : #828291);
        for (var k = 0; k < 12; k++)
        {
            var _d = 34 + (k * 26) + ((current_time * 0.06) % 26);
            draw_set_alpha((1 - (_d / 380)) * 0.8);
            draw_circle_color(_px + lengthdir_x(_d, _dir), _py + lengthdir_y(_d, _dir), 1.5 + (_c * 1.8), _col, _col, false);
        }
        draw_set_alpha(1);
        var _shake = (_c >= 1) ? random_range(-1, 1) : 0;
        draw_sprite_ext(spr_mp_buster, floor(current_time / 40) % 7, _px + lengthdir_x(24, _dir) + _shake, _py + lengthdir_y(24, _dir) + _shake, 0.3 + (_c * 0.5), 0.3 + (_c * 0.5), _dir, c_white, 0.9);
    }
    gpu_set_tex_filter(_filter);
    var _types = [obj_flowery, obj_mp_husk, obj_tinkywinky, obj_yharon, obj_eyeofcthulu, obj_eyeofcthuluMAD, obj_mp_ron, obj_mp_mod0, obj_mp_mod1, obj_mp_mod2, obj_mp_mod3, obj_mp_mod4, obj_mp_mod5, obj_mp_mod6, obj_mp_mod7];
    for (var i = 0; i < array_length(_types); i++)
    {
        with (_types[i])
        {
            if (global.mp_stunned(id))
            {
                for (var k = 0; k < 3; k++)
                {
                    var _d = (current_time / 3) + (k * 120);
                    draw_sprite_ext(spr_mp_star, 0, x + lengthdir_x(20, _d), (y - 26) + lengthdir_y(6, _d), 0.6, 0.6, 0, c_white, 1);
                }
            }
        }
    }
    draw_set_font(fnt_pink);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _t = 13 / string_height("A");
    for (var i = 0; i < array_length(mp_miss); i++)
    {
        var _m = mp_miss[i];
        var _y = _m[1] - (sin(min(1, (0.9 - _m[2]) * 3) * pi * 0.5) * 12);
        draw_set_alpha(min(1, _m[2] * 4));
        draw_text_transformed_color(_m[0] + 1, _y + 1, "MISS", _t, _t, 0, c_black, c_black, c_black, c_black, min(1, _m[2] * 4));
        draw_text_transformed_color(_m[0], _y, "MISS", _t, _t, 0, #BEBEBE, #BEBEBE, #BEBEBE, #BEBEBE, min(1, _m[2] * 4));
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(-1);
};

// the round thing above the counter
// sans gets the undertale battle bar: hp is how awake he is, kr is what a dodge just cost
mp_kr = 100;
mp_sans_ui = function(arg0, arg1, arg2, arg3)
{
    // [middle x, y of the name row, size, with the buttons]
    var _hp = 100 - round(mp_tired);
    var _low = mp_tired > mp_dodge_room();
    var _l = arg0 - (268 * arg2);
    var _y = arg1;
    draw_set_alpha(0.8);
    draw_rectangle_color(_l - (12 * arg2), _y - (20 * arg2), arg0 + (280 * arg2), _y + ((arg3 ? 72 : 20) * arg2), c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    draw_set_valign(fa_middle);
    draw_set_halign(fa_left);
    menu_text(_l, _y, "SANS   LV " + string(mp_round), 26 * arg2, 16777215);
    menu_text(_l + (196 * arg2), _y, "HP", 17 * arg2, 16777215);
    var _bx = _l + (226 * arg2);
    var _bw = 150 * arg2;
    var _bh = 12 * arg2;
    draw_rectangle_color(_bx, _y - _bh, _bx + _bw, _y + _bh, #C00000, #C00000, #C00000, #C00000, false);
    if (mp_kr > _hp)
    {
        draw_rectangle_color(_bx, _y - _bh, _bx + (_bw * mp_kr / 100), _y + _bh, #FF00FF, #FF00FF, #FF00FF, #FF00FF, false);
    }
    if (_hp > 0)
    {
        draw_rectangle_color(_bx, _y - _bh, _bx + (_bw * _hp / 100), _y + _bh, #FFFF00, #FFFF00, #FFFF00, #FFFF00, false);
    }
    var _num = (mp_kr > (_hp + 0.5)) ? 16711935 : ((_low && (current_time % 400) < 200) ? 255 : 16777215);
    menu_text(_bx + _bw + (10 * arg2), _y, "KR", 17 * arg2, (_num == 16711935) ? 16711935 : 16777215);
    menu_text(_bx + _bw + (42 * arg2), _y, string(_hp) + " / 100", 26 * arg2, _num);
    if (arg3)
    {
        var _p = obj_player;
        var _left = _low ? 0 : floor((100.01 - mp_tired) / mp_dodge_cost());
        // tap for WARP, hold for BLUE. gray when there isnt enough energy for it
        var _names = ["DODGE", "WARP", "BLUE", "PARRY"];
        var _keys = [string(_left), "TAP", "HOLD", global.key_text("parry")];
        var _on = [array_length(mp_miss) > 0, mp_sn_wind > 0 || (mp_sn_hold > 0 && mp_sn_hold < 0.3), mp_sn_hold >= 0.3, _p.parry_flash > 0];
        var _no = [_low, !mp_sn_hasfor(mp_sn_cost()) || mp_sn_gap > 0.3, !mp_sn_hasfor(20) || mp_sn_gap > 0.3, false];
        draw_set_halign(fa_center);
        for (var i = 0; i < 4; i++)
        {
            var _x1 = _l + (i * 137 * arg2);
            var _x2 = _x1 + (125 * arg2);
            var _y1 = _y + (24 * arg2);
            var _y2 = _y1 + (42 * arg2);
            var _col = _on[i] ? #FFFF40 : (_no[i] ? #6E6E6E : #FF7F27);
            draw_rectangle_color(_x1, _y1, _x2, _y2, _col, _col, _col, _col, false);
            draw_rectangle_color(_x1 + (3 * arg2), _y1 + (3 * arg2), _x2 - (3 * arg2), _y2 - (3 * arg2), c_black, c_black, c_black, c_black, false);
            if (_on[i])
            {
                // the soul sits on the button like in a fight
                var _k = (20 * arg2) / sprite_get_height(spr_boxheart);
                draw_sprite_ext(spr_boxheart, 0, _x1 + (20 * arg2), (_y1 + _y2) / 2, _k, _k, 0, c_white, 1);
            }
            else
            {
                menu_text(_x1 + (21 * arg2), (_y1 + _y2) / 2, _keys[i], ((string_length(_keys[i]) > 2) ? 11 : 20) * arg2, _col);
            }
            menu_text(_x1 + (78 * arg2), (_y1 + _y2) / 2, _names[i], 25 * arg2, _col);
        }
    }
    draw_set_halign(fa_left);
    draw_set_color(c_white);
};

// his hearts are souls
global.mp_heart_draw = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8)
{
    if (global.mp_on && mp_who() == 3)
    {
        var _k = (sprite_get_height(arg0) / sprite_get_height(spr_boxheart)) * 0.62;
        draw_sprite_ext(spr_boxheart, 0, arg2, arg3, arg4 * _k, arg5 * _k, arg6, arg7, arg8);
        exit;
    }
    draw_sprite_ext(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8);
};

mp_ab_hud = function(arg0, arg1)
{
    global.mp_ab_lift = 0;
    var _w = mp_who();
    if (!mp_ab_ok() || mp_vote != undefined || mp_intro != undefined || !instance_exists(obj_player))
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
        global.mp_ab_lift = 128;
    }
    if (_show < 0.02)
    {
        exit;
    }
    var _x = (room == BOSS) ? (arg0 - 120) : (arg0 / 2);
    if (_w == 3)
    {
        if (room == BOSS)
        {
            mp_sans_ui(arg0 - 210, 136, 0.7, false);
        }
        else
        {
            mp_sans_ui(_x, _y - 26, 1, true);
        }
        exit;
    }
    var _full = (_w == 4 && mp_kt != undefined) ? clamp(mp_kt.fuel / 8, 0, 1) : ((mp_charge > 0) ? (mp_charge / mp_charge_top) : ((_w == 3) ? (mp_tired / 100) : ((_w == 1 && mp_star > 0) ? (mp_star / mp_star_top) : ((mp_cool > 0) ? (1 - (mp_cool / max(0.1, mp_cool_all))) : 1))));
    var _wait = _w != 3 && mp_cool > 0 && (mp_star <= 0 || _w != 1);
    draw_set_alpha(0.7);
    draw_circle_color(_x, _y, 56, #14101E, #14101E, false);
    draw_set_alpha(1);
    var _fill = (mp_charge > 0) ? ((mp_charge >= mp_charge_top) ? #FFD23C : ((mp_charge >= mp_charge_min) ? #DC5AFF : #6E6E78)) : ((_w == 3) ? merge_color(#5A96FF, #FF3C3C, _full) : (((mp_star > 0 && _w == 1) || (_w == 4 && mp_kt != undefined)) ? #FFD23C : (_wait ? #6E6E78 : #E6E6F0)));
    draw_set_color(_fill);
    draw_set_alpha(0.55);
    // fills up from the bottom
    for (var i = -56; i < 56; i += 2)
    {
        if (i >= (56 - (112 * _full)))
        {
            var _half = sqrt(max(0, sqr(56) - sqr(i)));
            draw_rectangle(_x - _half, _y + i, _x + _half, _y + i + 1, false);
        }
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    gpu_set_tex_filter(false);
    var _tint = _wait ? #787882 : c_white;
    if (_w == 1)
    {
        draw_sprite_ext(spr_mp_star, 0, _x, _y - 2, 3.4, 3.4, 0, _tint, 1);
    }
    else if (_w == 2)
    {
        draw_sprite_ext(spr_mp_buster, 3, _x + 4, _y - 2, 1, 1, 0, _tint, 1);
    }
    else if (_w == 4)
    {
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_mp_kartside, 0, _x, _y + 20, 0.42, 0.42, 0, _tint, 1);
    }
    else
    {
        draw_sprite_ext(spr_mp_sans, (mp_tired > mp_dodge_room()) ? 16 : 0, _x, _y + 30, 1.9, 1.9, 0, _tint, 1);
    }
    gpu_set_tex_filter(true);
    draw_sprite_ext(spr_mp_ring, 0, _x, _y, 0.86, 0.86, 0, _tint, 1);
    gpu_set_tex_filter(false);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if (_w == 3)
    {
        menu_text(_x, _y - 47, string(round(mp_tired)) + "%", 20, 16777215);
        menu_text(_x, _y + 48, "TIRED", 20, 16777215);
    }
    else
    {
        menu_text(_x, _y - 50, global.key_text("dash"), 17, 16777215);
        menu_text(_x, _y + 48, (_w == 4 && mp_kt != undefined) ? "JUMP OUT" : mp_char_power[_w], 20, 16777215);
        if (mp_charge > 0)
        {
            menu_text(_x, _y, (mp_charge < mp_charge_min) ? "HOLD" : (string_format(mp_charge_stun((mp_charge / mp_charge_top) * 100), 1, 1) + "s"), 28, 16777215);
        }
        else if (_w == 4 && mp_kt != undefined)
        {
            menu_text(_x, _y - 22, string_format(max(0, mp_kt.fuel), 1, 1), 26, 16777215);
        }
        else if (mp_star > 0 && _w == 1)
        {
            menu_text(_x, _y, string_format(mp_star, 1, 1), 28, 16777215);
        }
        else if (_wait)
        {
            menu_text(_x, _y, string_format(mp_cool, 1, 1), 28, 16777215);
        }
    }
    draw_set_halign(fa_left);
};

// her cups are where the counter is, so it gets out of the way like for pink
global.mp_hide_hud = function()
{
    var _hide = false;
    with (obj_mp_femme)
    {
        if (variable_instance_exists(id, "st") && st != 0)
        {
            _hide = true;
        }
    }
    return _hide;
};

// ---- the screen where u pick one ----
mp_ch_open = function(arg0)
{
    var _p = mp_find(mp_me);
    mp_chsel =
    {
        solo: arg0,
        pick: (_p == undefined) ? 0 : _p.who,
        time: 0,
        zoom: [0, 0, 0, 0, 0]
    };
    warp = 0.4;
};

mp_ch_taken = function(arg0)
{
    if (arg0 > 0)
    {
        for (var i = 0; i < array_length(mp_list); i++)
        {
            if (mp_list[i].pid != mp_me && mp_list[i].who == arg0)
            {
                return mp_list[i].name;
            }
        }
    }
    return "";
};

// host: gives it to them if nobody else has it
mp_ch_give = function(arg0, arg1)
{
    if (arg1 > 0)
    {
        for (var i = 0; i < array_length(mp_list); i++)
        {
            if (mp_list[i] != arg0 && mp_list[i].who == arg1)
            {
                exit;
            }
        }
    }
    arg0.who = arg1;
    mp_tell_list();
};

mp_ch_x = function(arg0, arg1)
{
    return (arg1 / 2) + ((arg0 - 2) * 263);
};

mp_ch_go = function()
{
    var _s = mp_chsel;
    if (_s.time < 0.25)
    {
        exit;
    }
    var _by = mp_ch_taken(_s.pick);
    if (_by != "")
    {
        mp_msg = _by + " already picked " + mp_char_names[_s.pick];
        mp_msg_time = 3;
        blip(snd_huh, 1);
        exit;
    }
    blip(snd_sword, 1.2);
    var _p = mp_find(mp_me);
    mp_chsel = undefined;
    if (_p == undefined)
    {
        exit;
    }
    if (_s.solo)
    {
        _p.who = _s.pick;
        mp_start();
    }
    else if (mp_host)
    {
        mp_ch_give(_p, _s.pick);
    }
    else
    {
        mp_send(mp_sock,
        {
            t: "ch",
            c: _s.pick
        });
    }
};

mp_ch_update = function(arg0)
{
    var _s = mp_chsel;
    _s.time += arg0;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _old = _s.pick;
    var _go = false;
    for (var i = 0; i < 5; i++)
    {
        if (abs(_mx - mp_ch_x(i, _gw)) < 128 && abs(_my - (_gh * 0.5)) < 200)
        {
            if (_mx != mp_mx || _my != mp_my || global.click(1))
            {
                _s.pick = i;
            }
            _go = _go || global.click(1);
        }
        _s.zoom[i] = lerp(_s.zoom[i], (_s.pick == i) ? 1 : 0, 0.2);
    }
    mp_mx = _mx;
    mp_my = _my;
    if (global.tap(37))
    {
        _s.pick = (_s.pick + 4) % 5;
    }
    if (global.tap(39))
    {
        _s.pick = (_s.pick + 1) % 5;
    }
    if (_s.pick != _old)
    {
        blip(snd_menuclick, 1);
    }
    if (global.tap(27))
    {
        mp_chsel = undefined;
        blip(snd_close, 1.1);
        if (_s.solo)
        {
            mp_close();
            mp_solo = false;
            mp_maps_open(true);
        }
        else if (!mp_host)
        {
            var _p = mp_find(mp_me);
            mp_send(mp_sock,
            {
                t: "ch",
                c: (_p == undefined) ? 0 : _p.who
            });
        }
        exit;
    }
    if (_go || global.tap(13))
    {
        mp_ch_go();
    }
};

mp_ch_draw = function(arg0, arg1)
{
    var _s = mp_chsel;
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, #14122A, #14122A, #2A1440, #2A1440, false);
    draw_set_font(fnt_pink);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    menu_text(arg0 / 2, arg1 * 0.085, "WHO DO U WANNA BE", 60, 16777215);
    var _me = mp_find(mp_me);
    for (var i = 0; i < 5; i++)
    {
        var _z = 1 + (_s.zoom[i] * 0.07);
        var _in = 1 - power(1 - clamp((_s.time - (i * 0.05)) / 0.3, 0, 1), 3);
        var _x = mp_ch_x(i, arg0);
        var _y = lerp(arg1 * 1.5, arg1 * 0.5, _in);
        var _by = mp_ch_taken(i);
        var _on = _s.pick == i;
        var _tint = (_by != "") ? #50505A : mp_char_tints[i];
        var _w = 126 * _z;
        var _h = 178 * _z;
        // the picture shows through the torn frame
        draw_rectangle_color(_x - _w + 8, _y - _h + 8, _x + _w - 8, _y + _h - 8, merge_color(_tint, c_black, 0.15), merge_color(_tint, c_black, 0.15), merge_color(_tint, c_black, 0.75), merge_color(_tint, c_black, 0.75), false);
        var _bob = _on ? (abs(sin(_s.time * 4)) * -8) : 0;
        var _col = (_by != "") ? #46464B : c_white;
        if (i == 0)
        {
            gpu_set_tex_filter(true);
            if (_me != undefined && sprite_exists(_me.spr))
            {
                draw_sprite_ext(_me.spr, 0, _x, _y - 20 + _bob, 2 * _z, 2 * _z, 0, _col, 1);
            }
        }
        else
        {
            var _spr = [-1, spr_mp_luigi, spr_mp_susie, spr_mp_sans, spr_mp_noob];
            var _k = (190 * _z) / sprite_get_height(_spr[i]);
            gpu_set_tex_filter(false);
            mp_spr(mp_my_look, i, _spr[i], _on ? (floor(_s.time * 7) % 4) : 0, _x, _y + 74 + _bob, _k, _k, 0, _col, 1);
        }
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_mp_frame, 0, _x, _y, (_w * 2) / 378, (_h * 2) / 534, 0, c_white, 1);
        gpu_set_tex_filter(false);
        menu_text(_x, _y + (108 * _z), mp_char_names[i], _on ? 34 : 30, _on ? 5298175 : 16777215);
        if (_on)
        {
            draw_set_color(#FFD23C);
            draw_rectangle(_x - _w, _y + _h + 4, _x + _w, _y + _h + 9, false);
            draw_set_color(c_white);
        }
        var _low = _y + _h + 30;
        if (_by != "")
        {
            menu_text(_x, _low, "TAKEN BY " + _by, 22, 5921535);
        }
        else
        {
            menu_text(_x, _low, (i == 0 && !_s.solo) ? "ALWAYS FREE, ANYBODY CAN" : global.mp_hint(mp_char_info[i][0]), 16, 14141640);
            menu_text(_x, _low + 24, global.mp_hint(mp_char_info[i][1]), 16, 14141640);
        }
    }
    if (mp_msg_time > 0)
    {
        menu_text(arg0 / 2, arg1 * 0.9, mp_msg, 26, 5921535);
    }
    menu_text(arg0 / 2, arg1 - 26, global.mp_hint("ARROWS OR MOUSE: PICK   ENTER: OK   ESC: BACK"), 20, 14997463);
    draw_set_halign(fa_left);
};

// ================= SPECTATING =================
mp_spec = -1;
mp_spec_on = true;
mp_b_at = "";

mp_place_key = function()
{
    return string(global.mp_map) + "/" + string(global.mp_zoom);
};

// ghosts go through walls, so put them back in a real place first
mp_ghost_home = function(arg0, arg1)
{
    if (room != Skeld || global.mp_arena)
    {
        exit;
    }
    with (obj_player)
    {
        if (arg0 > -9000 && other.mp_b_at == other.mp_place_key())
        {
            x = arg0;
            y = arg1;
        }
        else
        {
            x = other.mp_map_from[global.mp_map][0] * global.mp_zoom;
            y = other.mp_map_from[global.mp_map][1] * global.mp_zoom;
        }
        other.mp_look_at(x, y);
    }
    mp_trail_reset();
};

// what got us, for as long as we are a ghost
mp_died_to = "";
mp_died_draw = function()
{
    if (!global.mp_down || mp_died_to == "" || mp_over || mp_solo || mp_esc || mp_vote != undefined || mp_intro != undefined)
    {
        exit;
    }
    var _b = mp_spec_box();
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    menu_text(_b[0] + 200, _b[1] + ((mp_spec_on && mp_spec_live()) ? -24 : 92), "U DIED TO: " + mp_died_to, 26, #FFB4BE);
    draw_set_halign(fa_left);
};

mp_go_ghost = function()
{
    mp_died_to = "";
    global.mp_down = true;
    mp_bx = -9999;
    mp_by = -9999;
    mp_medic = 0;
    mp_spec_next(1);
    mp_say("U ARE SPECTATING. U PLAY IN THE NEXT ROUND");
};

mp_spec_can = function(arg0)
{
    return arg0.ok && arg0.pid != mp_me && arg0.seen && !arg0.wait && (arg0.flags & 2) == 0;
};

mp_spec_next = function(arg0)
{
    var _n = array_length(mp_list);
    var _at = 0;
    for (var i = 0; i < _n; i++)
    {
        if (mp_list[i].pid == mp_spec)
        {
            _at = i;
        }
    }
    mp_spec = -1;
    for (var i = 1; i <= _n; i++)
    {
        var _p = mp_list[(_at + (i * arg0) + (_n * 2)) % _n];
        if (mp_spec_can(_p))
        {
            mp_spec = _p.pid;
            exit;
        }
    }
};

mp_spec_box = function()
{
    return [display_get_gui_width() - 440, display_get_gui_height() - 232, 400, 196];
};

mp_spec_live = function()
{
    return global.mp_down && !mp_over && !mp_solo && mp_vote == undefined && mp_intro == undefined && !global.mp_arena && instance_exists(obj_player);
};

mp_spec_tick = function()
{
    if (!global.mp_down)
    {
        mp_spec = -1;
        exit;
    }
    if (room == Skeld && !global.mp_arena)
    {
        with (obj_player)
        {
            x = clamp(x, 0, room_width);
            y = clamp(y, 0, room_height);
        }
    }
    if (!mp_spec_live())
    {
        exit;
    }
    var _b = mp_spec_box();
    var _mx = global.mouse_gx() - _b[0];
    var _my = global.mouse_gy() - _b[1];
    if (global.click(1) && !mp_esc)
    {
        if (!mp_spec_on)
        {
            if (abs(_mx - 330) < 70 && abs(_my - 158) < 38)
            {
                mp_spec_on = true;
                mp_spec_next(1);
                blip(snd_menuclick, 1);
            }
        }
        else if (point_distance(_mx, _my, 0, 14) < 26)
        {
            mp_spec_on = false;
            mp_spec = -1;
            blip(snd_close, 1.1);
        }
        else if (abs(_my - 62) < 36 && abs(_mx - 122) < 68)
        {
            mp_spec_next(1);
            blip(snd_menuclick, 1);
        }
        else if (abs(_my - 62) < 36 && abs(_mx - 278) < 68)
        {
            mp_spec = -1;
            blip(snd_menuclick, 0.8);
        }
        else if (abs(_my - 150) < 34 && (abs(_mx - 45) < 36 || abs(_mx - 355) < 36))
        {
            mp_spec_next((_mx < 200) ? -1 : 1);
            blip(snd_menuclick, 1.1);
        }
    }
    // a short press follows somebody, holding it opens the map
    if (mp_mm_short)
    {
        mp_mm_short = false;
        mp_spec_on = true;
        mp_spec_next(1);
        blip(snd_menuclick, 1);
    }
    // moving = flying around on ur own
    if (global.key_down("left") || global.key_down("right") || global.key_down("up") || global.key_down("down"))
    {
        mp_spec = -1;
    }
    var _p = (mp_spec < 0) ? undefined : mp_find(mp_spec);
    if (_p != undefined && !mp_spec_can(_p))
    {
        // they died or left
        mp_spec_next(1);
        _p = (mp_spec < 0) ? undefined : mp_find(mp_spec);
    }
    with (obj_player)
    {
        image_alpha = (_p == undefined) ? 0.35 : 0;
        if (_p != undefined)
        {
            var _k = (point_distance(x, y, _p.px, _p.py) > 300) ? 1 : 0.2;
            x = lerp(x, _p.px, _k);
            y = lerp(y, _p.py, _k);
            is_dashing = false;
        }
    }
};

mp_spec_arrow = function(arg0, arg1, arg2, arg3)
{
    draw_triangle_color(arg0 + (arg2 * 18), arg1, arg0 - (arg2 * 18), arg1 - 17, arg0 - (arg2 * 9), arg1, arg3, arg3, arg3, false);
    draw_triangle_color(arg0 + (arg2 * 18), arg1, arg0 - (arg2 * 18), arg1 + 17, arg0 - (arg2 * 9), arg1, arg3, arg3, arg3, false);
};

mp_spec_draw = function()
{
    if (!mp_spec_live() || mp_esc)
    {
        exit;
    }
    var _b = mp_spec_box();
    var _x = _b[0];
    var _y = _b[1];
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    gpu_set_tex_filter(true);
    if (!mp_spec_on)
    {
        draw_sprite_ext(spr_mp_haunt, 1, _x + 330, _y + 150, 1, 1, 0, c_white, 0.9);
        gpu_set_tex_filter(false);
        menu_text(_x + 330, _y + 198, "SPECTATE (TAB)", 17, 16777215);
        draw_set_halign(fa_left);
        exit;
    }
    draw_set_alpha(0.85);
    for (var i = 0; i < 7; i++)
    {
        draw_roundrect_color_ext(_x + i, _y + i, _x + _b[2] - i, _y + _b[3] - i, 22, 22, c_white, c_white, true);
    }
    draw_set_alpha(0.78);
    draw_roundrect_color_ext(_x + 7, _y + 7, _x + _b[2] - 7, _y + _b[3] - 7, 12, 12, #0A0C0E, #0A0C0E, false);
    draw_set_alpha(1);
    var _free = mp_spec < 0;
    draw_sprite_ext(spr_mp_haunt, 0, _x + 122, _y + 62, 1, 1, 0, _free ? #8C8C8C : c_white, 1);
    draw_sprite_ext(spr_mp_haunt, 1, _x + 278, _y + 62, 1, 1, 0, _free ? c_white : #8C8C8C, 1);
    gpu_set_tex_filter(false);
    // close button
    gpu_set_tex_filter(true);
    draw_sprite_ext(spr_mp_x, 0, _x, _y + 14, 0.8, 0.8, 0, c_white, 1);
    gpu_set_tex_filter(false);
    menu_text(_x + 200, _y + 118, _free ? "FLYING AROUND" : "CURRENTLY SPECTATING:", 20, #1464BE);
    var _p = _free ? undefined : mp_find(mp_spec);
    if (_p != undefined)
    {
        menu_text(_x + 200, _y + 144, _p.name, 23, 16777215);
        menu_text(_x + 200, _y + 169, mp_char_names[_p.who] + "   " + string(_p.hp) + " HP", 18, #6496DC);
    }
    else
    {
        menu_text(_x + 200, _y + 150, "TAB: FOLLOW SOMEBODY", 18, 16777215);
    }
    mp_spec_arrow(_x + 45, _y + 150, -1, c_white);
    mp_spec_arrow(_x + 355, _y + 150, 1, c_white);
    draw_set_halign(fa_left);
};

// ================= LOBBY OPTIONS =================
mp_code = "";
mp_code_in = "";
mp_setpage = false;
ini_open("multiplayer.ini");
mp_lob_name = mp_clean(ini_read_string("lobby", "name", ""), 20);
mp_lob_priv = ini_read_real("lobby", "private", 0) == 1;
mp_cap = floor(clamp(ini_read_real("lobby", "max", 8), 2, 8));
ini_close();

mp_lob_title = function()
{
    return (string_trim(mp_lob_name) == "") ? (mp_name + "S GAME") : mp_lob_name;
};

mp_lob_save = function()
{
    ini_open("multiplayer.ini");
    ini_write_string("lobby", "name", mp_lob_name);
    ini_write_real("lobby", "private", mp_lob_priv ? 1 : 0);
    ini_write_real("lobby", "max", mp_cap);
    ini_close();
    if (mp_rl_room > 0)
    {
        mp_rl_send("INFO|" + mp_rl_info());
    }
    mp_tell_list();
};

mp_lob_change = function(arg0, arg1)
{
    if (arg0 == "lpriv")
    {
        mp_lob_priv = !mp_lob_priv;
    }
    else if (arg0 == "lmax")
    {
        var _low = max(2, mp_count());
        mp_cap += arg1;
        if (mp_cap > 8)
        {
            mp_cap = _low;
        }
        if (mp_cap < _low)
        {
            mp_cap = 8;
        }
    }
    else
    {
        exit;
    }
    blip(snd_menuclick, 1.2);
    mp_lob_save();
};

mp_code_join = function()
{
    var _c = string_upper(string_letters(mp_code_in));
    if (string_length(_c) != 5)
    {
        mp_msg = "a code has 5 letters";
        mp_msg_time = 5;
        blip(snd_huh, 1);
        exit;
    }
    if (!mp_rl_ok)
    {
        mp_msg = (mp_rl_url == "") ? "codes need the server, and there is none set up" : "still connecting to the server, try again";
        mp_msg_time = 5;
        blip(snd_huh, 1);
        exit;
    }
    mp_stop_listen();
    mp_close();
    mp_sock = mp_via;
    mp_phase = "join";
    mp_heard = current_time;
    mp_msg_time = 0;
    mp_save();
    mp_rl_send("CODE|" + _c);
};

// ================= JOINING LATE =================
mp_lj = undefined;
mp_lj_down = false;

mp_foe_known = function(arg0)
{
    var _i = is_string(arg0) ? asset_get_index(arg0) : -1;
    if (_i == obj_tinkywinky || _i == obj_eyeofcthuluMAD)
    {
        return _i;
    }
    var _all = [obj_flowery, obj_yharon, obj_gerson, obj_eyeofcthulu, obj_ralsei, obj_tenna, obj_spamton, obj_pink, obj_mp_husk, obj_mp_femme, obj_mp_simon, obj_mp_qte, obj_mp_ron, obj_mp_cadence, obj_mp_operator, obj_mp_mod0, obj_mp_mod1, obj_mp_mod2, obj_mp_mod3, obj_mp_mod4, obj_mp_mod5, obj_mp_mod6, obj_mp_mod7];
    return array_contains(_all, _i) ? _i : -1;
};

mp_foe_names = function(arg0)
{
    var _out = [];
    for (var i = 0; i < array_length(arg0); i++)
    {
        array_push(_out, object_get_name(arg0[i]));
    }
    return _out;
};

mp_foe_read = function(arg0)
{
    var _out = [];
    if (is_array(arg0))
    {
        for (var i = 0; i < min(array_length(arg0), 200); i++)
        {
            var _f = mp_foe_known(arg0[i]);
            if (_f != -1)
            {
                array_push(_out, _f);
            }
        }
    }
    return _out;
};

// host: is this a moment where somebody can jump in
mp_calm = function()
{
    if (!global.mp_on || mp_over || mp_paused || wipe_on || room != Skeld || global.mp_arena || global.mp_coming_back || mp_vote != undefined || mp_intro != undefined || global.mp_sp >= 100)
    {
        return false;
    }
    return instance_exists(obj_amogu_ui) && obj_amogu_ui.foe_transition == 0 && global.amongu > 0;
};

// host: the ones who wait outside come in
mp_late_tick = function()
{
    if (!mp_host || mp_solo)
    {
        exit;
    }
    if (!mp_calm())
    {
        // cards, a boss or a new round: whoever waits now plays the next round, not just watches
        if (global.mp_on && !mp_paused && !mp_over)
        {
            for (var i = 0; i < array_length(mp_list); i++)
            {
                if (mp_list[i].wait)
                {
                    mp_list[i].brk = true;
                }
            }
        }
        exit;
    }
    var _any = false;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (!_p.ok || !_p.wait || (!_p.chosen && (current_time - _p.at) < 120000))
        {
            continue;
        }
        var _foes = [];
        array_copy(_foes, 0, obj_amogu_ui.foes_here, 0, array_length(obj_amogu_ui.foes_here));
        if (mp_round > 1 && global.mp_sp < 0 && array_length(_foes) > 0)
        {
            // the newest one gets added again on their side
            array_pop(_foes);
        }
        var _bans = [];
        for (var k = 0; k < array_length(mp_deck); k++)
        {
            if (mp_ban_cards[k])
            {
                array_push(_bans, k);
            }
        }
        var _gone = [];
        for (var k = 0; k < global.amogu_total; k++)
        {
            if (variable_struct_exists(mp_taken, "a" + string(k)))
            {
                array_push(_gone, k);
            }
        }
        mp_send(_p.sock,
        {
            t: "lj",
            o: mp_opt,
            r: mp_round,
            s: mp_seed_now,
            m: mp_mode,
            w: global.mp_map,
            k: obj_amogu_ui.foe_last,
            x: global.mp_sp,
            h: mp_have,
            bc: _bans,
            bf: mp_foe_names(mp_ban_foes),
            f: mp_foe_names(_foes),
            g: _gone,
            n: global.amongu,
            l: mp_less,
            d: _p.brk ? 0 : 1
        });
        _p.wait = false;
        _any = true;
    }
    if (_any)
    {
        mp_tell_list();
    }
};

mp_late_in = function(arg0)
{
    var _have = [];
    for (var i = 0; i < array_length(mp_deck); i++)
    {
        _have[i] = (i < array_length(arg0.h)) ? floor(mp_num(arg0.h[i], 0, 0, 99)) : 0;
    }
    mp_begin(arg0.s, floor(mp_num(arg0.m, 1, 0, 2)), floor(mp_num(arg0.w, 0, 0, array_length(mp_map_names) - 1)));
    mp_have = _have;
    for (var i = 0; i < min(array_length(arg0.bc), 100); i++)
    {
        mp_ban_cards[floor(mp_num(arg0.bc[i], 0, 0, array_length(mp_deck) - 1))] = true;
    }
    mp_ban_foes = mp_foe_read(arg0.bf);
    mp_less = mp_num(arg0.l, -1, -1, 100000);
    mp_lj =
    {
        r: arg0.r,
        foes: mp_foe_read(arg0.f),
        down: arg0.d == 1,
        n: arg0.n
    };
    mp_next =
    {
        r: arg0.r,
        s: arg0.s,
        k: floor(mp_num(arg0.k, -1, -1, 13)),
        x: floor(mp_num(arg0.x, -1, -1, 99)),
        w: arg0.w
    };
    for (var i = 0; i < min(array_length(arg0.g), 500); i++)
    {
        array_push(mp_late,
        {
            i: arg0.g[i],
            n: arg0.n
        });
    }
};

// waits for the start of the run to be over, then jumps to the round the others are in
mp_lj_tick = function()
{
    if (mp_lj == undefined || room != Skeld || wipe_on || !instance_exists(obj_amogu_ui) || !instance_exists(obj_player))
    {
        exit;
    }
    if (global.intro_active || obj_player.intro_freeze > 0 || mp_next == undefined)
    {
        exit;
    }
    var _same = mp_next.r == mp_lj.r;
    if (mp_vote != undefined && _same)
    {
        // they are voting already. we get in when its done
        exit;
    }
    var _j = mp_lj;
    mp_lj = undefined;
    if (mp_next.r <= 1)
    {
        for (var i = 0; i < array_length(mp_late); i++)
        {
            mp_gone(mp_late[i].i, false);
        }
        global.amongu = _j.n;
        if (array_length(mp_late) > 0)
        {
            global.amongu = mp_late[array_length(mp_late) - 1].n;
        }
        mp_late = [];
        mp_next = undefined;
        if (_j.down)
        {
            mp_go_ghost();
        }
        exit;
    }
    mp_lj_down = _j.down && _same;
    with (obj_amogu)
    {
        instance_destroy();
    }
    global.amongu = 0;
    with (obj_amogu_ui)
    {
        foes_here = _j.foes;
        round_number = other.mp_next.r - 1;
        hud_last = 0;
        foe_transition = 0;
    }
};

// ================= A NEW HOST =================
mp_host_pid = 0;
mp_heir = undefined;
mp_heir_nap = false;
mp_heir_late = undefined;
mp_heir_wake = 0;

// the server says we are the host now
mp_heir_tick = function()
{
    mp_heir_wake = mp_paused ? 0 : (mp_heir_wake + 1);
    if (mp_heir_late != undefined && mp_heir_wake > 2)
    {
        var _late = mp_heir_late;
        mp_heir_late = undefined;
        mp_heir_sync(_late);
    }
    if (mp_heir == undefined)
    {
        exit;
    }
    mp_heard = current_time;
    if (mp_phase == "join" || mp_phase == "off")
    {
        mp_heir = undefined;
        mp_quit("the host left");
        exit;
    }
    // not in the middle of loading or between 2 rounds
    if (global.mp_on && (wipe_on || mp_next != undefined || mp_lj != undefined || global.mp_coming_back || (room != Skeld && room != BOSS)))
    {
        exit;
    }
    if (global.mp_on && mp_paused)
    {
        // everything is asleep in a pause, so wake it up for a moment. after a 3 2 1 that already runs it wakes up by itself
        if (mp_unpause <= 0)
        {
            mp_pause(false);
            mp_heir_nap = true;
        }
        exit;
    }
    var _d = mp_heir;
    mp_heir = undefined;
    mp_host = true;
    mp_sock = 99998;
    mp_rl_room = _d.id;
    mp_code = mp_clean(_d.c, 5);
    mp_lob_name = mp_clean(_d.i.l, 20);
    mp_lob_priv = _d.i.h == 1;
    mp_cap = floor(mp_num(_d.i.x, 8, 2, 8));
    mp_next_id = 1;
    for (var i = 0; i < array_length(mp_scores); i++)
    {
        mp_next_id = max(mp_next_id, mp_scores[i].pid + 1);
    }
    var _known = [];
    for (var i = array_length(mp_list) - 1; i >= 0; i--)
    {
        var _p = mp_list[i];
        mp_next_id = max(mp_next_id, _p.pid + 1);
        if (_p.pid == mp_me)
        {
            _p.sock = -1;
            continue;
        }
        if (_p.cid > 0 && array_contains(_d.g, _p.cid))
        {
            _p.sock = mp_far + _p.cid;
            _p.heard = current_time;
            array_push(_known, _p.cid);
        }
        else
        {
            mp_undress(_p);
            array_delete(mp_list, i, 1);
        }
    }
    // somebody who was still connecting: they get removed and can try again
    for (var i = 0; i < array_length(_d.g); i++)
    {
        if (!array_contains(_known, _d.g[i]))
        {
            array_push(mp_list, mp_new(mp_next_id, mp_far + _d.g[i]));
            mp_next_id++;
        }
    }
    mp_host_pid = mp_me;
    blip(snd_ding, 1);
    mp_tell_list();
    if (global.mp_on)
    {
        mp_heir_game();
    }
    if (mp_heir_nap && global.mp_on && !mp_over)
    {
        // the old host left in a pause: 3 2 1 and everybody goes on
        mp_pause(true);
        mp_pause_ask();
    }
    mp_heir_nap = false;
    mp_say("THE HOST LEFT. U ARE THE HOST NOW");
};

mp_heir_game = function()
{
    global.mp_client = false;
    // the shared foes keep their numbers, new ones get higher ones
    for (var i = 0; i < 4; i++)
    {
        with (mp_foe_types[i])
        {
            if (variable_instance_exists(id, "mp_no"))
            {
                other.mp_foe_n = max(other.mp_foe_n, mp_no);
            }
        }
    }
    if (mp_vote != undefined)
    {
        var _stages = [3, 4, 1, 2];
        mp_vote_stage = _stages[mp_vote.evil];
    }
    mp_taken = {};
    if (room != Skeld || global.mp_arena || mp_over)
    {
        exit;
    }
    var _here = [];
    with (obj_amogu)
    {
        if (!collected && variable_instance_exists(id, "mp_id"))
        {
            array_push(_here, mp_id);
        }
    }
    var _gone = [];
    for (var i = 0; i < global.amogu_total; i++)
    {
        if (!array_contains(_here, i))
        {
            variable_struct_set(mp_taken, "a" + string(i), true);
            array_push(_gone, i);
        }
    }
    if (!instance_exists(obj_amogu_ui) || obj_amogu_ui.foe_transition == 0 || global.amongu > 0)
    {
        global.amongu = array_length(_here);
    }
    mp_all(
    {
        t: "hs",
        r: mp_round,
        g: _gone,
        n: global.amongu
    });
};

// a new host tells us what is left. what only we saw being taken gets sent again
mp_heir_sync = function(arg0)
{
    if (mp_paused && global.mp_on)
    {
        // our amogus are asleep, so we would think they are all gone
        mp_heir_late = arg0;
        exit;
    }
    if (!global.mp_on || mp_next != undefined || mp_lj != undefined || arg0.r != mp_round || room != Skeld)
    {
        exit;
    }
    global.amongu = floor(mp_num(arg0.n, global.amongu, 0, 1000));
    var _here = [];
    with (obj_amogu)
    {
        if (!collected && variable_instance_exists(id, "mp_id"))
        {
            array_push(_here, mp_id);
        }
    }
    for (var i = 0; i < global.amogu_total; i++)
    {
        var _gone = array_contains(arg0.g, i);
        var _mine = array_contains(_here, i);
        if (_gone && _mine)
        {
            mp_gone(i, false);
        }
        else if (!_gone && !_mine)
        {
            mp_send(mp_sock,
            {
                t: "take",
                r: mp_round,
                i: i
            });
        }
    }
};
