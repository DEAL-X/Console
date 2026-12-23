// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
// browser.tab is now available immediately (auto-creates a tab if needed).
use /deal/web;
{
    browser navigate("https://example.org/");
    const tab = browser.tab;
    const url = tab url;
    const isLoaded = tab IsLoaded;
    const isCompleted = tab IsCompleted;

    if (typeof url !== "string" || !url.includes("example.org"))
        throw new Error("browser.tab navigate() did not navigate the current tab.");

    Print { url: url, loaded: isLoaded, completed: isCompleted };
}