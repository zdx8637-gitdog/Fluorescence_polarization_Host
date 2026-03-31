# 下拉选择组件 (Select Dropdowns) - Default 变种精简版

## 组件概述

**文件**: `.trae/skills/qml-ui-architect/qml_components/select_dropdowns/default_select_dropdowns.qml`

Default 变种是下拉选择组件的基础样式精简版本，提供中等尺寸、默认颜色和标准样式的下拉选择控件。该组件支持完整的下拉选择功能，包括字段集分组、键盘导航和无障碍访问，严格遵循项目 UI 渲染可验证性规范。

### 精简版特性 ✅
- **Qt6 原生兼容**: 使用 QtQuick 6.0 系列模块，零 Qt5 兼容代码
- **渲染可验证性**: 完整的自检能力和状态报告，符合项目规范
- **UI-Only 原则**: 零业务逻辑，纯展示组件
- **精简实现**: 仅支持 Default 变种，移除其他变种支持代码
- **路径明确**: 组件路径清晰，便于智能体引用
- **Skill专用**: 专为智能体技能开发优化

## 原始代码参考

精简版组件代码位于 [default_select_dropdowns.qml](file:///e:/pythonproject/QML_QSS/.trae/skills/qml-ui-architect/qml_components/select_dropdowns/default_select_dropdowns.qml)，以下为 Default 变种的关键属性定义：

```qml
// Default 变种属性配置
property string sizeVariant: "md" // 仅支持 md 尺寸
property string colorVariant: "" // 空字符串表示默认颜色
property string styleVariant: "default" // 仅支持 default 样式
property string placeholderText: "Select an option..."
property int selectedIndex: -1
property var model: ListModel {}
property bool enabled: true
property string fieldsetLegend: "" // 字段集图例
property string fieldsetHelper: "" // 字段集帮助文本
property bool open: false // 下拉框展开状态

// 渲染验证属性
property string renderStatus: "UI_RENDER_PENDING" // UI_RENDER_PENDING/OK/WARN/FAIL
readonly property bool _finalValidationDone: false
readonly property bool _layoutStabilized: false
```

## 使用方法

### 基本用法
```qml
import QtQuick 6.0
import QtQuick.Controls 6.0

// 基本下拉选择
Select {
    id: categorySelect
    width: 200
    placeholderText: "选择分类"
    
    model: ListModel {
        ListElement { text: "电子产品" }
        ListElement { text: "服装服饰" }
        ListElement { text: "家居用品" }
        ListElement { text: "食品饮料" }
    }
    
    onSelected: function(index) {
        console.log("选择了:", model.get(index).text)
    }
}
```

### 带字段集的分组选择
```qml
ColumnLayout {
    spacing: 20
    
    // 带图例和帮助文本的字段集
    Select {
        id: countrySelect
        fieldsetLegend: "国家/地区"
        fieldsetHelper: "请选择您的居住国家"
        placeholderText: "选择国家"
        
        model: ListModel {
            ListElement { text: "中国" }
            ListElement { text: "美国" }
            ListElement { text: "日本" }
            ListElement { text: "德国" }
            ListElement { text: "英国" }
        }
        
        Layout.fillWidth: true
    }
    
    // 带初始选择
    Select {
        id: citySelect
        fieldsetLegend: "城市"
        placeholderText: "选择城市"
        selectedIndex: 0 // 默认选择第一项
        
        model: ListModel {
            ListElement { text: "北京" }
            ListElement { text: "上海" }
            ListElement { text: "广州" }
            ListElement { text: "深圳" }
        }
        
        Layout.fillWidth: true
    }
}
```

### 动态模型更新
```qml
ColumnLayout {
    spacing: 10
    
    Select {
        id: dynamicSelect
        placeholderText: "选择项目"
        Layout.fillWidth: true
        
        // 动态更新模型
        Component.onCompleted: {
            // 模拟异步数据加载
            Qt.callLater(function() {
                model.clear()
                model.append({text: "项目A"})
                model.append({text: "项目B"})
                model.append({text: "项目C"})
            })
        }
    }
    
    Button {
        text: "添加新选项"
        onClicked: {
            dynamicSelect.model.append({text: "新项目" + Math.random()})
        }
    }
    
    Button {
        text: "清空选择"
        onClicked: {
            dynamicSelect.selectedIndex = -1
        }
    }
}
```

### 禁用状态
```qml
GridLayout {
    columns: 2
    rowSpacing: 10
    columnSpacing: 20
    
    // 默认样式启用状态
    Select {
        styleVariant: "default"
        placeholderText: "启用状态"
        model: ListModel { ListElement { text: "选项1" } }
        Layout.fillWidth: true
    }
    
    // 默认样式禁用状态
    Select {
        styleVariant: "default"
        placeholderText: "禁用状态"
        enabled: false
        model: ListModel { ListElement { text: "选项1" } }
        Layout.fillWidth: true
    }
}
```

## 渲染可验证性实现

### 项目级规范合规性
组件严格遵循 **UI 渲染可验证性规范**：

| 规范要求 | 实现机制 | 说明 |
|---------|---------|------|
| 禁止 onCompleted 立即判定 | `Qt.callLater` + 防抖定时器 | 延迟验证确保布局稳定 |
| 尺寸稳定性验证 | 宽度/高度变化防抖检测 | 防止频繁触发验证 |
| 显式状态外显 | `renderStatus` 属性 | UI_RENDER_PENDING/OK/WARN/FAIL |
| 布局稳定延迟 | 50ms 布局稳定定时器 | 等待布局计算完成 |
| 强制日志输出 | 标准渲染日志输出 | 符合项目日志规范 |

### 分层验证策略
```qml
// 渲染验证逻辑（精简版）
Component.onCompleted: {
    Qt.callLater(function() {
        if (width > 0 && height > 0) {
            renderStatus = "UI_RENDER_OK"
            _finalValidationDone = true
        } else {
            renderStatus = "UI_RENDER_FAIL"
            console.warn("[UI_RENDER_FAIL] Select component is not renderable")
        }
    })
}
```

### 防抖机制设计
- **定时器验证**: 使用 `Qt.callLater` 延迟验证
- **变化聚合**: `widthChanged`/`heightChanged` 触发重新验证
- **单次验证**: `_finalValidationDone` 标志防止重复验证

## 字段集（fieldset）支持

### 结构化布局容器
```qml
ColumnLayout {
    anchors.fill: parent
    spacing: 4
    
    Label { id: legendLabel }      // 上图例（条件可见）
    Item { id: selectComponent }   // 主选择区
    Label { id: helperLabel }      // 下帮助文本（条件可见）
}
```

### 动态高度计算
**总高度公式**：
```
总高度 = 基础组件高度 + (图例高度 + 边距) + (帮助文本高度 + 边距)
```

**计算细节**：
- 图例高度：`fontSize * 0.9 * 1.5`（1.5为行高系数）
- 帮助文本高度：`fontSize * 0.85 * 1.5`
- 智能间距：仅在标签可见时添加对应边距

## 性能优化

### 列表渲染优化
```qml
ListView {  // 替代低效的 Flickable+Column+Repeater
    id: dropdownList
    model: control.model
    delegate: Item { /* 轻量级委托 */ }
    boundsBehavior: Flickable.StopAtBounds
    clip: true
}
```

**关键优化点**：
1. **委托回收**: `ListView` 自动回收不可见项，内存恒定
2. **按需渲染**: 仅渲染可视区域项，CPU 负载可控
3. **滚动优化**: `StopAtBounds` 避免过度滚动，`clip: true` 防止溢出绘制

### 内存管理策略
1. **高度限制**: `Math.min(contentHeight, 300)` 防止无限增长
2. **图片资源**: 无内嵌图片，纯矢量图形（`ShapePath` 绘制箭头）
3. **颜色计算**: 使用 `Qt.rgba()` 动态生成，避免颜色常量爆炸

## 键盘导航和无障碍访问

### 完整键盘支持
```qml
Keys.onPressed: function(event) {
    if (!control.enabled) return
    
    if (event.key === Qt.Key_Space || event.key === Qt.Key_Enter || Qt.Key_Return) {
        control.toggle()        // 空格/回车：切换下拉
    } else if (event.key === Qt.Key_Down && !control.open) {
        control.open = true    // 向下键：展开下拉
        control.opened()
    } else if (event.key === Qt.Key_Escape && control.open) {
        control.open = false   // ESC键：关闭下拉
        control.closed()
    }
}
```

**导航逻辑**：
- **焦点获取**: `activeFocusOnTab: control.enabled`
- **状态切换**: 支持全键盘操作，无需鼠标
- **即时反馈**: 触发对应信号（`opened`/`closed`）

### 交互状态完整性
| 交互状态 | 视觉反馈 | 键盘支持 |
|---------|---------|---------|
| 悬停 | `hoverEffect` 半透明叠加 | N/A |
| 按下 | `pressAnimation` 缩放效果 | 空格/回车 |
| 焦点 | `focusIndicator` 边框高亮 | Tab 键导航 |
| 禁用 | 整体半透明，颜色去饱和 | 忽略输入 |

## 常见问题与解决方案

### Q1: 下拉框位置不正确
**可能原因**：
1. 字段集布局未稳定
2. 坐标转换失败
3. 父容器尺寸变化

**解决方案**：
```qml
// 添加调试输出
Select {
    Component.onCompleted: {
        console.log("组件尺寸:", width, height)
        console.log("字段集图例:", fieldsetLegend)
        console.log("布局稳定:", internal._layoutStabilized)
    }
    
    // 强制重新计算位置
    onOpenChanged: {
        if (open) {
            Qt.callLater(function() {
                dropdownPopup.x = 0
                dropdownPopup.y = internal.calculateDropdownY()
                dropdownPopup.width = internal.calculateDropdownWidth()
            })
        }
    }
}
```

### Q2: 大型列表性能问题
**可能原因**：
1. 委托过于复杂
2. 模型数据过多
3. 频繁模型更新

**优化建议**：
```qml
Select {
    // 1. 启用缓存
    model: ListModel {
        // 大量数据时考虑分页加载
    }
    
    // 2. 简化委托（使用默认轻量级委托）
    
    // 3. 限制显示高度
    // 已在内部实现：Math.min(contentHeight, 300)
}
```

### Q3: 渲染状态始终为 PENDING
**可能原因**：
1. 验证定时器未触发
2. 组件尺寸为0
3. 布局未稳定

**解决方案**：
```qml
Select {
    Component.onCompleted: {
        // 手动触发验证
        Qt.callLater(function() {
            if (width > 0 && height > 0) {
                renderStatus = "UI_RENDER_OK"
            } else {
                console.warn("组件尺寸异常，无法验证渲染状态")
            }
        }, 200) // 延长等待时间
    }
}
```

## Skill 使用说明

### 智能体开发指引
1. **组件引用**: 直接使用 `.trae/skills/qml-ui-architect/qml_components/select_dropdowns/default_select_dropdowns.qml`
2. **变种限制**: 仅支持 Default 变种（sizeVariant="md", styleVariant="default"）
3. **数据绑定**: 使用 `model` 属性提供选项数据
4. **渲染验证**: 组件包含完整渲染状态检测

### 代码生成示例
```qml
// 智能体生成的下拉选择代码示例
Select {
    width: 200
    placeholderText: "请选择"
    fieldsetLegend: "分类"
    
    model: ListModel {
        ListElement { text: "选项一" }
        ListElement { text: "选项二" }
        ListElement { text: "选项三" }
    }
    
    onSelected: function(index) {
        console.log("用户选择了:", index)
    }
}
```

### 精简版限制说明
- **仅支持 Default 变种**: 不支持 ghost、primary 等其他样式变种
- **仅支持 md 尺寸**: 不支持 xs、sm、lg、xl 等其他尺寸变种
- **简化验证逻辑**: 保持核心验证，移除复杂状态机
- **移除高级功能**: 专注于基本下拉选择功能

## 相关组件
- [按钮组件](../buttons/buttons.md)
- [复选框组件](../checkboxes/checkboxes.md)
- [状态指示器组件](../status_indicators/status_indicators.md)
- [表格组件](../table/table.md)
- [页脚组件](../foot/foot.md)

---
*最后更新: 2026-02-08*  
*精简版下拉选择组件，专为智能体技能开发优化*  
*✅ 当前组件为技能专用精简版，仅支持 Default 变种，符合所有项目规范要求*