import Foundation

@main
@MainActor
struct SystemActionTests {
    static var failures = 0
    static var passes = 0

    static func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
        if condition() {
            passes += 1
        } else {
            failures += 1
            print("FAIL: \(message)")
        }
    }

    static func main() {
        let actions = SystemActionCatalog.all
        expect(actions.count == 35, "catalog contains all 35 agreed actions")
        expect(actions.map(\.id) == SystemAction.ID.allCases, "catalog covers every ID once")
        expect(Set(actions.map { $0.name.lowercased() }).count == actions.count, "names are unique")
        expect(actions.allSatisfy { !$0.name.isEmpty }, "names are non-empty")
        expect(actions.allSatisfy { !$0.sfSymbol.isEmpty }, "symbols are non-empty")

        for action in actions {
            expect(
                SystemActionCatalog.action(forEntryID: action.entryID) == action,
                "\(action.id.rawValue) round-trips through its entry ID")
            expect(
                action.entryID == "system-action:" + action.id.rawValue,
                "\(action.id.rawValue) is namespaced")
        }

        let confirmed: Set<SystemAction.ID> = [
            .restart, .shutDown, .logOut, .emptyTrash, .quitAllApps
        ]
        expect(
            Set(actions.filter { $0.confirmation != .none }.map(\.id)) == confirmed,
            "only the agreed disruptive actions require confirmation")
        for action in actions {
            switch action.confirmation {
            case .required(let title, let message), .followsFinder(let title, let message):
                expect(
                    !title.isEmpty && !message.isEmpty,
                    "\(action.id.rawValue) carries confirmation copy")
            case .none, .computed:
                continue
            }
        }
        expect(
            actions.filter { if case .followsFinder = $0.confirmation { true } else { false } }
                .map(\.id) == [.emptyTrash],
            "only Empty Trash defers its confirmation to Finder's own preference")
        expect(
            SystemActionCatalog.action(id: .quitAllApps).confirmation == .computed,
            "Quit All builds its own copy from the target count")
        expect(
            SystemActionCatalog.all.allSatisfy { SystemActionCatalog.action(id: $0.id) == $0 },
            "every action round-trips through its ID")
        expect(
            SystemActionCatalog.action(forEntryID: "system-action:unknown") == nil,
            "unknown entry IDs are rejected")
        expect(
            !actions.contains { $0.id.rawValue == "quit-all-apps-except-frontmost" },
            "Quit All Except Frontmost remains out of scope")

        let microphone = SystemActionCatalog.action(id: .toggleMicrophoneMute)
        expect(microphone.name == "Toggle Microphone Mute", "microphone mute has its own launcher row")
        expect(microphone.sfSymbol == "mic.slash.fill", "microphone mute uses a microphone glyph")
        expect(
            microphone.entryID == "system-action:toggle-microphone-mute",
            "microphone mute has a stable identity separate from output mute")
        expect(microphone.confirmation == .none, "microphone mute runs directly from a global hotkey")

        let laptop = CGSize(width: 1512, height: 982)
        let monitor = CGSize(width: 2560, height: 1440)
        let side = DisplayArrangement.side.origins(builtIn: laptop, external: monitor, builtInIsMain: true)
        expect(
            side.builtIn == .zero && side.external == CGPoint(x: 1512, y: -458),
            "side keeps the main laptop at the origin with the monitor bottom-aligned to its right")
        let sideMonitorMain = DisplayArrangement.side.origins(
            builtIn: laptop, external: monitor, builtInIsMain: false)
        expect(
            sideMonitorMain.external == .zero && sideMonitorMain.builtIn == CGPoint(x: -1512, y: 458),
            "side keeps a main monitor at the origin with the laptop to its left")
        let reverse = DisplayArrangement.sideReverse.origins(
            builtIn: laptop, external: monitor, builtInIsMain: false)
        expect(
            reverse.external == .zero && reverse.builtIn == CGPoint(x: 2560, y: 458),
            "reverse puts the laptop right of the monitor")
        let vertical = DisplayArrangement.vertical.origins(
            builtIn: laptop, external: monitor, builtInIsMain: true)
        expect(
            vertical.builtIn == .zero && vertical.external == CGPoint(x: -524, y: -1440),
            "vertical centres the monitor above the laptop")

        print("\(passes) passed, \(failures) failed")
        if failures > 0 { exit(1) }
    }
}
