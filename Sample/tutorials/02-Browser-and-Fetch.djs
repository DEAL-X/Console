// Tutorial 02: Browser control and the Fetch-compatible API.
// Learning notes: browser objects and Fetch are host services, not local arrays.
// Run only with the Console browser prerequisite configured; compare synchronous calls with Async variants.
// Browser navigation, Fetch, and buffered response-body readers are synchronous by default.

Use /deal/core;
Use /deal/web;

// Open returns a BrowserTab immediately. The host's default driver is Chrome.
Consider tab be browser open https://example.com/;
Consider pageTitle be tab Title;
Consider pageUrl be tab Url;
Consider documentReady be tab IsLoaded;
Consider pageCompleted be tab IsCompleted;
Consider documentText be tab GetDocumentText();
Consider firstHeading be tab Window Document QuerySelector "h1";
Print { loaded: documentReady, completed: pageCompleted, documentLength: documentText.length };

// Browser convenience methods are synchronous.
tab Navigate https://example.org/;
tab GoBack();

// Fetch and response-body readers return their values directly.
Consider response be fetch https://example.com/;
If response ok,
    Consider html be response text();
    Print html;
Otherwise,
    Log error "The request failed with status " + response status;
