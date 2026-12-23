// Tutorial 02: Browser control and the Fetch-compatible API.
// Learning notes: browser objects and Fetch are host services, not local arrays.
// Run only with the Console browser prerequisite configured; compare synchronous calls with Async variants.
// Browser navigation, Fetch, and buffered response-body readers are synchronous by default.

Use /deal/core;
Use /deal/web;

// Open returns a BrowserPage immediately. The host's default driver is Chrome.
Consider page be browser open https://example.com/;
Consider pageTitle be page Title;
Consider pageUrl be page Url;
Consider documentReady be page IsLoaded;
Consider pageCompleted be page IsCompleted;
Consider documentText be page GetDocumentText();
Consider firstHeading be page Window Document QuerySelector "h1";
Print { loaded: documentReady, completed: pageCompleted, documentLength: documentText.length };

// BrowserPage navigation methods are synchronous.
page Navigate https://example.org/;
page GoBack();

// Fetch and response-body readers return their values directly.
Consider response be fetch https://example.com/;
If response ok,
    Consider html be response text();
    Print html;
Otherwise,
    Log error "The request failed with status " + response status;
