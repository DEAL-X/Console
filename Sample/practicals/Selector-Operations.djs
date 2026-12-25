// Practical: exercise the shared DEAL selector commands against collections and DOM-like roots.
// This deterministic scenario does not require a browser or network access.

Use /deal/core;
Use /deal/query;
Use /deal/query/select;
Use /console;

{
    Consider people be [
        { name: "Ada", active: true, profile: { city: "London" } },
        { name: "Grace", active: true, profile: { city: "New York" } },
        { name: "Edsger", active: false, profile: { city: "Rotterdam" } }
    ];

    // ALL supports property selection, nested paths, predicates, and object matching.
    Consider names be all ("name" from people);
    Consider cities be all (["profile", "city"] from people);
    Consider activePeople be all ({ active: true } from people);
    Consider matchingPeople be all (person => person.active from people);
    Consider nestedMatches be all ({ profile: { city: "London" } } from people);
    Consider namesStartingWithA be all (RegExp("^A", "i") from names);

    // ONE returns the first match; ANY returns a scalar only for exactly one match.
    Consider firstName be one ("name" from people);
    Consider exactlyOne be any ("name" from [ { name: "Only" } ]);
    Consider multiple be any ("name" from people);

    // SELECT projects records using the built-in collection instruction.
    Consider projected be select name, active from people;

    // Browser remote NodeLists are array-like rather than reliably iterable.
    // This fixture exercises the same length/index access path without a browser.
    Consider firstNode be { textContent: "first" };
    Consider secondNode be { textContent: "second" };
    Consider fakeDocument be {
        querySelectorAll: selector => ({
            0: firstNode,
            1: secondNode,
            length: 2
        }),
        querySelector: selector => firstNode
    };

    Consider allNodes be all (".result" from fakeDocument);
    Consider oneNode be one (".result" from fakeDocument);

    If names.length !== 3
        or names[0] !== "Ada"
        or cities[1] !== "New York"
        or activePeople.length !== 2
        or matchingPeople.length !== 2
        or nestedMatches.length !== 1
        or nestedMatches[0].name !== "Ada"
        or namesStartingWithA.length !== 1
        or firstName !== "Ada"
        or exactlyOne !== "Only"
        or !Array.isArray(multiple)
        or multiple.length !== 3
        or projected.length !== 3
        or projected[2].name !== "Edsger"
        or allNodes.length !== 2
        or allNodes[1].textContent !== "second"
        or oneNode.textContent !== "first",
        throw new Error("Selector operations regression failed: " + JSON.stringify({
            names, cities, activeCount: activePeople.length,
            predicateCount: matchingPeople.length, nestedMatches,
            namesStartingWithA, firstName,
            exactlyOne, multiple, projected, allNodes, oneNode
        }));

    Print {
        names: names,
        cities: cities,
        active_people: activePeople,
        nested_matches: nestedMatches,
        names_starting_with_a: namesStartingWithA,
        first_match: firstName,
        any_single_match: exactlyOne,
        projected: projected,
        dom_collection_count: allNodes.length,
        first_dom_match: oneNode.textContent
    };
}
