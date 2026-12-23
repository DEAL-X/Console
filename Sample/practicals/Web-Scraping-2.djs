// Practical: collect search-result cards across a bounded number of pages.
// This sample intentionally uses the BrowserDocument HTML-string API rather
// than treating its serialized QuerySelectorAll result as live DOM elements.
// HOW TO USE:
// Use /Sample/practicals/Web-Scraping-2;

Use /deal/core;
Use /deal/web;
Use /deal/data/file;
Use /console;

{
    const query = "DSL";
    const page = browser.open("about:blank");
    const normalFile = File(Temporary.path("normal-serp.jsonl"));
    const finalFile = File(Temporary.path("final-serp.jsonl"));
    let address = "https://www.google.com/search?q=" + encodeURIComponent(query);
    let pageCount = 0;

    // Keep the example bounded; a live search page can change its markup at any time.
    while address and pageCount < 3, begin:
        page.Navigate(address);
        pageCount++;

        const cards = JSON.parse(page.window.document.querySelectorAll("div[data-rpos]") || "[]");
        for each markup of cards, begin:
            Consider linkMatch be /<a\b[^>]*href=["']([^"']+)["'][^>]*>[\s\S]*?<h3\b[^>]*>([\s\S]*?)<\/h3>/i.exec(markup);
            If linkMatch,
                Consider descriptionMatch be /<div[^>]*data-sncf=["']1["'][^>]*>([\s\S]*?)<\/div>/i.exec(markup);
                Consider record be {
                    query: query,
                    title: linkMatch[2].replace(/<[^>]*>/g, " ").replace(/&amp;/g, "&").trim(),
                    description: descriptionMatch ? descriptionMatch[1].replace(/<[^>]*>/g, " ").replace(/&amp;/g, "&").trim() : "",
                    url: linkMatch[1]
                };
                normalFile.append(record);
        End;

        const nextMarkup = page.window.document.querySelector("a#pnnext");
        const nextMatch = nextMarkup && /href=["']([^"']+)["']/i.exec(nextMarkup);
        if (nextMatch) {
            const nextUrl = nextMatch[1];
            address = /^https?:/i.test(nextUrl) ? nextUrl : "https://www.google.com" + nextUrl;
        } else address = null;
    End;

    // Re-read the JSONL file, remove duplicate URLs, and persist the final records.
    const finalRecords = [];
    const seen = new Set();
    For each record of normalFile.records,
        If record.url and !seen.has(record.url), begin:
            seen.add(record.url);
            Append finalRecords, record;
        end;

    finalFile.records = finalRecords;
    Print { pages: pageCount, records: finalRecords };
}