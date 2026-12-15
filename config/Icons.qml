pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services

Singleton {
    readonly property var extIcons: ({
            // Images
            png: "image",
            jpg: "image",
            jpeg: "image",
            webp: "image",
            gif: "gif_box",
            svg: "draw",
            ico: "image",
            bmp: "image",
            avif: "image",
            tiff: "image",
            psd: "brush",
            xcf: "brush",

            // Video
            mp4: "movie",
            mkv: "movie",
            webm: "movie",
            avi: "movie",
            mov: "movie",
            flv: "movie",
            wmv: "movie",
            m4v: "movie",

            // Audio
            mp3: "audio_file",
            flac: "audio_file",
            wav: "audio_file",
            ogg: "audio_file",
            opus: "audio_file",
            m4a: "audio_file",
            aac: "audio_file",
            mid: "music_note",
            midi: "music_note",

            // Archives & Disk Images
            zip: "folder_zip",
            tar: "folder_zip",
            gz: "folder_zip",
            tgz: "folder_zip",
            xz: "folder_zip",
            zst: "folder_zip",
            bz2: "folder_zip",
            "7z": "folder_zip",
            rar: "folder_zip",
            iso: "album",
            img: "album",

            // Packages & Executables
            deb: "package_2",
            rpm: "package_2",
            pkg: "package_2",
            appimage: "package_2",
            flatpak: "package_2",
            apk: "android",
            exe: "terminal",
            msi: "terminal",
            bin: "memory",
            so: "memory",
            dll: "memory",
            wasm: "memory",

            // Documents & Text
            pdf: "picture_as_pdf",
            doc: "article",
            docx: "article",
            odt: "article",
            rtf: "article",
            xls: "table_chart",
            xlsx: "table_chart",
            ods: "table_chart",
            csv: "table_chart",
            tsv: "table_chart",
            ppt: "slideshow",
            pptx: "slideshow",
            odp: "slideshow",
            md: "markdown",
            mdx: "markdown",
            txt: "notes",
            log: "receipt_long",
            tex: "functions",
            epub: "book",

            // Code
            qml: "code",
            js: "javascript",
            mjs: "javascript",
            cjs: "javascript",
            ts: "code",
            tsx: "code",
            jsx: "code",
            py: "code",
            rs: "code",
            go: "code",
            c: "code",
            cpp: "code",
            h: "code",
            hpp: "code",
            java: "code",
            kt: "code",
            cs: "code",
            rb: "code",
            php: "code",
            lua: "code",
            zig: "code",
            swift: "code",
            dart: "code",
            sql: "database",
            db: "database",
            sqlite: "database",
            sqlite3: "database",
            html: "html",
            htm: "html",
            css: "css",
            scss: "css",
            sass: "css",

            // Shell & Scripts
            sh: "terminal",
            bash: "terminal",
            zsh: "terminal",
            fish: "terminal",
            ps1: "terminal",
            bat: "terminal",

            // Config & Data
            json: "data_object",
            jsonc: "data_object",
            json5: "data_object",
            yaml: "settings",
            yml: "settings",
            toml: "settings",
            ini: "settings",
            conf: "settings",
            cfg: "settings",
            env: "key",
            xml: "code_blocks",
            nix: "settings",
            lock: "lock",

            // Fonts
            ttf: "font_download",
            otf: "font_download",
            woff: "font_download",
            woff2: "font_download",

            // 3D / CAD
            obj: "view_in_ar",
            stl: "view_in_ar",
            glb: "view_in_ar",
            gltf: "view_in_ar",
            blend: "view_in_ar"
        })
}
