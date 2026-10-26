// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "MKLoRaWAN-PIR",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(name: "MKLoRaWAN-PIRSDK", targets: ["MKLoRaWAN-PIRSDK"]),
        .library(name: "MKLoRaWAN-PIR", targets: ["MKLoRaWAN-PIR"]),
    ],
    dependencies: [
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseModuleLibrary.git", from: "2.2.19"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseBleModule.git", from: "1.1.6"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKCustomUIModule.git", from: "2.1.17"),
        .package(url: "https://github.com/ccgus/fmdb.git", from: "2.7.0"),
        .package(url: "https://github.com/nordicsemi/IOS-DFU-Library.git", from: "4.17.0"),
        .package(url: "git@120.27.8.241:MokoTest/MKIoTDM_iOS.git", from: "0.1.9"),
    ],
    targets: [
        .target(
            name: "MKLoRaWAN-PIRSDK",
            dependencies: ["MKBaseBleModule"],
            path: "MKLoRaWAN-PIR/Classes/SDK",
            publicHeadersPath: ".",
            linkerSettings: [.linkedFramework("CoreBluetooth")]
        ),
        .target(
            name: "MKLoRaWAN-PIR",
            dependencies: [
                "MKLoRaWAN-PIRSDK",
                "MKBaseBleModule",
                "MKBaseModuleLibrary",
                "MKCustomUIModule",
                .product(name: "FMDB", package: "fmdb"),
                .product(name: "NordicDFU", package: "ios-dfu-library"),
                .product(name: "MKIotDMApp", package: "mkiotdm_ios"),
            ],
            path: "MKLoRaWAN-PIR",
            exclude: ["Classes/SDK"],
            sources: ["Classes"],
            resources: [.process("Assets")],
            publicHeadersPath: "Classes/PublicHeaders",
            cSettings: [
                .headerSearchPath("Classes/CTMediator"),
                .headerSearchPath("Classes/ConnectModule"),
                .headerSearchPath("Classes/SDK"),
                .headerSearchPath("Classes/Target"),
                .headerSearchPath("Classes/Expand/DatabaseManager"),
                .headerSearchPath("Classes/Expand/Cell/TextButtonCell"),
                .headerSearchPath("Classes/Functions/AboutPage/Controller"),
                .headerSearchPath("Classes/Functions/BatteryConsumptionPage/Controller"),
                .headerSearchPath("Classes/Functions/BatteryConsumptionPage/Model"),
                .headerSearchPath("Classes/Functions/BatteryConsumptionPage/View"),
                .headerSearchPath("Classes/Functions/BleSettingPage/Controller"),
                .headerSearchPath("Classes/Functions/BleSettingPage/Model"),
                .headerSearchPath("Classes/Functions/BleSettingPage/View"),
                .headerSearchPath("Classes/Functions/DebuggerPage/Controller"),
                .headerSearchPath("Classes/Functions/DebuggerPage/View"),
                .headerSearchPath("Classes/Functions/DeviceInfoPage/Controller"),
                .headerSearchPath("Classes/Functions/DeviceInfoPage/Model"),
                .headerSearchPath("Classes/Functions/DeviceSettingPage/Controller"),
                .headerSearchPath("Classes/Functions/DeviceSettingPage/Model"),
                .headerSearchPath("Classes/Functions/GeneralPage/Controller"),
                .headerSearchPath("Classes/Functions/GeneralPage/Model"),
                .headerSearchPath("Classes/Functions/HallSettingsPage/Controller"),
                .headerSearchPath("Classes/Functions/HallSettingsPage/Model"),
                .headerSearchPath("Classes/Functions/LoRaApplicationPage/Controller"),
                .headerSearchPath("Classes/Functions/LoRaApplicationPage/Model"),
                .headerSearchPath("Classes/Functions/LoRaPage/Controller"),
                .headerSearchPath("Classes/Functions/LoRaPage/Model"),
                .headerSearchPath("Classes/Functions/LoRaSettingPage/Controller"),
                .headerSearchPath("Classes/Functions/LoRaSettingPage/Model"),
                .headerSearchPath("Classes/Functions/LoRaSettingPage/View"),
                .headerSearchPath("Classes/Functions/PIRSettingsPage/Controller"),
                .headerSearchPath("Classes/Functions/PIRSettingsPage/Model"),
                .headerSearchPath("Classes/Functions/PIRSettingsPage/View"),
                .headerSearchPath("Classes/Functions/ScanPage/Controller"),
                .headerSearchPath("Classes/Functions/ScanPage/Model"),
                .headerSearchPath("Classes/Functions/ScanPage/View"),
                .headerSearchPath("Classes/Functions/SelftestPage/Controller"),
                .headerSearchPath("Classes/Functions/SelftestPage/Model"),
                .headerSearchPath("Classes/Functions/SelftestPage/View"),
                .headerSearchPath("Classes/Functions/THSettingsPage/Controller"),
                .headerSearchPath("Classes/Functions/THSettingsPage/Model"),
                .headerSearchPath("Classes/Functions/THSettingsPage/View"),
                .headerSearchPath("Classes/Functions/TabBarPage/Controller"),
                .headerSearchPath("Classes/Functions/UpdatePage/Controller"),
                .headerSearchPath("Classes/Functions/UpdatePage/Model"),
            ],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("CoreBluetooth"),
            ]
        )
    ]
)
