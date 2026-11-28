.pragma library

// Registry of bar styles.
//
// To add a style:
//   1. Append an entry below (id must be unique and stable, it is saved in
//      ~/.config/tide-island/bar-style.json).
//   2. Add a screenshot at assets/previews/<id>.png (or set preview: "file.png"
//      on the entry). Without a file, the mock-up in
//      qml/island/BarStylePreview.qml is shown, so add one there too.
//   3. Read islandContainer.barStyle in DynamicIslandWindow.qml where the new
//      style needs to look or behave differently.
//
// swatches are [palette token, alpha] pairs, resolved in QML from StyleTokens
// so they follow the matugen palette.

var styles = [
    {
        id: "tide",
        name: "Tide Island",
        subtitle: "Black pill with clock, panels grow from the top",
        swatches: [
            ["accent", 1.0],
            ["accent", 0.65],
            ["accent", 0.35],
            ["textPrimaryBright", 1.0],
            ["textMuted", 1.0]
        ]
    },
    {
        id: "music",
        name: "Music Capsule",
        subtitle: "Clock pill, plus a cava capsule when music plays",
        swatches: [
            ["accent", 1.0],
            ["accent", 0.7],
            ["accent", 0.4],
            ["textPrimaryBright", 1.0],
            ["textMuted", 1.0]
        ]
    },
    {
        id: "minimal",
        name: "Minimal",
        subtitle: "Just the clock pill, extras appear on hover",
        swatches: [
            ["textPrimaryBright", 1.0],
            ["accent", 0.8],
            ["textMuted", 1.0],
            ["textPrimaryBright", 0.4],
            ["accent", 0.3]
        ]
    },
    {
        id: "dock",
        name: "Floating Dock",
        subtitle: "Bottom pill with workspaces and pinned apps",
        swatches: [
            ["accent", 1.0],
            ["textPrimaryBright", 1.0],
            ["textPrimaryBright", 0.6],
            ["textMuted", 1.0],
            ["accent", 0.4]
        ]
    }
];

function all() {
    return styles;
}

function byId(id) {
    for (let i = 0; i < styles.length; ++i) {
        if (styles[i].id === id)
            return styles[i];
    }
    return styles[0];
}

function filter(query) {
    const needle = String(query || "").trim().toLowerCase();
    if (needle === "")
        return styles.slice();
    return styles.filter(function(style) {
        return style.name.toLowerCase().indexOf(needle) >= 0
            || style.id.toLowerCase().indexOf(needle) >= 0
            || style.subtitle.toLowerCase().indexOf(needle) >= 0;
    });
}
