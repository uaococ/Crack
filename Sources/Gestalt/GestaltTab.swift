// Gestalt tab: hosts GestaltView inside Facet (now Crack).

import SwiftUI
import UIKit

let device = UIDevice.current
let fm = FileManager.default
var weOnADebugBuild = false

struct GestaltTab: View {
    @StateObject private var mgr = GestaltManager.shared
    @StateObject private var langMgr = LocalizationManager.shared
    @State private var didBootstrap = false

    var body: some View {
        NavigationStack {
            GestaltView()
        }
        .id(langMgr.refreshID)
        .environment(\.locale, langMgr.effectiveLocale)
        .environmentObject(mgr)
        .onAppear {
            guard !didBootstrap else { return }
            didBootstrap = true
            group = wq.getAppGroup()
        }
        .toolbar(.visible, for: .tabBar)
        .overlay {
            if mgr.shouldRespring {
                RespringView()
                    .brightness(-1.0)
                    .ignoresSafeArea()
            }
        }
    }
}
