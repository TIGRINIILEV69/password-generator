import QtQuick
import QtQuick.Shapes

Item {
    id: glyph
    required property string name
    property color ink: app.ink
    property real weight: 1.8
    implicitWidth: 20
    implicitHeight: width

    readonly property var paths: ({
        eye: "M2 12 Q6 4.5 12 4.5 Q18 4.5 22 12 Q18 19.5 12 19.5 Q6 19.5 2 12 Z M15 12 A3 3 0 1 1 9 12 A3 3 0 1 1 15 12Z",
        hidden: "M3 3L21 21 M10 5Q17 3 22 12L19 16 M6 6Q3 9 2 12 Q8 23 17 18 M9 9Q7 16 15 15",
        copy: "M10 8H19Q21 8 21 10V19Q21 21 19 21H10Q8 21 8 19V10Q8 8 10 8Z M15 5Q15 3 13 3H5Q3 3 3 5V13Q3 15 5 15",
        refresh: "M21 4V10H15 M21 10A9 9 0 0 0 4 8 M3 20V14H9 M3 14A9 9 0 0 0 20 16",
        back: "M20 12H4 M11 5L4 12L11 19",
        check: "M4 12L9 17L20 6",
        pin: "M14 3L21 10 M15 4L9 9L5 9L4 10L14 20L15 19V15L20 9 M9 15L3 21",
        plus: "M5 12H19 M12 5V19",
        minus: "M5 12H19",
        settings: "M10 2H14L14.8 4.6L16.4 5.4L19 4.7L21.2 8.3L19.3 10.3V13.7L21.2 15.7L19 19.3L16.4 18.6L14.8 19.4L14 22H10L9.2 19.4L7.6 18.6L5 19.3L2.8 15.7L4.7 13.7V10.3L2.8 8.3L5 4.7L7.6 5.4L9.2 4.6Z M15.5 12A3.5 3.5 0 1 1 8.5 12A3.5 3.5 0 1 1 15.5 12Z"
    })
    Shape {
        width: 24
        height: 24
        transformOrigin: Item.TopLeft
        scale: glyph.width / 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: glyph.weight
            strokeColor: glyph.ink
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.paths[glyph.name] || "" }
        }
    }
}
