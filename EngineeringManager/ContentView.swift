import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            QuoteListView()
                .tabItem {
                    Label("報價單", systemImage: "doc.text")
                }
            
            ProjectListView()
                .tabItem {
                    Label("項目管理", systemImage: "hammer")
                }
            
            ReportListView()
                .tabItem {
                    Label("施工報表", systemImage: "chart.bar")
                }
            
            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gearshape")
                }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}