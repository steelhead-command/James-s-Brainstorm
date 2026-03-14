import SwiftUI

struct NationalityFlag: View {
    let countryCode: String?

    var body: some View {
        Text(flagEmoji)
            .font(.system(size: 20))
    }

    private var flagEmoji: String {
        guard let code = countryCode?.uppercased(), code.count == 2 else { return "🏳️" }
        let base: UInt32 = 127397
        return code.unicodeScalars.compactMap { UnicodeScalar(base + $0.value) }
            .map { String($0) }
            .joined()
    }
}
