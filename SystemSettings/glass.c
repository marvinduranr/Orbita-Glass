// Local Qt 6 / KF6 bridge for x86-64 Linux. Loaded only for the preview process.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
extern void *_ZN16QCoreApplication4selfE;
extern void bytes_init(void *,const char *,long long) __asm__("_ZN10QByteArrayC1EPKcx");
extern void variant_init(void *,const void *) __asm__("_ZN8QVariantC1ERK10QByteArray");
extern void variant_free(void *) __asm__("_ZN8QVariantD1Ev");
extern bool set_property(void *,const char *,const void *) __asm__("_ZN7QObject11setPropertyEPKcRK8QVariant");
static void title_scheme(void) {
    static void *path[4];
    const char *file=getenv("ORBITA_TITLE_SCHEME");
    if (!file || path[0] || !_ZN16QCoreApplication4selfE) return;
    bytes_init(path,file,-1);
    void *value[8];
    variant_init(value,path);
    set_property(_ZN16QCoreApplication4selfE,"KDE_COLOR_SCHEME_PATH",value);
    variant_free(value);
    unsetenv("ORBITA_TITLE_SCHEME");
}
extern const char _ZN11QMainWindow16staticMetaObjectE;
extern void *cast(const void *,const void *) __asm__("_ZNK11QMetaObject4castEPK7QObject");
extern void attribute(void *,int,bool) __asm__("_ZN7QWidget12setAttributeEN2Qt15WidgetAttributeEb");
extern void *handle(void *) __asm__("_ZNK7QWidget12windowHandleEv");
extern void region_init(void *) __asm__("_ZN7QRegionC1Ev");
extern void region_free(void *) __asm__("_ZN7QRegionD1Ev");
extern void blur(void *,bool,const void *) __asm__("_ZN14KWindowEffects16enableBlurBehindEP7QWindowbRK7QRegion");
typedef struct { int left,top,right,bottom; } Rect;
extern Rect geometry(void *) __asm__("_ZNK7QWindow8geometryEv");
extern int state(void *) __asm__("_ZNK7QWindow11windowStateEv");
extern void add_rect(void *,const Rect *) __asm__("_ZN7QRegionpLERK5QRect");
extern void mask(void *,const void *) __asm__("_ZN7QWidget7setMaskERK7QRegion");
extern void unmask(void *) __asm__("_ZN7QWidget9clearMaskEv");
static const int inset[]={12,9,7,6,5,4,3,2,2,1,1,1,0,0,0,0};
static void corners(void *widget) {
    void *window=handle(widget);
    if (!window) return;
    Rect g=geometry(window);
    int w=g.right-g.left+1,h=g.bottom-g.top+1;
    if (w<32 || h<32) return;
    void *region[8];
    region_init(region);
    if (state(window)&6) {
        unmask(widget);
    } else {
        add_rect(region,&(Rect){0,0,w-1,h-17});
        // Pixel centers along a 16 px circular arc, from bottom to top.
        for(int i=0;i<16;i++){
            int x=inset[i],y=h-1-i;
            add_rect(region,&(Rect){x,y,w-1-x,y});
        }
        mask(widget,region);
    }
    blur(window,true,region);
    region_free(region);
}
void _ZN7QWidget11resizeEventEP12QResizeEvent(void *widget,void *event) {
    void (*resize)(void *,void *)=dlsym(RTLD_NEXT,"_ZN7QWidget11resizeEventEP12QResizeEvent");
    resize(widget,event);
    if(cast(&_ZN11QMainWindow16staticMetaObjectE,widget)) corners(widget);
}
void _ZN7QWidget4showEv(void *widget) {
    void (*show)(void *) = dlsym(RTLD_NEXT,"_ZN7QWidget4showEv");
    bool main_window = cast(&_ZN11QMainWindow16staticMetaObjectE,widget) != NULL;
    if (main_window) {
        attribute(widget,120,true); // WA_TranslucentBackground
        attribute(widget,9,false);
        attribute(widget,93,true); // WA_StyledBackground
    }
    show(widget);
    if (main_window) corners(widget);
}

// Reserve alpha before System Settings creates its native Wayland surface.
void _ZN11QMainWindowC2EP7QWidget6QFlagsIN2Qt10WindowTypeEE(void *w,void *parent,unsigned flags) {
    void (*init)(void *,void *,unsigned) = dlsym(RTLD_NEXT,"_ZN11QMainWindowC2EP7QWidget6QFlagsIN2Qt10WindowTypeEE");
    // Use the same QWidget backing store as Dolphin for the tinted underlay.
    static bool ready=false;
    if (!ready) {
        extern void graphics(int) __asm__("_ZN12QQuickWindow14setGraphicsApiEN20QSGRendererInterface11GraphicsApiE");
        graphics(1); // QSGRendererInterface::Software
        ready=true;
    }
    title_scheme();
    init(w,parent,flags);
    attribute(w,120,true);
}

// Clear the palette underpaint left outside the lower corner arcs.
extern const char _ZTI7QObject, _ZTI12QPaintDevice;
extern void *__dynamic_cast(void *,const void *,const void *,long);
extern void begin(void *,void *) __asm__("_ZN8QPainterC1EP12QPaintDevice");
extern void end(void *) __asm__("_ZN8QPainterD1Ev");
extern void mode(void *,int) __asm__("_ZN8QPainter18setCompositionModeENS_15CompositionModeE");
extern void color(void *,int) __asm__("_ZN6QColorC1EN2Qt11GlobalColorE");
extern void fill(void *,const Rect *,const void *) __asm__("_ZN8QPainter8fillRectERK5QRectRK6QColor");
void _ZN7QWidget10paintEventEP11QPaintEvent(void *widget,void *event) {
    void (*paint)(void *,void *)=dlsym(RTLD_NEXT,"_ZN7QWidget10paintEventEP11QPaintEvent");
    paint(widget,event);
    if(!cast(&_ZN11QMainWindow16staticMetaObjectE,widget)) return;
    void *window=handle(widget);
    if(!window) return;
    Rect g=geometry(window);
    int w=g.right-g.left+1,h=g.bottom-g.top+1;
    void *device=__dynamic_cast(widget,&_ZTI7QObject,&_ZTI12QPaintDevice,-1);
    if(!device || w<32 || h<32) return;
    void *p[32],*c[8];
    color(c,19);
    begin(p,device);
    extern void gradient(void*,double,double,double,double) __asm__("_ZN15QLinearGradientC1Edddd");
    extern void rgba(void*,int,int,int,int) __asm__("_ZN6QColor6setRgbEiiii");
    extern void stop(void*,double,const void*) __asm__("_ZN9QGradient10setColorAtEdRK6QColor");
    extern void brush(void*,const void*) __asm__("_ZN6QBrushC1ERK9QGradient");
    extern void rectfill(void*,const Rect*,const void*) __asm__("_ZN8QPainter8fillRectERK5QRectRK6QBrush");
    extern void freebrush(void*) __asm__("_ZN6QBrushD1Ev");
    extern void freegrad(void*) __asm__("_ZN9QGradientD1Ev");
    void *gdata[32], *bdata[8];
    gradient(gdata,0,h,w,0);
    rgba(c,23,67,82,184); stop(gdata,0,c);
    rgba(c,19,31,54,198); stop(gdata,.32,c);
    rgba(c,30,34,63,193); stop(gdata,.64,c);
    rgba(c,72,51,121,177); stop(gdata,1,c);
    brush(bdata,gdata);
    mode(p,3); // Source: replace the damaged region without accumulating opacity.
    rectfill(p,&(Rect){0,0,w-1,h-1},bdata);
    freebrush(bdata);
    freegrad(gdata);
    if(state(window)&6){end(p);return;}
    mode(p,2);
    for(int i=0;i<16 && inset[i];i++){
        int x=inset[i],y=h-1-i;
        fill(p,&(Rect){0,y,x-1,y},c);
        fill(p,&(Rect){w-x,y,w-1,y},c);
    }
    end(p);
}

extern void clear_color(void *,const void *) __asm__("_ZN12QQuickWidget13setClearColorERK6QColor");
void _ZN12QQuickWidget9showEventEP10QShowEvent(void *widget,void *event) {
    void (*show)(void *,void *)=dlsym(RTLD_NEXT,"_ZN12QQuickWidget9showEventEP10QShowEvent");
    show(widget,event);
    void *c[8];
    color(c,19);
    clear_color(widget,c);
}

// Inspect the live tree after a paint, without retaining any QML objects.

static void refresh_surfaces(void *widget) {
    extern void *root(void *) __asm__("_ZNK12QQuickWidget10rootObjectEv");
    extern void *context(void *) __asm__("_ZNK12QQuickWidget11rootContextEv");
    extern void init(void *,void *,void *,const void *,void *) __asm__("_ZN14QQmlExpressionC1EP11QQmlContextP7QObjectRK7QStringS3_");
    extern void evaluate(void *,void *,void *) __asm__("_ZN14QQmlExpression8evaluateEPb");
    extern void destroy(void *) __asm__("_ZN14QQmlExpressionD1Ev");
    static const unsigned short script[] =
#include "surfaces.inc"
    ;
    const struct {void *header;const unsigned short *data;long size;} str={NULL,script,sizeof(script)/2-1};
    void *expr[32],*result[8];
    if(root(widget)){
        init(expr,context(widget),root(widget),&str,NULL);
        evaluate(result,expr,NULL);
        variant_free(result);
        destroy(expr);
    }
}


void _ZN12QQuickWidget10paintEventEP11QPaintEvent(void *widget,void *event) {
    void (*paint)(void *,void *)=dlsym(RTLD_NEXT,"_ZN12QQuickWidget10paintEventEP11QPaintEvent");
    paint(widget,event);
    static _Thread_local bool busy;
    if (busy) return;
    busy=true;
    refresh_surfaces(widget);
    busy=false;
}
