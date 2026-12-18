import SwiftUI

enum Theme {
    static let canvas = Color.black
    static let ink = Color.white
    static let terracotta = Color(red: 0.831, green: 0.396, blue: 0.290)
    static let sage = Color(red: 0.55, green: 0.85, blue: 0.68)
    static let paper = Color(white: 0.08)
    static let mist = Color.white.opacity(0.68)
    static let line = Color.white.opacity(0.16)
    static let gold = Color(red: 245.0 / 255, green: 197.0 / 255, blue: 24.0 / 255)
    static let violet = Color(red: 169.0 / 255, green: 2.0 / 255, blue: 240.0 / 255)
    static let violetFade = Color(red: 106.0 / 255, green: 2.0 / 255, blue: 160.0 / 255)

    static var eventGradient: LinearGradient {
        LinearGradient(colors: [violet, violetFade], startPoint: .top, endPoint: .bottom)
    }

    static func serif(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .serif).weight(weight)
    }
}

struct Portrait: View {
    let person: Person
    var symbol: String = "moon.stars"
    var showsMonogram = true

    var body: some View {
        LinearGradient(
            colors: [person.wash.top, person.wash.bottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            Image(systemName: symbol)
                .font(.system(size: 120, weight: .ultraLight))
                .foregroundStyle(.white.opacity(0.28))
                .offset(x: 70, y: -20)
        }
        .overlay {
            if showsMonogram {
                Text(person.initials)
                    .font(.system(size: 64, weight: .medium, design: .serif))
                    .foregroundStyle(.white)
                    .frame(width: 132, height: 132)
                    .background(.white.opacity(0.16), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.45), lineWidth: 1))
            }
        }
    }
}
