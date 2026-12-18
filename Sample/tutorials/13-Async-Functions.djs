// Tutorial 13: define and await asynchronous JavaScript functions.
// Learning notes: Promise.all starts the independent record loads together and awaits their combined result.
// Change the IDs and inspect how the active-record filter changes the output.
Use /deal/core;

async function loadRecord(id) {
    const record = await Promise.resolve({
        id: id,
        name: "Record " + id,
        active: id % 2 === 0
    });
    return record;
}

Consider records be await Promise.all([1, 2, 3].map(id => loadRecord(id)));
Consider activeRecords be records.filter(record => record.active);

application.Display({
    loaded: records.length,
    active: activeRecords
});
