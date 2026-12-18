import os
import pytest
from appium import webdriver
from appium.options.ios import XCUITestOptions


@pytest.fixture
def driver():
    options = XCUITestOptions()
    options.app = os.environ["APP_PATH"]
    options.udid = os.environ["SIM_UDID"]
    options.wda_launch_timeout = 300_000
    # The simulator is already booted and nobody is watching it. Without this,
    # Appium opens the Simulator window and can time out waiting for a boot.
    options.is_headless = True
    d = webdriver.Remote("http://127.0.0.1:4723", options=options)
    yield d
    d.quit()
