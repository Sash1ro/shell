pragma Singleton

import QtQuick
import Quickshell

Singleton {
    function red(text) {
        return `\x1b[31m${text}\x1b[0m`;
    }
    function green(text) {
        return `\x1b[32m${text}\x1b[0m`;
    }
    function yellow(text) {
        return `\x1b[33m${text}\x1b[0m`;
    }
    function blue(text) {
        return `\x1b[34m${text}\x1b[0m`;
    }
    function bold(text) {
        return `\x1b[1m${text}\x1b[0m`;
    }

    function stringify(arg: var): string {
        if (arg === undefined || arg === null)
            return `${arg}`;
        if (arg instanceof Error)
            return `${arg}`;
        if (typeof arg === "object") {
            try {
                return JSON.stringify(arg);
            } catch (e) {
                return `${arg}`;
            }
        }
        return `${arg}`;
    }

    function formatLog(cat: string, args: var): string {
        const message = args.map(a => stringify(a)).join(" ");
        return `[${bold(cat)} - ${Time.fullTime}] => ${message}`; //qmllint disable missing-property
    }

    function error(cat: string, ...args): void {
        console.error(formatLog(red(cat), args));
    }

    function info(cat: string, ...args): void {
        console.info(formatLog(blue(cat), args));
    }

    function success(cat: string, ...args): void {
        console.info(formatLog(green(cat), args));
    }

    function warn(cat: string, ...args): void {
        console.warn(formatLog(yellow(cat), args));
    }
}
