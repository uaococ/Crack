// SPDX-License-Identifier: GPL-3.0-only
//
//  ToolsView.swift
//  The Tools home: one row per tool.
//

import SwiftUI

struct ToolsView: View {
    @EnvironmentObject private var model: AppModel

    // Rows in display order: Wallet Card Face sits directly below System Tweaks.
    private var tools: [ToolEntry] {
        [
            ToolEntry(icon: "camera.aperture",
                      title: L("Camera"),
                      detail: L("Hidden camera switches"),
                      destination: AnyView(SpringBoardTool(domains: [.camera], titleKey: "Camera"))),
            ToolEntry(icon: "cellularbars",
                      title: L("Status Bar"),
                      detail: L("Carrier, battery and bars (dual-SIM)"),
                      destination: AnyView(StatusBarTool())),
            ToolEntry(icon: "slider.horizontal.3",
                      title: L("System Tweaks"),
                      detail: L("Hidden preference toggles"),
                      destination: AnyView(SpringBoardTool(domains: [.springboard, .globalPreferences, .coreAnimation, .pasteboard, .accessibility, .safari], titleKey: "System Tweaks"))),
            ToolEntry(icon: "creditcard",
                      title: L("Wallet Card Face"),
                      detail: L("Replace pass artwork"),
                      destination: AnyView(WalletCardTool())),
            ToolEntry(icon: "sparkles",
                      title: L("AI Home Organizer"),
                      detail: L("AI grouping, sorting & layout snapshots"),
                      destination: AnyView(HomeOrganizerTool())),
            ToolEntry(icon: "app.badge",
                      title: L("App Badges"),
                      detail: L("Customize or clear Home Screen red badges"),
                      destination: AnyView(BadgeTool())),
            ToolEntry(icon: "square.grid.2x2",
                      title: L("Custom App Icons"),
                      detail: L("Replace icons & auto-hide originals"),
                      destination: AnyView(IconThemeTool())),
            ToolEntry(icon: "waveform",
                      title: L("Call Recording Tones"),
                      detail: L("Silence the disclosure beeps"),
                      destination: AnyView(CallToneTool())),
        ]
    }

    private var utilityTools: [ToolEntry] {
        [
            ToolEntry(icon: "arrow.clockwise",
                      title: L("Refresh SpringBoard"),
                      detail: L("Reload the home screen to apply system changes"),
                      action: { model.respring() }),
        ]
    }

    var body: some View {
        List {
            Section {
                ForEach(tools) { tool in
                    toolRow(tool)
                }
            }

            Section {
                ForEach(utilityTools) { tool in
                    toolRow(tool)
                }
            }
        }
        .navigationTitle(Brand.name)
    }

    @ViewBuilder
    private func toolRow(_ tool: ToolEntry) -> some View {
        if let destination = tool.destination {
            NavigationLink {
                destination
            } label: {
                ToolRow(icon: tool.icon, title: tool.title, detail: tool.detail)
            }
            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
        } else if let action = tool.action {
            Button(action: action) {
                ToolRow(icon: tool.icon, title: tool.title, detail: tool.detail)
            }
            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
        }
    }
}

/// One tool row's data.
private struct ToolEntry: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let detail: String
    var destination: AnyView?
    var action: (() -> Void)?

    init(icon: String, title: String, detail: String, destination: AnyView? = nil, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.detail = detail
        self.destination = destination
        self.action = action
    }

}

struct ToolRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.primary)
                .frame(width: 30, height: 30)
                .facetGlassSurface(cornerRadius: 10)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.body)
                    .foregroundStyle(.primary)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 1)
    }
}
