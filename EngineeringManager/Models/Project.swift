import Foundation

struct Project: Identifiable, Codable {
    let id: UUID
    var projectNumber: String
    var projectName: String
    var customerName: String
    var siteAddress: String
    var startDate: Date
    var estimatedEndDate: Date
    var actualEndDate: Date?
    var status: ProjectStatus
    var totalBudget: Double
    var spentAmount: Double
    var progress: Double
    var description: String
    var reports: [ConstructionReport]
    
    init(projectName: String, customerName: String, siteAddress: String, startDate: Date, estimatedEndDate: Date, totalBudget: Double) {
        self.id = UUID()
        self.projectNumber = "PRJ-\(Int(Date().timeIntervalSince1970))"
        self.projectName = projectName
        self.customerName = customerName
        self.siteAddress = siteAddress
        self.startDate = startDate
        self.estimatedEndDate = estimatedEndDate
        self.actualEndDate = nil
        self.status = .planning
        self.totalBudget = totalBudget
        self.spentAmount = 0
        self.progress = 0
        self.description = ""
        self.reports = []
    }
    
    mutating func updateProgress() {
        if totalBudget > 0 {
            progress = spentAmount / totalBudget
        }
    }
    
    var remainingBudget: Double {
        totalBudget - spentAmount
    }
}

enum ProjectStatus: String, Codable, CaseIterable {
    case planning = "規劃中"
    case inProgress = "施工中"
    case onHold = "暫停"
    case completed = "已完成"
    case cancelled = "已取消"
}

struct ConstructionReport: Identifiable, Codable {
    let id: UUID
    var reportDate: Date
    var reportType: ReportType
    var weatherCondition: String
    var workersPresent: Int
    var workCompleted: String
    var materialsUsed: [MaterialUsage]
    var issuesEncountered: String
    var photos: [String]
    var nextDayPlan: String
    
    init(reportDate: Date, reportType: ReportType) {
        self.id = UUID()
        self.reportDate = reportDate
        self.reportType = reportType
        self.weatherCondition = ""
        self.workersPresent = 0
        self.workCompleted = ""
        self.materialsUsed = []
        self.issuesEncountered = ""
        self.photos = []
        self.nextDayPlan = ""
    }
}

enum ReportType: String, Codable, CaseIterable {
    case daily = "日報"
    case weekly = "週報"
    case monthly = "月報"
}

struct MaterialUsage: Identifiable, Codable {
    let id: UUID
    var materialName: String
    var quantity: Double
    var unit: String
    var unitCost: Double
    var totalCost: Double
    
    init(materialName: String, quantity: Double, unit: String, unitCost: Double) {
        self.id = UUID()
        self.materialName = materialName
        self.quantity = quantity
        self.unit = unit
        self.unitCost = unitCost
        self.totalCost = quantity * unitCost
    }
}