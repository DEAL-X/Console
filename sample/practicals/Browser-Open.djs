// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use deal/web;

(async function () {
    const tab = browser.Open("example.com");
    const title = tab.Window.Document.Title;
    const url = tab.Window.Location.Href;

    if (typeof title !== "string" || !title)
        throw new Error("The document title property did not return a synchronous string.");
    if (typeof url !== "string" || !url.includes("example.com"))
        throw new Error("The location href property did not return a synchronous URL.");

    return { url: tab.Url, title: title, tabId: tab.Id };
})();
