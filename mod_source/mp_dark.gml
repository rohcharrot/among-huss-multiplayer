// ================= DARK FOUNTAINS =================
// they open somewhere on the map for 20 seconds. step into one and u come out of another one
mp_df = undefined;
mp_df_wait = 40;
mp_df_cool = 0;
mp_df_black = 0;
mp_df_in = false;

mp_df_open = function(arg0, arg1)
{
    var _a = [];
    for (var i = 0; i < min(10, array_length(arg0)); i++)
    {
        array_push(_a, [mp_num(arg0[i][0], 0, -500, 9000), mp_num(arg0[i][1], 0, -500, 9000)]);
    }
    if (array_length(_a) < 2)
    {
        exit;
    }
    var _new = mp_df == undefined;
    mp_df = { r: mp_round, a: _a, t: arg1, tell: 0 };
    if (!instance_exists(obj_mp_fountain))
    {
        instance_create_depth(0, 0, 320, obj_mp_fountain);
    }
    if (_new)
    {
        mp_df_in = false;
        mp_df_cool = 0;
        audio_play_sound(snd_df_open, 1, false, 0.8);
        global.fx_shake(6, 0.6);
    }
};

mp_df_close = function()
{
    mp_df = undefined;
    with (obj_mp_fountain)
    {
        instance_destroy();
    }
};

// host: places that are far away from each other
mp_df_make = function()
{
    var _n = (global.mp_map == 0) ? 2 : 3;
    var _a = [];
    repeat (160)
    {
        var _s = global.mp_gooby_spot();
        var _x = round(_s[0]);
        var _y = round(_s[1]);
        var _ok = mp_safe == undefined || !mp_safe.done || mp_safe_ok(_x, _y);
        for (var i = 0; i < array_length(_a) && _ok; i++)
        {
            _ok = point_distance(_x, _y, _a[i][0], _a[i][1]) > (330 * global.mp_zoom);
        }
        if (_ok && point_distance(_x, _y, obj_player.x, obj_player.y) > 60)
        {
            array_push(_a, [_x, _y]);
        }
        if (array_length(_a) >= _n)
        {
            break;
        }
    }
    if (array_length(_a) >= 2)
    {
        mp_all({ t: "df", a: _a, c: 0 });
        mp_df_open(_a, 0);
    }
};

mp_df_tick = function(arg0)
{
    mp_df_black = max(0, mp_df_black - arg0);
    if (mp_df != undefined && (mp_df.r != mp_round || global.mp_arena || mp_over || !global.mp_on || room != Skeld))
    {
        mp_df_close();
    }
    if (!mp_going())
    {
        exit;
    }
    // one cooldown for all of them
    mp_df_cool = max(0, mp_df_cool - arg0);
    if (mp_df == undefined)
    {
        if (mp_host && mp_round >= 2 && (global.mp_sp < 0 || global.mp_sp == 100))
        {
            mp_df_wait -= (arg0 * mp_opt_ev());
            if (mp_df_wait <= 0 && global.amongu > 10)
            {
                mp_df_wait = random_range(75, 120);
                mp_df_make();
            }
        }
        exit;
    }
    mp_df.t += arg0;
    if (mp_df.t >= 20)
    {
        mp_df_close();
        exit;
    }
    if (mp_host)
    {
        // for the ones who join late
        mp_df.tell += arg0;
        if (mp_df.tell > 4)
        {
            mp_df.tell = 0;
            mp_all({ t: "df", a: mp_df.a, c: mp_df.t });
        }
    }
    var _p = obj_player;
    if (mp_df.t < 0.8 || mp_df.t > 17.5 || mp_df_cool > 0 || global.mp_down || _p.in_vent || _p.cutscene_frozen || _p.player_health <= 0)
    {
        exit;
    }
    var _n = array_length(mp_df.a);
    var _near = false;
    for (var i = 0; i < _n; i++)
    {
        if (point_distance(_p.x, _p.y + 6, mp_df.a[i][0], mp_df.a[i][1]) < 17)
        {
            _near = true;
            // u have to walk out of the one u came out of first
            if (mp_df_in)
            {
                break;
            }
            mp_df_in = true;
            var _to = mp_df.a[(i + 1 + irandom(_n - 2)) % _n];
            mp_df_cool = 10;
            mp_df_black = 0.35;
            _p.x = _to[0];
            _p.y = _to[1] - 6;
            _p.is_dashing = false;
            _p.damage_cooldown = max(_p.damage_cooldown, 0.6);
            mp_look_at(_p.x, _p.y);
            mp_trail_reset();
            audio_play_sound(snd_df_warp, 1, false, 0.9);
            exit;
        }
    }
    mp_df_in = _near;
};

// puffs of smoke that go up and grow into each other, every one is a bit different.
// all the white ones first and then the black ones, so only the outside of the whole cloud gets a line
mp_df_rnd = function(arg0)
{
    return frac(abs(sin(arg0 * 12.9898) * 4375.85));
};

global.mp_df_draw = function()
{
    if (mp_df == undefined)
    {
        exit;
    }
    var _cam = global.game_camera;
    var _l = camera_get_view_x(_cam);
    var _u = camera_get_view_y(_cam);
    var _r = _l + camera_get_view_width(_cam);
    var _d = _u + camera_get_view_height(_cam);
    var _t = mp_df.t;
    // high enough that the end is never on screen
    var _tall = camera_get_view_height(_cam) * 2;
    // puffs a second. they get faster and bigger on the way up, so they also get further apart
    var _rate = 8.5;
    // after 17.5 seconds nothing new comes out and the rest flies away
    var _young = max(0, _t - 17.5) * 1.7;
    var _old = min(_t, power(_tall / 60, 1 / 1.5));
    for (var i = 0; i < array_length(mp_df.a); i++)
    {
        var _x = mp_df.a[i][0];
        var _y = mp_df.a[i][1];
        if (_x < (_l - 90) || _x > (_r + 90) || _y < (_u - 20) || (_y - _tall) > _d)
        {
            continue;
        }
        var _puff = [];
        for (var j = ceil((_t - _old) * _rate); j <= floor((_t - _young) * _rate); j++)
        {
            var _h = 60 * power(max(0, _t - (j / _rate)), 1.5);
            if ((_y - _h) < (_u - 45) || (_y - _h) > (_d + 45))
            {
                continue;
            }
            var _k = j + (i * 37) + 1000;
            var _a = mp_df_rnd(_k);
            var _b = mp_df_rnd(_k + 0.37);
            var _q = min(1, _h / 230);
            var _wide = 33 * power(_q, 0.8);
            var _s = lerp(4.5, lerp(14, 28, _b), power(_q, 0.6));
            // left, right, left, right, but never exactly
            var _side = (((_k % 2) == 0) ? -1 : 1) * lerp(0.55, 1.1, _a);
            array_push(_puff, [_x + (_side * _wide) + (sin((_t * 1.7) + _k) * 2.5 * _q), _y - _h, _s]);
            // and one behind them, so there are no holes
            array_push(_puff, [_x, _y - _h, 4 + (_wide * 0.8)]);
        }
        for (var k = 0; k < 2; k++)
        {
            var _c = (k == 0) ? c_white : c_black;
            if (_young <= 0)
            {
                draw_circle_color(_x - 4, _y, 5 + (0.6 * sin(_t * 5)) - (k * 1.2), _c, _c, false);
                draw_circle_color(_x + 4, _y - 1, 5.5 + (0.6 * cos(_t * 4)) - (k * 1.2), _c, _c, false);
            }
            for (var j = 0; j < array_length(_puff); j++)
            {
                draw_circle_color(_puff[j][0], _puff[j][1], _puff[j][2] - (k * 1.2), _c, _c, false);
            }
        }
    }
    draw_set_color(c_white);
};

mp_dk_foes = mp_foes_tick;
mp_foes_tick = function(arg0)
{
    mp_df_tick(arg0);
    mp_dk_foes(arg0);
};

mp_dk_vdraw = mp_vote_draw;
mp_vote_draw = function(arg0, arg1)
{
    if (mp_df_black > 0)
    {
        draw_set_alpha(min(1, mp_df_black / 0.25));
        draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
        draw_set_alpha(1);
    }
    mp_dk_vdraw(arg0, arg1);
};

mp_dk_reset = mp_more_reset;
mp_more_reset = function()
{
    mp_dk_reset();
    mp_df_close();
    mp_df_wait = random_range(40, 70);
    mp_df_cool = 0;
    mp_df_black = 0;
};

mp_dk_fromh = mp_from_host;
mp_from_host = function(arg0)
{
    if (is_struct(arg0) && variable_struct_exists(arg0, "t") && arg0.t == "df")
    {
        if (global.mp_on && is_array(arg0.a) && !global.mp_arena && !wipe_on)
        {
            mp_df_open(arg0.a, mp_num(arg0.c, 0, 0, 20));
        }
        exit;
    }
    mp_dk_fromh(arg0);
};
