import SwiftUI

@main
struct DaybookApp: App {
    var body: some Scene {
        WindowGroup { Daybook().preferredColorScheme(.light) }
    }
}

struct Daybook: View {
    enum Phase { case ready, confirm, saved }
    @State private var phase = Phase.ready
    private let blue = Color(red: 0.13, green: 0.32, blue: 0.94)
    private let paper = Color(red: 0.965, green: 0.965, blue: 0.945)
    private var saved: Bool { phase == .saved }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "book.closed.fill").foregroundStyle(blue)
                Text("Daybook").font(.title2.bold())
                Spacer()
                Text("Jun 2 – 8").foregroundStyle(.secondary)
            }.padding(.vertical, 24)
            VStack(alignment: .leading, spacing: 10) {
                Text("Spent this week").font(.headline)
                Text(saved ? "$184.50" : "$178.50")
                    .font(.system(size: 52, weight: .medium, design: .rounded))
                    .accessibilityIdentifier("total")
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(0..<7) { day in
                        VStack(spacing: 8) {
                            let heights: [CGFloat] = [56, 92, 39, 70, 34, 108, saved ? 58 : 42]
                            RoundedRectangle(cornerRadius: 5)
                                .fill(day == 6 ? Color.yellow : Color.white.opacity(0.72))
                                .frame(height: heights[day])
                            Text(["M","T","W","T","F","S","S"][day]).font(.caption.bold())
                        }
                    }
                }
            }.padding(22).foregroundStyle(.white).background(blue, in: RoundedRectangle(cornerRadius: 24))
            Text("Today").font(.title2.bold()).padding(.top, 26).padding(.bottom, 12)
            if saved { row("cup.and.saucer.fill", "Coffee", "$6.00", .orange) }
            row("tram.fill", "Metro", "$3.50", .indigo)
            row("bag.fill", "Market", "$12.50", .green)
            Spacer(minLength: 12)
            if phase == .confirm {
                row("cup.and.saucer.fill", "Coffee", "$6.00", .orange)
                HStack {
                    action("Cancel", .ready, id: "cancel")
                    action("Save", .saved, id: "save")
                }
            } else {
                action(saved ? "Undo expense" : "Add coffee · $6.00", saved ? .ready : .confirm, id: saved ? "undo" : "add")
            }
        }.padding(.horizontal, 22).padding(.bottom, 22).background(paper)
    }

    func action(_ title: String, _ next: Phase, id: String) -> some View {
        Button { phase = next } label: {
            Text(title).font(.headline).foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 56)
                .background(Color.black, in: Capsule())
        }.accessibilityIdentifier(id)
    }

    func row(_ icon: String, _ title: String, _ value: String, _ tint: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(tint)
                .frame(width: 42, height: 42).background(tint.opacity(0.12), in: Circle())
            Text(title)
            Spacer()
            Text(value).monospacedDigit()
        }.font(.headline).padding(.vertical, 8)
    }
}
