# iOS UI testing tools, compared on one app

The same three UI tests, written three ways, run on the same small SwiftUI app:

- **XCUITest**, Apple's own framework ([DaybookUITests](DaybookUITests/DaybookUITests.swift))
- **Maestro**, YAML flows ([maestro/](maestro/))
- **Appium** with the XCUITest driver and the Python client ([appium/](appium/))

The app is Daybook, a one-screen expense tracker ([Daybook.swift](Daybook/Daybook.swift)). The tests add a coffee and save it, add one and cancel, and save one then undo it. ## Results (December 2026)

Each tool ran 10 times on an M5 Pro Mac mini (macOS VM with 4 cores and 8 GB, Xcode 27, iOS 27 simulator), taking turns, with the simulator erased before every run ([scripts/run-10-each.sh](scripts/run-10-each.sh)):

| | XCUITest | Maestro 2.14.0 | Appium 4.1.0 |
|---|---|---|---|
| Runs passed | 10/10 | 10/10 | 10/10 |
| Time inside the 3 tests (median) | 20 s | 34 s | 74 s |
| Test command after the simulator booted (median) | 100 s | 108 s | 118 s |

Appium starts WebDriverAgent on each freshly erased simulator, which took a median of 47 s per run. With one shared session for all three tests (`APPIUM_SHARED_SESSION=1`), Appium also passed 10/10 and its test command median was 109 s. Raw logs are in [results/](results/).

The test command is timed after the simulator has booted. `scripts/run-10-each.sh` erases the newest iPhone simulator, so run it on a CI machine or a throwaway VM.

On GitHub Actions `macos-26` runners ([workflow](.github/workflows/ui-tests.yml)), counting only jobs that got a runner: XCUITest 8/8, Maestro 4/6, Appium 8/8.

Write-up: https://macbox.ai/guides/ios-ui-testing-tools-compared/

## Run it yourself

On a Mac with Xcode:

```bash
brew install xcodegen && xcodegen
UDID=$(scripts/boot-sim.sh)

# XCUITest
xcodebuild test -scheme Daybook -destination "id=$UDID"

# Maestro
curl -fsSL "https://get.maestro.mobile.dev" | bash
xcodebuild build -scheme Daybook -destination "id=$UDID" -derivedDataPath build
xcrun simctl install "$UDID" build/Build/Products/Debug-iphonesimulator/Daybook.app
maestro --device "$UDID" test maestro/

# Appium
npm install -g appium && appium driver install xcuitest
pip3 install Appium-Python-Client pytest
appium &
APP_PATH=$PWD/build/Build/Products/Debug-iphonesimulator/Daybook.app SIM_UDID=$UDID python3 -m pytest appium/
```

Or fork the repo and run the workflow; standard GitHub-hosted runners are free on public repositories.

## License

MIT
