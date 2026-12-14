use deal/core;
use deal/data;
use deal/make;
use deal/select;
use console;

application.Display("DEAL's core, data, make and optional selector extensions are initialized!");

command switchMode(name = "SwitchMode") {
	if(application.Has(name)) return application.Remove(name);
	else application.Add(name, true);
	return false;
}

application.Display(application.Engine.Errors);