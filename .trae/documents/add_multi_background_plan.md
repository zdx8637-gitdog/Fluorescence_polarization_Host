# 多通道独立背景测量功能实施计划

## 需求分析

### 功能需求
1. 为每个偏振测量通道（IHH、IHV、IVH、IVV）添加独立的背景测量按钮
2. 每个通道的背景值独立存储
3. 测量时扣除各自通道的背景值
4. UI上把背景和对应通道用框分组显示

### 当前状态
- 已有1个Background按钮（作为IHH的背景）
- 需要为IHV、IVH、IVV各添加1个背景按钮
- 共4组：IHH+背景、IHV+背景、IVH+背景、IVV+背景

---

## 实施步骤

### 阶段1: 后端逻辑开发

#### 1.1 扩展 SerialBridge 类
**文件**: `bridge/serial_bridge.py`

修改 `_polarization_buffers`，为每个通道添加背景存储：
```python
self._polarization_buffers = {
    "IHH": [],
    "IHV": [],
    "IVH": [],
    "IVV": [],
    "Background_IHH": [],
    "Background_IHV": [],
    "Background_IV H": [],
    "Background_IVV": []
}
```

添加独立的背景值存储：
```python
self._background_values = {
    "IHH": 0.0,
    "IHV": 0.0,
    "IVH": 0.0,
    "IVV": 0.0
}
```

#### 1.2 修改背景测量方法
```python
@Slot(str)
def measure_background_for(self, channel: str):
    """为指定通道测量背景"""
    # channel: "IHH", "IHV", "IVH", "IVV"
    pass
```

#### 1.3 修改偏振测量逻辑
测量时扣除对应通道的背景值，同时保留原始值：
```python
original_value = average
adjusted_value = average - self._background_values[button]
# 发射信号包含两个值
self.polarization_data_ready.emit(button, original_value, adjusted_value)
```

修改信号定义：
```python
polarization_data_ready = Signal(str, float, float)  # channel, original, adjusted
```

---

### 阶段2: QML前端开发

#### 2.1 重新设计偏振测量Tab布局
**文件**: `ui/qml/MainWindow.qml`

4个分组框，每个包含：
- 背景测量按钮 + 背景值显示
- 偏振测量按钮 + 结果显示

```qml
RowLayout {
    // IHH 组
    Rectangle {
        border.color: "#e5e7eb"
        border.width: 1
        
        ColumnLayout {
            // Background 按钮 + 显示
            // IHH 按钮 + 显示
        }
    }
    
    // IHV 组
    Rectangle { ... }
    
    // IVH 组
    Rectangle { ... }
    
    // IVV 组
    Rectangle { ... }
}
```

#### 2.2 更新信号处理
```qml
function onBackground_measured(channel, average_value) {
    // 更新对应通道的背景显示
}
```

---

## 文件变更清单

| 文件 | 操作 | 说明 |
|------|------|------|
| `bridge/serial_bridge.py` | 修改 | 添加多通道背景存储和测量 |
| `ui/qml/MainWindow.qml` | 修改 | 重新设计UI布局，4组独立显示 |

---

## 详细代码变更

### 1. bridge/serial_bridge.py 变更

修改 `__init__`：
```python
self._polarization_buffers = {
    "IHH": [],
    "IHV": [],
    "IVH": [],
    "IVV": [],
    "Background_IHH": [],
    "Background_IHV": [],
    "Background_IV H": [],
    "Background_IVV": []
}
self._background_values = {
    "IHH": 0.0,
    "IHV": 0.0,
    "IVH": 0.0,
    "IVV": 0.0
}
```

修改背景测量方法：
```python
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
```

修改数据处理逻辑：
```python
if button.startswith("Background_"):
    channel = button.replace("Background_", "")
    self._background_values[channel] = average
    self.background_measured.emit(channel, average)
    logger.info(f"{channel} 背景测量完成: {average:.2f}")
else:
    adjusted_value = average - self._background_values[button]
    self.polarization_data_ready.emit(button, adjusted_value)
    logger.info(f"{button} 测量完成，原始值: {average:.2f}, 扣除背景后: {adjusted_value:.2f}")
```

### 2. ui/qml/MainWindow.qml 变更

重新设计偏振测量Tab：
```qml
Rectangle {
    id: polarizationView
    
    ColumnLayout {
        Label { text: "偏振测量" }
        
        RowLayout {
            spacing: 16
            
            // IHH 组
            Rectangle {
                border.color: "#3b82f6"
                border.width: 2
                radius: 8
                
                ColumnLayout {
                    anchors.margins: 12
                    
                    Label { 
                        text: "IHH 通道"
                        font.bold: true
                        color: "#3b82f6"
                    }
                    
                    RowLayout {
                        Loader { id: bgIhhBtnLoader ... }
                        TextField { id: bgIhhResult ... }
                        Label { id: bgIhhStatus ... }
                    }
                    
                            RowLayout {
                        Loader { id: ihhBtnLoader ... }
                        TextField { id: ihhResultOriginal ... }  // 扣除背景前
                        TextField { id: ihhResultAdjusted ... }  // 扣除背景后
                        Label { id: ihhStatus ... }
                    }
                }
            }
            
            // IHV 组
            Rectangle { ... }
            
            // IVH 组
            Rectangle { ... }
            
            // IVV 组
            Rectangle { ... }
        }
    }
}
```

更新信号处理：
```qml
function onBackground_measured(channel, average_value) {
    var valueStr = average_value.toFixed(2)
    switch(channel) {
        case "IHH":
            bgIhhResult.text = valueStr
            bgIhhStatus.text = "完成"
            break
        case "IHV":
            bgIhvResult.text = valueStr
            bgIhvStatus.text = "完成"
            break
        // ...
    }
}

function onPolarization_data_ready(channel, original_value, adjusted_value) {
    var originalStr = original_value.toFixed(2)
    var adjustedStr = adjusted_value.toFixed(2)
    switch(channel) {
        case "IHH":
            ihhResultOriginal.text = originalStr
            ihhResultAdjusted.text = adjustedStr
            ihhStatus.text = "完成"
            break
        case "IHV":
            ihvResultOriginal.text = originalStr
            ihvResultAdjusted.text = adjustedStr
            ihvStatus.text = "完成"
            break
        // ...
    }
}
```

---

## UI布局示意

```
+----------------------------------------------------------+
|  偏振测量                                                  |
+----------------------------------------------------------+
|  +----------------+  +----------------+  +----------------+  +----------------+ |
|  | [IHH 通道]      |  | [IHV 通道]      |  | [IVH 通道]      |  | [IVV 通道]      | |
|  |                |  |                |  |                |  |                | |
|  | Background     |  | Background     |  | Background     |  | Background     | |
|  | [    值    ]   |  | [    值    ]   |  | [    值    ]   |  | [    值    ]   | |
|  |                |  |                |  |                |  |                | |
|  | IHH            |  | IHV            |  | IVH            |  | IVV            | |
|  | [原始值] [扣除后] |  | [原始值] [扣除后] |  | [原始值] [扣除后] |  | [原始值] [扣除后] | |
|  +----------------+  +----------------+  +----------------+  +----------------+ |
+----------------------------------------------------------+
```

---

## 验证标准

1. **功能验证**
   - [ ] 4个通道都有独立的Background按钮
   - [ ] 每个Background只影响对应通道的测量结果
   - [ ] 各通道背景值独立存储和显示

2. **UI验证**
   - [ ] 4组用边框清晰分组
   - [ ] 每组包含Background和测量按钮
   - [ ] 状态显示正确

3. **数据验证**
   - [ ] IHH测量扣除IHH背景
   - [ ] IHV测量扣除IHV背景
   - [ ] 各通道背景互不干扰

---

## 执行顺序

1. **步骤1**: 修改 `bridge/serial_bridge.py`，添加多通道背景存储
2. **步骤2**: 修改 `ui/qml/MainWindow.qml`，重新设计UI布局
3. **步骤3**: 测试验证功能
