import SwiftUI

struct ParentSettingsView: View {
    @EnvironmentObject private var store: LocalStore
    @Environment(\.dismiss) private var dismiss
    @State private var drafts: [EditableProfile] = []

    var body: some View {
        Form {
            Section(header: Text("Profiles")) {
                ForEach($drafts) { $draft in
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Name", text: $draft.name)
                            .textInputAutocapitalization(.words)
                        Stepper(value: $draft.gradeLevel, in: 1...12) {
                            Text("Grade Level: \(draft.gradeLevel)")
                        }
                        Stepper(value: $draft.targetMinutes, in: 10...60, step: 5) {
                            Text("Daily Target: \(draft.targetMinutes) minutes")
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
        }
        .navigationTitle("Parent Settings")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveChanges()
                    dismiss()
                }
            }
        }
        .onAppear {
            if drafts.isEmpty {
                drafts = store.profiles.map { EditableProfile(profile: $0) }
            }
        }
    }

    private func saveChanges() {
        for draft in drafts {
            guard var profile = store.profiles.first(where: { $0.id == draft.id }) else { continue }
            profile.name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if profile.name.isEmpty { profile.name = "Player" }
            profile.gradeLevel = draft.gradeLevel
            profile.targetMinutes = draft.targetMinutes
            store.updateProfile(profile)
        }
    }
}

struct EditableProfile: Identifiable {
    let id: UUID
    var name: String
    var gradeLevel: Int
    var targetMinutes: Int

    init(profile: KidProfile) {
        self.id = profile.id
        self.name = profile.name
        self.gradeLevel = profile.gradeLevel
        self.targetMinutes = profile.targetMinutes
    }
}

#Preview {
    NavigationStack {
        ParentSettingsView()
            .environmentObject(LocalStore.preview())
    }
}
