// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use deal/web;
use console/snippet;

(async function () {
    let path = temporary path "test.html";
    local write (path, "<html><head><title>Test</title></head><body>Test HTML File</body></html>");
    const response = await fetch(path);
    if (!response.ok)
        throw new Error("Local file fetch failed: " + response.status);

    const html = await response.text();
    if (!html.includes("DEAL local path test"))
        throw new Error("The local file contents were not returned.");

    return { url: response.url, status: response.status, length: html.length };
})();
