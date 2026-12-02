// Regression sample for the Fetch command and DEAL's reserved JSON alias.
// Run from the DEAL Console after its normal startup initialization.
async function testFetch() {
    try {
        print(await (await fetch("https://jsonplaceholder.typicode.com/posts?_limit=5")).json());
    } catch (error) {
        Log.error(error.message);
    }
}

testFetch();