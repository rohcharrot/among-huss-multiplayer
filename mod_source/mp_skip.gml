// ================= SKIP THE NEW FOE SCREEN =================
// everybody can vote with the dash key. half of the lobby is enough
mp_sk_round = -1;
mp_sk_mine = false;
mp_sk_who = [];
mp_sk_n = 0;
mp_sk_need = 1;
mp_sk_go = -1;

mp_sk_on = function()
{
    return global.mp_on && !mp_over && instance_exists(obj_amogu_ui) && (obj_amogu_ui.foe_transition == 1 || obj_amogu_ui.foe_transition == 2) && !instance_exists(obj_knightcut);
};

mp_sk_needs = function()
{
    return max(1, ceil(mp_count() / 2));
};

mp_sk_new = function(arg0)
{
    if (mp_sk_round != arg0)
    {
        mp_sk_round = arg0;
        mp_sk_mine = false;
        mp_sk_who = [];
        mp_sk_n = 0;
        mp_sk_need = mp_sk_needs();
    }
};

// host: somebody wants to skip
mp_sk_vote = function(arg0, arg1)
{
    if (!instance_exists(obj_amogu_ui) || arg1 != obj_amogu_ui.round_number || mp_sk_go == arg1)
    {
        exit;
    }
    mp_sk_new(arg1);
    if (!array_contains(mp_sk_who, arg0))
    {
        array_push(mp_sk_who, arg0);
    }
    mp_sk_count();
};

mp_sk_count = function()
{
    // only the ones who are still here
    var _n = 0;
    for (var i = 0; i < array_length(mp_sk_who); i++)
    {
        var _p = mp_find(mp_sk_who[i]);
        _n += ((_p != undefined && _p.ok && !_p.wait) ? 1 : 0);
    }
    var _need = mp_sk_needs();
    if (_n == mp_sk_n && _need == mp_sk_need && _n < _need)
    {
        exit;
    }
    mp_sk_n = _n;
    mp_sk_need = _need;
    var _go = _n >= _need;
    mp_all({ t: "sk", r: mp_sk_round, n: _n, m: _need, g: _go ? 1 : 0 });
    if (_go)
    {
        mp_sk_go = mp_sk_round;
    }
};

mp_sk_tick = function()
{
    if (!global.mp_on)
    {
        mp_sk_round = -1;
        mp_sk_go = -1;
        exit;
    }
    if (!mp_sk_on())
    {
        exit;
    }
    var _ui = obj_amogu_ui;
    mp_sk_new(_ui.round_number);
    if (mp_host && array_length(mp_sk_who) > 0 && mp_sk_go != mp_sk_round)
    {
        // somebody left, so maybe its enough now
        mp_sk_count();
    }
    // not in the first moment, or people who were still dashing vote by accident
    if (!mp_sk_mine && !mp_paused && !mp_esc && _ui.foe_transition == 2 && _ui.foe_time > 0.4 && global.tap(global.keys.dash))
    {
        mp_sk_mine = true;
        blip(snd_menuclick, 1.3);
        if (mp_host)
        {
            mp_sk_vote(mp_me, mp_sk_round);
        }
        else
        {
            mp_send(mp_sock, { t: "sk", r: mp_sk_round });
        }
    }
    if (mp_sk_go == mp_sk_round && _ui.foe_transition == 2)
    {
        // the round waits for this sound, so this is all it takes
        audio_stop_sound(snd_ANEWFOE);
    }
};

mp_sk_oldtick = mp_md_tick;
mp_md_tick = function()
{
    mp_sk_oldtick();
    mp_sk_tick();
};

mp_sk_oldfromc = mp_from_client;
mp_from_client = function(arg0, arg1)
{
    if (is_struct(arg1) && variable_struct_exists(arg1, "t") && arg1.t == "sk")
    {
        if (arg0.ok && !arg0.wait && global.mp_on)
        {
            arg0.heard = current_time;
            mp_sk_vote(arg0.pid, floor(mp_num(variable_struct_get(arg1, "r"), -1, -1, 99999)));
        }
        exit;
    }
    mp_sk_oldfromc(arg0, arg1);
};

mp_sk_oldfromh = mp_from_host;
mp_from_host = function(arg0)
{
    if (is_struct(arg0) && variable_struct_exists(arg0, "t") && arg0.t == "sk")
    {
        mp_heard = current_time;
        if (global.mp_on)
        {
            var _r = floor(mp_num(variable_struct_get(arg0, "r"), -1, -1, 99999));
            mp_sk_new(_r);
            mp_sk_n = floor(mp_num(variable_struct_get(arg0, "n"), 0, 0, 8));
            mp_sk_need = floor(mp_num(variable_struct_get(arg0, "m"), 1, 1, 8));
            if (variable_struct_get(arg0, "g") == 1)
            {
                mp_sk_go = _r;
            }
        }
        exit;
    }
    mp_sk_oldfromh(arg0);
};

mp_sk_oldhud = mp_hud;
mp_hud = function(arg0, arg1)
{
    mp_sk_oldhud(arg0, arg1);
    if (mp_paused || mp_esc || !mp_sk_on() || obj_amogu_ui.foe_transition != 2 || obj_amogu_ui.foe_time < 0.4)
    {
        exit;
    }
    draw_set_font(fnt_pink);
    draw_set_valign(fa_middle);
    draw_set_halign(fa_right);
    draw_set_alpha(clamp((obj_amogu_ui.foe_time - 0.4) * 5, 0, 1));
    var _word = mp_sk_mine ? "VOTED TO SKIP" : (string_upper(global.key_text("dash")) + ": SKIP");
    if (mp_count() > 1)
    {
        _word += ("   " + string(mp_sk_n) + "/" + string(mp_sk_need));
    }
    menu_text(arg0 - 34, 44, _word, 30, mp_sk_mine ? 5298175 : 16777215);
    draw_set_alpha(1);
    draw_set_halign(fa_left);
};
