# 新增偏振测量Tab功能实施计划

## 需求分析

### 功能需求
1. 在数据区新增一个Tab，命名为"偏振测量"
2. Tab内包含4个按钮：IHH、IHV、IVH、IVV
3. 每个按钮功能相同：
   - 点击后下发 `start1` 指令
   - 采集20个数据点
   - 解析数据格式：`value1;value2`（分号分隔，取第一组数据）
   - 计算20个数据的平均值
   - 显示在按钮后方的可复制文本框中

### 数据格式
- 串口返回数据格式：`15186;0`（第一组数据;第二组数据）
- 只需使用第一组数据（分号前的数值）

---

## 实施步骤

### 阶段1: 后端逻辑开发

#### 1.1 扩展 SerialBridge 类
**文件**: `bridge/serial_bridge.py`

新增功能：
- 添加偏振测量数据缓存（每个按钮独立缓存）
- 添加采集计数器
- 添加平均值计算信号
- 实现 `start_polarization_measurement(button_name)` 方法
- 修改数据解析逻辑，支持偏振测量模式

```python
# 新增属性和信号
polarization_data_ready = Signal(str, float)  # button_name, average_value
polarization_progress = Signal(str, int)       # button_name, count

# 新增方法
@Slot(str)
def start_polarization_measurement(self, button_name: str):
    """开始偏振测量，采集20个数据并计算平均值"""
    pass
```

#### 1.2 添加偏振测量状态管理
**文件**: `bridge/serial_bridge.py`

- 添加 `_polarization_buffers: Dict[str, List[int]]` 存储4个按钮的采集数据
- 添加 `_polarization_active: Dict[str, bool]` 标记哪个按钮正在采集
- 添加 `_current_polarization_button: str` 当前活动的按钮

---

### 阶段2: QML前端开发

#### 2.1 创建偏振测量Tab视图
**文件**: `ui/qml/MainWindow.qml`

在 `tabLoader` 的 model 中添加 "偏振测量"：
```qml
item.model = ["实时数据", "历史数据", "图像结果", "系统日志", "偏振测量"]
```

在 `StackLayout` 中添加新的 Rectangle 作为偏振测量视图：
- 4行布局，每行包含：按钮 + 可复制的显示框
- 按钮名称：IHH、IHV、IVH、IVV
- 显示框使用 TextField（支持选择和复制）

#### 2.2 实现按钮交互逻辑
- 点击按钮调用 `serialBridge.start_polarization_measurement(button_name)`
- 显示采集进度（如："采集中... 5/20"）
- 采集完成后显示平均值

#### 2.3 实现数据显示框
- 使用 TextField 组件
- 设置 `readOnly: true` 但 `selectByMouse: true`
- 绑定到后端传来的平均值数据

---

### 阶段3: 数据流整合

#### 3.1 修改数据解析逻辑
**文件**: `bridge/serial_bridge.py`

在 `_parse_realtime_data` 方法中：
- 检测是否处于偏振测量模式
- 如果是，将数据存入对应按钮的缓冲区
- 当缓冲区达到20个数据时，计算平均值并发射信号

```python
def _parse_realtime_data(self, text: str):
    # 现有逻辑...
    
    # 新增：偏振测量数据处理
    if self._current_polarization_button:
        parts = line.split(';')
        if len(parts) >= 1:
            try:
                value = int(parts[0].strip())
                self._add_polarization_data(self._current_polarization_button, value)
            except ValueError:
                pass
```

#### 3.2 添加数据采集完成检测
- 每个按钮独立计数
- 达到20个数据后自动计算平均值
- 发射 `polarization_data_ready` 信号
- 清空该按钮的缓冲区

---

### 阶段4: 信号连接

#### 4.1 QML中连接后端信号
**文件**: `ui/qml/MainWindow.qml`

```qml
Connections {
    target: serialBridge
    function onPolarization_data_ready(button_name, average_value) {
        // 更新对应按钮的显示框
        updatePolarizationResult(button_name, average_value)
    }
    function onPolarization_progress(button_name, count) {
        // 更新进度显示
        updatePolarizationProgress(button_name, count)
    }
}
```

---

## 文件变更清单

| 文件 | 操作 | 说明 |
|------|------|------|
| `bridge/serial_bridge.py` | 修改 | 添加偏振测量功能 |
| `ui/qml/MainWindow.qml` | 修改 | 添加偏振测量Tab和UI |

---

## 详细代码变更

### 1. bridge/serial_bridge.py 变更

在 `__init__` 方法中添加：
```python
self._polarization_buffers = {
    "IHH": [],
    "IHV": [],
    "IVH": [],
    "IVV": []
}
self._current_polarization_button = ""
self._polarization_target_count = 20
```

添加新方法：
```python
polarization_data_ready = Signal(str, float)
polarization_progress = Signal(str, int)

@Slot(str)
def start_polarization_measurement(self, button_name: str):
    if button_name not in self._polarization_buffers:
        logger.error(f"未知的偏振按钮: {button_name}")
        return
    
    if not self._connection_model.is_connected():
        logger.warning("未连接，无法开始偏振测量")
        return
    
    # 清空该按钮的缓冲区
    self._polarization_buffers[button_name] = []
    self._current_polarization_button = button_name
    
    logger.info(f"开始偏振测量: {button_name}")
    self.send_start1()

@Slot(str, result=float)
def get_polarization_average(self, button_name: str) -> float:
    buffer = self._polarization_buffers.get(button_name, [])
    if not buffer:
        return 0.0
    return sum(buffer) / len(buffer)
```

修改 `_parse_realtime_data` 方法：
```python
def _parse_realtime_data(self, text: str):
    lines = text.split('\n')
    for line in lines:
        line = line.strip()
        if not line:
            continue
        
        # 偏振测量数据处理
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
                        self.polarization_data_ready.emit(button, average)
                        self._current_polarization_button = ""
                        logger.info(f"{button} 测量完成，平均值: {average:.2f}")
                    continue
                except ValueError:
                    pass
        
        # 原有实时数据处理逻辑...
```

### 2. ui/qml/MainWindow.qml 变更

在 `tabLoader` 中修改 model：
```qml
Loader {
    id: tabLoader
    source: "components/tabs/radio_tabs_box_style.qml"
    Layout.fillWidth: true
    onLoaded: {
        item.model = ["实时数据", "历史数据", "图像结果", "系统日志", "偏振测量"]
        item.currentIndex = 0
        item.sizeVariant = "md"
        item.styleVariant = "box"
    }
}
```

在 `StackLayout` 中添加偏振测量视图（在 logView 之后）：
```qml
Rectangle {
    id: polarizationView
    color: "transparent"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        Label {
            text: "偏振测量"
            font.pixelSize: 14
            font.weight: Font.Bold
            color: "#1f2937"
        }

        Label {
            text: "点击按钮开始测量，每个按钮采集20个数据并计算平均值"
            font.pixelSize: 12
            color: "#6b7280"
        }

        // IHH 行
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Loader {
                id: ihhBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.preferredWidth: 100
                onLoaded: {
                    item.text = "IHH"
                    item.sizeVariant = "md"
                    item.styleVariant = "default"
                    item.colorVariant = "primary"
                }
                Connections {
                    target: ihhBtnLoader.item
                    function onClicked() {
                        if (serialBridge) {
                            serialBridge.start_polarization_measurement("IHH")
                            ihhStatus.text = "采集中..."
                        }
                    }
                }
            }

            TextField {
                id: ihhResult
                Layout.fillWidth: true
                readOnly: true
                selectByMouse: true
                placeholderText: "等待测量..."
                font.pixelSize: 14
            }

            Label {
                id: ihhStatus
                text: ""
                font.pixelSize: 12
                color: "#6b7280"
            }
        }

        // IHV 行
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Loader {
                id: ihvBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.preferredWidth: 100
                onLoaded: {
                    item.text = "IHV"
                    item.sizeVariant = "md"
                    item.styleVariant = "default"
                    item.colorVariant = "primary"
                }
                Connections {
                    target: ihvBtnLoader.item
                    function onClicked() {
                        if (serialBridge) {
                            serialBridge.start_polarization_measurement("IHV")
                            ihvStatus.text = "采集中..."
                        }
                    }
                }
            }

            TextField {
                id: ihvResult
                Layout.fillWidth: true
                readOnly: true
                selectByMouse: true
                placeholderText: "等待测量..."
                font.pixelSize: 14
            }

            Label {
                id: ihvStatus
                text: ""
                font.pixelSize: 12
                color: "#6b7280"
            }
        }

        // IVH 行
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Loader {
                id: ivhBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.preferredWidth: 100
                onLoaded: {
                    item.text = "IVH"
                    item.sizeVariant = "md"
                    item.styleVariant = "default"
                    item.colorVariant = "primary"
                }
                Connections {
                    target: ivhBtnLoader.item
                    function onClicked() {
                        if (serialBridge) {
                            serialBridge.start_polarization_measurement("IVH")
                            ivhStatus.text = "采集中..."
                        }
                    }
                }
            }

            TextField {
                id: ivhResult
                Layout.fillWidth: true
                readOnly: true
                selectByMouse: true
                placeholderText: "等待测量..."
                font.pixelSize: 14
            }

            Label {
                id: ivhStatus
                text: ""
                font.pixelSize: 12
                color: "#6b7280"
            }
        }

        // IVV 行
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Loader {
                id: ivvBtnLoader
                source: "components/buttons/default_buttons.qml"
                Layout.preferredWidth: 100
                onLoaded: {
                    item.text = "IVV"
                    item.sizeVariant = "md"
                    item.styleVariant = "default"
                    item.colorVariant = "primary"
                }
                Connections {
                    target: ivvBtnLoader.item
                    function onClicked() {
                        if (serialBridge) {
                            serialBridge.start_polarization_measurement("IVV")
                            ivvStatus.text = "采集中..."
                        }
                    }
                }
            }

            TextField {
                id: ivvResult
                Layout.fillWidth: true
                readOnly: true
                selectByMouse: true
                placeholderText: "等待测量..."
                font.pixelSize: 14
            }

            Label {
                id: ivvStatus
                text: ""
                font.pixelSize: 12
                color: "#6b7280"
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
```

在 `Connections` 中添加信号处理：
```qml
Connections {
    target: serialBridge
    // 原有信号处理...
    
    function onPolarization_data_ready(button_name, average_value) {
        var valueStr = average_value.toFixed(2)
        switch(button_name) {
            case "IHH":
                ihhResult.text = valueStr
                ihhStatus.text = "完成"
                break
            case "IHV":
                ihvResult.text = valueStr
                ihvStatus.text = "完成"
                break
            case "IVH":
                ivhResult.text = valueStr
                ivhStatus.text = "完成"
                break
            case "IVV":
                ivvResult.text = valueStr
                ivvStatus.text = "完成"
                break
        }
    }
    
    function onPolarization_progress(button_name, count) {
        var statusText = "采集中... " + count + "/20"
        switch(button_name) {
            case "IHH":
                ihhStatus.text = statusText
                break
            case "IHV":
                ihvStatus.text = statusText
                break
            case "IVH":
                ivhStatus.text = statusText
                break
            case "IVV":
                ivvStatus.text = statusText
                break
        }
    }
}
```

---

## 验证标准

1. **功能验证**
   - [ ] Tab栏显示"偏振测量"
   - [ ] 4个按钮（IHH、IHV、IVH、IVV）正常显示
   - [ ] 点击按钮后下发start1指令
   - [ ] 采集20个数据后自动计算平均值
   - [ ] 平均值显示在对应文本框中
   - [ ] 文本框内容可复制

2. **数据验证**
   - [ ] 正确解析 `value1;value2` 格式
   - [ ] 只使用第一组数据（分号前）
   - [ ] 平均值计算正确

3. **并发验证**
   - [ ] 同一时间只能有一个按钮在采集
   - [ ] 各按钮数据独立存储

---

## 执行顺序

1. **步骤1**: 修改 `bridge/serial_bridge.py`，添加偏振测量逻辑
2. **步骤2**: 修改 `ui/qml/MainWindow.qml`，添加Tab和UI
3. **步骤3**: 测试验证功能
