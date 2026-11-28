import QtCore
import QtQuick
import Quickshell.Io
import "../common/BarStyles.js" as BarStyles

// Persists the selected bar style in ~/.config/tide-island/bar-style.json.
// Every island window creates one; watchChanges keeps them in sync, so a
// change applies live on all screens.
Item {
    id: root

    visible: false
    width: 0
    height: 0

    readonly property string styleId: BarStyles.byId(store.styleId).id

    function setStyle(id) {
        const next = BarStyles.byId(id).id;
        if (store.styleId === next)
            return;
        store.styleId = next;
        file.writeAdapter();
    }

    FileView {
        id: file
        path: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)
            + "/tide-island/bar-style.json"
        preload: true
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onFileChanged: reload()

        JsonAdapter {
            id: store
            property string styleId: "tide"
        }
    }
}
