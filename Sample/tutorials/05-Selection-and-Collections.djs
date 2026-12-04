// Tutorial: built-in SELECT, COLLECT, and DISTINCT collection instructions.
// Learning notes: SELECT projects properties, COLLECT merges object fields, and DISTINCT removes duplicates.
// Compare DISTINCT BY name with DISTINCT BY name, language to see how the key changes.

Use deal/core;

Consider people be [
    { name: "Ada", language: "Analytical Engine", active: true },
    { name: "Grace", language: "COBOL", active: true },
    { name: "Ada", language: "ALGOL", active: false },
    { name: "Edsger", language: "ALGOL", active: false }
];

Consider selected be select name, language from people;
Consider names be select name from people;
Consider activePeople be people.filter(person => person.active);
Consider namesStartingWithA be names.filter(name => /^A/i.test(name));
Consider uniqueNames be people distinct by name;
Consider uniquePeople be people distinct by name, language;
Consider uniqueValues be [1, 1, 2, 2, 3] distinct;

Consider summary be collect({ category: "people" }, { count: people.length });

if (selected.length !== 4 || names.length !== 4
    || uniqueNames.length !== 3 || uniquePeople.length !== 4
    || uniqueValues.length !== 3 || typeof summary === "undefined" || summary.count !== 4)
    throw new Error("Built-in collection instruction regression failed: " + JSON.stringify({
        selected, names, uniqueNames, uniquePeople, uniqueValues,
        summaryType: typeof summary,
        collectType: typeof DEAL_Collect
    }));

console.WriteLine(JSON.stringify({
    selected: selected,
    names: names,
    active_names: select name from activePeople,
    names_starting_with_a: namesStartingWithA,
    unique_names: uniqueNames,
    unique_people: uniquePeople,
    metadata: summary
}));
