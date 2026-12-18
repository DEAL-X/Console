// Regression sample: buffered Response body readers return values synchronously.
// Learning notes: non-Async response body readers return values directly; Async variants return Promises.
// A response body is single-use, so the final assertion deliberately reads the same body twice.
Use /deal/core;
Use /deal/web;

const jsonResponse = Response.json({ value: 42 });
const value = jsonResponse.json();
if (value.value !== 42)
    throw new Error("Response.json() did not return the parsed value synchronously.");

const textResponse = new Response("DEAL");
const text = textResponse.text();
if (text !== "DEAL")
    throw new Error("Response.text() did not return the body synchronously.");

const asyncResponse = new Response("DEAL");
if (!(asyncResponse.textAsync() instanceof Promise))
    throw new Error("Response.textAsync() did not return a Promise.");

const consumedResponse = new Response("once");
consumedResponse.text();
let consumedBodyRejected = false;
try {
    consumedResponse.text();
} catch (error) {
    consumedBodyRejected = error instanceof TypeError;
}
if (!consumedBodyRejected)
    throw new Error("A consumed response body was not rejected.");

application.Display({
    json: value,
    text: text,
    asyncReaderReturnsPromise: true,
    consumedBodyRejected: consumedBodyRejected
});
