"""
串口管理服务
"""
import threading
from typing import Optional, List, Tuple
from PySide6.QtCore import QObject, Signal
import serial
import serial.tools.list_ports

import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent.parent))
from utils.logger import logger


class SerialManager(QObject):
    ports_scanned = Signal(list)
    connected = Signal(str)
    disconnected = Signal()
    connection_error = Signal(str)
    data_received = Signal(bytes)

    def __init__(self):
        super().__init__()
        self._serial: Optional[serial.Serial] = None
        self._is_connected: bool = False
        self._current_port: str = ""
        self._current_baud_rate: int = 115200
        self._read_thread: Optional[threading.Thread] = None
        self._stop_read: bool = False

    @property
    def is_connected(self) -> bool:
        return self._is_connected

    @property
    def current_port(self) -> str:
        return self._current_port

    @property
    def current_baud_rate(self) -> int:
        return self._current_baud_rate

    def scan_ports(self) -> List[Tuple[str, str, str]]:
        ports = serial.tools.list_ports.comports()
        port_list = [(port.device, port.description, port.hwid or "") for port in ports]
        logger.info(f"扫描到 {len(port_list)} 个串口")
        self.ports_scanned.emit(port_list)
        return port_list

    def connect(self, port: str, baud_rate: int = 115200, timeout: float = 1.0) -> bool:
        if self._is_connected:
            logger.warning("串口已连接，请先断开")
            return False

        try:
            self._serial = serial.Serial(
                port=port,
                baudrate=baud_rate,
                timeout=timeout,
                write_timeout=timeout
            )
            self._is_connected = True
            self._current_port = port
            self._current_baud_rate = baud_rate

            self._stop_read = False
            self._read_thread = threading.Thread(target=self._read_loop, daemon=True)
            self._read_thread.start()

            logger.info(f"成功连接到 {port} @ {baud_rate}")
            self.connected.emit(port)
            return True

        except serial.SerialException as e:
            error_msg = f"连接失败: {str(e)}"
            logger.error(error_msg)
            self.connection_error.emit(error_msg)
            return False

    def disconnect(self) -> bool:
        if not self._is_connected:
            logger.warning("串口未连接")
            return False

        try:
            self._stop_read = True
            if self._read_thread and self._read_thread.is_alive():
                self._read_thread.join(timeout=2.0)

            if self._serial and self._serial.is_open:
                self._serial.close()

            self._is_connected = False
            self._serial = None
            self._current_port = ""

            logger.info("已断开连接")
            self.disconnected.emit()
            return True

        except Exception as e:
            error_msg = f"断开连接失败: {str(e)}"
            logger.error(error_msg)
            self.connection_error.emit(error_msg)
            return False

    def send_data(self, data: bytes) -> bool:
        if not self._is_connected or not self._serial:
            logger.warning("串口未连接，无法发送数据")
            return False

        try:
            self._serial.write(data)
            logger.debug(f"发送数据: {data.hex()}")
            return True
        except serial.SerialException as e:
            error_msg = f"发送数据失败: {str(e)}"
            logger.error(error_msg)
            self.connection_error.emit(error_msg)
            return False

    def send_string(self, text: str, encoding: str = "utf-8") -> bool:
        return self.send_data(text.encode(encoding))

    def _read_loop(self):
        while not self._stop_read and self._is_connected:
            try:
                if self._serial and self._serial.in_waiting > 0:
                    data = self._serial.read(self._serial.in_waiting)
                    if data:
                        self.data_received.emit(data)
                        logger.debug(f"收到数据: {data.hex()}")
            except serial.SerialException as e:
                if not self._stop_read:
                    error_msg = f"读取数据失败: {str(e)}"
                    logger.error(error_msg)
                    self.connection_error.emit(error_msg)
                    self._is_connected = False
                    self.disconnected.emit()
                break

    def __del__(self):
        self.disconnect()
