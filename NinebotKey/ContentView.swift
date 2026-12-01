import SwiftUI

struct ContentView: View {
    @StateObject private var bluetooth = BluetoothManager()

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Text("NinebotKey · 蓝牙钥匙模板")
                    .font(.title2)

                Text(bluetooth.stateDescription)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Button("扫描设备") { bluetooth.startScanning() }
                    Button("停止扫描") { bluetooth.stopScanning() }
                }
                .buttonStyle(.borderedProminent)

                List {
                    ForEach(bluetooth.peripherals, id: \.identifier) { peripheral in
                        Button {
                            bluetooth.connect(peripheral)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(peripheral.name ?? "未命名设备")
                                Text(peripheral.identifier.uuidString)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .frame(minHeight: 180)

                Text(bluetooth.connectionMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button("解锁（需先配置协议）") {
                    bluetooth.sendUnlockCommand()
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .navigationTitle("NinebotKey")
        }
    }
}
