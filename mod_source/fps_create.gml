// ---- max fps: the game itself always runs 60 steps a second, extra frames are only drawn in between ----
global.mp_cap = 60;
global.mp_rate = 60;
global.mp_dt = 16667;
global.mp_ddt = 16667;
global.mp_hold = false;
global.mp_acc = 0;
global.mp_since = 0;
global.mp_frames = 0;
global.mp_drift = 0;
global.mp_keys = array_create(256, false);
global.mp_btns = array_create(10, false);
global.mp_now = array_create(256, false);
global.mp_was = array_create(256, false);
global.mp_was_any = false;
global.mp_mnow = array_create(10, false);
global.mp_mwas = array_create(10, false);
global.mp_latched = false;
global.mp_wheel_u = false;
global.mp_wheel_d = false;
global.mp_still = [];
global.mp_shifted = [];
global.mp_cam_old = undefined;
global.mp_cam_now = undefined;

// presses that happen on an in-between frame wait for the next real one
global.mp_kp = function(arg0)
{
    if (!global.mp_hold && arg0 >= 1 && arg0 < 256 && global.mp_vp[arg0])
    {
        return true;
    }
    if (global.mp_cap > 60 && (arg0 == 1 || (arg0 >= 8 && arg0 < 256)))
    {
        return global.mp_keys[arg0] || global.mp_now[arg0];
    }
    return keyboard_check_pressed(arg0);
};

// a press only counts on the first frame it shows up, or one press can count twice
global.mp_scan = function()
{
    var _any = keyboard_check_pressed(vk_anykey);
    if (_any || global.mp_was_any)
    {
        global.mp_now[1] = false;
        for (var i = 8; i < 256; i++)
        {
            var _p = _any && keyboard_check_pressed(i);
            global.mp_now[i] = _p && !global.mp_was[i];
            global.mp_was[i] = _p;
            if (global.mp_now[i])
            {
                global.mp_now[1] = true;
            }
        }
    }
    global.mp_was_any = _any;
    for (var i = 1; i < 6; i++)
    {
        var _m = mouse_check_button_pressed(i);
        global.mp_mnow[i] = _m && !global.mp_mwas[i];
        global.mp_mwas[i] = _m;
    }
};

// the game asks to forget a press: forget the remembered one too
global.mp_forget = function()
{
    global.mp_keys = array_create(256, false);
    global.mp_now = array_create(256, false);
    global.mp_btns = array_create(10, false);
    global.mp_mnow = array_create(10, false);
    global.mp_vp = array_create(256, false);
    global.mp_vmp = array_create(10, false);
};

global.mp_kc = function(arg0)
{
    keyboard_clear(arg0);
    if (arg0 >= 0 && arg0 < 256)
    {
        global.mp_keys[arg0] = false;
        global.mp_now[arg0] = false;
        global.mp_vp[arg0] = false;
    }
};

global.mp_mc = function(arg0)
{
    mouse_clear(arg0);
    if (arg0 >= 0 && arg0 < 10)
    {
        global.mp_btns[arg0] = false;
        global.mp_mnow[arg0] = false;
        global.mp_vmp[arg0] = false;
    }
};

global.mp_ic = function()
{
    io_clear();
    global.mp_forget();
};

global.mp_mp = function(arg0)
{
    if (!global.mp_hold && arg0 >= 1 && arg0 < 6 && global.mp_vmp[arg0])
    {
        return true;
    }
    if (global.mp_cap > 60 && arg0 >= 1 && arg0 < 6)
    {
        return global.mp_btns[arg0] || global.mp_mnow[arg0];
    }
    return mouse_check_button_pressed(arg0);
};

global.mp_wu = function()
{
    return mouse_wheel_up() || global.mp_wheel_u;
};

global.mp_wd = function()
{
    return mouse_wheel_down() || global.mp_wheel_d;
};

global.mp_speed = function(arg0)
{
    global.mp_rate = arg0;
    game_set_speed((global.mp_cap > 60) ? global.mp_cap : arg0, gamespeed_fps);
};

global.mp_cap_set = function(arg0)
{
    global.mp_scan();
    global.mp_forget();
    global.mp_cap = arg0;
    global.mp_acc = 0;
    global.mp_since = 0;
    global.mp_frames = 0;
    global.mp_drift = 0;
    global.mp_speed(global.mp_rate);
};

// true = this is only an in-between frame
global.mp_gate = function()
{
    global.mp_put_back();
    global.mp_ddt = delta_time;
    if (global.mp_cap <= 60)
    {
        global.mp_hold = false;
        global.mp_dt = delta_time;
        global.mp_pad_poll();
        return false;
    }
    global.mp_scan();
    var _step = 1000000 / global.mp_rate;
    global.mp_acc += delta_time;
    global.mp_since += delta_time;
    global.mp_frames++;
    if (global.mp_acc < (_step - 300))
    {
        global.mp_hold = true;
        for (var i = 1; i < 256; i++)
        {
            if (global.mp_now[i])
            {
                global.mp_latched = true;
                global.mp_keys[i] = true;
            }
        }
        for (var i = 1; i < 6; i++)
        {
            if (global.mp_mnow[i])
            {
                global.mp_latched = true;
                global.mp_btns[i] = true;
            }
        }
        if (mouse_wheel_up())
        {
            global.mp_latched = true;
            global.mp_wheel_u = true;
        }
        if (mouse_wheel_down())
        {
            global.mp_latched = true;
            global.mp_wheel_d = true;
        }
        // nothing may move on its own
        with (all)
        {
            if (speed != 0)
            {
                array_push(global.mp_still, [id, hspeed, vspeed]);
                speed = 0;
            }
        }
        with (obj_kreekcraft)
        {
            if (alarm[0] > 0)
            {
                alarm[0]++;
            }
        }
        return true;
    }
    global.mp_hold = false;
    // remember up to 4 late steps, so a slow pc still thinks on every frame it can
    global.mp_acc = clamp(global.mp_acc - _step, -300, _step * 4);
    global.mp_dt = global.mp_since;
    global.mp_since = 0;
    // animations run on the fps we asked for, so help them when the pc is slower than that
    global.mp_drift += (1 / 60) - (global.mp_frames / game_get_speed(gamespeed_fps));
    global.mp_frames = 0;
    var _late = 0;
    if (abs(global.mp_drift) > (1 / 60))
    {
        _late = global.mp_drift;
        global.mp_drift = 0;
    }
    with (all)
    {
        mp_ox = x;
        mp_oy = y;
        if (_late != 0 && image_speed != 0 && image_number > 1)
        {
            image_index = max(0, image_index + (image_speed * sprite_get_speed(sprite_index) * _late));
        }
    }
    var _cam = global.mp_cam_get();
    global.mp_cam_old = _cam;
    global.mp_pad_poll();
    return false;
};

// end of the step. true = in-between frame
global.mp_gate_end = function()
{
    if (global.mp_hold)
    {
        for (var i = 0; i < array_length(global.mp_still); i++)
        {
            var _s = global.mp_still[i];
            with (_s[0])
            {
                hspeed = _s[1];
                vspeed = _s[2];
            }
        }
        global.mp_still = [];
        return true;
    }
    if (global.mp_latched)
    {
        global.mp_latched = false;
        global.mp_wheel_u = false;
        global.mp_wheel_d = false;
        global.mp_keys = array_create(256, false);
        global.mp_btns = array_create(10, false);
    }
    return false;
};

global.mp_cam_get = function()
{
    if (!variable_global_exists("game_camera"))
    {
        return undefined;
    }
    var _c = global.game_camera;
    return [_c, camera_get_view_x(_c), camera_get_view_y(_c), camera_get_view_width(_c), camera_get_view_height(_c), room];
};

// before drawing: show everything partway between the last two steps
global.mp_shift = function()
{
    if (global.mp_cap <= 60)
    {
        exit;
    }
    var _a = clamp(global.mp_acc / (1000000 / global.mp_rate), 0, 1);
    var _list = global.mp_shifted;
    with (all)
    {
        if (variable_instance_exists(id, "mp_ox") && (mp_ox != x || mp_oy != y))
        {
            var _dx = x - mp_ox;
            var _dy = y - mp_oy;
            // too far for one step is a teleport
            if ((abs(_dx) + abs(_dy)) < 90)
            {
                array_push(_list, [id, x, y]);
                x = mp_ox + (_dx * _a);
                y = mp_oy + (_dy * _a);
                xprevious = x - _dx;
                yprevious = y - _dy;
            }
        }
    }
    var _old = global.mp_cam_old;
    var _now = global.mp_cam_get();
    if (is_array(_old) && is_array(_now) && _old[0] == _now[0] && _old[5] == _now[5] && (abs(_old[1] - _now[1]) + abs(_old[2] - _now[2])) < 160)
    {
        global.mp_cam_now = _now;
        camera_set_view_pos(_now[0], lerp(_old[1], _now[1], _a), lerp(_old[2], _now[2], _a));
        if (_old[3] != _now[3] || _old[4] != _now[4])
        {
            camera_set_view_size(_now[0], lerp(_old[3], _now[3], _a), lerp(_old[4], _now[4], _a));
        }
    }
};

global.mp_put_back = function()
{
    var _list = global.mp_shifted;
    for (var i = 0; i < array_length(_list); i++)
    {
        var _s = _list[i];
        with (_s[0])
        {
            x = _s[1];
            y = _s[2];
        }
    }
    if (array_length(_list) > 0)
    {
        global.mp_shifted = [];
    }
    var _c = global.mp_cam_now;
    if (is_array(_c))
    {
        global.mp_cam_now = undefined;
        if (_c[5] == room)
        {
            camera_set_view_pos(_c[0], _c[1], _c[2]);
            camera_set_view_size(_c[0], _c[3], _c[4]);
        }
    }
};
