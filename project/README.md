# ____moduleName____

Documents built from templates and records with [latex-kit](https://github.com/constructive-io/latex-kit). Every name, address and amount here is made up: replace them with yours.

```sh
pnpm install
pnpm check      # templates, schemas and records agree (no TeX needed)
pnpm draft      # out/<document>/<document>-draft.pdf, with a DRAFT watermark
pnpm final      # out/<document>/<document>.pdf; mints each document's ID once
```

Building needs Docker: latex-kit runs TeX in a pinned image, so the same record always gives the same PDF. `pnpm doctor` says whether this machine is ready.

## What is here

| | |
|---|---|
| `templates/<name>/template.tex` | A real LaTeX file with `\field{…}`, `\when`, `\signature` |
| `templates/<name>/schema.ts` | The data that template needs |
| `snippets/` | Pieces shared between templates: `\snippet{letterhead}` |
| `data/` | Records used by more than one document: `{ $ref: orgs/example-co }` |
| `documents/` | One record per document |
| `out/` | Everything built. Not committed |

Two templates come with it: `letter`, and `agreement`, which two parties sign.

## Other ways to print a template

```sh
pnpm blank      # an empty form to write on:        out/<template>/<template>-blank.pdf
pnpm names      # every field's name in brackets:   out/<template>/<template>-names.pdf
pnpm review     # a draft with filled-in values in red, and missing ones as blanks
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
pnpm exec latex-kit-sign send out/agreement-sample/agreement-sample.pdf \
  --signer 'provider=Sam Sample <sam@example.test>' \
  --signer 'client=Pat Placeholder <pat@example.test>'
pnpm exec latex-kit-sign serve

# or sign through another app: a copy with numbered yellow boxes showing where each field goes
pnpm guide
```

`send` prints a private link and a 6-digit code for each signer. It emails nobody: you send them. Envelopes are kept in `.latex-kit-sign/`, which is ignored by git because it holds signers' details. See [`@latex-kit/sign`](https://www.npmjs.com/package/@latex-kit/sign) for what is recorded and what it does not do.

## Add to it

```sh
pnpm exec latex-kit new template invoice
pnpm exec latex-kit new document invoice-0001 --template invoice
```

This folder works on its own, and as one package inside a larger pnpm workspace: nothing in it reaches outside.
