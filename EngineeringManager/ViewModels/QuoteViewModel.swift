import Foundation
import Combine

class QuoteViewModel: ObservableObject {
    @Published var quotes: [Quote] = []
    @Published var currentQuote: Quote?
    
    init() {
        loadSampleData()
    }
    
    func createQuote(customerName: String, customerPhone: String, customerEmail: String, projectAddress: String, validUntil: Date) {
        let newQuote = Quote(
            customerName: customerName,
            customerPhone: customerPhone,
            customerEmail: customerEmail,
            projectAddress: projectAddress,
            validUntil: validUntil
        )
        quotes.append(newQuote)
        currentQuote = newQuote
    }
    
    func addItemToCurrentQuote(description: String, quantity: Double, unitPrice: Double, unit: String) {
        guard var quote = currentQuote else { return }
        
        let newItem = QuoteItem(
            description: description,
            quantity: quantity,
            unitPrice: unitPrice,
            unit: unit
        )
        
        quote.items.append(newItem)
        quote.calculateTotals()
        
        if let index = quotes.firstIndex(where: { $0.id == quote.id }) {
            quotes[index] = quote
        }
        currentQuote = quote
    }
    
    func updateQuoteStatus(_ status: QuoteStatus) {
        guard var quote = currentQuote else { return }
        quote.status = status
        
        if let index = quotes.firstIndex(where: { $0.id == quote.id }) {
            quotes[index] = quote
        }
        currentQuote = quote
    }
    
    func updateQuoteNotes(_ notes: String) {
        guard var quote = currentQuote else { return }
        quote.notes = notes
        
        if let index = quotes.firstIndex(where: { $0.id == quote.id }) {
            quotes[index] = quote
        }
        currentQuote = quote
    }
    
    func deleteQuote(_ quote: Quote) {
        quotes.removeAll { $0.id == quote.id }
        if currentQuote?.id == quote.id {
            currentQuote = nil
        }
    }
    
    func generatePDF() -> URL? {
        guard let quote = currentQuote else { return nil }
        return PDFService.shared.generateQuotePDF(quote: quote)
    }
    
    private func loadSampleData() {
        var sampleQuote = Quote(
            customerName: "張先生",
            customerPhone: "0912-345-678",
            customerEmail: "zhang@example.com",
            projectAddress: "台北市信義區信義路五段7號",
            validUntil: Calendar.current.date(byAdding: .day, value: 30, to: Date())!
        )
        
        sampleQuote.items.append(QuoteItem(description: "室內裝修工程", quantity: 1, unitPrice: 50000, unit: "項"))
        sampleQuote.items.append(QuoteItem(description: "電路改造", quantity: 1, unitPrice: 15000, unit: "項"))
        sampleQuote.items.append(QuoteItem(description: "水管更換", quantity: 1, unitPrice: 12000, unit: "項"))
        sampleQuote.calculateTotals()
        
        quotes.append(sampleQuote)
    }
}