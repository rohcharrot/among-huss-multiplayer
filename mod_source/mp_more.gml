// ================= LAST MAN STANDING =================
mp_lms = false;
mp_lms_wait = 0;
mp_lms_time = 0;
mp_lms_who = "";
// everybody has their own song: crewmate, luigi, susie, sans
mp_lms_songs = [mus_lms, mus_lms_luigi, mus_lms_susie, mus_lms_sans, mus_lms];
mp_lms_song = mus_lms;
mp_bx = -9999;
mp_by = -9999;
mp_help = 0;
mp_help_who = "";

mp_music = function(arg0)
{
    for (var i = 0; i < array_length(all_sounds); i++)
    {
        if (is_music(all_sounds[i]) && !array_contains(mp_lms_songs, all_sounds[i]))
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
    for (var i = 0; i < 4; i++)
    {
        audio_stop_sound(mp_lms_songs[i]);
    }
    mp_music(arg0 ? 0 : 1);
    if (arg0)
    {
        audio_play_sound(mp_lms_song, 100, true);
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
            mp_lms_song = mp_lms_songs[clamp(_who.who, 0, 4)];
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
mp_set_on = false;
mp_pm_at = 0;
mp_pm_go = "";
mp_pm_ask = false;
mp_pm_quit = false;
mp_pm_info = undefined;
mp_pm_small = -1;
mp_pm_in = 0;
mp_pm_card = 0;
mp_pm_last = 0;
mp_pm_key = "";
mp_pm_page = 0;
mp_pm_cy = 0;
mp_pm_sel = 0;

// "leave" asks if u are sure, "pause" is the paused game, "menu" is esc while the game keeps going
mp_pm_kind = function()
{
    if (mp_esc)
    {
        return (mp_paused || mp_pm_ask) ? "leave" : "menu";
    }
    return "pause";
};
// what u can pick while its paused
mp_pm_items = function()
{
    switch (mp_pm_kind())
    {
        case "leave":
            return ["LEAVE", "GO BACK"];
        case "menu":
            var _i = ["KEEP PLAYING"];
            if (mp_host)
            {
                array_push(_i, "PAUSE");
            }
            if (mp_meet == undefined)
            {
                array_push(_i, "SETTINGS");
            }
            array_push(_i, "LEAVE");
            return _i;
    }
    return mp_host ? ["KEEP PLAYING", "SETTINGS", "LEAVE"] : ["SETTINGS", "LEAVE"];
};
mp_pm_y = function(arg0)
{
    return (display_get_gui_height() * 0.5) + (arg0 * 74);
};
mp_pm_do = function(arg0)
{
    switch (arg0)
    {
        case "KEEP PLAYING":
            if (mp_paused)
            {
                mp_pause_ask();
            }
            mp_esc = false;
            break;
        case "GO BACK":
            if (mp_paused)
            {
                mp_esc = false;
            }
            mp_pm_ask = false;
            break;
        case "PAUSE":
            if (!mp_paused)
            {
                mp_pause_ask();
            }
            break;
        case "SETTINGS":
            mp_set_open();
            break;
        case "LEAVE":
            mp_esc = true;
            mp_pm_ask = true;
            break;
        case "QUIT":
            mp_pm_quit = true;
            break;
    }
};
mp_pm_tick = function()
{
    if (mp_pm_go != "")
    {
        var _go = mp_pm_go;
        mp_pm_go = "";
        mp_pm_do(_go);
        exit;
    }
    var _i = mp_pm_items();
    var _n = array_length(_i);
    var _key = mp_pm_kind();
    if (_key != mp_pm_key)
    {
        mp_pm_key = _key;
        mp_pm_at = 0;
        mp_pm_page = 0;
        mp_pm_sel = 0;
        exit;
    }
    mp_pm_at = clamp(mp_pm_at, 0, _n - 1);
    var _was = mp_pm_at;
    if (global.tap(38) || global.tap(87))
    {
        mp_pm_at = ((mp_pm_at + _n) - 1) % _n;
    }
    if (global.tap(40) || global.tap(83))
    {
        mp_pm_at = (mp_pm_at + 1) % _n;
    }
    var _click = false;
    for (var i = 0; i < _n; i++)
    {
        if (global.mouse_gx() < 540 && abs(global.mouse_gy() - mp_pm_y(i)) < 35)
        {
            if (global.mouse_gx() != mp_mx || global.mouse_gy() != mp_my)
            {
                mp_pm_at = i;
            }
            if (global.click(1))
            {
                mp_pm_at = i;
                _click = true;
            }
        }
    }
    if (mp_pm_at != _was)
    {
        mp_pm_sel = 0;
        blip(snd_menuclick, 1);
    }
    mp_mx = global.mouse_gx();
    mp_my = global.mouse_gy();
    if (_click || global.tap(13))
    {
        // next frame, or the same enter also says yes to leaving
        mp_pm_go = _i[mp_pm_at];
        if (_key == "leave" && mp_pm_go == "LEAVE")
        {
            mp_pm_go = "QUIT";
        }
        blip(snd_menuclick, 1.3);
    }
};

// what the picture on the right says about the run
mp_pm_look = function()
{
    mp_pm_info = undefined;
    if (!instance_exists(obj_player))
    {
        exit;
    }
    var _i =
    {
        hp: obj_player.player_health,
        top: max(1, obj_player.max_health),
        a: "ROUND " + string(mp_round),
        b: ""
    };
    if (instance_exists(obj_knight))
    {
        _i.b = "KNIGHT HP " + string(ceil((obj_knight.knight_health / max(1, obj_knight.knight_max_health)) * 100)) + "%";
    }
    else if (room == Skeld && instance_exists(obj_amogu_ui) && instance_exists(obj_amogu))
    {
        _i.b = "AMOGU LEFT " + string(global.amongu);
    }
    mp_pm_info = _i;
};

// the frozen game as a crooked photo, u can see it fly there
mp_pm_photo = function(arg0, arg1, arg2, arg3)
{
    var _e = arg2 * arg2 * (3 - (2 * arg2));
    var _t = current_time / 1000;
    if (sprite_exists(mp_pm_small))
    {
        gpu_set_tex_filter(true);
        draw_sprite_stretched_ext(mp_pm_small, 0, -30, -20, arg0 + 60, arg1 + 40, merge_color(c_white, arg3, 0.5), 1);
        gpu_set_tex_filter(false);
    }
    var _dark = merge_color(arg3, c_black, 0.72);
    draw_set_alpha(0.5 * arg2);
    draw_rectangle_color(-30, -30, arg0 + 30, arg1 + 30, c_black, c_black, _dark, _dark, false);
    draw_set_alpha(1);
    menu_edges(arg0, arg1);
    if (!sprite_exists(mp_pause_pic))
    {
        exit;
    }
    var _x = lerp(arg0 / 2, arg0 * 0.735, _e);
    var _y = lerp(arg1 / 2, (arg1 * 0.36) + (sin(_t * 1.6) * 7), _e);
    var _s = lerp(1, 0.44, _e);
    var _r = lerp(0, -5 + (sin(_t * 1.1) * 1.2), _e);
    var _w = arg0 * _s;
    var _h = arg1 * _s;
    var _b = 18 * _e;
    draw_set_alpha(0.55 * _e);
    tilted_box(_x + (22 * _e), _y + (26 * _e), _w + _b, _h + _b, _r, 0);
    draw_set_alpha(1);
    tilted_box(_x - (9 * _e), _y + (9 * _e), _w + _b, _h + _b, _r + (_e * 2.5), arg3);
    tilted_box(_x, _y, _w + _b, _h + _b, _r, 16777215);
    var _px = _x - lengthdir_x(_w / 2, _r) - lengthdir_x(_h / 2, _r - 90);
    var _py = _y - lengthdir_y(_w / 2, _r) - lengthdir_y(_h / 2, _r - 90);
    draw_sprite_ext(mp_pause_pic, 0, _px, _py, _w / sprite_get_width(mp_pause_pic), _h / sprite_get_height(mp_pause_pic), _r, c_white, 1);
};

mp_pm_run = function(arg0, arg1, arg2, arg3)
{
    var _i = mp_pm_info;
    if (_i == undefined)
    {
        exit;
    }
    draw_set_halign(fa_left);
    var _x = (arg0 * 0.545) + ((1 - arg2) * 900);
    var _y = arg1 * 0.69;
    var _gap = min(48, 330 / _i.top);
    for (var i = 0; i < _i.top; i++)
    {
        draw_sprite_ext(spr_heart, 0, _x + 22 + (i * _gap), _y, 0.14, 0.14, 0, (i < _i.hp) ? c_white : #2D2D37, 1);
    }
    var _tx = _x + 52 + ((_i.top - 1) * _gap);
    menu_text(_tx, _y - ((_i.b == "") ? 0 : 15), _i.a, 26, 16777215);
    if (_i.b != "")
    {
        menu_text(_tx, _y + 16, _i.b, 24, merge_color(arg3, c_white, 0.55));
    }
    // every card the team has
    var _all = [];
    for (var i = 0; i < array_length(mp_deck); i++)
    {
        if (mp_have[i] > 0)
        {
            array_push(_all, i);
        }
    }
    var _n = array_length(_all);
    var _show = (_n > 15) ? 14 : _n;
    for (var k = 0; k < _show; k++)
    {
        var _d = mp_deck[_all[k]];
        var _word = _d.name + ((mp_have[_all[k]] > 1) ? (" x" + string(mp_have[_all[k]])) : "");
        menu_text(_x + 4 + ((k % 3) * 202), (arg1 * 0.775) + ((k div 3) * 31), _word, min(19, (190 * string_height("A")) / string_width(_word)), _d.tint);
    }
    if (_n > _show)
    {
        menu_text(_x + 408, (arg1 * 0.775) + 124, "+" + string(_n - _show) + " MORE", 19, 14141640);
    }
};

// the bar on the left, like the one in the main menu
mp_pm_draw = function(arg0, arg1)
{
    var _dt = min(delta_time / 1000000, 0.05);
    if ((current_time - mp_pm_last) > 250)
    {
        mp_pm_in = 0;
        mp_pm_page = 0;
        mp_pm_cy = mp_pm_y(mp_pm_at);
    }
    mp_pm_last = current_time;
    mp_pm_in = min(1, mp_pm_in + (_dt / 0.28));
    mp_pm_page += _dt;
    mp_pm_sel += _dt;
    var _open = 1 - power(1 - mp_pm_in, 3);
    var _slide = (1 - _open) * -900;
    var _t = current_time / 1000;
    var _kind = mp_pm_kind();
    var _c = (_kind == "leave") ? 2953948 : themes[(room == BOSS) ? 1 : 0];
    var _dark = merge_color(_c, c_black, 0.72);
    var _side = _slide + 660;
    draw_set_alpha(0.86);
    draw_triangle_color(_slide - 40, -30, _side + 9, -30, _slide - 40, arg1 + 30, c_black, 0, _dark, false);
    draw_triangle_color(_side + 9, -30, _side - 229, arg1 + 30, _slide - 40, arg1 + 30, c_black, _dark, _dark, false);
    draw_set_alpha(1);
    slab(_side - 231, -30, _side - 208, arg1 + 30, 238, 16777215, 16777215);
    slab(_side - 225, -30, _side - 214, arg1 + 30, 238, _c, _c);
    draw_set_halign(fa_left);
    var _word = (_kind == "leave") ? "LEAVE?" : ((_kind == "menu") ? "MENU" : "PAUSED");
    menu_text(62 + _slide, arg1 * 0.17, _word, 108 + (3 * sin(_t * 2.4)), 16777215);
    var _uy = (arg1 * 0.17) + 64;
    slab(62 + _slide, _uy, 62 + _slide + (400 * _open), _uy + 10, 6, _c, _c);
    var _say = "";
    if (_kind == "leave")
    {
        _say = mp_solo ? "ur run ends here" : ((mp_host && mp_count() > 1) ? ((mp_rl_room > 0) ? "the next player becomes the host" : "ur the host, it ends for everybody") : "the others keep playing");
        if (!mp_solo && mp_count() < 2)
        {
            _say = "ur run ends here";
        }
    }
    else if (_kind == "menu")
    {
        _say = "the game doesnt stop!!";
    }
    else if (!mp_host)
    {
        _say = "the host paused the game";
    }
    if (_say != "")
    {
        menu_text(66 + _slide, _uy + 42, _say, 25, merge_color(_c, c_white, 0.6));
    }
    // the stripe behind what u picked
    var _i = mp_pm_items();
    var _n = array_length(_i);
    var _at = clamp(mp_pm_at, 0, _n - 1);
    mp_pm_cy += ((mp_pm_y(_at) - mp_pm_cy) * min(1, _dt * 22));
    var _pop = bounce_in(mp_pm_sel / 0.22);
    var _k = 46 / string_height("A");
    var _wide = (150 + (string_width(_i[_at]) * _k)) * _open * lerp(0.6, 1, _pop);
    var _sq = 33 - min(14, abs(mp_pm_cy - mp_pm_y(_at)) * 0.3);
    if (_wide > 60)
    {
        slab(-40, (mp_pm_cy - _sq) + 9, _wide + 14, mp_pm_cy + _sq + 9, 26, 0, 0);
        slab(-40, mp_pm_cy - _sq, _wide, mp_pm_cy + _sq, 26, _dark, _c);
        slab(_wide + 10, mp_pm_cy - _sq, _wide + 17, mp_pm_cy + _sq, 26, 16777215, 16777215);
        var _go = clamp(mp_pm_sel / 0.24, 0, 1);
        credits_pic(spr_amogu, 0, _wide + 62 + (sin(_go * pi) * 46), (mp_pm_cy + 3) - (sin(_go * pi) * 34) - (abs(sin(_t * 5)) * 5), 52, (_go < 1) ? (_go * -360) : (sin(_t * 5) * 5));
    }
    draw_set_halign(fa_left);
    for (var i = 0; i < _n; i++)
    {
        var _on = i == _at;
        var _in = (1 - bounce_in((mp_pm_page - (i * 0.05)) / 0.3)) * -620;
        menu_text(66 + (_slide * (1 + (i * 0.35))) + _in + (_on ? 26 : 0), mp_pm_y(i), _i[i], _on ? 47 : 41, _on ? 16777215 : 11179670);
    }
};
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
        mp_esc = false;
        mp_pm_card = 0;
        mp_pm_look();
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
            // a tiny one for the blurry background
            var _t = surface_create(170, 96);
            surface_set_target(_t);
            draw_clear(c_black);
            gpu_set_blendenable(false);
            gpu_set_tex_filter(true);
            draw_surface_stretched(_s, 0, 0, 170, 96);
            gpu_set_tex_filter(false);
            gpu_set_blendenable(true);
            surface_reset_target();
            mp_pm_small = sprite_create_from_surface(_t, 0, 0, 170, 96, false, false, 0, 0);
            surface_free(_t);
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
        if (sprite_exists(mp_pm_small))
        {
            sprite_delete(mp_pm_small);
        }
        mp_pm_small = -1;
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
    if (!mp_esc)
    {
        mp_pm_ask = false;
    }
    if (mp_set_on)
    {
        exit;
    }
    if (!wipe_on && (mp_esc || (mp_paused && mp_unpause <= 0)))
    {
        mp_pm_tick();
        if (mp_set_on || mp_pm_quit)
        {
            exit;
        }
    }
    else
    {
        mp_pm_go = "";
    }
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
        var _dt = min(delta_time / 1000000, 0.05);
        var _back = mp_unpause > 0 && !mp_esc;
        mp_pm_card = clamp(mp_pm_card + (_back ? (-_dt / 0.4) : (_dt / 0.35)), 0, 1);
        if (mp_set_on)
        {
            // the settings draw their own bar
            if (sprite_exists(mp_pause_pic))
            {
                draw_sprite_stretched(mp_pause_pic, 0, 0, 0, arg0, arg1);
            }
            draw_set_alpha(0.6);
            draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
            draw_set_alpha(1);
        }
        else
        {
            var _c = themes[(room == BOSS) ? 1 : 0];
            mp_pm_photo(arg0, arg1, mp_pm_card, _c);
            if (_back)
            {
                draw_set_alpha(0.25);
                draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
                draw_set_alpha(1);
                draw_set_halign(fa_center);
                menu_text(arg0 / 2, arg1 * 0.3, "GET READY", 50, 16777215);
                menu_text(arg0 / 2, arg1 * 0.47, string(ceil(mp_unpause)), 130 + (150 * power(frac(mp_unpause), 3)), 5298175);
            }
            else
            {
                mp_pm_run(arg0, arg1, mp_pm_card, _c);
                mp_pm_draw(arg0, arg1);
            }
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
    return global.mp_on && (mp_have[15] > 0 || (mp_have[68] > 0 && (mp_round % 2) == 1));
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
        knight_max_health = round(1300 * (1 + (0.8 * (other.mp_count() - 1))) * (1 + (0.4 * other.mp_have[47])));
        knight_health = knight_max_health;
    }
    mp_shield = mp_have[4];
    mp_tired = 0;
    mp_rest_wait = 0;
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
    mp_tired = 0;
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
    mp_dc_reset();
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

// ---- results screen when a run ends ----
mp_scores = [];
mp_credit = -1;

mp_score_get = function(arg0)
{
    for (var i = 0; i < array_length(mp_scores); i++)
    {
        if (mp_scores[i].pid == arg0)
        {
            return mp_scores[i];
        }
    }
    var _p = mp_find(arg0);
    var _s =
    {
        pid: arg0,
        name: (_p == undefined) ? "?" : _p.name,
        n: 0
    };
    array_push(mp_scores, _s);
    return _s;
};

mp_score_add = function(arg0)
{
    var _s = mp_score_get(arg0);
    _s.n += 1;
};

// host: everybody gets the same numbers. also adds the ones who got nothing
mp_scores_pack = function()
{
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].ok)
        {
            mp_score_get(mp_list[i].pid);
        }
    }
    var _all = [];
    for (var i = 0; i < min(array_length(mp_scores), 24); i++)
    {
        array_push(_all, [mp_scores[i].pid, mp_scores[i].n, mp_scores[i].name]);
    }
    return _all;
};

mp_scores_read = function(arg0)
{
    if (!is_array(arg0))
    {
        exit;
    }
    var _all = [];
    for (var i = 0; i < min(array_length(arg0), 24); i++)
    {
        if (is_array(arg0[i]) && array_length(arg0[i]) >= 3)
        {
            array_push(_all,
            {
                pid: floor(mp_num(arg0[i][0], -1, -1, 100000)),
                n: floor(mp_num(arg0[i][1], 0, 0, 1000000)),
                name: mp_clean(string(arg0[i][2]), 12)
            });
        }
    }
    mp_scores = _all;
};

mp_results = undefined;

mp_results_make = function(arg0)
{
    mp_scores_pack();
    var _rank = [];
    array_copy(_rank, 0, mp_scores, 0, array_length(mp_scores));
    array_sort(_rank, function(arg0, arg1)
    {
        return arg1.n - arg0.n;
    });
    var _cols = [[], [], [], []];
    for (var i = 0; i < array_length(mp_deck); i++)
    {
        if (mp_have[i] > 0)
        {
            var _k = (mp_deck[i].when == 0) ? 0 : ((mp_deck[i].when == 3) ? 2 : 1);
            array_push(_cols[_k], [mp_deck[i].name, mp_have[i], mp_deck[i].tint]);
        }
    }
    // u only get past a boss round by beating the boss
    var _names = ["ROARING KNIGHT", "EVIL SCARY", "KING DICE", "MARIO"];
    var _tints = [ #E6E6FF, #FF5A5A, #C878FF, #FF6E46];
    var _beat = [0, 0, 0, 0];
    for (var i = 1; i < arg0; i++)
    {
        if (mp_was_boss(i))
        {
            _beat[(i == 16) ? 0 : (1 + (((i - 25) div 10) % 3))] += 1;
        }
    }
    for (var i = 0; i < 4; i++)
    {
        if (_beat[i] > 0)
        {
            array_push(_cols[3], [_names[i], _beat[i], _tints[i]]);
        }
    }
    mp_results =
    {
        rank: _rank,
        cols: _cols
    };
};

// back to the lobby (or the menu when alone)
mp_over_leave = function()
{
    if (!mp_over || wipe_on || !global.mp_on)
    {
        exit;
    }
    if (mp_solo)
    {
        mp_quit("");
        exit;
    }
    if (mp_host)
    {
        // the host takes everybody back, so nobody misses the next start
        mp_all(
        {
            t: "rs"
        });
    }
    global.mp_on = false;
    global.mp_client = false;
    global.mp_down = false;
    mp_over = false;
    mp_cards_reset();
    mp_phase = "lobby";
    mp_live_r = 0;
    if (mp_host)
    {
        for (var i = 0; i < array_length(mp_list); i++)
        {
            mp_list[i].wait = false;
        }
        mp_tell_list();
    }
    mp_back = true;
    mp_pick_row = 0;
    start_wipe("menu");
};

mp_over_tick = function()
{
    if (!mp_solo && mp_over_time > 2.6 && !wipe_on && mp_chat_update(1 / 60))
    {
        exit;
    }
    if (mp_over_time > 3.4 && !wipe_on && (global.tap(13) || global.click(1)))
    {
        blip(snd_menuclick, 1);
        mp_over_leave();
    }
    else if (mp_over_time > (mp_solo ? 120 : (mp_host ? 40 : 60)))
    {
        mp_over_leave();
    }
};

mp_results_draw = function(arg0, arg1)
{
    var _t = mp_over_time - 2.6;
    if (_t < 0 || mp_results == undefined)
    {
        return false;
    }
    draw_set_alpha(0.75 + (0.19 * min(1, _t * 3)));
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, #0A0812, #0A0812, #0A0812, #0A0812, false);
    var _in = min(1, _t * 3);
    draw_set_alpha(_in);
    draw_set_halign(fa_center);
    menu_text(arg0 / 2, arg1 * 0.075, "RESULTS", 58, 5298175);
    var _sub = "u got to round " + string(mp_over_round);
    if (array_length(mp_cont_used) > 0)
    {
        _sub += (" with " + string(array_length(mp_cont_used)) + ((array_length(mp_cont_used) == 1) ? " continue" : " continues"));
    }
    if (global.killer != "")
    {
        _sub += ((mp_solo ? "   -   killed by " : "   -   u got killed by ") + global.killer);
    }
    menu_text(arg0 / 2, arg1 * 0.145, _sub, 22, 16777215);
    // who got the most
    var _x1 = arg0 * 0.035;
    var _x2 = arg0 * 0.35;
    var _y = arg1 * 0.215;
    draw_set_halign(fa_left);
    menu_text(_x1, _y, "MOST AMOGUS", 24, 11819775);
    var _rank = mp_results.rank;
    var _n = min(array_length(_rank), 10);
    var _step = min(62, (arg1 * 0.67) / max(1, _n));
    var _most = (_n > 0) ? max(1, _rank[0].n) : 1;
    _y += (24 + (_step / 2));
    var _place = 1;
    for (var i = 0; i < _n; i++)
    {
        var _s = _rank[i];
        // same amount, same place
        if (i > 0 && _s.n < _rank[i - 1].n)
        {
            _place = i + 1;
        }
        var _show = clamp((_t * 4) - 1 - (i * 0.5), 0, 1);
        var _tint = (_place == 1) ? #FFD23C : ((_place == 2) ? #D2DCE6 : ((_place == 3) ? #E69650 : #9696AA));
        draw_set_alpha(_show * 0.28);
        draw_set_color(_tint);
        draw_rectangle(_x1, _y - (_step * 0.43), _x1 + ((_x2 - _x1) * max(0.02, (_s.n / _most) * _show)), _y + (_step * 0.43), false);
        draw_set_alpha(_show);
        draw_set_halign(fa_left);
        menu_text(_x1 + 10, _y, "#" + string(_place), 24, _tint);
        var _p = mp_find(_s.pid);
        if (_p != undefined && sprite_exists(_p.spr))
        {
            gpu_set_tex_filter(true);
            mp_draw_who(_p, _x1 + 84, _y, 0.36, 0, c_white, _show);
            gpu_set_tex_filter(false);
        }
        menu_text(_x1 + 116, _y, _s.name + ((_p == undefined) ? " (left)" : ""), 22, (_s.pid == mp_me) ? 5298175 : 16777215);
        draw_set_halign(fa_right);
        menu_text(_x2 - 42, _y, string(_s.n), 26, _tint);
        mp_fit(spr_amogu, _x2 - 20, _y, 30);
        _y += _step;
    }
    // what the team had
    var _heads = ["UPGRADES", "CURSES", "GREATER CURSES", "BOSSES BEATEN"];
    var _tints = [ #6EFF96, #FF5A5A, #D246FF, #FFD23C];
    draw_set_halign(fa_left);
    for (var k = 0; k < 4; k++)
    {
        var _x = arg0 * (0.385 + (k * 0.153));
        var _list = mp_results.cols[k];
        var _count = array_length(_list);
        draw_set_alpha(clamp((_t * 4) - 1 - k, 0, 1));
        _y = arg1 * 0.215;
        menu_text(_x, _y, _heads[k], 20, _tints[k]);
        draw_set_color(_tints[k]);
        draw_rectangle(_x, _y + 16, _x + (arg0 * 0.138), _y + 18, false);
        _y += 40;
        if (_count == 0)
        {
            menu_text(_x, _y, "none", 16, 9474192);
        }
        var _gap = min(25, (arg1 * 0.64) / max(1, _count));
        for (var i = 0; i < _count; i++)
        {
            menu_text(_x, _y, _list[i][0] + ((_list[i][1] > 1) ? (" x" + string(_list[i][1])) : ""), 15, _list[i][2]);
            _y += _gap;
        }
    }
    draw_set_halign(fa_center);
    if (mp_over_time > 3.4)
    {
        draw_set_alpha(0.7 + (0.3 * sin(current_time / 250)));
        menu_text(arg0 / 2, arg1 * 0.955, mp_solo ? "ENTER OR CLICK: BACK TO THE MENU" : (mp_host ? "ENTER OR CLICK: EVERYBODY BACK TO THE LOBBY" : "ENTER OR CLICK: BACK TO THE LOBBY"), 22, 16777215);
    }
    draw_set_alpha(1);
    if (!mp_solo)
    {
        mp_chat_draw(arg0, arg1);
    }
    return true;
};
