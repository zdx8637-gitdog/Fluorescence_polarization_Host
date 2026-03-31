# Radio Buttons Component

DaisyUI 风格的 Radio Button（单选按钮）组件，用于互斥选项的选择。

## 外观特征

- **未选中状态**: 空心圆形边框
- **选中状态**: 空心圆形边框 + 中心实心圆点
- **禁用状态**: 半透明灰色
- **悬停状态**: 轻微背景色变化

## 使用方式

### 基本用法

```qml
import "./qml_components/radio_buttons" as RadioButtonsModule

// 单个 Radio Button
RadioButtonsModule.DefaultRadioButtons {
    text: "Option 1"
    checked: true
    onToggled: backend.handleRadioToggle(checked)
}
```

### 互斥分组用法

Radio Buttons 通常以组的形式使用，一组中只能有一个被选中。通过设置相同的 `groupId` 实现自动互斥：

```qml
ColumnLayout {
    spacing: 10

    RadioButtonsModule.DefaultRadioButtons {
        text: "Small"
        groupId: "size"           // 设置 groupId
        checked: true             // 默认选中
        onToggled: backend.selectedSize = "small"
    }

    RadioButtonsModule.DefaultRadioButtons {
        text: "Medium"
        groupId: "size"           // 同一组的 groupId 相同
        onToggled: backend.selectedSize = "medium"
    }

    RadioButtonsModule.DefaultRadioButtons {
        text: "Large"
        groupId: "size"           // 与前两个互斥
        onToggled: backend.selectedSize = "large"
    }
}
```

**互斥原理**：当设置 `groupId` 且不为空字符串时，组件会在 `checked` 变为 `true` 时自动查找同父元素下具有相同 `groupId` 的其他 Radio Button，并将它们取消选中。

## 属性

| 属性 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `sizeVariant` | string | "md" | 尺寸变体: "xs", "sm", "md", "lg", "xl" |
| `colorVariant` | string | "" | 颜色变体: "", "neutral", "primary", "secondary", "accent", "info", "success", "warning", "error" |
| `checked` | bool | false | 是否选中 |
| `enabled` | bool | true | 是否可用 |
| `text` | string | "" | 标签文本 |
| `groupId` | string | "" | 分组标识，相同 `groupId` 的 Radio Button 互斥 |

## 信号

| 信号 | 参数 | 说明 |
|------|------|------|
| `toggled(checked)` | bool | 选中状态改变时触发 |
| `clicked` | - | 点击时触发 |

## 尺寸变体

| 变体 | 直径 | 适用场景 |
|------|------|----------|
| xs | 12px | 紧凑空间 |
| sm | 16px | 次要选项 |
| md | 20px | 默认尺寸 |
| lg | 24px | 主要选项 |
| xl | 28px | 强调显示 |

## 颜色变体

| 变体 | 颜色 | 适用场景 |
|------|------|----------|
| (默认) | #4b5563 | 通用选项 |
| neutral | #6b7280 | 中性选项 |
| primary | #3b82f6 | 主要选项 |
| secondary | #8b5cf6 | 次要选项 |
| accent | #10b981 | 强调选项 |
| info | #06b6d4 | 信息选项 |
| success | #22c55e | 成功选项 |
| warning | #f59e0b | 警告选项 |
| error | #ef4444 | 错误选项 |

## 与 Checkbox 的区别

| 特性 | Radio Button | Checkbox |
|------|--------------|----------|
| 形状 | 圆形 | 方形（圆角） |
| 选中标记 | 中心圆点 | 对勾符号 |
| 选择模式 | 互斥（单选） | 独立（多选） |
| 典型用途 | 从多个选项中选一个 | 启用/禁用功能 |

## 最佳实践

1. **分组使用**: Radio Buttons 应该成组使用，表示互斥选项
2. **默认选中**: 一组中应该有一个默认选中项
3. **清晰标签**: 使用简洁明确的文本标签
4. **垂直排列**: 选项较多时建议垂直排列
5. **逻辑分组**: 相关选项应该视觉分组（使用 GroupBox 或间距）

## 注意事项

- **互斥机制**：设置相同的 `groupId` 即可实现自动互斥，无需使用 Qt 的 `ButtonGroup`
- **同父元素要求**：互斥的 Radio Button 必须具有相同的父元素（如都在同一个 `ColumnLayout` 中）
- **点击已选中的 Radio Button 不会取消选中**（与 Checkbox 不同）
- **空 groupId**：如果 `groupId` 为空字符串 `""`，则该 Radio Button 不参与任何互斥组

## 互斥实现原理

组件内部通过 `groupId` 属性实现互斥：

1. 当 `checked` 变为 `true` 且 `groupId` 不为空时
2. 组件遍历父元素的所有子元素
3. 找到具有相同 `groupId` 的其他 Radio Button
4. 将这些 Radio Button 的 `checked` 属性设为 `false`

示例代码中的互斥关系：

```qml
ColumnLayout {
    // 第一组：groupId = "color"
    RadioButtonsModule.DefaultRadioButtons { groupId: "color"; text: "Red" }
    RadioButtonsModule.DefaultRadioButtons { groupId: "color"; text: "Blue" }

    // 第二组：groupId = "size"（与第一组不互斥）
    RadioButtonsModule.DefaultRadioButtons { groupId: "size"; text: "Small" }
    RadioButtonsModule.DefaultRadioButtons { groupId: "size"; text: "Large" }
}
```

在此示例中：
- Red 和 Blue 互斥（只能选一个）
- Small 和 Large 互斥（只能选一个）
- Red/Blue 与 Small/Large 之间不互斥（可以同时选 Red 和 Small）
