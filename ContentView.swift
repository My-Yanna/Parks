import SwiftUI

struct ContentView: View {
    private let apiKey = "tpgDCWMqrDkBPC8n8b8RKpPdhDP6JKHdkKFPGJCB"
    @State private var parks: [Park] = []
    @State private var stateCode = "FL"
    @State private var searchText = ""
    @State private var ascending = true
    @State private var loading = false
    @State private var errorMessage: String?
    private let states = "AL AK AZ AR CA CO CT DE FL GA HI ID IL IN IA KS KY LA ME MD MA MI MN MS MO MT NE NV NH NJ NM NY NC ND OH OK OR PA RI SC SD TN TX UT VT VA WA WV WI WY DC AS GU MP PR VI".split(separator: " ").map(String.init)

    private var displayedParks: [Park] {
        parks.filter { searchText.isEmpty || $0.fullName.localizedCaseInsensitiveContains(searchText) }
            .sorted { ascending ? $0.fullName.localizedCompare($1.fullName) == .orderedAscending : $0.fullName.localizedCompare($1.fullName) == .orderedDescending }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if loading {
                    ProgressView("Loading parks...").padding()
                } else if let errorMessage {
                    Text(errorMessage).padding()
                    Button("Retry") { Task { await fetchParks(state: stateCode) } }
                } else if displayedParks.isEmpty {
                    ContentUnavailableView("No parks found", systemImage: "magnifyingglass")
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(displayedParks) { park in
                            NavigationLink(value: park) { ParkRow(park: park) }
                                .buttonStyle(.plain)
                        }
                    }.padding(.vertical)
                }
            }
            .navigationTitle("National Parks")
            .navigationDestination(for: Park.self) { ParkDetailView(park: $0) }
            .searchable(text: $searchText, prompt: "Search parks")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("State", selection: $stateCode) {
                            Text("All states").tag("")
                            ForEach(states, id: \.self) { code in
                                Text(code).tag(code)
                            }
                        }
                    } label: { Label(stateCode.isEmpty ? "All" : stateCode, systemImage: "map") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("A–Z") { ascending = true }
                        Button("Z–A") { ascending = false }
                    } label: { Image(systemName: "arrow.up.arrow.down") }
                }
            }
        }
        .task(id: stateCode) { await fetchParks(state: stateCode) }
    }

    @MainActor private func fetchParks(state: String) async {
        guard !Task.isCancelled else { return }
        loading = true
        errorMessage = nil
        parks = []
        defer { if !Task.isCancelled && state == stateCode { loading = false } }
        guard apiKey != "YOUR_API_KEY" else {
            errorMessage = "Add your NPS API key in ContentView.swift."
            return
        }
        do {
            var results: [Park] = []
            var total = 0
            repeat {
                var components = URLComponents(string: "https://developer.nps.gov/api/v1/parks")!
                components.queryItems = [URLQueryItem(name: "api_key", value: apiKey), URLQueryItem(name: "limit", value: "50"), URLQueryItem(name: "start", value: String(results.count))]
                if !state.isEmpty { components.queryItems?.append(URLQueryItem(name: "stateCode", value: state)) }
                let (data, response) = try await URLSession.shared.data(from: components.url!)
                guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
                let page = try JSONDecoder().decode(ParksResponse.self, from: data)
                total = Int(page.total) ?? 0
                results.append(contentsOf: page.data)
                if page.data.isEmpty { break }
            } while results.count < total
            try Task.checkCancellation()
            guard state == stateCode else { return }
            parks = results
        } catch {
            if !Task.isCancelled && state == stateCode { errorMessage = error.localizedDescription }
        }
    }
}
