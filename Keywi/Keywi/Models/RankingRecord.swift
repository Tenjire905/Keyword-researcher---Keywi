import Foundation
import SwiftData

@Model
final class RankingRecord {
    var id: UUID
    var position: Int
    var url: String
    var date: Date
    var deviceRaw: String
    var location: String
    var keyword: Keyword?

    init(
        position: Int,
        url: String = "",
        date: Date = Date(),
        device: SearchDevice = .desktop,
        location: String = "Germany",
        keyword: Keyword? = nil
    ) {
        self.id = UUID()
        self.position = position
        self.url = url
        self.date = date
        self.deviceRaw = device.rawValue
        self.location = location
        self.keyword = keyword
    }

    var device: SearchDevice {
        get { SearchDevice(rawValue: deviceRaw) ?? .desktop }
        set { deviceRaw = newValue.rawValue }
    }
}
