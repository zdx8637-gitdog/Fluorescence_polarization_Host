pragma Singleton
import QtQuick 6.0
import QtQuick.Controls 6.0

QtObject {
    id: theme

    // Color System - DaisyUI Design Tokens
    readonly property color colorBase100: "#f3f4f6"
    readonly property color colorBase200: "#e5e7eb"
    readonly property color colorBase300: "#d1d5db"
    readonly property color colorBaseContent: "#1f2937"

    readonly property color colorNeutral: "#6b7280"
    readonly property color colorNeutralContent: "#ffffff"

    readonly property color colorPrimary: "#3b82f6"
    readonly property color colorPrimaryContent: "#ffffff"

    readonly property color colorSecondary: "#8b5cf6"
    readonly property color colorSecondaryContent: "#ffffff"

    readonly property color colorAccent: "#10b981"
    readonly property color colorAccentContent: "#ffffff"

    readonly property color colorInfo: "#06b6d4"
    readonly property color colorInfoContent: "#ffffff"

    readonly property color colorSuccess: "#22c55e"
    readonly property color colorSuccessContent: "#ffffff"

    readonly property color colorWarning: "#f59e0b"
    readonly property color colorWarningContent: "#ffffff"

    readonly property color colorError: "#ef4444"
    readonly property color colorErrorContent: "#ffffff"

    // Color Map for dynamic access
    readonly property var colorMap: ({
        "": colorBase200,
        "neutral": colorNeutral,
        "primary": colorPrimary,
        "secondary": colorSecondary,
        "accent": colorAccent,
        "info": colorInfo,
        "success": colorSuccess,
        "warning": colorWarning,
        "error": colorError
    })

    readonly property var contentColorMap: ({
        "": colorBaseContent,
        "neutral": colorNeutralContent,
        "primary": colorPrimaryContent,
        "secondary": colorSecondaryContent,
        "accent": colorAccentContent,
        "info": colorInfoContent,
        "success": colorSuccessContent,
        "warning": colorWarningContent,
        "error": colorErrorContent
    })

    // Size System
    readonly property real sizeBase: 10

    function sizeMultiplier(sizeVariant) {
        switch (sizeVariant) {
            case "xs": return 0.6
            case "sm": return 0.8
            case "md": return 1.0
            case "lg": return 1.2
            case "xl": return 1.4
            default: return 1.0
        }
    }

    function fontSize(sizeVariant) {
        switch (sizeVariant) {
            case "xs": return 11
            case "sm": return 12
            case "md": return 14
            case "lg": return 18
            case "xl": return 22
            default: return 14
        }
    }

    function padding(sizeVariant) {
        switch (sizeVariant) {
            case "xs": return 8
            case "sm": return 12
            case "md": return 16
            case "lg": return 20
            case "xl": return 24
            default: return 16
        }
    }

    // Border Radius
    readonly property real radiusSmall: 2
    readonly property real radiusMedium: 4
    readonly property real radiusLarge: 8

    // Animation Durations
    readonly property int durationFast: 100
    readonly property int durationNormal: 200
    readonly property int durationSlow: 300

    // Easing
    readonly property var easingDefault: Easing.OutCubic
}
