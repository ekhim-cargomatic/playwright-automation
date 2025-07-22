# ⭐️️ Appium Behave Test Framework

This framework supports testing both native and hybrid mobile applications using Appium with Python and Behave (BDD-style testing).

---

## Requirements

Install Python dependencies:

```bash
pip install -r requirements.txt
```

Install Appium (if not already installed):

```bash
npm install -g appium
```

---

##  Configuration

Set up your test environment in `config/config.dev.json`:

```json
{
  "platform": "android",
  "deviceName": "emulator-5554",
  "app": "/path/to/your/app.apk",
  "appPackage": "com.example.package",
  "appActivity": "com.example.MainActivity"
}
```

Switch environment with:

```bash
export ENV=dev
```

---

## Start Appium & Run Tests Automatically

You can use the included helper script to install Appium (if needed), start the server, and run tests.

### 📄 `start_appium.sh`

```bash
#!/bin/bash

# Check for Appium installation
if ! command -v appium &> /dev/null; then
  echo "❌ Appium is not installed. Installing globally with npm..."
  npm install -g appium
else
  echo "✅ Appium is already installed."
fi

# Start Appium server if not running
if lsof -i :4723 | grep LISTEN > /dev/null; then
  echo "✅ Appium server is already running on port 4723"
else
  echo "🚀 Starting Appium server..."
  nohup appium > appium.log 2>&1 &
  sleep 5
fi

# Run tests with @smoke tag
if [ "$1" == "run" ]; then
  echo "▶️ Running behave tests..."
  behave -t @smoke
fi
```

### Usage

```bash
chmod +x start_appium.sh
./start_appium.sh         # Just install & start Appium
./start_appium.sh run     # Also runs the tests
```

---

## Running Tests

Run all tests:

```bash
behave
```

Run a specific tag:

```bash
behave -t @smoke
```

Run specific scenario or feature:

```bash
behave features/login.feature:10
```

---

## UI Inspection for Locators

You can launch the Appium Inspector to inspect elements and find locators.

Start Appium server first, then run:

```bash
python -m helpers.launch_inspector
```

Then open [Appium Inspector](https://github.com/appium/appium-inspector) and connect to `http://localhost:4723`.

---

## Reports

Install HTML formatter:

```bash
pip install behave-html-formatter
```

Generate report:

```bash
behave -f behave_html_formatter:HTMLFormatter -o reports/report.html
```

---

Happy testing! 🚀
