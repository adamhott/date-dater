import SwiftUI

struct InboxView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            Group {
                if model.conversations.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "bubble.left")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(Theme.sage)
                        Text("Inbox is quiet")
                            .font(Theme.serif(.title2))
                        Text("Say hello to someone on a guest list and the thread shows up here.")
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Theme.mist)
                            .padding(.horizontal, 32)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(model.conversations) { conversation in
                        NavigationLink(value: conversation.id) {
                            row(conversation)
                        }
                        .listRowBackground(Theme.paper)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Theme.canvas)
            .navigationTitle("Inbox")
            .navigationDestination(for: UUID.self) { id in
                ChatView(conversationID: id)
            }
        }
    }

    private func row(_ conversation: Conversation) -> some View {
        HStack(spacing: 14) {
            Portrait(person: conversation.person)
                .frame(width: 58, height: 58)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(conversation.person.name)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    if conversation.unread > 0 {
                        Text("\(conversation.unread)")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Theme.terracotta, in: Capsule())
                    }
                }
                Text(conversation.preview)
                    .font(.subheadline)
                    .foregroundStyle(Theme.mist)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ChatView: View {
    @Environment(AppModel.self) private var model
    let conversationID: UUID
    @State private var draft = ""

    private var conversation: Conversation? {
        model.conversations.first { $0.id == conversationID }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        if let conversation {
                            ForEach(conversation.messages) { message in
                                bubble(message)
                                    .id(message.id)
                            }
                        }
                    }
                    .padding(16)
                }
                .onAppear {
                    model.markRead(conversationID)
                    if let last = conversation?.messages.last?.id {
                        proxy.scrollTo(last, anchor: .bottom)
                    }
                }
                .onChange(of: conversation?.messages.count) { _, _ in
                    if let last = conversation?.messages.last?.id {
                        withAnimation { proxy.scrollTo(last, anchor: .bottom) }
                    }
                }
            }

            HStack(spacing: 10) {
                TextField("Message", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Theme.paper, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                Button {
                    model.reply(draft, in: conversationID)
                    draft = ""
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Theme.terracotta, in: Circle())
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Theme.canvas)
        }
        .background(Theme.canvas)
        .navigationTitle(conversation?.person.name ?? "Chat")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func bubble(_ message: ChatMessage) -> some View {
        HStack {
            if message.fromYou { Spacer(minLength: 48) }
            Text(message.text)
                .font(.body)
                .foregroundStyle(message.fromYou ? .white : Theme.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    message.fromYou ? Theme.terracotta : Theme.paper,
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
            if !message.fromYou { Spacer(minLength: 48) }
        }
    }
}
