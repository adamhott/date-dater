import SwiftUI

enum GuestGender: String, CaseIterable, Identifiable, Hashable {
    case woman
    case man

    var id: String { rawValue }

    var title: String {
        switch self {
        case .woman: "Woman"
        case .man: "Man"
        }
    }
}

enum Pricing {
    static let menTicket = 25

    static func amount(for gender: GuestGender) -> Int {
        gender == .woman ? 0 : menTicket
    }

    static func label(for gender: GuestGender) -> String {
        amount(for: gender) == 0 ? "Free" : "$\(menTicket)"
    }
}

struct Wash: Hashable {
    var top: Color
    var bottom: Color

    static func pair(_ a: (Double, Double, Double), _ b: (Double, Double, Double)) -> Wash {
        Wash(
            top: Color(red: a.0, green: a.1, blue: a.2),
            bottom: Color(red: b.0, green: b.1, blue: b.2)
        )
    }
}

struct Person: Identifiable, Hashable {
    let id: UUID
    let name: String
    let age: Int
    let neighborhood: String
    let wash: Wash

    var initials: String {
        let parts = name.split(separator: " ")
        return String(parts.prefix(2).compactMap(\.first))
    }
}

struct UserProfile: Equatable {
    var name: String
    var age: Int
    var neighborhood: String
    var gender: GuestGender
    var bio: String

    var initials: String {
        let parts = name.split(separator: " ")
        return String(parts.prefix(2).compactMap(\.first))
    }

    var ticketPrice: Int { Pricing.amount(for: gender) }
}

struct NightEvent: Identifiable, Hashable {
    let id: UUID
    let title: String
    let venue: String
    let address: String
    let neighborhood: String
    let starts: Date
    let ends: Date
    let dressCode: String
    let summary: String
    let notes: [String]
    let capacity: Int
    let going: Int
    let lastEntry: String
    let symbol: String
    let wash: Wash
    let guests: [Person]

    var dateLine: String { ChicagoClock.longDay.string(from: starts) }
    var shortDate: String { ChicagoClock.shortDay.string(from: starts) }
    var timeLine: String {
        "\(ChicagoClock.time.string(from: starts)) – \(ChicagoClock.time.string(from: ends))"
    }
}

enum ChicagoClock {
    static let shortDay = make("EEE, MMM d")
    static let longDay = make("EEEE, MMMM d, yyyy")
    static let time = make("h:mm a")

    private static func make(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.timeZone = TimeZone(identifier: "America/Chicago")
        formatter.dateFormat = format
        return formatter
    }
}

struct Ticket: Identifiable, Hashable {
    let id: UUID
    let event: NightEvent
    let holderName: String
    let gender: GuestGender
    let amount: Int
    let code: String

    var priceLabel: String {
        amount == 0 ? "Complimentary" : "$\(amount)"
    }
}

struct ChatMessage: Identifiable, Hashable {
    let id: UUID
    let text: String
    let fromYou: Bool
    let sentAt: Date
}

struct Conversation: Identifiable, Hashable {
    let id: UUID
    let person: Person
    var messages: [ChatMessage]
    var unread: Int

    var preview: String { messages.last?.text ?? "Say hello" }
}

@MainActor
@Observable
final class AppModel {
    var events: [NightEvent]
    var tickets: [Ticket] = []
    var conversations: [Conversation]
    var profile: UserProfile
    var neighborhood: String?

    init() {
        events = SampleData.events
        profile = SampleData.you
        conversations = SampleData.conversations
    }

    var neighborhoods: [String] {
        Array(Set(events.map(\.neighborhood))).sorted()
    }

    var visibleEvents: [NightEvent] {
        events
            .filter { neighborhood == nil || $0.neighborhood == neighborhood }
            .sorted { $0.starts < $1.starts }
    }

    var unreadCount: Int {
        conversations.reduce(0) { $0 + $1.unread }
    }

    func ticket(for event: NightEvent) -> Ticket? {
        tickets.first { $0.event.id == event.id }
    }

    func reserve(_ event: NightEvent) {
        guard ticket(for: event) == nil else { return }
        let amount = Pricing.amount(for: profile.gender)
        let suffix = String(event.id.uuidString.prefix(4)).uppercased()
        tickets.insert(
            Ticket(
                id: UUID(),
                event: event,
                holderName: profile.name,
                gender: profile.gender,
                amount: amount,
                code: "VSP-\(suffix)"
            ),
            at: 0
        )
    }

    func reply(_ text: String, in conversationID: UUID) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = conversations.firstIndex(where: { $0.id == conversationID })
        else { return }
        conversations[index].messages.append(
            ChatMessage(id: UUID(), text: trimmed, fromYou: true, sentAt: .now)
        )
        conversations[index].unread = 0
    }

    func markRead(_ conversationID: UUID) {
        guard let index = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        conversations[index].unread = 0
    }

    @discardableResult
    func thread(with person: Person) -> UUID {
        if let existing = conversations.first(where: { $0.person.id == person.id }) {
            return existing.id
        }
        let created = Conversation(id: UUID(), person: person, messages: [], unread: 0)
        conversations.insert(created, at: 0)
        return created.id
    }
}

enum SampleData {
    static let you = UserProfile(
        name: "Avery Cole",
        age: 23,
        neighborhood: "Gold Coast",
        gender: .woman,
        bio: "In the city for work and out most Thursdays. I stay for the second song."
    )

    static let events: [NightEvent] = [
        NightEvent(
            id: UUID(),
            title: "Roof at the Marlowe",
            venue: "The Marlowe Hotel",
            address: "350 W Hubbard St, Chicago",
            neighborhood: "River North",
            starts: chicago(2026, 12, 19, 20, 0),
            ends: chicago(2026, 12, 19, 23, 30),
            dressCode: "Cocktail. Jackets preferred.",
            summary: "A heated roof, the skyline, and a glass of champagne when you walk in. Everyone here came to meet someone.",
            notes: [
                "Ages 21–25. Physical ID at the door.",
                "No entry after 10:00 PM.",
                "About ninety guests. Come alone or with one friend."
            ],
            capacity: 90,
            going: 64,
            lastEntry: "10:00 PM",
            symbol: "building.2",
            wash: .pair((0.16, 0.14, 0.22), (0.55, 0.32, 0.28)),
            guests: [
                person("Lena Ortiz", 24, "Old Town", (0.42, 0.24, 0.36), (0.86, 0.55, 0.48)),
                person("Miles Chen", 25, "West Loop", (0.18, 0.24, 0.38), (0.45, 0.55, 0.62)),
                person("Sloane Adler", 22, "Lincoln Park", (0.36, 0.22, 0.28), (0.83, 0.62, 0.48))
            ]
        ),
        NightEvent(
            id: UUID(),
            title: "Supper in the Private Room",
            venue: "Citrine",
            address: "108 E Oak St, Chicago",
            neighborhood: "Gold Coast",
            starts: chicago(2027, 1, 8, 19, 30),
            ends: chicago(2027, 1, 8, 23, 0),
            dressCode: "Cocktail attire.",
            summary: "Forty seats. A four-course menu. You are placed beside someone, not left to circle a bar.",
            notes: [
                "Ages 21–25. Physical ID at the door.",
                "Seated at 8:00 PM. Late arrivals are not seated.",
                "Wine is poured. The meal is included."
            ],
            capacity: 40,
            going: 31,
            lastEntry: "7:50 PM",
            symbol: "fork.knife",
            wash: .pair((0.28, 0.16, 0.18), (0.72, 0.40, 0.30)),
            guests: [
                person("Jonah Adeyemi", 25, "West Loop", (0.36, 0.27, 0.42), (0.83, 0.45, 0.34)),
                person("Priya Raman", 23, "Streeterville", (0.20, 0.38, 0.40), (0.93, 0.72, 0.46)),
                person("Clara Voss", 24, "Gold Coast", (0.45, 0.28, 0.32), (0.90, 0.70, 0.55))
            ]
        ),
        NightEvent(
            id: UUID(),
            title: "After Hours at Lang",
            venue: "Lang Gallery",
            address: "845 W Randolph St, Chicago",
            neighborhood: "West Loop",
            starts: chicago(2027, 1, 16, 20, 0),
            ends: chicago(2027, 1, 16, 23, 30),
            dressCode: "Tailored. No athletic wear.",
            summary: "The gallery closes to the public at six. At eight the lights drop, the bar opens, and a DJ plays records.",
            notes: [
                "Ages 21–25. Physical ID at the door.",
                "No entry after 9:30 PM.",
                "One room, one bar. Phones down by the coat check."
            ],
            capacity: 70,
            going: 48,
            lastEntry: "9:30 PM",
            symbol: "paintpalette",
            wash: .pair((0.12, 0.16, 0.20), (0.40, 0.32, 0.28)),
            guests: [
                person("June Park", 22, "Lincoln Park", (0.55, 0.28, 0.34), (0.93, 0.62, 0.48)),
                person("Samir Haddad", 24, "River North", (0.27, 0.22, 0.20), (0.62, 0.40, 0.28)),
                person("Noor Alavi", 23, "Old Town", (0.24, 0.40, 0.32), (0.78, 0.78, 0.48))
            ]
        ),
        NightEvent(
            id: UUID(),
            title: "The Raw Bar",
            venue: "Sable & Brine",
            address: "401 E North Water St, Chicago",
            neighborhood: "Streeterville",
            starts: chicago(2027, 1, 22, 20, 30),
            ends: chicago(2027, 1, 22, 23, 30),
            dressCode: "Cocktail. Dark colors.",
            summary: "Champagne and a raw bar from half past eight. Standing room, low light, and no name tags.",
            notes: [
                "Ages 21–25. Physical ID at the door.",
                "No entry after 10:00 PM.",
                "Oysters are passed. The bar is open all night."
            ],
            capacity: 80,
            going: 55,
            lastEntry: "10:00 PM",
            symbol: "water.waves",
            wash: .pair((0.10, 0.20, 0.28), (0.45, 0.55, 0.52)),
            guests: [
                person("Elias Navarro", 25, "Gold Coast", (0.18, 0.24, 0.38), (0.45, 0.55, 0.62)),
                person("Amelia Cho", 21, "Streeterville", (0.32, 0.22, 0.36), (0.75, 0.55, 0.58)),
                person("Theo Marchetti", 24, "River North", (0.22, 0.18, 0.16), (0.55, 0.38, 0.30))
            ]
        ),
        NightEvent(
            id: UUID(),
            title: "Trio at The Violet",
            venue: "The Violet Room",
            address: "1544 N Wells St, Chicago",
            neighborhood: "Old Town",
            starts: chicago(2027, 2, 5, 20, 0),
            ends: chicago(2027, 2, 5, 23, 0),
            dressCode: "Jacket or a good coat.",
            summary: "A jazz trio, leather banquettes, and a room small enough that you will actually talk.",
            notes: [
                "Ages 21–25. Physical ID at the door.",
                "Set starts at 8:30. Arrive before it does.",
                "Negronis are the house pour."
            ],
            capacity: 50,
            going: 37,
            lastEntry: "8:40 PM",
            symbol: "music.note",
            wash: .pair((0.22, 0.12, 0.28), (0.62, 0.28, 0.40)),
            guests: [
                person("Chris Bell", 23, "Lincoln Park", (0.22, 0.32, 0.36), (0.55, 0.66, 0.58)),
                person("Helena Ruiz", 24, "Old Town", (0.40, 0.18, 0.24), (0.80, 0.45, 0.40)),
                person("Isaac Feldman", 25, "Gold Coast", (0.16, 0.20, 0.28), (0.40, 0.48, 0.55))
            ]
        ),
        NightEvent(
            id: UUID(),
            title: "Second Song",
            venue: "The Belden Ballroom",
            address: "2300 N Lincoln Park West, Chicago",
            neighborhood: "Lincoln Park",
            starts: chicago(2027, 2, 13, 21, 0),
            ends: chicago(2027, 2, 14, 0, 30),
            dressCode: "Black. Tailored, not a costume.",
            summary: "Doors at nine. Dancing at ten. Wear black and leave the icebreakers at the coat check.",
            notes: [
                "Ages 21–25. Physical ID at the door.",
                "No entry after 11:00 PM.",
                "A live band, then a DJ. The floor is the point."
            ],
            capacity: 120,
            going: 88,
            lastEntry: "11:00 PM",
            symbol: "music.quarternote.3",
            wash: .pair((0.08, 0.08, 0.10), (0.45, 0.18, 0.22)),
            guests: [
                person("Margot Ellis", 23, "Lincoln Park", (0.30, 0.14, 0.18), (0.70, 0.32, 0.34)),
                person("Andre Blake", 25, "West Loop", (0.14, 0.16, 0.22), (0.35, 0.40, 0.48)),
                person("Camille Nguyen", 22, "Gold Coast", (0.48, 0.30, 0.28), (0.90, 0.68, 0.50))
            ]
        )
    ]

    static let conversations: [Conversation] = {
        let hour: TimeInterval = 3600
        return [
            Conversation(
                id: UUID(),
                person: person("Lena Ortiz", 24, "Old Town", (0.42, 0.24, 0.36), (0.86, 0.55, 0.48)),
                messages: [
                    ChatMessage(id: UUID(), text: "The roof was the right call. You disappeared before the second song.", fromYou: false, sentAt: .now.addingTimeInterval(-5 * hour)),
                    ChatMessage(id: UUID(), text: "I was on the east side of the terrace. Same table next time.", fromYou: true, sentAt: .now.addingTimeInterval(-4 * hour)),
                    ChatMessage(id: UUID(), text: "Citrine in January, then. I’ll get there before they seat us.", fromYou: false, sentAt: .now.addingTimeInterval(-2 * hour))
                ],
                unread: 1
            ),
            Conversation(
                id: UUID(),
                person: person("Chris Bell", 23, "Lincoln Park", (0.22, 0.32, 0.36), (0.55, 0.66, 0.58)),
                messages: [
                    ChatMessage(id: UUID(), text: "Are you going to the Violet Room, or only the ballroom?", fromYou: false, sentAt: .now.addingTimeInterval(-26 * hour)),
                    ChatMessage(id: UUID(), text: "Both, if the supper doesn’t run long.", fromYou: true, sentAt: .now.addingTimeInterval(-25 * hour))
                ],
                unread: 0
            )
        ]
    }()

    private static func person(
        _ name: String,
        _ age: Int,
        _ neighborhood: String,
        _ top: (Double, Double, Double),
        _ bottom: (Double, Double, Double)
    ) -> Person {
        Person(
            id: UUID(),
            name: name,
            age: age,
            neighborhood: neighborhood,
            wash: .pair(top, bottom)
        )
    }

    private static func chicago(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Chicago") ?? .current
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)) ?? .now
    }
}
