import Foundation

struct GovernmentQuote: Identifiable, Codable {
    let id: UUID
    var quoteNumber: String
    var procurementCaseNumber: String
    var customerName: String
    var customerUnit: String
    var customerContact: String
    var customerPhone: String
    var customerEmail: String
    var projectAddress: String
    var projectDescription: String
    var creationDate: Date
    var validUntil: Date
    var items: [QuoteItem]
    var subtotal: Double
    var taxRate: Double
    var taxAmount: Double
    var total: Double
    var insuranceAmount: Double
    var guaranteeAmount: Double
    var notes: String
    var status: QuoteStatus
    var governmentStandard: GovernmentStandard
    var companyInfo: CompanyInfo
    var bidBond: BidBond?
    var performanceBond: PerformanceBond?
    var qualityGuarantee: QualityGuarantee?
    
    init(customerName: String, customerUnit: String, customerContact: String, customerPhone: String, customerEmail: String, projectAddress: String, validUntil: Date, projectDescription: String) {
        self.id = UUID()
        self.quoteNumber = "QT-\(Date().timeIntervalSince1970)"
        self.procurementCaseNumber = "PROC-\(Int(Date().timeIntervalSince1970))"
        self.customerName = customerName
        self.customerUnit = customerUnit
        self.customerContact = customerContact
        self.customerPhone = customerPhone
        self.customerEmail = customerEmail
        self.projectAddress = projectAddress
        self.projectDescription = projectDescription
        self.creationDate = Date()
        self.validUntil = validUntil
        self.items = []
        self.subtotal = 0
        self.taxRate = 0.05
        self.taxAmount = 0
        self.total = 0
        self.insuranceAmount = 0
        self.guaranteeAmount = 0
        self.notes = ""
        self.status = .draft
        self.governmentStandard = .standard
        self.companyInfo = CompanyInfo()
        self.bidBond = nil
        self.performanceBond = nil
        self.qualityGuarantee = nil
    }
    
    mutating func calculateTotals() {
        subtotal = items.reduce(0) { $0 + $1.total }
        taxAmount = subtotal * taxRate
        total = subtotal + taxAmount + insuranceAmount + guaranteeAmount
    }
}

enum QuoteStatus: String, Codable, CaseIterable {
    case draft = "草稿"
    case submitted = "已提交"
    case underReview = "審核中"
    case approved = "已批准"
    case rejected = "已拒絕"
    case awarded = "已決標"
    case completed = "已完成"
}

enum GovernmentStandard: String, Codable, CaseIterable {
    case standard = "一般標準"
    case publicWork = "公共工程"
    case building = "建築工程"
    case environmental = "環境工程"
    case transportation = "交通工程"
}

struct CompanyInfo: Codable {
    var companyName: String
    var companyAddress: String
    var companyPhone: String
    var companyFax: String
    var companyEmail: String
    var companyRegistrationNumber: String
    var companyCapital: String
    var companyCategory: String
    var qualificationCertificate: String
    var qualificationLevel: String
    var qualificationDate: Date
    var qualificationExpiry: Date
    
    init() {
        self.companyName = ""
        self.companyAddress = ""
        self.companyPhone = ""
        self.companyFax = ""
        self.companyEmail = ""
        self.companyRegistrationNumber = ""
        self.companyCapital = ""
        self.companyCategory = ""
        self.qualificationCertificate = ""
        self.qualificationLevel = ""
        self.qualificationDate = Date()
        self.qualificationExpiry = Calendar.current.date(byAdding: .year, value: 5, to: Date())!
    }
}

struct BidBond: Codable {
    var amount: Double
    var bondType: BondType
    var issuer: String
    var issueDate: Date
    var expiryDate: Date
    var bondNumber: String
    
    init(amount: Double, bondType: BondType, issuer: String, issueDate: Date, expiryDate: Date, bondNumber: String) {
        self.amount = amount
        self.bondType = bondType
        self.issuer = issuer
        self.issueDate = issueDate
        self.expiryDate = expiryDate
        self.bondNumber = bondNumber
    }
    
    static func defaultBidBond(total: Double) -> BidBond {
        let amount = total * 0.05
        return BidBond(
            amount: amount,
            bondType: .bank,
            issuer: "",
            issueDate: Date(),
            expiryDate: Calendar.current.date(byAdding: .month, value: 6, to: Date())!,
            bondNumber: ""
        )
    }
}

struct PerformanceBond: Codable {
    var amount: Double
    var bondType: BondType
    var issuer: String
    var issueDate: Date
    var expiryDate: Date
    var bondNumber: String
    
    init(amount: Double, bondType: BondType, issuer: String, issueDate: Date, expiryDate: Date, bondNumber: String) {
        self.amount = amount
        self.bondType = bondType
        self.issuer = issuer
        self.issueDate = issueDate
        self.expiryDate = expiryDate
        self.bondNumber = bondNumber
    }
    
    static func defaultPerformanceBond(total: Double) -> PerformanceBond {
        let amount = total * 0.10
        return PerformanceBond(
            amount: amount,
            bondType: .bank,
            issuer: "",
            issueDate: Date(),
            expiryDate: Calendar.current.date(byAdding: .year, value: 1, to: Date())!,
            bondNumber: ""
        )
    }
}

struct QualityGuarantee: Codable {
    var guaranteePeriod: Int
    var guaranteeAmount: Double
    var guaranteeConditions: String
    var warrantyScope: String
    
    init(guaranteePeriod: Int, guaranteeAmount: Double, guaranteeConditions: String, warrantyScope: String) {
        self.guaranteePeriod = guaranteePeriod
        self.guaranteeAmount = guaranteeAmount
        self.guaranteeConditions = guaranteeConditions
        self.warrantyScope = warrantyScope
    }
    
    static func defaultQualityGuarantee(total: Double) -> QualityGuarantee {
        return QualityGuarantee(
            guaranteePeriod: 2,
            guaranteeAmount: total * 0.03,
            guaranteeConditions: "符合政府品質保證規定",
            warrantyScope: "全部工程項目"
        )
    }
}

enum BondType: String, Codable, CaseIterable {
    case bank = "銀行保單"
    case insurance = "保險公司保單"
    case cash = "現金繳納"
}

struct QuoteItem: Identifiable, Codable {
    let id: UUID
    var itemNumber: String
    var description: String
    var specification: String
    var quantity: Double
    var unitPrice: Double
    var unit: String
    var total: Double
    var unitRate: String
    var source: String
    var note: String
    
    init(itemNumber: String, description: String, specification: String, quantity: Double, unitPrice: Double, unit: String, unitRate: String, source: String, note: String) {
        self.id = UUID()
        self.itemNumber = itemNumber
        self.description = description
        self.specification = specification
        self.quantity = quantity
        self.unitPrice = unitPrice
        self.unit = unit
        self.total = quantity * unitPrice
        self.unitRate = unitRate
        self.source = source
        self.note = note
    }
    
    mutating func updateTotal() {
        total = quantity * unitPrice
    }
}
