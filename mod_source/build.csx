// Among Huss multiplayer mod. usage: set MP_MOD_DIR, then run with UndertaleModCli load data.win -s build.csx -o out.win
using System.IO; using ImageMagick; using ImageMagick.Drawing; using System.Linq; using System.Collections.Generic; using UndertaleModLib.Util; using UndertaleModLib.Compiler; using Underanalyzer.Decompiler;
string dir = Environment.GetEnvironmentVariable("MP_MOD_DIR"); bool test = Environment.GetEnvironmentVariable("MP_TEST")=="1";
// every place that reads the clock or a key press goes through the frame gate (fps_create.gml)
string T(string t){ string X(string a,string b)=>t=System.Text.RegularExpressions.Regex.Replace(t,a,b);
    X(@"(?<![\w.])delta_time\b","global.mp_dt"); X(@"(?<![\w.])keyboard_check_pressed\(","global.mp_kp("); X(@"(?<![\w.])mouse_check_button_pressed\(","global.mp_mp("); X(@"(?<![\w.])keyboard_check\(","global.mp_kh("); X(@"(?<![\w.])mouse_check_button\(","global.mp_mh("); X(@"(?<![\w.])device_mouse_x_to_gui\(","global.mp_mx("); X(@"(?<![\w.])device_mouse_y_to_gui\(","global.mp_my2(");
    X(@"(?<![\w.])keyboard_clear\(","global.mp_kc("); X(@"(?<![\w.])mouse_clear\(","global.mp_mc("); X(@"(?<![\w.])io_clear\(","global.mp_ic("); X(@"(?<![\w.])mouse_wheel_up\(","global.mp_wu("); X(@"(?<![\w.])mouse_wheel_down\(","global.mp_wd("); X(@"(?<![\w.])game_set_speed\((.+), gamespeed_fps\)","global.mp_speed($1)");
    X(@"(?<![\w.])game_get_speed\(gamespeed_fps\)","global.mp_rate"); X(@"(?<![\w.])room_speed\b","global.mp_rate"); return t; }
string R(string f){ var t=File.ReadAllText(Path.Combine(dir,f)).Replace("\r",""); if(test && f=="mp_plus.gml") t=t.Replace("\"mp_stats.","\"mptest_stats.").Replace("\"mp_progress.","\"mptest_progress."); return f.EndsWith(".gml") ? T(t) : t; }
var gctx = new GlobalDecompileContext(Data);
var src = new Dictionary<string,string>();
string N(string s)=>"gml_Object_obj_"+s;
string Get(string s){ if(!src.ContainsKey(s)) src[s]=new DecompileContext(gctx, Data.Code.ByName(N(s)), Data.ToolInfo.DecompilerSettings).DecompileToString().Replace("\r",""); return src[s]; }
void Rep(string s,string a,string b,int want=1){ var t=Get(s); int c=t.Split(new[]{a},StringSplitOptions.None).Length-1; if(c!=want) throw new Exception($"{s}: expected {want} of [{a}] but found {c}"); src[s]=t.Replace(a,b); }
void Pre(string s,string a){ src[s]=a+"\n"+Get(s); }

Pre("menu_Step_1", @"if (!variable_instance_exists(id, ""mp_ready""))
{
    event_user(5);
}
mp_typed = keyboard_string;
mp_erase = keyboard_check_pressed(vk_backspace);
if (keyboard_check(vk_backspace))
{
    mp_erase_hold++;
    if (mp_erase_hold > 25 && (mp_erase_hold % 3) == 0)
    {
        mp_erase = true;
    }
}
else
{
    mp_erase_hold = 0;
}
" + (test ? "var _t0 = get_timer();\nmp_tick();\nvar _t1 = get_timer() - _t0;\n"+R("test.gml")+"\nif (global.mp_on)\n{\n    tus += _t1;\n    tusn++;\n}" : "mp_tick();"));
Rep("menu_Step_0","if (mode == \"custom\")\n{","if (mode == \"mp\")\n{\n    mp_update(dt);\n    exit;\n}\nif (mode == \"custom\")\n{");
Rep("menu_Step_0","        pause_game();","        if (global.mp_on)\n        {\n            mp_esc = !mp_esc && !mp_over;\n        }\n        else\n        {\n            pause_game();\n        }");
Rep("menu_Step_0","[0, 1, 4, 5, 2, 3], selected","[0, 6, 4, 5, 6, 6, 2, 3], min(selected, 7)");
Rep("menu_Draw_64","else if (mode == \"custom\")\n{","else if (mode == \"mp\")\n{\n    mp_draw(gw, gh);\n}\nelse if (mode == \"custom\")\n{");
Rep("menu_Draw_64","mode != \"custom\" &&","mode != \"custom\" && mode != \"mp\" &&");
Rep("menu_Draw_64","(selected == 1 && knight_state < 2)","(false)");
Rep("menu_Draw_64","if (mode == \"credits\")\n{","if (global.mp_on)\n{\n    mp_hud(gw, gh);\n}\nif (mode == \"credits\")\n{");

// title: the logo / IF IT WAS GOOD
Rep("menu_Draw_64","var words = [\"AMONG\", \"HUSS\"];","var words = [\"\", \"\", \"IF IT WAS GOOD\"];\n        while (array_length(letter_kick) < 40)\n        {\n            array_push(letter_kick, 0);\n        }");
Rep("menu_Draw_64","var sizes = [104, 196];","var sizes = [96, 176, 60];");
Rep("menu_Draw_64","var rows = [gh * 0.115, gh * 0.285];","var rows = [gh * 0.095, gh * 0.245, gh * 0.38];");
Rep("menu_Draw_64","        var number = 0;\n        for (var w = 0;","        var logo_in = (intro_time >= intro_length) ? 1 : clamp((intro_time - 0.8) / 0.2, 0, 1);\n        if (logo_in > 0)\n        {\n            var logo_big = 0.5 * (1 + (2 * sqr(1 - logo_in))) * (1 + (0.05 * sqr(beat)));\n            var logo_y = (gh * 0.18) + (sin(menu_time * 2.1) * 5);\n            var logo_turn = sin(menu_time * 1.3) * 1.5;\n            var logo_filter = gpu_get_tex_filter();\n            gpu_set_tex_filter(true);\n            global.whip_in(\"logo\", 238 + slide, logo_y, 150, 90);\n            for (var d = 7; d >= 1; d--)\n            {\n                draw_sprite_ext(spr_mp_logo, 0, 238 + slide + d, logo_y + d, logo_big, logo_big, logo_turn, merge_color(#8C0028, #120014, d / 7), logo_in);\n            }\n            draw_sprite_ext(spr_mp_logo, 0, 238 + slide, logo_y, logo_big, logo_big, logo_turn, c_white, logo_in);\n            global.whip_out();\n            gpu_set_tex_filter(logo_filter);\n        }\n        var number = 0;\n        for (var w = 0;");
Rep("menu_Draw_64","var stamp_x = 56 + ((4 * string_width(\"A\") * sizes[1]) / string_height(\"A\")) + 83 + slide;","var stamp_x = 505 + slide;");
// discord profile: our picture and name
Rep("discord_Step_0","\"Hussing\"","\"If It Was Good\"");
Rep("discord_Step_0","_details = \"Best round: \" + string(obj_menu.best_round);","_text = \"In the menu, best round: \" + string(obj_menu.best_round);");
Rep("discord_Step_0","np_setpresence_more(\"\", \"Among Huss\", false);","np_setpresence_more(\"\", \"Among Huss If It Was Good\", false);");
if(test) Pre("discord_Other_70","var _tf = file_text_open_append(\"mptest_discord.txt\");\nfile_text_write_string(_tf, json_encode(async_load) + \"\\n\");\nfile_text_close(_tf);");
Rep("discord_Step_0","\"logo\"","\"https://raw.githubusercontent.com/rohcharrot/among-huss-multiplayer/main/mod_source/icon.png\"");
Rep("menu_Draw_64","for (var w = 0; w < 2; w++)","for (var w = 0; w < 3; w++)");
Rep("menu_Draw_64","clamp((intro_time - 0.73 - (number * 0.07)) / 0.14, 0, 1)","clamp((intro_time - 0.73 - ((w == 2) ? (0.63 + ((number - 9) * 0.011)) : (number * 0.07))) / 0.14, 0, 1)");
Rep("menu_Draw_64","(sin((menu_time * 2.4) + (number * 0.55)) * 6)","(sin((menu_time * 2.4) + (number * 0.55)) * ((w == 2) ? 2.5 : 6))");
Rep("menu_Draw_64","var thick = (w == 0) ? 5 : 10;","var thick = (w == 0) ? 5 : ((w == 2) ? 3 : 10);");
Rep("menu_Draw_64","draw_set_color((w == 0) ? #E1E6FF : merge_color(#FF233A, c_white, beat * 0.4));","draw_set_color((w == 0) ? #E1E6FF : ((w == 2) ? #FFD83C : merge_color(#FF233A, c_white, beat * 0.4)));");
Rep("menu_Draw_64","merge_color((w == 0) ? #465082 : #8C0028,","merge_color((w == 0) ? #465082 : ((w == 2) ? #8C5000 : #8C0028),");

Rep("player_Step_0","if (player_health <= 0)\n{","if (player_health <= 0 && !global.mp_fall())\n{");
Rep("amogu_Step_0","!obj_player.in_vent","!obj_player.in_vent && !global.mp_down",2);
Rep("amogu_Step_0","pull < 46","pull < (global.mp_magnet * global.mp_kt_mag)");
Rep("amogu_Step_0","1.2 + ((46 - pull) * 0.09)","1.2 + (((global.mp_magnet * global.mp_kt_mag) - pull) * 0.09) + global.mp_kt_pull");
Rep("amogu_Step_0","global.amongu -= 1;","global.mp_take(id);");

Rep("amogu_ui_Step_0","if (foe_transition == 0 && global.amongu <= 0)","if (foe_transition == 0 && global.amongu <= 0 && global.mp_may_advance())");
Rep("amogu_ui_Step_0","round_number++;","round_number++;\n    global.mp_round_begin(round_number);");
Rep("amogu_ui_Step_0","var spots = global.scatter_spots(global.amogu_total);","global.mp_seed(0);\n    var spots = global.scatter_spots(global.amogu_total);\n    global.mp_unseed();");
Rep("amogu_ui_Step_0","amogu.image_xscale = pos[2];","amogu.mp_id = i;\n        amogu.image_xscale = pos[2];");
Rep("amogu_ui_Step_0","    pick_foe();","    global.mp_pick(id);");
Rep("amogu_ui_Create_0","knight_round = 10;","knight_round = global.mp_on ? 16 : 10;");
Rep("amogu_ui_Create_0","!global.lunatic","global.by_mode(0, 0, 1) == 0");
Rep("events_Step_0","!global.lunatic","global.by_mode(0, 0, 1) == 0");
Rep("amogu_ui_Create_0","make_foe = function(arg0, arg1, arg2)\n{","make_foe = function(arg0, arg1, arg2)\n{\n    if (global.mp_shared(arg0))\n    {\n        exit;\n    }");
Rep("amogu_ui_Create_0","var _now = foes_this_round();","global.mp_seed(7);\n    var _now = foes_this_round();\n    global.mp_unseed();");
Rep("intro_Other_4","var spots = global.scatter_spots(global.amogu_total);","global.mp_seed(0);\nvar spots = global.scatter_spots(global.amogu_total);\nglobal.mp_unseed();");
Rep("intro_Other_4","        spot_at++;","        mp_id = spot_at;\n        spot_at++;");
Rep("intro_Other_4","global.amongu = global.amogu_total;","global.mp_amogu_more(spot_at, spots);\nglobal.amongu = global.amogu_total;");

Rep("player_Step_0","    if (global.god_mode && damage_amount > 0)","    if (damage_amount > 0 && global.mp_block())\n    {\n        damage_amount = 0;\n        damage_cooldown = damage_cooldown_max;\n    }\n    if (global.god_mode && damage_amount > 0)");
src["player_Draw_0"]=Get("player_Draw_0")+"\nglobal.mp_player_draw(id);\n";
Rep("events_Create_0","obj_amogu_ui.foe_transition == 0;","obj_amogu_ui.foe_transition == 0 && !global.mp_voting;");
Rep("kreekcraft_Step_0","obj_amogu_ui.foe_transition == 0)","(obj_amogu_ui.foe_transition == 0 && !global.mp_voting))");
Rep("kreekcraft_Alarm_0","obj_amogu_ui.foe_transition > 0)","obj_amogu_ui.foe_transition > 0 || global.mp_voting)");
Rep("tinkywinky_Step_0","current_speed *= global.by_mode(0.65, 1, 1.6);","current_speed *= (global.by_mode(0.65, 1, 1.6) * global.mp_tired);");
string puppet="if (global.mp_client)\n{\n    global.mp_puppet(id);\n    exit;\n}\nif (global.mp_stunned(id))\n{\n    exit;\n}";
Rep("tinkywinky_Step_0","instance_nearest(x, y, obj_player)","global.mp_target(id)");
Rep("yharon_Step_0","obj_player.","_mpt.",14);
Pre("yharon_Step_0","var _mpt = global.mp_target(id);");
foreach(var e in new[]{"eyeofcthulu","eyeofcthuluMAD"}){
  Rep(e+"_Step_0","instance_nearest(x, y, obj_player)","global.mp_target(id)");
  Rep(e+"_Create_0","var _px = obj_player.x;\n    var _py = obj_player.y;","var _mpt = global.mp_target(id);\n    var _px = _mpt.x;\n    var _py = _mpt.y;");
}
foreach(var e in new[]{"tinkywinky","yharon","eyeofcthulu","eyeofcthuluMAD"}) Pre(e+"_Step_0",puppet);


void Rx(string s,string pat,string rep,int min){ var t=Get(s); int c=System.Text.RegularExpressions.Regex.Matches(t,pat).Count; if(c<min) throw new Exception($"{s}: only {c} of [{pat}]"); src[s]=System.Text.RegularExpressions.Regex.Replace(t,pat,rep); }
// enemies pile up instead of taking turns
Rep("amogu_ui_Create_0","foes_max = global.by_mode(3, 4, 99);","foes_max = global.mp_on ? global.by_mode(4, 99, 99) : global.by_mode(3, 4, 99);",2);
Rep("amogu_ui_Create_0","array_push(foes_here, foe_now.enemy);\n    }","array_push(foes_here, foe_now.enemy);\n    }\n    else if (global.mp_on)\n    {\n        global.mp_stack(id, _start);\n    }");
Rep("amogu_ui_Create_0","if (player_health > 0 && player_health < max_health)","if (player_health > 0 && player_health < max_health && !global.mp_no_snacks())");
Rep("amogu_ui_Step_0","if (round_number >= knight_round)","if (round_number >= knight_round && !global.mp_on)");
Rep("amogu_ui_Step_0","if (round_number == knight_round)","if (round_number == knight_round && global.mp_opt_boss())");
Rep("player_Step_0","    taunt_cooldown = taunt_delay;","    taunt_cooldown = taunt_delay;\n    global.mp_pg_taunt();");
Rep("amogu_ui_Step_0","            instance_destroy(obj_gooby);\n            instance_destroy(obj_kreekcraft);","            if (!global.mp_on)\n            {\n                instance_destroy(obj_gooby);\n                instance_destroy(obj_kreekcraft);\n            }");
// more than one flowery: keep them from standing in the same spot
Rep("flowery_Step_0","        y = lerp(y, target.y + lengthdir_y(keep_distance, idle_dir), follow_speed);","        y = lerp(y, target.y + lengthdir_y(keep_distance, idle_dir), follow_speed);\n        global.mp_flowery_apart(id);");
// boss: leave the skeld frozen, come back later
Rep("knightcut_Step_0","global.boss_retry = false;\n            room_goto(BOSS);","global.boss_retry = global.mp_on;\n            global.mp_to_boss();\n            room_goto(BOSS);");
Pre("intro_Other_4","if (global.mp_coming_back)\n{\n    exit;\n}\nglobal.mp_map_room();");
// ==== version 5: maps, special rounds, more bosses ====
src["skeld_fx_Create_0"]=Get("skeld_fx_Create_0")+"\nglobal.mp_map_fx(id);\n";
Rep("menu_Create_0","[\"coral\", 6579415, 6439860]];","[\"coral\", 6579415, 6439860], [\"..?\", 6828624, 2626078]];",1);
Rep("menu_Create_0","global.skin_npcs = array_create(18, -1);","global.skin_npcs = array_create(19, -1);",1);
Rep("menu_Create_0","for (var i = 0; i < 18; i++)\n{\n    global.skin_names[i]","for (var i = 0; i < 19; i++)\n{\n    global.skin_names[i]",1);
Rep("menu_Create_0","ini_read_real(\"custom\", \"color\", 0)), 0, 17)","ini_read_real(\"custom\", \"color\", 0)), 0, 18)",1);
Rep("menu_Create_0","    for (var i = 0; i < 18; i++)\n    {\n        if (point_distance(_mx, _my, custom_swatch_x","    for (var i = 0; i < 19; i++)\n    {\n        if (point_distance(_mx, _my, custom_swatch_x",1);
Rep("menu_Create_0","custom_color((_row + 1) % 18);","custom_color((_row + 1) % 19);",1);
Rep("menu_Create_0","custom_color((_row + 17) % 18);","custom_color((_row + 18) % 19);",1);
Rep("menu_Create_0","custom_color((_row + 6) % 18);","custom_color((_row + 6) % 19);",1);
Rep("menu_Create_0","custom_color((_row + 12) % 18);","custom_color((_row + 13) % 19);",1);
Rep("skeld_fx_Draw_73","    var scan = frac(fx_time * 0.35);","    var skeld_only = global.mp_map == 0 && global.mp_zoom == 1;\n    var scan = frac(fx_time * 0.35);");
Rep("skeld_fx_Draw_73","sin(pi * scan) * 0.8)","sin(pi * scan) * 0.8 * skeld_only)");
Rep("skeld_fx_Draw_73","for (var i = 0; i < 3; i++)\n    {\n        var ring","for (var i = 0; i < (3 * skeld_only); i++)\n    {\n        var ring");
Rep("skeld_fx_Draw_73","for (var i = 0; i < 4; i++)\n    {\n        var climb","for (var i = 0; i < (4 * skeld_only); i++)\n    {\n        var climb");
Rep("skeld_fx_Draw_73","for (var i = 0; i < 5; i++)\n    {\n        var rise","for (var i = 0; i < (5 * skeld_only); i++)\n    {\n        var rise");
Rep("skeld_fx_Create_0","            gpu_set_blendmode(bm_normal);\n        }\n        gpu_set_tex_filter(true);","            gpu_set_blendmode(bm_normal);\n        }\n        global.mp_mira_draw();\n        gpu_set_tex_filter(true);");
Rep("menu_Create_0","            room_goto(Skeld);","            global.mp_map_size();\n            room_goto(Skeld);");
Rep("uded_Step_0","    room_goto(Skeld);","    global.mp_map_size();\n    room_goto(Skeld);");
Rep("skeld_fx_Step_0","px: 1450,","px: room_width + 84,");
Rep("skeld_fx_Step_0","random_range(660, 760)","random_range(room_height - 108, room_height - 8)");
Rep("skeld_fx_Step_0","px: random_range(100, 1500),","px: random_range(100, room_width + 134),");
Rep("skeld_fx_Step_0","py: random(740),","py: random(room_height - 28),");
Rep("menu_Create_0","global.find_spots = function()\n{","global.find_spots = function()\n{\n    if (global.mp_map != 0 || global.mp_zoom != 1)\n    {\n        global.mp_mira_find();\n        exit;\n    }");
src["vents_Create_0"]=Get("vents_Create_0")+"\nglobal.mp_map_vents(id);\n";
Rep("skeld_fx_Step_0","if (irandom(110) == 0)","if (irandom(110) == 0 && global.mp_map == 0 && global.mp_zoom == 1)");
Rep("camera_Step_0","    if (room == Skeld)\n    {","    if (global.mp_side)\n    {\n        target_x = 6600 - (camera_get_view_width(cam) / 2);\n        target_y = 900 - (camera_get_view_height(cam) / 2);\n    }\n    else if (room == Skeld)\n    {");
Rep("amogu_ui_Step_0","    foe_time = 0;\n    foe_transition = 1;","    foe_time = 0;\n    foe_transition = global.mp_intro_go();");
Pre("amogu_ui_Draw_64","if (global.mp_arena)\n{\n    exit;\n}");
Rep("amogu_ui_Draw_64","if (foe_transition >= 1)","if (foe_transition >= 1 && foe_transition < 5)");
Rep("amogu_ui_Create_0","if (arg0 != obj_ralsei && arg0 != obj_pink","if (arg0 != obj_mp_femme && arg0 != obj_mp_simon && arg0 != obj_mp_qte && arg0 != obj_mp_cadence && arg0 != obj_mp_operator && arg0 != obj_ralsei && arg0 != obj_pink");
Rep("intro_Other_4","global.amogu_total = global.amogu_for_round(1);","global.mp_amogu_pad();\nglobal.amogu_total = global.amogu_for_round(1);");
Rep("amogu_ui_Create_0","foe_bag = [];\nfoe_now","if (global.mp_on)\n{\n    array_push(foes, \n    {\n        card: spr_mp_huskcard,\n        enemy: obj_mp_husk,\n        title: \"HUSK\",\n        tip: \"it walks where u walked, so dont turn around\",\n        tint: 14695565\n    }, \n    {\n        card: spr_mp_femmecard,\n        enemy: obj_mp_femme,\n        title: \"FEMME SOULE\",\n        tip: \"keep ur eyes on the right cup\",\n        tint: 11821055\n    }, \n    {\n        card: spr_mp_simoncard,\n        enemy: obj_mp_simon,\n        title: \"SIMON SAYS\",\n        tip: \"go where he says before the time is up\",\n        tint: 6018610\n    }, \n    {\n        card: spr_mp_qtecard,\n        enemy: obj_mp_qte,\n        title: \"QUICK TIME\",\n        tip: \"press the keys before the ring closes\",\n        tint: 15091320\n    }, \n    {\n        card: spr_mp_roncard,\n        enemy: obj_mp_ron,\n        title: \"RON\",\n        tip: \"dont touch him, he gets really mad\",\n        tint: 1034495\n    }, \n    {\n        card: spr_mp_cadencecard,\n        enemy: obj_mp_cadence,\n        title: \"CADENCE\",\n        tip: \"grab her instruments before her time runs out\",\n        tint: 13154480\n    }, \n    {\n        card: spr_mp_operatorcard,\n        enemy: obj_mp_operator,\n        title: \"OPERATOR\",\n        tip: \"when he shows up, let go of everything\",\n        tint: 7922175\n    });\n}\nfoe_bag = [];\nfoe_now");
Rep("amogu_ui_Create_0","foe_bag = [];\nfoe_now","if (global.mp_on)\n{\n    global.mp_md_foes(id);\n}\nfoe_bag = [];\nfoe_now");
Rep("amogu_ui_Create_0","    foes_max = global.mp_on ? global.by_mode(4, 99, 99) : global.by_mode(3, 4, 99);\n    var _new","    foes_max = global.mp_foes_most();\n    var _new");
Rep("amogu_ui_Create_0","for (var i = 0; i < 8; i++)\n        {\n            array_push(foe_bag, i);","for (var i = 0; i < array_length(foes); i++)\n        {\n            array_push(foe_bag, i);");
Rep("amogu_ui_Create_0","obj_spamton, obj_pink];","obj_spamton, obj_pink, obj_mp_husk, obj_mp_femme, obj_mp_simon, obj_mp_qte, obj_mp_ron, obj_mp_cadence, obj_mp_operator, obj_mp_mod0, obj_mp_mod1, obj_mp_mod2, obj_mp_mod3, obj_mp_mod4, obj_mp_mod5, obj_mp_mod6, obj_mp_mod7];");
Rep("amogu_ui_Create_0","    global.fx_shake(16, 0.5);\n    name_time = 3.2;","    global.mp_spawned(id);\n    global.fx_shake(16, 0.5);\n    name_time = 3.2;");
Rep("player_Step_0","    if (global.god_mode && damage_amount > 0)","    if (damage_amount > 0)\n    {\n        damage_amount = global.mp_ouch(damage_amount);\n    }\n    if (global.god_mode && damage_amount > 0)");
Rep("player_Step_0","if (!is_dashing && global.key_hit(\"dash\"))","if (!is_dashing && global.key_hit(\"dash\") && global.mp_dash_ok())");
Rep("player_Step_0","if (taunt_cooldown <= 0 && global.key_hit(\"taunt\"))","if (taunt_cooldown <= 0 && !global.mp_guns && global.key_hit(\"taunt\"))");
Rep("player_Step_0","global.key_down(\"right\") - global.key_down(\"left\")","(global.key_down(\"right\") - global.key_down(\"left\")) * global.mp_flip",2);
Rep("player_Step_0","global.key_down(\"down\") - global.key_down(\"up\")","(global.key_down(\"down\") - global.key_down(\"up\")) * global.mp_flip * global.mp_side_y",2);
Rx("player_Step_0",@"with \(obj_knight\)\s*\{\s*hurt_knight\(parry_dealt","global.mp_b_hurt(parry_dealt, true);\n        $0",1);
Rx("player_Step_0",@"with \(obj_knight\)\s*\{\s*hurt_knight\(damage_dealt","global.mp_b_hurt(damage_dealt, false);\n    $0",1);
// pink wont wait forever
Rep("pink_Step_0","        state = \"question\";","        state = \"question\";\n        mp_full = global.mp_pink_time();\n        mp_left = mp_full;");
Rep("pink_Step_0","    dialogue = \"Do you like me? Mew!\";",@"    dialogue = ""Do you like me? Mew!"";
    mp_left -= min(delta_time / 1000000, 0.05);
    if (mp_left <= 0)
    {
        state = ""no"";
        with (obj_player)
        {
            if (!global.mp_down && !in_vent)
            {
                player_health = max(0, player_health - 1);
                global.killer = ""PINK"";
                damage_cooldown = damage_cooldown_max;
                heart_shake = 1;
                heart_fall = 0.6;
                heart_fall_index = player_health + 1;
                global.damage_flash = 0;
                global.damage_flash_target = 0.65;
                global.damage_flash_timer = 0.25;
                audio_play_sound(snd_heart, 1, false);
            }
        }
        audio_play_sound(snd_DUMBASS, 1, false);
        dialogue = ""WHY WONT YOU ANSWER ME?! DUMBASS!"";
        sprite_index = no_anim;
        image_index = 0;
        image_speed = 1;
        timer = 60;
        exit;
    }");
Rep("pink_Step_0","appear_timer = random_range(10, 25);","appear_timer = random_range(10, 25) * global.mp_pink_wait();");
Rep("pink_Draw_64","if (state == \"question\")\n{","if (state == \"question\")\n{\n    global.mp_pink_bar(id, gui_w, gui_h);");
// the knight hits harder in the modded game
Rx("knight_Step_0",@"knight_health <= \(knight_max_health / 2\)","knight_health <= (knight_max_health * (global.mp_on ? 0.75 : 0.5))",1);
Rep("knight_Step_0","pace = fight_active ? global.by_mode(0.62, 1, 1.35) : 1;","pace = fight_active ? (global.by_mode(0.62, 1, 1.35) * (global.mp_on ? 1.25 : 1)) : 1;");
Rep("knight_Create_0","return ceil(arg0 * global.by_mode(0.65, 1, 1.4));","return ceil(arg0 * global.by_mode(0.65, 1, 1.4) * (global.mp_on ? 1.4 : 1));");
Rep("menu_Step_0","            mp_esc = !mp_esc && !mp_over;","            if (mp_solo && !mp_paused && !mp_over)\n            {\n                mp_pause_ask();\n            }\n            else\n            {\n                mp_esc = !mp_esc && !mp_over;\n            }");
Rep("menu_Other_4","if (room == BOSS && knight_state == 0)","if (room == BOSS && knight_state == 0 && !global.mp_on)");
// everybody runs the same attack on the same target
string K="knight_Step_0";
{ var t=Get(K); int a=t.IndexOf("    case UnknownEnum.Value_7:\n"), b=t.IndexOf("    case UnknownEnum.Value_17:\n"); if(a<0||b<a) throw new Exception("knight states"); string Kr(string z)=>System.Text.RegularExpressions.Regex.Replace(z,@"\b(random_range|irandom|random|choose)\(",m=>m.Groups[1].Value switch{"random_range"=>"kr_range(","irandom"=>"kr_irandom(","random"=>"kr_random(",_=>"kr_choose("});
  src[K]=t.Substring(0,a)+Kr(t.Substring(a,b-a))+t.Substring(b);
  var c=Get("knight_Create_0"); int d=c.IndexOf("add_portal = function"); src["knight_Create_0"]=R("knight_random.gml")+c.Substring(0,d)+Kr(c.Substring(d)); }
Rep(K,"dash_x1 + kr_range(-2, 2)","dash_x1 + random_range(-2, 2)"); Rep(K,"dash_y1 + kr_range(-2, 2)","dash_y1 + random_range(-2, 2)");
Rep(K,"void_x + kr_range(-1.5, 1.5)","void_x + random_range(-1.5, 1.5)"); Rep(K,"void_y + kr_range(-1.5, 1.5)","void_y + random_range(-1.5, 1.5)");
Rx(K,@"instance_find\(obj_player, 0\)","global.mp_kt()",20);
Rep(K,"if (instance_exists(obj_player) && dt > 0)","var _kt = global.mp_kt();\nif (_kt != -4 && dt > 0)");
Rep(K,"point_distance(run_x, run_y, obj_player.x, obj_player.y)","point_distance(run_x, run_y, _kt.x, _kt.y)"); Rep(K,"point_direction(run_x, run_y, obj_player.x, obj_player.y)","point_direction(run_x, run_y, _kt.x, _kt.y)");
Rep(K,"run_x = obj_player.x;","run_x = _kt.x;"); Rep(K,"run_y = obj_player.y;","run_y = _kt.y;");
string cams=@"camera_get_view_(x|y|width|height)\((view_camera\[1\]|cam|star_cam)\)";
Rx(K,cams,"global.mp_v$1($2)",8); Rx("sword_Step_0",cams,"global.mp_v$1($2)",6); Rx("star_Step_0",cams,"global.mp_v$1($2)",1); Rx("bullet_Step_0",cams,"global.mp_v$1($2)",6);
Rep("sword_Step_0","obj_knight.lead(obj_player, 0.4) : obj_player","obj_knight.lead(global.mp_kt(), 0.4) : global.mp_kt()");
Rep("sword_Step_0","image_angle = point_direction(x, y, obj_player.x, obj_player.y);","var _kt = global.mp_kt();\n        image_angle = point_direction(x, y, _kt.x, _kt.y);");
Rx(K,@"if \((attack_timer >= )(\(\(enraged \? 0\.3 : 0\.55\) \+ global\.by_mode\(0\.25, 0, -0\.15\)\)) && p != -4\)","if (global.mp_k_ready($1($2 * (global.mp_on ? 0.3 : 1))) && p != -4)",1);
Rep(K,"var chosen_attack = pick_attack();","var chosen_attack = global.mp_k_pick(id);\n            p = global.mp_kt();");
Rx(K,@"with \(void_player\)\s*\{\s*move_walls\(lengthdir_x\(void_pull, void_to\), lengthdir_y\(void_pull, void_to\)\);\s*\}","with (obj_player)\n                {\n                    var _vd = point_direction(x, y, other.void_x, other.void_y);\n                    if (!global.mp_down)\n                    {\n                        move_walls(lengthdir_x(void_pull, _vd), lengthdir_y(void_pull, _vd));\n                    }\n                }",1);
Rx(K,@"if \(move_timer > 0\.7 && void_far < 40\)\s*\{\s*void_player\.pending_hit","if (move_timer > 0.7 && point_distance(obj_player.x, obj_player.y, void_x, void_y) < 40)\n            {\n                obj_player.pending_hit",1);
Rx(K,@"point_distance\(slam_x, slam_y, slam_player\.x, slam_player\.y\) < 46\)\s*\{\s*slam_player\.pending_hit","point_distance(slam_x, slam_y, obj_player.x, obj_player.y) < 46)\n                {\n                    obj_player.pending_hit",1);
Rep(K," max_health = 4;"," max_health = global.mp_boss_hp();");
Rep(K,"        if (defeat_timer >= 4.3 && !rank_on)","        if (global.mp_on && defeat_timer >= 4.3)\n        {\n            global.mp_boss_over();\n            exit;\n        }\n        if (defeat_timer >= 4.3 && !rank_on)");
Rep("knight_Create_0","if (!fight_active)","if (!fight_active || global.mp_down)");
Rep("knight_Create_0","knight_health = max(0, knight_health - arg0);","global.mp_k_hurt(id, arg0, arg1);");
// walking, bodies, darkness
Rep("player_Draw_0","    global.skin_draw(x, y - (is_dashing ? 0 : (abs(sin(walk)) * 3)), image_xscale, image_yscale, lean, skin_tint, image_alpha);","    if (is_dashing || !global.mp_walk_me(id, skin_tint))\n    {\n        global.skin_draw(x, y - (is_dashing ? 0 : (abs(sin(walk)) * 3)), image_xscale, image_yscale, lean, skin_tint, image_alpha);\n    }");
Pre("player_Draw_0","global.mp_bodies();");
Rx("npcs_Draw_0",@"\ndraw_sprite_ext\(sprite_index, image_index, x \+ shake_x","\nif (walk_amount < 0.3 || !global.mp_walk_npc(id, x + shake_x, y - hop))\ndraw_sprite_ext(sprite_index, image_index, x + shake_x",1);
src["vents_Draw_73"]="global.mp_dark();\n"+Get("vents_Draw_73");
// the painter: same screen, but the picture part can also show the whole body
string mc=new DecompileContext(gctx, Data.Code.ByName(N("menu_Create_0")), Data.ToolInfo.DecompilerSettings).DecompileToString().Replace("\r","");
string cd; { int a=mc.IndexOf("\ncustom_draw = function"); int b=mc.IndexOf("\n};\n",a)+4; cd=mc.Substring(a,b-a); int c=cd.IndexOf("    draw_sprite_part_ext(spr_skin_shade"); int e=cd.IndexOf("\n",cd.IndexOf("    draw_sprite_part_ext(spr_skin_lines"))+1; cd=cd.Replace("i < 18","i < 19").Replace("% 18][1]","% 19][1]").Substring(0,c)+"    mp_panel(_x1, _y1, _slide + _jx, _jy);\n"+cd.Substring(e); }

// ---- pictures: 4 card sides, crewmate layers, hats ----
var heart=Data.Sprites.ByName("spr_heart"); var tg=Data.TextureGroupInfo.First(t=>t.Name.Content=="default");
UndertaleEmbeddedTexture AddPage(MagickImage pg){ var t=new UndertaleEmbeddedTexture(){ Name=new UndertaleString("Texture "+Data.EmbeddedTextures.Count) }; t.TextureData.Image=GMImage.FromMagickImage(pg).ConvertToBz2Qoi(new MemoryStream()); Data.EmbeddedTextures.Add(t); tg.TexturePages.Add(new UndertaleResourceById<UndertaleEmbeddedTexture, UndertaleChunkTXTR>(t)); t.TextureInfo=tg; return t; }
void AddSpr(string name,int w,int h,int ox,int oy,UndertaleEmbeddedTexture t,List<(int x,int y)> at){
  var sp=new UndertaleSprite(){ Name=Data.Strings.MakeString(name), Width=(uint)w, Height=(uint)h, MarginRight=w-1, MarginBottom=h-1, OriginX=ox, OriginY=oy, IsSpecialType=true, SVersion=heart.SVersion, GMS2PlaybackSpeed=heart.GMS2PlaybackSpeed, GMS2PlaybackSpeedType=heart.GMS2PlaybackSpeedType, SepMasks=heart.SepMasks };
  foreach(var q in at){ var it=new UndertaleTexturePageItem(){ Name=new UndertaleString("PageItem "+Data.TexturePageItems.Count), SourceX=(ushort)q.x, SourceY=(ushort)q.y, SourceWidth=(ushort)w, SourceHeight=(ushort)h, TargetWidth=(ushort)w, TargetHeight=(ushort)h, BoundingWidth=(ushort)w, BoundingHeight=(ushort)h, TexturePage=t }; Data.TexturePageItems.Add(it); sp.Textures.Add(new UndertaleSprite.TextureEntry(){Texture=it}); }
  Data.Sprites.Add(sp); tg.Sprites.Add(new UndertaleResourceById<UndertaleSprite, UndertaleChunkSPRT>(sp)); }
var page=new MagickImage(MagickColors.Transparent,2048,1024); string[] pics={"card_back.png","card_front.png","evil_back.png","evil_front.png"}; var cardAt=new List<(int x,int y)>();
MagickImage cut=null;
for(int i=0;i<4;i++){
  using var im=new MagickImage(Path.Combine(dir,pics[i]));
  // flatten, then cut away only the black that is outside the drawn border
  im.BackgroundColor=MagickColors.Black; im.Alpha(AlphaOption.Remove); im.BorderColor=MagickColors.Black; im.Border(2);
  im.Alpha(AlphaOption.Set); im.ColorFuzz=new Percentage(12); im.FloodFill(MagickColors.Transparent,0,0); im.ColorFuzz=new Percentage(0); im.Shave(2,2); im.ResetPage();
  im.Resize(new MagickGeometry(480,712){IgnoreAspectRatio=true});
  // the red border fades to black further down, so the evil cards borrow the outline of the normal one
  if(i==1) cut=(MagickImage)im.Clone(); if(i>=2){ im.Alpha(AlphaOption.Off); new Drawables().FillColor(MagickColors.Black).Rectangle(0,693,480,712).Draw(im); im.Alpha(AlphaOption.Set); im.Composite(cut,CompositeOperator.CopyAlpha); }
  page.Composite(im,2+i*500,2,CompositeOperator.Copy); cardAt.Add((2+i*500,2));
}
AddSpr("spr_mp_card",480,712,240,356,AddPage(page),cardAt);

// crewmate sheet -> tintable layers. poses: 4 walk frames, then the dead body
const int CS=110; var look=new MagickImage(MagickColors.Transparent,1024,1024); var lookAt=new List<(int x,int y)>(); var visBox=new List<string>(); var bodBox=new List<string>();
using(var sheet=new MagickImage(Path.Combine(dir,"crew_sheet.png"))){
  int SW=(int)sheet.Width; var px=sheet.GetPixels().ToByteArray(PixelMapping.RGB);
  (int x,int y,int w,int h,int bottom)[] poses={(19,169,78,92,259),(129,169,71,88,259),(234,161,73,97,259),(339,172,71,87,259),(255,459,71,66,525)};
  for(int k=0;k<5;k++){ var q=poses[k]; var lay=new byte[5][]; for(int i=0;i<5;i++) lay[i]=new byte[CS*CS*4];
    int ox=CS/2-(q.x+q.w/2), oy=CS/2+47-q.bottom; int vx0=999,vy0=999,vx1=-1,vy1=-1,bx0=999,by0=999,bx1=-1,by1=-1;
    for(int y=q.y;y<q.y+q.h;y++)for(int x=q.x;x<q.x+q.w;x++){ int n=(y*SW+x)*3; int r=px[n],g=px[n+1],bl=px[n+2]; if(r==0x99&&g==0xD9&&bl==0xEA)continue; int cx=x+ox,cy=y+oy; if(cx<0||cy<0||cx>=CS||cy>=CS)continue;
      int L; if(r>200&&g<60&&bl<60)L=1; else if(bl>200&&r<60&&g<60)L=0; else if(g>200&&r<60&&bl<60)L=2; else if(g>90&&r<60&&bl<60)L=3; else L=4;
      int m=(cy*CS+cx)*4; if(L==4){lay[4][m]=(byte)r;lay[4][m+1]=(byte)g;lay[4][m+2]=(byte)bl;} else {lay[L][m]=lay[L][m+1]=lay[L][m+2]=255;} lay[L][m+3]=255;
      if(L==2||L==3){vx0=Math.Min(vx0,cx);vx1=Math.Max(vx1,cx);vy0=Math.Min(vy0,cy);vy1=Math.Max(vy1,cy);} if(L<2){bx0=Math.Min(bx0,cx);bx1=Math.Max(bx1,cx);by0=Math.Min(by0,cy);by1=Math.Max(by1,cy);} }
    visBox.Add(vx1<0?"[0, 0, 0, 0]":$"[{vx0}, {vy0}, {vx1-vx0+1}, {vy1-vy0+1}]"); bodBox.Add($"[{bx0}, {by0}, {bx1-bx0+1}, {by1-by0+1}]");
    for(int i=0;i<5;i++){ using var f=new MagickImage(); f.ReadPixels(lay[i],new PixelReadSettings(CS,CS,StorageType.Char,PixelMapping.RGBA)); int ax=2+i*(CS+4),ay=2+k*(CS+4); look.Composite(f,ax,ay,CompositeOperator.Copy); lookAt.Add((ax,ay)); }
  }
  // hats: origin is the middle of the brim
  (int x,int y,int w,int h)[] hats={(16,1302,56,44),(110,1299,94,42),(248,1300,67,45),(340,1298,61,43)}; var hatAt=new List<(int x,int y)>();
  for(int k=0;k<4;k++){ var q=hats[k]; var d=new byte[100*60*4]; for(int y=0;y<q.h;y++)for(int x=0;x<q.w;x++){ int n=((q.y+y)*SW+q.x+x)*3; if(px[n]==0x99&&px[n+1]==0xD9&&px[n+2]==0xEA)continue; int m=((56-q.h+y)*100+50-q.w/2+x)*4; d[m]=px[n];d[m+1]=px[n+1];d[m+2]=px[n+2];d[m+3]=255; }
    using var f=new MagickImage(); f.ReadPixels(d,new PixelReadSettings(100,60,StorageType.Char,PixelMapping.RGBA)); int ax=600+(k%2)*104,ay=2+(k/2)*64; look.Composite(f,ax,ay,CompositeOperator.Copy); hatAt.Add((ax,ay)); }
  var lp=AddPage(look); AddSpr("spr_mp_look",CS,CS,CS/2,CS/2,lp,lookAt); AddSpr("spr_mp_hat",100,60,50,56,lp,hatAt);
}
if(test){ page.Write("work/cards_preview.png",MagickFormat.Png32); look.Write("work/look_preview.png",MagickFormat.Png32); }

// ---- version 5 pictures ----
MagickImage Trim(string f,int border=0){ var im=new MagickImage(Path.Combine(dir,f)); im.Trim(); im.ResetPage(); return im; }
{ var pg=new MagickImage(MagickColors.Transparent,2048,2048); var at=new List<(int x,int y)>();
  string[] sp={"special_round.png","special_flowerys.png","special_chill.png"};
  for(int i=0;i<3;i++){ using var im=new MagickImage(Path.Combine(dir,sp[i])); if(im.Width!=1135||im.Height!=370) throw new Exception("size "+sp[i]); im.Alpha(AlphaOption.Set); pg.Composite(im,2,2+i*374,CompositeOperator.Copy); at.Add((2,2+i*374)); }
  using var ev=Trim("evil_scary.png"); using var hu=Trim("husk.png"); 
  // soft light behind the arms so black on black is still readable
  using var glow=new MagickImage(MagickColors.Transparent,ev.Width+16,ev.Height+16); glow.Composite(ev,8,8,CompositeOperator.Over); using var sil=(MagickImage)glow.Clone(); sil.Colorize(new MagickColor("#C81414"),new Percentage(100)); sil.Morphology(new MorphologySettings(){ Method=MorphologyMethod.Dilate, Kernel=Kernel.Disk, KernelArguments="3" }); sil.Composite(glow,0,0,CompositeOperator.Over);
  var one=new[]{("spr_mp_evil",sil,1145,2),("spr_mp_husk",hu,1145,300)};
  var made=new List<(string,int,int,int,int)>();
  foreach(var q in one){ pg.Composite(q.Item2,q.Item3,q.Item4,CompositeOperator.Copy); made.Add((q.Item1,(int)q.Item2.Width,(int)q.Item2.Height,q.Item3,q.Item4)); Console.WriteLine(q.Item1+" "+q.Item2.Width+"x"+q.Item2.Height); }
  var tp=AddPage(pg); AddSpr("spr_mp_special",1135,370,567,185,tp,at);
  foreach(var m in made) AddSpr(m.Item1,m.Item2,m.Item3,m.Item2/2,m.Item3/2,tp,new List<(int x,int y)>{(m.Item4,m.Item5)});
  // foe card: same background as the others, with the husk as the shadow
  using var tw2=new TextureWorker(); using var card=new MagickImage(tw2.GetTextureFor(Data.Sprites.ByName("spr_anewfoe1").Textures[0].Texture,"a",true));
  new Drawables().FillColor(MagickColors.White).Ellipse(945,355,205,232,0,360).Draw(card);
  using var sh=(MagickImage)hu.Clone(); sh.Colorize(MagickColors.Black,new Percentage(100)); sh.Resize(new MagickGeometry(400,410)); card.Composite(sh,945-(int)sh.Width/2,350-(int)sh.Height/2,CompositeOperator.Over);
  var cp=new MagickImage(MagickColors.Transparent,2048,1024); { string ob=Path.Combine(dir,"banner_husk.png"); if(File.Exists(ob)){ using var hb=new MagickImage(ob); hb.Resize(new MagickGeometry(1280,720){IgnoreAspectRatio=true}); card.Composite(hb,0,0,CompositeOperator.Copy); } } cp.Composite(card,2,2,CompositeOperator.Copy); if(test) card.Write("work/huskcard.png",MagickFormat.Png32);
  // a piece of the husk's arm, mirrored so it repeats without seams, for the "..?" crewmate
  { using var pa=new MagickImage(Path.Combine(dir,"husk.png")); pa.Crop(new MagickGeometry(405,217,46,46)); pa.ResetPage(); pa.Alpha(AlphaOption.Off); pa.Modulate(new Percentage(210),new Percentage(125),new Percentage(100)); pa.Resize(new MagickGeometry(128,128){IgnoreAspectRatio=true});
    var htp=new MagickImage(MagickColors.Transparent,256,256); for(int i=0;i<4;i++){ using var hc2=(MagickImage)pa.Clone(); if(i%2==1) hc2.Flop(); if(i>1) hc2.Flip(); htp.Composite(hc2,(i%2)*128,(i/2)*128,CompositeOperator.Copy); }
    if(test) htp.Write("work/husktex.png",MagickFormat.Png32); AddSpr("spr_mp_husktex",256,256,0,0,AddPage(htp),new List<(int x,int y)>{(0,0)}); }
  AddSpr("spr_mp_huskcard",1280,720,0,0,AddPage(cp),new List<(int x,int y)>{(2,2)});
  // cards for the new foes. "banner_x.png" from the player wins, until then a shadow
  { using var bt=new TextureWorker(); using var blank=new MagickImage(bt.GetTextureFor(Data.Sprites.ByName("spr_anewfoe1").Textures[0].Texture,"b",true));
    new Drawables().FillColor(MagickColors.White).Ellipse(940,352,238,250,0,360).Draw(blank); if(test) blank.Write("work/banner_blank.png",MagickFormat.Png32);
    using var fem=new MagickImage(bt.GetTextureFor(Data.Sprites.ByName("spr_femmesoule").Textures[0].Texture,"c",true)); fem.Trim(); fem.ResetPage(); fem.Colorize(MagickColors.Black,new Percentage(100)); fem.Resize(new MagickGeometry(400,410));
    using var sim=new MagickImage(MagickColors.Transparent,400,400); new Drawables().FillColor(MagickColors.Black).Ellipse(200,200,195,195,0,360).FillColor(MagickColors.White).Rectangle(190,0,210,400).Rectangle(0,190,400,210).FillColor(MagickColors.Black).Ellipse(200,200,80,80,0,360).FillColor(MagickColors.White).Ellipse(172,190,14,14,0,360).Ellipse(228,190,14,14,0,360).Draw(sim);
    using var qt=new MagickImage(MagickColors.Transparent,400,400); new Drawables().FillColor(MagickColors.Black).RoundRectangle(30,30,370,370,60,60).FillColor(MagickColors.White).RoundRectangle(60,50,340,320,40,40).FillColor(MagickColors.Black).RoundRectangle(180,95,220,225,10,10).Ellipse(200,265,24,24,0,360).Draw(qt);
    var bpg=new MagickImage(MagickColors.Transparent,4096,2048); var spot=new[]{(2,2),(1290,2),(2,730)}; var bn=new[]{"femme","simon","qte"}; var bi=new[]{fem,sim,qt};
    for(int i=0;i<3;i++){ string own=Path.Combine(dir,"banner_"+bn[i]+".png"); using var card2=File.Exists(own)?new MagickImage(own):(MagickImage)blank.Clone(); if(File.Exists(own)){ if(card2.Width!=1280||card2.Height!=720) card2.Resize(new MagickGeometry(1280,720){IgnoreAspectRatio=true}); } else card2.Composite(bi[i],940-(int)bi[i].Width/2,352-(int)bi[i].Height/2,CompositeOperator.Over); bpg.Composite(card2,spot[i].Item1,spot[i].Item2,CompositeOperator.Copy); }
    using var i1=(MagickImage)sim.Clone(); i1.Resize(new MagickGeometry(200,200)); using var i2=(MagickImage)qt.Clone(); i2.Resize(new MagickGeometry(200,200)); foreach(var im2 in new[]{i1,i2}){ var wh=new MagickImage(MagickColors.White,200,200); wh.Composite(im2,0,0,CompositeOperator.Over); bpg.Composite(wh,im2==i1?1290:1500,730,CompositeOperator.Copy); }
    { string oq=Path.Combine(dir,"banner_qte.png"); if(File.Exists(oq)){ using var q1=new MagickImage(oq); q1.Resize(new MagickGeometry(1280,720){IgnoreAspectRatio=true}); q1.Crop(new MagickGeometry(711,168,390,390)); q1.ResetPage(); q1.Threshold(new Percentage(40)); q1.Resize(new MagickGeometry(200,200)); bpg.Composite(q1,1500,730,CompositeOperator.Copy); } }
    var btx=AddPage(bpg); for(int i=0;i<3;i++) AddSpr("spr_mp_"+bn[i]+"card",1280,720,0,0,btx,new List<(int x,int y)>{spot[i]});
    AddSpr("spr_mp_simon",200,200,100,100,btx,new List<(int x,int y)>{(1290,730)}); AddSpr("spr_mp_qte",200,200,100,100,btx,new List<(int x,int y)>{(1500,730)}); }
  // king dice, his cards and the casino
  { // king dice frame by frame. the pages are finished palette pngs, so they stay small
    void Anim(string set){ var pgs=new Dictionary<int,UndertaleEmbeddedTexture>();
      foreach(var line in File.ReadAllLines(Path.Combine(dir,"kda_"+set+".txt"))){ var q=line.Trim().Split((char)32); int W=int.Parse(q[1]),H=int.Parse(q[2]); bool big=W>500; bool pop=q[0]=="pop";
        var sp=new UndertaleSprite(){ Name=Data.Strings.MakeString("spr_kd_"+q[0]), Width=(uint)W, Height=(uint)H, MarginRight=W-1, MarginBottom=H-1, OriginX=big?781*W/1561:(pop?51:120), OriginY=big?615*W/1561:(pop?198:246), IsSpecialType=true, SVersion=heart.SVersion, GMS2PlaybackSpeed=heart.GMS2PlaybackSpeed, GMS2PlaybackSpeedType=heart.GMS2PlaybackSpeedType, SepMasks=heart.SepMasks };
        for(int i=3;i<q.Length;i++){ var v=Array.ConvertAll(q[i].Split((char)44),int.Parse);
          if(!pgs.ContainsKey(v[0])){ var t=new UndertaleEmbeddedTexture(){ Name=new UndertaleString("Texture "+Data.EmbeddedTextures.Count) }; t.TextureData.Image=GMImage.FromPng(File.ReadAllBytes(Path.Combine(dir,"kda_"+set+v[0]+".png")),true); Data.EmbeddedTextures.Add(t); tg.TexturePages.Add(new UndertaleResourceById<UndertaleEmbeddedTexture, UndertaleChunkTXTR>(t)); t.TextureInfo=tg; pgs[v[0]]=t; }
          var it=new UndertaleTexturePageItem(){ Name=new UndertaleString("PageItem "+Data.TexturePageItems.Count), SourceX=(ushort)v[1], SourceY=(ushort)v[2], SourceWidth=(ushort)v[3], SourceHeight=(ushort)v[4], TargetX=(ushort)v[5], TargetY=(ushort)v[6], TargetWidth=(ushort)v[3], TargetHeight=(ushort)v[4], BoundingWidth=(ushort)W, BoundingHeight=(ushort)H, TexturePage=pgs[v[0]] };
          Data.TexturePageItems.Add(it); sp.Textures.Add(new UndertaleSprite.TextureEntry(){Texture=it}); }
        Data.Sprites.Add(sp); tg.Sprites.Add(new UndertaleResourceById<UndertaleSprite, UndertaleChunkSPRT>(sp)); } }
    Anim("a"); Anim("c"); Anim("d"); Anim("e"); Anim("f");
    var c=new MagickImage(MagickColors.Transparent,2048,1024); using var kn=new MagickImage(Path.Combine(dir,"knockout.png")); c.Composite(kn,1210,2,CompositeOperator.Copy);
    using var ca=new MagickImage(Path.Combine(dir,"casino.png")); c.Composite(ca,2,2,CompositeOperator.Copy);
    using var ma=new MagickImage(Path.Combine(dir,"mario.png")); c.Composite(ma,2,740,CompositeOperator.Copy); var ms=new List<(int x,int y)>(); for(int i=0;i<29;i++) ms.Add((2+i*24,740));
    using var ti=new MagickImage(Path.Combine(dir,"tiles.png")); c.Composite(ti,2,780,CompositeOperator.Copy); var ts=new List<(int x,int y)>(); for(int i=0;i<4;i++) ts.Add((2+i*16,780));
    using var de=new MagickImage(Path.Combine(dir,"deco.png")); c.Composite(de,2,800,CompositeOperator.Copy); var ds=new List<(int x,int y)>(); for(int i=0;i<3;i++) ds.Add((2+i*80,800));
    using var ha=new MagickImage(Path.Combine(dir,"hand.png")); c.Composite(ha,2,850,CompositeOperator.Copy);
    var cp2=AddPage(c); AddSpr("spr_mp_casino",1200,720,0,0,cp2,new List<(int x,int y)>{(2,2)}); AddSpr("spr_mp_ko",637,358,318,160,cp2,new List<(int x,int y)>{(1210,2)}); AddSpr("spr_mp_mario",24,32,12,32,cp2,ms); AddSpr("spr_mp_tiles",16,16,0,0,cp2,ts); AddSpr("spr_mp_deco",80,40,0,0,cp2,ds);
    AddSpr("spr_mp_hand",204,114,22,68,cp2,new List<(int x,int y)>{(2,850)}); }
  // the full map, 2.5 times the old size. 3 vents are only in this game, so they get a copy of the lab's cover
  using var mi=new MagickImage(Path.Combine(dir,"mira_full.png")); mi.Alpha(AlphaOption.Set);
  { using var gr=(MagickImage)mi.Clone(); gr.Crop(new MagickGeometry(2359,1554,55,41)); gr.ResetPage(); using var mk2=new MagickImage(MagickColors.Black,55,41); new Drawables().FillColor(MagickColors.White).RoundRectangle(0,0,54,40,9,9).Draw(mk2); mk2.Alpha(AlphaOption.Off); gr.Composite(mk2,CompositeOperator.CopyAlpha);
    foreach(var v in new[]{(869,190),(885,790),(780,765)}) mi.Composite(gr,(int)(v.Item1*3.4617)-27,(int)(v.Item2*3.4617)-20,CompositeOperator.Over); }
  mi.Resize(new MagickGeometry(4090,3321){IgnoreAspectRatio=true});
  { var mpg=new MagickImage(MagickColors.Transparent,4096,4096); mpg.Composite(mi,2,2,CompositeOperator.Copy); var mtx=AddPage(mpg); var msp=new UndertaleSprite(){ Name=Data.Strings.MakeString("spr_mp_mira"), Width=5908, Height=3321, MarginRight=5907, MarginBottom=3320, IsSpecialType=true, SVersion=heart.SVersion, GMS2PlaybackSpeed=heart.GMS2PlaybackSpeed, GMS2PlaybackSpeedType=heart.GMS2PlaybackSpeedType, SepMasks=heart.SepMasks };
    var mit=new UndertaleTexturePageItem(){ Name=new UndertaleString("PageItem "+Data.TexturePageItems.Count), SourceX=2, SourceY=2, SourceWidth=4090, SourceHeight=3321, TargetX=909, TargetY=0, TargetWidth=4090, TargetHeight=3321, BoundingWidth=5908, BoundingHeight=3321, TexturePage=mtx }; Data.TexturePageItems.Add(mit); msp.Textures.Add(new UndertaleSprite.TextureEntry(){Texture=mit}); Data.Sprites.Add(msp); tg.Sprites.Add(new UndertaleResourceById<UndertaleSprite, UndertaleChunkSPRT>(msp)); }
}
{ using var lg=new MagickImage(Path.Combine(dir,"logo.png")); var lpg=new MagickImage(MagickColors.Transparent,1024,512); lpg.Composite(lg,2,2,CompositeOperator.Copy); AddSpr("spr_mp_logo",688,470,344,235,AddPage(lpg),new List<(int x,int y)>{(2,2)}); }
foreach(var sn in new[]{"snd_decon","snd_rb_swing","snd_rb_stun","snd_evilscary","snd_husk","snd_kd_intro","snd_kd_death","snd_kd_go1","snd_kd_go2","snd_kd_go3","snd_kd_laugh1","snd_kd_laugh2","snd_kd_laugh3","snd_kd_laugh4","snd_m_jump","snd_m_stomp","snd_m_bump","snd_m_hurt","snd_m_grow","snd_m_fire","snd_m_dead","snd_cd_ins","snd_cd_alarm","snd_cd_harp","snd_cd_harpget","snd_cd_violin","snd_cd_violinget","snd_cd_lv1","snd_cd_lv2","snd_cd_lv3","snd_cd_lv4","snd_cd_impact","snd_cd_chase","snd_op_spawn","snd_op_tick","snd_op_ok","snd_op_fail","snd_es_stall","snd_es_strum","snd_df_open","snd_df_warp","snd_kd_hm","snd_kd_ha","snd_kd_eat"}) { var hs=new UndertaleEmbeddedAudio(){ Data=File.ReadAllBytes(Path.Combine(dir,sn+".ogg")) }; Data.EmbeddedAudio.Add(hs); var like=Data.Sounds.ByName("snd_huh");
  Data.Sounds.Add(new UndertaleSound(){ Name=Data.Strings.MakeString(sn), Type=Data.Strings.MakeString(".ogg"), File=Data.Strings.MakeString(sn+".ogg"), Flags=UndertaleSound.AudioEntryFlags.IsCompressed|UndertaleSound.AudioEntryFlags.Regular, Volume=0.8f, Pitch=like.Pitch, Effects=0, AudioFile=hs, AudioID=Data.EmbeddedAudio.Count-1, AudioGroup=like.AudioGroup, GroupID=like.GroupID }); }

// ---- polus, minimaps, chat and the multiplayer tab picture ----
{ using var po=new MagickImage(Path.Combine(dir,"polus_full.png")); var pp=new MagickImage(MagickColors.Transparent,4096,2048); pp.Composite(po,2,2,CompositeOperator.Copy); var pt=AddPage(pp); AddSpr("spr_mp_polus",2880,1992,0,0,pt,new List<(int x,int y)>{(2,2)});
  using var ar=new MagickImage(Path.Combine(dir,"page17.png")); var ap=new MagickImage(MagickColors.Transparent,2048,2048); ap.Composite(ar,0,0,CompositeOperator.Copy); var at=AddPage(ap);
  void One(string n,int w,int h,int ox,int oy,int x,int y)=>AddSpr(n,w,h,ox,oy,at,new List<(int x,int y)>{(x,y)});
  One("spr_mp_mm0",1000,572,0,0,2,2); One("spr_mp_mm1",1000,723,0,0,1006,2); One("spr_mp_mm2",1000,691,0,0,2,730);
  One("spr_mp_tablet",856,581,0,0,1006,730); One("spr_mp_panel",700,496,0,0,2,1430); One("spr_mp_say",552,62,0,0,2,1935); One("spr_mp_input",606,54,0,0,560,1935);
  One("spr_mp_send",40,40,20,20,1715,1845); One("spr_mp_bubble",55,59,27,29,1760,1845); One("spr_mp_x",65,65,32,32,1822,1845); One("spr_mp_mapicon",65,65,32,32,1892,1845);
  One("spr_mp_disc",495,495,247,247,710,1430); One("spr_mp_discring",501,501,250,250,1210,1430); One("spr_mp_orange",178,206,89,206,1715,1430); One("spr_mp_green",184,191,92,191,1715,1640);
  AddSpr("spr_mp_head",55,46,27,23,at,new List<(int x,int y)>{(1180,1935),(1240,1935),(1300,1935),(1360,1935)}); }

// ---- ron, cadence and the tripmine screen ----
{ using var f3=new MagickImage(Path.Combine(dir,"foes3.png")); using var ss=new MagickImage(Path.Combine(dir,"subspace.png")); var np=new MagickImage(MagickColors.Transparent,4096,2048); np.Composite(f3,0,0,CompositeOperator.Copy); np.Composite(ss,1290,1210,CompositeOperator.Copy); using var mn=new MagickImage(Path.Combine(dir,"mine.png")); np.Composite(mn,1980,1210,CompositeOperator.Copy);
  using var bt3=new TextureWorker(); using var bl3=new MagickImage(bt3.GetTextureFor(Data.Sprites.ByName("spr_anewfoe1").Textures[0].Texture,"b3",true)); new Drawables().FillColor(MagickColors.White).Ellipse(940,352,238,250,0,360).Draw(bl3);
  using var cl3=(MagickImage)f3.Clone(); cl3.Crop(new MagickGeometry(0,0,200,200)); cl3.ResetPage(); cl3.Colorize(MagickColors.Black,new Percentage(100)); cl3.Resize(new MagickGeometry(430,430)); bl3.Composite(cl3,940-(int)cl3.Width/2,352-(int)cl3.Height/2,CompositeOperator.Over);
  var bs=new[]{("ron",2404,2),("cadence",2404,726)}; foreach(var b3 in bs){ string own=Path.Combine(dir,"banner_"+b3.Item1+".png"); using var c3=File.Exists(own)?new MagickImage(own):(MagickImage)bl3.Clone(); if(c3.Width!=1280||c3.Height!=720) c3.Resize(new MagickGeometry(1280,720){IgnoreAspectRatio=true}); np.Composite(c3,b3.Item2,b3.Item3,CompositeOperator.Copy); }
  var nt=AddPage(np); foreach(var b3 in bs) AddSpr("spr_mp_"+b3.Item1+"card",1280,720,0,0,nt,new List<(int x,int y)>{(b3.Item2,b3.Item3)});
  List<(int x,int y)> Fr(int n,int y){ var l=new List<(int x,int y)>(); for(int i=0;i<n;i++) l.Add(((i%12)*200,y+(i/12)*200)); return l; }
  AddSpr("spr_mp_cadence",200,200,100,95,nt,Fr(12,0)); AddSpr("spr_mp_cadmad",200,200,100,100,nt,Fr(24,200)); AddSpr("spr_mp_cadopen",200,200,100,118,nt,Fr(10,600));
  AddSpr("spr_mp_instr",128,128,64,64,nt,new List<(int x,int y)>{(0,800),(130,800)}); AddSpr("spr_mp_ron",200,200,100,100,nt,new List<(int x,int y)>{(260,800),(470,800)}); AddSpr("spr_mp_ronmad",256,256,128,128,nt,new List<(int x,int y)>{(680,800)});
  AddSpr("spr_mp_subspace",683,384,341,192,nt,new List<(int x,int y)>{(1290,1210)}); AddSpr("spr_mp_mine",160,160,80,80,nt,new List<(int x,int y)>{(1980,1210)}); }
Rep("skeld_fx_Create_0","[obj_ball, 7895160, 40]];","[obj_ball, 7895160, 40], [obj_mp_ron, 1034495, 80], [obj_mp_cadence, 11831440, 150]];");
// ---- operator and the pictures of the meeting ----
{ using var p20=new MagickImage(Path.Combine(dir,"page20.png")); var m20=new MagickImage(MagickColors.Transparent,2048,2048); m20.Composite(p20,0,0,CompositeOperator.Copy); var t20=AddPage(m20);
  void P2(string n,int w,int h,int ox,int oy,params (int x,int y)[] at2)=>AddSpr(n,w,h,ox,oy,t20,at2.ToList());
  { var cl=new List<(int x,int y)>(); for(int e=0;e<4;e++) for(int k=0;k<3;k++) cl.Add((1300+e*92,800+k*68)); AddSpr("spr_mp_chain",88,64,0,32,t20,cl); }
  P2("spr_mp_emback",943,433,471,216,(2,2)); P2("spr_mp_operator",265,512,132,256,(950,2),(1220,2),(1490,2),(1760,2)); P2("spr_mp_operatorcard",1280,720,0,0,(2,520));
  P2("spr_mp_vvoted",36,35,18,17,(1290,520)); P2("spr_mp_vdead",66,60,33,30,(1340,520)); P2("spr_mp_vhorn",70,62,35,31,(1420,520)); P2("spr_mp_vskipped",66,41,33,20,(1500,520));
  P2("spr_mp_vno",50,50,25,25,(1580,520)); P2("spr_mp_vyes",51,50,25,25,(1650,520)); P2("spr_mp_vskip",110,25,55,12,(1720,520));
  P2("spr_mp_embody",265,202,8,8,(2,1636),(271,1636),(540,1636),(809,1636)); P2("spr_mp_emhand",129,77,8,8,(1090,1636),(1223,1636),(1356,1636));
  { var rl=new List<(int x,int y)>(); for(int k=0;k<54;k++) rl.Add((2+(k%40)*51,1842+(k/40)*68)); AddSpr("spr_mp_rain",49,66,7,33,t20,rl); } P2("spr_mp_emtable",448,161,0,0,(2,1450)); P2("spr_mp_emword",372,177,186,88,(460,1450)); }
// evil scary in pieces, and what king dice says
{ using var e1=new MagickImage(Path.Combine(dir,"es_parts.png")); var e2=new MagickImage(MagickColors.Transparent,1024,256); e2.Composite(e1,0,0,CompositeOperator.Copy); var esp=AddPage(e2);
  AddSpr("spr_es_ball",154,153,77,77,esp,new List<(int x,int y)>{(2,2)});
  AddSpr("spr_es_eyes",68,18,33,12,esp,new List<(int x,int y)>{(159,2)});
  AddSpr("spr_es_mouth",56,30,29,16,esp,new List<(int x,int y)>{(230,2)});
  AddSpr("spr_es_left",151,116,144,82,esp,new List<(int x,int y)>{(289,2),(443,2)});
  AddSpr("spr_es_right",198,126,101,76,esp,new List<(int x,int y)>{(597,2),(798,2)});
  using var w1=new MagickImage(Path.Combine(dir,"kd_words.png")); var w2=new MagickImage(MagickColors.Transparent,2048,1024); w2.Composite(w1,0,0,CompositeOperator.Copy); var wp=AddPage(w2);
  AddSpr("spr_kd_say",1320,72,660,36,wp,new List<(int x,int y)>{(2,2),(2,78),(2,154),(2,230)}); AddSpr("spr_kd_shout",1320,200,660,100,wp,new List<(int x,int y)>{(2,310),(2,514),(2,718)}); }
// everything stands still during a meeting
foreach(var h in new[]{"tinkywinky","flowery","yharon","gerson","hammer","eyeofcthulu","eyeofcthuluMAD","ralsei","tenna","spamton","pink","popups","events","kreekcraft","bear5","baldi","vents","ball","messibro"}) Pre(h+"_Step_0","if (global.mp_halt)\n{\n    exit;\n}");

// ---- polus: the decontamination doors ----
{ using var de=new MagickImage(Path.Combine(dir,"decon.png")); var dp=new MagickImage(MagickColors.Transparent,1024,512); dp.Composite(de,0,0,CompositeOperator.Copy); var dt2=AddPage(dp);
  var hs=new List<(int x,int y)>(); var vs=new List<(int x,int y)>(); for(int i=0;i<8;i++){ hs.Add((2+(i%7)*132,2+(i/7)*98)); vs.Add((2+40*i,204)); }
  AddSpr("spr_mp_doorh",128,95,0,0,dt2,hs); AddSpr("spr_mp_doorv",34,196,0,0,dt2,vs); AddSpr("spr_mp_smoke",91,75,45,37,dt2,new List<(int x,int y)>{(400,204)}); }
Rep("npcs_Step_0","if (!place_meeting(x + (move_x * move_speed), y, obj_collider))","if (!place_meeting(x + (move_x * move_speed), y, obj_collider) && !global.mp_door_hit(bbox_left + (move_x * move_speed), bbox_top, bbox_right + (move_x * move_speed), bbox_bottom))");
Rep("npcs_Step_0","if (!place_meeting(x, y + (move_y * move_speed), obj_collider))","if (!place_meeting(x, y + (move_y * move_speed), obj_collider) && !global.mp_door_hit(bbox_left, bbox_top + (move_y * move_speed), bbox_right, bbox_bottom + (move_y * move_speed)))");
src["skeld_fx_Draw_73"]="global.mp_door_dark(true);\n"+Get("skeld_fx_Draw_73")+"\nglobal.mp_door_dark(false);\n";

// ---- characters, their powers and spectating ----
{ using var cs=new MagickImage(Path.Combine(dir,"chars.png")); var cg=new MagickImage(MagickColors.Transparent,1024,1024); cg.Composite(cs,0,0,CompositeOperator.Copy); var ct=AddPage(cg);
  List<(int x,int y)> Row(int n,int step,int y){ var l=new List<(int x,int y)>(); for(int i=0;i<n;i++) l.Add((2+i*step,y)); return l; }
  AddSpr("spr_mp_luigi",16,32,8,32,ct,Row(16,20,2)); AddSpr("spr_mp_susie",26,46,13,46,ct,Row(16,30,40)); AddSpr("spr_mp_susiecast",82,77,38,76,ct,Row(9,86,90)); AddSpr("spr_mp_buster",43,62,21,31,ct,Row(7,47,172)); AddSpr("spr_mp_sans",25,32,12,32,ct,Row(18,29,240));
  AddSpr("spr_mp_ring",150,150,75,75,ct,new List<(int x,int y)>{(400,300)}); AddSpr("spr_mp_frame",378,534,189,267,ct,new List<(int x,int y)>{(2,300)}); AddSpr("spr_mp_haunt",134,70,67,35,ct,new List<(int x,int y)>{(400,460),(540,460)}); AddSpr("spr_mp_star",16,16,8,8,ct,new List<(int x,int y)>{(400,560)});
  AddSpr("spr_mp_susieaxe",103,71,43,67,ct,new List<(int x,int y)>{(400,600),(510,600),(620,600),(730,600)}); AddSpr("spr_mp_susiehold",82,62,35,58,ct,new List<(int x,int y)>{(400,690),(490,690),(580,690),(670,690)});
  AddSpr("spr_mp_noob",48,48,24,46,ct,Enumerable.Range(0,12).Select(i=>(400+i*50,760)).ToList()); AddSpr("spr_mp_noobsit",48,42,24,40,ct,Enumerable.Range(0,3).Select(i=>(400+i*50,812)).ToList());
  AddSpr("spr_mp_kartside",200,90,100,90,ct,new List<(int x,int y)>{(2,880)}); AddSpr("spr_mp_kartfront",146,84,73,84,ct,new List<(int x,int y)>{(210,880)}); AddSpr("spr_mp_kartback",144,112,72,112,ct,new List<(int x,int y)>{(362,880)});
  AddSpr("spr_mp_tpbar",25,196,0,0,ct,new List<(int x,int y)>{(700,300),(730,300),(760,300),(790,300)}); AddSpr("spr_mp_tpword",22,44,0,0,ct,new List<(int x,int y)>{(830,300)}); }

// last man standing song
var snd=new UndertaleEmbeddedAudio(){ Data=File.ReadAllBytes(Path.Combine(dir,"mus_lms.ogg")) }; Data.EmbeddedAudio.Add(snd);
var caco=Data.Sounds.ByName("mus_cacophony");
var lms=new UndertaleSound(){ Name=Data.Strings.MakeString("mus_lms"), Type=Data.Strings.MakeString(".ogg"), File=Data.Strings.MakeString("mus_lms.ogg"), Flags=UndertaleSound.AudioEntryFlags.IsCompressed|UndertaleSound.AudioEntryFlags.Regular, Volume=0.9f, Pitch=caco.Pitch, Effects=0, AudioFile=snd, AudioID=Data.EmbeddedAudio.Count-1, AudioGroup=caco.AudioGroup, GroupID=caco.GroupID };
Data.Sounds.Add(lms);
// and one for every character
foreach(var who in new[]{"luigi","susie","sans"}) { var ln="mus_lms_"+who; var la=new UndertaleEmbeddedAudio(){ Data=File.ReadAllBytes(Path.Combine(dir,ln+".ogg")) }; Data.EmbeddedAudio.Add(la);
  Data.Sounds.Add(new UndertaleSound(){ Name=Data.Strings.MakeString(ln), Type=Data.Strings.MakeString(".ogg"), File=Data.Strings.MakeString(ln+".ogg"), Flags=UndertaleSound.AudioEntryFlags.IsCompressed|UndertaleSound.AudioEntryFlags.Regular, Volume=0.9f, Pitch=caco.Pitch, Effects=0, AudioFile=la, AudioID=Data.EmbeddedAudio.Count-1, AudioGroup=caco.AudioGroup, GroupID=caco.GroupID }); }
// the biggest song was stored uncompressed. github takes no file over 100 MB
{ var big=Data.Sounds.ByName("mus_universalcollapse"); big.AudioFile.Data=File.ReadAllBytes(Path.Combine(dir,"web_audio","mus_universalcollapse.ogg")); big.Type=Data.Strings.MakeString(".ogg"); big.File=Data.Strings.MakeString("mus_universalcollapse.ogg"); big.Flags=UndertaleSound.AudioEntryFlags.IsCompressed|UndertaleSound.AudioEntryFlags.Regular; }

// which 4x4 cells of the big crewmate can be painted on
string gen; using(var tw=new TextureWorker()){ IMagickImage<byte> G(string n)=>tw.GetTextureFor(Data.Sprites.ByName(n).Textures[0].Texture,n,true);
  using var b1=G("spr_skin_body"); using var b2=G("spr_skin_shade"); var p1=b1.GetPixels(); var p2=b2.GetPixels(); var sb=new System.Text.StringBuilder();
  for(int j=0;j<98;j++)for(int i=0;i<71;i++){ int hit=0; for(int v=0;v<4;v++)for(int u=0;u<4;u++){ int X=101+i*4+u,Y=47+j*4+v; if(p1.GetPixel(X,Y).ToColor().A>100||p2.GetPixel(X,Y).ToColor().A>100)hit++; } sb.Append(hit>2?'1':'0'); }
  gen="mp_vis = ["+string.Join(", ",visBox)+"];\nmp_bod = ["+string.Join(", ",bodBox)+"];\nmp_body_rows = \""+sb+"\";\n"; Console.WriteLine("vis "+string.Join(" ",visBox)+" bod "+string.Join(" ",bodBox)); }
var o=new UndertaleGameObject(){ Name=Data.Strings.MakeString("obj_mp_remote"), Visible=true };
Data.GameObjects.Add(o);
foreach(var on in new[]{"obj_mp_husk","obj_mp_boss","obj_mp_femme","obj_mp_simon","obj_mp_qte","obj_mp_ron","obj_mp_cadence","obj_mp_operator","obj_mp_fountain","obj_mp_mod0","obj_mp_mod1","obj_mp_mod2","obj_mp_mod3","obj_mp_mod4","obj_mp_mod5","obj_mp_mod6","obj_mp_mod7"}) Data.GameObjects.Add(new UndertaleGameObject(){ Name=Data.Strings.MakeString(on), Visible=true });
foreach(System.Text.RegularExpressions.Match m in System.Text.RegularExpressions.Regex.Matches(R("mp_init.gml")+R("mp_relay.gml")+R("mp_cards.gml")+R("mp_more.gml")+R("mp_extra.gml")+R("mp_side.gml")+R("mp_foes.gml")+R("mp_look.gml")+R("mp_chars.gml")+R("mp_social.gml")+R("mp_plus.gml")+R("mp_new.gml")+R("mp_operator.gml")+R("mp_dark.gml")+R("mp_sans.gml")+R("mp_susie.gml")+R("mp_noob.gml")+R("mp_mods.gml")+R("mp_skip.gml")+R("mp_host.gml")+R("mp_maker.gml"),@"\b(spr|snd|mus|obj)_\w+")) { string n=m.Value; if(Data.Sprites.ByName(n)==null&&Data.Sounds.ByName(n)==null&&Data.GameObjects.ByName(n)==null) throw new Exception("no such thing: "+n+"  have: "+string.Join(" ",Data.Sprites.Where(q=>q?.Name!=null).Select(q=>q.Name.Content).Where(q=>q.StartsWith("spr_")))); }
var g=new CodeImportGroup(Data);
g.QueueReplace("gml_Object_obj_mp_remote_Create_0",R("remote_Create.gml"));
g.QueueReplace("gml_Object_obj_mp_remote_Step_0","if (!global.mp_hold)\n{\n    "+R("remote_Step.gml")+"\n}");
g.QueueReplace("gml_Object_obj_mp_remote_Draw_0",R("remote_Draw.gml"));
g.QueueReplace("gml_Object_obj_mp_husk_Step_0","if (!global.mp_hold && !global.mp_halt)\n{\n    global.mp_husk_step(id);\n}");
g.QueueReplace("gml_Object_obj_mp_husk_Draw_0","global.mp_husk_draw(id);");
g.QueueReplace("gml_Object_obj_mp_femme_Step_0","if (!global.mp_hold && !global.mp_halt)\n{\n    global.mp_femme_step(id);\n}");
g.QueueReplace("gml_Object_obj_mp_simon_Step_0","if (!global.mp_hold && !global.mp_halt)\n{\n    global.mp_simon_step(id);\n}");
g.QueueReplace("gml_Object_obj_mp_qte_Step_0","if (!global.mp_hold && !global.mp_halt)\n{\n    global.mp_qte_step(id);\n}");
foreach(var nf in new[]{"ron","cadence","operator"}){ g.QueueReplace("gml_Object_obj_mp_"+nf+"_Step_0","if (!global.mp_hold && !global.mp_halt)\n{\n    global.mp_"+nf+"_step(id);\n}"); g.QueueReplace("gml_Object_obj_mp_"+nf+"_Draw_0","global.mp_"+nf+"_draw(id);"); }
for(int mi=0;mi<8;mi++){ g.QueueReplace("gml_Object_obj_mp_mod"+mi+"_Step_0","if (!global.mp_hold && !global.mp_halt)\n{\n    global.mp_mod_step(id, "+mi+");\n}"); g.QueueReplace("gml_Object_obj_mp_mod"+mi+"_Draw_0","global.mp_mod_draw(id, "+mi+");"); }
g.QueueReplace("gml_Object_obj_mp_fountain_Draw_0","global.mp_df_draw();");
g.QueueReplace("gml_Object_obj_mp_boss_Draw_0","global.mp_b_floor();");
g.QueueReplace("gml_Object_obj_mp_boss_Draw_73","global.mp_b_draw();");
g.QueueReplace("gml_Object_obj_menu_Other_15",gen+R("mira_data.gml")+R("polus_data.gml")+R("mp_init.gml")+R("mp_relay.gml")+R("mp_cards.gml")+R("mp_more.gml")+R("mp_extra.gml")+R("mp_side.gml")+R("mp_foes.gml")+cd+R("mp_look.gml")+R("mp_chars.gml")+R("mp_social.gml")+R("mp_decon.gml")+R("mp_plus.gml")+R("mp_new.gml")+R("mp_operator.gml")+R("mp_dark.gml")+R("mp_sans.gml")+R("mp_susie.gml")+R("mp_noob.gml")+R("mp_mods.gml")+R("mp_skip.gml")+R("mp_host.gml")+R("mp_maker.gml"));
g.QueueReplace("gml_Object_obj_menu_Other_68","if (variable_instance_exists(id, \"mp_ready\"))\n{\n    mp_async(async_load);\n}");
// browser: the canvas can be any size, but this is always drawn in the size the game started with
Rep("menu_Draw_77","var _spot = application_get_position();","var _spot = application_get_position();\nif (os_type == 24)\n{\n    var _pm = matrix_get(matrix_projection);\n    if (_pm[0] != 0 && _pm[5] != 0)\n    {\n        _spot = [0, 0, abs(2 / _pm[0]), abs(2 / _pm[5])];\n    }\n}");
Rep("menu_Draw_77","gpu_set_tex_filter(true);\ngpu_set_blendenable(false);\ndraw_surface_stretched(application_surface, _spot[0], _spot[1], _w, _h);","if (variable_instance_exists(id, \"mp_ready\") && mp_win_on())\n{\n    mp_win_post(_spot[0], _spot[1], _w, _h);\n    exit;\n}\ngpu_set_tex_filter(true);\ngpu_set_blendenable(false);\ndraw_surface_stretched(application_surface, _spot[0], _spot[1], _w, _h);");
// tinky winky takes 2 hearts, and a second of forcefield when u spawn
Rep("player_Step_0","    if (damage_amount > 0 && global.mp_block())","    if (damage_amount == 1 && pending_hit && global.mp_on && global.mp_big_hit)\n    {\n        // evil scary's charge\n        damage_amount = 2;\n    }\n    global.mp_hit_size = damage_amount;\n    if (damage_amount > 0 && global.mp_block())");
Rep("player_Step_0","pending_hit = false;\nglobal.damage_flash = lerp(","pending_hit = false;\nglobal.mp_big_hit = false;\nglobal.mp_hit_size = 1;\nglobal.damage_flash = lerp(");
Rep("player_Step_0","damage_amount = 3;","damage_amount = 2;\n                tinky_hit = true;");
Rep("player_Step_0","else if (damage_amount == 3)","else if (tinky_hit)");
Rep("player_Step_0","var instant_kill_enemies = [obj_tinkywinky];","var instant_kill_enemies = [obj_tinkywinky];\nvar tinky_hit = false;\nglobal.mp_field = max(0, global.mp_field - dt);");
Rep("player_Step_0","    intro_freeze -= (delta_time / 1000000);","    intro_freeze -= (delta_time / 1000000);\n    if (intro_freeze <= 0)\n    {\n        global.mp_field_go(id, 1);\n    }");
Rep("menu_Create_0","He takes 3 hearts at once, so one touch and its over.","He takes 2 hearts at once, so dont let him touch u twice.");
// the events come one after another, slow at first and a bit faster every round
Rep("events_Create_0","if (in_vent || damage_cooldown > 0)","if ((in_vent && arg0 != \"SOUL\") || damage_cooldown > 0)");
Rep("events_Create_0","first_round = 3;","first_round = 3;\nev_gap = 6;");
Rep("events_Step_0","if (!started)\n{\n    often = 0;\n}","often *= lerp(0.55, 0.85, clamp((obj_amogu_ui.round_number - first_round) / 10, 0, 1));\nev_gap = is_busy() ? 5 : max(0, ev_gap - dt);\nif (!started || ev_gap > 0)\n{\n    often = 0;\n}");
Rep("events_Step_0","else if (hello_time < 0)","if (started && hello_time < 0)");
Rep("events_Step_0","camel_wait -= dt;","camel_wait -= often;");
// the update button looks at the newest github release of the mod instead of the original game
string rel="2.6.1";
string relRepo=test ? "UnderminersTeam/UndertaleModTool" : "rohcharrot/among-huss-multiplayer";
if (test) rel="0.0.1";
Rep("menu_Create_0","\"https://gamejolt.com/site-api/web/discover/games/overview/1134532\"","\"https://api.github.com/repos/"+relRepo+"/releases/latest\"");
Rep("menu_Create_0","\"https://gamejolt.com/games/AmongHuss/1134532\"","\"https://github.com/"+relRepo+"/releases/latest\"");
Rep("menu_Create_0","\"NEW UPDATE IS OUT! PRESS U TO GET IT\"","((os_type == 1) ? \"NEW UPDATE! CLOSE THE GAME AND OPEN Play.command\" : ((os_type == 6) ? \"NEW UPDATE! CLOSE THE GAME AND OPEN Play.sh\" : \"NEW UPDATE! CLOSE THE GAME AND OPEN Play.bat\"))");
Rep("menu_Create_0","return 24 + update_half();","return display_get_gui_width() - 24 - update_half();");
Rep("menu_Create_0","update_y = 32;","update_y = 74;");
src["menu_Other_62"]=@"if (ds_map_find_value(async_load, ""id"") != update_ask || ds_map_find_value(async_load, ""status"") != 0)
{
    exit;
}
try
{
    var _tag = string(json_parse(ds_map_find_value(async_load, ""result"")).tag_name);
    if (newer_version(_tag, """+rel+@"""))
    {
        update_new = _tag;
    }
}
catch (_problem)
{
}
";
// linux + browser: the web version is always the newest, and the discord dll only exists on windows
Rep("menu_Create_0","update_ask = http_get(update_link);","update_ask = (os_type == 24) ? -1 : http_get(update_link);");
Rep("discord_Create_0","discord_ok = false;\ntry","discord_ok = false;\nif (os_type != 0)\n{\n    exit;\n}\ntry");
// no KNIGHT FIGHT in the menu. the knight still comes after round 15
Rep("menu_Create_0","\"PLAY\", \"KNIGHT FIGHT\", \"INFO\"","\"PLAY\", \"INFO\"");
Rep("menu_Other_4","knight_state = 1;","knight_state = 2;");
Rep("menu_Create_0","knight_state = 1;","knight_state = 2;");
Rx("menu_Create_0",@"(knight_state = clamp\(floor\(ini_read_real\(""record"", ""knight"".*\n)","$1if (knight_state == 1)\n{\n    knight_state = 2;\n}\n",1);
// gooby has to be somewhere u can walk to on the map u are on now, with enough time to get there
Rep("kreekcraft_Step_0","global.amogu_positions[irandom(array_length(global.amogu_positions) - 1)]","global.mp_gooby_spot()");
Rep("kreekcraft_Step_0","timer -= (dt * global.by_mode(0.65, 1, 1.4));","timer -= ((dt * global.by_mode(0.65, 1, 1.4)) / global.mp_gooby_time());");
// she is in the mod already
Rep("menu_Create_0","\"choose the right cup darling~\", \"coming in the official release\"","\"Watch the cup with the amogu while they switch around. The wrong one costs u a heart.\", \"click the right cup or press 1, 2 or 3\"");
// max fps, in the video settings
Rep("menu_Create_0","\"FLASHES\", \"SHOW FPS\", \"BACK\"]","\"FLASHES\", \"MAX FPS\", \"SHOW FPS\", \"BACK\"]");
Rep("menu_Create_0","return @@array_get@@([72, 54, 42, 96], settings_tab);","return @@array_get@@([72, 48, 42, 96], settings_tab);");
Rep("menu_Create_0","        case \"SHOW FPS\":\n            show_fps = !show_fps;","        case \"MAX FPS\":\n            mp_cap_next(1);\n            break;\n        case \"SHOW FPS\":\n            show_fps = !show_fps;");
Rep("menu_Create_0","    ini_write_real(\"video\", \"fps\", show_fps);","    ini_write_real(\"video\", \"fps\", show_fps);\n    ini_write_real(\"video\", \"maxfps\", global.mp_cap);");
Rep("menu_Create_0","show_fps = ini_read_real(\"video\", \"fps\", 0) > 0;","show_fps = ini_read_real(\"video\", \"fps\", 0) > 0;\nmp_caps = [60, 75, 90, 120, 144, 165, 240, 999];\nmp_cap_at = -9999;\nmp_cap_next = function(arg0)\n{\n    if ((current_time - mp_cap_at) < 150)\n    {\n        exit;\n    }\n    mp_cap_at = current_time;\n    var _n = array_length(mp_caps);\n    var _at = max(0, array_get_index(mp_caps, global.mp_cap));\n    global.mp_cap_set(mp_caps[(_at + arg0 + _n) % _n]);\n    save_settings();\n};\nvar _cap = floor(ini_read_real(\"video\", \"maxfps\", 60));\nglobal.mp_cap = array_contains(mp_caps, _cap) ? _cap : 60;");
Rep("menu_Step_0","        else if (item == \"FULLSCREEN\" || item == \"POTATO PC\"","        else if (item == \"MAX FPS\")\n        {\n            mp_cap_next(go_right ? 1 : -1);\n            blip(snd_menuclick, 1.2);\n        }\n        else if (item == \"FULLSCREEN\" || item == \"POTATO PC\"");
Rep("menu_Draw_64","                case \"SHOW FPS\":\n","                case \"MAX FPS\":\n                    menu_text(set_x, button_y, (global.mp_cap > 900) ? \"NO LIMIT\" : string(global.mp_cap), set_size, gold);\n                    set_hint = \"ur screen does \" + string(display_get_frequency());\n                    break;\n                case \"SHOW FPS\":\n");
src["menu_Create_0"]+="\nglobal.mp_speed(60);\n";
// ==== version 10: characters, ghosts, spectating ====
Rep("player_Draw_0","global.skin_draw(","global.mp_body_draw(id, ",3);
Rep("player_Create_0","wall_at = function(arg0, arg1)\n{","wall_at = function(arg0, arg1)\n{\n    if (global.mp_down && room == Skeld && !global.mp_arena)\n    {\n        return false;\n    }\n    if (global.mp_door_hit(arg0 - 7, arg1 + 1, arg0 + 7, arg1 + 11))\n    {\n        return true;\n    }");
Rep("player_Step_0","if (place_meeting(x, y, instant_kill_enemies[i]))","if (global.mp_touch(id, instant_kill_enemies[i]))");
Rep("player_Step_0","if (charging && touches(other.x, other.y))","if (charging && !global.mp_stunned(id) && touches(other.x, other.y))",2);
Rep("player_Step_0","        with (obj_yharon)\n        {\n            if (state == \"dash\" && place_meeting(x, y, other))\n            {\n                charge_hit","        with (obj_yharon)\n        {\n            if (state == \"dash\" && !global.mp_stunned(id) && place_meeting(x, y, other))\n            {\n                charge_hit");
Rep("pink_Step_0","if (!global.mp_down && !in_vent)","if (!global.mp_down && !in_vent && !global.mp_block())");
Pre("flowery_Step_0","if (global.mp_stunned(id))\n{\n    exit;\n}");
Rep("amogu_ui_Step_0","hud_show = lerp(hud_show, hud_wanted, 0.12);","if (global.mp_hide_hud())\n{\n    hud_wanted = 0;\n}\nhud_show = lerp(hud_show, hud_wanted, 0.12);");
Rep("amogu_ui_Draw_64","    if (global.amogu_combo > 1)\n    {","    if (global.amogu_combo > 1)\n    {\n        hud_y -= global.mp_ab_lift;");
// ==== controller ====
Rep("player_Step_0","var move_length = point_distance(0, 0, move_x, move_y);","if (global.mp_lx != 0 || global.mp_ly != 0)\n{\n    move_x = global.mp_lx * global.mp_flip;\n    move_y = global.mp_ly * global.mp_flip * global.mp_side_y;\n}\nvar move_length = point_distance(0, 0, move_x, move_y);");
Rep("player_Step_0","    if (dash_input_x != 0 || dash_input_y != 0)","    if (global.mp_lx != 0 || global.mp_ly != 0)\n    {\n        dash_input_x = global.mp_lx * global.mp_flip;\n        dash_input_y = global.mp_ly * global.mp_flip * global.mp_side_y;\n    }\n    if (dash_input_x != 0 || dash_input_y != 0)");
Rep("menu_Create_0","global.key_text = function(arg0)\n{","global.key_text = function(arg0)\n{\n    if (global.mp_pad_on && !((mode == \"main\" || mode == \"pause\") && page == \"settings\"))\n    {\n        return global.mp_pad_name(arg0);\n    }");
Rep("menu_Create_0","global.move_text = function()\n{","global.move_text = function()\n{\n    if (global.mp_pad_on)\n    {\n        return \"STICK\";\n    }");
Rep("menu_Draw_64","    draw_set_alpha(0.55);\n    slab(controls_x -","    if (global.mp_phone)\n    {\n        controls_text = \"\";\n    }\n    draw_set_alpha(0.55);\n    slab(controls_x -");
Rep("menu_Draw_64","menu_text(controls_x, gh - 26, controls_text, 20","menu_text(controls_x, gh - 26, global.mp_hint(controls_text), 20");
Rep("menu_Create_0","\"A/D: COLOR   MOUSE: DRAW   RIGHT CLICK: ERASE   Z: UNDO   ESC: BACK\"","global.mp_hint(\"A/D: COLOR   MOUSE: DRAW   RIGHT CLICK: ERASE   Z: UNDO   ESC: BACK\")");
Rep("menu_Create_0","\"WASD: LOOK AROUND   Q/E: TABS   ENTER: \" + ((info_tab == 5) ? \"PLAY OR PAUSE\" : \"POKE\") + \"   ESC: BACK\"","global.mp_hint(\"WASD: LOOK AROUND   Q/E: TABS   ENTER: \" + ((info_tab == 5) ? \"PLAY OR PAUSE\" : \"POKE\") + \"   ESC: BACK\")");
Rep("knight_Draw_64","\"press space\"","global.mp_hint(\"press space\")");
Rep("amogu_ui_Step_0","    help_keys[3].key = global.key_text(\"vent\");","    help_keys[3].key = global.key_text(\"vent\");\n    help_keys[4].key = global.mp_pad_on ? \"START\" : \"ESC\";");
// the MULTIPLAYER tab has its own color and picture
Rep("menu_Create_0","themes = [14776340, 2953948, 688865, 13118845, 7905295, 9193195];","themes = [14776340, 2953948, 688865, 13118845, 7905295, 9193195, 3713864];");
Rep("menu_Draw_64","    if (theme == 0)\n    {\n        sound_ring(art_x, gh * 0.39, 255, 0, accent);","    if (theme == 6)\n    {\n        mp_tab_art(art_x, art_y, hop, arrive);\n    }\n    else if (theme == 0)\n    {\n        sound_ring(art_x, gh * 0.39, 255, 0, accent);");
Rep("menu_Draw_64","\"read this pls\", \"get that drip\"]","\"read this pls\", \"get that drip\", \"bring friends\"]");
Rep("menu_Draw_64","[1235, 1215, 1215, 1190, 1195, 1225]","[1235, 1215, 1215, 1190, 1195, 1225, 1215]");
Rep("menu_Draw_64","[640, 655, 135, 118, 636, 118]","[640, 655, 135, 118, 636, 118, 128]");
Rep("menu_Draw_64","[1125, 1120, 1200, 1135, 1085, 1105]","[1125, 1120, 1200, 1135, 1085, 1105, 1150]");
Rep("menu_Draw_64","[575, 560, 330, 235, 520, 232]","[575, 560, 330, 235, 520, 232, 222]");
Rep("menu_Draw_64","    mp_hud(gw, gh);\n}","    mp_hud(gw, gh);\n}\nif (variable_instance_exists(id, \"mp_ready\"))\n{\n    mp_mm_draw(gw, gh);\n}");
Rep("menu_Draw_64","    toast_draw(gw, gh);\n}","    toast_draw(gw, gh);\n}\nglobal.mp_pad_draw(gw, gh);");
Rep("player_Step_0","* global.cheat_speed * sticky;","* global.cheat_speed * sticky * global.mp_slow_me;",2);
// newer cards
Rep("amogu_Step_0","global.amogu_combo_time = 1.6;","global.amogu_combo_time = global.mp_combo_long;");
Rep("amogu_ui_Draw_64","global.amogu_combo_time / 1.6","global.amogu_combo_time / global.mp_combo_long");
Rep("hammer_Step_0","close_call();","close_call();\n                global.mp_su_hammer();");
Rep("player_Step_0","if (taunt_cooldown > 0)\n{","global.mp_kt_step(id, dt);\nif (taunt_cooldown > 0)\n{");
Rep("player_Step_0","if (is_dashing)\n{\n    dash_timer -= dt;","if (global.mp_kart_on(id))\n{\n    exit;\n}\nif (is_dashing)\n{\n    dash_timer -= dt;");
Rep("vents_Step_0","p.taunt_timer > 0 || p.player_health <= 0","p.taunt_timer > 0 || global.mp_kt_busy || p.player_health <= 0");
src["player_Draw_0"]="global.mp_seat(id, true);\n"+Get("player_Draw_0")+"\nglobal.mp_seat(id, false);\n";
Rep("player_Step_0","        parry_flash = 1;","        parry_flash = 1;\n        global.mp_parried();");
Rep("vents_Step_0","p.in_vent = true;","p.in_vent = true;\n            global.mp_toll();");
Rep("events_Step_0","often *= lerp(","often *= global.mp_often * lerp(");
src["player_Draw_64"]=Get("player_Draw_64").Replace("draw_sprite_ext(spr_heart,","global.mp_heart_draw(spr_heart,");
// reflections and speed trails of the other characters
Rep("skeld_fx_Draw_0","global.skin_draw(x, mirror_y,","global.mp_body_mirror(id, x, mirror_y,");
Rep("afterimage_Draw_0","if (sprite_index == spr_crewmate)","if (global.mp_trail(id))\n{\n}\nelse if (sprite_index == spr_crewmate)");
// ---- mods ----
src["menu_Other_62"]="if (variable_instance_exists(id, \"mp_ready\"))\n{\n    mp_md_async(async_load);\n}\n"+src["menu_Other_62"];
var origSrc=new HashSet<string>(src.Keys);
// on an in-between frame nothing thinks, it only gets drawn
foreach(var cn in Data.Code.Where(c=>c!=null && c.ParentEntry==null).Select(c=>c.Name.Content).ToList()) {
    // our own objects are in here too by now, still empty, and they already check mp_hold themselves
    if(!cn.StartsWith("gml_Object_obj_") || cn.StartsWith("gml_Object_obj_mp_")) continue;
    string k=cn.Substring(15); string t0=Get(k); bool was=origSrc.Contains(k);
    bool step=System.Text.RegularExpressions.Regex.IsMatch(k,@"_Step_[012]$") && !k.StartsWith("menu_Step_");
    if(step) src[k]="if (global.mp_hold)\n{\n    exit;\n}\n"+t0;
    else if(!was && T(t0)==t0) src.Remove(k);
}
foreach(var on in new[]{"spamton_Mouse_53","popups_Step_0","pink_Step_0"}) src[on]=Get(on).Replace("global.click_used) <= 8","global.click_used) <= 24").Replace("global.click_used) > 8","global.click_used) > 24");
src["menu_Draw_64"]=Get("menu_Draw_64").Replace("delta_time","global.mp_ddt");
// the mod has to be set up before the first frame gets drawn, even when that is an in-between frame
src["menu_Step_1"]="if (!variable_instance_exists(id, \"mp_ready\"))\n{\n    event_user(5);\n}\nif (global.mp_gate())\n{\n    exit;\n}\nif (global.mp_vmp[1])\n{\n    with (obj_spamton)\n    {\n        event_perform(ev_mouse, ev_global_left_press);\n    }\n}\n"+Get("menu_Step_1");
// the menu thinks 60 times a second too, or every typed letter and pressed key counts again on the in-between frames
src["menu_Step_0"]="if (global.mp_hold)\n{\n    exit;\n}\nmp_md_tick();\n"+Get("menu_Step_0");
src["menu_Step_2"]="if (global.mp_gate_end())\n{\n    exit;\n}\n"+Get("menu_Step_2");
g.QueueReplace("gml_Object_obj_menu_Draw_76","global.mp_shift();");
g.QueueReplace("gml_Object_obj_menu_Draw_75",(test ? "if (variable_instance_exists(id, \"tlog\") && array_length(global.mp_shifted) > 0 && !global.intro_active)\n{\n    if (!variable_instance_exists(id, \"tsm\"))\n    {\n        tsm = 0;\n    }\n    if (tsm < 14)\n    {\n        tsm++;\n        var _q = global.mp_shifted[0];\n        tlog(\"SMOOTH n=\" + string(array_length(global.mp_shifted)) + \" \" + object_get_name(_q[0].object_index) + \" real=\" + string(_q[1]) + \",\" + string(_q[2]) + \" drawn=\" + string(_q[0].x) + \",\" + string(_q[0].y) + \" cam=\" + string(camera_get_view_x(global.game_camera)));\n    }\n}\n" : "")+"global.mp_put_back();");
foreach(var kv in src) g.QueueReplace(N(kv.Key),(kv.Key=="menu_Create_0" ? File.ReadAllText(Path.Combine(dir,"pad.gml")).Replace("\r","")+"\n"+File.ReadAllText(Path.Combine(dir,"fps_create.gml")).Replace("\r","")+"\n" : "")+T(kv.Value));
g.Import();
Console.WriteLine("MOD OK "+src.Count+" patched");
