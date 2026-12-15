pragma Singleton

import QtQuick
import Quickshell

Singleton {
    function s(v: double): double {
        return Math.ceil(v * Cache.display.scale); //qmllint disable missing-property
    }

    function isImage(path) {
        if (!path || typeof path !== "string")
            return false;

        const cleanPath = path.split(/[?#]/)[0];
        return /\.(jpg|jpeg|png|gif|webp|svg|bmp|ico|tiff|heic)$/i.test(cleanPath);
    }

    function numberToKanji(input): string {
        const num = typeof input === "string" ? Number(input) : input;
        if (!Number.isInteger(num) || num < 1 || num > 100)
            return null;

        const ones = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"];
        const tens = ["", "十", "二十", "三十", "四十", "五十", "六十", "七十", "八十", "九十"];
        if (num === 100)
            return "百";

        const ten = Math.floor(num / 10);
        const one = num % 10;
        return tens[ten] + ones[one];
    }

    function formatTimeMs(us: double): string {
        const s = Math.floor(us / 1e+06);
        const m = Math.floor(s / 60);
        const sec = s % 60;
        return m + ":" + (sec < 10 ? "0" + sec : sec);
    }

    function formatTime(s: double): string {
        const total = Math.floor(s);
        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        const sec = total % 60;
        if (h > 0)
            return (h < 10 ? "0" + h : h) + ":" + (m < 10 ? "0" + m : m) + ":" + (sec < 10 ? "0" + sec : sec);

        return m + ":" + (sec < 10 ? "0" + sec : sec);
    }

    function secToMs(s: double): double {
        return s * 1000;
    }

    function dateToString(d: date, format: string): string {
        return d.toLocaleString(Qt.locale(), format);
    }
}
