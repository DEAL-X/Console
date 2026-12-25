// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use /deal/web;

Will loadAsync("http://mimfa.net");
then begin:
    Log success ("finished; current page completed: " + browser.page.IsCompleted);
end;
otherwise Log error argument;