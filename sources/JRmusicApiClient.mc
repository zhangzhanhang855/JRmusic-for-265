using Toybox.Application;
using Toybox.Communications;
using Toybox.Lang;

module JRmusicApiClient {

    const DEFAULT_BASE_URL = "https://neteasemusicdl.onrender.com";

    function getBaseUrl() as Lang.String {
        var val = Application.Properties.getValue("api_base_url");
        if (val instanceof Lang.String && val.length() > 0) {
            while (val.substring(val.length() - 1, val.length()).equals("/")) {
                val = val.substring(0, val.length() - 1);
            }
            return val;
        }
        return DEFAULT_BASE_URL;
    }

    // 严格限制为 standard / exhigh，禁止 flac/hires/jymaster 等手表不支持格式
    function getQuality() as Lang.String {
        var q = Application.Properties.getValue("audio_quality");
        if (q instanceof Lang.String && q.equals("exhigh")) {
            return "exhigh";
        }
        return "standard";
    }

    function setQuality(quality as Lang.String) as Void {
        var safe = quality.equals("exhigh") ? "exhigh" : "standard";
        Application.Properties.setValue("audio_quality", safe);
    }

    function search(keyword as Lang.String, callback as Communications.ResponseCallback) as Void {
        var url = getBaseUrl() + "/Search";
        var params = {
            "keyword" => keyword,
            "limit" => 20
        };
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_POST,
            :headers => {
                "Content-Type" => Communications.REQUEST_CONTENT_TYPE_URL_ENCODED
            },
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Communications.makeWebRequest(url, params, options, callback);
    }

    function fetchSong(songId as Lang.String, callback as Communications.ResponseCallback) as Void {
        var url = getBaseUrl() + "/Song_V1";
        var params = {
            "url" => songId,
            "level" => getQuality(),
            "type" => "json"
        };
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_POST,
            :headers => {
                "Content-Type" => Communications.REQUEST_CONTENT_TYPE_URL_ENCODED
            },
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Communications.makeWebRequest(url, params, options, callback);
    }

    function fetchPlaylist(playlistId as Lang.String, callback as Communications.ResponseCallback) as Void {
        var url = getBaseUrl() + "/Playlist?id=" + Communications.encodeURL(playlistId);
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Communications.makeWebRequest(url, null, options, callback);
    }

    function cleanLyrics(raw as Lang.Object or Null) as Lang.String {
        if (!(raw instanceof Lang.String) || raw.length() == 0) {
            return "";
        }
        var lines = splitLines(raw);
        var out = "";
        for (var i = 0; i < lines.size(); i++) {
            var line = lines[i];
            if (line.find("翻译：") != null || line.find("（翻译") != null || line.find("(翻译") != null) {
                continue;
            }
            if (out.length() > 0) {
                out = out + "\n";
            }
            out = out + line;
        }
        return out;
    }

    function splitLines(text as Lang.String) as Lang.Array<Lang.String> {
        var arr = [] as Lang.Array<Lang.String>;
        var start = 0;
        var idx = text.find("\n");
        while (idx != null) {
            arr.add(text.substring(start, idx));
            start = idx + 1;
            idx = text.find("\n");
        }
        arr.add(text.substring(start, text.length()));
        return arr;
    }
}
