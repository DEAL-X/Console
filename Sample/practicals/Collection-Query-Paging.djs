// Practical — build a searchable, sortable, paged inventory view.
// Learning goals: combine WHERE, ORDER BY, LIMIT, SELECT, and COLLECT.
// This practical uses only in-memory example records, not scraped/article data.

Use /deal/core;
Use /deal/query/select;
Use /console;
{
    Variable products be [
        { sku: "P-100", name: "Notebook", category: "stationery", price: 4.5, stock: 40 },
        { sku: "P-110", name: "Pen", category: "stationery", price: 1.8, stock: 120 },
        { sku: "P-120", name: "Desk lamp", category: "home", price: 24, stock: 12 },
        { sku: "P-130", name: "Cable", category: "electronics", price: 8, stock: 0 },
        { sku: "P-150", name: "Monitor stand", category: "home", price: 32, stock: 5 },
        { sku: "P-160", name: "5V Adaptor", category: "electronics", price: 10, stock: 1 },
        { sku: "P-140", name: "USB hub", category: "electronics", price: 18, stock: 8 }
    ];

    // Step 1 — WHERE removes unavailable products and applies a category filter.
    // Keep the filter readable: one condition per business rule.
    Consider availableElectronics be products where stock > 0 and category is "electronics";

    // Step 2 — ORDER BY gives users a predictable sort order.
    // The second key makes equal-price ordering deterministic.
    Consider sortedProducts be availableElectronics order by price asc, name asc;

    // Step 3 — LIMIT uses count,offset. This page returns up to ten rows from offset zero.
    Consider firstPage be sortedProducts limit 10, 0;

    // Step 4 — SELECT returns only the fields needed by this view.
    Consider productCards be select sku, name, price from firstPage;

    // Step 5 — COLLECT builds one summary record from smaller records.
    Consider report be collect
        "Available electronics" as title,
        availableElectronics.length as "total matches",
        productCards.length as displayed,
        productCards as items;

    if (availableElectronics.length !== 2 || productCards.length !== 2)
        throw new Error("Inventory query returned unexpected counts: " + JSON.stringify({
            availableElectronics: availableElectronics,
            productCards: productCards
        }));

    Print report;

    // Extension: remove the category condition, sort by stock descending, and
    // set LIMIT to 3, 1 to inspect the next three products after the first row in the sorted list.
}