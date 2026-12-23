// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use /deal/web;
{
    const tab = browser.open("www.example.com");
    const title = tab.window.document.title;
    const url = tab.window.location.href;

    if (typeof title !== "string" || !title)
        throw new Error("The document title property did not return a synchronous string.");
    if (typeof url !== "string" || !url.includes("example.com"))
        throw new Error("The location href property did not return a synchronous URL.");

    Print {
        url: tab.url,
        title: title,
        tabId: tab.id,
        loaded: tab.IsLoaded,
        completed: tab.IsCompleted
    };
}