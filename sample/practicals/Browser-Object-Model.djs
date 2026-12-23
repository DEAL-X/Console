// Chromium-specific object-model smoke test for ChromeDriver and EdgeDriver.
// Run this sample in the ClearScript host after loading the DEAL web library.
// The cross-driver common API test is Browser-Driver.djs.
// File picker checks require browser support, a secure context, and user activation.
use /deal/web;

{
    const anchor = browser open("about:blank");
    const opened = browser open("https://example.com/");

    if (!opened || !opened.id)
        throw new Error("browser.open() did not return a BrowserPage.");

    // BrowserPage combines page identity and document operations; navigation returns the same page.
    if (typeof opened.IsLoaded !== "boolean" || typeof opened.IsCompleted !== "boolean")
        throw new Error("BrowserPage document readiness/completion properties are unavailable.");
    // Opening from a page returns the newly opened page's BrowserWindow.
    const openedWindow = opened.open("about:blank");
    if (!openedWindow || typeof openedWindow.location.href !== "string")
        throw new Error("BrowserPage.open() did not return the opened BrowserWindow.");
    const childPage = browser.page;
    if (!childPage || childPage.id === opened.id)
        throw new Error("BrowserPage.open() did not create a new page.");
    childPage.close();
    opened.activate();

    // Navigation methods return the same BrowserPage for fluent chaining.
    const chainedPage = opened.load("https://example.com/").navigate("https://example.org/").goBack();
    if (chainedPage.id !== opened.id)
        throw new Error("Page navigation did not return the original BrowserPage.");

    const isLoaded = opened.IsLoaded;
    const isCompleted = opened.IsCompleted;
    const documentHtml = opened.GetDocumentHtml();
    if (typeof documentHtml !== "string" || !documentHtml.includes("Example Domain"))
        throw new Error("BrowserPage.GetDocumentHtml() did not return the loaded document.");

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

    const pages = browser.pages;
    if (!Array.isArray(pages) && typeof pages.count !== "number")
        throw new Error("browser.pages did not return a synchronous collection.");

    const fetched = browser.pages.get(opened.id);
    if (fetched.id !== opened.id)
        throw new Error("browser.pages.get() returned the wrong page.");

    fetched.activate();
    if (browser.page.id !== fetched.id)
        throw new Error("browser.page did not follow BrowserPage.activate().");

    // load() replaces the document; navigate() adds a history entry.
    browser.page.load("https://example.com/");
    browser.page.navigate("https://example.org/");
    browser.page.goBack();

    // Closing the current page should make the newly selected page current.
    browser.page.close();
    if (!browser.page || browser.page.id !== anchor.id)
        throw new Error("browser.page did not refer to the page selected after closing the current page.");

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
        pageCountBeforeClose: pages.count || pages.length,
        browserVersion: String(version),
        isLoaded: isLoaded,
        isCompleted: isCompleted
    };

    // Optional manual checks. These invoke Chromium's native file pickers.
    // const selected = browser.page.OpenFiles(JSON.stringify({ multiple: true }));
    // const fileInfo = selected[0].GetFile();
    // const saveHandle = browser.page.SaveFile(JSON.stringify({ suggestedName: "deal-output.txt" }));
    // saveHandle.WriteText("Created through the native File System Access API.");
}