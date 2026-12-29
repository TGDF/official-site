# Agent Access

AI agents read the public content of each year as Markdown, either from `.md` pages or from the MCP endpoint at `/mcp`. Both render the same `*.md.erb` templates, so a page and a tool answer with the same text. An administrator's agent signs in to `/mcp/admin` instead, which also reads what is not public yet.

```
.md page   ──┐
/mcp tool  ──┴──▶ *.md.erb templates ──────▶ Markdown text

/mcp/admin ─────▶ admin_tools templates ───▶ Markdown text
   ▲
   └── token an administrator approved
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

## Admin Endpoint

`/mcp/admin` serves an administrator's agent on the default domain. Its tools have the names `/mcp` gives them there and also read what is not public yet. `AdminMcpController` shares the public endpoint's transport and adds the token check.

| Aspect | `/mcp` | `/mcp/admin` |
|---|---|---|
| Hosts | Default domain and every year | Default domain |
| Flipper flag | `mcp` | `mcp_admin`, which also opens the sign-in |
| Caller | Anyone | An agent with a token |
| Reads | Public content | Unpublished content too, never writes |
| Answers may be cached | For everyone | For that administrator only |
| Listed in `/llms.txt` and the catalog | Yes | No |

The rate limit counts both endpoints and the token URL together.

## Admin Tools

An admin tool extends the public one of its name with `AdminTool`. It answers whatever the status of its section and states that status first, so an agent can tell what is public.

| Tool | Reads beyond the public one |
|---|---|
| `tickets` | Nothing more |
| `agenda` | Empty slots and sessions without a slot |
| `speakers` | Every session with its time and rooms |
| `news` | Drafts, each article with its status |

`agenda`, `speakers` and `news` also name the fields without English, which the front fills with Chinese. Their templates sit in `app/views/admin_tools` at the path of the public ones. Under `app/views/admin` they would count as Markdown versions of the admin's own pages.

## Agent Sign-In

Doorkeeper is the authorization server, configured in `config/initializers/doorkeeper.rb`. An agent finds it from the endpoint's 401 answer.

```
agent ──▶ /mcp/admin ──▶ 401 names the resource metadata
      ──▶ /.well-known/oauth-protected-resource/mcp/admin
      ──▶ /.well-known/oauth-authorization-server
      ──▶ /admin/oauth/authorize ──▶ passkey ──▶ approval ──▶ code
      ──▶ /admin/oauth/token ──▶ access and refresh token
```

An agent's client id is the URL of the metadata document it publishes (CIMD). Any agent that publishes one can ask, and there is no registration endpoint. The approval page names the agent, its document's host and the address the code goes to. It warns when that address is on the administrator's own device, where any program can claim to be the agent.

## Agent Tokens

`AdminTokenVerifier` checks the token on every request. Only hashes of tokens are stored.

| Rule | Value |
|---|---|
| Opens | `/mcp/admin` only, named by the agent as `resource` |
| Access token | One hour, renewed with a refresh token |
| Refresh token | Replaced at each renewal; the old one ends when the new token is used |
| Cut off | When the administrator is deactivated or their sign-in is reset |
| Used-up codes and tokens | Deleted a day later, whenever a new token is given (`StaleAuthorizations`) |

A connection has no end date of its own: it lasts while the agent keeps renewing.
