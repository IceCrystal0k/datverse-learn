# Ziua 11 — Model-driven Client API (formContext, evenimente, notificări)

> Săptămâna 3 · ~5,5 h · Traseu Microsoft Learn: *Build professional Power Apps experiences* → modulul *Apply client-side logic in model-driven Power Apps* (JavaScript, Client API) · Test: [ziua-11-test.md](../teste/ziua-11-test.md)

---

## Obiectivele zilei

La finalul zilei vei putea:

1. Să configurezi un proiect **TypeScript** pentru web resources (Node LTS, `typescript`, `@types/xrm`, bundler `esbuild`) care produce **un singur fișier JS** în `src/webresources/js`.
2. Să încarci fișierul ca web resource cu numele `rcm_/js/candidate.form.js` și să-l înregistrezi pe formularul principal al tabelei `rcm_candidate`.
3. Să scrii handler-e **OnLoad**, **OnChange** și **OnSave** care primesc *execution context* și folosesc corect `executionContext.getFormContext()`.
4. Să folosești API-urile principale ale `formContext`: `data.entity`, `getAttribute`, `getControl`, `setVisible`, `setRequiredLevel`, `setNotification` / `clearNotification`, `ui.setFormNotification`, `ui.tabs`.
5. Să anulezi o salvare cu `getEventArgs().preventDefault()` și să înțelegi **async OnLoad / OnSave** (setare în aplicație, timeout 10 s).
6. Să recunoști API-urile **depreciate** (`Xrm.Page` etc.) și înlocuitorii lor (întrebări frecvente la examen).
7. Să depanezi scripturi cu browser DevTools și cu tehnica **AutoResponder / Local Overrides**, fără să republici la fiecare modificare.

## Prerechizite

- Ziua 2–3 finalizate: tabela `rcm_candidate` cu coloanele `rcm_name`, `rcm_email`, `rcm_phone`, `rcm_score` (whole number 0–100), `rcm_status` (choice), formularul principal *Information* și aplicația model-driven *Recruitment CRM*.
- Soluția `RecruitmentCRM` (publisher `recruitmentlab`, prefix `rcm`) în `RCM-DEV`.
- Valorile choice `rcm_status` (prefix 10500):

| Etichetă | Valoare |
|---|---|
| New | 105000000 |
| Screening | 105000001 |
| Interview | 105000002 |
| Approved | 105000003 |
| Rejected | 105000004 |

> Dacă ai creat valorile în altă ordine, verifică-le în *Tables → Candidate → Columns → Status → Choices* și ajustează constantele din cod.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Client API object model, evenimente de formular, execution context, API-uri depreciate, async handlers |
| Laborator | 150 min | Proiect TypeScript + esbuild, `candidate.form.ts`, încărcare web resource, înregistrare handler-e, testare |
| Testare și întrebări | 60 min | Checklist de verificare + [testul zilei](../teste/ziua-11-test.md) |
| Recapitulare | 30 min | Sumar, notițe în `exam-prep/greseli/` |

---

## 1. Teorie (90 min)

### 1.1 Module Learn de parcurs

- *Build professional Power Apps experiences* → modulul despre logica client-side în model-driven apps (Client API, evenimente, web resources).
- Documentația *Client API reference for model-driven apps*: secțiunile **Execution context**, **Form context**, **Events in forms and grids**, **Important changes (deprecations) coming**.
- *Web resources*: tipuri (JScript, HTML, CSS, PNG, SVG, RESX etc.) și reguli de denumire.

### 1.2 Modelul de obiecte Client API

```
Xrm (global)                          executionContext (parametru handler)
├── Xrm.WebApi        (date, Ziua 12)     ├── getFormContext()  ──► formContext
├── Xrm.Navigation    (dialoguri, forms)  ├── getEventSource()       ├── data
├── Xrm.Utility       (getGlobalContext,  ├── getEventArgs()  (OnSave│   ├── entity  (getId, getEntityName,
│                      progress, etc.)    │                   etc.)│   │            save, attributes)
├── Xrm.Device / Xrm.Encoding / Xrm.App   ├── getDepth()             │   ├── process
└── Xrm.Panel (depreciat→ side panes)     └── setSharedVariable()    │   ├── refresh(save) / save()
                                                                     │   └── isValid()
                                                                     ├── ui
                                                                     │   ├── tabs → sections → controls
                                                                     │   ├── setFormNotification / clear...
                                                                     │   ├── controls, formSelector
                                                                     │   └── close(), getFormType()
                                                                     ├── getAttribute(name)  (shortcut)
                                                                     └── getControl(name)    (shortcut)
```

**Distincția cheie: attribute vs control.**

- **Attribute** = datele (coloana din înregistrare): `getValue()`, `setValue()`, `setRequiredLevel()`, `getIsDirty()`, `addOnChange()`, `fireOnChange()`, `setSubmitMode()`.
- **Control** = reprezentarea vizuală pe formular: `setVisible()`, `setDisabled()`, `setLabel()`, `setNotification()`, `clearNotification()`, `addNotification()`, `setFocus()`.
- Un attribute poate avea **mai multe controale** (aceeași coloană în header și în body). `formContext.getControl("rcm_score")` întoarce primul; în header numele este `header_rcm_score`. Pentru toate: `formContext.getAttribute("rcm_score").controls.forEach(...)`.

> Capcană de examen: `setRequiredLevel` este pe **attribute** (valorile `"none"`, `"required"`, `"recommended"`), `setVisible` și `setDisabled` sunt pe **control**.

### 1.3 Evenimentele formularului

| Eveniment | Unde se înregistrează | Când rulează | Note |
|---|---|---|---|
| **OnLoad** (form) | Form properties → Events → On Load | La încărcarea formularului și după salvare (refresh date) | `formContext.ui.getFormType()` → 1 = Create, 2 = Update, 3 = Read Only, 4 = Disabled |
| **OnLoad** (data) | `formContext.data.addOnLoad(handler)` | La fiecare reîncărcare a datelor (inclusiv după save) | Util pentru logica ce trebuie re-aplicată |
| **OnChange** (coloană) | Proprietățile coloanei → Events → On Change | Când valoarea se schimbă **și** controlul pierde focusul, sau la `fireOnChange()` | `setValue()` din cod **nu** declanșează OnChange automat |
| **OnSave** | Form properties → Events → On Save | Înainte de salvare (manuală, auto-save, Save & Close etc.) | `getEventArgs().preventDefault()`, `getSaveMode()` |
| **PostSave** | `formContext.data.entity.addOnPostSave(handler)` | După ce salvarea s-a terminat (succes sau eșec) | `getEventArgs().getIsSaveSuccess()` |
| **TabStateChange** | Tab properties → Events | La expand/collapse al unui tab | |
| **OnReadyStateComplete** | Web resource / iframe | Când conținutul iframe-ului e încărcat | |

### 1.4 Execution context și „Pass execution context as first parameter”

Când înregistrezi un handler în form designer bifezi **Pass execution context as first parameter**. Platforma apelează funcția ta astfel:

```
RcmCandidate.onLoad(executionContext, <parametri opționali separați prin virgulă>)
```

- `executionContext.getFormContext()` → formContext (singura cale recomandată de a ajunge la formular).
- Dacă uiți bifa, primul parametru este `undefined` → `Cannot read properties of undefined (reading 'getFormContext')`.
- Pentru handler-e adăugate din cod (`addOnChange`), contextul se pasează **automat**.
- **Grid-uri editabile** și **ribbon/commands** folosesc același concept (PrimaryControl → formContext în comandă — Ziua 12).

### 1.5 Notificări

| Tip | API | Unde apare |
|---|---|---|
| Form-level | `formContext.ui.setFormNotification(message, level, uniqueId)` / `clearFormNotification(uniqueId)` | Bară sus pe formular; `level` = `"ERROR"`, `"WARNING"`, `"INFO"` |
| Control-level | `control.setNotification(message, uniqueId)` / `control.clearNotification(uniqueId)` | Sub control, cu icon roșu. **Blochează salvarea** cât timp e afișată |
| Control-level cu acțiuni | `control.addNotification({ messages, notificationLevel: "ERROR" \| "RECOMMENDATION", uniqueId, actions })` | Bec (recommendation) cu buton de acțiune |
| Global (app-level) | `Xrm.App.addGlobalNotification(...)` | Bară în aplicație, nu doar pe formular |

> Capcană: `control.setNotification` cu mesaj de eroare împiedică salvarea până la `clearNotification`. Este un mecanism de validare, nu doar decorativ.

### 1.6 OnSave: anularea salvării și async handlers

```ts
export function onSave(ctx: Xrm.Events.SaveEventContext) {
  const args = ctx.getEventArgs();
  if (scoreInvalid) {
    args.preventDefault();            // anulează salvarea
  }
  // args.getSaveMode(): 1 = Save, 2 = Save and Close, 59 = Save and New, 70 = AutoSave, ...
}
```

**Async OnLoad / OnSave:**

- Implicit, platforma **nu așteaptă** promisiunile returnate din OnLoad/OnSave.
- În **App designer → Settings → Features** (sau *Upcoming*, în funcție de versiune) activezi **Async onload handler** și **Async save handler**. Apoi, dacă handler-ul returnează un `Promise`, platforma **îl așteaptă**.
- **Timeout: 10 secunde.** Dacă promisiunea nu se rezolvă în 10 s, platforma continuă (load) sau salvarea continuă/afișează eroare de timeout — nu te baza pe operații lungi.
- Pentru OnSave async: `preventDefault()` trebuie apelat **sincron** dacă vrei să anulezi imediat; pattern-ul oficial pentru validare async este să returnezi un Promise care se **respinge** (reject) → salvarea este anulată (cu setarea activă), sau `preventDefaultOnError()`. Verifică documentația *Asynchronous event handler support* pentru comportamentul exact în versiunea curentă.
- Alternativa clasică (fără setare): anulezi sincron cu `preventDefault()`, faci verificarea async, apoi apelezi `formContext.data.save()` explicit — atenție la buclă infinită (folosește un flag).

### 1.7 API-uri depreciate (memorează tabelul)

| Depreciat | Înlocuitor |
|---|---|
| `Xrm.Page` (și `Xrm.Page.data`, `Xrm.Page.ui`) | `executionContext.getFormContext()` |
| `Xrm.Page.context` / `GetGlobalContext` din formular | `Xrm.Utility.getGlobalContext()` |
| `context.getServerUrl()` | `getGlobalContext().getClientUrl()` |
| `Xrm.Utility.alertDialog` / `confirmDialog` | `Xrm.Navigation.openAlertDialog` / `openConfirmDialog` |
| `Xrm.Utility.openEntityForm`, `openQuickCreate`, `openWebResource` | `Xrm.Navigation.openForm`, `openForm` (quick create), `navigateTo` / `openWebResource` |
| `Xrm.Mobile.offline` | `Xrm.WebApi.offline` |
| `userSettings.securityRoles` (`getUserRoles`) | `userSettings.roles` (colecție cu id + name) |
| `parent.Xrm` dintr-un HTML web resource | Pasare explicită: `control.getContentWindow()` + funcție de init |
| `addOnKeyPress`, `removeOnKeyPress`, `fireOnKeyPress` | Nu au înlocuitor direct — evită |
| `Xrm.Panel` | Side panes: `Xrm.App.sidePanes` |
| Ribbon `isNaturalInteraction`, `getDataXml`, `getFetchXml` pe grid, `getEntityMetadata` sincron | Alternative din documentația *Important changes (deprecations)* |
| JavaScript `window.alert`, manipulare DOM | **Nesuportat**: nu accesa DOM-ul formularului |

> Regula de examen: **orice acces la DOM-ul formularului este nesuportat.** Scripturile folosesc doar Client API.

### 1.8 Web resources: denumire și încărcare

- Numele web resource-ului include prefixul publisher-ului și, prin convenție, „foldere virtuale”: `rcm_/js/candidate.form.js`. Slash-urile sunt doar parte din nume, nu foldere reale, dar ajută la căi relative între HTML/JS/CSS.
- Tipul: **Script (JScript)**. Limită de mărime: setarea *Set file size limit for attachments* afectează și web resource-urile (implicit ~5 MB).
- După încărcare/modificare: **Publish** (web resource-ul sau *Publish all customizations*). Formularul folosește întotdeauna **versiunea publicată**; browserul poate cache-ui — URL-ul conține un token de versiune care se schimbă la publicare.
- Dependențe: în form properties poți adăuga **Dependent libraries** sau, la nivel de web resource, *Dependencies* (alte web resources/coloane) ca să fie incluse în soluție și încărcate.

### 1.9 De ce TypeScript + bundler

```
src/webresources/ts/candidate.form.ts ──(tsc --noEmit: verificare tipuri)──┐
                                       └─(esbuild --bundle --format=iife  ──┴─► src/webresources/js/candidate.form.js
                                           --global-name=RcmCandidate)          (încărcat ca rcm_/js/candidate.form.js)
```

- Formularul cere un nume de funcție **global accesibil** (ex. `RcmCandidate.onLoad`). Un bundler cu `format=iife` și `global-name` produce exact acest lucru: un singur obiect global cu funcțiile exportate.
- Alternativa „clasică” fără bundler: `namespace` TypeScript + `tsc` cu `"module": "none"` și `outFile`. Funcționează, dar nu poți importa module npm; bundler-ul e varianta modernă.
- `@types/xrm` oferă tipurile pentru `Xrm.*` (comunitate, DefinitelyTyped). Nu sunt publicate de Microsoft, deci pot întârzia față de API-urile noi.

---

## 2. Setări și instalări

### 2.1 Unelte locale

| Unealtă | Versiune | Comandă / verificare | De ce |
|---|---|---|---|
| Node.js LTS | 22.x sau 24.x | `node -v`, `npm -v` | Rulează TypeScript și esbuild |
| TypeScript | 5.x (local în proiect) | `npx tsc -v` | Verificare tipuri |
| `@types/xrm` | ultima (9.x) | `npm ls @types/xrm` | IntelliSense pentru Client API |
| esbuild | 0.2x (local) | `npx esbuild --version` | Bundle IIFE într-un singur fișier |
| VS Code | ultima | — | Editor; opțional extensia *Power Platform Tools* |
| Fiddler Classic / Fiddler Everywhere (opțional) | ultima | — | AutoResponder pentru înlocuirea scriptului la runtime |

Instalare Node (Windows, dacă lipsește):

```powershell
winget install OpenJS.NodeJS.LTS
node -v   # v22.x sau v24.x
```

### 2.2 Setări în environment și aplicație

1. **Async handlers** (pentru exercițiul 3.7):
   - make.powerapps.com → environment `RCM-DEV` → *Solutions* → `RecruitmentCRM` → aplicația *Recruitment CRM* → **Edit** (App designer).
   - **Settings** (iconul roată) → **Features** → activează **Async onload handler** și **Async save handler** → *Save* → *Publish*.
   - **De ce:** fără setare, Promise-urile returnate sunt ignorate și logica async nu blochează formularul/salvarea.
   - **Verificare:** handler-ul async din laborator afișează notificarea *după* finalizarea apelului, iar salvarea așteaptă rezultatul.
   - Notă: setarea este per **aplicație** (app setting), nu per environment. Denumirea exactă a toggle-ului se poate schimba — verifică în documentație.
2. **Nu este nevoie de nicio setare în Power Platform admin center** pentru web resources JS clasice.
3. **Browser:** folosește un profil separat (Edge/Chrome) pentru `RCM-DEV`, cu DevTools deschis și *Disable cache* bifat în tab-ul Network când testezi.

### 2.3 Inițializarea proiectului TypeScript

```powershell
cd C:\roweb\DynamicGit\Learn\src\webresources
npm init -y
npm install --save-dev typescript @types/xrm esbuild
```

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Structura folderelor (5 min)

```
src/webresources/
├── package.json
├── tsconfig.json
├── ts/
│   ├── constants.ts
│   └── candidate.form.ts
├── js/                      # output (nu edita manual)
└── html/                    # Ziua 12
```

### Pasul 2 — `tsconfig.json` (10 min)

Fișier: `src/webresources/tsconfig.json`

```json
{
  "compilerOptions": {
    "target": "ES2020",
    "lib": ["ES2020", "DOM"],
    "module": "ES2020",
    "moduleResolution": "bundler",
    "strict": true,
    "noEmit": true,
    "types": ["xrm"],
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true
  },
  "include": ["ts/**/*.ts"]
}
```

- `noEmit: true`: `tsc` doar verifică tipurile; **esbuild** produce JS-ul.
- `target: ES2020`: Unified Interface rulează în browsere moderne (Edge/Chrome/Safari/Firefox actuale) → `async/await`, optional chaining sunt sigure.
- `types: ["xrm"]`: încarcă global namespace-ul `Xrm`.

### Pasul 3 — scripturi npm (5 min)

În `package.json`, înlocuiește secțiunea `scripts`:

```json
"scripts": {
  "typecheck": "tsc -p tsconfig.json",
  "build:candidate": "esbuild ts/candidate.form.ts --bundle --format=iife --global-name=RcmCandidate --target=es2020 --outfile=js/candidate.form.js",
  "build": "npm run typecheck && npm run build:candidate",
  "build:dev": "esbuild ts/candidate.form.ts --bundle --format=iife --global-name=RcmCandidate --target=es2020 --sourcemap=inline --outfile=js/candidate.form.js",
  "watch": "esbuild ts/candidate.form.ts --bundle --format=iife --global-name=RcmCandidate --target=es2020 --sourcemap=inline --outfile=js/candidate.form.js --watch"
}
```

- `--global-name=RcmCandidate` → în fișierul final apare `var RcmCandidate = (() => { ... return { onLoad, onStatusChange, ... } })();`.
- Funcțiile exportate din modul devin proprietăți: în form designer vei scrie `RcmCandidate.onLoad`.
- `build:dev` adaugă source map inline → în DevTools vezi codul TypeScript original.

### Pasul 4 — constante (10 min)

Fișier: `src/webresources/ts/constants.ts`

```ts
export const Columns = {
  name: "rcm_name",
  email: "rcm_email",
  phone: "rcm_phone",
  score: "rcm_score",
  status: "rcm_status",
} as const;

export const CandidateStatus = {
  New: 105000000,
  Screening: 105000001,
  Interview: 105000002,
  Approved: 105000003,
  Rejected: 105000004,
} as const;

export const FormType = {
  Create: 1,
  Update: 2,
  ReadOnly: 3,
  Disabled: 4,
  BulkEdit: 6,
} as const;

export const NotificationIds = {
  scoreRange: "rcm_score_range",
  lowScore: "rcm_low_score",
  emailMissing: "rcm_email_missing",
  approvedInfo: "rcm_approved_info",
} as const;
```

### Pasul 5 — scriptul formularului (40 min)

Fișier: `src/webresources/ts/candidate.form.ts`

```ts
import { Columns, CandidateStatus, FormType, NotificationIds } from "./constants";

/* ---------- helpers ---------- */

function getStatus(fc: Xrm.FormContext): number | null {
  return fc.getAttribute<Xrm.Attributes.OptionSetAttribute>(Columns.status)?.getValue() ?? null;
}

function getScore(fc: Xrm.FormContext): number | null {
  return fc.getAttribute<Xrm.Attributes.NumberAttribute>(Columns.score)?.getValue() ?? null;
}

/** Aplică vizibilitate + obligativitate în funcție de status. */
function applyStatusRules(fc: Xrm.FormContext): void {
  const status = getStatus(fc);
  const scoreAttr = fc.getAttribute<Xrm.Attributes.NumberAttribute>(Columns.score);
  const emailAttr = fc.getAttribute<Xrm.Attributes.StringAttribute>(Columns.email);

  // Scorul este relevant doar din Interview încolo
  const scoreRelevant =
    status === CandidateStatus.Interview ||
    status === CandidateStatus.Approved ||
    status === CandidateStatus.Rejected;

  // Toate controalele legate de rcm_score (body + header, dacă există)
  scoreAttr?.controls.forEach((c) => (c as Xrm.Controls.StandardControl).setVisible(scoreRelevant));
  scoreAttr?.setRequiredLevel(scoreRelevant ? "required" : "none");

  // Email obligatoriu de la Screening încolo
  emailAttr?.setRequiredLevel(status !== null && status !== CandidateStatus.New ? "required" : "recommended");

  // Tab-ul „Evaluation” vizibil doar dacă scorul e relevant (numele tab-ului îl setezi în form designer)
  const evalTab = fc.ui.tabs.get("tab_evaluation");
  evalTab?.setVisible(scoreRelevant);

  // Notificare informativă pentru candidați aprobați
  if (status === CandidateStatus.Approved) {
    fc.ui.setFormNotification("Candidatul este aprobat. Modificările de scor necesită justificare.", "INFO", NotificationIds.approvedInfo);
  } else {
    fc.ui.clearFormNotification(NotificationIds.approvedInfo);
  }
}

/** Validează intervalul scorului; întoarce true dacă e valid. */
function validateScore(fc: Xrm.FormContext): boolean {
  const score = getScore(fc);
  const ctrl = fc.getControl<Xrm.Controls.NumberControl>(Columns.score);
  if (!ctrl) return true;

  if (score !== null && (score < 0 || score > 100)) {
    ctrl.setNotification("Scorul trebuie să fie între 0 și 100.", NotificationIds.scoreRange);
    return false;
  }
  ctrl.clearNotification(NotificationIds.scoreRange);

  if (score !== null && score < 40) {
    fc.ui.setFormNotification(`Scor scăzut (${score}). Verifică înainte de a avansa candidatul.`, "WARNING", NotificationIds.lowScore);
  } else {
    fc.ui.clearFormNotification(NotificationIds.lowScore);
  }
  return true;
}

/* ---------- handler-e exportate (devin RcmCandidate.xxx) ---------- */

/** Form OnLoad — înregistrat cu „Pass execution context as first parameter”. */
export function onLoad(executionContext: Xrm.Events.EventContext): void {
  const fc = executionContext.getFormContext();
  const formType = fc.ui.getFormType();

  if (formType === FormType.Create) {
    // Valoare implicită pentru înregistrări noi
    const statusAttr = fc.getAttribute<Xrm.Attributes.OptionSetAttribute>(Columns.status);
    if (statusAttr && statusAttr.getValue() === null) {
      statusAttr.setValue(CandidateStatus.New);
      // setValue NU declanșează OnChange; dacă vrei, apelează explicit:
      statusAttr.fireOnChange();
    }
  }

  // Handler adăugat din cod: contextul vine automat
  fc.getAttribute(Columns.score)?.addOnChange(onScoreChange);

  applyStatusRules(fc);
  validateScore(fc);

  // Exemplu context global (înlocuitorul lui Xrm.Page.context)
  const gc = Xrm.Utility.getGlobalContext();
  console.debug(`[rcm] user=${gc.userSettings.userName} entity=${fc.data.entity.getEntityName()} id=${fc.data.entity.getId()}`);
}

/** OnChange pe rcm_status — înregistrat în form designer. */
export function onStatusChange(executionContext: Xrm.Events.EventContext): void {
  applyStatusRules(executionContext.getFormContext());
}

/** OnChange pe rcm_score — adăugat din onLoad cu addOnChange. */
export function onScoreChange(executionContext: Xrm.Events.EventContext): void {
  validateScore(executionContext.getFormContext());
}

/** Form OnSave — validare sincronă cu preventDefault. */
export function onSave(executionContext: Xrm.Events.SaveEventContext): void {
  const fc = executionContext.getFormContext();
  const args = executionContext.getEventArgs();

  if (!validateScore(fc)) {
    args.preventDefault();
    return;
  }

  const status = getStatus(fc);
  const email = fc.getAttribute<Xrm.Attributes.StringAttribute>(Columns.email)?.getValue();
  if (status === CandidateStatus.Approved && !email) {
    fc.ui.setFormNotification("Un candidat aprobat trebuie să aibă email.", "ERROR", NotificationIds.emailMissing);
    args.preventDefault();
    return;
  }
  fc.ui.clearFormNotification(NotificationIds.emailMissing);

  // 70 = AutoSave: poți evita logică grea la auto-save
  if (args.getSaveMode() === 70) {
    console.debug("[rcm] auto-save");
  }
}

/**
 * Form OnSave ASYNC — necesită „Async save handler” activat în app settings.
 * Verifică dacă există alt candidat cu același email. Timeout platformă: 10 s.
 */
export async function onSaveCheckDuplicateEmail(executionContext: Xrm.Events.SaveEventContext): Promise<void> {
  const fc = executionContext.getFormContext();
  const email = fc.getAttribute<Xrm.Attributes.StringAttribute>(Columns.email)?.getValue();
  if (!email) return;

  const currentId = fc.data.entity.getId().replace(/[{}]/g, "");
  let filter = `rcm_email eq '${email.replace(/'/g, "''")}'`;
  if (currentId) filter += ` and rcm_candidateid ne ${currentId}`;

  const result = await Xrm.WebApi.retrieveMultipleRecords("rcm_candidate", `?$select=rcm_name&$filter=${filter}&$top=1`);
  if (result.entities.length > 0) {
    fc.ui.setFormNotification(`Există deja candidatul „${result.entities[0].rcm_name}” cu acest email.`, "ERROR", "rcm_dup_email");
    // Cu async save handler activ, respingerea promisiunii anulează salvarea
    throw new Error("Duplicate email");
  }
  fc.ui.clearFormNotification("rcm_dup_email");
}
```

> Notă: `rcm_email` este alternate key (Ziua 2), deci Dataverse oricum respinge duplicatele la server. Verificarea client-side oferă doar un mesaj prietenos înainte de round-trip. **Validarea autoritară rămâne server-side** (plugin / key) — idee frecventă la examen.

### Pasul 6 — build (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\webresources
npm run build
# verifică:
Get-Content .\js\candidate.form.js -TotalCount 5
```

Trebuie să vezi `var RcmCandidate = (() => {` la început. Dacă `tsc` raportează erori, corectează-le înainte (ex. tipuri generice lipsă în versiuni mai vechi de `@types/xrm`; poți face cast `as Xrm.Attributes.OptionSetAttribute`).

### Pasul 7 — pregătește formularul (10 min)

1. make.powerapps.com → `RCM-DEV` → *Solutions* → `RecruitmentCRM` → *Tables* → **Candidate** → *Forms* → **Information** (Main).
2. Adaugă un tab nou *Evaluation*; în proprietăți setează **Name** = `tab_evaluation`. Mută `rcm_score` în acest tab (păstrează-l și în header, opțional, pentru a vedea `controls.forEach`).
3. *Save* (nu publica încă).

### Pasul 8 — încarcă web resource-ul (10 min)

1. În soluția `RecruitmentCRM`: **New → More → Web resource**.
2. *Display name*: `Candidate form script`; *Name*: `rcm_/js/candidate.form.js` (prefixul `rcm_` e adăugat automat; tu scrii `/js/candidate.form.js` dacă UI-ul afișează deja prefixul).
3. *Type*: **JavaScript (JS)**; *Upload file*: `src/webresources/js/candidate.form.js`.
4. *Save*.

### Pasul 9 — înregistrează handler-ele (15 min)

În form designer (*Information*):

1. Panoul din dreapta (formular selectat) → **Events** → **On Load** → **+ Event Handler**:
   - *Library*: **Add library** → caută `rcm_/js/candidate.form.js` → *Add*.
   - *Function*: `RcmCandidate.onLoad`.
   - Bifează **Enabled** și **Pass execution context as first parameter**.
2. Tot la nivel de formular → **On Save** → **+ Event Handler** → `RcmCandidate.onSave` (cu execution context).
3. Opțional, un al doilea handler OnSave: `RcmCandidate.onSaveCheckDuplicateEmail` (după ce ai activat *Async save handler*).
4. Selectează câmpul **Status** → *Events* → **On Change** → `RcmCandidate.onStatusChange` (cu execution context).
5. **Save and publish**.

> `onScoreChange` **nu** se înregistrează în designer — este adăugat din cod în `onLoad` cu `addOnChange`. Dacă îl înregistrezi și în designer, va rula de două ori.

### Pasul 10 — test rapid (10 min)

1. Deschide aplicația *Recruitment CRM* → **Candidates** → **New**.
   - Status trebuie să fie *New*, tab-ul *Evaluation* ascuns, email *recommended*.
2. Schimbă statusul la *Interview* → tab-ul apare, scorul devine obligatoriu.
3. Introdu scor `30` → apare warning „Scor scăzut”.
4. Introdu scor `150` → (dacă coloana permite max 100, platforma validează oricum; pentru test, verifică doar notificarea pe control) → încearcă *Save* → salvarea e blocată.
5. Status *Approved*, golește email → *Save* → notificare ERROR, salvarea anulată.

### Pasul 11 — depanare fără republicare (20 min)

**Varianta A — DevTools (breakpoints):**

1. Rulează `npm run build:dev` (source map inline), reîncarcă web resource-ul și publică o dată.
2. F12 → *Sources* → Ctrl+P → `candidate.form.ts` → pune breakpoint în `applyStatusRules`.
3. Alternativ, adaugă temporar `debugger;` în cod.

**Varianta B — Local Overrides (Chrome/Edge):**

1. F12 → *Sources* → *Overrides* → *Select folder for overrides* → alege un folder local.
2. În *Network*, găsește request-ul `.../WebResources/rcm_/js/candidate.form.js` → click dreapta → **Override content**.
3. Editează sau înlocuiește conținutul cu fișierul nou din `src/webresources/js/` și reîncarcă formularul — browserul servește fișierul local.

**Varianta C — Fiddler AutoResponder:**

1. Fiddler → *AutoResponder* → *Enable rules* + *Unmatched requests passthrough*.
2. Regulă: `regex:(?inx).+/WebResources/rcm_/js/candidate\.form\.js.*$` → răspuns: calea locală `C:\roweb\DynamicGit\Learn\src\webresources\js\candidate.form.js`.
3. Activează decriptarea HTTPS în Fiddler (certificat root) și golește cache-ul.
4. Rulează `npm run watch`: fiecare salvare a fișierului TS regenerează JS-ul, iar browserul îl primește la refresh.

> URL-ul web resource-ului conține un segment de versiune de tipul `/%7B6389...%7D/WebResources/...`. Regex-ul trebuie să ignore acest segment.

**La final:** când codul e stabil, încarcă versiunea finală (`npm run build`, fără source map) în web resource și **publică**. AutoResponder/Overrides afectează doar browserul tău.

### Pasul 12 — commit (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn
@"
node_modules/
"@ | Out-File -Append -Encoding utf8 .gitignore
git add src/webresources docs
git commit -m "Ziua 11: candidate form script (TypeScript + esbuild)"
```

> Fișierul compilat `js/candidate.form.js` îl poți versiona (e artefactul încărcat) sau îl poți regenera în CI; alege o variantă și fii consecvent. Pentru acest plan îl versionăm, ca să poată fi împachetat în soluție.

---

## 4. Testare și verificare (60 min)

- [ ] `npm run build` rulează fără erori; `js/candidate.form.js` începe cu `var RcmCandidate =`.
- [ ] Web resource-ul `rcm_/js/candidate.form.js` există în soluția `RecruitmentCRM` și este publicat.
- [ ] OnLoad, OnSave (form) și OnChange (Status) sunt înregistrate cu *Pass execution context as first parameter*.
- [ ] La Create, statusul implicit e *New*; tab-ul `tab_evaluation` e ascuns.
- [ ] Schimbarea statusului actualizează vizibilitatea și required level imediat.
- [ ] Notificarea pe controlul `rcm_score` blochează salvarea; dispare după corectare.
- [ ] Form notification INFO/WARNING/ERROR apar și dispar corect (`uniqueId` diferit pentru fiecare).
- [ ] OnSave anulează salvarea pentru *Approved* fără email.
- [ ] (Opțional) Async save handler activ: duplicatul de email afișează eroarea și salvarea nu are loc.
- [ ] Codul **nu** conține `Xrm.Page`, `parent.Xrm`, `document.getElementById` sau alte accese DOM.
- [ ] Ai reușit cel puțin o depanare cu breakpoint în TypeScript (source map).
- [ ] Ai rezolvat [testul zilei](../teste/ziua-11-test.md) cu minimum 80%.

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză probabilă | Rezolvare |
|---|---|---|
| `RcmCandidate is not defined` | Lipsă `--global-name`, alt nume în designer, sau librăria nu e adăugată în *Form libraries* | Verifică începutul fișierului JS și numele funcției `RcmCandidate.onLoad` (case-sensitive) |
| `Cannot read properties of undefined (reading 'getFormContext')` | Nu ai bifat *Pass execution context as first parameter* | Bifează, salvează, publică |
| Modificările nu apar | Web resource nepublicat sau cache browser | *Publish*, hard refresh (Ctrl+F5), *Disable cache* în DevTools |
| `getAttribute(...)` întoarce `null` | Coloana nu este pe formular (Client API vede doar coloanele de pe formular) | Adaugă coloana (poate fi ascunsă) sau folosește Xrm.WebApi pentru citire |
| OnChange nu rulează după `setValue` | Comportament by design | Apelează `attribute.fireOnChange()` |
| Handler rulează de două ori | Înregistrat și în designer și cu `addOnChange` | Păstrează o singură înregistrare |
| Async OnSave ignorat | Setarea *Async save handler* dezactivată în app | Activează în App designer → Settings → Features |
| Async handler „sare” după 10 s | Timeout platformă | Operații scurte; logica grea mută-o pe server (plugin/Custom API) |
| Scriptul nu rulează în Quick Create | Quick Create are formular separat | Înregistrează handler-ele și pe formularul Quick Create |
| Eroare `ReferenceError: exports is not defined` | Ai compilat cu `tsc` ca CommonJS și ai încărcat direct | Folosește esbuild IIFE sau `module: none` + namespace |

## 6. Extensii opționale

1. **`addNotification` cu acțiune:** pe `rcm_phone`, dacă numărul nu începe cu `+`, afișează o recomandare cu acțiunea „Adaugă +40” care face `setValue`.
2. **`formContext.data.entity.addOnPostSave`:** după salvare reușită, afișează un `Xrm.App.addGlobalNotification` temporar.
3. **Parametri în handler:** înregistrează `RcmCandidate.onLoad` cu parametrul `"debug"` în câmpul *Parameters* și citește-l ca al doilea argument al funcției.
4. **Business rule vs JavaScript:** reimplementează regula „email obligatoriu de la Screening” ca business rule și compară (business rules rulează și pe server dacă scope = Entity; JS doar pe client).
5. **Teste unitare** cu un mock minimal de `Xrm` (ex. biblioteca comunitară `xrm-mock`) pentru `applyStatusRules`.

## 7. Sumar — ce trebuie reținut

- Handler-ele primesc **execution context** doar dacă bifezi *Pass execution context as first parameter*; formularul îl obții cu `executionContext.getFormContext()`.
- `Xrm.Page` este **depreciat**; contextul global se obține cu `Xrm.Utility.getGlobalContext()`, URL-ul cu `getClientUrl()`.
- **Attribute** = date (`getValue`, `setValue`, `setRequiredLevel`, `addOnChange`, `fireOnChange`); **control** = UI (`setVisible`, `setDisabled`, `setNotification`, `setLabel`).
- `setValue()` **nu** declanșează OnChange — folosește `fireOnChange()` când e necesar.
- `control.setNotification()` blochează salvarea până la `clearNotification()`; `ui.setFormNotification(msg, "ERROR"|"WARNING"|"INFO", id)` este doar informativ.
- Anularea salvării: `executionContext.getEventArgs().preventDefault()` în OnSave; `getSaveMode()` identifică tipul salvării (ex. 70 = AutoSave).
- **Async OnLoad/OnSave** se activează per aplicație (App designer → Settings → Features); platforma așteaptă Promise-ul maximum **10 secunde**.
- `formContext.ui.getFormType()`: 1 Create, 2 Update, 3 Read Only, 4 Disabled.
- Client API vede **doar coloanele prezente pe formular**; pentru altele folosești Xrm.WebApi.
- Tab-uri/secțiuni: `formContext.ui.tabs.get("name").sections.get("name").setVisible(false)`.
- Web resources: nume cu prefix (`rcm_/js/candidate.form.js`), trebuie **publicate**; formularul folosește versiunea publicată.
- Manipularea DOM-ului și `parent.Xrm` sunt **nesuportate**.
- TypeScript + `@types/xrm` + bundler IIFE (`--global-name`) = un singur fișier JS cu un namespace global.
- Depanare rapidă: source maps + DevTools, Local Overrides sau Fiddler AutoResponder (fără republicare).
- Validarea **autoritară** rămâne server-side (plugin, alternate key); scriptul client e pentru UX.
