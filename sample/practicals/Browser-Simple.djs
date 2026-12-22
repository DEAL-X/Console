// Run after the host initializes the engine, selects a browser driver, and loads deal/web/fetch.js.
use /deal/web;

Will loadAsync("http://mimfa.net");
then Log success "finished";
otherwise Log error argument;