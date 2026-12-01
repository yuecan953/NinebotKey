import CoreBluetooth
import Foundation

/// 蓝牙通信模板。
/// 重要：本模板仅用于连接你自己拥有并授权的车辆。
/// 当前不含任何真实解锁指令；你需要按自己车辆的合法协议文档填写下面的 UUID 与指令。
final class BluetoothManager: NSObject, ObservableObject {

    @Published var state: CBManagerState = .unknown
    @Published var peripherals: [CBPeripheral] = []
    @Published var connectionMessage: String = "未连接设备"

    // MARK: - 你需要按自己的车辆协议替换下面两个占位 UUID
    private static let serviceUUID = CBUUID(string: "00000000-0000-0000-0000-000000000000")
    private static let writableCharacteristicUUID = CBUUID(string: "00000000-0000-0000-0000-000000000001")

    private var centralManager: CBCentralManager!
    private var connectedPeripheral: CBPeripheral?
    private var writableCharacteristic: CBCharacteristic?

    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: .main)
    }

    var stateDescription: String {
        switch state {
        case .unknown: return "蓝牙状态：未知"
        case .resetting: return "蓝牙状态：重置中"
        case .unsupported: return "蓝牙状态：不支持"
        case .unauthorized: return "蓝牙状态：未授权"
        case .poweredOff: return "蓝牙状态：已关闭"
        case .poweredOn: return "蓝牙状态：已开启"
        @unknown default: return "蓝牙状态：其他"
        }
    }

    func startScanning() {
        guard state == .poweredOn else {
            connectionMessage = "请先开启手机蓝牙并授权"
            return
        }
        peripherals.removeAll()
        centralManager.scanForPeripherals(
            withServices: nil,
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: false]
        )
        connectionMessage = "正在扫描附近的蓝牙设备…"
    }

    func stopScanning() {
        centralManager.stopScan()
        connectionMessage = "已停止扫描"
    }

    func connect(_ peripheral: CBPeripheral) {
        centralManager.stopScan()
        connectedPeripheral = peripheral
        peripheral.delegate = self
        centralManager.connect(peripheral, options: nil)
        connectionMessage = "正在连接 \(peripheral.name ?? "设备")…"
    }

    /// 解锁指令占位。
    /// 你需要在取得自己车辆的合法协议后，按下面注释的格式填写指令。
    func sendUnlockCommand() {
        guard let peripheral = connectedPeripheral,
              let characteristic = writableCharacteristic else {
            connectionMessage = "请先连接设备并发现可写特征值"
            return
        }

        // TODO: 用你自己车辆的协议构造指令，例如：
        // let command = Data([0xAA, 0x55, 0x01, 0x00])
        // peripheral.writeValue(command, for: characteristic, type: .withResponse)
        // connectionMessage = "指令已发送"

        _ = peripheral
        _ = characteristic
        connectionMessage = "协议未配置：请在 BluetoothManager.swift 中填写 UUID 与指令后重新构建"
    }
}

// MARK: - CBCentralManagerDelegate
extension BluetoothManager: CBCentralManagerDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        state = central.state
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        if !peripherals.contains(where: { $0.identifier == peripheral.identifier }) {
            peripherals.append(peripheral)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        connectionMessage = "已连接 \(peripheral.name ?? "设备")，正在发现服务…"
        peripheral.discoverServices([Self.serviceUUID])
    }

    func centralManager(
        _ central: CBCentralManager,
        didFailToConnect peripheral: CBPeripheral,
        error: Error?
    ) {
        connectionMessage = "连接失败：\(error?.localizedDescription ?? "未知错误")"
    }

    func centralManager(
        _ central: CBCentralManager,
        didDisconnectPeripheral peripheral: CBPeripheral,
        error: Error?
    ) {
        connectionMessage = "设备已断开"
        writableCharacteristic = nil
    }
}

// MARK: - CBPeripheralDelegate
extension BluetoothManager: CBPeripheralDelegate {

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error = error {
            connectionMessage = "发现服务失败：\(error.localizedDescription)"
            return
        }
        guard let services = peripheral.services else { return }
        for service in services where service.uuid == Self.serviceUUID {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didDiscoverCharacteristicsFor service: CBService,
        error: Error?
    ) {
        if let error = error {
            connectionMessage = "发现特征值失败：\(error.localizedDescription)"
            return
        }
        guard let characteristics = service.characteristics else { return }
        for characteristic in characteristics where characteristic.uuid == Self.writableCharacteristicUUID {
            writableCharacteristic = characteristic
            connectionMessage = "已发现可写特征值，可以填写协议指令了"
        }
    }
}
