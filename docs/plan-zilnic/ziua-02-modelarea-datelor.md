# Ziua 02 — Modelarea datelor în Dataverse

> Săptămâna 1 · ~5,5 h · Traseu Microsoft Learn: *Dataverse: tables, columns, relationships, choices, alternate keys* (module din *Get started with Microsoft Power Platform development* și documentația *Tables / Columns / Relationships in Dataverse*) · Test: [ziua-02-test.md](../teste/ziua-02-test.md)

---

## Obiectivele zilei

1. Alegi corect tipul de tabelă: **standard, custom, activity, virtual, elastic**, și explici de ce.
2. Alegi corect **ownership-ul** (user/team vs organization) și știi că **nu se mai poate schimba** după creare.
3. Cunoști tipurile de coloane, inclusiv **choice vs choices**, **local vs global choice**, **currency**, **date behavior**, **lookup/customer**, **autonumber**, **file/image**.
4. Știi când folosești coloane **calculated**, **rollup** și **formula (Power Fx)**.
5. Modelezi relațiile **1:N / N:1 / N:N** (N:N nativ vs intersect manual) și configurezi **comportamentul relațiilor** (parental, referential, restrict delete, cascade custom).
6. Creezi **alternate keys** pe `rcm_email` și `rcm_externalid` și înțelegi rolul lor pentru Upsert (Ziua 20).
7. Creezi toate tabelele din modelul de date din README, imporți date de test și le interoghezi cu Advanced Find și FetchXML.

---

## Prerechizite (ce trebuie să existe din zilele anterioare)

- `RCM-DEV` funcțional, profil PAC `rcm-dev` activ (`pac org who`).
- Publisher `Recruitment Lab` (prefix `rcm`, option prefix `10500`) și soluția `RecruitmentCRM` setată ca **preferred solution**.
- Repository Git în `c:\roweb\DynamicGit\Learn`, cu `src/solutions/RecruitmentCRM` clonat (Ziua 1).

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Tipuri de tabele, ownership, coloane, choices, calculated/rollup/formula, relații și comportamente, alternate keys |
| Laborator | 150 min | Crearea celor 6 tabele custom, relații, chei, coloane derivate, import date, interogări |
| Testare + întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-02-test.md) |
| Recapitulare | 30 min | Sumar + `pac solution sync` + commit |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

- Documentația Dataverse: *Tables overview*, *Types of tables* (standard, activity, virtual, elastic), *Table ownership*.
- *Columns overview*, *Types of columns*, *Choices (option sets)*, *Calculated and rollup columns*, *Formula columns*.
- *Table relationships overview*, *Configure table relationship cascading behavior*, *Create many-to-many relationships*.
- *Define alternate keys to reference rows*.
- *Use FetchXML to query data* (secțiunile de bază: select, filter, order, link-entity).

### 1.2 Tipuri de tabele

| Tip | Ce este | Când îl alegi | Restricții de reținut |
|---|---|---|---|
| **Standard** | Livrate de platformă/aplicații (`account`, `contact`, `systemuser`) | Când conceptul există deja (client = `account`) | Le poți extinde, nu le poți șterge |
| **Custom** | Create de tine (`rcm_candidate`) | Concepte specifice business-ului | Prefixul publisher-ului e permanent |
| **Activity** | Tabele custom/standard bazate pe `activitypointer` (email, task, appointment) | Lucruri cu dată, durată, participanți, „regarding”, care apar în timeline | Ownership **mereu user/team**; tipul se alege la creare |
| **Virtual** | Datele rămân în sursa externă (SQL, SharePoint, OData v4, provider custom) | Vrei să vezi date externe în Dataverse fără sincronizare | **Organization-owned**; fără offline, audit, field security, queues etc. (verifică lista completă) |
| **Elastic** | Stocare pe Azure Cosmos DB, scalare orizontală | Volume foarte mari, throughput mare (log-uri, telemetrie, IoT), date cu TTL, schemă flexibilă (coloane JSON) | Fără relații N:N, fără business rules și unele tipuri de coloane; tranzacții limitate — verifică lista curentă de limitări |

> Tipul de tabelă (standard/activity/elastic) se alege **la creare** și nu se mai schimbă.

### 1.3 Ownership

```
User or team owned                      Organization owned
───────────────────────────────         ──────────────────────────────
- coloane ownerid, owningbusinessunit,  - fără owner; aparține organizației
  owninguser, owningteam
- privilegii pe niveluri:               - privilegii doar: None sau Organization
  User / BU / Parent:Child BU / Org
- Assign, Share posibile                - fără Assign/Share
- ex: rcm_candidate, rcm_application    - ex: rcm_skill (date de referință)
```

**Alegerea este ireversibilă.** Dacă greșești, recreezi tabela și migrezi datele. Regula: dacă ai vreodată nevoie ca „recruiter-ul să vadă doar ce e al lui/al echipei”, tabela trebuie să fie **user/team owned**.

### 1.4 Tipuri de coloane (cele care apar la examen)

| Tip (maker portal) | Tip tehnic | Observații |
|---|---|---|
| Single line of text (formate: Text, Email, Phone, URL, Ticker...) | String | Formatul afectează UI (link mailto/tel), nu validarea strictă |
| Multiple lines of text | Memo | Lungime mare (până la 1.048.576 caractere) |
| Whole number | Integer | Min/max configurabile (ex. 0–100 pentru `rcm_score`) |
| Decimal / Float | Decimal / Double | Decimal = precizie exactă (bani, procente); Float = aproximativ |
| Currency | Money | Adaugă automat `transactioncurrencyid` și `exchangerate` pe tabelă și o coloană `<nume>_base` în moneda de bază |
| Date only / Date and time | DateTime | **Behavior:** User local, Date only, Time zone independent. Trecerea din User local în celelalte este permisă o singură dată și e ireversibilă |
| Choice | Picklist | O singură valoare; poate folosi un **global choice** |
| Choices | MultiSelectPicklist | Mai multe valori; limitări (ex. în calculated/rollup, unele filtre) |
| Yes/No | Boolean | Două opțiuni |
| Lookup | Lookup | Creează automat o relație N:1 |
| Customer | Customer | Lookup polimorf: `account` **sau** `contact` |
| Autonumber | String cu format | ex. `APP-{SEQNUM:6}`; generat de server |
| File / Image | File / Image | Stocate în blob storage, nu în baza relațională; dimensiune maximă configurabilă |
| Formula | Power Fx | Calculat la citire |

**Choice local vs global:**
- **Local** — definit doar pentru acea coloană (ex. `rcm_candidate.rcm_status`).
- **Global** — definit o dată și refolosit în mai multe coloane/tabele (ex. `rcm_approvalstatus` folosit de `rcm_application.rcm_approvalstatus` și de `rcm_approvalrequest.rcm_decision`). Când adaugi o valoare în global choice, ea apare peste tot. **Folosește global choice când același set de valori are același înțeles în mai multe locuri.**

### 1.5 Calculated vs Rollup vs Formula

| | Calculated | Rollup | Formula (Power Fx) |
|---|---|---|---|
| Când se calculează | La citire (sincron) | **Asincron**, prin system jobs (job inițial programat la ~12 h după creare, apoi incremental, implicit orar — verifică) + buton *Recalculate* / mesajul `CalculateRollupField` | La citire (sincron) |
| Ce poate folosi | Coloane din aceeași tabelă și din tabele părinte (N:1) | Agregări (COUNT, SUM, MIN, MAX, AVG) peste înregistrări **copil (1:N)** sau ierarhie | Expresii Power Fx; coloane din tabelă și din tabele părinte |
| Stocare | Nu se stochează | **Se stochează** (+ coloane `_date`, `_state`) | Nu se stochează |
| Utilizare tipică | Net = Amount × (1 − Discount/100) | Nr. de aplicații pe un post | Etichetă „High/Medium/Low” din scor |
| Recomandare | Moștenire; pentru coloane noi preferă formula | Când ai nevoie de agregare și accepți întârzierea | Recomandat pentru coloane derivate noi |

> **Capcană de examen:** o valoare rollup **nu** este actualizată în timp real. Dacă scenariul cere „imediat după salvarea înregistrării copil”, soluția este un plugin sau un flow, nu un rollup. Limite: număr maxim de rollup-uri pe tabelă și pe organizație (în prezent 10 / 100 — verifică).

### 1.6 Relații

```
account 1 ───< N rcm_jobopening              (N:1 din perspectiva jobopening: lookup rcm_accountid)
rcm_candidate 1 ───< N rcm_application >─── N 1 rcm_jobopening
rcm_application 1 ───< N rcm_approvalrequest
rcm_candidate N >───< N rcm_skill            (N:N nativ: rcm_candidate_skill)
account 1 ───< N rcm_commercialoffer
```

- **1:N și N:1** sunt aceeași relație văzută din cele două capete. Coloana lookup stă pe partea **N** (referencing).
- **N:N nativ** — Dataverse creează o **intersect table ascunsă** (`rcm_candidate_skill`) care conține **doar cele două chei**. Nu poți adăuga coloane, nu poți crea formulare pe ea. Asociezi cu `Associate/Disassociate`.
- **N:N manual** — o tabelă custom cu două lookup-uri (două relații N:1). Folosești varianta asta când relația are **atribute proprii**. Exemplu: `rcm_application` este de fapt un intersect manual între candidat și post, cu atribute (`rcm_stage`, `rcm_approvalstatus`). De aceea **nu** modelăm Candidate–Job Opening ca N:N nativ.

### 1.7 Comportamentul relațiilor (cascading)

Acțiunile care se pot propaga de la părinte la copii: **Assign, Share, Unshare, Reparent, Delete, Merge** (și opțiunea *Rollup view*).

| Tip de comportament | Ce înseamnă |
|---|---|
| **Parental** | Toate acțiunile se propagă (Cascade All). Ștergerea părintelui șterge copiii; assign/share pe părinte se propagă la copii |
| **Referential, Remove Link** | Nimic nu se propagă; la ștergerea părintelui lookup-ul din copii devine gol |
| **Referential, Restrict Delete** | Nimic nu se propagă; **nu poți șterge părintele** cât timp există copii |
| **Custom** | Alegi per acțiune: Cascade All, Cascade Active, Cascade User-Owned, Cascade None, Remove Link, Restrict |

Reguli de reținut:
- O tabelă poate fi copil într-o singură relație de tip parental (verifică formularea exactă în documentație). De aceea `rcm_application` are parental cu `rcm_candidate`, dar referential cu `rcm_jobopening`.
- Pentru relațiile cu tabele **organization-owned** ca părinte, opțiunile de cascade pentru Assign/Share nu au sens.
- Cascade pe volume mari rulează asincron (de exemplu un assign care afectează multe înregistrări).

### 1.8 Alternate keys

- O cheie alternativă = una sau mai multe coloane care identifică **unic** o înregistrare, în afară de GUID.
- Tipuri de coloane permise: Single line of text, Whole number, Decimal, Date and time, Lookup, Choice (verifică lista completă).
- La creare, Dataverse construiește un **index unic** printr-un system job. Statusul cheii trece prin *Pending → In progress → Active* (sau *Failed* dacă datele existente au duplicate).
- Utilizări: referințe din Web API `rcm_candidates(rcm_email='ana@contoso.com')`, **Upsert** fără să cunoști GUID-ul (Ziua 20), `@odata.bind` pe chei alternative, prevenirea duplicatelor la nivel de bază de date.
- Diferență față de **duplicate detection rules**: regulile de detectare a duplicatelor doar avertizează în UI și pot fi ocolite; cheia alternativă este constrângere de unicitate impusă de server.

### 1.9 Interogare: Advanced Find și FetchXML

**FetchXML** este limbajul de interogare XML al Dataverse. Îl folosești în views, rapoarte, SDK (`FetchExpression`), Web API (`?fetchXml=`) și în Power Automate.

```xml
<fetch top="50">
  <entity name="rcm_application">
    <attribute name="rcm_name" />
    <attribute name="rcm_stage" />
    <filter type="and">
      <condition attribute="rcm_approvalstatus" operator="eq" value="105000000" />
    </filter>
    <order attribute="createdon" descending="true" />
    <link-entity name="rcm_candidate" from="rcm_candidateid" to="rcm_candidateid" alias="cand" link-type="inner">
      <attribute name="rcm_name" />
      <attribute name="rcm_score" />
    </link-entity>
  </entity>
</fetch>
```

În `link-entity`: `from` = coloana din tabela legată (cheia primară a candidatului), `to` = coloana din tabela de bază (lookup-ul `rcm_candidateid` de pe aplicație). Aici ambele se numesc `rcm_candidateid`, ceea ce derutează la început.

---

## 2. Setări și instalări

**Nu există instalări noi azi.** Setările de environment care contează:

| Setare | Unde | De ce |
|---|---|---|
| **Preferred solution** = `Recruitment CRM` | maker portal → Solutions | Toate tabelele noi primesc prefixul `rcm` |
| **Modern advanced find** | PPAC → `RCM-DEV` → Settings → Product → Features (de regulă activ implicit) | Experiența modernă de Advanced Find, cu *Edit filters* și *Download FetchXML* |
| **Dataverse search** | Același ecran Features | Căutare globală relevantă pe tabelele indexate; coloanele căutabile se configurează în *Quick Find view* |
| **Auditing** (opțional azi) | PPAC → Settings → Audit and logs → Audit settings + per tabelă *Audit changes to its data* | Vezi istoricul modificărilor pe candidat |
| **Blocked file extensions** | PPAC → Settings → Product → Privacy + Security | Contează pentru coloanele File (ex. CV-uri `.pdf`) |

Unealtă opțională: **XrmToolBox** cu pluginul *FetchXML Builder* (doar Windows) pentru a construi și testa FetchXML vizual.

---

## 3. Laborator pas cu pas (150 min)

> Lucrezi **în soluția `Recruitment CRM`** (maker portal → Solutions → Recruitment CRM → *New → Table*). Pentru fiecare coloană, deschide **Advanced options** și verifică schema name-ul: trebuie să fie exact cel din README. Schema name-ul nu se mai poate schimba după salvare.

### Pasul 1 — Global choice `rcm_approvalstatus` (5 min)

*New → More → Choice*:

| Câmp | Valoare |
|---|---|
| Display name | Approval Status |
| Name | `rcm_approvalstatus` |
| Opțiuni | Pending (`105000000`), Approved (`105000001`), Rejected (`105000002`) |

> Dacă ai creat ieri choice-ul de test `rcm_recruitmentpriority`, îl poți păstra sau șterge. Un choice nefolosit nu deranjează.

### Pasul 2 — Tabela `rcm_skill` (organization-owned) (10 min)

*New → Table → Table (advanced properties)*:

| Câmp | Valoare |
|---|---|
| Display name / Plural | Skill / Skills |
| Schema name | `rcm_skill` |
| **Record ownership** (Advanced options) | **Organization** |
| Primary column | Display name `Name`, schema name `rcm_name` |

**De ce organization-owned:** competențele (C#, React, SQL) sunt date de referință comune. Nu au proprietar și nu e nevoie de sharing.

### Pasul 3 — Tabela `rcm_candidate` (20 min)

| Câmp | Valoare |
|---|---|
| Display name / Plural | Candidate / Candidates |
| Schema name | `rcm_candidate` |
| Record ownership | **User or team** |
| Primary column | `Name` → `rcm_name` (Single line of text, Required) |
| Enable attachments (notes) | Da — pentru CV-uri ca note (opțional) |
| Track changes | Da — necesar pentru change tracking (Ziua 20) |
| Audit changes to its data | Da |

Coloane:

| Display name | Schema name | Tip | Setări |
|---|---|---|---|
| Email | `rcm_email` | Single line of text, format **Email** | Business required, max 100 |
| Phone | `rcm_phone` | Single line of text, format **Phone** | — |
| Score | `rcm_score` | Whole number | Min 0, Max 100 |
| Status | `rcm_status` | Choice (**local**) | New `105000000`, Screening `105000001`, Interview `105000002`, Approved `105000003`, Rejected `105000004`; Default: New |
| External Id | `rcm_externalid` | Single line of text | Max 50; identificator din sistemul extern (sync, Ziua 20) |
| Score Level | `rcm_scorelevel` | **Formula** | vezi Pasul 8 |

> `rcm_status` este o coloană custom, diferită de coloanele de sistem `statecode`/`statuscode` (Active/Inactive). Nu le confunda: `statecode` controlează dacă înregistrarea e activă (read-only la inactivare), `rcm_status` este un status de business.

### Pasul 4 — Tabela `rcm_jobopening` (15 min)

| Câmp | Valoare |
|---|---|
| Display name / Plural | Job Opening / Job Openings |
| Schema name | `rcm_jobopening` |
| Record ownership | User or team |
| Primary column | `Title` → `rcm_title` |

Coloane:

| Display name | Schema name | Tip | Setări |
|---|---|---|---|
| Client | `rcm_accountid` | **Lookup** → Account | Schema name editat manual la `rcm_AccountId` (logical `rcm_accountid`) |
| Salary Max | `rcm_salarymax` | **Currency** | Precizie 2; observă coloanele `transactioncurrencyid`, `exchangerate`, `rcm_salarymax_base` adăugate automat |
| Status | `rcm_status` | Choice local | Open `105000000`, On Hold `105000001`, Closed `105000002` |
| Application Count | `rcm_applicationcount` | **Rollup** | vezi Pasul 8 (după ce există `rcm_application`) |

> **Despre schema names pentru lookup:** maker portal propune de obicei `rcm_Client` pentru display name *Client*. Modifică-l la `rcm_AccountId`, ca logical name-ul să fie `rcm_accountid`, ca în README. Schema name-ul lookup-ului devine de regulă și numele **navigation property** în Web API (`rcm_AccountId@odata.bind`, Ziua 5).

### Pasul 5 — Tabela `rcm_application` (20 min)

| Câmp | Valoare |
|---|---|
| Display name / Plural | Application / Applications |
| Schema name | `rcm_application` |
| Record ownership | User or team |
| Primary column | `Name` → `rcm_name`, tip **Autonumber**, format `APP-{SEQNUM:6}` (dacă maker portal nu permite autonumber direct pe coloana primară, creează-l ca text și configurează autonumber din proprietățile coloanei — verifică în UI) |

Coloane:

| Display name | Schema name | Tip | Setări |
|---|---|---|---|
| Candidate | `rcm_candidateid` | Lookup → Candidate | Schema name `rcm_CandidateId`, Business required |
| Job Opening | `rcm_jobopeningid` | Lookup → Job Opening | Schema name `rcm_JobOpeningId`, Business required |
| Stage | `rcm_stage` | Choice local | Applied `105000000`, Screening `105000001`, Interview `105000002`, Offer `105000003`, Hired `105000004`, Closed `105000005` |
| Approval Status | `rcm_approvalstatus` | Choice → **global** `rcm_approvalstatus` | Default: Pending |

### Pasul 6 — Tabelele `rcm_approvalrequest` și `rcm_commercialoffer` (15 min)

**`rcm_approvalrequest`** (User or team; primary `rcm_name`):

| Display name | Schema name | Tip | Setări |
|---|---|---|---|
| Application | `rcm_applicationid` | Lookup → Application | Schema name `rcm_ApplicationId`, Required |
| Requested By | `rcm_requestedby` | Lookup → User (`systemuser`) | Schema name `rcm_RequestedBy` |
| Decision | `rcm_decision` | Choice → global `rcm_approvalstatus` | Default: Pending |
| Comments | `rcm_comments` | Multiple lines of text | Max 4000 |

**`rcm_commercialoffer`** (User or team; primary `rcm_name`):

| Display name | Schema name | Tip | Setări |
|---|---|---|---|
| Client | `rcm_accountid` | Lookup → Account | Schema name `rcm_AccountId` |
| Amount | `rcm_amount` | Currency | — |
| Discount % | `rcm_discountpercent` | Decimal | Min 0, Max 100, precizie 2 |
| Approval Required | `rcm_approvalrequired` | Yes/No | Default: No |
| Net Amount | `rcm_netamount` | Currency, **Calculated** | vezi Pasul 8 |

### Pasul 7 — Comportamentul relațiilor și relația N:N (20 min)

Deschide fiecare tabelă → **Relationships** și editează relațiile create de lookup-uri (*Advanced options → Type of behavior*):

| Relație (părinte → copil) | Comportament | Justificare |
|---|---|---|
| `rcm_candidate` → `rcm_application` | **Parental** | Aplicația nu are sens fără candidat; assign/share pe candidat se propagă (util pentru securitate, Ziua 4) |
| `rcm_jobopening` → `rcm_application` | **Referential, Restrict Delete** | Nu ai voie să ștergi un post care are aplicații (închide-l prin status) |
| `rcm_application` → `rcm_approvalrequest` | **Parental** | Cererea de aprobare aparține aplicației |
| `account` → `rcm_jobopening` | **Referential, Remove Link** | Ștergerea clientului lasă posturile fără client, fără să le șteargă |
| `account` → `rcm_commercialoffer` | **Referential, Restrict Delete** | Ofertele comerciale nu se pierd accidental |

**Relația N:N** pe tabela `rcm_candidate` → *New relationship → Many-to-many*:

| Câmp | Valoare |
|---|---|
| Related table | Skill |
| Relationship name | `rcm_candidate_skill` |
| Relationship table name (intersect) | `rcm_candidate_skill` |

Salvează și publică (*Publish all customizations* din soluție).

### Pasul 8 — Coloane derivate (formula, calculated, rollup) (15 min)

**Formula** `rcm_candidate.rcm_scorelevel` (tip rezultat: Text). În editorul Power Fx folosești display names:

```powerfx
If(
    IsBlank(Score), "Unscored",
    Score >= 80, "High",
    Score >= 50, "Medium",
    "Low"
)
```

**Calculated** `rcm_commercialoffer.rcm_netamount` (Currency): *Edit* → editorul clasic de calculated column:

```
CONDITION:  Amount contains data AND Discount % contains data
ACTION:     Net Amount = rcm_amount - (rcm_amount * rcm_discountpercent / 100)
ELSE:       Net Amount = rcm_amount
```

**Rollup** `rcm_jobopening.rcm_applicationcount` (Whole number):

```
Source entity:   Job Opening (this)
Related entity:  Applications (rcm_jobopening → rcm_application)
Filter:          Status (statecode) = Active
Aggregation:     COUNT of Application
```

> Observă după salvare coloanele suplimentare `rcm_applicationcount_date` și `rcm_applicationcount_state`. Pe formular, valoarea rollup are buton de *Recalculate*.

### Pasul 9 — Alternate keys (10 min)

Tabela `rcm_candidate` → **Keys** → *New key*:

| Display name | Schema name | Coloane |
|---|---|---|
| Email Key | `rcm_key_email` | `rcm_email` |
| External Id Key | `rcm_key_externalid` | `rcm_externalid` |

Reîmprospătează după câteva minute până când statusul devine **Active**. Dacă ai deja date duplicate, statusul devine **Failed**: corectezi datele și reactivezi cheia.

> Valorile goale (null) în coloanele cheii au reguli speciale de unicitate — verifică în documentație înainte să te bazezi pe `rcm_externalid` opțional ca cheie la sync (Ziua 20).

### Pasul 10 — Date de test (15 min)

Creează `c:\roweb\DynamicGit\Learn\data\sample\candidates.csv`:

```csv
Name,Email,Phone,Score,Status,External Id
Ana Popescu,ana.popescu@example.com,+40 721 000 001,85,Interview,EXT-0001
Mihai Ionescu,mihai.ionescu@example.com,+40 721 000 002,62,Screening,EXT-0002
Elena Dumitru,elena.dumitru@example.com,+40 721 000 003,91,Approved,EXT-0003
Radu Stan,radu.stan@example.com,+40 721 000 004,40,Rejected,EXT-0004
Ioana Matei,ioana.matei@example.com,+40 721 000 005,,New,EXT-0005
Andrei Pop,andrei.pop@example.com,+40 721 000 006,73,Screening,EXT-0006
```

Și `data/sample/skills.csv`:

```csv
Name
C#
JavaScript
TypeScript
Power Fx
SQL
Azure
```

Opțiuni de import (alege una):

1. **Import data from Excel (CSV)** din pagina tabelei în maker portal (*Import → Import data from Excel*). Mapezi coloanele CSV pe coloane; choice-urile se mapează după **label**. Importul rulează asincron; urmărești statusul în *Imports* (Advanced settings → Data management). Denumirile din meniu se schimbă des — verifică în UI.
2. **Import data** prin **Power Query** (dataflow) — util pentru surse repetate. Necesită ca fișierul să fie accesibil (de exemplu din OneDrive) sau introdus prin *Enter data*.
3. **Manual**, în grid-ul editabil al tabelei (*Edit* în pagina tabelei) — suficient pentru 6 rânduri.

Apoi creează manual (în grid sau din formularul implicit):
- 2 conturi (`account`): *Contoso Ltd*, *Fabrikam SRL*;
- 3 posturi `rcm_jobopening`: *Senior .NET Developer* (Contoso, 9000 EUR), *Power Platform Developer* (Contoso, 8000 EUR), *Frontend Developer* (Fabrikam, 7000 EUR);
- 5 aplicații `rcm_application` care leagă candidații de posturi.

Asociază competențe la candidați: din formularul implicit al candidatului, în subgrid-ul *Skills* (dacă nu apare încă, îl vei adăuga în Ziua 3) sau din meniul *Related → Skills → Add existing Skill*.

### Pasul 11 — Interogare: Advanced Find, FetchXML, Web API în browser (15 min)

1. Deschide `https://<org>.crm4.dynamics.com/main.aspx?pagetype=entitylist&etn=rcm_application` (grid-ul tabelei fără aplicație; aplicația o construim mâine).
2. Pictograma de filtru / *Advanced find* (căutare globală → *Search for rows in a table using advanced filters*): filtrează `Approval Status = Pending`, adaugă coloane din tabela legată *Candidate* (`Name`, `Score`).
3. *Download FetchXML* și compară cu exemplul de la 1.9.
4. Rulează FetchXML prin Web API direct în browser (ești deja autentificat prin cookie):

```
https://<org>.crm4.dynamics.com/api/data/v9.2/rcm_applications?fetchXml=%3Cfetch%20top%3D%225%22%3E%3Centity%20name%3D%22rcm_application%22%3E%3Cattribute%20name%3D%22rcm_name%22%2F%3E%3C%2Fentity%3E%3C%2Ffetch%3E
```

5. Aceeași interogare în OData (previzualizare pentru Ziua 5):

```
https://<org>.crm4.dynamics.com/api/data/v9.2/rcm_candidates?$select=rcm_name,rcm_email,rcm_score,rcm_status&$filter=rcm_score ge 60&$orderby=rcm_score desc
```

6. Testează cheia alternativă:

```
https://<org>.crm4.dynamics.com/api/data/v9.2/rcm_candidates(rcm_email='ana.popescu@example.com')?$select=rcm_name,rcm_scorelevel
```

7. Testează **Restrict Delete**: încearcă să ștergi postul *Senior .NET Developer* (are aplicații) → eroare. Testează **Parental**: creează un candidat de test cu o aplicație, șterge candidatul → aplicația dispare.

### Pasul 12 — Sync și commit (5 min)

```powershell
cd c:\roweb\DynamicGit\Learn
pac org who
pac solution sync --solution-folder src/solutions/RecruitmentCRM
git add src/solutions data/sample
git commit -m "Ziua 2: model de date Recruitment CRM (tabele, relații, chei, coloane derivate)"
```

Uită-te în `src/solutions/RecruitmentCRM/src/Entities/rcm_candidate/Entity.xml`: vezi definițiile coloanelor, cheile (`EntityKeys`) și `OwnershipTypeMask`.

---

## 4. Testare și verificare (60 min)

- [ ] Toate cele 6 tabele custom există în soluția `RecruitmentCRM` cu schema names din README — *maker portal → solution → Tables, coloana Name*.
- [ ] `rcm_skill` este **organization-owned**, celelalte **user/team owned** — *Table properties → Advanced → Record ownership*, sau în `Entity.xml`.
- [ ] `rcm_score` respinge valoarea 120 — *încearcă în formular/grid*.
- [ ] `rcm_approvalstatus` este global choice și e folosit de `rcm_application.rcm_approvalstatus` și `rcm_approvalrequest.rcm_decision` — *Choices în soluție → Dependencies*.
- [ ] Valorile choice încep de la `105000000` — *URL-ul Web API cu `$select=rcm_status` întoarce numere 105000000+*.
- [ ] Cheile `rcm_key_email` și `rcm_key_externalid` sunt **Active** — *Keys*.
- [ ] Crearea unui al doilea candidat cu același email eșuează cu eroare de duplicate key.
- [ ] GET după cheie alternativă (Pasul 11.6) întoarce candidatul.
- [ ] `rcm_scorelevel` afișează High/Medium/Low/Unscored corect.
- [ ] `rcm_netamount` = Amount − Amount × Discount/100 pe o ofertă de test.
- [ ] `rcm_applicationcount` se actualizează după *Recalculate*.
- [ ] Ștergerea unui post cu aplicații este blocată (Restrict Delete); ștergerea unui candidat de test șterge aplicațiile lui (Parental).
- [ ] Relația N:N `rcm_candidate_skill` funcționează: un candidat are mai multe competențe și o competență are mai mulți candidați.
- [ ] Ai un FetchXML cu `link-entity` salvat (în notițe) și l-ai rulat prin `?fetchXml=`.
- [ ] Commit cu soluția sincronizată.
- [ ] [Testul zilei](../teste/ziua-02-test.md) ≥ 80%.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Tabela are ownership greșit | Ownership ales greșit la creare | Ireversibil: recreezi tabela (alt schema name sau după ștergere) și migrezi datele |
| Lookup cu logical name `rcm_client` în loc de `rcm_accountid` | Nu ai editat schema name-ul în Advanced options | Ireversibil: șterge coloana (și dependențele) și recreeaz-o |
| Nu poți seta Parental pe a doua relație a aceleiași tabele copil | Restricția „un singur părinte parental” | Folosește Referential sau Custom pentru a doua relație |
| Cheia alternativă rămâne *Failed* | Există deja duplicate (sau valori invalide) | Curăță datele, apoi *Reactivate* pe cheie |
| Rollup arată 0 sau o valoare veche | Rollup-ul e asincron | *Recalculate* sau aștepți jobul; pentru timp real folosești plugin |
| Calculated column nu se poate folosi într-un rollup / sort | Limitări ale coloanelor calculate | Reproiectează cu formula/plugin; citește *Calculated column limitations* |
| `Restrict Delete` nu te lasă să ștergi date de test | Comportament corect | Șterge întâi copiii sau schimbă temporar comportamentul în dev |
| Import CSV: choice-uri goale | Label-ul din CSV nu se potrivește exact (ex. „In Review” vs „Screening”) | Corectează label-urile sau mapează valorile în wizard |
| Import CSV: eroare pe lookup | Valoarea nu se potrivește pe primary name sau există mai multe potriviri | Folosește nume unice sau importă după GUID / cheie alternativă |
| Web API întoarce `Could not find a property named 'rcm_Status'` | Ai folosit schema name (PascalCase) în `$select` | În `$select`/`$filter` folosești **logical name** (lowercase); schema name doar pentru navigation properties |

---

## 6. Extensii opționale (dacă rămâne timp)

1. **File column** `rcm_cv` (File, max 10 MB) pe `rcm_candidate`, pentru CV-uri. Notează că upload-ul prin Web API se face cu un API dedicat (chunked upload), nu prin PATCH simplu.
2. **Tabelă virtuală**: creează o tabelă virtuală peste un fișier Excel/SharePoint folosind *virtual connector provider* și observă că e organization-owned și nu permite field security.
3. **Elastic table** de test `rcm_auditevent` (doar în dev) și uită-te la coloana *Time to live*. Șterge-o după.
4. **Duplicate detection rule** pe `rcm_candidate.rcm_phone` și compară experiența cu cheia alternativă.
5. Creează o coloană prin **Web API metadata** (`POST EntityDefinitions(LogicalName='rcm_candidate')/Attributes`) după Ziua 5 — un exercițiu bun pentru automatizarea schemei.
6. Instalează *FetchXML Builder* în XrmToolBox și construiește o interogare agregată: numărul de aplicații pe post (`aggregate="true"`, `groupby`).

---

## 7. Sumar — ce trebuie reținut

- Tipuri de tabele: **standard, custom, activity, virtual, elastic**. Tipul și **ownership-ul se aleg la creare și sunt ireversibile**.
- **User/team owned** → privilegii pe 4 niveluri, assign, share. **Organization owned** → doar None/Organization (bun pentru date de referință precum `rcm_skill`).
- **Activity tables** sunt mereu user/team owned. **Virtual tables** sunt organization-owned, cu datele în sursa externă. **Elastic tables** = Cosmos DB, volum/throughput mare, TTL, limitări (fără N:N).
- **Global choice** pentru seturi de valori refolosite (ex. `rcm_approvalstatus`). Valorile numerice provin din option value prefix-ul publisher-ului (`105000000+`).
- **Currency** adaugă `transactioncurrencyid`, `exchangerate` și `<col>_base`. **Date behavior** User local → Date only/TZI este o schimbare ireversibilă.
- **Calculated** și **Formula** = sincron la citire, nestocate; **Rollup** = asincron (system jobs), stocat, cu Recalculate. Pentru timp real → plugin.
- Lookup-ul stă pe partea **N**. **N:N nativ** = intersect ascuns fără coloane proprii; **N:N manual** = tabelă cu două lookup-uri, când relația are atribute (ex. `rcm_application`).
- Comportamente: **Parental** (cascade all), **Referential Remove Link**, **Referential Restrict Delete**, **Custom** per acțiune (Assign, Share, Unshare, Reparent, Delete, Merge).
- **Alternate keys** = index unic creat asincron (Pending → Active/Failed); permit referințe și **Upsert** fără GUID: `rcm_candidates(rcm_email='...')`.
- Duplicate detection rules ≠ alternate keys: primele doar avertizează, cheile impun unicitatea.
- În Web API, `$select`/`$filter` folosesc **logical names** (lowercase); `@odata.bind`/`$expand` folosesc **navigation property names** (de regulă schema name-ul lookup-ului).
- FetchXML: `entity`, `attribute`, `filter/condition`, `order`, `link-entity` (`from` = coloana din tabela legată, `to` = coloana din tabela părinte); rulabil prin `?fetchXml=`.
- Schema name-ul (inclusiv la lookup-uri) se verifică **înainte** de salvare; nu se mai poate schimba.
