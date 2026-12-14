import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "desktopcomputer")
                    .font(.system(size: 64))
                    .foregroundStyle(.blue.gradient)

                Text("PulseControl")
                    .font(.largeTitle.bold())

                Text("Управление ПК с iPhone")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                VStack(spacing: 12) {
                    Label("Wake-on-LAN", systemImage: "power")
                    Label("Shutdown / Restart / Sleep / Lock", systemImage: "power.circle")
                    Label("Volume & Mute", systemImage: "speaker.wave.2")
                    Label("Screen View (read-only)", systemImage: "display")
                }
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

                Spacer()

                Text("Этап 1: Каркас и CI")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding()
            .navigationTitle("PulseControl")
        }
    }
}

#Preview {
    ContentView()
}