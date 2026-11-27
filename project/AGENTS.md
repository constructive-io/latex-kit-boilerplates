# ____moduleName____ — agent guide

Documents built with [latex-kit](https://github.com/constructive-io/latex-kit): a template in `templates/`, a record in `documents/`, a PDF in `out/`. [README.md](./README.md) lists the macros and commands.

Seven skills came with this folder, in `.agents/skills/`. Read the one that fits before working:

- `latex-kit`: writing templates, schemas and records; building, blank forms.
- `latex-kit-components`: tables, totals and exhibits in TypeScript; versioned clauses; typed records.
- `latex-kit-review`: redlines, what the record filled in, other languages, the signed copy.
- `latex-kit-import`: turning a Word, Markdown, HTML or older LaTeX document into a template.
- `latex-kit-sign`: getting a PDF signed, or placing its fields in another signing app.
- `latex-kit-reproducible-builds`: pins, engines, CI, and a build that will not run.
- `latex-kit-starter-kits`: starting more projects or template packages.

## Rules

- **A template is LaTeX.** Change wording and layout in `template.tex`. Only the macros in the README are replaced; everything else is kept byte for byte.
- **Data goes in records, never in templates.** A name, date or amount typed into `template.tex` will be in every document built from it.
- **A new field needs three things:** `\field{…}` in the template, an entry in `schema.ts`, and a value in each record.
- **Never edit a document's `docId`,** and never reuse one. A final build mints it once.
- **Nothing built is committed.** `out/` and `.latex-kit-sign/` are ignored; the second holds signers' details.
- **Do not send signing links or email anyone** unless the person you work for asked for exactly that.

## Before you say it is done

```sh
pnpm check      # must pass
pnpm draft      # must build every document
```

Then open the PDF you changed and say what you looked at. `pnpm check` cannot see a line that runs off the page or a signature block split across two pages.
