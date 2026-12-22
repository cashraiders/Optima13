import SwiftUI

struct DeskRollThumbnail: View {
    var kind: String
    var size: CGFloat

    var body: some View {
        RollArtwork(kind: kind)
            .frame(width: size, height: size)
            .background(CounterPalette.plate, in: Circle())
            .accessibilityHidden(true)
    }
}

struct RollIngredientsList: View {
    var portions: [RollPortion]

    var body: some View {
        VStack(spacing: CounterSpace.s0) {
            ForEach(portions) { part in
                HStack(alignment: .firstTextBaseline, spacing: CounterSpace.s10) {
                    Text(part.name).font(.body)
                    Spacer(minLength: CounterSpace.s4)
                    Text(part.amount)
                        .font(.system(.subheadline, design: .monospaced))
                        .foregroundStyle(CounterPalette.muted)
                        .multilineTextAlignment(.trailing)
                }
                .padding(.vertical, CounterSpace.s11)
                .accessibilityElement(children: .combine)
                DeskRule()
            }
        }
    }
}

private enum KitchenBookScope: String, CaseIterable {
    case menu = "On menu"
    case library = "Recipe book"
}

struct RecipeDeskScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @State private var scope = KitchenBookScope.menu
    @State private var query = ""
    @State private var composing = false
    @State private var category = "All categories"

    private var categories: [String] {
        Array(Set(ledger.catalog.map(\.category))).sorted()
    }

    private var filteredCards: [RollCard] {
        let source = scope == .menu ? ledger.menuRecipes : ledger.catalog
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return source.filter { card in
            (scope == .menu || category == "All categories" || card.category == category) &&
            (needle.isEmpty || card.title.localizedCaseInsensitiveContains(needle) ||
             card.ingredients.contains { $0.name.localizedCaseInsensitiveContains(needle) })
        }
    }

    var body: some View {
        DeskPage {
            let results = filteredCards
            DeskHeading(eyebrow: ledger.activeStation.name, title: "Menu",
                        detail: "Choose the rolls available for new tickets.")
            Picker("Menu view", selection: $scope) {
                ForEach(KitchenBookScope.allCases, id: \.self) { scope in Text(scope.rawValue) }
            }
            .pickerStyle(.segmented)
            DeskSearch(prompt: "Search rolls or ingredients", text: $query)
            HStack {
                DeskCaption(text: "\(results.count) \(results.count == 1 ? "recipe" : "recipes")")
                Spacer()
                if scope == .library {
                    Menu {
                        Picker("Category", selection: $category) {
                            Text("All categories").tag("All categories")
                            ForEach(categories, id: \.self) { Text($0).tag($0) }
                        }
                    } label: {
                        DeskTextButton(title: category, symbol: "line.3.horizontal.decrease")
                    }
                    .buttonStyle(.plain)
                } else {
                    Button { composing = true } label: {
                        DeskTextButton(title: "Create recipe", symbol: "plus")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("menu.create")
                }
            }
            if results.isEmpty {
                DeskEmptyState(symbol: "menucard", title: query.isEmpty ? "No recipes here yet" : "No matching recipes",
                               detail: query.isEmpty ? "Open the recipe book to choose a roll for the service menu." : "Try an ingredient or a shorter recipe name.")
                if scope == .menu && query.isEmpty {
                    Button { scope = .library } label: {
                        DeskTextButton(title: "Browse recipe book", symbol: "books.vertical")
                    }
                    .buttonStyle(.plain)
                }
            } else {
                LazyVStack(spacing: CounterSpace.s0) {
                    ForEach(results) { card in
                        NavigationLink {
                            RollRecipeScreen(recipeID: card.id)
                        } label: {
                            RollRecipeRow(card: card, showMenuMark: scope == .library && ledger.activeMenuIDs.contains(card.id))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("recipe." + card.id)
                        DeskRule()
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $composing) {
            NavigationStack { RecipeWritingScreen() }
                .presentationDragIndicator(.visible)
        }
    }
}

private struct RollRecipeRow: View {
    let card: RollCard
    let showMenuMark: Bool

    var body: some View {
        HStack(spacing: CounterSpace.s14) {
            DeskRollThumbnail(kind: card.artKey, size: 62)
            VStack(alignment: .leading, spacing: CounterSpace.s5) {
                DeskCaption(text: card.category)
                Text(card.title)
                    .multilineTextAlignment(.leading)
                    .font(.headline)
                HStack(spacing: CounterSpace.s6) {
                    Text("\(card.pieces) pcs · \(card.minutes) min")
                    if showMenuMark {
                        Text("·  On menu").foregroundStyle(CounterPalette.teal)
                    }
                }
                .font(.caption)
                .foregroundStyle(CounterPalette.muted)
            }
            Spacer(minLength: CounterSpace.s3)
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(CounterPalette.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, CounterSpace.s12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct RollRecipeScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    let recipeID: String
    @State private var writingTicket = false

    var body: some View {
        DeskPage {
            if let card = ledger.recipe(id: recipeID) {
                DeskHeading(eyebrow: card.category + "   /   Recipe card", title: card.title)
                HStack(spacing: CounterSpace.s16) {
                    DeskRollThumbnail(kind: card.artKey, size: 100)
                    VStack(alignment: .leading, spacing: CounterSpace.s9) {
                        Label("\(card.minutes) min prep", systemImage: "timer")
                        Label("\(card.pieces) pieces per roll", systemImage: "square.grid.3x3")
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(CounterPalette.ink)
                }
                Text(card.subtitle)
                    .font(.body)
                    .foregroundStyle(CounterPalette.muted)
                DeskPanel {
                    let isOnMenu = ledger.activeMenuIDs.contains(recipeID)
                    Toggle(isOn: Binding(get: { ledger.activeMenuIDs.contains(recipeID) },
                                         set: { enabled in
                        if enabled != ledger.activeMenuIDs.contains(recipeID) {
                            ledger.toggleMenu(recipeID: recipeID)
                        }
                    })) {
                        VStack(alignment: .leading, spacing: CounterSpace.s3) {
                            Text("Service menu").font(.headline)
                            Text(isOnMenu ? "Available for new tickets" : "Saved in the recipe book")
                                .font(.caption).foregroundStyle(CounterPalette.muted)
                        }
                    }
                    .tint(CounterPalette.teal)
                    .accessibilityIdentifier("recipe.menu")
                    if isOnMenu {
                        DeskRule()
                        Button { writingTicket = true } label: {
                            DeskTextButton(title: "Write a ticket", symbol: "ticket")
                        }
                        .buttonStyle(.plain)
                    }
                }
                DeskSectionLine(title: "Ingredients", detail: "1 roll")
                RollIngredientsList(portions: card.ingredients)
                DeskSectionLine(title: "Method")
                VStack(alignment: .leading, spacing: CounterSpace.s18) {
                    RecipeMethodRow(step: "01", name: "Slice", instruction: card.sliceNote)
                    RecipeMethodRow(step: "02", name: "Roll", instruction: card.rollNote)
                    RecipeMethodRow(step: "03", name: "Serve", instruction: card.serveNote)
                }
            } else {
                DeskEmptyState(symbol: "menucard", title: "Recipe unavailable", detail: "Choose another roll from the current recipe book.")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $writingTicket) {
            NavigationStack { TicketComposerScreen(initialRecipeID: recipeID) }
                .presentationDragIndicator(.visible)
        }
    }
}

private struct RecipeMethodRow: View {
    let step: String
    let name: String
    let instruction: String

    var body: some View {
        HStack(alignment: .top, spacing: CounterSpace.s13) {
            DeskCaption(text: step, color: CounterPalette.orange)
                .padding(.top, CounterSpace.s3)
            VStack(alignment: .leading, spacing: CounterSpace.s5) {
                Text(name).font(.headline)
                Text(instruction).font(.subheadline).foregroundStyle(CounterPalette.muted)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct RecipeWritingScreen: View {
    @EnvironmentObject private var ledger: NoriLedger
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var note = ""
    @State private var search = ""
    @State private var selected = Set<String>()
    @State private var problem: String?
    @FocusState private var typing: Bool
    private var extras: [RollPortion] {
        ledger.allIngredients.filter { $0.id != "rice" && $0.id != "nori" }
    }

    var body: some View {
        VStack(spacing: CounterSpace.s0) {
            formFields
            saveFooter
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var formFields: some View {
        DeskPage {
            DeskHeading(eyebrow: "Recipe development", title: "New roll")
            DeskPanel {
                DeskCaption(text: "Recipe name")
                TextField("Name your roll", text: $name, prompt: Text("Name your roll").foregroundStyle(CounterPalette.muted))
                    .font(.headline)
                    .focused($typing)
                    .onChange(of: name) { _, value in
                        if value.count > 56 { name = String(value.prefix(56)) }
                    }
                DeskRule()
                DeskCaption(text: "Kitchen note · optional")
                TextField("Describe the flavor or finish", text: $note, prompt: Text("Describe the flavor or finish").foregroundStyle(CounterPalette.muted), axis: .vertical)
                    .lineLimit(1...3)
                    .font(.subheadline)
                    .focused($typing)
                    .onChange(of: note) { _, value in
                        if value.count > 240 { note = String(value.prefix(240)) }
                    }
            }
            DeskSectionLine(title: "Choose fillings", detail: "\(selected.count) / 5")
            Text("Rice and nori are included. Choose one to five fillings from the pantry.")
                .font(.subheadline).foregroundStyle(CounterPalette.muted)
            DeskSearch(prompt: "Find a filling", text: $search)
            let choices = extras.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
            if choices.isEmpty {
                DeskEmptyState(symbol: "magnifyingglass", title: "No matching fillings", detail: "Try a shorter ingredient name.")
            }
            LazyVStack(spacing: CounterSpace.s0) {
                ForEach(choices) { part in
                    Button {
                        if selected.contains(part.id) {
                            selected.remove(part.id)
                            problem = nil
                        } else if selected.count < 5 {
                            selected.insert(part.id)
                            problem = nil
                        } else {
                            problem = "Remove a filling to choose another."
                        }
                        typing = false
                    } label: {
                        HStack(spacing: CounterSpace.s12) {
                            Image(systemName: selected.contains(part.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selected.contains(part.id) ? CounterPalette.teal : CounterPalette.muted)
                            Text(part.name)
                            Spacer()
                        }
                        .frame(minHeight: 46).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(selected.contains(part.id) ? "Selected" : "Available")
                    DeskRule()
                }
            }
        }
    }

    private var saveFooter: some View {
        VStack(alignment: .leading, spacing: CounterSpace.s8) {
            if let problem { DeskMessage(text: problem) }
            Button {
                typing = false
                if let issue = ledger.addRecipe(title: name, subtitle: note, ingredientIDs: extras.filter { selected.contains($0.id) }.map(\.id)) {
                    problem = issue
                } else {
                    dismiss()
                }
            } label: {
                DeskPrimaryLabel(title: "Save to service menu", symbol: "plus")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("recipe.save")
        }
        .padding(.horizontal, CounterSpace.s22)
        .padding(.vertical, CounterSpace.s9)
        .background(CounterPalette.paper)
    }
}
