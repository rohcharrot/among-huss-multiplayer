// ================= OPERATOR =================
// from nullscape: he shows up on the left. let go of everything for a moment or he shoots
mp_op_still = function()
{
    if (!instance_exists(obj_player))
    {
        return true;
    }
    var _p = obj_player;
    if (_p.dash_timer > 0 || _p.taunt_timer > 0 || mp_charge > 0 || mp_su_hold > 0 || mp_su_sw > 0)
    {
        return false;
    }
    // holding both directions counts as standing still, like in the real one
    return global.key_down("right") == global.key_down("left") && global.key_down("down") == global.key_down("up");
};

global.mp_operator_step = function(arg0)
{
    var _dt = min(delta_time / 1000000, 0.05);
    var _m = id;
    var _live = mp_live();
    with (arg0)
    {
        if (!variable_instance_exists(id, "st"))
        {
            st = 0;
            t = 0;
            wait = random_range(6, 11);
            quiet = 0;
            lim = 1;
        }
        if (!_live)
        {
            if (st != 0)
            {
                st = 0;
                wait = 5;
                audio_stop_sound(snd_op_tick);
            }
            if (_m.mp_mini == id)
            {
                _m.mp_mini = -4;
            }
            exit;
        }
        t += _dt;
        switch (st)
        {
            case 0:
                wait -= _dt;
                if (wait <= 0 && !_m.mp_femme_due() && _m.mp_mini_free())
                {
                    _m.mp_mini = id;
                    st = 1;
                    t = 0;
                    quiet = 0;
                    lim = global.by_mode(3.4, 2.75, 2.3);
                    audio_play_sound(snd_op_spawn, 1, false, 0.8);
                    audio_play_sound(snd_op_tick, 1, false, 0.7);
                }
                break;
            case 1:
                quiet = _m.mp_op_still() ? (quiet + _dt) : 0;
                if (quiet >= 0.35 && t > 0.45)
                {
                    st = 2;
                    t = 0;
                    audio_stop_sound(snd_op_tick);
                    audio_play_sound(snd_op_ok, 1, false, 0.7);
                }
                else if (t >= lim)
                {
                    st = 3;
                    t = 0;
                    audio_stop_sound(snd_op_tick);
                    audio_play_sound(snd_op_fail, 1, false, 0.9);
                    global.fx_shake(20, 0.4);
                    // a vent or a dash doesnt save u all the way
                    if (!_m.mp_hit2("OPERATOR"))
                    {
                        _m.mp_ow("OPERATOR");
                    }
                }
                break;
            default:
                if (t > ((st == 2) ? 0.8 : 1.1))
                {
                    st = 0;
                    wait = random_range(20, 34) * global.by_mode(1.3, 1, 0.8);
                    _m.mp_mini = -4;
                }
                break;
        }
    }
};

global.mp_operator_draw = function(arg0)
{
};

mp_op_draw = function(arg0, arg1)
{
    with (obj_mp_operator)
    {
        if (!variable_instance_exists(id, "st") || st == 0)
        {
            continue;
        }
        var _in = (st == 1) ? clamp(t / 0.18, 0, 1) : 1;
        var _out = (st == 2) ? clamp(t / 0.7, 0, 1) : ((st == 3) ? clamp((t - 0.7) / 0.4, 0, 1) : 0);
        var _k = (st == 1) ? (t / lim) : 0;
        var _pic = (st == 3) ? 3 : ((st == 2 || _k < 0.27) ? 0 : ((_k < 0.78) ? 1 : 2));
        var _sh = (st == 3) ? (8 * (1 - _out)) : ((_pic == 2) ? 4 : 0);
        var _z = (0.94 + (0.06 * _in)) * ((st == 3) ? (1.06 + (0.12 * clamp(t / 0.12, 0, 1))) : 1);
        var _x = lerp(-150, 205, 1 - sqr(1 - _in)) + random_range(-_sh, _sh);
        var _y = (arg1 * 0.52) + (sin(t * 3) * 5) + random_range(-_sh, _sh);
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_mp_operator, _pic, _x, _y, _z, _z, 0, c_white, (st == 1) ? (0.95 * _in) : (0.95 * (1 - _out)));
        gpu_set_tex_filter(false);
        if (st == 3 && t < 0.16)
        {
            draw_set_alpha(0.45 * (1 - (t / 0.16)));
            draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, #FF1428, #FF1428, #FF1428, #FF1428, false);
            draw_set_alpha(1);
        }
    }
};

mp_op_fdraw = mp_foes_draw;
mp_foes_draw = function(arg0, arg1)
{
    mp_op_fdraw(arg0, arg1);
    if (mp_short == undefined || mp_short.win || mp_paused)
    {
        mp_op_draw(arg0, arg1);
    }
};

// over the short, not behind it
mp_op_sover = mp_short_over;
mp_short_over = function(arg0, arg1)
{
    mp_op_sover(arg0, arg1);
    if (!mp_short.win)
    {
        mp_op_draw(arg0, arg1);
    }
};

mp_op_reset = mp_more_reset;
mp_more_reset = function()
{
    mp_op_reset();
    audio_stop_sound(snd_op_tick);
};
