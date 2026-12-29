// ================= LAST MAN STANDING =================
mp_lms = false;
mp_lms_wait = 0;
mp_lms_time = 0;
mp_lms_who = "";
mp_bx = -9999;
mp_by = -9999;
mp_help = 0;
mp_help_who = "";

mp_music = function(arg0)
{
    for (var i = 0; i < array_length(all_sounds); i++)
    {
        if (is_music(all_sounds[i]) && all_sounds[i] != mus_lms)
        {
            var _on = (global.mp_arena && all_sounds[i] == mus_cacophony) ? 0 : arg0;
            audio_sound_gain(all_sounds[i], base_volume[i] * music_volume * _on, 500);
        }
    }
};

mp_lms_set = function(arg0)
{
    mp_lms_wait = 0;
    if (arg0 == mp_lms)
    {
        exit;
    }
    mp_lms = arg0;
    mp_lms_time = 0;
    audio_stop_sound(mus_lms);
    mp_music(arg0 ? 0 : 1);
    if (arg0)
    {
        audio_play_sound(mus_lms, 100, true);
        global.fx_shake(14, 0.5);
    }
};

mp_lms_tick = function(arg0)
{
    var _up = 0;
    var _who = undefined;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].ok && (mp_list[i].flags & 2) == 0)
        {
            _up++;
            _who = mp_list[i];
        }
    }
    var _want = _up == 1 && mp_count() >= 2 && mp_vote == undefined && !mp_over;
    mp_lms_time += arg0;
    if (_want == mp_lms)
    {
        mp_lms_wait = 0;
        exit;
    }
    // flags arrive a moment late, so dont believe them right away
    mp_lms_wait += arg0;
    if (mp_lms_wait > 0.4)
    {
        if (_want)
        {
            mp_lms_who = (_who.pid == mp_me) ? "U ARE" : (_who.name + " IS");
        }
        mp_lms_set(_want);
    }
};

// ================= PAUSE (host only) =================
mp_paused = false;
mp_pause_pic = -1;
mp_pause_at = 0;
mp_pause_speed = 60;
mp_unpause = 0;
mp_pause = function(arg0)
{
    if (arg0 == mp_paused)
    {
        // paused again while still counting down
        mp_unpause = 0;
        exit;
    }
    mp_paused = arg0;
    mp_unpause = 0;
    if (arg0)
    {
        mp_pause_at = current_time;
        mp_pause_speed = game_get_speed(gamespeed_fps);
        game_set_speed(60, gamespeed_fps);
        if (surface_exists(application_surface))
        {
            var _w = surface_get_width(application_surface);
            var _h = surface_get_height(application_surface);
            var _s = surface_create(_w, _h);
            surface_set_target(_s);
            draw_clear(c_black);
            gpu_set_blendenable(false);
            draw_surface(application_surface, 0, 0);
            gpu_set_blendenable(true);
            draw_hud_picture(_w, _h);
            surface_reset_target();
            mp_pause_pic = sprite_create_from_surface(_s, 0, 0, _w, _h, false, false, 0, 0);
            surface_free(_s);
        }
        audio_pause_all();
        instance_deactivate_all(true);
        instance_activate_object(obj_discord);
    }
    else
    {
        instance_activate_all();
        audio_resume_all();
        game_set_speed(mp_pause_speed, gamespeed_fps);
        if (sprite_exists(mp_pause_pic))
        {
            sprite_delete(mp_pause_pic);
        }
        mp_pause_pic = -1;
        var _lost = current_time - mp_pause_at;
        with (obj_intro)
        {
            music_start_time += _lost;
            music_title_time += _lost;
        }
    }
    blip(snd_cut, arg0 ? 1.1 : 1.4);
};

mp_pause_ask = function()
{
    if (!mp_host || !global.mp_on || mp_over || wipe_on || mp_unpause > 0 || (room != Skeld && room != BOSS))
    {
        exit;
    }
    mp_esc = false;
    mp_all(
    {
        t: "pz",
        o: mp_paused ? 0 : 1
    });
    if (mp_paused)
    {
        mp_unpause_go();
    }
    else
    {
        mp_pause(true);
    }
};

// 3 2 1 before it moves again
mp_unpause_go = function()
{
    if (mp_paused && mp_unpause <= 0)
    {
        mp_unpause = 3;
        mp_esc = false;
        blip(snd_menuclick, 1);
    }
};

mp_unpause_tick = function(arg0)
{
    if (!mp_paused || mp_unpause <= 0)
    {
        exit;
    }
    var _was = ceil(mp_unpause);
    mp_unpause -= arg0;
    if (mp_unpause <= 0)
    {
        mp_pause(false);
    }
    else if (ceil(mp_unpause) != _was)
    {
        blip(snd_menuclick, 1 + (0.2 * (3 - ceil(mp_unpause))));
    }
};

mp_pause_keys = function()
{
    if (mp_host && !mp_over)
    {
        var _click = global.click(1) && abs(global.mouse_gx() - (display_get_gui_width() - 46)) < 26 && abs(global.mouse_gy() - ((room == BOSS) ? 110 : 46)) < 26;
        if (keyboard_check_pressed(ord("P")) || _click)
        {
            mp_pause_ask();
        }
    }
    // the normal esc needs a living player object, and those are asleep now
    if (mp_paused && global.tap(27))
    {
        mp_esc = !mp_esc;
    }
};

mp_pause_draw = function(arg0, arg1)
{
    if (mp_paused)
    {
        if (sprite_exists(mp_pause_pic))
        {
            draw_sprite_stretched(mp_pause_pic, 0, 0, 0, arg0, arg1);
        }
        draw_set_alpha((mp_unpause > 0) ? 0.2 : 0.6);
        draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
        draw_set_alpha(1);
        if (mp_unpause > 0)
        {
            draw_set_halign(fa_center);
            menu_text(arg0 / 2, arg1 * 0.3, "GET READY", 50, 16777215);
            menu_text(arg0 / 2, arg1 * 0.47, string(ceil(mp_unpause)), 130 + (150 * power(frac(mp_unpause), 3)), 5298175);
        }
        else if (!mp_esc)
        {
            draw_set_halign(fa_center);
            menu_text(arg0 / 2, arg1 * 0.44, "PAUSED", 110, 16777215);
            menu_text(arg0 / 2, arg1 * 0.58, mp_host ? "P: KEEP PLAYING     ESC: LEAVE" : "the host paused the game     ESC: LEAVE", 28, 5298175);
        }
    }
    if (mp_host && !mp_over && !mp_esc)
    {
        var _x = arg0 - 46;
        var _y = (room == BOSS) ? 110 : 46;
        slab(_x - 24, _y - 24, _x + 22, _y + 24, 6, 2624528, 2624528);
        if (mp_paused)
        {
            draw_triangle_color(_x - 9, _y - 13, _x - 9, _y + 13, _x + 13, _y, c_white, c_white, c_white, false);
        }
        else
        {
            draw_rectangle_color(_x - 10, _y - 12, _x - 4, _y + 12, c_white, c_white, c_white, c_white, false);
            draw_rectangle_color(_x + 4, _y - 12, _x + 10, _y + 12, c_white, c_white, c_white, c_white, false);
        }
    }
};

// ================= ENEMY STACKING =================
// a foe that is already here got picked again: bring a second chaser
global.mp_stack = function(arg0, arg1)
{
    if (arg0.foe_now.enemy == obj_flowery)
    {
        var _n = 0;
        for (var i = 0; i < array_length(arg0.foes_here); i++)
        {
            if (arg0.foes_here[i] == obj_flowery)
            {
                _n++;
            }
        }
        if (_n < 4)
        {
            arg0.make_foe(obj_flowery, arg1, true);
            array_push(arg0.foes_here, obj_flowery);
            mp_say("ANOTHER FLOWERY SHOWED UP");
            exit;
        }
    }
    if (arg0.foe_now.enemy == obj_mp_husk)
    {
        if (instance_number(obj_mp_husk) < 4)
        {
            arg0.make_foe(obj_mp_husk, arg1, false);
            array_push(arg0.foes_here, obj_mp_husk);
            mp_say("ANOTHER HUSK FOLLOWS U");
            exit;
        }
    }
    var _two = ((arg0.round_number % 2) == 0) ? [obj_yharon, obj_eyeofcthulu] : [obj_eyeofcthulu, obj_yharon];
    if (arg0.foe_now.enemy == obj_yharon)
    {
        _two = [obj_yharon, obj_eyeofcthulu];
    }
    for (var k = 0; k < 2; k++)
    {
        var _have = 0;
        for (var i = 0; i < array_length(arg0.foes_here); i++)
        {
            var _f = arg0.foes_here[i];
            if (_f == _two[k] || (_f == obj_eyeofcthuluMAD && _two[k] == obj_eyeofcthulu))
            {
                _have++;
            }
        }
        if (_have < 2 && !mp_foe_banned(_two[k]))
        {
            arg0.make_foe(_two[k], arg1, false);
            array_push(arg0.foes_here, _two[k]);
            mp_say("ANOTHER " + ((_two[k] == obj_yharon) ? "YHARON" : "EYE OF CTHULHU") + " SHOWED UP");
            exit;
        }
    }
};

global.mp_flowery_apart = function(arg0)
{
    with (obj_flowery)
    {
        if (id != arg0)
        {
            var _d = point_distance(x, y, arg0.x, arg0.y);
            if (_d < 90)
            {
                var _dir = (_d < 1) ? random(360) : point_direction(x, y, arg0.x, arg0.y);
                arg0.x += lengthdir_x((90 - _d) * 0.08, _dir);
                arg0.y += lengthdir_y((90 - _d) * 0.08, _dir);
            }
        }
    }
};

// chasers push each other away so they never sit in one spot
mp_spread = function()
{
    var _all = [];
    with (obj_tinkywinky)
    {
        // the first tinky winky goes where he wants, the others make space
        array_push(_all, [id, array_length(_all) > 0]);
    }
    with (obj_yharon)
    {
        if (state == "idle")
        {
            array_push(_all, [id, true]);
        }
    }
    with (obj_eyeofcthulu)
    {
        if (!charging)
        {
            array_push(_all, [id, true]);
        }
    }
    with (obj_eyeofcthuluMAD)
    {
        if (!charging)
        {
            array_push(_all, [id, true]);
        }
    }
    for (var i = 0; i < array_length(_all); i++)
    {
        if (!_all[i][1])
        {
            continue;
        }
        var _a = _all[i][0];
        for (var k = 0; k < array_length(_all); k++)
        {
            var _b = _all[k][0];
            var _d = point_distance(_a.x, _a.y, _b.x, _b.y);
            if (i != k && _d < 95)
            {
                var _dir = (_d < 1) ? (i * 97) : point_direction(_b.x, _b.y, _a.x, _a.y);
                _a.x = clamp(_a.x + lengthdir_x((95 - _d) * 0.06, _dir), 0, room_width);
                _a.y = clamp(_a.y + lengthdir_y((95 - _d) * 0.06, _dir), 0, room_height);
            }
        }
    }
};

global.mp_no_snacks = function()
{
    return global.mp_on && mp_have[15] > 0;
};

// curse: only see whats near u
global.mp_dark = function()
{
    if (global.mp_on)
    {
        mp_world_draw();
    }
    if (!global.mp_on || (mp_have[20] <= 0 && global.mp_sp != 4) || mp_vote != undefined || !instance_exists(obj_player) || obj_player.intro_freeze > 0)
    {
        exit;
    }
    var _r1 = 55;
    var _r2 = 115;
    var _x = obj_player.x;
    var _y = obj_player.y;
    for (var k = 0; k < 2; k++)
    {
        draw_primitive_begin(pr_trianglestrip);
        for (var i = 0; i <= 40; i++)
        {
            var _dir = i * 9;
            draw_vertex_color(_x + lengthdir_x((k == 0) ? _r1 : _r2, _dir), _y + lengthdir_y((k == 0) ? _r1 : _r2, _dir), c_black, (k == 0) ? 0 : 0.98);
            draw_vertex_color(_x + lengthdir_x((k == 0) ? _r2 : 1400, _dir), _y + lengthdir_y((k == 0) ? _r2 : 1400, _dir), c_black, 0.98);
        }
        draw_primitive_end();
    }
};

// ================= ROARING KNIGHT, TOGETHER =================
global.mp_coming_back = false;
mp_stale = false;
mp_home_at = -100000;
mp_cam = -1;
mp_carry = undefined;
mp_ghosts = [];
mp_k_pid = 0;
mp_k_inst = -4;
mp_k_queue = [];

global.mp_to_boss = function()
{
    if (!global.mp_on)
    {
        exit;
    }
    // the skeld stays exactly like this until we are done
    mp_cam = global.game_camera;
    mp_stale = true;
    room_persistent = true;
    mp_k_pid = mp_me;
    mp_k_inst = -4;
    mp_k_queue = [];
    mp_ghosts = [];
};

global.mp_boss_hp = function()
{
    if (!global.mp_on)
    {
        return 4;
    }
    var _c = mp_carry;
    mp_stats(0);
    with (obj_knight)
    {
        knight_max_health = round(860 * (1 + (0.8 * (other.mp_count() - 1))) * (1 + (0.4 * other.mp_have[47])));
        knight_health = knight_max_health;
    }
    mp_shield = mp_have[4];
    return (_c == undefined) ? 4 : max(2, _c.hp + 1);
};

global.mp_boss_over = function()
{
    if (global.mp_coming_back)
    {
        exit;
    }
    global.mp_coming_back = true;
    global.mp_down = false;
    audio_stop_all();
    game_set_speed(60, gamespeed_fps);
    room_goto(Skeld);
};

mp_back_home = function()
{
    global.mp_coming_back = false;
    mp_stale = false;
    room_persistent = false;
    global.game_camera = mp_cam;
    view_camera[1] = mp_cam;
    apply_volume();
    with (obj_intro)
    {
        music_instance = audio_play_sound(mus_cacophony, 1, true);
    }
    with (obj_player)
    {
        player_health = max_health;
        heart_gain = 0;
        image_alpha = 1;
        damage_cooldown = 3;
        pending_hit = false;
        cutscene_frozen = false;
    }
    mp_ghosts = [];
    // the knight was the whole round: nothing left to collect, so the normal
    // end of a round (cards, then the next foe) starts by itself
    with (obj_amogu)
    {
        instance_destroy();
    }
    global.amongu = 0;
    with (obj_amogu_ui)
    {
        hud_last = 0;
        foe_transition = 0;
        foe_x = 0;
        foe_time = 0;
    }
    mp_home_at = current_time;
    audio_play_sound(snd_heal, 1, false);
    mp_say("U BEAT THE ROARING KNIGHT! ROUND " + string(mp_round) + " DONE");
};

global.mp_kt = function()
{
    if (!global.mp_on)
    {
        return instance_find(obj_player, 0);
    }
    return instance_exists(mp_k_inst) ? mp_k_inst : instance_find(obj_player, 0);
};

mp_k_aim = function()
{
    mp_k_inst = instance_find(obj_player, 0);
    if (mp_k_pid != mp_me)
    {
        with (obj_mp_remote)
        {
            if (pid == other.mp_k_pid && ready)
            {
                other.mp_k_inst = id;
            }
        }
    }
};

// the part of the arena the attack happens in is the targets screen, not ours
global.mp_vwidth = function(arg0)
{
    return global.mp_on ? global.camera_normal_width : camera_get_view_width(arg0);
};
global.mp_vheight = function(arg0)
{
    return global.mp_on ? global.camera_normal_height : camera_get_view_height(arg0);
};
global.mp_vx = function(arg0)
{
    var _t = global.mp_kt();
    return (global.mp_on && _t != -4) ? (_t.x - (global.camera_normal_width / 2)) : camera_get_view_x(arg0);
};
global.mp_vy = function(arg0)
{
    var _t = global.mp_kt();
    return (global.mp_on && _t != -4) ? (_t.y - (global.camera_normal_height / 2)) : camera_get_view_y(arg0);
};

global.mp_k_ready = function(arg0)
{
    return (!global.mp_on || mp_host) ? arg0 : (array_length(mp_k_queue) > 0);
};

global.mp_k_pick = function(arg0)
{
    if (!global.mp_on)
    {
        return arg0.pick_attack();
    }
    if (mp_host)
    {
        var _can = [];
        for (var i = 0; i < array_length(mp_list); i++)
        {
            if (mp_list[i].ok && mp_list[i].seen && (mp_list[i].flags & 2) == 0)
            {
                array_push(_can, mp_list[i].pid);
            }
        }
        mp_k_pid = (array_length(_can) > 0) ? _can[irandom(array_length(_can) - 1)] : mp_me;
        mp_k_aim();
        var _a = arg0.pick_attack();
        var _s = irandom_range(1, 2000000000);
        arg0.kr_state = _s;
        mp_all(
        {
            t: "ka",
            a: _a,
            p: mp_k_pid,
            s: _s,
            x: round(arg0.x),
            y: round(arg0.y)
        });
        return _a;
    }
    var _m = mp_k_queue[0];
    array_delete(mp_k_queue, 0, 1);
    mp_k_pid = _m.p;
    mp_k_aim();
    arg0.x = _m.x;
    arg0.y = _m.y;
    arg0.kr_state = _m.s;
    return _m.a;
};

global.mp_k_hurt = function(arg0, arg1, arg2)
{
    if (global.mp_on)
    {
        arg1 = mp_slay(arg1);
    }
    if (!global.mp_on || mp_host)
    {
        arg0.knight_health = max(0, arg0.knight_health - arg1);
        exit;
    }
    mp_send(mp_sock, 
    {
        t: "kh",
        d: arg1
    });
};

mp_boss_tick = function()
{
    mp_k_aim();
    with (obj_knight)
    {
        if (!other.mp_host && fight_active)
        {
            // fell behind: drop what we are doing and catch up
            if (array_length(other.mp_k_queue) > 1)
            {
                array_delete(other.mp_k_queue, 0, array_length(other.mp_k_queue) - 1);
                if (intro_state != 7)
                {
                    back_to_orbit();
                }
            }
            if (variable_instance_exists(id, "mp_x") && intro_state == 7)
            {
                x = lerp(x, mp_x, 0.25);
                y = lerp(y, mp_y, 0.25);
            }
        }
    }
};

mp_more_reset = function()
{
    if (mp_paused)
    {
        mp_pause(false);
    }
    mp_lms_set(false);
    mp_extra_reset();
    mp_foes_reset();
    mp_help = 0;
    mp_bx = -9999;
    mp_k_queue = [];
    global.mp_coming_back = false;
};
