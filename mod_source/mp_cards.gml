
// ================= CARD OF HUSSING: vote for a team card between rounds =================
mp_vote_open = 1.9;
mp_vote_long = 12;
mp_vote_reveal = 3.2;
// the last number: 0 good card, 1 early curse, 2 late curse, 3 greater curse
mp_card = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6, arg7 = 0)
{
    return 
    {
        name: arg0,
        line1: arg1,
        line2: arg2,
        a: arg3,
        b: arg4,
        tint: arg5,
        cap: arg6,
        when: arg7
    };
};
mp_deck = [
mp_card("SNACK TIME", "+1 max heart for everybody", "and full hearts right now", spr_heart, spr_burgersauce, #FF6B6B, 2),
mp_card("ZOOMIES", "everybody runs and", "dashes 12% faster", spr_crewmate, spr_aura, #FFC83C, 3),
mp_card("AMOGU MAGNET", "amogus fly to u from", "a bit further away", spr_amogu, spr_portal, #FF5AA0, 2),
mp_card("LONG LEGS", "dashes go 35% further", "", spr_cyan, spr_camel, #5AE6FF, 2),
mp_card("BUBBLE", "blocks the first hit", "u take every round", spr_white, spr_star, #78B4FF, 2),
mp_card("SLEEPY TINKY", "tinky winky walks", "20% slower", spr_tinkywinky, spr_lemonade, #B478FF, 2),
mp_card("BIG BRAIN", "taunting blocks hits for", "longer and recharges faster", spr_taunt, spr_brainofgoonulu, #FF9650, 1),
mp_card("NOT TODAY", "the next time u die", "u get up again", spr_playerded, spr_heart, #6EFF6E, 2),
mp_card("DAY OFF", "30% less amogus", "next round", spr_amogu, spr_sans, #D2D2E6, 3),
mp_card("BIG LUNGS", "+5 seconds of air", "in the vents", spr_vent, spr_jellygooby, #50E6B4, 2),
mp_card("MEDIC", "stand on a dead body for", "3 seconds to revive them", spr_gooby, spr_playerded, #78FF46, 1),
mp_card("TWO FOR ONE", "20% chance that grabbing an", "amogu takes another one too", spr_amogu, spr_amogu, #FFE650, 2),
mp_card("HEAVY FEET", "everybody runs and", "dashes 20% slower", spr_crewmate, spr_amogu, #FF5A46, 2, 1),
mp_card("GLASS HEART", "everybody loses", "1 max heart", spr_heart, spr_playerded, #FF465A, 2, 2),
mp_card("TINKY TRAINING", "tinky winky walks", "30% faster", spr_tinkywinkyMAD, spr_aura, #FF6E46, 2, 1),
mp_card("NO SNACKS", "no hearts back between rounds,", "and u revive with only 1", spr_burgersauce, spr_playerded, #FF5050, 1, 2),
mp_card("BAD LUNGS", "-4 seconds of air", "in the vents", spr_vent, spr_playerded, #FF7846, 1, 1),
mp_card("SHORT LEGS", "dashes go 40% less far", "", spr_cyan, spr_amogu, #FF5A6E, 2, 1),
mp_card("SLOW HANDS", "taunting takes 2 whole", "seconds longer to recharge", spr_taunt, spr_sans, #FF643C, 1, 1),
mp_card("BROKEN MAGNET", "amogus only fly to u", "from closer by", spr_amogu, spr_eye, #FF4650, 1, 1),
mp_card("LIGHTS OUT", "its pitch black except", "right next to u", spr_eyeMAD, spr_dead, #E63C3C, 1, 2),
mp_card("LUCKY DUCK", "15% chance that a hit", "just doesnt count", spr_yellow, spr_star, #FFE150, 2),
mp_card("SLIPPERY", "nothing can hurt u", "while u are dashing", spr_cyan, spr_lemonsplat, #82F0C8, 1),
mp_card("TOUGH SKIN", "after a hit u are safe", "for 0.8 seconds longer", spr_heart, spr_white, #C8D2F0, 2),
mp_card("COMBO KING", "a big combo makes u", "20% faster than before", spr_amogu, spr_aura, #FFAA32, 2),
mp_card("AMOGU JUICE", "every 40 amogus u grab", "give u a heart back", spr_amogu, spr_heart, #FF6EB4, 2),
mp_card("PINK THERAPIST", "4 more seconds to answer", "pink, and she visits less", spr_pinkquestion, spr_brainofgoonulu, #FFA0D2, 1),
mp_card("BOSS SLAYER", "bosses take 10%", "more damage", spr_sword, spr_roaringknight, #E6E6FF, 2),
mp_card("HUSK SPRAY", "husks walk 1.2 seconds", "further behind u", spr_mp_husk, spr_lemonade, #B48CFF, 2),
mp_card("SECOND WIND", "after a hit u run", "40% faster for 3 seconds", spr_crewmate, spr_portal, #78DCFF, 1),
mp_card("POCKET SNACK", "1 more heart back", "after every round", spr_burgersauce, spr_heart, #FF9678, 2),
mp_card("OVERTIME", "15% more amogus", "every round", spr_amogu, spr_amogu, #FF6446, 2, 1),
mp_card("NEEDY PINK", "pink comes twice as often and", "waits 2 seconds less", spr_pinkquestion, spr_pinkDUMBASS, #FF5A8C, 1, 1),
mp_card("SOFT SKIN", "after a hit u are safe for", "half a second less", spr_heart, spr_yharon, #FF7864, 1, 1),
mp_card("COLD FEET", "the first 5 seconds of every", "round u are super slow", spr_blue, spr_lemonade, #FF6E6E, 1, 1),
mp_card("TINKY TWIN", "a second tinky winky", "comes every round", spr_tinkywinky, spr_tinkywinkyMAD, #FF4646, 1, 2),
mp_card("BIG OUCH", "25% chance that a hit", "takes 2 hearts", spr_playerded, spr_heart, #FF3232, 2, 2),
mp_card("HUSK EXPRESS", "a husk always follows u,", "1 second closer", spr_mp_husk, spr_mp_husk, #DC46FF, 1, 2),
mp_card("BLOOD PRICE", "every round starts with", "1 heart less", spr_heart, spr_sword, #FF1E3C, 1, 2),
mp_card("BAD KNEES", "u can only dash once", "every 2.5 seconds", spr_cyan, spr_playerded, #FF5A46, 1, 2),
mp_card("WRONG WAY", "every 20 seconds ur controls", "are backwards for 3 seconds", spr_brainofgoonulu, spr_dead, #FF4678, 1, 2),
mp_card("BIGGER MAP", "the whole map gets", "25% bigger", spr_vent, spr_aura, #C850FF, 2, 3),
mp_card("EXTRA GUEST", "every round 1 more random", "foe comes along", spr_spamton, spr_yharon, #D246FF, 2, 3),
mp_card("TAX DAY", "the 2 cards u have the most", "of both lose a level", spr_burgersauce, spr_tennaenter, #BE5AFF, 3, 3),
mp_card("HURRY UP", "every round has a timer. after", "that u lose hearts until its over", spr_amogu, spr_dead, #DC3CFF, 1, 3),
mp_card("LAVA SHOES", "if u stand still for 4 seconds", "u lose a heart", spr_crewmate, spr_lemonsplat, #FF46DC, 1, 3),
mp_card("FULL POCKETS", "every amogu u grab makes u", "slower for a second", spr_amogu, spr_camel, #B464FF, 1, 3),
mp_card("BOSS BUFFET", "every boss is", "40% stronger", spr_roaringknight, spr_burgersauce, #C83CFF, 2, 3),
mp_card("AMOGU FLOOD", "35% more amogus", "every round", spr_amogu, spr_jellygooby, #E650FF, 2, 3),
mp_card("SCARY VISITS", "evil scary runs past u", "every 30 seconds", spr_mp_evil, spr_eyeMAD, #FF32C8, 1, 3),
mp_card("HOT STREAK", "combos last half a", "second longer", spr_amogu, spr_star, #FF9632, 2),
mp_card("FRESH START", "nothing can hurt u in the first", "3 seconds of every round", spr_white, spr_portal, #A0F0FF, 2),
mp_card("LAST CHANCE", "with only 1 heart left", "u run 15% faster", spr_heart, spr_crewmate, #FF8C8C, 2),
mp_card("FINISH LINE", "u run 20% faster for the", "last 15 amogus", spr_yellow, spr_amogu, #FFDC64, 2),
mp_card("VENT NAP", "3 seconds in a vent give a", "heart back, once a round", spr_vent, spr_heart, #64E6A0, 1),
mp_card("GROUP HUG", "u run 12% faster when a", "teammate is close to u", spr_cyan, spr_white, #FFAFDC, 2),
mp_card("EASY GAMES", "30% more time for simon", "says and quick time", spr_mp_simon, spr_mp_qte, #8CDC78, 2),
mp_card("CUP READER", "femme soules cups", "switch 25% slower", spr_femmesoule, spr_eye, #FF96C8, 2),
mp_card("PACK DEAL", "every 8 amogus the team grabs,", "1 more comes along", spr_amogu, spr_gooby, #FFB46E, 2),
mp_card("QUIET DAY", "events like pepsi cat", "come 25% less often", spr_pepsicat, spr_lemonade, #96C8FF, 2),
mp_card("PARRY PARTY", "a parry makes u 40%", "faster for 2.5 seconds", spr_taunt, spr_aura, #DCB4FF, 1),
mp_card("BUTTERFINGERS", "combos run out", "40% faster", spr_amogu, spr_lemonsplat, #FF6E50, 1, 1),
mp_card("BUSY DAY", "events like pepsi cat", "come 40% more often", spr_pepsicat, spr_aura, #FF5A64, 1, 1),
mp_card("PICKY SIMON", "25% less time for simon", "says and quick time", spr_mp_simon, spr_dead, #FF6450, 1, 1),
mp_card("FAST CUPS", "femme soules cups", "switch 25% faster", spr_femmesoule, spr_portal, #FF5082, 1, 1),
mp_card("LONELY", "u run 15% slower when no", "teammate is close to u", spr_blue, spr_dead, #FF7878, 1, 1),
mp_card("LAST STRETCH", "u run 20% slower for the", "last 15 amogus", spr_amogu, spr_camel, #FF3C46, 1, 2),
mp_card("WOBBLY KNEES", "after a hit u are 40%", "slower for 3 seconds", spr_crewmate, spr_playerded, #FF4632, 1, 2),
mp_card("SLOW HEALER", "hearts only come back", "every second round", spr_heart, spr_lemonade, #F03250, 1, 2),
mp_card("VENT TOLL", "every vent trip costs a heart.", "it never takes ur last one", spr_vent, spr_heart, #C846FF, 1, 3),
mp_card("SPEED LIMIT", "u run 10% slower, and combos", "dont make u faster", spr_crewmate, spr_lemonsplat, #D23CFF, 1, 3),
mp_card("SMALL DECK", "card votes only", "show 2 cards", spr_star, spr_dead, #B450FF, 1, 3),
mp_card("TRIPMINES", "hidden purple mines. they take 2", "hearts, and 1 from anyone close", spr_mp_subspace, spr_playerded, #E646FF, 2, 2),
mp_card("RANDOM SPAWN", "every round u start somewhere", "random on the map", spr_vent, spr_portal, #FF6EA0, 1, 1)];
mp_evil_every = 3;
mp_late_from = 15;
mp_vote_stage = 0;

mp_cards_reset = function()
{
    mp_have = array_create(array_length(mp_deck), 0);
    mp_ban_cards = array_create(array_length(mp_deck), false);
    mp_ban_foes = [];
    mp_vote = undefined;
    mp_vote_ok = false;
    mp_vote_stage = 0;
    global.mp_voting = false;
    global.mp_magnet = 46;
    global.mp_tired = 1;
    mp_shield = 0;
    mp_lives = 0;
    mp_less = -1;
    mp_medic = 0;
};
mp_cards_reset();

global.amogu_for_round = function(arg0)
{
    // mira is a lot bigger, so it gets a lot more
    var _all = global.mp_amogu_all;
    var _n = round(lerp(min(global.mp_map_few[global.mp_map], _all), _all, clamp((arg0 - 1) / 8, 0, 1)));
    if (!global.mp_on)
    {
        return _n;
    }
    if (global.mp_sp > 100)
    {
        return 1;
    }
    _n = min(400, round(_n * (1 + (0.15 * mp_have[31]) + (0.35 * mp_have[48]))));
    return (mp_less == arg0) ? max(20, round(_n * 0.7)) : _n;
};

mp_revive = function(arg0, arg1)
{
    if (global.mp_down)
    {
        mp_ghost_home(mp_bx, mp_by);
    }
    mp_tired = 50;
    mp_rest_wait = 0;
    mp_spec = -1;
    global.mp_down = false;
    mp_medic = 0;
    mp_bx = -9999;
    mp_say(arg1);
    with (obj_player)
    {
        player_health = min(max_health, (other.mp_have[15] > 0) ? 1 : arg0);
        image_alpha = 1;
        heart_gain = 0;
        pending_hit = false;
        global.mp_field_go(id, 2.5);
    }
    audio_play_sound(snd_heal, 1, false);
};

// true = the bubble ate the hit
global.mp_field = 0;
global.mp_field_go = function(arg0, arg1)
{
    global.mp_field = arg1;
    arg0.damage_cooldown = max(arg0.damage_cooldown, arg1);
    arg0.pending_hit = false;
    audio_sound_pitch(audio_play_sound(snd_ding, 1, false), 1.5);
};

global.mp_block = function()
{
    if (global.mp_field > 0)
    {
        return true;
    }
    if (!global.mp_on)
    {
        return false;
    }
    if (mp_star > 0 || (mp_have[22] > 0 && obj_player.is_dashing))
    {
        return true;
    }
    if (random(1) < (0.15 * mp_have[21]))
    {
        audio_sound_pitch(audio_play_sound(snd_ding, 1, false), 1.3);
        mp_say("LUCKY!! THAT DIDNT COUNT");
        return true;
    }
    if (mp_ab_block())
    {
        return true;
    }
    if (mp_shield <= 0)
    {
        return false;
    }
    mp_shield--;
    audio_sound_pitch(audio_play_sound(snd_parry, 1, false), 1.4);
    mp_say("UR BUBBLE POPPED");
    with (obj_player)
    {
        var _bx = x;
        var _by = y;
        with (obj_skeld_fx)
        {
            burst(_bx, _by, 26, 16758904, 260);
        }
    }
    return true;
};

global.mp_player_draw = function(arg0)
{
    if (global.mp_field > 0 && !global.mp_down)
    {
        // the forcefield. it blinks when its almost gone
        var _k = clamp(global.mp_field / 0.25, 0, 1);
        var _r = 25 + (sin(current_time / 60) * 1.5) + ((1 - _k) * 8);
        draw_set_alpha(0.28 * _k);
        draw_circle_color(arg0.x, arg0.y, _r, #B4F0FF, #28A0FF, false);
        draw_set_alpha(_k);
        global.ink_ring(arg0.x, arg0.y, _r, 2.4, 16770150, 1.2, 4);
        draw_set_alpha(1);
        draw_set_color(c_white);
    }
    if (global.mp_on && mp_shield > 0 && !global.mp_down)
    {
        draw_set_alpha(0.75);
        global.ink_ring(arg0.x, arg0.y, 21 + (sin(menu_time * 4) * 1.2), 2.2, 16758904, 1.2, 4);
        draw_set_alpha(1);
        draw_set_color(c_white);
    }
};

mp_card_apply = function(arg0)
{
    if (mp_have[arg0] >= mp_deck[arg0].cap)
    {
        exit;
    }
    mp_have[arg0]++;
    mp_stats(0);
    switch (arg0)
    {
        case 0:
            mp_tired = 0;
            with (obj_player)
            {
                if (!global.mp_down)
                {
                    player_health = max_health;
                    heart_gain = 0;
                }
            }
            audio_play_sound(snd_heal, 1, false);
            break;
        case 7:
            mp_lives++;
            break;
        case 8:
            // boss rounds have no amogus, so save it for the one after
            mp_less = mp_round + 1;
            while (mp_was_boss(mp_less) && !mp_is_evil(mp_less))
            {
                mp_less++;
            }
            break;
        case 9:
            with (obj_vents)
            {
                air = air_max;
            }
            break;
        case 13:
            audio_play_sound(snd_heart, 1, false);
            break;
        case 43:
            mp_tax();
            break;
    }
};

// some cards make no sense right now
mp_can = function(arg0)
{
    switch (arg0)
    {
        case 5:
        case 14:
        case 35:
            return !mp_foe_banned(obj_tinkywinky);
        case 10:
            return !mp_solo;
        case 28:
            return !mp_foe_banned(obj_mp_husk) && (mp_have[37] > 0 || (instance_exists(obj_amogu_ui) && array_contains(obj_amogu_ui.foes_here, obj_mp_husk)));
        case 37:
            return !mp_foe_banned(obj_mp_husk);
        case 26:
        case 32:
            return !mp_foe_banned(obj_pink);
        case 55:
        case 65:
            return !mp_solo;
        case 56:
        case 63:
            return !mp_foe_banned(obj_mp_simon) || !mp_foe_banned(obj_mp_qte);
        case 57:
        case 64:
            return !mp_foe_banned(obj_mp_femme);
        case 68:
            return mp_have[15] <= 0;
        case 43:
            for (var i = 0; i < array_length(mp_deck); i++)
            {
                if (mp_deck[i].when == 0 && mp_have[i] > 0)
                {
                    return true;
                }
            }
            return false;
    }
    return true;
};

// up to 3 different cards the team can still take. maxed cards never show up again
mp_deal = function(arg0)
{
    // the later curses are worse. if we run out of them, take from the other pile
    var _want = (arg0 == 3) ? 3 : ((arg0 == 1) ? ((mp_round >= mp_late_from) ? 2 : 1) : 0);
    var _can = [];
    repeat ((arg0 == 1) ? 2 : 1)
    {
        for (var i = 0; i < array_length(mp_deck); i++)
        {
            if (mp_deck[i].when == _want && !mp_ban_cards[i] && mp_have[i] < mp_deck[i].cap && mp_can(i))
            {
                array_push(_can, i);
            }
        }
        if (array_length(_can) > 0)
        {
            break;
        }
        _want = 3 - _want;
    }
    _can = array_shuffle(_can);
    var _out = [];
    for (var i = 0; i < min((arg0 == 0 && mp_have[71] > 0) ? 2 : 3, array_length(_can)); i++)
    {
        _out[i] = _can[i];
    }
    return _out;
};

// starts the next vote of this break. true = nothing left to vote on
mp_vote_next = function()
{
    while (mp_vote_stage < 4)
    {
        // after a boss: remove something, then a greater curse. then a card. then sometimes a curse
        var _order = [2, 3, 0, 1];
        var _evil = _order[mp_vote_stage];
        var _boss = mp_was_boss(mp_round);
        mp_vote_stage++;
        if ((_evil == 1 && (_boss || (mp_round % mp_evil_every) != 0)) || (_evil >= 2 && !_boss) || (mp_opt.u == 0 && (_evil == 1 || _evil == 3)))
        {
            continue;
        }
        var _cards = (_evil == 2) ? mp_ban_list() : mp_deal(_evil);
        if (array_length(_cards) > 0)
        {
            mp_all(
            {
                t: "vt",
                c: _cards,
                e: _evil
            });
            mp_vote_begin(_cards, _evil);
            return false;
        }
    }
    mp_vote_ok = true;
    return true;
};

mp_vote_begin = function(arg0, arg1)
{
    mp_vote = 
    {
        cards: arg0,
        evil: arg1,
        n: array_length(arg0),
        long: (arg1 == 2) ? 20 : mp_vote_long,
        time: 0,
        flips: 0,
        over: -1,
        won: -1,
        won_time: 0,
        ready: 0
    };
    global.mp_voting = true;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        mp_list[i].vote = -1;
    }
    with (obj_amogu_ui)
    {
        clear_foes();
    }
    with (obj_player)
    {
        cutscene_frozen = true;
    }
    mp_lms_set(false);
    audio_sound_pitch(audio_play_sound(arg1 ? snd_RAHH : snd_sword, 1, false), 1);
};

mp_vote_tell = function()
{
    var _v = [];
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].ok)
        {
            array_push(_v, [mp_list[i].pid, mp_list[i].vote]);
        }
    }
    mp_all(
    {
        t: "vs",
        v: _v
    });
};

mp_vote_set = function(arg0, arg1)
{
    if (mp_vote == undefined || mp_vote.won != -1 || arg0.vote == arg1)
    {
        exit;
    }
    arg0.vote = arg1;
    blip(snd_menuclick, 0.9 + ((arg1 % 6) * 0.1));
    if (mp_host)
    {
        mp_vote_tell();
    }
};

mp_vote_win = function(arg0)
{
    mp_vote.won = arg0;
    mp_vote.won_time = 0;
    mp_vote.time = max(mp_vote.time, mp_vote_open);
    if (mp_vote.evil == 2)
    {
        mp_ban(mp_vote.cards[arg0]);
    }
    else
    {
        mp_card_apply(mp_vote.cards[arg0]);
    }
    audio_play_sound(snd_parry, 1, false);
    global.fx_shake(10, 0.3);
};

mp_vote_count = function(arg0)
{
    var _n = 0;
    for (var i = 0; i < array_length(mp_list); i++)
    {
        if (mp_list[i].ok && mp_list[i].vote == arg0)
        {
            _n++;
        }
    }
    return _n;
};

mp_card_x = function(arg0)
{
    return (display_get_gui_width() / 2) + ((arg0 - ((mp_vote.n - 1) / 2)) * 350);
};

mp_vote_tick = function(arg0)
{
    // medic: somebody alive has to stand on the body. the ghost can be anywhere
    var _helping = false;
    if (mp_have[10] > 0 && mp_vote == undefined && instance_exists(obj_player))
    {
        if (global.mp_down)
        {
            var _near = false;
            with (obj_mp_remote)
            {
                if (ready && !down && !in_vent && point_distance(x, y, other.mp_bx, other.mp_by) < 40)
                {
                    _near = true;
                }
            }
            mp_medic = _near ? (mp_medic + arg0) : max(0, mp_medic - arg0);
            if (mp_medic >= 3)
            {
                obj_player.x = mp_bx;
                obj_player.y = mp_by;
                mp_revive(1, "UR FRIEND SAVED U");
            }
        }
        else if (!obj_player.in_vent)
        {
            for (var i = 0; i < array_length(mp_list); i++)
            {
                var _p = mp_list[i];
                if (_p.ok && _p.pid != mp_me && (_p.flags & 2) != 0 && point_distance(obj_player.x, obj_player.y, _p.bx, _p.by) < 40)
                {
                    _helping = true;
                    mp_help_who = _p.name;
                }
            }
        }
    }
    mp_help = _helping ? min(3, mp_help + arg0) : 0;
    if (mp_vote == undefined)
    {
        exit;
    }
    var _v = mp_vote;
    _v.time += arg0;
    with (obj_player)
    {
        damage_cooldown = max(damage_cooldown, 0.5);
    }
    if (_v.evil != 2 && _v.flips < _v.n && _v.time > (0.75 + (_v.flips * 0.3)))
    {
        blip(snd_cut, 1.2 + (_v.flips * 0.15));
        _v.flips++;
    }
    if (_v.won != -1)
    {
        _v.won_time += arg0;
        if (mp_host && _v.won_time > mp_vote_reveal)
        {
            // the evil vote comes after the normal one
            mp_vote_next();
        }
        exit;
    }
    if (_v.time < mp_vote_open)
    {
        exit;
    }
    var _pick = -1;
    if (!mp_esc)
    {
        var _mx = global.mouse_gx();
        var _my = global.mouse_gy();
        _v.over = -1;
        for (var i = 0; i < _v.n; i++)
        {
            if (_v.evil == 2)
            {
                var _g = mp_grid(i, display_get_gui_width(), display_get_gui_height());
                if (abs(_mx - _g[0]) < (_g[2] / 2) && abs(_my - _g[1]) < (_g[3] / 2))
                {
                    _v.over = i;
                }
                continue;
            }
            if (abs(_mx - mp_card_x(i)) < 150 && abs(_my - (display_get_gui_height() * 0.52)) < 222)
            {
                _v.over = i;
            }
            if (keyboard_check_pressed(ord("1") + i) || keyboard_check_pressed(vk_numpad1 + i))
            {
                _pick = i;
            }
        }
        if (_v.over != -1 && global.click(1))
        {
            _pick = _v.over;
        }
    }
    var _me = mp_find(mp_me);
    if (_pick != -1 && _me != undefined)
    {
        if (!mp_host && _me.vote != _pick)
        {
            mp_send(mp_sock, 
            {
                t: "vo",
                s: _pick
            });
        }
        mp_vote_set(_me, _pick);
    }
    if (mp_host)
    {
        var _left = 0;
        for (var i = 0; i < array_length(mp_list); i++)
        {
            if (mp_list[i].ok && !mp_list[i].wait && mp_list[i].vote == -1)
            {
                _left++;
            }
        }
        _v.ready = (_left == 0) ? (_v.ready + arg0) : 0;
        if (_v.ready > 1 || _v.time > (mp_vote_open + _v.long))
        {
            var _most = 0;
            for (var i = 0; i < _v.n; i++)
            {
                _most = max(_most, mp_vote_count(i));
            }
            var _best = [];
            for (var i = 0; i < _v.n; i++)
            {
                if (mp_vote_count(i) == _most)
                {
                    array_push(_best, i);
                }
            }
            var _slot = _best[irandom(array_length(_best) - 1)];
            mp_all(
            {
                t: "vr",
                s: _slot
            });
            mp_vote_win(_slot);
        }
    }
};

mp_fit = function(arg0, arg1, arg2, arg3)
{
    var _w = sprite_get_width(arg0);
    var _h = sprite_get_height(arg0);
    var _s = arg3 / max(_w, _h);
    draw_sprite_ext(arg0, 0, arg1 + ((sprite_get_xoffset(arg0) - (_w / 2)) * _s), arg2 + ((sprite_get_yoffset(arg0) - (_h / 2)) * _s), _s, _s, 0, c_white, draw_get_alpha());
};

mp_frame = function(arg0, arg1, arg2, arg3, arg4)
{
    var _a = draw_get_alpha();
    var _r = arg3 / 2;
    draw_set_alpha(_a * 0.55);
    draw_set_color(merge_color(arg4, c_gray, 0.45));
    draw_roundrect_ext(arg1 - _r, arg2 - _r, arg1 + _r, arg2 + _r, 14, 14, false);
    draw_set_alpha(_a);
    draw_set_color(#17151F);
    draw_rectangle(arg1 - _r + 8, arg2 - _r + 8, arg1 + _r - 8, arg2 + _r - 8, false);
    draw_set_color(c_white);
    mp_fit(arg0, arg1, arg2, arg3 - 34);
};

mp_bar = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6)
{
    draw_set_color(#0E0C14);
    draw_roundrect_ext(arg0 - arg2 - 3, arg1 - 12, arg0 + arg2 + 3, arg1 + 12, 8, 8, false);
    if (arg3 > 0)
    {
        draw_set_color(arg4);
        draw_roundrect_ext(arg0 - arg2, arg1 - 9, (arg0 - arg2) + (arg2 * 2 * clamp(arg3, 0.06, 1)), arg1 + 9, 6, 6, false);
    }
    draw_set_halign(fa_left);
    menu_text((arg0 - arg2) + 8, arg1, arg5, 16, 16777215);
    draw_set_halign(fa_right);
    menu_text((arg0 + arg2) - 6, arg1, arg6, 16, 16777215);
    draw_set_halign(fa_center);
};

// arg4: 0 = back side, 1 = front side, in between = turning
mp_card_draw = function(arg0, arg1, arg2, arg3, arg4, arg5, arg6)
{
    var _c = mp_deck[arg0];
    var _turn = cos(clamp(arg4, 0, 1) * pi);
    var _front = _turn < 0;
    var _m = matrix_get(2);
    matrix_set(2, matrix_multiply(matrix_build(arg1, arg2, 0, 0, 0, arg5, max(0.02, abs(_turn)) * arg3, arg3, 1), _m));
    var _s = 300 / sprite_get_width(spr_mp_card);
    gpu_set_tex_filter(true);
    var _evil = _c.when > 0;
    draw_sprite_ext(spr_mp_card, (_front ? 1 : 0) + (_evil ? 2 : 0), 0, 0, _s, _s, 0, _front ? (_evil ? ((_c.when == 3) ? #8232AA : #A03232) : merge_color(_c.tint, c_white, 0.12)) : c_white, draw_get_alpha());
    if (_front)
    {
        if (!_evil)
        {
            gpu_set_blendmode(bm_add);
            draw_sprite_ext(spr_mp_card, 1, 0, 0, _s, _s, 0, _c.tint, 0.35 * draw_get_alpha());
            gpu_set_blendmode(bm_normal);
        }
        var _votes = mp_vote_count(arg6);
        var _all = max(1, mp_count());
        mp_bar(0, -182, 76, _votes / _all, #2FA83A, string(_votes) + "/" + string(_all), "VOTES");
        mp_bar(0, -154, 104, mp_have[arg0] / _c.cap, #2A6BC8, string(mp_have[arg0]) + "/" + string(_c.cap), (mp_have[arg0] >= _c.cap) ? "MAX" : "TEAM HAS");
        mp_frame(_c.a, -56, -62, 150, _c.tint);
        mp_frame(_c.b, 56, 10, 150, _c.tint);
        menu_text(56, -98, "+", 40, 16777215);
        menu_text(0, 118, _c.name, 32, _evil ? #FFE678 : merge_color(_c.tint, c_white, 0.2));
        var _say = mp_card_text(arg0);
        menu_text(0, 153, _say[0], 15, 16777215);
        menu_text(0, 172, _say[1], 15, 16777215);
    }
    gpu_set_tex_filter(false);
    matrix_set(2, _m);
};

mp_rain_w = [35, 35, 35, 35, 35, 28, 35, 35, 21, 21, 35, 7, 35, 35, 35, 35, 35, 35, 35, 21, 35, 35, 35, 35, 35, 35, 35];
mp_rain_c = [ #FF4628, #FF9632, #F5DC46, #82E65A, #50DCA0, #6EC8FA, #A096FF, #D2AAFF];

// white letters that float up and down slowly, shake one by one and have a rainbow behind them. a-z and ? only
mp_rainbow = function(arg0, arg1, arg2, arg3)
{
    var _n = string_length(arg2);
    var _l = [];
    var _x = 0;
    for (var i = 1; i <= _n; i++)
    {
        var _o = ord(string_char_at(arg2, i));
        var _f = (_o == 63) ? 26 : (_o - 97);
        if (_f < 0 || _f > 26)
        {
            _x += 24;
            continue;
        }
        // p and q sit too high in the font
        array_push(_l, [_f, _x, (_f == 15 || _f == 16) ? 8 : 0]);
        _x += mp_rain_w[_f] + 8;
    }
    var _left = arg0 - ((_x - 8) * arg3 / 2);
    var _many = array_length(_l);
    var _t = current_time / 1000;
    // the far end of the rainbow first
    for (var k = global.potato ? 3 : 8; k > 0; k--)
    {
        var _past = _t - (k * 0.05);
        for (var i = 0; i < _many; i++)
        {
            var _q = _l[i];
            draw_sprite_ext(spr_mp_rain, _q[0] + 27, _left + ((_q[1] - (k * 1.6)) * arg3), arg1 + (sin((_past * 3.2) + (i * 0.55)) * 9) + (((k * 4) + _q[2]) * arg3), arg3, arg3, 0, mp_rain_c[k - 1], 0.8 - (k * 0.08));
        }
    }
    for (var i = 0; i < _many; i++)
    {
        var _q = _l[i];
        // every letter jumps to its own spot 20 times a second
        var _r = (floor(_t * 20) * 7.13) + (i * 91.7);
        var _jx = frac(abs(sin(_r) * 437.5)) - 0.5;
        var _jy = frac(abs(sin(_r + 40) * 437.5)) - 0.5;
        draw_sprite_ext(spr_mp_rain, _q[0], _left + (_q[1] * arg3) + (_jx * 5), arg1 + (sin((_t * 3.2) + (i * 0.55)) * 9) + (_q[2] * arg3) + (_jy * 5), arg3, arg3, 0, c_white, 1);
    }
};

mp_vote_draw = function(arg0, arg1)
{
    if (((global.mp_down && mp_medic > 0) || mp_help > 0) && mp_vote == undefined)
    {
        var _done = global.mp_down ? mp_medic : mp_help;
        draw_set_halign(fa_center);
        mp_bar(arg0 / 2, arg1 * 0.27, 150, _done / 3, #4CB83C, global.mp_down ? "UR FRIEND IS SAVING U" : ("SAVING " + mp_help_who), string(max(0, ceil(3 - _done))) + "s");
    }
    if (mp_vote == undefined)
    {
        exit;
    }
    if (mp_vote.evil == 2)
    {
        mp_ban_draw(arg0, arg1);
        exit;
    }
    var _v = mp_vote;
    var _in = clamp(_v.time / 0.3, 0, 1);
    var _out = (_v.won == -1) ? 0 : clamp((_v.won_time - (mp_vote_reveal - 0.35)) / 0.35, 0, 1);
    draw_set_alpha(0.72 * _in * (1 - _out));
    draw_rectangle_color(-60, -60, arg0 + 60, arg1 + 60, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _cy = arg1 * 0.52;
    var _open = _v.time >= mp_vote_open;
    if (_v.won == -1)
    {
        if (!_v.evil)
        {
            mp_rainbow(arg0 / 2, 56, "what must you pick to upgrade your way?", min(5 / 7, (arg0 - 60) / 1500));
        }
        else
        {
            menu_text(arg0 / 2, 62, (_v.evil == 3) ? "PICK A GREATER CURSE" : (_v.evil ? "PICK A CURSE" : "PICK A CARD"), 58, (_v.evil == 3) ? 16731846 : (_v.evil ? 3984895 : 16777215));
        }
        menu_text(arg0 / 2, _v.evil ? 108 : 126, _open ? ((_v.evil ? "sorry but u have to take one   " : "the whole team gets the winner   ") + string(max(0, ceil((mp_vote_open + _v.long) - _v.time)))) : ((_v.evil == 3) ? "the boss left u a present" : (_v.evil ? ((mp_round >= mp_late_from) ? "late game curses. good luck" : "evil cards") : "card of hussing")), 22, 5298175);
    }
    for (var i = 0; i < _v.n; i++)
    {
        if (i == _v.won)
        {
            continue;
        }
        var _fly = 1 - power(1 - clamp((_v.time - (i * 0.1)) / 0.5, 0, 1), 3);
        var _y = lerp(arg1 + 300, _cy, _fly) + (sin((menu_time * 2) + i) * 4);
        var _flip = clamp((_v.time - 0.75 - (i * 0.3)) / 0.4, 0, 1);
        if (_v.won != -1)
        {
            _y += (sqr(_v.won_time * 2.2) * 500);
            if (_y > (arg1 + 400))
            {
                continue;
            }
        }
        var _hot = _open && _v.over == i && _v.won == -1;
        mp_card_draw(_v.cards[i], mp_card_x(i), _y, _hot ? 1.06 : 1, _flip, (1 - _fly) * ((i - 1) * -25), i);
        if (_open && _v.won == -1)
        {
            menu_text(mp_card_x(i) - 128, _y - 240, string(i + 1), 26, 14141640);
            var _n = mp_vote_count(i);
            var _k = 0;
            for (var j = 0; j < array_length(mp_list); j++)
            {
                var _p = mp_list[j];
                if (_p.ok && _p.vote == i && sprite_exists(_p.spr))
                {
                    gpu_set_tex_filter(true);
                    mp_draw_who(_p, mp_card_x(i) + ((_k - ((_n - 1) / 2)) * 38), _cy + 262, 0.36, 0, c_white, 1);
                    gpu_set_tex_filter(false);
                    _k++;
                }
            }
        }
    }
    if (_v.won != -1)
    {
        var _go = 1 - power(1 - clamp(_v.won_time / 0.5, 0, 1), 3);
        var _c = mp_deck[_v.cards[_v.won]];
        draw_set_alpha(1 - _out);
        global.ink_burst(arg0 / 2, _cy, 200 * _go, 360 * _go, 16, 16, _c.tint, 3);
        draw_set_alpha(1);
        mp_card_draw(_v.cards[_v.won], lerp(mp_card_x(_v.won), arg0 / 2, _go), _cy - (_out * _out * 700), 1 + (0.12 * _go), 1, sin(menu_time * 3) * 1.5, _v.won);
        if (_out <= 0)
        {
            menu_text(arg0 / 2, 72, "THE TEAM GOT " + _c.name, 46, _c.tint);
        }
    }
    draw_set_halign(fa_left);
    draw_set_alpha(1);
    draw_set_color(c_white);
};
