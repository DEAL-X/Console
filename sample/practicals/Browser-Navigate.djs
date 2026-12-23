// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
// browser.page is now available immediately (auto-creates a page if needed).
use /deal/web;
{
    browser.page navigate("https://example.org/");
    const page = browser.page;
    const url = page url;
    const isLoaded = page IsLoaded;
    const isCompleted = page IsCompleted;

    if (typeof url !== "string" || !url.includes("example.org"))
        throw new Error("browser.page navigate() did not navigate the current page.");

    Print { url: url, loaded: isLoaded, completed: isCompleted };
}