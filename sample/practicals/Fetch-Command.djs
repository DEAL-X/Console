// Regression sample for the asynchronous Fetch command and DEAL's JSON alias.
use /deal/core;
use /deal/web;
use /deal/data/log;

{
	Will fetchAsync("https://jsonplaceholder.typicode.com/posts?_limit=5");
	Then print its.jsonAsync();
	Otherwise log error argument;
}
