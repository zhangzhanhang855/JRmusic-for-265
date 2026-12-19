using Toybox.Application;
using Toybox.Communications;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Media;
using Toybox.WatchUi;

class JRmusicMenuView extends WatchUi.View {

    private var _results as Lang.Array<Lang.Dictionary> = [];
    private var _selected as Lang.Number = 0;
    private var _status as Lang.String = "就绪 · 准备搜索";

    function initialize() {
        View.initialize();
    }

    function setStatus(msg as Lang.String) as Void {
        _status = msg;
        WatchUi.requestUpdate();
    }

    function setResults(tracks as Lang.Array<Lang.Dictionary>) as Void {
        _results = tracks;
        _selected = 0;
        _status = "找到 " + tracks.size().toString() + " 首";
        WatchUi.requestUpdate();
    }

    function moveSelection(delta as Lang.Number) as Void {
        if (_results.size() == 0) { return; }
        _selected = (_selected + delta + _results.size()) % _results.size();
        WatchUi.requestUpdate();
    }

    function queueSelectedAndSync() as Void {
        if (_results.size() == 0) {
            Media.startSync();
            return;
        }
        var item = _results[_selected];
        var id = item.get("id").toString();
        var app = Application.getApp() as JRmusicApp;
        app.getDelegate().queueSongs([id]);
        setStatus("已入队: " + id + " · 启动同步");
        Media.startSync();
    }

    function toggleQuality() as Void {
        var next = JRmusicApiClient.getQuality().equals("standard") ? "exhigh" : "standard";
        JRmusicApiClient.setQuality(next);
        setStatus("音质已切换: " + next);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.14, Graphics.FONT_SMALL, "JRmusic · " + JRmusicApiClient.getQuality(), Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.28, Graphics.FONT_XTINY, _status, Graphics.TEXT_JUSTIFY_CENTER);

        if (_results.size() > 0) {
            var cur = _results[_selected];
            var name = cur.get("name") != null ? cur.get("name").toString() : "";
            var artist = cur.get("artists") != null ? cur.get("artists").toString() : "";
            dc.setColor(Graphics.COLOR_DK_BLUE, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(w * 0.08, h * 0.42, w * 0.84, h * 0.26, 10);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 0.46, Graphics.FONT_SMALL, name, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(w / 2, h * 0.57, Graphics.FONT_XTINY, artist, Graphics.TEXT_JUSTIFY_CENTER);
        }

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.80, Graphics.FONT_XTINY, "点按:下载同步  右滑:歌词页", Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class JRmusicMenuDelegate extends WatchUi.BehaviorDelegate {

    private var _view as JRmusicMenuView;

    function initialize(view as JRmusicMenuView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Lang.Boolean {
        _view.queueSelectedAndSync();
        return true;
    }

    function onNextPage() as Lang.Boolean {
        _view.moveSelection(1);
        return true;
    }

    function onPreviousPage() as Lang.Boolean {
        _view.moveSelection(-1);
        return true;
    }

    function onMenu() as Lang.Boolean {
        _view.toggleQuality();
        return true;
    }

    function onSwipe(evt as WatchUi.SwipeEvent) as Lang.Boolean {
        if (evt.getDirection() == WatchUi.SWIPE_LEFT) {
            WatchUi.pushView(new JRmusicPlaybackView(), new WatchUi.BehaviorDelegate(), WatchUi.SLIDE_LEFT);
            return true;
        }
        return false;
    }
}
