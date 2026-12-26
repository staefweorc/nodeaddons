# Node.js addon template

A template for a Node.js native addon: C++ through Node-API, built by node-gyp,
with a typed ESM entry point. It started as the repo where I was learning how
addons work, and there is a fuller example in
[xan105/node-addons](https://github.com/xan105/node-addons/).

You need Node 26, a C++20 toolchain that
[node-gyp supports](https://github.com/nodejs/node-gyp#installation), and
`clang-format` for the commit hook. CI runs on Linux, macOS and Windows.

`src/addon.cc` is the addon. `lib/index.ts` loads the binary with
`createRequire()`, because ESM cannot import `.node` files, and gives it types.

## Starting from it

1. Copy the files, run `git init`, then `npm install`. It compiles the addon and
   installs the git hooks.
2. Replace `@grml/addon-template` in `package.json`, and set `description`,
   `keywords`, `author` and `repository`. Put your name in `LICENSE`.
3. Replace `hello` in `src/addon.cc`, `lib/index.ts` and `test/hello.test.ts`.
4. To rename the binary, change `addon` in `binding.gyp`, in `lib/index.ts` and in
   the last line of `src/addon.cc`.

Commits follow Conventional Commits and `./release.sh v1.2.0` cuts a release.
[black-garden-ants](https://github.com/staefweorc/black-garden-ants) explains both.

## Known quirks

- The addon is compiled on the user's machine. npm 12 skips that step until they
  run `npm install-scripts approve <package>` and `npm rebuild <package>`. Before
  that, importing the package fails with `Cannot find module '../build/Release/addon'`.
  Tell your users in your own README.
- TypeScript 7 is installed as `typescript7`, because TypeDoc still needs the
  TypeScript 6 API under the name `typescript`. `npx tsc` runs version 6. The
  package scripts run version 7.
