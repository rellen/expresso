# Contributing

This document tells you how to make a change to Expresso and send it as a pull request.

## Make a change

1. Get the toolchain. [The toolchain](docs/development/toolchain.md) gives the versions and
   how to get them, with Nix or without it.
2. Read [Branches, commits and pull requests](docs/development/git.md). It gives the
   conventions for a branch, a pull request and a commit message. "Prose style" below tells
   how to write English text.
3. Make a branch. Do not commit to `main`.
4. For a change to the DSL, change [`usage-rules.md`](usage-rules.md) too. That file gives
   an AI agent the rules of Expresso in the project of a user.
5. Run `mix check` before each commit. [The checks](docs/development/checks.md) tells what
   each check needs.
6. Push the branch, and open a pull request. In the pull request, tell the maintainer which
   checks you ran.

The maintainer merges the pull request. A change that needs more than one pull request goes
as a stack, and [Branches, commits and pull requests](docs/development/git.md) tells how
to open one.

## Prose style

Write all English text in Simplified Technical English (ASD-STE100, Issue 9), and write no
mannered prose. [Prose style](docs/development/prose-style.md) gives each rule, with
examples.

## Documents for a contributor

[Development](docs/development.md) lists the documents for a contributor, and
[Architecture](docs/architecture.md) tells how the code makes an HTML document from a deck.
