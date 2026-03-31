"""
串口桥接类 - 暴露给QML使用
"""
import csv
import time
from typing import List, Dict, Tuple
from PySide6.QtCore import QObject, Signal, Property, Slot

import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent.parent))
from services.serial_manager import SerialManager
from models.connection_model import ConnectionModel
from utils.logger import logger


class SerialBridge(QObject):
    port_list_changed = Signal()
    connection_state_changed = Signal()
    log_message = Signal(str)
    data_received = Signal(str)
    realtime_data_updated = Signal(str, list)
    polarization_data_ready = Signal(str, float, float)
    polarization_progress = Signal(str, int)
    background_measured = Signal(str, float)
    stability_data_point = Signal(float, float)
    stability_monitor_started = Signal()
    stability_monitor_stopped = Signal()
    polarization_calculated = Signal(float, float)
    calculation_error = Signal(str)

    def __init__(self):
        super().__init__()
        self._serial_manager = SerialManager()
        self._connection_model = ConnectionModel()
        self._port_list: List[str] = []
        self._port_info_list: List[Dict] = []
        self._realtime_data: List[List[str]] = []
        self._max_data_rows: int = 100

        self._polarization_buffers = {
            "IHH": [],
            "IHV": [],
            "IVH": [],
            "IVV": [],
            "Background_IHH": [],
            "Background_IHV": [],
            "Background_IVH": [],
            "Background_IVV": []
        }
        self._current_polarization_button = ""
        self._polarization_target_count = 20
        self._background_values = {
            "IHH": 0.0,
            "IHV": 0.0,
            "IVH": 0.0,
            "IVV": 0.0
        }
        self._latest_adjusted_values = {
            "IHH": None,
            "IHV": None,
            "IVH": None,
            "IVV": None
        }

        self._stability_buffer: List[Tuple[float, int]] = []
        self._stability_monitoring = False
        self._stability_start_time = 0.0

        self._serial_manager.ports_scanned.connect(self._on_ports_scanned)
        self._serial_manager.connected.connect(self._on_connected)
        self._serial_manager.disconnected.connect(self._on_disconnected)
        self._serial_manager.connection_error.connect(self._on_connection_error)
        self._serial_manager.data_received.connect(self._on_data_received)

        logger.log_message.connect(self._forward_log)

    @Property(list, notify=port_list_changed)
    def portList(self) -> List[str]:
        return self._port_list

    @Property(list, notify=port_list_changed)
    def portInfoList(self) -> List[Dict]:
        return self._port_info_list

    @Property(bool, notify=connection_state_changed)
    def isConnected(self) -> bool:
        return self._connection_model.is_connected()

    @Property(str, notify=connection_state_changed)
    def statusColor(self) -> str:
        return self._connection_model.status_color

    @Property(str, notify=connection_state_changed)
    def deviceName(self) -> str:
        name = self._connection_model.device_name
        return f"设备名称：{name}" if name else "设备名称：未连接"

    @Property(str, notify=connection_state_changed)
    def statusText(self) -> str:
        return self._connection_model.status_text

    @Property(list, notify=realtime_data_updated)
    def realtimeData(self) -> List[List[str]]:
        return self._realtime_data

    @Slot()
    def scan_ports(self):
        logger.info("开始扫描串口...")
        self._serial_manager.scan_ports()

    @Slot(result=str)
    def get_port_description(self, port_name: str) -> str:
        for info in self._port_info_list:
            if info.get('port') == port_name:
                desc = info.get('description', '')
                if desc:
                    return desc
                return port_name
        return port_name

    @Slot(str, int)
    def connect(self, port: str, baud_rate: int):
        if self._connection_model.is_connected():
            logger.warning("已连接，请先断开")
            return

        logger.info(f"尝试连接 {port} @ {baud_rate}")
        self._connection_model.set_connecting(port, baud_rate)
        self.connection_state_changed.emit()

        success = self._serial_manager.connect(port, baud_rate)
        if not success:
            self._connection_model.set_disconnected()
            self.connection_state_changed.emit()

    @Slot()
    def disconnect(self):
        if not self._connection_model.is_connected():
            logger.warning("未连接")
            return

        logger.info("断开连接...")
        self._serial_manager.disconnect()

    @Slot(bytes)
    def send_data(self, data: bytes):
        return self._serial_manager.send_data(data)

    @Slot(str)
    def send_string(self, text: str):
        return self._serial_manager.send_string(text)

    @Slot()
    def send_start1(self):
        if not self._connection_model.is_connected():
            logger.warning("未连接，无法发送指令")
            return False
        logger.info("发送指令: start1")
        self._realtime_data = []
        self.realtime_data_updated.emit("", [])
        return self._serial_manager.send_string("start1\n")

    @Slot()
    def send_start2(self):
        if not self._connection_model.is_connected():
            logger.warning("未连接，无法发送指令")
            return False
        logger.info("发送指令: start2")
        self._realtime_data = []
        self.realtime_data_updated.emit("", [])
        return self._serial_manager.send_string("start2\n")

    @Slot()
    def send_stop(self):
        if not self._connection_model.is_connected():
            logger.warning("未连接，无法发送指令")
            return False
        logger.info("发送指令: stop")
        return self._serial_manager.send_string("stop\n")

    @Slot()
    def clear_realtime_data(self):
        self._realtime_data = []
        self.realtime_data_updated.emit("", [])

    @Slot(str)
    def start_polarization_measurement(self, button_name: str):
        if button_name not in self._polarization_buffers:
            logger.error(f"未知的偏振按钮: {button_name}")
            return

        if not self._connection_model.is_connected():
            logger.warning("未连接，无法开始偏振测量")
            return

        self._polarization_buffers[button_name] = []
        self._current_polarization_button = button_name

        logger.info(f"开始偏振测量: {button_name}")
        self.send_start1()

    @Slot(str)
    def measure_background_for(self, channel: str):
        if channel not in ["IHH", "IHV", "IVH", "IVV"]:
            logger.error(f"未知的通道: {channel}")
            return

        if not self._connection_model.is_connected():
            logger.warning("未连接，无法测量背景")
            return

        bg_key = f"Background_{channel}"
        self._polarization_buffers[bg_key] = []
        self._current_polarization_button = bg_key

        logger.info(f"开始测量 {channel} 的背景...")
        self.send_start1()

    @Slot()
    def calculate_polarization(self):
        """计算偏振度 P = (IVV - IVH) / (IVV + IVH)"""
        ivv = self._latest_adjusted_values.get("IVV")
        ivh = self._latest_adjusted_values.get("IVH")

        if ivv is None or ivh is None:
            self.calculation_error.emit("错误：请先测量 IVV 和 IVH 通道")
            return

        try:
            if ivv + ivh == 0:
                self.calculation_error.emit("错误：IVV + IVH = 0，无法计算")
                return

            p_value = (ivv - ivh) / (ivv + ivh)
            r_value = (ivv - ivh) / (ivv + 2 * ivh)

            logger.info(f"偏振计算完成: P={p_value:.4f}, r={r_value:.4f}")
            self.polarization_calculated.emit(p_value, r_value)
        except Exception as e:
            self.calculation_error.emit(f"计算错误: {e}")

    @Slot()
    def calculate_anisotropy(self):
        """计算各向异性 r = (IVV - IVH) / (IVV + 2*IVH)"""
        self.calculate_polarization()

    @Slot()
    def start_stability_monitor(self):
        if not self._connection_model.is_connected():
            logger.warning("未连接，无法开始稳定性监测")
            return

        self._stability_buffer = []
        self._stability_monitoring = True
        self._stability_start_time = time.time()

        logger.info("开始稳定性监测...")
        self.stability_monitor_started.emit()
        self.send_start2()

    @Slot()
    def stop_stability_monitor(self):
        if not self._stability_monitoring:
            logger.warning("稳定性监测未运行")
            return

        self._stability_monitoring = False
        logger.info("停止稳定性监测")
        self.stability_monitor_stopped.emit()
        self.send_stop()

    @Slot(str, result=bool)
    def export_stability_data(self, file_path: str) -> bool:
        try:
            with open(file_path, 'w', newline='', encoding='utf-8') as f:
                writer = csv.writer(f)
                writer.writerow(['时间(秒)', '读数值'])
                for timestamp, value in self._stability_buffer:
                    writer.writerow([f"{timestamp:.2f}", value])
            logger.info(f"数据已导出到: {file_path}")
            return True
        except Exception as e:
            logger.error(f"导出数据失败: {e}")
            return False

    def _on_ports_scanned(self, port_list):
        self._port_list = [port[0] for port in port_list]
        self._port_info_list = [
            {
                'port': port[0],
                'description': port[1],
                'hwid': port[2]
            }
            for port in port_list
        ]
        self.port_list_changed.emit()
        if self._port_list:
            port_descs = []
            for info in self._port_info_list:
                desc = info['description'] if info['description'] else info['port']
                port_descs.append(f"{info['port']} ({desc})")
            logger.info(f"可用串口: {', '.join(port_descs)}")
        else:
            logger.info("未发现可用串口")

    def _on_connected(self, port: str):
        baud_rate = self._serial_manager.current_baud_rate
        port_desc = port
        for info in self._port_info_list:
            if info['port'] == port and info['description']:
                port_desc = f"{port} ({info['description']})"
                break
        self._connection_model.set_connected(port, baud_rate, port_desc)
        self.connection_state_changed.emit()
        logger.info(f"已连接到 {port_desc}")

    def _on_disconnected(self):
        self._connection_model.set_disconnected()
        self.connection_state_changed.emit()
        logger.info("连接已断开")

    def _on_connection_error(self, error_message: str):
        self._connection_model.set_error(error_message)
        self.connection_state_changed.emit()
        logger.error(error_message)

    def _on_data_received(self, data: bytes):
        try:
            text = data.decode('utf-8', errors='ignore').strip()
            if text:
                self.data_received.emit(text)
                self._parse_realtime_data(text)
        except Exception as e:
            logger.error(f"解析数据失败: {e}")

    def _parse_realtime_data(self, text: str):
        lines = text.split('\n')
        for line in lines:
            line = line.strip()
            if not line:
                continue

            if self._stability_monitoring:
                parts = line.split(';')
                if len(parts) >= 1:
                    try:
                        value = int(parts[0].strip())
                        timestamp = time.time() - self._stability_start_time
                        self._stability_buffer.append((timestamp, value))
                        self.stability_data_point.emit(timestamp, value)
                        continue
                    except ValueError:
                        pass

            if self._current_polarization_button:
                parts = line.split(';')
                if len(parts) >= 1:
                    try:
                        value = int(parts[0].strip())
                        button = self._current_polarization_button
                        self._polarization_buffers[button].append(value)
                        count = len(self._polarization_buffers[button])
                        self.polarization_progress.emit(button, count)

                        if count >= self._polarization_target_count:
                            average = sum(self._polarization_buffers[button]) / count
                            if button.startswith("Background_"):
                                channel = button.replace("Background_", "")
                                self._background_values[channel] = average
                                self.background_measured.emit(channel, average)
                                logger.info(f"{channel} 背景测量完成: {average:.2f}")
                            else:
                                original_value = average
                                adjusted_value = average - self._background_values[button]
                                self._latest_adjusted_values[button] = adjusted_value
                                self.polarization_data_ready.emit(button, original_value, adjusted_value)
                                logger.info(f"{button} 测量完成，原始值: {original_value:.2f}, 扣除背景后: {adjusted_value:.2f}")
                            self._current_polarization_button = ""
                        continue
                    except ValueError:
                        pass

            parts = line.split(',')
            if len(parts) >= 2:
                try:
                    row = [str(len(self._realtime_data) + 1)] + [p.strip() for p in parts]
                    self._realtime_data.append(row)
                    if len(self._realtime_data) > self._max_data_rows:
                        self._realtime_data = self._realtime_data[-self._max_data_rows:]
                    self.realtime_data_updated.emit(line, self._realtime_data)
                except Exception as e:
                    logger.debug(f"解析行失败: {line}, 错误: {e}")

    def _forward_log(self, message: str):
        self.log_message.emit(message)
