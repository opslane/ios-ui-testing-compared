#!/bin/zsh -l
# On a Mac with Xcode, from the repo root: install the three tools once, then run
# each tool 10 times, taking turns, each run on a freshly erased simulator.
# Results go to ~/results (results.jsonl has one line per run).
# WARNING: this erases the simulator that scripts/boot-sim.sh picks (the newest
# iPhone). Run it on a CI machine or a throwaway VM, not your own Mac.
cd "$(dirname "$0")/.."
export PATH=/opt/homebrew/opt/node@24/bin:/opt/homebrew/opt/openjdk@17/bin:$HOME/.maestro/bin:$PATH
export MAESTRO_CLI_NO_ANALYTICS=1
mkdir -p ~/results; R=~/results
log() { echo "$(date -u +%H:%M:%S) $*" | tee -a $R/progress.log; }

log setup start
{ brew install xcodegen && xcodegen; } > $R/setup-xcodegen.log 2>&1 || { log xcodegen failed; exit 1; }
UDID=$(scripts/boot-sim.sh) || { log boot failed; exit 1; }
log sim $UDID
{ time xcodebuild build-for-testing -scheme Daybook -destination "id=$UDID" -derivedDataPath build -quiet; } > $R/setup-build.log 2>&1 || { log build failed; exit 1; }
APP=$PWD/build/Build/Products/Debug-iphonesimulator/Daybook.app
{ time (curl -fsSL https://get.maestro.mobile.dev | bash); } > $R/setup-maestro.log 2>&1 || { log maestro install failed; exit 1; }
{ time (npm i -g appium && appium driver install xcuitest && pip3 install --break-system-packages Appium-Python-Client pytest); } > $R/setup-appium.log 2>&1 || { log appium install failed; exit 1; }
appium > $R/appium-server.log 2>&1 &
log setup done

fresh_sim() {
  xcrun simctl shutdown $UDID >/dev/null 2>&1; xcrun simctl erase $UDID && xcrun simctl boot $UDID && xcrun simctl bootstatus $UDID -b >/dev/null
}
for run in $(seq 1 10); do
  for tool in xcuitest maestro appium; do
    fresh_sim || { log "$tool-$run sim reset failed"; continue; }
    case $tool in
      xcuitest) cmd=(xcodebuild test-without-building -scheme Daybook -destination "id=$UDID" -derivedDataPath build) ;;
      maestro)  xcrun simctl install $UDID $APP; cmd=(maestro --device $UDID test maestro/) ;;
      appium)   cmd=(env APP_PATH=$APP SIM_UDID=$UDID python3 -m pytest -v appium/) ;;
    esac
    s=$(python3 -c 'import time;print(time.time())')
    "${cmd[@]}" > $R/$tool-$run.log 2>&1; rc=$?
    e=$(python3 -c 'import time;print(time.time())')
    secs=$(python3 -c "print(round($e-$s,1))")
    echo "{\"tool\":\"$tool\",\"run\":$run,\"seconds\":$secs,\"passed\":$([ $rc = 0 ] && echo true || echo false)}" >> $R/results.jsonl
    log "$tool-$run rc=$rc ${secs}s"
  done
done
log all done
