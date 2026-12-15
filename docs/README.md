# AB-400 — Plan detaliat de laborator (index și convenții)

Acest folder conține:

| Fișier / folder | Conținut |
|---|---|
| [learning-plan.md](learning-plan.md) | Planul original pe 30 de zile (6 săptămâni) |
| [plan-zilnic/](plan-zilnic/) | Planul detaliat pentru fiecare zi: teorie, setări, laborator pas cu pas, verificare, sumar |
| [teste/](teste/) | Câte un test tip grilă pe zi, în stilul examenelor Microsoft, cu răspunsuri și explicații |

> **Notă despre versiuni:** informațiile sunt valabile la data redactării (decembrie 2026). Power Platform se schimbă lunar. Când o comandă `pac` sau un ecran din portal arată altfel, verifică rapid cu `pac help <comandă>` și cu documentația Microsoft Learn.

---

## 1. Ce am verificat și ce am îmbunătățit față de planul original

Planul original este bine structurat și urmează cele 5 trasee AB-400. Am făcut următoarele corecturi și adăugiri:

1. **Opportunity nu există într-un Developer environment simplu.** Tabela standard `opportunity` apare doar dacă environment-ul are Dynamics 365 Sales. Un trial Sales expiră după 30 de zile, iar planul durează 6 săptămâni. Soluția aleasă: folosim un **Developer environment** (gratuit, fără expirare cât timp e folosit) și o tabelă custom **`rcm_commercialoffer` (Ofertă comercială)**, cu discount. Pe ea rulează pluginul din Ziua 6. Dacă ai acces la un environment cu Sales, poți folosi direct `opportunity`.
2. **Versiuni .NET actualizate.** .NET 8 a ieșit din suport pe 10.11.2026. Pentru tot ce rulează *în afara* Dataverse (console, Azure Functions, API-uri) folosim **.NET 10 (LTS)**. **Pluginurile și Custom API-urile rămân pe .NET Framework 4.6.2**, singura țintă suportată de sandbox-ul Dataverse.
3. **Azure Functions doar în modelul isolated worker.** Modelul in-process a ieșit din suport în noiembrie 2026.
4. **Am adăugat unit testing pentru pluginuri** (Ziua 10), cu FakeXrmEasy sau mock-uri manuale. Am adăugat și **plugin packages / dependent assemblies** (Ziua 9–10).
5. **Securitate extinsă** (Ziua 4): column-level security (field security profiles) și hierarchy security, ambele cerute frecvent la examen.
6. **ALM modern** (Ziua 21–22): pe lângă pipeline-uri Azure DevOps/GitHub, ai și **Power Platform Pipelines** (in-product) și **Dataverse Git integration**.
7. **Dataverse MCP server** (Ziua 24): îl comparăm cu un MCP server custom.
8. **Checkpoint la finalul fiecărei săptămâni:** fiecare zi de vineri se încheie cu un mini-demo al proiectului și un commit etichetat (`git tag week-N`).

---

## 2. Convenții comune pentru toate laboratoarele

### 2.1 Environment-uri

| Nume | Tip | Rol |
|---|---|---|
| `RCM-DEV` | Developer (Power Apps Developer Plan) | Dezvoltare, soluție **unmanaged** |
| `RCM-TEST` | Developer sau Sandbox | Țintă pentru import **managed** din CI/CD (Ziua 22) |

URL-ul arată ca `https://<org>.crm4.dynamics.com` (regiunea Europe folosește `crm4`).

### 2.2 Publisher și soluție

| Element | Valoare |
|---|---|
| Publisher display name | `Recruitment Lab` |
| Publisher name | `recruitmentlab` |
| **Prefix** | **`rcm`** |
| Option value prefix | `10500` (choice values încep de la 105.000.000) |
| Soluție principală | `RecruitmentCRM` (display: *Recruitment CRM*) |
| Namespace .NET | `RecruitmentCrm` |

### 2.3 Modelul de date (proiectul Recruitment CRM & Approval Platform)

| Tabelă | Schema name | Tip | Câmpuri cheie |
|---|---|---|---|
| Client | `account` (standard) | Standard | name, industry |
| Persoană de contact | `contact` (standard) | Standard | — |
| Candidat | `rcm_candidate` | Custom, user/team owned | rcm_name (primary), rcm_email (**alternate key**), rcm_phone, rcm_score (whole number 0–100), rcm_status (choice: New, Screening, Interview, Approved, Rejected), rcm_externalid (alternate key pentru sync) |
| Post deschis | `rcm_jobopening` | Custom | rcm_title, rcm_accountid (lookup account), rcm_salarymax (currency), rcm_status |
| Aplicație | `rcm_application` | Custom | rcm_candidateid (N:1), rcm_jobopeningid (N:1), rcm_stage (choice), rcm_approvalstatus (choice: Pending, Approved, Rejected) |
| Cerere de aprobare | `rcm_approvalrequest` | Custom | rcm_applicationid (N:1), rcm_requestedby, rcm_decision, rcm_comments |
| Ofertă comercială | `rcm_commercialoffer` | Custom | rcm_accountid, rcm_amount (currency), rcm_discountpercent (decimal), rcm_approvalrequired (yes/no) |
| Competență | `rcm_skill` | Custom | rcm_name; **N:N** cu rcm_candidate (`rcm_candidate_skill`) |

Detalii stabilite în Ziua 2 (folosite de zilele următoare):

- Schema names pentru lookup-uri (navigation properties în Web API): `rcm_CandidateId`, `rcm_JobOpeningId`, `rcm_AccountId`, `rcm_ApplicationId`.
- `rcm_approvalstatus` este un **global choice**, folosit și de `rcm_approvalrequest.rcm_decision`.
- `rcm_skill` este **organization-owned**. Celelalte tabele custom sunt user/team owned.
- Comportamentul relațiilor: Candidate → Application = Parental, Job Opening → Application = Restrict Delete, Application → Approval Request = Parental.
- Alternate keys: `rcm_key_email`, `rcm_key_externalid`.
- Tabelă suplimentară de log: `rcm_flowerrorlog` (Ziua 16).

Valori choice folosite în cod (setează-le exact așa când creezi coloanele, altfel ajustează constantele din cod):

| Coloană | Valori |
|---|---|
| `rcm_status` (candidat) | New = 105000000, Screening = 105000001, Interview = 105000002, Approved = 105000003, Rejected = 105000004 |
| `rcm_approvalstatus` (aplicație) | Pending = 105000000, Approved = 105000001, Rejected = 105000002 |

Roluri de securitate: `RCM Recruiter`, `RCM Sales Manager`, `RCM Administrator`.

Custom API: `rcm_ApproveApplication` (input `ApplicationId` Guid, output `ApprovalStatus` string).

### 2.4 Matrice de versiuni și unelte

| Componentă | Țintă / versiune | Observații |
|---|---|---|
| Plugins, Custom API | **.NET Framework 4.6.2** (`net462`), NuGet `Microsoft.CrmSdk.CoreAssemblies` | Assembly semnat (strong name) pentru înregistrare clasică, sau plugin package (NuGet) pentru dependențe |
| Console / clienți SDK | **.NET 10**, NuGet `Microsoft.PowerPlatform.Dataverse.Client` (`ServiceClient`) | Alternativă: `HttpClient` + MSAL (`Microsoft.Identity.Client`) pentru Web API |
| Azure Functions | **.NET 10 isolated worker**, Functions runtime v4, Core Tools v4 | Azurite pentru storage local |
| PCF, code apps, web resources TS | **Node.js LTS** (22.x sau 24.x), npm, TypeScript | `@types/xrm` pentru Client API |
| PAC CLI | ultima versiune (`dotnet tool install --global Microsoft.PowerApps.CLI.Tool`) | sau extensia VS Code *Power Platform Tools* |
| Plugin Registration Tool | `pac tool prt` | descărcat automat de PAC CLI |
| IDE | Visual Studio 2022/2026 (workload .NET desktop + Azure) **sau** VS Code + C# Dev Kit | VS e mai comod pentru `net462` |
| Altele | Git, Postman (sau Bruno/REST Client), Azure CLI, XrmToolBox (opțional) | |

### 2.5 Harta folderelor pentru partea practică

```
Learn/
├── docs/                         # planuri, teste, notițe
├── src/
│   ├── solutions/RecruitmentCRM/ # soluția unpacked (pac solution clone / unpack)
│   ├── plugins/
│   │   ├── RecruitmentCrm.Plugins/        # pluginuri + Custom API (net462)
│   │   └── RecruitmentCrm.Plugins.Tests/  # unit tests
│   ├── clients/
│   │   ├── RecruitmentCrm.WebApiClient/   # Ziua 5 – HttpClient + MSAL
│   │   └── RecruitmentCrm.SdkConsole/     # Ziua 8, 9 – ServiceClient
│   ├── webresources/
│   │   ├── ts/                   # surse TypeScript (Ziua 11–12)
│   │   ├── js/                   # output compilat (încărcat ca web resource)
│   │   └── html/                 # dialoguri HTML
│   ├── pcf/
│   │   ├── CandidateScoreControl/         # proiectul PCF (Ziua 13–14)
│   │   └── RecruitmentPcfSolution/        # wrapper cdsproj
│   ├── codeapps/recruitment-codeapp/      # React + TS (Ziua 15, 25)
│   ├── azure/
│   │   ├── functions/RecruitmentCrm.Functions/   # Ziua 18
│   │   ├── servicebus-consumer/RecruitmentCrm.ServiceBusConsumer/  # Ziua 19
│   │   ├── webhook-receiver/              # Ziua 19
│   │   └── infra/                         # Bicep / scripturi az
│   ├── integrations/
│   │   ├── external-candidate-api/        # API extern OpenAPI (Ziua 20)
│   │   ├── custom-connectors/CandidateVerification/
│   │   └── sync-job/                      # Upsert + change tracking
│   ├── ai/
│   │   ├── copilot-studio/                # notițe/export agent (Ziua 23)
│   │   ├── foundry-agent/                 # Ziua 24
│   │   └── mcp-server/                    # Ziua 24
│   └── rebuild/                           # Ziua 27–28: refaceri de la zero
├── postman/                     # colecții și environment-uri (fără secrete!)
├── data/sample/                 # date de test (CSV / Configuration Migration)
├── scripts/                     # scripturi PowerShell pentru pac
├── pipelines/
│   ├── azure-devops/
│   └── github/                  # copie de referință; workflow-urile active stau în .github/workflows
├── .github/workflows/
└── exam-prep/
    ├── scenarii/                # Ziua 26
    ├── simulari/                # Ziua 29–30: rezultate
    └── greseli/                 # jurnal al întrebărilor greșite
```

> Git nu urmărește folderele goale. La primul commit vor apărea doar folderele care conțin fișiere.

---

## 3. Index zile

| Săpt. | Ziua | Plan | Test |
|---|---|---|---|
| 1 | 01 Setup și arhitectură | [plan](plan-zilnic/ziua-01-setup-si-arhitectura.md) | [test](teste/ziua-01-test.md) |
| 1 | 02 Modelarea datelor | [plan](plan-zilnic/ziua-02-modelarea-datelor.md) | [test](teste/ziua-02-test.md) |
| 1 | 03 Model-driven apps și Power Fx | [plan](plan-zilnic/ziua-03-model-driven-apps.md) | [test](teste/ziua-03-test.md) |
| 1 | 04 Security model | [plan](plan-zilnic/ziua-04-security-model.md) | [test](teste/ziua-04-test.md) |
| 1 | 05 Web API și OAuth | [plan](plan-zilnic/ziua-05-web-api-oauth.md) | [test](teste/ziua-05-test.md) |
| 2 | 06 Event execution pipeline | [plan](plan-zilnic/ziua-06-event-pipeline.md) | [test](teste/ziua-06-test.md) |
| 2 | 07 Execution context și images | [plan](plan-zilnic/ziua-07-execution-context-images.md) | [test](teste/ziua-07-test.md) |
| 2 | 08 SDK și Organization Service | [plan](plan-zilnic/ziua-08-sdk-organization-service.md) | [test](teste/ziua-08-test.md) |
| 2 | 09 Custom API | [plan](plan-zilnic/ziua-09-custom-api.md) | [test](teste/ziua-09-test.md) |
| 2 | 10 Debugging și performanță | [plan](plan-zilnic/ziua-10-debugging-performanta.md) | [test](teste/ziua-10-test.md) |
| 3 | 11 Client API | [plan](plan-zilnic/ziua-11-client-api.md) | [test](teste/ziua-11-test.md) |
| 3 | 12 Xrm.WebApi și commands | [plan](plan-zilnic/ziua-12-webapi-js-commands.md) | [test](teste/ziua-12-test.md) |
| 3 | 13 PCF lifecycle și manifest | [plan](plan-zilnic/ziua-13-pcf-lifecycle.md) | [test](teste/ziua-13-test.md) |
| 3 | 14 PCF packaging și deployment | [plan](plan-zilnic/ziua-14-pcf-packaging.md) | [test](teste/ziua-14-test.md) |
| 3 | 15 Power Apps code apps | [plan](plan-zilnic/ziua-15-code-apps.md) | [test](teste/ziua-15-test.md) |
| 4 | 16 Power Automate avansat | [plan](plan-zilnic/ziua-16-power-automate.md) | [test](teste/ziua-16-test.md) |
| 4 | 17 Child flows, retries, service principals | [plan](plan-zilnic/ziua-17-child-flows-service-principals.md) | [test](teste/ziua-17-test.md) |
| 4 | 18 Azure Functions și Managed Identity | [plan](plan-zilnic/ziua-18-azure-functions.md) | [test](teste/ziua-18-test.md) |
| 4 | 19 Events, webhooks, Service Bus | [plan](plan-zilnic/ziua-19-webhooks-service-bus.md) | [test](teste/ziua-19-test.md) |
| 4 | 20 Change tracking, Upsert, custom connectors | [plan](plan-zilnic/ziua-20-upsert-custom-connectors.md) | [test](teste/ziua-20-test.md) |
| 5 | 21 Solutions și ALM | [plan](plan-zilnic/ziua-21-solutions-alm.md) | [test](teste/ziua-21-test.md) |
| 5 | 22 PAC CLI și CI/CD | [plan](plan-zilnic/ziua-22-cicd.md) | [test](teste/ziua-22-test.md) |
| 5 | 23 Copilot Studio | [plan](plan-zilnic/ziua-23-copilot-studio.md) | [test](teste/ziua-23-test.md) |
| 5 | 24 Microsoft Foundry și MCP | [plan](plan-zilnic/ziua-24-foundry-mcp.md) | [test](teste/ziua-24-test.md) |
| 5 | 25 Code apps: deployment, monitoring | [plan](plan-zilnic/ziua-25-codeapps-deploy-monitoring.md) | [test](teste/ziua-25-test.md) |
| 6 | 26 Arhitectură și securitate | [plan](plan-zilnic/ziua-26-recap-arhitectura-securitate.md) | [test](teste/ziua-26-test.md) |
| 6 | 27 Plugins, SDK, integrare | [plan](plan-zilnic/ziua-27-recap-plugins-sdk.md) | [test](teste/ziua-27-test.md) |
| 6 | 28 PCF, code apps, flows, agenți | [plan](plan-zilnic/ziua-28-recap-pcf-codeapps-agenti.md) | [test](teste/ziua-28-test.md) |
| 6 | 29 Simulare examen | [plan](plan-zilnic/ziua-29-simulare-examen.md) | [test](teste/ziua-29-test.md) |
| 6 | 30 Simulare finală | [plan](plan-zilnic/ziua-30-simulare-finala.md) | [test](teste/ziua-30-test.md) |
