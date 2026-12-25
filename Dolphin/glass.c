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
void _ZN7QWidget4showEv(void *widget) {
    void (*show)(void *) = dlsym(RTLD_NEXT,"_ZN7QWidget4showEv");
    bool main_window = cast(&_ZN11QMainWindow16staticMetaObjectE,widget) != NULL;
    if (main_window) {
        attribute(widget,120,true); // WA_TranslucentBackground
        attribute(widget,9,false); // Allow Qt to paint the tinted surface
        attribute(widget,93,true); // WA_StyledBackground
    }
    show(widget);
    if (main_window && handle(widget)) {
        void *region[8];
        region_init(region);
        blur(handle(widget),true,region);
        region_free(region);
        fprintf(stderr,"Orbita Glass: requested KWin blur for main window\n");
    }
}

// Reserve alpha before Dolphin creates its native Wayland surface.
void _ZN11QMainWindowC2EP7QWidget6QFlagsIN2Qt10WindowTypeEE(void *w,void *parent,unsigned flags) {
    void (*init)(void *,void *,unsigned) = dlsym(RTLD_NEXT,"_ZN11QMainWindowC2EP7QWidget6QFlagsIN2Qt10WindowTypeEE");
    title_scheme();
    init(w,parent,flags);
    attribute(w,120,true);
}
