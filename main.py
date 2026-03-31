#!/usr/bin/env python3
"""
科研用上位机 - 主入口
"""

import os
import sys
from pathlib import Path
from datetime import datetime

from PySide6.QtCore import QUrl, QTimer
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from bridge.serial_bridge import SerialBridge
from utils.logger import logger

os.environ["QT_QUICK_CONTROLS_STYLE"] = "Basic"


def main():
    app = QGuiApplication(sys.argv)
    app.setApplicationName("科研用上位机")

    logger.info("应用启动")

    engine = QQmlApplicationEngine()

    project_root = Path(__file__).parent
    ui_path = project_root / "ui" / "qml"
    engine.addImportPath(str(ui_path))

    serial_bridge = SerialBridge()
    engine.rootContext().setContextProperty("serialBridge", serial_bridge)

    qml_file = ui_path / "MainWindow.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))

    if not engine.rootObjects():
        logger.error("Failed to load QML")
        return -1

    window = engine.rootObjects()[0]

    def update_clock():
        now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        clock_label = window.findChild(object, "clockLabel")
        if clock_label:
            clock_label.setProperty("text", now)

    timer = QTimer()
    timer.timeout.connect(update_clock)
    timer.start(1000)

    serial_bridge.scan_ports()

    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
