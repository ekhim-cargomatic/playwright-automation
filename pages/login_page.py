from appium.webdriver.common.appiumby import AppiumBy
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC

class LoginPage:
    def __init__(self, driver, config_data):
        self.driver = driver
        self.config = config_data
        self.wait = WebDriverWait(driver, 10)

    def assert_login_screen(self):
        self.wait.until(EC.presence_of_element_located((AppiumBy.ACCESSIBILITY_ID, "username")))

    def login_with_role(self, role):
        creds = self.config["credentials"].get(role)
        self.enter_username(creds["username"])
        self.enter_password(creds["password"])
        self.tap_login()

    def enter_username(self, username):
        el = self.wait.until(EC.presence_of_element_located((AppiumBy.ACCESSIBILITY_ID, "username")))
        el.send_keys(username)

    def enter_password(self, password):
        el = self.wait.until(EC.presence_of_element_located((AppiumBy.ACCESSIBILITY_ID, "password")))
        el.send_keys(password)

    def tap_login(self):
        self.wait.until(EC.element_to_be_clickable((AppiumBy.ACCESSIBILITY_ID, "loginBtn"))).click()

    def assert_dashboard_loaded(self):
        self.wait.until(EC.presence_of_element_located((AppiumBy.ACCESSIBILITY_ID, "dashboard")))
