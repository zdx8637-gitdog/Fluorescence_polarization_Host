# 光源稳定性监测Tab功能实施计划

## 需求分析

### 功能需求
1. 新增"稳定性监测"Tab
2. 点击按钮下发 `start2` 指令开始连续采集
3. 每秒提取第一组数据（分号分隔格式）
4. 实时绘制折线图，X轴为时间（秒），Y轴为读数值
5. 初始显示范围60秒，超过40秒时窗口滚动，保持20秒后续空白
6. 可通过 `stop` 指令停止采集
7. 支持导出CSV数据

### 数据格式
- 串口返回：`15186;0`（取第一组数据15186）
- 采集间隔：1秒

---

## 实施步骤

### 阶段1: 后端逻辑开发

#### 1.1 扩展 SerialBridge 类
**文件**: `bridge/serial_bridge.py`

新增功能：
- 添加稳定性监测数据缓冲区（时间戳+数值）
- 添加采集状态标志
- 添加数据点信号
- 实现 `start_stability_monitor()` 和 `stop_stability_monitor()` 方法

```python
# 新增信号
stability_data_point = Signal(float, float)  # timestamp, value
stability_monitor_started = Signal()
stability_monitor_stopped = Signal()

# 新增方法
@Slot()
def start_stability_monitor(self):
    """开始稳定性监测"""
    pass

@Slot()
def stop_stability_monitor(self):
    """停止稳定性监测"""
    pass
```

#### 1.2 添加稳定性监测状态管理
- 添加 `_stability_buffer: List[Tuple[float, int]]` 存储时间戳和数值
- 添加 `_stability_monitoring: bool` 监测状态标志
- 添加 `_stability_start_time: float` 记录开始时间

#### 1.3 修改数据解析逻辑
在 `_parse_realtime_data` 方法中：
- 检测是否处于稳定性监测模式
- 提取第一组数据（分号前）
- 计算相对时间戳（秒）
- 发射 `stability_data_point` 信号

#### 1.4 添加CSV导出功能
```python
@Slot(str, result=bool)
def export_stability_data(self, file_path: str) -> bool:
    """导出稳定性数据到CSV"""
    pass
```

---

### 阶段2: QML前端开发

#### 2.1 创建稳定性监测Tab视图
**文件**: `ui/qml/MainWindow.qml`

在 `tabLoader` 的 model 中添加 "稳定性监测"：
```qml
item.model = ["实时数据", "历史数据", "图像结果", "系统日志", "偏振测量", "稳定性监测"]
```

#### 2.2 创建图表组件
由于项目已有Qt Quick环境，使用 `QtCharts` 模块：

```qml
import QtCharts 6.0

ChartView {
    id: stabilityChart
    antialiasing: true
    animationOptions: ChartView.NoAnimation
    
    LineSeries {
        id: stabilitySeries
        name: "光源读数"
        axisX: ValueAxis {
            id: axisX
            min: 0
            max: 60
            labelFormat: "%d s"
            titleText: "时间 (秒)"
        }
        axisY: ValueAxis {
            id: axisY
            titleText: "读数值"
        }
    }
}
```

#### 2.3 实现UI布局
- **顶部**: 标题和说明
- **中部**: 图表区域（ChartView）
- **底部**: 控制按钮（开始、停止、导出CSV）
- **状态栏**: 显示采集状态、数据点数、当前值

#### 2.4 实现图表滚动逻辑
```javascript
// 当数据超过40秒时，调整X轴范围
if (currentTime > 40) {
    axisX.min = currentTime - 40
    axisX.max = currentTime + 20  // 保持20秒空白
}
```

---

### 阶段3: 数据流整合

#### 3.1 后端数据流
1. `start_stability_monitor()` → 下发 `start2` → 设置 `_stability_monitoring = true`
2. 收到数据 → `_parse_realtime_data()` → 提取数值 → `stability_data_point.emit(timestamp, value)`
3. `stop_stability_monitor()` → 下发 `stop` → 设置 `_stability_monitoring = false`

#### 3.2 前端数据流
1. 点击"开始" → `serialBridge.start_stability_monitor()`
2. 收到 `stability_data_point` → `stabilitySeries.append(timestamp, value)`
3. 更新图表范围 → 调整 `axisX.min/max`
4. 点击"停止" → `serialBridge.stop_stability_monitor()`
5. 点击"导出" → `serialBridge.export_stability_data(filePath)`

---

## 文件变更清单

| 文件 | 操作 | 说明 |
|------|------|------|
| `bridge/serial_bridge.py` | 修改 | 添加稳定性监测功能 |
| `ui/qml/MainWindow.qml` | 修改 | 添加稳定性监测Tab和图表 |

---

## 详细代码变更

### 1. bridge/serial_bridge.py 变更

在 `__init__` 方法中添加：
```python
self._stability_buffer = []  # [(timestamp, value), ...]
self._stability_monitoring = False
self._stability_start_time = 0.0
```

添加新信号：
```python
stability_data_point = Signal(float, float)
stability_monitor_started = Signal()
stability_monitor_stopped = Signal()
```

添加新方法：
```python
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
```

修改 `_parse_realtime_data` 方法：
```python
def _parse_realtime_data(self, text: str):
    lines = text.split('\n')
    for line in lines:
        line = line.strip()
        if not line:
            continue
        
        # 稳定性监测数据处理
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
        
        # 偏振测量数据处理（原有逻辑）
        if self._current_polarization_button:
            # ... 原有代码 ...
        
        # 实时数据处理（原有逻辑）
        parts = line.split(',')
        # ... 原有代码 ...
```

### 2. ui/qml/MainWindow.qml 变更

在 `tabLoader` 中修改 model：
```qml
Loader {
    id: tabLoader
    source: "components/tabs/radio_tabs_box_style.qml"
    Layout.fillWidth: true
    onLoaded: {
        item.model = ["实时数据", "历史数据", "图像结果", "系统日志", "偏振测量", "稳定性监测"]
        item.currentIndex = 0
        item.sizeVariant = "md"
        item.styleVariant = "box"
    }
}
```

在 `StackLayout` 中添加稳定性监测视图（在 polarizationView 之后）：
```qml
import QtCharts 6.0

Rectangle {
    id: stabilityView
    color: "transparent"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        Label {
            text: "光源稳定性监测"
            font.pixelSize: 14
            font.weight: Font.Bold
            color: "#1f2937"
        }

        Label {
            text: "实时监测光源读数随时间的变化（每秒采集一次）"
            font.pixelSize: 12
            color: "#6b7280"
        }

        // 图表区域
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#ffffff"
            border.color: "#e5e7eb"
            border.width: 1

            ChartView {
                id: stabilityChart
                anchors.fill: parent
                anchors.margins: 8
                antialiasing: true
                animationOptions: ChartView.NoAnimation
                backgroundColor: "#ffffff"
                legend.visible: false

                LineSeries {
                    id: stabilitySeries
                    name: "光源读数"
                    color: "#3b82f6"
                    width: 2
                    axisX: ValueAxis {
                        id: axisX
                        min: 0
                        max: 60
                        labelFormat: "%d"
                        titleText: "时间 (秒)"
                        labelsColor: "#374151"
                        gridLineColor: "#e5e7eb"
                    }
                    axisY: ValueAxis {
                        id: axisY
                        titleText: "读数值"
                        labelsColor: "#374151"
                        gridLineColor: "#e5e7eb"
                    }
                }
            }
        }

        // 状态栏
        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Label {
                id: stabilityStatusLabel
                text: "状态: 待机"
                font.pixelSize: 12
                color: "#6b7280"
            }

            Label {
                id: stabilityCountLabel
                text: "数据点数: 0"
                font.pixelSize: 12
                color: "#6b7280"
            }

            Label {
                id: stabilityCurrentValueLabel
                text: "当前值: --"
                font.pixelSize: 12
                color: "#6b7280"
            }

            Item {
                Layout.fillWidth: true
            }
        }

        // 控制按钮
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Loader {
                id: stabilityStartBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.preferredWidth: 100
                onLoaded: {
                    item.text = "开始"
                    item.sizeVariant = "md"
                    item.styleVariant = "default"
                    item.colorVariant = "success"
                }
                Connections {
                    target: stabilityStartBtnLoader.item
                    function onClicked() {
                        if (serialBridge) {
                            serialBridge.start_stability_monitor()
                        }
                    }
                }
            }

            Loader {
                id: stabilityStopBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.preferredWidth: 100
                onLoaded: {
                    item.text = "停止"
                    item.sizeVariant = "md"
                    item.styleVariant = "default"
                    item.colorVariant = "error"
                }
                Connections {
                    target: stabilityStopBtnLoader.item
                    function onClicked() {
                        if (serialBridge) {
                            serialBridge.stop_stability_monitor()
                        }
                    }
                }
            }

            Loader {
                id: stabilityClearBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.preferredWidth: 100
                onLoaded: {
                    item.text = "清空"
                    item.sizeVariant = "md"
                    item.styleVariant = "outline"
                    item.colorVariant = "neutral"
                }
                Connections {
                    target: stabilityClearBtnLoader.item
                    function onClicked() {
                        stabilitySeries.clear()
                        axisX.min = 0
                        axisX.max = 60
                        axisY.min = 0
                        axisY.max = 100
                        stabilityStatusLabel.text = "状态: 待机"
                        stabilityCountLabel.text = "数据点数: 0"
                        stabilityCurrentValueLabel.text = "当前值: --"
                    }
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Loader {
                id: stabilityExportBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.preferredWidth: 120
                onLoaded: {
                    item.text = "导出CSV"
                    item.sizeVariant = "md"
                    item.styleVariant = "default"
                    item.colorVariant = "primary"
                }
                Connections {
                    target: stabilityExportBtnLoader.item
                    function onClicked() {
                        if (serialBridge) {
                            var timestamp = Qt.formatDateTime(new Date(), "yyyyMMdd_hhmmss")
                            var fileName = "stability_data_" + timestamp + ".csv"
                            var filePath = "D:/" + fileName  // 默认保存到D盘根目录
                            serialBridge.export_stability_data(filePath)
                        }
                    }
                }
            }
        }
    }
}
```

在 `Connections` 中添加信号处理：
```qml
Connections {
    target: serialBridge
    // 原有信号处理...
    
    function onStability_data_point(timestamp, value) {
        stabilitySeries.append(timestamp, value)
        
        // 更新Y轴范围
        if (value > axisY.max) {
            axisY.max = value * 1.1
        }
        if (value < axisY.min || axisY.min === 0) {
            axisY.min = value * 0.9
        }
        
        // 当时间超过40秒时，调整X轴范围
        if (timestamp > 40) {
            axisX.min = timestamp - 40
            axisX.max = timestamp + 20  // 保持20秒空白
        }
        
        // 更新状态显示
        stabilityCountLabel.text = "数据点数: " + stabilitySeries.count
        stabilityCurrentValueLabel.text = "当前值: " + value.toFixed(0)
    }
    
    function onStability_monitor_started() {
        stabilityStatusLabel.text = "状态: 监测中..."
        stabilitySeries.clear()
        axisX.min = 0
        axisX.max = 60
    }
    
    function onStability_monitor_stopped() {
        stabilityStatusLabel.text = "状态: 已停止"
    }
}
```

---

## 验证标准

1. **功能验证**
   - [ ] Tab栏显示"稳定性监测"
   - [ ] 点击"开始"下发start2指令并开始作图
   - [ ] 每秒采集一个数据点并更新图表
   - [ ] 超过40秒时图表窗口自动滚动
   - [ ] 点击"停止"下发stop指令并停止采集
   - [ ] 点击"导出CSV"生成CSV文件

2. **图表验证**
   - [ ] X轴初始范围0-60秒
   - [ ] 超过40秒后X轴范围变为 (当前时间-40) 到 (当前时间+20)
   - [ ] Y轴根据数据自动调整
   - [ ] 图表不填满区域，保持20秒空白

3. **数据验证**
   - [ ] 正确解析 `value1;value2` 格式，取第一组数据
   - [ ] CSV文件格式正确（时间、读数值两列）

---

## 执行顺序

1. **步骤1**: 修改 `bridge/serial_bridge.py`，添加稳定性监测逻辑
2. **步骤2**: 修改 `ui/qml/MainWindow.qml`，添加Tab、图表和UI
3. **步骤3**: 测试验证功能
