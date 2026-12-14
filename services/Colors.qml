pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services

Singleton {
    id: root

    property color transparent: "transparent"
    property color bg: Qt.rgba(Colors.surface.r, Colors.surface.g, Colors.surface.b, Tokens.targetOpacity)
    property string filePath: Quickshell.env("HOME") + "/.config/quickshell/data/matugen-colors.json"
    property var jsonData: ({})
    property bool loaded: false

    // Backgrounds & Surfaces
    property color background: jsonData.background ?? ""
    property color on_background: jsonData.on_background ?? ""
    property color surface: jsonData.surface ?? ""
    property color on_surface: jsonData.on_surface ?? ""
    property color surface_variant: jsonData.surface_variant ?? ""
    property color on_surface_variant: jsonData.on_surface_variant ?? ""
    property color surface_tint: jsonData.surface_tint ?? ""
    property color surface_dim: jsonData.surface_dim ?? ""
    property color surface_bright: jsonData.surface_bright ?? ""

    // Surface Containers
    property color surface_container: jsonData.surface_container ?? ""
    property color surface_container_low: jsonData.surface_container_low ?? ""
    property color surface_container_lowest: jsonData.surface_container_lowest ?? ""
    property color surface_container_high: jsonData.surface_container_high ?? ""
    property color surface_container_highest: jsonData.surface_container_highest ?? ""

    // Primary
    property color primary: jsonData.primary ?? ""
    property color on_primary: jsonData.on_primary ?? ""
    property color primary_container: jsonData.primary_container ?? ""
    property color on_primary_container: jsonData.on_primary_container ?? ""
    property color primary_fixed: jsonData.primary_fixed ?? ""
    property color primary_fixed_dim: jsonData.primary_fixed_dim ?? ""
    property color on_primary_fixed: jsonData.on_primary_fixed ?? ""
    property color on_primary_fixed_variant: jsonData.on_primary_fixed_variant ?? ""

    // Secondary
    property color secondary: jsonData.secondary ?? ""
    property color on_secondary: jsonData.on_secondary ?? ""
    property color secondary_container: jsonData.secondary_container ?? ""
    property color on_secondary_container: jsonData.on_secondary_container ?? ""
    property color secondary_fixed: jsonData.secondary_fixed ?? ""
    property color secondary_fixed_dim: jsonData.secondary_fixed_dim ?? ""
    property color on_secondary_fixed: jsonData.on_secondary_fixed ?? ""
    property color on_secondary_fixed_variant: jsonData.on_secondary_fixed_variant ?? ""

    // Tertiary
    property color tertiary: jsonData.tertiary ?? ""
    property color on_tertiary: jsonData.on_tertiary ?? ""
    property color tertiary_container: jsonData.tertiary_container ?? ""
    property color on_tertiary_container: jsonData.on_tertiary_container ?? ""
    property color tertiary_fixed: jsonData.tertiary_fixed ?? ""
    property color tertiary_fixed_dim: jsonData.tertiary_fixed_dim ?? ""
    property color on_tertiary_fixed: jsonData.on_tertiary_fixed ?? ""
    property color on_tertiary_fixed_variant: jsonData.on_tertiary_fixed_variant ?? ""

    // Error
    property color error: jsonData.error ?? ""
    property color on_error: jsonData.on_error ?? ""
    property color error_container: jsonData.error_container ?? ""
    property color on_error_container: jsonData.on_error_container ?? ""

    // Inverse & Others
    property color inverse_surface: jsonData.inverse_surface ?? ""
    property color inverse_on_surface: jsonData.inverse_on_surface ?? ""
    property color inverse_primary: jsonData.inverse_primary ?? ""
    property color outline: jsonData.outline ?? ""
    property color outline_variant: jsonData.outline_variant ?? ""
    property color shadow: jsonData.shadow ?? ""
    property color scrim: jsonData.scrim ?? ""

    property FileView _file: FileView {
        id: color

        path: Qt.resolvedUrl(root.filePath)
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.update(color.text())
        onLoadFailed: e => {
            Logger.warn("UI", `Failed to load colors file: ${e}`);
            root.loaded = true;
        }
    }

    signal updated

    function getBg(): color {
        return bg;
    }

    function getRgb(color: color): string {
        return `${color.r},${color.g},${color.b}`;
    }

    function reload(): void {
        color.reload();
    }

    function update(colors: var) {
        Logger.info("UI", "Loading json colors");
        try {
            root.jsonData = JSON.parse(colors);
        } catch (e) {
            Logger.error("UI", `Failed to load colors : ${e}`);
        } finally {
            root.loaded = true;
            root.updated();
        }
    }
}
