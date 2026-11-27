# latex-kit-boilerplates

<p align="center" width="100%">
  <img height="250" src="https://raw.githubusercontent.com/constructive-io/constructive/refs/heads/main/assets/outline-logo.svg" alt="Constructive" />
</p>

<p align="center" width="100%">
  <a href="https://github.com/constructive-io/latex-kit-boilerplates/actions/workflows/ci.yml">
    <img height="20" src="https://github.com/constructive-io/latex-kit-boilerplates/actions/workflows/ci.yml/badge.svg" alt="CI status" />
  </a>
  <a href="https://github.com/constructive-io/latex-kit-boilerplates/blob/main/LICENSE"><img height="20" src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license" /></a>
</p>

<p align="center" width="100%">
  Start documents that are built from templates and records, and signed: letters, agreements, forms.
</p>

A document made here is a LaTeX template with a few macros in it:

```latex
This Agreement is made as of \field{effectiveDate|date:long} between
\textbf{\field{provider.name}} and \textbf{\field{client.name}}.

\signature{provider}\hfill\signature{client}
```

and a record that fills it:

```yaml
template: agreement
data:
  effectiveDate: "2026-01-15"
  provider: { $ref: orgs/example-co }
  client: { $ref: orgs/sample-client }
```

[latex-kit](https://github.com/constructive-io/latex-kit) checks the two against a schema, builds the PDF in a pinned TeX image so the same record always gives the same file, and writes down where each party signs. [`@latex-kit/sign`](https://www.npmjs.com/package/@latex-kit/sign) takes it from there: a signing page with a sealed audit trail, or a guide for placing the fields in another signing app.

## Start one

```sh
npm install -g pgpm
pgpm init --repo constructive-io/latex-kit-boilerplates --template project --moduleName my-documents
cd my-documents
pnpm install
pnpm check      # templates, schemas and records agree (no TeX needed)
pnpm draft      # out/<document>/<document>-draft.pdf
pnpm final      # finished PDFs, and <document>.form.json: where each one is signed
```

Building needs Docker. `pnpm doctor` says whether a machine is ready.

Or with latex-kit itself, which reads the same starters:

```sh
npx latex-kit init my-documents --template project
```

## Templates

| Template | Makes | Start it with |
| --- | --- | --- |
| [`project`](./project) | One folder of documents: templates, data, records, and a workflow that builds the PDFs and releases them on a tag. Works on its own, or dropped into any pnpm workspace as one more package | `pgpm init --repo constructive-io/latex-kit-boilerplates --template project --moduleName <name>` |
| [`workspace`](./workspace) | A pnpm workspace: the templates as a package others can install, a project that builds every one of them, bundles, and a workflow that builds the PDFs and releases them on a tag | `pgpm init workspace --repo constructive-io/latex-kit-boilerplates --template workspace --name <name>` |
| [`module`](./module) | One more template package inside a workspace | `pgpm init --repo constructive-io/latex-kit-boilerplates --template module --moduleName <name>` (run in `packages/`) |

Which one:

- **A few documents, or adding documents to something that already exists:** `project`. It is self-contained, so it sits happily inside an application's repository.
- **Templates that several projects will share:** `workspace`. The templates are a package; projects install it, by `workspace:*` or from npm.

Every name, address and amount in them is made up.

## How it works

- **A template is a real `.tex` file.** Only a few macros are replaced (`\field`, `\when`, `\each`, `\snippet`, `\signature`, `\docid`); every other byte is kept. Layout is LaTeX's job.
- **A record is data.** YAML, JSON or TypeScript. Shared records (`data/orgs/…`) are pulled in with `$ref`, so an address is written once.
- **The schema is the contract.** `schema.ts` beside each template says what a record must hold. `pnpm check` compares all three without running TeX.
- **One template prints several ways.** A draft with a watermark, the final, an empty form to write on, the field names in brackets, and a review copy with filled-in values in red.
- **Signing comes from the build.** `\signature` blocks mark their own lines, and `\formfield[type=…,who=…]{…}` marks any other spot. Nobody drags boxes by hand.
- **Nothing built is committed.** PDFs land in `out/`.

## Agent skills

`project` and `workspace` come with seven skills in `.agents/skills/`, so a coding agent opening the new folder knows how to work in it. They live in [latex-kit](https://github.com/constructive-io/latex-kit/tree/main/.agents/skills):

| Skill | Use it to |
| --- | --- |
| `latex-kit` | Write templates, schemas and records; build, and print blank forms |
| `latex-kit-components` | Compute tables, totals and exhibits in TypeScript; versioned clauses; typed records |
| `latex-kit-review` | Redline against an earlier version, see what the record filled in, build another language or the signed copy |
| `latex-kit-import` | Turn a Word, Markdown, HTML or older LaTeX document into a template |
| `latex-kit-sign` | Get a PDF signed, or place its fields in another signing app without guessing |
| `latex-kit-reproducible-builds` | Pin the image, prove a PDF is byte-identical, build in CI, fix a build that will not run |
| `latex-kit-starter-kits` | Start more projects and template packages, and write your own starters |
An eighth, `latex-kit-papers`, is for papers and plain `.tex` files: `npx skills add constructive-io/latex-kit --skill latex-kit-papers`.

## Working on the templates

```sh
bash scripts/verify.sh              # scaffolds every template with pgpm, installs, and checks each
BUILD=1 bash scripts/verify.sh      # also builds the PDFs and checks where they are signed (needs Docker)
```

`scripts/verify.sh FOLDER` keeps what it scaffolded, to look at.

## Related

- [latex-kit](https://github.com/constructive-io/latex-kit): the template language, the builder, and the signing packages.
- [pgpm-boilerplates](https://github.com/constructive-io/pgpm-boilerplates): where `pgpm init` gets its default workspaces and modules.

## License

[MIT](./LICENSE)
