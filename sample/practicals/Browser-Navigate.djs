// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
// browser.tab is now available immediately (auto-creates a tab if needed).
use /deal/web;
{
    browser navigate("https://example.org/");
    const url = browser tab url;

    if (typeof url !== "string" || !url.includes("example.org"))
        throw new Error("browser.tab navigate() did not navigate the current tab.");

    Print { url: url };
}