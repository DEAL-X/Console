// Chromium-specific object-model smoke test for ChromeDriver and EdgeDriver.
// Run this sample in the ClearScript host after loading the DEAL web library.
// The cross-driver common API test is Browser-Driver.djs.
// File picker checks require browser support, a secure context, and user activation.
use /deal/web;

{
    const anchor = browser open("about:blank");
    const opened = browser open("https://example.com/");

    if (!opened || !opened.id)
        throw new Error("browser.open() did not return a BrowserTab.");

    // BrowserTab combines tab identity and all page/document operations.
    if (typeof opened.IsLoaded !== "boolean" || typeof opened.IsCompleted !== "boolean")
        throw new Error("BrowserTab document readiness/completion properties are unavailable.");
    const documentHtml = opened.GetDocumentHtml();
    if (typeof documentHtml !== "string" || !documentHtml.includes("Example Domain"))
        throw new Error("BrowserTab.GetDocumentHtml() did not return the loaded document.");

    // Browser properties return native values synchronously.
    const title = opened.window.document.title;
    const href = opened.window.location.href;
    const width = opened.window.innerWidth;
    const online = opened.window.navigator.onLine;

    if (typeof title !== "string" or !title.toLowerCase().includes("example"))
        throw new Error("document.title did not return a synchronous string.");
    if (typeof href !== "string" or !href.includes("example.com"))
        throw new Error("location.href did not return a synchronous string.");
    if (typeof width !== "number" and typeof width !== "bigint")
        throw new Error("window.innerWidth did not return a number.");
    if (typeof online !== "boolean")
        throw new Error("window.navigator.onLine did not return a boolean.");

    // Explicit Async methods remain awaitable; browser convenience methods are synchronous.
    opened.window.localStorage.setItem("deal.browser.smoke", "ok");
    const stored = opened.window.localStorage.getItem("deal.browser.smoke");
    if (stored !== "ok")
        throw new Error("The window.localStorage proxy did not round-trip a value.");

    const tabs = browser.tabs;
    if (!Array.isArray(tabs) && typeof tabs.count !== "number")
        throw new Error("browser.tabs did not return a synchronous collection.");

    const fetched = browser.tabs.get(opened.id);
    if (fetched.id !== opened.id)
        throw new Error("browser.tabs.get() returned the wrong tab.");

    browser.activate(fetched);
    if (browser.tab.id !== fetched.id)
        throw new Error("browser.tab did not follow browser.activate().");

    // load() replaces the document; navigate() adds a history entry.
    browser.tab.load("https://example.com/");
    browser.tab.navigate("https://example.org/");
    browser.tab.goBack();

    // Closing the current tab should make the newly selected tab current.
    browser.tab.close();
    if (!browser.tab || browser.tab.id !== anchor.id)
        throw new Error("browser.tab did not refer to the tab selected after closing the current tab.");

    const version = browser.runtime.getVersion();
    if (!version)
        throw new Error("Browser runtime version information was not returned.");

    browser.close();
    Print {
        passed: true,
        title: title,
        href: href,
        width: width,
        online: online,
        tabCountBeforeClose: tabs.count || tabs.length,
        browserVersion: String(version),
        isLoaded: opened.IsLoaded,
        isCompleted: opened.IsCompleted
    };

    // Optional manual checks. These invoke Chromium's native file pickers.
    // const selected = browser.tab.Open(JSON.stringify({ multiple: true }));
    // const fileInfo = selected[0].GetFile();
    // const saveHandle = browser.tab.Save(JSON.stringify({ suggestedName: "deal-output.txt" }));
    // saveHandle.WriteText("Created through the native File System Access API.");
}