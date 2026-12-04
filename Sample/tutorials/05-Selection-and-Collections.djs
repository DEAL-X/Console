// Tutorial: built-in SELECT, COLLECT, and DISTINCT instructions.

Use deal/core;
Use console;

Consider people be [
    { name: "Ada", language: "Analytical Engine", active: true },
    { name: "Grace", language: "COBOL", active: true },
    { name: "Edsger", language: "ALGOL", active: false },
    { name: "Ada", language: "Analytical Engine", active: true }
];

// Bare field names are compiled as property-name strings.
// FROM separates the projection list from its source.
Consider names be select name from people;
Consider activePeople be people where data.active;
Consider activeFields be select name, language from activePeople;
Consider namesStartingWithA be select any /^A/i from names;

// DISTINCT keeps the first occurrence of each primitive/reference value.
Consider uniqueNames be names distinct;

// COLLECT retains the existing value/object merge behavior.
Consider collected be collect(
    { first: names[0] },
    { second: names[1] }
);

if (names.length !== 4 || names[0] !== "Ada")
    throw new Error("SELECT did not project the requested field.");
if (activeFields.length !== 3 || activeFields[0].language !== "Analytical Engine")
    throw new Error("Multi-field SELECT did not project records.");
if (namesStartingWithA.length !== 2)
    throw new Error("The SELECT any helper did not return its matches.");
if (uniqueNames.length !== 3 || uniqueNames[0] !== "Ada")
    throw new Error("DISTINCT did not preserve first-occurrence order.");
if (collected.first !== "Ada" || collected.second !== "Grace")
    throw new Error("COLLECT did not merge its input objects.");

Print {
    names: names,
    active_fields: activeFields,
    names_starting_with_a: namesStartingWithA,
    unique_names: uniqueNames,
    collected: collected
};
