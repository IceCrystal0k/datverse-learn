# Ziua 16 — Power Automate avansat

> Săptămâna 4 · ~5,5 h · Traseu Microsoft Learn: *Build automation and agent integrations* (modulele despre cloud flows, Dataverse connector, expressions și error handling) + documentația Power Automate · Test: [ziua-16-test.md](../teste/ziua-16-test.md)

---

## Obiectivele zilei

La finalul zilei vei putea:

1. Crea un **cloud flow solution-aware** în soluția `RecruitmentCRM` și explica de ce contează (ALM, connection references, export managed).
2. Configura corect trigger-ul Dataverse **„When a row is added, modified or deleted”**: change type, table, scope, select columns, filter rows (OData), run as.
3. Scrie **trigger conditions** și expresii Workflow Definition Language (`triggerOutputs()`, `outputs()`, `body()`, `coalesce()`, `formatDateTime()`, `if()`, `workflow()`, `result()`).
4. Folosi conectorul **Approvals** („Start and wait for an approval”) și interpreta `outcome` și `responses`.
5. Implementa pattern-ul **Try / Catch / Finally** cu `Scope` + **Configure run after** și înregistra eșecurile într-o tabelă de log și/sau în Teams.
6. Explica **concurrency control**, **pagination**, **connection references** și implicațiile de **licențiere** (Dataverse = conector premium).

---

## Prerechizite

- Environment-ul `RCM-DEV` funcțional, soluția unmanaged `RecruitmentCRM` (publisher `recruitmentlab`, prefix `rcm`).
- Tabelele din Ziua 2: `rcm_candidate`, `rcm_application`, `rcm_approvalrequest`, cu choice-urile `rcm_status` și `rcm_approvalstatus`.
- Rolurile din Ziua 4 (`RCM Recruiter`, `RCM Sales Manager`, `RCM Administrator`).
- Un cont Microsoft 365 cu Teams și Outlook (pentru notificări de aprobare). Contul de developer din Ziua 1 este suficient dacă are licență M365; altfel, aprobările se pot vedea doar în Power Automate → *Approvals*.
- Ziua 3 (model-driven app) — vei testa flow-ul schimbând valori din aplicație.

> **Valorile choice folosite în laborator** (prefix opțiuni `10500`). Verifică în designer valorile reale; dacă diferă, ajustează expresiile.
>
> | Choice | Etichetă | Valoare |
> |---|---|---|
> | `rcm_status` (candidate) | New / Screening / Interview / Approved / Rejected | 105000000 / 105000001 / 105000002 / 105000003 / 105000004 |
> | `rcm_approvalstatus` (application) | Pending / Approved / Rejected | 105000000 / 105000001 / 105000002 |

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Tipuri de flow, trigger Dataverse, expresii, Approvals, error handling, concurrency, licențiere |
| Laborator | 150 min | Tabelă de log, flow „RCM - Application Approval” cu Try/Catch/Finally, notificare Teams |
| Testare + întrebări | 60 min | Scenarii aprobat / respins / eroare provocată + [testul zilei](../teste/ziua-16-test.md) |
| Recapitulare | 30 min | Sumarul de la final, notițe în `exam-prep/greseli/` |

---

## 1. Teorie (90 min)

### 1.1 Ce parcurgi în Microsoft Learn (≈45 min)

Din traseul *Build automation and agent integrations* și din documentația Power Automate, citește secțiunile despre:

- cloud flows în soluții (*solution-aware cloud flows*) și connection references;
- conectorul Microsoft Dataverse: trigger-ul *When a row is added, modified or deleted*, acțiunile *List rows*, *Get a row by ID*, *Add a new row*, *Update a row*, *Perform a bound/unbound action*;
- expresii (*Reference guide to workflow expression functions*);
- *Approvals* în Power Automate;
- error handling: *Configure run after*, Scope, `result()`.

### 1.2 Tipuri de flow — unde se încadrează ce construim azi

| Tip | Trigger | Exemplu |
|---|---|---|
| **Automated cloud flow** | Eveniment (Dataverse, Outlook, SharePoint…) | Azi: aplicație trecută în *Pending* → aprobare |
| **Instant cloud flow** | Manual (buton, Power Apps, Copilot Studio, child flow) | Ziua 17 (child flow) |
| **Scheduled cloud flow** | Recurrence | Raport zilnic |
| Desktop flow (RPA) | Pornit din cloud flow | Nu e în focusul AB-400 developer |
| Classic workflow Dataverse | Real-time / background | Legacy; Microsoft recomandă flows |

Pentru examen: **cloud flows rulează asincron, în afara tranzacției Dataverse**. Dacă ai nevoie de logică sincronă, în aceeași tranzacție, cu posibilitatea de a anula operația → **plugin** (Ziua 6), nu flow.

```
 Utilizator salvează rcm_application (rcm_approvalstatus = Pending)
        │
        ▼
 ┌────────────────────┐   tranzacție Dataverse (plugins sync aici)
 │ Dataverse pipeline │──────────────────────────────────────────┐
 └────────────────────┘                                          │ commit
        │ eveniment publicat (după commit)                       │
        ▼                                                        ▼
 ┌──────────────────────────────┐        ┌──────────────────────────────┐
 │ Power Automate (callback     │ ─────► │ Trigger: filter rows / select │
 │ registration a flow-ului)    │        │ columns / trigger conditions  │
 └──────────────────────────────┘        └──────────────┬───────────────┘
                                                        ▼
                                              Run nou (asincron, secunde)
```

### 1.3 Solution-aware cloud flows

- Un flow creat **din interiorul soluției** (*Solutions → RecruitmentCRM → New → Automation → Cloud flow*) devine componentă de soluție (stocat în tabela `workflow`, category = 5 *Modern Flow*).
- Doar flow-urile din soluții pot fi exportate ca managed, folosite cu **Power Platform Pipelines** / `pac solution` (Zilele 21–22), apelate ca **child flows** (Ziua 17) și folosesc **connection references** în loc de conexiuni hard-legate.
- **Connection reference** = componentă de soluție care indică *ce conector* folosește flow-ul; conexiunea concretă (contul) se leagă **per environment** la import. Un connection reference poate fi folosit de mai multe flow-uri (atenție: limită recomandată de flow-uri per connection reference — verifică documentația).
- Un flow creat în *My flows* poate fi adăugat ulterior în soluție (*Add existing → Automation → Cloud flow → Outside Dataverse*), dar conexiunile trebuie apoi convertite în connection references. **Mai simplu: creează direct în soluție.**
- Există o setare de environment care face ca flow-urile noi să fie create implicit în soluții (*Power Platform admin center → Environment → Settings → Features*, „Create new canvas apps and cloud flows in Dataverse solutions” — denumirea exactă poate diferi, verifică în documentație).

### 1.4 Trigger-ul Dataverse „When a row is added, modified or deleted”

| Parametru | Ce face | Recomandare |
|---|---|---|
| **Change type** | Added / Modified / Deleted și combinațiile (Added or Modified, Added or Modified or Deleted etc.) | Alege strict ce îți trebuie |
| **Table name** | Tabela (display name în UI, logical name în definiție) | `Applications` (`rcm_application`) |
| **Scope** | **User** (doar rândurile deținute de proprietarul flow-ului), **Business Unit**, **Parent: Child business unit**, **Organization** | `Organization` pentru procese de business |
| **Select columns** | Listă de coloane (logical names, separate prin virgulă). Pentru *Modified*, flow-ul pornește **doar** dacă se modifică una din ele | `rcm_approvalstatus` |
| **Filter rows** | Expresie OData evaluată pe rând (după modificare) | `rcm_approvalstatus eq 105000000` |
| **Delay until** | Amână rularea până la un moment dat | rar |
| **Run as** (advanced) | *Flow owner*, *Row owner*, *Modifying user* — identitatea pentru acțiunile Dataverse ulterioare | Ziua 17 discutăm identitatea |

**Select columns vs Filter rows vs Trigger conditions:**

```
Eveniment Update ──► [Select columns]  „s-a schimbat rcm_approvalstatus?”     (server-side, Dataverse)
                 ──► [Filter rows]     „rcm_approvalstatus eq 105000000?”      (server-side, Dataverse)
                 ──► [Trigger cond.]   expresie WDL pe payload                  (Power Automate, înainte de run)
                 ──► RUN (consumă din limitele de Power Platform requests)
```

- Select columns + Filter rows sunt evaluate de Dataverse → nu se creează run deloc.
- **Trigger conditions** (*Settings* pe trigger → *Trigger conditions*) sunt expresii care trebuie să întoarcă `true`; mai multe condiții = **AND**; pentru OR folosești `@or(...)` într-o singură condiție. Dacă rezultatul e false, run-ul nu apare în istoric (apare doar în *trigger history* ca „skipped”).
- Exemplu: `@not(equals(triggerOutputs()?['body/_modifiedby_value'], 'GUID-UTILIZATOR-INTEGRARE'))` — evită bucle când flow-ul își modifică singur rândul.

> **Bucle infinite:** un flow care face *Update a row* pe aceeași tabelă și pe aceeași coloană din *Select columns* se poate retrigger-a. Apărare: select columns precise, filter rows care nu mai e adevărat după update (de ex. trecem din `Pending` în `Approved`), trigger condition pe `modifiedby`.

### 1.5 Expresii esențiale

| Expresie | Rol |
|---|---|
| `triggerOutputs()?['body/rcm_applicationid']` | Coloană din rândul care a declanșat flow-ul |
| `triggerOutputs()?['body/_rcm_candidateid_value']` | GUID-ul unui lookup (format `_<lookup>_value`) |
| `triggerBody()?['rcm_name']` | Echivalent scurt pentru `triggerOutputs()?['body']?['rcm_name']` |
| `outputs('Get_candidate')?['body/rcm_email']` | Output-ul unei acțiuni (numele acțiunii cu `_` în loc de spații) |
| `body('Start_and_wait_for_an_approval')?['outcome']` | Body-ul unei acțiuni |
| `coalesce(x, y, 'implicit')` | Prima valoare non-null |
| `formatDateTime(utcNow(), 'yyyy-MM-dd HH:mm')` | Formatare dată (format .NET) |
| `convertTimeZone(utcNow(), 'UTC', 'GTB Standard Time', 'dd.MM.yyyy HH:mm')` | Conversie fus orar (ora României) |
| `if(equals(a, b), x, y)` | Condiție inline |
| `first(...)`, `last(...)`, `length(...)`, `empty(...)` | Lucru cu array-uri |
| `workflow()?['run']?['name']` | ID-ul run-ului curent (pentru log) |
| `result('Scope_Try')` | Array cu rezultatele acțiunilor de prim nivel din scope |
| `variables('varError')` | Citește o variabilă |

Operatorul `?` (safe navigation) întoarce `null` în loc de eroare dacă proprietatea lipsește — folosește-l mereu pe date din trigger/acțiuni.

### 1.6 Approvals

Acțiunea **Start and wait for an approval** (conectorul *Approvals*, standard) creează aprobarea, trimite notificări (e-mail actionable, Teams, centrul *Approvals*) și **pune flow-ul în așteptare** până la răspuns (maximum durata unui run: **30 de zile**; după aceea run-ul expiră — pentru aprobări mai lungi folosești *Create an approval* + *Wait for an approval* cu reluare/re-creare sau escaladare).

| Approval type | Comportament |
|---|---|
| **Approve/Reject – Everyone must approve** | Toți trebuie să aprobe; un singur Reject → outcome Reject |
| **Approve/Reject – First to respond** | Primul răspuns decide |
| **Custom Responses – Wait for all responses** | Opțiuni proprii, așteaptă pe toți |
| **Custom Responses – Wait for one response** | Opțiuni proprii, primul răspuns |
| *Sequential approval* | Se obține înlănțuind mai multe acțiuni de aprobare |

Output-uri importante: `outcome` (`Approve`/`Reject` sau răspunsul custom), `responses` (array: `approverEmail`, `approverName`, `comments`, `responseDate`), `completionDate`.

Datele aprobărilor se stochează în Dataverse (soluția *Approvals* se instalează automat la prima aprobare din environment — prima rulare poate dura câteva minute).

### 1.7 Error handling: Configure run after + Scope

Fiecare acțiune are *Configure run after* (în noul designer: *Settings → Run after*) cu bifele **is successful**, **has failed**, **is skipped**, **has timed out**.

```
┌──────────── Scope_Try ─────────────┐
│ Get candidate                      │
│ Add approval request               │
│ Start and wait for an approval     │
│ Condition → Update rows            │
└───────────────┬────────────────────┘
                │ run after: has failed, has timed out
┌───────────────▼────────────────────┐
│ Scope_Catch                        │
│  Filter array: result('Scope_Try') │
│  Add row in rcm_flowerrorlog       │
│  Post message in Teams             │
│  Terminate (Failed)                │──┐
└───────────────┬────────────────────┘  │
                │ run after: succeeded, failed, skipped, timed out
┌───────────────▼────────────────────┐  │
│ Scope_Finally (cleanup, metrici)   │◄─┘ (Terminate oprește run-ul —
└────────────────────────────────────┘     de aceea Finally se pune înainte)
```

Observații importante:

- Un scope are status **Failed** dacă cel puțin o acțiune din interior a eșuat (și nu a fost „tratată” de o acțiune ulterioară cu run after *has failed*).
- `result('Scope_Try')` întoarce doar acțiunile **de prim nivel** din scope (nu și pe cele din interiorul unui Condition imbricat — acolo apare doar Condition-ul cu statusul lui). Pentru detalii, poți aplica `result()` pe scope-uri interioare.
- **Terminate** cu status *Failed* face ca run-ul să apară ca eșuat în istoric (altfel, dacă Catch reușește, run-ul apare *Succeeded* și pierzi vizibilitatea în monitorizare).
- Terminate nu poate sta într-un loop; dacă ai nevoie de Finally care să ruleze mereu, ordinea este: Try → Catch (fără Terminate) → Finally → Terminate condiționat.

### 1.8 Concurrency, pagination, limite

- **Concurrency control pe trigger** (*Settings*): implicit, run-urile pornesc în paralel. Dacă activezi controlul, alegi *Degree of parallelism* (1–100; 1 = run-uri strict secvențiale, celelalte așteaptă în coadă). Util când run-urile actualizează același rând/contor. Activarea poate fi ireversibilă pe unele tipuri de trigger (trebuie recreat trigger-ul) — verifică în documentație.
- **Concurrency pe Apply to each**: implicit iterațiile rulează secvențial; poți permite până la 50 în paralel. Atenție: în paralel, *Set variable* în loop nu mai e sigur.
- **Pagination** (*Settings* pe *List rows*): implicit, *List rows* întoarce o singură pagină (maximum 5.000 de rânduri). Cu *Pagination* = On și *Threshold* (de ex. 20000) conectorul urmărește automat `@odata.nextLink`. Pragul maxim depinde de licență (până la 100.000 pentru planuri premium — verifică documentația pentru valorile actuale).
- Alternativ: *Row count* (`$top`), *Fetch Xml Query*, *Skip token* pentru paginare manuală.
- Limite: un run durează max 30 de zile; există limite de **Power Platform requests** per licență/24 h — flow-urile prea „vorbărețe” sunt throttled.

### 1.9 Licențiere (pe scurt, pentru examen)

- **Microsoft Dataverse** este conector **premium**. Un flow care îl folosește necesită licență Power Automate Premium (per user), Power Automate Process (per flow) sau drepturi „in context” dintr-o licență Power Apps/Dynamics 365 (flow-ul servește aplicația respectivă).
- **Approvals**, **Office 365 Outlook**, **Microsoft Teams** sunt conectori standard.
- În `RCM-DEV` (Power Apps Developer Plan) poți folosi conectori premium pentru dezvoltare, dar nu pentru producție.

---

## 2. Setări și instalări

Azi nu instalezi unelte locale noi; lucrezi în portal. Setările care contează:

### 2.1 Verifică environment-ul și Dataverse

1. Deschide **Power Platform admin center** (`admin.powerplatform.microsoft.com`) → *Manage → Environments* → `RCM-DEV`.
2. Verifică: *Type = Developer*, *Dataverse = Yes*, *State = Ready*.
3. *Settings → Product → Features*: dacă există opțiunea de a crea implicit cloud flows în soluții, activeaz-o (**De ce:** evită flow-uri „orfane” în *My flows*, care nu se exportă cu soluția).

**Verificare:** în `make.powerautomate.com`, selectorul de environment din dreapta sus arată `RCM-DEV`.

### 2.2 Activează Approvals (provisioning)

Nu există un buton dedicat: soluția *Microsoft Flow Approvals* se instalează automat la prima rulare a unei acțiuni de aprobare. **De ce contează:** prima rulare poate eșua sau dura câteva minute; dacă primești eroare de provisioning, reîncearcă după 5–10 minute. Utilizatorul trebuie să aibă rol cu drepturi asupra tabelelor de aprobare (*Approvals User* este atribuit automat; verifică în *Settings → Users + permissions → Security roles* dacă apare).

**Verificare:** după primul run, în *Solutions* apare *Flow Approvals* (managed).

### 2.3 Conexiuni necesare

Vei crea (sau vei fi întrebat de) conexiuni pentru:

| Conector | Tip | Folosit pentru |
|---|---|---|
| Microsoft Dataverse | Premium | Trigger + acțiuni pe rânduri |
| Approvals | Standard | Start and wait for an approval |
| Microsoft Teams | Standard | Notificare la eroare |
| Office 365 Users | Standard | Opțional: managerul candidatului/recruiterului |

În soluție vor apărea automat connection references cu nume de forma `rcm_sharedcommondataserviceforapps_xxxxx` (prefixul publisherului). **Recomandare:** redenumește display name-ul în ceva clar: `RCM Dataverse`, `RCM Approvals`, `RCM Teams`.

### 2.4 Tabela de log `rcm_flowerrorlog`

Tabelă nouă, adăugată azi (nu era în modelul inițial) — o vei refolosi în Zilele 17–20.

| Coloană | Schema name | Tip |
|---|---|---|
| Name (primary) | `rcm_name` | Text (200) |
| Flow name | `rcm_flowname` | Text (200) |
| Run ID | `rcm_runid` | Text (100) |
| Run URL | `rcm_runurl` | URL / Text (500) |
| Error message | `rcm_errormessage` | Multiple lines of text (10.000) |
| Failed action | `rcm_failedaction` | Text (200) |
| Record ID | `rcm_recordid` | Text (100) |
| Source | `rcm_source` | Choice: Power Automate (105000000), Azure Function (105000001), Service Bus (105000002), Sync job (105000003) |

Ownership: *Organization* (logurile nu au nevoie de securitate pe rând). Acordă rolului `RCM Administrator` drepturi Read la nivel Organization; contul care rulează flow-ul are nevoie de Create.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Creează tabela de log (15 min)

1. `make.powerapps.com` → `RCM-DEV` → *Solutions* → **RecruitmentCRM** → *New → Table → Table (advanced properties)*.
2. Display name `Flow error log`, plural `Flow error logs`, schema `rcm_flowerrorlog`, ownership *Organization*.
3. Adaugă coloanele din tabelul 2.4. Salvează.
4. Adaugă tabela în app-ul model-driven *Recruitment CRM* (zonă „Administrare”) cu o view *Active Flow error logs* sortată descrescător după *Created On*.
5. *Publish all customizations*.

### Pasul 2 — Creează flow-ul în soluție (10 min)

1. *Solutions → RecruitmentCRM → New → Automation → Cloud flow → Automated*.
2. Nume: **`RCM - Application Approval`**.
3. Trigger: caută „Dataverse” → **When a row is added, modified or deleted**.
4. Parametri:
   - *Change type*: **Added or Modified**
   - *Table name*: **Applications**
   - *Scope*: **Organization**
   - *Select columns*: `rcm_approvalstatus`
   - *Filter rows*: `rcm_approvalstatus eq 105000000`
5. *Settings* pe trigger → *Trigger conditions* → adaugă:

```text
@not(empty(triggerOutputs()?['body/_rcm_candidateid_value']))
```

**De ce:** nu are sens să cerem aprobare pentru o aplicație fără candidat; condiția e evaluată înainte de a crea un run.

6. Tot în *Settings* → *Concurrency control* → **On**, *Degree of parallelism* = **5** (protejează notificările și conexiunile de rafale).

### Pasul 3 — Variabile de inițializare (5 min)

Acțiunile *Initialize variable* trebuie să fie la nivel superior (nu în scope).

| Acțiune | Name | Type | Value |
|---|---|---|---|
| Initialize variable | `varApplicationId` | String | `triggerOutputs()?['body/rcm_applicationid']` |
| Initialize variable | `varCandidateId` | String | `triggerOutputs()?['body/_rcm_candidateid_value']` |
| Initialize variable | `varRunUrl` | String | expresia de mai jos |

```text
concat('https://make.powerautomate.com/environments/', workflow()?['tags']?['environmentName'], '/flows/', workflow()?['name'], '/runs/', workflow()?['run']?['name'])
```

### Pasul 4 — Scope_Try (40 min)

Adaugă *Scope*, redenumește-l **`Scope_Try`** (numele contează: expresiile îl referă exact așa). În interior:

**4.1 Get a row by ID** (Dataverse), redenumit `Get_candidate`:
- *Table name*: Candidates
- *Row ID*: `variables('varCandidateId')`
- *Select columns*: `rcm_name,rcm_email,rcm_score,rcm_status`

**4.2 Add a new row** (Dataverse), redenumit `Add_approval_request`:
- *Table name*: Approval Requests
- *Application (Applications)*: `rcm_applications(@{variables('varApplicationId')})`
- *Requested by*: `triggerOutputs()?['body/_modifiedby_value']` (dacă `rcm_requestedby` e lookup la User, valoarea este `systemusers(<guid>)`; dacă e text, folosește numele)
- *Name* (primary): `concat('Aprobare - ', outputs('Get_candidate')?['body/rcm_name'])`

> Formatul lookup în conectorul Dataverse: `<entitysetname>(<guid>)`, de ex. `rcm_applications(3f1c...)`. Entity set name-ul îl vezi în *Table properties → Advanced → Tools → Copy set name*.

**4.3 Start and wait for an approval** (Approvals):
- *Approval type*: **Approve/Reject - First to respond**
- *Title*: `concat('Candidat: ', outputs('Get_candidate')?['body/rcm_name'], ' (scor ', string(coalesce(outputs('Get_candidate')?['body/rcm_score'], 0)), ')')`
- *Assigned to*: adresa ta (sau a unui utilizator cu rol `RCM Sales Manager`)
- *Details* (Markdown acceptat):

```text
**Candidat:** @{outputs('Get_candidate')?['body/rcm_name']}
**E-mail:** @{coalesce(outputs('Get_candidate')?['body/rcm_email'], '—')}
**Cerere creată:** @{convertTimeZone(utcNow(), 'UTC', 'GTB Standard Time', 'dd.MM.yyyy HH:mm')}
```

- *Item link*: URL-ul formularului aplicației din model-driven app (opțional).

**4.4 Compose** `Compose_decision`:

```text
if(equals(body('Start_and_wait_for_an_approval')?['outcome'], 'Approve'), 105000001, 105000002)
```

**4.5 Compose** `Compose_comments`:

```text
coalesce(first(body('Start_and_wait_for_an_approval')?['responses'])?['comments'], 'Fără comentarii')
```

**4.6 Update a row** `Update_application`:
- *Table*: Applications, *Row ID*: `variables('varApplicationId')`
- *Approval status*: `outputs('Compose_decision')`

**4.7 Update a row** `Update_approval_request`:
- *Table*: Approval Requests, *Row ID*: `outputs('Add_approval_request')?['body/rcm_approvalrequestid']`
- *Decision*: `body('Start_and_wait_for_an_approval')?['outcome']` (dacă `rcm_decision` e choice, folosește un `if()` similar cu 4.4)
- *Comments*: `outputs('Compose_comments')`

**4.8 Update a row** `Update_candidate`:
- *Table*: Candidates, *Row ID*: `variables('varCandidateId')`
- *Status*: `if(equals(outputs('Compose_decision'), 105000001), 105000003, 105000004)`

> **De ce nu buclă?** Flow-ul scrie `rcm_approvalstatus` = Approved/Rejected, deci filtrul `eq 105000000` nu mai e adevărat → nu se retrigger-ează.

### Pasul 5 — Scope_Catch (25 min)

1. Adaugă *Scope* după `Scope_Try`, redenumit **`Scope_Catch`**.
2. *Settings → Run after*: debifează *is successful*, bifează **has failed** și **has timed out**.
3. În interior:

**5.1 Filter array** `Filter_failed_actions`:
- *From*: `result('Scope_Try')`
- Condiție (advanced mode):

```text
@or(equals(item()?['status'], 'Failed'), equals(item()?['status'], 'TimedOut'))
```

**5.2 Compose** `Compose_error`:

```text
coalesce(
  first(body('Filter_failed_actions'))?['error']?['message'],
  first(body('Filter_failed_actions'))?['outputs']?['body']?['error']?['message'],
  'Eroare necunoscută'
)
```

(Introdu expresia pe o singură linie în editor.)

**5.3 Add a new row** în `Flow error logs`:
- *Name*: `concat('RCM - Application Approval / ', formatDateTime(utcNow(), 'yyyy-MM-dd HH:mm:ss'))`
- *Flow name*: `workflow()?['tags']?['flowDisplayName']`
- *Run ID*: `workflow()?['run']?['name']`
- *Run URL*: `variables('varRunUrl')`
- *Error message*: `outputs('Compose_error')`
- *Failed action*: `coalesce(first(body('Filter_failed_actions'))?['name'], '?')`
- *Record ID*: `variables('varApplicationId')`
- *Source*: Power Automate

**5.4 Post message in a chat or channel** (Teams): *Post as* Flow bot, *Post in* Chat with Flow bot, *Recipient* adresa ta:

```text
⚠ Flow-ul RCM - Application Approval a eșuat pentru aplicația @{variables('varApplicationId')}.
Eroare: @{outputs('Compose_error')}
Run: @{variables('varRunUrl')}
```

Configurează *Run after* pentru acțiunea Teams ca să ruleze și dacă *Add a new row* a eșuat (*is successful* + *has failed*) — logarea nu trebuie să blocheze alerta.

### Pasul 6 — Scope_Finally și Terminate (10 min)

1. *Scope* `Scope_Finally`, *Run after* pe `Scope_Catch`: **is successful, has failed, is skipped, has timed out** (toate 4).
2. În interior, un *Compose* `Compose_summary`:

```text
concat('Run ', workflow()?['run']?['name'], ' terminat la ', formatDateTime(utcNow(), 'o'), '; Try = ', first(result('Scope_Try'))?['status'])
```

3. După `Scope_Finally`, adaugă **Condition**: `equals(actions('Scope_Try')?['status'], 'Succeeded')` → ramura *False*: **Terminate** cu *Status* = **Failed**, *Code* = `RCM_APPROVAL_FAILED`, *Message* = `outputs('Compose_error')`.

> `actions('Scope_Try')?['status']` întoarce statusul scope-ului (`Succeeded`, `Failed`, `Skipped`, `TimedOut`). `Compose_error` poate fi null dacă Catch a fost sărit — pe ramura False el există mereu.

### Pasul 7 — Retry pe acțiunile Dataverse (5 min)

Pe `Update_application`: *Settings → Retry policy* — lasă **Default** (exponential, 4 reîncercări) — detalii în Ziua 17. Notează că timeout-ul unei acțiuni (*Action timeout*, ISO 8601, ex. `PT2M`) poate fi setat tot aici.

### Pasul 8 — Salvează și testează (15 min)

1. *Save*. Flow checker (iconița stetoscop) nu trebuie să arate erori.
2. Testul 1 — **aprobare**: în model-driven app, creează o aplicație cu candidat și *Approval status = Pending*. În ≤1 minut primești aprobarea (e-mail/Teams/Approvals). Aprobă cu comentariu.
3. Testul 2 — **respingere**: altă aplicație, respinge.
4. Testul 3 — **eroare provocată**: în `Get_candidate` schimbă temporar *Row ID* în `concat(variables('varCandidateId'), 'x')` → GUID invalid. Rulează → `Scope_Catch` trebuie să creeze rând în `Flow error logs` și mesaj Teams, iar run-ul să apară **Failed** cu codul `RCM_APPROVAL_FAILED`. Revino la valoarea corectă.
5. Testul 4 — **trigger condition**: aplicație fără candidat cu status Pending → *nu* apare run în istoric (doar în trigger history).

### Pasul 9 — Exportă soluția în Git (10 min)

```powershell
cd C:\roweb\DynamicGit\Learn
pac auth select --name RCM-DEV
pac solution export --name RecruitmentCRM --path .\out\RecruitmentCRM.zip --overwrite
pac solution unpack --zipfile .\out\RecruitmentCRM.zip --folder .\src\solutions\RecruitmentCRM --packagetype Unmanaged --allowDelete true
git add src/solutions/RecruitmentCRM
git commit -m "Day 16: application approval flow with try/catch/finally and error log"
```

În folderul unpacked, flow-ul apare sub `Workflows/` ca JSON (`RCM-ApplicationApproval-<GUID>.json`) — deschide-l și identifică `connectionReferences` și `triggers`. (Dacă ai folosit `pac solution clone` în Ziua 1, poți folosi `pac solution sync` în loc de export + unpack.)

> Nu pune `out/` în Git — adaugă-l în `.gitignore`.

---

## 4. Testare și verificare

- [ ] Flow-ul `RCM - Application Approval` apare în soluția `RecruitmentCRM` (nu doar în *My flows*).
- [ ] În soluție există connection references pentru Dataverse, Approvals și Teams, cu display name clar.
- [ ] Modificarea altor coloane ale aplicației (de ex. `rcm_stage`) **nu** declanșează run.
- [ ] Aplicația fără candidat nu declanșează run (trigger condition).
- [ ] Aprobarea setează `rcm_approvalstatus = Approved` și `rcm_status = Approved` pe candidat; respingerea setează Rejected.
- [ ] `rcm_approvalrequest` conține decizia și comentariile.
- [ ] Eroarea provocată creează rând în `rcm_flowerrorlog` cu Run URL funcțional și mesaj Teams.
- [ ] Run-ul cu eroare apare **Failed** în istoric (Terminate), nu Succeeded.
- [ ] Flow-ul nu intră în buclă după update.
- [ ] Soluția exportată și commit-uită.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză probabilă | Rezolvare |
|---|---|---|
| Flow-ul nu pornește deloc | *Filter rows* cu nume de coloană greșit (display în loc de logical) sau valoare choice greșită | Folosește logical name și valoarea numerică; testează filtrul în Web API: `GET .../rcm_applications?$filter=rcm_approvalstatus eq 105000000` |
| Pornește la orice modificare | *Select columns* gol | Completează `rcm_approvalstatus` |
| Bucla infinită | Update pe aceeași coloană care trece din nou filtrul | Filtru care devine fals, trigger condition pe `_modifiedby_value` |
| `InvalidTemplate. Unable to process template language expressions` | Proprietate lipsă fără `?` sau nume de acțiune greșit | Folosește `?['...']`; numele acțiunii cu `_` |
| Lookup „Resource not found for the segment” | Entity set name greșit în `rcm_applications(<guid>)` | Copiază set name-ul din proprietățile tabelei |
| Catch nu rulează | Run after rămas pe *is successful* | Bifează *has failed* + *has timed out* |
| Run marcat Succeeded deși a eșuat ceva | Catch a tratat eroarea, lipsește Terminate | Adaugă Terminate Failed |
| Aprobarea nu ajunge | Approvals încă se provizionează / utilizator fără licență M365 | Așteaptă, verifică centrul *Approvals* din Power Automate |
| Flow oprit automat | Conexiune expirată, sau flow fără rulări reușite 90 de zile (pentru anumite licențe) | Repară conexiunea, verifică notificările de suspendare |
| `result()` nu arată acțiunea care a eșuat | Acțiunea era în interiorul unui Condition | Folosește un scope interior sau inspectează Condition-ul |

---

## 6. Extensii opționale

1. **Escaladare la timeout**: folosește *Create an approval* + *Wait for an approval* într-un *Scope* cu *Action timeout* `P3D` pe Wait; pe *has timed out* reasignează către alt aprobator.
2. **Aprobare secvențială**: recruiter → sales manager (două acțiuni de aprobare consecutive; a doua doar dacă prima e Approve).
3. **Adaptive Card în Teams** (*Post adaptive card and wait for a response*) în locul Approvals — compară avantajele (auditul Approvals vs flexibilitatea cardului).
4. **Environment variable** `rcm_ApproverEmail` (Ziua 21) în locul adresei hardcodate.
5. **Fetch Xml Query** în *List rows* pentru a număra aplicațiile pending ale unui candidat cu `aggregate="true"`.

---

## 7. Sumar — ce trebuie reținut

- Creează cloud flows **în soluție**: doar așa ai connection references, export managed, child flows și ALM.
- Trigger Dataverse: **Change type + Table + Scope** (User / BU / Parent: Child BU / Organization) + **Select columns** (pornește doar dacă se modifică acele coloane) + **Filter rows** (OData, evaluat server-side).
- **Trigger conditions** = expresii WDL evaluate în Power Automate înainte de run; mai multe condiții = AND; nu creează run dacă sunt false.
- Lookup-urile apar în trigger ca `_<lookup>_value`; în acțiuni se setează ca `<entityset>(<guid>)`.
- Expresii-cheie: `triggerOutputs()?['body/col']`, `outputs('Actiune')?['body/col']`, `body()`, `coalesce()`, `formatDateTime()`, `convertTimeZone()`, `if()`, `workflow()`, `result()`, `actions()`.
- **Start and wait for an approval**: tipurile *Everyone must approve*, *First to respond*, *Custom responses (all / one)*; rezultatul în `outcome`, comentariile în `responses`.
- Un run poate dura maximum **30 de zile** — aprobările mai lungi necesită alt design.
- **Try/Catch/Finally**: Scope + *Configure run after* (succeeded / failed / skipped / timed out); `result('Scope_Try')` + *Filter array* pentru acțiunile eșuate.
- Pune **Terminate (Failed)** după tratarea erorii, altfel run-ul apare Succeeded.
- **Concurrency control** pe trigger (1–100) pentru serializare; pe *Apply to each* până la 50 — atenție la variabile.
- **Pagination** pe *List rows* urmărește `@odata.nextLink` până la un prag; fără ea primești doar prima pagină.
- Flow-urile sunt **asincrone și în afara tranzacției** → pentru validare/rollback sincron folosește plugin.
- Dataverse este **conector premium** → licență Premium/Process/in-context; Approvals, Teams, Outlook sunt standard.
- Previne buclele: select columns precise, filtru care devine fals, trigger condition pe `modifiedby`.
