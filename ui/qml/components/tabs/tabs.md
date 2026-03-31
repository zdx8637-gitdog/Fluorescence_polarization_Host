# 选项卡组件 (Tabs) - Radio Tabs (Box Style) 变种

## 组件概述

**文件**: 
- `qml/DaisyTabRadio.qml` (单选选项卡)
- `qml/DaisyTabs.qml` (选项卡容器)
- `qml/DaisyTabBase.qml` (选项卡基类)
- `qml/DaisyTabContent.qml` (选项卡内容区)

Radio Tabs (Box Style) 变种提供互斥选择的选项卡界面，采用三层视觉结构（白色面板 + 灰色盒子 + 透明/白色标签），适用于需要明确当前选中状态的场景。该组件遵循严格的UI渲染可验证性规则，包含多层渲染状态检测机制。

## 重要修复经验总结

### 修复 1: RadioButton 互斥逻辑修复

**问题**: 多个 RadioButton 无法互斥选择，可以同时选中多个

**根本原因**: 各个 RadioButton 实例没有共享同一个 ButtonGroup

**修复方案** - 使用 ButtonGroup:
```qml
// ✅ 正确 - 容器级 ButtonGroup 确保互斥
Control {
    id: tabsContainer
    property var model: ["Tab 1", "Tab 2", "Tab 3"]
    property int currentIndex: 0

    ButtonGroup {
        id: radioButtonGroup  // 所有 RadioButton 共享此组
    }

    contentItem: Row {
        spacing: 0
        Repeater {
            model: tabsContainer.model
            delegate: RadioButton {
                required property int index
                required property var modelData

                text: modelData
                checked: index === tabsContainer.currentIndex
                ButtonGroup.group: radioButtonGroup  // 关键：共享 group

                onCheckedChanged: {
                    if (checked) tabsContainer.currentIndex = index
                }
            }
        }
    }
}
```

### 修复 2: Tabs 间距问题修复

**问题**: 选项卡之间间距过大，无法实现紧密排列的视觉效果

**根本原因**: 使用了 `RowLayout`，它会自动分配空间，且默认有间距

**修复方案** - 使用 Row 替代 RowLayout:
```qml
// ❌ 错误 - RowLayout 自动分配空间，产生过大间距
RowLayout {
    Repeater {
        delegate: RadioButton {
            Layout.fillWidth: true  // 导致自动分布
        }
    }
}

// ✅ 正确 - Row 紧密排列
Row {
    spacing: 0  // 无缝衔接
    anchors.centerIn: parent  // 整体居中

    Repeater {
        model: tabsContainer.model
        delegate: RadioButton {
            required property int index
            required property var modelData
            // 不需要 Layout.fillWidth
        }
    }
}
```

### 修复 3: 单实例 vs 容器模式

**问题**: 单独创建多个 RadioButton 实例时，状态同步复杂且容易出错

**修复方案** - 使用容器模式:
```qml
// ❌ 错误 - 单独实例难以管理
RadioButton { id: tab1; checked: true }
RadioButton { id: tab2 }
RadioButton { id: tab3 }

// ✅ 正确 - 容器 + model 驱动
Control {
    property var model: ["Tab 1", "Tab 2", "Tab 3"]
    property int currentIndex: 0

    Row {
        Repeater {
            model: tabsContainer.model
            delegate: RadioButton {
                required property int index
                text: modelData
                checked: index === tabsContainer.currentIndex
            }
        }
    }
}
```

### 修复 4: Qt6 Strict Mode 适配

**问题**: Delegate 中 `index` 和 `modelData` 未定义

**修复**: 显式声明 required properties
```qml
Repeater {
    model: tabsModel
    delegate: RadioButton {
        required property int index
        required property var modelData
        // 现在可以安全使用
        text: modelData
        checked: index === currentIndex
    }
}
```

## 原始代码参考

### 核心组件：DaisyTabRadio.qml (Box Style 部分)

完整组件代码位于 [DaisyTabRadio.qml](file:///e:/pythonproject/QML_QSS/qml/DaisyTabRadio.qml)，以下为 Box Style 变种的关键属性定义：

```qml
// Box Style 特定颜色定义
readonly property color colorBoxBackground: "#e5e7eb"  // 浅灰色 - 盒子容器背景
readonly property color colorBoxBorder: "#d1d5db"      // 边框颜色
readonly property color colorTabInactive: "transparent" // 透明 - 显示盒子背景
readonly property color colorTabActive: "#ffffff"      // 白色 - 激活标签

// Box Style 样式计算
property color backgroundColor: {
    if (control.checked) {
        if (control.styleVariant === "box") return colorTabActive  // 最亮 - 激活标签
        return colorBase300 // 默认激活
    } else {
        if (control.styleVariant === "box") return colorTabInactive  // 中间 - 非激活标签
        return "transparent"
    }
}

// Box Style 圆角计算
property real radius: {
    if (control.styleVariant === "box") return 4
    if (control.styleVariant === "lift") return control.checked ? 4 : 0
    return 0
}

// Box Style 阴影属性
property bool showBoxShadow: control.styleVariant === "box" && control.checked
```

### 容器组件：DaisyTabs.qml

```qml
// Box Style 容器布局
readonly property real containerRadius: {
    // calc(min(var(--tab-height) / 2, var(--radius-field)) + min(0.25rem, var(--tabs-box-radius)))
    var radiusField = 4 // --radius-field = 0.25rem = 4px
    var tabsBoxRadius = 12 // 3 * radiusField
    var min1 = Math.min(tabHeight / 2, radiusField)
    var min2 = Math.min(4, tabsBoxRadius) // 0.25rem = 4px
    return min1 + min2
}

// Box Style 背景层
Rectangle {
    id: boxBackground
    anchors.fill: parent
    radius: containerRadius
    color: colorBoxBackground
    visible: control.styleVariant === "box"
    border.width: 1
    border.color: colorBoxBorder
}
```

## 使用方法

### 基本用法

```qml
import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0

// Radio Tabs (Box Style) 完整示例
DaisyTabs {
    id: tabsContainer
    styleVariant: "box" // 关键：指定 box style
    colorVariant: "primary"
    sizeVariant: "md"
    
    // 选项卡项（互斥选择）
    DaisyTabRadio {
        text: "选项卡1"
        checked: true // 默认选中第一个
        onToggled: if (checked) console.log("选中选项卡1")
    }
    
    DaisyTabRadio {
        text: "选项卡2"
        onToggled: if (checked) console.log("选中选项卡2")
    }
    
    DaisyTabRadio {
        text: "选项卡3"
        onToggled: if (checked) console.log("选中选项卡3")
    }
    
    // 选项卡内容区
    DaisyTabContent {
        // 选项卡1内容
        StackLayout {
            currentIndex: tabsContainer.currentIndex
            Item { /* 内容1 */ }
            Item { /* 内容2 */ }
            Item { /* 内容3 */ }
        }
    }
}
```

### 动态内容切换

```qml
ColumnLayout {
    spacing: 20
    
    DaisyTabs {
        id: productTabs
        styleVariant: "box"
        sizeVariant: "lg"
        
        DaisyTabRadio {
            id: descriptionTab
            text: "产品描述"
            checked: true
        }
        
        DaisyTabRadio {
            id: specsTab
            text: "规格参数"
        }
        
        DaisyTabRadio {
            id: reviewsTab
            text: "用户评价"
        }
    }
    
    // 内容区域根据选中选项卡动态显示
    Loader {
        Layout.fillWidth: true
        Layout.preferredHeight: 400
        
        sourceComponent: {
            if (descriptionTab.checked) return descriptionComponent
            if (specsTab.checked) return specsComponent
            if (reviewsTab.checked) return reviewsComponent
            return null
        }
    }
}

// 各个内容组件
Component {
    id: descriptionComponent
    Text { text: "产品描述内容..." }
}

Component {
    id: specsComponent
    Text { text: "规格参数内容..." }
}

Component {
    id: reviewsComponent
    Text { text: "用户评价内容..." }
}
```

### 带图标的 Radio Tabs

```qml
DaisyTabs {
    styleVariant: "box"
    sizeVariant: "md"
    
    DaisyTabRadio {
        text: "首页"
        iconSource: "qrc:/icons/home.svg"
        checked: true
    }
    
    DaisyTabRadio {
        text: "设置"
        iconSource: "qrc:/icons/settings.svg"
    }
    
    DaisyTabRadio {
        text: "帮助"
        iconSource: "qrc:/icons/help.svg"
    }
}
```

### 响应式尺寸调整

```qml
ColumnLayout {
    spacing: 20
    
    // 不同尺寸的 Radio Tabs
    Text { text: "超小尺寸 (xs):"; font.bold: true }
    DaisyTabs {
        styleVariant: "box"
        sizeVariant: "xs"
        DaisyTabRadio { text: "标签1"; checked: true }
        DaisyTabRadio { text: "标签2" }
    }
    
    Text { text: "小尺寸 (sm):"; font.bold: true }
    DaisyTabs {
        styleVariant: "box"
        sizeVariant: "sm"
        DaisyTabRadio { text: "标签1"; checked: true }
        DaisyTabRadio { text: "标签2" }
    }
    
    Text { text: "中尺寸 (md - 默认):"; font.bold: true }
    DaisyTabs {
        styleVariant: "box"
        sizeVariant: "md"
        DaisyTabRadio { text: "标签1"; checked: true }
        DaisyTabRadio { text: "标签2" }
    }
    
    Text { text: "大尺寸 (lg):"; font.bold: true }
    DaisyTabs {
        styleVariant: "box"
        sizeVariant: "lg"
        DaisyTabRadio { text: "标签1"; checked: true }
        DaisyTabRadio { text: "标签2" }
    }
}
```

## 注意事项（基于技术分析）

### 1. 渲染可验证性关键点

#### 组件初始化时机问题
**严重风险**：在 `Component.onCompleted` 中立即进行最终渲染判定可能导致误判。

**正确实践**：
```qml
// DaisyTabs.qml 中的正确做法
Timer {
    id: renderVerificationTimer
    interval: 50 // 等待50ms确保尺寸稳定
    running: true
    onTriggered: {
        updateRenderStatus()
    }
}
```

**避免**：
```qml
// ❌ 错误的做法：立即验证
Component.onCompleted: {
    updateRenderStatus() // 可能尺寸尚未稳定
}
```

#### 最小尺寸验证
Box Style 有特殊的最小尺寸要求：
- 容器宽度：至少容纳最宽的选项卡
- 容器高度：tabHeight + 容器padding
- 选项卡自身：implicitWidth > 40px, implicitHeight > tabHeight

### 2. Qt6 兼容性要点

#### 属性绑定语法
**问题**：Qt6 严格要求属性绑定的正确语法。

**错误示例**（[DaisyTabLabel.qml](file:///e:/pythonproject/QML_QSS/qml/DaisyTabLabel.qml#L65-L95)）：
```qml
readonly property color baseColor: (function() {
    var variant = container.colorVariant || "";
    switch (variant) {
        // ...
    }
})() // ❌ Qt6 中可能导致绑定失效
```

**正确示例**：
```qml
readonly property color baseColor: {
    var variant = container.colorVariant || "";
    switch (variant) {
        // ...
    }
} // ✅ 标准的属性绑定语法
```

#### Loader 组件规范
**强制要求**：`sourceComponent` 绑定若使用 JavaScript 代码块，必须包含显式的 `return` 语句。

```qml
Loader {
    sourceComponent: {
        if (condition1) return component1
        if (condition2) return component2
        return null // ✅ 必须显式返回
    }
}
```

### 3. Box Style 特有布局注意事项

#### 三层结构约束
Box Style 采用三明治布局结构：
1. **外层容器**：提供整体布局和定位
2. **盒子背景层**：灰色背景矩形，定义视觉容器边界
3. **选项卡层**：透明/白色标签，位于盒子背景之上

**布局要求**：
- 盒子背景必须完全包裹所有选项卡
- 选项卡必须正确锚定在盒子背景内
- 激活的选项卡需突出显示（白色背景）

#### Row vs RowLayout 选择
**关键区别**：
- **RowLayout**：自动分配空间，默认有间距，适用于均匀分布场景
- **Row**：紧密排列，手动控制间距，适用于 Tabs 的无缝衔接

**正确用法**（Tabs 组件）：
```qml
// ✅ 正确 - Row 紧密排列
Row {
    spacing: 0  // 无缝衔接
    anchors.centerIn: parent
    Repeater {
        model: ["Tab1", "Tab2", "Tab3"]
        delegate: RadioButton {
            required property int index
            required property var modelData
            text: modelData
            // 不需要 Layout.fillWidth
        }
    }
}
```

**错误用法**：
```qml
// ❌ 错误 - RowLayout 导致自动分布和过大间距
RowLayout {
    Repeater {
        delegate: RadioButton {
            Layout.fillWidth: true  // 导致自动分布
        }
    }
}
```

#### 圆角计算复杂性
Box Style 的圆角是复合计算：
```qml
readonly property real containerRadius: {
    // calc(min(var(--tab-height) / 2, var(--radius-field)) + min(0.25rem, var(--tabs-box-radius)))
    var radiusField = 4 // --radius-field = 0.25rem = 4px
    var tabsBoxRadius = 12 // 3 * radiusField
    var min1 = Math.min(tabHeight / 2, radiusField)
    var min2 = Math.min(4, tabsBoxRadius)
    return min1 + min2
}
```

**常见错误**：
- 使用固定值而非动态计算
- 忽略选项卡高度对圆角的影响
- 未正确处理边界情况（极小的tabHeight）

### 4. 状态管理与互斥逻辑

#### Radio Tabs 互斥机制
Radio Tabs 基于 `RadioButton` 实现互斥选择：
- `checked` 属性确保只有一个选项卡被选中
- **`ButtonGroup` 必须显式定义**以确保互斥关系（Qt6 要求）
- 状态变化通过 `onCheckedChanged` 或 `onToggled` 信号通知

**关键实现**（修复后使用 ButtonGroup）：
```qml
// ✅ 正确 - 显式 ButtonGroup 确保互斥
Control {
    id: tabsContainer
    property int currentIndex: 0

    ButtonGroup {
        id: radioButtonGroup  // 所有 RadioButton 共享此组
    }

    Row {
        spacing: 0
        Repeater {
            model: ["Tab 1", "Tab 2", "Tab 3"]
            delegate: RadioButton {
                required property int index
                required property var modelData

                text: modelData
                checked: index === tabsContainer.currentIndex
                ButtonGroup.group: radioButtonGroup  // 关键：共享 group

                onCheckedChanged: {
                    if (checked) tabsContainer.currentIndex = index
                }
            }
        }
    }
}
```

**常见错误**（缺少 ButtonGroup）：
```qml
// ❌ 错误 - 没有共享 ButtonGroup，无法互斥
Row {
    RadioButton { checked: true }
    RadioButton { }
    RadioButton { }
}
```

#### 状态同步问题
**风险**：多个组件间的状态可能不同步。

**解决方案**：
1. **单一数据源**：使用ViewModel或中央状态管理
2. **事件驱动**：通过信号-槽机制同步状态
3. **防抖处理**：避免快速切换导致的状态不一致

### 5. 性能优化要点

#### 绑定优化
**问题**：多级嵌套的属性绑定可能导致频繁重算。

**优化策略**：
```qml
// 优化前：每次访问都计算
property color backgroundColor: calculateBackgroundColor()

// 优化后：变化时计算，缓存结果
property color backgroundColor
onCheckedChanged: backgroundColor = calculateBackgroundColor()
onStyleVariantChanged: backgroundColor = calculateBackgroundColor()
```

#### 虚拟化支持
**大型选项卡列表**：考虑实现虚拟化渲染。

```qml
ListView {
    id: tabsListView
    orientation: ListView.Horizontal
    model: largeTabModel
    
    // 仅渲染可见区域的选项卡
    cacheBuffer: 200
    reuseItems: true
    
    delegate: DaisyTabRadio {
        text: model.title
        // ...
    }
}
```

## 常见渲染问题与解决方案

### Q1: Box Style 选项卡不显示或显示异常
**可能原因**：
1. 容器尺寸为0
2. 样式计算错误
3. 颜色映射失效

**诊断步骤**：
1. 检查控制台输出：查找 `UI_RENDER_FAIL` 或 `UI_RENDER_WARN` 日志
2. 验证容器尺寸：`console.log("容器尺寸:", width, height)`
3. 检查样式变量：`console.log("styleVariant:", styleVariant)`

### Q2: 选项卡点击无响应
**可能原因**：
1. 事件被拦截
2. 状态绑定错误
3. 父容器阻止事件传递

**解决方案**：
```qml
// 添加调试输出
DaisyTabRadio {
    onClicked: console.log("选项卡点击")
    onToggled: console.log("选项卡切换:", checked)
    
    // 确保可交互
    enabled: true
    visible: true
}
```

### Q3: 布局错位或重叠
**可能原因**：
1. 锚点冲突
2. 尺寸计算错误
3. 容器嵌套问题

**调试方法**：
```qml
// 添加边框辅助调试
Rectangle {
    border.width: 1
    border.color: "red"
    color: "transparent"
}
```

### Q4: 动画卡顿或闪烁
**可能原因**：
1. 绑定循环
2. 过多并行动画
3. 硬件加速未启用

**优化建议**：
1. 启用硬件加速：`layer.enabled: true`
2. 减少动画数量
3. 使用 `Behavior` 而非 `Animation` 直接控制

## 技术要点总结

### 1. 架构设计模式
- **复合组件模式**：DaisyTabs 作为容器，管理多个 DaisyTabRadio
- **装饰器模式**：样式变体通过计算属性动态装饰基础组件
- **状态模式**：不同状态（normal/hovered/checked/active）对应不同样式

### 2. 渲染验证体系
- **多级验证**：组件级 + 容器级验证
- **延迟验证**：使用Timer避免初始尺寸不稳定
- **实时监控**：尺寸/可见性变化触发重新验证

### 3. Qt6 最佳实践
- **模块导入**：统一使用 `import QtQuick 6.0`
- **属性绑定**：避免IIFE，使用标准绑定语法
- **效果处理**：用渐变模拟阴影，避免不兼容效果

### 4. 性能关键路径
- **绑定优化**：减少深度绑定，使用缓存
- **按需渲染**：Loader的异步加载和惰性激活
- **资源管理**：图标资源的懒加载和复用

## 最佳实践

### 1. 布局设计
- 为容器预留足够的最小尺寸
- 使用响应式布局适应不同屏幕尺寸
- 避免嵌套过多布局管理器

### 2. 状态管理
- 使用ViewModel管理选项卡状态
- 实现防抖机制避免快速切换问题
- 提供清晰的状态变更信号

### 3. 测试验证
- 测试所有样式变体（default/border/lift/box）
- 测试所有尺寸变体（xs/sm/md/lg/xl）
- 测试边界情况（空状态、单选项卡、超长文本）

### 4. 无障碍访问
- 为每个选项卡设置 `ariaLabel`
- 支持键盘导航（Tab/箭头键）
- 提供屏幕阅读器友好的状态描述

## 相关组件

- [按钮组件](../qml_components/buttons.md)
- [状态指示器](../qml_components/status_indicators.md)
- [下拉选择](../qml_components/select_dropdowns.md)
- [表格组件](../qml_components/table.md)

---

*最后更新: 2026-02-09*  
*添加了 ButtonGroup 互斥修复和 Row/RowLayout 布局修复经验*  
*遵循项目 UI 渲染可验证性规则*