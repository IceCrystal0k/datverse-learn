# Ziua 12 — Xrm.WebApi din JavaScript și modern commanding

> Săptămâna 3 · ~5,5 h · Traseu Microsoft Learn: *Build professional Power Apps experiences* → logica client-side (Xrm.WebApi, Xrm.Navigation) și *Customize the command bar* (command designer) · Test: [ziua-12-test.md](../teste/ziua-12-test.md)

---

## Obiectivele zilei

1. Să folosești **Xrm.WebApi** pentru CRUD: `retrieveRecord`, `retrieveMultipleRecords` (OData **și** FetchXML), `createRecord`, `updateRecord`, `deleteRecord`.
2. Să apelezi Custom API-ul `rcm_ApproveApplication` cu `Xrm.WebApi.online.execute` și un request cu **`getMetadata()`** corect; să cunoști `executeMultiple`.
3. Să înțelegi diferența **online vs offline** (`Xrm.WebApi.online`, `Xrm.WebApi.offline`, `isAvailableOffline`).
4. Să folosești **Xrm.Navigation**: `openConfirmDialog`, `openAlertDialog`, `openErrorDialog`, `navigateTo` (HTML web resource sau custom page în dialog) și **Xrm.Utility.showProgressIndicator**.
5. Să creezi comenzi moderne în **command designer**: acțiune JavaScript (library + function + parametri `PrimaryControl` / `SelectedControl...`), vizibilitate cu **Power Fx**; să știi când mai apare *Ribbon Workbench* (comenzi clasice).
6. Să scrii cod `async/await` cu **error handling** corect (try/catch/finally, mesaje pentru utilizator, închiderea progress indicator).

## Prerechizite

- Ziua 11: proiectul `src/webresources` (TypeScript + esbuild) funcțional.
- Ziua 9: Custom API `rcm_ApproveApplication` (unbound, input `ApplicationId` Edm.Guid, output `ApprovalStatus` string) înregistrat și testat din Postman.
- Tabela `rcm_application` cu `rcm_candidateid`, `rcm_jobopeningid`, `rcm_stage`, `rcm_approvalstatus` (Pending / Approved / Rejected).
- Valorile `rcm_approvalstatus` (verifică-le în environment):

| Etichetă | Valoare |
|---|---|
| Pending | 105000000 |
| Approved | 105000001 |
| Rejected | 105000002 |

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Xrm.WebApi, execute + getMetadata, Xrm.Navigation, command designer, Power Fx visibility |
| Laborator | 150 min | `candidate.commands.ts`, `application.commands.ts`, dialog HTML, două comenzi moderne |
| Testare și întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-12-test.md) |
| Recapitulare | 30 min | Sumar, jurnal greșeli |

---

## 1. Teorie (90 min)

### 1.1 Module și pagini de documentație

- *Xrm.WebApi (Client API reference)* — fiecare metodă are pagină proprie cu exemple.
- *Xrm.WebApi.online.execute* și *executeMultiple* — secțiunea despre obiectul request și `getMetadata`.
- *Xrm.Navigation* — `navigateTo`, `openConfirmDialog`, `openAlertDialog`, `openErrorDialog`, `openForm`, `openUrl`.
- *Modern commanding*: *Customize the command bar using command designer*, *Use Power Fx in commands*, *Use JavaScript in modern commands*.

### 1.2 Xrm.WebApi — harta metodelor

```
Xrm.WebApi
├── createRecord(entityLogicalName, data)                 → { entityType, id }
├── retrieveRecord(entityLogicalName, id, "?$select=...&$expand=...")
├── retrieveMultipleRecords(entityLogicalName, "?$select=...&$filter=..." | "?fetchXml=...", maxPageSize)
│                                                          → { entities[], nextLink? }
├── updateRecord(entityLogicalName, id, data)
├── deleteRecord(entityLogicalName, id)
├── isAvailableOffline(entityLogicalName)
├── online   → aceleași metode + execute(request), executeMultiple(requests)
└── offline  → aceleași metode CRUD pe baza de date offline (mobile offline)
```

Reguli importante:

- Primul argument este **logical name** (`"rcm_candidate"`), **nu** entity set name (`rcm_candidates`). Diferență față de Web API-ul HTTP din Ziua 5.
- Lookup-urile la create/update: `"rcm_CandidateId@odata.bind": "/rcm_candidates(<guid>)"` — numele din stânga este **navigation property** (de obicei Schema Name, sensibil la majuscule), dreapta folosește **entity set name**. Verifică numele exact în metadata (`$metadata` sau *Table → Relationships*).
- Filtrare după lookup: `_rcm_candidateid_value eq <guid>` (fără ghilimele, fără acolade).
- Valorile formatate (etichete choice, nume lookup) vin ca adnotări: `rcm_approvalstatus@OData.Community.Display.V1.FormattedValue`.
- Paginare: `maxPageSize` (al treilea parametru) + `nextLink`; pentru FetchXML folosești `page` și `paging-cookie` (adnotarea `@Microsoft.Dynamics.CRM.fetchxmlpagingcookie`).
- Toate metodele întorc **Promise** → `async/await`.

### 1.3 `execute` și `getMetadata()` pentru Custom API

`Xrm.WebApi.online.execute(request)` primește un obiect care are proprietățile parametrilor și o metodă `getMetadata()`:

```ts
const request = {
  ApplicationId: "6f1c...-guid",            // valoarea parametrului
  getMetadata: () => ({
    boundParameter: null,                    // null = unbound; "entity" = bound la o înregistrare
    parameterTypes: {
      ApplicationId: { typeName: "Edm.Guid", structuralProperty: 1 }
    },
    operationType: 0,                        // 0 = Action, 1 = Function, 2 = CRUD
    operationName: "rcm_ApproveApplication"  // unique name al Custom API
  })
};
const response = await Xrm.WebApi.online.execute(request);
if (response.ok) {
  const body = await response.json();        // { ApprovalStatus: "Approved", ... }
}
```

| `structuralProperty` | Semnificație |
|---|---|
| 0 | Unknown |
| 1 | PrimitiveType (string, Guid, int, bool…) |
| 2 | ComplexType |
| 3 | EnumerationType |
| 4 | Collection |
| 5 | EntityType (ex. `Target` pentru bound sau EntityReference) |

- **Bound** Custom API (legat de tabelă): `boundParameter: "entity"`, iar request-ul include `entity: { entityType: "rcm_application", id: "<guid>" }` și `parameterTypes.entity = { typeName: "mscrm.rcm_application", structuralProperty: 5 }`.
- **Function** (`operationType: 1`) = fără efecte secundare, apel GET; **Action** (`0`) = POST.
- `executeMultiple(requests)`: un array de request-uri trimise ca **batch**; un sub-array devine **change set** (tranzacțional — toate reușesc sau niciunul).
- `execute` este pe `Xrm.WebApi.online` (nu funcționează offline). Documentația recentă menționează și `Xrm.WebApi.execute` — verifică pagina de referință pentru disponibilitate în versiunea ta și în `@types/xrm`.

### 1.4 Online vs offline

- În clientul web, `Xrm.WebApi.createRecord(...)` lucrează online.
- În aplicația mobilă cu **mobile offline** activ, aceleași metode lucrează automat cu baza de date offline când dispozitivul e offline (dacă tabela face parte din offline profile).
- `Xrm.WebApi.offline.*` forțează baza locală; `Xrm.WebApi.online.*` forțează serverul.
- Custom API / acțiuni (`execute`) **necesită conexiune** — tratează eroarea și informează utilizatorul.
- `Xrm.WebApi.isAvailableOffline("rcm_candidate")` → `true` dacă tabela e în profilul offline.

### 1.5 Xrm.Navigation și Xrm.Utility

| API | Rezultat | Când |
|---|---|---|
| `openConfirmDialog({ title, text, confirmButtonLabel, cancelButtonLabel }, { width, height })` | Promise → `{ confirmed: boolean }` | Confirmare înaintea unei acțiuni |
| `openAlertDialog({ text, confirmButtonLabel })` | Promise rezolvat la închidere | Mesaj simplu |
| `openErrorDialog({ message, details, errorCode })` | Dialog de eroare standard | Erori neașteptate |
| `navigateTo(pageInput, navigationOptions)` | Promise rezolvat la închiderea dialogului | Deschide form, listă, **web resource** sau **custom page** inline sau în dialog |
| `openForm({ entityName, entityId, useQuickCreateForm })` | Deschide un formular | Navigare |
| `Xrm.Utility.showProgressIndicator(msg)` / `closeProgressIndicator()` | Overlay blocant | Operații de câteva secunde |

`navigateTo` — opțiuni cheie:

```ts
// HTML web resource în dialog
Xrm.Navigation.navigateTo(
  { pageType: "webresource", webresourceName: "rcm_/html/approve.dialog.html", data: "id=<guid>" },
  { target: 2, position: 1, width: { value: 480, unit: "px" }, height: { value: 320, unit: "px" }, title: "Aprobare" }
);
// target: 1 = inline, 2 = dialog; position: 1 = centrat, 2 = side (panou lateral)

// Custom page (canvas page în model-driven app)
Xrm.Navigation.navigateTo(
  { pageType: "custom", name: "rcm_approvalpage_xxxxx", entityName: "rcm_application", recordId: "<guid>" },
  { target: 2, position: 1, width: { value: 50, unit: "%" }, title: "Aprobare" }
);
```

- Pentru web resource, `data` ajunge în query string ca `?data=...` (codifică-l cu `encodeURIComponent`).
- Pentru custom page, `name` este **logical name** al paginii (îl vezi în soluție), iar pagina trebuie adăugată în aplicația model-driven.

### 1.6 Modern commanding (command designer)

```
App designer → Pages → <tabelă> → ⋮ → Edit command bar
        └── Alegi locația: Main grid | Main form | Subview (subgrid) | Associated view
              └── + New → Command
                    ├── Label, Icon, Tooltip
                    ├── Action: Run formula (Power Fx) | Run JavaScript
                    │      └── JavaScript: Library (web resource) + Function name + Parameters
                    │             ├── PrimaryControl            (form → formContext; grid → gridContext)
                    │             ├── SelectedControl           (controlul grid/subgrid curent)
                    │             ├── SelectedControlSelectedItemIds (array de GUID-uri)
                    │             ├── SelectedEntityTypeName, FirstPrimaryItemId, ...
                    │             └── String / Boolean / Number (valori fixe)
                    └── Visibility: Show | Show on condition from formula (Power Fx)
```

- **Power Fx în comenzi** (acțiune sau vizibilitate) creează automat o **component library** în soluție (`<app>_CommandLibrary`/similar) — trebuie inclusă în soluție la export. Prima utilizare poate cere confirmare.
- Formule de vizibilitate tipice:
  - pe formular: `Self.Selected.Item.'Approval Status' = 'Approval Status (Applications)'.Pending`
  - pe grid: `CountRows(Self.Selected.AllItems) = 1`
- Vizibilitatea Power Fx este evaluată **client-side**; nu e mecanism de securitate. Securitatea reală = roluri + validare server (plugin/Custom API).
- **Comenzile clasice** (ribbon, `RibbonDiffXml`) cu enable/display rules JavaScript (*Custom Rule*) se editau cu **Ribbon Workbench** (XrmToolBox). Modern commands le înlocuiesc pentru scenarii noi; le mai întâlnești în soluții existente sau pentru a ascunde butoane standard. Command designer poate afișa/ascunde și unele comenzi clasice.
- După modificări: **Save and Publish** în command designer.

### 1.7 Pattern async/await cu error handling

```ts
export async function approve(primaryControl: Xrm.FormContext): Promise<void> {
  try {
    const { confirmed } = await Xrm.Navigation.openConfirmDialog({ text: "Aprobi aplicația?" });
    if (!confirmed) return;
    Xrm.Utility.showProgressIndicator("Se aprobă...");
    // ... apel execute
  } catch (e: unknown) {
    const message = e instanceof Error ? e.message : (e as { message?: string })?.message ?? String(e);
    await Xrm.Navigation.openErrorDialog({ message });
  } finally {
    Xrm.Utility.closeProgressIndicator();      // ÎNTOTDEAUNA închis
  }
}
```

- Erorile din Xrm.WebApi au forma `{ errorCode, message, ... }` (nu neapărat `Error`), de aici extragerea defensivă a mesajului.
- Erorile aruncate de plugin cu `InvalidPluginExecutionException` ajung ca `message` în client — folosește mesaje prietenoase pe server.

---

## 2. Setări și instalări

### 2.1 Local

Nimic nou față de Ziua 11 (Node LTS, TypeScript, `@types/xrm`, esbuild). Verifică:

```powershell
cd C:\roweb\DynamicGit\Learn\src\webresources
npm ls typescript @types/xrm esbuild
```

### 2.2 Environment și aplicație

| Setare | Unde | De ce | Verificare |
|---|---|---|---|
| Custom API `rcm_ApproveApplication` activ | Soluția `RecruitmentCRM` → Custom APIs | Comanda îl apelează | Postman (Ziua 9) întoarce `ApprovalStatus` |
| Modern commanding | Implicit activ în aplicațiile Unified Interface | Command designer este disponibil în App designer | *Pages → Application → ⋮ → Edit command bar* apare |
| Component library pentru Power Fx | Creată automat la prima formulă | Formulele de vizibilitate au nevoie de ea | Apare în soluție ca *Component library* |
| Roluri | `RCM Sales Manager` trebuie să aibă privilegiu de execuție pe Custom API (dacă ai setat *Execute Privilege Name* în Ziua 9) și Write pe `rcm_application` | Altfel apelul eșuează cu eroare de privilegii | Test cu un user non-admin |

> Nu sunt necesare setări în Power Platform admin center pentru Xrm.WebApi sau modern commands.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — scripturi npm pentru noile fișiere (5 min)

Actualizează `src/webresources/package.json` → `scripts` (păstrează cele din Ziua 11):

```json
"build:candidateCommands": "esbuild ts/candidate.commands.ts --bundle --format=iife --global-name=RcmCandidateCommands --target=es2020 --outfile=js/candidate.commands.js",
"build:applicationCommands": "esbuild ts/application.commands.ts --bundle --format=iife --global-name=RcmApplicationCommands --target=es2020 --outfile=js/application.commands.js",
"build": "npm run typecheck && npm run build:candidate && npm run build:candidateCommands && npm run build:applicationCommands"
```

### Pasul 2 — helper comun (10 min)

Fișier: `src/webresources/ts/common.ts`

```ts
export function cleanId(id: string): string {
  return id.replace(/[{}]/g, "").toLowerCase();
}

export function errorMessage(e: unknown): string {
  if (e instanceof Error) return e.message;
  if (typeof e === "object" && e !== null && "message" in e) return String((e as { message: unknown }).message);
  return String(e);
}

export async function showError(e: unknown): Promise<void> {
  await Xrm.Navigation.openErrorDialog({ message: errorMessage(e) });
}

export const ApprovalStatus = {
  Pending: 105000000,
  Approved: 105000001,
  Rejected: 105000002,
} as const;
```

### Pasul 3 — comanda „Verifică aplicațiile” pe Candidate (35 min)

Fișier: `src/webresources/ts/candidate.commands.ts`

```ts
import { cleanId, showError, ApprovalStatus } from "./common";

interface ApplicationRow {
  rcm_applicationid: string;
  rcm_name?: string;
  rcm_approvalstatus?: number;
  "rcm_approvalstatus@OData.Community.Display.V1.FormattedValue"?: string;
  "_rcm_jobopeningid_value@OData.Community.Display.V1.FormattedValue"?: string;
}

/**
 * Comandă pe Main form (Candidate). Parametru: PrimaryControl → formContext.
 * Listează aplicațiile candidatului (OData) și numără pe status (FetchXML aggregate).
 */
export async function checkApplications(primaryControl: Xrm.FormContext): Promise<void> {
  const fc = primaryControl;
  const id = cleanId(fc.data.entity.getId());
  if (!id) {
    await Xrm.Navigation.openAlertDialog({ text: "Salvează candidatul înainte de verificare." });
    return;
  }

  Xrm.Utility.showProgressIndicator("Se verifică aplicațiile...");
  try {
    // 1) OData: lista aplicațiilor (max 50 pe pagină)
    const odata =
      `?$select=rcm_name,rcm_approvalstatus,_rcm_jobopeningid_value` +
      `&$filter=_rcm_candidateid_value eq ${id}` +
      `&$orderby=createdon desc`;
    const list = await Xrm.WebApi.retrieveMultipleRecords("rcm_application", odata, 50);
    const rows = list.entities as ApplicationRow[];

    // 2) FetchXML: agregare pe status
    const fetchXml = `
      <fetch aggregate="true">
        <entity name="rcm_application">
          <attribute name="rcm_applicationid" alias="cnt" aggregate="count" />
          <attribute name="rcm_approvalstatus" alias="status" groupby="true" />
          <filter>
            <condition attribute="rcm_candidateid" operator="eq" value="${id}" />
          </filter>
        </entity>
      </fetch>`;
    const agg = await Xrm.WebApi.retrieveMultipleRecords(
      "rcm_application",
      `?fetchXml=${encodeURIComponent(fetchXml)}`
    );

    const pending = agg.entities.find((e) => e.status === ApprovalStatus.Pending)?.cnt ?? 0;
    const lines = rows.map(
      (r) =>
        `• ${r["_rcm_jobopeningid_value@OData.Community.Display.V1.FormattedValue"] ?? r.rcm_name ?? r.rcm_applicationid}` +
        ` — ${r["rcm_approvalstatus@OData.Community.Display.V1.FormattedValue"] ?? "fără status"}`
    );

    Xrm.Utility.closeProgressIndicator();
    await Xrm.Navigation.openAlertDialog(
      {
        title: `Aplicații: ${rows.length}${list.nextLink ? "+" : ""} (în așteptare: ${pending})`,
        text: lines.length ? lines.join("\n") : "Candidatul nu are aplicații.",
        confirmButtonLabel: "OK",
      },
      { width: 520, height: 360 }
    );

    // Notificare pe formular dacă există aplicații Pending
    if (pending > 0) {
      fc.ui.setFormNotification(`${pending} aplicație(i) așteaptă aprobare.`, "INFO", "rcm_pending_apps");
    } else {
      fc.ui.clearFormNotification("rcm_pending_apps");
    }
  } catch (e) {
    Xrm.Utility.closeProgressIndicator();
    await showError(e);
  }
}

/**
 * Comandă pe Main grid (Candidates). Parametru: SelectedControlSelectedItemIds.
 * Setează statusul „Screening” pentru candidații selectați.
 */
export async function moveToScreening(selectedIds: string[], selectedControl: Xrm.Controls.GridControl): Promise<void> {
  if (!selectedIds?.length) return;
  const { confirmed } = await Xrm.Navigation.openConfirmDialog({
    title: "Confirmare",
    text: `Muți ${selectedIds.length} candidat(i) în Screening?`,
  });
  if (!confirmed) return;

  Xrm.Utility.showProgressIndicator("Se actualizează...");
  try {
    await Promise.all(
      selectedIds.map((sid) => Xrm.WebApi.updateRecord("rcm_candidate", cleanId(sid), { rcm_status: 105000001 }))
    );
    selectedControl.refresh();
  } catch (e) {
    await showError(e);
  } finally {
    Xrm.Utility.closeProgressIndicator();
  }
}
```

Observații:
- Un alias `aggregate="count"` întoarce numărul în proprietatea `cnt`; `groupby` pe choice întoarce valoarea numerică în `status`.
- `Promise.all` cu multe update-uri trimite request-uri paralele; pentru volume mari folosește `executeMultiple` (batch) sau o operație server-side.

### Pasul 4 — comanda „Aprobă” pe Application (35 min)

Fișier: `src/webresources/ts/application.commands.ts`

```ts
import { cleanId, showError, errorMessage } from "./common";

/** Request pentru Custom API unbound rcm_ApproveApplication. */
class ApproveApplicationRequest {
  constructor(public ApplicationId: string) {}
  getMetadata() {
    return {
      boundParameter: null,
      parameterTypes: {
        ApplicationId: { typeName: "Edm.Guid", structuralProperty: 1 },
      },
      operationType: 0, // Action
      operationName: "rcm_ApproveApplication",
    };
  }
}

/** Comandă pe Main form (Application). Parametru: PrimaryControl. */
export async function approve(primaryControl: Xrm.FormContext): Promise<void> {
  const fc = primaryControl;

  if (fc.data.entity.getIsDirty()) {
    await Xrm.Navigation.openAlertDialog({ text: "Salvează modificările înainte de aprobare." });
    return;
  }

  const { confirmed } = await Xrm.Navigation.openConfirmDialog(
    {
      title: "Aprobare aplicație",
      text: "Confirmi aprobarea? Acțiunea notifică recrutorul și nu poate fi anulată din formular.",
      confirmButtonLabel: "Aprobă",
      cancelButtonLabel: "Renunță",
    },
    { width: 450, height: 220 }
  );
  if (!confirmed) return;

  Xrm.Utility.showProgressIndicator("Se aprobă aplicația...");
  try {
    const request = new ApproveApplicationRequest(cleanId(fc.data.entity.getId()));
    const response = await Xrm.WebApi.online.execute(request);
    if (!response.ok) throw new Error(`HTTP ${response.status} ${response.statusText}`);

    const body: { ApprovalStatus?: string } = await response.json();
    Xrm.Utility.closeProgressIndicator();

    await Xrm.Navigation.openAlertDialog({ text: `Rezultat: ${body.ApprovalStatus ?? "necunoscut"}` });
    await fc.data.refresh(false); // reîncarcă datele (statusul modificat pe server)
    fc.ui.refreshRibbon();        // reevaluează vizibilitatea comenzilor
  } catch (e) {
    Xrm.Utility.closeProgressIndicator();
    console.error("[rcm] approve failed", e);
    await showError(e);
  }
}

/** Variantă cu dialog HTML (navigateTo). */
export async function approveWithDialog(primaryControl: Xrm.FormContext): Promise<void> {
  const id = cleanId(primaryControl.data.entity.getId());
  try {
    await Xrm.Navigation.navigateTo(
      {
        pageType: "webresource",
        webresourceName: "rcm_/html/approve.dialog.html",
        data: encodeURIComponent(`id=${id}`),
      },
      {
        target: 2,
        position: 1,
        width: { value: 480, unit: "px" },
        height: { value: 320, unit: "px" },
        title: "Aprobare aplicație",
      }
    );
    // Promise-ul se rezolvă la închiderea dialogului
    await primaryControl.data.refresh(false);
  } catch (e) {
    await Xrm.Navigation.openErrorDialog({ message: errorMessage(e) });
  }
}
```

> Dacă `@types/xrm` din proiect nu acceptă tipul request-ului, fă cast `as any` la apelul `execute` — tipurile comunitare nu modelează `getMetadata`.

### Pasul 5 — dialogul HTML (20 min)

Fișier: `src/webresources/html/approve.dialog.html` (web resource `rcm_/html/approve.dialog.html`)

```html
<!DOCTYPE html>
<html lang="ro">
<head>
  <meta charset="utf-8" />
  <title>Aprobare aplicație</title>
  <style>
    body { font-family: "Segoe UI", sans-serif; margin: 16px; }
    button { margin-right: 8px; padding: 6px 16px; }
    #msg { margin-top: 12px; }
  </style>
</head>
<body>
  <p>Comentariu (opțional):</p>
  <textarea id="comments" rows="4" style="width:100%" aria-label="Comentariu"></textarea>
  <div style="margin-top:12px">
    <button id="ok">Aprobă</button>
    <button id="cancel">Renunță</button>
  </div>
  <div id="msg" role="status" aria-live="polite"></div>

  <script>
    // Parametrul "data" vine din navigateTo ca ?data=<encoded>
    const raw = new URLSearchParams(location.search).get("data") || "";
    const id = new URLSearchParams(decodeURIComponent(raw)).get("id");

    async function approve() {
      const msg = document.getElementById("msg");
      msg.textContent = "Se aprobă...";
      try {
        // Apel Web API same-origin: autentificare prin cookie-ul sesiunii (fără token în cod)
        const res = await fetch("/api/data/v9.2/rcm_ApproveApplication", {
          method: "POST",
          headers: {
            "Content-Type": "application/json; charset=utf-8",
            "Accept": "application/json",
            "OData-MaxVersion": "4.0",
            "OData-Version": "4.0"
          },
          body: JSON.stringify({ ApplicationId: id })
        });
        if (!res.ok) {
          const err = await res.json().catch(() => ({}));
          throw new Error(err?.error?.message || res.statusText);
        }
        const body = await res.json();
        msg.textContent = "Rezultat: " + body.ApprovalStatus;
        setTimeout(() => window.close(), 800);
      } catch (e) {
        msg.textContent = "Eroare: " + e.message;
      }
    }
    document.getElementById("ok").addEventListener("click", approve);
    document.getElementById("cancel").addEventListener("click", () => window.close());
  </script>
</body>
</html>
```

- Dialogul HTML rulează pe același domeniu (`*.crm4.dynamics.com`), deci `fetch` relativ la `/api/data/v9.2/` folosește sesiunea utilizatorului. **Nu** pui token-uri sau secrete în web resource.
- Comentariul este doar demonstrativ (Custom API-ul din Ziua 9 nu are parametru pentru el); poți extinde API-ul cu `Comments` (string) ca exercițiu.
- Dacă ai nevoie de URL-ul organizației, include `<script src="../../ClientGlobalContext.js.aspx"></script>` și folosește `GetGlobalContext().getClientUrl()` (calea relativă depinde de „folderele” din numele web resource-ului).

### Pasul 6 — build și încărcare (10 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\webresources
npm run build
```

În soluția `RecruitmentCRM` → *New → More → Web resource*:

| Name | Type | Fișier |
|---|---|---|
| `rcm_/js/candidate.commands.js` | JavaScript | `js/candidate.commands.js` |
| `rcm_/js/application.commands.js` | JavaScript | `js/application.commands.js` |
| `rcm_/html/approve.dialog.html` | Webpage (HTML) | `html/approve.dialog.html` |

**Publish all customizations.**

### Pasul 7 — comenzile în command designer (30 min)

**A. „Verifică aplicațiile” pe formularul Candidate**

1. Solutions → `RecruitmentCRM` → aplicația *Recruitment CRM* → **Edit**.
2. *Pages* → **Candidates** (tabela) → ⋮ → **Edit command bar** → **Main form** → *Edit*.
3. **+ New** → **Command**:
   - *Label*: `Verifică aplicațiile`; *Icon*: alege unul (ex. *Checklist*).
   - *Action*: **Run JavaScript** → *Library*: **+ Add library** → `rcm_/js/candidate.commands.js`.
   - *Function name*: `RcmCandidateCommands.checkApplications`.
   - **+ Add parameter** → **PrimaryControl**.
   - *Visibility*: **Show on condition from formula** → `!IsBlank(Self.Selected.Item)` (vizibil după salvare; pe formular nou nu există item salvat — verifică comportamentul; altfel lasă *Show* și tratează cazul în cod, cum am făcut).
4. **Save and Publish**.

**B. „Mută în Screening” pe grid-ul Candidates**

1. *Edit command bar* → **Main grid** → **+ New → Command**.
2. *Action*: Run JavaScript → `rcm_/js/candidate.commands.js` → `RcmCandidateCommands.moveToScreening`.
3. Parametri, **în ordine**: `SelectedControlSelectedItemIds`, `SelectedControl`.
4. *Visibility*: **Show on condition from formula** → `CountRows(Self.Selected.AllItems) > 0`.
5. *Save and Publish*.

**C. „Aprobă” pe formularul Application**

1. *Pages* → **Applications** → *Edit command bar* → **Main form**.
2. **+ New → Command**: *Label* `Aprobă`; *Action* Run JavaScript → `rcm_/js/application.commands.js` → `RcmApplicationCommands.approve`; parametru **PrimaryControl**.
3. *Visibility* → formula:

```
Self.Selected.Item.'Approval Status' = 'Approval Status (Applications)'.Pending
```

   (numele afișate depind de display name-urile tale; IntelliSense-ul din designer te ajută.)
4. Opțional, a doua comandă `Aprobă cu comentariu` → `RcmApplicationCommands.approveWithDialog`.
5. *Save and Publish*. La prima formulă, designerul creează component library-ul — confirmă și verifică apoi că apare în soluție.

### Pasul 8 — test (5 min)

- Candidate → deschide un candidat cu aplicații → **Verifică aplicațiile** → dialog cu lista + notificare.
- Grid Candidates → selectează 2 → **Mută în Screening** → grid reîmprospătat.
- Application *Pending* → **Aprobă** → confirmare → progress → rezultat → butonul dispare după refresh (status ≠ Pending).

### Pasul 9 — commit

```powershell
cd C:\roweb\DynamicGit\Learn
git add src/webresources
git commit -m "Ziua 12: Xrm.WebApi, Custom API execute, modern commands"
```

---

## 4. Testare și verificare (60 min)

- [ ] `npm run build` produce `candidate.commands.js` și `application.commands.js` cu obiectele globale `RcmCandidateCommands` / `RcmApplicationCommands`.
- [ ] Comanda *Verifică aplicațiile* afișează lista (OData) și numărul *Pending* (FetchXML aggregate).
- [ ] Pentru un candidat fără aplicații, mesajul este „Candidatul nu are aplicații.”
- [ ] *Mută în Screening* actualizează doar înregistrările selectate și reîmprospătează grid-ul.
- [ ] *Aprobă* afișează confirmarea; *Renunță* nu face niciun apel (verifică în DevTools → Network).
- [ ] La aprobare, request-ul `POST .../rcm_ApproveApplication` apare în Network, iar răspunsul conține `ApprovalStatus`.
- [ ] Progress indicator-ul se închide și în caz de eroare (simulează: dezactivează temporar pluginul sau trimite un GUID invalid).
- [ ] Eroarea din plugin (`InvalidPluginExecutionException`) apare într-un dialog de eroare lizibil.
- [ ] Butonul *Aprobă* nu este vizibil pentru aplicații *Approved/Rejected*.
- [ ] Un utilizator `RCM Recruiter` fără privilegiu primește eroare controlată (nu crash).
- [ ] Component library-ul comenzilor Power Fx este în soluția `RecruitmentCRM`.
- [ ] [Testul zilei](../teste/ziua-12-test.md) ≥ 80%.

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| `Resource not found for the segment 'rcm_candidates'` | Ai pasat entity set name la Xrm.WebApi | Folosește logical name `rcm_candidate` |
| `An undeclared property 'rcm_candidateid' which only has property annotations...` | Nume greșit în `@odata.bind` | Folosește navigation property exact (ex. `rcm_CandidateId@odata.bind`) |
| `execute` → `Request message has unresolved parameters` / 404 | `operationName` greșit sau `parameterTypes` lipsă | Unique name exact al Custom API-ului; `typeName` corect (`Edm.Guid`) |
| Răspunsul `execute` nu are output | Ai uitat `await response.json()` | `response.ok` + `json()` |
| Comanda nu apare | Formula de vizibilitate e falsă sau nepublicată | Testează cu *Show*; *Save and Publish*; hard refresh |
| `PrimaryControl` este `undefined` | Parametrul nu e adăugat în comandă | Adaugă parametrul în ordinea semnăturii funcției |
| Funcția nu e găsită | Nume complet greșit (`RcmApplicationCommands.approve`) sau librărie neadăugată | Verifică `global-name` și publicarea |
| Progress indicator rămâne blocat | Excepție înainte de `closeProgressIndicator` | `finally` sau close în `catch` |
| Butonul nu se actualizează după aprobare | Vizibilitate nereevaluată | `formContext.ui.refreshRibbon()` după `data.refresh` |
| În soluția exportată lipsesc comenzile Power Fx | Component library neinclusă | *Add existing → Component library* în soluție |
| FetchXML cu caractere speciale eșuează | FetchXML necodificat în URL | `encodeURIComponent(fetchXml)` |

## 6. Extensii opționale

1. **`executeMultiple`** cu change set: aprobă mai multe aplicații selectate într-o singură tranzacție (array de request-uri în interiorul altui array).
2. **Custom page** în loc de HTML: creează o pagină canvas `Approval page`, adaug-o în aplicație și deschide-o cu `navigateTo({ pageType: "custom", name: ..., entityName: "rcm_application", recordId })`.
3. **Paginare**: urmează `nextLink` în `retrieveMultipleRecords` până la epuizarea rezultatelor (sau `paging-cookie` la FetchXML).
4. **Comandă Power Fx pură**: `Patch(Applications, Self.Selected.Item, { 'Approval Status': 'Approval Status (Applications)'.Rejected })` și compară cu varianta JavaScript (Power Fx nu poate apela direct Custom API-uri decât prin anumite funcții/connector — verifică documentația pentru `Environment` / funcții de acțiuni Dataverse în Power Fx).
5. **Ribbon Workbench** (XrmToolBox): inspectează butonul standard *Deactivate* al tabelei și observă display/enable rules clasice.

## 7. Sumar — ce trebuie reținut

- Xrm.WebApi folosește **logical name** (`rcm_candidate`), nu entity set name; filtrarea după lookup se face cu `_rcm_candidateid_value eq <guid>`.
- `retrieveMultipleRecords` acceptă OData (`?$select&$filter`) sau FetchXML (`?fetchXml=` + `encodeURIComponent`); paginarea prin `maxPageSize` + `nextLink` / paging cookie.
- Lookup la create/update: `"<NavigationProperty>@odata.bind": "/<entityset>(<guid>)"`.
- Custom API din JS: `Xrm.WebApi.online.execute(request)` cu `getMetadata()` → `boundParameter` (null = unbound), `parameterTypes` (`typeName`, `structuralProperty`), `operationType` (0 Action, 1 Function, 2 CRUD), `operationName`.
- Răspunsul `execute` este un `Response`: verifici `ok`, apoi `await response.json()` pentru output.
- `executeMultiple` = batch; un sub-array = **change set** tranzacțional.
- `Xrm.WebApi.online` necesită conexiune; `offline` lucrează cu baza locală (mobile offline); `execute` nu funcționează offline.
- `openConfirmDialog` → `{ confirmed }`; `openAlertDialog`, `openErrorDialog`; `navigateTo` cu `target: 2` = dialog, `position: 1` centrat / `2` lateral; `pageType` `webresource` sau `custom`.
- `showProgressIndicator` trebuie închis **mereu** (`finally`).
- Modern commands: acțiune JavaScript = **library + function + parametri** (`PrimaryControl` = formContext pe formular / gridContext pe grid; `SelectedControlSelectedItemIds` pe grid).
- Vizibilitatea comenzilor moderne se scrie în **Power Fx** (`Self.Selected.Item`, `Self.Selected.AllItems`) și creează o **component library** care trebuie inclusă în soluție.
- Vizibilitatea comenzilor **nu** este securitate: validarea reală e în roluri și pe server.
- Comenzile clasice (RibbonDiffXml, enable/display rules) → Ribbon Workbench; scenariile noi → command designer.
- După acțiuni server-side: `formContext.data.refresh(false)` + `ui.refreshRibbon()`.
