import SwiftUI

struct FolderListView: View {
    @EnvironmentObject var appState: AppState
    @Binding var selectedFolderId: UUID?
    @State private var newFolderName: String = ""
    @State private var isShowingSettings = false
    @State private var editingFolderId: UUID? = nil
    @State private var editingFolderName: String = ""
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Hex Pad")
                    .font(.headline)
                Spacer()
                Button(action: {
                    isShowingSettings = true
                }) {
                    Image(systemName: "gearshape")
                }
                .buttonStyle(PlainButtonStyle())
                .popover(isPresented: $isShowingSettings) {
                    SettingsView()
                }
            }
            .padding()
            
            Divider()
            
            List {
                ForEach(appState.folders) { folder in
                    Button(action: {
                        if editingFolderId == nil {
                            withAnimation {
                                selectedFolderId = folder.id
                            }
                        }
                    }) {
                        HStack {
                            Image(systemName: "folder.fill")
                                .foregroundColor(.blue)
                            
                            if editingFolderId == folder.id {
                                TextField("Folder Name", text: $editingFolderName, onCommit: {
                                    appState.updateFolder(id: folder.id, newName: editingFolderName)
                                    editingFolderId = nil
                                })
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .onAppear {
                                    editingFolderName = folder.name
                                }
                            } else {
                                Text(folder.name)
                            }
                            
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.vertical, 4)
                    .contextMenu {
                        Button("Rename Folder") {
                            editingFolderId = folder.id
                            editingFolderName = folder.name
                        }
                        Button("Delete Folder", role: .destructive) {
                            appState.removeFolder(id: folder.id)
                        }
                    }
                }
            }
            .listStyle(SidebarListStyle())
            
            Divider()
            
            HStack {
                TextField("New Folder", text: $newFolderName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button(action: {
                    if !newFolderName.isEmpty {
                        appState.addFolder(name: newFolderName)
                        newFolderName = ""
                    }
                }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(newFolderName.isEmpty)
            }
            .padding()
        }
    }
}
