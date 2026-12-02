// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
// browser.Tab is now available immediately (auto-creates a tab if needed).
use deal/web;
use deal/data/local;
use console/snippet;

(async function () {
    let path = temporary path "test.html";
    local write(path, "<html><head><title>Test</title></head><body>Test HTML File</body></html>");

    browser.Load(path);
    const title = browser.Tab.Window.Document.Title;

    if (title !== "Test")
        throw new Error("The selected browser did not load the local file. Expected 'Test', got: " + title);

    return { url: browser.Tab.Url, title: title };
})();
