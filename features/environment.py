from appium import webdriver
from appium.options.android import UiAutomator2Options
from appium.options.ios import XCUITestOptions
from helpers.config_loader import load_config
from helpers.app_fetcher import fetch_latest_app_build
import os


def before_all(context):
    env = os.getenv("ENV", "dev")
    context.config_data = load_config(env)
    fetch_latest_app_build(context)  # download latest build from Expo
    initialize_appium_driver(context)


def initialize_appium_driver(context):
    platform = context.config_data["platform"].lower()
    platform_config = context.config_data.get(platform)

    if not platform_config:
        raise ValueError(f"Missing config section for platform '{platform}'")

    if platform == "android":
        options = UiAutomator2Options()
        if platform_config.get("appPackage"):
            options.set_capability("appPackage", platform_config["appPackage"])
        if platform_config.get("appActivity"):
            options.set_capability("appActivity", platform_config["appActivity"])
    elif platform == "ios":
        options = XCUITestOptions()
        if platform_config.get("bundleId"):
            options.set_capability("bundleId", platform_config["bundleId"])
        if platform_config.get("xcodeOrgId"):
            options.set_capability("xcodeOrgId", platform_config["xcodeOrgId"])
        if platform_config.get("xcodeSigningId"):
            options.set_capability("xcodeSigningId", platform_config["xcodeSigningId"])
        if platform_config.get("udid"):
            options.set_capability("udid", platform_config["udid"])
        options.set_capability("showXcodeLog", True)
        options.set_capability("useNewWDA", True)
    else:
        raise ValueError("Unsupported platform: must be 'android' or 'ios'")

    options.set_capability("platformName", "iOS" if platform == "ios" else "Android")
    options.set_capability("deviceName", platform_config["deviceName"])
    options.set_capability("automationName", platform_config.get("automationName", options.__class__.__name__.replace("Options", "")))

    # Resolve app path
    if platform_config.get("app"):
        app_path = os.path.abspath(platform_config["app"])
        if not os.path.exists(app_path):
            raise FileNotFoundError(f"App not found at: {app_path}")
        options.set_capability("app", app_path)
    else:
        options.set_capability("bundleId", platform_config["bundleId"])

    context.driver = webdriver.Remote("http://localhost:4723", options=options)
    context.base_url = context.config_data.get("base_url")
    context.credentials = context.config_data.get("credentials", {})


def after_all(context):
    if hasattr(context, "driver"):
        context.driver.quit()
