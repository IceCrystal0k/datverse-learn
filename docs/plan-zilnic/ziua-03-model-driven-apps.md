# Ziua 03 — Model-driven apps și Power Fx

> Săptămâna 1 · ~5,5 h · Traseu Microsoft Learn: *Model-driven app designer, forms, views, commands* (module *Create a model-driven app*, *Configure forms/views*, *Business rules*, *Customize the command bar*) · Test: [ziua-03-test.md](../teste/ziua-03-test.md)

---

## Obiectivele zilei

1. Construiești aplicația model-driven **Recruitment CRM** cu modern app designer.
2. Configurezi **navigarea (sitemap)**: areas, groups, subareas.
3. Creezi și configurezi formulare: **main**, **quick create**, **quick view**, cu subgrid-uri (inclusiv N:N) și timeline.
4. Configurezi **views**: public, quick find, lookup, associated; le distingi de personal views.
5. Creezi **business rules** și explici diferența de **scope** (Entity / All Forms / un anumit formular), inclusiv ce acțiuni rulează pe server.
6. Creezi o **comandă modernă Power Fx** cu command designer (OnSelect + Visible) și înțelegi **component library**-ul creat automat.
7. Adaugi un chart și un dashboard simplu (pe scurt).
8. Rezultat final: poți crea un candidat și o aplicație pentru un post **exclusiv din UI**.

> Recomandarea din plan: **nu pierde timp cu estetica designerului.** Ce contează pentru un developer: cum se leagă componentele (app → sitemap → forms/views → commands), ce rulează pe client și ce pe server, și ce ajunge în soluție.

---

## Prerechizite (ce trebuie să existe din zilele anterioare)

- Tabelele `rcm_candidate`, `rcm_jobopening`, `rcm_application`, `rcm_approvalrequest`, `rcm_commercialoffer`, `rcm_skill`, relația N:N `rcm_candidate_skill`, global choice `rcm_approvalstatus` (Ziua 2).
- Date de test: candidați, conturi, posturi, aplicații.
- Soluția `RecruitmentCRM` ca preferred solution; profil PAC `rcm-dev`.

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Model-driven vs canvas, componentele aplicației, forms, views, business rules și scope, modern commanding cu Power Fx |
| Laborator | 150 min | App, sitemap, forms, views, business rules, comandă Power Fx, chart/dashboard |
| Testare + întrebări | 60 min | Scenariul cap-coadă din UI + [testul zilei](../teste/ziua-03-test.md) |
| Recapitulare | 30 min | Sumar, sync soluție, commit |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

- *Overview of building a model-driven app*, *Create a model-driven app using the app designer*.
- *Create and design model-driven app forms* (main, quick create, quick view, card), *Form order and fallback*.
- *Create and edit public or system views*.
- *Create business rules to apply logic in a model-driven app form* (secțiunea despre scope).
- *Modern commanding overview*, *Use Power Fx in commands*, *Command designer*.
- Pe scurt: *Create or edit model-driven app system charts*, *Create or edit dashboards*.

### 1.2 Model-driven vs canvas (pe scurt)

| | Model-driven | Canvas |
|---|---|---|
| Punct de plecare | **Datele** (tabele Dataverse) | **UI-ul** (ecrane, controale) |
| Layout | Generat, responsive, consistent | Pixel-perfect, liber |
| Logică client | JavaScript (Client API, Ziua 11), business rules, Power Fx în commands | Power Fx peste tot |
| Securitate | Aplicația este partajată prin **security roles** | Partajare cu utilizatori/grupuri + roluri pe date |
| Extensibilitate pro-code | Web resources, PCF, commands JS, custom pages | PCF, componente |

### 1.3 Anatomia unei aplicații model-driven

```
App "Recruitment CRM" (rcm_RecruitmentCRM)
├── Navigation (Site Map)
│   ├── Area: Recruitment
│   │   ├── Group: Candidați
│   │   │   ├── Subarea: Candidates   → tabela rcm_candidate
│   │   │   └── Subarea: Skills       → rcm_skill
│   │   └── Group: Procese
│   │       ├── Applications, Job Openings, Approval Requests
│   └── Area: Sales → Accounts, Contacts, Commercial Offers
├── Tables incluse → pentru fiecare: forms, views, charts selectate
├── Dashboards
├── Commands (modern) → component library cu formule Power Fx
└── Security roles care au acces la aplicație (Ziua 4)
```

Aplicația este o componentă de soluție (*Model-driven app*), iar sitemap-ul este și el componentă. Formularele și vederile aparțin **tabelelor**, nu aplicației. Aplicația doar le **selectează**. Dacă nu restrângi selecția, aplicația include toate formularele și vederile.

### 1.4 Tipuri de formulare

| Tip | Unde apare | Note de examen |
|---|---|---|
| **Main** | Deschiderea unei înregistrări | Pot exista mai multe; **form order** + roluri asignate formularului decid ce formular vede utilizatorul; există un *fallback form* |
| **Quick create** | Butonul **+ New** din bara de navigare, din lookup (*+ New*) și din subgrid-uri | Necesită ca tabela să aibă **Allow quick create** activat; altfel se deschide main form |
| **Quick view** | Încorporat în alt formular, prin intermediul unui **lookup** | **Read-only**; arată date din înregistrarea referită (ex. emailul candidatului pe formularul aplicației) |
| **Card** | Vederi pe dispozitive înguste, unele controale | Compact |

> **Form-level security (atribuirea de formulare pe roluri) NU este securitate de date.** Utilizatorul poate citi aceleași date prin Advanced Find, Web API sau alt formular. Pentru date sensibile folosești **column-level security** (Ziua 4).

### 1.5 Tipuri de views

| Tip | Cine | Exemple |
|---|---|---|
| **Public** | Toți cei cu acces la tabelă; selectabile în aplicație | *Active Candidates*, *High Score Candidates* |
| **System** (speciale) | Folosite de platformă | **Quick Find** (coloanele de căutare = *Find columns*), **Lookup** (ce vezi în dropdown-ul lookup), **Associated** (subgrid din *Related*), **Advanced Find** (coloanele implicite) |
| **Personal** | Create de utilizator, pot fi partajate | Nu fac parte din soluție (sunt date, nu metadata) |

### 1.6 Business rules și scope

Business rules = logică declarativă (condiții + acțiuni) fără cod. **Scope-ul** decide unde rulează:

```
Scope = Entity       → toate formularele (main + quick create) + PE SERVER
                       (se aplică și la Web API, import, flows)
Scope = All Forms    → doar pe client, în toate formularele main (și quick create)
Scope = <un formular> → doar pe client, în acel formular
```

| Acțiune | Pe client (forms) | Pe server (scope Entity) |
|---|---|---|
| Set column value / Clear value / Set default value | Da | Da |
| Show error message (validare) | Da | Da (blochează salvarea) |
| Set business required | Da | Nu |
| Show/Hide column | Da | Nu |
| Lock/Unlock column | Da | Nu |
| Recommendation | Da | Nu |

> Verifică tabelul de acțiuni suportate pe server în documentație — se mai extinde. **Regula de examen:** dacă logica trebuie aplicată **indiferent de sursă** (UI, import, API, flow), alegi **scope Entity** sau, pentru logică complexă, un **plugin**. Business rules nu pot face retrieve-uri pe alte înregistrări, nu pot apela API-uri și nu rulează pe evenimente precum OnSave cu logică arbitrară.

Limitări utile: condițiile pot folosi coloane din tabela curentă (nu din tabele legate, cu mici excepții), și nu poți face bucle. O business rule trebuie **activată** (*Activate*) ca să ruleze.

### 1.7 Modern commanding și Power Fx

```
Command bar location           Context Power Fx
────────────────────────────── ─────────────────────────────────────
Main grid                      Self.Selected.AllItems / Self.Selected.Item
Main form                      Self.Selected.Item  (înregistrarea curentă)
Subgrid view                   Self.Selected.AllItems
Associated view                Self.Selected.AllItems
```

- Fiecare comandă are **Action** (*Run formula* sau *Run JavaScript*), **OnSelect** (formula), **Visibility** (*Show* sau *Show on condition from formula*).
- Formulele Power Fx din comenzi sunt stocate într-o **component library** dedicată aplicației, creată automat la prima comandă Power Fx (verifică în designer numele generat). Biblioteca este o componentă de soluție: **trebuie să fie în soluție** odată cu aplicația, altfel comanda nu funcționează în alt environment.
- Sursele de date folosite în formule (ex. tabela *Candidates*) se adaugă în panoul *Data* al designerului de comenzi.
- Funcții frecvente: `Patch`, `ForAll`, `Notify`, `Navigate`, `Confirm` (verifică disponibilitatea curentă), `CountRows`, `IsBlank`.
- Comenzile clasice (Ribbon / RibbonDiffXml, editate istoric cu Ribbon Workbench) coexistă cu cele moderne; comenzile JavaScript (Ziua 12) folosesc *Run JavaScript* cu o web resource.

> Performanță: formulele **Visible** se evaluează des. Evită lookup-uri costisitoare în ele.

---

## 2. Setări și instalări

**Nu există instalări noi azi.** Setări care contează:

| Setare | Unde | De ce |
|---|---|---|
| **Allow quick create** | Tabela `rcm_application` (și `rcm_candidate`) → Properties → *Advanced options* → *Make this table available in: Quick create* (denumirea poate varia) | Fără ea, quick create form-ul nu e folosit |
| Proprietățile tabelelor: *Enable attachments*, *Appear in search results*, *Can have notes* | Table properties | Timeline cu note, căutare globală |
| **Dataverse search** + coloanele din Quick Find view | PPAC Features + view-ul Quick Find | Ce apare la căutare |
| *Behavior* → auto save | PPAC → Settings → Product → Behavior | Formularele salvează automat la 30 s (implicit); influențează OnSave în Ziua 11 |
| Preferred solution | maker portal | App-ul, sitemap-ul și component library-ul ajung în `RecruitmentCRM` |

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Creează aplicația (10 min)

1. maker portal → Solutions → **Recruitment CRM** → *New → App → Model-driven app*.
2. Name: `Recruitment CRM`. Verifică unique name-ul generat: `rcm_RecruitmentCRM` (sau similar, cu prefixul `rcm`).
3. Descriere: *Aplicația de recrutare AB-400*. Create.

### Pasul 2 — Pagini și navigare (15 min)

În designer → *Add page → Dataverse table*, adaugă: Candidate, Application, Job Opening, Approval Request, Skill, Account, Contact, Commercial Offer.

În panoul **Navigation**:

| Area | Group | Subareas (în ordinea asta) |
|---|---|---|
| Recruitment | Candidați | Candidates, Skills |
| Recruitment | Procese | Applications, Job Openings, Approval Requests |
| Sales | Clienți | Accounts, Contacts, Commercial Offers |

Activează afișarea **areas** din setările navigării (opțiunea pentru area switcher; denumirea exactă poate varia — verifică în designer). Lasă activate *Show Home* și *Show Recent*.

*Save* → *Publish* → *Play*. URL-ul arată ca `https://<org>.crm4.dynamics.com/main.aspx?appid=<guid>`. Funcționează și `...main.aspx?appname=rcm_RecruitmentCRM`.

### Pasul 3 — Main form pentru Candidate (25 min)

Tabela `Candidate` → *Forms* → formularul *Information* (Main) → Edit:

```
Tab "General"
├── Section "Date candidat" (2 coloane)
│   ├── Name (rcm_name)           Email (rcm_email)
│   ├── Phone (rcm_phone)         External Id (rcm_externalid)
│   └── Owner (ownerid)
├── Section "Evaluare"
│   ├── Score (rcm_score)         Score Level (rcm_scorelevel)  [read-only, formula]
│   └── Status (rcm_status)
Tab "Aplicații"
├── Subgrid "Applications"  → Table: Applications (rcm_application, relația pe rcm_candidateid)
│                              View: Active Applications; Show related records: Da
└── Subgrid "Skills"        → Table: Skills, relația N:N rcm_candidate_skill
Tab "Activitate"
└── Timeline (notes, activities)
```

- Pe subgrid-ul *Applications*, setează *Quick create* ca formular de creare (dacă opțiunea apare) — butonul *+ New Application* va deschide quick create cu `Candidate` precompletat.
- *Save and publish*.

### Pasul 4 — Quick create pentru Application (15 min)

1. Tabela `Application` → Properties → activează **Allow quick create** (Advanced options).
2. *Forms → New form → Quick create form*:

```
Section unică
├── Candidate (rcm_candidateid)    [required]
├── Job Opening (rcm_jobopeningid) [required]
├── Stage (rcm_stage)
└── Approval Status (rcm_approvalstatus)
```

3. *Save and publish*. Testează din aplicație butonul **+ New** (bara de sus) → Application → apare panoul lateral quick create.

### Pasul 5 — Quick view pentru Candidate + Main form Application (20 min)

1. Tabela `Candidate` → *New form → Quick view form* „Candidate Summary”: `rcm_email`, `rcm_phone`, `rcm_score`, `rcm_scorelevel`, `rcm_status`.
2. Tabela `Application` → main form *Information*:

```
Section "Aplicație"
├── Name (rcm_name, autonumber, read-only)
├── Candidate (rcm_candidateid)
├── Quick view control → Lookup: Candidate (rcm_candidateid), Form: Candidate Summary
├── Job Opening (rcm_jobopeningid)
├── Stage (rcm_stage)            Approval Status (rcm_approvalstatus)
Section "Aprobări"
└── Subgrid Approval Requests (relația rcm_applicationid)
```

3. Publică și deschide o aplicație: datele candidatului apar read-only sub lookup.

### Pasul 6 — Views (15 min)

**Candidate:**
- Editează *Active Candidates* (public, default): coloane `rcm_name`, `rcm_email`, `rcm_score`, `rcm_scorelevel`, `rcm_status`, `ownerid`; sortare `rcm_score` descrescător.
- Vedere nouă **High Score Candidates**: filtru `Status = Active` AND `Score ≥ 80`.
- **Quick Find Active Candidates**: *Find columns* = `rcm_name`, `rcm_email`, `rcm_externalid`; *View columns* = name, email, status.
- **Lookup view** (*Candidate Lookup View*): adaugă `rcm_email` ca a doua coloană, ca recruiterul să distingă candidații cu același nume în dropdown.

**Application:**
- Vedere nouă **Pending Approvals**: `Approval Status = Pending`; coloane: name, candidate, job opening, stage, createdon.

Publică. În aplicație → *Applications* → selector de vederi → *Pending Approvals*. În app designer poți restrânge vederile disponibile per tabelă (*Views* în panoul tabelei).

### Pasul 7 — Business rules (20 min)

**BR1 — Candidate: scor obligatoriu la aprobare** (scope **Entity**)

Tabela Candidate → *Business rules → New*:

```
Condition: Status equals Approved  AND  Score does not contain data
  TRUE  → Show Error Message on "Score": "Scorul este obligatoriu pentru un candidat aprobat."
```

Scope: **Entity**. *Validate → Save → Activate*.

Test: în formular setezi Status = Approved fără scor → eroare la salvare. Testează și pe server după Ziua 5 (PATCH prin Web API fără scor → eroare).

**BR2 — Application: cerințe la etapa Offer** (scope **All Forms**)

```
Condition: Stage equals Offer
  TRUE  → Set Business Required: Approval Status = Business Required
          Show Recommendation? (opțional)
  FALSE → Set Business Required: Approval Status = Not Business Required
```

**BR3 — Job Opening: blochează salariul pentru posturi închise** (scope **All Forms**)

```
Condition: Status equals Closed
  TRUE  → Lock "Salary Max"
  FALSE → Unlock "Salary Max"
```

> Observă că BR2 și BR3 rulează doar în formulare: un import sau un apel Web API pot modifica salariul unui post închis. Dacă acest lucru trebuie interzis „orice ar fi”, ai nevoie de logică pe server (plugin, Ziua 6). Este o întrebare clasică de examen.

### Pasul 8 — Comandă modernă Power Fx „Move to Screening” (25 min)

1. App designer → în panoul *Pages*, pe *Candidates view* → **⋮ → Edit command bar** → alege locația **Main form**.
2. La prima comandă Power Fx, designerul cere crearea unei **component library** pentru formule → acceptă. Notează numele bibliotecii (îl verifici mai târziu în soluție).
3. *+ New → Command*:

| Proprietate | Valoare |
|---|---|
| Label | Move to Screening |
| Icon | (orice icon din listă) |
| Action | Run formula |
| Visibility | Show on condition from formula |

4. În panoul *Data*, adaugă tabela **Candidates**.
5. **OnSelect**:

```powerfx
Patch(
    Candidates,
    Self.Selected.Item,
    { Status: 'Status (Candidates)'.Screening }
);
Notify("Candidatul a fost mutat în etapa Screening.", NotificationType.Success)
```

6. **Visible**:

```powerfx
Self.Selected.Item.Status = 'Status (Candidates)'.New
```

> Numele choice-ului local în Power Fx are de obicei forma `'<Display name coloană> (<Display name plural tabelă>)'`. Dacă IntelliSense propune altceva, folosește propunerea (verifică în editor).

7. *Save and Publish*. Repetă pentru locația **Main grid**, cu suport pentru selecție multiplă:

```powerfx
// OnSelect (Main grid)
ForAll(
    Self.Selected.AllItems,
    Patch(Candidates, ThisRecord, { Status: 'Status (Candidates)'.Screening })
);
Notify(CountRows(Self.Selected.AllItems) & " candidați mutați în Screening.", NotificationType.Success)
```

```powerfx
// Visible (Main grid) — butonul apare doar când ai selecție
CountRows(Self.Selected.AllItems) > 0
```

8. Test: deschide un candidat cu Status = New → butonul apare → click → statusul devine Screening și butonul dispare (după refresh-ul formularului).

### Pasul 9 — Chart și dashboard (10 min, rapid)

1. Tabela Candidate → *Charts → New chart* „Candidates by Status”: Legend (Series) = Count of Name; Horizontal axis (Category) = Status. Tip coloană.
2. App designer → *Add page → Dashboard* → *New dashboard* (classic, layout 2 coloane): chart „Candidates by Status” + listă *Pending Approvals*.
3. Publică.

### Pasul 10 — Verifică soluția, sync și commit (10 min)

În soluția `Recruitment CRM` verifică existența: *Model-driven app* `Recruitment CRM`, *Site map*, componenta **Canvas app / component library** creată pentru comenzi, formularele, vederile, business rules (apar ca *Process* de tip business rule), chart, dashboard.

```powershell
cd c:\roweb\DynamicGit\Learn
pac org who
pac solution sync --solution-folder src/solutions/RecruitmentCRM
git add src/solutions
git commit -m "Ziua 3: aplicația model-driven Recruitment CRM, forms, views, business rules, comandă Power Fx"
```

Explorează în sursă: `src/.../AppModules/`, `AppModuleSiteMaps/`, `Workflows/` (business rules), formularele în `Entities/rcm_candidate/FormXml/`, comanda în `appactions` / component library în `CanvasApps/` (structura exactă depinde de versiunea PAC — verifică).

---

## 4. Testare și verificare (60 min)

### 4.1 Scenariul cap-coadă din UI (criteriul principal al zilei)

1. Deschide aplicația *Recruitment CRM* (Play).
2. **+ New → Candidate**: creezi „Victor Enache”, email `victor.enache@example.com`, scor 78.
3. Pe formularul candidatului, tab *Aplicații* → *+ New Application* (quick create) → Job Opening = *Power Platform Developer* → Save.
4. Deschizi aplicația creată: quick view-ul arată emailul și scorul candidatului.
5. Pe candidat apeși **Move to Screening** → status Screening.
6. Pe candidat setezi Status = Approved și golești scorul → salvarea e blocată de BR1.

### 4.2 Checklist

- [ ] Aplicația are navigare pe areas/groups conform tabelului de la Pasul 2 — *Play*.
- [ ] Main form Candidate are subgrid Applications, subgrid Skills (N:N) și timeline.
- [ ] Quick create Application se deschide din *+ New* și din subgrid.
- [ ] Quick view Candidate apare read-only pe formularul Application.
- [ ] Vederea *High Score Candidates* arată doar scoruri ≥ 80; Quick Find găsește după email și External Id.
- [ ] Dropdown-ul lookup Candidate afișează și emailul.
- [ ] BR1 (Entity) blochează salvarea; BR2 face Approval Status obligatoriu la Stage = Offer; BR3 blochează salariul la Closed.
- [ ] Comanda *Move to Screening* apare doar pentru status New (form) și doar cu selecție (grid), și actualizează statusul.
- [ ] Component library-ul pentru comenzi este în soluție.
- [ ] Chart și dashboard vizibile în aplicație.
- [ ] Soluția sincronizată și commit făcut.
- [ ] [Testul zilei](../teste/ziua-03-test.md) ≥ 80%.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| *+ New* deschide formularul main, nu quick create | *Allow quick create* nu e activ sau formularul quick create nu e inclus în aplicație | Activează proprietatea, publică, verifică formularele selectate în app |
| Tabela nu apare în navigare | Ai adăugat tabela în app, dar nu ca subarea în sitemap (sau invers) | Adaugă subarea în Navigation, salvează, publică |
| Modificările nu se văd | Nepublicate | *Publish all customizations*; reîncarcă aplicația (Ctrl+F5) |
| Business rule nu rulează | Nu e activată, scope greșit sau formularul nu conține coloanele din condiție | *Activate*; pentru scope formular, coloanele trebuie să fie pe formular |
| Business rule „merge în UI, dar nu din API” | Scope All Forms / formular | Scope Entity (doar pentru acțiunile suportate pe server) sau plugin |
| Comanda Power Fx nu apare în alt environment | Component library-ul nu a fost inclus în soluție | Adaugă biblioteca în soluție (*Add existing → ... component library*) |
| Eroare în formulă: „Name isn't valid: Status” | Tabela nu e adăugată ca data source în designerul de comenzi, sau numele coloanei diferă | Adaugă *Candidates* în *Data*; folosește IntelliSense |
| Butonul rămâne vizibil după Patch | Formularul nu e reîmprospătat | Comportament normal; reîncarcă formularul (sau, în Ziua 12, refresh din JS) |
| Utilizatorii văd alt formular decât cel editat | Form order / formular asignat pe roluri / fallback | Verifică *Form order* și *Form settings → Security roles* |
| Quick view gol | Lookup-ul e gol sau quick view-ul referă alt lookup | Verifică proprietatea *Lookup field* a controlului quick view |

---

## 6. Extensii opționale (dacă rămâne timp)

1. **Editable grid** pe subgrid-ul Applications (componenta *Editable grid*), ca recruiterul să schimbe etapa direct din listă.
2. **Business process flow** „Recruitment Process” pe `rcm_application` (Applied → Interview → Offer) — apare în multe scenarii de examen; observă că BPF-ul creează o tabelă proprie.
3. A doua comandă Power Fx pe *Main grid* a aplicațiilor: „Approve” (setează `rcm_approvalstatus` = Approved) vizibilă doar când toate elementele selectate sunt Pending:

```powerfx
CountRows(Filter(Self.Selected.AllItems, 'Approval Status' <> 'Approval Status'.Pending)) = 0
    && CountRows(Self.Selected.AllItems) > 0
```

4. **Custom page** (o pagină canvas în aplicația model-driven) cu un mic formular — pregătire pentru Ziua 12.
5. Uită-te la **form XML** din sursă și identifică ID-urile controalelor (le folosești în Ziua 11 cu `formContext.getControl`).

---

## 7. Sumar — ce trebuie reținut

- Aplicația model-driven **selectează** forms/views/charts ale tabelelor; acestea aparțin tabelelor. Aplicația, sitemap-ul și component library-ul comenzilor sunt componente de soluție separate.
- Navigarea (sitemap) = **Area → Group → Subarea**.
- **Main** form (form order, fallback, formulare pe roluri), **Quick create** (necesită *Allow quick create*), **Quick view** (read-only, prin lookup), **Card**.
- Form-level security **nu** este securitate de date; pentru date sensibile → **column-level security**.
- Views: **Public**, **System** (Quick Find — *Find columns*, Lookup, Associated, Advanced Find), **Personal** (nu intră în soluție).
- Business rule scope: **Entity** = toate formularele + server (doar acțiuni de tip set value/default/clear și error message); **All Forms**/**formular** = doar client.
- Show/Hide, Lock/Unlock, Set Required, Recommendation = **doar client**.
- Logică ce trebuie impusă indiferent de sursă (API, import, flow) → scope Entity sau **plugin**.
- Business rules: fără retrieve pe alte înregistrări, fără apeluri externe; trebuie **activate**.
- Modern commands: locații **Main grid, Main form, Subgrid view, Associated view**; Action = *Run formula* sau *Run JavaScript*; Visibility = *Show* / *Show on condition from formula*.
- Power Fx în comenzi: `Self.Selected.Item` (form), `Self.Selected.AllItems` (grid), `Patch`, `ForAll`, `Notify`.
- Formulele comenzilor sunt stocate într-o **component library** creată automat — trebuie să fie în soluție.
- Comenzile clasice (RibbonDiffXml) coexistă cu cele moderne; comenzile JavaScript folosesc web resources (Ziua 12).
- Publicarea (*Publish*) este necesară pentru ca modificările de UI să fie vizibile utilizatorilor.
