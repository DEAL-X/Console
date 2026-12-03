// Regression sample for the asynchronous Fetch command and DEAL's JSON alias.
use deal/web;

Will fetchAsync("https://jsonplaceholder.typicode.com/posts?_limit=5");
then Print(data.json());
otherwise Log.error(reason);
