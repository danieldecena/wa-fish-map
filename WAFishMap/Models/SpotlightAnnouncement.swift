/// What VoiceOver says when a selection opens.
enum SpotlightAnnouncement {
    static func text(name: String, selection: SpotlightSelection, sites: Int) -> String {
        // A pin is one site, so a count would only be noise.
        if case .pin = selection { return "\(name) selected" }
        let count = switch sites {
        case 0: "no sites"
        case 1: "1 site"
        default: "\(sites) sites"
        }
        return "\(name) selected, \(count)"
    }
}
