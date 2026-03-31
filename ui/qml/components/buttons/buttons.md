# 按钮组件 (Buttons) - Default 变种

## 组件概述

**文件**: `qml/DaisyButton.qml`

Default 变种是按钮组件的基础样式，采用中等尺寸和默认颜色方案。该组件遵循 DaisyUI 设计风格，提供丰富的交互状态（hover、pressed、active、disabled）和动画效果。

## 原始代码参考

完整组件代码位于 [DaisyButton.qml](file:///e:/pythonproject/QML_QSS/qml/DaisyButton.qml)，以下为关键属性定义：

```qml
// Color variants
property string colorVariant: "" // empty for default button, or: neutral, primary, secondary, accent, info, success, warning, error
property string sizeVariant: "md" // xs, sm, md, lg, xl
property string styleVariant: "default" // default, outline, dash, soft, ghost, link
property bool square: false
property bool circle: false
property bool wide: false
property bool block: false
property bool active: false
property bool disabled: false

// Default 变种对应的属性值：
// - colorVariant: "" (空字符串)
// - sizeVariant: "md" (中等尺寸)
// - styleVariant: "default" (默认样式)
// - 其他属性均为默认值 false
```

## 使用方法

### 基本用法

```qml
import QtQuick 6.0
import QtQuick.Controls 6.0

// 默认按钮
DaisyButton {
    text: "点击我"
    onClicked: {
        console.log("按钮被点击")
    }
}
```

### 带图标的按钮

```qml
DaisyButton {
    text: "保存"
    iconSource: "qrc:/icons/save.svg"
    onClicked: saveData()
}
```

### 按钮状态控制

```qml
DaisyButton {
    id: submitBtn
    text: "提交"
    enabled: formValid  // 根据表单验证状态启用/禁用
    active: processing  // 处理中状态
    
    onClicked: {
        processing = true
        submitForm()
    }
}
```

### 按钮尺寸调整

```qml
ColumnLayout {
    spacing: 10
    
    // 不同尺寸的默认按钮
    DaisyButton {
        text: "超小按钮"
        sizeVariant: "xs"
    }
    
    DaisyButton {
        text: "小按钮"
        sizeVariant: "sm"
    }
    
    DaisyButton {
        text: "中等按钮 (默认)"
        sizeVariant: "md"
    }
    
    DaisyButton {
        text: "大按钮"
        sizeVariant: "lg"
    }
    
    DaisyButton {
        text: "超大按钮"
        sizeVariant: "xl"
    }
}
```

## 注意事项

### 1. 渲染可验证性
- 按钮组件包含渲染状态自检机制
- 自动输出 `UI_RENDER_OK`、`UI_RENDER_WARN`、`UI_RENDER_FAIL` 日志
- 确保按钮可见且尺寸大于0，否则会触发渲染失败警告

### 2. 尺寸计算规则
- 按钮尺寸基于 `sizeVariant` 属性自动计算
- 默认尺寸 (`md`) 对应 `--size-field` CSS 变量系统
- `square` 和 `circle` 属性会覆盖默认宽高比

### 3. 颜色系统
- Default 变种使用中性灰色 (`colorBase200: "#e5e7eb"`)
- 文字颜色为深色 (`colorBaseContent: "#1f2937"`)
- 支持主题切换（通过 TableTheme 组件）

### 4. 交互状态
- **Hover**: 鼠标悬停时背景色加深 7%
- **Pressed**: 点击时按钮轻微缩小 (0.98 倍) 和透明度变化
- **Active**: 表示按钮处于激活状态，背景色进一步加深
- **Disabled**: 禁用状态，透明度降低为 0.6，不可交互

### 5. 性能优化
- 使用 `pragma ComponentBehavior: Bound` 确保组件行为一致性
- 动画使用 `NumberAnimation` 和 `Easing.OutCubic` 缓动函数
- 避免在按钮内部使用复杂计算，保持 UI-only 原则

### 6. 无障碍访问
- 支持 Qt6 Accessibility API
- 自动生成可访问的名称和描述
- 支持键盘导航 (Tab、Space、Enter 键)

## 技术要点

### 1. 布局适应性
```qml
// block 属性使按钮占据父容器全部宽度
DaisyButton {
    text: "块级按钮"
    block: true
    Layout.fillWidth: true
}

// wide 属性提供更宽的按钮
DaisyButton {
    text: "宽按钮"
    wide: true
}
```

### 2. 动画系统
按钮包含两个独立的动画系统：
1. **按压动画**: 使用 `scale` 和 `opacity` 属性实现视觉反馈
2. **状态过渡**: 使用 `ColorAnimation` 平滑过渡颜色变化

```qml
// 按压效果定义
property real _pressedScale: control.pressed ? 0.98 : 1.0
property real _pressedOpacity: control.pressed ? 0.95 : 1.0
scale: _pressedScale
opacity: control.disabled ? 0.6 : _pressedOpacity

Behavior on _pressedScale {
    NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
}
```

### 3. 样式计算逻辑
按钮样式通过内部 `QtObject` 计算：
- `backgroundColor`: 基于样式变体和状态计算
- `borderColor`: 边框颜色计算
- `textColor`: 文字颜色计算，确保对比度

### 4. Qt6 兼容性
- 使用 QtQuick 6.0、QtQuick.Controls 6.0 模块
- 遵循 Qt6 枚举定义规范
- 避免使用已弃用的 Qt5 API

### 5. 错误处理
- 按钮尺寸为0时触发 `UI_RENDER_FAIL`
- 不可见状态时触发 `UI_RENDER_FAIL`
- 尺寸过小时触发 `UI_RENDER_WARN`

## 常见问题

### Q: 按钮为什么没有显示？
A: 检查以下事项：
1. 按钮是否在可见容器内
2. 按钮的 `visible` 属性是否为 `true`
3. 按钮的尺寸是否大于0
4. 查看控制台输出的渲染状态日志

### Q: 按钮点击没有反应？
A: 检查以下事项：
1. `enabled` 属性是否为 `true`
2. `disabled` 属性是否为 `false`
3. 是否设置了 `onClicked` 信号处理器
4. 按钮是否被其他元素覆盖

### Q: 按钮样式不符合预期？
A: 检查以下事项：
1. `styleVariant` 是否设置为 `"default"`
2. `colorVariant` 是否为空字符串（默认）
3. 是否与其他样式冲突
4. 主题系统是否正确配置

### Q: 按钮动画卡顿？
A: 检查以下事项：
1. 避免在动画期间进行复杂计算
2. 确保使用硬件加速（`layer.enabled`）
3. 减少同时运行的动画数量

## 最佳实践

1. **保持一致性**: 同一界面中的按钮使用相同的尺寸变体
2. **语义化使用**: 根据功能选择适当的颜色变体
3. **状态反馈**: 使用 active、disabled 状态提供视觉反馈
4. **性能优化**: 避免在按钮内部嵌入复杂业务逻辑
5. **测试验证**: 运行渲染验证检查所有按钮状态

## 相关组件

- [状态指示器](../qml_components/status_indicators.md)
- [复选框](../qml_components/checkboxes.md)
- [下拉选择](../qml_components/select_dropdowns.md)
- [选项卡](../qml_components/tabs.md)

---

*最后更新: 2026-02-08*  
*遵循项目 UI 渲染可验证性规则*