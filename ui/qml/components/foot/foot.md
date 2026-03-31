# 页脚组件 (Footer) - Qt6 合规精简版

## 组件概述

**文件**: `.trae/skills/qml-ui-architect/qml_components/foot/qt6_footer.qml`
**依赖组件**: `.trae/skills/qml-ui-architect/qml_components/foot/social_icon.qml`

Footer 组件是完全重构的 Qt6 合规精简版本，提供深色背景、白色文字和社交媒体图标的底部导航区域。该组件已解决所有架构缺陷，完全符合项目 UI 渲染可验证性规范和 UI-Only 开发原则。

### 精简版特性 ✅
- **Qt6 原生兼容**: 使用 QtQuick 6.0 系列模块，零 Qt5 兼容代码
- **渲染可验证性**: 完整的自检能力和状态报告，符合项目规范
- **UI-Only 原则**: 零业务逻辑，纯展示组件，数据通过 required property 传入
- **精简实现**: 移除复杂资源文件夹，核心功能内联实现
- **信号驱动**: 事件通过信号通知，业务逻辑委托给后端处理
- **Skill专用**: 专为智能体技能开发优化，路径引用清晰明确

## 组件接口

### 重要修复: Footer 宽度扩展

**问题**: Footer 宽度无法随父容器扩展，始终固定在 400px

**根本原因**: 设置了 `implicitWidth: FooterConstants.defaultWidth`，阻止了父容器驱动的宽度扩展

**修复方案**:
```qml
// ❌ 错误 - 固定宽度阻止扩展
Rectangle {
    implicitWidth: FooterConstants.defaultWidth  // 400px
    implicitHeight: FooterConstants.defaultHeight
}

// ✅ 正确 - 移除 implicitWidth，允许父容器驱动
Rectangle {
    // implicitWidth 不设置，让父容器决定宽度
    implicitHeight: FooterConstants.defaultHeight
}
```

使用示例:
```qml
// 在父容器中使用
ColumnLayout {
    Footer {
        Layout.fillWidth: true  // 现在可以正确扩展
        Layout.preferredHeight: 80
        currentYear: "2026"
        twitterUrl: "https://twitter.com/..."
        youtubeUrl: "https://youtube.com/..."
        facebookUrl: "https://facebook.com/..."
    }
}
```

### 必需数据属性（必须从后端传入）
```qml
// 当前年份（由后端计算并提供）
required property string currentYear

// 社交媒体链接（由后端配置提供）
required property string twitterUrl
required property string youtubeUrl
required property string facebookUrl
```

### 样式属性（可覆盖）
```qml
property color backgroundColor: "#2d3748"  // 背景色
property color contentColor: "#e2e8f0"     // 文字和图标颜色
property int iconSize: 24                  // 图标尺寸
property int spacing: 16                   // 元素间距
property int padding: 24                   // 内边距
```

### 信号接口
```qml
// 社交媒体链接点击事件
signal socialLinkClicked(string url)

// 渲染状态变化事件
signal renderStatusChanged(string status)
```

### 渲染可验证性属性
```qml
// 渲染状态（UI_RENDER_OK/WARN/FAIL）
property string renderStatus: "UI_RENDER_OK"

// 最小渲染尺寸
readonly property int minimalWidth: 320
readonly property int minimalHeight: 80
```

## 使用方法

### 基本用法（与 Python 后端集成）
```qml
import QtQuick 6.0
import QtQuick.Layouts 6.0

// 从 Python 后端获取数据
Footer {
    // 必需数据属性（从后端传入）
    currentYear: appBackend.currentYear
    twitterUrl: appBackend.socialLinks.twitter
    youtubeUrl: appBackend.socialLinks.youtube
    facebookUrl: appBackend.socialLinks.facebook
    
    // 组件尺寸
    width: parent.width
    height: 100
    
    // 信号处理（委托给后端）
    onSocialLinkClicked: (url) => appBackend.openExternalUrl(url)
    onRenderStatusChanged: (status) => console.log("页脚渲染状态:", status)
}
```

### 样式自定义
```qml
Footer {
    width: 800
    height: 80
    
    // 覆盖默认样式
    backgroundColor: "#1f2937"      // 标准深色背景
    contentColor: "#ffffff"         // 白色文字
    iconSize: 20                    // 更小的图标
    padding: 16                     // 更小的内边距
    
    // 数据绑定
    currentYear: "2026"
    twitterUrl: "https://twitter.com/yourcompany"
    youtubeUrl: "https://youtube.com/c/yourchannel"
    facebookUrl: "https://facebook.com/yourpage"
}
```

### 响应式布局集成
```qml
ColumnLayout {
    anchors.fill: parent
    
    // 主要内容区域
    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        // ... 主要内容
    }
    
    // 页脚始终位于底部
    Footer {
        Layout.fillWidth: true
        Layout.preferredHeight: 80
        Layout.alignment: Qt.AlignBottom
        
        // 动态数据绑定
        currentYear: appBackend.currentYear
        twitterUrl: appBackend.socialLinks.twitter
        
        // 响应式样式
        iconSize: window.width < 600 ? 20 : 24
        padding: window.width < 600 ? 16 : 24
    }
}
```

### SocialIcon 组件使用
```qml
// SocialIcon 是 Footer 的内部依赖组件，通常无需单独使用
// 如需单独使用 SocialIcon，可直接引用：
// .trae/skills/qml-ui-architect/qml_components/foot/social_icon.qml
```

## 渲染可验证性实现

### 核心机制
1. **防抖 Timer**: 50ms 稳定期确认尺寸稳定
2. **状态检查**: 检查可见性、尺寸、最小尺寸条件
3. **标准日志**: 使用项目规范的 UI_RENDER_OK/WARN/FAIL 日志等级
4. **信号通知**: 通过 `renderStatusChanged` 信号报告状态变化

### 验证逻辑
```qml
// 防抖 Timer 实现
Timer {
    id: renderStabilityTimer
    interval: 50  // ≥50ms 稳定期（项目规范要求）
    onTriggered: validateAndReportRenderStatus()
}

// 状态监控
onWidthChanged: renderStabilityTimer.restart()
onHeightChanged: renderStabilityTimer.restart()
onVisibleChanged: renderStabilityTimer.restart()
```

### 日志输出示例
```
[UI_RENDER_INFO] Footer component instantiated
[UI_RENDER_OK] Render successful: 800x80
[UI_RENDER_WARN] Below minimal size: 250x60 < 320x80
[UI_RENDER_FAIL] Invalid dimensions: 0x80
[UI_RENDER_FAIL] Component not visible
```

## 常见问题与解决方案

### Q1: 页脚不显示或显示异常
**可能原因**：
1. 必需数据属性未绑定（currentYear、twitterUrl 等）
2. 组件尺寸为0或太小
3. 依赖组件路径错误

**诊断步骤**：
```qml
Footer {
    Component.onCompleted: {
        console.log("页脚尺寸:", width, height)
        console.log("渲染状态:", renderStatus)
        console.log("数据属性:", currentYear, twitterUrl)
    }
}
```

**解决方案**：
1. 确保所有 `required property` 都有有效绑定
2. 检查父容器布局，确保赋予足够尺寸
3. 验证依赖组件路径是否正确

### Q2: 社交媒体链接点击无响应
**可能原因**：
1. 信号未正确连接
2. SocialIcon 组件的 `iconClicked` 信号未触发
3. URL 格式错误

**解决方案**：
```qml
Footer {
    // 正确连接信号
    onSocialLinkClicked: (url) => {
        console.log("链接点击:", url)
        // 委托给 Python 后端处理
        backend.openExternalUrl(url)
    }
}
```

### Q3: 渲染状态始终为 FAIL 或 WARN
**可能原因**：
1. 组件尺寸小于最小渲染尺寸
2. 组件不可见
3. 尺寸为0或负值

**诊断步骤**：
1. 检查 `minimalWidth` 和 `minimalHeight` 常量
2. 验证父容器是否赋予足够尺寸
3. 检查 `visible` 属性是否为 true

**调整方案**：
```qml
// 调整最小尺寸阈值（如需）
Footer {
    // 覆盖最小尺寸常量
    readonly property int minimalWidth: 200  // 降低要求
    readonly property int minimalHeight: 50
}
```

## 技术要点总结

### 1. 精简版改进
- **Qt6 兼容性**: 从 Qt5 迁移到 Qt6 原生 API
- **渲染可验证性**: 实现完整的自检和状态报告机制
- **UI-Only 原则**: 业务逻辑完全分离，QML 仅负责展示
- **路径明确**: 所有组件路径清晰，便于智能体引用

### 2. 性能优化
- **简化实现**: 移除复杂资源文件夹，核心功能内联
- **防抖机制**: 减少不必要的渲染验证触发
- **信号优化**: 精简信号接口，减少不必要的事件

### 3. 可维护性提升
- **清晰接口**: `required property` 强制必需数据，`signal` 定义事件
- **完整文档**: 详细的组件说明和使用示例
- **调试支持**: 丰富的日志输出和状态报告

## Skill 使用说明

### 智能体开发指引
1. **组件引用**: 直接使用 `.trae/skills/qml-ui-architect/qml_components/foot/qt6_footer.qml`
2. **依赖管理**: SocialIcon 组件已内联，无需单独引用
3. **数据绑定**: 严格遵循 UI-Only 原则，数据必须从后端传入
4. **渲染验证**: 所有组件包含完整渲染状态检测

### 代码生成示例
```qml
// 智能体生成的页脚代码示例
Footer {
    width: parent.width
    height: 100
    currentYear: backend.currentYear
    twitterUrl: backend.socialConfig.twitter
    youtubeUrl: backend.socialConfig.youtube
    facebookUrl: backend.socialConfig.facebook
}
```

## 相关组件
- [按钮组件](../buttons/buttons.md)
- [状态指示器组件](../status_indicators/status_indicators.md)
- [表格组件](../table/table.md)
- [下拉选择组件](../select_dropdowns/select_dropdowns.md)

---
*最后更新: 2026-02-09*  
*添加了 Footer 宽度扩展修复经验*  
*✅ 当前组件为技能专用精简版，符合所有项目规范要求*