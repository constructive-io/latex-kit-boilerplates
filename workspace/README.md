# ____repoName____

Document templates kept as a package, and a project that builds every one of them. Built with [latex-kit](https://github.com/constructive-io/latex-kit). Every name, address and amount here is made up.

```sh
pnpm install
pnpm check      # templates, schemas, records and bundles agree (no TeX needed)
pnpm draft      # project/out/<document>/<document>-draft.pdf
pnpm final      # finished PDFs; mints each document's ID once
```

Building needs Docker. `pnpm doctor` says whether this machine is ready.

## What is here

| | |
|---|---|
| `packages/templates/` | `@____username____/____repoName____`: the templates, snippets, clauses and bundles |
| `project/` | A latex-kit project that installs that package and builds from it: `data/`, `documents/`, `out/` |
| `scripts/bundles.mjs` | Checks bundles, and starts a set of documents from one |

The templates are a package so other projects can use them: by `workspace:*` here, or from npm once you publish it. The project reads them from `node_modules`, exactly as an outside project would.

## Other ways to print a template

```sh
pnpm blank      # an empty form to write on
pnpm names      # every field's name in brackets
pnpm review     # drafts with filled-in values in red, and missing ones as blanks
```

## Write a template

A template is a real `.tex` file. latex-kit fills in a few macros and leaves every other byte alone:

| Macro | |
|---|---|
| `\field{client.name}` | A value from the record. Filters: `\field{fee\|money}`, `\field{date\|date:long}`, `\field{body\|paragraphs}` |
| `\when{noticeDays}{…}\otherwise{…}` | Print something only when a value is there |
| `\each{items}{item}{…}` | Repeat for every entry in a list |
| `\snippet{letterhead}` | A shared piece from `snippets/` |
| `\signature{client}` | A signature block for a party. It also marks where they sign |
| `\formfield[blank=label,label={Client}]{…}` | How a blank form prints this spot, or `type=`/`who=` to mark your own spot to sign |
| `\docid` | The document's ID |

`schema.ts` beside it says what the record must hold (zod). `pnpm check` compares every template, schema and record without running TeX.

After changing a `schema.ts`, run `pnpm typegen` and commit what it writes.

## Bundles

A bundle is a set of templates that go out together, filled from one shared record:

```sh
pnpm bundle new welcome acme      # one record in project/data/engagements/, one document per template
```

## Builds and releases

`.github/workflows/documents.yml` runs on GitHub with nothing to set up:

- **Every push and pull request:** checks the templates and records, builds every template as an empty form and every document as a draft, and keeps the PDFs as a download on the run (the `documents` artifact).
- **Every tag like `v1.0.0`:** attaches the PDFs to a GitHub release: each empty form, and the finished copy of every document that has a `docId`.

```sh
git tag v1.0.0 && git push --tags
```

A document gets its `docId` the first time you run `pnpm final` yourself; commit the record afterwards. Until then it is left out of releases, because an ID minted on a build machine would be thrown away. Built PDFs are never committed.

## Get one signed

A final build of the agreement also writes `agreement-sample.form.json`: the page and position of each signature and date line. Two ways to use it:

```sh
# sign it yourselves: a signing page over the real PDF, with a sealed audit trail
pnpm exec latex-kit-sign send project/out/agreement-sample/agreement-sample.pdf \
  --signer 'provider=Sam Sample <sam@example.test>' \
  --signer 'client=Pat Placeholder <pat@example.test>'
pnpm exec latex-kit-sign serve

# or sign through another app: a copy with numbered yellow boxes showing where each field goes
pnpm guide
```

`send` prints a private link and a 6-digit code for each signer. It emails nobody: you send them. Envelopes are kept in `.latex-kit-sign/`, which is ignored by git because it holds signers' details. See [`@latex-kit/sign`](https://www.npmjs.com/package/@latex-kit/sign) for what is recorded and what it does not do.

## Add a template package

```sh
cd packages
pgpm init --repo constructive-io/latex-kit-boilerplates --template module
```
