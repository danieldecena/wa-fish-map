/// Layers that can be switched off without deleting their code.
enum MapLayers {
    /// The heat map is hidden app-wide (spec decision 16, 2026-12-13). Flip to
    /// bring back the Heat button, the cells at every zoom and the density
    /// legend; nothing else needs restoring.
    static let heatEnabled = false
}
