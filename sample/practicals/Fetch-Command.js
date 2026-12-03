// Regression sample for the Fetch command and DEAL's reserved JSON alias.
// Run from the DEAL Console after its normal startup initialization.
async function testFetch() {
    try {
        print(await (await fetchAsync("https://jsonplaceholder.typicode.com/posts?_limit=5")).jsonAsync());
    } catch (error) {
        Log.error(error);
    }
}

testFetch();