"use strict";

// This role is shared with KWin's own animations. Only clear our own request.
const blurRole = Effect.WindowForceBlurRole;
function requestBlur(w) {
    if (!w.data(blurRole)) {
        w.orbitaOwnsBlur = true;
        w.setData(blurRole, true);
    }
}
function stopTail(w) {
    if (!w.orbitaTail) return;
    const ids = w.orbitaTail;
    delete w.orbitaTail;
    cancel(ids);
}
function release(w) {
    delete w.orbitaMoving;
    stopTail(w);
    if (w.orbitaOwnsBlur) {
        delete w.orbitaOwnsBlur;
        w.setData(blurRole, null);
    }
}
function settle(w, duration) {
    if (w.orbitaMoving) return;
    stopTail(w);
    requestBlur(w);
    // Use KWin's animation clock without changing the configured opacity.
    w.orbitaTail = animate({
        window: w, duration: duration,
        animations: [{ type: Effect.Opacity, from: 1.0, to: 1.0 }]
    });
}
function watch(w) {
    if (!w.normalWindow || !/(^|[ .])(dolphin|systemsettings)( |$)/i.test(w.windowClass)) return;
    w.windowStartUserMovedResized.connect(function () {
        w.orbitaMoving = true;
        stopTail(w);
        requestBlur(w);
    });
    w.windowFinishUserMovedResized.connect(function () {
        delete w.orbitaMoving;
        settle(w, 700);
    });
    function transition() {
        const duration = animationTime(400);
        if (duration > 0) settle(w, duration);
    }
    w.windowMaximizedStateChanged.connect(transition);
    w.windowFullScreenChanged.connect(transition);
    // Magic Lamp bends the surface beyond the rectangular blur mask.
    // Let the minimize effect manage its own mask and opacity.
    w.minimizedChanged.connect(function () {
        if (w.minimized) release(w);
    });
}
effects.windowDataChanged.connect(function (w, role) {
    // Another effect may finish before an ongoing move or restore completes.
    if (role === blurRole && (w.orbitaMoving || w.orbitaTail) && !w.data(role)) {
        requestBlur(w);
    }
});
effect.animationEnded.connect(function (w) {
    if (!w.orbitaTail) return;
    delete w.orbitaTail;
    release(w);
});
effects.windowAdded.connect(watch);
for (const w of effects.stackingOrder) watch(w);
