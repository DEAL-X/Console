// Cross-driver smoke test for the common browser/session API.
// Run once with ChromeDriver, EdgeDriver, and FirefoxDriver selected by the .NET host.
// Requires no external website; data: URLs keep the test self-contained.
use /deal/web;
{
    if (!browser)
        throw new Error("A configured DEAL browser provider is required.");

    const driverName be String(browser driver name);
    const initialTab be browser.tab;
    const openedTab = browser open "data:text/html,%3Ctitle%3EDEAL%20driver%20smoke%3C/title%3E%3Ch1%3Edriver%20smoke%3C/h1%3E";

    if (!openedTab)
        throw new Error(driverName + " did not open a new tab.");
    if (String(openedTab.title) !== "DEAL driver smoke")
        throw new Error(driverName + " did not expose the new page title.");

    openedTab navigate("data:text/html,%3Ctitle%3EDEAL%20driver%20navigated%3C/title%3E%3Cp%3Ecommon%20navigation%3C/p%3E");
    if (String(openedTab title) !== "DEAL driver navigated")
        throw new Error(driverName + " did not navigate the page.");
    if (typeof openedTab.IsLoaded !== "boolean" || typeof openedTab.IsCompleted !== "boolean")
        throw new Error(driverName + " did not expose BrowserTab completion properties.");

    if (not browser.tabs or typeof browser.tabs.count !== "number" or browser.tabs.count < 1)
        throw new Error(driverName + " did not return the browser.tab collection.");

    if (!browser activate(openedTab))
        throw new Error(driverName + " could not activate the test tab.");
    if (!browser.tab or browser.tab.id is not equals openedTab.id)
        throw new Error(driverName + " did not update the current-tab reference after activation.");

    if (!openedTab.close())
        throw new Error(driverName + " could not close the test tab.");

    const currentTab = browser.tab;
    if (!currentTab)
        throw new Error(driverName + " did not resolve a currentTab tab after closing the active tab.");

    Print {
        driver: driverName,
        initialTabId: initialTab ? initialTab id : null,
        closedTabId: openedTab id,
        currentTabId: currentTab.id,
        tabCountAfterClose: browser.tabs count,
        isLoaded: currentTab.IsLoaded,
        isCompleted: currentTab.IsCompleted
    };
}