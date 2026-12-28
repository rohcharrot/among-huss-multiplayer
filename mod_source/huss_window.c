// huss_window.dll: draws the foes on the desktop while the game is in a small window.
// it only moves the games own window and shows one see-through layer. it never reads the screen.
#include <windows.h>
#define API __declspec(dllexport) double __cdecl
static HWND game, over; static HDC mem; static HBITMAP bmp, oldbmp; static DWORD *px;
static int ow, oh, ox, oy; static WINDOWPLACEMENT was; static int saved;
static BOOL CALLBACK look(HWND h, LPARAM p){
    DWORD pid; GetWindowThreadProcessId(h,&pid);
    if(pid==GetCurrentProcessId() && h!=over && IsWindowVisible(h) && !GetWindow(h,GW_OWNER)){
        RECT r; GetWindowRect(h,&r); if(r.right-r.left>200){ game=h; return FALSE; } }
    return TRUE; }
static int find(void){ if(!game||!IsWindow(game)){ game=0; EnumWindows(look,0); } return game!=0; }
static void drop(void){ if(mem){ SelectObject(mem,oldbmp); DeleteObject(bmp); DeleteDC(mem); mem=0; px=0; } }
static int mon(RECT*r){ MONITORINFO m; if(!find()) return 0; m.cbSize=sizeof m; if(!GetMonitorInfoW(MonitorFromWindow(game,MONITOR_DEFAULTTONEAREST),&m)) return 0; *r=m.rcMonitor; return 1; }
// 0-3: the screen the game is on, 4-7: where the inside of the window is
API hw_get(double what){ RECT r; POINT p={0,0}; int w=(int)what;
    if(w<4){ if(!mon(&r)) return 0; return w==0?r.left:w==1?r.top:w==2?r.right-r.left:r.bottom-r.top; }
    if(!find()) return 0; GetClientRect(game,&r); ClientToScreen(game,&p);
    return w==4?p.x:w==5?p.y:w==6?r.right:r.bottom; }
API hw_start(void){ if(!find()) return 0; was.length=sizeof was; saved=GetWindowPlacement(game,&was); if(IsZoomed(game)) ShowWindow(game,SW_RESTORE); return saved; }
API hw_move(double x,double y,double w,double h){ RECT r; if(!find()) return 0;
    r.left=(int)x; r.top=(int)y; r.right=r.left+(int)w; r.bottom=r.top+(int)h;
    AdjustWindowRectEx(&r,(DWORD)GetWindowLongPtrW(game,GWL_STYLE),FALSE,(DWORD)GetWindowLongPtrW(game,GWL_EXSTYLE));
    return SetWindowPos(game,0,r.left,r.top,r.right-r.left,r.bottom-r.top,SWP_NOZORDER|SWP_NOACTIVATE); }
API hw_hide(void){ if(over) ShowWindow(over,SW_HIDE); return 1; }
API hw_end(void){ if(over){ DestroyWindow(over); over=0; } drop(); if(saved&&find()) SetWindowPlacement(game,&was); saved=0; return 1; }
API hw_layer(double x,double y,double w,double h){
    ox=(int)x; oy=(int)y;
    if(!over){ WNDCLASSW c; ZeroMemory(&c,sizeof c); c.lpfnWndProc=DefWindowProcW; c.hInstance=GetModuleHandleW(0); c.lpszClassName=L"huss_window"; RegisterClassW(&c);
        over=CreateWindowExW(WS_EX_LAYERED|WS_EX_TRANSPARENT|WS_EX_TOPMOST|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE,L"huss_window",L"",WS_POPUP,ox,oy,(int)w,(int)h,0,0,c.hInstance,0); if(!over) return 0; }
    if(!mem||ow!=(int)w||oh!=(int)h){ BITMAPINFO b; drop(); ow=(int)w; oh=(int)h; if(ow<1||oh<1||ow>8192||oh>8192) return 0;
        ZeroMemory(&b,sizeof b); b.bmiHeader.biSize=sizeof b.bmiHeader; b.bmiHeader.biWidth=ow; b.bmiHeader.biHeight=-oh; b.bmiHeader.biPlanes=1; b.bmiHeader.biBitCount=32;
        mem=CreateCompatibleDC(0); bmp=CreateDIBSection(mem,&b,DIB_RGB_COLORS,(void**)&px,0,0); if(!bmp){ DeleteDC(mem); mem=0; return 0; } oldbmp=(HBITMAP)SelectObject(mem,bmp); }
    return 1; }
// the picture comes from the game as r,g,b,a and has to be ow*oh big
API hw_show(const unsigned char*s){ int i,n=ow*oh; POINT at,zero={0,0}; SIZE sz; BLENDFUNCTION bf={AC_SRC_OVER,0,255,AC_SRC_ALPHA}; double ok;
    if(!over||!px||!s) return 0; at.x=ox; at.y=oy; sz.cx=ow; sz.cy=oh;
    for(i=0;i<n;i++){ DWORD c=((const DWORD*)s)[i]; if(!c){ px[i]=0; continue; }
        { DWORD r=c&255,g=(c>>8)&255,b=(c>>16)&255,a=c>>24; if(r>a)a=r; if(g>a)a=g; if(b>a)a=b; px[i]=(a<<24)|(r<<16)|(g<<8)|b; } }
    ok=UpdateLayeredWindow(over,0,&at,&sz,mem,&zero,0,&bf,ULW_ALPHA);
    if(!IsWindowVisible(over)) ShowWindow(over,SW_SHOWNOACTIVATE);
    return ok; }
