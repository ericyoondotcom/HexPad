import SwiftUI

struct FolderDetailView: View {
    @EnvironmentObject var appState: AppState
    var folder: ColorFolder
    var onBack: () -> Void
    
    @State private var newColorName: String = ""
    @State private var newColorHex: String = ""
    @State private var copiedColorId: UUID?
    @State private var editingColorId: UUID? = nil
    @State private var editingColorName: String = ""
    @State private var editingColorHex: String = ""
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(PlainButtonStyle())
                
                Text(folder.name)
                    .font(.headline)
                Spacer()
            }
            .padding()
            
            Divider()
            
            List {
                ForEach(folder.colors) { colorItem in
                    if editingColorId == colorItem.id {
                        HStack(spacing: 12) {
                            SwatchView(hex: editingColorHex)
                                .frame(width: 24, height: 24)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                TextField("Name", text: $editingColorName)
                                    .textFieldStyle(PlainTextFieldStyle())
                                    .font(.subheadline)
                                
                                HStack {
                                    Text("#").foregroundColor(.secondary)
                                    TextField("Hex", text: $editingColorHex)
                                        .textFieldStyle(PlainTextFieldStyle())
                                        .font(.caption.monospaced())
                                }
                            }
                            
                            Button(action: {
                                let cleanHex = editingColorHex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
                                appState.updateColor(folderId: folder.id, colorId: colorItem.id, newName: editingColorName, newHex: cleanHex.isEmpty ? colorItem.hex : cleanHex)
                                withAnimation {
                                    editingColorId = nil
                                }
                            }) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.vertical, 4)
                    } else {
                        ColorRowView(colorItem: colorItem, isCopied: copiedColorId == colorItem.id)
                            .onTapGesture(count: 2) {
                                editingColorId = colorItem.id
                                editingColorName = colorItem.name
                                editingColorHex = colorItem.hex
                            }
                            .onTapGesture(count: 1) {
                                if editingColorId == nil {
                                    copyToClipboard(hex: colorItem.hex)
                                    withAnimation {
                                        copiedColorId = colorItem.id
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        if copiedColorId == colorItem.id {
                                            withAnimation { copiedColorId = nil }
                                        }
                                    }
                                }
                            }
                            .contextMenu {
                                Button("Delete Color", role: .destructive) {
                                    appState.removeColor(from: folder.id, colorId: colorItem.id)
                                }
                            }
                    }
                }
                
                // Add New Color Row
                HStack(spacing: 12) {
                    if !newColorHex.isEmpty {
                        SwatchView(hex: newColorHex)
                            .frame(width: 24, height: 24)
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        Spacer()
                    }
                    
                    VStack(alignment: newColorHex.isEmpty ? .center : .leading, spacing: 2) {
                        if !newColorHex.isEmpty {
                            TextField("Name (Optional)", text: $newColorName)
                                .textFieldStyle(PlainTextFieldStyle())
                                .font(.subheadline)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }
                        
                        HStack(spacing: 2) {
                            Text("#")
                                .foregroundColor(.secondary)
                                .font(newColorHex.isEmpty ? .title3.monospaced() : .caption.monospaced())
                            TextField("", text: $newColorHex)
                                .textFieldStyle(PlainTextFieldStyle())
                                .font(newColorHex.isEmpty ? .title3.monospaced() : .caption.monospaced())
                                .frame(width: newColorHex.isEmpty ? 120 : nil)
                                .onChange(of: newColorHex) { newValue in
                                    handleMultiplePastedHexes(newValue, folderId: folder.id)
                                }
                        }
                        .padding(.vertical, newColorHex.isEmpty ? 6 : 2)
                        .padding(.horizontal, newColorHex.isEmpty ? 10 : 4)
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(6)
                    }
                    
                    if newColorHex.isEmpty {
                        Spacer()
                    }
                    
                    if !newColorHex.isEmpty {
                        Spacer()
                        
                        Button(action: {
                            let cleanHex = newColorHex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
                            if !cleanHex.isEmpty {
                                appState.addColor(to: folder.id, name: newColorName, hex: cleanHex)
                                newColorName = ""
                                newColorHex = ""
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled(newColorHex.isEmpty)
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.vertical, newColorHex.isEmpty ? 12 : 8)
                .animation(.spring(), value: newColorHex.isEmpty)
            }
            .listStyle(PlainListStyle())
        }
    }
    
    private func copyToClipboard(hex: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString("#\(appState.useUppercaseHex ? hex.uppercased() : hex.lowercased())", forType: .string)
    }
    
    private func handleMultiplePastedHexes(_ input: String, folderId: UUID) {
        let delimiters = CharacterSet(charactersIn: "#\n\r, \t")
        let components = input.components(separatedBy: delimiters)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            
        if components.count > 1 {
            for hex in components {
                let cleanHex = hex.filter { "0123456789abcdefABCDEF".contains($0) }
                if !cleanHex.isEmpty {
                    appState.addColor(to: folderId, name: "", hex: cleanHex)
                }
            }
            DispatchQueue.main.async {
                newColorHex = ""
                newColorName = ""
            }
        }
    }
}

struct ColorRowView: View {
    var colorItem: ColorItem
    var isCopied: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            SwatchView(hex: colorItem.hex)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                if !colorItem.name.isEmpty {
                    Text(colorItem.name)
                        .font(.subheadline)
                }
                Text("#\(colorItem.hex)")
                    .font(.caption.monospaced())
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isCopied {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .transition(.scale)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

struct SwatchView: View {
    var hex: String
    
    var body: some View {
        ZStack {
            // Transparency Grid Background
            GeometryReader { geometry in
                Path { path in
                    let size: CGFloat = 4
                    let cols = Int(geometry.size.width / size) + 1
                    let rows = Int(geometry.size.height / size) + 1
                    
                    for row in 0..<rows {
                        for col in 0..<cols {
                            if (row + col) % 2 == 0 {
                                let rect = CGRect(x: CGFloat(col) * size, y: CGFloat(row) * size, width: size, height: size)
                                path.addRect(rect)
                            }
                        }
                    }
                }
                .fill(Color.gray.opacity(0.3))
            }
            .background(Color.white)
            
            // The actual color
            Color(hex: hex)
        }
        .cornerRadius(4)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.primary.opacity(0.1), lineWidth: 1)
        )
    }
}
