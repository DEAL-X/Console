// Practical: inspect a local fixture directory and select matching files.
// HOW TO USE:
// Reuse /sample/practicals/Search-in-Folder;

Use /deal/core;
Use /deal/data/local;
Use /deal/query;
Use /console/displays;

{
	Let dir be prompt "Input the search directory path: ";
	Consider pat be ".*example.*";
	do {
		pat be prompt "Input the search word (RegEx pattern is supported): ";
		print any (RegExp(pat, "iu") from select Path from local folder dir, true);
	} while (pat);
}