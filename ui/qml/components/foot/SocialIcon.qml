import QtQuick 6.0
import QtQuick.Shapes 6.0

/**
 * SocialIcon - Social media icon component (Qt6 compatible version)
 *
 * Architecture:
 * 1. Pure display component, zero business logic
 * 2. Communicates via signals (UI-Only principle)
 * 3. Uses Qt6 modern property system
 * 4. Supports hover effects and animations
 * 5. Asynchronous SVG rendering to avoid UI thread blocking
 *
 * Usage:
 * SocialIcon {
 *     iconPath: FooterResources.twitterIconPath
 *     url: "https://twitter.com"
 *     iconColor: "#ffffff"
 *     iconSize: 24
 *     onIconClicked: (url) => console.log("Link clicked:", url)
 * }
 */

Item {
    id: iconRoot

    // === 1. Required Properties ===

    // SVG path (from resource files)
    required property string iconPath

    // Link URL (for signal passing, component doesn't handle opening logic)
    required property string url

    // === 2. Style Properties ===

    // Icon color
    property color iconColor: "#ffffff"

    // Icon size
    property int iconSize: 24

    // === 3. State Properties ===

    // Display color (for hover animation)
    property color displayColor: iconColor

    // Hover state
    property bool hovered: false

    // === 4. Signal Interface (pure event notification, no business logic) ===

    // Icon click event - only passes URL, doesn't handle opening logic
    signal iconClicked(url link)

    // Hover state change
    signal hoverChanged(bool isHovered)

    // === 5. Component Dimensions ===

    width: iconSize
    height: iconSize

    // === 6. Debounce Render Validation Timer (50ms stable period) ===
    Timer {
        id: renderValidationTimer
        interval: 50
        repeat: false
        onTriggered: {
            if (!iconRoot.visible) {
                console.log("[UI_RENDER_FAIL] SocialIcon is not visible")
            } else if (iconRoot.width <= 0 || iconRoot.height <= 0) {
                console.log("[UI_RENDER_FAIL] SocialIcon has invalid dimensions:", iconRoot.width, "x", iconRoot.height)
            } else if (iconRoot.width < iconRoot.iconSize || iconRoot.height < iconRoot.iconSize) {
                console.log("[UI_RENDER_WARN] SocialIcon dimensions below iconSize:", iconRoot.width, "x", iconRoot.height)
            } else {
                console.log("[UI_RENDER_OK] SocialIcon rendered successfully:", iconRoot.width, "x", iconRoot.height)
            }
        }
    }

    // === 7. Asynchronous SVG Rendering (performance optimization) ===

    Shape {
        anchors.fill: parent
        asynchronous: true

        ShapePath {
            fillColor: iconRoot.displayColor
            strokeWidth: 0
            PathSvg { path: iconRoot.iconPath }
        }
    }

    // === 8. Color Animation (smooth transition) ===

    Behavior on displayColor {
        ColorAnimation { duration: 150 }
    }

    // === 9. Interaction Area (only triggers signals, no business logic) ===

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onEntered: {
            iconRoot.hovered = true
            iconRoot.hoverChanged(true)

            iconRoot.displayColor = Qt.hsla(
                iconRoot.iconColor.hslHue,
                iconRoot.iconColor.hslSaturation,
                Math.min(iconRoot.iconColor.hslLightness * 1.2, 1.0),
                iconRoot.iconColor.a
            )
        }

        onExited: {
            iconRoot.hovered = false
            iconRoot.hoverChanged(false)

            iconRoot.displayColor = Qt.binding(function() {
                return iconRoot.iconColor
            })
        }

        onClicked: {
            iconRoot.iconClicked(iconRoot.url)
        }
    }

    // === 10. Render validation on property changes ===

    onWidthChanged: {
        if (width > 0 && height > 0) {
            console.log("[UI_RENDER_INFO] SocialIcon dimensions:", width, "x", height)
        }
        renderValidationTimer.restart()
    }

    onHeightChanged: {
        if (width > 0 && height > 0) {
            console.log("[UI_RENDER_INFO] SocialIcon dimensions:", width, "x", height)
        }
        renderValidationTimer.restart()
    }

    onVisibleChanged: {
        renderValidationTimer.restart()
    }
}
