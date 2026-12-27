// Run with node KWin/motion-test.cjs. No desktop or compositor required.
const assert = require('node:assert/strict');
const vm = require('node:vm');
const fs = require('node:fs');
const signal = () => {
    const slots = [];
    return { connect(fn) { slots.push(fn); }, emit(...args) { slots.forEach(fn => fn(...args)); } };
};
const effects = { stackingOrder: [], windowAdded: signal(), windowDataChanged: signal() };
const effect = { animationEnded: signal() };
const context = {
    effects, effect, Effect: { WindowForceBlurRole: 10, Opacity: 3 },
    animationTime: ms => ms, animate: args => [args.window],
    cancel: ids => effect.animationEnded.emit(ids[0])
};
vm.runInNewContext(fs.readFileSync(__dirname + '/orbitaglassmotion/contents/code/main.js', 'utf8'), context);
function windowFor(name) {
    const w = {
        normalWindow: true, windowClass: name, blur: null,
        data() { return this.blur; },
        setData(role, value) { this.blur = value; effects.windowDataChanged.emit(this, role); },
        windowStartUserMovedResized: signal(), windowFinishUserMovedResized: signal(),
        windowMaximizedStateChanged: signal(), windowFullScreenChanged: signal(), minimizedChanged: signal()
    };
    effects.windowAdded.emit(w);
    return w;
}
for (const name of ['dolphin org.kde.dolphin', 'systemsettings org.kde.systemsettings']) {
    const w = windowFor(name);
    w.minimized = true;
    w.minimizedChanged.emit();
    assert.equal(w.blur, null, "avoid rectangular blur behind Magic Lamp");
    w.minimized = false;
    w.blur = true;
    w.windowFullScreenChanged.emit();
    w.minimizedChanged.emit();
    effect.animationEnded.emit(w);
    assert.equal(w.blur, true, 'preserve existing request');
    w.windowStartUserMovedResized.emit();
    w.setData(10, null);
    assert.equal(w.blur, true, 'retain blur when external animation ends');
    w.windowFinishUserMovedResized.emit();
    w.windowStartUserMovedResized.emit();
    w.windowMaximizedStateChanged.emit();
    assert.equal(w.blur, true);
    w.windowFinishUserMovedResized.emit();
    w.windowFullScreenChanged.emit();
    assert.equal(w.blur, true);
    effect.animationEnded.emit(w);
    assert.equal(w.blur, null, 'release after last transition');
}
const other = windowFor('firefox firefox');
other.minimizedChanged.emit();
assert.equal(other.blur, null);
