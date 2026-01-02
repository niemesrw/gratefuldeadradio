import SwiftUI

struct BrowseView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService
    @Environment(\.dismiss) var dismiss

    @State private var shows: [ArchiveItem] = []
    @State private var isLoading = false
    @State private var error: String?
    @State private var selectedYear = 1977
    @State private var total = 0
    @State private var hasSearched = false

    let years = Array(1965...1995)

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "1a1a2e")
                    .ignoresSafeArea()

                VStack {
                    // Year picker
                    HStack {
                        Text("Year:")
                            .foregroundColor(.secondary)

                        Picker("Year", selection: $selectedYear) {
                            ForEach(years, id: \.self) { year in
                                Text(String(year)).tag(year)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.white)

                        Spacer()

                        Button("Search") {
                            Task { await search() }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isLoading)
                    }
                    .padding()

                    if isLoading && shows.isEmpty {
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        Text("Loading shows...")
                            .foregroundColor(.secondary)
                        Spacer()
                    } else if let error = error {
                        Spacer()
                        Text(error)
                            .foregroundColor(.red)
                        Spacer()
                    } else if !hasSearched {
                        Spacer()
                        Text("Select a year and tap Search")
                            .foregroundColor(.secondary)
                        Spacer()
                    } else if shows.isEmpty {
                        Spacer()
                        Text("No shows found for \(selectedYear)")
                            .foregroundColor(.secondary)
                        Spacer()
                    } else {
                        Text("Found \(total) shows from \(selectedYear)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        List {
                            ForEach(shows) { show in
                                Button {
                                    Task {
                                        await playShow(show)
                                    }
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(formatDate(show.date ?? ""))
                                            .font(.headline)
                                            .foregroundColor(.white)

                                        Text(show.venue ?? show.coverage ?? "Unknown Venue")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)

                                        if let rating = show.avgRating {
                                            HStack(spacing: 2) {
                                                ForEach(0..<5) { i in
                                                    Image(systemName: i < Int(rating.rounded()) ? "star.fill" : "star")
                                                        .font(.caption2)
                                                        .foregroundColor(.yellow)
                                                }
                                                Text(String(format: "%.1f", rating))
                                                    .font(.caption2)
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                                .listRowBackground(Color.white.opacity(0.05))
                            }

                            if shows.count < total {
                                Button {
                                    Task { await loadMore() }
                                } label: {
                                    HStack {
                                        Spacer()
                                        if isLoading {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Text("Load More (\(shows.count) of \(total))")
                                        }
                                        Spacer()
                                    }
                                }
                                .listRowBackground(Color.white.opacity(0.05))
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("Browse Shows")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .tint(Color(hex: "e63946"))
    }

    func search() async {
        isLoading = true
        error = nil
        hasSearched = true
        shows = []

        do {
            let result = try await ArchiveAPI.shared.searchShows(yearStart: selectedYear, yearEnd: selectedYear)
            shows = result.items
            total = result.total
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func loadMore() async {
        isLoading = true

        do {
            let result = try await ArchiveAPI.shared.searchShows(
                yearStart: selectedYear,
                yearEnd: selectedYear,
                rows: 20,
                start: shows.count
            )
            let existingIds = Set(shows.map { $0.identifier })
            let newShows = result.items.filter { !existingIds.contains($0.identifier) }
            shows.append(contentsOf: newShows)
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func playShow(_ item: ArchiveItem) async {
        dismiss()
        do {
            let show = try await ArchiveAPI.shared.getShowMetadata(identifier: item.identifier)
            await audioPlayer.playShow(show, trackIndex: 0)
        } catch {
            // Handle error
        }
    }

    func formatDate(_ dateStr: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: String(dateStr.prefix(10))) {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
        return dateStr
    }
}

#Preview {
    BrowseView()
        .environmentObject(AudioPlayerService())
}
