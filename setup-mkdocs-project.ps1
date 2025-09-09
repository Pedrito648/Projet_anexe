<#
.SYNOPSIS
  Initialise un site MkDocs complet avec thème Material et workflow GitHub Actions.

.PARAMETER ProjectPath
  Chemin absolu vers ton dossier projet.

.PARAMETER Org
  Nom de ton utilisateur ou organisation GitHub.

.PARAMETER Repo
  Nom de ton dépôt GitHub.
#>
param(
  [Parameter(Mandatory = $true)]
  [string]$ProjectPath,
  [string]$Org  = 'Pedrito648',
  [string]$Repo = 'Projet_anexe'
)

# 1. Aller dans le dossier projet
Set-Location -Path $ProjectPath
Write-Host "📂 Dossier projet : $ProjectPath"

# 2. Créer mkdocs.yml
$mkdocsContent = @"
site_name: Documentation $Repo
site_url: https://$Org.github.io/$Repo/
site_description: Guide et bulles d'aide pour la création du profil micro-entrepreneur
site_author: Équipe Projet

repo_url: https://github.com/$Org/$Repo
edit_uri: edit/main/docs/

nav:
  - Accueil: index.md
  - Profil:
      - Introduction: profil/index.md
      - Identité: profil/identite.md
      - SIRET: profil/siret.md
      - RIB: profil/rib.md
      - Contexte pro: profil/contexte.md
  - FAQ: faq.md

theme:
  name: material
  palette:
    primary: 'indigo'
    accent: 'indigo'
  features:
    - navigation.instant
    - navigation.tabs
    - toc.integrate

plugins:
  - search
  - git-revision-date-localized:
      fallback_to_build_date: false
  - pdf-export:
      verbose: true
      enabled_if_env: CI

markdown_extensions:
  - admonition
  - pymdownx.superfences
  - toc:
      permalink: true
"@
$mkdocsContent | Set-Content -Path mkdocs.yml -Encoding UTF8
Write-Host "✅ mkdocs.yml créé"

# 3. Créer la structure docs/
$docs = @(
  'index.md',
  'faq.md',
  'profil/index.md',
  'profil/identite.md',
  'profil/siret.md',
  'profil/rib.md',
  'profil/contexte.md'
)
foreach ($file in $docs) {
  $fullPath = Join-Path docs $file
  $dir = Split-Path $fullPath
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  "# $([System.IO.Path]::GetFileNameWithoutExtension($file))" | Set-Content -Path $fullPath -Encoding UTF8
}
Write-Host "✅ Structure docs/ créée"

# 4. Créer le workflow GitHub Actions
$workflowDir = ".github\workflows"
if (-not (Test-Path $workflowDir)) { New-Item -ItemType Directory -Path $workflowDir -Force | Out-Null }

$workflowContent = @"
name: Docs CI/CD

on:
  push:
    branches: [ main ]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    env:
      CI: true

    steps:
      - name: Checkout repo
        uses: actions/checkout@v3

      - name: Setup Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.x'

      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install mkdocs mkdocs-material mkdocs-pdf-export-plugin

      - name: Build site
        run: mkdocs build --clean

      - name: Generate PDF documentation
        run: mkdocs pdf-export-site --output site/Documentation_$Repo.pdf

      - name: Deploy to GitHub Pages
        uses: peaceiris/actions-gh-pages@v3
        with:
          github_token: \${{ secrets.GITHUB_TOKEN }}
          publish_branch: gh-pages
          publish_dir: ./site
"@
$workflowContent | Set-Content -Path "$workflowDir\docs-ci.yml" -Encoding UTF8
Write-Host "✅ Workflow GitHub Actions créé"

Write-Host "`n🚀 Site MkDocs initialisé avec succès !" -ForegroundColor Green
