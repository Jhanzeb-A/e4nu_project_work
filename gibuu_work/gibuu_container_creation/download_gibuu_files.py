from pathlib import Path
from playwright.sync_api import sync_playwright, Error

BASE_URL = "https://gibuu.hepforge.org/downloads?f="

FILES = [
    "release2025.tar.gz",
    "buuinput2025.tar.gz",
    "libraries2025_RootTuple.tar.gz"
]

OUTPUT_DIR = Path.cwd()

with sync_playwright() as p:
    browser = p.chromium.launch(headless=False)

    context = browser.new_context(accept_downloads=True)
    page = context.new_page()

    for filename in FILES:
        url = BASE_URL + filename
        output = OUTPUT_DIR / filename

        print(f"Downloading {filename}...")

        with page.expect_download(timeout=180000) as download_info:
            try:
                page.goto(url, wait_until="domcontentloaded")
            except Error as e:
                if "Download is starting" not in str(e):
                    raise

            print("Complete browser verification if requested.")

        download = download_info.value
        download.save_as(str(output))

        print(f"Downloaded to: {output}")

    browser.close()

print("All downloads completed")
