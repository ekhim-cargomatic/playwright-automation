import os
import time
import json
import requests
from appium import webdriver
from appium.options.android import UiAutomator2Options
from helpers.config_loader import load_config


def launch_android_session():
    # Load configuration
    env = os.getenv("ENV", "dev")
    config = load_config(env)
    android_config = config.get("android", {})

    options = UiAutomator2Options()
    options.set_capability("platformName", "Android")
    options.set_capability("deviceName", android_config.get("deviceName", "emulator-5554"))
    options.set_capability("automationName", android_config.get("automationName", "UiAutomator2"))
    options.set_capability("appPackage", android_config.get("appPackage"))
    options.set_capability("appActivity", android_config.get("appActivity"))

    if android_config.get("app"):
        app_path = os.path.abspath(android_config["app"])
        options.set_capability("app", app_path)

    # Launch session (used by Appium Inspector)
    print("🚀 Launching session with Appium...")
    driver = webdriver.Remote("http://localhost:4723", options=options)
    print("✅ Session started. You can now use Appium Inspector to inspect UI.")
    os.system("open -a 'Appium Inspector'")

    # Keep session alive
    try:
        while True:
            print("⏳ Waiting... Press CTRL+C to quit.")
            time.sleep(5)
    except KeyboardInterrupt:
        print("🛑 Stopping session...")
        driver.quit()


if __name__ == "__main__":
    launch_android_session()
