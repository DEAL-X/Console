// Practical: collect Google search results from every available SERP page.
// Uses DEAL selectors, DOM actions, and SELECT projections instead of parsing serialized HTML.
// Requires an installed Chrome browser and network access.
// HOW TO USE:
// Use /sample/practicals/Web-Scraping-Google.djs;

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
    output clear that;

    Let address be `https://www.google.com/search?q=${encodeURIComponent(query)}&num=100`;
    Let visitedPages be new Set that;
    Let seenUrls be new Set that;
    Let pageCount be 0;
    Let resultCount be 0;

    // Follow the next-page link until Google no longer exposes exactly one next link.
    While address not be empty,
        * If visitedPages has that address, then address be null;
        * Else, begin:
            - visitedPages add that address;
            - page Navigate by address with 60000ms;
            - pageCount be pageCount + 1;

            // Dismiss Google's optional consent prompt when it is present.
            - Let consentButton be one "button#L2AGLb" from page.window.document;
            - If consentButton, click consentButton;

            - Let cards be all "div.MjjYud" from page.window.document;
            - Let extracted be [];
            - For each card of cards, begin:
                * Let heading be one "h3" from card;
                * Let link be one "a:has(h3)" from card;
                * If heading and link, begin:
                    - Let descriptionElement be one ".VwiC3b" from card;
                    - Let displayedUrlElement be one "cite" from card;
                    - Append into extracted,
                        {
                            title: heading.innerText.trim(),
                            url: link.href,
                            displayedUrl: displayedUrlElement ? displayedUrlElement.innerText.trim() : "",
                            description: descriptionElement ? descriptionElement.innerText.trim() : ""
                        };
                * End;
            - End;

            // Keep the persisted schema explicit and stable.
            - Let projected be select title, url, displayedUrl, description from extracted;
            - For each item of projected, begin:
                * If item.url is not empty and seenUrls has item.url is equals false, begin:
                    - seenUrls add item.url;
                    - resultCount be resultCount + 1;
                    - output append {
                        query: query,
                        page: pageCount,
                        rank: resultCount,
                        title: item.title,
                        url: item.url,
                        displayedUrl: item.displayedUrl,
                        description: item.description,
                        source: "Google",
                        searchPage: address
                    };
                * End;
            - End;

            // ANY returns an element only for exactly one match; zero or many is an array.
            - Let nextCandidate be any "a#pnnext" from page.window.document;
            - If Array.isArray(nextCandidate), address be null;
            - Else address be nextCandidate.href;
        * End;

    page.Close();

    Print {
        query: query,
        pagesVisited: pageCount,
        resultsSaved: resultCount,
        outputFile: output.path
    };
}