use /deal/core;
use /deal/data/file;
use ./displays;

command Snippet = {};
command Snippet.path = null;
command Snippet = function () {
	let path = null;
	let mode = 0;
	if(arguments.length > 1){
		if("string" === typeof arguments[0]){
			path = arguments[0];
			mode = arguments[1];
		}
		else {
			mode = arguments[0];
			path = arguments[1];
		}
	} else if(arguments.length > 0){
		if("string" === typeof arguments[0])
			path = arguments[0];
		else mode = arguments[0];
	}

	let isdef = path == null;
	if(isdef) {
		console WriteLine("Write your multilines code snippet, then leave two lines empty to execute:");
		path = Snippet.path;
		let emp = 0;
		let f = new File(path);
		f write "";
		do {
			let line = console ReadLine();
			if(line === "") emp++;
			else {
				emp = 0;
				f append (line);
			}
		} while (emp < 2);
	}

	if(isEmpty(path)) path be prompt("Please indicate an address for the snippet file:", Snippet.path);
	path be application engine resource normalize (path);
	
	if (!application engine resource exists(path) && application engine resource setFileText (path))
		writeLine("The file " + path + " is created successfully!");

	if(isdef) mode = mode>0 ? mode : 0;
	else start("notepad", path);

	if(mode > 1 || (mode < 1 && confirm(`Are you sure to evaluate your snippet on \"${application engine resource filename (path)}\"`, true)))
		return application engine execute(path);
	else if(mode > 0 || (mode < 1 && confirm(`Do you want to compile that snippet instead`, true))) return application engine compile (path) content;
}
command Snippet.path = application engine resource tempDirectory + 'snippet.djs';
command Snippet.handler(content = null, source = null){
	if(content && source) return [content, source];
	if(!content && !source){
		source = Snippet.path;
		let emp = 0;
		let f = new File(source);
		f write "";
		do {
			let line = console ReadLine();
			if(line === "") emp++;
			else {
				emp = 0;
				f append (line);
			}
		} while (emp < 2);
	}
	return [content ?? source ?? Snippet.path];
};