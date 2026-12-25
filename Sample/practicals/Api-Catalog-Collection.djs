// Practical: fetch a small JSON catalog and persist a normalized JSONL snapshot.
// Requires network access to the public JSONPlaceholder test API.
// HOW TO USE:
// Reuse /sample/practicals/Api-Catalog-Collection;

Use /deal/core;
Use /deal/web;
Use /deal/data/file;
Use /deal/data/log;
Use /console;

fetchAsync https://jsonplaceholder.typicode.com/posts?_limit=5, then begin:
    if !argument.ok, return log error (last argument) or ("Catalog request failed with HTTP " + data.status);

    argument jsonAsync(), then begin:
        const catalog be argument map(post => ({
            id: post.id,
            title: String(post.title || "").trim(),
            summary: String(post.body || "").replace(/\s+/g, " ").trim()
        }));

        const output be new File(Temporary path "deal-api-catalog.jsonl");
        output fields be catalog;

        Print {
            received: argument length,
            saved: output.count,
            first: catalog[0] || null
        };
    end;
end;
Otherwise log error argument;
