# @____username____/____repoName____

Document templates for [latex-kit](https://github.com/constructive-io/latex-kit), as a package: another project installs it and builds from it.

| Folder | |
|---|---|
| `templates/<name>/` | `template.tex`, `schema.ts`, and the generated `<name>.schema.json` and `types.d.ts` |
| `snippets/` | Pieces shared between templates |
| `clauses/` | Versioned clauses for `\clause{id}` |
| `bundles/` | Sets of templates that go out together, filled from one record |

A project uses it by pointing its `latex-kit.config.ts` at the installed package; see `project/` in this workspace.
