use /deal/core;
use ./snippet;

command compile() => application.Engine.Compile(...Snippet.handler(...arguments)).Content;
command execute() => application.Engine.Execute(...Snippet.handler(...arguments));
command compare() => application.Engine.Compare(...arguments);
command evaluate() => application.Display(application.Engine.Execute(...Snippet.handler(...arguments)));