// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
// browser.page is now available immediately (auto-creates a page if needed).
use /deal/web;
use /deal/data/local;
use /console/snippet;
{
    let path be temporary path "test.html";
    local write(path, "<html><head><title>Test</title></head><body>Test HTML File</body></html>");

    load (path);
    const title be browser window document title;

    if (title !== "Test")
        throw new Error("The selected browser did not load the local file. Expected 'Test', got: " + title);

    Print {
        url: browser page url,
        title: title,
        loaded: browser.page.IsLoaded,
        completed: browser.page.IsCompleted
    };
}