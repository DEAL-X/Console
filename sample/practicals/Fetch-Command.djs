// Regression sample for the asynchronous Fetch command and DEAL's JSON alias.
use /deal/core;
use /deal/web;
use /deal/data/log;

{
	Will fetch("https://jsonplaceholder.typicode.com/posts?_limit=5");
	Then print its.json();
	Otherwise log error argument;
}
