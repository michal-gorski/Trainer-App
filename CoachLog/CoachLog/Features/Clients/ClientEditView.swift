import SwiftUI
import SwiftData
import PhotosUI

/// Add / edit / delete a client. Presented as a sheet.
/// Pass `nil` (or use `ClientEditView()`) to create a new client.
struct ClientEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    /// The client being edited, or `nil` when creating a new one.
    let client: Client?

    // Local edit buffer so Cancel discards cleanly and Save writes explicitly.
    @State private var name: String
    @State private var ageText: String
    @State private var weightText: String
    @State private var gender: Gender
    @State private var photoData: Data?
    @State private var pickerItem: PhotosPickerItem?
    @State private var showDeleteConfirm = false

    init(client: Client? = nil) {
        self.client = client
        _name       = State(initialValue: client?.name ?? "")
        _ageText    = State(initialValue: client.map { String($0.age) } ?? "")
        _weightText = State(initialValue: client.map { Self.format($0.weight) } ?? "")
        _gender     = State(initialValue: client?.gender ?? .male)
        _photoData  = State(initialValue: client?.photoData)
    }

    private var isEditing: Bool { client != nil }

    private var parsedWeight: Double? {
        Double(weightText.replacingOccurrences(of: ",", with: "."))
    }

    private var isValid: Bool {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        guard let age = Int(ageText), (1..<130).contains(age) else { return false }
        guard let weight = parsedWeight, weight > 0 else { return false }
        return true
    }

    var body: some View {
        NavigationStack {
            Form {
                // Photo header
                Section {
                    VStack(spacing: 12) {
                        AvatarView(name: name.isEmpty ? "?" : name, photoData: photoData, size: 88)
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            Text("Change photo")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .listRowBackground(Color.clear)
                }

                Section("Details") {
                    LabeledTextField(label: "Name", text: $name,
                                     placeholder: "Full name",
                                     autocapitalization: .words)
                    LabeledTextField(label: "Age", text: $ageText,
                                     placeholder: "0", keyboard: .numberPad)
                    HStack {
                        Text("Weight")
                            .frame(width: 80, alignment: .leading)
                            .foregroundStyle(Theme.textSecondary)
                        TextField("0", text: $weightText)
                            .keyboardType(.decimalPad)
                        Text("kg")
                            .foregroundStyle(Theme.textSecondary)
                    }
                }

                Section("Gender") {
                    Picker("Gender", selection: $gender) {
                        ForEach(Gender.allCases) { g in
                            Text(g.label).tag(g)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                Section {
                    EmptyView()
                } footer: {
                    Text("Latest weigh-in updates the client's progress automatically.")
                }

                if isEditing {
                    Section {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Text("Delete client").frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(isEditing ? "Edit Client" : "New Client")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: save) {
                    Text("Save changes")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .background(isValid ? Theme.accent : Theme.accent.opacity(0.4))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button))
                .padding(.horizontal)
                .padding(.bottom, 8)
                .disabled(!isValid)
            }
            .onChange(of: pickerItem) { _, newItem in
                Task { await loadPhoto(newItem) }
            }
            .confirmationDialog("Delete this client?",
                                isPresented: $showDeleteConfirm,
                                titleVisibility: .visible) {
                Button("Delete", role: .destructive) { deleteClient() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - Actions

    private func save() {
        guard isValid, let age = Int(ageText), let weight = parsedWeight else { return }
        let trimmedName = name.trimmingCharacters(in: .whitespaces)

        if let client {                       // editing
            client.name = trimmedName
            client.age = age
            client.weight = weight
            client.gender = gender
            client.photoData = photoData
        } else {                              // creating
            context.insert(
                Client(name: trimmedName, age: age, gender: gender,
                       weight: weight, photoData: photoData)
            )
        }
        try? context.save()
        dismiss()
    }

    private func deleteClient() {
        if let client {
            context.delete(client)
            try? context.save()
        }
        dismiss()
    }

    private func loadPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self) {
            photoData = data
        }
    }

    private static func format(_ value: Double) -> String {
        value == value.rounded() ? String(Int(value)) : String(value)
    }
}

#Preview("Edit") {
    let container = try! ModelContainer(
        for: Client.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let sample = Client(name: "James Carter", age: 34, gender: .male, weight: 82)
    container.mainContext.insert(sample)
    return ClientEditView(client: sample)
        .modelContainer(container)
}

#Preview("Add") {
    let container = try! ModelContainer(
        for: Client.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    return ClientEditView()
        .modelContainer(container)
}
