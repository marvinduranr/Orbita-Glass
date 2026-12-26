#include <QQuickWindow>
#include <QPainterPath>
#include <QApplication>
#include <QMainWindow>
#include <QWindow>
#include <QPainter>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>
#include <QPointer>
#include <QFileSystemWatcher>
#include <QQuickWidget>
#include <QQuickItem>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQmlContext>
#include <QFile>
namespace KWindowEffects { void enableBlurBehind(QWindow*,bool,const QRegion&); }

namespace {
class Glass final : public QObject {
    QFileSystemWatcher watcher;
    QTimer debounce, scan, previews;
    QString path, sheet;
    bool enabled=false, settings=false, syncSelection=false;
    QString lastTheme;
    QList<QPointer<QObject>> bindings;
    QHash<QQuickWidget*, QColor> clears;
    QHash<QMainWindow*,QString> previous;
    QHash<QMainWindow*,QRegion> masks;

    void surface(QMainWindow *w) {
        auto window=w->windowHandle();
        if (!window) return;
        QRegion r;
        if (enabled && !w->isMaximized() && !w->isFullScreen()) {
            QPainterPath shape;
            shape.addRoundedRect(QRectF(0,-16,w->width(),w->height()+16),16,16);
            r=QRegion(shape.toFillPolygon().toPolygon());
            w->setMask(r);
        } else w->setMask(masks.value(w));
        KWindowEffects::enableBlurBehind(window,enabled,r);
    }

    void style(QMainWindow *w) {
        if (!w->isWindow()) return;
        if (enabled && !previous.contains(w)) {
            previous.insert(w,w->styleSheet());
            masks.insert(w,w->mask());
            connect(w,&QObject::destroyed,this,[this,w]{previous.remove(w); masks.remove(w);});
            if (!settings) w->setStyleSheet(previous.value(w)+"\n"+sheet);
        } else if (!enabled && previous.contains(w)) {
            if (!settings) w->setStyleSheet(previous.value(w));
            surface(w);
            previous.remove(w);
            masks.remove(w);
            w->update();
            return;
        }
        if (enabled) { surface(w); w->update(); }
    }

    // QML Binding restores the original binding, including future palette updates.
    void bind(QQuickItem *item,const char *key,QVariant value) {
        if (item->property("_orbitaBound").toBool()) return;
        auto engine=qmlEngine(item);
        if (!engine) return;
        QQmlComponent component(engine);
        component.setData("import QtQml\nBinding { when: false; restoreMode: Binding.RestoreBindingOrValue }",QUrl());
        if (!component.isReady()) return;
        auto b=component.create();
        if (!b) return;
        b->setParent(item);
        b->setProperty("target",QVariant::fromValue(static_cast<QObject*>(item)));
        b->setProperty("property",QString::fromLatin1(key));
        b->setProperty("value",value);
        b->setProperty("when",true);
        item->setProperty("_orbitaBound",true);
        bindings.append(b);
    }
    static QByteArray type(QQuickItem *i) {
        return i ? QByteArray(i->metaObject()->className()).split('_').first() : QByteArray();
    }
    void visit(QQuickItem *i,int depth) {
        if (!i || depth>20 || !i->isVisible()) return;
        auto n=type(i), p=type(i->parentItem());
        for (auto skip:{"Delegate","Preview","Popup","Dialog","Overlay","MenuItem","TextField","ComboBox","Button","Swatch","GridViewInternal"})
            if(n.contains(skip)) return;
        if(n=="SideBarItem") bind(i,"color",QColor(25,35,60,196));
        if(n=="QQuickRectangle" && p=="PageRow") bind(i,"color",i->window() && i->window()->width()<650 ? QColor(25,35,60,196) : QColor(Qt::transparent));
        if(i->width()>165 && i->height()>=36) {
            bool page=p.endsWith("Page") || p.endsWith("KCM") || p=="StackView" || p=="ScrollView";
            if ((n=="Union::Quick::StyledRectangle" || n=="KQuickStyleItem") && page && i->height()>100)
                bind(i,"opacity",0.);
            if ((n=="QQuickRectangle" || n=="DefaultToolBarBackground") && (page || p=="QQuickContentItem" || p=="QQuickItem" || p=="ToolBar"))
                bind(i,"color",QColor(Qt::transparent));
        }
        if(n=="GridView" && p=="QQuickContentItem") bind(i,"clip",true);
        for (auto child:i->childItems()) visit(child,depth+1);
    }
    void pages() {
        if (!enabled || !settings) return;
        for (auto w:previous.keys()) for(auto q:w->findChildren<QQuickWidget*>()) {
            if (!q->isVisible() || !q->rootObject()) continue;
            if(!clears.contains(q)) {
                clears.insert(q,q->quickWindow()->color());
                connect(q,&QObject::destroyed,this,[this,q]{clears.remove(q);});
                q->setClearColor(Qt::transparent);
            }
            visit(q->rootObject(),0);
        }
    }
    // KDE's widget previews own a separate palette. Refresh them only once
    // the application style and the palette have both finished changing.
    static void collectPreviews(QQuickItem *item, QList<QPointer<QQuickItem>> &items) {
        if (!item) return;
        if (item->inherits("PreviewItem") && item->metaObject()->indexOfProperty("styleName")>=0
            && item->metaObject()->indexOfMethod("reload()")>=0) {
            items.append(item);
            return;
        }
        for (auto child:item->childItems()) collectPreviews(child,items);
    }
    void reloadPreviews() {
        if (QCoreApplication::closingDown()) return;
        QList<QPointer<QQuickItem>> items;
        for (auto w:QApplication::topLevelWidgets()) {
            if (!qobject_cast<QMainWindow*>(w)) continue;
            for (auto q:w->findChildren<QQuickWidget*>()) collectPreviews(q->rootObject(),items);
        }
        // Sync the selected tile only on an external global theme change.
        // Preserve edits and queued removals, even when the palette changes.
        if (syncSelection) {
            syncSelection=false;
            for (auto item:items) {
                auto context=item ? qmlContext(item.data()) : nullptr;
                auto kcm=context ? context->contextProperty("kcm").value<QObject*>() : nullptr;
                if (!kcm || !kcm->inherits("KCMStyle")) continue;
                auto pending=kcm->property("needsSave");
                auto removals=kcm->property("stylesToUninstall");
                if (pending.isValid() && !pending.toBool() && removals.canConvert<QStringList>()
                    && removals.toStringList().isEmpty() && kcm->metaObject()->indexOfMethod("load()")>=0)
                    QMetaObject::invokeMethod(kcm,"load",Qt::DirectConnection);
                break;
            }
        }
        for (auto item:items) {
            if (!item) continue;
            QMetaObject::invokeMethod(item.data(),"reload",Qt::DirectConnection);
            if (item) item->update();
        }
    }
    void reload() {
        if (!watcher.files().contains(path)) watcher.addPath(path);
        QSettings s(path,QSettings::IniFormat);
        auto theme=s.value("KDE/LookAndFeelPackage").toString();
        if (settings && !lastTheme.isEmpty() && lastTheme!=theme) {
            syncSelection=true;
            previews.start();
        }
        lastTheme=theme;
        bool next=theme=="com.marvinnation.orbitaglass.desktop";
        if (enabled==next) return;
        enabled=next;
        if (!enabled) {
            scan.stop();
            for (auto b:bindings) if(b) {
                b->setProperty("when",false);
                if(b->parent()) b->parent()->setProperty("_orbitaBound",QVariant());
                delete b.data();
            }
            bindings.clear();
            for(auto q:clears.keys()) q->setClearColor(clears.value(q));
            clears.clear();
        }
        for(auto widget:QApplication::topLevelWidgets())
            if(auto w=qobject_cast<QMainWindow*>(widget)) style(w);
        if (enabled && settings) { pages(); scan.start(); }
    }
    bool eventFilter(QObject *obj,QEvent *e) override {
        if(settings && ((obj==qApp && e->type()==QEvent::ApplicationPaletteChange) || (e->type()==QEvent::StyleChange && qobject_cast<QMainWindow*>(obj)))) previews.start();
        if(e->type()!=QEvent::Polish && e->type()!=QEvent::Show && e->type()!=QEvent::Resize && e->type()!=QEvent::Paint && e->type()!=QEvent::WindowStateChange) return false;
        auto w=qobject_cast<QMainWindow*>(obj);
        if(!w || !w->isWindow()) return false;
        if(e->type()==QEvent::Polish) {
            w->setAttribute(Qt::WA_TranslucentBackground);
            w->setAttribute(Qt::WA_NoSystemBackground,false);
        }
        if(!enabled) return false;
        if(e->type()==QEvent::Show) style(w);
        if(e->type()==QEvent::Resize || e->type()==QEvent::WindowStateChange) surface(w);
        if(e->type()==QEvent::Paint && settings) {
            QPainter painter(w);
            painter.setCompositionMode(QPainter::CompositionMode_Source);
            QLinearGradient g(0,w->height(),w->width(),0);
            g.setColorAt(0,QColor(23,67,82,184)); g.setColorAt(.32,QColor(19,31,54,198));
            g.setColorAt(.64,QColor(30,34,63,193)); g.setColorAt(1,QColor(72,51,121,177));
            painter.fillRect(w->rect(),g);
        }
        return false;
    }
public:
    Glass(QObject *app):QObject(app) {
        settings=qEnvironmentVariable("ORBITA_APP")=="systemsettings";
        QFile f(qEnvironmentVariable("ORBITA_CSS"));
        if(!settings && f.open(QIODevice::ReadOnly)) sheet=QString::fromUtf8(f.readAll());
        qunsetenv("ORBITA_APP"); qunsetenv("ORBITA_CSS");
        auto dir=QStandardPaths::writableLocation(QStandardPaths::ConfigLocation);
        path=dir+"/kdeglobals";
        watcher.addPath(dir);
        debounce.setSingleShot(true); debounce.setInterval(250);
        connect(&watcher,&QFileSystemWatcher::fileChanged,this,[this]{debounce.start();});
        connect(&watcher,&QFileSystemWatcher::directoryChanged,this,[this]{debounce.start();});
        connect(&debounce,&QTimer::timeout,this,&Glass::reload);
        previews.setSingleShot(true); previews.setInterval(450);
        connect(&previews,&QTimer::timeout,this,&Glass::reloadPreviews);
        scan.setInterval(350);
        connect(&scan,&QTimer::timeout,this,&Glass::pages);
        app->installEventFilter(this);
        QTimer::singleShot(0,this,&Glass::reload);
    }
};
void setup() { if(qEnvironmentVariableIsSet("ORBITA_APP")) new Glass(QCoreApplication::instance()); }
}
Q_COREAPP_STARTUP_FUNCTION(setup)
