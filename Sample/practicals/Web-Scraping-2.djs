// Practical: collect Google search results from every available SERP page.
// Extracts each organic result and appends it as one JSONL record.
// Requires an installed Chrome browser and network access.
// HOW TO USE:
// Use /Sample/practicals/Web-Scraping-2;

Use /deal/core;
Use /deal/web;
Use /deal/data/file;
Use /console;

{
    Consider query be "DSL";
    Consider page be browser.open("about:blank");
    Consider output be File(Temporary.path("google-serp-" + query + ".jsonl"));

    // Start a fresh JSONL file. Each append below writes one complete record.
    output.clear();

    Consider address be "https://www.google.com/search?q=" + encodeURIComponent(query) + "&num=100";
    Consider visitedPages be [];
    Consider seenUrls be [];
    Consider pageCount be 0;
    Consider resultCount be 0;

    // Follow Google's next-page link until no further SERP page is available.
    While address, begin:
        If visitedPages.indexOf(address) >= 0,
            address be null;
        Else, begin:
            Append visitedPages, address;
            page.Navigate(address, 60000);
            pageCount be pageCount + 1;

            // QuerySelectorAll returns serialized HTML strings, not live DOM elements.
            Consider cards be JSON.parse(page.window.document.querySelectorAll("div.MjjYud") || "[]");

            For each markup of cards, begin:
                Consider linkMatch be /<a\b[^>]*href=["']([^"']+)["'][^>]*>[\s\S]*?<h3\b[^>]*>([\s\S]*?)<\/h3>/i.exec(markup);

                If linkMatch, begin:
                    Consider resultUrl be linkMatch[1].replace(/&amp;/g, "&");

                    If seenUrls.indexOf(resultUrl) < 0, begin:
                        Append seenUrls, resultUrl;

                        Consider descriptionMatch be /<div[^>]*class=["'][^"']*\bVwiC3b\b[^"']*["'][^>]*>([\s\S]*?)<\/div>/i.exec(markup);
                        Consider displayMatch be /<cite\b[^>]*>([\s\S]*?)<\/cite>/i.exec(markup);

                        Consider title be linkMatch[2]
                            .replace(/<[^>]*>/g, " ")
                            .replace(/&amp;/g, "&")
                            .replace(/&quot;/g, String.fromCharCode(34))
                            .replace(/&#39;/g, "'")
                            .replace(/&lt;/g, "<")
                            .replace(/&gt;/g, ">")
                            .replace(/&nbsp;/g, " ")
                            .replace(/\s+/g, " ")
                            .trim();

                        Consider description be descriptionMatch
                            ? descriptionMatch[1]
                                .replace(/<[^>]*>/g, " ")
                                .replace(/&amp;/g, "&")
                                .replace(/&quot;/g, String.fromCharCode(34))
                                .replace(/&#39;/g, "'")
                                .replace(/&lt;/g, "<")
                                .replace(/&gt;/g, ">")
                                .replace(/&nbsp;/g, " ")
                                .replace(/\s+/g, " ")
                                .trim()
                            : "";

                        Consider displayedUrl be displayMatch
                            ? displayMatch[1].replace(/<[^>]*>/g, "").replace(/&amp;/g, "&").trim()
                            : "";

                        resultCount be resultCount + 1;

                        output.append({
                            query: query,
                            page: pageCount,
                            rank: resultCount,
                            title: title,
                            url: resultUrl,
                            displayedUrl: displayedUrl,
                            description: description,
                            source: "Google",
                            searchPage: address
                        });
                    End;
                End;
            End;

            // Google normally exposes the next page through a#pnnext.
            Consider nextMarkup be page.window.document.querySelector("a#pnnext");
            Consider nextMatch be nextMarkup
                ? /href=["']([^"']+)["']/i.exec(nextMarkup)
                : null;

            If nextMatch, begin:
                Consider nextUrl be nextMatch[1].replace(/&amp;/g, "&");
                address be /^https?:/i.test(nextUrl)
                    ? nextUrl
                    : "https://www.google.com" + nextUrl;
            End;
            Else,
                address be null;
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