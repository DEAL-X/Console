// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use deal/web;

(async function () {
    const request = new Request("https://example.com/", {
        method: "POST",
        body: "DEAL"
    });
    const clone = request.clone();
    const originalText = request.text();
    const cloneText = clone.text();

    let cloneAfterConsumeRejected = false;
    try {
        request.clone();
    } catch (error) {
        cloneAfterConsumeRejected = error instanceof TypeError;
    }

    if (originalText !== "DEAL" || cloneText !== "DEAL" || !cloneAfterConsumeRejected)
        throw new Error("Request body lifecycle validation failed.");

    return { originalText, cloneText, cloneAfterConsumeRejected };
})();
