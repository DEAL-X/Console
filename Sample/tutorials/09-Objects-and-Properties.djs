// Tutorial 09: create, inspect, and transform JavaScript objects.
// Learning notes: object spread copies properties; Object.keys() exposes the resulting property names.
// Add a property to the source object and follow how it appears in the derived data.
Use /deal/core;

Consider defaults be { language: "DEAL.JS", version: 1, stable: false };
Consider release be { ...defaults, version: 2, stable: true };
Consider properties be Object.keys(release).map(key => ({
    property: key,
    value: release[key]
}));

application.Display({
    release: release,
    property_count: properties.length,
    properties: properties
});
