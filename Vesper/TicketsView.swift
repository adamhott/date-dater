import SwiftUI

struct TicketsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            Group {
                if model.tickets.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "ticket")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(Theme.sage)
                        Text("No tickets yet")
                            .font(Theme.serif(.title2))
                        Text("Women reserve free. Men reserve at $25. Your pass shows up here.")
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Theme.mist)
                            .padding(.horizontal, 32)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(model.tickets) { ticket in
                        NavigationLink {
                            TicketPassView(ticket: ticket)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(ticket.event.shortDate.uppercased())
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Theme.terracotta)
                                Text(ticket.event.title)
                                    .font(.headline)
                                    .foregroundStyle(Theme.ink)
                                Text("\(ticket.event.venue) · \(ticket.priceLabel)")
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.mist)
                            }
                            .padding(.vertical, 6)
                        }
                        .listRowBackground(Theme.paper)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Theme.canvas)
            .navigationTitle("Tickets")
        }
    }
}

struct TicketPassView: View {
    let ticket: Ticket

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(
                        colors: [ticket.event.wash.top, ticket.event.wash.bottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    VStack(alignment: .leading, spacing: 6) {
                        Text("VESPER")
                            .font(.caption.weight(.bold))
                            .tracking(1.4)
                        Text(ticket.event.title)
                            .font(.system(size: 32, weight: .medium, design: .serif))
                        Text(ticket.event.venue)
                            .font(.subheadline)
                    }
                    .foregroundStyle(.white)
                    .padding(22)
                }
                .frame(height: 210)

                VStack(alignment: .leading, spacing: 14) {
                    row("Guest", ticket.holderName)
                    row("When", "\(ticket.event.dateLine)\n\(ticket.event.timeLine)")
                    row("Where", "\(ticket.event.venue)\n\(ticket.event.address)")
                    row("Admission", ticket.priceLabel)
                    row("Dress", ticket.event.dressCode)
                    Text(ticket.code)
                        .font(.system(.title2, design: .monospaced).weight(.medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.canvas, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    Text("Show this pass and a physical ID. Ages 21–25. No entry after \(ticket.event.lastEntry).")
                        .font(.footnote)
                        .foregroundStyle(Theme.mist)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.paper)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Theme.line, lineWidth: 1))
            .padding(18)
        }
        .background(Theme.canvas)
        .navigationTitle("Pass")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .tracking(0.6)
                .foregroundStyle(Theme.mist)
            Text(value)
                .font(.body)
                .foregroundStyle(Theme.ink)
        }
    }
}
