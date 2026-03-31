"""
日志工具模块
"""
import logging
import sys
from datetime import datetime
from pathlib import Path
from PySide6.QtCore import QObject, Signal


class Logger(QObject):
    log_message = Signal(str)

    _instance = None

    def __new__(cls, *args, **kwargs):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
        return cls._instance

    def __init__(self, log_dir: str = None):
        if hasattr(self, '_initialized') and self._initialized:
            return
        super().__init__()
        self._initialized = True

        self.logger = logging.getLogger("SerialApp")
        self.logger.setLevel(logging.DEBUG)

        console_handler = logging.StreamHandler(sys.stdout)
        console_handler.setLevel(logging.INFO)
        console_format = logging.Formatter('[%(asctime)s] %(levelname)s: %(message)s', '%Y-%m-%d %H:%M:%S')
        console_handler.setFormatter(console_format)
        self.logger.addHandler(console_handler)

        if log_dir:
            log_path = Path(log_dir)
            log_path.mkdir(parents=True, exist_ok=True)
            log_file = log_path / f"app_{datetime.now().strftime('%Y%m%d')}.log"
            file_handler = logging.FileHandler(log_file, encoding='utf-8')
            file_handler.setLevel(logging.DEBUG)
            file_format = logging.Formatter('[%(asctime)s] %(levelname)s [%(filename)s:%(lineno)d]: %(message)s', '%Y-%m-%d %H:%M:%S')
            file_handler.setFormatter(file_format)
            self.logger.addHandler(file_handler)

    def info(self, message: str):
        self.logger.info(message)
        self.log_message.emit(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] INFO: {message}")

    def warning(self, message: str):
        self.logger.warning(message)
        self.log_message.emit(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] WARNING: {message}")

    def error(self, message: str):
        self.logger.error(message)
        self.log_message.emit(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] ERROR: {message}")

    def debug(self, message: str):
        self.logger.debug(message)

    def log(self, message: str, level: str = "INFO"):
        level = level.upper()
        if level == "INFO":
            self.info(message)
        elif level == "WARNING":
            self.warning(message)
        elif level == "ERROR":
            self.error(message)
        elif level == "DEBUG":
            self.debug(message)
        else:
            self.info(message)


logger = Logger()
