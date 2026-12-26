// Only change page surfaces. Never recolor previews or individual controls.
(function(items) {

    const type = item => String(item).split('(')[0].split('_')[0];
    function visit(item, depth) {
        if (!item || !item.visible || depth > 20) return;
        const name = type(item);
        if (/Delegate|Preview|Popup|Dialog|Overlay|MenuItem|TextField|ComboBox|Button|Swatch/.test(name)) return;
        const parent = type(item.parent);
        if (name === "Union::Quick::StyledRectangle" && /^(StackView|ScrollView|.*Page|.*KCM)$/.test(parent) && item.width > 165 && item.height > 100) item.opacity = 0;
        // Keep cached scheme previews inside the scrolling viewport.
        if (name === "GridView" && parent === "QQuickContentItem" && !item.layer.enabled) { item.clip = true; item.layer.enabled = true; }
        if (name === 'SideBarItem' && String(item.color) !== '#c419233c') item.color = '#c419233c';
        if (name === 'KQuickStyleItem' && /^(ScrollView|GridView|ListView)$/.test(parent) && item.height > 100 && item.opacity !== 0)
            item.opacity = 0;
        if (/^(QQuickRectangle|DefaultToolBarBackground)$/.test(name) && item.width > 165 && item.height >= 36) {
            const page = /Page$|PageRow|KCM|NavigationTabBar|ToolBar|ScrollView/.test(parent)
            const dark = ['#141618','#131517','#1e243a','#23263f','#21243c','#1f243b','#181d31','#313654','#20263e'].indexOf(String(item.color)) >= 0;
            if (dark && (page || /^QQuick(Content)?Item$/.test(parent))) {
                const panel = /KCM$/.test(parent) && item.height > 120;
                item.color = panel ? '#32414d6c' : 'transparent';
                if (panel && item.border) {
                    item.radius = 14;
                    item.border.width = 1;
                    item.border.color = '#41d3c6ff';
                }
            }
        }
        if (/^(QQuickText|QQuickImage|QQuickIcon|QQuickLabel|Icon|Label|Text|Switch|Slider|CheckBox|RadioButton|SpinBox|GridViewInternal|ListItem)$/.test(name)) return;
        for (let i=0; i<item.children.length; ++i) visit(item.children[i],depth+1);
    }
    for (let i=0;i<items.length;++i) visit(items[i],0);
})(children)
