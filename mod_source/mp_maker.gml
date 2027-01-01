// ================= THE MOD MAKER =================
// makes the same mod.json as a folder mod, just without writing one
mp_mk = undefined;
mp_mk_pics = ["spr_amogu", "spr_star", "spr_heart", "spr_cookie", "spr_burgersauce", "spr_lemonade", "spr_jellygooby", "spr_sword", "spr_crewmate", "spr_cyan", "spr_orange", "spr_yellow", "spr_pink", "spr_gooby", "spr_camel", "spr_bonzi1", "spr_baldi", "spr_glados", "spr_mimic", "spr_viciousbee", "spr_pepsicat", "spr_kreekcraft", "spr_spamton", "spr_gerson", "spr_flowery", "spr_eye", "spr_yharon", "spr_tinkywinky", "spr_tinkywinkyMAD", "spr_vent", "spr_boxheart", "spr_messibro", "spr_playerded", "spr_dead"];
mp_mk_cols = ["#FFC83C", "#FF8C3C", "#FF5050", "#FF6EDC", "#A078FF", "#50A0FF", "#5AE6DC", "#78E678", "#FFF05A", "#FFFFFF"];
mp_mk_snds = ["snd_enrage", "snd_warning", "snd_dash", "snd_ding", "snd_huh", "snd_sword", "snd_heart"];
// what it is, how we call it, one step, what the card says
mp_mk_fx = [["speed", "RUN SPEED", 0.05, "speed"], ["dash", "DASH", 0.1, "dash"], ["magnet", "MAGNET", 0.1, "magnet"], ["amogus", "HOW MANY AMOGUS", 0.05, "amogus"], ["tinky", "TINKY WINKY SPEED", 0.05, "tinky speed"], ["combo", "COMBO TIME", 0.1, "combo time"], ["events", "RANDOM EVENTS", 0.1, "events"], ["hearts", "MAX HEARTS", 1, "max heart"], ["heal", "HEAL EVERY ROUND", 1, "heal a round"], ["shield", "FORCEFIELD AT START", 1, "s forcefield"], ["luck", "CHANCE TO BLOCK A HIT", 0.05, "to block hits"], ["air", "AIR IN VENTS", 1, "s vent air"], ["safe", "SAFE AFTER A HIT", 0.25, "s safe after hit"]];

mp_mk_rule = function(arg0)
{
    for (var i = 0; i < array_length(mp_md_does); i++)
    {
        if (mp_md_does[i][0] == arg0)
        {
            return mp_md_does[i];
        }
    }
    return mp_md_does[0];
};

mp_mk_zero = function(arg0, arg1)
{
    var _r = mp_mk_rule(arg0);
    return _r[arg1];
};

mp_mk_val = function(arg0, arg1)
{
    var _r = mp_mk_rule(arg1);
    return mp_num(variable_struct_get(variable_struct_get(arg0, "does"), arg1), _r[3], _r[1], _r[2]);
};

mp_mk_say = function(arg0, arg1)
{
    // "+10%", "-1"
    var _plus = (arg1 >= 0) ? "+" : "";
    if (mp_mk_zero(arg0, 3) == 1)
    {
        var _p = round((arg1 - 1) * 100);
        return ((_p >= 0) ? "+" : "") + string(_p) + "%";
    }
    if (arg0 == "luck")
    {
        return string(round(arg1 * 100)) + "%";
    }
    return _plus + ((frac(arg1) == 0) ? string(round(arg1)) : string_format(arg1, 1, 2));
};

// the text on the card, made from what it does
mp_mk_auto = function(arg0)
{
    if (variable_struct_get(arg0, "auto") != 1)
    {
        exit;
    }
    var _l = ["", ""];
    var _at = 0;
    for (var i = 0; i < array_length(mp_mk_fx); i++)
    {
        var _f = mp_mk_fx[i];
        var _v = mp_mk_val(arg0, _f[0]);
        if (_v == mp_mk_zero(_f[0], 3))
        {
            continue;
        }
        var _w = mp_mk_say(_f[0], _v) + ((string_copy(_f[3], 1, 2) == "s ") ? "" : " ") + _f[3];
        if (_l[_at] != "" && (string_length(_l[_at]) + string_length(_w) + 2) > 32)
        {
            _at++;
            if (_at > 1)
            {
                break;
            }
        }
        _l[_at] += (((_l[_at] == "") ? "" : ", ") + _w);
    }
    if (_l[0] == "")
    {
        _l[0] = "does nothing yet";
    }
    variable_struct_set(arg0, "text", _l);
};

// makes sure everything we touch is there
mp_mk_fix = function(arg0)
{
    if (!is_array(variable_struct_get(arg0, "cards")))
    {
        variable_struct_set(arg0, "cards", []);
    }
    if (!is_array(variable_struct_get(arg0, "enemies")))
    {
        variable_struct_set(arg0, "enemies", []);
    }
    var _c = mp_md_list(arg0, "cards", 20);
    variable_struct_set(arg0, "cards", _c);
    variable_struct_set(arg0, "enemies", mp_md_list(arg0, "enemies", 4));
    for (var i = 0; i < array_length(_c); i++)
    {
        if (!is_struct(variable_struct_get(_c[i], "does")))
        {
            variable_struct_set(_c[i], "does", {});
        }
        var _t = variable_struct_get(_c[i], "text");
        if (!is_array(_t))
        {
            _t = [mp_clean(_t, 32)];
        }
        variable_struct_set(_c[i], "text", [mp_clean((array_length(_t) > 0) ? _t[0] : "", 32), mp_clean((array_length(_t) > 1) ? _t[1] : "", 32)]);
    }
    if (!is_struct(variable_struct_get(arg0, "files")))
    {
        variable_struct_set(arg0, "files", {});
    }
    return arg0;
};

mp_mk_open = function()
{
    mp_mk = { page: "home", id: "", raw: undefined, me: undefined, no: 0, at: 0, top: 0, time: 0, spr: -1, key: "" };
    blip(snd_sword, 1.2);
    warp = 0.4;
};

mp_mk_go = function(arg0)
{
    mp_mk.page = arg0;
    mp_mk.at = 0;
    mp_mk.top = 0;
    mp_mk.time = 0;
    warp = max(warp, 0.25);
};

mp_mk_new = function()
{
    mp_mk.id = "my-" + string(irandom_range(100000, 999999));
    mp_mk.raw = mp_mk_fix(json_parse("{\"name\":\"MY MOD\",\"version\":\"1\",\"about\":\"\",\"made\":1}"));
    variable_struct_set(mp_mk.raw, "by", mp_clean(mp_name, 20));
    mp_mk_go("mod");
};

mp_mk_edit = function(arg0)
{
    var _m = mp_md_find(arg0);
    if (_m == undefined)
    {
        exit;
    }
    mp_mk.id = arg0;
    mp_mk.raw = mp_mk_fix(json_parse(json_stringify(_m.raw)));
    mp_mk_go("mod");
};

mp_mk_card = function()
{
    var _l = variable_struct_get(mp_mk.raw, "cards");
    var _c = json_parse("{\"name\":\"NEW CARD\",\"text\":[\"\",\"\"],\"auto\":1,\"kind\":\"upgrade\",\"max\":1,\"picture\":\"spr_star\",\"tint\":\"#FFC83C\",\"does\":{\"speed\":1.1}}");
    mp_mk_auto(_c);
    array_push(_l, _c);
    mp_mk_pick("card", array_length(_l) - 1);
};

mp_mk_foe = function()
{
    var _l = variable_struct_get(mp_mk.raw, "enemies");
    array_push(_l, json_parse("{\"name\":\"NEW ENEMY\",\"tip\":\"dont touch it\",\"picture\":\"spr_gooby\",\"frames\":1,\"size\":60,\"tint\":\"#FF5050\",\"move\":\"chase\",\"speed\":0.7,\"damage\":1,\"sound\":\"snd_enrage\"}"));
    mp_mk_pick("foe", array_length(_l) - 1);
};

mp_mk_pick = function(arg0, arg1)
{
    var _l = variable_struct_get(mp_mk.raw, (arg0 == "card") ? "cards" : "enemies");
    mp_mk.no = arg1;
    mp_mk.me = _l[arg1];
    mp_mk_go(arg0);
};

mp_mk_put = function(arg0, arg1)
{
    // a finished mod goes where the downloaded ones are, and its on right away
    write_text("mp_mod_" + arg0 + ".json", arg1);
    if (!array_contains(mp_md_got, arg0))
    {
        array_push(mp_md_got, arg0);
    }
    if (!array_contains(mp_md_on, arg0))
    {
        array_push(mp_md_on, arg0);
    }
    mp_md_scan();
    mp_md_save();
};

mp_mk_save = function()
{
    var _r = mp_mk.raw;
    var _n = array_length(variable_struct_get(_r, "cards")) + array_length(variable_struct_get(_r, "enemies"));
    if (_n == 0 && mp_md_find(mp_mk.id) == undefined)
    {
        mp_mk_go("home");
        exit;
    }
    // pictures nobody uses anymore
    var _files = variable_struct_get(_r, "files");
    var _names = variable_struct_get_names(_files);
    var _used = json_stringify([variable_struct_get(_r, "cards"), variable_struct_get(_r, "enemies"), variable_struct_get(_r, "pictures")]);
    for (var i = 0; i < array_length(_names); i++)
    {
        if (string_pos("\"" + _names[i] + "\"", _used) == 0)
        {
            variable_struct_remove(_files, _names[i]);
        }
    }
    mp_mk_put(mp_mk.id, json_stringify(_r));
    mp_md_say(mp_md_str(_r, "name", "MY MOD", 24) + " is saved and on");
    blip(snd_ding, 1.2);
    mp_mk_go("home");
};

// ---- give it to somebody ----
mp_mk_copy = function()
{
    var _t = json_stringify(mp_mk.raw);
    var _b = buffer_create(string_byte_length(_t) + 1, buffer_fixed, 1);
    buffer_write(_b, buffer_text, _t);
    var _z = buffer_compress(_b, 0, buffer_tell(_b));
    clipboard_set_text("HUSSMOD:" + buffer_base64_encode(_z, 0, buffer_get_size(_z)));
    buffer_delete(_b);
    buffer_delete(_z);
    mp_md_say("copied. send it to a friend, they press PASTE A MOD");
    blip(snd_ding, 1.2);
};

mp_mk_paste = function()
{
    var _t = clipboard_has_text() ? clipboard_get_text() : "";
    _t = string_replace_all(string_replace_all(_t, "\r", ""), "\n", "");
    while (string_char_at(_t, 1) == " ")
    {
        _t = string_delete(_t, 1, 1);
    }
    if (string_copy(_t, 1, 8) == "HUSSMOD:" && string_length(_t) < 12000000)
    {
        var _out = "";
        try
        {
            var _z = buffer_base64_decode(string_delete(_t, 1, 8));
            var _b = buffer_decompress(_z);
            buffer_delete(_z);
            if (_b >= 0)
            {
                if (buffer_get_size(_b) < 16000000)
                {
                    _out = buffer_read(_b, buffer_text);
                }
                buffer_delete(_b);
            }
        }
        catch (_bad)
        {
            _out = "";
        }
        _t = _out;
    }
    var _id = "got-" + string_copy(sha1_string_utf8(_t), 1, 10);
    var _m = (string_char_at(_t, 1) == "{") ? mp_md_read(_t, _id, "") : undefined;
    if (_m == undefined)
    {
        mp_md_say("there is no mod in ur clipboard. copy the whole code first");
        blip(snd_huh, 1);
        exit;
    }
    mp_mk_put(_id, _t);
    mp_md_say("got " + _m.name + ". its on now");
    blip(snd_ding, 1.2);
};

// ---- a picture of ur own ----
mp_mk_png = function()
{
    if (os_type != 0)
    {
        mp_md_say("ur own pictures only work on windows. use LEFT and RIGHT for the ones in the game");
        blip(snd_huh, 1);
        exit;
    }
    var _f = get_open_filename("PNG picture|*.png", "");
    mp_typed = "";
    if (_f == "")
    {
        exit;
    }
    var _b = buffer_load(_f);
    if (_b < 0)
    {
        mp_md_say("couldnt open that file");
        blip(snd_huh, 1);
        exit;
    }
    var _size = buffer_get_size(_b);
    if (_size < 25 || _size >= 2000000 || buffer_peek(_b, 0, buffer_u32) != 1196314761)
    {
        mp_md_say("it has to be a PNG under 2 MB");
        blip(snd_huh, 1);
    }
    else
    {
        var _code = buffer_base64_encode(_b, 0, _size);
        var _name = "pic" + string_copy(sha1_string_utf8(_code), 1, 8) + ".png";
        variable_struct_set(variable_struct_get(mp_mk.raw, "files"), _name, _code);
        variable_struct_set(mp_mk.me, "picture", _name);
        blip(snd_ding, 1.2);
    }
    buffer_delete(_b);
};

mp_mk_spr = function()
{
    var _name = mp_clean(variable_struct_get(mp_mk.me, "picture"), 60);
    var _n = (mp_mk.page == "foe") ? floor(mp_md_val(mp_mk.me, "frames", 1, 1, 40)) : 1;
    var _key = _name + "/" + string(_n);
    if (mp_mk.key != _key || !sprite_exists(mp_mk.spr))
    {
        mp_mk.key = _key;
        mp_mk.spr = mp_md_pic({ raw: mp_mk.raw, dir: "" }, _name, _n, spr_amogu);
    }
    return mp_mk.spr;
};

// ---- the rows: key, name, value, t = type text, s = left and right, b = button ----
mp_mk_rows = function()
{
    var _o = [];
    var _pc = os_type != 24;
    if (mp_mk.page == "home")
    {
        array_push(_o, ["new", "NEW MOD", "", "b"]);
        if (_pc)
        {
            array_push(_o, ["paste", "PASTE A MOD", "", "b"]);
        }
        for (var i = 0; i < array_length(mp_md_all); i++)
        {
            if (mp_md_all[i].dir == "" && variable_struct_get(mp_md_all[i].raw, "made") == 1)
            {
                array_push(_o, ["m" + mp_md_all[i].id, "EDIT " + mp_md_all[i].name, "", "b"]);
            }
        }
        array_push(_o, ["back", "BACK", "", "b"]);
        return _o;
    }
    if (mp_mk.page == "mod")
    {
        var _r = mp_mk.raw;
        var _c = variable_struct_get(_r, "cards");
        var _e = variable_struct_get(_r, "enemies");
        array_push(_o, ["name", "NAME", mp_clean(variable_struct_get(_r, "name"), 24), "t"], ["about", "ABOUT", mp_clean(variable_struct_get(_r, "about"), 58), "t"]);
        for (var i = 0; i < array_length(_c); i++)
        {
            array_push(_o, ["c" + string(i), "CARD: " + mp_md_str(_c[i], "name", "???", 18), "", "b"]);
        }
        if (array_length(_c) < 20)
        {
            array_push(_o, ["+c", "+ NEW CARD", "", "b"]);
        }
        for (var i = 0; i < array_length(_e); i++)
        {
            array_push(_o, ["e" + string(i), "ENEMY: " + mp_md_str(_e[i], "name", "???", 18), "", "b"]);
        }
        if (array_length(_e) < 4)
        {
            array_push(_o, ["+e", "+ NEW ENEMY", "", "b"]);
        }
        if (_pc)
        {
            array_push(_o, ["copy", "COPY FOR A FRIEND", "", "b"]);
        }
        array_push(_o, ["save", "SAVE", "", "b"]);
        return _o;
    }
    var _m = mp_mk.me;
    array_push(_o, ["name", "NAME", mp_clean(variable_struct_get(_m, "name"), 18), "t"]);
    var _pic = mp_clean(variable_struct_get(_m, "picture"), 60);
    _pic = (string_copy(_pic, 1, 4) == "spr_") ? string_upper(string_delete(_pic, 1, 4)) : "UR OWN";
    if (mp_mk.page == "card")
    {
        var _t = variable_struct_get(_m, "text");
        array_push(_o, ["picture", "PICTURE", _pic, "s"], ["kind", "KIND", string_upper(mp_md_str(_m, "kind", "upgrade", 20)), "s"], ["max", "HOW OFTEN", string(floor(mp_md_val(_m, "max", 1, 1, 5))) + "x", "s"]);
        for (var i = 0; i < array_length(mp_mk_fx); i++)
        {
            var _k = mp_mk_fx[i][0];
            var _v = mp_mk_val(_m, _k);
            array_push(_o, ["#" + _k, mp_mk_fx[i][1], (_v == mp_mk_zero(_k, 3)) ? "-" : mp_mk_say(_k, _v), "s"]);
        }
        array_push(_o, ["tint", "COLOR", "", "s"], ["t0", "TEXT 1", _t[0], "t"], ["t1", "TEXT 2", _t[1], "t"]);
    }
    else
    {
        array_push(_o, ["picture", "PICTURE", _pic, "s"], ["move", "HOW IT MOVES", string_upper(mp_md_str(_m, "move", "chase", 12)), "s"], ["speed", "SPEED", string(round(mp_md_val(_m, "speed", 0.7, 0.2, 1.1) * 100)) + "%", "s"], ["damage", "HEARTS IT TAKES", string(floor(mp_md_val(_m, "damage", 1, 1, 2))), "s"], ["size", "SIZE", string(floor(mp_md_val(_m, "size", 60, 24, 160))), "s"], ["sound", "SOUND", string_upper(string_delete(mp_md_str(_m, "sound", "snd_enrage", 40), 1, 4)), "s"], ["tint", "COLOR", "", "s"], ["tip", "TIP", mp_clean(variable_struct_get(_m, "tip"), 52), "t"]);
        if (_pic == "UR OWN")
        {
            array_insert(_o, 2, ["frames", "FRAMES IN IT", string(floor(mp_md_val(_m, "frames", 1, 1, 40))), "s"]);
        }
    }
    array_push(_o, ["del", (mp_mk.page == "card") ? "DELETE CARD" : "DELETE ENEMY", "", "b"], ["done", "DONE", "", "b"]);
    return _o;
};

mp_mk_next = function(arg0, arg1, arg2)
{
    var _at = array_get_index(arg0, arg1);
    var _n = array_length(arg0);
    return (_at < 0) ? arg0[0] : arg0[(_at + arg2 + _n) % _n];
};

mp_mk_turn = function(arg0, arg1)
{
    var _m = mp_mk.me;
    if (string_char_at(arg0, 1) == "#")
    {
        var _k = string_delete(arg0, 1, 1);
        var _step = 1;
        for (var i = 0; i < array_length(mp_mk_fx); i++)
        {
            _step = (mp_mk_fx[i][0] == _k) ? mp_mk_fx[i][2] : _step;
        }
        var _r = mp_mk_rule(_k);
        var _v = round(clamp(mp_mk_val(_m, _k) + (arg1 * _step), _r[1], _r[2]) * 100) / 100;
        var _does = variable_struct_get(_m, "does");
        if (_v == _r[3])
        {
            variable_struct_remove(_does, _k);
        }
        else
        {
            variable_struct_set(_does, _k, _v);
        }
        mp_mk_auto(_m);
    }
    else
    {
        switch (arg0)
        {
            case "picture":
                variable_struct_set(_m, "picture", mp_mk_next(mp_mk_pics, variable_struct_get(_m, "picture"), arg1));
                variable_struct_set(_m, "frames", 1);
                break;
            case "kind":
                variable_struct_set(_m, "kind", mp_mk_next(mp_md_kinds, mp_md_str(_m, "kind", "upgrade", 20), arg1));
                break;
            case "max":
                variable_struct_set(_m, "max", 1 + ((floor(mp_md_val(_m, "max", 1, 1, 5)) - 1 + arg1 + 5) % 5));
                break;
            case "tint":
                variable_struct_set(_m, "tint", mp_mk_next(mp_mk_cols, variable_struct_get(_m, "tint"), arg1));
                break;
            case "move":
                variable_struct_set(_m, "move", mp_mk_next(mp_md_moves, mp_md_str(_m, "move", "chase", 12), arg1));
                break;
            case "sound":
                variable_struct_set(_m, "sound", mp_mk_next(mp_mk_snds, variable_struct_get(_m, "sound"), arg1));
                blip(asset_get_index(variable_struct_get(_m, "sound")), 1);
                exit;
            case "speed":
                variable_struct_set(_m, "speed", clamp(round((mp_md_val(_m, "speed", 0.7, 0.2, 1.1) + (arg1 * 0.05)) * 100) / 100, 0.2, 1.1));
                break;
            case "damage":
                variable_struct_set(_m, "damage", (mp_md_val(_m, "damage", 1, 1, 2) == 1) ? 2 : 1);
                break;
            case "size":
                variable_struct_set(_m, "size", clamp(floor(mp_md_val(_m, "size", 60, 24, 160)) + (arg1 * 10), 30, 160));
                break;
            case "frames":
                variable_struct_set(_m, "frames", clamp(floor(mp_md_val(_m, "frames", 1, 1, 40)) + arg1, 1, 40));
                break;
        }
    }
    blip(snd_menuclick, 1.1);
};

mp_mk_do = function(arg0)
{
    var _c = string_char_at(arg0, 1);
    switch (arg0)
    {
        case "new":
            mp_mk_new();
            break;
        case "paste":
            mp_mk_paste();
            exit;
        case "back":
            mp_mk = undefined;
            blip(snd_close, 1.1);
            exit;
        case "+c":
            mp_mk_card();
            break;
        case "+e":
            mp_mk_foe();
            break;
        case "copy":
            mp_mk_copy();
            exit;
        case "save":
            mp_mk_save();
            exit;
        case "del":
            array_delete(variable_struct_get(mp_mk.raw, (mp_mk.page == "card") ? "cards" : "enemies"), mp_mk.no, 1);
            mp_mk_go("mod");
            break;
        case "done":
            mp_mk_go("mod");
            break;
        default:
            if (mp_mk.page == "home")
            {
                mp_mk_edit(string_delete(arg0, 1, 1));
            }
            else
            {
                mp_mk_pick((_c == "c") ? "card" : "foe", real(string_delete(arg0, 1, 1)));
            }
            break;
    }
    blip(snd_sword, 1.2);
};

mp_mk_type = function(arg0, arg1)
{
    var _o = (mp_mk.page == "mod") ? mp_mk.raw : mp_mk.me;
    if (arg0 == "t0" || arg0 == "t1")
    {
        var _new = mp_type(arg1, 32, false);
        if (_new != arg1)
        {
            var _t = variable_struct_get(_o, "text");
            _t[real(string_delete(arg0, 1, 1))] = _new;
            variable_struct_set(_o, "text", _t);
            variable_struct_set(_o, "auto", 0);
        }
        exit;
    }
    variable_struct_set(_o, arg0, mp_type(arg1, (arg0 == "about") ? 58 : ((arg0 == "tip") ? 52 : ((mp_mk.page == "mod") ? 24 : 18)), false));
};

mp_mk_y = function(arg0, arg1)
{
    return (arg1 * 0.2) + ((arg0 - mp_mk.top) * 42);
};

mp_mk_update = function(arg0)
{
    var _l = mp_mk;
    _l.time += arg0;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = global.mouse_gx();
    var _my = global.mouse_gy();
    var _moved = _mx != mp_mx || _my != mp_my || global.click(1);
    mp_mx = _mx;
    mp_my = _my;
    var _rows = mp_mk_rows();
    var _n = array_length(_rows);
    var _was = _l.at;
    var _over = -1;
    for (var i = _l.top; i < min(_n, _l.top + 13); i++)
    {
        if (_mx > 40 && _mx < (_gw * 0.66) && abs(_my - mp_mk_y(i, _gh)) < 20)
        {
            _over = i;
        }
    }
    if (_over >= 0 && _moved)
    {
        _l.at = _over;
    }
    if (global.tap(40))
    {
        _l.at = (_l.at + 1) % _n;
    }
    if (global.tap(38))
    {
        _l.at = ((_l.at + _n) - 1) % _n;
    }
    if (mouse_wheel_down())
    {
        _l.at = min(_n - 1, _l.at + 1);
    }
    if (mouse_wheel_up())
    {
        _l.at = max(0, _l.at - 1);
    }
    _l.at = clamp(_l.at, 0, _n - 1);
    _l.top = clamp(_l.top, max(0, _l.at - 12), _l.at);
    if (_l.at != _was)
    {
        blip(snd_menuclick, 1);
    }
    var _r = _rows[_l.at];
    if (global.tap(27))
    {
        mp_mk_do((_l.page == "home") ? "back" : ((_l.page == "mod") ? "save" : "done"));
        exit;
    }
    var _click = global.click(1) && _over >= 0 && _l.time > 0.15;
    if (_r[3] == "t")
    {
        mp_mk_type(_r[0], _r[2]);
        if (global.tap(13))
        {
            _l.at = (_l.at + 1) % _n;
            blip(snd_menuclick, 1);
        }
    }
    else if (_r[3] == "s")
    {
        if (_r[0] == "picture" && global.tap(13))
        {
            mp_mk_png();
        }
        else if (global.tap(39) || global.tap(13) || (_click && _mx > (_gw * 0.48)))
        {
            mp_mk_turn(_r[0], 1);
        }
        else if (global.tap(37) || (_click && _mx > (_gw * 0.32)))
        {
            mp_mk_turn(_r[0], -1);
        }
        else if (_click && _r[0] == "picture")
        {
            mp_mk_png();
        }
    }
    else if (global.tap(13) || _click)
    {
        mp_mk_do(_r[0]);
    }
};

mp_mk_draw = function(arg0, arg1)
{
    var _l = mp_mk;
    var _gold = 5298175;
    var _soft = 14141640;
    mp_page_back(arg0, arg1);
    menu_text(62, arg1 * 0.09, (_l.page == "home") ? "MAKE A MOD" : ((_l.page == "mod") ? "UR MOD" : ((_l.page == "card") ? "CARD" : "ENEMY")), 60, 16777215);
    var _rows = mp_mk_rows();
    var _n = array_length(_rows);
    _l.at = clamp(_l.at, 0, _n - 1);
    for (var i = _l.top; i < min(_n, _l.top + 13); i++)
    {
        var _r = _rows[i];
        var _y = mp_mk_y(i, arg1);
        var _me = i == _l.at;
        if (_me)
        {
            slab(44, _y - 20, arg0 * 0.66, _y + 20, 8, 11813400, 11813400);
        }
        menu_text(62, _y, _r[1], 25, _me ? 16777215 : ((_r[3] == "b") ? _gold : 11179670));
        if (_r[3] == "t")
        {
            mp_md_fit_text(arg0 * 0.33, _y, _r[2] + ((_me && frac(menu_time * 2) < 0.5) ? "_" : ""), 24, arg0 * 0.32, 16777215);
        }
        else if (_r[0] == "tint")
        {
            var _c = mp_md_col(_l.me, #FFC83C);
            menu_text(arg0 * 0.33, _y, "<", 25, _soft);
            draw_rectangle_color(arg0 * 0.37, _y - 12, arg0 * 0.58, _y + 12, _c, _c, _c, _c, false);
            menu_text(arg0 * 0.62, _y, ">", 25, _soft);
        }
        else if (_r[3] == "s")
        {
            menu_text(arg0 * 0.33, _y, "<", 25, _soft);
            menu_text(arg0 * 0.37, _y, _r[2], 25, (_r[2] == "-") ? 11179670 : _gold);
            menu_text(arg0 * 0.62, _y, ">", 25, _soft);
        }
    }
    if (_n > 13)
    {
        menu_text(62, arg1 * 0.925, string(_l.at + 1) + " / " + string(_n), 20, _soft);
    }
    var _x = arg0 * 0.83;
    draw_set_halign(fa_center);
    if (_l.page == "card" || _l.page == "foe")
    {
        var _c = mp_md_col(_l.me, #FFC83C);
        slab(_x - 160, arg1 * 0.2, _x + 160, arg1 * 0.76, 10, merge_color(_c, c_black, 0.75), merge_color(_c, c_black, 0.75));
        var _s = mp_mk_spr();
        gpu_set_tex_filter(sprite_get_width(_s) > 64);
        draw_set_alpha(1);
        mp_md_plain(_s, floor(menu_time * 8) % max(1, sprite_get_number(_s)), _x, arg1 * 0.39, 200);
        gpu_set_tex_filter(false);
        mp_md_fit_text(_x, arg1 * 0.58, string_upper(mp_md_str(_l.me, "name", "???", 18)), 30, 290, _c);
        if (_l.page == "card")
        {
            var _t = variable_struct_get(_l.me, "text");
            mp_md_fit_text(_x, arg1 * 0.64, _t[0], 19, 290, 16777215);
            mp_md_fit_text(_x, arg1 * 0.68, _t[1], 19, 290, 16777215);
        }
        else
        {
            mp_md_fit_text(_x, arg1 * 0.64, mp_clean(variable_struct_get(_l.me, "tip"), 52), 19, 290, 16777215);
        }
        if (_rows[_l.at][0] == "picture" && os_type == 0)
        {
            menu_text(_x, arg1 * 0.8, "ENTER: USE UR OWN PNG", 20, _gold);
        }
    }
    else
    {
        var _say = (_l.page == "home") ? ["no files and no code needed.", "make cards and enemies here,", "then play with them right away", "", "when u host, a friend needs the mod too:", "open it, COPY FOR A FRIEND, send it,", "and they press PASTE A MOD"] : ["add cards and enemies,", "then SAVE turns it on"];
        for (var i = 0; i < array_length(_say); i++)
        {
            mp_md_fit_text(_x, (arg1 * 0.25) + (i * 32), _say[i], 20, arg0 * 0.31, _soft);
        }
    }
    if (mp_md_note_time > 0)
    {
        mp_md_fit_text(_x, arg1 * 0.87, mp_md_note, 19, arg0 * 0.31, _gold);
    }
    draw_set_halign(fa_right);
    menu_text(arg0 - 30, arg1 - 26, global.mp_hint("LEFT RIGHT: CHANGE   ENTER: PICK   ESC: " + ((_l.page == "mod") ? "SAVE" : "BACK")), 20, 14997463);
    draw_set_halign(fa_left);
};

mp_mk_oldupdate = mp_md_update;
mp_md_update = function(arg0)
{
    if (mp_mk != undefined)
    {
        mp_mk_update(arg0);
        exit;
    }
    if (global.tap(77) || (global.click(1) && abs(global.mouse_gx() - ((display_get_gui_width() * 0.5) + 500)) < 118 && abs(global.mouse_gy() - (display_get_gui_height() * 0.09)) < 30))
    {
        mp_mk_open();
        exit;
    }
    mp_mk_oldupdate(arg0);
};

mp_mk_olddraw = mp_md_draw;
mp_md_draw = function(arg0, arg1)
{
    if (mp_mk != undefined)
    {
        mp_mk_draw(arg0, arg1);
        exit;
    }
    mp_mk_olddraw(arg0, arg1);
    var _x = (arg0 * 0.5) + 500;
    draw_set_halign(fa_center);
    slab(_x - 118, (arg1 * 0.09) - 28, _x + 118, (arg1 * 0.09) + 28, 10, 2624528, 2624528);
    menu_text(_x, arg1 * 0.09, global.mp_pad_on ? "X: MAKE UR OWN" : "M: MAKE UR OWN", 26, 5298175);
    draw_set_halign(fa_left);
};
