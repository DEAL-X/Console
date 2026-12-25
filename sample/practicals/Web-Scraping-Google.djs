// Practical: collect Google search results from every available SERP page.
// Uses DEAL selectors and DOM actions instead of parsing serialized HTML.
// Requires an installed Chrome browser and network access.
// HOW TO USE:
// Reuse /sample/practicals/Web-Scraping-Google.djs;

Use /deal/core;
Use /deal/web;
Use /deal/query;
Use /deal/query/select;
Use /deal/data/file;
Use /console;

{
    Let query be "DSL";
    Let targetUrl be "https://www.google.com/search?q=" + encodeURIComponent(query) + "&num=100";
    Let page be load targetUrl;
    Let output be new File (Temporary path `google-serp-${query}.jsonl`);
    output clear that;

    Let visitedPages be new Set that;
    Let seenUrls be new Set that;
    Let pageCount be 0;
    Let resultCount be 0;

    // Follow the next-page link until Google no longer exposes exactly one next link.
    While targetUrl not be null and targetUrl not be empty, then:
        * If visitedPages.has(targetUrl), then targetUrl be null;
        * Else, begin:
            - visitedPages.add(targetUrl);
            - If page.Url not be targetUrl, page Navigate by targetUrl with 60000ms;
            - pageCount be pageCount + 1;

            // Dismiss Google's optional consent prompt when present.
            - click on one button#L2AGLb;

            - Let cards be all div.MjjYud from page.window.document;
            - Let extracted be [];
            - For each card of cards, begin:
                * Let heading be one h3 from card;
                * Let link be one a:has(h3) from card;
                * If heading and link, begin:
                    - Let descriptionElement be one .VwiC3b from card;
                    - Let displayedUrlElement be one cite from card;
                    - Append into extracted,
                        {
                            title: heading.innerText.trim(),
                            url: link.href,
                            displayedUrl: displayedUrlElement ? displayedUrlElement.innerText.trim() else "",
                            description: descriptionElement ? descriptionElement.innerText.trim() else ""
                        };
                * End;
            - End;

            // Keep the persisted schema explicit and stable.
            - Let projected be extracted;
            - For each item of projected, begin:
                * If item.url is not empty and seenUrls.has(item.url) === false, begin:
                    - seenUrls.add(item.url);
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
                        searchPage: targetUrl
                    };
                * End;
            - End;

            // ANY returns the element only for exactly one match; otherwise it returns an array.
            - Let nextCandidate be any a#pnnext from page.window.document;
            - If Array.isArray(nextCandidate) or nextCandidate is null, targetUrl be null;
            - Else targetUrl be nextCandidate.href;
        * End;

    If confirm "Do you want to close the browser?", then stop page;

    Print {
        query: query,
        pagesVisited: pageCount,
        resultsSaved: resultCount,
        outputFile: output.path
    };
}