// ================= MODS =================
// a mod is one json file: cards, enemies and new pictures. its only data, never code, so a bad one cant do much.
// folders next to the game (mods/<name>/mod.json) are for making ur own. the mod browser saves into the save folder
mp_md_url = "https://raw.githubusercontent.com/rohcharrot/among-huss-multiplayer/main/market/";
mp_md_base = array_length(mp_deck);
mp_md_objs = [obj_mp_mod0, obj_mp_mod1, obj_mp_mod2, obj_mp_mod3, obj_mp_mod4, obj_mp_mod5, obj_mp_mod6, obj_mp_mod7];
mp_md_all = [];
mp_md_got = [];
mp_md_on = [];
mp_md_key = "";
mp_md_now = "";
mp_md_foe = [];
mp_md_fx = {};
mp_md_junk = [];
mp_md_kept = [];
mp_md_index = undefined;
mp_md_ask = -1;
mp_md_why = "";
mp_md_get = [];
mp_md_need = [];
mp_md_tmp = 0;
mp_md_note = "";
mp_md_note_time = 0;
mp_mdp = undefined;

mp_md_say = function(arg0)
{
    mp_md_note = arg0;
    mp_md_note_time = 6;
};

// only names that are safe as a file name
mp_md_id_ok = function(arg0)
{
    if (!is_string(arg0) || arg0 == "" || string_length(arg0) > 24)
    {
        return false;
    }
    for (var i = 1; i <= string_length(arg0); i++)
    {
        if (string_pos(string_char_at(arg0, i), "abcdefghijklmnopqrstuvwxyz0123456789-_") == 0)
        {
            return false;
        }
    }
    return true;
};

mp_md_str = function(arg0, arg1, arg2, arg3)
{
    var _v = mp_clean(variable_struct_get(arg0, arg1), arg3);
    return (_v == "") ? arg2 : _v;
};

mp_md_val = function(arg0, arg1, arg2, arg3, arg4)
{
    return mp_num(variable_struct_get(arg0, arg1), arg2, arg3, arg4);
};

// "#RRGGBB"
mp_md_col = function(arg0, arg1)
{
    var _t = string_upper(mp_clean(variable_struct_get(arg0, "tint"), 7));
    if (string_length(_t) != 7)
    {
        return arg1;
    }
    var _n = [];
    for (var i = 2; i <= 7; i++)
    {
        var _at = string_pos(string_char_at(_t, i), "0123456789ABCDEF");
        if (_at == 0)
        {
            return arg1;
        }
        array_push(_n, _at - 1);
    }
    return make_color_rgb((_n[0] * 16) + _n[1], (_n[2] * 16) + _n[3], (_n[4] * 16) + _n[5]);
};

mp_md_list = function(arg0, arg1, arg2)
{
    var _v = variable_struct_get(arg0, arg1);
    var _out = [];
    if (is_array(_v))
    {
        for (var i = 0; i < min(array_length(_v), arg2); i++)
        {
            if (is_struct(_v[i]))
            {
                array_push(_out, _v[i]);
            }
        }
    }
    return _out;
};

mp_md_names = function(arg0, arg1, arg2)
{
    var _v = variable_struct_get(arg0, arg1);
    if (!is_struct(_v))
    {
        return [];
    }
    var _n = variable_struct_get_names(_v);
    array_sort(_n, true);
    if (array_length(_n) > arg2)
    {
        array_resize(_n, arg2);
    }
    return _n;
};

// text of a mod.json in, what the game has to know about it out
mp_md_read = function(arg0, arg1, arg2)
{
    var _j = undefined;
    try
    {
        _j = json_parse(arg0);
    }
    catch (_bad)
    {
        return undefined;
    }
    if (!is_struct(_j) || !mp_md_id_ok(arg1))
    {
        return undefined;
    }
    var _c = array_length(mp_md_list(_j, "cards", 20));
    var _f = array_length(mp_md_list(_j, "enemies", 4));
    var _p = array_length(mp_md_names(_j, "pictures", 30));
    return { id: arg1, name: mp_md_str(_j, "name", string_upper(arg1), 24), by: mp_md_str(_j, "by", "?", 20), about: mp_md_str(_j, "about", "", 160), ver: mp_md_str(_j, "version", "1", 8), sha: sha1_string_utf8(arg0), dir: arg2, raw: _j, cards: _c, foes: _f, pics: _p, play: (_c + _f) > 0 };
};

mp_md_has = function(arg0)
{
    var _w = [];
    if (arg0.cards > 0)
    {
        array_push(_w, string(arg0.cards) + ((arg0.cards == 1) ? " card" : " cards"));
    }
    if (arg0.foes > 0)
    {
        array_push(_w, string(arg0.foes) + ((arg0.foes == 1) ? " enemy" : " enemies"));
    }
    if (arg0.pics > 0)
    {
        array_push(_w, string(arg0.pics) + ((arg0.pics == 1) ? " new picture" : " new pictures"));
    }
    return (array_length(_w) == 0) ? "nothing in it" : string_join_ext(", ", _w);
};

mp_md_find = function(arg0)
{
    for (var i = 0; i < array_length(mp_md_all); i++)
    {
        if (mp_md_all[i].id == arg0)
        {
            return mp_md_all[i];
        }
    }
    return undefined;
};

mp_md_save = function()
{
    write_text("mp_mods.txt", json_stringify({ got: mp_md_got, on: mp_md_on }));
};

mp_md_keys = function(arg0)
{
    var _k = "";
    for (var i = 0; i < array_length(arg0); i++)
    {
        var _m = mp_md_find(arg0[i]);
        _k += (arg0[i] + ":" + ((_m == undefined) ? "" : _m.sha) + "|");
    }
    return _k;
};

// look at everything thats installed
mp_md_scan = function()
{
    mp_md_all = [];
    for (var i = 0; i < array_length(mp_md_got); i++)
    {
        var _m = mp_md_read(read_text("mp_mod_" + mp_md_got[i] + ".json"), mp_md_got[i], "");
        if (_m != undefined)
        {
            array_push(mp_md_all, _m);
        }
    }
    if (os_type != 24)
    {
        var _dirs = [];
        var _at = file_find_first(working_directory + "mods/*", fa_directory);
        while (_at != "" && array_length(_dirs) < 60)
        {
            array_push(_dirs, _at);
            _at = file_find_next();
        }
        file_find_close();
        for (var i = 0; i < array_length(_dirs); i++)
        {
            var _id = string_lower(_dirs[i]);
            if (!mp_md_id_ok(_id) || mp_md_find(_id) != undefined || !file_exists("mods/" + _dirs[i] + "/mod.json"))
            {
                continue;
            }
            var _m = mp_md_read(read_text("mods/" + _dirs[i] + "/mod.json"), _id, "mods/" + _dirs[i] + "/");
            if (_m != undefined)
            {
                array_push(mp_md_all, _m);
            }
            else
            {
                mp_md_say("mods/" + _dirs[i] + "/mod.json has a mistake in it");
            }
        }
    }
    for (var i = array_length(mp_md_on) - 1; i >= 0; i--)
    {
        if (mp_md_find(mp_md_on[i]) == undefined)
        {
            array_delete(mp_md_on, i, 1);
        }
    }
    array_sort(mp_md_on, true);
    mp_md_key = mp_md_keys(mp_md_on);
};

// ---- pictures ----
// a picture name from the game, or a png from the mod. every png counts as a strip of arg2 pictures
mp_md_pic = function(arg0, arg1, arg2, arg3)
{
    arg1 = mp_clean(arg1, 60);
    if (string_copy(arg1, 1, 4) == "spr_")
    {
        var _s = asset_get_index(arg1);
        return (_s >= 0 && asset_get_type(arg1) == 1) ? _s : arg3;
    }
    var _file = "";
    var _pack = variable_struct_get(arg0.raw, "files");
    if (is_struct(_pack) && arg1 != "" && is_string(variable_struct_get(_pack, arg1)))
    {
        var _b = -1;
        try
        {
            _b = buffer_base64_decode(variable_struct_get(_pack, arg1));
        }
        catch (_bad)
        {
            _b = -1;
        }
        if (_b >= 0)
        {
            // only real pngs under 2 MB
            if (buffer_get_size(_b) > 24 && buffer_get_size(_b) < 2000000 && buffer_peek(_b, 0, buffer_u32) == 1196314761)
            {
                mp_md_tmp++;
                _file = "mp_modpic" + string(mp_md_tmp % 8) + ".png";
                buffer_save(_b, _file);
            }
            buffer_delete(_b);
        }
    }
    else if (arg0.dir != "" && arg1 != "" && string_pos("/", arg1) == 0 && string_pos("\\", arg1) == 0 && string_pos("..", arg1) == 0 && file_exists(arg0.dir + arg1))
    {
        _file = arg0.dir + arg1;
    }
    if (_file == "")
    {
        return arg3;
    }
    var _s = sprite_add(_file, arg2, false, true, 0, 0);
    if (string_copy(_file, 1, 9) == "mp_modpic")
    {
        file_delete(_file);
    }
    if (_s < 0 || !sprite_exists(_s))
    {
        return arg3;
    }
    if (sprite_get_width(_s) > 2048 || sprite_get_height(_s) > 2048)
    {
        sprite_delete(_s);
        return arg3;
    }
    sprite_set_offset(_s, sprite_get_width(_s) / 2, sprite_get_height(_s) / 2);
    array_push(mp_md_junk, _s);
    return _s;
};

mp_md_plain = function(arg0, arg1, arg2, arg3, arg4)
{
    // middle of the picture on that spot, no matter where its own middle is
    var _k = min(arg4 / sprite_get_width(arg0), arg4 / sprite_get_height(arg0));
    draw_sprite_ext(arg0, arg1, arg2 + ((sprite_get_xoffset(arg0) - (sprite_get_width(arg0) / 2)) * _k), arg3 + ((sprite_get_yoffset(arg0) - (sprite_get_height(arg0) / 2)) * _k), _k, _k, 0, c_white, 1);
};

// puts another picture into one of the game. same size and same hitbox, and we keep the old one
mp_md_swap = function(arg0, arg1)
{
    var _w = sprite_get_width(arg0);
    var _h = sprite_get_height(arg0);
    var _n = sprite_get_number(arg0);
    if (_n > 60 || _w > 2048 || _h > 2048 || (_w * _h * _n) > 9000000)
    {
        exit;
    }
    for (var i = 0; i < array_length(mp_md_kept); i++)
    {
        if (mp_md_kept[i][0] == arg0)
        {
            exit;
        }
    }
    var _sn = sprite_get_number(arg1);
    var _k = min(_w / sprite_get_width(arg1), _h / sprite_get_height(arg1));
    var _iw = sprite_get_width(arg1) * _k;
    var _ih = sprite_get_height(arg1) * _k;
    var _surf = surface_create(_w, _h);
    var _new = -1;
    for (var f = 0; f < _n; f++)
    {
        surface_set_target(_surf);
        draw_clear_alpha(c_black, 0);
        gpu_set_blendmode_ext(bm_one, bm_zero);
        draw_sprite_stretched(arg1, f % _sn, (_w - _iw) / 2, (_h - _ih) / 2, _iw, _ih);
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        if (_new < 0)
        {
            _new = sprite_create_from_surface(_surf, 0, 0, _w, _h, false, false, sprite_get_xoffset(arg0), sprite_get_yoffset(arg0));
        }
        else
        {
            sprite_add_from_surface(_new, _surf, 0, 0, _w, _h, false, false);
        }
    }
    surface_free(_surf);
    var _sp = sprite_get_speed(arg0);
    var _st = sprite_get_speed_type(arg0);
    var _box = [sprite_get_bbox_left(arg0), sprite_get_bbox_top(arg0), sprite_get_bbox_right(arg0), sprite_get_bbox_bottom(arg0)];
    array_push(mp_md_kept, [arg0, sprite_duplicate(arg0), _sp, _st]);
    sprite_assign(arg0, _new);
    sprite_delete(_new);
    sprite_collision_mask(arg0, false, 2, _box[0], _box[1], _box[2], _box[3], 1, 0);
    sprite_set_speed(arg0, _sp, _st);
};

// ---- turn a set of mods on ----
mp_md_clear = function()
{
    if (array_length(mp_deck) > mp_md_base)
    {
        array_delete(mp_deck, mp_md_base, array_length(mp_deck) - mp_md_base);
    }
    mp_md_foe = [];
    mp_md_fx = {};
    for (var i = 0; i < array_length(mp_md_kept); i++)
    {
        sprite_assign(mp_md_kept[i][0], mp_md_kept[i][1]);
        sprite_set_speed(mp_md_kept[i][0], mp_md_kept[i][2], mp_md_kept[i][3]);
        sprite_delete(mp_md_kept[i][1]);
    }
    mp_md_kept = [];
    for (var i = 0; i < array_length(mp_md_junk); i++)
    {
        if (sprite_exists(mp_md_junk[i]))
        {
            sprite_delete(mp_md_junk[i]);
        }
    }
    mp_md_junk = [];
};

// what a card is allowed to do: name, lowest, highest, 1 = multiplies
mp_md_does = [["speed", 0.5, 1.6, 1], ["magnet", 0.4, 3, 1], ["amogus", 0.5, 1.6, 1], ["tinky", 0.5, 1.6, 1], ["combo", 0.4, 2.5, 1], ["events", 0.3, 2.5, 1], ["dash", 0.5, 2, 1], ["hearts", -2, 2, 0], ["shield", 0, 8, 0], ["heal", 0, 3, 0], ["luck", 0, 0.4, 0], ["air", -4, 10, 0], ["safe", -0.5, 1, 0]];
mp_md_kinds = ["upgrade", "curse", "late curse", "greater curse"];
mp_md_moves = ["chase", "dash", "orbit", "wander"];

mp_md_banner = function(arg0)
{
    var _surf = surface_create(1280, 720);
    surface_set_target(_surf);
    draw_clear_alpha(c_black, 1);
    draw_set_alpha(1);
    var _a = merge_color(arg0.tint, c_black, 0.35);
    var _b = merge_color(arg0.tint, c_black, 0.8);
    draw_rectangle_color(0, 0, 1280, 720, _b, _a, _a, _b, false);
    gpu_set_tex_filter(true);
    mp_md_plain(arg0.spr, 0, 640, 330, 520);
    gpu_set_tex_filter(false);
    surface_reset_target();
    var _s = sprite_create_from_surface(_surf, 0, 0, 1280, 720, false, false, 0, 0);
    surface_free(_surf);
    array_push(mp_md_junk, _s);
    draw_set_color(c_white);
    return _s;
};

mp_md_add = function(arg0)
{
    var _j = arg0.raw;
    var _cards = mp_md_list(_j, "cards", 20);
    for (var i = 0; i < array_length(_cards) && array_length(mp_deck) < 200; i++)
    {
        var _c = _cards[i];
        var _l = variable_struct_get(_c, "text");
        var _l1 = is_array(_l) ? mp_clean((array_length(_l) > 0) ? _l[0] : "", 32) : mp_clean(_l, 32);
        var _l2 = (is_array(_l) && array_length(_l) > 1) ? mp_clean(_l[1], 32) : "";
        var _kind = max(0, array_get_index(mp_md_kinds, mp_clean(variable_struct_get(_c, "kind"), 20)));
        var _pic = mp_md_pic(arg0, variable_struct_get(_c, "picture"), 1, spr_amogu);
        var _pic2 = mp_md_pic(arg0, variable_struct_get(_c, "picture2"), 1, _pic);
        var _id = array_length(mp_deck);
        array_push(mp_deck, mp_card(mp_md_str(_c, "name", "???", 18), _l1, _l2, _pic, _pic2, mp_md_col(_c, #FFC83C), floor(mp_md_val(_c, "max", 1, 1, 5)), _kind));
        var _does = variable_struct_get(_c, "does");
        if (!is_struct(_does))
        {
            continue;
        }
        for (var k = 0; k < array_length(mp_md_does); k++)
        {
            var _d = mp_md_does[k];
            var _v = variable_struct_get(_does, _d[0]);
            if (is_numeric(_v))
            {
                if (!variable_struct_exists(mp_md_fx, _d[0]))
                {
                    variable_struct_set(mp_md_fx, _d[0], []);
                }
                array_push(variable_struct_get(mp_md_fx, _d[0]), [_id, mp_num(_v, _d[3], _d[1], _d[2])]);
            }
        }
    }
    var _foes = mp_md_list(_j, "enemies", 4);
    for (var i = 0; i < array_length(_foes) && array_length(mp_md_foe) < 8; i++)
    {
        var _e = _foes[i];
        var _n = floor(mp_md_val(_e, "frames", 1, 1, 40));
        var _new = { name: string_upper(mp_md_str(_e, "name", "???", 18)), tip: mp_md_str(_e, "tip", "dont touch it", 52), tint: mp_md_col(_e, #FF5050), spr: mp_md_pic(arg0, variable_struct_get(_e, "picture"), _n, spr_amogu), rate: mp_md_val(_e, "fps", 8, 0, 30), size: mp_md_val(_e, "size", 60, 24, 160), move: max(0, array_get_index(mp_md_moves, mp_clean(variable_struct_get(_e, "move"), 12))), speed: mp_md_val(_e, "speed", 0.7, 0.2, 1.1), hurt: floor(mp_md_val(_e, "damage", 1, 1, 2)), snd: snd_enrage, card: -1 };
        var _snd = mp_clean(variable_struct_get(_e, "sound"), 40);
        if (string_copy(_snd, 1, 4) == "snd_" && asset_get_type(_snd) == 2)
        {
            _new.snd = asset_get_index(_snd);
        }
        _new.card = mp_md_pic(arg0, variable_struct_get(_e, "banner"), 1, -1);
        if (_new.card < 0)
        {
            _new.card = mp_md_banner(_new);
        }
        else if (array_contains(mp_md_junk, _new.card))
        {
            sprite_set_offset(_new.card, 0, 0);
        }
        array_push(mp_md_foe, _new);
    }
    var _pics = mp_md_names(_j, "pictures", 30);
    for (var i = 0; i < array_length(_pics); i++)
    {
        var _old = (string_copy(_pics[i], 1, 4) == "spr_" && asset_get_type(_pics[i]) == 1) ? asset_get_index(_pics[i]) : -1;
        var _with = variable_struct_get(variable_struct_get(_j, "pictures"), _pics[i]);
        var _n = 1;
        if (is_struct(_with))
        {
            _n = floor(mp_md_val(_with, "frames", 1, 1, 60));
            _with = variable_struct_get(_with, "file");
        }
        if (_old >= 0)
        {
            var _got = mp_md_pic(arg0, _with, _n, -1);
            if (_got >= 0 && _got != _old)
            {
                mp_md_swap(_old, _got);
            }
        }
    }
};

mp_md_use = function(arg0)
{
    mp_md_clear();
    array_sort(arg0, true);
    for (var i = 0; i < array_length(arg0); i++)
    {
        var _m = mp_md_find(arg0[i]);
        if (_m == undefined)
        {
            continue;
        }
        try
        {
            mp_md_add(_m);
        }
        catch (_bad)
        {
            mp_md_say(_m.name + ": " + mp_clean(string_replace_all(string(variable_struct_get(_bad, "message")), "\n", " "), 90));
        }
    }
    mp_md_now = mp_md_keys(arg0);
    mp_cards_reset();
};

mp_md_mul = function(arg0)
{
    var _out = 1;
    var _l = variable_struct_get(mp_md_fx, arg0);
    if (_l != undefined)
    {
        for (var i = 0; i < array_length(_l); i++)
        {
            if (_l[i][0] < array_length(mp_have))
            {
                _out *= power(_l[i][1], mp_have[_l[i][0]]);
            }
        }
    }
    return clamp(_out, 0.25, 4);
};

mp_md_sum = function(arg0)
{
    var _out = 0;
    var _l = variable_struct_get(mp_md_fx, arg0);
    if (_l != undefined)
    {
        for (var i = 0; i < array_length(_l); i++)
        {
            if (_l[i][0] < array_length(mp_have))
            {
                _out += (_l[i][1] * mp_have[_l[i][0]]);
            }
        }
    }
    return _out;
};

mp_md_oldextras = mp_round_extras;
mp_round_extras = function()
{
    mp_md_oldextras();
    if (global.mp_down || !instance_exists(obj_player))
    {
        exit;
    }
    var _heal = floor(mp_md_sum("heal"));
    var _safe = min(10, mp_md_sum("shield"));
    with (obj_player)
    {
        if (_heal > 0 && player_health > 0 && player_health < max_health && !global.mp_no_snacks())
        {
            player_health = min(max_health, player_health + _heal);
            heart_gain = 0;
        }
        if (_safe > 0 && _safe > global.mp_field)
        {
            global.mp_field_go(id, _safe);
        }
    }
};

// ---- the enemies ----
global.mp_md_foes = function(arg0)
{
    for (var i = 0; i < array_length(mp_md_foe); i++)
    {
        var _f = mp_md_foe[i];
        array_push(arg0.foes, { card: _f.card, enemy: mp_md_objs[i], title: _f.name, tip: _f.tip, tint: _f.tint });
    }
};

global.mp_mod_step = function(arg0, arg1)
{
    if (arg1 >= array_length(mp_md_foe))
    {
        instance_destroy(arg0);
        exit;
    }
    var _dt = min(delta_time / 1000000, 0.05);
    var _m = id;
    var _f = mp_md_foe[arg1];
    var _live = mp_live();
    with (arg0)
    {
        if (!variable_instance_exists(id, "st"))
        {
            st = 0;
            t = 0;
            cool = 2.5;
            clock = random(10);
            dir = 0;
            ang = random(360);
            way = choose(-1, 1);
            face = 1;
            tx = x;
            ty = y;
        }
        clock += _dt;
        if (!_live)
        {
            st = 0;
            t = 0;
            cool = max(cool, 1.5);
            exit;
        }
        if (global.mp_stunned(id))
        {
            exit;
        }
        t += _dt;
        cool = max(0, cool - _dt);
        var _p = obj_player;
        var _d = point_distance(x, y, _p.x, _p.y);
        var _to = point_direction(x, y, _p.x, _p.y);
        // 1 is exactly as fast as somebody who runs without cards
        var _v = 210 * _f.speed * global.by_mode(0.85, 1, 1.12);
        var _ox = x;
        if (_f.move == 3)
        {
            if (point_distance(x, y, tx, ty) < 12 || t > 4)
            {
                t = 0;
                tx = clamp(_p.x + random_range(-260, 260), 60, room_width - 60);
                ty = clamp(_p.y + random_range(-200, 200), 60, room_height - 60);
            }
            var _td = point_direction(x, y, tx, ty);
            x += lengthdir_x(_v * _dt, _td);
            y += lengthdir_y(_v * _dt, _td);
        }
        else if (_f.move == 0)
        {
            // right after it got u, it gives u some room
            var _go = (cool > 0) ? ((_d < 220) ? (-_v * 0.5) : 0) : min(_v, _d / max(_dt, 0.001));
            x += lengthdir_x(_go * _dt, _to);
            y += lengthdir_y(_go * _dt, _to);
        }
        else
        {
            switch (st)
            {
                case 0:
                    if (_f.move == 2)
                    {
                        ang += (way * 95 * _dt);
                        var _k = 1 - power(0.08, _dt);
                        x = lerp(x, _p.x + lengthdir_x(125, ang), _k);
                        y = lerp(y, _p.y + lengthdir_y(125, ang), _k);
                    }
                    else if (_d > 170)
                    {
                        x += lengthdir_x(_v * _dt, _to);
                        y += lengthdir_y(_v * _dt, _to);
                    }
                    if (t > ((_f.move == 2) ? 3.5 : 2) && _d < 260 && cool <= 0 && !_p.in_vent)
                    {
                        st = 1;
                        t = 0;
                        dir = _to;
                        audio_sound_pitch(audio_play_sound(_f.snd, 1, false, 0.6), 1.2);
                    }
                    break;
                case 1:
                    if (t > 0.55)
                    {
                        st = 2;
                        t = 0;
                    }
                    break;
                case 2:
                    x += lengthdir_x(_v * 2.4 * _dt, dir);
                    y += lengthdir_y(_v * 2.4 * _dt, dir);
                    if (t > 0.7)
                    {
                        st = 0;
                        t = 0;
                        way = -way;
                        ang = point_direction(_p.x, _p.y, x, y);
                    }
                    break;
            }
        }
        x = clamp(x, 20, room_width - 20);
        y = clamp(y, 20, room_height - 20);
        if (abs(x - _ox) > 0.2)
        {
            face = (x > _ox) ? 1 : -1;
        }
        if (cool <= 0 && !_p.in_vent && _d < (12 + (_f.size * 0.3)))
        {
            if ((_f.hurt == 2) ? _m.mp_hit2(_f.name) : _m.mp_hit(_f.name))
            {
                cool = 3.5;
                if (_f.move != 2 && _f.move != 1)
                {
                    audio_play_sound(_f.snd, 1, false, 0.6);
                }
            }
        }
    }
};

global.mp_mod_draw = function(arg0, arg1)
{
    if (global.mp_down || arg1 >= array_length(mp_md_foe))
    {
        exit;
    }
    var _f = mp_md_foe[arg1];
    with (arg0)
    {
        if (!variable_instance_exists(id, "clock"))
        {
            exit;
        }
        var _w = sprite_get_width(_f.spr);
        var _h = sprite_get_height(_f.spr);
        var _k = min(_f.size / _w, _f.size / _h);
        var _hot = (st == 1) ? (1 + (0.18 * sin(t * 40))) : 1;
        var _y = y + (sin(clock * 3.4) * 2);
        draw_set_alpha(0.3);
        draw_ellipse_color(x - (_f.size * 0.3), y + (_f.size * 0.44), x + (_f.size * 0.3), y + (_f.size * 0.56), c_black, c_black, false);
        draw_set_alpha(1);
        var _filter = gpu_get_tex_filter();
        gpu_set_tex_filter(_w > 64);
        draw_sprite_ext(_f.spr, floor(clock * _f.rate) % sprite_get_number(_f.spr), x + ((sprite_get_xoffset(_f.spr) - (_w / 2)) * _k * face * _hot), _y + ((sprite_get_yoffset(_f.spr) - (_h / 2)) * _k * _hot), _k * face * _hot, _k * _hot, 0, (st == 1 && frac(t * 8) < 0.5) ? #FF7878 : c_white, 1);
        gpu_set_tex_filter(_filter);
    }
};

// ---- with friends: everybody gets the cards and enemies of the host ----
mp_md_told = function()
{
    var _out = [];
    for (var i = 0; i < array_length(mp_md_on); i++)
    {
        var _m = mp_md_find(mp_md_on[i]);
        if (_m != undefined && _m.play)
        {
            array_push(_out, { i: _m.id, s: _m.sha, n: _m.name });
        }
    }
    return _out;
};

// the one that is really on right now, also after the host left and we took over
mp_md_live = [];

// true = we have everything the host has
mp_md_fit = function(arg0)
{
    var _ids = [];
    var _miss = [];
    if (is_array(arg0))
    {
        for (var i = 0; i < min(array_length(arg0), 20); i++)
        {
            if (!is_struct(arg0[i]) || !mp_md_id_ok(variable_struct_get(arg0[i], "i")))
            {
                continue;
            }
            var _id = arg0[i].i;
            var _m = mp_md_find(_id);
            if (_m != undefined && _m.sha == variable_struct_get(arg0[i], "s"))
            {
                array_push(_ids, _id);
            }
            else
            {
                array_push(_miss, { id: _id, sha: mp_clean(variable_struct_get(arg0[i], "s"), 40), name: mp_md_str(arg0[i], "n", _id, 24) });
            }
        }
    }
    if (array_length(_miss) > 0)
    {
        mp_md_need = _miss;
        mp_quit("the host uses mods. getting them, wait a sec...");
        mp_md_index = undefined;
        mp_md_load();
        return false;
    }
    mp_md_live = is_array(arg0) ? arg0 : [];
    // new pictures are only for us, so they can stay
    for (var i = 0; i < array_length(mp_md_on); i++)
    {
        var _m = mp_md_find(mp_md_on[i]);
        if (_m != undefined && !_m.play)
        {
            array_push(_ids, _m.id);
        }
    }
    array_sort(_ids, true);
    if (mp_md_keys(_ids) != mp_md_now)
    {
        mp_md_use(_ids);
    }
    return true;
};

mp_md_oldfromc = mp_from_client;
mp_from_client = function(arg0, arg1)
{
    if (is_struct(arg1) && variable_struct_exists(arg1, "t") && arg1.t == "hi" && !arg0.ok && array_length(mp_md_live) > 0 && variable_struct_get(arg1, "md") != 1)
    {
        mp_send(arg0.sock,
        {
            t: "no",
            m: "the host uses mods. get the newest version of the game"
        });
        exit;
    }
    mp_md_oldfromc(arg0, arg1);
};

mp_md_oldfromh = mp_from_host;
mp_from_host = function(arg0)
{
    if (is_struct(arg0) && variable_struct_exists(arg0, "t") && arg0.t == "id" && mp_phase == "join")
    {
        if (!mp_md_fit(variable_struct_get(arg0, "md")))
        {
            exit;
        }
    }
    mp_md_oldfromh(arg0);
};

// ---- the internet part ----
mp_md_load = function()
{
    if (mp_md_ask >= 0 && mp_md_why == "list")
    {
        exit;
    }
    mp_md_get = [];
    mp_md_why = "list";
    mp_md_ask = http_get(mp_md_url + "index.json?" + string(current_time));
};

mp_md_want = function(arg0)
{
    array_push(mp_md_get, arg0);
    mp_md_next();
};

mp_md_next = function()
{
    if (mp_md_ask < 0 && array_length(mp_md_get) > 0)
    {
        mp_md_why = "mod";
        mp_md_ask = http_get(mp_md_url + "mods/" + mp_md_get[0].id + ".json?" + mp_md_get[0].sha);
    }
};

mp_md_err = "";
mp_md_async = function(arg0)
{
    if (mp_md_ask < 0 || ds_map_find_value(arg0, "id") != mp_md_ask || ds_map_find_value(arg0, "status") == 1)
    {
        exit;
    }
    var _ok = ds_map_find_value(arg0, "status") == 0 && ds_map_find_value(arg0, "http_status") == 200;
    var _text = _ok ? ds_map_find_value(arg0, "result") : "";
    _text = is_string(_text) ? _text : "";
    mp_md_ask = -1;
    if (mp_md_why == "list")
    {
        mp_md_got_list(_text);
    }
    else
    {
        var _want = mp_md_get[0];
        array_delete(mp_md_get, 0, 1);
        mp_md_got_mod(_want, _text);
    }
    mp_md_next();
};

mp_md_got_list = function(arg0)
{
    var _j = undefined;
    try
    {
        _j = json_parse(arg0);
    }
    catch (_bad)
    {
        _j = undefined;
    }
    if (!is_struct(_j))
    {
        mp_md_err = "couldnt reach the mod list. press R to try again";
        if (array_length(mp_md_need) > 0)
        {
            mp_md_need = [];
            mp_msg = "couldnt get the mods of the host";
            mp_msg_time = 7;
        }
        exit;
    }
    mp_md_err = "";
    mp_md_index = [];
    var _l = mp_md_list(_j, "mods", 300);
    for (var i = 0; i < array_length(_l); i++)
    {
        var _e = _l[i];
        if (mp_md_id_ok(variable_struct_get(_e, "id")))
        {
            array_push(mp_md_index, { id: _e.id, name: mp_md_str(_e, "name", _e.id, 24), by: mp_md_str(_e, "by", "?", 20), about: mp_md_str(_e, "about", "", 160), ver: mp_md_str(_e, "version", "1", 8), sha: mp_clean(variable_struct_get(_e, "sha"), 40), cards: floor(mp_md_val(_e, "cards", 0, 0, 20)), foes: floor(mp_md_val(_e, "enemies", 0, 0, 4)), pics: floor(mp_md_val(_e, "pictures", 0, 0, 30)) });
        }
    }
    // get what the host has
    for (var i = 0; i < array_length(mp_md_need); i++)
    {
        var _hit = undefined;
        for (var k = 0; k < array_length(mp_md_index); k++)
        {
            if (mp_md_index[k].id == mp_md_need[i].id && mp_md_index[k].sha == mp_md_need[i].sha)
            {
                _hit = mp_md_index[k];
            }
        }
        if (_hit == undefined)
        {
            mp_msg = "ask the host for their mod " + mp_md_need[i].name + ", its not in the mod browser";
            mp_msg_time = 12;
            mp_md_need = [];
            mp_md_get = [];
            exit;
        }
        array_push(mp_md_get, { id: _hit.id, sha: _hit.sha, name: _hit.name, on: false });
    }
};

mp_md_got_mod = function(arg0, arg1)
{
    arg1 = string_replace_all(arg1, "\r", "");
    var _m = (arg1 != "" && string_length(arg1) < 12000000) ? mp_md_read(arg1, arg0.id, "") : undefined;
    if (_m == undefined || _m.sha != arg0.sha)
    {
        mp_md_say("couldnt download " + arg0.name + ". try again in a few minutes");
        if (array_length(mp_md_need) > 0)
        {
            mp_md_need = [];
            mp_md_get = [];
            mp_msg = "couldnt get the mods of the host";
            mp_msg_time = 7;
        }
        exit;
    }
    write_text("mp_mod_" + arg0.id + ".json", arg1);
    if (!array_contains(mp_md_got, arg0.id))
    {
        array_push(mp_md_got, arg0.id);
    }
    if (arg0.on && !array_contains(mp_md_on, arg0.id))
    {
        array_push(mp_md_on, arg0.id);
    }
    mp_md_scan();
    mp_md_save();
    mp_md_say(arg0.name + " is installed" + (arg0.on ? " and on" : ""));
    blip(snd_ding, 1.2);
    for (var i = array_length(mp_md_need) - 1; i >= 0; i--)
    {
        if (mp_md_need[i].id == arg0.id)
        {
            array_delete(mp_md_need, i, 1);
            if (array_length(mp_md_need) == 0)
            {
                mp_msg = "got the mods of the host. join again!";
                mp_msg_time = 15;
            }
        }
    }
};

// every frame. mods only change while nobody is playing
mp_md_tick = function()
{
    mp_md_note_time = max(0, mp_md_note_time - (delta_time / 1000000));
    if (warn_on || global.mp_on || (mp_phase != "off" && !(mp_phase == "lobby" && mp_host)) || instance_exists(obj_player) || instance_exists(obj_amogu_ui))
    {
        exit;
    }
    if (mp_phase == "off")
    {
        if (mp_md_now != mp_md_key)
        {
            var _on = [];
            array_copy(_on, 0, mp_md_on, 0, array_length(mp_md_on));
            mp_md_use(_on);
        }
        mp_md_live = mp_md_told();
    }
};

// ---- the screen ----
mp_md_open = function()
{
    mode = "mp";
    mp_mdp = { tab: 0, at: 0, top: 0, time: 0, sure: false, btn: 0 };
    mp_md_scan();
    if (mp_md_index == undefined || mp_md_err != "")
    {
        mp_md_load();
    }
    warp = 0.5;
};

mp_md_close = function()
{
    mp_mdp = undefined;
    mode = "main";
    go_page("main", 5);
    blip(snd_close, 1.1);
    warp = 0.4;
};

mp_md_rows = function()
{
    return (mp_mdp.tab == 0) ? ((mp_md_index == undefined) ? [] : mp_md_index) : mp_md_all;
};

// what the buttons on the right do for this one
mp_md_btns = function(arg0)
{
    if (arg0 == undefined)
    {
        return [];
    }
    for (var i = 0; i < array_length(mp_md_get); i++)
    {
        if (mp_md_get[i].id == arg0.id)
        {
            return [["", "DOWNLOADING..."]];
        }
    }
    var _m = mp_md_find(arg0.id);
    if (mp_mdp.tab == 0 && (_m == undefined || (_m.sha != arg0.sha && _m.dir == "")))
    {
        return [["get", (_m == undefined) ? "INSTALL" : "UPDATE"]];
    }
    var _out = [[array_contains(mp_md_on, arg0.id) ? "off" : "on", array_contains(mp_md_on, arg0.id) ? "TURN OFF" : "TURN ON"]];
    if (_m.dir == "")
    {
        array_push(_out, ["del", mp_mdp.sure ? "REALLY DELETE?" : "DELETE"]);
    }
    return _out;
};

mp_md_do = function(arg0, arg1)
{
    var _at = array_get_index(mp_md_on, arg1.id);
    switch (arg0)
    {
        case "get":
            mp_md_want({ id: arg1.id, sha: arg1.sha, name: arg1.name, on: true });
            blip(snd_sword, 1.2);
            exit;
        case "on":
            array_push(mp_md_on, arg1.id);
            blip(snd_ding, 1.2);
            break;
        case "off":
            array_delete(mp_md_on, _at, 1);
            blip(snd_close, 1.2);
            break;
        case "del":
            if (!mp_mdp.sure)
            {
                mp_mdp.sure = true;
                blip(snd_warning, 1.2);
                exit;
            }
            if (_at >= 0)
            {
                array_delete(mp_md_on, _at, 1);
            }
            _at = array_get_index(mp_md_got, arg1.id);
            if (_at >= 0)
            {
                array_delete(mp_md_got, _at, 1);
                file_delete("mp_mod_" + arg1.id + ".json");
            }
            blip(snd_close, 0.9);
            break;
        default:
            exit;
    }
    mp_mdp.sure = false;
    mp_mdp.btn = 0;
    mp_md_scan();
    mp_md_save();
};

mp_md_update = function(arg0)
{
    var _l = mp_mdp;
    _l.time += arg0;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _moved = _mx != mp_mx || _my != mp_my || global.click(1);
    mp_mx = _mx;
    mp_my = _my;
    var _rows = mp_md_rows();
    var _n = array_length(_rows);
    _l.at = clamp(_l.at, 0, max(0, _n - 1));
    var _was = _l.at;
    var _hit = false;
    for (var i = 0; i < 2; i++)
    {
        if (global.click(1) && abs(_mx - ((_gw * 0.5) + (i * 250))) < 118 && abs(_my - (_gh * 0.09)) < 30)
        {
            _l.tab = i;
            _l.at = 0;
            _l.top = 0;
            _l.sure = false;
            blip(snd_menuclick, 1.1);
            exit;
        }
    }
    for (var i = 0; i < 7 && (_l.top + i) < _n; i++)
    {
        if (_mx < (_gw * 0.56) && abs(_my - ((_gh * 0.225) + (i * 76))) < 35 && _moved && global.click(1))
        {
            _l.at = _l.top + i;
        }
    }
    if (_n > 0 && global.tap(40))
    {
        _l.at = (_l.at + 1) % _n;
    }
    if (_n > 0 && global.tap(38))
    {
        _l.at = (_l.at + _n - 1) % _n;
    }
    if (_n > 0 && mouse_wheel_down())
    {
        _l.at = min(_n - 1, _l.at + 1);
    }
    if (_n > 0 && mouse_wheel_up())
    {
        _l.at = max(0, _l.at - 1);
    }
    if (_l.at != _was)
    {
        _l.sure = false;
        _l.btn = 0;
        blip(snd_menuclick, 1);
    }
    _l.top = clamp(_l.top, max(0, _l.at - 6), _l.at);
    if (global.tap(37) || global.tap(39))
    {
        _l.tab = 1 - _l.tab;
        _l.at = 0;
        _l.top = 0;
        _l.sure = false;
        blip(snd_menuclick, 1.1);
        exit;
    }
    if (global.tap(82) && mp_md_ask < 0)
    {
        mp_md_index = undefined;
        mp_md_load();
    }
    var _me = (_n > 0) ? _rows[_l.at] : undefined;
    var _b = mp_md_btns(_me);
    for (var i = 0; i < array_length(_b); i++)
    {
        if (_mx > (_gw * 0.6) && abs(_my - ((_gh * 0.72) + (i * 66))) < 30 && global.click(1))
        {
            mp_md_do(_b[i][0], _me);
            exit;
        }
    }
    if (global.tap(27))
    {
        mp_md_close();
    }
    else if (global.tap(13) && array_length(_b) > 0)
    {
        mp_md_do(_b[0][0], _me);
    }
    else if (global.tap(46) && array_length(_b) > 1)
    {
        mp_md_do(_b[1][0], _me);
    }
};

mp_md_fit_text = function(arg0, arg1, arg2, arg3, arg4, arg5)
{
    menu_text(arg0, arg1, arg2, min(arg3, (arg4 * string_height("A")) / max(1, string_width(arg2))), arg5);
};

mp_md_draw = function(arg0, arg1)
{
    var _l = mp_mdp;
    var _gold = 5298175;
    var _soft = 14141640;
    mp_page_back(arg0, arg1);
    menu_text(62, arg1 * 0.09, "MODS", 68, 16777215);
    draw_set_halign(fa_center);
    for (var i = 0; i < 2; i++)
    {
        var _x = (arg0 * 0.5) + (i * 250);
        var _on = _l.tab == i;
        slab(_x - 118, (arg1 * 0.09) - 28, _x + 118, (arg1 * 0.09) + 28, 10, _on ? 11813400 : 2624528, _on ? 11813400 : 2624528);
        menu_text(_x, arg1 * 0.09, (i == 0) ? "BROWSE" : ("INSTALLED " + string(array_length(mp_md_all))), 26, _on ? 16777215 : _soft);
    }
    draw_set_halign(fa_left);
    var _rows = mp_md_rows();
    var _n = array_length(_rows);
    if (_n == 0)
    {
        menu_text(62, arg1 * 0.25, (_l.tab == 1) ? "no mods yet. get some in BROWSE" : ((mp_md_err != "") ? mp_md_err : ((mp_md_index == undefined) ? "loading..." : "no mods here yet")), 26, _soft);
    }
    for (var i = 0; i < 7 && (_l.top + i) < _n; i++)
    {
        var _r = _rows[_l.top + i];
        var _me = (_l.top + i) == _l.at;
        var _y = (arg1 * 0.225) + (i * 76);
        slab(46, _y - 33, arg0 * 0.56, _y + 33, 10, _me ? 11813400 : 2624528, _me ? 11813400 : 2624528);
        mp_md_fit_text(70, _y - 10, _r.name, 30, arg0 * 0.33, 16777215);
        mp_md_fit_text(70, _y + 18, "by " + _r.by + "   " + mp_md_has(_r), 17, arg0 * 0.36, _soft);
        var _m = mp_md_find(_r.id);
        var _word = (_m == undefined) ? "" : (array_contains(mp_md_on, _r.id) ? "ON" : "OFF");
        draw_set_halign(fa_right);
        menu_text((arg0 * 0.56) - 20, _y, _word, 26, (_word == "ON") ? 7405440 : _soft);
        draw_set_halign(fa_left);
    }
    if (_n > 7)
    {
        menu_text(62, arg1 * 0.915, string(_l.at + 1) + " / " + string(_n), 20, _soft);
    }
    var _x = arg0 * 0.6;
    if (_n > 0)
    {
        var _r = _rows[clamp(_l.at, 0, _n - 1)];
        mp_md_fit_text(_x, arg1 * 0.2, _r.name, 42, arg0 * 0.37, _gold);
        menu_text(_x, arg1 * 0.262, "by " + _r.by + "   version " + _r.ver, 20, _soft);
        // cut the text into lines that fit
        var _k = 21 / string_height("A");
        var _words = string_split(_r.about, " ", true);
        var _line = "";
        var _y = arg1 * 0.33;
        for (var i = 0; i < array_length(_words); i++)
        {
            if (_line != "" && (string_width(_line + " " + _words[i]) * _k) > (arg0 * 0.36))
            {
                menu_text(_x, _y, _line, 21, 16777215);
                _y += 32;
                _line = _words[i];
            }
            else
            {
                _line += (((_line == "") ? "" : " ") + _words[i]);
            }
        }
        menu_text(_x, _y, _line, 21, 16777215);
        menu_text(_x, arg1 * 0.58, mp_md_has(_r), 21, 7405440);
        menu_text(_x, arg1 * 0.625, ((_r.cards + _r.foes) > 0) ? "friends get it from u when u host" : "only u can see it", 18, _soft);
        var _b = mp_md_btns(_r);
        for (var i = 0; i < array_length(_b); i++)
        {
            var _by = (arg1 * 0.72) + (i * 66);
            var _c = (_b[i][0] == "del") ? 3947690 : ((_b[i][0] == "") ? 2624528 : 11813400);
            slab(_x - 8, _by - 28, arg0 - 34, _by + 28, 10, _c, _c);
            menu_text(_x + 14, _by, _b[i][1], 30, 16777215);
        }
    }
    if (mp_md_note_time > 0)
    {
        mp_md_fit_text(_x, arg1 * 0.905, mp_md_note, 19, arg0 * 0.37, _gold);
    }
    draw_set_halign(fa_right);
    menu_text(arg0 - 30, arg1 - 26, global.mp_hint("LEFT RIGHT: PAGE   ENTER: PICK   R: REFRESH   ESC: BACK"), 20, 14997463);
    draw_set_halign(fa_left);
};

mp_md_oldupdate = mp_update;
mp_update = function(arg0)
{
    if (mp_mdp != undefined)
    {
        mp_md_update(arg0);
        exit;
    }
    mp_md_oldupdate(arg0);
};
mp_md_olddraw = mp_draw;
mp_draw = function(arg0, arg1)
{
    if (mp_mdp != undefined)
    {
        mp_md_draw(arg0, arg1);
        exit;
    }
    mp_md_olddraw(arg0, arg1);
};

variable_struct_set(item_info, "MODS", "more cards, enemies and pictures");
mp_md_olditems = get_items;
get_items = function()
{
    var _items = mp_md_olditems();
    if (page == "main")
    {
        array_insert(_items, 5, "MODS");
    }
    return _items;
};
mp_md_oldpress = press_item;
press_item = function(arg0)
{
    var _main = mode == "main";
    mp_md_oldpress(arg0);
    if (arg0 == "MODS" && _main && !save_bad && !kick_on)
    {
        start_swipe("MODS", mp_md_open);
    }
    else if (arg0 == "BACK" && _main && page == "main")
    {
        go_page("main", 6);
    }
};
// 8 entries have to fit now
mp_md_oldgap = item_gap;
item_gap = function()
{
    return (page == "main") ? 40 : mp_md_oldgap();
};
mp_md_oldsize = item_size;
item_size = function()
{
    return (page == "main") ? 31 : mp_md_oldsize();
};

// ---- what we had last time ----
try
{
    var _j = json_parse(read_text("mp_mods.txt"));
    var _g = variable_struct_get(_j, "got");
    var _o = variable_struct_get(_j, "on");
    for (var i = 0; is_array(_g) && i < min(array_length(_g), 200); i++)
    {
        if (mp_md_id_ok(_g[i]))
        {
            array_push(mp_md_got, _g[i]);
        }
    }
    for (var i = 0; is_array(_o) && i < min(array_length(_o), 200); i++)
    {
        if (mp_md_id_ok(_o[i]))
        {
            array_push(mp_md_on, _o[i]);
        }
    }
}
catch (_none)
{
}
mp_md_scan();
