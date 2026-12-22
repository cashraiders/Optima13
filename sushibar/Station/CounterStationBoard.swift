import SwiftUI

struct CounterStationBoard: View {
    @EnvironmentObject private var ledger: NoriLedger
    @EnvironmentObject private var coordinator: CounterCoordinator

    var body: some View {
        let open = ledger.openTickets
        ScrollView {
            VStack(alignment: .leading, spacing: CounterSpace.s0) {
                masthead
                CounterRule().padding(.vertical, CounterSpace.s16)
                HStack {
                    Text(Date.now.formatted(.dateTime.locale(Locale(identifier: "en_US")).weekday(.wide).month(.abbreviated).day()).uppercased())
                        .font(.counterLabel()).tracking(1.15)
                    Spacer()
                    Button { coordinator.stationPath.append(.report) } label: {
                        Label("SHIFT REPORT", systemImage: "chart.bar.xaxis")
                            .foregroundStyle(CounterPalette.teal)
                    }.accessibilityIdentifier("station.report")
                        .font(.counterLabel(9)).tracking(0.9)
                }
                .foregroundStyle(CounterPalette.muted)
                heading
                if let lead = open.first {
                    LeadPrepTicket(ticket: lead, recipe: ledger.plannedBatch(for: lead).card) {
                        coordinator.openTicket(lead.id)
                    }
                } else {
                    EmptyPrepRail { coordinator.composeTicket() }
                }

                stationNumbers(open: open.count)
                    .padding(.top, CounterSpace.s14)
                HStack(alignment: .center) {
                    Text("Ticket rail")
                        .font(.system(.title2, design: .default, weight: .bold)).tracking(-0.7)
                    Spacer()
                    Button { coordinator.openArchive() } label: {
                        HStack(spacing: CounterSpace.s5) { Text("All tickets"); Image(systemName: "arrow.up.right") }
                            .font(.subheadline.weight(.semibold)).foregroundStyle(CounterPalette.orange)
                    }
                    .accessibilityIdentifier("station.archive")
                }
                .padding(.top, CounterSpace.s23).padding(.bottom, CounterSpace.s11)
                if open.count > 1 {
                    VStack(spacing: CounterSpace.s0) {
                        ForEach(Array(open.dropFirst().prefix(4))) { ticket in
                            Button { coordinator.openTicket(ticket.id) } label: {
                                RailTicketRow(ticket: ticket, recipe: ledger.recipe(for: ticket))
                            }
                            .buttonStyle(.plain)
                            CounterRule()
                        }
                    }
                } else {
                    Text(open.isEmpty ? "New orders will appear here." : "The lead ticket is the only order on the rail.")
                        .font(.subheadline).foregroundStyle(CounterPalette.muted)
                        .padding(.vertical, CounterSpace.s8)
                }
                let dates = ledger.pantry.filter { $0.status == .useToday || $0.status == .expired }
                if !dates.isEmpty {
                    BatchWatchSlip(bins: dates) { coordinator.stationPath.append(.batchWatch) }
                        .padding(.top, CounterSpace.s16)
                }
            }
            .padding(.horizontal, CounterMeasure.margin)
            .padding(.top, CounterSpace.s8)
            .padding(.bottom, CounterSpace.s24)
            .frame(maxWidth: 650)
            .frame(maxWidth: .infinity)
        }
        .background { KitchenPaper() }
        .foregroundStyle(CounterPalette.ink)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var masthead: some View {
        HStack(spacing: CounterSpace.s8) {
            NoriSeal(size: 31)
            Text("Nori Counter")
                .font(.system(size: 20, weight: .bold)).tracking(-0.9).fixedSize()
            Spacer(minLength: CounterSpace.s4)
            Button { coordinator.configureStation() } label: {
                HStack(spacing: CounterSpace.s5) {
                    Image(systemName: "storefront")
                    Text(ledger.activeStation.name).lineLimit(1)
                    Image(systemName: "chevron.down").font(.caption2.weight(.bold))
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(CounterPalette.teal)
                .padding(.horizontal, CounterSpace.s10).frame(minHeight: 34)
                .background(CounterPalette.herb, in: Capsule())
            }
            .accessibilityIdentifier("station.locations")
            .buttonStyle(.plain)
        }
    }

    private var heading: some View {
        HStack(alignment: .center, spacing: CounterSpace.s6) {
            Text("Service board")
                .font(.system(size: 39, weight: .bold)).tracking(-2.0)
                .minimumScaleFactor(0.72)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: CounterSpace.s0)
            Button { coordinator.composeTicket() } label: {
                Label("Ticket", systemImage: "plus")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(CounterPalette.surface)
                    .padding(.horizontal, CounterSpace.s13).frame(minHeight: 38)
                    .background(CounterPalette.orange, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("New ticket")
            .accessibilityIdentifier("station.newTicket")
        }
        .padding(.top, CounterSpace.s5).padding(.bottom, CounterSpace.s16)
    }

    private func stationNumbers(open: Int) -> some View {
        HStack(spacing: CounterSpace.s0) {
            metric("On the rail", open, icon: "ticket", tint: CounterPalette.orange) { coordinator.openArchive() }
            Rectangle().fill(CounterPalette.line).frame(width: 1, height: 33)
            metric("Served", ledger.servedCount, icon: "checkmark.seal", tint: CounterPalette.teal) { coordinator.openArchive(served: true) }
            Rectangle().fill(CounterPalette.line).frame(width: 1, height: 33)
            metric("On menu", ledger.menuRecipes.count, icon: "book.closed", tint: CounterPalette.orange) { coordinator.switchDesk(.menu) }
        }
        .padding(.vertical, CounterSpace.s12)
        .background(CounterPalette.surface, in: RoundedRectangle(cornerRadius: CounterRadius.r12))
        .overlay { RoundedRectangle(cornerRadius: CounterRadius.r12).strokeBorder(CounterPalette.line) }
    }

    private func metric(_ title: String, _ amount: Int, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: CounterSpace.s2) {
                HStack(spacing: CounterSpace.s5) {
                    Image(systemName: icon).font(.system(size: 13, weight: .medium)).foregroundStyle(tint)
                    Text(amount.formatted()).font(.system(size: 20, weight: .bold, design: .monospaced)).monospacedDigit()
                }
                Text(title).font(.caption).foregroundStyle(CounterPalette.muted)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(amount)")
        .accessibilityIdentifier("station.metric." + title)
    }
}

/// The lead order presents the scaled batch, including multi-roll piece counts.
private struct LeadPrepTicket: View {
    let ticket: CounterTicket
    let recipe: RollCard
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: CounterSpace.s0) {
                HStack {
                    Label(ticket.stage == .queued ? "UP NEXT" : ticket.stage.title.uppercased(), systemImage: "circle.fill")
                        .foregroundStyle(CounterPalette.orange)
                    Spacer()
                    Text("TICKET  /  \(String(format: "%03ld", ticket.number))")
                        .foregroundStyle(CounterPalette.muted)
                }
                .font(.counterLabel(11)).tracking(1.0)
                .padding(.horizontal, CounterSpace.s17)
                .padding(.top, CounterSpace.s16)
                HStack(spacing: CounterSpace.s0) {
                    VStack(alignment: .leading, spacing: CounterSpace.s9) {
                        Text(recipe.title)
                            .font(.system(size: 33, weight: .bold)).tracking(-1.3)
                            .lineLimit(4).minimumScaleFactor(0.62)
                            .multilineTextAlignment(.leading)
                        Text(recipe.category.uppercased())
                            .font(.counterLabel(10)).tracking(1.3).foregroundStyle(CounterPalette.teal)
                        HStack(spacing: CounterSpace.s7) {
                            Text("\(recipe.pieces) pcs")
                            Image(systemName: "clock")
                            Text("\(recipe.minutes) min")
                        }
                        .font(.counterLabel(11))
                        .lineLimit(1).minimumScaleFactor(0.75)
                        .foregroundStyle(CounterPalette.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    CounterPlatePrint(kind: recipe.artKey)
                        .frame(maxWidth: .infinity).aspectRatio(1, contentMode: .fit)
                }
                .padding(.leading, CounterSpace.s17).padding(.trailing, CounterSpace.s10)
                .padding(.vertical, CounterSpace.s6)
                CounterRule(dashed: true)
                HStack(spacing: CounterSpace.s8) {
                    Image(systemName: "person.crop.circle")
                    Text(ticket.label).lineLimit(1)
                    Spacer(minLength: CounterSpace.s4)
                    Text("Open ticket").fontWeight(.semibold).foregroundStyle(CounterPalette.orange)
                    Image(systemName: "arrow.right").foregroundStyle(CounterPalette.orange)
                }
                .font(.subheadline)
                .padding(.horizontal, CounterSpace.s17).padding(.vertical, CounterSpace.s13)
            }
            .background(LinearGradient(colors: [CounterPalette.raised, CounterPalette.surface],
                                       startPoint: .topTrailing, endPoint: .bottomLeading))
            .clipShape(RoundedRectangle(cornerRadius: CounterMeasure.radius))
            .overlay { RoundedRectangle(cornerRadius: CounterMeasure.radius).strokeBorder(CounterPalette.line) }
            .floatingTicketShadow()
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open ticket \(ticket.number), \(recipe.title), \(ticket.label)")
        .accessibilityIdentifier("station.leadTicket")
    }
}

struct RailTicketRow: View {
    let ticket: CounterTicket
    let recipe: RollCard

    var body: some View {
        HStack(spacing: CounterSpace.s11) {
            RollArtwork(kind: recipe.artKey)
                .frame(width: 55, height: 55)
                .background(CounterPalette.plate, in: Circle())
            VStack(alignment: .leading, spacing: CounterSpace.s3) {
                Text("#\(String(ticket.number))  /  \(ticket.label.uppercased())")
                    .font(.counterLabel(9)).tracking(0.6).foregroundStyle(CounterPalette.muted)
                Text(recipe.title)
                    .font(.system(.headline, design: .default, weight: .semibold))
                    .tracking(-0.45).foregroundStyle(CounterPalette.ink)
                Text("\(ticket.quantity) \(ticket.quantity == 1 ? "roll" : "rolls") · \(ticket.stage.title)")
                    .font(.caption).foregroundStyle(CounterPalette.orange)
            }
            Spacer(minLength: CounterSpace.s0)
            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(CounterPalette.muted)
        }
        .contentShape(Rectangle())
        .padding(.vertical, CounterSpace.s9)
        .accessibilityElement(children: .combine)
    }
}

private struct BatchWatchSlip: View {
    let bins: [CounterBin]
    let action: () -> Void

    var body: some View {
        let late = bins.filter { $0.status == .expired }.count
        Button(action: action) {
            HStack(spacing: CounterSpace.s12) {
                Image(systemName: "calendar.badge.clock").font(.title3)
                    .frame(width: 38, height: 38)
                    .overlay { Circle().strokeBorder(CounterPalette.teal.opacity(0.35)) }
                VStack(alignment: .leading, spacing: CounterSpace.s4) {
                    Text("BATCH WATCH").font(.counterLabel(9)).tracking(1.0)
                    Text(late > 0 ? "\(late) past-date \(late == 1 ? "batch" : "batches")" : "\(bins.count) \(bins.count == 1 ? "bin" : "bins") due today")
                        .font(.subheadline.weight(.semibold))
                    Text(bins.prefix(3).map(\.name).joined(separator: " · "))
                        .font(.caption).lineLimit(2)
                }
                Spacer()
                Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold))
            }
            .padding(CounterSpace.s13).frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(CounterPalette.teal)
            .background(CounterPalette.herb, in: RoundedRectangle(cornerRadius: CounterRadius.r12))
        }.buttonStyle(.plain)
        .accessibilityIdentifier("station.batchWatch")
    }
}

private struct EmptyPrepRail: View {
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: CounterSpace.s9) {
            Image(systemName: "checkmark.seal").font(.title2)
            Text("A clear rail").font(.title.weight(.bold))
            Text("Write the next order when it reaches the counter.").font(.subheadline)
            Button("Write a ticket", action: action).buttonStyle(.borderedProminent).tint(CounterPalette.orange).foregroundStyle(CounterPalette.paper)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(CounterSpace.s18)
        .background(CounterPalette.herb, in: RoundedRectangle(cornerRadius: CounterMeasure.radius))
    }
}

struct CounterArchiveScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @EnvironmentObject private var coordinator: CounterCoordinator
    @State var showingServed = false
    @State private var history: [CounterTicket]?

    var body: some View {
        let tickets = showingServed ? (history ?? []) : ledger.openTickets
        ScrollView {
            LazyVStack(alignment: .leading, spacing: CounterSpace.s0) {
                Picker("Ticket status", selection: $showingServed) {
                    Text("Open (\(ledger.openTickets.count))").tag(false)
                    Text("Served (\(ledger.servedCount))").tag(true)
                }
                .pickerStyle(.segmented).padding(.bottom, CounterSpace.s14)
                if showingServed && history == nil {
                    ProgressView("Opening service history…")
                } else if tickets.isEmpty {
                    ContentUnavailableView(showingServed ? "No served tickets" : "No open tickets",
                        systemImage: showingServed ? "checkmark.seal" : "ticket",
                        description: Text(showingServed ? "Completed orders from this station appear here." : "Add a ticket from the service board."))
                }
                ForEach(tickets) { ticket in
                    Button { coordinator.openTicket(ticket.id) } label: {
                        RailTicketRow(ticket: ticket, recipe: ledger.recipe(for: ticket))
                    }.buttonStyle(.plain)
                    CounterRule()
                }
            }.padding(CounterSpace.s20)
        }
        .background { KitchenPaper() }
        .navigationTitle("Ticket rail")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: showingServed ? ledger.revision : nil) {
            history = nil
            guard showingServed else { return }
            let refreshed = await ledger.serviceHistory()
            if !Task.isCancelled { history = refreshed }
        }
    }
}
