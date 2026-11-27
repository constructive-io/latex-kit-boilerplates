---
name: latex-kit-documents
description: Make documents from templates and records with latex-kit, and get them signed — letters, agreements, forms, anything that is the same layout filled with different data. Use when asked to "make a contract template", "generate a PDF from data", "build an agreement", "fill in this form for these people", "make a blank form", "turn this document into a template", "get this PDF signed", "send this for signature", "where do the signature fields go", or when a document will be produced more than once with different names, dates or amounts.
compatibility: pgpm (npm) to start from a template; Node 22+ and pnpm; Docker to build PDFs; latex-kit 0.6+ and @latex-kit/sign 0.6+
metadata:
  author: constructive-io
  version: "0.1.0"
---

# Documents from templates and records

A template is a LaTeX file with a few macros. A record is the data. latex-kit checks one against the other and builds the PDF.

```
templates/agreement/template.tex   the layout and wording   \
templates/agreement/schema.ts      what a record must hold   >  latex-kit build  ->  out/acme/acme.pdf
documents/acme.yaml                this document's data     /                        out/acme/acme.form.json
```

`acme.form.json` says where each party signs. `@latex-kit/sign` uses it.

## Start

```sh
pgpm init --repo constructive-io/latex-kit-boilerplates --template project --moduleName my-documents \
  --fullName "Ada Marsh" --no-tty
cd my-documents && pnpm install
pnpm check      # works at once, with no TeX
```

Use `--template workspace` (with `pgpm init workspace … --name <name>`) when the templates will be shared between projects as a package.

## Write the template

Write real LaTeX. Put a macro wherever something changes between documents:

| Macro | |
|---|---|
| `\field{client.name}` | A value. Filters: `\|date:long`, `\|money`, `\|paragraphs`, `\|upper`, `\|default:"…"` |
| `\when{x}{…}\otherwise{…}` | Only when a value is there, or true |
| `\each{items}{item}{… \field{item.name} …}` | Once per entry in a list |
| `\snippet{letterhead}` | A shared piece from `snippets/` |
| `\signature{client}` | A signature block for a party |
| `\docid` | The document's ID |

Rules that save trouble:

- **Never type data into a template.** A name, a date or an amount in `template.tex` will be in every document. If it changes between documents, it is a `\field`.
- **Values are escaped for you.** `R&D 100%` in a record prints correctly. Do not escape in the data.
- **A party is an object:** `{ name, address, signer: { name, title, email } }` for an organization; a person has no `signer` and signs for themselves.

Turning an existing document into a template: `latex-kit import file.docx` (or `.md`, `.html`, `.tex`) makes a first pass; `{{x}}` becomes `\field{x}`. Then read it against the original.

## Say what the data is

`schema.ts` beside the template, in zod, using latex-kit's shared types:

```ts
import { ISODate, Money, Party, z } from 'latex-kit';

export const meta = { docIdPrefix: 'AGR', title: 'Services agreement' };

export default z.object({
  effectiveDate: ISODate,
  provider: Party,
  client: Party,
  fee: Money,
  noticeDays: z.number().int().positive().optional(),
});
```

A new field needs three things: the `\field` in the template, the entry here, and a value in each record. `pnpm check` tells you which is missing.

## Write records

```yaml
# documents/acme.yaml
template: agreement
data:
  effectiveDate: "2026-01-15"
  provider: { $ref: orgs/example-co }     # data/orgs/example-co.yaml
  client: { $ref: orgs/acme }
  fee: { amount: 12000, currency: USD }
```

Anything used by more than one document goes in `data/` and is pulled in with `$ref`. `latex-kit new document acme --template agreement` writes a record with every required field.

## Build, and look

```sh
pnpm check      # templates, schemas, records: no TeX
pnpm draft      # with a DRAFT watermark; missing values show as red markers
pnpm final      # the finished PDF; mints the document's ID once and writes it into the record
pnpm blank      # the template as an empty form to write on
pnpm names      # the template with every field's name in brackets
pnpm review     # a draft with filled-in values in red and missing ones as blanks
```

Open the PDF before saying it is right. A check cannot see a heading stranded at the foot of a page, a long name wrapping badly in a signature block, or a table running off the edge. `pnpm review` is the quickest way to see what came from the record.

Never edit a `docId` or reuse one.

## Hints for forms and signing

`\formfield[hints]{content}` prints its content unchanged in a finished document:

```latex
% a blank form prints [Company Name] here instead of a line
\textbf{\formfield[blank=label,label={Company Name}]{\field{company.name}}}

% a spot of your own for someone to sign, outside a \signature block
\formfield[type=signature,who=witness,width=6cm]{}\rule{6cm}{0.4pt}
```

| Hint | |
|---|---|
| `blank=line`, `wide`, `none`, `label` (with `label={…}`) | How a blank prints here. Titles and footers want `label`; a field already sitting on a rule wants `none` |
| `type=signature`, `date`, `initials`, `text` with `who=<party>` | A spot for someone to fill in |
| `width=`, `height=`, `raise=` | That spot's box |

`\signature{party}` marks its own signature and date lines; `who` is the party's path (`client`).

## Get it signed

Two routes, both from the PDF and its `.form.json`.

**With `@latex-kit/sign`:**

```sh
pnpm exec latex-kit-sign send out/acme/acme.pdf \
  --signer 'provider=Sam Sample <sam@example.test>' \
  --signer 'client=Pat Placeholder <pat@example.test>'
pnpm exec latex-kit-sign serve
```

`send` prints a private link and a 6-digit code per signer, once. **It emails nobody, and neither do you** unless the person you work for asked for exactly that: hand them the links and codes. `latex-kit-sign verify <envelope>` checks a finished one. Add `--ordered` when one party must sign first.

**With another signing app:** `pnpm guide` writes `acme.guide.pdf`, the same pages with a numbered yellow box on each spot and a last page listing every position from the top-left corner. Upload the *plain* PDF to the app, and place each field where the guide shows it. Do not estimate positions from the plain PDF, and never send the guide copy for signature.

**A PDF that did not come from a template:** `latex-kit-sign place file.pdf` opens a page to draw the boxes on it; saving writes `file.form.json`, and both routes then work.

## What this does not do

- It does not send email or texts.
- Its seal on a signed file is its own, checked with `verify`; a PDF reader will not show the file as digitally signed.
- It is not legal advice. Whether a document's wording, or a signature made this way, is right for a purpose is for the person responsible to decide.
