import os
import time
import requests

def fetch_latest_eas_build_url(owner, slug, platform, token):
    url = f"https://api.expo.dev/v2/projects/{owner}/{slug}/builds?limit=1&platform={platform}"
    headers = {"Authorization": f"Bearer {token}"}

    for attempt in range(3):
        resp = requests.get(url, headers=headers, timeout=30)
        if resp.status_code == 200:
            data = resp.json()
            if data.get("data"):
                return data["data"][0]["artifacts"]["buildUrl"]
            else:
                print(f"⚠️ No builds found for platform '{platform}' via listing API.")
                return None
        elif resp.status_code == 404:
            print(f"❌ Project or builds not found for {owner}/{slug} on platform {platform}")
            return None
        else:
            print(f"🔁 Retry {attempt+1}/3 - Unexpected response ({resp.status_code})")
            time.sleep(2)
    resp.raise_for_status()

def fetch_build_url_by_id(build_id, token):
    url = f"https://api.expo.dev/builds/{build_id}"
    headers = {"Authorization": f"Bearer {token}"}

    resp = requests.get(url, headers=headers)
    if resp.status_code == 404:
        raise ValueError(f"Build ID '{build_id}' not found.")
    resp.raise_for_status()

    return resp.json()["artifacts"]["buildUrl"]

def fetch_latest_app_build(context):
    cfg = context.config_data
    platform = cfg["platform"].upper()
    expo = cfg.get("expo", {})
    platform_cfg = cfg.get(platform, {})

    token = expo.get("token") or os.getenv("EXPO_TOKEN")
    owner = expo.get("owner")
    slug = expo.get("app_slug")
    build_id = expo.get("build_id")

    if not all([token, owner, slug]):
        raise ValueError("Expo config is missing token, owner, or app_slug.")

    # Try getting latest via project listing
    build_url = fetch_latest_eas_build_url(owner, slug, platform, token)

    # Fallback to manual build ID if no recent builds
    if not build_url:
        if not build_id:
            raise ValueError("No builds found via API and no 'build_id' provided.")
        build_url = fetch_build_url_by_id(build_id, token)

    # Determine output path and download
    ext = "apk" if platform == "android" else "app"
    out_path = os.path.abspath(f"downloads/latest.{ext}")
    os.makedirs("downloads", exist_ok=True)

    print(f"⬇️ Downloading build from: {build_url}")
    with requests.get(build_url, stream=True) as r:
        r.raise_for_status()
        with open(out_path, "wb") as f:
            for chunk in r.iter_content(8192):
                f.write(chunk)

    # Patch app path into platform config for test execution
    platform_cfg["app"] = out_path
    print(f"✅ App downloaded and set at: {out_path}")
