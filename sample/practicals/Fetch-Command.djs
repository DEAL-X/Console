// Regression sample for the Fetch command and DEAL's reserved JSON alias.
// Run from the DEAL Console after its normal startup initialization.
use deal/web;

# TestFetch:

Fetch https://jsonplaceholder.typicode.com/posts?_limit=5,
    * then print stay data.json,
    * otherwise log error reason;