// needs MP_MOD_DIR (for web_audio)
// linux + browser copy of the finished game: no discord add-on (its dll is windows only and crashes the browser engine)
using System; using System.Linq; using System.Collections.Generic; using UndertaleModLib.Models;
var g=new UndertaleModLib.Compiler.CodeImportGroup(Data);
int n=0; foreach(var c in Data.Code) { var s=c.Name.Content; if(c.ParentEntry==null && (s.StartsWith("gml_Object_obj_discord_")||s.StartsWith("gml_Object_objNekoPresenceDemo_"))){ g.QueueReplace(c,"exit;"); n++; } }
g.Import();
Data.Extensions.Clear();
foreach(var c in Data.Code) if(c.ParentEntry==null) foreach(var i in c.Instructions) if(i.ValueFunction!=null && i.ValueFunction.Name.Content.StartsWith("np_")) throw new Exception("port: "+c.Name.Content+" still uses discord");
for(int k=Data.Functions.Count-1;k>=0;k--) if(Data.Functions[k].Name.Content.StartsWith("np_")) { Data.Functions.RemoveAt(k); n+=100; }
if(n<5) throw new Exception("port: discord code not found");
// the big sounds are plain wav in the original. ogg makes the download less than half the size
int snds=0; var ogg=System.IO.Path.Combine(Environment.GetEnvironmentVariable("MP_MOD_DIR"),"web_audio");
foreach(var s in Data.Sounds) if(s!=null && s.AudioFile!=null) {
  var f=System.IO.Path.Combine(ogg,s.Name.Content+".ogg"); if(!System.IO.File.Exists(f)) continue;
  s.AudioFile.Data=System.IO.File.ReadAllBytes(f); s.Type=Data.Strings.MakeString(".ogg"); s.File=Data.Strings.MakeString(s.Name.Content+".ogg");
  s.Flags=UndertaleSound.AudioEntryFlags.IsCompressed|UndertaleSound.AudioEntryFlags.Regular; snds++;
}
if(snds!=System.IO.Directory.GetFiles(ogg,"*.ogg").Length) throw new Exception("port: sounds missing");
Console.WriteLine("PORT ok "+n+" sounds "+snds);
