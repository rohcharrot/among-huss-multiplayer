// AMONG HUSS MULTIPLAYER - everything lives on obj_menu, which is persistent.
mp_ready = true;
mp_version = 15;
mp_port = 6510;
mp_lan_port = 6511;
mp_max = 8;
global.mp_on = false;
global.mp_client = false;
global.mp_down = false;
mp_phase = "off";
mp_host = false;
mp_sock = -1;
mp_udp = -1;
mp_listen = -1;
mp_buf = buffer_create(1024, buffer_grow, 1);
mp_me = 0;
mp_next_id = 1;
mp_list = [];
mp_tick_n = 0;
mp_heard = 0;
mp_wait_time = 0;
mp_mode = 1;
mp_msg = "";
mp_msg_time = 0;
mp_note = "";
mp_note_time = 0;
mp_back = false;
mp_over = false;
mp_over_time = 0;
mp_over_round = 1;
mp_esc = false;
mp_seed_now = 0;
mp_round = 1;
mp_next = undefined;
mp_late = [];
mp_taken = {};
mp_games = [];
mp_pick_row = 0;
mp_time = 0;
mp_mx = 0;
mp_my = 0;
mp_foe_types = [obj_tinkywinky, obj_yharon, obj_eyeofcthulu, obj_eyeofcthuluMAD];
ini_open("multiplayer.ini");
mp_name = ini_read_string("mp", "name", "");
mp_ip = ini_read_string("mp", "ip", "");
ini_close();

mp_clean = function(arg0, arg1)
{
    var _out = "";
    if (!is_string(arg0))
    {
        return _out;
    }
    var _long = min(string_length(arg0), 200);
    for (var i = 1; i <= _long && string_length(_out) < arg1; i++)
    {
        var _c = ord(string_char_at(arg0, i));
        if (_c >= 32 && _c < 127)
        {
            _out += chr(_c);
        }
    }
    return _out;
};

mp_num = function(arg0, arg1, arg2, arg3)
{
    if (!is_numeric(arg0) || is_nan(arg0) || is_infinity(arg0))
    {
        return arg1;
    }
    return clamp(arg0, arg2, arg3);
};

mp_name = mp_clean(mp_name, 12);
if (mp_name == "")
{
    mp_name = "HUSS" + string(irandom_range(10, 99));
}

mp_say = function(arg0)
{
    mp_note = arg0;
    mp_note_time = 4;
};

mp_save = function()
{
    ini_open("multiplayer.ini");
    ini_write_string("mp", "name", mp_name);
    ini_write_string("mp", "ip", mp_ip);
    ini_close();
};

mp_send = function(arg0, arg1)
{
    if (arg0 < 0)
    {
        return -1;
    }
    if (arg0 == mp_via)
    {
        mp_rl_send("UP|" + json_stringify(arg1));
        return 1;
    }
    if (arg0 >= mp_far)
    {
        mp_rl_send("TO|" + string(arg0 - mp_far) + "|" + json_stringify(arg1));
        return 1;
    }
    buffer_seek(mp_buf, buffer_seek_start, 0);
    buffer_write(mp_buf, buffer_string, json_stringify(arg1));
    return network_send_packet(arg0, mp_buf, buffer_tell(mp_buf));
};

// host -> everybody who finished the handshake
mp_all = function(arg0)
{
    buffer_seek(mp_buf, buffer_seek_start, 0);
    var _json = json_stringify(arg0);
    buffer_write(mp_buf, buffer_string, _json);
    var _size = buffer_tell(mp_buf);
    var _far = "";
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].sock >= mp_far && mp_list[i].ok)
        {
            _far += ((_far == "") ? "" : ",") + string(mp_list[i].sock - mp_far);
        }
        else if (mp_list[i].sock >= 0 && mp_list[i].ok)
        {
            network_send_packet(mp_list[i].sock, mp_buf, _size);
        }
    }
    if (_far != "")
    {
        mp_rl_send("TO|" + _far + "|" + _json);
    }
};

mp_new = function(arg0, arg1)
{
    return 
    {
        pid: arg0,
        sock: arg1,
        ok: false,
        name: "?",
        col: 0,
        drawing: "",
        spr: -1,
        wlk: -1,
        body: "",
        hat: 0,
        tint: 0,
        look: "aaaaaa",
        cv: -1,
        bx: -9999,
        by: -9999,
        px: 0,
        py: 0,
        side: 1,
        flags: 0,
        aim: 0,
        hp: 3,
        vote: -1,
        cid: (arg1 >= mp_far) ? (arg1 - mp_far) : 0,
        who: 0,
        wait: false,
        brk: false,
        chosen: false,
        at: current_time,
        seen: false,
        heard: current_time
    };
};

mp_find = function(arg0)
{
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].pid == arg0)
        {
            return mp_list[i];
        }
    }
    return undefined;
};

mp_find_sock = function(arg0)
{
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].sock == arg0)
        {
            return mp_list[i];
        }
    }
    return undefined;
};

// the ones who play. somebody who waits to get in doesnt count yet
mp_count = function()
{
    var _n = 0;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        _n += ((mp_list[i].ok && !mp_list[i].wait) ? 1 : 0);
    }
    return _n;
};

mp_total = function()
{
    var _n = 0;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        _n += (mp_list[i].ok ? 1 : 0);
    }
    return _n;
};
mp_live_r = 0;
mp_asked = false;

mp_tell_list = function()
{
    var _all = [];
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (_p.ok)
        {
            array_push(_all, 
            {
                i: _p.pid,
                n: _p.name,
                c: _p.col,
                d: _p.drawing,
                b: _p.body,
                h: _p.hat,
                g: _p.tint,
                k: _p.cid,
                w: _p.who,
                u: _p.look,
                z: _p.wait ? 1 : 0
            });
        }
    }
    mp_all(
    {
        t: "pl",
        p: _all,
        m: mp_mode,
        l: mp_lob_title(),
        x: mp_cap,
        q: mp_code,
        o: mp_opt_words(global.mp_on ? mp_opt : mp_opt_set),
        v: mp_lob_priv ? 1 : 0,
        r: global.mp_on ? mp_round : 0
    });
};

mp_stop_listen = function()
{
    if (mp_listen >= 0)
    {
        network_destroy(mp_listen);
    }
    mp_listen = -1;
    mp_games = [];
};

mp_start_listen = function()
{
    if (mp_listen < 0 && os_type != 24)
    {
        mp_listen = network_create_server(1, mp_lan_port, 8);
    }
    mp_games = [];
};

mp_close = function()
{
    mp_code = "";
    mp_lj = undefined;
    mp_lj_down = false;
    mp_heir = undefined;
    mp_chsel = undefined;
    mp_setpage = false;
    mp_live_r = 0;
    mp_asked = false;
    mp_host_pid = 0;
    mp_more_reset();
    if (mp_sock == mp_via || mp_rl_room != 0)
    {
        mp_rl_send("LEAVE");
        mp_rl_room = 0;
        mp_rl_listed = current_time - 2200;
    }
    if (mp_sock >= 0 && mp_sock != mp_via && mp_sock != 99998)
    {
        network_destroy(mp_sock);
    }
    if (mp_udp >= 0)
    {
        network_destroy(mp_udp);
    }
    mp_sock = -1;
    mp_udp = -1;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        mp_undress(mp_list[i]);
    }
    mp_list = [];
    with (obj_mp_remote)
    {
        instance_destroy();
    }
    mp_phase = "off";
    mp_host = false;
    global.mp_on = false;
    global.mp_client = false;
    global.mp_down = false;
    mp_over = false;
    mp_esc = false;
    mp_next = undefined;
    mp_cards_reset();
};

// leave or get thrown out, wherever we are
mp_quit = function(arg0)
{
    var _playing = global.mp_on;
    if (mp_host)
    {
        // friends from the server list keep playing, the server gives them a new host
        for (var i = 0; i < array_length(mp_list); i++)
        {
            if (mp_list[i].sock >= 0 && mp_list[i].sock < mp_via)
            {
                mp_send(mp_list[i].sock,
                {
                    t: "no",
                    m: "the host left"
                });
            }
        }
        // keep the socket for a moment or the goodbye never gets out
        mp_bury();
        mp_dying = (mp_sock == 99998) ? -1 : mp_sock;
        mp_dying_time = 0.5;
        mp_sock = -1;
    }
    mp_close();
    mp_chat_reset();
    mp_msg = arg0;
    mp_msg_time = (arg0 == "") ? 0 : 7;
    mp_pick_row = 0;
    var _alone = mp_solo;
    mp_solo = false;
    if (_playing)
    {
        mp_back = !_alone;
        start_wipe("menu");
    }
    else if (mode == "mp")
    {
        mp_start_listen();
    }
};

mp_dying = -1;
mp_dying_time = 0;
mp_bury = function()
{
    if (mp_dying >= 0)
    {
        network_destroy(mp_dying);
    }
    mp_dying = -1;
};

mp_host_game = function()
{
    mp_bury();
    mp_stop_listen();
    mp_close();
    // browsers cant open a port, so everyone joins through the relay (99998 = no real socket)
    mp_sock = (os_type == 24) ? 99998 : network_create_server(0, mp_port, mp_max - 1);
    if (mp_sock < 0)
    {
        mp_sock = -1;
        mp_start_listen();
        mp_msg = "cant host, port " + string(mp_port) + " is already used";
        mp_msg_time = 7;
        blip(snd_huh, 1);
        exit;
    }
    mp_udp = (os_type == 24) ? -1 : network_create_socket(1);
    mp_host = true;
    mp_me = 0;
    mp_next_id = 1;
    mp_mode = global.lunatic ? 2 : (global.baby_mode ? 0 : 1);
    var _p = mp_new(0, -1);
    _p.ok = true;
    mp_dress(_p, mp_name, global.skin_color, save_drawing, mp_my_body(), mp_hat, mp_tint);
    _p.look = mp_my_look;
    mp_list = [_p];
    mp_phase = "lobby";
    mp_pick_row = 0;
    mp_msg_time = 0;
    mp_save();
};

mp_join = function(arg0)
{
    arg0 = string_replace_all(arg0, " ", "");
    if (arg0 == "")
    {
        mp_msg = "type the ip of ur friend first";
        mp_msg_time = 5;
        blip(snd_huh, 1);
        exit;
    }
    mp_stop_listen();
    mp_close();
    mp_sock = network_create_socket(0);
    mp_phase = "join";
    mp_wait_time = 0;
    mp_heard = current_time;
    mp_msg_time = 0;
    mp_save();
    if (mp_sock < 0 || network_connect_async(mp_sock, arg0, mp_port) < 0)
    {
        mp_quit("couldnt connect");
    }
};

mp_flags = function()
{
    var _f = 0;
    if (instance_exists(obj_player))
    {
        _f = (obj_player.in_vent ? 1 : 0) + (global.mp_down ? 2 : 0) + (obj_player.is_dashing ? 4 : 0) + ((obj_player.taunt_timer > 0) ? 8 : 0);
    }
    if (mp_lj != undefined || mp_lj_down)
    {
        _f |= 2;
    }
    return (_f) + ((room == BOSS) ? 16 : 0) + ((global.mp_guns && mp_shooting) ? 32 : 0) + ((mp_star > 0) ? 64 : 0) + ((mp_cast > 0) ? 128 : 0);
};

mp_begin = function(arg0, arg1, arg2)
{
    global.mp_map = arg2;
    mp_maps = undefined;
    global.mp_on = true;
    global.mp_client = !mp_host;
    global.mp_down = false;
    mp_seed_now = arg0;
    mp_mode = arg1;
    mp_round = 1;
    mp_next = undefined;
    mp_late = [];
    mp_over = false;
    global.killer = "";
    mp_esc = false;
    mp_scores = [];
    mp_credit = -1;
    mp_results = undefined;
    mp_taken = {};
    mp_cards_reset();
    mp_more_reset();
    mp_chars_reset();
    mp_chsel = undefined;
    mp_setpage = false;
    mp_lj = undefined;
    mp_lj_down = false;
    mp_spec = -1;
    mp_spec_on = true;
    mp_b_at = "";
    mp_ghosts = [];
    mp_phase = "play";
    for (var i = 0; i < array_length(mp_list); i++)
    {
        mp_list[i].flags = 0;
        mp_list[i].hp = 3;
        mp_list[i].bx = -9999;
        mp_list[i].by = -9999;
        mp_list[i].wait = false;
        mp_list[i].seen = false;
    }
    if (mode == "mp")
    {
        mode = "main";
    }
    start_wipe("play");
    blip(snd_dash, 0.7);
    warp = 1;
};

mp_start = function()
{
    var _seed = irandom(1000000000);
    mp_all(
    {
        t: "go",
        s: _seed,
        m: mp_mode,
        o: mp_opt,
        w: global.mp_map
    });
    mp_begin(_seed, mp_mode, global.mp_map);
};

mp_finish = function(arg0)
{
    if (mp_over)
    {
        exit;
    }
    mp_over = true;
    mp_more_reset();
    mp_vote = undefined;
    global.mp_voting = false;
    mp_over_time = 0;
    mp_over_round = arg0;
    mp_results_make(arg0);
    mp_esc = false;
    audio_play_sound(snd_wall, 1, false);
};

mp_drop = function(arg0)
{
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i] == arg0)
        {
            array_delete(mp_list, i, 1);
            break;
        }
    }
    if (arg0.sock >= mp_far)
    {
        mp_rl_send("KICK|" + string(arg0.sock - mp_far));
    }
    else if (arg0.sock >= 0)
    {
        network_destroy(arg0.sock);
    }
    mp_undress(arg0);
    if (arg0.ok)
    {
        mp_say(arg0.name + " left");
        mp_tell_list();
    }
};

// an amogu got taken by somebody
mp_gone = function(arg0, arg1)
{
    if (room == BOSS)
    {
        array_push(mp_ghosts, arg0);
        exit;
    }
    with (obj_amogu)
    {
        if (!collected && variable_instance_exists(id, "mp_id") && mp_id == arg0)
        {
            if (arg1)
            {
                var _bx = x;
                var _by = y;
                with (obj_skeld_fx)
                {
                    burst(_bx, _by, 6, 4603135, 130);
                }
            }
            instance_destroy();
        }
    }
};

mp_host_take = function(arg0, arg1, arg2)
{
    var _key = "a" + string(arg0);
    if (mp_over || variable_struct_exists(mp_taken, _key))
    {
        exit;
    }
    variable_struct_set(mp_taken, _key, true);
    global.amongu = max(0, global.amongu - 1);
    if (arg2)
    {
        mp_gone(arg0, true);
    }
    var _who = (arg1 >= 0) ? arg1 : mp_credit;
    if (_who >= 0)
    {
        mp_score_add(_who);
    }
    var _tk =
    {
        t: "tk",
        r: mp_round,
        i: arg0,
        by: arg1,
        n: global.amongu
    };
    var _by = mp_find(arg1);
    if (_by != undefined)
    {
        // where they are, so they never stand still while amogus disappear
        _tk.x = round(_by.px);
        _tk.y = round(_by.py);
    }
    mp_all(_tk);
    var _pack = false;
    if (arg1 >= 0 && mp_have[58] > 0)
    {
        mp_pack++;
        if (mp_pack >= ((mp_have[58] > 1) ? 4 : 8))
        {
            mp_pack = 0;
            _pack = true;
        }
    }
    if (arg1 >= 0 && global.amongu > 0 && (_pack || random(1) < (0.2 * mp_have[11])))
    {
        var _more = [];
        with (obj_amogu)
        {
            if (!collected && variable_instance_exists(id, "mp_id") && mp_id != arg0 && !variable_struct_exists(other.mp_taken, "a" + string(mp_id)))
            {
                array_push(_more, mp_id);
            }
        }
        if (array_length(_more) > 0)
        {
            // the extra one counts for whoever grabbed the first
            mp_credit = arg1;
            mp_host_take(_more[irandom(array_length(_more) - 1)], -1, true);
            mp_credit = -1;
        }
    }
};

// ---- hooks used by the game code ----
global.mp_take = function(arg0)
{
    if (!global.mp_on)
    {
        global.amongu -= 1;
        exit;
    }
    mp_pocket = 1;
    if (mp_have[25] > 0 && !global.mp_down)
    {
        mp_juice++;
        if (mp_juice >= ((mp_have[25] > 1) ? 25 : 40))
        {
            mp_juice = 0;
            mp_tired = max(0, mp_tired - 10);
            with (obj_player)
            {
                if (player_health < max_health)
                {
                    player_health++;
                    heart_gain = 0;
                    audio_play_sound(snd_heal, 1, false);
                }
            }
        }
    }
    if (!variable_instance_exists(arg0, "mp_id"))
    {
        exit;
    }
    if (mp_host)
    {
        mp_host_take(arg0.mp_id, mp_me, false);
    }
    else
    {
        mp_send(mp_sock, 
        {
            t: "take",
            r: mp_round,
            i: arg0.mp_id,
            x: round(obj_player.x),
            y: round(obj_player.y)
        });
    }
};

global.mp_may_advance = function()
{
    if (!global.mp_on)
    {
        return true;
    }
    if (mp_over || mp_lj != undefined)
    {
        return false;
    }
    if (!mp_host)
    {
        return mp_next != undefined;
    }
    if (mp_vote_ok)
    {
        return true;
    }
    // back from the knight: dont start the cards while somebody is still on the way
    if (mp_vote == undefined && (current_time - mp_home_at) < 10000)
    {
        for (var i = 0; i < array_length(mp_list); i++)
        {
            if (mp_list[i].ok && mp_list[i].pid != mp_me && (mp_list[i].flags & 16) != 0)
            {
                return false;
            }
        }
    }
    if (mp_vote == undefined && mp_vote_next())
    {
        return true;
    }
    return false;
};

global.mp_round_begin = function(arg0)
{
    if (!global.mp_on)
    {
        exit;
    }
    if (mp_host)
    {
        mp_seed_now = irandom(1000000000);
    }
    mp_map_now(mp_host ? mp_map_pick(arg0) : floor(mp_num(mp_next.w, 0, 0, array_length(mp_map_names) - 1)));
    if (!mp_host)
    {
        mp_seed_now = mp_next.s;
        with (obj_amogu)
        {
            instance_destroy();
        }
    }
    global.mp_sp = mp_host ? mp_kind(arg0) : mp_next.x;
    mp_round = arg0;
    mp_taken = {};
    mp_vote = undefined;
    mp_vote_ok = false;
    mp_vote_stage = 0;
    global.mp_voting = false;
    mp_shield = mp_have[4];
    with (obj_player)
    {
        cutscene_frozen = false;
    }
    if (global.mp_down)
    {
        mp_revive(2, "U ARE BACK");
    }
};

global.mp_seed = function(arg0)
{
    if (global.mp_on)
    {
        random_set_seed(mp_seed_now + arg0);
    }
};

global.mp_unseed = function()
{
    if (global.mp_on)
    {
        randomize();
    }
};

global.mp_pick = function(arg0)
{
    if (!global.mp_on || mp_host)
    {
        if (!global.mp_on)
        {
            arg0.pick_foe();
        }
        else
        {
            if (global.mp_sp < 0)
            {
                repeat (30)
                {
                    arg0.pick_foe();
                    if (!mp_foe_banned(arg0.foe_now.enemy))
                    {
                        break;
                    }
                }
            }
            mp_all(
            {
                t: "rd",
                r: mp_round,
                s: mp_seed_now,
                k: arg0.foe_last,
                x: global.mp_sp,
                w: global.mp_map
            });
        }
        exit;
    }
    if (mp_next.k >= 0)
    {
        arg0.foe_last = mp_next.k;
        arg0.foe_now = arg0.foes[mp_next.k];
    }
    mp_next = undefined;
    // amogus that were taken before we even had the new round
    for (var i = 0; i < array_length(mp_late); i++)
    {
        global.amongu = mp_late[i].n;
        mp_gone(mp_late[i].i, false);
    }
    mp_late = [];
    if (mp_lj_down)
    {
        mp_lj_down = false;
        mp_go_ghost();
    }
};

global.mp_shared = function(arg0)
{
    return global.mp_on && global.mp_client && (arg0 == obj_tinkywinky || arg0 == obj_yharon || arg0 == obj_eyeofcthulu || arg0 == obj_eyeofcthuluMAD);
};

// true = we only fell over, dont end the run
global.mp_fall = function()
{
    if (!global.mp_on)
    {
        return false;
    }
    if (obj_player.in_vent)
    {
        // the soul box can get u in a vent, so fall out of it first
        with (obj_vents)
        {
            if (state != "out")
            {
                state = "out";
                obj_player.x = floors[now][0];
                obj_player.y = floors[now][1];
            }
        }
        obj_player.in_vent = false;
    }
    if (!global.mp_down && mp_lives > 0)
    {
        mp_lives--;
        mp_revive(1, "NOT TODAY!");
        with (obj_kreekcraft)
        {
            if (state == "failure")
            {
                state = "success";
            }
        }
        return true;
    }
    if (!global.mp_down)
    {
        mp_medic = 0;
        global.mp_down = true;
        audio_play_sound(snd_wall, 1, false);
        mp_bx = obj_player.x;
        mp_by = obj_player.y;
        mp_b_at = (room == BOSS || global.mp_arena) ? "" : mp_place_key();
        mp_spec_next(1);
        mp_say((room == BOSS || global.mp_arena) ? "U ARE DED. U COME BACK AFTER THE BOSS" : "U ARE DED. U COME BACK NEXT ROUND");
        with (obj_player)
        {
            image_alpha = 0.35;
            var _bx = x;
            var _by = y;
            with (obj_skeld_fx)
            {
                burst(_bx, _by, 40, 2629355, 320);
            }
        }
        with (obj_kreekcraft)
        {
            if (state == "failure")
            {
                state = "success";
            }
        }
    }
    return true;
};

// who a chaser should go for: the closest one still standing
global.mp_target = function(arg0)
{
    if (!global.mp_on)
    {
        return instance_nearest(arg0.x, arg0.y, obj_player);
    }
    var _best = instance_nearest(arg0.x, arg0.y, obj_player);
    var _far = (_best == -4 || global.mp_down) ? 1000000 : point_distance(arg0.x, arg0.y, _best.x, _best.y);
    with (obj_mp_remote)
    {
        if (!down && ready)
        {
            var _d = point_distance(arg0.x, arg0.y, x, y);
            if (_d < _far)
            {
                _far = _d;
                _best = id;
            }
        }
    }
    return _best;
};

mp_foe_n = 0;
mp_foe_pack = function()
{
    var _out = [];
    for (var i = 0; i < 4; i++)
    {
        with (mp_foe_types[i])
        {
            if (!variable_instance_exists(id, "mp_no"))
            {
                other.mp_foe_n++;
                mp_no = other.mp_foe_n;
            }
        }
    }
    with (obj_tinkywinky)
    {
        array_push(_out, [0, round(x * 10) / 10, round(y * 10) / 10, 0, spawn_timer, rage_time, mad ? 1 : 0, mp_no]);
    }
    with (obj_yharon)
    {
        array_push(_out, [1, round(x * 10) / 10, round(y * 10) / 10, round(image_angle), (state == "idle") ? 0 : ((state == "warning") ? 1 : 2), round(dash_direction), 0, mp_no]);
    }
    with (obj_eyeofcthulu)
    {
        array_push(_out, [2, round(x * 10) / 10, round(y * 10) / 10, round(image_angle), charging ? 1 : 0, round(charge_cooldown), transforming ? 1 : 0, mp_no]);
    }
    with (obj_eyeofcthuluMAD)
    {
        array_push(_out, [3, round(x * 10) / 10, round(y * 10) / 10, round(image_angle), charging ? 1 : 0, round(charge_cooldown), 0, mp_no]);
    }
    return _out;
};

mp_foes_apply = function(arg0)
{
    if (room != Skeld || !instance_exists(obj_player) || obj_player.intro_freeze > 0)
    {
        exit;
    }
    var _here = [];
    for (var i = 0; i < min(array_length(arg0), 12); i++)
    {
        var _f = arg0[i];
        var _kind = floor(mp_num(_f[0], 0, 0, 3));
        var _type = mp_foe_types[_kind];
        array_push(_here, _f[7]);
        var _foe = -4;
        with (_type)
        {
            if (variable_instance_exists(id, "mp_no") && mp_no == _f[7])
            {
                _foe = id;
            }
        }
        if (_foe == -4)
        {
            _foe = instance_create_layer(_f[1], _f[2], "Instances", _type);
            _foe.mp_no = _f[7];
            _foe.x = _f[1];
            _foe.y = _f[2];
            if (_kind >= 2)
            {
                _foe.image_xscale = 0.6;
                _foe.image_yscale = 0.6;
            }
        }
        if (!variable_instance_exists(_foe, "mp_x"))
        {
            _foe.mp_x = _f[1];
            _foe.mp_y = _f[2];
            _foe.mp_vx = 0;
            _foe.mp_vy = 0;
            _foe.mp_old = 0;
        }
        else
        {
            var _gap = clamp(_foe.mp_old, 1, 12);
            _foe.mp_vx = clamp((_f[1] - _foe.mp_sx) / _gap, -20, 20);
            _foe.mp_vy = clamp((_f[2] - _foe.mp_sy) / _gap, -20, 20);
            _foe.mp_x = _f[1];
            _foe.mp_y = _f[2];
            _foe.mp_old = 0;
        }
        _foe.mp_sx = _f[1];
        _foe.mp_sy = _f[2];
        _foe.mp_f = _f;
    }
    for (var i = 0; i < 4; i++)
    {
        with (mp_foe_types[i])
        {
            if (!variable_instance_exists(id, "mp_no") || !array_contains(_here, mp_no))
            {
                instance_destroy();
            }
        }
    }
};

// runs instead of the foes own brain on everybody who isnt the host
global.mp_puppet = function(arg0)
{
    if (!variable_instance_exists(arg0, "mp_f"))
    {
        exit;
    }
    with (arg0)
    {
        mp_old++;
        if (mp_old <= 8)
        {
            mp_x += mp_vx;
            mp_y += mp_vy;
        }
        var _was_x = x;
        var _was_y = y;
        if (point_distance(x, y, mp_x, mp_y) > 260)
        {
            x = mp_x;
            y = mp_y;
        }
        else
        {
            x = lerp(x, mp_x, 0.45);
            y = lerp(y, mp_y, 0.45);
        }
        switch (mp_f[0])
        {
            case 0:
                spawn_timer = mp_f[4];
                image_alpha = (spawn_timer > 0) ? (1 - (spawn_timer / 60)) : 1;
                var _rage = mp_f[5];
                if (_rage >= 0 && rage_time < 0)
                {
                    audio_play_sound(snd_enrage, 1, false);
                    with (obj_amogu_ui)
                    {
                        tinky_mad = true;
                        rage_show = 2.6;
                    }
                }
                rage_time = _rage;
                if (rage_time >= 0 || spawn_timer > 0)
                {
                    with (obj_player)
                    {
                        damage_cooldown = max(damage_cooldown, 0.3);
                    }
                }
                if (mp_f[6] == 1 && !mad)
                {
                    get_mad();
                    global.fx_shake(20, 0.6);
                }
                break;
            case 1:
                var _new = (mp_f[4] == 0) ? "idle" : ((mp_f[4] == 1) ? "warning" : "dash");
                if (_new != state)
                {
                    if (_new == "warning")
                    {
                        audio_play_sound(snd_warning, 1, false);
                    }
                    else if (_new == "dash")
                    {
                        global.fx_shake(12, 0.4);
                        audio_sound_pitch(audio_play_sound(snd_roar, 1, false), random_range(1.1, 1.25));
                    }
                }
                state = _new;
                dash_direction = mp_f[5];
                image_angle = (state == "idle") ? (image_angle + (angle_difference(mp_f[3], image_angle) * 0.3)) : dash_direction;
                image_angle = ((image_angle % 360) + 360) % 360;
                break;
            case 2:
                hsp = x - _was_x;
                vsp = y - _was_y;
                charging = mp_f[4] == 1;
                charge_cooldown = mp_f[5];
                if (mp_f[6] == 1 && !transforming)
                {
                    audio_play_sound(transform_sound, 1, false);
                }
                transforming = mp_f[6] == 1;
                image_angle = transforming ? (image_angle + spin_speed) : (image_angle + (angle_difference(mp_f[3], image_angle) * 0.4));
                break;
            case 3:
                hsp = x - _was_x;
                vsp = y - _was_y;
                if (mp_f[4] == 1 && !charging)
                {
                    audio_sound_pitch(audio_play_sound(charge_sound, 1, false), random_range(0.9, 1.1));
                }
                charging = mp_f[4] == 1;
                charge_cooldown = mp_f[5];
                image_angle += (angle_difference(mp_f[3], image_angle) * 0.4);
                break;
        }
    }
};

mp_by_mode_old = global.by_mode;
global.by_mode = function(arg0, arg1, arg2)
{
    if (global.mp_on)
    {
        return (mp_mode == 2) ? arg2 : ((mp_mode == 0) ? arg0 : arg1);
    }
    return mp_by_mode_old(arg0, arg1, arg2);
};

// ---- messages ----
mp_from_client = function(arg0, arg1)
{
    arg0.heard = current_time;
    switch (arg1.t)
    {
        case "hi":
            if (arg0.ok)
            {
                break;
            }
            if (arg1.v != mp_version)
            {
                mp_send(arg0.sock, 
                {
                    t: "no",
                    m: "the host has a different version of the mod"
                });
                break;
            }
            if (mp_total() >= mp_cap)
            {
                mp_send(arg0.sock,
                {
                    t: "no",
                    m: "the game is full"
                });
                break;
            }
            mp_dress(arg0, arg1.n, arg1.c, arg1.d, arg1.b, arg1.h, arg1.g);
            arg0.look = mp_look_ok(variable_struct_get(arg1, "u"));
            arg0.ok = true;
            if (mp_phase != "lobby" && global.mp_on)
            {
                // too late for this round. they get in at the next calm moment
                arg0.wait = true;
                arg0.at = current_time;
                arg0.flags = 2;
            }
            mp_send(arg0.sock, 
            {
                t: "id",
                i: arg0.pid
            });
            mp_tell_list();
            mp_say(arg0.name + " joined");
            blip(snd_ding, 1);
            break;
        case "st":
            if (!arg0.ok || !global.mp_on || arg0.wait)
            {
                break;
            }
            arg0.px = mp_num(arg1.x, arg0.px, -500, 9000);
            arg0.py = mp_num(arg1.y, arg0.py, -500, 9000);
            arg0.flags = floor(mp_num(arg1.f, 0, 0, 255));
            arg0.hp = floor(mp_num(arg1.h, 0, 0, 9));
            if (variable_struct_exists(arg1, "a"))
            {
                arg0.aim = mp_num(arg1.a, 0, 0, 360);
            }
            if (variable_struct_exists(arg1, "b"))
            {
                arg0.bx = mp_num(arg1.b[0], -9999, -500, 9000);
                arg0.by = mp_num(arg1.b[1], -9999, -500, 9000);
            }
            else
            {
                arg0.bx = -9999;
                arg0.by = -9999;
            }
            arg0.side = (mp_num(arg1.s, 1, -1, 1) < 0) ? -1 : 1;
            arg0.seen = true;
            break;
        case "ct":
            mp_chat_heard(arg0, arg1);
            break;
        case "ch":
            if (arg0.ok && (mp_phase == "lobby" || arg0.wait))
            {
                arg0.chosen = true;
                mp_ch_give(arg0, floor(mp_num(arg1.c, 0, 0, 3)));
            }
            break;
        case "rb":
            if (arg0.ok && global.mp_on && arg0.who == 2 && (arg0.flags & 2) == 0)
            {
                var _rb =
                {
                    t: "rb",
                    x: mp_num(arg1.x, 0, -500, 9000),
                    y: mp_num(arg1.y, 0, -500, 9000),
                    d: mp_num(arg1.d, 0, 0, 360),
                    c: mp_num(variable_struct_get(arg1, "c"), 45, 0, 100),
                    i: arg0.pid
                };
                mp_rb_fire(_rb.x, _rb.y, _rb.d, _rb.i, _rb.c);
                mp_all(_rb);
            }
            break;
        case "kh":
            if (arg0.ok && global.mp_on && (arg0.flags & 2) == 0)
            {
                var _hit = mp_num(arg1.d, 0, 0, 40);
                with (obj_knight)
                {
                    if (fight_active)
                    {
                        knight_health = max(0, knight_health - _hit);
                        knight_hit = max(knight_hit, 0.5);
                        bar_shake = 1;
                    }
                }
            }
            break;
        case "bh":
            if (arg0.ok && global.mp_on && (arg0.flags & 2) == 0)
            {
                mp_b_take(mp_num(arg1.d, 0, 0, 60), floor(mp_num(arg1.p, 0, 0, 2)));
            }
            break;
        case "vo":
            if (arg0.ok && mp_vote != undefined)
            {
                mp_vote_set(arg0, floor(mp_num(arg1.s, 0, 0, array_length(mp_vote.cards) - 1)));
            }
            break;
        case "take":
            if (arg0.ok && global.mp_on && mp_num(arg1.r, -1, -1, 100000) == mp_round)
            {
                var _i = floor(mp_num(arg1.i, -1, -1, 100000));
                if (_i >= 0 && _i < global.amogu_total)
                {
                    if (variable_struct_exists(arg1, "x"))
                    {
                        arg0.px = mp_num(arg1.x, arg0.px, -500, 9000);
                        arg0.py = mp_num(arg1.y, arg0.py, -500, 9000);
                    }
                    mp_host_take(_i, arg0.pid, true);
                }
            }
            break;
    }
};

mp_from_host = function(arg0)
{
    mp_heard = current_time;
    switch (arg0.t)
    {
        case "id":
            mp_me = arg0.i;
            mp_phase = "lobby";
            mp_pick_row = 0;
            blip(snd_ding, 1);
            break;
        case "ct":
            mp_chat_add(floor(mp_num(arg0.i, -1, -1, 100000)), arg0.n, mp_num(arg0.c, 0, 0, 99), mp_num(arg0.w, 0, 0, 3), arg0.m);
            break;
        case "no":
            mp_quit(mp_clean(arg0.m, 60));
            break;
        case "pl":
            mp_mode = floor(mp_num(arg0.m, 1, 0, 2));
            mp_lob_name = mp_clean(arg0.l, 20);
            mp_cap = floor(mp_num(arg0.x, 8, 2, 8));
            mp_code = mp_clean(arg0.q, 5);
            mp_lob_priv = arg0.v == 1;
            mp_opt_said = mp_clean(variable_struct_get(arg0, "o"), 140);
            mp_live_r = floor(mp_num(arg0.r, 0, 0, 9999));
            var _new = [];
            for (var i = 0; i < min(array_length(arg0.p), mp_max); i++)
            {
                var _in = arg0.p[i];
                var _p = mp_find(_in.i);
                if (_p == undefined)
                {
                    _p = mp_new(_in.i, -1);
                    _p.ok = true;
                    mp_dress(_p, _in.n, _in.c, _in.d, _in.b, _in.h, _in.g);
                    if (array_length(mp_list) > 0)
                    {
                        mp_say(_p.name + " joined");
                    }
                }
                _p.cid = floor(mp_num(_in.k, 0, 0, 100000));
                _p.who = floor(mp_num(_in.w, 0, 0, 3));
                _p.wait = _in.z == 1;
                _p.look = mp_look_ok(variable_struct_get(_in, "u"));
                array_push(_new, _p);
            }
            for (var i = 0; i < array_length(mp_list); i++)
            {
                if (!array_contains(_new, mp_list[i]))
                {
                    mp_say(mp_list[i].name + " left");
                    mp_undress(mp_list[i]);
                }
            }
            mp_list = _new;
            if (mp_live_r > 0 && !global.mp_on && mp_phase == "lobby" && !mp_asked && mp_find(mp_me) != undefined && mp_find(mp_me).wait)
            {
                // they are playing already: pick somebody while waiting
                mp_asked = true;
                mp_ch_open(false);
            }
            break;
        case "go":
            if (mp_phase == "lobby")
            {
                mp_begin(arg0.s, floor(mp_num(arg0.m, 1, 0, 2)), floor(mp_num(arg0.w, 0, 0, array_length(mp_map_names) - 1)));
            }
            break;
        case "st":
            if (!global.mp_on)
            {
                break;
            }
            for (var i = 0; i < array_length(arg0.p); i++)
            {
                var _in = arg0.p[i];
                var _p = mp_find(_in[0]);
                if (_p != undefined && _p.pid != mp_me)
                {
                    _p.px = _in[1];
                    _p.py = _in[2];
                    _p.side = _in[3];
                    _p.flags = _in[4];
                    _p.hp = _in[5];
                    _p.aim = _in[6];
                    _p.bx = (array_length(_in) > 8) ? _in[7] : -9999;
                    _p.by = (array_length(_in) > 8) ? _in[8] : -9999;
                    _p.seen = true;
                }
            }
            mp_foes_apply(arg0.f);
            if (variable_struct_exists(arg0, "o") && mp_b != undefined && mp_b.over < 0)
            {
                mp_b.x = arg0.o[0];
                mp_b.y = arg0.o[1];
                mp_b.z = arg0.o[2];
                mp_b.st = arg0.o[3];
                mp_b.hp = arg0.o[4];
                mp_b.top = max(1, arg0.o[5]);
                if (array_length(arg0.o) > 7)
                {
                    mp_b.tx = arg0.o[6];
                    mp_b.ty = arg0.o[7];
                }
                if (variable_struct_exists(arg0, "m"))
                {
                    mp_m_apply(arg0.m);
                }
            }
            if (variable_struct_exists(arg0, "k") && room == BOSS)
            {
                with (obj_knight)
                {
                    mp_x = arg0.k[0];
                    mp_y = arg0.k[1];
                    if (fight_active)
                    {
                        knight_health = arg0.k[2];
                        knight_max_health = max(1, arg0.k[3]);
                    }
                }
            }
            break;
        case "lj":
            if (!global.mp_on && !wipe_on)
            {
                mp_late_in(arg0);
            }
            break;
        case "hs":
            mp_heir_sync(arg0);
            break;
        case "rb":
            if (global.mp_on && arg0.i != mp_me)
            {
                mp_rb_fire(arg0.x, arg0.y, arg0.d, arg0.i, mp_num(variable_struct_get(arg0, "c"), 45, 0, 100));
            }
            break;
        case "sn":
            if (global.mp_on)
            {
                var _types = [obj_flowery, obj_mp_husk, obj_tinkywinky, obj_yharon, obj_eyeofcthulu, obj_eyeofcthuluMAD];
                var _near = instance_nearest(arg0.x, arg0.y, _types[floor(mp_num(arg0.k, 2, 2, 5))]);
                if (_near != -4)
                {
                    mp_stun(_near, mp_num(variable_struct_get(arg0, "z"), 40, 5, 100) / 10);
                }
            }
            break;
        case "dc":
            if (global.mp_on)
            {
                mp_dc_read(arg0.a);
            }
            break;
        case "ka":
            if (global.mp_on && room == BOSS)
            {
                array_push(mp_k_queue, arg0);
            }
            break;
        case "ba":
            if (global.mp_on)
            {
                mp_b_attack(arg0.a, arg0.s, arg0.x, arg0.y, arg0.m);
            }
            break;
        case "be":
            if (global.mp_on)
            {
                mp_b_die();
            }
            break;
        case "pz":
            if (global.mp_on && !wipe_on)
            {
                if (arg0.o == 1)
                {
                    mp_pause(true);
                }
                else
                {
                    mp_unpause_go();
                }
            }
            break;
        case "tk":
            if (global.mp_on && mp_next != undefined && arg0.r == mp_next.r)
            {
                array_push(mp_late, arg0);
            }
            else if (global.mp_on && arg0.r == mp_round)
            {
                global.amongu = arg0.n;
                if (is_real(arg0.by) && arg0.by >= 0)
                {
                    mp_score_add(arg0.by);
                }
                if (arg0.by != mp_me)
                {
                    var _p = mp_find(arg0.by);
                    if (_p != undefined && variable_struct_exists(arg0, "x"))
                    {
                        _p.px = mp_num(arg0.x, _p.px, -500, 9000);
                        _p.py = mp_num(arg0.y, _p.py, -500, 9000);
                    }
                    mp_gone(arg0.i, true);
                }
            }
            break;
        case "rd":
            if (global.mp_on)
            {
                mp_next = arg0;
                mp_late = [];
                global.amongu = 0;
                with (obj_amogu_ui)
                {
                    foe_transition = 0;
                }
            }
            break;
        case "vt":
            if (global.mp_on)
            {
                var _cards = [];
                var _evil = floor(mp_num(arg0.e, 0, 0, 3));
                for (var i = 0; i < clamp(array_length(arg0.c), 1, (_evil == 2) ? 80 : 3); i++)
                {
                    _cards[i] = floor(mp_num(arg0.c[i], 0, 0, (_evil == 2) ? 1099 : (array_length(mp_deck) - 1)));
                }
                mp_vote_begin(_cards, _evil);
            }
            break;
        case "vs":
            for (var i = 0; i < array_length(arg0.v); i++)
            {
                var _p = mp_find(arg0.v[i][0]);
                if (_p != undefined && _p.vote != arg0.v[i][1])
                {
                    _p.vote = arg0.v[i][1];
                    blip(snd_menuclick, 1);
                }
            }
            break;
        case "vr":
            if (mp_vote != undefined && mp_vote.won == -1)
            {
                mp_vote_win(floor(mp_num(arg0.s, 0, 0, array_length(mp_vote.cards) - 1)));
            }
            break;
        case "over":
            if (global.mp_on && !mp_over)
            {
                if (variable_struct_exists(arg0, "c"))
                {
                    mp_scores_read(arg0.c);
                }
                mp_finish(arg0.r);
            }
            break;
        case "rs":
            mp_over_leave();
            break;
    }
};

mp_hello = function()
{
    mp_send(mp_sock, 
    {
        t: "hi",
        v: mp_version,
        n: mp_name,
        c: global.skin_color,
        d: save_drawing,
        b: mp_my_body(),
        h: mp_hat,
        g: mp_tint,
        u: mp_my_look
    });
};

mp_async = function(arg0)
{
    if (mp_rl_async(arg0))
    {
        exit;
    }
    var _type = ds_map_find_value(arg0, "type");
    var _id = ds_map_find_value(arg0, "id");
    if (_type == 3)
    {
        var _size = ds_map_find_value(arg0, "size");
        var _data = undefined;
        if (_size > 0 && _size < 200000)
        {
            try
            {
                var _b = ds_map_find_value(arg0, "buffer");
                buffer_seek(_b, buffer_seek_start, 0);
                _data = json_parse(buffer_read(_b, buffer_string));
            }
            catch (_bad)
            {
                _data = undefined;
            }
        }
        if (!is_struct(_data) || !variable_struct_exists(_data, "t"))
        {
            exit;
        }
        try
        {
            if (_id == mp_listen && mp_listen >= 0)
            {
                if (_data.t == "lan" && _data.v == mp_version)
                {
                    mp_lan_seen(mp_clean(ds_map_find_value(arg0, "ip"), 45), mp_clean(_data.n, 12), floor(mp_num(_data.p, 1, 1, 8)), _data);
                }
            }
            else if (mp_host)
            {
                var _p = mp_find_sock(_id);
                if (_p != undefined)
                {
                    mp_from_client(_p, _data);
                }
            }
            else if (_id == mp_sock)
            {
                mp_from_host(_data);
            }
        }
        catch (_bad)
        {
            show_debug_message("MP bad message: " + string(_bad.message));
        }
        exit;
    }
    if (mp_host && _id == mp_sock)
    {
        var _s = ds_map_find_value(arg0, "socket");
        if (_type == 1)
        {
            if (array_length(mp_list) >= mp_cap)
            {
                network_destroy(_s);
                exit;
            }
            array_push(mp_list, mp_new(mp_next_id, _s));
            mp_next_id++;
        }
        else if (_type == 2)
        {
            var _p = mp_find_sock(_s);
            if (_p != undefined)
            {
                mp_drop(_p);
            }
        }
        exit;
    }
    if (!mp_host && _id == mp_sock && mp_sock >= 0)
    {
        if (_type == 4)
        {
            if (ds_map_find_value(arg0, "succeeded") == 1)
            {
                mp_heard = current_time;
                mp_hello();
            }
            else
            {
                mp_quit("couldnt connect. is the ip right?");
            }
        }
        else if (_type == 2)
        {
            mp_quit("the host is gone");
        }
    }
};

mp_lan_seen = function(arg0, arg1, arg2, arg3)
{
    // older versions dont send these two
    var _hard = variable_struct_exists(arg3, "m") ? floor(mp_num(arg3.m, 1, 0, 2)) : 1;
    var _room = variable_struct_exists(arg3, "r") ? floor(mp_num(arg3.r, 0, 0, 999999999)) : 0;
    var _title = variable_struct_exists(arg3, "l") ? mp_clean(arg3.l, 20) : arg1;
    var _top = variable_struct_exists(arg3, "x") ? floor(mp_num(arg3.x, 8, 2, 8)) : 8;
    for (var i = 0; i < array_length(mp_games); i++)
    {
        if (mp_games[i].ip == arg0)
        {
            mp_games[i].name = arg1;
            mp_games[i].count = arg2;
            mp_games[i].at = current_time;
            mp_games[i].hard = _hard;
            mp_games[i].rid = _room;
            mp_games[i].title = _title;
            mp_games[i].top = _top;
            exit;
        }
    }
    if (array_length(mp_games) < 4)
    {
        array_push(mp_games, 
        {
            ip: arg0,
            name: arg1,
            count: arg2,
            at: current_time,
            hard: _hard,
            rid: _room,
            title: _title,
            top: _top,
            ver: mp_version,
            map: -1,
            round: 0,
            open: true
        });
        blip(snd_menuclick, 1.4);
    }
};

// ---- every frame, even while menus are open ----
mp_tick = function()
{
    var _dt = min(delta_time / 1000000, 0.05);
    mp_tick_n++;
    mp_note_time = max(0, mp_note_time - _dt);
    mp_msg_time = max(0, mp_msg_time - _dt);
    mp_dying_time -= _dt;
    if (mp_dying >= 0 && mp_dying_time <= 0)
    {
        mp_bury();
    }
    if (global.mp_coming_back && room == Skeld)
    {
        mp_back_home();
    }
    else if (mp_stale && room == Skeld && !global.mp_coming_back && !instance_exists(obj_knightcut))
    {
        // a frozen skeld from a game that ended at the boss, start clean
        mp_stale = false;
        room_persistent = false;
        audio_stop_all();
        room_restart();
        exit;
    }
    if (mp_back && room == MENU && mode == "main" && page == "main" && wipe >= 1)
    {
        mp_back = false;
        intro_time = intro_length;
        mp_open();
    }
    mp_plus_tick();
    mp_rl_tick();
    if (mp_phase == "off" && mp_heir == undefined)
    {
        exit;
    }
    mp_heir_tick();
    if (mp_phase == "off")
    {
        exit;
    }
    if (mp_host)
    {
        for (var i = array_length(mp_list) - 1; i >= 0; i--)
        {
            var _p = mp_list[i];
            if (_p.sock >= 0 && (current_time - _p.heard) > (_p.ok ? 20000 : 6000))
            {
                mp_drop(_p);
            }
        }
    }
    else if ((current_time - mp_heard) > ((mp_phase == "join") ? 9000 : 20000))
    {
        mp_quit((mp_phase == "join") ? "nobody answered. is the ip right?" : "lost the host");
        exit;
    }
    if ((mp_tick_n % 60) == 0)
    {
        if (mp_host)
        {
            mp_all(
            {
                t: "hb"
            });
            if (mp_phase == "lobby" && mp_udp >= 0 && !mp_lob_priv)
            {
                buffer_seek(mp_buf, buffer_seek_start, 0);
                buffer_write(mp_buf, buffer_string, json_stringify(
                {
                    t: "lan",
                    v: mp_version,
                    n: mp_name,
                    p: mp_total(),
                    l: mp_lob_title(),
                    x: mp_cap,
                    m: mp_mode,
                    r: mp_rl_room
                }));
                network_send_broadcast(mp_udp, mp_lan_port, mp_buf, buffer_tell(mp_buf));
            }
        }
        else if (mp_phase != "join")
        {
            mp_send(mp_sock, 
            {
                t: "hb"
            });
        }
    }
    if (!global.mp_on)
    {
        exit;
    }
    if (mp_over)
    {
        mp_over_time += _dt;
        with (obj_player)
        {
            damage_cooldown = max(damage_cooldown, 1);
        }
        mp_over_tick();
        exit;
    }
    mp_pause_keys();
    mp_unpause_tick(_dt);
    if (mp_esc && !wipe_on)
    {
        if (global.tap(13))
        {
            mp_quit("");
            exit;
        }
    }
    if (mp_paused || (room != Skeld && room != BOSS) || !instance_exists(obj_player))
    {
        exit;
    }
    if (room == BOSS)
    {
        mp_boss_tick();
    }
    else
    {
        mp_carry =
        {
            hp: obj_player.max_health,
            a: obj_player.move_speed,
            b: obj_player.dash_speed,
            c: obj_player.dash_duration,
            d: obj_player.taunt_duration,
            e: obj_player.parry_window_time,
            f: obj_player.taunt_delay
        };
        if (mp_host)
        {
            mp_spread();
        }
    }
    mp_stats(_dt);
    mp_ab_tick(_dt);
    mp_late_tick();
    mp_lj_tick();
    mp_spec_tick();
    mp_vote_tick(_dt);
    mp_lms_tick(_dt);
    if (room == Skeld)
    {
        mp_trail_tick(_dt);
        mp_intro_tick(_dt);
        mp_b_tick(_dt);
        mp_foes_tick(_dt);
    }
    var _me = mp_find(mp_me);
    if (_me != undefined)
    {
        _me.px = obj_player.x;
        _me.py = obj_player.y;
        _me.side = (obj_player.image_xscale < 0) ? -1 : 1;
        _me.flags = mp_flags();
        _me.hp = obj_player.player_health;
        _me.bx = mp_bx;
        _me.by = mp_by;
        _me.seen = true;
    }
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (_p.pid == mp_me || !_p.ok || !_p.seen)
        {
            continue;
        }
        var _found = false;
        with (obj_mp_remote)
        {
            if (pid == _p.pid)
            {
                _found = true;
            }
        }
        if (!_found)
        {
            var _r = instance_create_layer(_p.px, _p.py, obj_player.layer, obj_mp_remote);
            _r.pid = _p.pid;
        }
    }
    if ((mp_tick_n % 3) == 0)
    {
        if (mp_host)
        {
            var _all = [];
            for (var i = 0; i < array_length(mp_list); i++)
            {
                var _p = mp_list[i];
                if (_p.ok && _p.seen)
                {
                    var _one = [_p.pid, round(_p.px * 10) / 10, round(_p.py * 10) / 10, _p.side, _p.flags, _p.hp, _p.aim];
                    if ((_p.flags & 2) != 0 && _p.bx > -9000)
                    {
                        array_push(_one, round(_p.bx), round(_p.by));
                    }
                    array_push(_all, _one);
                }
            }
            var _st =
            {
                t: "st",
                p: _all,
                f: mp_foe_pack()
            };
            if (mp_b != undefined && mp_b.over < 0)
            {
                _st.o = [round(mp_b.x), round(mp_b.y), round(mp_b.z * 100) / 100, mp_b.st, round(mp_b.hp * 10) / 10, mp_b.top];
                if (mp_b.kind == 100)
                {
                    array_push(_st.o, round(mp_b.tx), round(mp_b.ty));
                }
                if (mp_b.kind == 102)
                {
                    _st.m = mp_m_pack();
                }
            }
            if (mp_cd != undefined && instance_exists(obj_mp_cadence))
            {
                _st.c = mp_cd_pack();
            }
            with (obj_knight)
            {
                _st.k = [round(x), round(y), knight_health, knight_max_health];
            }
            mp_all(_st);
        }
        else if (_me != undefined)
        {
            var _st =
            {
                t: "st",
                x: round(_me.px * 10) / 10,
                y: round(_me.py * 10) / 10,
                s: _me.side,
                f: _me.flags,
                h: _me.hp
            };
            if (global.mp_guns)
            {
                _st.a = round(mp_gun_dir);
            }
            if (global.mp_down && mp_bx > -9000)
            {
                _st.b = [round(mp_bx), round(mp_by)];
            }
            mp_send(mp_sock, _st);
        }
    }
    if (mp_host)
    {
        var _up = 0;
        for (var i = 0; i < array_length(mp_list); i++)
        {
            if (mp_list[i].ok && (mp_list[i].flags & 2) == 0)
            {
                _up++;
            }
        }
        if (_up == 0 && !mp_cont_ask())
        {
            mp_all(
            {
                t: "over",
                r: mp_round,
                c: mp_scores_pack()
            });
            mp_finish(mp_round);
        }
    }
};

// ---- other players in the world ----
global.mp_remote_step = function(arg0)
{
    var _p = global.mp_on ? mp_find(arg0.pid) : undefined;
    if (_p == undefined)
    {
        instance_destroy(arg0);
        exit;
    }
    with (arg0)
    {
        ready = true;
        life += (min(delta_time, 50000) / 1000000);
        in_vent = (_p.flags & 1) != 0;
        down = (_p.flags & 2) != 0;
        dashing = (_p.flags & 4) != 0;
        var _pose = (_p.flags & 8) != 0;
        if (_pose && pose <= 0)
        {
            pose = 0.3;
            if (point_distance(x, y, obj_player.x, obj_player.y) < 420)
            {
                audio_play_sound(snd_taunt, 1, false, 0.5);
            }
        }
        pose = _pose ? max(0.01, pose - (delta_time / 1000000)) : 0;
        side = _p.side;
        if (point_distance(x, y, _p.px, _p.py) > 220)
        {
            x = _p.px;
            y = _p.py;
        }
        else
        {
            x = lerp(x, _p.px, 0.3);
            y = lerp(y, _p.py, 0.3);
        }
        if (dashing && (irandom(2) == 0) && !in_vent)
        {
            array_push(trail, [x, y, 1]);
        }
        for (var i = array_length(trail) - 1; i >= 0; i--)
        {
            trail[i][2] -= 0.07;
            if (trail[i][2] <= 0)
            {
                array_delete(trail, i, 1);
            }
        }
    }
};

global.mp_remote_draw = function(arg0)
{
    var _p = mp_find(arg0.pid);
    if (_p == undefined || arg0.in_vent || !sprite_exists(_p.spr))
    {
        exit;
    }
    var _x = arg0.x;
    var _y = arg0.y;
    var _s = 0.208;
    var _a = arg0.down ? 0.35 : 1;
    var _filter = gpu_get_tex_filter();
    gpu_set_tex_filter(true);
    for (var i = 0; i < array_length(arg0.trail); i++)
    {
        draw_sprite_ext(_p.spr, 0, arg0.trail[i][0], arg0.trail[i][1], _s * arg0.side, _s, 0, c_white, arg0.trail[i][2] * 0.4 * _a);
    }
    if (_p.who > 0 && !global.mp_side)
    {
        if (arg0.pose > 0.02)
        {
            draw_sprite_ext(spr_taunt, 0, _x - 35.75, _y - 39.6, 0.55, 0.55, 0, c_white, _a);
        }
        if (variable_instance_exists(arg0, "mp_an"))
        {
            mp_cl = _p.look;
            mp_char_draw(_p.who, arg0.mp_an, _x, _y, _a, c_white, arg0.mp_starred, arg0.mp_casting, false, (arg0.pose > 0.02) ? 1.2 : 1);
        }
        var _tall = [0, 1, 8, 2];
        _y -= _tall[_p.who];
    }
    else if (arg0.pose > 0.02)
    {
        draw_sprite_ext(spr_taunt, 0, _x - 35.75, _y - 39.6, 0.55, 0.55, 0, c_white, _a);
        draw_sprite_ext(_p.spr, 0, _x, _y, _s * 1.3 * arg0.side, _s * 1.3, 0, c_white, _a);
    }
    else if (point_distance(_x, _y, arg0.xprevious, arg0.yprevious) > 0.4)
    {
        if (arg0.dashing || !sprite_exists(_p.wlk))
        {
            draw_sprite_ext(_p.spr, 0, _x, _y, _s * arg0.side, _s, -arg0.side * 14, c_white, _a);
        }
        else
        {
            draw_sprite_ext(_p.wlk, floor(arg0.life * 11) % 4, _x, _y, 0.239 * arg0.side, 0.239, 0, c_white, _a);
        }
    }
    else
    {
        var _breath = sin(arg0.life * 3.4) * 0.028;
        draw_sprite_ext(_p.spr, 0, _x, _y - (11 * _breath), _s * arg0.side * (1 - _breath), _s * (1 + _breath), 0, c_white, _a);
    }
    draw_set_font(fnt_pink);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _t = 10 / string_height("A");
    draw_set_alpha(arg0.down ? 0.6 : 1);
    draw_set_color(c_black);
    draw_text_transformed(_x + 0.9, _y - 21.1, _p.name, _t, _t, 0);
    draw_set_color(arg0.down ? 10526880 : c_white);
    draw_text_transformed(_x, _y - 22, _p.name, _t, _t, 0);
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(-1);
    gpu_set_tex_filter(_filter);
};

// ---- the multiplayer tab ----
mp_open = function()
{
    mode = "mp";
    mp_time = -0.12;
    mp_pick_row = 0;
    warp = 0.5;
    keyboard_string = "";
    mp_browse = false;
    if (mp_phase == "off")
    {
        mp_start_listen();
    }
};

mp_leave_tab = function()
{
    mp_stop_listen();
    mp_save();
    mode = "main";
    go_page("main", 1);
    blip(snd_close, 1.1);
    warp = 0.4;
};

mp_rows = function()
{
    if (mp_phase == "join")
    {
        return [["cancel", "NEVER MIND"]];
    }
    if (mp_phase == "lobby")
    {
        if (mp_host && mp_setpage)
        {
            return [["lname", "LOBBY NAME"], ["lpriv", "WHO CAN JOIN"], ["lmax", "MAX PLAYERS"], ["lrule", "GAME RULES"], ["lback", "BACK"]];
        }
        return mp_host ? [["start", "START"], ["char", "CHARACTER"], ["set", "LOBBY SETTINGS"], ["leave", "LEAVE"]] : [["char", "CHARACTER"], ["leave", "LEAVE"]];
    }
    var _rows = [["name", "UR NAME"], ["host", "HOST A GAME"], ["browse", "FIND A GAME"], ["code", "JOIN BY CODE"], ["ip", "JOIN BY IP"], ["back", "BACK"]];
    if (os_type == 24)
    {
        array_delete(_rows, 4, 1);
    }
    if (mp_browse)
    {
        _rows = [];
        var _games = mp_br_games();
        for (var i = 0; i < array_length(_games); i++)
        {
            array_push(_rows, ["srv" + string(i), _games[i].title]);
        }
        array_push(_rows, ["main", "BACK"]);
    }
    return _rows;
};

mp_row_y = function(arg0)
{
    if (mp_browse && mp_phase == "off")
    {
        var _n = array_length(mp_br_games());
        if (arg0 >= _n)
        {
            return display_get_gui_height() * 0.86;
        }
        if (arg0 < mp_br_top || arg0 >= (mp_br_top + 7))
        {
            return -500;
        }
        return (display_get_gui_height() * 0.335) + ((arg0 - mp_br_top) * 54);
    }
    if (mp_phase == "lobby")
    {
        return (mp_host && mp_setpage) ? ((display_get_gui_height() * 0.69) + (arg0 * 43)) : ((display_get_gui_height() * 0.715) + (arg0 * 47));
    }
    return (display_get_gui_height() * 0.32) + (arg0 * 66);
};

mp_do = function(arg0)
{
    blip(snd_sword, 1.2);
    shake = max(shake, 0.5);
    press_time = 0;
    switch (arg0)
    {
        case "host":
            mp_host_game();
            break;
        case "ip":
            mp_join(mp_ip);
            break;
        case "start":
            if (mp_count() < 2)
            {
                mp_say("u need at least 1 friend");
                blip(snd_huh, 1);
                break;
            }
            mp_maps_open(false);
            break;
        case "char":
            mp_ch_open(false);
            break;
        case "set":
            mp_setpage = true;
            mp_pick_row = 0;
            break;
        case "lrule":
            mp_rule_open();
            break;
        case "lback":
            mp_setpage = false;
            mp_pick_row = 2;
            mp_lob_save();
            break;
        case "lpriv":
        case "lmax":
            mp_lob_change(arg0, 1);
            break;
        case "code":
            mp_code_join();
            break;
        case "leave":
        case "cancel":
            mp_quit("");
            break;
        case "back":
            mp_leave_tab();
            break;
        case "browse":
            mp_browse = true;
            mp_br_top = 0;
            mp_pick_row = 0;
            mp_rl_at = min(mp_rl_at, current_time - 5000);
            mp_rl_listed = -99999;
            break;
        case "main":
            mp_browse = false;
            mp_pick_row = 2;
            break;
        default:
            if (string_copy(arg0, 1, 3) == "srv")
            {
                var _i = real(string_digits(arg0));
                var _games = mp_br_games();
                if (_i < array_length(_games))
                {
                    mp_br_join(_games[_i]);
                }
            }
            break;
    }
};

mp_type = function(arg0, arg1, arg2)
{
    // every letter counts once
    var _add = mp_typed;
    var _del = mp_erase;
    mp_typed = "";
    mp_erase = false;
    if (keyboard_check(vk_control))
    {
        _add = "";
        if (keyboard_check_pressed(ord("V")) && clipboard_has_text())
        {
            _add = clipboard_get_text();
        }
    }
    _add = mp_clean(_add, 60);
    if (arg2)
    {
        _add = string_replace_all(_add, " ", "");
    }
    if (_add != "")
    {
        blip(snd_menuclick, 1.2);
    }
    arg0 = string_copy(arg0 + _add, 1, arg1);
    if (_del && string_length(arg0) > 0)
    {
        arg0 = string_copy(arg0, 1, string_length(arg0) - 1);
        blip(snd_menuclick, 0.8);
    }
    return global.mp_pad_type(arg0, arg1);
};

mp_br_key = "";
mp_typed = "";
mp_erase = false;
mp_erase_hold = 0;

mp_update = function(arg0)
{
    if (mp_chsel != undefined)
    {
        mp_ch_update(arg0);
        exit;
    }
    if (mp_maps != undefined)
    {
        mp_maps_update(arg0);
        exit;
    }
    if (mp_phase == "lobby" && mp_chat_update(arg0))
    {
        // writing or reading the chat, the lobby waits
        mp_time += arg0;
        exit;
    }
    mp_time += arg0;
    press_time += arg0;
    if (mp_phase == "off" && mp_listen < 0 && (mp_tick_n % 60) == 0)
    {
        mp_start_listen();
    }
    for (var i = array_length(mp_games) - 1; i >= 0; i--)
    {
        if ((current_time - mp_games[i].at) > 4000)
        {
            array_delete(mp_games, i, 1);
        }
    }
    var _rows = mp_rows();
    var _count = array_length(_rows);
    var _br = mp_browse && mp_phase == "off";
    // the list moves around while u look at it, so stay on the same game
    if (_br && mp_br_key != "" && mp_pick_row < array_length(mp_br_games()))
    {
        var _games = mp_br_games();
        for (var i = 0; i < array_length(_games); i++)
        {
            if ((string(_games[i].rid) + _games[i].ip) == mp_br_key)
            {
                mp_pick_row = i;
            }
        }
    }
    var _old = mp_pick_row;
    mp_pick_row = clamp(mp_pick_row, 0, _count - 1);
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _over = -1;
    for (var i = 0; i < _count; i++)
    {
        if (_mx > 30 && _mx < (_br ? 1190 : 760) && abs(_my - mp_row_y(i)) < (_br ? 26 : ((mp_phase == "lobby") ? 23 : 31)))
        {
            _over = i;
        }
    }
    if (_over != -1 && (_mx != mp_mx || _my != mp_my || global.click(1)))
    {
        mp_pick_row = _over;
    }
    mp_mx = _mx;
    mp_my = _my;
    if (global.tap(40))
    {
        mp_pick_row = (mp_pick_row + 1) % _count;
    }
    if (global.tap(38))
    {
        mp_pick_row = ((mp_pick_row + _count) - 1) % _count;
    }
    if (mp_pick_row != _old)
    {
        blip(snd_menuclick, 1);
        select_time = 0;
    }
    select_time += arg0;
    var _now = _rows[mp_pick_row][0];
    mp_br_key = "";
    if (_br)
    {
        var _list = mp_br_games();
        var _most = max(0, array_length(_list) - 7);
        if (mouse_wheel_down())
        {
            mp_br_top++;
            mp_pick_row = min(mp_pick_row + 1, _count - 1);
        }
        if (mouse_wheel_up())
        {
            mp_br_top--;
            mp_pick_row = max(mp_pick_row - 1, 0);
        }
        if (mp_pick_row < array_length(_list))
        {
            mp_br_key = string(_list[mp_pick_row].rid) + _list[mp_pick_row].ip;
            mp_br_top = clamp(mp_br_top, mp_pick_row - 6, mp_pick_row);
        }
        mp_br_top = clamp(mp_br_top, 0, _most);
        _now = _rows[mp_pick_row][0];
    }
    if (_now == "name")
    {
        mp_name = mp_type(mp_name, 12, false);
    }
    else if (_now == "ip")
    {
        mp_ip = mp_type(mp_ip, 45, true);
    }
    else if (_now == "code")
    {
        mp_code_in = string_copy(string_upper(string_letters(mp_type(mp_code_in, 60, true))), 1, 5);
    }
    else if (_now == "lname")
    {
        mp_lob_name = mp_type(mp_lob_name, 20, false);
    }
    else if ((_now == "lmax" || _now == "lpriv") && (global.tap(37) || global.tap(39)))
    {
        mp_lob_change(_now, global.tap(39) ? 1 : -1);
    }
    if (global.tap(27))
    {
        mp_do(_br ? "main" : ((mp_phase == "off") ? "back" : ((mp_phase == "lobby" && mp_setpage) ? "lback" : "leave")));
    }
    else if (global.tap(13) || (_over != -1 && global.click(1)))
    {
        if (_now == "name")
        {
            mp_name = (mp_name == "") ? "NOBODY" : mp_name;
            mp_pick_row = global.tap(13) ? 1 : 0;
        }
        else if (_now == "lname")
        {
            mp_lob_save();
            mp_pick_row = global.tap(13) ? 1 : 0;
        }
        else if (_now == "ip" && mp_ip == "")
        {
            mp_msg = "type the ip of ur friend first";
            mp_msg_time = 5;
        }
        else
        {
            mp_do(_now);
        }
    }
};

mp_draw = function(arg0, arg1)
{
    if (mp_chsel != undefined)
    {
        mp_ch_draw(arg0, arg1);
        exit;
    }
    if (mp_maps != undefined)
    {
        mp_maps_draw(arg0, arg1);
        exit;
    }
    var _sky = max(arg0 / 640, arg1 / 360) * 1.08;
    var _wide = 640 * _sky;
    var _sx = -((menu_time * 14) % (_wide * 2));
    var _tint = merge_color(c_white, #3C78FF, 0.45);
    for (var i = 0; i < 3; i++)
    {
        draw_sprite_ext(spr_cosmic, 0, _sx + (((i + 1) div 2) * _wide * 2), -arg1 * 0.04, _sky * ((i == 1) ? -1 : 1), _sky, 0, _tint, 1);
    }
    draw_set_font(fnt_pink);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    menu_text(62, arg1 * 0.12, (mp_browse && mp_phase == "off") ? "SERVER BROWSER" : ((mp_phase == "lobby") ? mp_lob_title() : "MULTIPLAYER"), (mp_phase == "lobby") ? 60 : 84, 16777215);
    var _gold = 5298175;
    if (mp_phase == "lobby")
    {
        menu_text(66, arg1 * 0.21, (mp_lob_priv ? "PRIVATE" : "PUBLIC") + "   " + string(mp_total()) + "/" + string(mp_cap) + "   " + mp_mode_names[mp_mode] + "   " + (mp_host ? "" : ((mp_live_r > 0) ? ("they are in round " + string(mp_live_r) + ". u get in soon" + string_repeat(".", 1 + (floor(menu_time * 3) % 3))) : "waiting for the host to start")), 24, _gold);
        if (mp_code != "")
        {
            draw_set_halign(fa_right);
            menu_text(arg0 - 40, arg1 * 0.075, "CODE", 24, 14141640);
            menu_text(arg0 - 40, arg1 * 0.145, mp_code, 62, _gold);
            draw_set_halign(fa_left);
        }
        var _rule = mp_host ? mp_opt_words(mp_opt_set) : mp_opt_said;
        if (_rule != "")
        {
            _rule = "RULES: " + _rule;
            menu_text(470, arg1 * 0.21, (string_length(_rule) > 60) ? (string_copy(_rule, 1, 58) + "...") : _rule, 19, 5921535);
        }
        var _shown = 0;
        for (var i = 0; i < array_length(mp_list); i++)
        {
            var _p = mp_list[i];
            if (!_p.ok)
            {
                continue;
            }
            var _cx = 150 + ((_shown % 4) * ((arg0 - 300) / 3));
            var _cy = arg1 * ((_shown < 4) ? 0.35 : 0.57);
            draw_set_halign(fa_center);
            slab(_cx - 92, _cy - 70, _cx + 88, _cy + 72, 10, 2624528, 2624528);
            if (sprite_exists(_p.spr))
            {
                gpu_set_tex_filter(true);
                mp_draw_who(_p, _cx, _cy - 14, 0.8, sin((menu_time * 2) + i) * 5, c_white, 1);
                gpu_set_tex_filter(false);
            }
            menu_text(_cx, _cy + 50, _p.name, 24, (_p.pid == mp_me) ? _gold : 16777215);
            draw_set_halign(fa_left);
            _shown++;
        }
        if (mp_host && _shown < 2)
        {
            var _where = (mp_lob_priv && mp_rl_room > 0) ? ((mp_code == "") ? "the server is old and has no codes yet, so ur friends cant join a private game" : "only friends with the code can join. they press JOIN BY CODE") : ((mp_rl_room > 0) ? "ur game is in the server list. tell ur friends to press FIND A GAME" : ((mp_rl_url == "") ? "same wifi: ur friends see this game in FIND A GAME" : "putting ur game in the server list..."));
            menu_text(66, arg1 * 0.60, _where, 23, 14141640);
            if (mp_rl_room <= 0)
            {
                menu_text(66, arg1 * 0.645, "over the internet: forward TCP port " + string(mp_port) + " or use a VPN like Radmin.", 23, 14141640);
            }
        }
    }
    else if (mp_phase == "join")
    {
        menu_text(66, arg1 * 0.21, "connecting" + string_repeat(".", 1 + (floor(menu_time * 3) % 3)), 30, _gold);
    }
    else if (!mp_browse)
    {
        menu_text(66, arg1 * 0.21, "play with up to 8 people", 26, _gold);
    }
    var _rows = mp_rows();
    if (mp_browse && mp_phase == "off")
    {
        mp_br_draw(arg0, arg1, mp_pick_row);
    }
    for (var i = 0; i < array_length(_rows); i++)
    {
        if (string_copy(_rows[i][0], 1, 3) == "srv")
        {
            continue;
        }
        var _y = mp_row_y(i);
        var _me = i == mp_pick_row;
        var _size = _me ? 44 : 38;
        var _word = _rows[i][1];
        if (_me)
        {
            slab(40, _y - 28, 90 + ((string_width(_word) * _size) / string_height("A")), _y + 28, 12, 11813400, 11813400);
        }
        menu_text(66, _y, _word, _size, _me ? 16777215 : 11179670);
        var _side = "";
        var _blink = (_me && frac(menu_time * 1.6) < 0.5) ? "|" : "";
        if (_rows[i][0] == "name")
        {
            _side = mp_name + _blink;
        }
        else if (_rows[i][0] == "ip")
        {
            _side = (mp_ip == "" && !_me) ? "..." : (mp_ip + _blink);
        }
        else if (_rows[i][0] == "code")
        {
            _side = (mp_code_in == "" && !_me) ? "..." : (mp_code_in + _blink);
        }
        else if (_rows[i][0] == "lname")
        {
            _side = (mp_lob_name == "" && !_me) ? mp_lob_title() : (mp_lob_name + _blink);
        }
        else if (_rows[i][0] == "lpriv")
        {
            _side = mp_lob_priv ? "ONLY WITH THE CODE" : "EVERYBODY";
        }
        else if (_rows[i][0] == "lmax")
        {
            _side = "<  " + string(mp_cap) + "  >";
        }
        else if (_rows[i][0] == "lrule")
        {
            _side = mp_opt_same(mp_opt_set) ? "NORMAL" : "CHANGED";
        }
        else if (_rows[i][0] == "char")
        {
            var _mine = mp_find(mp_me);
            _side = (_mine == undefined) ? "" : mp_char_names[_mine.who];
        }
        if (_side != "")
        {
            slab(456, _y - 21, 900, _y + 21, 8, 2624528, 2624528);
            menu_text(478, _y, _side, 30, _me ? _gold : 14141640);
        }
    }
    if (mp_phase != "lobby" && !(mp_browse && mp_phase == "off"))
    {
        gpu_set_tex_filter(true);
        global.skin_draw(arg0 * 0.84, arg1 * 0.55, 0.5, 0.5, sin(menu_time * 1.4) * 7, 16777215, 1);
        gpu_set_tex_filter(false);
    }
    if (mp_msg_time > 0)
    {
        menu_text(66, arg1 * ((mp_phase == "lobby") ? 0.965 : 0.93), mp_msg, 28, 5921535);
    }
    else if (mp_note_time > 0)
    {
        menu_text(66, arg1 * ((mp_phase == "lobby") ? 0.965 : 0.93), mp_note, 28, 5298175);
    }
    draw_set_halign(fa_right);
    menu_text(arg0 - 30, arg1 - 26, global.mp_hint("ARROWS: MOVE   ENTER: PICK   " + ((mp_phase == "lobby") ? "T: CHAT   " : "") + "ESC: " + ((mp_phase == "off") ? "BACK" : "LEAVE")), 20, 14997463);
    draw_set_halign(fa_left);
    if (mp_phase == "lobby")
    {
        mp_chat_draw(arg0, arg1);
    }
};

mp_mode_names = ["BABY MODE", "NORMAL MODE", "LUNATIC MODE"];

// ---- on top of the game ----
mp_hud = function(arg0, arg1)
{
    if ((room != Skeld && room != BOSS) || (variable_global_exists("intro_active") && global.intro_active && !mp_esc && !mp_paused))
    {
        exit;
    }
    draw_set_font(fnt_pink);
    draw_set_valign(fa_middle);
    mp_pause_draw(arg0, arg1);
    draw_set_halign(fa_left);
    var _y = 142;
    if (mp_paused && !mp_esc)
    {
        exit;
    }
    if (!mp_esc && !mp_over && instance_exists(obj_amogu_ui) && (obj_amogu_ui.foe_transition == 1 || obj_amogu_ui.foe_transition == 2))
    {
        exit;
    }
    // team buffs right under the hearts, then the other players
    var _n = 0;
    for (var i = 0; i < array_length(mp_deck); i++)
    {
        if (mp_have[i] > 0 && (i != 8 || mp_less == mp_round) && (i != 7 || mp_lives > 0))
        {
            // two columns so a long run still fits
            menu_text(20 + ((_n % 2) * 172), _y, ((mp_deck[i].when > 0) ? "- " : "") + mp_deck[i].name + ((mp_have[i] > 1) ? (" x" + string(mp_have[i])) : ""), 15, mp_deck[i].tint);
            _y += ((_n % 2) * 18);
            _n++;
        }
    }
    _y += (22 + ((_n % 2) * 18));
    for (var i = 0; i < array_length(mp_list); i++)
    {
        var _p = mp_list[i];
        if (_p.pid == mp_me || !_p.ok)
        {
            continue;
        }
        var _ded = (_p.flags & 2) != 0;
        if (sprite_exists(_p.spr))
        {
            gpu_set_tex_filter(true);
            mp_draw_who(_p, 36, _y, 0.36, 0, _ded ? c_gray : c_white, _ded ? 0.6 : 1);
        }
        menu_text(64, _y - 9, _p.name, 19, _ded ? 9474192 : 16777215);
        if (_ded)
        {
            menu_text(64, _y + 11, _p.wait ? "JOINING" : "DED", 15, _p.wait ? 5298175 : 5921535);
        }
        else
        {
            for (var k = 0; k < min(_p.hp, 5); k++)
            {
                draw_sprite_ext(spr_heart, 0, 72 + (k * 19), _y + 12, 0.06, 0.06, 0, c_white, 1);
            }
        }
        gpu_set_tex_filter(false);
        _y += 50;
    }
    mp_ab_hud(arg0, arg1);
    mp_foes_draw(arg0, arg1);
    mp_b_hud(arg0, arg1);
    mp_spec_draw();
    if (!mp_paused && mp_short != undefined)
    {
        mp_short_draw(arg0, arg1);
        mp_short_over(arg0, arg1);
    }
    mp_vote_draw(arg0, arg1);
    mp_intro_draw(arg0, arg1);
    draw_set_halign(fa_center);
    if (mp_lms && !mp_over && mp_vote == undefined)
    {
        var _big = max(0, 1 - (mp_lms_time / 0.35));
        draw_set_alpha((mp_lms_time < 3.5) ? 1 : 0.7);
        menu_text(arg0 / 2, arg1 * 0.13, mp_lms_who + " THE LAST ONE STANDING", ((mp_lms_time < 3.5) ? 46 : 26) + (_big * 60), 3984895);
        draw_set_alpha(1);
    }
    if (mp_note_time > 0 && !mp_over && mp_vote == undefined && mp_intro == undefined)
    {
        draw_set_alpha(min(1, mp_note_time));
        menu_text(arg0 / 2, arg1 * 0.2, mp_note, 32, 5298175);
        draw_set_alpha(1);
    }
    if (mp_over && mp_results_draw(arg0, arg1))
    {
        draw_set_halign(fa_center);
    }
    else if (mp_over)
    {
        draw_set_alpha(0.75 * min(1, mp_over_time * 2));
        draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
        draw_set_alpha(1);
        menu_text(arg0 / 2, arg1 * 0.42, mp_solo ? "U ARE DED" : "EVERYBODY IS DED", 84, 3984895);
        if (global.killer != "")
        {
            menu_text(arg0 / 2, arg1 * 0.64, (mp_solo ? "killed by " : "u got killed by ") + global.killer, 32, 5298175);
        }
        menu_text(arg0 / 2, arg1 * 0.56, "u got to round " + string(mp_over_round), 40, 16777215);
    }
    else if (mp_esc)
    {
        draw_set_alpha(0.6);
        draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
        draw_set_alpha(1);
        menu_text(arg0 / 2, arg1 * 0.4, "LEAVE THE GAME?", 70, 16777215);
        menu_text(arg0 / 2, arg1 * 0.52, global.mp_hint("ENTER: LEAVE     ESC: KEEP PLAYING"), 32, 5298175);
        mp_esc_settings(arg0, arg1);
        menu_text(arg0 / 2, arg1 * 0.6, mp_paused ? "the game is paused" : (mp_host ? "the game doesnt stop while this is open. P: PAUSE IT" : "the game doesnt stop while this is open"), 22, 14141640);
        if (mp_host)
        {
            menu_text(arg0 / 2, arg1 * 0.65, (mp_rl_room > 0 && mp_count() > 1) ? "the next player in the list becomes the host" : "u are the host, so it ends for everybody", 22, 5921535);
        }
    }
    draw_set_halign(fa_left);
};

// ---- put the tab in the main menu ----
variable_struct_set(item_info, "MULTIPLAYER", "collect amogus with ur friends");
mp_items_old = get_items;
get_items = function()
{
    var _items = mp_items_old();
    if (page == "main")
    {
        array_insert(_items, 1, "MULTIPLAYER");
    }
    return _items;
};
mp_gap_old = item_gap;
item_gap = function()
{
    return (page == "main") ? 46 : mp_gap_old();
};
mp_size_old = item_size;
item_size = function()
{
    return (page == "main") ? 33 : mp_size_old();
};
mp_press_old = press_item;
press_item = function(arg0)
{
    var _main = mode == "main";
    mp_press_old(arg0);
    if (arg0 == "MULTIPLAYER" && _main && !kick_on)
    {
        start_swipe("ONLINE", mp_open);
    }
    else if (arg0 == "BACK" && _main && page == "main")
    {
        go_page("main", 4);
    }
};
mp_info_old = close_info;
close_info = function()
{
    mp_info_old();
    go_page("main", 2);
};
mp_custom_old = close_custom;
close_custom = function()
{
    mp_custom_old();
    go_page("main", 3);
};

if (os_type != 24)
{
    window_set_caption("Among Huss If It Was Good");
}
