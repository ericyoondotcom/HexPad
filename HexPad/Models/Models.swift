import Foundation
import Combine

struct ColorItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var hex: String
}

struct ColorFolder: Identifiable, Codable {
    var id = UUID()
    var name: String
    var colors: [ColorItem]
}

class AppState: ObservableObject {
    static let shared = AppState()
    
    @Published var folders: [ColorFolder] = [] {
        didSet {
            saveData()
        }
    }
    
    @Published var useUppercaseHex: Bool {
        didSet {
            UserDefaults.standard.set(useUppercaseHex, forKey: "useUppercaseHex")
        }
    }
    
    private let dataFileURL: URL
    
    private init() {
        self.useUppercaseHex = UserDefaults.standard.bool(forKey: "useUppercaseHex")
        
        let fileManager = FileManager.default
        let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDirURL = appSupportURL.appendingPathComponent("com.yoonicode.HexPad")
        
        if !fileManager.fileExists(atPath: appDirURL.path) {
            try? fileManager.createDirectory(at: appDirURL, withIntermediateDirectories: true, attributes: nil)
        }
        
        self.dataFileURL = appDirURL.appendingPathComponent("data.json")
        
        loadData()
    }
    
    func loadData() {
        do {
            let data = try Data(contentsOf: dataFileURL)
            let decoded = try JSONDecoder().decode([ColorFolder].self, from: data)
            self.folders = decoded
        } catch {
            print("Failed to load data, starting fresh. \(error)")
            self.folders = [ColorFolder(name: "My Colors", colors: [])]
        }
    }
    
    func saveData() {
        do {
            let data = try JSONEncoder().encode(folders)
            try data.write(to: dataFileURL, options: .atomic)
        } catch {
            print("Failed to save data. \(error)")
        }
    }
    
    func addFolder(name: String) {
        let newFolder = ColorFolder(name: name, colors: [])
        folders.append(newFolder)
    }
    
    func addColor(to folderId: UUID, name: String, hex: String) {
        if let index = folders.firstIndex(where: { $0.id == folderId }) {
            let formattedHex = useUppercaseHex ? hex.uppercased() : hex.lowercased()
            let newColor = ColorItem(name: name, hex: formattedHex)
            folders[index].colors.append(newColor)
        }
    }
    
    func removeFolder(id: UUID) {
        folders.removeAll { $0.id == id }
    }
    
    func updateFolder(id: UUID, newName: String) {
        if let index = folders.firstIndex(where: { $0.id == id }) {
            folders[index].name = newName
            saveData()
        }
    }
    
    func removeColor(from folderId: UUID, colorId: UUID) {
        if let index = folders.firstIndex(where: { $0.id == folderId }) {
            folders[index].colors.removeAll { $0.id == colorId }
            saveData()
        }
    }
    
    func updateColor(folderId: UUID, colorId: UUID, newName: String, newHex: String) {
        if let fIndex = folders.firstIndex(where: { $0.id == folderId }),
           let cIndex = folders[fIndex].colors.firstIndex(where: { $0.id == colorId }) {
            let formattedHex = useUppercaseHex ? newHex.uppercased() : newHex.lowercased()
            folders[fIndex].colors[cIndex].name = newName
            folders[fIndex].colors[cIndex].hex = formattedHex
            saveData()
        }
    }
}
