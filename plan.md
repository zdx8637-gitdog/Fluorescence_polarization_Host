# 串口连接功能实现计划

## 项目架构重组

### 新架构设计

```
UI_test_GLM_5.0/
├── ui/                          # UI层
│   ├── qml/
│   │   ├── MainWindow.qml       # 主窗口
│   │   └── components/          # 可复用组件
│   │       ├── buttons/
│   │       ├── checkboxes/
│   │       ├── foot/
│   │       ├── radio_buttons/
│   │       ├── range_sliders/
│   │       ├── select_dropdowns/
│   │       ├── status_indicators/
│   │       ├── table/
│   │       ├── tabs/
│   │       ├── ComponentsTheme.qml
│   │       └── qmldir
│   └── resources/               # 资源文件(未来扩展)
│
├── bridge/                      # 桥接层
│   └── serial_bridge.py         # 串口桥接类
│
├── services/                    # 业务逻辑层
│   └── serial_manager.py        # 串口管理服务
│
├── models/                      # 数据模型层
│   └── connection_model.py      # 连接状态模型
│
├── utils/                       # 工具函数
│   └── logger.py                # 日志工具
│
├── config/                      # 配置文件
│   └── settings.json            # 应用配置
│
├── main.py                      # 应用入口
└── requirements.txt             # 项目依赖
```

---

## 阶段0: 项目架构重组

### 0.1 创建目录结构
- [ ] 创建 `ui/` 目录
- [ ] 创建 `ui/qml/` 目录
- [ ] 创建 `ui/qml/components/` 目录
- [ ] 创建 `bridge/` 目录
- [ ] 创建 `services/` 目录
- [ ] 创建 `models/` 目录
- [ ] 创建 `utils/` 目录
- [ ] 创建 `config/` 目录

### 0.2 迁移UI文件
| 原位置 | 新位置 |
|--------|--------|
| `MainWindow.qml` | `ui/qml/MainWindow.qml` |
| `qml_components/*` | `ui/qml/components/*` |

### 0.3 更新导入路径
- 修改 `main.py` 中的 QML 加载路径
- 更新 `MainWindow.qml` 中的组件引用路径

---

## 阶段1: 创建基础文件

### 1.1 创建 `requirements.txt`
```
PySide6>=6.4.0
pyserial>=3.5
```

### 1.2 创建 `utils/logger.py`
日志工具模块，提供统一的日志记录功能

### 1.3 创建 `config/settings.json`
应用配置文件，存储默认波特率、超时设置等

---

## 阶段2: 创建业务逻辑层

### 2.1 创建 `services/serial_manager.py`
串口管理核心类，负责：
- 扫描可用串口
- 建立连接/断开连接
- 数据收发
- 连接状态管理

```python
class SerialManager(QObject):
    # 信号
    ports_scanned = Signal(list)      # 串口扫描完成
    connected = Signal(str)           # 连接成功
    disconnected = Signal()           # 断开连接
    connection_error = Signal(str)    # 连接错误
    data_received = Signal(bytes)     # 收到数据
    
    # 属性
    is_connected -> bool              # 连接状态
    current_port -> str               # 当前端口名
```

---

## 阶段3: 创建数据模型层

### 3.1 创建 `models/connection_model.py`
连接状态数据模型，管理：
- 当前连接状态
- 设备信息
- 连接历史

---

## 阶段4: 创建桥接层

### 4.1 创建 `bridge/serial_bridge.py`
QML桥接类，暴露给QML使用：

```python
class SerialBridge(QObject):
    # QML可访问的属性
    portList -> QStringListModel      # 串口列表
    isConnected -> bool               # 连接状态
    statusColor -> str                # 状态颜色
    deviceName -> str                 # 设备名称
    
    # QML可调用的方法
    Q_INVOKABLE scanPorts()           # 扫描串口
    Q_INVOKABLE connect(port, baud)   # 连接
    Q_INVOKABLE disconnect()          # 断开
    
    # QML可监听的信号
    portListChanged                   # 串口列表变化
    connectionStateChanged            # 连接状态变化
    logMessage                        # 日志消息
```

---

## 阶段5: 集成到主程序

### 5.1 修改 `main.py`
- 导入各模块
- 创建实例并注册到QML上下文
- 初始化日志系统

```python
from services.serial_manager import SerialManager
from bridge.serial_bridge import SerialBridge
from utils.logger import Logger

# 注册到QML
bridge = SerialBridge()
engine.rootContext().setContextProperty("serialBridge", bridge)
```

---

## 阶段6: QML前端绑定

### 6.1 串口选择下拉框
- 绑定 `model` 到 `serialBridge.portList`
- 启动时自动扫描串口

### 6.2 波特率下拉框
- 保持静态数据
- 绑定选择值到连接参数

### 6.3 连接/断开按钮
- 连接按钮：调用 `serialBridge.connect(port, baud)`
- 断开按钮：调用 `serialBridge.disconnect()`
- 根据连接状态控制按钮启用/禁用

### 6.4 状态指示器
- 绑定 `colorVariant` 到 `serialBridge.statusColor`
- 连接成功: "success" (绿色)
- 未连接: "warning" (黄色)
- 连接错误: "error" (红色)

### 6.5 设备名称标签
- 绑定 `text` 到 `serialBridge.deviceName`

### 6.6 日志区域
- 通过信号更新日志文本区域

---

## 文件变更清单

| 文件 | 操作 | 说明 |
|------|------|------|
| `ui/qml/MainWindow.qml` | 移动+修改 | 从根目录迁移并绑定信号 |
| `ui/qml/components/*` | 移动 | 组件库迁移 |
| `services/serial_manager.py` | 新建 | 串口管理核心类 |
| `models/connection_model.py` | 新建 | 连接状态模型 |
| `bridge/serial_bridge.py` | 新建 | QML桥接类 |
| `utils/logger.py` | 新建 | 日志工具 |
| `config/settings.json` | 新建 | 应用配置 |
| `main.py` | 修改 | 集成所有模块 |
| `requirements.txt` | 新建 | 项目依赖 |

---

## 执行顺序

1. **阶段0**: 创建目录结构并迁移文件
2. **阶段1**: 创建基础文件 (requirements.txt, logger.py, settings.json)
3. **阶段2**: 创建业务逻辑层 (serial_manager.py)
4. **阶段3**: 创建数据模型层 (connection_model.py)
5. **阶段4**: 创建桥接层 (serial_bridge.py)
6. **阶段5**: 修改主程序 (main.py)
7. **阶段6**: 修改QML前端 (MainWindow.qml)
8. **测试验证**

---

## 验证标准

1. **架构验证**
   - [ ] 目录结构正确
   - [ ] 文件迁移无遗漏
   - [ ] 导入路径正确
   - [ ] 应用可正常启动

2. **功能验证**
   - [ ] 启动时自动扫描并显示可用串口
   - [ ] 选择串口和波特率后可成功连接
   - [ ] 连接后状态指示器变绿
   - [ ] 断开后状态指示器变黄
   - [ ] 连接失败时显示错误提示

3. **UI验证**
   - [ ] 按钮状态正确切换
   - [ ] 设备名称正确显示
   - [ ] 日志区域记录操作
