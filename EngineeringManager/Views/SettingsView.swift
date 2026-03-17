import SwiftUI

struct SettingsView: View {
    @AppStorage("companyName") private var companyName = "工程管理公司"
    @AppStorage("contactPhone") private var contactPhone = ""
    @AppStorage("contactEmail") private var contactEmail = ""
    @AppStorage("defaultTaxRate") private var defaultTaxRate = 0.1
    @AppStorage("currencySymbol") private var currencySymbol = "$"
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("公司資訊")) {
                    TextField("公司名稱", text: $companyName)
                    TextField("聯絡電話", text: $contactPhone)
                        .keyboardType(.phonePad)
                    TextField("聯絡郵箱", text: $contactEmail)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }
                
                Section(header: Text("報價設定")) {
                    HStack {
                        Text("預設稅率")
                        Spacer()
                        Text("\(Int(defaultTaxRate * 100))%")
                            .foregroundColor(.secondary)
                    }
                    
                    Slider(value: $defaultTaxRate, in: 0...0.2, step: 0.01)
                    
                    HStack {
                        Text("貨幣符號")
                        Spacer()
                        TextField("符號", text: $currencySymbol)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                    }
                }
                
                Section(header: Text("關於")) {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("開發者")
                        Spacer()
                        Text("工程管理系統")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("數據管理")) {
                    Button(action: {
                        
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("導出數據")
                            Spacer()
                        }
                        .foregroundColor(.blue)
                    }
                    
                    Button(action: {
                        
                    }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("清除所有數據")
                            Spacer()
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("設定")
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}