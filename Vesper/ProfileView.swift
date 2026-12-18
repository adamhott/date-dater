import SwiftUI

struct ProfileView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(model.profile.initials)
                            .font(.system(size: 36, weight: .medium, design: .serif))
                            .foregroundStyle(.white)
                            .frame(width: 84, height: 84)
                            .background(
                                LinearGradient(
                                    colors: [Theme.violet, Theme.violetFade],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                in: Circle()
                            )
                        Text("\(model.profile.name), \(model.profile.age)")
                            .font(Theme.serif(.title))
                        Text(model.profile.neighborhood)
                            .foregroundStyle(Theme.mist)
                        Text(model.profile.bio)
                            .padding(.top, 4)
                    }
                    .padding(.vertical, 8)
                    .listRowBackground(Theme.paper)
                }

                Section("Ticket at the door") {
                    ForEach(GuestGender.allCases) { gender in
                        Button {
                            model.profile.gender = gender
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(gender.title)
                                        .foregroundStyle(Theme.ink)
                                    Text(gender == .woman ? "Every night is complimentary" : "Every night is $25")
                                        .font(.caption)
                                        .foregroundStyle(Theme.mist)
                                }
                                Spacer()
                                if model.profile.gender == gender {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Theme.terracotta)
                                }
                            }
                        }
                    }
                    .listRowBackground(Theme.paper)
                }

                Section {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
                .listRowBackground(Theme.paper)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.canvas)
            .navigationTitle("You")
        }
    }
}

struct SettingsView: View {
    @State private var newNights = true
    @State private var messages = true

    var body: some View {
        Form {
            Section("Notifications") {
                Toggle("New nights", isOn: $newNights)
                Toggle("Messages", isOn: $messages)
            }
            Section("Admission") {
                LabeledContent("Women", value: "Free")
                LabeledContent("Men", value: "$25")
                LabeledContent("Ages", value: "21–25")
            }
            Section {
                LabeledContent("Version", value: "1.0")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}
