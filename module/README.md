# @____username____/____moduleName____

____moduleDesc____

A package of document templates for [latex-kit](https://github.com/constructive-io/latex-kit). It starts with one template, `letter`.

| Folder | |
|---|---|
| `templates/<name>/` | `template.tex` and `schema.ts` |
| `snippets/` | Pieces shared between templates |
| `clauses/` | Versioned clauses for `\clause{id}` |
| `bundles/` | Sets of templates that go out together |

## Build from it

A latex-kit project that depends on this package points its config at it:

```ts
// latex-kit.config.ts
import { defineConfig } from 'latex-kit';

const pkg = 'node_modules/@____username____/____moduleName____';

export default defineConfig({
  templates: `${pkg}/templates`,
  snippets: `${pkg}/snippets`,
  clauses: `${pkg}/clauses`,
});
```

The package must be installed inside that project: latex-kit only reads snippets from within the project folder.
