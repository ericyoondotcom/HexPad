import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedFolderId: UUID?
    
    var body: some View {
        VStack(spacing: 0) {
            if let folderId = selectedFolderId,
               let folder = appState.folders.first(where: { $0.id == folderId }) {
                FolderDetailView(folder: folder, onBack: {
                    withAnimation {
                        selectedFolderId = nil
                    }
                })
                .transition(.move(edge: .trailing))
            } else {
                FolderListView(selectedFolderId: $selectedFolderId)
                    .transition(.move(edge: .leading))
            }
        }
        .frame(width: 300, height: 400)
        .background(VisualEffectView().ignoresSafeArea())
    }
}

struct VisualEffectView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .behindWindow
        view.state = .active
        view.material = .popover
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
    }
}
