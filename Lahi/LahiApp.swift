import SwiftUI

@main
struct LahiApp: App {
    var body: some Scene {
        WindowGroup { FinderView() }
    }
}

struct FinderView: View {
    @State private var locator = Locator()
    @State private var station: Station = .helsinki
    @State private var directory: [Pharmacy] = []
    @State private var loadFailed = false

    private var matches: [Match] {
        Directory.nearby(directory, from: locator.position ?? station.location)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Find a pharmacy near you.", systemImage: "cross.case.fill")
                        .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Button {
                        locator.locate()
                    } label: {
                        Label(locator.busy ? "Finding your location…" : "Use my location", systemImage: "location.fill")
                    }
                    .disabled(locator.busy || loadFailed)
                    Menu {
                        ForEach(Station.allCases) { choice in
                            Button(choice.rawValue) {
                                station = choice
                                locator.useStation()
                            }
                        }
                    } label: {
                        Label("Choose a station", systemImage: "tram.fill")
                    }
                    if let message = locator.message {
                        Text(message).accessibilityAddTraits(.updatesFrequently)
                    }
                } header: {
                    Text("Helsinki region")
                } footer: {
                    Text("Location is used only on this device. Distances are measured in a straight line.")
                }

                Section {
                    if loadFailed {
                        Text("The pharmacy directory could not load.")
                    } else if matches.isEmpty {
                        Text("No listed pharmacy within 25 km. Choose a station to explore the Helsinki region.")
                    } else {
                        ForEach(matches) { match in
                            PharmacyRow(match: match, nearest: match.id == matches.first?.id)
                        }
                    }
                } header: {
                    Text("Near " + (locator.position == nil ? station.rawValue : "your location"))
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Link("Directory · Helsinki Service Map", destination: URL(string: "https://palvelukartta.hel.fi/en/")!)
                        Link("Data license · CC BY 4.0", destination: URL(string: "https://creativecommons.org/licenses/by/4.0/")!)
                    }
                }
            }
            .navigationTitle("Lähi")
            .tint(Color(uiColor: .systemTeal))
            .task {
                do { directory = try Directory.load() }
                catch { loadFailed = true }
            }
        }
    }
}

private struct PharmacyRow: View {
    let match: Match
    let nearest: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(nearest ? "Nearest · " + match.formattedDistance : match.formattedDistance)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(match.pharmacy.name).font(.headline)
            Text([match.pharmacy.address, match.pharmacy.city].filter { !$0.isEmpty }.joined(separator: ", "))
                .font(.subheadline)
            if let url = URL(string: "https://maps.apple.com/?daddr=\(match.pharmacy.lat),\(match.pharmacy.lon)&dirflg=w") {
                Link(destination: url) { Label("Walking directions", systemImage: "figure.walk") }
                    .font(.subheadline)
                    .accessibilityLabel("Walking directions to " + match.pharmacy.name)
                    .frame(minHeight: 44)
            }
        }
        .padding(.vertical, 4)
    }
}
