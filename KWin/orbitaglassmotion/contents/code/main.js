"use strict";

// KWin normally skips blur on transformed surfaces. Request it only during
// interactive moves/resizes and the short spring animation after release.
function watch(w) {
    if (!w.normalWindow) return;
    w.windowStartUserMovedResized.connect(function () {
        if (!/(^|[ .])(dolphin|systemsettings)( |$)/i.test(w.windowClass)) return;
        if (w.orbitaTail) {
            const ids = w.orbitaTail;
            delete w.orbitaTail;
            cancel(ids);
        }
        if (!w.data(Effect.WindowForceBlurRole)) {
            w.setData(Effect.WindowForceBlurRole, true);
            w.orbitaBlur = true;
        }
    });
    w.windowFinishUserMovedResized.connect(function () {
        if (!w.orbitaBlur) return;
        // Use KWin's animation clock without altering the window's opacity.
        w.orbitaTail = animate({
            window: w, duration: 700,
            animations: [{ type: Effect.Opacity, from: 1.0, to: 1.0 }]
        });
    });
}
effect.animationEnded.connect(function (w) {
    if (!w.orbitaTail) return;
    delete w.orbitaTail;
    delete w.orbitaBlur;
    w.setData(Effect.WindowForceBlurRole, null);
});
effects.windowAdded.connect(watch);
for (const w of effects.stackingOrder) watch(w);
