#!/usr/bin/env python3
"""
Phase 3: QML Validation Template
Usage: python validation_host.py [path_to_qml_file]
"""

import sys
import os
import time
import json
from pathlib import Path

from PySide6.QtCore import QObject, Slot, QTimer, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine, QQmlContext


class ValidationReporter(QObject):
    """Receives render status reports from QML"""

    def __init__(self, parent=None):
        super().__init__(parent)
        self.reports = []
        self.errors = []
        self.warnings = []

    @Slot(str, str)
    def reportStatus(self, component, status):
        timestamp = time.strftime("%H:%M:%S")
        report = {
            "timestamp": timestamp,
            "component": component,
            "status": status
        }
        self.reports.append(report)

        if status == "UI_RENDER_FAIL":
            self.errors.append(report)
            print(f"[ERROR][{timestamp}] {component}: {status}")
        elif status == "UI_RENDER_WARN":
            self.warnings.append(report)
            print(f"[WARN][{timestamp}] {component}: {status}")
        else:
            print(f"[OK][{timestamp}] {component}: {status}")


def validate_qml(qml_file_path, components_path=None):
    """
    Validate a QML file

    Args:
        qml_file_path: Path to the QML file to validate
        components_path: Path to qml_components directory (optional)

    Returns:
        dict: Validation results
    """
    # Configure Qt
    os.environ["QT_QUICK_CONTROLS_STYLE"] = "Basic"
    os.environ["QT_LOGGING_RULES"] = "qt.qml.import=false"

    app = QGuiApplication(sys.argv)
    app.setApplicationName("QMLValidationHost")

    reporter = ValidationReporter()
    engine = QQmlApplicationEngine()

    # Expose reporter to QML
    context = engine.rootContext()
    context.setContextProperty("ValidationReporter", reporter)

    # Track errors
    qml_errors = []

    def on_warnings(errors):
        for error in errors:
            qml_errors.append({
                "message": error.toString(),
                "line": error.line(),
                "column": error.column()
            })

    engine.warnings.connect(on_warnings)

    # Add import paths
    qml_file = Path(qml_file_path).resolve()
    project_root = qml_file.parent

    if components_path:
        engine.addImportPath(str(Path(components_path).resolve()))
    else:
        # Try to find qml_components in parent directories
        for parent in [project_root, project_root.parent, project_root.parent.parent]:
            comp_path = parent / "qml_components"
            if comp_path.exists():
                engine.addImportPath(str(parent))
                break

    # Load QML
    print(f"[INFO] Loading QML: {qml_file}")
    engine.load(QUrl.fromLocalFile(str(qml_file)))

    if not engine.rootObjects():
        print("[FATAL] Failed to load QML")
        return {
            "qml_load_success": False,
            "qml_errors": qml_errors,
            "overall_status": "FAIL"
        }

    window = engine.rootObjects()[0]

    # Wait for window to be visible
    def check_window():
        if window.isVisible():
            finalize()
        else:
            QTimer.singleShot(100, check_window)

    results = {}

    def finalize():
        results["start_time"] = time.strftime("%Y-%m-%d %H:%M:%S")
        results["qml_load_success"] = True
        results["window_visible"] = window.isVisible()
        results["window_size_valid"] = window.width() > 0 and window.height() > 0
        results["window_width"] = window.width()
        results["window_height"] = window.height()
        results["components_total"] = len(reporter.reports)
        results["components_ok"] = len([r for r in reporter.reports if r["status"] == "UI_RENDER_OK"])
        results["components_warn"] = len(reporter.warnings)
        results["components_fail"] = len(reporter.errors)
        results["errors"] = reporter.errors
        results["warnings"] = reporter.warnings
        results["overall_status"] = "FAIL" if reporter.errors else ("WARN" if reporter.warnings else "OK")
        results["end_time"] = time.strftime("%Y-%m-%d %H:%M:%S")

        print("\n" + "="*60)
        print("Validation Report")
        print("="*60)
        print(f"QML Load Success: {results['qml_load_success']}")
        print(f"Window Visible: {results['window_visible']}")
        print(f"Window Size: {results['window_width']}x{results['window_height']}")
        print(f"Components: {results['components_ok']} OK, {results['components_warn']} WARN, {results['components_fail']} FAIL")
        print(f"Overall Status: {results['overall_status']}")
        print("="*60)

        QTimer.singleShot(500, app.quit)

    QTimer.singleShot(500, check_window)
    app.exec()

    return results


def main():
    if len(sys.argv) < 2:
        print("Usage: python validation_host.py <path_to_qml_file>")
        print("       python validation_host.py <path_to_qml_file> <path_to_qml_components>")
        sys.exit(1)

    qml_file = sys.argv[1]
    components_path = sys.argv[2] if len(sys.argv) > 2 else None

    if not os.path.exists(qml_file):
        print(f"[FATAL] QML file not found: {qml_file}")
        sys.exit(1)

    results = validate_qml(qml_file, components_path)

    # Save report
    report_file = Path(qml_file).parent / "validation_report.json"
    with open(report_file, 'w', encoding='utf-8') as f:
        json.dump(results, f, indent=2, default=str)
    print(f"[INFO] Report saved to: {report_file}")

    sys.exit(0 if results["overall_status"] == "OK" else 1)


if __name__ == "__main__":
    main()
