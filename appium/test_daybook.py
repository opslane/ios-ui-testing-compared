from appium.webdriver.common.appiumby import AppiumBy


def tap(driver, id):
    driver.find_element(AppiumBy.ACCESSIBILITY_ID, id).click()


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
