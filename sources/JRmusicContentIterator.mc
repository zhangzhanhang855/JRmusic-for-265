using Toybox.Application;
using Toybox.Lang;
using Toybox.Media;

class JRmusicContentIterator extends Media.ContentIterator {

    private var _ids as Lang.Array<Lang.String> = [];
    private var _index as Lang.Number = 0;

    function initialize() {
        ContentIterator.initialize();
        var saved = Application.Storage.getValue("synced_ids");
        if (saved instanceof Lang.Array) {
            for (var i = 0; i < saved.size(); i++) {
                if (saved[i] != null) {
                    _ids.add(saved[i].toString());
                }
            }
        }
    }

    function get() as Media.ActiveContent or Null {
        if (_ids.size() == 0) {
            return null;
        }
        var id = _ids[_index];
        var meta = Application.Storage.getValue("meta_" + id);
        var refId = Application.Storage.getValue("media_ref_" + id);
        if (!(refId instanceof Media.ContentRef)) {
            return null;
        }
        var title = id;
        var artist = "JRmusic";
        if (meta instanceof Lang.Dictionary) {
            if (meta.get("name") != null) { title = meta.get("name").toString(); }
            if (meta.get("artist") != null) { artist = meta.get("artist").toString(); }
        }
        Application.Storage.setValue("current_song_id", id);
        var metadata = new Media.ContentMetadata({
            :title => title,
            :artist => artist
        });
        return new Media.ActiveContent(refId, metadata);
    }

    function next() as Media.ActiveContent or Null {
        if (_ids.size() == 0) {
            return null;
        }
        _index = (_index + 1) % _ids.size();
        return get();
    }

    function previous() as Media.ActiveContent or Null {
        if (_ids.size() == 0) {
            return null;
        }
        _index = (_index - 1 + _ids.size()) % _ids.size();
        return get();
    }

    function peek() as Media.ActiveContent or Null {
        if (_ids.size() == 0) {
            return null;
        }
        var nextIdx = (_index + 1) % _ids.size();
        var id = _ids[nextIdx];
        var refId = Application.Storage.getValue("media_ref_" + id);
        if (!(refId instanceof Media.ContentRef)) {
            return null;
        }
        return new Media.ActiveContent(refId, null);
    }

    function can agronomicSkip() as Lang.Boolean {
        return _ids.size() > 1;
    }

    function canSkip() as Lang.Boolean {
        return _ids.size() > 1;
    }

    function canSkipPrevious() as Lang.Boolean {
        return _ids.size() > 1;
    }
}
