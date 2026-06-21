import Darwin

guard #available(macOS 14.2, *) else {
    print("⚠️ SystemAudioInputDevice requires macOS 14.2 or newer.")
    exit(1)
}

let command = Command(arguments: CommandLine.arguments)
switch command {
case .install:
    install()
case .uninstall:
    uninstall()
}

enum Command {
    case install
    case uninstall

    init(arguments: [String]) {
        switch arguments.dropFirst().first {
        case nil, "install":
            self = .install
        case "uninstall":
            self = .uninstall
        default:
            print("Usage: SystemAudioInputDevice install | uninstall")
            exit(64)
        }
    }
}
