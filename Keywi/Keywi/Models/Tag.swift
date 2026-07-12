import Foundation
import SwiftData

@Model
final class Tag {
    var id: UUID
    var name: String
    var colorHex: String

    init(name: String, colorHex: String = "14B8A6") {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
    }
}
