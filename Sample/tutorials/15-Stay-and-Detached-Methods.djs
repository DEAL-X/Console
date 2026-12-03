// Tutorial 15: wait for Promises and safely pass instance methods to stay().

Use deal/core;
Use deal/web;
Use deal/data/file;
Use console;

const response = Response.json({ result: "response-method-bound" });
const parsed = stay(response.json);
if (parsed.result !== "response-method-bound")
    throw new Error("stay(response.json) lost the Response receiver.");

const textResponse = new Response("body-method-bound");
if (stay(textResponse.text) !== "body-method-bound")
    throw new Error("stay(response.text) lost the Body receiver.");

const headers = new Headers({ "x-stay-test": "headers-method-bound" });
if (stay(headers.get, "x-stay-test") !== "headers-method-bound")
    throw new Error("stay(headers.get) lost the Headers receiver.");

const filePath = application.Engine.Resource.Combine(
    application.Engine.Resource.TempDirectory,
    "stay-receiver-smoke-test.txt"
);
const file = File(filePath);
try {
    file.create("file-method-bound");
    if (stay(file.read) !== "file-method-bound")
        throw new Error("stay(file.read) lost the File receiver.");
} finally {
    stay(file.delete);
}

const owner = {
    value: "explicit-receiver",
    read() { return this.value; }
};
if (stay(owner.read.bind(owner)) !== "explicit-receiver")
    throw new Error("An explicitly bound method did not retain its receiver.");

if (stay(Promise.resolve("promise-resolved")) !== "promise-resolved")
    throw new Error("stay(Promise) did not resolve the Promise.");

Print("All stay receiver checks passed.");
