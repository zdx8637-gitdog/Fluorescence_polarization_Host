import QtQuick 6.0
import QtQuick.Controls 6.0
import QtQuick.Layouts 6.0
import QtQuick.Shapes 6.0

// 导入 JavaScript 资源模块（从原始 qml/footer_resource 目录）
import "../../qml/footer_resource/footer_resources.js" as FooterResources
import "../../qml/footer_resource/footer_constants.js" as FooterConstants

/**
 * Footer - 页脚组件 (Qt6 兼容版本)
 * 
 * 架构特性：
 * 1. 完全符合项目 UI 渲染可验证性规范
 * 2. 使用 Qt6 原生 API，零 Qt5 兼容代码
 * 3. 严格的 UI-Only 原则：零业务逻辑，纯展示组件
 * 4. 信号驱动的事件处理，业务逻辑委托给后端
 * 5. 资源外部化，使用 JavaScript 模块管理资源
 * 
 * 使用方式：
 * Footer {
 *     // 必需数据属性（从后端传入）
 *     currentYear: backend.currentYear
 *     twitterUrl: backend.twitterUrl
 *     youtubeUrl: backend.youtubeUrl
 *     facebookUrl: backend.facebookUrl
 *     
 *     // 可选样式覆盖
 *     backgroundColor: "#2d3748"
 *     contentColor: "#e2e8f0"
 *     
 *     // 信号处理
 *     onSocialLinkClicked: (url) => backend.openExternalUrl(url)
 *     onRenderStatusChanged: (status) => console.log("渲染状态:", status)
 * }
 */

Rectangle {
    id: footerRoot
    
    // === 1. 组件标识 ===
    
    objectName: "ApplicationFooter"
    
    // === 2. 必需数据属性（必须从后端传入，UI-Only 原则）===
    
    // 当前年份（由后端计算并提供）
    required property string currentYear
    
    // 社交媒体链接（由后端配置提供）
    required property string twitterUrl
    required property string youtubeUrl
    required property string facebookUrl
    
    // === 3. 渲染可验证性属性 ===
    
    // 渲染状态（只读，遵循项目规范）
    readonly property string renderStatusValue: {
        if (!visible) {
            return FooterConstants.renderStatusFail
        }
        if (width <= 0 || height <= 0) {
            return FooterConstants.renderStatusFail
        }
        if (width < minimalWidth || height < minimalHeight) {
            return FooterConstants.renderStatusWarn
        }
        return FooterConstants.renderStatusOk
    }
    
    // 最小渲染尺寸（从常量获取）
    readonly property int minimalWidth: FooterConstants.minimalWidth
    readonly property int minimalHeight: FooterConstants.minimalHeight
    
    // === 4. 信号接口（事件通知，无业务逻辑）===
    
    // 社交媒体链接点击事件
    signal socialLinkClicked(url link)
    
    // 渲染状态变化事件
    signal renderStatusChanged(string status)
    
    // === 5. 样式属性（可覆盖的默认值）===
    
    property color backgroundColor: FooterResources.defaultBackgroundColor
    property color contentColor: FooterResources.defaultContentColor
    property int iconSize: FooterConstants.defaultIconSize
    property real brandIconScale: FooterConstants.defaultBrandIconScale
    property int spacing: FooterConstants.defaultSpacing
    property int padding: FooterConstants.defaultPadding
    
    // === 6. 组件默认尺寸 ===
    // [Fix]: 移除固定的implicitWidth，让footer可以随父容器扩展
    implicitHeight: FooterConstants.defaultHeight
    // implicitWidth 不设置，让组件可以自动扩展
    
    // === 7. 视觉属性 ===
    
    color: backgroundColor
    clip: true  // 防止内容溢出
    
    // === 8. 渲染验证 Timer（防抖机制，≥50ms 稳定期）===
    
    Timer {
        id: renderStabilityTimer
        interval: FooterConstants.renderStabilityInterval
        running: false
        onTriggered: validateAndReportRenderStatus()
    }
    
    // === 9. 渲染状态监控 ===
    
    Component.onCompleted: {
        console.log("[UI_RENDER_INFO] Footer component instantiated")
        renderStabilityTimer.start()
    }
    
    onWidthChanged: renderStabilityTimer.restart()
    onHeightChanged: renderStabilityTimer.restart()
    onVisibleChanged: renderStabilityTimer.restart()
    
    // === 10. 渲染验证函数 ===
    
    function validateAndReportRenderStatus() {
        const status = footerRoot.renderStatusValue
        
        // 输出标准化日志（项目规范要求）
        switch (status) {
            case FooterConstants.renderStatusOk:
                console.log(`[${status}] ${FooterConstants.successRender.arg(width).arg(height)}`)
                break
            case FooterConstants.renderStatusWarn:
                console.log(`[${status}] ${FooterConstants.errorBelowMinimalSize
                    .arg(width).arg(height)
                    .arg(minimalWidth).arg(minimalHeight)}`)
                break
            case FooterConstants.renderStatusFail:
                if (!visible) {
                    console.log(`[${status}] ${FooterConstants.errorNotVisible}`)
                } else if (width <= 0 || height <= 0) {
                    console.log(`[${status}] ${FooterConstants.errorInvalidDimensions
                        .arg(width).arg(height)}`)
                }
                break
        }
        
        // 触发信号通知外部
        footerRoot.renderStatusChanged(status)
    }
    
    // === 11. 主布局 ===
    
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: footerRoot.padding
        anchors.rightMargin: footerRoot.padding
        spacing: 0
        
        // 左侧区域：品牌和版权
        RowLayout {
            id: leftRegion
            spacing: footerRoot.spacing
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            
            // 品牌图标（异步渲染）
            Shape {
                id: brandIcon
                width: footerRoot.iconSize * footerRoot.brandIconScale
                height: width
                asynchronous: FooterConstants.asyncRenderingEnabled
                
                ShapePath {
                    fillColor: footerRoot.contentColor
                    strokeWidth: 0
                    PathSvg { 
                        path: FooterResources.brandIconPath 
                    }
                }
            }
            
            // 版权文本
            Text {
                id: copyrightText
                text: FooterResources.copyrightTemplate.arg(footerRoot.currentYear)
                color: footerRoot.contentColor
                font.pixelSize: FooterConstants.copyrightFontSize
                elide: Text.ElideRight  // 文本过长时省略
            }
        }
        
        // 中间间隔（推动右侧区域到右边）
        Item {
            Layout.fillWidth: true
        }
        
        // 右侧区域：社交媒体图标
        RowLayout {
            id: rightRegion
            spacing: footerRoot.spacing
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            
            // Twitter 图标
            SocialIcon {
                iconPath: FooterResources.twitterIconPath
                url: footerRoot.twitterUrl
                iconColor: footerRoot.contentColor
                iconSize: footerRoot.iconSize
                onIconClicked: (url) => footerRoot.socialLinkClicked(url)
            }
            
            // YouTube 图标
            SocialIcon {
                iconPath: FooterResources.youtubeIconPath
                url: footerRoot.youtubeUrl
                iconColor: footerRoot.contentColor
                iconSize: footerRoot.iconSize
                onIconClicked: (url) => footerRoot.socialLinkClicked(url)
            }
            
            // Facebook 图标
            SocialIcon {
                iconPath: FooterResources.facebookIconPath
                url: footerRoot.facebookUrl
                iconColor: footerRoot.contentColor
                iconSize: footerRoot.iconSize
                onIconClicked: (url) => footerRoot.socialLinkClicked(url)
            }
        }
    }
    
    // === 12. 调试信息 ===
    
    // 属性变化日志（调试用）
    onCurrentYearChanged: {
        console.log(`[UI_RENDER_INFO] Footer currentYear updated: ${currentYear}`)
    }
    
    // === 13. 组件描述 ===
    
    // 组件元信息（用于调试和文档）
    property string componentDescription: "页脚组件 - 包含品牌标识、版权信息和社交媒体链接"
    property string componentVersion: "2.0.0"
    property string lastModified: "2026-02-08"
}