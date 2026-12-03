// Tutorial 15: compose Promises with WILL and wait for host Tasks with STAY.
Use deal/core;
Use console;

// WILL creates a JavaScript Promise and chains the supplied handlers.
// The Promise is settled with the value returned by Promise.resolve().
Will Promise.resolve({ message: "The WILL chain completed." });
then Print(data.message);
otherwise Log.error(reason);
anyway Print("The Promise chain has settled.");

// STAY can synchronously wait for a host .NET Task.
// This Task completes independently of the V8 JavaScript execution thread.
const delay = Core.System.Threading.Tasks.Task.Delay(100);
stay(() => delay);
Print("The host Task has completed.");
