// Tutorial 12: pass functions as values and compose reusable operations.
// Learning notes: transform accepts behavior as a callback, so the same function handles different operations.
// Try passing a different callback without changing transform itself.
Use deal/core;

function transform(values, operation) {
    return values.map(operation);
}

function clamp(value, minimum, maximum) {
    return Math.min(maximum, Math.max(minimum, value));
}

Consider values be [-4, 2, 7, 15];
Consider normalized be transform(values, value => clamp(value, 0, 10));
Consider labels be transform(normalized, value => value + " points");

application.Display({
    original: values,
    normalized: normalized,
    labels: labels
});
