Taipei Game Developer Forum Official Site
===
[![Rails](https://github.com/TGDF/official-site/actions/workflows/main.yml/badge.svg)](https://github.com/TGDF/official-site/actions/workflows/main.yml)

This is a Rails application for [Taipei Game Developer Forum](https://tgdf.tw) to building a website for their annual event site.

## Requirements

The versions below are the floors the code relies on.

| Dependency | Version |
|---|---|
| Ruby | ~> 3.4.0 |
| Rails | ~> 8.1 |
| PostgreSQL | 15+, for `NULLS NOT DISTINCT` indexes |
| Node.js | latest LTS |
| pnpm | the version `package.json` pins |

* `jsbundling-rails` (using `esbuild` for JavaScript bundling)
* `cssbundling-rails` (using `tailwindcss` for CSS bundling)

## Development

### Setup

We already setup for install environments, just execute setup script.

```
$ ./bin/setup
```

Also, install JavaScript dependencies:
```
$ pnpm install
```

Notice that this project processes images with Active Storage, make sure you have installed [libvips](https://www.libvips.org/install.html).

### Starting Server

`./bin/dev` will run the processes defined in `Procfile.dev` (like the Rails server and asset builders).

```
$ ./bin/dev
```

### Style Guide

`./bin/setup` points git at the hooks in `.githooks`: each commit runs RuboCop on the staged files, and each push runs the full local CI.

```
$ bin/ci
```

## Contribute

We are welcome to receive yours issue and pull request, if you found any problem about our system.

