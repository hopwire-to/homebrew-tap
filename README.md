# Hopwire Homebrew tap

The [Hopwire](https://hopwire.to) CLI for Homebrew, on macOS and Linux.

```bash
brew install hopwire-to/tap/hopwire
```

Then put Hopwire in front of a local service:

```bash
hopwire http 3000
```

Update with `brew upgrade hopwire`. The CLI never asks whether there is a newer version; Homebrew does that when you run it.

## What the formula does

It installs the [`hopwire` package from npm](https://www.npmjs.com/package/hopwire), pinned by version and SHA-256, into Homebrew's own prefix and runs it with Homebrew's Node.js. It is the same package as `npm install -g hopwire`, built from [hopwire-to/cli](https://github.com/hopwire-to/cli) (Apache-2.0).

## Documentation

[hopwire.to/docs](https://hopwire.to/docs/)

## Releases

A workflow in this repository ([bump.yml](.github/workflows/bump.yml)) looks for a new release on npm every hour. It checks the tarball against the integrity value of the npm registry, installs and tests the new formula on macOS and Linux, and only then commits it.
