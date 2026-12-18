import SwiftUI

enum Theme {
    static let canvas = Color(red: 0.969, green: 0.941, blue: 0.910)
    static let ink = Color(red: 0.145, green: 0.106, blue: 0.125)
    static let terracotta = Color(red: 0.831, green: 0.396, blue: 0.290)
    static let sage = Color(red: 0.322, green: 0.455, blue: 0.384)
    static let paper = Color(red: 1.0, green: 0.988, blue: 0.973)
    static let mist = Color(red: 0.478, green: 0.420, blue: 0.400)
    static let line = Color(red: 0.145, green: 0.106, blue: 0.125).opacity(0.08)
    static let gold = Color(red: 0.62, green: 0.47, blue: 0.27)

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
