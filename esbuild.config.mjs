// Bundles app/javascript into app/assets/builds; `--watch` keeps rebuilding on change.
//
// Watching runs through the JS API rather than the CLI: the esbuild binary is then a child of
// this process tied to it by a pipe, so it stops whenever this process does, while stdin plays
// no part. The CLI's own `--watch` stops when stdin closes, as under a background `bin/dev`, and
// its JS launcher does not pass a stop signal on to the binary.
import * as esbuild from "esbuild"

const options = {
  entryPoints: ["app/javascript/*.*"],
  bundle: true,
  sourcemap: true,
  outdir: "app/assets/builds",
  publicPath: "assets",
  logLevel: "info"
}

if (process.argv.includes("--watch")) {
  const context = await esbuild.context(options)
  await context.watch()
} else {
  await esbuild.build(options)
}
