"""
连接状态数据模型
"""
from enum import Enum
from typing import Optional
from PySide6.QtCore import QObject, Signal, Property


class ConnectionState(Enum):
    DISCONNECTED = "disconnected"
    CONNECTING = "connecting"
    CONNECTED = "connected"
    ERROR = "error"


class ConnectionModel(QObject):
    state_changed = Signal()
    device_name_changed = Signal()
    error_message_changed = Signal()

    def __init__(self):
        super().__init__()
        self._state: ConnectionState = ConnectionState.DISCONNECTED
        self._device_name: str = ""
        self._port: str = ""
        self._baud_rate: int = 0
        self._error_message: str = ""

    @Property(str, notify=state_changed)
    def state(self) -> str:
        return self._state.value

    @Property(str, notify=device_name_changed)
    def device_name(self) -> str:
        return self._device_name

    @Property(str, notify=error_message_changed)
    def error_message(self) -> str:
        return self._error_message

    @Property(str, constant=False)
    def port(self) -> str:
        return self._port

    @Property(int, constant=False)
    def baud_rate(self) -> int:
        return self._baud_rate

    @Property(str, notify=state_changed)
    def status_color(self) -> str:
        color_map = {
            ConnectionState.DISCONNECTED: "warning",
            ConnectionState.CONNECTING: "info",
            ConnectionState.CONNECTED: "success",
            ConnectionState.ERROR: "error"
        }
        return color_map.get(self._state, "warning")

    @Property(str, notify=state_changed)
    def status_text(self) -> str:
        text_map = {
            ConnectionState.DISCONNECTED: "未连接",
            ConnectionState.CONNECTING: "连接中...",
            ConnectionState.CONNECTED: "已连接",
            ConnectionState.ERROR: "连接错误"
        }
        return text_map.get(self._state, "未知")

    def set_connected(self, port: str, baud_rate: int, device_name: str = ""):
        self._state = ConnectionState.CONNECTED
        self._port = port
        self._baud_rate = baud_rate
        self._device_name = device_name or port
        self._error_message = ""
        self.state_changed.emit()
        self.device_name_changed.emit()

    def set_disconnected(self):
        self._state = ConnectionState.DISCONNECTED
        self._port = ""
        self._baud_rate = 0
        self._device_name = ""
        self._error_message = ""
        self.state_changed.emit()
        self.device_name_changed.emit()

    def set_connecting(self, port: str, baud_rate: int):
        self._state = ConnectionState.CONNECTING
        self._port = port
        self._baud_rate = baud_rate
        self.state_changed.emit()

    def set_error(self, error_message: str):
        self._state = ConnectionState.ERROR
        self._error_message = error_message
        self.state_changed.emit()
        self.error_message_changed.emit()

    def is_connected(self) -> bool:
        return self._state == ConnectionState.CONNECTED
