use deal/core;
use deal/data;
use deal/make;
use console;

// Initialize browser so browser.Tab is available immediately
use deal/web;

print("DEAL's core, data and make modules are used. SELECT/COLLECT load their helpers automatically when needed.");

command switchMode(name = "SwitchMode") {
	if(application.Has(name)) return application.Remove(name);
	else application.Add(name, true);
	return false;
}

print(application.Engine.Errors);