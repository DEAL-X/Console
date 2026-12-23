// Tutorial 17 — Query collections with native DEAL syntax.
// Learning goals: filter records with WHERE, sort with ORDER BY, and page with LIMIT.
// All data is local and deterministic; this lesson does not depend on external article/API data.

Use /deal/core;
Use /console;

Consider records be [
    { a: 2, b: 22, c: 230 },
    { a: 1, b: 23, c: 301 },
    { a: 1, b: 21, c: 130 },
    { a: 4, b: 24, c: 140 }
];

// ORDER BY accepts multiple keys. The first key is the primary sort; stable
// secondary-key sorts are applied first so the primary key remains dominant.
// "des" sorts a descending; "asc" sorts b ascending.
// LIMIT count, offset skips the first sorted record and returns the next two.
Consider middleValues be records order by a des, b asc, limit 2, 1;

// With this data, the sorted order starts with a=4, then a=2, then a=1/b=21.
// Therefore the middle page contains the a=2 record and the a=1,b=21 record.
Consider expectedMiddle be [
    { a: 2, b: 22, c: 230 },
    { a: 1, b: 21, c: 130 }
];

// WHERE filters records before the remaining query clauses are applied.
// "is" is an equality phrase; "and" combines both conditions.
Consider filteredAndPaged be records where a is 1 and b > 2, order by b, limit 1;

// A scalar collection can be filtered without naming an object property.
Consider largeValues be [7, 5, 1, 3, 6, 5, 9, 1] where > 5;

// Keep examples executable as regression checks: fail loudly if the query
// instructions produce a result different from the intended lesson.
if (JSON.stringify(middleValues) !== JSON.stringify(expectedMiddle))
    throw new Error("ORDER BY + LIMIT returned an unexpected page: " + JSON.stringify(middleValues));

if (filteredAndPaged.length !== 1 || filteredAndPaged[0].b !== 21)
    throw new Error("WHERE + ORDER BY + LIMIT returned an unexpected record.");

if (JSON.stringify(largeValues) !== JSON.stringify([7, 6, 9]))
    throw new Error("Scalar WHERE returned an unexpected result: " + JSON.stringify(largeValues));

Print {
    middle_values: middleValues,
    filtered_and_paged: filteredAndPaged,
    large_values: largeValues
};

// Practice: change the offset to 0, reverse one sort direction, then add a
// third condition to WHERE. Predict the result before running the sample.
