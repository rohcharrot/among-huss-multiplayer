
// ================= 2D BOSSES: KING DICE AND MARIO =================
// the camera zooms in 2x, so 1 step here is 1 pixel of the old mario game
global.mp_side = false;
global.mp_side_y = 1;
mp_pvy = 0;
mp_jump_buf = 0;
mp_air = false;
mp_hop = 0;
mp_ram_wait = 0;
mp_flat = 0;
mp_ysize = 1;

mp_b_name = function()
{
    return (mp_b.kind == 100) ? "EVIL SCARY" : ((mp_b.kind == 101) ? "KING DICE" : "MARIO");
};

mp_side_begin = function()
{
    var _b = mp_b;
    var _mario = _b.kind == 102;
    global.mp_side = true;
    global.mp_side_y = 0;
    mp_pvy = 0;
    mp_air = false;
    mp_flat = 0;
    _b.floor = mp_ay + (_mario ? 96 : 108);
    _b.left = mp_ax - 218;
    _b.right = mp_ax + 218;
    if (_mario)
    {
        var _lives = max(1, 4 + ((mp_count() - 1) div 2) + global.by_mode(-1, 0, 1) + max(0, (mp_round - 25) div 30) + mp_have[47]);
        _b.x = mp_ax - 170;
        _b.y = mp_ay - 60;
        _b.top = _lives * 3;
        _b.hp = ((_lives - 1) * 3) + 2;
        _b.lives0 = _lives;
        _b.m =
        {
            p: 1,
            vx: 0,
            vy: 0,
            face: 1,
            air: 1,
            inv: 60,
            star: 0,
            dead: 0,
            hold: false,
            think: 30,
            fire: 90,
            clock: 400,
            walk: 0,
            pts: 0,
            used: 0,
            item: 0,
            ix: 0,
            iy: 0,
            iv: 0,
            idir: 1,
            fast: 1,
            bump: 0,
            grow: 0,
            which: 0,
            skid: false,
            pose: 0,
            gup: 0.125,
            gdown: 0.4375
        };
        _b.old = 
        {
            air: 1,
            p: 1,
            dead: 0,
            bump: 0,
            star: 0,
            pts: 0
        };
        _b.frames = 0;
        _b.fires = [];
        _b.pops = [];
    }
    else
    {
        _b.x = mp_ax;
        _b.y = mp_ay - 88;
        // the hello animation is 49 drawings at 24 a second
        _b.wait = 3;
        _b.turn = irandom(1);
        _b.at = 0;
        _b.side = 0;
        _b.back = 0;
        audio_play_sound(snd_kd_intro, 1, false);
        sprite_flush(spr_kd_clap);
        sprite_flush(spr_kd_eat);
        if (os_type == 24)
        {
            mp_kd_load(true, 4);
        }
    }
    _b.rx = _b.x;
    _b.ry = _b.y;
    with (obj_player)
    {
        other.mp_ysize = image_yscale;
        x = other.mp_ax + (other.mp_me * 16) + (_mario ? 60 : -50);
        y = _b.floor - 11;
    }
    mp_look_at(mp_ax, mp_ay);
};

mp_side_end = function()
{
    if (global.mp_side)
    {
        global.mp_side = false;
        global.mp_side_y = 1;
        mp_kd_load(false);
        with (obj_player)
        {
            image_yscale = other.mp_ysize;
        }
        camera_set_view_size(global.game_camera, global.camera_normal_width, global.camera_normal_height);
    }
};

// ---- gravity for the player. left and right still work like always
mp_side_tick = function(arg0)
{
    if (!global.mp_side || mp_b == undefined)
    {
        exit;
    }
    camera_set_view_size(global.game_camera, global.camera_normal_width / 2, global.camera_normal_height / 2);
    var _f = arg0 * 60;
    var _floor = mp_b.floor - 11;
    mp_jump_buf = max(0, mp_jump_buf - arg0);
    mp_hop = max(0, mp_hop - arg0);
    mp_ram_wait = max(0, mp_ram_wait - arg0);
    mp_flat = max(0, mp_flat - arg0);
    var _space = global.mp_guns && keyboard_check_pressed(vk_space);
    if ((global.key_hit("up") || _space) && !mp_esc)
    {
        mp_jump_buf = 0.18;
    }
    var _hold = global.key_down("up") || (global.mp_guns && keyboard_check(vk_space));
    with (obj_player)
    {
        // flat like a goomba
        image_yscale = other.mp_ysize * ((other.mp_flat > 0) ? 0.35 : 1);
        if (is_dashing)
        {
            other.mp_pvy = 0;
        }
        else
        {
            if (other.mp_jump_buf > 0 && !other.mp_air)
            {
                other.mp_jump_buf = 0;
                other.mp_pvy = -6;
                other.mp_air = true;
                audio_sound_pitch(audio_play_sound(snd_dash, 1, false, 0.5), 1.5);
            }
            if (!_hold && other.mp_pvy < -2.4 && other.mp_hop <= 0)
            {
                other.mp_pvy = -2.4;
            }
            y += other.mp_pvy * _f;
            other.mp_pvy = min(6.5, other.mp_pvy + (0.3 * _f));
        }
        if (y >= _floor)
        {
            y = _floor;
            other.mp_pvy = 0;
            other.mp_air = false;
        }
        else
        {
            other.mp_air = true;
        }
    }
    if (global.mp_down)
    {
        // bodies fall down too
        mp_by = min(mp_by + (4 * _f), _floor);
    }
};

// ================= KING DICE =================
// the wiki says he has one attack: his hand sends 12 cards marching, 4 of them are pink hearts u can parry
// st: 0 idle, 1 claps his hands, 2 attacks from the right, 3 attacks from the left
mp_b_dice = function(arg0)
{
    var _b = mp_b;
    var _mad = _b.hp < (_b.top * 0.55);
    _b.wait -= arg0;
    _b.y = mp_ay - 88;
    if (_b.wait > 0)
    {
        exit;
    }
    switch (_b.st)
    {
        case 0:
            // sometimes it is the same hand twice
            var _side = (random(1) < 0.3) ? _b.turn : (1 - _b.turn);
            _b.turn = _side;
            _b.st = 2 + _side;
            var _n = global.by_mode(6, 8, 12) + (_mad ? 3 : 0);
            var _v = round(84 * global.by_mode(0.85, 1, 1.15) * (_mad ? 1.12 : 1));
            var _s = irandom_range(1, 1000000000);
            _b.wait = 1.25 + ((_n * 50) / _v);
            mp_all(
            {
                t: "ba",
                a: 5,
                s: _s,
                x: _side,
                y: _n,
                m: _v
            });
            mp_b_attack(5, _s, _side, _n, _v);
            break;
        default:
            _b.st = 0;
            _b.x = mp_ax;
            // the next hand comes while the last cards are still walking
            _b.wait = (_mad ? 1.5 : 2.3) * global.by_mode(1.3, 1, 0.85);
            break;
    }
};

mp_b_attack = function(arg0, arg1, arg2, arg3, arg4)
{
    if (arg0 == 6)
    {
        mp_b_fire(arg2, arg3, arg4);
        exit;
    }
    if (mp_b == undefined || arg0 != 5 || mp_b.kind != 101)
    {
        exit;
    }
    random_set_seed(arg1);
    var _dir = (arg2 == 0) ? -1 : 1;
    var _x = (arg2 == 0) ? (mp_b.right - 26) : (mp_b.left + 26);
    var _n = clamp(arg3, 1, 40);
    for (var i = 0; i < _n; i++)
    {
        var _s = mp_shot(6, mp_b.clock + 0.95 + ((i * 50) / arg4), 0, _x, mp_b.floor, _dir * arg4, 0, 20, 460 / arg4);
        // every other one is a heart
        _s.pink = (i % 2) == 1;
        _s.num = _s.pink ? 3 : irandom(2);
        _s.a = irandom(15);
        _s.pop = -1;
        array_push(mp_bp, _s);
    }
    randomize();
    audio_play_sound(choose(snd_kd_go1, snd_kd_go2, snd_kd_go3), 1, false);
};

mp_card_hit = function(arg0, arg1)
{
    // arg0 the card, arg1 its x. true when it should be deleted
    var _p = obj_player;
    var _feet = _p.y + 11;
    var _top = mp_b.floor - 46;
    var _far = abs(arg1 - _p.x);
    if (arg0.pink && _far < 29 && _feet > (_top - 20) && mp_air && mp_jump_buf > 0 && !global.mp_down)
    {
        // parry! it bounces u to the next heart
        mp_jump_buf = 0;
        mp_pvy = -5.7;
        mp_hop = 0.35;
        mp_gun_boost = max(mp_gun_boost, 1.2);
        arg0.pink = false;
        arg0.num = 4;
        arg0.pop = mp_b.clock;
        with (obj_player)
        {
            damage_cooldown = max(damage_cooldown, 0.3);
            parry_flash = 1;
        }
        audio_sound_pitch(audio_play_sound(snd_parry, 1, false), 1.3);
        return false;
    }
    if (arg0.num != 4 && _far < 17 && _feet > (_top + 7))
    {
        mp_hit("KING DICE");
    }
    return false;
};

// ================= MARIO =================
// speeds and gravity are the real numbers of the nes game (in pixels per frame, 60 times a second)
mp_m_blocks = function(arg0)
{
    return mp_ax + ((arg0 - 1) * 112);
};

mp_m_pop = function(arg0, arg1, arg2)
{
    array_push(mp_b.pops, [arg0, arg1, arg2, 0.8]);
};

// host: one frame of his brain and his body
mp_m_frame = function()
{
    var _b = mp_b;
    var _m = _b.m;
    var _tall = (_m.p > 0) ? 30 : 15;
    if (_m.dead > 0)
    {
        // looks at u, jumps up, falls out of the level
        _m.dead++;
        if (_m.dead == 32)
        {
            _m.vy = -4;
        }
        if (_m.dead > 32)
        {
            _b.y += _m.vy;
            _m.vy = min(4, _m.vy + 0.125);
        }
        if (_m.dead > 190)
        {
            var _life = ceil(_b.hp / 3);
            _m.dead = 0;
            _m.p = (_life == 1) ? 2 : 1;
            _b.hp = ((_life - 1) * 3) + _m.p + 1;
            var _tt = mp_b_target();
            _b.x = mp_ax + ((_tt[0] > mp_ax) ? -170 : 170);
            _b.y = mp_ay - 130;
            _m.vx = 0;
            _m.vy = 0;
            _m.air = 1;
            _m.inv = 100;
            _m.used = 0;
            _m.clock = 400;
            if (_life == 1)
            {
                _m.star = 600;
            }
        }
        exit;
    }
    _b.frames++;
    if ((_b.frames % 24) == 0)
    {
        _m.clock--;
        if (_m.clock <= 0)
        {
            // time up kills him, like in the real game
            _b.hp = (floor((_b.hp - 1) / 3) * 3) + 1;
            _m.p = 0;
            _m.star = 0;
            _m.inv = 0;
            mp_b_take(1, 0);
            exit;
        }
    }
    _m.inv = max(0, _m.inv - 1);
    _m.star = max(0, _m.star - 1);
    _m.think = max(0, _m.think - 1);
    _m.bump = max(0, _m.bump - 1);
    _m.grow = max(0, _m.grow - 1);
    var _t = mp_b_target();
    var _dx = _t[0] - _b.x;
    var _skill = global.by_mode(0.5, 1, 1.6);
    // ---- what does he want
    var _go = _t[0];
    var _hunt = true;
    if (_m.item != 0 && _m.star <= 0)
    {
        _go = _m.ix;
        _hunt = false;
    }
    else if (_m.p < 2 && _m.star <= 0 && _m.item == 0)
    {
        // a block nobody opened yet
        var _best = -1;
        for (var i = 0; i < 3; i++)
        {
            if ((_m.used & (1 << i)) == 0 && (_best == -1 || abs(mp_m_blocks(i) - _b.x) < abs(mp_m_blocks(_best) - _b.x)))
            {
                _best = i;
            }
        }
        if (_best != -1 && (_m.p == 0 || abs(mp_m_blocks(_best) - _b.x) < 40) && abs(_dx) > 50)
        {
            _go = mp_m_blocks(_best);
            _hunt = false;
            if (!_m.air && _m.think <= 0 && abs(_go - (_b.x + (_m.vx * 10))) < 6)
            {
                mp_m_jump(true);
            }
        }
    }
    var _way = sign(_go - _b.x);
    if (_hunt && !_m.air && _m.think > 0)
    {
        // just missed: he slides past u first. this is ur chance
        _way = (abs(_m.vx) > 0.4) ? sign(_m.vx) : _m.face;
    }
    if (_hunt && _m.air)
    {
        // steers so he lands on ur head
        _way = sign((_t[0] + random_range(-6, 6)) - (_b.x + (_m.vx * max(2, 13 - (_m.vy * 2)))));
    }
    // ---- walking and running
    var _abs = abs(_m.vx);
    var _max = (!_m.air || _abs >= 1.5625) ? 2.5 : 1.5;
    if (!_hunt && abs(_go - _b.x) < 30)
    {
        _max = 1.5;
    }
    if (_way != 0)
    {
        var _acc = (sign(_m.vx) == -_way) ? 0.1016 : ((_max > 2) ? 0.0557 : 0.0371);
        _m.vx += _way * _acc;
        if (!_m.air)
        {
            _m.face = _way;
        }
    }
    _m.skid = !_m.air && _way != 0 && sign(_m.vx) == -_way && _abs > 0.5;
    if (_abs > _max)
    {
        _m.vx = sign(_m.vx) * max(_max, _abs - 0.1016);
    }
    _b.x += _m.vx;
    if (_b.x < (_b.left + 8) || _b.x > (_b.right - 8))
    {
        _b.x = clamp(_b.x, _b.left + 8, _b.right - 8);
        _m.vx = 0;
    }
    _m.walk += _abs;
    // ---- jumping on people
    if (_hunt && !_m.air && _m.think <= 0)
    {
        var _reach = 26 + (_abs * 46);
        if (sign(_dx) == _m.face || abs(_dx) < 30)
        {
            if (abs(_dx) < _reach && random(1) < (0.12 * _skill))
            {
                mp_m_jump(abs(_dx) > 34 || random(1) < 0.4);
            }
        }
    }
    if (_m.air)
    {
        if (_m.hold && _m.vy < 0 && _hunt && abs(_dx) < 14 && random(1) < 0.12)
        {
            _m.hold = false;
        }
        var _g = (_m.hold && _m.vy < 0) ? _m.gup : _m.gdown;
        _m.vy = min(4, _m.vy + _g);
        _b.y += _m.vy;
        // question blocks
        if (_m.vy < 0)
        {
            var _under = _b.floor - 64 + 16;
            for (var i = 0; i < 3; i++)
            {
                if (abs(_b.x - mp_m_blocks(i)) < 14 && (_b.y - _tall) < _under && (_b.y - _tall) > (_under - 10))
                {
                    _m.vy = 1;
                    _m.bump = 10;
                    _m.which = i;
                    if ((_m.used & (1 << i)) == 0)
                    {
                        _m.used |= (1 << i);
                        _m.item = (_m.p == 0) ? 1 : 2;
                        _m.ix = mp_m_blocks(i);
                        _m.iy = _b.floor - 64;
                        _m.iv = 0;
                        _m.idir = choose(-1, 1);
                    }
                    break;
                }
            }
        }
        if (_b.y >= _b.floor)
        {
            _b.y = _b.floor;
            _m.vy = 0;
            _m.air = 0;
            _m.think = (_m.star > 0) ? 4 : (irandom_range(18, 34) / _skill);
        }
    }
    // ---- mushroom (1) and fire flower (2)
    if (_m.item != 0)
    {
        if (_m.item == 1)
        {
            _m.ix += _m.idir;
        }
        else if (_m.iy < _b.floor)
        {
            _m.ix += (_m.idir * 0.9);
        }
        if (_m.ix < (_b.left + 8) || _m.ix > (_b.right - 8))
        {
            _m.idir = -_m.idir;
        }
        var _on = _m.iy == (_b.floor - 64) && abs(_m.ix - mp_m_blocks(round((_m.ix - mp_ax) / 112) + 1)) < 14;
        if (!_on)
        {
            _m.iv = min(3, _m.iv + 0.25);
            _m.iy = min(_b.floor, _m.iy + _m.iv);
        }
        if (abs(_m.ix - _b.x) < 15 && _b.y > (_m.iy - 16) && (_b.y - _tall) < _m.iy)
        {
            _m.item = 0;
            _m.pts += 1000;
            if (_m.p < 2)
            {
                _m.p++;
                _b.hp++;
                _m.grow = 40;
            }
        }
    }
    // ---- fireballs, never more than 2
    if (_m.p == 2)
    {
        _m.fire--;
        if (_m.fire <= 0 && sign(_dx) == _m.face && abs(_dx) > 60 && array_length(_b.fires) < 2)
        {
            _m.fire = irandom_range(35, 75) / _skill;
            _m.pose = 10;
            mp_all(
            {
                t: "ba",
                a: 6,
                s: 1,
                x: round(_b.x + (_m.face * 8)),
                y: round(_b.y - 22),
                m: _m.face
            });
            mp_b_fire(_b.x + (_m.face * 8), _b.y - 22, _m.face);
        }
    }
};

mp_m_jump = function(arg0)
{
    // the table from the game: faster = higher
    var _s = floor(abs(mp_b.m.vx) * 16);
    var _k = (_s < 16) ? 0 : ((_s < 25) ? 1 : 2);
    mp_b.m.vy = (_k == 2) ? -5 : -4;
    var _up = [0.125, 0.1172, 0.15625];
    var _down = [0.4375, 0.375, 0.5625];
    mp_b.m.gup = _up[_k];
    mp_b.m.gdown = _down[_k];
    mp_b.m.hold = arg0;
    mp_b.m.air = 1;
    mp_b.m.face = (mp_b.m.vx == 0) ? mp_b.m.face : sign(mp_b.m.vx);
};

mp_b_fire = function(arg0, arg1, arg2)
{
    if (mp_b == undefined || mp_b.kind != 102)
    {
        exit;
    }
    array_push(mp_b.fires,
    {
        x: arg0,
        y: arg1,
        d: (arg2 < 0) ? -1 : 1,
        vy: 3,
        boom: 0
    });
    audio_play_sound(snd_m_fire, 1, false);
};

mp_m_take = function(arg0, arg1)
{
    var _b = mp_b;
    var _m = _b.m;
    if (arg1 == 2)
    {
        // he landed on somebody
        _m.vy = -4;
        _m.gup = 0.125;
        _m.gdown = 0.4375;
        _m.hold = false;
        _m.air = 1;
        _m.pts += 100;
        exit;
    }
    if (_m.inv > 0 || _m.star > 0 || _m.dead > 0)
    {
        exit;
    }
    _b.hurt = 1;
    var _double = random(1) < (0.1 * mp_have[27]);
    repeat (_double ? 2 : 1)
    {
        _b.hp--;
        _m.p--;
        if (_m.p < 0)
        {
            break;
        }
    }
    if (_m.p < 0)
    {
        _m.p = 0;
        _m.dead = 1;
        _m.vx = 0;
        _m.vy = 0;
        _m.item = 0;
        if (_b.hp <= 0)
        {
            mp_all(
            {
                t: "be"
            });
            mp_b_die();
        }
        exit;
    }
    // same blinking time as the game
    _m.inv = 130;
    _m.vx = -_m.vx * 0.5;
    if (arg1 == 1)
    {
        _m.vy = -4;
        _m.gup = 0.125;
        _m.gdown = 0.4375;
        _m.air = 1;
    }
};

mp_m_pack = function()
{
    var _m = mp_b.m;
    var _f = (_m.air ? 1 : 0) + ((_m.skid) ? 2 : 0) + ((_m.pose > 0) ? 4 : 0) + ((_m.bump > 0) ? 8 : 0) + ((_m.grow > 0) ? 16 : 0);
    return [_m.p, round(_m.vx * 100) / 100, round(_m.vy * 100) / 100, _m.face, _m.inv, _m.star, _m.dead, _f, _m.clock, _m.pts, _m.used, _m.item, round(_m.ix), round(_m.iy), _m.which];
};

mp_m_apply = function(arg0)
{
    if (mp_b == undefined || mp_b.kind != 102 || array_length(arg0) < 15)
    {
        exit;
    }
    var _m = mp_b.m;
    _m.p = clamp(arg0[0], 0, 2);
    _m.vx = arg0[1];
    _m.vy = arg0[2];
    _m.face = arg0[3];
    _m.inv = arg0[4];
    _m.star = arg0[5];
    _m.dead = arg0[6];
    var _f = arg0[7];
    _m.air = _f & 1;
    _m.skid = (_f & 2) != 0;
    _m.pose = ((_f & 4) != 0) ? 3 : 0;
    _m.bump = ((_f & 8) != 0) ? 5 : 0;
    _m.grow = ((_f & 16) != 0) ? 5 : 0;
    _m.clock = arg0[8];
    _m.pts = arg0[9];
    _m.used = arg0[10];
    _m.item = clamp(arg0[11], 0, 2);
    _m.ix = arg0[12];
    _m.iy = arg0[13];
    _m.which = arg0[14];
};

// everybody: sounds, touching him, fireballs
mp_m_tick = function(arg0)
{
    var _b = mp_b;
    var _m = _b.m;
    _m.pose = max(0, _m.pose - (arg0 * 60));
    if (!mp_host)
    {
        _m.walk += abs(_m.vx) * arg0 * 60;
    }
    var _old = _b.old;
    if (_m.air && !_old.air && _m.vy < 0 && _m.dead <= 0)
    {
        audio_play_sound(snd_m_jump, 1, false, 0.7);
    }
    if (_m.p < _old.p && _m.dead <= 0)
    {
        audio_play_sound(snd_m_hurt, 1, false);
        mp_m_pop(_b.rx, _b.ry - 34, "OW");
    }
    if (_m.p > _old.p && _m.dead <= 0 && _old.dead <= 0)
    {
        audio_play_sound(snd_m_grow, 1, false);
        mp_say((_m.p == 2) ? "MARIO GOT A FIRE FLOWER" : "MARIO GOT A MUSHROOM");
    }
    if (_m.dead > 0 && _old.dead <= 0)
    {
        audio_play_sound(snd_m_dead, 1, false);
        global.fx_shake(12, 0.3);
    }
    if (_m.bump > 0 && _old.bump <= 0)
    {
        audio_play_sound(snd_m_bump, 1, false);
    }
    if (_m.star > 0 && _old.star <= 0)
    {
        mp_say("MARIO HAS A STAR!! RUN");
    }
    if (_m.pts >= (_old.pts + 100) && _m.pts < (_old.pts + 1000))
    {
        audio_play_sound(snd_m_stomp, 1, false);
        mp_m_pop(_b.rx, _b.ry - 20, "100");
    }
    _b.old =
    {
        air: _m.air,
        p: _m.p,
        dead: _m.dead,
        bump: _m.bump,
        star: _m.star,
        pts: _m.pts
    };
    for (var i = array_length(_b.pops) - 1; i >= 0; i--)
    {
        _b.pops[i][1] -= (arg0 * 40);
        _b.pops[i][3] -= arg0;
        if (_b.pops[i][3] <= 0)
        {
            array_delete(_b.pops, i, 1);
        }
    }
    var _p = obj_player;
    var _can = !global.mp_down && _p.player_health > 0;
    if (_can && _m.dead <= 0 && _m.grow <= 0)
    {
        var _tall = (_m.p > 0) ? 28 : 14;
        var _half = _p.is_dashing ? 18 : 13;
        if (abs(_b.rx - _p.x) < _half && _b.ry > (_p.y - 9) && (_b.ry - _tall) < (_p.y + 11))
        {
            if (_m.star > 0)
            {
                mp_hit("MARIO");
            }
            else if (mp_star <= 0 && _m.air && _m.vy > 0 && _b.ry < (_p.y + 8))
            {
                // stomped. a good taunt still parries it
                if (_p.damage_cooldown <= 0 && !_p.in_vent)
                {
                    var _saved = _p.taunt_timer > (_p.taunt_duration - _p.parry_window_time);
                    if (mp_hit("MARIO") && !_saved)
                    {
                        mp_flat = 0.6;
                        mp_b_tell(0, 2);
                    }
                }
            }
            else if (_m.inv <= 0 && mp_ram_wait <= 0 && (_p.damage_cooldown <= 0 || mp_star > 0))
            {
                mp_ram_wait = 1;
                mp_b_tell(1, 0);
                audio_sound_pitch(audio_play_sound(snd_hit2, 1, false), 1.2);
                with (obj_player)
                {
                    damage_cooldown = max(damage_cooldown, 0.5);
                }
            }
        }
    }
    for (var i = array_length(_b.fires) - 1; i >= 0; i--)
    {
        var _s = _b.fires[i];
        var _f = arg0 * 60;
        if (_s.boom > 0)
        {
            _s.boom -= arg0;
            if (_s.boom <= 0)
            {
                array_delete(_b.fires, i, 1);
            }
            continue;
        }
        _s.x += _s.d * 4 * _f;
        _s.vy = min(3, _s.vy + (0.3125 * _f));
        _s.y += _s.vy * _f;
        if (_s.y >= (_b.floor - 4))
        {
            _s.y = _b.floor - 4;
            _s.vy = -3;
        }
        if (_s.x < _b.left || _s.x > _b.right)
        {
            _s.boom = 0.15;
        }
        else if (_can && abs(_s.x - _p.x) < 11 && abs(_s.y - _p.y) < 14 && mp_hit("MARIO"))
        {
            _s.boom = 0.15;
        }
    }
};

// tell the host. 0 = we hit him, 1 = we parried him, 2 = he jumped on us
mp_b_tell = function(arg0, arg1)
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
            p: arg1
        });
    }
};

mp_b_mario = function(arg0)
{
    var _b = mp_b;
    _b.wait += arg0 * 60;
    // always 60 steps a second, so he moves the same on every pc
    repeat (min(4, floor(_b.wait)))
    {
        _b.wait -= 1;
        mp_m_frame();
        if (mp_b == undefined || mp_b.over >= 0)
        {
            exit;
        }
    }
    _b.wait = min(_b.wait, 2);
};

// ================= DRAWING =================
mp_m_text = function(arg0, arg1, arg2, arg3)
{
    draw_set_font(fnt_pink);
    var _s = arg3 / max(1, string_height("A"));
    draw_text_transformed_color(arg0 + 1, arg1 + 1, arg2, _s, _s, 0, c_black, c_black, c_black, c_black, 1);
    draw_text_transformed_color(arg0, arg1, arg2, _s, _s, 0, c_white, c_white, c_white, c_white, 1);
};

// puts the big pictures in memory before the fight, so nothing stutters, and throws them out after
mp_kd_load = function(arg0, arg1 = 0)
{
    // browser: a console or phone cant hold everything at once, so the pictures of the map leave first
    // and the ones of the fight only come after the talking
    var _web = os_type == 24;
    if (_web && arg0 && arg1 == 0)
    {
        draw_texture_flush();
    }
    var _all = [spr_kd_clap, spr_kd_eat, spr_kd_idle, spr_kd_intro, spr_kd_death, spr_kd_body, spr_kd_arm, spr_kd_club, spr_kd_club_in, spr_kd_diamond, spr_kd_diamond_in, spr_kd_spade, spr_kd_spade_in, spr_kd_heart, spr_kd_heart_in, spr_kd_pop];
    var _n = (_web && arg0 && arg1 == 0) ? 3 : array_length(_all);
    for (var i = arg1; i < _n; i++)
    {
        if (arg0)
        {
            sprite_prefetch(_all[i]);
        }
        else
        {
            sprite_flush(_all[i]);
        }
    }
};

// king dice himself, 24 drawings a second like the real one
mp_kd_draw = function()
{
    var _b = mp_b;
    var _x = mp_ax + 1;
    var _y = mp_ay + 9;
    var _s = 0.395;
    var _t = _b.clock * 24;
    var _hurt = merge_color(c_white, #FFC8C8, clamp(_b.hurt, 0, 1) * 0.35);
    if (_b.over >= 0)
    {
        draw_sprite_ext(spr_kd_death, floor(max(0, _b.over - 0.45) * 24) % 15, _x, _y, _s, _s, 0, c_white, 1);
        exit;
    }
    if (_t < 49)
    {
        draw_sprite_ext(spr_kd_intro, floor(_t), _x, _y, _s, _s, 0, c_white, 1);
        exit;
    }
    // the pictures are for the hand on the left, the other side is the same but flipped
    var _flip = (_b.side == 0) ? -_s : _s;
    var _f = floor((_b.clock - _b.at) * 24);
    if (_b.st >= 2)
    {
        if (_f < 16)
        {
            draw_sprite_ext(spr_kd_body, _f, _x, _y, _flip, _s, 0, _hurt, 1);
            exit;
        }
        _f -= 16;
        draw_sprite_ext(spr_kd_body, 16 + (_f % 16), _x, _y, _flip, _s, 0, _hurt, 1);
        // the hand walks on the floor
        draw_sprite_ext(spr_kd_arm, (_f < 8) ? _f : (8 + ((_f - 8) % 32)), _x, _y, _flip, _s, 0, _hurt, 1);
        exit;
    }
    // pulls the hand back
    if (_b.back > 0)
    {
        _f = 15 - floor((_b.clock - _b.at) * 36);
        if (_f >= 0)
        {
            draw_sprite_ext(spr_kd_body, _f, _x, _y, _flip, _s, 0, _hurt, 1);
            exit;
        }
    }
    draw_sprite_ext(spr_kd_idle, max(0, _f) % 32, _x, _y, _s, _s, 0, _hurt, 1);
};

// what he says before the fight, like in the real game
mp_kd_marks = [0.4, 3.2, 5.6, 8, 10.4, 12.1];

mp_kd_talk = function(arg0)
{
    // alone u can skip it, together everybody has to stay at the same time
    if (mp_count() < 2 && !mp_esc && arg0.time > 0.6 && arg0.time < mp_kd_marks[4] && (global.tap(13) || global.tap(32) || global.click(1)))
    {
        for (var i = 1; i < 5; i++)
        {
            if (arg0.time < mp_kd_marks[i])
            {
                arg0.time = mp_kd_marks[i];
                audio_stop_sound(snd_kd_hm);
                break;
            }
        }
    }
    var _do = [mp_kd_marks[0], mp_kd_marks[3], mp_kd_marks[4], mp_kd_marks[5]];
    if (arg0.step < 4 && arg0.time >= _do[arg0.step])
    {
        switch (arg0.step)
        {
            case 0:
                audio_sound_gain(mus_cacophony, 0, 500);
                audio_play_sound(snd_kd_hm, 1, false);
                break;
            case 1:
                audio_play_sound(snd_kd_ha, 1, false);
                break;
            case 2:
                audio_play_sound(snd_kd_eat, 1, false);
                break;
            case 3:
                audio_play_sound(snd_parry, 1, false);
                global.fx_shake(10, 0.3);
                break;
        }
        arg0.step++;
    }
    if (arg0.time >= arg0.long)
    {
        mp_intro = undefined;
        mp_sp_start();
    }
};

mp_kd_scene = function(arg0, arg1, arg2)
{
    if (!mp_kd_in)
    {
        mp_kd_in = true;
        mp_kd_load(true);
    }
    var _t = arg2;
    var _m = mp_kd_marks;
    var _mx = arg0 / 2;
    draw_set_alpha(min(1, _t * 5));
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    gpu_set_tex_filter(true);
    var _eat = floor((_t - _m[4]) * 24);
    if (_eat < 40)
    {
        // the casino with him at the table, close up. slowly closer with every line
        var _in = clamp((_t - 0.1) / 0.4, 0, 1);
        var _z = max(1.2, (arg0 + 40) / 1200) + (0.008 * min(_t, _m[4]));
        var _ox = _mx - (602.6 * _z);
        var _oy = (arg1 * 0.768) - (406.8 * _z);
        var _hit = (_t > _m[1]) ? max(0, 1 - ((_t - _m[1]) * 3)) : 0;
        _ox += random_range(-9, 9) * _hit;
        _oy += random_range(-9, 9) * _hit;
        var _dy = _oy + (406.8 * _z);
        var _dx = _ox + (602.6 * _z);
        var _s = 1.039 * _z;
        draw_sprite_ext(spr_mp_casino, 0, _ox, _oy, _z, _z, 0, c_white, _in);
        var _clap = (_t >= _m[3]) ? floor((_t - _m[3]) * 24) : ((_t >= _m[1]) ? floor((_t - _m[1]) * 24) : 99);
        if (_eat >= 0)
        {
            draw_sprite_ext(spr_kd_eat, _eat, _dx, _dy, _s * 1561 / 780, _s * 1561 / 780, 0, c_white, 1);
        }
        else if (_clap < 61)
        {
            draw_sprite_ext(spr_kd_clap, _clap, _dx, _dy, _s * 1561 / 936, _s * 1561 / 936, 0, c_white, 1);
        }
        else
        {
            draw_sprite_ext(spr_kd_idle, floor(_t * 24) % 32, _dx, _dy, _s, _s, 0, c_white, _in);
        }
        // black bars, they leave when he eats the screen
        var _bar = 1 - clamp((_t - _m[4]) / 0.4, 0, 1);
        draw_rectangle_color(-60, -60, arg0 + 60, arg1 * 0.139 * _bar, c_black, c_black, c_black, c_black, false);
        draw_rectangle_color(-60, arg1 - (arg1 * 0.167 * _bar), arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
        for (var i = 0; i < 4; i++)
        {
            if (_t >= _m[i] && _t < _m[i + 1])
            {
                draw_sprite_ext(spr_kd_say, i, _mx, arg1 * 0.915, 1, 1, 0, c_white, clamp((_t - _m[i]) * 8, 0, 1));
            }
        }
        gpu_set_tex_filter(false);
        if (_t > 0.6 && _t < _m[4] && mp_count() < 2)
        {
            draw_set_halign(fa_right);
            menu_text(arg0 - 26, arg1 * 0.972, global.mp_hint("ENTER: NEXT"), 17, 11184810);
            draw_set_halign(fa_center);
        }
        exit;
    }
    // everything is black now, he ate it
    var _a = _t - _m[5];
    if (_a > 0)
    {
        var _pop = 0.92 + (1.3 * sqr(max(0, 1 - (_a / 0.18))));
        draw_sprite_ext(spr_kd_shout, 2, _mx, arg1 * 0.42, _pop, _pop, 0, c_white, 1);
        gpu_set_tex_filter(false);
        menu_text(_mx, arg1 * 0.62, "ROUND " + string(mp_round) + ": KING DICE", 44, #D28CFF);
        menu_text(_mx, arg1 * 0.75, global.mp_hint("HOLD RIGHT CLICK to shoot. JUMP, then JUMP AGAIN on the PINK hearts"), 28, 5298175);
    }
    gpu_set_tex_filter(false);
};

mp_side_floor = function()
{
    var _b = mp_b;
    draw_rectangle_color(mp_ax - 700, mp_ay - 600, mp_ax + 700, mp_ay + 600, c_black, c_black, c_black, c_black, false);
    if (_b.kind == 101)
    {
        var _s = 456 / 1200;
        gpu_set_tex_filter(true);
        draw_sprite_ext(spr_mp_casino, 0, mp_ax - 228, mp_ay + 128 - (720 * _s), _s, _s, 0, c_white, 1);
        mp_kd_draw();
        gpu_set_tex_filter(false);
        exit;
    }
    // world 1-1
    draw_rectangle_color(mp_ax - 240, mp_ay - 140, mp_ax + 240, mp_ay + 140, #5C94FC, #5C94FC, #5C94FC, #5C94FC, false);
    var _f = _b.floor;
    draw_sprite(spr_mp_deco, 2, mp_ax - 215, _f - 40);
    draw_sprite(spr_mp_deco, 2, mp_ax + 95, _f - 26);
    draw_sprite(spr_mp_deco, 1, mp_ax - 95, _f - 40);
    draw_sprite(spr_mp_deco, 1, mp_ax + 25, _f - 40);
    draw_sprite(spr_mp_deco, 0, mp_ax - 190, mp_ay - 88);
    draw_sprite(spr_mp_deco, 0, mp_ax - 30, mp_ay - 104);
    draw_sprite(spr_mp_deco, 0, mp_ax + 130, mp_ay - 80);
    for (var i = -15; i < 15; i++)
    {
        draw_sprite(spr_mp_tiles, 0, mp_ax + (i * 16), _f);
        draw_sprite(spr_mp_tiles, 0, mp_ax + (i * 16), _f + 16);
    }
    // pipes at both ends
    for (var k = -1; k <= 1; k += 2)
    {
        var _px = mp_ax + (k * 229);
        draw_rectangle_color(_px - 13, _f - 34, _px + 13, _f - 1, c_black, c_black, c_black, c_black, false);
        draw_rectangle_color(_px - 12, _f - 33, _px + 12, _f - 1, #00A800, #00A800, #00A800, #00A800, false);
        draw_rectangle_color(_px - 9, _f - 33, _px - 5, _f - 1, #B8F818, #B8F818, #B8F818, #B8F818, false);
        draw_rectangle_color(_px - 16, _f - 48, _px + 16, _f - 33, c_black, c_black, c_black, c_black, false);
        draw_rectangle_color(_px - 15, _f - 47, _px + 15, _f - 34, #00A800, #00A800, #00A800, #00A800, false);
        draw_rectangle_color(_px - 12, _f - 47, _px - 7, _f - 34, #B8F818, #B8F818, #B8F818, #B8F818, false);
    }
    var _m = _b.m;
    for (var i = 0; i < 3; i++)
    {
        var _x = mp_m_blocks(i);
        var _up = (_m.bump > 0 && _m.which == i) ? 4 : 0;
        draw_sprite(spr_mp_tiles, 3, _x - 24, _f - 64);
        draw_sprite(spr_mp_tiles, 3, _x + 8, _f - 64);
        draw_sprite(spr_mp_tiles, ((_m.used & (1 << i)) != 0) ? 2 : 1, _x - 8, _f - 64 - _up);
    }
};

mp_side_draw = function()
{
    var _b = mp_b;
    if (_b.kind == 101)
    {
        gpu_set_tex_filter(true);
        for (var i = 0; i < array_length(mp_bp); i++)
        {
            var _p = mp_bp[i];
            var _age = _b.clock - _p.born;
            if (_age < 0)
            {
                continue;
            }
            var _x = _p.x + (_p.vx * _age);
            var _c = 0.215;
            var _y = _b.floor + 7;
            var _walk = [spr_kd_club, spr_kd_diamond, spr_kd_spade, spr_kd_heart];
            var _pops = [spr_kd_club_in, spr_kd_diamond_in, spr_kd_spade_in, spr_kd_heart_in];
            var _i = min(3, _p.num);
            var _fr = floor(_age * 24);
            if (_fr < 5)
            {
                draw_sprite_ext(_pops[_i], _fr, _x, _y, _c * sign(_p.vx), _c, 0, c_white, 1);
            }
            else
            {
                draw_sprite_ext(_walk[_i], (_fr + _p.a) % 16, _x, _y, _c * sign(_p.vx), _c, 0, (_p.num == 4) ? #B4A0B4 : c_white, 1);
            }
            if (_p.pop >= 0)
            {
                // the heart flies off when u parry it
                var _h = floor((_b.clock - _p.pop) * 24);
                if (_h < 32)
                {
                    draw_sprite_ext(spr_kd_pop, _h, _x, _b.floor - 14, 0.4, 0.4, 0, c_white, 1);
                }
            }
        }
        gpu_set_tex_filter(false);
    }
    else
    {
        mp_m_draw();
    }
    for (var i = 0; i < array_length(mp_shots); i++)
    {
        var _s = mp_shots[i];
        var _c = _s.big ? #FF78C8 : #78DCFF;
        draw_line_width_color(_s.x, _s.y, _s.x - lengthdir_x(9, _s.dir), _s.y - lengthdir_y(9, _s.dir), _s.big ? 4 : 3, _c, c_white);
        draw_circle_color(_s.x, _s.y, _s.big ? 3.4 : 2.4, c_white, _c, false);
    }
    if (global.mp_guns)
    {
        if (!global.mp_down)
        {
            mp_hand_draw(obj_player.x, obj_player.y, mp_gun_dir, mp_shooting);
        }
        with (obj_mp_remote)
        {
            var _p = other.mp_find(pid);
            if (_p != undefined && !down)
            {
                other.mp_hand_draw(x, y, _p.aim, (_p.flags & 32) != 0);
            }
        }
    }
    draw_set_color(c_white);
};

mp_m_draw = function()
{
    var _b = mp_b;
    var _m = _b.m;
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if (_m.item != 0)
    {
        draw_sprite(spr_mp_mario, 22 + _m.item, _m.ix, _m.iy);
    }
    for (var i = 0; i < array_length(_b.fires); i++)
    {
        var _s = _b.fires[i];
        if (_s.boom > 0)
        {
            draw_sprite(spr_mp_mario, 28, _s.x, _s.y + 8);
        }
        else
        {
            draw_sprite_ext(spr_mp_mario, 26, _s.x + (4 * dsin(_s.x * 12)), _s.y + 4 + (4 * dcos(_s.x * 12)), 1, 1, _s.x * 12, c_white, 1);
        }
    }
    // small 0-6, big 7-14, fire 15-22. each: stand, run x3, skid, jump, (dead) / (throw, crouch)
    var _sets = [0, 7, 15];
    var _set = _sets[_m.p];
    if (_m.grow > 0 && (floor(_b.clock * 15) % 2) == 0)
    {
        _set = (_m.p == 2) ? 7 : 0;
    }
    var _fr = _set;
    if (_m.dead > 0)
    {
        _fr = 6;
    }
    else if (_m.air)
    {
        _fr = _set + 5;
    }
    else if (_m.skid)
    {
        _fr = _set + 4;
    }
    else if (_m.pose > 0 && _m.p == 2)
    {
        _fr = _set + 6;
    }
    else if (abs(_m.vx) > 0.1)
    {
        _fr = _set + 1 + (floor(_m.walk / 10) % 3);
    }
    var _see = _m.inv <= 0 || _m.dead > 0 || (floor(_b.clock * 30) % 2) == 0;
    var _fly = 0;
    if (_b.over >= 0)
    {
        // the last death: jumps up and falls off the screen
        var _u = max(0, _b.over - 0.5) * 60;
        _fly = (-4 * _u) + (0.0625 * _u * _u);
        _fr = 6;
        _see = true;
    }
    if (_see)
    {
        var _col = c_white;
        if (_m.star > 0)
        {
            var _cols = [c_white, #FFA0A0, #A0FFA0, #A0C8FF];
            _col = _cols[floor(_b.clock * 20) % 4];
        }
        draw_sprite_ext(spr_mp_mario, _fr, round(_b.rx), round(_b.ry) + _fly + 1, _m.face, 1, 0, _col, 1);
    }
    for (var i = 0; i < array_length(_b.pops); i++)
    {
        mp_m_text(_b.pops[i][0], _b.pops[i][1], _b.pops[i][2], 10);
    }
};

// the top line of the old game, and the black GAME OVER screen
mp_m_hud = function(arg0, arg1)
{
    var _m = mp_b.m;
    var _life = max(0, ceil(mp_b.hp / 3));
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if (mp_b.over >= 1.6)
    {
        draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
        menu_text(arg0 / 2, arg1 * 0.45, "MARIO", 44, 16777215);
        menu_text(arg0 / 2, arg1 * 0.55, "GAME OVER", 64, 16777215);
        exit;
    }
    var _y = 34;
    menu_text(arg0 * 0.36, _y, "MARIO", 26, 16777215);
    menu_text(arg0 * 0.36, _y + 28, string_replace_all(string_format(_m.pts, 6, 0), " ", "0"), 26, 16777215);
    menu_text(arg0 * 0.48, _y + 28, "LIVES x" + string(_life), 26, 16777215);
    menu_text(arg0 * 0.6, _y, "WORLD", 26, 16777215);
    menu_text(arg0 * 0.6, _y + 28, string(mp_round div 10) + "-" + string(mp_round % 10), 26, 16777215);
    menu_text(arg0 * 0.7, _y, "TIME", 26, 16777215);
    menu_text(arg0 * 0.7, _y + 28, string(max(0, _m.clock)), 26, 16777215);
};
