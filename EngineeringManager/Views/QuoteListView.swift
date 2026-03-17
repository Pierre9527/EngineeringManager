import SwiftUI

struct QuoteListView: View {
    @StateObject private var viewModel = QuoteViewModel()
    @State private var showingCreateQuote = false
    @State private var selectedQuote: Quote?
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.quotes) { quote in
                    NavigationLink(destination: QuoteDetailView(quote: quote, viewModel: viewModel)) {
                        QuoteRowView(quote: quote)
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        viewModel.deleteQuote(viewModel.quotes[index])
                    }
                }
            }
            .navigationTitle("報價單")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateQuote = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateQuote) {
                CreateQuoteView(viewModel: viewModel)
            }
        }
    }
}

struct QuoteRowView: View {
    let quote: Quote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(quote.customerName)
                    .font(.headline)
                Spacer()
                Text(quote.status.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            
            Text(quote.projectAddress)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack {
                Text("報價單號: \(quote.quoteNumber)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("總計: $\(String(format: "%.2f", quote.total))")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var statusColor: Color {
        switch quote.status {
        case .draft: return .gray
        case .sent: return .blue
        case .approved: return .green
        case .rejected: return .red
        case .completed: return .purple
        }
    }
}