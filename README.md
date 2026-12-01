Taipei Game Developer Forum Official Site
===
[![Rails](https://github.com/TGDF/official-site/actions/workflows/main.yml/badge.svg)](https://github.com/TGDF/official-site/actions/workflows/main.yml)

This is a Rails application for [Taipei Game Developer Forum](https://tgdf.tw) to building a website for their annual event site.

## Requirements

* Ruby ~> 3.3.0
* Rails ~> 8.0.2
* PostgreSQL 9.6+
* Node.js (Latest LTS version recommended)
  * Yarn (Latest version recommended)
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
$ yarn install
```

Notice that this project use [carrierwave](https://github.com/carrierwaveuploader/carrierwave#adding-versions) gem as file uploader, make sure you have installed its dependency imagemagick [mentioned here](https://github.com/carrierwaveuploader/carrierwave#adding-versions)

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

