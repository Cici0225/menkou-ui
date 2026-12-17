import SwiftUI
import Combine

final class SearchTabState: ObservableObject {
    @Published var query = ""
    @Published var isPresented = false
}

struct SearchTabView: View {
    @ObservedObject var search: SearchTabState
    @ObservedObject private var model = MenkouAppModel.shared

    private let suggestions = ["实时视频", "访客密码", "事件录像", "门口门锁"]

    private var entries: [SearchEntry] {
        [
            SearchEntry(
                id: "live",
                title: "实时视频",
                subtitle: "查看门口监控画面",
                icon: "video.fill",
                keywords: "实时 视频 监控 门口 画面 live",
                action: { model.performLiveVideo() }
            ),
            SearchEntry(
                id: "guest",
                title: "访客密码",
                subtitle: "临时密码与有效期管理",
                icon: "key.fill",
                keywords: "访客 密码 临时 门锁 guest",
                action: { model.performGuestPassword() }
            ),
            SearchEntry(
                id: "events",
                title: "事件录像",
                subtitle: "今日门前事件与缩略图",
                icon: "clock.arrow.circlepath",
                keywords: "事件 录像 记录 门前 提醒 event",
                action: { model.performOpenEvents() }
            ),
            SearchEntry(
                id: "device",
                title: "门口门锁",
                subtitle: "设备状态、电量与 Wi-Fi",
                icon: "lock.fill",
                keywords: "门锁 设备 电量 wifi 状态",
                action: { model.performOpenSetting("setting") }
            ),
            SearchEntry(
                id: "messages",
                title: "消息通知",
                subtitle: "门锁提醒与访客消息",
                icon: "bell.fill",
                keywords: "消息 通知 提醒 访客",
                action: nil
            )
        ]
    }

    private var trimmedQuery: String {
        search.query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var filteredEntries: [SearchEntry] {
        guard !trimmedQuery.isEmpty else { return [] }
        return entries.filter {
            $0.title.localizedCaseInsensitiveContains(trimmedQuery)
                || $0.subtitle.localizedCaseInsensitiveContains(trimmedQuery)
                || $0.keywords.localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if trimmedQuery.isEmpty {
                    discovery
                } else if filteredEntries.isEmpty {
                    ContentUnavailableView.search(text: search.query)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 48)
                } else {
                    results
                }
            }
            .padding(.horizontal, MenkouDesign.pageHorizontalPadding)
            .padding(.top, 12)
            .padding(.bottom, 120)
        }
        .scrollContentBackground(.hidden)
        .background(Color.clear)
        .navigationTitle("搜索")
        .navigationBarTitleDisplayMode(.large)
        .searchable(
            text: $search.query,
            isPresented: $search.isPresented,
            placement: .automatic,
            prompt: "搜索设备、事件、短视频"
        )
        .searchSuggestions {
            ForEach(suggestions.filter {
                trimmedQuery.isEmpty || $0.localizedCaseInsensitiveContains(trimmedQuery)
            }, id: \.self) { suggestion in
                Label {
                    Text(suggestion)
                } icon: {
                    Image(systemName: "magnifyingglass")
                }
                .searchCompletion(suggestion)
            }
        }
    }

    private var discovery: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("快捷搜索")

            MenkouGlassGroup(spacing: 12) {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                    spacing: 12
                ) {
                    ForEach(suggestions, id: \.self) { suggestion in
                        Button {
                            search.query = suggestion
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(MenkouDesign.primary)
                                Text(suggestion)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(MenkouDesign.textPrimary)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 14)
                            .frame(height: 50)
                            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .menkouSystemGlass(cornerRadius: 18, interactive: true)
                    }
                }
            }

            sectionTitle("最近可搜索内容")

            MenkouGlassGroup(spacing: 10) {
                VStack(spacing: 10) {
                    ForEach(entries) { entry in
                        row(entry)
                    }
                }
            }
        }
    }

    private var results: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("搜索结果")

            MenkouGlassGroup(spacing: 10) {
                VStack(spacing: 10) {
                    ForEach(filteredEntries) { entry in
                        row(entry)
                    }
                }
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(MenkouDesign.textSecondary)
            .padding(.leading, 4)
    }

    private func row(_ entry: SearchEntry) -> some View {
        Button {
            entry.action?()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: entry.icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(MenkouDesign.primary)
                    .frame(width: 40, height: 40)
                    .background(
                        MenkouDesign.primary.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(entry.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(MenkouDesign.textPrimary)
                    Text(entry.subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(MenkouDesign.textSecondary)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(MenkouDesign.textSecondary)
            }
            .padding(.horizontal, 14)
            .frame(height: 66)
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .menkouSystemGlass(cornerRadius: 20)
    }
}

private struct SearchEntry: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let keywords: String
    let action: (() -> Void)?
}