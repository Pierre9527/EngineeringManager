import SwiftUI
import QuickLook

struct ReportListView: View {
    @State private var reports: [ConstructionReport] = []
    @State private var showingCreateReport = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(reports) { report in
                    NavigationLink(destination: ReportDetailView(report: report, projectName: "示例項目")) {
                        ReportRowView(report: report)
                    }
                }
            }
            .navigationTitle("施工報表")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateReport = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateReport) {
                CreateReportView(projectName: "示例項目") { newReport in
                    reports.append(newReport)
                }
            }
            .onAppear {
                loadSampleReports()
            }
        }
    }
    
    private func loadSampleReports() {
        var sampleReport = ConstructionReport(reportDate: Date(), reportType: .daily)
        sampleReport.weatherCondition = "晴天"
        sampleReport.workersPresent = 8
        sampleReport.workCompleted = "完成客廳地板鋪設，開始廚房裝修"
        sampleReport.materialsUsed.append(MaterialUsage(materialName: "地板", quantity: 50, unit: "平方公尺", unitCost: 500))
        sampleReport.materialsUsed.append(MaterialUsage(materialName: "水泥", quantity: 10, unit: "包", unitCost: 150))
        sampleReport.nextDayPlan = "繼續廚房裝修，開始衛浴間施工"
        reports.append(sampleReport)
    }
}

struct ReportRowView: View {
    let report: ConstructionReport
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(report.reportType.rawValue)
                    .font(.headline)
                Spacer()
                Text(formatDate(report.reportDate))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Label("\(report.workersPresent)人", systemImage: "person.2")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Label(report.weatherCondition, systemImage: "sun.max")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(report.workCompleted)
                .font(.subheadline)
                .lineLimit(2)
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return formatter.string(from: date)
    }
}

struct ReportDetailView: View {
    let report: ConstructionReport
    let projectName: String
    @State private var showingShareSheet = false
    @State private var showingQuickLook = false
    @State private var quickLookURL: URL?
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                reportInfoSection
                workCompletedSection
                materialsSection
                issuesSection
                nextDayPlanSection
                actionsSection
            }
            .padding()
        }
        .navigationTitle("報表詳情")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingShareSheet) {
            if let url = generatePDF() {
                ShareSheet(items: [url])
            }
        }
        .sheet(isPresented: $showingQuickLook) {
            if let url = quickLookURL {
                QuickLookPreview(url: url)
            }
        }
    }
    
    private var reportInfoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("報表資訊")
                .font(.headline)
            
            HStack {
                InfoRow(label: "項目名稱", value: projectName)
                Spacer()
                InfoRow(label: "報告類型", value: report.reportType.rawValue)
            }
            
            InfoRow(label: "報告日期", value: formatDate(report.reportDate))
            InfoRow(label: "天氣狀況", value: report.weatherCondition)
            InfoRow(label: "工人數量", value: "\(report.workersPresent)人")
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var workCompletedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("完成工作")
                .font(.headline)
            
            Text(report.workCompleted.isEmpty ? "無記錄" : report.workCompleted)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var materialsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("使用材料")
                .font(.headline)
            
            if report.materialsUsed.isEmpty {
                Text("無材料記錄")
                    .foregroundColor(.secondary)
            } else {
                ForEach(report.materialsUsed) { material in
                    MaterialRowView(material: material)
                }
            }
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var issuesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("遇到的問題")
                .font(.headline)
            
            Text(report.issuesEncountered.isEmpty ? "無問題" : report.issuesEncountered)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var nextDayPlanSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("明日計劃")
                .font(.headline)
            
            Text(report.nextDayPlan.isEmpty ? "無計劃" : report.nextDayPlan)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.purple.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button(action: {
                if let url = generatePDF() {
                    quickLookURL = url
                    showingQuickLook = true
                }
            }) {
                Label("預覽 PDF", systemImage: "doc.text")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Button(action: {
                showingShareSheet = true
            }) {
                Label("分享 PDF", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
    }
    
    private func generatePDF() -> URL? {
        return PDFService.shared.generateReportPDF(report: report, projectName: projectName)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        formatter.locale = Locale(identifier: "zh_TW")
        return formatter.string(from: date)
    }
}

struct MaterialRowView: View {
    let material: MaterialUsage
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(material.materialName)
                    .font(.subheadline)
                Text("\(material.quantity) \(material.unit) × $\(material.unitCost)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("$\(String(format: "%.2f", material.totalCost))")
                .fontWeight(.semibold)
        }
        .padding(.vertical, 4)
    }
}

struct CreateReportView: View {
    let projectName: String
    let onCreate: ((ConstructionReport) -> Void)?
    @Environment(\.presentationMode) var presentationMode
    
    @State private var reportDate = Date()
    @State private var reportType = ReportType.daily
    @State private var weatherCondition = ""
    @State private var workersPresent = ""
    @State private var workCompleted = ""
    @State private var issuesEncountered = ""
    @State private var nextDayPlan = ""
    @State private var materials: [MaterialUsage] = []
    @State private var showingAddMaterial = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("報表資訊")) {
                    DatePicker("報告日期", selection: $reportDate, displayedComponents: .date)
                    Picker("報告類型", selection: $reportType) {
                        ForEach(ReportType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    TextField("天氣狀況", text: $weatherCondition)
                    TextField("工人數量", text: $workersPresent)
                        .keyboardType(.numberPad)
                }
                
                Section(header: Text("工作記錄")) {
                    TextField("完成的工作", text: $workCompleted)
                        .lineLimit(3)
                    TextField("遇到的問題", text: $issuesEncountered)
                        .lineLimit(3)
                    TextField("明日計劃", text: $nextDayPlan)
                        .lineLimit(3)
                }
                
                Section(header: HStack {
                    Text("使用材料")
                    Spacer()
                    Button(action: { showingAddMaterial = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                    }
                }) {
                    if materials.isEmpty {
                        Text("暫無材料")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(materials) { material in
                            MaterialRowView(material: material)
                        }
                    }
                }
            }
            .navigationTitle("新建報表")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("創建") {
                        createReport()
                    }
                    .disabled(workCompleted.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddMaterial) {
                AddMaterialView { newMaterial in
                    materials.append(newMaterial)
                }
            }
        }
    }
    
    private func createReport() {
        var newReport = ConstructionReport(reportDate: reportDate, reportType: reportType)
        newReport.weatherCondition = weatherCondition
        newReport.workersPresent = Int(workersPresent) ?? 0
        newReport.workCompleted = workCompleted
        newReport.issuesEncountered = issuesEncountered
        newReport.nextDayPlan = nextDayPlan
        newReport.materialsUsed = materials
        
        onCreate?(newReport)
        presentationMode.wrappedValue.dismiss()
    }
}

struct AddMaterialView: View {
    let onAdd: (MaterialUsage) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    @State private var materialName = ""
    @State private var quantity = ""
    @State private var unit = "個"
    @State private var unitCost = ""
    
    private let units = ["個", "台", "套", "米", "平方公尺", "公斤", "包", "升"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("材料資訊")) {
                    TextField("材料名稱", text: $materialName)
                    
                    HStack {
                        Text("數量")
                        Spacer()
                        TextField("數量", text: $quantity)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    Picker("單位", selection: $unit) {
                        ForEach(units, id: \.self) { unit in
                            Text(unit).tag(unit)
                        }
                    }
                    
                    HStack {
                        Text("單價")
                        Spacer()
                        TextField("單價", text: $unitCost)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
            .navigationTitle("添加材料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        addMaterial()
                    }
                    .disabled(materialName.isEmpty || quantity.isEmpty || unitCost.isEmpty)
                }
            }
        }
    }
    
    private func addMaterial() {
        guard let qty = Double(quantity),
              let cost = Double(unitCost) else { return }
        
        let newMaterial = MaterialUsage(
            materialName: materialName,
            quantity: qty,
            unit: unit,
            unitCost: cost
        )
        
        onAdd(newMaterial)
        presentationMode.wrappedValue.dismiss()
    }
}