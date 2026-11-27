import { defineConfig } from 'latex-kit';

// Templates come from the package, the same way a project outside this
// workspace would use a published version of it.
const pkg = 'node_modules/@____username____/____repoName____';

export default defineConfig({
  templates: `${pkg}/templates`,
  snippets: `${pkg}/snippets`,
  clauses: `${pkg}/clauses`,
  // a blank form is one a person writes on: empty lines, not labelled ones
  blanks: 'lines',
});
