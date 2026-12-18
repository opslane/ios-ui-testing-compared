import os
import pytest
from appium import webdriver
from appium.options.ios import XCUITestOptions

BUNDLE_ID = "com.opslane.examples.Daybook"
# APPIUM_SHARED_SESSION=1 opens one Appium session for all tests and restarts
# the app between them. Without it, every test gets its own session, which is
# slower but fully isolated.
SHARED = os.environ.get("APPIUM_SHARED_SESSION") == "1"


def _new_driver():
    options = XCUITestOptions()
    options.app = os.environ["APP_PATH"]
    options.udid = os.environ["SIM_UDID"]
    options.wda_launch_timeout = 300_000
    # The simulator is already booted and nobody is watching it. Without this,
    # Appium opens the Simulator window and can time out waiting for a boot.
    options.is_headless = True
    return webdriver.Remote("http://127.0.0.1:4723", options=options)


@pytest.fixture(scope="session")
def shared_driver():
    if not SHARED:
        yield None
        return
    d = _new_driver()
    yield d
    d.quit()


@pytest.fixture
def driver(shared_driver):
    if shared_driver is not None:
        shared_driver.terminate_app(BUNDLE_ID)
        shared_driver.activate_app(BUNDLE_ID)
        yield shared_driver
        return
    d = _new_driver()
    yield d
    d.quit()
