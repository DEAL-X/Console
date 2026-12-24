// Practical: collect page titles and heading markup from several websites.
// Requires an installed Chrome browser (the default Browser driver).
// HOW TO USE:
// Use /sample/practicals/Web-Scraping-Example.djs;

Use /deal/core;
Use /deal/web;
Use /console;

{
    Consider urls be [
        "https://example.com/",
        "https://example.org/"
    ];
    Consider results be [];

    // Open one page and reuse the same BrowserPage for each address.
    Consider page be browser.open("about:blank");
    For each url of urls,
        Try,
            page.Navigate(url);
            Consider title be page.Title;
            Consider headings be page.Window.Document.QuerySelectorAll("h1, h2, h3");
            Append results, { url: page.Url, title: title, headings: JSON.parse(headings || "[]") };
        Catch problem,
            Log.warning "Could not scrape " + url + ": " + problem;

    Print results;
}