# Ziua 26 — Arhitectură și securitate (recapitulare prin scenarii)

> Săptămâna 6 · ~5,5 h · Resurse: AB-400 study guide (secțiunea *Skills measured*), documentația Dataverse (*Event framework*, *Security concepts*), notițele tale din zilele 4, 6, 9, 16, 18, 19 · Test: [ziua-26-test.md](../teste/ziua-26-test.md)

---

## Obiectivele zilei

La finalul zilei poți:

1. Alege, **cu justificare în 2–3 propoziții**, mecanismul potrivit pentru o cerință: plugin sync/async, Custom API, cloud flow, client script, business rule, formula/calculated/rollup column, Azure Function, webhook / Azure Service Bus, low-code plug-in.
2. Rezolva corect **minimum 8 din 10 scenarii** de arhitectură (criteriul de succes din planul original).
3. Reconfigura **fără tutorial** modelul de securitate al proiectului (roluri, business units, teams, column security, hierarchy security) și demonstra rezultatul printr-o **matrice de verificare**.
4. Recunoaște "cuvintele-cheie" din enunțurile de examen care indică un anumit mecanism (ex. *"in the same transaction"*, *"without writing code"*, *"long-running"*, *"must not block the user"*).

## Prerechizite

- Environment-ul `RCM-DEV` funcțional, cu soluția `RecruitmentCRM` și toate componentele construite în zilele 1–25.
- Rolurile `RCM Recruiter`, `RCM Sales Manager`, `RCM Administrator` create în Ziua 4 (le vei reconfigura azi).
- Minimum **doi utilizatori de test** în tenant (pe lângă contul tău de admin). Dacă ai doar un tenant Developer, creează utilizatori în Entra ID și asignează-le o licență (Power Apps Developer Plan nu se poate asigna altora — folosește licențe trial *Power Apps Premium* sau rulează testele cu "Run as" mental + verificare prin `pac admin`/Advanced Find pe privilegii). Varianta minimă: un utilizator `recruiter1` și unul `manager1`.
- Folderul `exam-prep/scenarii/` (îl creezi azi dacă nu există).

## Agenda

| Interval | Durată | Activitate |
|---|---|---|
| 0:00–1:30 | 90 min | Recapitulare teorie: tabelul de decizie, pipeline, securitate (fișele de mai jos) |
| 1:30–1:45 | 15 min | Verificare environment (secțiunea 2) |
| 1:45–3:15 | 90 min | Laborator A: cele 10 scenarii (≈ 8 min/scenariu + verificare) |
| 3:15–4:15 | 60 min | Laborator B: reconfigurarea securității fără tutorial + matricea de verificare |
| 4:15–5:00 | 45 min | Test zilnic (15 întrebări) + analiza greșelilor |
| 5:00–5:30 | 30 min | Recapitulare, notițe în `exam-prep/scenarii/README.md`, commit |

---

## 1. Teorie / recapitulare (90 min)

### 1.1 Ce recitești (în ordinea asta)

| # | Subiect | Unde | Timp |
|---|---|---|---|
| 1 | Event execution pipeline (stages 10/20/40, sync vs async, tranzacție) | notițele din Ziua 6 + doc *Event execution pipeline* | 15 min |
| 2 | Custom API vs Custom Process Action (de ce Custom API) | Ziua 9 + doc *Compare Custom Process Action and Custom API* | 10 min |
| 3 | Security concepts: BU, roles, teams, sharing, hierarchy, column security | Ziua 4 + doc *Security concepts in Microsoft Dataverse* | 25 min |
| 4 | Azure integration: webhooks vs Service Bus vs Event Hub | Ziua 19 | 10 min |
| 5 | Formula columns, calculated, rollup; business rules scope | Ziua 2–3 | 10 min |
| 6 | Skills measured AB-400: bifează ce te sperie | study guide oficial | 20 min |

### 1.2 Tabelul mare de decizie

> Citește-l pe coloane, nu pe rânduri: la examen, enunțul îți dă de obicei **o constrângere dominantă** (tranzacție, fără cod, UI, durată, sistem extern). Găsește coloana, apoi elimină variantele.

| Mecanism | Rulează unde | Tranzacțional cu operația Dataverse? | Latență / sincron? | Durată maximă practică | Apeluri externe | Licențiere / cost | Cine îl poate întreține | Când îl alegi |
|---|---|---|---|---|---|---|---|---|
| **Plugin sync** (PreValidation 10 / PreOperation 20 / PostOperation 40) | Server, sandbox Dataverse | **Da** în 20 și 40 (PreValidation e în afara tranzacției principale doar dacă e primul nivel — verifică nuanța în doc) | Sincron, blochează utilizatorul | **2 minute** timeout sandbox | Da, doar HTTPS din sandbox, fără Managed Identity clasic (vezi *managed identity for plug-ins*, verifică statusul) | Inclus în Dataverse, fără cost per execuție | Developer C# (.NET Framework 4.6.2) | Validare/înlocuire valori indiferent de canal (UI, API, import), rollback la eroare |
| **Plugin async** (doar PostOperation) | Server, Async Service | **Nu** — rulează după commit | Asincron (secunde–minute) | 2 minute per execuție | Da | Inclus | Developer C# | Procesare post-commit care nu trebuie să blocheze, dar trebuie să fie server-side și fiabilă (retry automat al System Job) |
| **Custom API** (+ plugin opțional) | Server | **Da** (operația ta definește tranzacția; în PostOperation al mesajului propriu) | Sincron pentru apelant | 2 minute | Da | Inclus | Developer C# | **Operație de business reutilizabilă** cu contract tipizat (input/output), apelabilă din Web API, SDK, flow, JS, Copilot Studio; poate fi Function (GET) sau Action, privilegiu dedicat |
| **Power Automate cloud flow** (automated) | Cloud, Power Automate | **Nu** — întotdeauna după commit (asincron) | Secunde–minute | Până la **30 de zile** per run | Da, 1000+ conectori | Conector Dataverse = **premium** (licență Power Automate Premium / per-flow / sau drepturi din Power Apps/Dynamics în context) | Maker / developer | Orchestrare, aprobări umane, notificări, integrare SaaS fără cod, procese lungi |
| **Client script** (JS form/command) | Browser (model-driven) | Nu | Instant, în UI | — | Doar ce permite browserul (CORS) | Inclus | Developer JS/TS | UX: show/hide, notificări, validare imediată, dialog. **Nu e securitate** — poate fi ocolit prin API |
| **Business rule** | Form (client) + **server dacă scope = Entity (Table)** | Da, când rulează server-side | Instant | — | Nu | Inclus | Maker | Reguli simple (set value, required, show/hide, validare) fără cod; scope *Entity* = se aplică și la API/import |
| **Formula column** (Power Fx) | Server, calculat la **citire** | n/a (nu se stochează) | Instant la retrieve | — | Nu | Inclus | Maker | Valori derivate din același rând/relații N:1, mereu actuale; nu poți filtra/sorta pe toate funcțiile (verifică limitările) |
| **Calculated column** (clasic) | Server, la citire | n/a | Instant | — | Nu | Inclus | Maker | Echivalent vechi pentru formule; preferă formula columns pentru soluții noi |
| **Rollup column** | Server, **job asincron** periodic | Nu | Întârziere (ore) sau recalcul la cerere | — | Nu | Inclus | Maker | Agregări pe 1:N (sum/count/min/max); acceptă întârziere |
| **Azure Function** | Azure | Nu (apelată după commit, din plugin async/webhook/flow/Service Bus) | Variabil | Consumption: 5 min default / 10 max; Flex/Premium: mai mult (verifică planul) | Da, liber, Managed Identity, VNet | Cost Azure separat | Developer .NET 10 isolated | Calcul greu, librării care nu merg în sandbox, Managed Identity, VNet, procesare lungă, timer jobs |
| **Webhook** (service endpoint HTTP) | Dataverse trimite POST la URL-ul tău | Sync: da (eroarea anulează operația); async: nu | Sync blochează; async nu | Timeout ~60 s pentru apelul HTTP (verifică) | Este apelul extern | Inclus în Dataverse + costul receptorului | Developer | Notificare push către un endpoint HTTP propriu, fără plugin custom |
| **Azure Service Bus** (service endpoint) | Dataverse publică mesajul `RemoteExecutionContext` | Sync sau async (de obicei async) | Decuplat | Mesajul așteaptă în coadă | Consumatorul face ce vrea | Cost Service Bus | Developer | **Decuplare + garanție de livrare**, consumatori offline, load leveling, topics cu mai mulți abonați |
| **Low-code plug-in** (Power Fx, *instant* sau *automated*) | Server Dataverse | Automated: rulează în pipeline (verifică stage-ul) | Sincron | — | Prin conectori (verifică) | Inclus (preview) | Maker cu Power Fx | Logică server-side simplă fără C#. **Status: a fost preview, prin Dataverse Accelerator — verifică în documentație dacă a devenit GA sau a fost retras** înainte să-l alegi ca răspuns la examen |

### 1.3 Arbore de decizie rapid

```
Cerința trebuie să ruleze INDIFERENT de canal (UI, API, import, flow)?
├── NU → e doar UX pe formular? → client script / business rule (scope Form)
└── DA → trebuie să poată ANULA operația (rollback) sau să modifice datele ÎNAINTE de salvare?
        ├── DA → plugin sync (PreValidation pentru validări ieftine, PreOperation pentru modificarea Target)
        │        └── e o regulă simplă fără cod? → business rule scope Entity / formula column
        └── NU → e o operație NOUĂ, reutilizabilă, cu input/output? → Custom API
                 └── e reacție după commit?
                      ├── durată > 2 min / librării speciale / VNet / Managed Identity → Azure Function
                      │      (declanșată prin Service Bus sau webhook async)
                      ├── implică oameni (aprobări), SaaS, fără cod → cloud flow
                      ├── sistemul extern poate fi offline / vrei garanție + retry → Service Bus
                      └── simplă, server-side, C# → plugin async
```

### 1.4 Cuvinte-cheie din enunțuri → mecanism

| Formulare tipică (engleză) | Indică |
|---|---|
| "must be rolled back if…", "in the same transaction" | Plugin sync PreOperation/PostOperation |
| "before the record is saved", "modify the value being saved" | Plugin PreOperation (modifici `Target`) |
| "validate before the database transaction starts", "minimize cost of failed validation" | PreValidation |
| "reusable operation called from Power Apps, flows and external apps" | Custom API |
| "operation that returns data without side effects, called with GET" | Custom API cu `Is Function = true` |
| "minimize custom code", "citizen developers must maintain" | Business rule / flow / formula column |
| "approval by a manager", "send Teams adaptive card" | Cloud flow (Approvals connector) |
| "process takes 15 minutes" | Azure Function / flow (nu plugin: limita 2 min) |
| "external system is unavailable at times; messages must not be lost" | Azure Service Bus (queue/topic) |
| "multiple independent consumers" | Service Bus **topic** |
| "high-volume telemetry stream" | Event Hub |
| "no secrets stored", "credential rotation" | Managed Identity / service principal + Key Vault / environment variable de tip secret |
| "immediately when the user changes a field on the form" | Client script OnChange / business rule |
| "users must not see the salary column" | Column-level security (field security profile) |
| "managers must see records of their direct reports" | Hierarchy security (manager hierarchy) |
| "temporary access for a team working on a specific record" | Access team (template) |
| "Entra ID group membership controls access" | Group team (Microsoft Entra security group team) |

### 1.5 Fișa de securitate (densă)

| Concept | Ce reține pentru examen |
|---|---|
| **Business unit** | Graniță de securitate. Root BU = organizația. Fiecare user aparține unui singur BU. Rolurile sunt "copiate" în fiecare BU. Cu *modernized business units* poți asigna roluri din alt BU decât cel al userului (matrix). |
| **Security role** | Privilegii (Create, Read, Write, Delete, Append, Append To, Assign, Share) × **depth**: None, User, Business Unit, Parent:Child BUs, Organization. Rolurile sunt **cumulative** (union). |
| **Owner team** | Poate deține înregistrări, are roluri proprii, membrii moștenesc privilegiile echipei (setarea *Member's privilege inheritance*: Team privileges only vs Direct User/Basic access level and Team privileges). |
| **Access team** | Nu are roluri, nu deține înregistrări; dă acces per înregistrare prin *access team template* (subgrid pe form). Ideal pentru colaborare ad-hoc la volum mare. |
| **Microsoft Entra group team** | Owner sau access team legată de un grup Entra (security sau M365); membrii se sincronizează la login/acces. |
| **Sharing** | Grant access manual pe o înregistrare (Read/Write/…); costisitor la volum mare (tabela PrincipalObjectAccess). |
| **Hierarchy security** | *Manager hierarchy* (câmpul Manager din systemuser) sau *Position hierarchy* (tabela Position). Manager: acces Read/Write/Append/AppendTo la direct reports, **read-only** la nivelurile mai adânci; depth configurabil. Userul are nevoie de **minimum User-level** privilegiu pe tabelă. Se activează per tabelă. |
| **Column-level security** | Activezi *Column security* pe coloană → nimeni (în afara System Administrator) nu o vede până nu primește un **field security profile** cu Read/Create/Update. Se aplică și în API, Advanced Find, exporturi. |
| **App access** | Userul trebuie să aibă un rol asociat aplicației model-driven pentru a o vedea în listă. |
| **Application user** | Identitate pentru service principal / managed identity; primește roluri ca un user normal, nu consumă licență. |
| **Environment security group** | Grup Entra asociat environment-ului: doar membrii pot fi adăugați ca useri. |

### 1.6 Unde se aplică securitatea — "server-side or nothing"

- Client script, business rule cu scope *Form*, ascunderea unui câmp din form → **nu sunt securitate** (Web API le ocolește).
- Security roles, column security, hierarchy, plugin de validare, business rule cu scope *Entity* → **se aplică pe server**.
- Pluginurile rulează în contextul userului apelant (`InitiatingUserId`) sau al userului configurat în *Run in User's Context* pe step; `IOrganizationServiceFactory.CreateOrganizationService(null)` = SYSTEM (ocolește securitatea — folosește cu grijă).

---

## 2. Setări și instalări

Nu sunt instalări noi. Verifică starea environment-ului înainte de laborator:

- [ ] `pac auth list` arată profilul activ pe `RCM-DEV`; `pac org who` întoarce URL-ul corect.
- [ ] Soluția `RecruitmentCRM` se deschide în make.powerapps.com și conține tabelele `rcm_*`, rolurile `RCM *`, pluginurile și Custom API-ul `rcm_ApproveApplication`.
- [ ] Ai minimum 2 useri de test activi în environment (*Settings → Users*), cu licență.
- [ ] Hierarchy security: verifică dacă e deja activă (*Power Platform admin center → Environment → Settings → Users + permissions → Hierarchy security*). O vei reconfigura.
- [ ] Coloana `rcm_salarymax` pe `rcm_jobopening` există (o vei securiza la nivel de coloană).
- [ ] Creează local folderele `exam-prep/scenarii/` și un fișier `exam-prep/scenarii/README.md` în care notezi răspunsurile tale **înainte** de a deschide soluțiile.

---

## 3. Laborator pas cu pas (150 min)

### Laborator A — 10 scenarii de arhitectură (90 min)

**Regula de lucru:**

1. Citește scenariul. Scrie în `exam-prep/scenarii/scenariu-NN.md`: mecanismul ales, stage/mod (dacă e cazul), 2–3 propoziții de justificare, ce ai respins și de ce.
2. Abia apoi deschide răspunsul model (`<details>`). Notează scorul: 1 = mecanism + justificare corecte, 0,5 = mecanism corect dar justificare incompletă, 0 = greșit.
3. Țintă: **≥ 8/10**. Sub 8 → recitește coloana relevantă din tabelul 1.2 și refă scenariul mâine dimineață.

Șablon pentru fiecare fișier:

```markdown
# Scenariul NN
- Mecanism ales:
- Detalii (stage, mod, tip binding, trigger...):
- Justificare:
- Alternative respinse:
- Scor după comparare (0 / 0,5 / 1):
- Ce am învățat:
```

---

#### Scenariul 1 — Discount maxim

**Context:** Ofertele comerciale (`rcm_commercialoffer`) sunt create din aplicația model-driven, din importuri Excel și dintr-un sistem ERP prin Web API.
**Cerință:** Dacă `rcm_discountpercent` > 20, salvarea trebuie refuzată cu un mesaj clar, indiferent de canal. Nicio înregistrare invalidă nu trebuie să ajungă în baza de date.
**Tu decizi:** mecanism + stage.

<details>
<summary>Răspuns model</summary>

**Plugin sync** pe `Create` și `Update` al `rcm_commercialoffer`, stage **PreValidation (10)** sau **PreOperation (20)**, filtering attribute `rcm_discountpercent`, care aruncă `InvalidPluginExecutionException`.

- De ce: trebuie să ruleze pe server pentru *toate* canalele (UI, import, Web API). Excepția anulează operația.
- PreValidation e ideal pentru validări care nu depind de alte modificări din tranzacție (eșuează ieftin, înainte de tranzacție). PreOperation e acceptabil.
- Alternativă acceptabilă fără cod: **business rule cu scope Entity** (se execută și server-side) — corectă dacă enunțul cere "minimize code". La examen, dacă se menționează și mesaj de eroare personalizat + logică mai complexă, alege pluginul.
- Respinse: client script (nu acoperă importul/API), cloud flow (rulează după commit — înregistrarea invalidă deja există), async plugin (după commit).
</details>

---

#### Scenariul 2 — Aprobare cu manager uman

**Context:** Când o aplicație (`rcm_application`) trece în stage-ul *Offer*, Sales Managerul trebuie să aprobe. Aprobarea poate dura zile; managerul răspunde din Teams sau Outlook.
**Cerință:** Fără dezvoltare custom de UI; rezultatul aprobării se scrie în `rcm_approvalstatus`.
**Tu decizi:** mecanism.

<details>
<summary>Răspuns model</summary>

**Power Automate cloud flow** automated (trigger Dataverse *When a row is added, modified or deleted*, cu **filter rows / select columns** pe `rcm_stage`), acțiunea **Start and wait for an approval** (Approvals connector), apoi *Update a row*.

- De ce: aprobare umană, durată lungă (zile — un run poate dura până la 30 de zile), integrare nativă Teams/Outlook, fără cod.
- Flow-ul trebuie să fie **solution-aware** și să folosească **connection references**.
- Respinse: plugin (limită 2 minute, nu are UI de aprobare), Custom API (nu rezolvă așteptarea umană), Azure Function (ar trebui să construiești tu tot mecanismul de aprobare).
</details>

---

#### Scenariul 3 — Operație reutilizabilă de aprobare

**Context:** Logica de aprobare a unei aplicații (validează stadiul, setează statusul, creează un `rcm_approvalrequest`, actualizează candidatul) trebuie apelată dintr-un buton din model-driven app, dintr-o code app React, dintr-un cloud flow și dintr-un agent Copilot Studio.
**Cerință:** O singură implementare, contract stabil (input `ApplicationId`, output `ApprovalStatus`), totul atomic.
**Tu decizi:** mecanism + tip.

<details>
<summary>Răspuns model</summary>

**Custom API** `rcm_ApproveApplication` (unbound/Global sau bound la `rcm_application`), **Is Function = false** (are efecte secundare → Action, POST), cu un **plugin type** asociat care conține logica. Toate operațiile din plugin rulează în aceeași tranzacție.

- De ce: contract tipizat, apelabil din Web API, SDK, `Xrm.WebApi.online.execute`, conectorul Dataverse (*Perform an unbound/bound action*), Copilot Studio (tool) — o singură implementare.
- Opțional: *Execute Privilege Name* pentru a restricționa cine îl poate apela.
- Respinse: cloud flow (nu e atomic, latență, greu de apelat sincron din JS), Custom Process Action (legacy, workflow-based), Azure Function (nu e tranzacțională cu Dataverse, necesită autentificare separată).
</details>

---

#### Scenariul 4 — Vizibilitate dinamică pe formular

**Context:** Pe formularul `rcm_candidate`, secțiunea *Interview details* trebuie să apară doar când `rcm_status` = Interview; când recruiterul alege Rejected, trebuie afișată imediat o notificare la nivel de formular.
**Cerință:** Reacție instantanee, fără salvare.
**Tu decizi:** mecanism.

<details>
<summary>Răspuns model</summary>

**Client script** (TypeScript compilat în web resource) pe evenimentele **OnLoad** și **OnChange** ale `rcm_status`, folosind `formContext.ui.tabs.get(...).sections.get(...).setVisible()` și `formContext.ui.setFormNotification()`.

- Alternativă fără cod: **business rule** scope *Form* (show/hide se poate; notificare la nivel de formular nu — business rule poate afișa *error message* pe câmp). Dacă enunțul cere strict "fără cod" și doar show/hide → business rule.
- Respinse: plugin / flow (server-side, nu afectează UI-ul în timp real).
- Atenție: nu e securitate. Dacă datele de interviu sunt sensibile, ai nevoie și de column security.
</details>

---

#### Scenariul 5 — Verificare externă care durează 10 minute

**Context:** La crearea unui candidat, trebuie interogat un serviciu extern de background check. Serviciul răspunde în 3–10 minute, necesită autentificare cu certificat și se află într-o rețea accesibilă doar printr-un VNet Azure.
**Cerință:** Utilizatorul nu trebuie să aștepte. Rezultatul se scrie în `rcm_candidate`. Fără secrete în cod.
**Tu decizi:** arhitectura (ce declanșează, ce procesează).

<details>
<summary>Răspuns model</summary>

**Service endpoint Azure Service Bus** (queue) înregistrat pe `Create` `rcm_candidate`, step **asincron** → **Azure Function** (.NET 10 isolated, trigger Service Bus, VNet integration) care apelează serviciul extern (certificat din **Key Vault**, accesat cu **Managed Identity**), apoi scrie rezultatul în Dataverse cu `ServiceClient`/Web API autentificat cu Managed Identity (application user în Dataverse).

- De ce: depășește limita de 2 minute a pluginurilor; VNet + certificat + Managed Identity nu sunt disponibile simplu în sandbox; Service Bus garantează livrarea chiar dacă Function e oprită temporar (retry, dead-letter).
- Alternativă acceptabilă: webhook async → Function cu HTTP trigger (mai simplu, dar fără buffering durabil la consumator; Dataverse face retry la async).
- Alternativă low-code: cloud flow cu custom connector — dar VNet/certificat complică (on-premises data gateway / Virtual Network support pentru Power Platform — verifică). Nu e răspunsul optim când se cere fără secrete + VNet.
- Respinse: plugin sync/async (limită 2 min, fără VNet).
</details>

---

#### Scenariul 6 — Valoare derivată mereu actuală

**Context:** Pe `rcm_application` vrei o coloană *Days in pipeline* = diferența în zile între `createdon` și data curentă, plus un text *Candidate display* = numele candidatului (lookup) + ` – ` + titlul postului.
**Cerință:** Fără cod, mereu actualizată la afișare, fără job-uri programate.
**Tu decizi:** mecanism.

<details>
<summary>Răspuns model</summary>

**Formula column** (Power Fx), ex. `DateDiff(CreatedOn, UTCNow(), TimeUnit.Days)` și concatenare din lookup-uri N:1 (`'Candidate'.Name & " – " & 'Job Opening'.Title`).

- De ce: calculată la citire, mereu actuală, fără stocare și fără job.
- Atenție: funcțiile volatile (ex. `UTCNow()`) pot face coloana nefiltrabilă/nesortabilă în views — **verifică limitările formula columns** în documentație.
- Calculated column clasic funcționează similar, dar pentru soluții noi Microsoft recomandă formula columns.
- Respinse: rollup (agregări pe 1:N, asincron), plugin (cod inutil + valoare "înghețată" la salvare), flow programat (latență, cost).
</details>

---

#### Scenariul 7 — Mai mulți consumatori pentru schimbarea de status

**Context:** Când `rcm_status` al candidatului devine Approved, trei sisteme trebuie notificate independent: payroll (on-premises, conectat uneori), un data warehouse și un serviciu de notificări. Fiecare trebuie să poată procesa în ritmul lui; niciun mesaj nu trebuie pierdut.
**Tu decizi:** mecanism.

<details>
<summary>Răspuns model</summary>

**Azure Service Bus topic** cu **trei subscriptions**, înregistrat ca service endpoint (contract *Topic*) în Dataverse, cu step **async** pe `Update` `rcm_candidate`, filtering attribute `rcm_status` (filtrarea pe valoarea *Approved* o faci în consumator sau cu subscription rule/filter pe proprietăți — verifică ce proprietăți custom pune Dataverse în mesaj).

- De ce: decuplare, durabilitate, consumatori independenți (fiecare subscription are copia ei), dead-letter queue, consumatorul on-premises poate citi când e online.
- Consumatorii trebuie să fie **idempotenți** (livrare *at-least-once*, duplicate posibile — folosește `MessageId` / `CorrelationId` din context).
- Respinse: webhook (un singur endpoint, nu bufferizează pentru consumatorul offline), queue (un singur consumator logic), plugin care apelează trei API-uri (cuplare, eșec parțial).
</details>

---

#### Scenariul 8 — Calcul de scor complex la salvare

**Context:** `rcm_score` (0–100) se calculează din competențele candidatului (N:N `rcm_candidate_skill`), experiență și ponderi stocate într-o tabelă de configurare. Calculul durează < 200 ms. Valoarea trebuie să fie corectă imediat după salvare, chiar dacă salvarea vine din Web API.
**Tu decizi:** mecanism + stage.

<details>
<summary>Răspuns model</summary>

**Plugin sync PreOperation** pe `Create`/`Update` `rcm_candidate` (filtering attributes relevante), care calculează scorul și **îl setează direct în `Target`** (fără `Update` suplimentar → fără recursivitate, fără apel în plus). Pentru modificările N:N, plugin suplimentar pe mesajele **Associate/Disassociate** (relationship `rcm_candidate_skill`) care recalculează și face `Update` pe candidat (atenție la `Depth`).

- De ce: logică complexă (formula columns nu agregă N:N cu ponderi din altă tabelă), trebuie să fie disponibilă imediat (sync), server-side.
- PreOperation vs PostOperation: în PreOperation modifici `Target` gratuit; în PostOperation ar trebui un `Update` separat.
- Respinse: rollup (asincron, agregări simple), flow (asincron, valoarea nu e corectă imediat), client script (nu acoperă API).
</details>

---

#### Scenariul 9 — Notificare simplă către un endpoint HTTP

**Context:** Echipa de marketing are deja un API HTTPS (Azure App Service) care primește JSON. Vor să primească un POST de fiecare dată când se creează un `rcm_jobopening`. Nu vor să întrețină cod C# în Dataverse.
**Cerință:** Fără plugin custom; endpointul se autentifică printr-o cheie.
**Tu decizi:** mecanism.

<details>
<summary>Răspuns model</summary>

**Webhook** înregistrat cu Plugin Registration Tool (*Register New Web Hook*), autentificare **WebhookKey** (trimisă ca query string `code`) sau **HttpHeader**, step **async** pe `Create` `rcm_jobopening`. Payload-ul este `RemoteExecutionContext` serializat JSON.

- De ce: zero cod în Dataverse, push direct la URL. Async = nu blochează userul, Dataverse face retry.
- Alternativă: cloud flow cu acțiune HTTP (conector premium HTTP; mai multă flexibilitate în payload, dar cost/licență).
- Respinse: Service Bus (nu au infrastructura), plugin custom (cerința interzice).
</details>

---

#### Scenariul 10 — Sincronizare nocturnă a 200.000 de înregistrări

**Context:** Un sistem HR extern exportă zilnic 200.000 de candidați. Trebuie inserați sau actualizați în Dataverse fără duplicate. Jobul rulează noaptea.
**Cerință:** Robustețe la throttling, reexecutare sigură, fără intervenție umană.
**Tu decizi:** mecanism + tehnici.

<details>
<summary>Răspuns model</summary>

**Azure Function cu timer trigger** (sau Azure Data Factory / dataflow, dacă enunțul cere low-code) care folosește **Upsert** pe **alternate key** `rcm_externalid`, trimis în **batch-uri** (`ExecuteMultipleRequest` / `UpsertMultiple` sau Web API `$batch`), cu **paralelism controlat** (`RecommendedDegreesOfParallelism`), **retry cu respectarea `Retry-After`** la 429 / erorile de service protection, autentificare cu **Managed Identity** și application user.

- De ce: volum mare, durată lungă (nu în plugin), idempotent datorită Upsert + alternate key.
- Cloud flow: posibil, dar 200.000 de acțiuni → limite de Power Platform requests și durată mare; nu e optim.
- Respinse: plugin (2 min), client script (absurd), import manual (cerința: fără intervenție umană).
</details>

---

**Scor:** ___ / 10. Dacă < 8, notează în `exam-prep/greseli/` ce coloană din tabelul de decizie ai ratat.

### Laborator B — Reconfigurarea securității fără tutorial (60 min)

> Nu te uita în planul Zilei 4. Lucrează doar din cerințe. Dacă te blochezi > 10 minute, notează blocajul (e exact punctul slab pentru examen) și abia apoi verifică documentația.

#### B.1 Cerințe țintă

**Structura organizațională**

| Element | Configurare țintă |
|---|---|
| Business units | Root BU `rcm` (existent) → copii `RCM-Recruitment` și `RCM-Sales` |
| Useri | `recruiter1` în `RCM-Recruitment`; `manager1` în `RCM-Sales`; `recruiter1.Manager = manager1` |
| Owner team | `Recruitment Team` (owner team) în `RCM-Recruitment`, cu rolul `RCM Recruiter`; `recruiter1` membru |
| Access team template | `Application Collaborators` pe `rcm_application` (Read, Write, Append) |

**Roluri (privilegii × depth)**

| Tabelă | RCM Recruiter | RCM Sales Manager | RCM Administrator |
|---|---|---|---|
| `rcm_candidate` | Create/Read/Write: **BU**; Delete: None; Append/AppendTo: BU | Read: **Parent:Child BU**; Write: User | Toate: **Organization** |
| `rcm_application` | Create/Read/Write: **User**; Append/AppendTo: BU | Read/Write: Parent:Child BU | Organization |
| `rcm_jobopening` | Read: Organization | Create/Read/Write: Organization | Organization |
| `rcm_commercialoffer` | None | Create/Read/Write: **User** (vede restul prin hierarchy) | Organization |
| `rcm_approvalrequest` | Create/Read: User | Read/Write: Parent:Child BU | Organization |

Fiecare rol trebuie să includă și privilegiile minime pentru a deschide aplicația model-driven (verifică cu *Run app* — ce lipsește apare ca eroare de privilegiu).

**Column-level security**

| Coloană | Profil | Permisiuni |
|---|---|---|
| `rcm_jobopening.rcm_salarymax` | `RCM Salary Viewers` | `manager1`: Read + Update; `recruiter1`: fără profil |
| `rcm_candidate.rcm_phone` | `RCM Contact Data` | `Recruitment Team`: Read; Create/Update: Yes |

**Hierarchy security**

| Setare | Valoare |
|---|---|
| Model | Manager hierarchy |
| Depth | 2 |
| Tabele incluse | `rcm_commercialoffer`, `rcm_application` (exclude restul) |

#### B.2 Pași (doar titluri, fără instrucțiuni detaliate)

1. Creează/verifică BU-urile și mută userii.
2. Setează câmpul *Manager* pe `recruiter1`.
3. Ajustează cele trei roluri conform matricei; adaugă-le în soluție (rolurile sunt solution-aware).
4. Creează owner team, asignează rol, adaugă membru.
5. Activează *Enable access teams* pe `rcm_application`, creează template-ul, adaugă subgrid pe form.
6. Activează column security pe cele două coloane, creează profilurile, asignează membrii.
7. Configurează hierarchy security.
8. Publică și exportă soluția (unmanaged) pentru commit.

#### B.3 Matricea de verificare

Completează coloana *Rezultat* rulând fiecare test ca utilizatorul indicat (fereastră InPrivate). Notează ✅/❌ și cauza.

| # | Ca user | Acțiune | Rezultat așteptat | Rezultat |
|---|---|---|---|---|
| 1 | recruiter1 | Creează un candidat | Reușește; owner = recruiter1 | |
| 2 | recruiter1 | Vede candidații altui user din `RCM-Recruitment` | Da (Read BU) | |
| 3 | recruiter1 | Vede candidații creați de manager1 (`RCM-Sales`) | **Nu** | |
| 4 | recruiter1 | Șterge un candidat | **Eroare de privilegiu** | |
| 5 | recruiter1 | Deschide un job opening | Vede jobul, **nu** vede `rcm_salarymax` (câmp afișat ca blocat/gol) | |
| 6 | recruiter1 | Interoghează `rcm_salarymax` prin Web API (`$select=rcm_salarymax`) | Valoarea vine `null` / lipsă — securitate server-side | |
| 7 | manager1 | Vede candidații din `RCM-Recruitment` | Da (Parent:Child BU, fiind în... **atenție:** `RCM-Sales` nu e părinte pentru `RCM-Recruitment` → **Nu**, dacă nu ai pus managerul în root BU) | |
| 8 | manager1 | Vede ofertele comerciale ale lui recruiter1 (owner recruiter1) | Da, prin **hierarchy** (recruiter1 = direct report), Read/Write | |
| 9 | manager1 | Editează `rcm_salarymax` | Reușește (profil Read + Update) | |
| 10 | recruiter1 | Adăugat în access team-ul unei aplicații deținute de altcineva | Poate citi și edita acea aplicație | |
| 11 | recruiter1 | Vede `rcm_phone` | Da, prin profilul echipei `Recruitment Team` | |
| 12 | admin | Vede toate coloanele securizate | Da — System Administrator ocolește column security | |

> **Testul 7 este o capcană intenționată.** Notează rezultatul real și explică-l în `exam-prep/scenarii/securitate.md`: depth *Parent:Child BU* se calculează din BU-ul userului (sau al echipei/rolului în modernized BU), nu "în lateral". Ca managerul să vadă candidații recrutorilor, ai trei opțiuni: mută `manager1` în root BU, asignează-i rolul în contextul BU-ului `RCM-Recruitment` (modernized business units), sau folosește hierarchy security și pe `rcm_candidate`. Decide și justifică.

---

## 4. Testare și verificare

- [ ] Am scris răspunsurile la cele 10 scenarii în `exam-prep/scenarii/` **înainte** de a deschide soluțiile.
- [ ] Scor ≥ 8/10 (punctaj cu 0,5 pentru justificări incomplete).
- [ ] Pentru fiecare scenariu greșit am identificat criteriul ratat (tranzacție / durată / UI / licență / extern).
- [ ] Toate cele 12 rânduri din matricea de securitate au rezultat completat și explicat.
- [ ] Am explicat în scris capcana de la testul 7.
- [ ] Rolurile, profilurile de column security și echipele sunt în soluția `RecruitmentCRM` (verificat cu *Add existing*).
- [ ] Am exportat soluția și am făcut commit (`git commit -m "day26: security reconfig + scenarios"`).
- [ ] Am susținut [testul zilei](../teste/ziua-26-test.md) cu ≥ 80%.

## 5. Capcane frecvente

1. **Client script ca "validare".** La examen, dacă cerința spune "regardless of how the data is entered" sau "including imports and API", client scriptul e greșit.
2. **Cloud flow pentru rollback.** Flow-urile automated rulează după commit; nu pot anula operația. Pentru "prevent the save" → plugin sync / business rule Entity.
3. **Plugin pentru procese lungi.** Limita sandbox de 2 minute. Orice "takes several minutes" exclude pluginul.
4. **Async plugin ≠ tranzacțional.** Rulează după commit; o eroare nu anulează operația inițială.
5. **PostOperation + `Update` pe aceeași înregistrare** → apel suplimentar și risc de recursivitate. Preferă PreOperation și modifică `Target`.
6. **Column security nu se aplică System Administrator.** Nu folosi adminul pentru teste.
7. **Hierarchy security cere privilegiu minim.** Fără cel puțin User-level Read pe tabelă, ierarhia nu dă nimic.
8. **Rolurile se adună.** Nu poți "scădea" privilegii adăugând un rol restrictiv.
9. **Webhook vs Service Bus.** Webhook = un endpoint HTTP, fără buffering la consumator. Service Bus = durabilitate, mai mulți consumatori (topic), consumator offline.
10. **Low-code plug-ins.** Nu le da ca răspuns principal fără să verifici statusul curent (preview / GA / retras).
11. **Licențiere flow.** Conectorul Dataverse e premium; un flow automat folosit de mulți useri poate necesita licență per-flow / Process. Pluginurile nu au cost per execuție.

## 6. Extensii opționale

- Scrie încă 5 scenarii proprii din experiența ta .NET (ex. "cache distribuit", "fișiere mari în Azure Blob", "virtual tables pentru date externe") și rezolvă-le.
- Configurează **position hierarchy** în loc de manager hierarchy și compară rezultatele matricei.
- Creează un **Microsoft Entra group team** legat de un grup de securitate și verifică sincronizarea membrilor.
- Activează **modernized business units** (dacă nu e activ) și asignează lui `manager1` rolul `RCM Sales Manager` în contextul `RCM-Recruitment`; repetă testul 7.
- Rulează **Solution checker** pe soluție și clasifică avertismentele pe categorii (performanță, securitate, upgrade).

## 7. Sumar — ce trebuie reținut

- **Constrângerea dominantă decide**: tranzacție → plugin sync; UI instant → client script; om în buclă → flow; > 2 min / VNet / MI → Azure Function; decuplare + durabilitate → Service Bus.
- **PreValidation (10)** = validare ieftină în afara tranzacției principale; **PreOperation (20)** = modifici `Target`; **PostOperation (40)** = ai ID-ul, poți crea înregistrări legate; async doar în 40.
- **Custom API** = operație nouă reutilizabilă cu contract tipizat; `Is Function` = GET fără efecte secundare; Action = POST.
- **Cloud flow** rulează după commit, max 30 de zile per run, Dataverse = conector premium, folosește connection references + environment variables în soluție.
- **Business rule scope Entity** rulează și pe server; scope Form/All forms doar în UI.
- **Formula column** = Power Fx, calculată la citire; **rollup** = asincron, agregări 1:N.
- **Webhook**: un endpoint HTTP, auth HttpHeader/WebhookKey/HttpQueryString, payload `RemoteExecutionContext` JSON; sync blochează, async face retry.
- **Service Bus**: queue = un consumator logic, topic = mai mulți; consumatori idempotenți (at-least-once).
- **Securitatea reală e pe server**: roluri (privilegiu × depth), BU, teams, sharing, hierarchy, column security. Ascunderea în UI nu e securitate.
- Depth-uri: **User < BU < Parent:Child BU < Organization**; rolurile sunt cumulative.
- **Owner team** deține înregistrări și are roluri; **access team** dă acces per înregistrare, fără roluri; **Entra group team** sincronizează membrii dintr-un grup.
- **Hierarchy**: manager → Read/Write la direct reports, read-only mai jos; necesită User-level privilege; se activează per tabelă.
- **Column security**: activezi pe coloană + field security profile (Read/Create/Update); adminul ocolește.
- **Application user** = identitate pentru service principal / managed identity, cu roluri, fără licență.
