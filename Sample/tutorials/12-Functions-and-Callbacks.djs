// Tutorial 12: pass functions as values and compose reusable operations.
// Learning notes: transform accepts behavior as a callback, so the same function handles different operations.
// Try passing a different callback without changing transform itself.
Use /deal/core;

function transform(vals, operation) {
    return vals.map(operation);
}

function clamp(val, min, max) {
    return Math.min(max, Math.max(min, val));
}

Consider vals be [-4, 2, 7, 15];
Consider normalized be transform(vals, val => clamp(val, 0, 10));
Consider labels be transform(normalized, val => val + " points");

application.Display({
    original: vals,
    normalized: normalized,
    labels: labels
});
