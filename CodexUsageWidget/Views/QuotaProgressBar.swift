import SwiftUI

struct QuotaProgressBar: View {
    let percent: Int
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(CodexUsageTheme.purple.opacity(0.42))
                Capsule()
                    .fill(color)
                    .frame(width: max(4, proxy.size.width * CGFloat(max(0, min(percent, 100))) / 100))
            }
        }
        .frame(height: 8)
    }
}
