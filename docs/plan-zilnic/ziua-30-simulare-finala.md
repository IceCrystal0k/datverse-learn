# Ziua 30 — Simulare finală și verificarea proiectului

> Săptămâna 6 · ~5,5 h · Resurse: AB-400 *Skills measured* (study guide oficial), pagina examenului AB-400, jurnalul tău de greșeli (`exam-prep/greseli/`), analiza mock #1 · Test: [ziua-30-test.md](../teste/ziua-30-test.md) — **Mock exam #2**

---

## Obiectivele zilei

1. Remediezi cele **3 domenii slabe** identificate în Ziua 29.
2. Susții **mock exam #2** (45 de întrebări noi, 100 min, case study *Contoso Staffing*) cu **≥ 85%**.
3. Demonstrezi **cap-coadă** proiectul *Recruitment CRM & Approval Platform*: fiecare funcționalitate construită în cele 30 de zile, cu criterii de acceptanță verificate.
4. Parcurgi checklist-ul final al *skills measured*, organizat pe cele 5 trasee, și marchezi fiecare obiectiv ca stăpânit sau nu.
5. Stabilești pașii de după: programarea examenului, reînnoirea certificării, dezvoltarea proiectului.

## Prerechizite

- Ziua 29 încheiată: mock #1 corectat, jurnal de greșeli completat, 3 domenii slabe identificate.
- `RCM-DEV` și `RCM-TEST` funcționale; pipeline-ul CI/CD din Ziua 22 rulează.
- Resursele Azure din zilele 18–19 pornite (Function App, Service Bus). Dacă le-ai șters pentru costuri, redeploy din `src/azure/infra/` (Bicep/scripturi) **înainte** de demo.
- Postman (sau REST Client) cu colecția din `postman/`, fără secrete în fișiere.

## Agenda

| Interval | Durată | Activitate |
|---|---|---|
| 0:00–1:00 | 60 min | Remediere: 3 subiecte × 20 min (din analiza mock #1) |
| 1:00–1:30 | 30 min | Checklist *skills measured* (secțiunea 1.2) |
| 1:30–1:40 | 10 min | Pregătire simulare + verificare environment (secțiunea 2) |
| 1:40–3:20 | 100 min | **Mock exam #2** |
| 3:20–3:50 | 30 min | Corectare, scor pe domenii, comparație cu mock #1 |
| 3:50–5:00 | 70 min | **Demo cap-coadă** (scriptul din secțiunea 3) |
| 5:00–5:30 | 30 min | Pașii următori, programarea examenului, `git tag week-6` |

---

## 1. Teorie / recapitulare (90 min)

### 1.1 Remediere țintită (60 min)

Pentru fiecare dintre cele 3 subiecte slabe:

1. **5 min:** recitește rândurile din jurnalul de greșeli pentru acel subiect.
2. **10 min:** recitește sumarul (secțiunea 7) al zilei relevante și pagina de documentație notată în jurnal.
3. **5 min:** scrie din memorie, pe o foaie, regula sau tabelul de decizie. Compară. Corectează.

Tabel de rutare rapidă (domeniu slab → ce recitești):

| Domeniu slab | Zile | Fișa cea mai utilă |
|---|---|---|
| LP1 Extend Dataverse with code and Azure compute | 6, 7, 8, 9, 10, 18, 27 | Fișa pipeline + service protection (Ziua 27, §1.2–1.4) |
| LP2 Build professional Power Apps experiences | 11, 12, 13, 14, 15, 25, 28 | Lifecycle PCF + code app (Ziua 28, §1.3–1.4) |
| LP3 Build automation and agent integrations | 16, 17, 23, 24, 28 | Lifecycle flow + agent (Ziua 28, §1.5–1.6) |
| LP4 Integrate Dataverse with services and external data | 5, 19, 20, 26 | Tabelul de decizie (Ziua 26, §1.2) |
| LP5 Design and deliver secure Power Platform solutions | 1, 4, 21, 22, 26 | Fișa securitate (Ziua 26, §1.5) + lifecycle soluție (Ziua 28, §1.7) |

### 1.2 Checklist final — skills measured pe cele 5 trasee

> Lista de mai jos e construită din cele 5 trasee Microsoft Learn ale planului și din laboratoarele parcurse. **Compar-o cu pagina oficială *Skills measured* a AB-400** (care poate fi actualizată) și adaugă ce lipsește. Marchează fiecare rând: `[x]` stăpânit (pot explica și implementa), `[ ]` nesigur → recitește.

#### LP1 — Extend Dataverse with code and Azure compute

- [ ] Explic event execution pipeline: stages 10/20/30/40, sync vs async, tranzacție, `Depth`.
- [ ] Aleg stage-ul corect pentru validare, modificarea `Target`, crearea de înregistrări legate.
- [ ] Folosesc `IPluginExecutionContext`: `InputParameters`, `OutputParameters`, images, `SharedVariables`, `InitiatingUserId` vs `UserId`.
- [ ] Configurez filtering attributes, pre/post images, secure/unsecure configuration, *Run in User's Context*.
- [ ] Tratez erorile cu `InvalidPluginExecutionException` și folosesc `ITracingService`.
- [ ] Cunosc limitele sandbox: 2 minute, doar HTTP/HTTPS către nume DNS, `net462`, fără stare.
- [ ] Împachetez dependențele cu plugin packages (nu ILMerge).
- [ ] Creez un Custom API: binding, `Is Function`, `Is Private`, Allowed Custom Processing Step Type, Execute Privilege Name, parametri, response properties, plugin type.
- [ ] Apelez un Custom API din Web API, SDK, JavaScript, flow și agent.
- [ ] Folosesc `ServiceClient`, `QueryExpression`, FetchXML, LINQ, paginare cu paging cookie.
- [ ] Aleg între Organization Service (SDK) și Web API.
- [ ] Folosesc `ExecuteMultiple`, `ExecuteTransaction`, `CreateMultiple`/`UpdateMultiple`/`UpsertMultiple`.
- [ ] Cunosc cele 3 service protection limits, codurile lor și tratarea 429 / `Retry-After`.
- [ ] Depanez cu Plugin Trace Log, Plugin Profiler, System Jobs; scriu unit tests pentru pluginuri.
- [ ] Construiesc o Azure Function .NET 10 isolated cu Managed Identity și application user în Dataverse.
- [ ] Știu când aleg Azure Function în loc de plugin (durată, VNet, librării, scalare).

#### LP2 — Build professional Power Apps experiences

- [ ] Scriu client scripts cu `formContext` (fără `Xrm.Page`): OnLoad, OnChange, OnSave, notificări, vizibilitate, required level.
- [ ] Folosesc OnSave asincron (async save handler) și `preventDefault`.
- [ ] Folosesc `Xrm.WebApi` (CRUD, `retrieveMultipleRecords`, `execute` pentru Custom API) și `Xrm.Navigation` (dialoguri, formulare).
- [ ] Construiesc comenzi moderne (command designer) cu Power Fx sau JavaScript (`PrimaryControl`, `SelectedControlSelectedItemIds`).
- [ ] Explic PCF: manifest (`control-type`, `usage`, `of-type`, `feature-usage`), lifecycle (`init`, `updateView`, `getOutputs`, `destroy`, `notifyOutputChanged`).
- [ ] Diferențiez PCF field vs dataset, standard vs virtual (React partajat).
- [ ] Testez în harness, fac `pac pcf push`, împachetez cu `pac solution init` + `add-reference` + build; incrementez versiunea.
- [ ] Adaug accesibilitate și tratarea stărilor de încărcare/eroare în PCF.
- [ ] Construiesc o Power Apps code app: `pac code init`, data sources prin conectori, `pac code push`, fără secrete.
- [ ] Cunosc cerințele de licență și guvernanță pentru code apps (Premium, DLP, CSP, Managed Environments).
- [ ] Diagnostichez cu Monitor, DevTools, Application Insights.
- [ ] Aleg între PCF, code app, canvas app, web resource.

#### LP3 — Build automation and agent integrations

- [ ] Construiesc cloud flows solution-aware cu trigger Dataverse, *select columns*, *filter rows*, trigger conditions.
- [ ] Folosesc expresii (`formatDateTime`, `coalesce`, `if`, `body()`, `outputs()`, `triggerOutputs()`).
- [ ] Tratez erorile cu scopes Try/Catch, *configure run after*, `result()`, *Terminate*.
- [ ] Configurez retry policies, concurrency control și cunosc capcanele variabilelor în bucle paralele.
- [ ] Construiesc child flows (*Respond to a PowerApp or flow*, conexiuni non run-only).
- [ ] Folosesc service principal pentru conexiuni Dataverse și înțeleg identitatea utilizatorului vs a aplicației.
- [ ] Folosesc Approvals (tipuri de aprobare) și Secure inputs/outputs, env vars de tip Secret (Key Vault).
- [ ] Construiesc un agent Copilot Studio: instrucțiuni, generative orchestration, knowledge, tools (conector, flow, prompt, REST, MCP), topics.
- [ ] Configurez autentificarea agentului și înțeleg impactul asupra accesului la date.
- [ ] Public agentul pe canale (Teams/M365 Copilot) și îl mut prin soluție (+ republish).
- [ ] Explic Microsoft Foundry (Agent Service, modele, evaluări) și diferențele față de Copilot Studio.
- [ ] Explic MCP (server, tools, transport, autentificare) și Dataverse MCP server vs MCP custom.

#### LP4 — Integrate Dataverse with services and external data

- [ ] Folosesc Web API: CRUD, `$select`, `$filter`, `$expand`, `$orderby`, paginare (`@odata.nextLink`, `Prefer: odata.maxpagesize`), `$batch`.
- [ ] Autentific cu MSAL: delegated (user) vs app-only (client credentials), scope `<org>/.default`.
- [ ] Folosesc alternate keys și Upsert (PATCH, `If-Match`, `If-None-Match`).
- [ ] Folosesc change tracking (`Prefer: odata.track-changes`, delta link) pentru sincronizare incrementală.
- [ ] Înregistrez webhooks (HttpHeader, WebhookKey, HttpQueryString) sync/async și înțeleg `RemoteExecutionContext`.
- [ ] Înregistrez service endpoints Service Bus (queue, topic) și Event Hub; aleg între ele.
- [ ] Construiesc consumatori idempotenți (at-least-once, duplicate, dead-letter).
- [ ] Construiesc custom connectors din OpenAPI, cu autentificare OAuth 2.0 / API key, în soluție.
- [ ] Aleg între virtual tables, import/sync, dataflows, Synapse Link / Link to Fabric pentru date externe și analitice.
- [ ] Gestionez throttling-ul în integrări (retry, paralelism, batch).

#### LP5 — Design and deliver secure Power Platform solutions

- [ ] Aleg mecanismul corect (tabelul de decizie Ziua 26) după tranzacție, latență, licență, UI/server, durată, apeluri externe.
- [ ] Configurez BU, roluri (privilegii × depth), owner/access/Entra group teams, sharing.
- [ ] Configurez column-level security (field security profiles) și hierarchy security (manager/position).
- [ ] Folosesc application users, environment security groups, least privilege.
- [ ] Configurez DLP policies și cunosc rolul Managed Environments.
- [ ] Lucrez cu soluții managed/unmanaged, publisher, layering, dependențe.
- [ ] Folosesc environment variables (inclusiv Secret) și connection references; deployment settings file.
- [ ] Aleg între upgrade, update, patch, stage for upgrade; știu ce face uninstall.
- [ ] Folosesc PAC CLI: `auth`, `solution export/import/unpack/pack/clone/sync/check/create-settings`, `pcf`, `plugin`, `code`.
- [ ] Construiesc pipeline-uri CI/CD: GitHub Actions (`microsoft/powerplatform-actions`), Azure DevOps (Power Platform Build Tools), Power Platform Pipelines; Dataverse Git integration.
- [ ] Rulez Solution checker în pipeline.
- [ ] Monitorizez soluțiile (Application Insights, Monitor, Plugin Trace Log, flow analytics).

**Criteriu:** ≥ 90% din rânduri bifate. Rândurile nebifate merg în lista de recitire pentru zilele dinaintea examenului.

### 1.3 Ce faci diferit la mock #2 față de mock #1

- Aplică tehnica de eliminare din Ziua 29 §1.3 **conștient** la fiecare întrebare nesigură.
- Ține evidența timpului la fiecare 15 întrebări (țintă: întrebarea 15 la ~33 min, întrebarea 30 la ~66 min).
- La case study, citește întâi întrebarea.

---

## 2. Setări și instalări

Nu sunt instalări noi. Verifică starea pentru demo **înainte** de mock (ca să poți reporni resurse în timpul simulării, dacă e nevoie):

- [ ] `pac auth list`: profiluri pentru `RCM-DEV` și `RCM-TEST`.
- [ ] Soluția `RecruitmentCRM` în DEV (unmanaged) și în TEST (managed), aceeași versiune sau versiunea TEST = ultimul release.
- [ ] Ultimul run al pipeline-ului CI/CD: verde.
- [ ] Function App pornită; `func azure functionapp list-functions <app>` sau portalul arată funcțiile.
- [ ] Service Bus: coada/topic-ul există; consumatorul (Ziua 19) poate rula local.
- [ ] Code app publicată și accesibilă.
- [ ] Agentul Copilot Studio publicat (DEV și, dacă ai făcut, TEST).
- [ ] MCP server (Ziua 24) pornește local.
- [ ] Doi useri de test (`recruiter1`, `manager1`) cu parole valabile, pentru demo-ul de securitate.
- [ ] Date de test încărcate (`data/sample/`): minimum 5 candidați, 3 posturi, 5 aplicații, 2 oferte.
- [ ] Mock #2 pregătit, cronometru la 100 min, foaie de răspuns `exam-prep/simulari/mock-02-raspunsuri.md`.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Mock exam #2 (100 min)

Aceleași reguli ca la mock #1: fără notițe, fără pauze; serii Da/Nu fără întoarcere; case study fără întoarcere după ce îl părăsești.

### Pasul 2 — Corectare și comparație (30 min)

1. Corectează, completează *Scor pe domenii* din test.
2. Adaugă greșelile în jurnalul din `exam-prep/greseli/`.
3. Scrie în `exam-prep/simulari/mock-02-analiza.md`:

```markdown
| Domeniu | Mock #1 % | Mock #2 % | Δ | Status |
|---|---|---|---|---|
| LP1 | | | | |
| LP2 | | | | |
| LP3 | | | | |
| LP4 | | | | |
| LP5 | | | | |
| Total | | | | |
```

4. **Decizie de programare a examenului:**
   - ambele mock-uri ≥ 85% și niciun domeniu < 75% → programează examenul în următoarele 7–10 zile;
   - un mock < 85% sau un domeniu < 75% → încă 3–5 zile de remediere pe domeniile slabe, apoi refă mock-ul cu scorul mai mic (după minimum 3 zile, ca să nu-ți amintești răspunsurile);
   - ambele < 75% → reia săptămâna corespunzătoare domeniului cel mai slab.

### Pasul 3 — Demo cap-coadă (70 min)

> Demonstrează ca în fața unui client sau a unui tech lead. Pentru fiecare pas: **execută**, apoi **verifică criteriul de acceptanță** și bifează. Dacă un pas eșuează, notează cauza și nu repara pe loc mai mult de 5 minute — treci mai departe și revino la final.

#### Partea A — Fundația (Săptămâna 1) · 10 min

| # | Zi | Demo | Criteriu de acceptanță | ✔ |
|---|---|---|---|---|
| A1 | 1 | `pac org who`; deschizi soluția `RecruitmentCRM` | Publisher `recruitmentlab`, prefix `rcm`; soluția conține toate componentele (tabele, roluri, plugin, Custom API, web resources, PCF, flows, agent) | |
| A2 | 2 | Arăți tabelele `rcm_*` și relațiile | 1:N candidate→application, jobopening→application, application→approvalrequest; N:N `rcm_candidate_skill`; alternate keys `rcm_email`, `rcm_externalid` active | |
| A3 | 3 | Deschizi aplicația *Recruitment CRM* | Sitemap cu zonele definite; creezi un candidat și o aplicație **doar din UI**; business rule și comanda Power Fx funcționează | |
| A4 | 4, 26 | Login ca `recruiter1`, apoi ca `manager1` (InPrivate) | Recruiterul vede doar datele permise și nu vede `rcm_salarymax`; managerul vede ofertele subordonatului prin hierarchy și poate edita salariul | |
| A5 | 5 | Postman: token Entra ID + `GET rcm_candidates?$select=rcm_name,rcm_score&$filter=rcm_score gt 50&$expand=...` + POST/PATCH/DELETE | Toate operațiile întorc codurile așteptate (200/204/201); explici delegated vs app-only | |

#### Partea B — Server-side (Săptămâna 2 + Ziua 27) · 15 min

| # | Zi | Demo | Criteriu de acceptanță | ✔ |
|---|---|---|---|---|
| B1 | 6–7 | Creezi oferte cu discount 10%, 20%, 35% | 10% → `rcm_approvalrequired = No`; 20% → Yes; 35% → eroare clară, oferta nu se salvează; pe Update, pluginul folosește pre-image (vezi Trace Log) | |
| B2 | 8 | Rulezi consola SDK (`src/clients/RecruitmentCrm.SdkConsole`) | QueryExpression și FetchXML întorc aceleași rezultate; paginarea parcurge toate paginile | |
| B3 | 9 | Apelezi `rcm_ApproveApplication` din Postman și din consolă | Output `ApprovalStatus = Approved`; `rcm_approvalrequest` creat; apel repetat → `AlreadyApproved`; ID inexistent → eroare, fără date parțiale | |
| B4 | 10 | Plugin Trace Log + `dotnet test` pe `RecruitmentCrm.Plugins.Tests` | Trace-urile arată traseul pluginului; toate testele trec | |
| B5 | 27 | Rulezi demo-ul de throttling (`src/rebuild/RecruitmentCrm.Rebuild.Throttling`) | 2 × 429 cu `Retry-After` → al 3-lea apel 200; explici cele 3 limite și codurile | |

#### Partea C — UI (Săptămâna 3) · 12 min

| # | Zi | Demo | Criteriu de acceptanță | ✔ |
|---|---|---|---|---|
| C1 | 11 | Formular candidat: schimbi `rcm_status` | Secțiunea de interviu apare/dispare; notificarea apare la Rejected; OnSave validează; doar `formContext` în cod | |
| C2 | 12 | Comanda *Check applications* + dialogul de aprobare | Afișează numărul de aplicații (Xrm.WebApi async, cu error handling); dialogul de confirmare apelează Custom API-ul; butonul e vizibil doar în contextul corect | |
| C3 | 13–14 | Controlul PCF pe `rcm_score` | Afișează și modifică scorul; valoarea se salvează; stare de încărcare/eroare; accesibil din tastatură; instalat prin soluție (nu doar `pcf push`) | |
| C4 | 15, 25 | Code app *Recruitment* | Listează candidați, actualizează status, execută acțiunea Dataverse; niciun secret în bundle; CSP configurat; telemetrie vizibilă în Application Insights/Monitor | |

#### Partea D — Automatizări și integrări (Săptămâna 4) · 15 min

| # | Zi | Demo | Criteriu de acceptanță | ✔ |
|---|---|---|---|---|
| D1 | 16 | Muți o aplicație în stage-ul de aprobare | Flow-ul pornește (trigger filtrat), trimite aprobarea, scrie decizia; o eroare provocată ajunge în Catch și e logată | |
| D2 | 17 | Arăți child flow-ul și conexiunea cu service principal | Parent apelează child-ul; conexiunea Dataverse nu e a unui user personal; retry policy configurat | |
| D3 | 18 | Apelezi Azure Function (HTTP) + arăți timer trigger | Funcția verifică candidatul și scrie în Dataverse cu Managed Identity; niciun secret în configurație | |
| D4 | 19 | Schimbi statusul unui candidat | Mesajul ajunge în Service Bus/webhook; consumatorul îl procesează; retrimiterea aceluiași mesaj nu produce duplicate (idempotență) | |
| D5 | 20 | Rulezi sync-job-ul de două ori + flow cu custom connector | Prima rulare creează/actualizează, a doua nu produce duplicate (Upsert pe `rcm_externalid`); connectorul funcționează în flow | |

#### Partea E — ALM și AI (Săptămâna 5) · 18 min

| # | Zi | Demo | Criteriu de acceptanță | ✔ |
|---|---|---|---|---|
| E1 | 21 | Arăți env vars, connection references, solution layers în TEST | Soluție managed în TEST; nicio customizare unmanaged peste ea; explici upgrade vs update vs patch | |
| E2 | 22 | Faci o modificare mică în DEV → rulezi pipeline-ul | Export → unpack → commit → build managed → solution checker → import în TEST cu deployment settings, fără pași manuali | |
| E3 | 23 | Agentul Copilot Studio în Teams/test pane | Răspunde la întrebări despre candidați doar cu datele permise userului; acțiunea de scriere cere confirmare | |
| E4 | 24 | Agentul Foundry + MCP server | Tool-ul read-only de căutare funcționează; explici autentificarea, autorizarea tool-urilor, Copilot Studio vs Foundry | |
| E5 | 25 | Investighezi o eroare provocată în code app | Găsești cauza cu Monitor / DevTools / Application Insights | |

**Scor demo:** ___ / 24 pași. **Criteriu de succes (planul original):** toate funcționalitățile esențiale demonstrate. Consideră esențiale: A1–A5, B1, B3, C1, C3, C4, D1, D4, D5, E1, E2, E3. Restul sunt "nice to have" pentru demo, dar necesare pentru înțelegere.

#### Partea F — Închiderea proiectului · în intervalul 5:00–5:30

```powershell
git add .
git commit -m "day30: final mock, demo checklist, skills checklist"
git tag week-6
git push --follow-tags
```

- Actualizează `README.md` al repository-ului (rădăcina `Learn/`) cu o secțiune *Demo* care trimite la acest script (opțional).
- Oprește/șterge resursele Azure care costă (Service Bus Premium, Function App pe plan dedicat), după ce exporți infrastructura ca Bicep.

---

## 4. Testare și verificare

- [ ] Remedierea celor 3 subiecte slabe încheiată (regula scrisă din memorie, verificată).
- [ ] Checklist *skills measured*: ≥ 90% bifat; restul pe lista de recitire.
- [ ] Mock #2: ___/45 = ___% (țintă ≥ 85% ⇒ ≥ 39 corecte).
- [ ] Tabelul comparativ mock #1 vs mock #2 completat; decizia de programare luată.
- [ ] Demo: toți pașii esențiali bifați; ceilalți notați cu cauza eșecului.
- [ ] Jurnalul de greșeli actualizat cu greșelile din mock #2.
- [ ] Commit + `git tag week-6`.
- [ ] Examen programat (sau data-țintă stabilită).

## 5. Capcane frecvente

1. **Să repeți mock #1 imediat ca "a doua simulare".** Îți amintești răspunsurile; scorul e fals. Folosește mock #2 și practice assessment-ul oficial.
2. **Demo fără date de test pregătite.** Pierzi timp creând înregistrări. Încarcă `data/sample/` înainte.
3. **Resurse Azure oprite / secrete expirate** (client secret-ul din Ziua 17 poate expira). Verifică înainte.
4. **Demo-ul de securitate cu contul de admin.** Adminul vede tot și ocolește column security.
5. **Pipeline-ul nerulat de o săptămână.** Acțiunile/extensiile se actualizează; rulează-l dimineața.
6. **Programarea examenului prea târziu.** Cunoștințele se erodează; ideal în 1–2 săptămâni după Ziua 30.
7. **Ignorarea pagini oficiale *Skills measured*.** Poate fi actualizată după redactarea acestui plan; verifică data ultimei actualizări și secțiunea de modificări.

## 6. Extensii opționale

- Înregistrează demo-ul (10–15 min) ca video de portofoliu; explică arhitectura pe o diagramă.
- Scrie un ADR (Architecture Decision Record) pentru 3 decizii majore din proiect (ex. Custom API vs flow, Service Bus vs webhook, code app vs canvas).
- Transformă `RecruitmentCRM` într-un template de proiect: pipeline, structură de foldere, scripturi `pac`.
- Adaugă teste end-to-end (Playwright / Power Apps Test Engine — verifică statusul) pentru aplicația model-driven și code app.
- Fă un "teach-back": explică unui coleg pipeline-ul Dataverse și modelul de securitate în 20 de minute.

### Pașii următori după examen

| Când | Ce |
|---|---|
| Înainte de examen (1–2 săptămâni) | 30–45 min/zi: jurnalul de greșeli + rândurile nebifate din checklist; refă un mock după minimum 3 zile; practice assessment oficial (dacă e disponibil) |
| Cu 2 zile înainte | System test OnVUE (dacă e online), verifici actul, citești doar sumarele (secțiunea 7) ale zilelor 26–30 |
| Ziua examenului | Logistica din Ziua 29 §1.5; fără învățat material nou |
| După promovare | Revendici badge-ul (Credly), actualizezi profilul; notezi data de expirare (certificările role-based se reînnoiesc anual, gratuit, prin evaluarea de reînnoire de pe Microsoft Learn) |
| Dacă nu promovezi | Raportul de scor arată performanța pe domenii → remediere țintită pe cele mai slabe; verifică politica de reluare (retake policy) pentru intervalul de așteptare |
| Pe termen mediu | Aprofundezi arhitectura (ex. certificarea de Solution Architect pentru Power Platform — verifică numele și statusul actual în catalogul Microsoft), Azure integration, ALM la scară (Managed Environments, pipelines, governance) |
| Continuu | Urmărești *release plans* Power Platform și blogul Power Platform pentru schimbări (code apps, agenți, MCP, low-code plug-ins) |

## 7. Sumar — ce trebuie reținut

- Ținta finală: **≥ 85% la ambele mock-uri**, niciun domeniu sub 75%, toate funcționalitățile esențiale demonstrate.
- Remedierea eficientă: jurnal de greșeli → regula scrisă din memorie → comparare → corectare.
- **LP1**: pipeline + context + Custom API + SDK + service protection + Azure Functions cu Managed Identity.
- **LP2**: `formContext`, `Xrm.WebApi`, modern commanding, PCF lifecycle și packaging, code apps fără secrete.
- **LP3**: flows solution-aware cu tratarea erorilor, child flows, service principals, Copilot Studio (orchestrare, knowledge, tools, autentificare, publish), Foundry, MCP.
- **LP4**: Web API, alternate keys + Upsert, change tracking, webhooks, Service Bus/Event Hub, consumatori idempotenți, custom connectors, virtual tables.
- **LP5**: tabelul de decizie, securitate (BU, roluri, teams, column, hierarchy), DLP, managed vs unmanaged, env vars + connection references, PAC CLI, CI/CD, Pipelines.
- Demo-ul cap-coadă dovedește înțelegerea: fiecare pas are un criteriu de acceptanță verificabil.
- Nu reface același mock imediat; folosește teste noi sau așteaptă minimum 3 zile.
- Programează examenul în 1–2 săptămâni după Ziua 30; în ultimele zile, doar recapitulare, nimic nou.
- Verifică pagina oficială *Skills measured* pentru actualizări, plus eligibilitatea pentru Microsoft Learn în examen.
- După promovare: badge, reînnoire anuală gratuită, proiectul ca portofoliu.
