# latex-kit-boilerplates — agent guide

Templates for starting documents built with [latex-kit](https://github.com/constructive-io/latex-kit): `project`, `workspace` and `module`. `pgpm init` scaffolds from them. See [README.md](./README.md).

## Rules that are specific to this repository

- **This repository is public.** No real people, organisations, agreements, addresses, amounts, project names, machine paths or credentials, in templates, tests, docs or commit messages. Sample data is plainly made up (`Example Co, Inc.`, `sam@example.test`).
- **The sample agreement is an example, not legal advice,** and says so on the page. Do not add real contract wording from anywhere.
- **Nothing built is committed.** No PDFs. `out/` is ignored.
- **The same sample lives in three places:** `project/`, `workspace/packages/templates/` and (the letter only) `module/`. Change a shared template or snippet in all of them.
- **Placeholders** are `____moduleName____` (asked by `pgpm init` itself), `____repoName____`, `____username____`, `____fullName____`, `____email____` and `____moduleDesc____`. A new one needs a question in that template's `.boilerplate.json`.
- **A new template** is a folder with a `.boilerplate.json`, and a block in `scripts/verify.sh`, which fails until it is named there.
- **Pin what TeX runs in.** Each `latex-kit.lock` names the image by digest; update all of them together, with `latex-kit lock`.
- **MIT.** Nothing copied in under another license.

## Before you say it is done

```sh
bash scripts/verify.sh              # scaffolds every template with pgpm, installs, checks
BUILD=1 bash scripts/verify.sh      # also builds the PDFs (needs Docker)
```

Both run in CI. They need `pgpm` (`npm install -g pgpm`), `pnpm` and node.

After changing a template's `.tex`, build it and look at the page:

```sh
BUILD=1 bash scripts/verify.sh /tmp/made
open /tmp/made/harbour-documents/out/agreement-sample/agreement-sample.pdf
```

Say what you looked at. A check cannot see a line that runs off the page.

## Skills

The skills for working with documents live in [latex-kit](https://github.com/constructive-io/latex-kit/tree/main/.agents/skills), not here: `latex-kit`, `latex-kit-sign` and `latex-kit-starter-kits`. `project` and `workspace` install all three into what they scaffold, through the `skills` entry in their `.boilerplate.json`.

When a starter changes what it contains or how it is started, change `latex-kit-starter-kits` over there in the same piece of work.
