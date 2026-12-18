# iOS UI testing tools, compared on one app

The same three UI tests, written three ways, run on the same small SwiftUI app:

- **XCUITest**, Apple's own framework ([DaybookUITests](DaybookUITests/DaybookUITests.swift))
- **Maestro**, YAML flows ([maestro/](maestro/))
- **Appium** with the XCUITest driver and the Python client ([appium/](appium/))

The app is Daybook, a one-screen expense tracker ([Daybook.swift](Daybook/Daybook.swift)). The tests add a coffee and save it, add one and cancel, and save one then undo it. Each tool runs 10 times on GitHub Actions macOS runners ([workflow](.github/workflows/ui-tests.yml)), and the summary job prints how many runs passed and the median test time.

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
