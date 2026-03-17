import Foundation

struct GovernmentProject: Identifiable, Codable {
    let id: UUID
    var projectNumber: String
    var procurementCaseNumber: String
    var projectName: String
    var customerName: String
    var customerUnit: String
    var customerContact: String
    var siteAddress: String
    var projectDescription: String
    var startDate: Date
    var estimatedEndDate: Date
    var actualEndDate: Date?
    var status: ProjectStatus
    var totalBudget: Double
    var spentAmount: Double
    var progress: Double
    var qualityTarget: QualityTarget
    var safetyTarget: SafetyTarget
    var environmentalProtection: EnvironmentalProtection
    var reports: [ConstructionReport]
    var changeOrders: [ChangeOrder]
    var acceptanceRecords: [AcceptanceRecord]
    var companyInfo: CompanyInfo
    
    init(projectName: String, customerName: String, customerUnit: String, customerContact: String, siteAddress: String, startDate: Date, estimatedEndDate: Date, totalBudget: Double, projectDescription: String) {
        self.id = UUID()
        self.projectNumber = "PRJ-\(Int(Date().timeIntervalSince1970))"
        self.procurementCaseNumber = "PROC-\(Int(Date().timeIntervalSince1970))"
        self.projectName = projectName
        self.customerName = customerName
        self.customerUnit = customerUnit
        self.customerContact = customerContact
        self.siteAddress = siteAddress
        self.projectDescription = projectDescription
        self.startDate = startDate
        self.estimatedEndDate = estimatedEndDate
        self.actualEndDate = nil
        self.status = .planning
        self.totalBudget = totalBudget
        self.spentAmount = 0
        self.progress = 0
        self.qualityTarget = QualityTarget()
        self.safetyTarget = SafetyTarget()
        self.environmentalProtection = EnvironmentalProtection()
        self.reports = []
        self.changeOrders = []
        self.acceptanceRecords = []
        self.companyInfo = CompanyInfo()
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
    case tender = "招標中"
    case awarded = "已決標"
    case inProgress = "施工中"
    case onHold = "暫停"
    case nearCompletion = "接近完工"
    case completed = "已完成"
    case cancelled = "已取消"
}

struct QualityTarget: Codable {
    var qualityStandard: String
    var qualityGoal: String
    var inspectionFrequency: Int
    var acceptanceCriteria: String
    var qualityRecords: [String]
    
    init() {
        self.qualityStandard = "符合政府公共工程品質管理規定"
        self.qualityGoal = "合格以上"
        self.inspectionFrequency = 7
        self.acceptanceCriteria = "符合契約及規範要求"
        self.qualityRecords = []
    }
}

struct SafetyTarget: Codable {
    var safetyStandard: String
    var safetyGoal: String
    var accidentRate: Double
    var safetyMeasures: String
    var safetyInspectionRecords: [String]
    
    init() {
        self.safetyStandard = "符合政府公共工程安全管理規定"
        self.safetyGoal = "零工災"
        self.accidentRate = 0.0
        self.safetyMeasures = "標準安全措施"
        self.safetyInspectionRecords = []
    }
}

struct EnvironmentalProtection: Codable {
    var environmentalStandard: String
    var environmentalMeasures: String
    var wasteManagement: String
    var noiseControl: String
    var dustControl: String
    var environmentalRecords: [String]
    
    init() {
        self.environmentalStandard = "符合政府環境保護規定"
        self.environmentalMeasures = "標準環保措施"
        self.wasteManagement = "分類清運"
        self.noiseControl = "符合噪音管制標準"
        self.dustControl = "抑制粉塵措施"
        self.environmentalRecords = []
    }
}

struct ChangeOrder: Identifiable, Codable {
    let id: UUID
    var changeNumber: String
    var changeDate: Date
    var changeType: ChangeType
    var changeDescription: String
    var originalAmount: Double
    var changedAmount: Double
    var totalAmount: Double
    var approvalStatus: ApprovalStatus
    var approvalDate: Date?
    var notes: String
    
    init(changeNumber: String, changeDate: Date, changeType: ChangeType, changeDescription: String, originalAmount: Double, changedAmount: Double, totalAmount: Double, approvalStatus: ApprovalStatus, notes: String) {
        self.id = UUID()
        self.changeNumber = changeNumber
        self.changeDate = changeDate
        self.changeType = changeType
        self.changeDescription = changeDescription
        self.originalAmount = originalAmount
        self.changedAmount = changedAmount
        self.totalAmount = totalAmount
        self.approvalStatus = approvalStatus
        self.approvalDate = nil
        self.notes = notes
    }
}

enum ChangeType: String, Codable, CaseIterable {
    case designChange = "設計變更"
    case quantityChange = "數量變更"
    case priceChange = "價格變更"
    case scheduleChange = "工期變更"
    case other = "其他變更"
}

enum ApprovalStatus: String, Codable, CaseIterable {
    case pending = "待審核"
    case approved = "已批准"
    case rejected = "已拒絕"
}

struct AcceptanceRecord: Identifiable, Codable {
    let id: UUID
    var acceptanceNumber: String
    var acceptanceDate: Date
    var acceptanceType: AcceptanceType
    var acceptanceItems: [AcceptanceItem]
    var acceptanceResult: AcceptanceResult
    var inspector: String
    var inspectorUnit: String
    var acceptanceNotes: String
    var acceptancePhotos: [String]
    
    init(acceptanceNumber: String, acceptanceDate: Date, acceptanceType: AcceptanceType, acceptanceItems: [AcceptanceItem], acceptanceResult: AcceptanceResult, inspector: String, inspectorUnit: String, acceptanceNotes: String) {
        self.id = UUID()
        self.acceptanceNumber = acceptanceNumber
        self.acceptanceDate = acceptanceDate
        self.acceptanceType = acceptanceType
        self.acceptanceItems = acceptanceItems
        self.acceptanceResult = acceptanceResult
        self.inspector = inspector
        self.inspectorUnit = inspectorUnit
        self.acceptanceNotes = acceptanceNotes
        self.acceptancePhotos = []
    }
}

enum AcceptanceType: String, Codable, CaseIterable {
    case阶段性 = "階段性驗收"
    case final = "最終驗收"
    case interim = "中間驗收"
    case special = "專案驗收"
}

enum AcceptanceResult: String, Codable, CaseIterable {
    case pass = "合格"
    case passWithConditions = "合格但有條件"
    case fail = "不合格"
}

struct AcceptanceItem: Identifiable, Codable {
    let id: UUID
    var itemName: String
    var itemSpecification: String
    var inspectionStandard: String
    var inspectionResult: String
    var isPass: Bool
    var inspectionNotes: String
    
    init(itemName: String, itemSpecification: String, inspectionStandard: String, inspectionResult: String, isPass: Bool, inspectionNotes: String) {
        self.id = UUID()
        self.itemName = itemName
        self.itemSpecification = itemSpecification
        self.inspectionStandard = inspectionStandard
        self.inspectionResult = inspectionResult
        self.isPass = isPass
        self.inspectionNotes = inspectionNotes
    }
}

struct ConstructionReport: Identifiable, Codable {
    let id: UUID
    var reportNumber: String
    var reportDate: Date
    var reportType: ReportType
    var reportTitle: String
    var projectNumber: String
    var customerName: String
    var customerUnit: String
    var contractor: String
    var supervisor: String
    var weatherCondition: String
    var temperature: String
    var windSpeed: String
    var workersCount: Int
    var workersByTrade: [WorkerByTrade]
    var equipmentCount: Int
    var equipmentList: [String]
    var workCompleted: String
    var workProgress: String
    var materialsUsed: [MaterialUsage]
    var materialsInventory: [MaterialInventory]
    var issuesEncountered: String
    var safetyCheck: SafetyCheck
    var qualityCheck: QualityCheck
    var environmentalCheck: EnvironmentalCheck
    var nextDayPlan: String
    var photos: [String]
    var approvalStatus: ApprovalStatus
    var approvedBy: String?
    var approvalDate: Date?
    
    init(reportNumber: String, reportDate: Date, reportType: ReportType, reportTitle: String, projectNumber: String, customerName: String, customerUnit: String, contractor: String, supervisor: String) {
        self.id = UUID()
        self.reportNumber = reportNumber
        self.reportDate = reportDate
        self.reportType = reportType
        self.reportTitle = reportTitle
        self.projectNumber = projectNumber
        self.customerName = customerName
        self.customerUnit = customerUnit
        self.contractor = contractor
        self.supervisor = supervisor
        self.weatherCondition = ""
        self.temperature = ""
        self.windSpeed = ""
        self.workersCount = 0
        self.workersByTrade = []
        self.equipmentCount = 0
        self.equipmentList = []
        self.workCompleted = ""
        self.workProgress = ""
        self.materialsUsed = []
        self.materialsInventory = []
        self.issuesEncountered = ""
        self.safetyCheck = SafetyCheck()
        self.qualityCheck = QualityCheck()
        self.environmentalCheck = EnvironmentalCheck()
        self.nextDayPlan = ""
        self.photos = []
        self.approvalStatus = .pending
        self.approvedBy = nil
        self.approvalDate = nil
    }
}

struct WorkerByTrade: Codable {
    var trade: String
    var count: Int
    var qualification: String
}

struct MaterialInventory: Codable {
    var materialName: String
    var currentInventory: Double
    var unit: String
    var storageLocation: String
    var supplier: String
}

struct SafetyCheck: Codable {
    var safetyInspection: String
    var safetyHazards: String
    var safetyMeasures: String
    var safetyTraining: String
    var safetyEquipment: String
}

struct QualityCheck: Codable {
    var qualityInspection: String
    var qualityIssues: String
    var qualityMeasures: String
    var materialInspection: String
    var workmanship: String
}

struct EnvironmentalCheck: Codable {
    var environmentalInspection: String
    var environmentalIssues: String
    var environmentalMeasures: String
    var wasteDisposal: String
    var noiseControl: String
}
