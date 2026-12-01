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

    function formatLog(cat: string, message: string): string {
        return `[${bold(cat)} - ${Time.fullTime}] => ${message}`; //qmllint disable missing-property
    }

    function error(cat: string, message: string): void {
        console.error(formatLog(red(cat), message));
    }

    function info(cat: string, message: string): void {
        console.info(formatLog(blue(cat), message));
    }

    function success(cat: string, message: string): void {
        console.info(formatLog(green(cat), message));
    }

    function warn(cat: string, message: string): void {
        console.warn(formatLog(yellow(cat), message));
    }
}
