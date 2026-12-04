// Tutorial 01: Getting started with DEAL.JS.
// Learning notes: identify the module import, value definitions, loop, and output in order.
// Try changing the input array first; keep the loop body unchanged to see the effect.
// Learning notes: identify the module import, value definitions, loop, and output in order.
// Try changing the input array first; keep the loop body unchanged to see the effect.
// DEAL instructions are sentence-like and compile deterministically to JavaScript.

Use deal/core;

// Define a collection and a destination.
Consider values be [1, 2, 3, 4, 5];
Consider doubled be [];

// Iterate using a declarative DEAL instruction.
For each value of values,
    Append doubled, value * 2;

// Display the result.
Print doubled;
