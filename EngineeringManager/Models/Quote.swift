import Foundation

struct Quote: Identifiable, Codable {
    let id: UUID
    var quoteNumber: String
    var customerName: String
    var customerPhone: String
    var customerEmail: String
    var projectAddress: String
    var creationDate: Date
    var validUntil: Date
    var items: [QuoteItem]
    var subtotal: Double
    var taxRate: Double
    var taxAmount: Double
    var total: Double
    var notes: String
    var status: QuoteStatus
    
    init(customerName: String, customerPhone: String, customerEmail: String, projectAddress: String, validUntil: Date) {
        self.id = UUID()
        self.quoteNumber = "QT-\(Date().timeIntervalSince1970)"
        self.customerName = customerName
        self.customerPhone = customerPhone
        self.customerEmail = customerEmail
        self.projectAddress = projectAddress
        self.creationDate = Date()
        self.validUntil = validUntil
        self.items = []
        self.subtotal = 0
        self.taxRate = 0.1
        self.taxAmount = 0
        self.total = 0
        self.notes = ""
        self.status = .draft
    }
    
    mutating func calculateTotals() {
        subtotal = items.reduce(0) { $0 + $1.total }
        taxAmount = subtotal * taxRate
        total = subtotal + taxAmount
    }
}

enum QuoteStatus: String, Codable, CaseIterable {
    case draft = "草稿"
    case sent = "已發送"
    case approved = "已批准"
    case rejected = "已拒絕"
    case completed = "已完成"
}

struct QuoteItem: Identifiable, Codable {
    let id: UUID
    var description: String
    var quantity: Double
    var unitPrice: Double
    var unit: String
    
    var total: Double {
        quantity * unitPrice
    }
    
    init(description: String, quantity: Double, unitPrice: Double, unit: String) {
        self.id = UUID()
        self.description = description
        self.quantity = quantity
        self.unitPrice = unitPrice
        self.unit = unit
    }
}