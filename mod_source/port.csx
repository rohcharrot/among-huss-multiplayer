// linux + browser copy of the finished game: no discord add-on (its dll is windows only and crashes the browser engine)
using System; using System.Linq; using System.Collections.Generic; using UndertaleModLib.Models;
var g=new UndertaleModLib.Compiler.CodeImportGroup(Data);
int n=0; foreach(var c in Data.Code) { var s=c.Name.Content; if(c.ParentEntry==null && (s.StartsWith("gml_Object_obj_discord_")||s.StartsWith("gml_Object_objNekoPresenceDemo_"))){ g.QueueReplace(c,"exit;"); n++; } }
g.Import();
Data.Extensions.Clear();
foreach(var c in Data.Code) if(c.ParentEntry==null) foreach(var i in c.Instructions) if(i.ValueFunction!=null && i.ValueFunction.Name.Content.StartsWith("np_")) throw new Exception("port: "+c.Name.Content+" still uses discord");
for(int k=Data.Functions.Count-1;k>=0;k--) if(Data.Functions[k].Name.Content.StartsWith("np_")) { Data.Functions.RemoveAt(k); n+=100; }
if(n<5) throw new Exception("port: discord code not found");
Console.WriteLine("PORT ok "+n);
