# 表格组件 (Table) - Basic Table 变种

## 组件概述

**文件**: `qml/BasicTable.qml`

Basic Table 变种是表格组件的基础样式，提供中等尺寸和默认颜色方案的数据表格控件。该组件采用 UI-Only 设计原则，所有业务逻辑委托给后端数据提供者，支持排序、选择、斑马纹等高级功能，严格遵循项目 UI 渲染可验证性规范。

## 重要修复经验总结

### 修复 1: QAbstractListModel 数据访问

**问题**: 表格无法显示数据，delegate 中无法访问 model 数据

**根本原因**:
1. Python 端的 `TableDataModel.data()` 方法只返回了 `DisplayRole`，没有返回完整的行数据
2. 缺少 `roleNames()` 方法，QML 无法访问自定义 role

**修复方案**:

```python
# Python 端修复 (main.py)
class TableDataModel(QAbstractListModel):
    def data(self, index, role=Qt.DisplayRole):
        if not index.isValid() or index.row() >= len(self._data):
            return None
        item = self._data[index.row()]

        if role == Qt.DisplayRole:
            return str(item.get(self._columns[index.column()], ""))
        elif role == Qt.UserRole:
            return item  # 关键：返回完整行数据供 QML 使用
        return None

    def roleNames(self):
        """关键：暴露自定义 role 给 QML"""
        roles = super().roleNames()
        roles[Qt.UserRole] = b"UserRole"
        return roles
```

```qml
// QML 端使用方式
ListView {
    model: tableModel
    delegate: Row {
        required property var model  // model 包含 UserRole
        Text { text: model.UserRole.name }
        Text { text: model.UserRole.age }
    }
}
```

### 修复 2: Qt6 Strict Mode - Delegate Required Properties

**问题**: `index` 和 `modelData` 在 delegate 中未定义

**修复**: 必须显式声明 required properties

```qml
// ✅ 正确
Repeater {
    model: tableModel
    delegate: Rectangle {
        required property int index
        required property var modelData
        // 现在可以安全使用 index 和 modelData
    }
}
```

### 修复 3: Table 组件架构重构 (违反 Qt Quick 布局规则)

**问题**: `ColumnLayout` + `Flickable` + `ListView` 三者叠加导致布局冲突，表格无法显示或滚动

**根本原因 - 违反 Qt Quick 布局基本规则**:

Qt Quick 的布局系统有以下核心规则：

1. **Flickable 的内容尺寸由其 contentItem/children 决定**，不能由外部布局管理器强制填充
2. **ColumnLayout 会强制管理所有子项的尺寸和位置**，与 ListView 自身的滚动管理冲突
3. **ListView 本身就是可滚动组件**，将其放入 Flickable 中会造成"滚动嵌套滚动"的冲突
4. **多个锚点系统叠加** (`anchors.fill` + `Layout.fillWidth/Height`) 会导致未定义行为

**错误结构** (违反布局规则):
```qml
// ❌ 错误 - 三重布局冲突
Flickable {
    // Flickable 期望内容决定 contentHeight
    contentItem: ColumnLayout {
        anchors.fill: parent  // 规则1冲突: ColumnLayout 强制填充，与 Flickable 内容尺寸计算冲突

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true  // 规则2冲突: ColumnLayout 管理 vs ListView 自身滚动管理
            // 规则3冲突: ListView 本身可滚动，嵌套在 Flickable 中造成滚动冲突
        }
    }
}
```

**冲突详解**:

| 冲突层级 | 问题描述 | 后果 |
|---------|---------|------|
| Flickable vs ColumnLayout | Flickable 需要计算 contentHeight，但 ColumnLayout 强制锚定填充 | contentHeight 计算错误，无法滚动 |
| ColumnLayout vs ListView | ColumnLayout 尝试控制 ListView 高度，但 ListView 需要自主管理 | 布局循环，高度计算振荡 |
| ListView vs Flickable | 两个可滚动组件嵌套 | 滚动事件冲突，用户交互异常 |
| anchors vs Layout | `anchors.fill` 和 `Layout.fillWidth/Height` 同时生效 | Qt6 严格模式下可能报错或行为未定义 |

**修复结构** - 官方 TableView 模式 (遵循布局规则):
```qml
// ✅ 正确 - Header + ListView 分离
Rectangle {
    // 表头
    Row {
        id: tableHeader
        anchors.top: parent.top
        Repeater {
            model: root.columns
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: modelData.width
                height: headerHeight
                Text { text: modelData.title }
            }
        }
    }

    // 表体
    ListView {
        id: bodyListView
        anchors.top: showHeader ? tableHeader.bottom : parent.top
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        model: root.model
        delegate: Row {
            required property var model
            required property int index
            // 行内容
        }
    }
}
```

## 原始代码参考

完整组件代码位于 [BasicTable.qml](file:///e:/pythonproject/QML_QSS/qml/BasicTable.qml)，以下为 Basic Table 变种的关键属性定义：

```qml
// Basic Table 变种属性配置
property var model: []  // 直接数据模型
property var columns: []  // 列定义
property var dataProvider: null  // 后端数据提供者（推荐）
required property var theme  // 主题系统（必需）

// 视觉行为属性
property bool zebraStriped: false  // 斑马纹
property bool hoverEnabled: true   // 悬停效果
property bool sortEnabled: true    // 排序支持
property bool showHeader: true     // 显示表头
property bool showHorizontalScroll: true  // 水平滚动条
property bool showVerticalScroll: true    // 垂直滚动条

// 选择状态
property int currentRow: -1  // 当前选中行

// 渲染验证
property string renderStatus: "pending"  // UI_RENDER_PENDING/OK/WARN/FAIL
property bool renderValid: false

// 排序状态
property int sortColumn: -1      // 排序列索引
property bool sortAscending: true  // 排序方向
```

## 使用方法

### 基本用法

```qml
import QtQuick 6.0
import QtQuick.Controls 6.0

// 基本表格示例
BasicTable {
    id: dataTable
    width: 800
    height: 400

    // 主题系统（必需）
    theme: TableTheme {
        themeMode: "light"
        sizeVariant: "md"
    }

    // 列定义
    columns: [
        { title: "姓名", field: "name", width: 150 },
        { title: "年龄", field: "age", width: 100 },
        { title: "部门", field: "department", width: 200 },
        { title: "薪资", field: "salary", width: 150 }
    ]

    // 数据模型
    model: [
        { name: "张三", age: 28, department: "技术部", salary: "¥15,000" },
        { name: "李四", age: 32, department: "市场部", salary: "¥12,000" },
        { name: "王五", age: 25, department: "人力资源", salary: "¥10,000" },
        { name: "赵六", age: 40, department: "财务部", salary: "¥18,000" }
    ]

    // 信号处理
    onRowClicked: function(rowIndex) {
        console.log("点击行:", rowIndex, "数据:", model[rowIndex])
    }

    onSortRequested: function(column, ascending) {
        console.log("排序请求:", column, ascending ? "升序" : "降序")
        // 委托给后端处理
        if (dataProvider) {
            dataProvider.sortData(column, ascending)
        }
    }
}
```

### 使用后端数据提供者

```qml
import QtQuick 6.0
import QtQuick.Controls 6.0
import "table_backend.js" as TableBackend

// 使用后端数据提供者的表格
BasicTable {
    id: backendTable
    width: 600
    height: 300

    theme: TableTheme {
        themeMode: "dark"
        sizeVariant: "lg"
    }

    // 后端数据提供者
    dataProvider: TableBackend.createProvider()

    // ...
}
```

## 注意事项（基于技术分析）

### 1. 渲染可验证性关键点

#### 组件初始化时机问题
**严重风险**：在 `Component.onCompleted` 中立即进行最终渲染判定可能导致误判。

**正确实践**：
```qml
// BasicTable.qml 中的正确做法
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
- 表格宽度：必须容纳所有列宽之和
- 表格高度：必须容纳表头 + 至少一行数据
- 单元格：implicitWidth > 40px, implicitHeight > 行高

### 2. Qt6 兼容性要点

#### 属性绑定语法
**问题**：Qt6 严格要求属性绑定的正确语法。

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

### 3. Qt Quick 布局规则 (Critical)

#### 禁止的布局组合
以下组件组合会导致未定义行为，必须避免：

```qml
// ❌ 禁止 - Flickable + Layout 管理的内容
Flickable {
    ColumnLayout {  // 错误: Layout 不应该在 Flickable 中
        anchors.fill: parent
    }
}

// ❌ 禁止 - 滚动组件嵌套
Flickable {
    ListView { }  // 错误: 两个滚动组件嵌套
}

// ❌ 禁止 - 多重锚定
Item {
    anchors.fill: parent
    Layout.fillWidth: true  // 错误: anchors 和 Layout 同时生效
}

// ❌ 禁止 - Layout 内部使用锚定
ColumnLayout {
    Item {
        anchors.centerIn: parent  // 错误: 在 Layout 中使用 anchors
    }
}
```

#### 正确的布局层级
```qml
// ✅ 正确 - 单一布局系统
// 方案1: 使用 Layout 系统
ColumnLayout {
    Item { Layout.fillWidth: true; Layout.preferredHeight: 40 }
    Item { Layout.fillWidth: true; Layout.fillHeight: true }
}

// 方案2: 使用锚点系统
Item {
    Item { id: header; anchors.top: parent.top; height: 40 }
    Item { anchors.top: header.bottom; anchors.bottom: parent.bottom }
}

// 方案3: Table 专用结构 (Header + ListView)
Rectangle {
    Row { id: header; anchors.top: parent.top }
    ListView {
        anchors.top: header.bottom
        anchors.bottom: parent.bottom
        // ListView 自主管理滚动，不嵌套在 Flickable 中
    }
}
```

#### 布局规则检查清单
- [ ] 不在 Flickable 中使用 Layout 管理子项
- [ ] 不嵌套两个可滚动组件 (Flickable/ScrollView/ListView)
- [ ] 不同时使用 `anchors` 和 `Layout` 属性
- [ ] ListView/GridView 直接使用 `anchors` 或 `x/y/width/height` 定位
- [ ] 需要复杂布局时，使用 `header` 和 `footer` 属性而非外部包装

### 4. 数据模型注意事项

#### QAbstractListModel 与 QML 集成
**关键要点**：
1. 必须在 `data()` 方法中返回 `Qt.UserRole` 的完整行数据
2. 必须实现 `roleNames()` 方法暴露自定义 role
3. QML delegate 中使用 `model.UserRole` 访问行数据
4. 数据变更时必须调用 `dataChanged` 信号

#### 动态列宽计算
```qml
// 列宽自适应计算
property real columnWidth: {
    var totalFixedWidth = 0
    var flexibleColumns = 0
    for (var i = 0; i < columns.length; i++) {
        if (columns[i].width > 0) {
            totalFixedWidth += columns[i].width
        } else {
            flexibleColumns++
        }
    }
    var remainingWidth = parent.width - totalFixedWidth
    return flexibleColumns > 0 ? remainingWidth / flexibleColumns : 100
}
```

### 4. 常见渲染问题与解决方案

#### Q1: 表格不显示或显示异常
**可能原因**：
1. model 未正确设置或为空
2. columns 定义错误
3. 尺寸为0

**诊断步骤**：
1. 检查控制台输出：查找 `UI_RENDER_FAIL` 或 `UI_RENDER_WARN` 日志
2. 验证 model 数据：`console.log("Model count:", model.length || model.rowCount())`
3. 检查 columns 定义：`console.log("Columns:", JSON.stringify(columns))`

#### Q2: 单元格数据不显示
**可能原因**：
1. 字段名不匹配
2. model 数据结构错误
3. 缺少 UserRole 数据

**解决方案**：
```qml
// 在 delegate 中添加调试输出
delegate: Row {
    required property var model
    Component.onCompleted: {
        console.log("Row data:", JSON.stringify(model.UserRole))
    }
}
```

## 技术要点总结

### 1. 架构设计模式
- **Model-View 分离**: Python 端 QAbstractListModel，QML 端 View
- **数据驱动**: 所有数据通过 model 传递，不硬编码
- **渲染验证**: Timer-based 防抖验证机制

### 2. Qt6 最佳实践
- **模块导入**: 统一使用 `import QtQuick 6.0`
- **属性绑定**: 避免 IIFE，使用标准绑定语法
- **Delegate 属性**: 显式声明 required property int index 和 var modelData

### 3. 性能关键路径
- **按需渲染**: 只渲染可见行
- **数据缓存**: 在 UserRole 中返回完整行数据避免重复查询
- **信号优化**: 批量更新时使用 dataChanged 信号

## 相关组件

- [按钮组件](../buttons/buttons.md)
- [状态指示器](../status_indicators/status_indicators.md)
- [下拉选择](../select_dropdowns/select_dropdowns.md)
- [选项卡](../tabs/tabs.md)

---

*最后更新: 2026-02-09*
*添加了 QAbstractListModel 数据访问修复和 Qt6 Strict Mode 适配经验*
*遵循项目 UI 渲染可验证性规则*
