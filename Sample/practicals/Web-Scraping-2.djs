// Practical: collect Google search results from every available SERP page.
// Uses DEAL selectors and SELECT projections instead of parsing serialized HTML.
// Requires an installed Chrome browser and network access.
// HOW TO USE:
// Use /sample/practicals/Web-Scraping-2;

Use /deal/core;
Use /deal/web;
Use /deal/query;
Use /deal/query/select;
Use /deal/data/file;
Use /console;

{
    Let query be "DSL";
    Let page be browser open "about:blank";
    Let output be new File (Temporary path `google-serp-${query}.jsonl`);

    // Start a fresh JSONL file. Each append below writes one complete record.
    output clear by;

    Let address be `https://www.google.com/search?q=${encodeURIComponent(query)}&num=100`;
    Let visitedPages be new Set();
    Let seenUrls be new Set();
    Let pageCount be 0;
    Let resultCount be 0;

    // Follow the next-page link until Google no longer exposes exactly one next link.
    While address is not empty, begin:
        If visitedPages.has(address),
            address be null;
        Else, begin:
            visitedPages.add(address);
            page.Navigate(address, 60000);
            pageCount be pageCount + 1;

            // ALL returns live element proxies; it also handles array-like remote NodeLists.
            Let cards be all ("div.MjjYud" from page.window.document);
            Let extracted be [];

            For each card of cards, begin:
                // ONE returns the first matching element, or null when it does not exist.
                Let heading be one ("h3" from card);
                Let link be one ("a:has(h3)" from card);

                If heading and link, begin:
                    Let descriptionElement be one (".VwiC3b" from card);
                    Let displayedUrlElement be one ("cite" from card);

                    Append extracted, {
                        title: heading.innerText.trim(),
                        url: link.href,
                        displayedUrl: displayedUrlElement
                            ? displayedUrlElement.innerText.trim()
                            : "",
                        description: descriptionElement
                            ? descriptionElement.innerText.trim()
                            : ""
                    };
                End;
            End;

            // SELECT projects only the fields that belong in the persisted result.
            Let projected be select title, url, displayedUrl, description from extracted;

            For each item of projected, begin:
                If item.url and seenUrls.has(item.url) === false, begin:
                    seenUrls.add(item.url);
                    resultCount be resultCount + 1;

                    output.append({
                        query: query,
                        page: pageCount,
                        rank: resultCount,
                        title: item.title,
                        url: item.url,
                        displayedUrl: item.displayedUrl,
                        description: item.description,
                        source: "Google",
                        searchPage: address
                    });
                End;
            End;

            // ANY returns a single element only when exactly one match exists.
            // Zero or multiple matches return an array, so ambiguous pagination stops safely.
            Let nextCandidate be any ("a#pnnext" from page.window.document);
            If Array.isArray(nextCandidate),
                address be null;
            Else,
                address be nextCandidate.href;
        End;
    End;

    page.close();

    Print {
        query: query,
        pagesVisited: pageCount,
        resultsSaved: resultCount,
        outputFile: output.path
    };
}
