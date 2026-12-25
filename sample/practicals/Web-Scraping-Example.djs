// Practical: exercise DOM actions, then collect titles and headings from several websites.
// Requires an installed Chrome browser (the default Browser driver).
// HOW TO USE:
// Use /sample/practicals/Web-Scraping-Example.djs;

Use /deal/core;
Use /deal/web;
Use /deal/query;
Use /console;

{
    Consider urls be [
        "https://example.com/",
        "https://example.org/"
    ];
    Consider results be [];

    // Open one page and reuse the same BrowserPage.
    Consider page be browser.open("about:blank");
    Consider document be page.window.document;

    // A deterministic page verifies the actions loaded by /deal/web.
    document.body.innerHTML = '<main><h1>DEAL.JS actions</h1><form id="form" onsubmit="event.preventDefault(); document.querySelector(\'#status\').textContent = document.querySelector(\'#query\').value + \' submitted\'"><input id="query"><button id="run" type="button" onclick="document.querySelector(\'#status\').textContent = document.querySelector(\'#query\').value">Apply</button></form><p id="status"></p></main>';

    Consider searchBox be one("#query", document);
    Consider runButton be one("#run", document);

    focus(searchBox);
    searchBox.value = "DEAL.JS";
    input(searchBox);
    change(searchBox);
    click on one #run;

    If one("#status", document).textContent is not "DEAL.JS",
        throw "The click action did not dispatch the expected DOM interaction.";

    submit(one("#form", document));
    If one("#status", document).textContent is not "DEAL.JS submitted",
        throw "The submit action did not submit the form.";

    // Scrape each website with DEAL selectors; no serialized HTML or regex parsing.
    For each url of urls,
        Try,
            page.Navigate(url);
            Consider currentDocument be page.window.document;
            Consider headingElements be all("h1, h2, h3", currentDocument);
            Consider headings be [];

            For each heading of headingElements,
                Append headings, {
                    tag: heading.tagName,
                    text: heading.innerText || heading.textContent || ""
                };

            Append results, {
                url: page.Url,
                title: currentDocument.title,
                headings: headings
            };
        Catch problem,
            Log.warning "Could not scrape " + url + ": " + problem;

    page.Close();
    Print results;
}