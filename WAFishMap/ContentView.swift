import SwiftUI

struct ContentView: View {
    @ObserveInjection var redraw
    var body: some View {
        FishingMapView()
    }
}

#Preview {
    ContentView()
}
