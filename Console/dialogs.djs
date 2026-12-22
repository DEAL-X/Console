use /deal/core;
use ./displays;

// To write a message line
command alert(message = null) {
	return writeLine(message??"");
}

// To write a message and wait to confirm or not
command confirm(message = null, defValue = null, inline = false) {
	write((message ?? "") + ` (${defValue?"Y|n": (defValue === false? "y|N" : (defValue === null? "y|n" : defValue))})? `);
	const v = read().Key.ToString().toLowerCase();
	if(!inline) writeLine();
	return v === "y" ? true : (v === "n" ? false : defValue);
}

// To write a message line and wait to get answer
command prompt(message = null, defValue = null) {
	writeLine(message);
	const v = readLine();
	return v == "" || v == null ? defValue : v;
}