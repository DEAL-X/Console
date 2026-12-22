// Tutorial 15: compose asynchronous Fetch work with WILL and wait for host Tasks with STAY.
// Learning notes: WILL handles JavaScript Promise continuations; STAY waits for supported host Tasks.
// They solve different scheduling problems—do not use STAY to block a pending JS Promise.
Use /deal/core;
Use /deal/web;
Use /console;

// WILL chains the Promise returned by fetchAsync() and then jsonAsync().
Will fetchAsync("https://jsonplaceholder.typicode.com/posts?_limit=1");
then begin:
    return argument jsonAsync();
end;
then begin:
    Print argument[0].title;
end;
otherwise begin:
    Log error its;
end;
anyway begin:
    Print "The Fetch Promise chain has settled.";
end;

// STAY can synchronously wait for a host .NET Task.
// This Task completes independently of the V8 JavaScript execution thread.
const delay = Core.System.Threading.Tasks.Task.Delay(100);
stay(() => delay);
Print("The host Task has completed.");
