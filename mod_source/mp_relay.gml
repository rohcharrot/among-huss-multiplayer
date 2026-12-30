// ---- the server browser: a relay on the internet keeps the list and passes the messages on ----
// server.txt (next to the game) holds its address, like wss://huss.example.com
mp_rl = -1;
mp_rl_ok = false;
mp_rl_url = "";
mp_rl_at = -99999;
mp_rl_part = "";
mp_rl_room = 0;
mp_rl_want = 0;
mp_rl_got = false;
mp_rl_buf = buffer_create(1024, buffer_grow, 1);
mp_rl_in = buffer_create(4096, buffer_grow, 1);
mp_rl_games = [];
mp_rl_sent = 0;
mp_rl_listed = -99999;
mp_rl_host = "";
mp_rl_port = 443;
mp_rl_safe = true;
mp_browse = false;
mp_br_top = 0;
mp_far = 100000;
mp_via = 99999;
if (file_exists("server.txt"))
{
    var _f = file_text_open_read("server.txt");
    if (_f >= 0)
    {
        while (!file_text_eof(_f) && mp_rl_url == "")
        {
            var _line = string_trim(file_text_read_string(_f));
            file_text_readln(_f);
            if (string_copy(_line, 1, 6) == "wss://" || string_copy(_line, 1, 5) == "ws://")
            {
                mp_rl_url = _line;
            }
        }
        file_text_close(_f);
    }
}
// a web page has no server.txt next to it
if (mp_rl_url == "" && os_type == 24)
{
    mp_rl_url = "wss://huss.azuretime.lol";
}
if (mp_rl_url != "")
{
    mp_rl_safe = string_copy(mp_rl_url, 1, 6) == "wss://";
    mp_rl_host = string_replace(string_replace(mp_rl_url, "wss://", ""), "ws://", "");
    var _cut = string_pos("/", mp_rl_host);
    if (_cut > 0)
    {
        mp_rl_host = string_copy(mp_rl_host, 1, _cut - 1);
    }
    mp_rl_port = mp_rl_safe ? 443 : 80;
    _cut = string_pos(":", mp_rl_host);
    if (_cut > 0)
    {
        var _num = string_digits(string_delete(mp_rl_host, 1, _cut));
        mp_rl_port = (_num == "") ? mp_rl_port : real(_num);
        mp_rl_host = string_copy(mp_rl_host, 1, _cut - 1);
    }
}

mp_rl_send = function(arg0)
{
    if (mp_rl < 0 || !mp_rl_ok)
    {
        exit;
    }
    buffer_seek(mp_rl_buf, buffer_seek_start, 0);
    buffer_write(mp_rl_buf, buffer_string, arg0);
    network_send_raw(mp_rl, mp_rl_buf, buffer_tell(mp_rl_buf));
    mp_rl_sent = current_time;
};

mp_rl_close = function()
{
    if (mp_rl >= 0)
    {
        network_destroy(mp_rl);
    }
    mp_rl = -1;
    mp_rl_ok = false;
    mp_rl_part = "";
    mp_rl_room = 0;
    mp_code = "";
    mp_rl_got = false;
    mp_rl_games = [];
};

// the connection went away on its own
mp_rl_lost = function()
{
    mp_rl_close();
    mp_rl_at = current_time;
    if (mp_sock == mp_via)
    {
        mp_quit("lost the server");
        exit;
    }
    if (mp_host)
    {
        for (var i = array_length(mp_list) - 1; i >= 0; i--)
        {
            if (mp_list[i].sock >= mp_far)
            {
                mp_drop(mp_list[i]);
            }
        }
    }
};

mp_rl_info = function()
{
    return json_stringify(
    {
        n: mp_name,
        v: mp_version,
        m: mp_mode,
        w: global.mp_on ? global.mp_map : -1,
        r: global.mp_on ? mp_round : 0,
        o: (mp_phase == "lobby") ? 1 : 0,
        p: mp_total(),
        l: mp_lob_title(),
        x: mp_cap,
        h: mp_lob_priv ? 1 : 0
    });
};

mp_rl_tick = function()
{
    if (mp_rl_url == "")
    {
        exit;
    }
    var _hosting = mp_host && mp_phase != "off" && !mp_solo;
    var _need = _hosting || mp_sock == mp_via || (mode == "mp" && mp_phase == "off" && (mp_lbd == undefined || mp_lbd.link)) || mp_sy_want > 0;
    if (!_need)
    {
        if (mp_rl >= 0 && mp_phase != "off")
        {
            mp_rl_close();
        }
        else if (mp_rl >= 0 && mode != "mp" && !mp_back)
        {
            mp_rl_close();
        }
        exit;
    }
    if (mp_rl < 0)
    {
        if ((current_time - mp_rl_at) < 5000)
        {
            exit;
        }
        mp_rl_at = current_time;
        mp_rl = network_create_socket(mp_rl_safe ? 7 : 6);
        if (mp_rl >= 0 && network_connect_raw_async(mp_rl, mp_rl_host, mp_rl_port) < 0)
        {
            mp_rl_close();
        }
        exit;
    }
    if (!mp_rl_ok)
    {
        if ((current_time - mp_rl_at) > 12000)
        {
            mp_rl_close();
            mp_rl_at = current_time;
        }
        exit;
    }
    if (mp_phase == "off" && mode != "mp")
    {
        exit;
    }
    if (_hosting)
    {
        if (mp_rl_room == 0)
        {
            mp_rl_room = -1;
            mp_rl_send("HOST|" + mp_rl_info());
        }
        else if ((mp_tick_n % 180) == 0)
        {
            mp_rl_send("INFO|" + mp_rl_info());
        }
    }
    else if (mp_phase == "off" && (current_time - mp_rl_listed) > 2500)
    {
        mp_rl_listed = current_time;
        mp_rl_send("LIST");
    }
    if ((current_time - mp_rl_sent) > 10000)
    {
        mp_rl_send("PING|");
    }
};

// true = this event was for us
mp_rl_async = function(arg0)
{
    if (mp_rl < 0 || ds_map_find_value(arg0, "id") != mp_rl)
    {
        return false;
    }
    var _type = ds_map_find_value(arg0, "type");
    if (_type == 4)
    {
        if (ds_map_find_value(arg0, "succeeded") == 1)
        {
            mp_rl_ok = true;
            mp_rl_listed = -99999;
            mp_rl_sent = current_time;
        }
        else
        {
            mp_rl_lost();
        }
    }
    else if (_type == 2)
    {
        mp_rl_lost();
    }
    else if (_type == 3)
    {
        var _size = ds_map_find_value(arg0, "size");
        var _b = ds_map_find_value(arg0, "buffer");
        if (_size <= 0 || _size > 400000)
        {
            return true;
        }
        // every message ends with a zero, and one event can hold a piece of one or a few of them
        var _ended = buffer_peek(_b, _size - 1, buffer_u8) == 0;
        var _all = [];
        // only the bytes that belong to this event, a piece has no zero of its own to stop at
        if (buffer_get_size(mp_rl_in) < (_size + 1))
        {
            buffer_resize(mp_rl_in, _size + 1);
        }
        buffer_copy(_b, 0, _size, mp_rl_in, 0);
        buffer_poke(mp_rl_in, _size, buffer_u8, 0);
        buffer_seek(mp_rl_in, buffer_seek_start, 0);
        while (buffer_tell(mp_rl_in) < _size)
        {
            array_push(_all, buffer_read(mp_rl_in, buffer_string));
        }
        for (var i = 0; i < array_length(_all); i++)
        {
            var _text = mp_rl_part + _all[i];
            mp_rl_part = "";
            if (i == (array_length(_all) - 1) && !_ended)
            {
                mp_rl_part = (string_length(_text) > 400000) ? "" : _text;
                break;
            }
            try
            {
                mp_rl_msg(_text);
            }
            catch (_bad)
            {
                show_debug_message("MP bad relay message: " + string(_bad.message));
            }
        }
    }
    return true;
};

mp_rl_msg = function(arg0)
{
    var _cut = string_pos("|", arg0);
    if (_cut < 1)
    {
        exit;
    }
    var _what = string_copy(arg0, 1, _cut - 1);
    var _rest = string_delete(arg0, 1, _cut);
    switch (_what)
    {
        case "L":
            mp_rl_read_list(json_parse(_rest));
            break;
        case "H":
            if (mp_host)
            {
                mp_rl_room = real(_rest);
                mp_say(mp_lob_priv ? "ur private game is ready" : "ur game is in the server list");
            }
            break;
        case "C":
            if (mp_host)
            {
                mp_code = mp_clean(_rest, 5);
                mp_tell_list();
            }
            break;
        case "M":
            if (mp_sock == mp_via)
            {
                mp_heir = json_parse(_rest);
            }
            break;
        case "F":
            mp_say(mp_clean(_rest, 60));
            break;
        case "J":
            if (!mp_host || array_length(mp_list) >= mp_cap)
            {
                mp_rl_send("KICK|" + _rest);
                break;
            }
            array_push(mp_list, mp_new(mp_next_id, mp_far + real(_rest)));
            mp_next_id++;
            break;
        case "Q":
            var _left = mp_host ? mp_find_sock(mp_far + real(_rest)) : undefined;
            if (_left != undefined)
            {
                mp_drop(_left);
            }
            break;
        case "OK":
            if (mp_sock == mp_via)
            {
                mp_heard = current_time;
                mp_hello();
            }
            break;
        case "NO":
        case "X":
            if (mp_sock == mp_via)
            {
                mp_quit(mp_clean(_rest, 60));
            }
            break;
        case "D":
            if (mp_host)
            {
                var _bar = string_pos("|", _rest);
                var _p = mp_find_sock(mp_far + real(string_copy(_rest, 1, _bar - 1)));
                var _data = json_parse(string_delete(_rest, 1, _bar));
                if (_p != undefined && is_struct(_data) && variable_struct_exists(_data, "t"))
                {
                    mp_from_client(_p, _data);
                }
            }
            else if (mp_sock == mp_via)
            {
                var _data2 = json_parse(_rest);
                if (is_struct(_data2) && variable_struct_exists(_data2, "t"))
                {
                    mp_from_host(_data2);
                }
            }
            break;
    }
};

mp_rl_read_list = function(arg0)
{
    var _new = [];
    for (var i = 0; i < min(array_length(arg0), 100); i++)
    {
        var _g = arg0[i];
        array_push(_new, 
        {
            ip: "",
            rid: floor(mp_num(_g.id, 0, 0, 999999999)),
            name: mp_clean(_g.n, 12),
            title: (variable_struct_exists(_g, "l") && _g.l != "") ? mp_clean(_g.l, 20) : (mp_clean(_g.n, 12) + "S GAME"),
            top: floor(mp_num(_g.x, 8, 2, 8)),
            count: floor(mp_num(_g.p, 1, 1, 8)),
            ver: floor(mp_num(_g.v, 0, 0, 9999)),
            hard: floor(mp_num(_g.m, 1, 0, 2)),
            map: floor(mp_num(_g.w, -1, -1, array_length(mp_map_names) - 1)),
            round: floor(mp_num(_g.r, 0, 0, 9999)),
            open: _g.o == 1
        });
    }
    mp_rl_games = _new;
    mp_rl_got = true;
};

// same wifi first, then the internet. a game on both only shows once
mp_br_games = function()
{
    var _all = [];
    var _seen = [];
    for (var i = 0; i < array_length(mp_rl_games); i++)
    {
        array_push(_seen, mp_rl_games[i].rid);
    }
    // through the server is better: then somebody else can become the host
    for (var i = 0; i < array_length(mp_games); i++)
    {
        if (!array_contains(_seen, mp_games[i].rid))
        {
            array_push(_all, mp_games[i]);
        }
    }
    for (var i = 0; i < array_length(mp_rl_games); i++)
    {
        array_push(_all, mp_rl_games[i]);
    }
    return _all;
};

mp_br_status = function(arg0)
{
    if (arg0.ver != mp_version)
    {
        return "OTHER VERSION";
    }
    if (arg0.count >= arg0.top)
    {
        return "FULL";
    }
    return arg0.open ? "OPEN" : ("ROUND " + string(max(1, arg0.round)));
};

mp_br_join = function(arg0)
{
    var _s = mp_br_status(arg0);
    if (_s == "FULL" || _s == "OTHER VERSION")
    {
        mp_msg = (_s == "FULL") ? "that game is full" : "they have a different version of the mod";
        mp_msg_time = 5;
        blip(snd_huh, 1);
        exit;
    }
    if (arg0.ip != "")
    {
        mp_ip = arg0.ip;
        mp_join(mp_ip);
        exit;
    }
    mp_stop_listen();
    mp_close();
    mp_sock = mp_via;
    mp_phase = "join";
    mp_heard = current_time;
    mp_msg_time = 0;
    mp_save();
    mp_rl_send("JOIN|" + string(arg0.rid));
};

mp_br_draw = function(arg0, arg1, arg2)
{
    var _games = mp_br_games();
    var _n = array_length(_games);
    var _gold = 5298175;
    var _cols = [66, 450, 590, 780, 970];
    var _head = ["LOBBY", "PLAYERS", "MODE", "MAP", "STATUS"];
    for (var i = 0; i < 5; i++)
    {
        menu_text(_cols[i], arg1 * 0.275, _head[i], 22, 14141640);
    }
    for (var i = mp_br_top; i < min(_n, mp_br_top + 7); i++)
    {
        var _g = _games[i];
        var _y = mp_row_y(i);
        var _me = i == arg2;
        var _s = mp_br_status(_g);
        var _c = (_s == "FULL" || _s == "OTHER VERSION") ? 11179670 : 16777215;
        slab(40, _y - 23, 1190, _y + 23, 8, _me ? 11813400 : 2624528, _me ? 11813400 : 2624528);
        menu_text(_cols[0], _y, _g.title, 28, _c);
        menu_text(_cols[1], _y, string(_g.count) + "/" + string(_g.top), 28, _c);
        menu_text(_cols[2], _y, string_replace(mp_mode_names[_g.hard], " MODE", ""), 26, _c);
        menu_text(_cols[3], _y, (_g.map < 0) ? "..." : mp_map_names[_g.map], 26, _c);
        menu_text(_cols[4], _y, _s + ((_g.ip != "") ? "  (WIFI)" : ""), 26, (_s == "OPEN") ? _gold : _c);
    }
    if (_n > 7)
    {
        menu_text(1210, arg1 * 0.275, string(_n) + " GAMES", 22, 14141640);
    }
    var _say = "";
    if (mp_rl_url == "")
    {
        _say = "no server set up yet, so this only shows games on ur wifi";
    }
    else if (!mp_rl_ok || !mp_rl_got)
    {
        _say = "connecting to the server" + string_repeat(".", 1 + (floor(menu_time * 3) % 3));
    }
    else if (_n == 0)
    {
        _say = "nobody is hosting right now. host one!";
    }
    if (_say != "")
    {
        menu_text(66, arg1 * 0.21, _say, 26, _gold);
    }
    else
    {
        menu_text(66, arg1 * 0.21, "pick a game to join", 26, _gold);
    }
};
