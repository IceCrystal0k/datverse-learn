# Ziua 22 — Power Platform CLI și CI/CD

> Săptămâna 5 · ~5,5 h · Traseu Microsoft Learn: *Design and deliver secure Power Platform solutions* → Power Platform CLI, Power Platform Build Tools / GitHub Actions for Power Platform · Test: [ziua-22-test.md](../teste/ziua-22-test.md)

---

## Obiectivele zilei

1. Stăpânești comenzile `pac solution` pentru ALM: `export`, `unpack`, `pack`, `clone`, `sync`, `import`, `create-settings`, `version` / `online-version`, `check`.
2. Configurezi un **service principal** pentru CI/CD: app registration + **application user** în `RCM-DEV` și `RCM-TEST`.
3. Scrii două workflow-uri **GitHub Actions** cu `microsoft/powerplatform-actions`:
   - `export-and-commit.yml` — export din `RCM-DEV`, unpack în `src/solutions/RecruitmentCRM`, Pull Request;
   - `build-and-release.yml` — build plugin + pack managed + checker + import în `RCM-TEST` cu deployment settings.
4. Scrii echivalentul **Azure DevOps** cu task-urile **Power Platform Build Tools** și service connection *Power Platform*.
5. Compari **client secret** vs **workload identity federation (OIDC)**.
6. Explici alternativele: **Power Platform Pipelines** (in-product) și **Dataverse Git integration**.

## Prerechizite

- Ziua 21 finalizată: soluția `RecruitmentCRM` cu env vars și connection references, importată o dată manual în `RCM-TEST`.
- Repository Git `Learn/` publicat pe **GitHub** (privat) și/sau **Azure DevOps** (proiect `RecruitmentCRM`).
- Drepturi: Application Administrator (sau Cloud Application Administrator) în Entra ID — sau poți cere unui admin; System Administrator în ambele environment-uri.
- PAC CLI ultima versiune, .NET 10 SDK, Node.js LTS, GitHub CLI (`gh`) opțional.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Comenzi PAC ALM, structura soluției unpacked, service principal, GitHub Actions, Azure DevOps Build Tools, OIDC, Pipelines, Git integration |
| Laborator | 150 min | SPN + application users, scripturi locale, deployment settings, 2 workflow-uri GitHub, pipeline Azure DevOps |
| Testare + întrebări | 60 min | Checklist + [test](../teste/ziua-22-test.md) |
| Recapitulare | 30 min | Sumar, notițe, commit |

---

## 1. Teorie (90 min)

### 1.1 Module de parcurs

- *Microsoft Power Platform CLI* — referința `pac solution` (export, unpack, pack, clone, sync, import, create-settings, version, online-version, check).
- *Microsoft Power Platform Build Tools for Azure DevOps* — task-uri și service connection.
- *GitHub Actions for Microsoft Power Platform* — repo-ul `microsoft/powerplatform-actions`.
- *Pre-populate connection references and environment variables for automated deployments* (deployment settings file).
- *Overview of pipelines in Power Platform* și *Dataverse Git integration* (*Source control integration*).

### 1.2 Fluxul ALM cu cod sursă

```
  RCM-DEV (unmanaged)                GitHub / Azure Repos                   RCM-TEST (managed)
 ┌────────────────┐  export (unm+man) ┌─────────────────────────┐  pack Managed   ┌───────────────┐
 │ RecruitmentCRM │ ────────────────▶ │ src/solutions/          │ ──────────────▶ │ RecruitmentCRM│
 │  1.4.x.0       │   unpack Both     │   RecruitmentCRM/src/   │  checker        │  managed      │
 └────────────────┘                   │ src/plugins, src/pcf    │  import +       └───────────────┘
        ▲                             └─────────────────────────┘  settings.json
        │  (opțional) pack Unmanaged + import → reconstruiești DEV din Git
```

Sursa adevărului = **Git**. DEV poate fi recreat din Git; TEST/PROD primesc doar **artefacte managed construite din Git** (nu exportate direct din DEV) — acesta e principiul „build from source”.

### 1.3 Comenzi PAC CLI pentru ALM

| Comandă | Rol | Exemplu |
|---|---|---|
| `pac solution export` | Exportă zip din environment | `pac solution export --name RecruitmentCRM --path out/RecruitmentCRM_managed.zip --managed --overwrite` |
| `pac solution unpack` | Zip → fișiere XML/sursă (SolutionPackager) | `pac solution unpack --zipfile out/RecruitmentCRM.zip --folder src/solutions/RecruitmentCRM/src --packagetype Both --allowDelete --allowWrite` |
| `pac solution pack` | Fișiere → zip | `pac solution pack --zipfile out/RecruitmentCRM_managed.zip --folder src/solutions/RecruitmentCRM/src --packagetype Managed` |
| `pac solution clone` | Export + unpack + **proiect `.cdsproj`** (build cu `dotnet build`) | `pac solution clone --name RecruitmentCRM --outputDirectory src/solutions --packagetype Both` |
| `pac solution sync` | Actualizează un proiect clonat cu modificările din environment | `pac solution sync --solution-folder src/solutions/RecruitmentCRM --packagetype Both` |
| `pac solution import` | Import zip | `pac solution import --path out/RecruitmentCRM_managed.zip --settings-file deploymentSettings.test.json --publish-changes --activate-plugins --async` |
| `pac solution create-settings` | Generează **deployment settings JSON** (env vars + connection refs) | `pac solution create-settings --solution-zip out/RecruitmentCRM_managed.zip --settings-file deploymentSettings.test.json` |
| `pac solution version` | Setează versiunea în **fișierele locale** (Solution.xml) | `pac solution version --buildversion 42` (vezi `pac help solution version` pentru `--solutionPath`, `--strategy`) |
| `pac solution online-version` | Setează versiunea soluției **în environment** | `pac solution online-version --solution-name RecruitmentCRM --solution-version 1.4.42.0` |
| `pac solution check` | Solution checker | `pac solution check --path out/RecruitmentCRM_managed.zip --geo Europe` |

**`--packagetype Both`** la unpack: necesită ambele arhive în același folder — `RecruitmentCRM.zip` (unmanaged) și `RecruitmentCRM_managed.zip` — și produce o singură structură din care poți împacheta **atât** managed cât și unmanaged (diferențele managed apar în fișiere `*_managed.xml`). Așa poți reconstrui DEV (unmanaged) și livra TEST (managed) din aceeași sursă.

Opțiuni utile la import (verifică cu `pac help solution import`):
- `--stage-and-upgrade` — import ca holding + apply upgrade într-un pas;
- `--import-as-holding` — doar stage (aplici apoi cu `pac solution upgrade`);
- `--force-overwrite` — suprascrie customizările unmanaged;
- `--activate-plugins`, `--publish-changes`, `--async`, `--max-async-wait-time`.

### 1.4 Structura soluției unpacked

```
src/solutions/RecruitmentCRM/
├── RecruitmentCRM.cdsproj          # doar dacă ai folosit "clone"
└── src/
    ├── Other/Solution.xml          # <Version>, publisher, componente rădăcină
    ├── Other/Customizations.xml
    ├── Entities/rcm_candidate/     # Entity.xml, FormXml/, SavedQueries/, RibbonDiff.xml
    ├── OptionSets/
    ├── Roles/                      # RCM Recruiter.xml ...
    ├── PluginAssemblies/RecruitmentCrmPlugins-<guid>/RecruitmentCrm.Plugins.dll(.data.xml)
    ├── SdkMessageProcessingSteps/
    ├── Controls/                   # PCF
    ├── Workflows/                  # cloud flows (.json)
    ├── environmentvariabledefinitions/rcm_ExternalCandidateApiUrl/environmentvariabledefinition.xml
    └── CanvasApps/ / AppModules/ / WebResources/
```

> Notă: **binarele** (dll, bundle PCF) stau și ele în folderul unpacked. Pentru „build from source” fie le înlocuiești la pack printr-un **mapping file** (`pac solution pack --map map.xml`), fie folosești proiectul `.cdsproj` cu `ProjectReference` către PCF (`pac solution add-reference`) — build-ul compilează PCF-ul și îl include.

### 1.5 Service principal pentru CI/CD

```
Entra ID                                   Power Platform (fiecare environment)
┌────────────────────────────┐             ┌─────────────────────────────────────────┐
│ App registration           │  appId      │ Application user (appId)                │
│  rcm-cicd                  │ ──────────▶ │  Business unit: root                    │
│  - client secret / cert    │             │  Security role: System Administrator    │
│  - federated credential    │             │   (sau rol custom least-privilege)      │
│    (OIDC GitHub / ADO)     │             └─────────────────────────────────────────┘
└────────────────────────────┘
```

- Fără API permissions delegate necesare pentru Dataverse în cazul app-only — accesul e dat de **application user + security role**.
- Pentru import de soluții cu pluginuri, flows și securitate, Microsoft documentează rolul **System Administrator** pe application user în environment-ul țintă. Pentru least privilege: aplicații diferite pentru DEV (export) și TEST (import), rol custom doar unde e posibil, și secret/federare separate per environment.
- Scurtătură CLI: `pac admin create-service-principal --environment <url>` creează app registration + application user cu System Administrator (verifică disponibilitatea în versiunea ta).

### 1.6 GitHub Actions for Power Platform

Repo: `microsoft/powerplatform-actions`, folosit cu sub-acțiuni `microsoft/powerplatform-actions/<acțiune>@v1`. Acțiuni principale (verifică lista curentă în README-ul repo-ului):

| Acțiune | Rol |
|---|---|
| `actions-install` | Instalează PAC CLI pe runner (obligatoriu, primul pas) |
| `who-am-i` | Verifică autentificarea |
| `export-solution` | Export (managed / unmanaged) |
| `unpack-solution` | Unpack (`solution-type: Unmanaged / Managed / Both`) |
| `pack-solution` | Pack |
| `import-solution` | Import (opțional cu deployment settings file) |
| `check-solution` | Solution checker |
| `publish-solution`, `set-online-solution-version`, `upgrade-solution`, `clone-solution`, `deploy-package` | Alte operații |

Autentificare: inputurile `environment-url`, `app-id`, `client-secret`, `tenant-id` (sau `user-name`/`password` — **nu** pentru CI, nu merge cu MFA).

### 1.7 Azure DevOps — Power Platform Build Tools

- Extensia **Power Platform Build Tools** din Visual Studio Marketplace (versiunea 2.x se bazează pe PAC CLI).
- **Service connection** de tip **Power Platform**: Server URL (environment), Tenant ID, Application ID, Client secret — sau **Workload Identity federation** (verifică în documentație disponibilitatea în tenantul tău).
- Task-uri (YAML, v2): `PowerPlatformToolInstaller@2`, `PowerPlatformWhoAmi@2`, `PowerPlatformExportSolution@2`, `PowerPlatformUnpackSolution@2`, `PowerPlatformPackSolution@2`, `PowerPlatformImportSolution@2`, `PowerPlatformSetSolutionVersion@2`, `PowerPlatformChecker@2`, `PowerPlatformPublishCustomizations@2`, plus task-uri de environment management (Create/Delete/Backup/Copy environment).
- **Tool Installer trebuie să fie primul task** în fiecare job.

### 1.8 Client secret vs workload identity federation (OIDC)

| | Client secret | Workload identity federation (OIDC) |
|---|---|---|
| Ce stochezi | Secret în GitHub Secrets / service connection | **Nimic secret**; doar appId + tenantId |
| Expirare | Da (max 24 luni în Entra; trebuie rotit) | Token scurt emis per job |
| Configurare Entra | *Certificates & secrets → Client secret* | *Certificates & secrets → Federated credentials* (issuer GitHub/ADO, subject ex. `repo:<org>/<repo>:environment:rcm-test`) |
| GitHub | `secrets.PP_CLIENT_SECRET` | `permissions: id-token: write`; `pac auth create --githubFederated ...` |
| Recomandare | Acceptat, dar riscant | **Preferat** pentru securitate |

### 1.9 Alternative in-product

**Power Platform Pipelines**
- Configurate din make.powerapps.com (Solutions → *Pipelines*), cu un **host environment** care stochează definițiile pipeline-urilor, istoricul și artefactele. Poți folosi *platform host* (implicit, creat automat) sau un **custom host** cu aplicația *Power Platform Pipelines* instalată.
- Necesită **Managed Environments** (cel puțin pentru environment-urile țintă — verifică regula actuală pentru environment-ul de dezvoltare).
- Exportă automat soluția din DEV, o livrează **managed** în stagiile următoare, cere valori pentru env vars / connection refs, suportă **pre-deployment validation**, **approvals** prin *gated extensions* (ex. flow pe `OnApprovalStarted`), **delegated deployments** (rulează ca service principal sau ca proprietarul stagiului) și redeploy al unei versiuni anterioare.
- Avantaj: fără YAML, makerii livrează singuri. Dezavantaj: control mai mic decât un pipeline de cod (nu construiește pluginuri din sursă).

**Dataverse Git integration (source control nativ)**
- Leagă un environment (sau soluții) de un **repository Git în Azure DevOps** (suportul GitHub — verifică în documentație starea actuală). Necesită **Managed Environments**.
- Din make.powerapps.com → Solutions → **Source control**: vezi modificările, **Commit**, **Pull/Update** din Git, conflicte.
- Folosește identitatea makerului (fiecare dezvoltator are nevoie de acces la repo). Formatul fișierelor din repo poate diferi de cel produs de `pac solution unpack` — nu le amesteca pe aceeași ramură.
- Bun pentru echipe low-code / fusion; build-ul și deploy-ul managed se fac în continuare cu Pipelines sau CI/CD.

| Criteriu | GitHub Actions / Azure DevOps | Power Platform Pipelines | Dataverse Git integration |
|---|---|---|---|
| Build plugin/PCF din sursă | Da | Nu | Nu (doar sincronizare surse) |
| Necesită Managed Environments | Nu | Da | Da |
| Aprobări | Environments GitHub / ADO approvals | Gated extensions | — |
| Persona | Pro-dev | Maker / admin | Maker + pro-dev |

---

## 2. Setări și instalări

### 2.1 Unelte locale

```powershell
dotnet tool update --global Microsoft.PowerApps.CLI.Tool   # sau install, dacă lipsește
pac --version
dotnet --list-sdks          # 10.0.x
node --version              # v22.x / v24.x
winget install GitHub.cli   # opțional, pentru gh pr create local
```

### 2.2 App registration (Entra ID)

1. https://entra.microsoft.com → **App registrations → New registration** → Name `rcm-cicd` → *Single tenant* → Register.
2. Notează **Application (client) ID** și **Directory (tenant) ID**.
3. **Certificates & secrets → Client secrets → New** → descriere `github`, expirare 6 luni → copiază *Value* (apare o singură dată).
4. (Pentru OIDC, Pasul 9 din laborator) **Federated credentials → Add credential → GitHub Actions deploying Azure resources**: Organization, Repository, Entity type **Environment**, Environment name `rcm-test` → Name `gh-rcm-test`.
5. **De ce**: identitatea non-umană, fără MFA, cu drepturi controlate prin security role.

### 2.3 Application user în fiecare environment

1. https://admin.powerplatform.microsoft.com → **Manage → Environments → RCM-DEV → Settings → Users + permissions → Application users → + New app user**.
2. *Add an app* → caută `rcm-cicd` → Business unit: cel rădăcină → **Security roles: System Administrator** → Create.
3. Repetă pentru `RCM-TEST`.
4. **Verificare**:

```powershell
pac auth create --name rcm-cicd-test --applicationId <appId> --clientSecret <secret> --tenant <tenantId> --environment https://<org-test>.crm4.dynamics.com
pac org who
```

Trebuie să afișeze `User Id` al application user-ului și environment-ul corect.

### 2.4 GitHub

1. Repo → **Settings → Secrets and variables → Actions**:
   - **Variables**: `PP_APP_ID`, `PP_TENANT_ID`, `RCM_DEV_URL` (`https://<org-dev>.crm4.dynamics.com`), `RCM_TEST_URL`.
   - **Secrets**: `PP_CLIENT_SECRET`.
2. **Settings → Environments → New environment** `rcm-test` → *Required reviewers* (tu) → opțional *Deployment branches: main*. Mută `RCM_TEST_URL` ca variabilă de environment dacă vrei separare.
3. **Settings → Actions → General → Workflow permissions**: *Read and write* + bifează *Allow GitHub Actions to create and approve pull requests* (necesar pentru PR-ul automat).

### 2.5 Azure DevOps

1. Organization settings → **Extensions → Browse marketplace** → instalează **Power Platform Build Tools** (publisher Microsoft).
2. Project settings → **Service connections → New → Power Platform** → Authentication: *Application Id and client secret* (sau *Workload Identity federation*, dacă e disponibil) → Server URL `https://<org-dev>.crm4.dynamics.com`, Tenant ID, Application ID, Client secret → Name `RCM-DEV-SPN`. Repetă pentru `RCM-TEST-SPN`.
3. Pipelines → **Environments → New** `rcm-test` → *Approvals and checks → Approvals*.
4. **Verificare**: un pipeline cu `PowerPlatformToolInstaller@2` + `PowerPlatformWhoAmi@2` rulează cu succes.

---

## 3. Laborator pas cu pas (150 min)

### Pas 1 — Scripturi locale (20 min)

`scripts/Sync-Solution.ps1` — reproduce local ce va face workflow-ul de export:

```powershell
# scripts/Sync-Solution.ps1
param(
    [string]$SolutionName = "RecruitmentCRM",
    [string]$AuthProfile  = "RCM-DEV",
    [string]$Version      # ex. 1.4.10.0 (opțional)
)
$ErrorActionPreference = "Stop"
$root   = Resolve-Path "$PSScriptRoot/.."
$out    = Join-Path $root "out"
$folder = Join-Path $root "src/solutions/$SolutionName/src"
New-Item -ItemType Directory -Force -Path $out | Out-Null

pac auth select --name $AuthProfile
if ($Version) { pac solution online-version --solution-name $SolutionName --solution-version $Version }

pac solution export --name $SolutionName --path "$out/$SolutionName.zip" --overwrite
pac solution export --name $SolutionName --path "$out/${SolutionName}_managed.zip" --managed --overwrite

pac solution unpack --zipfile "$out/$SolutionName.zip" --folder $folder --packagetype Both --allowDelete --allowWrite
Write-Host "Unpacked în $folder"
```

`scripts/Deploy-Solution.ps1`:

```powershell
# scripts/Deploy-Solution.ps1
param(
    [string]$SolutionName = "RecruitmentCRM",
    [string]$AuthProfile  = "RCM-TEST",
    [string]$SettingsFile = "$PSScriptRoot/../src/solutions/RecruitmentCRM/deploymentSettings.test.json"
)
$ErrorActionPreference = "Stop"
$root = Resolve-Path "$PSScriptRoot/.."
$zip  = Join-Path $root "out/${SolutionName}_managed.zip"

pac solution pack --zipfile $zip --folder (Join-Path $root "src/solutions/$SolutionName/src") --packagetype Managed
pac auth select --name $AuthProfile
pac solution import --path $zip --settings-file $SettingsFile --publish-changes --activate-plugins --async
```

Rulează `./scripts/Sync-Solution.ps1 -Version 1.4.1.0`, inspectează `src/solutions/RecruitmentCRM/src`, apoi `git add` + commit.

### Pas 2 — Deployment settings file (15 min)

```powershell
pac solution create-settings --solution-zip out/RecruitmentCRM_managed.zip --settings-file src/solutions/RecruitmentCRM/deploymentSettings.test.json
```

Fișierul generat are valori goale. Completează-l (connection id-ul îl găsești în `RCM-TEST` → make.powerapps.com → *Connections* → conexiunea Dataverse → din URL `.../connections/shared_commondataserviceforapps/<connectionId>/details`, sau cu `pac connection list`):

```json
{
  "EnvironmentVariables": [
    { "SchemaName": "rcm_ExternalCandidateApiUrl", "Value": "https://candidate-api-test.example.com" },
    { "SchemaName": "rcm_MaxDiscountPercent", "Value": "10" },
    { "SchemaName": "rcm_FeatureFlags", "Value": "{\"enableAgent\":true}" },
    { "SchemaName": "rcm_CandidateApiKey", "Value": "/subscriptions/<sub>/resourceGroups/rg-rcm-lab/providers/Microsoft.KeyVault/vaults/kv-rcm-lab-<sufix>/secrets/CandidateApiKey" }
  ],
  "ConnectionReferences": [
    {
      "LogicalName": "rcm_RCMDataverse",
      "ConnectionId": "<connectionId-din-RCM-TEST>",
      "ConnectorId": "/providers/Microsoft.PowerApps/apis/shared_commondataserviceforapps"
    }
  ]
}
```

> Fișierul **nu conține secrete** (secretul e o referință Key Vault, connection id-ul nu e credențial) → se poate comite. Conexiunea trebuie să fie creată în prealabil în TEST și **partajată** cu application user-ul `rcm-cicd` (sau creată de el), altfel importul nu poate lega referința.

### Pas 3 — Build plugin + mapping file (15 min)

Folderul unpacked conține dll-ul exportat din DEV. Ca TEST să primească dll-ul **construit din sursă**, creează `src/solutions/RecruitmentCRM/map.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<Mapping>
  <!-- Înlocuiește dll-ul din soluție cu cel compilat în pipeline (căi relative la folderul dat lui pac solution pack) -->
  <FileToFile map="PluginAssemblies\**\RecruitmentCrm.Plugins.dll"
              to="..\..\..\plugins\RecruitmentCrm.Plugins\bin\Release\net462\RecruitmentCrm.Plugins.dll" />
</Mapping>
```

```powershell
dotnet build src/plugins/RecruitmentCrm.Plugins/RecruitmentCrm.Plugins.csproj -c Release
pac solution pack --zipfile out/RecruitmentCRM_managed.zip --folder src/solutions/RecruitmentCRM/src --packagetype Managed --map src/solutions/RecruitmentCRM/map.xml
```

> Verifică sintaxa wildcard-urilor și baza căilor relative în documentația *SolutionPackager mapping file* — testează local înainte de pipeline. Assembly-ul trebuie semnat cu **aceeași cheie** (`.snk`) și **aceeași versiune major.minor** ca cel înregistrat, altfel importul creează un assembly nou/eșuează. Pentru **plugin packages** (NuGet, Ziua 9–10) dll-urile stau în `PluginPackages/` ca `.nupkg`.

PCF: dacă vrei bundle-ul PCF construit din sursă, rulează în pipeline `npm ci && npm run build -- --buildMode production` în `src/pcf/CandidateScoreControl` și mapează `bundle.js` din `out/controls/...` peste `Controls/...` sau folosește wrapper-ul `src/pcf/RecruitmentPcfSolution` (cdsproj) — opțional azi.

### Pas 4 — Workflow GitHub: export-and-commit (25 min)

`.github/workflows/export-and-commit.yml` (copie de referință în `pipelines/github/`):

```yaml
name: export-and-commit

on:
  workflow_dispatch:
    inputs:
      version_prefix:
        description: "Major.minor pentru versiune (ex. 1.4)"
        required: true
        default: "1.4"

permissions:
  contents: write
  pull-requests: write

env:
  SOLUTION_NAME: RecruitmentCRM
  SOLUTION_FOLDER: src/solutions/RecruitmentCRM/src

jobs:
  export:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4   # folosește ultima versiune majoră disponibilă

      - name: Install Power Platform CLI
        uses: microsoft/powerplatform-actions/actions-install@v1

      - name: Who am I (RCM-DEV)
        uses: microsoft/powerplatform-actions/who-am-i@v1
        with:
          environment-url: ${{ vars.RCM_DEV_URL }}
          app-id: ${{ vars.PP_APP_ID }}
          client-secret: ${{ secrets.PP_CLIENT_SECRET }}
          tenant-id: ${{ vars.PP_TENANT_ID }}

      - name: Set online version
        uses: microsoft/powerplatform-actions/set-online-solution-version@v1
        with:
          environment-url: ${{ vars.RCM_DEV_URL }}
          app-id: ${{ vars.PP_APP_ID }}
          client-secret: ${{ secrets.PP_CLIENT_SECRET }}
          tenant-id: ${{ vars.PP_TENANT_ID }}
          name: ${{ env.SOLUTION_NAME }}
          version: ${{ inputs.version_prefix }}.${{ github.run_number }}.0

      - name: Export unmanaged
        uses: microsoft/powerplatform-actions/export-solution@v1
        with:
          environment-url: ${{ vars.RCM_DEV_URL }}
          app-id: ${{ vars.PP_APP_ID }}
          client-secret: ${{ secrets.PP_CLIENT_SECRET }}
          tenant-id: ${{ vars.PP_TENANT_ID }}
          solution-name: ${{ env.SOLUTION_NAME }}
          solution-output-file: out/${{ env.SOLUTION_NAME }}.zip
          managed: false
          run-asynchronously: true

      - name: Export managed
        uses: microsoft/powerplatform-actions/export-solution@v1
        with:
          environment-url: ${{ vars.RCM_DEV_URL }}
          app-id: ${{ vars.PP_APP_ID }}
          client-secret: ${{ secrets.PP_CLIENT_SECRET }}
          tenant-id: ${{ vars.PP_TENANT_ID }}
          solution-name: ${{ env.SOLUTION_NAME }}
          solution-output-file: out/${{ env.SOLUTION_NAME }}_managed.zip
          managed: true
          run-asynchronously: true

      - name: Unpack (Both)
        uses: microsoft/powerplatform-actions/unpack-solution@v1
        with:
          solution-file: out/${{ env.SOLUTION_NAME }}.zip
          solution-folder: ${{ env.SOLUTION_FOLDER }}
          solution-type: Both
          overwrite-files: true

      - name: Commit to branch and open PR
        shell: pwsh
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          $branch = "export/${{ env.SOLUTION_NAME }}-${{ github.run_number }}"
          git config user.name  "github-actions[bot]"
          git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
          git checkout -b $branch
          git add ${{ env.SOLUTION_FOLDER }}
          git diff --cached --quiet
          if ($LASTEXITCODE -eq 0) { Write-Host "Nicio modificare"; exit 0 }
          git commit -m "Export ${{ env.SOLUTION_NAME }} ${{ inputs.version_prefix }}.${{ github.run_number }}.0 din RCM-DEV"
          git push origin $branch
          gh pr create --base main --head $branch --title "Export ${{ env.SOLUTION_NAME }} #${{ github.run_number }}" --body "Export automat din RCM-DEV."
```

> Numele inputurilor (`name`/`version` la `set-online-solution-version`, `run-asynchronously` etc.) se pot schimba între versiuni — verifică `action.yml` din fiecare sub-folder al repo-ului `microsoft/powerplatform-actions`. `out/` trebuie să fie în `.gitignore`.

### Pas 5 — Workflow GitHub: build-and-release (30 min)

`.github/workflows/build-and-release.yml`:

```yaml
name: build-and-release

on:
  push:
    branches: [ main ]
    paths:
      - "src/solutions/**"
      - "src/plugins/**"
  workflow_dispatch:

permissions:
  contents: read

env:
  SOLUTION_NAME: RecruitmentCRM
  SOLUTION_FOLDER: src/solutions/RecruitmentCRM/src

jobs:
  build:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-dotnet@v4
        with:
          dotnet-version: "10.0.x"

      - name: Build & test plugins (net462)
        shell: pwsh
        run: |
          dotnet build src/plugins/RecruitmentCrm.Plugins/RecruitmentCrm.Plugins.csproj -c Release
          dotnet test  src/plugins/RecruitmentCrm.Plugins.Tests/RecruitmentCrm.Plugins.Tests.csproj -c Release --no-restore

      - name: Install Power Platform CLI
        uses: microsoft/powerplatform-actions/actions-install@v1

      - name: Pack managed (with fresh plugin dll)
        shell: pwsh
        run: |
          pac solution pack --zipfile out/${{ env.SOLUTION_NAME }}_managed.zip `
            --folder ${{ env.SOLUTION_FOLDER }} --packagetype Managed `
            --map src/solutions/RecruitmentCRM/map.xml
        # alternativ fără map: microsoft/powerplatform-actions/pack-solution@v1
        #   with: solution-folder, solution-file, solution-type: Managed

      - name: Solution checker
        uses: microsoft/powerplatform-actions/check-solution@v1
        with:
          environment-url: ${{ vars.RCM_DEV_URL }}
          app-id: ${{ vars.PP_APP_ID }}
          client-secret: ${{ secrets.PP_CLIENT_SECRET }}
          tenant-id: ${{ vars.PP_TENANT_ID }}
          path: out/${{ env.SOLUTION_NAME }}_managed.zip
          geo: Europe
          checker-logs-artifact-name: checker-results
          error-level: HighIssueCount
          error-threshold: "0"

      - uses: actions/upload-artifact@v4
        with:
          name: solution
          path: |
            out/${{ env.SOLUTION_NAME }}_managed.zip
            src/solutions/RecruitmentCRM/deploymentSettings.test.json

  release-test:
    needs: build
    runs-on: windows-latest
    environment: rcm-test          # aprobare manuală configurată în GitHub
    steps:
      - uses: actions/download-artifact@v4
        with:
          name: solution
          path: drop

      - name: Install Power Platform CLI
        uses: microsoft/powerplatform-actions/actions-install@v1

      - name: Import managed into RCM-TEST
        uses: microsoft/powerplatform-actions/import-solution@v1
        with:
          environment-url: ${{ vars.RCM_TEST_URL }}
          app-id: ${{ vars.PP_APP_ID }}
          client-secret: ${{ secrets.PP_CLIENT_SECRET }}
          tenant-id: ${{ vars.PP_TENANT_ID }}
          solution-file: drop/out/${{ env.SOLUTION_NAME }}_managed.zip
          use-deployment-settings-file: true
          deployment-settings-file: drop/src/solutions/RecruitmentCRM/deploymentSettings.test.json
          force-overwrite: true
          publish-changes: true
          run-asynchronously: true
```

> Calea în artefact păstrează structura relativă comună a fișierelor (`out/...` și `src/...`); dacă upload-artifact elimină prefixul comun în versiunea ta, ajustează căile `drop/...`. Inputurile `error-level`/`error-threshold` ale `check-solution` — verifică în `action.yml`.

**De ce `windows-latest`**: proiectul plugin țintește `net462`; pe Linux ai nevoie de pachetul `Microsoft.NETFramework.ReferenceAssemblies` ca să compilezi.

### Pas 6 — Prima rulare (15 min)

1. `git push`, apoi GitHub → Actions → **export-and-commit → Run workflow** (`1.4`). Verifică PR-ul creat, diff-ul XML, merge.
2. Merge pe `main` declanșează **build-and-release**. Aprobă deploy-ul în environment-ul `rcm-test`.
3. În `RCM-TEST` → Solutions: versiunea `1.4.<run>.0`, flow-urile On, env var `rcm_ExternalCandidateApiUrl` cu valoarea de TEST.
4. Rulează încă o dată fără modificări → importul e idempotent (aceeași versiune cu `force-overwrite`).

### Pas 7 — Pipeline Azure DevOps (20 min)

`pipelines/azure-devops/build-and-release.yml`:

```yaml
trigger:
  branches: { include: [ main ] }
  paths: { include: [ src/solutions/*, src/plugins/* ] }

variables:
  SolutionName: RecruitmentCRM
  SolutionFolder: src/solutions/RecruitmentCRM/src

stages:
- stage: Build
  jobs:
  - job: Build
    pool: { vmImage: windows-latest }
    steps:
    - task: UseDotNet@2
      inputs: { packageType: sdk, version: 10.0.x }
    - script: dotnet build src/plugins/RecruitmentCrm.Plugins/RecruitmentCrm.Plugins.csproj -c Release
      displayName: Build plugins

    - task: PowerPlatformToolInstaller@2
      inputs: { DefaultVersion: true }

    - task: PowerPlatformSetSolutionVersion@2
      displayName: Set version in RCM-DEV (opțional, dacă exporți în același pipeline)
      enabled: false
      inputs:
        authenticationType: PowerPlatformSPN
        PowerPlatformSPN: RCM-DEV-SPN
        SolutionName: $(SolutionName)
        SolutionVersionNumber: 1.4.$(Build.BuildId).0

    - task: PowerPlatformPackSolution@2
      inputs:
        SolutionSourceFolder: $(SolutionFolder)
        SolutionOutputFile: $(Build.ArtifactStagingDirectory)/$(SolutionName)_managed.zip
        SolutionType: Managed

    - task: PowerPlatformChecker@2
      inputs:
        authenticationType: PowerPlatformSPN
        PowerPlatformSPN: RCM-DEV-SPN
        FilesToAnalyze: $(Build.ArtifactStagingDirectory)/$(SolutionName)_managed.zip
        RuleSet: 0ad12346-e108-40b8-a956-9a8f95ea18c9   # "Solution Checker" rule set – verifică GUID-ul
        ArtifactDestinationName: CheckerLogs

    - task: CopyFiles@2
      inputs:
        Contents: src/solutions/RecruitmentCRM/deploymentSettings.test.json
        TargetFolder: $(Build.ArtifactStagingDirectory)
        flattenFolders: true

    - publish: $(Build.ArtifactStagingDirectory)
      artifact: drop

- stage: DeployTest
  dependsOn: Build
  jobs:
  - deployment: ImportToTest
    environment: rcm-test
    pool: { vmImage: windows-latest }
    strategy:
      runOnce:
        deploy:
          steps:
          - task: PowerPlatformToolInstaller@2
            inputs: { DefaultVersion: true }
          - task: PowerPlatformWhoAmi@2
            inputs: { authenticationType: PowerPlatformSPN, PowerPlatformSPN: RCM-TEST-SPN }
          - task: PowerPlatformImportSolution@2
            inputs:
              authenticationType: PowerPlatformSPN
              PowerPlatformSPN: RCM-TEST-SPN
              SolutionInputFile: $(Pipeline.Workspace)/drop/$(SolutionName)_managed.zip
              UseDeploymentSettingsFile: true
              DeploymentSettingsFile: $(Pipeline.Workspace)/drop/deploymentSettings.test.json
              AsyncOperation: true
              MaxAsyncWaitTime: "60"
              OverwriteUnmanagedCustomizations: true
              PublishWorkflows: true
```

Pentru export din DEV în ADO: `PowerPlatformExportSolution@2` (`SolutionName`, `SolutionOutputFile`, `Managed: true/false`, `AsyncOperation`) + `PowerPlatformUnpackSolution@2` (`SolutionInputFile`, `SolutionTargetFolder`, `SolutionType: Both`) + un pas `git push` (necesită permisiunea *Contribute* pentru *Project Collection Build Service* pe repo și `persistCredentials: true` la checkout).

### Pas 8 — OIDC (workload identity federation) în GitHub (10 min)

Cu federated credential configurat (2.2 pasul 4), job-ul de release nu mai folosește secret:

```yaml
  release-test-oidc:
    needs: build
    runs-on: windows-latest
    environment: rcm-test
    permissions:
      id-token: write     # permite emiterea tokenului OIDC
      contents: read
    steps:
      - uses: actions/download-artifact@v4
        with: { name: solution, path: drop }
      - uses: actions/setup-dotnet@v4
        with: { dotnet-version: "10.0.x" }
      - name: Install PAC CLI
        run: dotnet tool install --global Microsoft.PowerApps.CLI.Tool
      - name: Import with federated identity
        shell: pwsh
        run: |
          pac auth create --githubFederated --applicationId ${{ vars.PP_APP_ID }} --tenant ${{ vars.PP_TENANT_ID }} --environment ${{ vars.RCM_TEST_URL }}
          pac org who
          pac solution import --path drop/out/RecruitmentCRM_managed.zip `
            --settings-file drop/src/solutions/RecruitmentCRM/deploymentSettings.test.json `
            --force-overwrite --publish-changes --async
```

> Subject-ul federated credential trebuie să corespundă exact contextului job-ului (`repo:<org>/<repo>:environment:rcm-test`). Verifică în `pac help auth create` numele opțiunii (`--githubFederated`) și dacă acțiunile `powerplatform-actions` suportă direct federarea în versiunea curentă.

### Pas 9 — Explorare Power Platform Pipelines (opțional în timpul alocat, 10 min)

1. make.powerapps.com → `RCM-DEV` → Solutions → **Pipelines** (în meniul din stânga sau pe pagina soluției *Deploy*). Dacă cere host: folosește platform host.
2. Creează pipeline `RCM Pipeline` cu stagiul `Test → RCM-TEST` (RCM-TEST trebuie să fie Managed Environment).
3. Pe soluție → **Deploy** → alege stagiul → completează env vars/connection refs → Deploy. Observă că versiunea e incrementată automat și artefactul e salvat în host.
4. Notează diferențele față de GitHub Actions (nu construiește pluginuri din sursă; nu ai PR/review pe XML).

---

## 4. Testare și verificare

- [ ] `pac org who` cu profilul SPN arată application user-ul în `RCM-TEST`.
- [ ] `src/solutions/RecruitmentCRM/src/Other/Solution.xml` există în Git și are `<Version>` actualizat.
- [ ] Unpack-ul `Both` conține fișiere `*_managed.xml` (dovadă că ai ambele variante).
- [ ] `deploymentSettings.test.json` e comis și **nu** conține secrete.
- [ ] `export-and-commit` a creat un PR.
- [ ] `build-and-release` a construit pluginul, a rulat checker-ul (artefact `checker-results`) și a importat în `RCM-TEST` după aprobare.
- [ ] Flow-urile sunt On în TEST fără intervenție manuală; env vars au valorile de TEST.
- [ ] Pipeline-ul Azure DevOps rulează cel puțin stagiul Build.
- [ ] Poți explica: client secret vs OIDC, Pipelines vs Git integration vs CI/CD.

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| `pac` nu e găsit în pași `run` | PAC nu e în PATH pe runner | Folosește `actions-install` înainte; sau `dotnet tool install --global Microsoft.PowerApps.CLI.Tool` |
| *The user is not a member of the organization* | Lipsește application user-ul în environment | Creează app user în PPAC pentru acel environment |
| *Principal user is missing prvImportCustomization* | Rol insuficient | System Administrator (sau rol cu privilegii de import) |
| Unpack Both eșuează | Lipsește `RecruitmentCRM_managed.zip` lângă unmanaged | Exportă ambele cu numele `<Name>.zip` și `<Name>_managed.zip` în același folder |
| Flow-uri Off după import | Connection reference nemapat sau conexiunea nu e partajată cu SPN | Completează `ConnectionReferences`, partajează conexiunea cu application user-ul |
| *Solution version is lower than installed* | Versiune neincrementată | `set-online-solution-version` / `pac solution online-version` / `pac solution version` înainte de pack |
| Plugin nou duplicat după import | dll recompilat cu altă cheie / versiune major.minor | Păstrează același `.snk` și versiunea assembly major.minor |
| Checker blochează pipeline-ul | Prag `error-threshold` 0 cu probleme High | Corectează sau ajustează pragul conștient |
| OIDC: *AADSTS700213 / no matching federated identity* | Subject diferit (branch vs environment) | Aliniază entity type din federated credential cu job-ul |
| Pipelines: stagiul nu acceptă environment-ul | Target nu e Managed Environment | Activează Managed Environments |
| `git push` din workflow refuzat | `GITHUB_TOKEN` read-only | `permissions: contents: write` + setarea repo de workflow permissions |

## 6. Extensii opționale

- Adaugă un job `deploy-prod` cu environment `rcm-prod` și reviewers diferiți.
- Folosește `pac solution clone` + `dotnet build` pe `RecruitmentCRM.cdsproj` cu `SolutionPackageType=Both` și `pac solution add-reference --path ../../pcf/CandidateScoreControl` — PCF-ul se construiește automat la build.
- Date de referință: `pac data export` / `pac data import` cu schema Configuration Migration pentru `rcm_skill` în pipeline.
- Package Deployer (`pac package init`, `pac package deploy`) pentru mai multe soluții + date într-un singur artefact.
- Rulează `pac solution check` cu `--ruleLevelOverride` pentru a ajusta severitatea regulilor.

## 7. Sumar — ce trebuie reținut

- Fluxul canonic: **export (unmanaged + managed) din DEV → unpack Both → Git (PR) → pack Managed → checker → import în TEST/PROD**; TEST primește artefacte **construite din sursă**, nu exportate manual.
- `pac solution unpack --packagetype Both` cere ambele zip-uri (`X.zip`, `X_managed.zip`); din aceeași sursă împachetezi managed sau unmanaged.
- `pac solution clone` = export + unpack + `.cdsproj` (build cu `dotnet build`); `pac solution sync` reîmprospătează proiectul clonat.
- `pac solution create-settings` generează JSON cu `EnvironmentVariables` (SchemaName/Value) și `ConnectionReferences` (LogicalName/ConnectionId/ConnectorId); îl folosești la `pac solution import --settings-file` sau *UseDeploymentSettingsFile* în ADO / `use-deployment-settings-file` în GitHub.
- `pac solution version` modifică versiunea **locală** (Solution.xml); `pac solution online-version` / task-ul *Set Solution Version* modifică versiunea **în environment**.
- Service principal = **app registration + application user** în fiecare environment, cu security role (de obicei System Administrator pentru import). Fără user/parolă în CI (MFA).
- GitHub: `microsoft/powerplatform-actions/<acțiune>@v1`, primul pas `actions-install`; credențiale în **secrets/variables**; aprobări prin **Environments**.
- Azure DevOps: extensia **Power Platform Build Tools**, service connection **Power Platform**, primul task **Tool Installer**; task-uri Export/Unpack/Pack/Import/Set Solution Version/Checker/Who Am I.
- **OIDC / workload identity federation**: fără secret stocat; federated credential în Entra cu subject exact; `id-token: write` în GitHub.
- Pluginuri și PCF se **compilează în pipeline** înainte de pack (mapping file sau cdsproj cu ProjectReference); păstrează aceeași cheie de semnare.
- **Power Platform Pipelines**: in-product, host environment, necesită **Managed Environments**, aprobări prin gated extensions, delegated deployments; nu construiește cod.
- **Dataverse Git integration**: source control nativ din Solutions (commit/pull), legat de Azure DevOps Git (verifică suport GitHub), necesită Managed Environments.
- Conexiunile nu călătoresc; în TEST trebuie create în prealabil și partajate cu identitatea care importă.
