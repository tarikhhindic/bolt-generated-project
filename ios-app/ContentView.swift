import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            InstalledComponentsView()
                .tabItem {
                    Label("Installed", systemImage: "cpu")
                }

            DiscoveryView()
                .tabItem {
                    Label("Discover", systemImage: "magnifyingglass")
                }
        }
    }
}

struct InstalledComponentsView: View {
    @StateObject private var audioUnitManager = AudioUnitManager()

    var body: some View {
        NavigationView {
            List(audioUnitManager.installedComponents) { component in
                VStack(alignment: .leading) {
                    Text(component.name)
                        .font(.headline)
                    Text(component.manufacturer)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    HStack {
                        Text("v\(component.version)")
                            .font(.caption)
                        Spacer()
                        Text(component.type)
                            .font(.caption)
                            .monospaced()
                    }
                }
            }
            .navigationTitle("Installed AUv3")
            .onAppear {
                audioUnitManager.scanForComponents()
            }
            .refreshable {
                audioUnitManager.scanForComponents()
            }
        }
    }
}

struct DiscoveryView: View {
    @StateObject private var searchManager = ITunesSearchManager()
    @State private var searchText = "Music Plugin"

    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    TextField("Search plugins...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)

                    Button("Search") {
                        searchManager.search(term: searchText)
                    }
                    .padding(.trailing)
                }
                .padding(.top)

                if searchManager.isSearching {
                    ProgressView()
                        .padding()
                } else if let error = searchManager.errorMessage {
                    Text("Error: \(error)")
                        .foregroundColor(.red)
                        .padding()
                } else {
                    List(searchManager.searchResults) { item in
                        HStack {
                            AsyncImage(url: URL(string: item.artworkUrl60 ?? "")) { image in
                                image.resizable()
                            } placeholder: {
                                Color.gray
                            }
                            .frame(width: 60, height: 60)
                            .cornerRadius(8)

                            VStack(alignment: .leading) {
                                Text(item.trackName)
                                    .font(.headline)
                                Text(item.artistName)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                if let price = item.formattedPrice {
                                    Text(price)
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                }
                            }
                            Spacer()
                            if let urlString = item.trackViewUrl, let url = URL(string: urlString) {
                                Link(destination: url) {
                                    Image(systemName: "arrow.up.right.square")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Discover")
            .onAppear {
                if searchManager.searchResults.isEmpty {
                    searchManager.search(term: searchText)
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
