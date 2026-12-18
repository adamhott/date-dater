import SwiftUI

struct EventsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    neighborhoodRow
                    ForEach(model.visibleEvents) { event in
                        NavigationLink(value: event) {
                            EventCard(event: event, reserved: model.ticket(for: event) != nil)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .background(Theme.canvas)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: NightEvent.self) { event in
                EventDetailView(event: event)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("vesper")
                    .font(.system(size: 34, weight: .medium, design: .serif))
                    .foregroundStyle(Theme.ink)
                Text("Chicago nights · ages 21–25")
                    .font(.subheadline)
                    .foregroundStyle(Theme.mist)
                Text("Women complimentary. Men $25.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.top, 4)
            }
            Spacer(minLength: 8)
            NavigationLink {
                VenueHubView()
            } label: {
                Text("Venue Hub")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
    }

    private var neighborhoodRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("All", selected: model.neighborhood == nil) {
                    model.neighborhood = nil
                }
                ForEach(model.neighborhoods, id: \.self) { name in
                    chip(name, selected: model.neighborhood == name) {
                        model.neighborhood = name
                    }
                }
            }
        }
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(selected ? Theme.violet : Theme.paper, in: Capsule())
                .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct EventCard: View {
    let event: NightEvent
    var reserved: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: event.symbol)
                    .font(.system(size: 110, weight: .ultraLight))
                    .foregroundStyle(.white.opacity(0.22))
                    .padding(16)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .frame(height: 120)

            VStack(alignment: .leading, spacing: 10) {
                Text(event.shortDate.uppercased())
                    .font(.caption.weight(.bold))
                    .tracking(0.8)
                Text(event.title)
                    .font(.system(size: 30, weight: .medium, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                Text(event.venue)
                    .font(.headline)
                Text("\(event.neighborhood) · \(event.timeLine)")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.78))
                HStack(spacing: 8) {
                    pricePill("Women", "Free")
                    pricePill("Men", "$25")
                    Spacer(minLength: 4)
                    if reserved {
                        Text("Going")
                            .font(.caption.weight(.bold))
                    } else {
                        Text("\(event.going) going")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.78))
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.eventGradient)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private func pricePill(_ who: String, _ price: String) -> some View {
        HStack(spacing: 4) {
            Text(who)
            Text(price)
                .fontWeight(.bold)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.black)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Theme.gold, in: Capsule())
    }
}

struct VenueHubView: View {
    @State private var venueName = ""
    @State private var ownerName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var neighborhood = ""
    @State private var submitted = false

    private var canSubmit: Bool {
        !venueName.trimmingCharacters(in: .whitespaces).isEmpty
            && !ownerName.trimmingCharacters(in: .whitespaces).isEmpty
            && email.contains("@")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("Host the room. We bring the night.")
                    .font(Theme.serif(.title2))
                    .foregroundStyle(Theme.ink)

                Text("Vesper fills a venue with people who already decided to go out. Guests are 21–25, they reserve ahead of time, and they arrive for a seated supper, a roof, a gallery, or a dance floor — not a drop-in crowd. Women are complimentary, so the room stays balanced. Men pay $25, so the night has a door. You keep the bar, the kitchen, and the room. We handle the guest list, the dress code, and the reason they got dressed.")
                    .font(.body)
                    .foregroundStyle(Theme.mist)
                    .fixedSize(horizontal: false, vertical: true)

                if submitted {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Request received")
                            .font(.headline)
                            .foregroundStyle(.black)
                        Text("We’ll write \(ownerName) at \(email) about dates for \(venueName).")
                            .font(.subheadline)
                            .foregroundStyle(.black.opacity(0.75))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.gold, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("For venue owners")
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        field("Venue name", text: $venueName)
                        field("Your name", text: $ownerName)
                        field("Email", text: $email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                        field("Phone", text: $phone)
                            .keyboardType(.phonePad)
                        field("Neighborhood", text: $neighborhood)
                        Button {
                            submitted = true
                        } label: {
                            Text("Submit")
                                .font(.headline)
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Theme.gold, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(!canSubmit)
                        .opacity(canSubmit ? 1 : 0.45)
                    }
                }
            }
            .padding(20)
        }
        .background(Theme.canvas)
        .navigationTitle("Venue Hub")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .textFieldStyle(.plain)
            .foregroundStyle(Theme.ink)
            .padding(14)
            .background(Theme.paper, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }
}

struct EventDetailView: View {
    @Environment(AppModel.self) private var model
    let event: NightEvent
    @State private var showReserve = false
    @State private var threadID: UUID?

    private var ticket: Ticket? { model.ticket(for: event) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                hero
                VStack(alignment: .leading, spacing: 6) {
                    Text(event.venue)
                        .font(.headline)
                    Text(event.address)
                        .foregroundStyle(Theme.mist)
                    Text(event.dateLine)
                        .padding(.top, 6)
                    Text(event.timeLine)
                        .foregroundStyle(Theme.mist)
                }
                .foregroundStyle(Theme.ink)

                HStack(spacing: 8) {
                    fact("Women", "Free")
                    fact("Men", "$25")
                    fact("Ages", "21–25")
                }

                Text(event.summary)
                    .font(Theme.serif(.title3))
                    .foregroundStyle(Theme.ink)

                VStack(alignment: .leading, spacing: 8) {
                    detailRow("Dress", event.dressCode)
                    detailRow("Last entry", event.lastEntry)
                    detailRow("Room", "\(event.going) going · \(event.capacity) seats")
                    ForEach(event.notes, id: \.self) { note in
                        Text(note)
                            .font(.subheadline)
                            .foregroundStyle(Theme.mist)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.paper, in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                Text("In the room")
                    .font(.headline)
                ForEach(event.guests) { guest in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(LinearGradient(colors: [guest.wash.top, guest.wash.bottom], startPoint: .top, endPoint: .bottom))
                            .frame(width: 44, height: 44)
                            .overlay {
                                Text(guest.initials)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                            }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(guest.name), \(guest.age)")
                                .font(.subheadline.weight(.semibold))
                            Text(guest.neighborhood)
                                .font(.caption)
                                .foregroundStyle(Theme.mist)
                        }
                        Spacer()
                        Button("Hello") {
                            threadID = model.thread(with: guest)
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Theme.canvas, in: Capsule())
                    }
                }

                if let ticket {
                    NavigationLink {
                        TicketPassView(ticket: ticket)
                    } label: {
                        Label("Your \(ticket.priceLabel.lowercased()) ticket", systemImage: "ticket")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button {
                        showReserve = true
                    } label: {
                        Text(model.profile.gender == .woman ? "Reserve · Free" : "Reserve · $25")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(18)
        }
        .background(Theme.canvas)
        .navigationTitle(event.neighborhood)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showReserve) {
            ReserveSheet(event: event)
        }
        .navigationDestination(item: $threadID) { id in
            ChatView(conversationID: id)
        }
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            Theme.eventGradient
            Image(systemName: event.symbol)
                .font(.system(size: 120, weight: .ultraLight))
                .foregroundStyle(.white.opacity(0.25))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding()
            Text(event.title)
                .font(.system(size: 34, weight: .medium, design: .serif))
                .foregroundStyle(.white)
                .padding(20)
        }
        .frame(height: 240)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func fact(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.black.opacity(0.62))
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.black)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.gold, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(width: 84, alignment: .leading)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
        }
    }
}

struct ReserveSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let event: NightEvent

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text(event.title)
                    .font(Theme.serif(.title2))
                Text("\(event.venue) · \(event.shortDate)")
                    .foregroundStyle(Theme.mist)

                Text("Ticket pricing follows the name on the door.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.mist)

                HStack(spacing: 10) {
                    genderButton(.woman, subtitle: "Free")
                    genderButton(.man, subtitle: "$25")
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(model.profile.name)
                        .font(.headline)
                    Text("Age \(model.profile.age) · \(model.profile.neighborhood)")
                        .foregroundStyle(Theme.mist)
                    Text(model.profile.ticketPrice == 0 ? "No charge. Show the pass and your ID." : "Due tonight: $25. The pass is ready after you confirm.")
                        .font(.subheadline)
                        .padding(.top, 4)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.canvas, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                Spacer()

                Button {
                    model.reserve(event)
                    dismiss()
                } label: {
                    Text(model.profile.gender == .woman ? "Confirm free ticket" : "Confirm $25 ticket")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(20)
            .background(Theme.paper)
            .navigationTitle("Your ticket")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func genderButton(_ gender: GuestGender, subtitle: String) -> some View {
        let selected = model.profile.gender == gender
        return Button {
            model.profile.gender = gender
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(gender.title)
                    .font(.headline)
                Text(subtitle)
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(selected ? .white : Theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(selected ? Theme.violet : Theme.canvas, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? Color.clear : Theme.line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
