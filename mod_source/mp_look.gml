// ================= WHOLE CHARACTER: body paint, visor color, hats, walk frames =================
mp_hats = ["NONE", "USHANKA", "COWBOY", "SANTA", "COP"];
mp_tints = [["BLUE", 16777215], ["RED", #FF5A5A], ["ORANGE", #FFA03C], ["YELLOW", #FFF05A], ["GREEN", #6EFF6E], ["PURPLE", #C882FF], ["PINK", #FF96DC], ["DARK", #5A5A6E]];
mp_bw = 71;
mp_bh = 98;
mp_body_ok = [];
for (var i = 0; i < (mp_bw * mp_bh); i++)
{
    mp_body_ok[i] = string_char_at(mp_body_rows, i + 1) == "1";
}

mp_body_pack = function(arg0)
{
    var _out = "";
    var i = 0;
    var _all = array_length(arg0);
    while (i < _all)
    {
        var _one = arg0[i];
        var _n = 1;
        while ((i + _n) < _all && arg0[i + _n] == _one)
        {
            _n++;
        }
        _out += (string(_n) + ((_one < 0) ? "-" : chr(97 + _one)));
        i += _n;
    }
    return _out;
};

mp_body_unpack = function(arg0)
{
    var _all = mp_bw * mp_bh;
    var _cells = array_create(_all, -1);
    if (!is_string(arg0))
    {
        return _cells;
    }
    var _at = 0;
    var _n = 0;
    var _long = min(string_length(arg0), 30000);
    var _buf = buffer_create(string_byte_length(arg0) + 1, buffer_grow, 1);
    buffer_write(_buf, buffer_string, arg0);
    for (var i = 0; i < _long && _at < _all; i++)
    {
        var _c = buffer_peek(_buf, i, buffer_u8);
        if (_c >= 48 && _c <= 57)
        {
            _n = min(_all, (_n * 10) + (_c - 48));
            continue;
        }
        var _one = _c - 97;
        repeat (min(_n, _all - _at))
        {
            if (_one >= 0 && _one < 16 && mp_body_ok[_at])
            {
                _cells[_at] = _one;
            }
            _at++;
        }
        _n = 0;
    }
    buffer_delete(_buf);
    return _cells;
};

mp_visor_unpack = function(arg0)
{
    var _cells = array_create(76 * 50, -1);
    if (!is_string(arg0))
    {
        return _cells;
    }
    var _rows = string_split(arg0, "\n");
    for (var j = 0; j < min(50, array_length(_rows)); j++)
    {
        for (var i = 0; i < min(76, string_length(_rows[j])); i++)
        {
            var _one = ord(string_char_at(_rows[j], i + 1)) - 97;
            if (_one >= 0 && _one < 16 && mp_visor_ok[(j * 76) + i])
            {
                _cells[(j * 76) + i] = _one;
            }
        }
    }
    return _cells;
};

mp_empty = function(arg0)
{
    for (var i = 0; i < array_length(arg0); i++)
    {
        if (arg0[i] >= 0)
        {
            return false;
        }
    }
    return true;
};

mp_cells = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6)
{
    draw_primitive_begin(pr_trianglelist);
    var _count = 0;
    for (var j = 0; j < arg2; j++)
    {
        var i = 0;
        while (i < arg1)
        {
            var _one = arg0[(j * arg1) + i];
            var _from = i;
            i++;
            if (_one < 0)
            {
                continue;
            }
            while (i < arg1 && arg0[(j * arg1) + i] == _one)
            {
                i++;
            }
            var _c = paint_colors[_one];
            var _x1 = arg3 + (_from * arg5);
            var _x2 = arg3 + (i * arg5);
            var _y1 = arg4 + (j * arg6);
            var _y2 = _y1 + arg6;
            draw_vertex_color(_x1, _y1, _c, 1);
            draw_vertex_color(_x2, _y1, _c, 1);
            draw_vertex_color(_x1, _y2, _c, 1);
            draw_vertex_color(_x2, _y1, _c, 1);
            draw_vertex_color(_x2, _y2, _c, 1);
            draw_vertex_color(_x1, _y2, _c, 1);
            _count++;
            if ((_count % 150) == 0)
            {
                draw_primitive_end();
                draw_primitive_begin(pr_trianglelist);
            }
        }
    }
    draw_primitive_end();
};

mp_blend = function(arg0)
{
    if (arg0)
    {
        // only on top of what is already drawn
        gpu_set_blendmode_ext_sepalpha(bm_dest_alpha, bm_inv_dest_alpha, bm_zero, bm_one);
    }
    else
    {
        gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
    }
};

// color 18 (added to the list in the menu) is "..?": the skin of the husk is on everything, even the visor
mp_husk_col = 18;
mp_fuzz = {};

// a copy of a sprite picture with the husk texture on it
mp_husk_spr = function(arg0, arg1, arg2, arg3)
{
    var _key = sprite_get_name(arg0) + string(arg1);
    if (variable_struct_exists(mp_fuzz, _key))
    {
        var _old = variable_struct_get(mp_fuzz, _key);
        if (sprite_exists(_old))
        {
            return _old;
        }
    }
    var _w = sprite_get_width(arg0);
    var _h = sprite_get_height(arg0);
    var _ox = sprite_get_xoffset(arg0);
    var _oy = sprite_get_yoffset(arg0);
    var _was = gpu_get_tex_filter();
    var _s = surface_create(_w, _h);
    surface_set_target(_s);
    draw_clear_alpha(c_black, 0);
    gpu_set_tex_filter(true);
    mp_blend(false);
    draw_sprite_ext(arg0, arg1, _ox, _oy, 1, 1, 0, c_white, 1);
    mp_blend(true);
    for (var i = 0; i < (_w / (256 * arg2)); i++)
    {
        for (var j = 0; j < (_h / (256 * arg2)); j++)
        {
            draw_sprite_ext(spr_mp_husktex, 0, i * 256 * arg2, j * 256 * arg2, arg2, arg2, 0, arg3, 1);
        }
    }
    // the texture is really dark, so it goes on again as light
    gpu_set_blendmode_ext_sepalpha(bm_dest_alpha, bm_one, bm_zero, bm_one);
    repeat ((arg0 == spr_skin_visor) ? 2 : 1)
    {
        for (var i = 0; i < (_w / (256 * arg2)); i++)
        {
            for (var j = 0; j < (_h / (256 * arg2)); j++)
            {
                draw_sprite_ext(spr_mp_husktex, 0, i * 256 * arg2, j * 256 * arg2, arg2, arg2, 0, arg3, 0.9);
            }
        }
    }
    gpu_set_blendmode(bm_normal);
    surface_reset_target();
    var _spr = sprite_create_from_surface(_s, 0, 0, _w, _h, false, false, _ox, _oy);
    surface_free(_s);
    gpu_set_tex_filter(_was);
    variable_struct_set(mp_fuzz, _key, _spr);
    return _spr;
};

mp_glass = function(arg0, arg1, arg2, arg3 = 0)
{
    if (arg3 == mp_husk_col)
    {
        draw_sprite_ext(mp_husk_spr(spr_skin_visor, 0, 0.8, #E6C8FF), 0, arg0, arg1, 1, 1, 0, (arg2 == 0) ? c_white : mp_tints[arg2][1], 1);
        exit;
    }
    draw_sprite_ext(spr_skin_visor, 0, arg0, arg1, 1, 1, 0, mp_tints[arg2][1], 1);
    if (arg2 > 0)
    {
        gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_one, bm_zero, bm_one);
        draw_sprite_ext(spr_skin_visor, 0, arg0, arg1, 1, 1, 0, mp_tints[arg2][1], 0.45);
        mp_blend(false);
    }
};

// 4 walk frames + the dead body in one sprite. arg0 color, arg1 visor cells, arg2 body cells, arg3 hat, arg4 visor color
mp_bake_walk = function(arg0, arg1, arg2, arg3, arg4)
{
    var _surf = surface_create(110, 140);
    var _col = skin_colors[arg0];
    var _light = (arg4 == 0) ? #95CADC : mp_tints[arg4][1];
    var _dark = merge_color(_light, #20303C, 0.55);
    var _filter = gpu_get_tex_filter();
    var _husk = arg0 == mp_husk_col;
    if (_husk)
    {
        // made before anything is drawn on the other surface
        for (var k = 0; k < 5; k++)
        {
            mp_husk_spr(spr_mp_look, k * 5, 0.24, #82828C);
            mp_husk_spr(spr_mp_look, (k * 5) + 1, 0.24, #AAAAB4);
            mp_husk_spr(spr_mp_look, (k * 5) + 2, 0.2, #E6C8FF);
            mp_husk_spr(spr_mp_look, (k * 5) + 3, 0.2, #A082B4);
        }
    }
    var _draw_v = !mp_empty(arg1) && !_husk;
    var _draw_b = !mp_empty(arg2);
    var _spr = -1;
    gpu_set_tex_filter(false);
    for (var k = 0; k < 5; k++)
    {
        surface_set_target(_surf);
        draw_clear_alpha(c_black, 0);
        mp_blend(false);
        if (_husk)
        {
            draw_sprite_ext(mp_husk_spr(spr_mp_look, k * 5, 0.24, c_white), 0, 55, 85, 1, 1, 0, c_white, 1);
            draw_sprite_ext(mp_husk_spr(spr_mp_look, (k * 5) + 1, 0.24, c_white), 0, 55, 85, 1, 1, 0, c_white, 1);
        }
        else
        {
            draw_sprite_ext(spr_mp_look, k * 5, 55, 85, 1, 1, 0, _col[2], 1);
            draw_sprite_ext(spr_mp_look, (k * 5) + 1, 55, 85, 1, 1, 0, _col[1], 1);
        }
        if (_draw_b)
        {
            mp_blend(true);
            mp_cells(arg2, mp_bw, mp_bh, mp_bod[k][0], mp_bod[k][1] + 30, mp_bod[k][2] / mp_bw, mp_bod[k][3] / mp_bh);
            mp_blend(false);
        }
        if (_husk)
        {
            var _tint = (arg4 == 0) ? c_white : mp_tints[arg4][1];
            draw_sprite_ext(mp_husk_spr(spr_mp_look, (k * 5) + 2, 0.2, c_white), 0, 55, 85, 1, 1, 0, _tint, 1);
            draw_sprite_ext(mp_husk_spr(spr_mp_look, (k * 5) + 3, 0.2, c_white), 0, 55, 85, 1, 1, 0, _tint, 1);
        }
        else
        {
            draw_sprite_ext(spr_mp_look, (k * 5) + 2, 55, 85, 1, 1, 0, _light, 1);
            draw_sprite_ext(spr_mp_look, (k * 5) + 3, 55, 85, 1, 1, 0, _dark, 1);
        }
        if (_draw_v && mp_vis[k][2] > 0)
        {
            mp_blend(true);
            mp_cells(arg1, 76, 50, mp_vis[k][0], mp_vis[k][1] + 30, mp_vis[k][2] / 76, mp_vis[k][3] / 50);
            mp_blend(false);
        }
        draw_sprite_ext(spr_mp_look, (k * 5) + 4, 55, 85, 1, 1, 0, c_white, 1);
        if (arg3 > 0 && k < 4)
        {
            draw_sprite_ext(spr_mp_hat, arg3 - 1, (mp_vis[k][0] + (mp_vis[k][2] / 2)) - 14, mp_vis[k][1] + 30, 1, 1, 0, c_white, 1);
        }
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        if (k == 0)
        {
            _spr = sprite_create_from_surface(_surf, 0, 0, 110, 140, false, false, 55, 85);
        }
        else
        {
            sprite_add_from_surface(_spr, _surf, 0, 0, 110, 140, false, false);
        }
    }
    surface_free(_surf);
    gpu_set_tex_filter(_filter);
    return _spr;
};

// the standing picture. returns [big, small]
mp_bake_stand = function(arg0, arg1, arg2, arg3, arg4)
{
    var _big = surface_create(500, 640);
    var _half = surface_create(250, 320);
    var _small = surface_create(125, 160);
    var _filter = gpu_get_tex_filter();
    var _col = skin_colors[arg0];
    surface_set_target(_big);
    draw_clear_alpha(c_black, 0);
    gpu_set_tex_filter(false);
    mp_blend(false);
    if (arg0 == mp_husk_col)
    {
        draw_sprite_ext(mp_husk_spr(spr_skin_shade, 0, 1, #82828C), 0, 250, 390, 1, 1, 0, c_white, 1);
        draw_sprite_ext(mp_husk_spr(spr_skin_body, 0, 1, #AAAAB4), 0, 250, 390, 1, 1, 0, c_white, 1);
        mp_blend(false);
    }
    else
    {
        draw_sprite_ext(spr_skin_shade, 0, 250, 390, 1, 1, 0, _col[2], 1);
        draw_sprite_ext(spr_skin_body, 0, 250, 390, 1, 1, 0, _col[1], 1);
    }
    mp_blend(true);
    mp_cells(arg2, mp_bw, mp_bh, 101, 187, 4, 4);
    mp_blend(false);
    mp_glass(250, 390, arg4, arg0);
    if (arg0 != mp_husk_col)
    {
        mp_cells(arg1, 76, 50, 243, 248, 2, 2);
    }
    draw_sprite_ext(spr_skin_lines, 0, 250, 390, 1, 1, 0, c_white, 1);
    if (arg3 > 0)
    {
        draw_sprite_ext(spr_mp_hat, arg3 - 1, 254, 244, 4.6, 4.6, 0, c_white, 1);
    }
    gpu_set_blendmode(bm_normal);
    surface_reset_target();
    gpu_set_blendenable(false);
    gpu_set_tex_filter(true);
    surface_set_target(_half);
    draw_surface_stretched(_big, 0, 0, 250, 320);
    surface_reset_target();
    surface_set_target(_small);
    draw_surface_stretched(_half, 0, 0, 125, 160);
    surface_reset_target();
    gpu_set_blendenable(true);
    gpu_set_tex_filter(_filter);
    var _out = [sprite_create_from_surface(_big, 0, 0, 500, 640, false, false, 250, 390), sprite_create_from_surface(_small, 0, 0, 125, 160, false, false, 62.5, 97.5)];
    surface_free(_big);
    surface_free(_half);
    surface_free(_small);
    return _out;
};

mp_undress = function(arg0)
{
    if (sprite_exists(arg0.spr))
    {
        sprite_delete(arg0.spr);
    }
    if (sprite_exists(arg0.wlk))
    {
        sprite_delete(arg0.wlk);
    }
    arg0.spr = -1;
    arg0.wlk = -1;
};

mp_dress = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6)
{
    arg0.name = mp_clean(arg1, 12);
    if (arg0.name == "")
    {
        arg0.name = "NOBODY";
    }
    arg0.col = floor(mp_num(arg2, 0, 0, array_length(skin_colors) - 1));
    arg0.drawing = is_string(arg3) ? string_copy(arg3, 1, 5000) : "";
    arg0.hat = floor(mp_num(arg5, 0, 0, 4));
    arg0.tint = floor(mp_num(arg6, 0, 0, array_length(mp_tints) - 1));
    var _v = mp_visor_unpack(arg0.drawing);
    var _b = mp_body_unpack(arg4);
    arg0.body = mp_body_pack(_b);
    mp_undress(arg0);
    var _two = mp_bake_stand(arg0.col, _v, _b, arg0.hat, arg0.tint);
    sprite_delete(_two[0]);
    arg0.spr = _two[1];
    arg0.wlk = mp_bake_walk(arg0.col, _v, _b, arg0.hat, arg0.tint);
};

// ---- my own look ----
mp_visor_ok = visor_ok;
mp_visor_cells = visor;
mp_body_cells = mp_body_unpack(read_text("mp_body.txt"));
ini_open("multiplayer.ini");
mp_hat = floor(clamp(ini_read_real("look", "hat", 0), 0, 4));
mp_tint = floor(clamp(ini_read_real("look", "visor", 0), 0, array_length(mp_tints) - 1));
ini_close();
mp_part = 0;
mp_my_walk = -1;
mp_npc_walks = array_create(18, -1);

mp_my_body = function()
{
    return mp_body_pack(mp_part == 1 ? visor : mp_body_cells);
};

mp_part_set = function(arg0)
{
    if (arg0 == mp_part)
    {
        exit;
    }
    if (mp_part == 0)
    {
        mp_visor_cells = visor;
    }
    else
    {
        mp_body_cells = visor;
    }
    mp_part = arg0;
    if (arg0 == 0)
    {
        visor = mp_visor_cells;
        visor_ok = mp_visor_ok;
        visor_w = 76;
        visor_h = 50;
        custom_cell = 8;
        custom_grid_x = custom_left + 40;
        custom_grid_y = custom_top + 40;
    }
    else
    {
        visor = mp_body_cells;
        visor_ok = mp_body_ok;
        visor_w = mp_bw;
        visor_h = mp_bh;
        custom_cell = 4 * mp_zoom;
        custom_grid_x = custom_left + (custom_wide / 2) + ((101 - 250) * mp_zoom);
        custom_grid_y = custom_top + ((47 - 26) * mp_zoom);
    }
};
mp_zoom = custom_tall / 448;

mp_panel = function(arg0, arg1, arg2, arg3)
{
    var _col = skin_colors[global.skin_color];
    var _sh = spr_skin_shade;
    var _bo = spr_skin_body;
    var _vi = spr_skin_visor;
    var _c1 = _col[2];
    var _c2 = _col[1];
    var _c3 = mp_tints[mp_tint][1];
    if (global.skin_color == mp_husk_col)
    {
        _sh = mp_husk_spr(spr_skin_shade, 0, 1, #82828C);
        _bo = mp_husk_spr(spr_skin_body, 0, 1, #AAAAB4);
        _vi = mp_husk_spr(spr_skin_visor, 0, 0.8, #E6C8FF);
        _c1 = c_white;
        _c2 = c_white;
        _c3 = (mp_tint == 0) ? c_white : _c3;
    }
    if (mp_part == 0)
    {
        draw_sprite_part_ext(_sh, 0, 233, 98, 172, 120, arg0, arg1, 4, 4, _c1, 1);
        draw_sprite_part_ext(_bo, 0, 233, 98, 172, 120, arg0, arg1, 4, 4, _c2, 1);
        draw_sprite_part_ext(_vi, 0, 233, 98, 172, 120, arg0, arg1, 4, 4, _c3, 1);
        if (global.skin_color != mp_husk_col)
        {
            mp_cells(visor, 76, 50, custom_grid_x + arg2, custom_grid_y + arg3, 8, 8);
        }
        draw_sprite_part_ext(spr_skin_lines, 0, 233, 98, 172, 120, arg0, arg1, 4, 4, c_white, 1);
        exit;
    }
    var _x = arg0 + (custom_wide / 2);
    var _y = arg1 + ((250 - 26) * mp_zoom);
    draw_sprite_ext(_sh, 0, _x, _y, mp_zoom, mp_zoom, 0, _c1, 1);
    draw_sprite_ext(_bo, 0, _x, _y, mp_zoom, mp_zoom, 0, _c2, 1);
    mp_cells(visor, mp_bw, mp_bh, custom_grid_x + arg2, custom_grid_y + arg3, custom_cell, custom_cell);
    draw_sprite_ext(_vi, 0, _x, _y, mp_zoom, mp_zoom, 0, _c3, 1);
    if (global.skin_color != mp_husk_col)
        mp_cells(mp_visor_cells, 76, 50, _x + ((243 - 250) * mp_zoom), _y + ((108 - 250) * mp_zoom), 2 * mp_zoom, 2 * mp_zoom);
    draw_sprite_ext(spr_skin_lines, 0, _x, _y, mp_zoom, mp_zoom, 0, c_white, 1);
};

mp_save_visor_old = save_visor;
save_visor = function()
{
    if (mp_part == 0)
    {
        mp_save_visor_old();
    }
    else
    {
        write_text("mp_body.txt", mp_body_pack(visor));
    }
};

mp_make_skin_old = make_skin;
make_skin = function()
{
    var _part = mp_part;
    mp_part_set(0);
    mp_make_skin_old();
    var _v = visor;
    var _b = mp_body_cells;
    if (global.skin_color != 0 || mp_hat > 0 || mp_tint > 0 || !mp_empty(_v) || !mp_empty(_b))
    {
        if (sprite_exists(global.skin_big))
        {
            sprite_delete(global.skin_big);
        }
        if (sprite_exists(global.skin_small))
        {
            sprite_delete(global.skin_small);
        }
        var _two = mp_bake_stand(global.skin_color, _v, _b, mp_hat, mp_tint);
        global.skin_big = _two[0];
        global.skin_small = _two[1];
    }
    if (sprite_exists(mp_my_walk))
    {
        sprite_delete(mp_my_walk);
    }
    mp_my_walk = mp_bake_walk(global.skin_color, _v, _b, mp_hat, mp_tint);
    mp_part_set(_part);
};
skin_dirty = true;

mp_tabs = function()
{
    return [["part0", 715, 72, "VISOR"], ["part1", 862, 72, "BODY"], ["hat", 1036, 100, "HAT: " + mp_hats[mp_hat]], ["tint", 1242, 100, "GLASS: " + mp_tints[mp_tint][0]]];
};
mp_tab_over = "";

mp_custom_update_old = custom_update;
custom_update = function(arg0)
{
    var _over = "";
    var _tabs = mp_tabs();
    for (var i = 0; i < 4; i++)
    {
        if (abs(global.mouse_gx() - _tabs[i][1]) < _tabs[i][2] && abs(global.mouse_gy() - 62) < 24)
        {
            _over = _tabs[i][0];
        }
    }
    if (_over != mp_tab_over && _over != "")
    {
        blip(snd_menuclick, 1.15);
    }
    mp_tab_over = _over;
    if (_over != "" && !custom_drawing && (global.click(1) || global.click(2)))
    {
        var _way = global.click(2) ? -1 : 1;
        switch (_over)
        {
            case "part0":
            case "part1":
                mp_part_set((_over == "part1") ? 1 : 0);
                custom_undo = [];
                custom_shake = 0.3;
                break;
            case "hat":
                mp_hat = (mp_hat + _way + 5) % 5;
                break;
            case "tint":
                mp_tint = (mp_tint + _way + array_length(mp_tints)) % array_length(mp_tints);
                break;
        }
        blip(snd_ding, 1.1);
        custom_jump = 0;
        skin_dirty = true;
        ini_open("multiplayer.ini");
        ini_write_real("look", "hat", mp_hat);
        ini_write_real("look", "visor", mp_tint);
        ini_close();
        exit;
    }
    mp_custom_update_old(arg0);
};

mp_custom_draw_old = custom_draw;
custom_draw = function(arg0, arg1)
{
    mp_custom_draw_old(arg0, arg1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _tabs = mp_tabs();
    for (var i = 0; i < 4; i++)
    {
        var _t = _tabs[i];
        var _on = (i == mp_part && i < 2) || mp_tab_over == _t[0];
        var _back = (i == mp_part) ? accent : (_on ? #6E5A6E : 4074544);
        slab(_t[1] - _t[2], 40, _t[1] + _t[2] - 6, 82, 8, _back, _back);
        menu_text(_t[1], 61, _t[3], 24, _on ? 16777215 : 12823215);
    }
    draw_set_halign(fa_left);
};

mp_close_custom_old = close_custom;
close_custom = function()
{
    save_visor();
    mp_part_set(0);
    mp_close_custom_old();
};

// ---- walking and dead bodies in the world. 0.239 = the size of the standing crewmate ----
global.mp_walk_me = function(arg0, arg1)
{
    if (!sprite_exists(mp_my_walk) || (mp_who() > 0 && !global.mp_side))
    {
        return false;
    }
    gpu_set_tex_filter(true);
    draw_sprite_ext(mp_my_walk, floor(arg0.heart_hover_time * 11) % 4, arg0.x, arg0.y, 0.239 * sign(arg0.image_xscale), 0.239, 0, arg1, arg0.image_alpha);
    gpu_set_tex_filter(false);
    return true;
};

global.mp_walk_npc = function(arg0, arg1, arg2)
{
    var _c = -1;
    for (var i = 0; i < 18; i++)
    {
        if (global.skin_npcs[i] == arg0.sprite_index)
        {
            _c = i;
        }
    }
    if (_c == -1)
    {
        return false;
    }
    if (!sprite_exists(mp_npc_walks[_c]))
    {
        mp_npc_walks[_c] = mp_bake_walk(_c, [-1], [-1], 0, 0);
    }
    gpu_set_tex_filter(true);
    draw_sprite_ext(mp_npc_walks[_c], floor(arg0.life_time * 9) % 4, arg1, arg2, 0.239 * sign(arg0.image_xscale), 0.239, 0, arg0.image_blend, arg0.image_alpha);
    gpu_set_tex_filter(false);
    return true;
};

global.mp_bodies = function()
{
    if (!global.mp_on || global.mp_kt_again)
    {
        exit;
    }
    gpu_set_tex_filter(true);
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (_p.ok && (_p.flags & 2) != 0 && _p.bx > -9000 && _p.who > 0)
        {
            mp_body_who(_p);
        }
        else if (_p.ok && (_p.flags & 2) != 0 && _p.bx > -9000 && sprite_exists(_p.wlk))
        {
            draw_sprite_ext(_p.wlk, 4, _p.bx, _p.by, 0.239, 0.239, 0, c_white, 1);
        }
    }
    gpu_set_tex_filter(false);
    mp_ab_world();
};
