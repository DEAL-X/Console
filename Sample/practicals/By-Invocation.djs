// Demonstrates the BY invocation instruction.
Use /deal/core;
Use /deal/data/file;
Use /deal/data/temporary;

function myFunc(data, path) => data + path;

// Positional and named arguments are normalized through DEAL.invoke.
Consider result be myFunc by "data", path: "/test";
If result !== "data/test",
    throw new Error("BY did not preserve the first positional argument: " + result);
Print result;

// Constructor arguments are emitted as a normal JavaScript new-expression.
Consider path be Temporary.path("by-invocation.txt");
Consider myFile be new File by path;

// A trailing BY invokes the member with an empty argument list.
myFile clear by;
Print "Constructor and empty method invocation completed.";
