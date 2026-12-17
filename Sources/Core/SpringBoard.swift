// SPDX-License-Identifier: GPL-3.0-only
//
//  SpringBoard.swift
//  Catalog of SpringBoard / global-domain preference switches and the model
//  that reads, toggles and applies them.
//
//  Key names and target domains are taken from leminlimez/Nugget's tweak_loader
//  (GPL-3.0). Nugget delivers them through the Managed Preferences domain via a
//  backup restore; Facet writes the matching user-domain preference file through
//  hotd0g instead. These are private keys: a project using one does not mean it
//  is honored on every iOS version or device.
//

import Foundation
import SwiftUI

/// One boolean preference switch. "On" means the key is present and true; "off"
/// means the key is removed.
struct SBTweak: Identifiable {
    let key: String
    let domain: PlistDomain
    let group: String
    let titleKey: String
    let detailKey: String
    /// Bound with BSDefaultDomainOptionInternalOnly (0x4) in iOS 27 SpringBoardFoundation;
    /// ignored on customer builds unless internal UI is enabled.
    var internalOnly: Bool = false
    /// Optional non-boolean value to write when toggled on (nil writes `true`).
    var onValue: Any? = nil
    /// Companion boolean keys in the same domain toggled alongside `key`.
    var companionKeys: [String] = []
    /// Minimum iOS major version required to show this tweak.
    var minOSMajor: Int? = nil
    /// Hide on newer iPhone hardware majors that already ship this feature natively
    /// (e.g. `16` shows on iPhone16,* and older, hides on iPhone17,* / 16 series and newer).
    var maxIPhoneMajor: Int? = nil

    var id: String { key }
}

private enum DeviceFilter {
    static let osMajor: Int = ProcessInfo.processInfo.operatingSystemVersion.majorVersion

    /// Parses `iPhone18,2` -> `18`; returns `nil` on non-iPhone devices.
    static let iPhoneMajor: Int? = {
        var sys = utsname()
        uname(&sys)
        let id = withUnsafePointer(to: &sys.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(cString: $0) }
        }
        guard id.hasPrefix("iPhone") else { return nil }
        let rest = id.dropFirst("iPhone".count)
        let digits = rest.prefix { $0.isNumber }
        return Int(digits)
    }()

    static func matches(_ tweak: SBTweak) -> Bool {
        if let minOS = tweak.minOSMajor, osMajor < minOS { return false }
        if let maxHW = tweak.maxIPhoneMajor, let hw = iPhoneMajor, hw > maxHW { return false }
        return true
    }
}

enum SBCatalog {
    static let groups: [String] = [
        "灵动岛", "锁屏", "电源", "日期与时间", "状态栏",
        "显示", "Safari 浏览器", "剪贴板", "辅助与触感",
        "相机", "进阶与 iOS 27 特性",
        "开发者",
    ]

    static let tweaks: [SBTweak] = [
        // Dynamic Island
        SBTweak(key: "SBAlwaysShowSystemApertureInSnapshots", domain: .springboard, group: "灵动岛",
                titleKey: "截图总带灵动岛",
                detailKey: "在有灵动岛的机型上，即使没有实时活动，截图也会保留灵动岛。",
                internalOnly: true),
        SBTweak(key: "SBSuppressDynamicIslandCompletely", domain: .springboard, group: "灵动岛",
                titleKey: "隐藏灵动岛界面",
                detailKey: "使用时隐藏软件的灵动岛界面，物理开孔还在。",
                internalOnly: true),
        // Lock Screen
        SBTweak(key: "SBShowAuthenticationEngineeringUI", domain: .springboard, group: "锁屏",
                titleKey: "显示认证调试线",
                detailKey: "锁屏认证时画出红／绿工程指示线。",
                internalOnly: true),
        SBTweak(key: "SBNeverBreadcrumb", domain: .springboard, group: "锁屏",
                titleKey: "隐藏返回 App 提示",
                detailKey: "跨 App 跳转后，去掉左上角「返回某 App」的入口。"),
        SBTweak(key: "SBShowSupervisionTextOnLockScreen", domain: .springboard, group: "锁屏",
                titleKey: "锁屏显示监管文字",
                detailKey: "在锁屏上显示设备监管说明。"),
        SBTweak(key: "SBDontLockAfterCrash", domain: .springboard, group: "锁屏",
                titleKey: "崩溃后不锁屏",
                detailKey: "SpringBoard 崩溃后保持解锁，不退回锁屏。"),
        // Power
        SBTweak(key: "SBHideACPower", domain: .springboard, group: "电源",
                titleKey: "隐藏充电提示",
                detailKey: "隐藏屏幕上的充电提示，不影响充电本身。"),
        SBTweak(key: "SBDontDimOrLockOnAC", domain: .springboard, group: "电源",
                titleKey: "充电时保持亮屏",
                detailKey: "接电时屏幕不自动变暗和锁定。"),
        SBTweak(key: "SBHideLowPowerAlerts", domain: .springboard, group: "电源",
                titleKey: "隐藏低电量弹窗",
                detailKey: "隐藏低电量提醒，不会自动开启低电量模式。"),
        // Date & Time
        SBTweak(key: "AppleICUTimeFormatStrings", domain: .globalPreferences, group: "日期与时间",
                titleKey: "系统时间显示秒数（HH:mm:ss）",
                detailKey: "让系统和 App 内的时间显示秒数（不含状态栏）。",
                onValue: ["1": "HH:mm:ss", "2": "HH:mm:ss"]),
        // Status Bar
        SBTweak(key: "UIStatusBarShowBuildVersion", domain: .globalPreferences, group: "状态栏",
                titleKey: "状态栏显示构建号",
                detailKey: "把状态栏时钟位置换成系统构建号。"),
        SBTweak(key: "SBDisableClockIconSecondsHand", domain: .globalPreferences, group: "状态栏",
                titleKey: "停住时钟图标秒针",
                detailKey: "让时钟 App 图标上的秒针停止走动。"),
        // Display (verified non-internal QuartzCore preference)
        SBTweak(key: "CAEnableExternalHighRefreshRateAndVRR", domain: .coreAnimation, group: "显示",
                titleKey: "外接显示器高刷与 VRR",
                detailKey: "为外接 USB-C 显示器解锁高刷新率与可变刷新率（VRR）。"),
        // Safari (verified non-internal MobileSafari / SafariShared preferences)
        SBTweak(key: "DebugUnlimitedTabsEnabled", domain: .safari, group: "Safari 浏览器",
                titleKey: "解除 Safari 500 个标签页上限",
                detailKey: "移除 Safari 最多打开 500 个标签页的数量限制。"),
        SBTweak(key: "WBSAutoDarkModeEnabled", domain: .safari, group: "Safari 浏览器",
                titleKey: "Safari 网页全局自动深色模式",
                detailKey: "开启 Safari 内置的原生网页自动暗黑适配（白底网页自动转深色，iOS 27+）。",
                minOSMajor: 27),
        // Clipboard (verified non-internal pasted preferences)
        SBTweak(key: "UseContinuity", domain: .pasteboard, group: "剪贴板",
                titleKey: "保留接力，单独关闭通用剪贴板",
                detailKey: "仅关闭跨设备剪贴板同步，不影响 Mac/iPad 接力（Handoff）。",
                onValue: false),
        SBTweak(key: "AnnounceAllPastes", domain: .pasteboard, group: "剪贴板",
                titleKey: "强制提示所有静默粘贴",
                detailKey: "连系统原本静默放行的剪贴板读取也强制弹出顶部横幅，抓偷读神器。"),
        SBTweak(key: "PlaySoundOnPaste", domain: .pasteboard, group: "剪贴板",
                titleKey: "粘贴与读取时播放提示音",
                detailKey: "只要有应用读取或粘贴剪贴板就播放系统提示音。"),
        // Accessibility & Haptics (verified non-internal AccessibilityUtilities preferences)
        SBTweak(key: "AXSBackTapConfirmationBannerEnabled", domain: .accessibility, group: "辅助与触感",
                titleKey: "隐藏轻点背面确认横幅",
                detailKey: "触发「轻点背面」时不再在顶部弹出提示横幅。",
                onValue: false),
        SBTweak(key: "AXSHapticMusicEnhancedPercussion", domain: .accessibility, group: "辅助与触感",
                titleKey: "音乐触感：增强鼓点与打击乐",
                detailKey: "增强音乐触感反馈中的鼓点与低频节奏震动。"),
        SBTweak(key: "AXSHapticMusicEnhancedVocals", domain: .accessibility, group: "辅助与触感",
                titleKey: "音乐触感：增强人声",
                detailKey: "增强音乐触感反馈中的人声震动层次。"),
        SBTweak(key: "AXSAssistiveTouchBubbleModeEnabled", domain: .accessibility, group: "辅助与触感",
                titleKey: "辅助触控气泡模式",
                detailKey: "为辅助触控（小白点）开启悬浮气泡交互样式。"),
        // Camera (verified retail-off preferences in com.apple.camera.plist)
        SBTweak(key: "CAMUserPreferenceEnableHistogram", domain: .camera, group: "相机",
                titleKey: "实时直方图",
                detailKey: "在原生相机取景框中显示实时亮度/色彩直方图。",
                companionKeys: ["CAMFeatureDevelopmentEnableHistogram"]),
        SBTweak(key: "CAMUserPreferenceEnableZoomPIP", domain: .camera, group: "相机",
                titleKey: "长焦画中画小窗",
                detailKey: "高倍率变焦时在角落显示全景定位小窗。"),
        SBTweak(key: "CAMUserPreferenceEnableCaptureIndicators", domain: .camera, group: "相机",
                titleKey: "取景框专业参数指示器",
                detailKey: "开启相机顶部参数指示器总开关。",
                companionKeys: ["CAMFeatureDevelopmentCaptureIndicatorsSupported"]),
        SBTweak(key: "CAMUserPreferenceAlwaysShowExposureDurationIndicator", domain: .camera, group: "相机",
                titleKey: "常驻显示快门速度",
                detailKey: "在取景框中始终显示当前曝光时长。"),
        SBTweak(key: "CAMUserPreferenceAlwaysShowWhiteBalanceIndicator", domain: .camera, group: "相机",
                titleKey: "常驻显示白平衡",
                detailKey: "在取景框中始终显示当前色温白平衡。"),
        SBTweak(key: "CAMUserPreferenceAlwaysShowLensApertureIndicator", domain: .camera, group: "相机",
                titleKey: "常驻显示物理光圈",
                detailKey: "在相机取景框顶部始终显示当前物理光圈数值。"),
        SBTweak(key: "CAMUserPreferenceAlwaysShowLensPositionIndicator", domain: .camera, group: "相机",
                titleKey: "常驻显示对焦位置",
                detailKey: "在相机取景框顶部始终显示当前对焦距离指示器。"),
        SBTweak(key: "CAMUserPreferenceAlwaysShowFrontPIPIndicator", domain: .camera, group: "相机",
                titleKey: "常驻显示双摄前置画中画指示器",
                detailKey: "在取景框中始终显示同步双拍前置小窗状态。"),
        SBTweak(key: "CAMUserPreferenceDisableBurstFromTimer", domain: .camera, group: "相机",
                titleKey: "倒计时只拍 1 张（关闭 10 连拍）",
                detailKey: "使用定时自拍时仅拍单张照片，不再强制连拍 10 张占相册。"),
        SBTweak(key: "CAMUserPreferencePreserveAllSettings", domain: .camera, group: "相机",
                titleKey: "一键保留全部相机设置",
                detailKey: "冷启动后完整保留所有相机模式、参数与控制项状态。"),
        SBTweak(key: "CAMUserPreferenceStarburstMitigation", domain: .camera, group: "相机",
                titleKey: "夜景星芒与眩光抑制",
                detailKey: "开启夜景强光源星芒与眩光抑制处理。"),
        SBTweak(key: "CAMUserPreferenceProvenanceCaptureEnabled", domain: .camera, group: "相机",
                titleKey: "C2PA 真实性数字凭证拍摄",
                detailKey: "在拍摄照片中写入防篡改 C2PA 内容来源与真实性凭证。"),
        SBTweak(key: "CAMUserPreferenceSolCamShowOrientationOverlay", domain: .camera, group: "相机",
                titleKey: "方向指示叠加层",
                detailKey: "在相机取景界面中显示方向辅助叠加层。"),
        SBTweak(key: "CAMFeatureDevelopmentDisableAudio", domain: .camera, group: "相机",
                titleKey: "录像强制静音",
                detailKey: "录像时禁用麦克风收音，录制纯画面无声视频。"),
        SBTweak(key: "CAMFeatureDevelopmentUsePhoneAltLayout", domain: .camera, group: "相机",
                titleKey: "相机备选界面布局",
                detailKey: "启用系统内置的相机备选界面布局。"),
        SBTweak(key: "CAMFeatureDevelopmentFrontRearSimultaneousVideo", domain: .camera, group: "相机",
                titleKey: "前后双摄同时录像",
                detailKey: "在原生相机中开启前后摄像头双景录像。",
                companionKeys: [
                    "CAMUserPreferenceEnableFrontRearSimultaneousVideo",
                    "CAMUserPreferencePreserveFrontRearSimultaneousVideoEnabled",
                ]),

        // Camera Features (auto-hidden on devices/OS versions that already ship or lack them)
        SBTweak(key: "CAMFeatureDevelopmentAllowSuperWideTeleNightMode", domain: .camera, group: "进阶与 iOS 27 特性",
                titleKey: "超广角与长焦夜景模式",
                detailKey: "在旧机型上为超广角和长焦镜头启用夜景模式。",
                maxIPhoneMajor: 12),
        SBTweak(key: "CAMFeatureDevelopmentAllowCinematicAudio", domain: .camera, group: "进阶与 iOS 27 特性",
                titleKey: "电影级混音音频",
                detailKey: "在旧机型上开启电影级空间混音录制能力。",
                maxIPhoneMajor: 16),
        SBTweak(key: "CAMFeatureDevelopmentAllowTrueVideo", domain: .camera, group: "进阶与 iOS 27 特性",
                titleKey: "TrueVideo",
                detailKey: "在旧机型上开启 TrueVideo 录制能力。",
                maxIPhoneMajor: 16),
        SBTweak(key: "CAMFeatureDevelopmentAllowSmartFraming", domain: .camera, group: "进阶与 iOS 27 特性",
                titleKey: "智能构图（Smart Framing）",
                detailKey: "在旧机型上解锁人物居中与智能构图能力。",
                minOSMajor: 26,
                maxIPhoneMajor: 17),
        SBTweak(key: "CAMFeatureDevelopmentAllowAutoSmartFraming", domain: .camera, group: "进阶与 iOS 27 特性",
                titleKey: "自动智能构图",
                detailKey: "在旧机型上开启自动智能构图调整。",
                minOSMajor: 26,
                maxIPhoneMajor: 17),
        SBTweak(key: "CAMFeatureDevelopmentPersonalPhotographerSupported", domain: .camera, group: "进阶与 iOS 27 特性",
                titleKey: "个人摄影师模式",
                detailKey: "开启 iOS 27 个人摄影师辅助拍摄模式。",
                onValue: 1,
                companionKeys: [
                    "CAMFeatureDevelopmentPersonalPhotographerInVideoModeSupported",
                    "CAMFeatureDevelopmentAlwaysShowPersonalPhotographerCaptureButton",
                ],
                minOSMajor: 27),
        // Developer
        SBTweak(key: "MetalForceHudEnabled", domain: .globalPreferences, group: "开发者",
                titleKey: "Metal 性能 HUD",
                detailKey: "在用 Metal 渲染的 App 上强制显示性能浮层。"),
        SBTweak(key: "AccessoryDeveloperEnabled", domain: .globalPreferences, group: "开发者",
                titleKey: "配件开发者模式",
                detailKey: "开启配件开发者选项。"),
    ]

    /// On iOS 27+, `/private/var/mobile/Library/Preferences/com.apple.springboard.plist`
    /// is unwritable from a sandboxed app and SpringBoard does not pick up its keys
    /// from `.GlobalPreferences.plist`. Show only `.GlobalPreferences` tweaks on iOS 27+.
    static var springboardDomainWritable: Bool {
        !ProcessInfo.processInfo.isOperatingSystemAtLeast(
            OperatingSystemVersion(majorVersion: 27, minorVersion: 0, patchVersion: 0))
    }

    static var availableTweaks: [SBTweak] {
        let base = springboardDomainWritable ? tweaks : tweaks.filter { $0.domain != .springboard }
        return base.filter { DeviceFilter.matches($0) }
    }

    static var availableGroups: [String] {
        let active = Set(availableTweaks.map(\.group))
        return groups.filter { active.contains($0) }
    }

    static func availableTweaks(for domains: Set<PlistDomain>) -> [SBTweak] {
        availableTweaks.filter { domains.contains($0.domain) }
    }

    static func availableGroups(for domains: Set<PlistDomain>) -> [String] {
        let active = Set(availableTweaks(for: domains).map(\.group))
        return groups.filter { active.contains($0) }
    }

    static func tweaks(in group: String, domains: Set<PlistDomain>) -> [SBTweak] {
        availableTweaks(for: domains).filter { $0.group == group }
    }

    static func tweaks(in group: String) -> [SBTweak] {
        availableTweaks.filter { $0.group == group }
    }

    static func tweaks(for domain: PlistDomain) -> [SBTweak] {
        availableTweaks.filter { $0.domain == domain }
    }
}

@MainActor
final class SpringBoardModel: ObservableObject {
    /// Desired on/off state per key, seeded from disk.
    @Published var state: [String: Bool] = [:]
    @Published var busy = false
    @Published var busyTitle = ""
    @Published var log: [String] = []
    @Published var alertMessage: String?
    @Published var loaded = false
    @Published var diagnostics = ""
    /// Set when an apply succeeded, so the view can offer a NeoSpring respring.
    @Published var suggestRespring = false

    private var baseline: [String: Bool] = [:]

    var accessMethod: String { PlistStore.shared.accessMethod }

    func hasBackup(for domains: Set<PlistDomain>) -> Bool {
        domains.contains { PlistStore.shared.hasBackup($0) }
    }



    func isDirty(for domains: Set<PlistDomain>) -> Bool {
        SBCatalog.availableTweaks(for: domains).contains { state[$0.key] != baseline[$0.key] }
    }

    func load() async {
        guard !loaded else { return }
        let store = PlistStore.shared
        let activeDomains = Array(Set(SBCatalog.availableTweaks.map(\.domain)))
        let snapshot: [String: Bool] = await Task.detached {
            var result: [String: Bool] = [:]
            for domain in activeDomains {
                let dict = store.dictionary(for: domain)
                for tweak in SBCatalog.tweaks(for: domain) {
                    if let expectedBool = tweak.onValue as? Bool {
                        result[tweak.key] = (dict[tweak.key] as? Bool) == expectedBool
                    } else if tweak.onValue is Int {
                        result[tweak.key] = ((dict[tweak.key] as? Int) ?? 0) != 0
                    } else if tweak.onValue != nil {
                        result[tweak.key] = dict[tweak.key] != nil
                    } else {
                        result[tweak.key] = (dict[tweak.key] as? Bool) ?? false
                    }
                }
            }
            return result
        }.value
        state = snapshot
        baseline = snapshot
        loaded = true
        FacetLog.shared.append("[springboard] loaded \(snapshot.count) toggles from system plists")
    }

    func apply(domains: Set<PlistDomain> = Set(PlistDomain.allCases)) async {
        guard !busy else { return }
        busy = true
        busyTitle = "正在应用…"
        log = []
        let collector = LineCollector(tag: "springboard")
        let desired = state
        let base = baseline
        let store = PlistStore.shared
        let targetDomains = PlistDomain.allCases.filter { domains.contains($0) }

        let result: Result<Bool, Error> = await Task.detached(priority: .userInitiated) {
            do {
                var usedFallback = false
                for domain in targetDomains {
                    var changes: [String: Any?] = [:]
                    for tweak in SBCatalog.tweaks(for: domain) where desired[tweak.key] != base[tweak.key] {
                        // updateValue keeps an explicit nil in the dictionary; a
                        // plain subscript assignment of nil would drop the key.
                        if desired[tweak.key] == true {
                            changes.updateValue(tweak.onValue ?? true, forKey: tweak.key)
                            for extra in tweak.companionKeys {
                                changes.updateValue(true, forKey: extra)
                            }
                        } else {
                            changes.updateValue(Optional<Any>.none, forKey: tweak.key)
                            for extra in tweak.companionKeys {
                                changes.updateValue(Optional<Any>.none, forKey: extra)
                            }
                        }
                    }
                    if !changes.isEmpty {
                        if try store.write(domain, changes: changes, log: { collector.add($0) }) {
                            usedFallback = true
                        }
                    }
                }
                return .success(usedFallback)
            } catch {
                collector.add("[Err] \(error.localizedDescription)")
                return .failure(error)
            }
        }.value

        busy = false
        log = collector.snapshot
        switch result {
        case .success(let requiresReboot):
            for tweak in SBCatalog.availableTweaks(for: domains) {
                baseline[tweak.key] = desired[tweak.key]
            }
            suggestRespring = !requiresReboot
            if requiresReboot {
                alertMessage = "修改已写入。请立刻强制重启手机（音量+ → 音量- → 长按电源键），切勿普通关机或刷新 SpringBoard。"
            } else {
                alertMessage = "修改已写入，刷新 SpringBoard 生效。"
            }
        case .failure(let error):
            suggestRespring = false
            alertMessage = "失败：" + error.localizedDescription
        }
    }

    func restoreOriginal(domains: Set<PlistDomain> = Set(PlistDomain.allCases)) async {
        guard !busy else { return }
        busy = true
        busyTitle = "正在还原…"
        log = []
        let collector = LineCollector(tag: "springboard")
        let store = PlistStore.shared
        let targetDomains = PlistDomain.allCases.filter { domains.contains($0) && store.hasBackup($0) }
        let result: Result<Bool, Error> = await Task.detached(priority: .userInitiated) {
            do {
                var usedFallback = false
                for domain in targetDomains {
                    if try store.restore(domain, log: { collector.add($0) }) {
                        usedFallback = true
                    }
                }
                return .success(usedFallback)
            } catch {
                collector.add("[Err] \(error.localizedDescription)")
                return .failure(error)
            }
        }.value
        busy = false
        log = collector.snapshot
        switch result {
        case .success(let requiresReboot):
            loaded = false
            await load()
            suggestRespring = !requiresReboot
            if requiresReboot {
                alertMessage = "原始偏好已恢复。请立刻强制重启手机（音量+ → 音量- → 长按电源键），切勿普通关机或刷新 SpringBoard。"
            } else {
                alertMessage = "已还原原始偏好，刷新 SpringBoard 生效。"
            }
        case .failure(let error):
            suggestRespring = false
            alertMessage = "失败：" + error.localizedDescription
        }
    }

    func runDiagnostics() async {
        guard !busy else { return }
        busy = true
        busyTitle = "正在运行诊断…"
        let text = await Task.detached { PlistStore.shared.diagnostics() }.value
        diagnostics = text
        busy = false
    }
}
