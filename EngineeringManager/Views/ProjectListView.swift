import SwiftUI

struct ProjectListView: View {
    @State private var projects: [Project] = []
    @State private var showingCreateProject = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(projects) { project in
                    NavigationLink(destination: ProjectDetailView(project: project)) {
                        ProjectRowView(project: project)
                    }
                }
            }
            .navigationTitle("項目管理")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateProject = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateProject) {
                CreateProjectView { newProject in
                    projects.append(newProject)
                }
            }
            .onAppear {
                loadSampleProjects()
            }
        }
    }
    
    private func loadSampleProjects() {
        var sampleProject = Project(
            projectName: "信義區辦公室裝修",
            customerName: "科技公司",
            siteAddress: "台北市信義區信義路五段7號",
            startDate: Date(),
            estimatedEndDate: Calendar.current.date(byAdding: .day, value: 60, to: Date())!,
            totalBudget: 500000
        )
        sampleProject.spentAmount = 150000
        sampleProject.updateProgress()
        projects.append(sampleProject)
    }
}

struct ProjectRowView: View {
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(project.projectName)
                    .font(.headline)
                Spacer()
                Text(project.status.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            
            Text(project.customerName)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack {
                Text("預算: $\(String(format: "%.0f", project.totalBudget))")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("進度: \(Int(project.progress * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            ProgressView(value: project.progress)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
        }
        .padding(.vertical, 4)
    }
    
    private var statusColor: Color {
        switch project.status {
        case .planning: return .orange
        case .inProgress: return .blue
        case .onHold: return .yellow
        case .completed: return .green
        case .cancelled: return .red
        }
    }
}

struct ProjectDetailView: View {
    let project: Project
    @State private var showingAddReport = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                projectInfoSection
                budgetSection
                reportsSection
            }
            .padding()
        }
        .navigationTitle("項目詳情")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddReport) {
            CreateReportView(projectName: project.projectName) { newReport in
                // 这里可以添加报告到项目中
            }
        }
    }
    
    private var projectInfoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("項目資訊")
                .font(.headline)
            
            InfoRow(label: "項目名稱", value: project.projectName)
            InfoRow(label: "客戶名稱", value: project.customerName)
            InfoRow(label: "工地地址", value: project.siteAddress)
            InfoRow(label: "開始日期", value: formatDate(project.startDate))
            InfoRow(label: "預計完成", value: formatDate(project.estimatedEndDate))
            InfoRow(label: "狀態", value: project.status.rawValue)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var budgetSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("預算概況")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("總預算")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("$\(String(format: "%.0f", project.totalBudget))")
                        .font(.headline)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("已支出")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("$\(String(format: "%.0f", project.spentAmount))")
                        .font(.headline)
                        .foregroundColor(.orange)
                }
            }
            
            HStack {
                VStack(alignment: .leading) {
                    Text("剩餘預算")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("$\(String(format: "%.0f", project.remainingBudget))")
                        .font(.headline)
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("完成進度")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(Int(project.progress * 100))%")
                        .font(.headline)
                        .foregroundColor(.blue)
                }
            }
            
            ProgressView(value: project.progress)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var reportsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("施工報表")
                    .font(.headline)
                Spacer()
                Button(action: { showingAddReport = true }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            
            if project.reports.isEmpty {
                Text("暫無報表")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(project.reports) { report in
                    ReportRowView(report: report)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        formatter.locale = Locale(identifier: "zh_TW")
        return formatter.string(from: date)
    }
}

struct CreateProjectView: View {
    @Environment(\.presentationMode) var presentationMode
    let onCreate: (Project) -> Void
    
    @State private var projectName = ""
    @State private var customerName = ""
    @State private var siteAddress = ""
    @State private var startDate = Date()
    @State private var estimatedEndDate = Date()
    @State private var totalBudget = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("項目資訊")) {
                    TextField("項目名稱", text: $projectName)
                    TextField("客戶名稱", text: $customerName)
                    TextField("工地地址", text: $siteAddress)
                }
                
                Section(header: Text("時間安排")) {
                    DatePicker("開始日期", selection: $startDate, displayedComponents: .date)
                    DatePicker("預計完成日期", selection: $estimatedEndDate, displayedComponents: .date)
                }
                
                Section(header: Text("預算設定")) {
                    HStack {
                        Text("總預算")
                        Spacer()
                        TextField("金額", text: $totalBudget)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
            .navigationTitle("新建項目")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("創建") {
                        createProject()
                    }
                    .disabled(projectName.isEmpty || customerName.isEmpty || totalBudget.isEmpty)
                }
            }
        }
    }
    
    private func createProject() {
        guard let budget = Double(totalBudget) else { return }
        
        let newProject = Project(
            projectName: projectName,
            customerName: customerName,
            siteAddress: siteAddress,
            startDate: startDate,
            estimatedEndDate: estimatedEndDate,
            totalBudget: budget
        )
        
        onCreate(newProject)
        presentationMode.wrappedValue.dismiss()
    }
}