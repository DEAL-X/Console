# DEAL.JS sample collection

The Console repository is the home of the runnable DEAL.JS learning samples. The examples below are written for this host and its current modules; they are not copied into the standalone compiler repository.

The sample collection is organized as a learning path and by purpose:

- tutorials/ — a progressive, numbered path from language basics to browser, file, asynchronous, and collection operations.
- practicals/ — self-contained workflows built from realistic in-memory data and local files.

## Interactive sample launchers

From the Console host, use one of these directories:

- Use /Sample; — browse all tutorials and practicals.
- Use /sample/tutorials; — browse the numbered tutorial sequence.
- Use /sample/practicals; — browse practical workflows.

Each launcher lists the available source files with numbers. Enter a number, then choose whether to execute the selected sample. Choosing No compiles the source and prints the generated JavaScript without executing it.

## Function and method invocation

The compiler's `by` instruction starts an argument list without parentheses. It supports constructor calls, mixed positional/named function arguments, and empty method calls:

```deal
myFile be new File by path, "utf8";
myFunc by "data", path: "/test";
myFile clear by;
myFile.clear by;
```

Use `by` for empty calls. `it` and `its` are current-context identifier aliases, not empty-call markers.

## Module paths and command visibility

Use the address prefix that matches the intended resource base: `/Sample` and `/deal/core` are application-root-relative; `./helpers` and `../shared` follow the importing source file; and an unprefixed path such as `modules/catalog` is relative to the process working directory. Remote module URLs may be imported directly. A leading slash is origin-root-relative only when resolving against an HTTP(S) source.

Named action, function, and definition commands are globally attached by default. `Private command` keeps a command local; `Public command` explicitly requests global attachment. See the [DEAL.JS reference](https://github.com/DEAL-X/DEAL-JS/blob/development/README.md) for the full examples.

## Tutorials

1. Getting started — variables, iteration, and declarative instructions.
2. Browser and Fetch — synchronous browser and Fetch calls, with explicit asynchronous alternatives.
3. Commands — command-oriented iteration and formatted output.
4. Functions and commands — reusable JavaScript functions and DEAL command declarations.
5. Selection and collections — built-in SELECT and COLLECT Start instructions (unquoted and nested projections), plus DISTINCT and multi-key DISTINCT BY.
6. Async Fetch — explicit `fetchAsync()` and `jsonAsync()` Promise composition.
7. File and resources — create, append, and read local text files.
8. Strings and templates — interpolation, matching, and text transformation.
9. Objects and properties — object spread, property enumeration, and mapping.
10. Conditions and loops — branching and repeated operations.
11. Error handling — try/catch and validation failures.
12. Functions and callbacks — passing functions as values and composing transformations.
13. Async functions — promises, async functions, and Promise.all.
14. Array operations — map, filter, and reduce.
15. WILL and STAY — Promise composition and waiting for host Tasks.
16. Synchronous Response bodies — direct body readers, asynchronous counterparts, and body-consumption checks.
17. Collection queries — native `where`, multi-key `order by`, and `limit count, offset` syntax with executable assertions.

Start with lessons 1–5 for the language foundations and built-in data shaping. Continue through browser, files, strings, objects, control flow, errors, functions, and async lessons. Lesson 17 introduces declarative collection querying after you understand records and arrays.

## Practical workflows

- Selector-Operations — exercise `all`, `any`, `one`, nested property paths, recursive object predicates, regular-expression matching, `select` projections, and array-like DOM collections using deterministic fixtures.
- Comparer — compare text values using the Console host.
- Shopping-Cart — append structured cart records, search them, and calculate totals interactively.
- Search-in-Folder — inspect a local directory and select matching paths; it prompts for the directory and search expression.
- Research-Catalog-Processing — normalize, validate, deduplicate, and persist accepted/rejected records without live acquisition.
- Collection-Processing — filter, project unquoted property names, remove duplicate records by key, and aggregate structured records.
- Collection-Query-Paging — combine native filtering, multi-key ordering, paging, projection, and aggregation using local example data.
- Jsonl-File-Workflow — round-trip JavaScript records through instances of the File class and its records property.
- Browser-Object-Model — use the shared BrowserPage API inherited by Browser; Browser.Open creates a page, BrowserPage.Open resets history and navigates the same page, and the navigation methods return BrowserPage.
- Browser-Driver — verify the unified BrowserPage API across Chrome, Edge, and Firefox.
- Web-Scraping-1 — reuse one browser.page to collect page titles and heading markup.
- Web-Scraping-2 — use `all`, `one`, `any`, and built-in `select` against live browser DOM elements; follow Google SERP pagination and save unique titles, URLs, displayed URLs, and descriptions as JSONL without regex or XPath parsing.
- Website-Collecting — fetch JSON from multiple endpoints.
- Api-Catalog-Collection — normalize a small public JSON API response and save a JSONL snapshot.
- Inventory-Report — calculate inventory value and identify items below reorder levels.
- Text-Analysis — normalize text and rank word frequencies.
- Validation-Pipeline — validate incoming records and separate accepted/rejected data.
- Task-Board — summarize work by status and priority.
- Nested-Data-Transformation — flatten nested data and calculate grouped totals.
- Json-Configuration — persist and restore a JSON configuration file.
- By-Invocation — execute constructor arguments, mixed positional/named function arguments, empty calls, and suffix-style method calls with the `by` instruction; runtime assertions verify argument preservation and method invocation, and it is included in the deterministic sample regression set.

## Host requirements

- The Console host sets `ApplicationDirectory` to `AppContext.BaseDirectory`; use `/deal/...`, `/console/...`, and `/Sample/...` for resources installed with the application. Unprefixed paths such as `fixtures/data.json` remain relative to the process working directory.
- Samples that use the optional `Select` namespace should explicitly import `Use /deal/query/select;`; built-in SELECT/COLLECT syntax remains compiler functionality. Selector commands are loaded with `Use /deal/query;`; explicit selector sources do not access the default browser document, so in-memory selector scenarios need no browser. `all` returns every match, `one` returns the first match or null, and `any` returns a scalar only when exactly one match exists. The DEAL.JS project includes this module in its host output so the application-root import is available to Console and other referencing applications.
- Browser practicals require a working browser driver and an installed browser. Network examples require network access.
- `browser.open(url)` creates a new page and returns a `BrowserPage`; `browser.page.open(url)` navigates the same page after clearing its complete history. `browser.load(url)` and `browser.page.load(url)` navigate the current page normally. The shared navigation methods return the affected `BrowserPage` for chaining. Full-history reset is supported by Chrome and Edge; Firefox's current WebDriver BiDi session does not expose the required reset operation. File picker operations are named `OpenFiles` and `SaveFile`. `browser.pages` is the collection of page handles. `IsLoaded` reports document readiness, while `IsCompleted` reports the page completion monitor state after document readiness, tracked requests/resources, and a quiet DOM interval.
- `./` and `../` resolve relative to the source file declaring the resource request. File examples import `Use /deal/data/file;` and instantiate the class with `new File(path)`; its methods and properties delegate to `application.Engine.Resource`.
- The automated sample compatibility workflow compiles every .djs sample and executes the deterministic local scenarios, including Comparer, Shopping-Cart, Research-Catalog-Processing, the collection lessons, and the local-file practicals. Shopping-Cart is supplied an empty first search so the all-record path is exercised. Browser and external-network scenarios are compile-checked only. The collection-query examples use in-memory records; article/scraped datasets are intentionally not used in this learning path.
- The executable subset is declared in [`sample/SampleRegressionTests.cs`](../sample/SampleRegressionTests.cs); keep its paths aligned with the real filenames above. CI also runs `--test-resource-interop`, which exercises the Resource API and the local File-module integration independently of the sample catalog.

## Language reference and runtime verification

All samples use the current DEAL.JS grammar. For the complete syntax reference—including `BY` and its aliases, declarations, commands, reserves, selectors, collection instructions, asynchronous structures, browser APIs, Fetch, and resource paths—see the [DEAL.JS reference](https://github.com/DEAL-X/DEAL-JS/blob/development/README.md) and [quick-start guide](https://github.com/DEAL-X/DEAL-JS/blob/development/SAMPLE.md). The implementation repository's [runtime capability matrix](https://github.com/DEAL-X/DEAL-JS/blob/development/test/README.md) describes the executable host tests. Function predicates can use the natural separator form `all (person => person.active from people)`; the compiler normalizes `from` to `by` and treats it as an argument separator inside the existing call. A nested invocation inside another call can be parenthesized explicitly, for example `outer((myFunc by value))`. Suffix methods use the same instruction, for example `myFile.clear by;`. Promise control flow uses `WILL` with `THEN`, `OTHERWISE`, and `ANYWAY` blocks; both parenthesized and natural invocation forms are supported. These handlers are valid at top level as well as inside functions and other control-flow blocks.

## Folder execution behavior

The shared `Handler.folder` launcher presents files in deterministic natural-name order (so numbered lessons stay in numeric order). Choosing **ALL ITEMS** runs each file sequentially. A failure is reported for that item and does not prevent later files from running, which makes the same launcher suitable for the independent DEAL runtime test suite.
