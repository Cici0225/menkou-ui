import Foundation

/// Standalone UI prototype stub only.
/// The hybrid VideoGo build compiles against MenkouBridge.h and excludes this file
/// (see menkou-trim build workflow), so MenkouRuntime resolves to the real ObjC bridge.
enum MenkouRuntime {
    static func openLiveVideo() {}
    static func openGuestPassword() {}
    static func openEvents() {}
    static func openSettingsEntry(_ entry: String) {}
    static func logout() {}
}
