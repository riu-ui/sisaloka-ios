import SwiftUI
import SwiftData

/// Integrations for the App Store-safe build.
///
/// This build intentionally does not connect to banks or aggregators.
/// Transactions enter only through statement files the user chooses or
/// Shortcuts automations the user creates and routes to the app.
struct IntegrationsView: View {
    @Query private var accounts: [PayAccount]
    @Query(sort: \PayTransaction.date, order: .reverse) private var transactions: [PayTransaction]
    @State private var showImporter = false
    @State private var showAutomation = false

    private var spentByAccount: [String: Double] {
        var out: [String: Double] = [:]
        for tx in transactions where tx.kind == .expense && Calendar.current.isDate(tx.date, equalTo: Date(), toGranularity: .month) {
            out[tx.accountName, default: 0] += tx.amount
        }
        return out
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Cards & accounts — swipe to change card")
                        CardsCarouselView(accounts: accounts, spentByAccount: spentByAccount)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Import a statement")
                        Text("Choose a CSV, XLSX or PDF statement downloaded from your bank. The file is processed on this iPhone, categorised, and checked for duplicates. No bank login is required.")
                            .font(.subheadline).foregroundStyle(PayTheme.textSecondary)
                        Button { showImporter = true } label: {
                            Label("Import statement", systemImage: "tray.and.arrow.down")
                                .font(.caption.bold())
                        }
                        .buttonStyle(.borderedProminent).tint(PayTheme.emerald).foregroundStyle(.black)
                    }
                    .payCard()

                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Automatic notifications — Apple Pay / cards")
                        Text("Pay with a card in Apple Pay and Sisaloka can log it and notify you. Set it up once in Shortcuts; Sisaloka only receives payments you explicitly route to it.")
                            .font(.subheadline).foregroundStyle(PayTheme.textSecondary)
                        Button { showAutomation = true } label: {
                            Label("Set up automation", systemImage: "bolt.fill")
                                .font(.caption.bold())
                        }
                        .buttonStyle(.borderedProminent).tint(PayTheme.emerald).foregroundStyle(.black)
                    }
                    .payCard()

                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Private by design")
                        ForEach(["No bank login, password, PIN or OTP",
                                 "No bank website scraping",
                                 "No reading SMS, inbox or other apps by itself",
                                 "Financial records stay on this iPhone"], id: \.self) { line in
                            Label(line, systemImage: "lock.shield").font(.subheadline).foregroundStyle(PayTheme.textSecondary)
                        }
                    }
                    .payCard()
                }
                .padding()
            }
            .navigationTitle("Integrations")
            .payNavBar()
            .sheet(isPresented: $showImporter) { ImportSheetView() }
            .sheet(isPresented: $showAutomation) { AutomationView() }
        }
    }
}
