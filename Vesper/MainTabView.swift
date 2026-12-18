import SwiftUI

struct MainTabView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        TabView {
            EventsView()
                .tabItem {
                    Label("Nights", systemImage: "moon.stars")
                }

            TicketsView()
                .tabItem {
                    Label("Tickets", systemImage: "ticket")
                }

            InboxView()
                .tabItem {
                    Label("Inbox", systemImage: "bubble.left.and.bubble.right")
                }
                .badge(model.unreadCount)

            ProfileView()
                .tabItem {
                    Label("You", systemImage: "person.crop.circle")
                }
        }
    }
}
