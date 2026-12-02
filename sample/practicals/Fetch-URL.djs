// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use deal/web;

(async function () {
    const response = await fetch("example.com");
    if (!(response instanceof Response))
        throw new Error("fetch did not return a Response.");
    if (typeof response.status !== "number")
        throw new Error("Response.status is missing.");
    if (!response.url.startsWith("http://example.com"))
        throw new Error("The path provider did not normalize the incomplete hostname.");

    const text = await response.text();
    if (typeof text !== "string")
        throw new Error("Response.text() did not return a string.");

    return { status: response.status, ok: response.ok, length: text.length, url: response.url };
})();
