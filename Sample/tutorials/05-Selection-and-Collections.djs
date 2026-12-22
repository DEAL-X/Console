// Tutorial: built-in SELECT, COLLECT, and DISTINCT collection instructions.
// SELECT and COLLECT are compiler Start instructions, not imported function commands.
// SELECT and COLLECT remain compiler instructions; this import supplies their Select runtime helpers.
// SELECT projects properties, COLLECT merges object fields, and DISTINCT removes duplicates.
// Compare DISTINCT BY name with DISTINCT BY name, language to see how the key changes.

Use /deal/core;
Use /deal/query/select;

Consider people be [
    { name: "Ada", language: "Analytical Engine", active: true },
    { name: "Grace", language: "COBOL", active: true },
    { name: "Ada", language: "ALGOL", active: false },
    { name: "Edsger", language: "ALGOL", active: false },
    { name: "Ada", language: "ALGOL", active: true }
];

Consider selected be select name, language from people;
Consider names be select name from people;
Consider activePeople be people.filter(person => person.active);
Consider namesStartingWithA be names.filter(name => /^A/i.test(name));
Consider activeNames be select name from activePeople;
Consider uniqueNames be people distinct by name;
Consider uniquePeople be people distinct by name, language;
Consider uniqueValues be [1, 1, 2, 2, 3] distinct;

Consider summary be collect({ Category: "people" }, { Count: people.length });

if  
    * selected.length !== 5 or names.length !== 5 or activeNames.length !== 3
    * or uniqueNames.length !== 3 or uniquePeople.length !== 4
    * or uniquePeople[2].active !== false
    * or uniqueValues.length !== 3 or typeof summary === "undefined"
    * or summary.Category !== "people" or summary.Count !== 5,
    throw new Error("Built-in collection instruction regression failed: " + JSON.stringify({
        selected, names, uniqueNames, uniquePeople, uniqueValues,
        summary: summary,
        summaryType: typeof summary,
        collectType: typeof Select.collect
    }));

Print {
    selected: selected,
    names: names,
    active_names: activeNames,
    names_starting_with_a: namesStartingWithA,
    unique_names: uniqueNames,
    unique_people: uniquePeople,
    metadata: summary
};
