import SwiftUI

struct RewardBurstView: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { idx in
                Circle()
                    .fill(Color(hue: Double(idx) / 12.0, saturation: 0.8, brightness: 0.95))
                    .frame(width: 10 + CGFloat(idx % 4) * 4, height: 10 + CGFloat(idx % 4) * 4)
                    .offset(burstOffset(for: idx))
                    .opacity(animate ? 0 : 1)
                    .scaleEffect(animate ? 1.6 : 0.3)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) {
                animate = true
            }
        }
    }

    private func burstOffset(for idx: Int) -> CGSize {
        let angle = Double(idx) / 12.0 * 2.0 * Double.pi
        let radius: Double = animate ? 90 : 10
        return CGSize(width: cos(angle) * radius, height: sin(angle) * radius)
    }
}

#Preview {
    RewardBurstView()
        .frame(width: 200, height: 200)
        .background(Color.black.opacity(0.05))
}
