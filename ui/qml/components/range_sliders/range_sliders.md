# 范围滑块组件 (Range Sliders) - Default 变种

## 组件概述

**文件**: `qml/DaisyRange.qml`

Default 变种是范围滑块组件的基础样式，提供中等尺寸和默认颜色方案的滑块控件。该组件基于 QtQuick Slider 实现，支持连续数值选择和步长标记显示，遵循项目 UI 渲染可验证性规则，包含延迟渲染验证机制。

## 原始代码参考

完整组件代码位于 [DaisyRange.qml](file:///e:/pythonproject/QML_QSS/qml/DaisyRange.qml)，以下为 Default 变种的关键属性定义：

```qml
// Default 变种属性配置
property string colorVariant: "" // 空字符串表示默认颜色
property string sizeVariant: "md" // 中等尺寸
property bool showSteps: false // 默认不显示步长标记
property int stepCount: 4 // 步长标记数量

// 颜色映射 - Default 变种使用基础内容色
readonly property color baseColor: {
    switch (control.colorVariant) {
        case "": return colorBaseContent // default uses text color
        // 其他颜色变体...
        default: return colorBaseContent
    }
}

// 滑块颜色系统
property color thumbColor: internal.thumbColorBinding // 滑块手柄颜色
property color trackColor: internal.trackColorBinding // 轨道背景色
property color fillColor: internal.fillColorBinding   // 填充进度色
```

## 使用方法

### 基本用法

```qml
import QtQuick 6.0
import QtQuick.Controls 6.0

// 默认范围滑块
DaisyRange {
    id: volumeSlider
    from: 0
    to: 100
    value: 50
    stepSize: 1
    
    onValueChanged: {
        console.log("音量调整到:", value)
        // 更新音频音量
    }
}
```

### 带标签的滑块

```qml
ColumnLayout {
    spacing: 10
    
    RowLayout {
        Label {
            text: "亮度:"
            font.pixelSize: 14
        }
        
        DaisyRange {
            id: brightnessSlider
            Layout.fillWidth: true
            from: 0
            to: 100
            value: 75
        }
        
        Label {
            text: brightnessSlider.value + "%"
            font.pixelSize: 12
            color: "gray"
        }
    }
    
    // 值显示区域
    Rectangle {
        Layout.fillWidth: true
        height: 4
        radius: 2
        color: "lightgray"
        
        Rectangle {
            width: brightnessSlider.visualPosition * parent.width
            height: parent.height
            radius: 2
            color: brightnessSlider.fillColor
        }
    }
}
```

### 步长标记滑块

```qml
ColumnLayout {
    spacing: 20
    
    // 显示步长标记的滑块
    DaisyRange {
        id: qualitySlider
        showSteps: true
        stepCount: 4 // 5个区间（低、中低、中、中高、高）
        from: 0
        to: 100
        value: 50
        stepSize: 25 // 每个步长25%
        
        onValueChanged: {
            var qualityLevel = Math.floor(value / 25)
            var levels = ["低", "中低", "中", "中高", "高"]
            console.log("质量级别:", levels[qualityLevel])
        }
    }
    
    // 步长标记说明
    RowLayout {
        Layout.fillWidth: true
        
        Repeater {
            model: qualitySlider.stepCount + 1
            Label {
                text: ["低", "中低", "中", "中高", "高"][index]
                font.pixelSize: 10
                color: index * 25 <= qualitySlider.value ? qualitySlider.fillColor : "gray"
                Layout.alignment: Qt.AlignTop
            }
        }
    }
}
```

### 响应式尺寸调整

```qml
ColumnLayout {
    spacing: 15
    
    Text { text: "超小尺寸 (xs):"; font.bold: true }
    DaisyRange {
        sizeVariant: "xs"
        from: 0
        to: 100
        value: 30
        Layout.fillWidth: true
    }
    
    Text { text: "小尺寸 (sm):"; font.bold: true }
    DaisyRange {
        sizeVariant: "sm"
        from: 0
        to: 100
        value: 50
        Layout.fillWidth: true
    }
    
    Text { text: "中尺寸 (md - 默认):"; font.bold: true }
    DaisyRange {
        sizeVariant: "md"
        from: 0
        to: 100
        value: 70
        Layout.fillWidth: true
    }
    
    Text { text: "大尺寸 (lg):"; font.bold: true }
    DaisyRange {
        sizeVariant: "lg"
        from: 0
        to: 100
        value: 80
        Layout.fillWidth: true
    }
    
    Text { text: "超大尺寸 (xl):"; font.bold: true }
    DaisyRange {
        sizeVariant: "xl"
        from: 0
        to: 100
        value: 90
        Layout.fillWidth: true
    }
}
```

### 颜色变体示例

```qml
GridLayout {
    columns: 3
    rowSpacing: 10
    columnSpacing: 20
    
    // 默认颜色
    DaisyRange {
        colorVariant: "" // 默认
        from: 0
        to: 100
        value: 50
        Layout.fillWidth: true
    }
    
    // 主要颜色
    DaisyRange {
        colorVariant: "primary"
        from: 0
        to: 100
        value: 60
        Layout.fillWidth: true
    }
    
    // 成功颜色
    DaisyRange {
        colorVariant: "success"
        from: 0
        to: 100
        value: 70
        Layout.fillWidth: true
    }
    
    // 警告颜色
    DaisyRange {
        colorVariant: "warning"
        from: 0
        to: 100
        value: 80
        Layout.fillWidth: true
    }
    
    // 错误颜色
    DaisyRange {
        colorVariant: "error"
        from: 0
        to: 100
        value: 90
        Layout.fillWidth: true
    }
}
```

## 注意事项

### 1. 渲染可验证性实现

#### 延迟验证机制
滑块组件使用 Timer 延迟渲染验证，避免初始尺寸未稳定的误判：

```qml
Timer {
    id: renderCheckTimer
    interval: 100  // 100ms延迟
    running: true
    repeat: false
    onTriggered: updateRenderStatus()
}

Component.onCompleted: {
    // 延迟初始渲染状态检查
    renderCheckTimer.restart()
}
```

**关键点**：
- 100ms 延迟确保布局稳定
- 尺寸变化时重新验证（`onWidthChanged`, `onHeightChanged`）
- 可见性变化时重新验证（`onVisibleChanged`）

#### 最小尺寸要求
Default 变种有特定的最小尺寸约束：
- **最小宽度**: 200px（`minWidth: 200`）
- **最小高度**: `thumbSize + 10`（根据尺寸变体动态计算）
- **隐式尺寸**: `implicitWidth: 200`, `implicitHeight: thumbSize + 10`

### 2. 尺寸系统架构

#### CSS 基准尺寸系统
基于 `--size-selector = 0.25rem = 4px` 的换算系统：

```qml
readonly property real sizeSelector: 4 // 0.25rem * 16 = 4px
readonly property real thumbSize: {
    switch (control.sizeVariant) {
        case "xs": return sizeSelector * 4  // 16px
        case "sm": return sizeSelector * 5  // 20px
        case "md": return sizeSelector * 6  // 24px
        case "lg": return sizeSelector * 7  // 28px
        case "xl": return sizeSelector * 8  // 32px
        default: return sizeSelector * 6
    }
}
```

#### 比例关系
- **轨道高度**: `thumbSize * 0.5`
- **轨道圆角**: 4px
- **滑块圆角**: `thumbSize / 2`（圆形）

### 3. 颜色计算系统

#### 三层颜色架构
1. **轨道背景色**: 基础颜色的 10% 透明度
2. **填充进度色**: 基础颜色
3. **滑块手柄色**: 基于颜色变体的内容色

```qml
// 轨道背景色（10% 透明度模拟 CSS color-mix）
readonly property color trackColorBinding: {
    return Qt.rgba(baseColor.r, baseColor.g, baseColor.b, 0.1)
}

// 滑块手柄色（内容色）
readonly property color thumbColorBinding: {
    switch (control.colorVariant) {
        case "": return colorBase100  // 默认使用基础色100
        case "neutral": return colorNeutralContent
        case "primary": return colorPrimaryContent
        // ... 其他变体
    }
}
```

#### Default 变种颜色特征
- **基础颜色**: `colorBaseContent` (`#1f2937` 深灰色)
- **轨道颜色**: `rgba(29, 41, 55, 0.1)`（10% 透明度）
- **滑块颜色**: `colorBase100` (`#f3f4f6` 浅灰色)
- **边框颜色**: 填充进度色

### 4. 步长标记系统

#### 性能优化实现
使用 Repeater 而非 Canvas 实现步长标记，平衡渲染性能：

```qml
Repeater {
    model: control.showSteps ? control.stepCount + 1 : 0
    Rectangle {
        x: (index * (track.width - 1)) / control.stepCount
        y: -internal.trackHeight
        width: 1
        height: internal.trackHeight * 2
        color: control.fillColor
        opacity: 0.3
    }
}
```

**优化考虑**：
- 仅当 `showSteps: true` 时创建标记
- 使用简单 Rectangle 而非复杂图形
- 透明度和尺寸优化视觉体验

#### 使用建议
- **少量步长**: `stepCount ≤ 10` 时使用 Repeater
- **大量步长**: 考虑使用 Canvas 优化性能
- **动态步长**: 运行时调整 `stepCount` 可能触发重布局

### 5. Qt6 兼容性要点

#### 属性绑定优化
使用声明式属性绑定替代命令式函数：

```qml
// ✅ 推荐：声明式绑定
readonly property color baseColor: {
    switch (control.colorVariant) {
        case "": return colorBaseContent
        // ...
    }
}

// ❌ 避免：命令式函数
function getBaseColor() { /* ... */ }
```

#### 模块导入规范
```qml
import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Shapes 6.0
```

### 6. 性能优化策略

#### 绑定优化
减少深度属性绑定，使用缓存：

```qml
// 优化前：每次访问都计算
property color thumbColor: calculateThumbColor()

// 优化后：声明式绑定，Qt 自动管理
property color thumbColor: internal.thumbColorBinding
```

#### 渲染优化
- **硬件加速**: 滑块手柄使用简单 Rectangle
- **抗锯齿**: 圆角渲染已优化
- **动画性能**: 值变化动画平滑

## 常见问题与解决方案

### Q1: 滑块不显示或显示异常
**可能原因**：
1. 尺寸为0或太小
2. 颜色计算错误
3. 父容器布局问题

**诊断步骤**：
```qml
// 添加调试输出
DaisyRange {
    Component.onCompleted: {
        console.log("滑块尺寸:", width, height)
        console.log("隐式尺寸:", implicitWidth, implicitHeight)
        console.log("渲染状态:", renderStatus)
    }
}
```

### Q2: 滑块值变化不连续
**可能原因**：
1. `stepSize` 设置过大
2. 绑定循环导致更新延迟
3. 事件处理冲突

**解决方案**：
```qml
DaisyRange {
    stepSize: 1  // 设置为1实现连续变化
    snapMode: Slider.NoSnap  // 禁用吸附
    
    // 防抖处理
    property int _lastValue: 0
    onValueChanged: {
        if (Math.abs(value - _lastValue) > 0.1) {
            _lastValue = value
            // 处理值变化
        }
    }
}
```

### Q3: 步长标记位置不准确
**可能原因**：
1. 轨道宽度计算错误
2. 标记定位公式问题
3. 布局更新时机

**调试方法**：
```qml
// 检查轨道尺寸
background: Rectangle {
    // ... 轨道定义
    
    Component.onCompleted: {
        console.log("轨道尺寸:", width, height)
        console.log("步长数量:", control.stepCount)
    }
}
```

### Q4: 性能问题（卡顿）
**可能原因**：
1. 过多步长标记
2. 频繁值更新
3. 复杂父容器布局

**优化建议**：
1. 减少 `stepCount` 或禁用 `showSteps`
2. 使用 `Binding` 或 `Qt.callLater` 延迟处理
3. 简化父容器布局结构

## 技术要点总结

### 1. 架构设计
- **继承关系**: 基于 `Slider` 控件扩展
- **装饰模式**: 通过属性变体装饰基础滑块
- **组合模式**: 轨道 + 填充 + 手柄 + 标记的组合

### 2. 渲染验证
- **延迟验证**: 100ms Timer 确保布局稳定
- **实时监控**: 尺寸/可见性变化触发重验证
- **状态反馈**: `UI_RENDER_OK/WARN/FAIL` 状态输出

### 3. 尺寸系统
- **CSS 基准**: 基于 `--size-selector` 的像素换算
- **五级变体**: xs/sm/md/lg/xl 尺寸系统
- **比例关系**: 各部件尺寸与滑块尺寸成比例

### 4. 颜色系统
- **语义颜色**: 9种颜色变体对应不同语义
- **透明度模拟**: 使用 RGBA 透明度模拟 CSS color-mix
- **对比度保证**: 手柄与填充色确保足够对比度

### 5. 交互体验
- **视觉反馈**: 填充进度实时反映值变化
- **步长标记**: 可选标记提供视觉参考
- **平滑动画**: 值变化有平滑过渡效果

## 最佳实践

### 1. 布局设计
- 为滑块预留足够宽度（建议 ≥200px）
- 在表单中配合标签和值显示
- 考虑垂直布局时的可用高度

### 2. 值范围设置
- 合理设置 `from`、`to` 和 `stepSize`
- 百分比范围使用 0-100
- 物理量范围考虑单位转换

### 3. 用户反馈
- 提供实时值显示
- 重要变化添加音效或振动反馈
- 极端值提供视觉警告

### 4. 无障碍访问
- 为滑块设置 `Accessible.name`
- 支持键盘导航（方向键调整值）
- 提供屏幕阅读器友好的值描述

### 5. 性能优化
- 避免在滑块内部进行复杂计算
- 大量滑块考虑虚拟化渲染
- 频繁更新时使用节流/防抖

## 相关组件

- [按钮组件](../buttons/buttons.md)
- [状态指示器](../status_indicators/status_indicators.md)
- [复选框组件](../checkboxes/checkboxes.md)
- [下拉选择组件](../select_dropdowns/select_dropdowns.md)

---

*最后更新: 2026-02-08*  
*遵循项目 UI 渲染可验证性规则*