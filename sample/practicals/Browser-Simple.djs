// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use /deal/web;

Will loadAsync("http://mimfa.net");
then begin:
    Log success ("finished; current tab completed: " + browser.tab.IsCompleted);
end;
otherwise Log error argument;