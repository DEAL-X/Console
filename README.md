# DEAL (Declarative and Extensible Abstract Language) Environment
DEAL is a **declarative**, **user-friend**, **deterministic**, **explicit**, **hybrid**, **interoperable**, **modular**, **extensible**, **abstract**, **reusable**, declarative language designed for deterministic compilation into executable target languages, (JavaScript for DEAL.JS). That represents computational instructions using constrained natural-language-like syntax while preserving unrestricted target machine language interoperability and supporting an extensible vocabulary.
* DEAL is understandable by humans, generatable by AI, and compilable by the machine.
* DEAL instructions will parse directly into complex and optimized pure target machine language code to use everywhere.
* You can write pure target machine language between your instructions freely.

Start DEAL.JS directly using the tutorials [here](https://github.com/DEAL-X/JS/blob/main/README.md)...

## Browser prerequisite

Start Chrome or Edge with remote debugging enabled. For example:

```powershell
# Close all Chrome processes first, then:
& "$env:ProgramFiles\Google\Chrome\Application\chrome.exe" `
  --remote-debugging-port=9222 `
  --user-data-dir="$env:LOCALAPPDATA\DEAL\ChromeProfile"
```

The profile directory is intentionally separate from the user's everyday profile. Chromium may refuse remote debugging against the default profile in recent versions. Keep the debugging endpoint bound to localhost; do not expose port 9222 to an untrusted network.

## JavaScript examples

```javascript
const response = fetch("https://example.com/");
console.log(response.status, response.ok);
const html = response.text();

const posted = fetch("https://example.com/api", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ name: "DEAL" })
});
```

```javascript
const page = load("https://example.com/");
console.log(page.Title);
console.log(page.Evaluate("document.title"));
console.log(page.GetDocumentHtml());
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
    return data.jsonAsync();
end;
then begin:
    Print(data);
end;
otherwise begin:
    Log.error(reason);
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

## Built-in collection instructions

`select` and `collect` are built-in DEAL instructions handled by the tokenizer and assembler. Their implementations live in the core runtime and are loaded with `Use deal/core;`; a separate `Use deal/select;` is not required for either instruction. The optional `select all`, `select any`, and `select one` helpers remain in `deal/select` and are loaded automatically when those forms are used.

Use unquoted property names before `from`. The assembler turns bare field identifiers into string selectors, while the final expression remains the source:

```deal
Consider names be select Name from local folder path;
Consider records be select Name, Price from products;
```

Quoted selectors remain supported for compatibility. Existing `select all`, `select any`, and `select one` helpers remain available.

`collect` uses the existing collection algorithm: it merges object arguments, recursively expands arrays, and assigns positional scalar arguments to `COLUMN1`, `COLUMN2`, and so on:

```deal
Consider record be collect({ Name: "Ada" }, { Language: "ALGOL" });
```

`distinct` is an assembler instruction that filters a collection to the first occurrence of each value:

```deal
Consider uniqueNames be names distinct;
```

For primitive values this uses JavaScript `indexOf` equality; object values are distinct by reference identity.

## Compatibility and explicit limitations

This implementation deliberately provides a native JavaScript-facing Fetch shape over .NET `HttpClient`, but it is not a browser networking stack. In particular:

- CORS, service workers, browser cache, browser cookie partitioning, browser credentials policy and browser `Request` modes are not implemented by `HttpClient`.
- The initial implementation buffers response bodies. `ReadableStream`, streaming uploads/downloads, `duplex`, and true backpressure are not implemented.
- `redirect: "follow"` is supported by the transport's default handler. `manual` and `error` are not yet implemented with full browser semantics.
- `AbortSignal` cancellation is bridged through the injected host object's `Abort` method; host cancellation/timeout exceptions are thrown by synchronous calls and reject the corresponding asynchronous calls.
- `FormData`, `Blob`, URLSearchParams bodies, browser-managed cookies, and opaque responses require further parity work before claiming full browser Fetch conformance.
- Browser page objects are remote CDP proxies, not local DOM `Window` objects. Use `Evaluate`, `GetDocumentHtml`, and `GetDocumentText` for synchronous access; their explicitly named `...Async()` counterparts remain available.
- `load()` creates a new tab in the already-running Chromium instance. It does not silently attach to an arbitrary existing tab.
- CDP's `/json/new` endpoint and remote-debugging behavior vary by Chromium version. Keep the browser endpoint configurable and localhost-only.

The browser connection uses the Chrome DevTools Protocol over WebSocket and does not add Playwright, Selenium, or a second browser runtime.
