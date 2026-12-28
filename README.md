# DEAL (Declarative and Extensible Abstract Language) Environment
DEAL is a **declarative**, **user-friend**, **deterministic**, **explicit**, **hybrid**, **interoperable**, **modular**, **extensible**, **abstract**, **reusable**, declarative language designed for deterministic compilation into executable target languages, (JavaScript for DEAL.JS). That represents computational instructions using constrained natural-language-like syntax while preserving unrestricted target machine language interoperability and supporting an extensible vocabulary.
* DEAL is understandable by humans, generatable by AI, and compilable by the machine.
* DEAL instructions compile into optimized target-language code that can run wherever the selected runtime is available.
* You can write ordinary target-language code between DEAL instructions whenever direct interoperability is useful.

Start with the [Console sample collection](Sample/README.md). It contains a numbered DEAL-first tutorial path, practical workflows, and host-specific run instructions.

## BY invocation instruction

Use the DEAL `by` instruction to invoke a constructor, function, or method without writing parentheses. It accepts positional and named arguments, and a trailing `by` invokes a method with no arguments:

```deal
myFile be new File by path, "utf8";
myFunc by "data", path: "/test";
myFile clear by;
myFile.clear by;
```

The constructor compiles to `new File(path, "utf8")`. Calls containing named arguments use `DEAL.invoke` so positional values and named values share the compiler's parameter-metadata handling. Empty member calls compile to ordinary JavaScript method calls.
Use `by` for empty calls. `it` and `its` are current-context identifier aliases, not empty-call markers.

## Built-in collection instructions

`select` and `collect` are built-in DEAL **Start instructions**, following the same token/parse/assemble route as other start instructions; they are not registered as function keywords. `distinct` remains a collection suffix instruction. Ordinary property selection and collection no longer require `Use deal/query;`:

```deal
Consider selected be select Path, Name from files;
Consider uniqueRecords be records distinct by Path, Name;
Consider summary be collect({ Category: "files" }, { Count: selected.length });
```

Bare identifiers before `from` are treated as property names. Quoted selectors remain supported. Use `Use /deal/query;` to load the `all`, `any`, and `one` selector commands for DOM nodes, browser-backed array-like collections, arrays, iterables, and objects. Use `Use /deal/query/select;` only when you need the optional `Select` namespace wrappers such as `select all`, `select any`, and `select one`; the ordinary `select` projection remains a compiler instruction. The [Selector-Operations practical](Sample/practicals/Selector-Operations.djs) demonstrates the selector behavior.

## Query collections with DEAL

Use `where` to filter, `order by` to sort on one or more keys, and `limit count, offset` to page the result. Clause separators are commas:

```deal
Use /deal/core;

Consider records be [
    { a: 2, b: 22, c: 230 },
    { a: 1, b: 23, c: 301 },
    { a: 1, b: 21, c: 130 },
    { a: 4, b: 24, c: 140 }
];

Consider middle be records order by a des, b asc, limit 2, 1;
Consider matching be records where a is 1 and b > 2, order by b, limit 1;
Consider largeValues be [7, 5, 1, 3, 6, 5, 9, 1] where > 5;
```

The `LIMIT` offset is zero-based. For the first query, sorting puts the `a = 4` record first; count 2 and offset 1 therefore return the `a = 2` record followed by the `a = 1, b = 21` record. The scalar `WHERE` example returns `[7, 6, 9]`.

See [Tutorial 17 — Collection Queries](Sample/tutorials/17-Collection-Queries.djs) and [Collection Query Paging](Sample/practicals/Collection-Query-Paging.djs) for annotated, executable examples. The sample dataset is local and illustrative; article and scraped datasets are deliberately excluded until their syntax and data model are aligned.

## Resource Address Resolution

The Console host configures `ApplicationDirectory` to `AppContext.BaseDirectory`. Use a leading slash when a resource belongs to the installed application tree; use an unprefixed path only when it is intentionally relative to the process working directory.

| Address | Meaning |
|---|---|
| `/deal/core` | Application-root-relative |
| `deal/core` | Process working-directory-relative |
| `./modules/core` | Relative to the requesting source file |
| `../shared/core` | Relative to the parent of the requesting source file |
| `~/Documents/project` | User-home-relative |
| `C:\\Projects\\DEAL` or `\\\\server\\share\\DEAL` | Absolute local path |
| `https://example.com/deal/core` | Absolute remote URL |

When a remote URL is the base context, `/assets/core.js` resolves from that URL's origin root, `./modules/core.js` and `../shared/core.js` resolve relative to the remote source, and `//cdn.example.com/core.js` inherits its scheme. Plain names such as `deal/core` remain local process-working-directory-relative paths, even while a remote module is being compiled.

Use `Use /deal/core;`, `Use /console;`, and `Use /Sample;` for bundled application resources. Keep `./` and `../` for dependencies beside or above the source file. Do not add a slash mechanically: choose the form that matches the intended base.

See the [canonical Engine resource-address specification](https://github.com/DEAL-X/Engine/blob/development/docs/RESOURCE-ADDRESS-RESOLUTION.md) and the [DEAL.JS quick-start guide](https://github.com/DEAL-X/DEAL-JS/blob/development/SAMPLE.md) for the full local/remote contract.

## Browser prerequisite

Start Chrome or Edge with remote debugging enabled. For example:

```powershell
# Close all Chrome processes first, then:
& "$env:ProgramFiles\Google\Chrome\Application\chrome.exe" `
  --remote-debugging-port=9222 `
  --user-data-dir="$env:LOCALAPPDATA\DEAL\ChromeProfile"
```

The profile directory is intentionally separate from the user's everyday profile. Chromium may refuse remote debugging against the default profile in recent versions. Keep the debugging endpoint bound to localhost; do not expose port 9222 to an untrusted network.

## DEAL examples

```deal
Use /deal/core;
Use /deal/web;

Consider response be fetch("https://example.com/");
Print response.status;
Print response.ok;
Consider html be response.text();

Consider posted be fetch("https://example.com/api", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ name: "DEAL" })
});

Consider page be browser.page.load("https://example.com/");
Print page.title;
Print page.evaluate("document.title");
Print page.getDocumentHtml();
Print page.IsLoaded;
Print page.IsCompleted;
```

Use `fetchAsync()`, response readers such as `jsonAsync()`/`textAsync()`, and browser methods such as `loadAsync()` when a Promise is needed. Compose them with JavaScript `await` or DEAL's `WILL` structure. The non-`Async` forms are synchronous and block until the operation completes.

## Synchronous and asynchronous APIs

The default browser commands, Fetch call, and buffered response-body readers are synchronous. They return their values directly and block the calling thread until the operation completes. Use the explicitly named asynchronous counterparts when Promise composition is desired:

- Navigation: `loadAsync()` and `goAsync()`.
- Fetch: `fetchAsync()`.
- Response bodies: `textAsync()`, `jsonAsync()`, `arrayBufferAsync()`, `blobAsync()`, and `formDataAsync()`.
- Browser object methods: use their existing `...Async()` counterparts.

DEAL's `WILL` structure composes a Promise returned by an asynchronous operation:

```deal
Will fetchAsync("https://example.com/data");
then begin:
    return argument jsonAsync();
end;
then begin:
    Print argument;
end;
otherwise begin:
    Log.error argument;
end;
```

`WILL` creates a Promise chain; it does not run a synchronous operation on a background thread.

`STAY` is a synchronous wait for supported host work, such as a .NET `Task` or a launched process:

```deal
const delay = Core.System.Threading.Tasks.Task.Delay(100);
stay(() => delay);
Print("The host Task has completed.");
```

Do not block the V8 execution thread with `STAY` while waiting for a pending JavaScript Promise whose completion requires a JavaScript continuation in that same engine. Let that Promise settle through `WILL`/Promise handlers instead.

## Compatibility and explicit limitations

This implementation deliberately provides a native JavaScript-facing Fetch shape over .NET `HttpClient`, but it is not a browser networking stack. In particular:

- CORS, service workers, browser cache, browser cookie partitioning, browser credentials policy and browser `Request` modes are not implemented by `HttpClient`.
- The initial implementation buffers response bodies. `ReadableStream`, streaming uploads/downloads, `duplex`, and true backpressure are not implemented.
- `redirect: "follow"` is supported by the transport's default handler. `manual` and `error` are not yet implemented with full browser semantics.
- `AbortSignal` cancellation is bridged through the injected host object's `Abort` method; host cancellation/timeout exceptions are thrown by synchronous calls and reject the corresponding asynchronous calls.
- `FormData`, `Blob`, URLSearchParams bodies, browser-managed cookies, and opaque responses require further parity work before claiming full browser Fetch conformance.
- `Browser.Open(url)` creates a new page and returns its `BrowserPage`; `BrowserPage.Open(url)` navigates that same page while replacing its previous history. `Browser.Load(url)` and `BrowserPage.Load(url)` navigate the current page normally. The shared navigation methods return the affected `BrowserPage` for chaining. File pickers use the distinct `OpenFiles` and `SaveFile` methods. Protocol-specific work stays in the internal `BrowserPageSession` implementations.
- Browser `window` and `document` objects are remote protocol-backed proxies, not local in-process DOM objects. Native properties, nested objects, indexed access, assignments, and method calls are exposed through `browser.window`; these synchronous operations still communicate with the selected browser. Use `page.evaluate(...)` when one explicit page-side script is clearer. Explicit `...Async()` counterparts remain available.
- `open()` creates a new page in the already-running Chromium instance. `load()` navigates the current page normally; it does not create another page.
- CDP's `/json/new` endpoint and remote-debugging behavior vary by Chromium version. Keep the browser endpoint configurable and localhost-only.

The browser connection uses the Chrome DevTools Protocol over WebSocket and does not add Playwright, Selenium, or a second browser runtime.

## Current DEAL command visibility and module imports

Module imports use the shared resource-address contract. Use `/module/path` for resources under the configured application root, `./module/path` or `../module/path` for dependencies relative to the importing source file, and an unprefixed path only when the process working directory is the intended base. Absolute drive/UNC paths, explicit `file:///...` URIs, and absolute HTTP(S) URLs retain their respective meanings. A leading slash is application-root-relative for local resources and origin-root-relative when resolving against an HTTP(S) source. `Reuse` forces a registered dependency to be processed again; it does not itself guarantee a fresh remote download.

```deal
Use /deal/core;
Use ./helpers/normalization;
Use ../shared/contracts;
Use https://example.org/modules/catalog.djs;
Reuse ./helpers/normalization;
```

Named DEAL action, function, and definition commands are attached to the global object by default while retaining their local binding. Prefix a command declaration with `Private` to keep it local, or with `Public` to explicitly request global attachment. The global reference is the `globalThis` object supplied to the DEAL.JS compilation wrapper. See the [DEAL.JS command-visibility and module-addressing reference](https://github.com/DEAL-X/DEAL-JS/blob/development/README.md) for examples and compiler behavior.

## Canonical DEAL.JS syntax

This environment follows the current DEAL.JS language and compiler implementation. The canonical reference documents declarations and commands, `RESERVE`, `USE`/`REUSE`, `BY` invocation and its `on`/`to`/`from`/`into`/`that` aliases, `SELECT`/`COLLECT`/`DISTINCT`, collection queries, `WILL`/`STAY`, browser APIs, Fetch, and resource-address semantics. See the [DEAL.JS language reference](https://github.com/DEAL-X/DEAL-JS/blob/development/README.md) and [executable quick-start guide](https://github.com/DEAL-X/DEAL-JS/blob/development/SAMPLE.md). Selector predicates such as `all (person => person.active from people)` are also supported; `from` is a separator inside the existing call, not a nested invocation.
