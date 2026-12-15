# Ziua 01 — Setup și arhitectură Power Platform

> Săptămâna 1 · ~5,5 h · Traseu Microsoft Learn: *Get started with Microsoft Power Platform development* (+ module din *Design and deliver secure Power Platform solutions* despre environments și solutions) · Test: [ziua-01-test.md](../teste/ziua-01-test.md)

---

## Obiectivele zilei

La finalul zilei trebuie să poți:

1. Explica arhitectura Power Platform: **tenant → environment → Dataverse → solutions → components**.
2. Explica diferența dintre **environment**, **solution** și **publisher** și de ce prefixul (`rcm`) contează pentru tot restul proiectului.
3. Explica diferența dintre soluții **managed** și **unmanaged** și de ce nu lucrezi niciodată în **Default Solution**.
4. Crea un **Developer environment** `RCM-DEV` cu Dataverse, în regiunea Europe.
5. Instala și configura uneltele de lucru: Git, .NET 10 SDK, .NET Framework 4.6.2 Developer Pack, Node.js LTS, VS Code + extensii, PAC CLI.
6. Te autentifica la environment cu **PAC CLI** (`pac auth create`, `pac org who`).
7. Crea publisher-ul `Recruitment Lab` (prefix `rcm`) și soluția `RecruitmentCRM`, să o setezi ca **preferred solution**.
8. Exporta, despacheta (unpack/clone) soluția în `src/solutions/RecruitmentCRM` și o pune sub control Git.

---

## Prerechizite (ce trebuie să existe din zilele anterioare)

Este prima zi, deci nu există nimic din zilele anterioare. Ai nevoie de:

- Un **cont de work or school** (Microsoft Entra ID). Conturile personale (outlook.com, gmail.com) **nu** pot crea environment-uri Dataverse. Dacă nu ai un tenant, poți folosi un tenant de test al companiei (cu acordul administratorului) sau un tenant obținut printr-un abonament Visual Studio / Microsoft 365 Developer Program (eligibilitatea s-a restrâns în ultimii ani — verifică în documentație).
- Drepturi de administrator local pe mașina Windows (pentru instalări).
- Aproximativ 10 GB liberi pe disc (Visual Studio opțional consumă mult mai mult).

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Arhitectura Power Platform, environments, Dataverse, solutions, publisher, managed vs unmanaged, ALM pe scurt |
| Laborator | 150 min | Developer Plan, `RCM-DEV`, instalări, PAC CLI, publisher + soluție, export/clone, Git |
| Testare + întrebări | 60 min | Checklist de acceptanță + [testul zilei](../teste/ziua-01-test.md) |
| Recapitulare | 30 min | Recitești Sumarul, notezi în `exam-prep/greseli/` ce ai greșit |

---

## 1. Teorie (90 min)

### 1.1 Ce citești pe Microsoft Learn

- Traseul **Get started with Microsoft Power Platform development** (modulele introductive despre Power Platform, Dataverse și uneltele pentru developeri).
- Modulul despre **Power Platform environments** (tipuri de environment, strategie de environment).
- Modulul despre **solutions** din zona ALM (*Introduction to solutions*, *Create and manage solutions*, *Solution layering*).
- Documentația **Microsoft Power Platform CLI** (secțiunile `pac auth`, `pac solution`).

> Citește activ: pentru fiecare concept notează „de ce există?” și „ce problemă rezolvă?”. Întrebările de examen sunt aproape mereu scenarii, nu definiții.

### 1.2 Arhitectura pe scurt

```
Microsoft Entra ID tenant  (identități, app registrations, licențe)
│
├── Environment: RCM-DEV  (Developer, Europe)  ──► https://<org>.crm4.dynamics.com
│   └── Dataverse database
│       ├── Default Solution (conține TOT)
│       ├── Common Data Services Default Solution (publisher implicit, prefix crXXX)
│       ├── RecruitmentCRM  (unmanaged, publisher "Recruitment Lab", prefix rcm)
│       │   ├── Tables: rcm_candidate, rcm_jobopening, ...
│       │   ├── Model-driven app, forms, views, sitemap
│       │   ├── Plug-in assemblies, Custom APIs, web resources, PCF
│       │   └── Security roles, environment variables, connection references
│       └── Soluții Microsoft managed (System, Active layer etc.)
│
├── Environment: RCM-TEST (Developer/Sandbox) ◄── import managed (Ziua 22)
│
└── Default environment (al tenantului — NU lucrezi aici)
```

**Environment** = container de izolare: are propria bază Dataverse, propriile date, utilizatori, roluri, conexiuni, flows și aplicații. Este granița pentru securitate, date și ALM. Tipuri:

| Tip | Pentru ce | Observații de examen |
|---|---|---|
| **Default** | Unul per tenant, creat automat | Toți utilizatorii licențiați au rol *Environment Maker*; nu e loc pentru dezvoltare profesională |
| **Production** | Aplicații folosite în business | Backup-uri complete, nu se poate „reseta” |
| **Sandbox** | Dev/test/UAT | Poate fi copiat, resetat, pus în *administration mode* |
| **Developer** | Dezvoltare individuală (Developer Plan) | Gratuit, un singur proprietar (dar poți adăuga utilizatori), dezactivat/șters după inactivitate prelungită (verifică politica curentă) |
| **Trial** | Evaluare | Expiră (de regulă 30 de zile) |
| **Microsoft Dataverse for Teams** | Aplicații în Teams | Funcționalități reduse |

**Dataverse** = platforma de date + logică: tabele, relații, securitate, business logic (plugins, business rules, Power Fx), API-uri (Web API, SDK), audit, căutare.

**Solution** = unitatea de **transport** (ALM). Nu e un container de execuție: componentele există în environment, soluția doar le **grupează** și le **versionează** ca să le muți între environment-uri.

**Publisher** = „proprietarul” logic al componentelor. Definește:
- **prefixul de customizare** (`rcm`) → toate schema names devin `rcm_...` (ex. `rcm_candidate`);
- **option value prefix** (`10500`) → valorile choice încep de la `105000000`;
- identitatea pentru layering: componentele aceluiași publisher se pot actualiza între ele.

```
Publisher (Recruitment Lab, prefix rcm, option prefix 10500)
   └── Solution (RecruitmentCRM, versiunea 1.0.0.0)
          └── Components (tabele, coloane, aplicații, roluri...)
```

### 1.3 Managed vs unmanaged

| | Unmanaged | Managed |
|---|---|---|
| Unde | Environment de dezvoltare (`RCM-DEV`) | Test, UAT, Production (`RCM-TEST`) |
| Editabil | Da, direct | Nu (doar dacă *managed properties* permit) |
| Ștergere soluție | Șterge doar „containerul”, componentele **rămân** | Șterge soluția **și** componentele (și datele din tabelele ei!) |
| Export | Poate fi exportată ca managed sau unmanaged | Nu poate fi exportată |
| Source control | Da — aceasta e sursa de adevăr | Este un artefact de build |

**Solution layering** (detaliat în Ziua 21):

```
  Unmanaged layer (Active)      ◄── customizările făcute direct în environment
  ───────────────────────────
  Managed solution B (v2)       ◄── ultimul instalat „câștigă”
  Managed solution A (v1)
  ───────────────────────────
  System layer (Microsoft)
```

Comportamentul efectiv al unei componente = rezultatul suprapunerii straturilor; stratul unmanaged (Active) stă mereu deasupra. De aceea **nu customizezi niciodată direct în Production** — creezi un strat unmanaged care „ascunde” upgrade-urile managed viitoare.

### 1.4 Default Solution vs Common Data Services Default Solution

- **Default Solution** conține *toate* componentele din environment (inclusiv cele Microsoft). Dacă lucrezi în ea, nu știi ce aparține proiectului tău, iar exportul ei nu are sens pentru ALM. **Nu o folosești pentru dezvoltare.**
- **Common Data Services Default Solution** este soluția în care ajung componentele create în maker portal **în afara unei soluții** (ex. creezi o tabelă din *Tables* fără să fii într-o soluție). Publisher-ul ei are un prefix generat (ex. `cr8a3`). Rezultat: tabele `cr8a3_candidate` — prefix greșit, imposibil de redenumit (schema name nu se schimbă după creare).
- **Preferred solution**: setare per utilizator în maker portal (*Solutions → Set preferred solution*). Componentele create în afara unei soluții ajung în soluția preferată în loc de Common Data Services Default Solution. O setezi pe `RecruitmentCRM` chiar azi.

### 1.5 ALM pe scurt (context pentru zilele 21–22)

```
RCM-DEV (unmanaged)  ── pac solution export ──► .zip ── unpack ──► Git (src/solutions/RecruitmentCRM)
                                                                       │
                                                       pipeline: pack (managed) ► import ► RCM-TEST
```

Sursa de adevăr este **Git**, nu environment-ul. Environment-ul de dezvoltare trebuie să poată fi refăcut din repository.

### 1.6 Uneltele de developer și rolul lor

| Unealtă | Rol în proiect |
|---|---|
| **PAC CLI** (`pac`) | Autentificare, solutions (export/import/unpack/clone/pack), PCF (`pac pcf`), plugin init (`pac plugin init`), code apps, Plugin Registration Tool (`pac tool prt`) |
| **.NET 10 SDK** | Console Web API/SDK (Ziua 5, 8), Azure Functions isolated (Ziua 18); și runtime pentru PAC CLI instalat ca dotnet tool |
| **.NET Framework 4.6.2 Developer Pack** | Target pack pentru pluginuri și Custom API (`net462`), singura țintă acceptată de sandbox-ul Dataverse |
| **Node.js LTS** | PCF, TypeScript pentru web resources, code apps |
| **VS Code + Power Platform Tools** | Editare + PAC CLI integrat, autentificări vizuale |
| **Visual Studio** (opțional) | Mai comod pentru pluginuri `net462` și debugging |
| **Git** | Source control |

---

## 2. Setări și instalări

> Ziua 1 conține **cele mai multe instalări** din tot planul. Fă-le cu atenție: zilele următoare presupun că totul funcționează.

### 2.1 Power Apps Developer Plan

**Ce este:** un plan gratuit (numit în unele pagini și *Power Platform Developer Plan*) care îți dă dreptul la **Developer environments** cu Dataverse, cu funcționalități premium pentru uz individual de dezvoltare/testare (nu producție).

**Pași:**
1. Caută pagina oficială *Power Apps Developer Plan* și alege **Start free / Try free**.
2. Autentifică-te cu contul de work/school.
3. Dacă ți se cere, alege țara/regiunea. Planul creează de obicei automat un environment numit „*<Nume> 's Environment*”. Îl poți folosi sau îl poți ignora și crea `RCM-DEV` manual (recomandat, ca să controlezi numele, regiunea și moneda).

**De ce:** fără plan nu poți crea Developer environments; trial-urile expiră înainte de finalul celor 6 săptămâni.

**Verificare:** în **Power Platform admin center** (PPAC) → *Manage → Environments* vezi environment-ul de tip *Developer*.

> Limită de reținut: un utilizator poate avea un număr limitat de Developer environments (în prezent 3 — verifică în documentație). Administratorul tenantului poate restricționa cine creează Developer environments din *Tenant settings*.

### 2.2 Crearea environment-ului `RCM-DEV`

În **Power Platform admin center** → *Manage → Environments* → **+ New**:

| Câmp | Valoare | De ce |
|---|---|---|
| Name | `RCM-DEV` | Convenția din README |
| Type | **Developer** | Gratuit, fără expirare fixă |
| Region | **Europe** | URL `*.crm4.dynamics.com`; datele stau în UE |
| Add a Dataverse data store | **Yes** (implicit la Developer) | Fără Dataverse nu există tabele, solutions, plugins |
| Language | **English (United States)** | **Limba de bază nu se mai poate schimba** după creare. Engleza face erorile și documentația ușor de căutat. Poți adăuga ulterior limba română ca *language pack*. |
| Currency | **EUR** | **Moneda de bază nu se mai poate schimba** după creare; coloanele currency (`rcm_salarymax`, `rcm_amount`) se raportează la ea |
| URL | ex. `rcmdev<inițiale>` | Devine `https://rcmdev<inițiale>.crm4.dynamics.com` |
| Security group | (niciunul) | Restricționează cine poate fi adăugat în environment; pentru lab nu e nevoie |
| Enable Dynamics 365 apps | No (dacă opțiunea apare) | Nu avem licențe D365; opțiunea nu se poate activa ulterior pe același environment (verifică în documentație) |

Alternativ, din linia de comandă (după ce instalezi PAC CLI și te autentifici cu un profil de tip admin):

```powershell
pac admin create --name "RCM-DEV" --type Developer --region europe --currency EUR --language 1033 --domain rcmdevxx
```

> Verifică parametrii cu `pac admin create --help`; numele și valorile acceptate se mai schimbă.

**Verificare:** environment-ul apare cu *State: Ready*; deschide URL-ul și vezi pagina de aplicații Dynamics/model-driven. Notează **Environment URL** și **Environment ID** (le folosești zilnic).

### 2.3 Setări din Power Platform admin center pe care trebuie să le cunoști

Nu le schimbi pe toate azi, dar trebuie să știi **unde sunt** (apar în scenarii de examen). Calea: PPAC → *Environments* → `RCM-DEV` → **Settings**.

| Zonă | Setare | Când contează |
|---|---|---|
| *Product → Features* | Modern advanced find, Dataverse search, Record ownership across business units (Ziua 4), opțiuni pentru Power Apps component framework (PCF în canvas apps) | Ziua 2, 4, 13 |
| *Product → Behavior* | Comportamente UI (ex. formular, auto-save) | Ziua 3 |
| *Product → Privacy + Security* | Tipuri de fișiere blocate pentru atașamente, session timeout, inactivity timeout | Securitate, upload de fișiere JS (web resources) |
| *Audit and logs → Audit settings* | Pornire audit la nivel de environment, retenție | Ziua 4, 26 |
| *Users + permissions* | Security roles, Teams, Business units, Hierarchy security, **Application users**, Column security profiles | Ziua 4, 5 |
| *Customization / plug-in trace log* | Nivelul de logare pentru Plug-in Trace Log (Off / Exception / All) — poate fi și în *System Settings* clasic, tab *Customization* | Ziua 10 |
| *Email* | Server-side sync, mailbox-uri | Rar pentru developer |
| Pagina environment-ului | **Managed Environments** (governance), Backup & restore, Copy, Reset, Dynamics 365 apps, Resources (Portals/Power Pages) | Ziua 21–22, 26 |

La nivel de **tenant** (PPAC → *Settings / Tenant settings*): cine poate crea environment-uri (production/sandbox, trial, developer), *Developer environment assignments*. La nivel de **policies**: **Data policies (DLP)** — clasifică conectorii în Business/Non-business/Blocked (Ziua 16–17).

### 2.4 Instalări pe mașina locală

Recomandare: folosește **winget** (vine cu Windows 11). Deschide **PowerShell ca administrator**.

```powershell
# 1. Git
winget install --id Git.Git -e

# 2. .NET 10 SDK (LTS) — pentru console, Azure Functions și PAC CLI ca dotnet tool
winget install --id Microsoft.DotNet.SDK.10 -e

# 3. Node.js LTS (22.x sau 24.x) — pentru PCF, TypeScript, code apps
winget install --id OpenJS.NodeJS.LTS -e

# 4. VS Code
winget install --id Microsoft.VisualStudioCode -e

# 5. Postman (folosit în Ziua 5)
winget install --id Postman.Postman -e

# 6. Azure CLI (folosit din Ziua 18)
winget install --id Microsoft.AzureCLI -e
```

Închide și redeschide terminalul (ca `PATH` să se actualizeze), apoi verifică:

```powershell
git --version          # git version 2.x
dotnet --list-sdks     # trebuie să apară 10.0.xxx
node --version         # v22.x sau v24.x
npm --version
code --version
```

#### .NET Framework 4.6.2 Developer Pack

**De ce:** pluginurile și Custom API-urile rulează în sandbox-ul Dataverse, care acceptă doar assembly-uri **.NET Framework 4.6.2**. Ca să compilezi proiecte `net462` ai nevoie de *reference assemblies*.

Variante (alege una):
1. **Visual Studio Installer** → *Individual components* → bifează *.NET Framework 4.6.2 targeting pack* (dacă instalezi Visual Studio).
2. Descarci installer-ul *.NET Framework 4.6.2 Developer Pack* de pe pagina oficială de download .NET Framework.
3. Fără instalare: proiectele SDK-style pot referi pachetul NuGet `Microsoft.NETFramework.ReferenceAssemblies`, care aduce reference assemblies (șablonul generat de `pac plugin init` lucrează bine cu această abordare — vei vedea în Ziua 6).

**Verificare:** directorul `C:\Program Files (x86)\Reference Assemblies\Microsoft\Framework\.NETFramework\v4.6.2` există (pentru variantele 1–2).

#### Extensii VS Code

```powershell
code --install-extension microsoft-IsvExpTools.powerplatform-vscode   # Power Platform Tools
code --install-extension ms-dotnettools.csdevkit                      # C# Dev Kit (aduce și extensia C#)
code --install-extension eamodio.gitlens                              # opțional
```

Extensia *Power Platform Tools* include o versiune proprie de PAC CLI disponibilă în terminalul integrat VS Code și un panou pentru profilurile de autentificare.

#### Visual Studio (opțional)

Visual Studio 2022/2026 Community cu workload-urile **.NET desktop development** și **Azure development**. Util pentru debugging-ul pluginurilor cu Plugin Profiler și pentru proiecte `net462`.

#### PAC CLI

Ai trei variante; **folosește una singură** ca primă alegere ca să nu ai versiuni diferite în `PATH`:

| Variantă | Comandă / acțiune | Note |
|---|---|---|
| **dotnet tool** (recomandat, cross-platform) | `dotnet tool install --global Microsoft.PowerApps.CLI.Tool` | Actualizare: `dotnet tool update --global Microsoft.PowerApps.CLI.Tool` |
| Windows MSI | Installer-ul *Power Platform CLI* pentru Windows | Unele comenzi istorice (ex. `pac data`, `pac package deploy`) au fost disponibile doar în varianta Windows — verifică în documentație |
| Extensia VS Code | Instalată mai sus | Bun pentru început; în terminalul extern poate să nu fie în `PATH` |

```powershell
dotnet tool install --global Microsoft.PowerApps.CLI.Tool
pac                       # afișează versiunea și lista de comenzi
pac help solution         # ajutor pe grup de comenzi
```

**Verificare:** `pac` afișează *Microsoft PowerPlatform CLI, Version: 1.x...*. Dacă primești „pac is not recognized”, verifică dacă `%USERPROFILE%\.dotnet\tools` este în `PATH`.

### 2.5 Autentificarea PAC CLI

```powershell
# Creează profil pentru RCM-DEV (deschide browserul pentru login interactiv)
pac auth create --name rcm-dev --environment https://<org>.crm4.dynamics.com

# Alternativ, fără browser (ex. în terminal remote):
# pac auth create --name rcm-dev --environment https://<org>.crm4.dynamics.com --deviceCode

pac auth list             # vezi profilurile; cel activ are *
pac auth select --name rcm-dev   # sau --index 1
pac org who               # cine ești, în ce org, URL, User Id, Org Id
pac org list              # environment-urile la care ai acces (alias mai nou: pac env list)
```

**De ce:** fiecare comandă `pac` care lucrează cu Dataverse folosește profilul activ. Când vei avea și `RCM-TEST`, vei crea al doilea profil și vei comuta cu `pac auth select`. Greșeala clasică: import în environment-ul greșit pentru că profilul activ era altul — **rulează mereu `pac org who` înainte de import/export**.

Profilurile se salvează în profilul local al utilizatorului (token cache), **nu** în repository.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Structura repository-ului (10 min)

Repository-ul este `c:\roweb\DynamicGit\Learn` (rădăcina `Learn/` din harta de foldere).

```powershell
cd c:\roweb\DynamicGit\Learn
git init -b main
git config user.name  "Numele Tău"
git config user.email "tu@exemplu.com"

# Folderele de bază pentru săptămâna 1
New-Item -ItemType Directory -Force src/solutions, src/clients, data/sample, scripts, postman, exam-prep/greseli | Out-Null
```

### Pasul 2 — `.gitignore` (5 min)

Creează `c:\roweb\DynamicGit\Learn\.gitignore`:

```gitignore
# .NET
bin/
obj/
*.user
*.suo
.vs/
TestResults/

# Node / PCF / code apps
node_modules/
out/
dist/
generated/

# Artefacte de soluție (se generează din surse)
*.zip
src/solutions/**/bin/
src/solutions/**/obj/

# Secrete — NICIODATĂ în repository
secrets.json
*.pfx
*.p12
*.cer
.env
.env.*
appsettings.*.local.json
local.settings.json
postman/*.local.json
postman/*secret*

# Diverse
.DS_Store
Thumbs.db
*.log
```

> `local.settings.json` (Azure Functions, Ziua 18) și user-secrets (Ziua 5) conțin secrete. User-secrets stau oricum în `%APPDATA%\Microsoft\UserSecrets`, în afara repository-ului.

### Pasul 3 — Verifică environment-ul `RCM-DEV` (10 min)

1. Deschide PPAC → *Environments* → `RCM-DEV` și notează în `docs` (sau într-un fișier local ne-versionat) URL-ul și Environment ID.
2. Deschide **Power Apps maker portal** (make.powerapps.com) și selectează environment-ul `RCM-DEV` din selectorul din dreapta sus.
3. Pe pagina environment-ului din PPAC verifică *Settings → Users + permissions → Users*: tu ești utilizatorul cu rolul **System Administrator**.

### Pasul 4 — Autentificare PAC CLI (10 min)

```powershell
pac auth create --name rcm-dev --environment https://<org>.crm4.dynamics.com
pac org who
```

Output-ul trebuie să conțină *Org Friendly Name*, *Org URL* = URL-ul `crm4`, și *User Email* = contul tău. Salvează scriptul ca `scripts/auth-dev.ps1`:

```powershell
# scripts/auth-dev.ps1 — creează sau selectează profilul pentru RCM-DEV
param(
    [Parameter(Mandatory = $true)]
    [string]$EnvironmentUrl
)

$existing = pac auth list | Select-String -Pattern "rcm-dev"
if ($existing) {
    pac auth select --name rcm-dev
} else {
    pac auth create --name rcm-dev --environment $EnvironmentUrl
}
pac org who
```

Rulare: `./scripts/auth-dev.ps1 -EnvironmentUrl https://<org>.crm4.dynamics.com`.

### Pasul 5 — Creează publisher-ul (15 min)

În maker portal → **Solutions** → **+ New solution** → la *Publisher* alege **+ New publisher**:

| Câmp | Valoare |
|---|---|
| Display name | `Recruitment Lab` |
| Name | `recruitmentlab` |
| Prefix | `rcm` |
| Choice value prefix | `10500` |
| Description | Publisher pentru proiectul AB-400 Recruitment CRM |

Salvează. Observă că previzualizarea arată `rcm_` pentru schema names și `105,000,000` pentru choice values.

> **De ce option value prefix contează:** dacă două soluții de la publisheri diferiți adaugă valori la aceeași choice, prefixe diferite evită coliziunea valorilor numerice. Valoarea numerică este ce stochează Dataverse și ce vei filtra în Web API (`rcm_status eq 105000000`).

### Pasul 6 — Creează soluția `RecruitmentCRM` (10 min)

În același dialog *New solution*:

| Câmp | Valoare |
|---|---|
| Display name | `Recruitment CRM` |
| Name | `RecruitmentCRM` |
| Publisher | `Recruitment Lab` |
| Version | `1.0.0.0` |
| Set as your preferred solution | bifat (dacă opțiunea apare) |

Apoi, în lista *Solutions*, folosește **Set preferred solution** și alege `Recruitment CRM` (dacă nu ai bifat la creare). Bannerul din partea de sus a paginii *Solutions* arată soluția preferată curentă.

> Versiunea are formatul `major.minor.build.revision`. Vei incrementa versiunea la fiecare export pentru release (Ziua 21–22): `pac solution version --buildversion` sau setarea în pipeline.

### Pasul 7 — Adaugă o primă componentă (10 min)

O soluție goală se exportă, dar e mai util să ai ceva în ea. Adaugă o componentă existentă, fără să creezi încă tabelele (asta e Ziua 2):

1. În soluția `Recruitment CRM` → **Add existing → Table** → `Account` → selectează **doar** componentele necesare (nu bifa *Include all objects* și nu *Include table metadata* dacă nu modifici tabela).
2. Repetă pentru `Contact`.

> **De ce nu „Include all objects”**: ai aduce în soluție toate formularele/vederile/coloanele standard. La import în alt environment, soluția ta ar deveni un strat peste toate, ceea ce complică upgrade-urile. Regula: adaugi în soluție **doar componentele pe care le modifici**.

Creează și un **global choice** de test, ca să vezi prefixul în acțiune: *New → More → Choice* → `Recruitment Priority` cu valorile Low/Medium/High. Observă schema name `rcm_recruitmentpriority` și valorile `105000000`, `105000001`, `105000002`.

### Pasul 8 — Listează și exportă soluția cu PAC CLI (15 min)

```powershell
cd c:\roweb\DynamicGit\Learn
pac solution list
```

Vei vedea `RecruitmentCRM` alături de soluțiile de sistem. Exportă versiunea unmanaged:

```powershell
New-Item -ItemType Directory -Force out | Out-Null
pac solution export --name RecruitmentCRM --path out/RecruitmentCRM.zip --overwrite
# Managed (doar pentru a vedea diferența; în mod normal managed se produce în pipeline):
pac solution export --name RecruitmentCRM --path out/RecruitmentCRM_managed.zip --managed --overwrite
```

> `out/` și `*.zip` sunt ignorate de Git. Zip-urile sunt artefacte, nu surse.

Deschide zip-ul (Explorer) și uită-te la `solution.xml` (metadata, publisher, versiune, `<Managed>0</Managed>` sau `1`) și `customizations.xml` (definițiile componentelor).

### Pasul 9 — Pune soluția în source control: clone (recomandat) sau unpack (20 min)

**Varianta A (recomandată) — `pac solution clone`** creează un proiect `.cdsproj` care poate fi construit cu `dotnet build`:

```powershell
cd c:\roweb\DynamicGit\Learn
pac solution clone --name RecruitmentCRM --outputDirectory src/solutions
```

Rezultat:

```
src/solutions/RecruitmentCRM/
├── RecruitmentCRM.cdsproj
└── src/
    ├── Other/
    │   ├── Solution.xml
    │   ├── Customizations.xml
    │   └── Relationships.xml
    ├── Entities/ ...
    └── OptionSets/rcm_recruitmentpriority.xml
```

Construiește soluția din surse (verifică faptul că sursa e completă):

```powershell
cd src/solutions/RecruitmentCRM
dotnet build                       # produce bin/Debug/RecruitmentCRM.zip (unmanaged implicit)
# dotnet build -c Release          # configurația se poate seta să producă managed (vezi SolutionPackageType în .cdsproj)
cd ../../..
```

Pentru actualizări ulterioare, după ce modifici în environment:

```powershell
pac solution sync --solution-folder src/solutions/RecruitmentCRM
```

**Varianta B — export + unpack** (utilă ca să înțelegi ce face clone, și forma folosită în multe pipeline-uri):

```powershell
pac solution unpack --zipfile out/RecruitmentCRM.zip --folder out/unpacked/RecruitmentCRM --packagetype Unmanaged
# opusul: pac solution pack --zipfile out/repacked.zip --folder out/unpacked/RecruitmentCRM --packagetype Unmanaged
```

> `--packagetype Both` se folosește când exporți ambele variante și vrei să păstrezi în sursă și informațiile managed (ex. managed properties). Pentru început, `Unmanaged` e suficient. Verifică opțiunile exacte cu `pac solution unpack --help`.

Compară `out/unpacked/RecruitmentCRM` cu `src/solutions/RecruitmentCRM/src`: structura este aceeași (SolutionPackager).

### Pasul 10 — Primul commit (10 min)

```powershell
cd c:\roweb\DynamicGit\Learn
git status                 # verifică să NU apară out/, bin/, obj/, *.zip
git add .gitignore docs src scripts
git commit -m "Ziua 1: environment RCM-DEV, publisher rcm, soluția RecruitmentCRM clonată"
```

Opțional, conectează un remote (GitHub/Azure DevOps — necesar în Ziua 22):

```powershell
git remote add origin https://github.com/<user>/<repo>.git
git push -u origin main
```

### Pasul 11 — Explorare ghidată a componentelor (25 min)

1. În maker portal, deschide **Default Solution** și caută `rcm_recruitmentpriority` — apare și acolo (Default Solution conține tot).
2. Deschide **Common Data Services Default Solution** și notează prefixul publisher-ului implicit (ex. `cr1a2`). Acesta ar fi fost prefixul tău dacă nu setai preferred solution.
3. Test controlat: setează temporar preferred solution înapoi la Common Data Services Default Solution, creează din *Tables* o tabelă `Temp Test`, observă schema name `crxxx_temptest`. Șterge tabela și **repune** `Recruitment CRM` ca preferred solution.
4. În soluția ta, deschide *Account* → vezi că apare doar ce ai adăugat explicit.
5. Rulează `pac solution list` și identifică coloana *Managed* (True/False) pentru soluțiile de sistem vs. a ta.

### Pasul 12 — Notițe de arhitectură (10 min)

Scrie în propriile cuvinte (în caietul tău sau în `exam-prep/greseli/` dacă ai avut confuzii) răspunsul la: „*Ce se întâmplă cu tabelele mele dacă șterg soluția unmanaged? Dar dacă șterg soluția managed din RCM-TEST?*”. Verifică răspunsul cu tabelul de la 1.3.

---

## 4. Testare și verificare (60 min)

### 4.1 Criterii de acceptanță

- [ ] `RCM-DEV` există, tip **Developer**, regiunea **Europe**, URL `*.crm4.dynamics.com`, moneda EUR — *verifică în PPAC → Environments → Details*.
- [ ] `git --version`, `dotnet --list-sdks` (10.0.x), `node --version` (LTS), `code --version`, `pac` rulează fără erori — *rulează comenzile într-un terminal nou*.
- [ ] .NET Framework 4.6.2 reference assemblies sunt disponibile (folder sau NuGet) — *verifică folderul `v4.6.2`*.
- [ ] Extensiile *Power Platform Tools* și *C# Dev Kit* sunt instalate — `code --list-extensions`.
- [ ] `pac auth list` arată profilul `rcm-dev` activ; `pac org who` arată URL-ul `RCM-DEV`.
- [ ] Publisher `Recruitment Lab` cu prefix `rcm` și option prefix `10500` — *maker portal → Solutions → Publishers*.
- [ ] Soluția `RecruitmentCRM` (unmanaged, v1.0.0.0) există și este **preferred solution** — *bannerul din Solutions*.
- [ ] `pac solution list` include `RecruitmentCRM`.
- [ ] `out/RecruitmentCRM.zip` a fost exportat; `solution.xml` are `<Managed>0</Managed>`.
- [ ] `src/solutions/RecruitmentCRM/RecruitmentCRM.cdsproj` există și `dotnet build` produce un zip.
- [ ] Primul commit există (`git log --oneline`) și **nu** conține zip-uri, `bin/`, `obj/` sau secrete (`git ls-files | Select-String "\.zip|bin/|obj/"` nu întoarce nimic).
- [ ] Poți explica oral, în 2 minute, diferența environment / solution / publisher și managed / unmanaged.

### 4.2 Test

Rezolvă [testul zilei](../teste/ziua-01-test.md) în 25 de minute, fără notițe. Prag: 80%. Restul timpului: citești explicațiile, inclusiv la întrebările la care ai răspuns corect.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Nu poți crea environment: „You don't have permission” | Tenantul restricționează crearea de environment-uri / Developer environments | Cere adminului să permită *Developer environments* sau să ți-l creeze și să te facă admin |
| Nu apare opțiunea Developer la Type | Nu te-ai înscris în Developer Plan sau ai atins limita de Developer environments | Înscrie-te în plan; șterge un Developer environment vechi |
| Tabelele au prefixul `cr1a2_` | Ai creat componente în afara soluției, fără preferred solution | Schema name nu se poate schimba: șterge și recreează în soluția corectă |
| `pac : The term 'pac' is not recognized` | `%USERPROFILE%\.dotnet\tools` nu e în `PATH` sau terminalul nu a fost redeschis | Redeschide terminalul; adaugă folderul în `PATH` |
| Două versiuni de `pac` (comportament diferit în VS Code vs terminal) | MSI + dotnet tool + extensie | Dezinstalează MSI-ul sau verifică `Get-Command pac -All` |
| `pac auth create` deschide browserul, apoi „AADSTS50020 / user not found in tenant” | Ai făcut login cu alt cont (ex. personal) | Login InPrivate / `--deviceCode` cu contul corect |
| `pac solution export` exportă din alt environment | Profil activ greșit | `pac auth list`, `pac auth select`, `pac org who` |
| `pac solution export` eșuează: soluția nu există | Ai dat *display name* în loc de *unique name* | Folosește `--name RecruitmentCRM` (unique name) |
| `dotnet build` pe `.cdsproj` eșuează la restore | Lipsă acces la nuget.org / proxy | Configurează sursa NuGet; rulează `dotnet restore` separat pentru diagnostic |
| Ai șters soluția unmanaged și componentele „au rămas” | Comportament normal pentru unmanaged | Pentru a șterge componentele le ștergi individual (sau instalezi managed și apoi dezinstalezi în alt environment) |
| Commit-ul conține un `.zip` | `.gitignore` creat după `git add` | `git rm --cached out/*.zip` și commit nou |

---

## 6. Extensii opționale (dacă rămâne timp)

1. **Al doilea environment** `RCM-TEST` (Developer sau Sandbox) și profilul `pac auth create --name rcm-test --environment <url>`. Exersează comutarea cu `pac auth select`.
2. **Import managed în RCM-TEST**: `pac auth select --name rcm-test` → `pac solution import --path out/RecruitmentCRM_managed.zip`. Încearcă apoi să editezi choice-ul în RCM-TEST — observă că e blocat (managed). Dezinstalează soluția și observă că choice-ul dispare.
3. **XrmToolBox** (opțional, Windows): instalează și conectează-te la `RCM-DEV`; uită-te la pluginurile *FetchXML Builder* și *Metadata Browser* (le folosești în Ziua 2).
4. **Script de export** `scripts/export-solution.ps1` care rulează `pac org who`, exportă și face `pac solution sync`.
5. Citește despre **Managed Environments** și ce oferă (pipelines, sharing limits, weekly digest, solution checker enforcement).

---

## 7. Sumar — ce trebuie reținut

- **Environment** = graniță de izolare (date, securitate, aplicații) cu propriul Dataverse; **solution** = unitate de transport/versionare; **publisher** = proprietar + **prefix** (`rcm_`) + option value prefix (`10500` → valori de la `105000000`).
- Tipuri de environment: Default, Production, Sandbox, Developer, Trial, Dataverse for Teams. Dezvoltare: **Developer/Sandbox**, nu Default și nu Production.
- **Limba de bază și moneda de bază** se aleg la crearea environment-ului și **nu se mai pot schimba**.
- **Unmanaged** = dezvoltare, editabil, sursă pentru Git; ștergerea soluției lasă componentele în environment. **Managed** = test/producție, read-only, ștergerea soluției elimină componentele **și datele**.
- Stratul **unmanaged (Active)** stă deasupra straturilor managed; customizarea directă în producție blochează efectul upgrade-urilor managed.
- **Default Solution** conține toate componentele — nu se folosește pentru dezvoltare. **Common Data Services Default Solution** primește componentele create în afara unei soluții (prefix `crXXX`).
- **Preferred solution** (setare per utilizator) direcționează componentele create în afara unei soluții către soluția ta.
- Schema name-ul (cu prefix) **nu se poate schimba** după creare.
- Adaugi în soluție doar componentele pe care le modifici; evită *Include all objects* pe tabelele standard.
- PAC CLI: `pac auth create --environment <url>` · `pac auth list/select` · `pac org who` · `pac solution list/export/import` · `pac solution unpack/pack` · `pac solution clone/sync`.
- Rulează **`pac org who` înainte de orice import/export**.
- `pac solution clone` creează un `.cdsproj` care se construiește cu `dotnet build` → zip; `unpack` folosește SolutionPackager pentru a sparge zip-ul în fișiere XML diff-abile.
- Pluginuri/Custom API → **.NET Framework 4.6.2**; console, Functions → **.NET 10**; PCF/code apps → **Node.js LTS**.
- **Git este sursa de adevăr**; zip-urile, `bin/`, `obj/`, `node_modules/` și secretele nu intră în repository.
