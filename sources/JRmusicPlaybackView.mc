using Toybox.Application;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.WatchUi;

class JRmusicPlaybackView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var songId = Application.Storage.getValue("current_song_id");
        var meta = (songId != null) ? Application.Storage.getValue("meta_" + songId.toString()) : null;

        var title = "JRmusic";
        var artist = "未选择曲目";
        var quality = JRmusicApiClient.getQuality();
        var coverStatus = "封面: 无";
        var lyric = "[ 无歌词 ]";

        if (meta instanceof Lang.Dictionary) {
            if (meta.get("name") != null) { title = meta.get("name").toString(); }
            if (meta.get("artist") != null) { artist = meta.get("artist").toString(); }
            if (meta.get("quality") != null) { quality = meta.get("quality").toString(); }
            if (meta.get("cover") != null && meta.get("cover").toString().length() > 0) {
                coverStatus = "封面: 已登记";
            }
            if (meta.get("lyric") != null && meta.get("lyric").toString().length() > 0) {
                lyric = meta.get("lyric").toString();
            }
        }

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.14, Graphics.FONT_MEDIUM, title, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.27, Graphics.FONT_SMALL, artist + " · " + quality, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(w / 2, h * 0.37, Graphics.FONT_XTINY, coverStatus, Graphics.TEXT_JUSTIFY_CENTER);

        var maxLen = lyric.length() > 160 ? 160 : lyric.length();
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(w * 0.08, h * 0.46, w * 0.84, h * 0.38);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * 0.11, h * 0.49, Graphics.FONT_XTINY, lyric.substring(0, maxLen), Graphics.TEXT_JUSTIFY_LEFT);
    }
}
