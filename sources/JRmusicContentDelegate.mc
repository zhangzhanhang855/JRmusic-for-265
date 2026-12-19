using Toybox.Application;
using Toybox.Communications;
using Toybox.Lang;
using Toybox.Media;

class JRmusicContentDelegate extends Media.ContentDelegate {

    private var _queue as Lang.Array<Lang.String> = [];
    private var _cursor as Lang.Number = 0;
    private var _activeSongId as Lang.String = "";

    function initialize() {
        ContentDelegate.initialize();
    }

    function queueSongs(ids as Lang.Array<Lang.String>) as Void {
        _queue = ids;
        _cursor = 0;
        Application.Storage.setValue("sync_queue", _queue);
    }

    function onSyncStart() as Void {
        var saved = Application.Storage.getValue("sync_queue");
        if (saved instanceof Lang.Array && saved.size() > 0) {
            _queue = [];
            for (var i = 0; i < saved.size(); i++) {
                if (saved[i] != null) {
                    _queue.add(saved[i].toString());
                }
            }
        }
        _cursor = 0;
        if (_queue.size() == 0) {
            Media.notifySyncComplete(null);
            return;
        }
        Media.notifySyncProgress(1);
        syncCurrent();
    }

    private function syncCurrent() as Void {
        if (_cursor >= _queue.size()) {
            Application.Storage.setValue("sync_queue", []);
            Media.notifySyncComplete(null);
            return;
        }
        _activeSongId = _queue[_cursor];
        JRmusicApiClient.fetchSong(_activeSongId, method(:onSongMeta));
    }

    function onSongMeta(code as Lang.Number, data as Lang.Object or Null) as Void {
        if (code != 200 || !(data instanceof Lang.Dictionary)) {
            Media.notifySyncComplete("元数据失败:" + code.toString());
            return;
        }
        var song = data.get("data");
        if (!(song instanceof Lang.Dictionary)) {
            Media.notifySyncComplete("无曲目数据");
            return;
        }

        var id = song.get("id") != null ? song.get("id").toString() : _activeSongId;
        var audioUrl = song.get("url");
        var cleanedLrc = JRmusicApiClient.cleanLyrics(song.get("lyric"));

        Application.Storage.setValue("meta_" + id, {
            "id" => id,
            "name" => song.get("name"),
            "artist" => song.get("ar_name"),
            "album" => song.get("al_name"),
            "cover" => song.get("pic"),
            "quality" => JRmusicApiClient.getQuality(),
            "lyric" => cleanedLrc
        });
        Application.Storage.setValue("current_song_id", id);

        if (!(audioUrl instanceof Lang.String) || audioUrl.length() == 0) {
            _cursor += 1;
            syncCurrent();
            return;
        }

        var mediaOpts = {
            :mediaEncoding => Media.ENCODING_MP3,
            :mediaContentType => Media.CONTENT_TYPE_AUDIO
        };
        Communications.makeWebRequest(audioUrl, null, mediaOpts, method(:onMediaDownloaded));
    }

    function onMediaDownloaded(code as Lang.Number, payload as Lang.Object or Null) as Void {
        if (code != 200) {
            Media.notifySyncComplete("MP3下载失败:" + code.toString());
            return;
        }
        if (payload instanceof Media.ContentRef) {
            Application.Storage.setValue("media_ref_" + _activeSongId, payload);
            appendSyncedId(_activeSongId);
        }

        _cursor += 1;
        var pct = (_cursor * 100) / _queue.size();
        Media.notifySyncProgress(pct > 99 ? 99 : pct);
        syncCurrent();
    }

    private function appendSyncedId(id as Lang.String) as Void {
        var list = Application.Storage.getValue("synced_ids");
        var nextList = [] as Lang.Array<Lang.String>;
        var exists = false;
        if (list instanceof Lang.Array) {
            for (var i = 0; i < list.size(); i++) {
                var item = list[i].toString();
                if (item.equals(id)) { exists = true; }
                nextList.add(item);
            }
        }
        if (!exists) {
            nextList.add(id);
        }
        Application.Storage.setValue("synced_ids", nextList);
    }

    function onSyncStop() as Void {
        Media.notifySyncComplete("同步已停止");
    }

    function isSyncNeeded() as Lang.Boolean {
        var q = Application.Storage.getValue("sync_queue");
        return (q instanceof Lang.Array && q.size() > 0);
    }

    function getContentIterator() as Media.ContentIterator or Null {
        return new JRmusicContentIterator();
    }

    function getPlaybackProfile() as Media.PlaybackProfile or Null {
        return null;
    }
}
