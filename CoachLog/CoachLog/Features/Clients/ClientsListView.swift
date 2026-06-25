import SwiftUI
import SwiftData

/// The Clients tab: searchable list of clients with add / edit / swipe-to-delete.
struct ClientsListView: View {
    @Environment(\.modelContext) private var context

    // SwiftData drives the list. Sorted by name; filtered in-memory by the search field.
    @Query(sort: \Client.name, order: .forward) private var clients: [Client]

    @State private var searchText = ""
    @State private var clientToEdit: Client?
    @State private var isPresentingAdd = false

    private var filteredClients: [Client] {
        let trimmed = searchText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return clients }
        return clients.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(filteredClients) { client in
                        Button {
                            clientToEdit = client
                        } label: {
                            ClientRowView(client: client)
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(Theme.card)
                    }
                    .onDelete(perform: deleteClients)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Clients")
            .searchable(text: $searchText, prompt: "Search clients")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.headline)
                    }
                    .accessibilityLabel("Add client")
                }
            }
            .overlay {
                if clients.isEmpty {
                    ContentUnavailableView(
                        "No clients yet",
                        systemImage: "person.2",
                        description: Text("Tap + to add your first client.")
                    )
                }
            }
            // Edit existing client (SwiftData models are Identifiable).
            .sheet(item: $clientToEdit) { client in
                ClientEditView(client: client)
            }
            // Add a new client.
            .sheet(isPresented: $isPresentingAdd) {
                ClientEditView()
            }
        }
    }

    private func deleteClients(at offsets: IndexSet) {
        for index in offsets {
            context.delete(filteredClients[index])
        }
        try? context.save()
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Client.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    SampleData.populate(container.mainContext)
    return ClientsListView()
        .modelContainer(container)
}
