# Agent Access

AI agents read the public content of each year as Markdown, either from `.md` pages or from the MCP endpoint at `/mcp`. Both render the same `*.md.erb` templates, so a page and a tool answer with the same text.

```
.md page  ──┐
            ├──▶ *.md.erb templates ──▶ Markdown text
/mcp tool ──┘
```

## Discovery

An agent finds the Markdown and the MCP endpoint from any page of a year. `AgentsController` serves the two indexes; `MarkdownNegotiation` adds the links to each page that has a `*.md.erb` template.

| Entry | Points to |
|---|---|
| `/llms.txt` | The `.md` page of each item the navigation shows, and `/mcp` while it is on |
| `/.well-known/api-catalog` | `/mcp`, with `/llms.txt` as its documentation (RFC 9727); empty while `/mcp` is off |
| `Link` header and `<head>` | The page's `.md` (`rel="alternate"`) and the API catalog (`rel="api-catalog"`) |

## Markdown Pages

A page with a `*.md.erb` template answers Markdown at its `.md` URL. It also answers Markdown when the `Accept` header ranks `text/markdown` above `text/html`, as agents send it, and then names `Accept` in `Vary`. Every other page keeps its HTML.

| Page | Markdown URL |
|---|---|
| Home | `/index.md` (the root takes no format) |
| Agenda | `/agenda.md` |
| Speakers, a speaker | `/speakers.md`, `/speakers/:slug.md` |
| News, an article | `/news.md`, `/news/:slug.md` |
| Code of conduct | `/code_of_conduct.md` |
| Partners | `/sponsors.md` |
| Indie games, night market | `/indie_spaces.md`, `/night_market.md` |

The output is text only. Rich text is converted by `MarkdownHelper`: an image keeps only its alt text, and leftover spacing and heading emphasis are dropped. Agenda times state Asia/Taipei.

## MCP Endpoint

The host decides which years `/mcp` answers for. The apex covers every year, so each call names one with `event`, the year's domain. A year host serves its own year only.

| Host | Tools | `event` |
|---|---|---|
| Default domain | `events`, then the five below | required |
| A site's domain | `tickets`, `agenda`, `speakers`, `news`, `code_of_conduct` | absent |
| Any other | 404 | — |

Each tool lives in `app/tools` and reads through the same model scopes as its page. It answers only while its year opens the tool's section ([multi-tenancy.md](multi-tenancy.md#site-sections)), and an error otherwise. It renders its template for the site and locale it was given. A miss returns an error result that names the call that finds the right id.

## Requests

`McpController` hands every request to the SDK's transport. The transport is stateless and answers JSON, so any instance can serve any request.

| Check | Rule |
|---|---|
| Flag | `/mcp` answers 404 until Flipper's `mcp` is on |
| Origin | None or a TGDF year passes; any other site gets 403 |
| Rate | 60 requests a minute per client IP (`Rack::Attack`) |
| Method | `GET` gets 405, as no stream is kept open |

Each request logs one `[MCP]` line with its method, tool and arguments. A tool that raises reaches Sentry with its tool, action and event.
