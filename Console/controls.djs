use deal/core;
use ./snippet;

command compile() => application.Engine.Compile(...Snippet.handler(...arguments)).Content;
command evaluate() => application.Engine.Execute(...Snippet.handler(...arguments));
command execute() => application.Display(application.Engine.Execute(...Snippet.handler(...arguments)));
command compare() => application.Engine.Compare(...arguments);