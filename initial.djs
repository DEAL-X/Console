use deal/core;
use deal/data;
use deal/make;
use deal/select;
use console/displays;

// Initialize browser so browser.Tab is available immediately
use deal/web;

print("DEAL's core, data, make and optional selector extensions are initialized!");

command switchMode(name = "SwitchMode") {
	if(application.Has(name)) return application.Remove(name);
	else application.Add(name, true);
	return false;
}

print(application.Engine.Errors);