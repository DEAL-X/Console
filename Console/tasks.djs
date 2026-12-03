use deal/core;

// To open an application or restart current-one
command restart() {
	if(arguments.length < 1) return application.Restart();
	return Core.System.Diagnostics.Process.Start(...arguments);
}

// To open an application or restart current-one
command reset() {
	if(arguments.length < 1) return application.Reset();
	return Core.System.Diagnostics.Process.Start(...arguments);
}

// To open an application
command start() {
	if(arguments.length < 1) return;
	else if("function" === typeof arguments[0]) 
		return arguments[0](...Array.prototype.slice.call(arguments, 1));
	else if(arguments[0] instanceof Promise)
		if(arguments.length > 1) {
			let res = [];
			for(const arg of arguments)
				res.push(arg);
			return Promise.all(res);
		}
		else return arguments[0];
	return Core.System.Diagnostics.Process.Start(...arguments);
}

// Wait for a Promise/Task or execute a callback and wait for its result.
// Pass instance methods directly when they are bound; otherwise use method.bind(owner).
command stay() {
	if(arguments.length < 1) return application.Tasks.WaitAll();
	else if("function" === typeof arguments[0]) 
		return application.Stay(arguments[0](...Array.prototype.slice.call(arguments, 1)));
	else if(arguments[0] instanceof Promise)
		if(arguments.length > 1) {
			let res = [];
			for(const arg of arguments) res.push(arg);
			return application.Stay(Promise.all(res));
		}
		else return application.Stay(arguments[0]);
	else if("undefined" === typeof arguments[0]) return arguments[0];

	return Core.System.Diagnostics.Process.Start(...arguments).WaitForExit();
}

// To close the application
command stop() {
	if(arguments.length > 0)
		arguments[0].Kill !== "undefined" ? arguments[0].Kill() :
		arguments[0].kill !== "undefined" ? arguments[0].kill() :
		arguments[0].Stop !== "undefined" ? arguments[0].Stop() :
		arguments[0].stop !== "undefined" ? arguments[0].stop() :
		arguments[0].Dispose !== "undefined" ? arguments[0].Dispose() :
		arguments[0].dispose !== "undefined" ? arguments[0].dispose() :
		Core.System.Diagnostics.Process.GetProcessById(...arguments).Kill();
	else application.Stop();
}