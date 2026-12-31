// only the browser copy: king dice's pages are 67 MB of graphics memory each. consoles and phones dont have that much,
// so his pictures are smaller here and the engine stretches them back when it draws
using System; using System.IO; using System.Linq; using System.Collections.Generic; using ImageMagick; using UndertaleModLib.Models; using UndertaleModLib.Util;
double K=0.5; var pages=new HashSet<UndertaleEmbeddedTexture>();
foreach(var s in Data.Sprites) if(s!=null && s.Name.Content.StartsWith("spr_kd_")) foreach(var t in s.Textures) if(t?.Texture?.TexturePage is UndertaleEmbeddedTexture e && e.TextureData.Image.Width==4096 && e.TextureData.Image.Height==4096) pages.Add(e);
if(pages.Count<6) throw new Exception("web: king dice pages not found");
foreach(var s in Data.Sprites) if(s!=null && !s.Name.Content.StartsWith("spr_kd_")) foreach(var t in s.Textures) if(t?.Texture!=null && pages.Contains(t.Texture.TexturePage)) throw new Exception("web: "+s.Name.Content+" is on a king dice page");
int items=0; foreach(var pg in pages){
  using var old=pg.TextureData.Image.GetMagickImage(); int N=2048; using var nw=new MagickImage(MagickColors.Transparent,(uint)N,(uint)N);
  foreach(var it in Data.TexturePageItems) if(it!=null && it.TexturePage==pg){
    int x=(int)Math.Ceiling(it.SourceX*K),y=(int)Math.Ceiling(it.SourceY*K),w=Math.Max(1,(int)Math.Floor(it.SourceWidth*K)-1),h=Math.Max(1,(int)Math.Floor(it.SourceHeight*K)-1);
    using var c=(MagickImage)old.Clone(); c.Crop(new MagickGeometry(it.SourceX,it.SourceY,it.SourceWidth,it.SourceHeight)); c.ResetPage(); c.FilterType=FilterType.Triangle; c.Resize(new MagickGeometry((uint)w,(uint)h){IgnoreAspectRatio=true});
    nw.Composite(c,x,y,CompositeOperator.Copy); it.SourceX=(ushort)x; it.SourceY=(ushort)y; it.SourceWidth=(ushort)w; it.SourceHeight=(ushort)h; items++; }
  pg.TextureData.Image=GMImage.FromMagickImage(nw).ConvertToBz2Qoi(new MemoryStream()); }
Console.WriteLine("WEB ok pages "+pages.Count+" pictures "+items);
