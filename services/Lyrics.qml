pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    property bool loading: false
    property string error: ""
    property string currentLine: ""
    property string syncedLyrics: ""
    property string plainLyrics: ""
    property var lines: []

    readonly property string api: "https://lrclib.net/api/search"

    property var _req: null
    property int _token: 0
    property string _key: ""

    function cleanTitle(s: string): string {
        return s.replace(/\s*[\(\[].*?[\)\]]/g, "").replace(/\s+-\s+.*$/, "").trim();
    }

    function cleanArtist(s: string): string {
        return s.split(/\s*(?:,|&|;|\bfeat\.?|\bft\.?|\bx\b)\s*/i)[0].trim();
    }

    function fetch(player: MprisPlayer) {
        const title = cleanTitle(player.trackTitle ?? "");
        const artist = cleanArtist(player.trackArtist ?? "");
        const duration = Math.round(player.length);
        const key = title + "|" + artist;

        if (title === "") {
            _token++;
            if (_req)
                _req.abort();
            _key = "";
            loading = false;
            syncedLyrics = "";
            plainLyrics = "";
            lines = [];
            currentLine = "";
            error = "No track";
            return;
        }

        if (key === _key && (loading || syncedLyrics !== "" || plainLyrics !== ""))
            return;

        _key = key;
        syncedLyrics = "";
        plainLyrics = "";
        lines = [];
        currentLine = "";
        error = "";
        loading = true;

        const token = ++_token;

        const queries = ["track_name=" + encodeURIComponent(title) + "&artist_name=" + encodeURIComponent(artist), "q=" + encodeURIComponent((artist + " " + title).trim()), "q=" + encodeURIComponent(title)];

        _try(queries, 0, duration, token);
    }

    function _fail(message: string) {
        loading = false;
        error = message;
        _key = "";
    }

    function _try(queries, i, duration, token) {
        if (i >= queries.length) {
            _fail("Lyrics not found");
            return;
        }

        if (_req)
            _req.abort();

        const xhr = new XMLHttpRequest();
        _req = xhr;
        xhr.open("GET", api + "?" + queries[i]);

        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE || token !== root._token)
                return;

            if (xhr.status !== 200) {
                root._fail("Lyrics API error: " + xhr.status);
                return;
            }

            let results = [];
            try {
                results = JSON.parse(xhr.responseText);
            } catch (e) {}

            const best = root.pickBest(results, duration);

            if (!best) {
                root._try(queries, i + 1, duration, token);
                return;
            }

            root.loading = false;
            root.syncedLyrics = best.syncedLyrics || "";
            root.plainLyrics = best.plainLyrics || "";
            root.lines = root.parseSynced(root.syncedLyrics);

            if (!root.syncedLyrics && !root.plainLyrics)
                root._fail("No lyrics available");
        };

        xhr.send();
    }

    function pickBest(results, duration) {
        if (!Array.isArray(results) || results.length === 0)
            return null;

        let best = null;
        let bestScore = Infinity;

        for (const r of results) {
            if (!r.syncedLyrics && !r.plainLyrics)
                continue;

            let score = r.syncedLyrics ? 0 : 1000;
            if (duration > 0 && r.duration)
                score += Math.abs(r.duration - duration);

            if (score < bestScore) {
                bestScore = score;
                best = r;
            }
        }
        return best;
    }

    function parseSynced(s: string): var {
        const out = [];
        for (const raw of s.split("\n")) {
            const m = raw.match(/^((?:\[\d+:\d+(?:\.\d+)?\]\s*)+)(.*)$/);
            if (!m)
                continue;

            const text = m[2].trim();
            const re = /\[(\d+):(\d+(?:\.\d+)?)\]/g;
            let t;
            while ((t = re.exec(m[1])) !== null)
                out.push({
                    t: parseInt(t[1]) * 60 + parseFloat(t[2]),
                    text: text
                });
        }
        out.sort((a, b) => a.t - b.t);
        return out;
    }

    function indexAt(pos: real): int {
        let lo = 0, hi = lines.length - 1, res = -1;
        while (lo <= hi) {
            const mid = (lo + hi) >> 1;
            if (lines[mid].t <= pos) {
                res = mid;
                lo = mid + 1;
            } else {
                hi = mid - 1;
            }
        }
        return res;
    }
}
