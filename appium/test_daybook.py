from appium.webdriver.common.appiumby import AppiumBy
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait


def tap(driver, id):
    # Appium doesn't wait for the app on its own; without this, the first tap
    # can run before the app is back on screen.
    WebDriverWait(driver, 10).until(
        EC.element_to_be_clickable((AppiumBy.ACCESSIBILITY_ID, id))
    ).click()


def total(driver):
    return driver.find_element(AppiumBy.ACCESSIBILITY_ID, "total").get_attribute("label")


def test_add_coffee(driver):
    tap(driver, "add")
    tap(driver, "save")
    assert total(driver) == "$184.50"
    assert driver.find_elements(AppiumBy.ACCESSIBILITY_ID, "Coffee")
    driver.save_screenshot("appium-add-coffee.png")


def test_cancel(driver):
    tap(driver, "add")
    tap(driver, "cancel")
    assert total(driver) == "$178.50"
    assert driver.find_elements(AppiumBy.ACCESSIBILITY_ID, "add")


def test_undo(driver):
    tap(driver, "add")
    tap(driver, "save")
    tap(driver, "undo")
    assert total(driver) == "$178.50"
    assert not driver.find_elements(AppiumBy.ACCESSIBILITY_ID, "Coffee")
