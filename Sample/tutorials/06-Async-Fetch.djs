// Tutorial: await Fetch and consume a JSON response body.
// Learning notes: await is used here with explicitly asynchronous Fetch and body-reader methods.
// Inspect response.ok before consuming the body; this example requires network access.
// Requires network access to the public JSONPlaceholder test API.

Use /deal/core;
Use /deal/web;
Use /console;

Consider response be await fetchAsync("https://jsonplaceholder.typicode.com/posts?_limit=3");
If !response.ok,
    throw new Error("The request failed with HTTP " + response.status);

Consider posts be await response.jsonAsync();
Consider titles be posts.map(post => post.title);

Print {
    status: response.status,
    count: posts.length,
    titles: titles
};
