// SPDX-License-Identifier: GPL-3.0-only
//
//  RootView.swift
//  Crack root: Gestalt / Tools / Backups / About tabs, first-run welcome.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @AppStorage("Facet.acceptedWelcome.v2") private var acceptedWelcome = false
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            GestaltTab()
                .tabItem { Label("Gestalt", image: "GestaltMark") }
                .tag(0)
            NavigationStack { ToolsView() }
                .tabItem { Label(L("Tools"), systemImage: "square.grid.2x2") }
                .tag(1)
            NavigationStack { BackupsView() }
                .tabItem { Label(L("Backups"), systemImage: "clock.arrow.circlepath") }
                .tag(2)
            NavigationStack { AboutView() }
                .tabItem { Label(L("About"), systemImage: "info.circle") }
                .tag(3)
        }
        .tint(.blue)
        .task { await model.bootstrap() }
        .sheet(isPresented: Binding(get: { !acceptedWelcome }, set: { _ in })) {
            WelcomeView { acceptedWelcome = true }
        }
        .fullScreenCover(isPresented: $model.isRespringing) {
            RespringView()
                .brightness(-1.0)
                .ignoresSafeArea()
        }
    }
}

/// App icon rendered as a small rounded logo for headers.
struct BrandMark: View {
    var size: CGFloat = 44
    var body: some View {
        Image("AppMark")
            .resizable()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
            .accessibilityHidden(true)
    }
}
