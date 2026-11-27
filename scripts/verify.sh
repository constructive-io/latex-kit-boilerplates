#!/usr/bin/env bash
# Scaffold every template with pgpm, as a person would, and check what came out.
#
#   bash scripts/verify.sh              # scaffold and check, then throw it away
#   bash scripts/verify.sh FOLDER       # the same, and keep what was made in FOLDER
#   BUILD=1 bash scripts/verify.sh      # also build the PDFs (needs Docker)
#
# Needs pgpm (npm install -g pgpm), pnpm and node.
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
made="${1:-$scratch/made}"
mkdir -p "$made"
made="$(cd "$made" && pwd)"

# pgpm reads a template repository from git, so it is given a commit of what is here now.
mkdir "$scratch/templates"
(cd "$here" && tar --exclude .git --exclude node_modules --exclude out -cf - .) | tar -xf - -C "$scratch/templates"
git -C "$scratch/templates" init --quiet
git -C "$scratch/templates" add --all
git -C "$scratch/templates" -c user.name=verify -c user.email=verify@example.com -c commit.gpgsign=false \
  commit --quiet --message "what is here now"

# every folder with a .boilerplate.json must be checked below
checked="project workspace module"
for folder in "$here"/*/; do
  name="$(basename "$folder")"
  [ -f "$folder/.boilerplate.json" ] || continue
  case " $checked " in *" $name "*) ;; *) echo "$name is a template this script does not check"; exit 1 ;; esac
done

init() { # init <folder to run in> <log name> <pgpm init arguments…>
  local where="$1" log="$scratch/$2.log"; shift 2
  (cd "$where" && pgpm init "$@" --repo "$scratch/templates" --no-tty --refresh > "$log" 2>&1) || { cat "$log"; exit 1; }
}
quiet() { # run something, and only show what it printed if it failed
  "$@" > "$scratch/quiet.log" 2>&1 || { cat "$scratch/quiet.log"; return 1; }
}
landed() { # every answer landed, and the template's own config was not copied in
  # .agents holds installed skills, one of which explains placeholders by name
  if grep -rn "____" "$1" --exclude-dir=node_modules --exclude-dir=.agents; then echo "a placeholder was left in"; exit 1; fi
  [ ! -e "$1/.boilerplate.json" ] || { echo ".boilerplate.json was copied in"; exit 1; }
}
spots() { # the agreement's two signature blocks each mark a signature and a date
  node -e "const f=require('$1'); const got=f.map(x=>x.type+':'+x.who).sort().join(); const want='date:client,date:provider,signature:client,signature:provider'; if(got!==want){console.error('spots:',got);process.exit(1)}"
}

echo "project: scaffolds"
rm -rf "$made/harbour-documents"
init "$made" project --template project --moduleName harbour-documents --fullName "Ada Marsh"
p="$made/harbour-documents"
landed "$p"
for file in README.md AGENTS.md package.json latex-kit.config.ts latex-kit.lock .gitignore .github/workflows/documents.yml \
  templates/agreement/template.tex templates/agreement/schema.ts templates/letter/template.tex \
  documents/agreement-sample.yaml data/orgs/example-co.yaml; do
  [ -f "$p/$file" ] || { echo "missing: $file"; exit 1; }
done
grep -q '"name": "harbour-documents"' "$p/package.json"
for skill in latex-kit latex-kit-components latex-kit-review latex-kit-import latex-kit-sign latex-kit-reproducible-builds latex-kit-starter-kits; do
  [ -f "$p/.agents/skills/$skill/SKILL.md" ] || { echo "project: the $skill skill was not installed"; exit 1; }
done
echo "project: templates, schemas and records agree"
(cd "$p" && quiet pnpm install --ignore-workspace && pnpm check)

echo "workspace: scaffolds"
rm -rf "$made/harbour-papers"
init "$made" workspace workspace --template workspace --name harbour-papers --fullName "Ada Marsh" \
  --email ada@example.test --repoName harbour-papers --username harbour --license MIT
w="$made/harbour-papers"
landed "$w"
for file in README.md AGENTS.md package.json pnpm-workspace.yaml .github/workflows/documents.yml scripts/bundles.mjs \
  packages/templates/package.json packages/templates/templates/agreement/template.tex \
  packages/templates/bundles/welcome.json project/latex-kit.config.ts project/documents/agreement-sample.yaml; do
  [ -f "$w/$file" ] || { echo "missing: $file"; exit 1; }
done
grep -q '"name": "@harbour/harbour-papers"' "$w/packages/templates/package.json"
for skill in latex-kit latex-kit-components latex-kit-review latex-kit-import latex-kit-sign latex-kit-reproducible-builds latex-kit-starter-kits; do
  [ -f "$w/.agents/skills/$skill/SKILL.md" ] || { echo "workspace: the $skill skill was not installed"; exit 1; }
done
echo "workspace: templates, schemas, records and bundles agree"
(cd "$w" && quiet pnpm install && pnpm check)
echo "workspace: the generated schemas it ships are up to date"
(cd "$w" && quiet pnpm typegen)
for t in agreement letter; do
  for f in "$t.schema.json" types.d.ts; do
    cmp -s "$w/packages/templates/templates/$t/$f" "$here/workspace/packages/templates/templates/$t/$f" || { echo "stale: workspace/packages/templates/templates/$t/$f (scaffold, run pnpm typegen, copy it back)"; exit 1; }
  done
done
echo "workspace: a bundle starts one record and a document per template"
(cd "$w" && pnpm bundle new welcome acme > /dev/null)
for file in project/data/engagements/acme.json project/documents/acme-agreement.json project/documents/acme-letter.json; do
  [ -f "$w/$file" ] || { echo "missing: $file"; exit 1; }
done
rm "$w/project/data/engagements/acme.json" "$w"/project/documents/acme-*.json

echo "module: scaffolds inside the workspace"
init "$w/packages" module --template module --moduleName invoices --moduleDesc "Invoice templates" \
  --fullName "Ada Marsh" --email ada@example.test --username harbour
m="$w/packages/invoices"
landed "$m"
[ -f "$m/templates/letter/template.tex" ] || { echo "missing: the module's template"; exit 1; }
grep -q '"name": "@harbour/invoices"' "$m/package.json"

if [ "${BUILD:-}" = "1" ]; then
  echo "project: builds finished PDFs, blank forms and review copies"
  (cd "$p" && pnpm final && pnpm blank && pnpm names && pnpm review && pnpm guide) > "$scratch/build.log" 2>&1 || { cat "$scratch/build.log"; exit 1; }
  for file in out/agreement-sample/agreement-sample.pdf out/agreement/agreement-blank.pdf out/agreement/agreement-names.pdf \
    out/agreement-sample/agreement-sample-highlight.pdf out/agreement-sample/agreement-sample.guide.pdf; do
    [ -f "$p/$file" ] || { echo "not built: $file"; exit 1; }
  done
  spots "$p/out/agreement-sample/agreement-sample.form.json"
  echo "workspace: builds from the installed template package"
  (cd "$w" && pnpm final) > "$scratch/build.log" 2>&1 || { cat "$scratch/build.log"; exit 1; }
  spots "$w/project/out/agreement-sample/agreement-sample.form.json"
fi

echo "ok"
