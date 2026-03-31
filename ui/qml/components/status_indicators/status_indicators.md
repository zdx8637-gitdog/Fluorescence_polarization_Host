# 状态指示器组件 (Status Indicators) - Ping Animation 变种

## 组件概述

**文件**: `qml/DaisyStatus.qml`

Ping Animation 变种是状态指示器组件的动画版本，提供脉动效果以吸引用户注意力。该组件用于表示系统状态、用户状态或需要视觉强调的指示点，支持多种颜色变体和尺寸规格。

## 原始代码参考

完整组件代码位于 [DaisyStatus.qml](file:///e:/pythonproject/QML_QSS/qml/DaisyStatus.qml)，以下为 Ping Animation 相关属性定义：

```qml
// Ping animation properties
property bool ping: false
property int pingDuration: 1000

// 颜色和尺寸属性
property string colorVariant: "neutral" // neutral, primary, secondary, accent, info, success, warning, error
property string sizeVariant: "md" // xs, sm, md, lg, xl

// Ping Animation 变种对应的关键配置：
// - ping: true (启用脉动动画)
// - pingDuration: 1000 (动画时长1秒，可调整)
// - colorVariant: "neutral" (默认中性颜色)
// - sizeVariant: "md" (中等尺寸)
```

## 使用方法

### 基本用法

```qml
import QtQuick 6.0

// 带 Ping 动画的状态指示器
DaisyStatus {
    ping: true
    colorVariant: "success"  // 成功状态
    sizeVariant: "md"        // 中等尺寸
}
```

### 不同颜色的 Ping 指示器

```qml
RowLayout {
    spacing: 20
    
    // 成功状态指示器
    DaisyStatus {
        ping: true
        colorVariant: "success"
        sizeVariant: "sm"
    }
    
    // 警告状态指示器
    DaisyStatus {
        ping: true
        colorVariant: "warning"
        sizeVariant: "md"
    }
    
    // 错误状态指示器
    DaisyStatus {
        ping: true
        colorVariant: "error"
        sizeVariant: "lg"
    }
    
    // 信息状态指示器
    DaisyStatus {
        ping: true
        colorVariant: "info"
        sizeVariant: "xl"
    }
}
```

### 动态控制 Ping 动画

```qml
ColumnLayout {
    spacing: 10
    
    DaisyStatus {
        id: statusIndicator
        ping: isActive  // 根据业务状态控制动画
        colorVariant: connectionStatus === "connected" ? "success" : "error"
        sizeVariant: "md"
    }
    
    Button {
        text: "切换 Ping 动画"
        onClicked: isActive = !isActive
    }
    
    Slider {
        from: 500
        to: 2000
        value: 1000
        onValueChanged: statusIndicator.pingDuration = value
    }
}
```

### 与其他组件组合使用

```qml
RowLayout {
    spacing: 10
    
    // 状态指示器 + 文本标签
    DaisyStatus {
        ping: true
        colorVariant: "success"
        sizeVariant: "sm"
    }
    
    Text {
        text: "系统运行正常"
        font.pixelSize: 14
    }
}
```

## 注意事项

### 1. 渲染可验证性
- 组件包含渲染状态自检机制
- 自动输出 `UI_RENDER_OK`、`UI_RENDER_WARN`、`UI_RENDER_FAIL` 日志
- 确保指示器可见且尺寸大于0，否则会触发渲染失败警告

### 2. 性能考虑
- Ping 动画是无限循环动画 (`loops: Animation.Infinite`)
- 当组件不可见时动画仍在运行，可能消耗资源
- 建议在不需要时设置 `ping: false` 或组件 `visible: false`
- 提供 `highPerformanceMode` 属性优化阴影渲染

### 3. 动画同步
- Ping 动画包含并行动画：缩放 + 透明度变化
- 默认持续时间为 1000ms (1秒)
- 使用 `Easing.OutCubic` 缓动函数提供自然效果
- 动画循环之间无缝衔接

### 4. 视觉层次
- Ping 动画层位于主指示器下方 (`z: -0.5`)
- 主指示器包含阴影效果和高光渐变
- 动画使用半透明效果避免完全遮挡

### 5. 尺寸系统
- 基于 `sizeVariant` 属性自动计算尺寸
- 支持5级尺寸：`xs`(超小), `sm`(小), `md`(中), `lg`(大), `xl`(超大)
- 阴影效果尺寸与指示器尺寸成正比

### 6. 颜色语义
- 默认使用中性灰色 (`colorNeutral: "#6b7280"`)
- 支持8种语义颜色变体
- 颜色映射与按钮组件保持一致

## 技术要点

### 1. Ping 动画实现原理

```qml
// Ping 动画图层
Rectangle {
    id: pingCircle
    anchors.fill: parent
    radius: width / 2
    color: internal.baseColor
    opacity: 1.0
    visible: control.ping
    z: -0.5
}

// 并行动画：缩放 + 透明度
ParallelAnimation {
    id: pingAnim
    running: control.ping
    loops: Animation.Infinite
    PropertyAnimation { 
        target: pingCircle; 
        property: "scale"; 
        from: 1.0; to: 2.0; 
        duration: control.pingDuration; 
        easing.type: Easing.OutCubic 
    }
    PropertyAnimation { 
        target: pingCircle; 
        property: "opacity"; 
        from: 1.0; to: 0.0; 
        duration: control.pingDuration; 
        easing.type: Easing.OutCubic 
    }
}
```

**关键设计**:
- 使用 `ParallelAnimation` 实现同时进行的缩放和透明度变化
- `loops: Animation.Infinite` 创建无限循环效果
- `z: -0.5` 确保动画层在主指示器下方
- `Easing.OutCubic` 提供自然的缓动效果

### 2. 阴影效果优化

```qml
// Qt6 原生阴影效果
layer.enabled: true
layer.smooth: true
layer.effect: DropShadow {
    radius: 3
    samples: control.shadowSamples // 动态阴影采样数
    color: internal.shadowColor
    verticalOffset: 2
    horizontalOffset: 0
    transparentBorder: true
}
```

**性能优化**:
- `highPerformanceMode` 属性控制阴影采样数
- 高性能模式：8个采样
- 高质量模式：16个采样
- 透明边框 (`transparentBorder: true`) 优化边缘渲染

### 3. 高光渐变层

```qml
// 径向渐变高光效果
Shape {
    id: highlight
    anchors.fill: parent
    z: 1
    ShapePath {
        fillGradient: RadialGradient {
            centerX: width * 0.35
            centerY: height * 0.30
            centerRadius: Math.max(width, height) * 0.5
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, Math.min(1, Math.max(0, control.depth * 0.5 * control.highlightGain))) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}
```

**视觉效果**:
- 模拟光源在左上方的反射效果
- `depth` 属性控制高光强度
- `highlightGain` 属性调整增益倍数
- 使用 `Shape` 组件实现矢量图形

### 4. Qt6 兼容性

```qml
import QtQuick 6.0
import QtQuick.Controls 6.0
import Qt5Compat.GraphicalEffects 6.0 // Qt6兼容性模块
import QtQuick.Shape 6.0
```

**兼容性要点**:
- 使用 `Qt5Compat.GraphicalEffects` 模块提供向后兼容
- `DropShadow` 效果需要兼容性模块
- `RadialGradient` 使用 Qt6 原生 `Shape` 组件
- 避免使用已弃用的 Qt5 API

### 5. 动画性能优化

```qml
// [Fix-Perf]: Infinite animation may consume resources when component is not visible
property bool highPerformanceMode: false
property int shadowSamples: highPerformanceMode ? 8 : 16
```

**优化策略**:
1. **条件渲染**: 当 `ping: false` 时停止动画
2. **采样优化**: 根据性能模式调整阴影采样数
3. **硬件加速**: 使用 `layer.enabled: true` 启用硬件加速
4. **异步渲染**: `Shape` 组件支持异步渲染

## 常见问题

### Q: Ping 动画为什么不显示？
A: 检查以下事项：
1. `ping` 属性是否设置为 `true`
2. 组件是否可见 (`visible: true`)
3. 组件尺寸是否大于0
4. 控制台是否有渲染错误日志

### Q: 动画性能消耗大怎么办？
A: 优化建议：
1. 启用 `highPerformanceMode: true`
2. 不需要动画时设置 `ping: false`
3. 减少同时运行的动画数量
4. 使用 `visible: false` 隐藏组件时动画仍在运行

### Q: 颜色不符合预期？
A: 检查以下事项：
1. `colorVariant` 是否正确设置
2. 是否与其他样式冲突
3. 主题系统是否正确配置

### Q: 阴影效果显示异常？
A: 检查以下事项：
1. 是否正确导入 `Qt5Compat.GraphicalEffects` 模块
2. `layer.enabled` 是否设置为 `true`
3. 图形驱动是否支持阴影效果

## 最佳实践

### 1. 合理使用动画
- 只在需要吸引注意力时启用 Ping 动画
- 长时间运行的界面考虑定时关闭动画
- 多个指示器错开动画时间避免同步闪烁

### 2. 语义化颜色使用
- **success**: 成功状态、完成操作
- **warning**: 警告状态、需要注意
- **error**: 错误状态、需要处理
- **info**: 信息状态、中性提示
- **neutral**: 默认状态、无特定语义

### 3. 尺寸选择策略
- **xs/sm**: 列表项、紧凑布局
- **md**: 默认尺寸、通用场景
- **lg/xl**: 重要状态、需要突出显示

### 4. 性能监控
- 监控动画组件的资源消耗
- 使用性能分析工具检查渲染性能
- 复杂界面中限制动画组件数量

### 5. 无障碍访问
- 为状态指示器添加 `Accessible.name` 描述
- 颜色不能作为唯一的状态指示方式
- 支持屏幕阅读器读取状态信息

## 相关组件

- [按钮组件](../qml_components/buttons.md)
- [复选框组件](../qml_components/checkboxes.md)
- [选项卡组件](../qml_components/tabs.md)
- [表格组件](../qml_components/table.md)

---

*最后更新: 2026-02-08*  
*遵循项目 UI 渲染可验证性规则*