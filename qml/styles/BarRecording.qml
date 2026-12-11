import QtQuick
import "../island"

// Recording indicator for the minimal bar: the same pulsing dot the island
// uses, sized for the bar. It only exists while a recording is running, so the
// capsule is unchanged the rest of the time.
BarModule {
    id: root

    property bool active: false

    visible: active
    interactive: false
    horizontalPadding: 1

    RecordingIndicator {
        active: root.active
        dotSize: 6
    }
}
