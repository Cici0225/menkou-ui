import SwiftUI
import Combine

/// Shared state bridge for the standalone UI prototype and the VideoGo hybrid host.
/// In the standalone prototype `isIntegrated == false`, so every action stays inert
/// and sample content remains visible. The dylib host switches it to integrated mode
/// and feeds real account / device data through the C entry points at the bottom.
final class MenkouAppModel: ObservableObject {
    static let shared = MenkouAppModel()

    @Published var isIntegrated = false

    // Account card
    @Published var accountName = "我的账号"
    @Published var accountSubtitle = "账号信息与安全设置"
    @Published var accountInitial = ""

    // Home monitor
    @Published var monitorTitle = "门"
    @Published var monitorImageURL: URL?
    @Published var deviceSerial: String?
    @Published var deviceName: String?

    // Recent events. Standalone prototype uses sample thumbnails; integrated mode
    // starts empty until real events are available, so no fake timestamps are shown.
    @Published var events: [DoorEvent] = DoorEvent.sample

    private init() {}

    func configureIntegratedSession() {
        isIntegrated = true
        accountName = "我的账号"
        accountSubtitle = "正在读取账号信息…"
        accountInitial = ""
        monitorTitle = "门"
        monitorImageURL = nil
        deviceSerial = nil
        deviceName = nil
        events = []
    }

    func applyUser(name: String?, subtitle: String?) {
        let n = (name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !n.isEmpty {
            accountName = n
            accountInitial = String(n.prefix(1))
        }
        let s = (subtitle ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.isEmpty {
            accountSubtitle = s
        } else if accountSubtitle == "正在读取账号信息…" {
            accountSubtitle = "萤石账号 · 已登录"
        }
    }

    func applyDevice(name: String?, cover: String?, serial: String?) {
        let s = (serial ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.isEmpty { deviceSerial = s }

        let n = (name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !n.isEmpty {
            deviceName = n
            monitorTitle = n
        }

        let c = (cover ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !c.isEmpty, let url = URL(string: c) {
            monitorImageURL = url
        }
    }

    // MARK: - Actions forwarded to the real VideoGo runtime

    func performLiveVideo() {
        if isIntegrated { MenkouRuntime.openLiveVideo() }
    }

    func performGuestPassword() {
        if isIntegrated { MenkouRuntime.openGuestPassword() }
    }

    func performOpenEvents() {
        if isIntegrated { MenkouRuntime.openEvents() }
    }

    func performOpenSetting(_ entry: String) {
        if isIntegrated { MenkouRuntime.openSettingsEntry(entry) }
    }

    func performOpenProfile() {
        performOpenSetting("PersonalInfo")
    }

    func performLogout() {
        if isIntegrated { MenkouRuntime.logout() }
    }
}

// MARK: - C bridge used by MenkouRuntime.m

@_cdecl("menkou_swift_reset")
public func menkouSwiftReset() {
    let work = { MenkouAppModel.shared.configureIntegratedSession() }
    if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) }
}

@_cdecl("menkou_swift_update_user")
public func menkouSwiftUpdateUser(_ name: UnsafePointer<CChar>?, _ subtitle: UnsafePointer<CChar>?) {
    let n = name.map { String(cString: $0) } ?? ""
    let s = subtitle.map { String(cString: $0) } ?? ""
    let work = { MenkouAppModel.shared.applyUser(name: n, subtitle: s) }
    if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) }
}

@_cdecl("menkou_swift_update_device")
public func menkouSwiftUpdateDevice(
    _ name: UnsafePointer<CChar>?,
    _ cover: UnsafePointer<CChar>?,
    _ serial: UnsafePointer<CChar>?
) {
    let n = name.map { String(cString: $0) } ?? ""
    let c = cover.map { String(cString: $0) } ?? ""
    let s = serial.map { String(cString: $0) } ?? ""
    let work = { MenkouAppModel.shared.applyDevice(name: n, cover: c, serial: s) }
    if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) }
}

@_cdecl("menkou_swift_make_root")
public func menkouSwiftMakeRoot() -> UnsafeMutableRawPointer {
    let host = UIHostingController(rootView: MenkouRootView())
    host.overrideUserInterfaceStyle = .light
    host.view.backgroundColor = UIColor(white: 0.949, alpha: 1.0)
    return Unmanaged.passRetained(host).toOpaque()
}