// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
// browser.Tab is now available immediately (auto-creates a tab if needed).
use deal/web;

(async function () {
    browser.Navigate("https://example.org/");
    const url = browser.Tab.Url;

    if (typeof url !== "string" || !url.includes("example.org"))
        throw new Error("browser.Tab.Navigate() did not navigate the current tab.");

    return { url: url };
})();
