// Gestalt tab: hosts GestaltView inside Facet.

import SwiftUI
import UIKit

let device = UIDevice.current
let fm = FileManager.default
var weOnADebugBuild = false

struct GestaltTab: View {
    @State private var didBootstrap = false

    var body: some View {
        NavigationStack {
            GestaltView()
        }
        .environment(\.locale, Locale(identifier: "zh-Hans"))
        .onAppear {
            guard !didBootstrap else { return }
            didBootstrap = true
            group = wq.getAppGroup()
        }
        .toolbar(.visible, for: .tabBar)
    }
}
