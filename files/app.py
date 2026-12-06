"""Application entry point."""

from __future__ import annotations

import logging
import os
import sys
import traceback
from logging.handlers import RotatingFileHandler
from pathlib import Path

from PySide6.QtCore import QLockFile, Qt
from PySide6.QtGui import QFont, QIcon
from PySide6.QtWidgets import QApplication, QMessageBox

from playlist_downloader import __app_name__, __version__
from playlist_downloader.core.components import ComponentManager
from playlist_downloader.core.settings import SettingsManager
from playlist_downloader.gui.icons import app_icon
from playlist_downloader.gui.main_window import MainWindow
from playlist_downloader.gui.theme import build_stylesheet
from playlist_downloader.paths import CACHE_DIR, LOG_DIR


def _configure_logging() -> None:
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    handler = RotatingFileHandler(
        LOG_DIR / "app.log",
        maxBytes=2 * 1024 * 1024,
        backupCount=3,
        encoding="utf-8",
    )
    handler.setFormatter(
        logging.Formatter("%(asctime)s | %(levelname)s | %(name)s | %(message)s")
    )
    logging.basicConfig(level=logging.INFO, handlers=[handler])
    logging.getLogger("urllib3").setLevel(logging.WARNING)


def _set_windows_app_id() -> None:
    if os.name != "nt":
        return
    try:
        import ctypes

        ctypes.windll.shell32.SetCurrentProcessExplicitAppUserModelID(
            "PlaylistDownloader.Exporter.1"
        )
    except Exception:
        pass


def _install_exception_hook() -> None:
    original_hook = sys.excepthook

    def handle(exc_type, exc_value, exc_traceback) -> None:
        if issubclass(exc_type, KeyboardInterrupt):
            original_hook(exc_type, exc_value, exc_traceback)
            return
        text = "".join(traceback.format_exception(exc_type, exc_value, exc_traceback))
        logging.error("Unhandled exception:\n%s", text)
        try:
            box = QMessageBox()
            box.setWindowTitle("Неожиданная ошибка")
            box.setIcon(QMessageBox.Icon.Critical)
            box.setText("Программа столкнулась с ошибкой, но продолжит работу.")
            box.setDetailedText(text[-5000:])
            box.exec()
        except Exception:
            pass

    sys.excepthook = handle


def main() -> int:
    _set_windows_app_id()
    _configure_logging()
    _install_exception_hook()

    app = QApplication(sys.argv)
    app.setApplicationName(__app_name__)
    app.setApplicationDisplayName(__app_name__)
    app.setOrganizationName("PlaylistStudio")
    app.setApplicationVersion(__version__)
    app.setWindowIcon(app_icon())
    app.setStyle("Fusion")
    font = QFont("Segoe UI Variable Text")
    if not font.exactMatch():
        font = QFont("Segoe UI")
    font.setPointSize(10)
    app.setFont(font)
    app.setStyleSheet(build_stylesheet())

    lock = QLockFile(str(CACHE_DIR / "application.lock"))
    lock.setStaleLockTime(30_000)
    if not lock.tryLock(150):
        QMessageBox.information(
            None,
            "Playlist Downloader уже запущен",
            "Приложение уже открыто. Найдите его окно на панели задач.",
        )
        return 0

    settings = SettingsManager()
    components = ComponentManager()
    window = MainWindow(settings, components)
    window.show()
    exit_code = app.exec()
    lock.unlock()
    return exit_code


if __name__ == "__main__":
    raise SystemExit(main())
