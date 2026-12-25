// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use /deal/web;
{
    const page = browser.open("www.example.com");
    const title = page.window.document.title;
    const url = page.window.location.href;

    if (typeof title !== "string" || !title)
        throw new Error("The document title property did not return a synchronous string.");
    if (typeof url !== "string" || !url.includes("example.com"))
        throw new Error("The location href property did not return a synchronous URL.");

    Print {
        url: page.url,
        title: title,
        pageId: page.id,
        loaded: page.IsLoaded,
        completed: page.IsCompleted
    };
}