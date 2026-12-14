#!/usr/bin/env python3
"""System tray test app (PySide6) with a menu full of test actions.

Run: python systray.py
"""
import sys

from PySide6.QtGui import QAction, QActionGroup, QColor, QIcon, QPainter, QPixmap
from PySide6.QtWidgets import QApplication, QMenu, QSystemTrayIcon


def make_icon(color: str = "#4C8BF5") -> QIcon:
    pixmap = QPixmap(64, 64)
    pixmap.fill(QColor("transparent"))
    painter = QPainter(pixmap)
    painter.setRenderHint(QPainter.Antialiasing)
    painter.setBrush(QColor(color))
    painter.setPen(QColor("#2A5BB5"))
    painter.drawEllipse(4, 4, 56, 56)
    painter.end()
    return QIcon(pixmap)


def add_radio_group(menu: QMenu, labels: list[str], checked: int, on_change) -> QActionGroup:
    """Add mutually exclusive (radio-style) checkable actions to a menu."""
    group = QActionGroup(menu)
    group.setExclusive(True)
    for i, label in enumerate(labels):
        action = QAction(label, menu, checkable=True)
        action.setChecked(i == checked)
        group.addAction(action)
        menu.addAction(action)
    group.triggered.connect(lambda a: on_change(a.text()))
    return group


def main() -> int:
    app = QApplication(sys.argv)
    app.setQuitOnLastWindowClosed(False)

    if not QSystemTrayIcon.isSystemTrayAvailable():
        print("System tray is not available on this system.", file=sys.stderr)
        return 1

    tray = QSystemTrayIcon(make_icon(), parent=app)
    tray.setToolTip("Tray test app")
    menu = QMenu()

    # --- Plain actions -------------------------------------------------
    menu.addSection("Actions")  # section header (may render as a separator on some hosts)

    notify = QAction("Show notification", menu)
    notify.triggered.connect(
        lambda: tray.showMessage("Hello", "Tray notification test.", QSystemTrayIcon.Information, 3000)
    )
    menu.addAction(notify)

    # Action whose label changes when triggered
    toggle_label = QAction("Pause", menu)
    state = {"paused": False}

    def toggle_pause():
        state["paused"] = not state["paused"]
        toggle_label.setText("Resume" if state["paused"] else "Pause")
        print("paused =", state["paused"])

    toggle_label.triggered.connect(toggle_pause)
    menu.addAction(toggle_label)

    # Action with a theme icon (falls back to nothing if missing)
    themed = QAction(QIcon.fromTheme("folder-open"), "Themed icon action", menu)
    themed.triggered.connect(lambda: print("themed icon action"))
    menu.addAction(themed)

    # Disabled action
    disabled = QAction("Disabled action", menu)
    disabled.setEnabled(False)
    menu.addAction(disabled)

    # --- Checkboxes ----------------------------------------------------
    menu.addSection("Checkboxes")

    enable = QAction("Enable feature", menu, checkable=True)
    enable.setChecked(True)
    enable.toggled.connect(lambda on: print("Enable feature:", on))
    menu.addAction(enable)

    dark = QAction("Dark mode", menu, checkable=True)
    dark.toggled.connect(lambda on: print("Dark mode:", on))
    menu.addAction(dark)

    # Checkbox that controls another action's enabled state
    master = QAction("Unlock the item below", menu, checkable=True)
    dependent = QAction("Dependent action", menu)
    dependent.setEnabled(False)
    dependent.triggered.connect(lambda: print("dependent action triggered"))
    master.toggled.connect(dependent.setEnabled)
    menu.addAction(master)
    menu.addAction(dependent)

    # Checkbox that swaps the tray icon colour
    recolor = QAction("Red icon", menu, checkable=True)
    recolor.toggled.connect(lambda on: tray.setIcon(make_icon("#E5484D" if on else "#4C8BF5")))
    menu.addAction(recolor)

    # --- Radio buttons -------------------------------------------------
    menu.addSection("Radio buttons")
    level_group = add_radio_group(
        menu, ["Low", "Medium", "High"], 1, lambda t: print("Level:", t)
    )

    # --- Submenus ------------------------------------------------------
    menu.addSection("Submenus")

    sub = menu.addMenu("Submenu")
    sub.addAction("Sub item 1").triggered.connect(lambda: print("sub item 1"))
    sub.addAction("Sub item 2").triggered.connect(lambda: print("sub item 2"))
    sub_check = QAction("Sub checkbox", sub, checkable=True)
    sub_check.toggled.connect(lambda on: print("Sub checkbox:", on))
    sub.addAction(sub_check)
    sub.addSeparator()
    nested = sub.addMenu("Nested submenu")
    mode_group = add_radio_group(
        nested, ["Mode A", "Mode B", "Mode C"], 0, lambda t: print("Mode:", t)
    )

    # --- Quit ----------------------------------------------------------
    menu.addSeparator()
    quit_action = QAction("Quit", menu)
    quit_action.triggered.connect(app.quit)
    menu.addAction(quit_action)

    tray.setContextMenu(menu)

    def on_activated(reason: QSystemTrayIcon.ActivationReason) -> None:
        names = {
            QSystemTrayIcon.Trigger: "left click",
            QSystemTrayIcon.DoubleClick: "double click",
            QSystemTrayIcon.MiddleClick: "middle click",
            QSystemTrayIcon.Context: "context (right click)",
        }
        print("Tray activated:", names.get(reason, reason))

    tray.activated.connect(on_activated)
    tray.show()

    # Keep references so groups aren't garbage collected
    app._keep = (menu, level_group, mode_group)
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())