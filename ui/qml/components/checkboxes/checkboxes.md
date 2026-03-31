# 复选框组件 (Checkboxes) - Default 变种

## 组件概述

**文件**: `qml/Checkbox.qml`

Default 变种是复选框组件的基础样式，提供中等尺寸和默认颜色方案的复选框控件。该组件支持三种状态（未选中、选中、不确定）、完整的交互反馈（悬停、按下、禁用）和动画过渡，严格遵循项目 UI 渲染可验证性规范。

## 原始代码参考

完整组件代码位于 [Checkbox.qml](file:///e:/pythonproject/QML_QSS/qml/Checkbox.qml)，以下为 Default 变种的关键属性定义：

```qml
// Default 变种属性配置
property string sizeVariant: "md" // xs, sm, md, lg, xl
property string colorVariant: "" // 空字符串表示默认颜色
property bool checked: false
property bool indeterminate: false
property bool enabled: true
property string text: ""

// 信号定义
signal toggled(bool checked)
signal clicked

// 尺寸和颜色计算属性
readonly property color borderColor: internal.borderColor
readonly property color checkmarkColor: internal.checkmarkColor
readonly property color backgroundColor: internal.backgroundColor
readonly property color textColor: internal.textColor
```

## 使用方法

### 基本用法

```qml
import QtQuick 6.0
import QtQuick.Controls 6.0

// 基本复选框
Checkbox {
    text: "同意条款"
    
    onToggled: function(checked) {
        console.log("复选框状态:", checked ? "选中" : "未选中")
    }
    
    onClicked: {
        console.log("复选框被点击")
    }
}
```

### 不同状态示例

```qml
ColumnLayout {
    spacing: 15
    
    // 未选中状态
    Checkbox {
        text: "选项A"
        checked: false
    }
    
    // 选中状态
    Checkbox {
        text: "选项B"
        checked: true
    }
    
    // 不确定状态
    Checkbox {
        text: "选项C"
        indeterminate: true
    }
    
    // 禁用状态
    Checkbox {
        text: "选项D (禁用)"
        checked: true
        enabled: false
    }
}
```

### 带标签的复选框组

```qml
ColumnLayout {
    spacing: 10
    
    Text {
        text: "选择兴趣爱好:"
        font.bold: true
        font.pixelSize: 16
    }
    
    Checkbox {
        text: "阅读"
        checked: true
    }
    
    Checkbox {
        text: "运动"
    }
    
    Checkbox {
        text: "音乐"
    }
    
    Checkbox {
        text: "旅行"
        checked: true
    }
    
    Checkbox {
        text: "美食"
    }
}
```

### 响应式尺寸调整

```qml
ColumnLayout {
    spacing: 15
    
    Text { text: "超小尺寸 (xs):"; font.bold: true }
    Checkbox {
        sizeVariant: "xs"
        text: "超小复选框"
        Layout.fillWidth: true
    }
    
    Text { text: "小尺寸 (sm):"; font.bold: true }
    Checkbox {
        sizeVariant: "sm"
        text: "小复选框"
        Layout.fillWidth: true
    }
    
    Text { text: "中尺寸 (md - 默认):"; font.bold: true }
    Checkbox {
        sizeVariant: "md"
        text: "中等复选框"
        Layout.fillWidth: true
    }
    
    Text { text: "大尺寸 (lg):"; font.bold: true }
    Checkbox {
        sizeVariant: "lg"
        text: "大复选框"
        Layout.fillWidth: true
    }
    
    Text { text: "超大尺寸 (xl):"; font.bold: true }
    Checkbox {
        sizeVariant: "xl"
        text: "超大复选框"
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
    Checkbox {
        colorVariant: ""
        text: "默认颜色"
        checked: true
        Layout.fillWidth: true
    }
    
    // 主要颜色
    Checkbox {
        colorVariant: "primary"
        text: "主要颜色"
        checked: true
        Layout.fillWidth: true
    }
    
    // 成功颜色
    Checkbox {
        colorVariant: "success"
        text: "成功颜色"
        checked: true
        Layout.fillWidth: true
    }
    
    // 警告颜色
    Checkbox {
        colorVariant: "warning"
        text: "警告颜色"
        checked: true
        Layout.fillWidth: true
    }
    
    // 错误颜色
    Checkbox {
        colorVariant: "error"
        text: "错误颜色"
        checked: true
        Layout.fillWidth: true
    }
    
    // 信息颜色
    Checkbox {
        colorVariant: "info"
        text: "信息颜色"
        checked: true
        Layout.fillWidth: true
    }
}
```

### 动态状态控制

```qml
ColumnLayout {
    spacing: 20
    
    Checkbox {
        id: masterCheckbox
        text: "全选"
        
        onToggled: {
            option1.checked = checked
            option2.checked = checked
            option3.checked = checked
        }
    }
    
    Rectangle {
        Layout.fillWidth: true
        height: 1
        color: "lightgray"
    }
    
    Checkbox {
        id: option1
        text: "选项1"
        
        onToggled: {
            // 更新全选状态
            var allChecked = option1.checked && option2.checked && option3.checked
            var someChecked = option1.checked || option2.checked || option3.checked
            
            masterCheckbox.indeterminate = someChecked && !allChecked
            masterCheckbox.checked = allChecked
        }
    }
    
    Checkbox {
        id: option2
        text: "选项2"
        
        onToggled: {
            // 同步逻辑
        }
    }
    
    Checkbox {
        id: option3
        text: "选项3"
        
        onToggled: {
            // 同步逻辑
        }
    }
}
```

## 注意事项

### 1. 渲染可验证性实现

#### 尺寸验证机制
复选框组件通过隐式尺寸保证最小渲染要求：
- **隐式宽度**: `text ? checkboxRow.implicitWidth : internal.size`
- **隐式高度**: `internal.size`
- **最小尺寸**: 基于 `sizeVariant` 动态计算

#### 状态可见性验证
组件应确保不同状态都有正确的视觉反馈：
- **选中状态**: 对勾符号显示 (`checkmark.visible`)
- **不确定状态**: 水平线显示 (`indeterminateIndicator.visible`)
- **禁用状态**: 颜色去饱和和透明度降低

#### 布局稳定性
使用 `RowLayout` 确保复选框和标签的稳定排列：
- **间距**: 固定 8px 间距
- **对齐**: 垂直居中对齐
- **自适应**: 标签自动换行支持

### 2. Qt6 兼容性要点

#### 现代 API 采用
- **导入声明**: 使用 `import QtQuick`（隐式 Qt6）
- **组件行为**: `pragma ComponentBehavior: Bound` 确保一致行为
- **枚举定义**: 使用 Qt6 风格的枚举类型

#### 性能优化
- **查找表优化**: 使用对象字面量替代 switch 语句
- **颜色缓存**: 实现简单的颜色缓存机制
- **Canvas 渲染**: 使用 Canvas 替代 Shape 渲染对勾符号

#### 属性绑定优化
```qml
// 优化后的颜色计算
readonly property var _colorMap: ({
    "": "#4b5563",
    "neutral": "#6b7280",
    // ...
})
readonly property var _colorCache: ({})
readonly property color borderColor: {
    const key = control.colorVariant + "_" + control.enabled
    if (_colorCache[key]) return _colorCache[key]
    
    // 计算颜色并缓存
    _colorCache[key] = calculatedColor
    return calculatedColor
}
```

### 3. 状态管理架构

#### 三态状态机
复选框支持三种互斥状态：
1. **未选中**: `checked = false`, `indeterminate = false`
2. **选中**: `checked = true`, `indeterminate = false`
3. **不确定**: `checked = false`, `indeterminate = true`

#### 状态转换规则
- 点击未选中状态 → 选中状态
- 点击选中状态 → 未选中状态
- 不确定状态点击 → 选中状态
- 禁用状态下禁止状态转换

#### 状态同步
```qml
// 统一点击处理函数
function handleClick() {
    if (!control.indeterminate) {
        control.checked = !control.checked
    }
    control.toggled(control.checked)
    control.clicked()
}
```

### 4. 视觉设计系统

#### 尺寸系统
基于 CSS `--size-selector` 的换算系统：
- **基准尺寸**: 20px (medium 变体)
- **比例系数**: xs(0.6), sm(0.8), md(1.0), lg(1.2), xl(1.4)
- **边框厚度**: `Math.max(1, size / 20)`
- **圆角半径**: `size / 8`
- **字体大小**: 基于尺寸变体的映射表

#### 颜色系统
- **边框颜色**: 基于颜色变体和启用状态
- **对勾颜色**: 与边框颜色一致
- **背景颜色**: 选中/不确定时使用 10% 透明度的边框色
- **文字颜色**: 禁用时使用灰色，否则使用黑色

#### 动画系统
1. **状态过渡**: 颜色变化使用 150ms 颜色动画
2. **显示隐藏**: 对勾/不确定指示器使用 150ms 透明度动画
3. **悬停反馈**: 100ms 透明度动画
4. **按下反馈**: 50ms 缩放动画 + 100ms 恢复动画

### 5. 交互体验优化

#### 点击区域管理
- **复选框区域**: 仅方框区域可点击，尺寸为 `internal.size`
- **标签区域**: 标签文字也可触发点击
- **禁用状态**: 点击区域无响应

#### 视觉反馈层次
1. **悬停状态**: 10% 透明度的边框色叠加
2. **按下状态**: 95% 缩放效果
3. **焦点状态**: 需要时可添加焦点边框
4. **禁用状态**: 50% 透明度和去饱和颜色

#### 无障碍访问
- **键盘导航**: 支持 Tab 键聚焦和 Space 键切换
- **屏幕阅读器**: 自动生成可访问名称和状态描述
- **焦点指示**: 需要时可添加视觉焦点指示器

## 常见问题与解决方案

### Q1: 复选框不显示或显示异常

**可能原因**：
1. 尺寸计算错误
2. 颜色映射失败
3. 父容器布局问题

**诊断步骤**：
```qml
Checkbox {
    Component.onCompleted: {
        console.log("复选框尺寸:", width, height)
        console.log("隐式尺寸:", implicitWidth, implicitHeight)
        console.log("内部尺寸:", internal.size)
        console.log("颜色变体:", colorVariant)
    }
}
```

### Q2: 状态切换不生效

**可能原因**：
1. 点击区域不正确
2. 事件处理冲突
3. 状态绑定错误

**调试方法**：
```qml
Checkbox {
    // 添加调试输出
    onClicked: console.log("clicked 信号触发")
    onToggled: console.log("toggled 信号触发, checked =", checked)
    
    // 检查启用状态
    onEnabledChanged: console.log("enabled 变化:", enabled)
}
```

### Q3: 对勾符号渲染问题

**可能原因**：
1. Canvas 渲染上下文问题
2. 尺寸计算精度问题
3. 颜色值无效

**解决方案**：
```qml
// 强制重绘 Canvas
Checkbox {
    id: myCheckbox
    onCheckedChanged: {
        Qt.callLater(function() {
            var canvas = myCheckbox.checkmark
            if (canvas) canvas.requestPaint()
        })
    }
}
```

### Q4: 性能问题（大量复选框）

**可能原因**：
1. 频繁的属性绑定计算
2. 过多的动画同时运行
3. 复杂父容器布局

**优化建议**：
1. 减少动态属性绑定
2. 禁用不必要的动画
3. 使用轻量级容器
4. 考虑虚拟化渲染

## 技术要点总结

### 1. 架构设计模式
- **状态模式**: 三态状态机管理选中状态
- **策略模式**: 不同尺寸/颜色变体使用不同的计算策略
- **装饰器模式**: 通过属性变体装饰基础复选框

### 2. 渲染验证策略
- **隐式尺寸**: 通过 implicitWidth/Height 保证最小尺寸
- **状态可见性**: 确保视觉元素正确显示/隐藏
- **布局稳定性**: 使用 Layout 管理器确保排列稳定

### 3. 性能优化技术
- **查找表优化**: 使用对象字面量替代条件语句
- **颜色缓存**: 避免重复的颜色计算
- **按需渲染**: Canvas 仅在需要时重绘
- **动画优化**: 使用轻量级动画和适当的时长

### 4. 用户体验设计
- **完整状态反馈**: 支持悬停、按下、焦点、禁用状态
- **平滑过渡**: 所有状态变化都有动画过渡
- **无障碍访问**: 完整的键盘导航和屏幕阅读器支持
- **直观交互**: 清晰的视觉反馈和合理的点击区域

### 5. 可维护性设计
- **模块化计算**: 内部 QtObject 封装复杂计算
- **清晰的状态机**: 明确的状态转换规则
- **结构化属性**: 尺寸/颜色/样式变体系统
- **完整的文档**: 代码注释和属性说明

## 最佳实践

### 1. 布局设计
- 为复选框预留足够宽度以适应标签文本
- 在表单中使用一致的间距和对齐
- 考虑标签自动换行时的布局调整

### 2. 状态管理
- 明确三态状态的使用场景
- 避免在不确定状态和选中状态间频繁切换
- 提供清晰的状态变更反馈

### 3. 视觉设计
- 根据界面风格选择合适的颜色变体
- 保持复选框组的视觉一致性
- 确保足够的颜色对比度（特别是禁用状态）

### 4. 性能优化
- 大量复选框考虑使用虚拟列表
- 避免在复选框内部进行复杂计算
- 合理使用动画，避免过度动画影响性能

### 5. 无障碍访问
- 为每个复选框提供有意义的标签
- 支持完整的键盘导航
- 确保屏幕阅读器能正确读取状态信息

## 相关组件

- [按钮组件](../qml_components/buttons.md)
- [下拉选择组件](../qml_components/select_dropdowns.md)
- [范围滑块组件](../qml_components/range_sliders.md)
- [选项卡组件](../qml_components/tabs.md)

---

*最后更新: 2026-02-08*  
*遵循项目 UI 渲染可验证性规则*