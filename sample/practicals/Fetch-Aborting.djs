// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use /deal/core;
use /deal/web;

(async function() {
    const controller = new AbortController();
    const pending = fetchAsync("https://example.com/", {
        signal: controller.signal,
        timeout: 0
    });
    controller.abort();

    try {
        await pending;
    } catch (error) {
        if (error && error.name === "AbortError")
            return { aborted: true };
        throw error;
    }

    throw new Error("An aborted Fetch request unexpectedly completed.");
})();