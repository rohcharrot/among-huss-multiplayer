// Among Huss multiplayer mod. usage: set MP_MOD_DIR, then run with UndertaleModCli load data.win -s build.csx -o out.win
using System.IO; using ImageMagick; using ImageMagick.Drawing; using System.Linq; using System.Collections.Generic; using UndertaleModLib.Util; using UndertaleModLib.Compiler; using Underanalyzer.Decompiler;
string dir = Environment.GetEnvironmentVariable("MP_MOD_DIR"); bool test = Environment.GetEnvironmentVariable("MP_TEST")=="1";
string R(string f)=>File.ReadAllText(Path.Combine(dir,f)).Replace("\r","");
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
Rep("menu_Step_0","[0, 1, 4, 5, 2, 3], selected","[0, 0, 1, 4, 5, 2, 3], selected");
Rep("menu_Draw_64","else if (mode == \"custom\")\n{","else if (mode == \"mp\")\n{\n    mp_draw(gw, gh);\n}\nelse if (mode == \"custom\")\n{");
Rep("menu_Draw_64","mode != \"custom\" &&","mode != \"custom\" && mode != \"mp\" &&");
Rep("menu_Draw_64","(selected == 1 && knight_state < 2)","(selected == 2 && knight_state < 2)");
Rep("menu_Draw_64","if (mode == \"credits\")\n{","if (global.mp_on)\n{\n    mp_hud(gw, gh);\n}\nif (mode == \"credits\")\n{");

// title: AMONG HUSS / IF IT WAS ACTUALLY GOOD
Rep("menu_Draw_64","var words = [\"AMONG\", \"HUSS\"];","var words = [\"AMONG\", \"HUSS\", \"IF IT WAS ACTUALLY GOOD\"];\n        while (array_length(letter_kick) < 40)\n        {\n            array_push(letter_kick, 0);\n        }");
Rep("menu_Draw_64","var sizes = [104, 196];","var sizes = [96, 176, 42];");
Rep("menu_Draw_64","var rows = [gh * 0.115, gh * 0.285];","var rows = [gh * 0.095, gh * 0.245, gh * 0.375];");
Rep("menu_Draw_64","for (var w = 0; w < 2; w++)","for (var w = 0; w < 3; w++)");
Rep("menu_Draw_64","clamp((intro_time - 0.73 - (number * 0.07)) / 0.14, 0, 1)","clamp((intro_time - 0.73 - ((w == 2) ? (0.63 + ((number - 9) * 0.011)) : (number * 0.07))) / 0.14, 0, 1)");
Rep("menu_Draw_64","(sin((menu_time * 2.4) + (number * 0.55)) * 6)","(sin((menu_time * 2.4) + (number * 0.55)) * ((w == 2) ? 2.5 : 6))");
Rep("menu_Draw_64","var thick = (w == 0) ? 5 : 10;","var thick = (w == 0) ? 5 : ((w == 2) ? 3 : 10);");
Rep("menu_Draw_64","draw_set_color((w == 0) ? #E1E6FF : merge_color(#FF233A, c_white, beat * 0.4));","draw_set_color((w == 0) ? #E1E6FF : ((w == 2) ? #FFD83C : merge_color(#FF233A, c_white, beat * 0.4)));");
Rep("menu_Draw_64","merge_color((w == 0) ? #465082 : #8C0028,","merge_color((w == 0) ? #465082 : ((w == 2) ? #8C5000 : #8C0028),");

Rep("player_Step_0","if (player_health <= 0)\n{","if (player_health <= 0 && !global.mp_fall())\n{");
Rep("amogu_Step_0","!obj_player.in_vent","!obj_player.in_vent && !global.mp_down",2);
Rep("amogu_Step_0","pull < 46","pull < global.mp_magnet");
Rep("amogu_Step_0","(46 - pull)","(global.mp_magnet - pull)");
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

Rep("player_Step_0","    if (global.god_mode && damage_amount > 0)","    if (damage_amount > 0 && global.mp_block())\n    {\n        damage_amount = 0;\n        damage_cooldown = damage_cooldown_max;\n    }\n    if (global.god_mode && damage_amount > 0)");
src["player_Draw_0"]=Get("player_Draw_0")+"\nglobal.mp_player_draw(id);\n";
Rep("events_Create_0","obj_amogu_ui.foe_transition == 0;","obj_amogu_ui.foe_transition == 0 && !global.mp_voting;");
Rep("kreekcraft_Step_0","obj_amogu_ui.foe_transition == 0)","(obj_amogu_ui.foe_transition == 0 && !global.mp_voting))");
Rep("kreekcraft_Alarm_0","obj_amogu_ui.foe_transition > 0)","obj_amogu_ui.foe_transition > 0 || global.mp_voting)");
Rep("tinkywinky_Step_0","current_speed *= global.by_mode(0.65, 1, 1.6);","current_speed *= (global.by_mode(0.65, 1, 1.6) * global.mp_tired);");
string puppet="if (global.mp_client)\n{\n    global.mp_puppet(id);\n    exit;\n}";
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
Rep("amogu_ui_Step_0","            instance_destroy(obj_gooby);\n            instance_destroy(obj_kreekcraft);","            if (!global.mp_on)\n            {\n                instance_destroy(obj_gooby);\n                instance_destroy(obj_kreekcraft);\n            }");
// more than one flowery: keep them from standing in the same spot
Rep("flowery_Step_0","        y = lerp(y, target.y + lengthdir_y(keep_distance, idle_dir), follow_speed);","        y = lerp(y, target.y + lengthdir_y(keep_distance, idle_dir), follow_speed);\n        global.mp_flowery_apart(id);");
// boss: leave the skeld frozen, come back later
Rep("knightcut_Step_0","global.boss_retry = false;\n            room_goto(BOSS);","global.boss_retry = global.mp_on;\n            global.mp_to_boss();\n            room_goto(BOSS);");
Pre("intro_Other_4","if (global.mp_coming_back)\n{\n    exit;\n}");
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
Rx(K,@"if \((attack_timer >= \(\(enraged \? 0\.3 : 0\.55\) \+ global\.by_mode\(0\.25, 0, -0\.15\)\)) && p != -4\)","if (global.mp_k_ready($1) && p != -4)",1);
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
string cd; { int a=mc.IndexOf("\ncustom_draw = function"); int b=mc.IndexOf("\n};\n",a)+4; cd=mc.Substring(a,b-a); int c=cd.IndexOf("    draw_sprite_part_ext(spr_skin_shade"); int e=cd.IndexOf("\n",cd.IndexOf("    draw_sprite_part_ext(spr_skin_lines"))+1; cd=cd.Substring(0,c)+"    mp_panel(_x1, _y1, _slide + _jx, _jy);\n"+cd.Substring(e); }

// ---- pictures: 4 card sides, crewmate layers, hats ----
var heart=Data.Sprites.ByName("spr_heart"); var tg=Data.TextureGroupInfo.First(t=>t.Name.Content=="default");
UndertaleEmbeddedTexture AddPage(MagickImage pg){ var t=new UndertaleEmbeddedTexture(){ Name=new UndertaleString("Texture "+Data.EmbeddedTextures.Count) }; t.TextureData.Image=GMImage.FromMagickImage(pg).ConvertToPng(); Data.EmbeddedTextures.Add(t); tg.TexturePages.Add(new UndertaleResourceById<UndertaleEmbeddedTexture, UndertaleChunkTXTR>(t)); t.TextureInfo=tg; return t; }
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

// last man standing song
var snd=new UndertaleEmbeddedAudio(){ Data=File.ReadAllBytes(Path.Combine(dir,"mus_lms.ogg")) }; Data.EmbeddedAudio.Add(snd);
var caco=Data.Sounds.ByName("mus_cacophony");
var lms=new UndertaleSound(){ Name=Data.Strings.MakeString("mus_lms"), Type=Data.Strings.MakeString(".ogg"), File=Data.Strings.MakeString("mus_lms.ogg"), Flags=UndertaleSound.AudioEntryFlags.IsCompressed|UndertaleSound.AudioEntryFlags.Regular, Volume=0.9f, Pitch=caco.Pitch, Effects=0, AudioFile=snd, AudioID=Data.EmbeddedAudio.Count-1, AudioGroup=caco.AudioGroup, GroupID=caco.GroupID };
Data.Sounds.Add(lms);

// which 4x4 cells of the big crewmate can be painted on
string gen; using(var tw=new TextureWorker()){ IMagickImage<byte> G(string n)=>tw.GetTextureFor(Data.Sprites.ByName(n).Textures[0].Texture,n,true);
  using var b1=G("spr_skin_body"); using var b2=G("spr_skin_shade"); var p1=b1.GetPixels(); var p2=b2.GetPixels(); var sb=new System.Text.StringBuilder();
  for(int j=0;j<98;j++)for(int i=0;i<71;i++){ int hit=0; for(int v=0;v<4;v++)for(int u=0;u<4;u++){ int X=101+i*4+u,Y=47+j*4+v; if(p1.GetPixel(X,Y).ToColor().A>100||p2.GetPixel(X,Y).ToColor().A>100)hit++; } sb.Append(hit>2?'1':'0'); }
  gen="mp_vis = ["+string.Join(", ",visBox)+"];\nmp_bod = ["+string.Join(", ",bodBox)+"];\nmp_body_rows = \""+sb+"\";\n"; Console.WriteLine("vis "+string.Join(" ",visBox)+" bod "+string.Join(" ",bodBox)); }
var o=new UndertaleGameObject(){ Name=Data.Strings.MakeString("obj_mp_remote"), Visible=true };
Data.GameObjects.Add(o);
foreach(System.Text.RegularExpressions.Match m in System.Text.RegularExpressions.Regex.Matches(R("mp_init.gml")+R("mp_cards.gml")+R("mp_more.gml")+R("mp_look.gml"),@"\b(spr|snd|mus|obj)_\w+")) { string n=m.Value; if(Data.Sprites.ByName(n)==null&&Data.Sounds.ByName(n)==null&&Data.GameObjects.ByName(n)==null) throw new Exception("no such thing: "+n+"  have: "+string.Join(" ",Data.Sprites.Where(q=>q?.Name!=null).Select(q=>q.Name.Content).Where(q=>q.StartsWith("spr_")))); }
var g=new CodeImportGroup(Data);
g.QueueReplace("gml_Object_obj_mp_remote_Create_0",R("remote_Create.gml"));
g.QueueReplace("gml_Object_obj_mp_remote_Step_0",R("remote_Step.gml"));
g.QueueReplace("gml_Object_obj_mp_remote_Draw_0",R("remote_Draw.gml"));
g.QueueReplace("gml_Object_obj_menu_Other_15",gen+R("mp_init.gml")+R("mp_cards.gml")+R("mp_more.gml")+cd+R("mp_look.gml"));
g.QueueReplace("gml_Object_obj_menu_Other_68","if (variable_instance_exists(id, \"mp_ready\"))\n{\n    mp_async(async_load);\n}");
foreach(var kv in src) g.QueueReplace(N(kv.Key),kv.Value);
g.Import();
Console.WriteLine("MOD OK "+src.Count+" patched");
