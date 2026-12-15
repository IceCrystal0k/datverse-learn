# Ziua 15 — Power Apps code apps (React + TypeScript + Dataverse)

> Săptămâna 3 · ~5,5 h · Traseu Microsoft Learn: *Build professional Power Apps experiences* → *Build Dataverse experiences with Power Apps code apps* · Test: [ziua-15-test.md](../teste/ziua-15-test.md)

---

> **Stadiu funcționalitate (verifică în documentație):** Power Apps code apps au fost anunțate în **preview public în 2025**. La data redactării (decembrie 2026) verifică pe Microsoft Learn (*Power Apps code apps overview*) dacă sunt **GA** în regiunea ta și ce părți sunt încă **preview** (anumite tipuri de data sources, acțiuni Dataverse, suport în aplicația mobilă etc.). Numele comenzilor `pac code ...`, ale pachetului npm și structura fișierelor generate s-au schimbat de câteva ori în timpul preview-ului — **rulează `pac code help` și citește README-ul template-ului oficial înainte de laborator.**

## Obiectivele zilei

1. Să explici **ce sunt code apps** și când le alegi față de canvas apps, model-driven apps, custom pages și PCF.
2. Să configurezi prerechizitele: **setarea de environment pentru code apps**, licențiere (**Power Apps Premium** pentru utilizatori), Node LTS, PAC CLI.
3. Să creezi aplicația **React + TypeScript + Vite** în `src/codeapps/recruitment-codeapp` și s-o inițializezi cu **`pac code init`**.
4. Să adaugi **Dataverse** ca data source cu **`pac code add-data-source`** (servicii și modele TypeScript generate) pentru `rcm_candidate` și `rcm_application`.
5. Să listezi candidați, să actualizezi `rcm_status` și să **execuți o acțiune** (aprobarea unei aplicații prin `rcm_ApproveApplication`).
6. Să rulezi local (`npm run dev` + URL-ul *local play*) și să publici cu `npm run build` + **`pac code push`**; să partajezi aplicația.
7. Să explici modelul de securitate: **fără secrete în cod**, conexiuni gestionate de Power Platform, **DLP** și politicile de guvernanță se aplică.
8. **Checkpoint săptămânal**: mini-demo cap-coadă al săptămânii 3 și `git tag week-3`.

## Prerechizite

- Zilele 2, 4, 9: tabelele `rcm_candidate`, `rcm_application`, roluri `RCM Recruiter` / `RCM Sales Manager`, Custom API `rcm_ApproveApplication`.
- PAC CLI la zi, autentificat pe `RCM-DEV`.
- Cont cu licență care permite rularea aplicațiilor premium în `RCM-DEV` (Power Apps Developer Plan acoperă dezvoltarea în Developer environment).

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 75 min | Arhitectura code apps, comparație cu celelalte tipuri de aplicații, guvernanță |
| Laborator | 150 min | Setări, scaffold, `pac code init`, data sources, UI, push |
| Testare și întrebări | 45 min | Checklist + [testul zilei](../teste/ziua-15-test.md) |
| Checkpoint săptămânal | 30 min | Mini-demo săptămâna 3 + `git tag week-3` |
| Recapitulare | 30 min | Sumar |

> Vineri, teoria și testarea sunt scurtate cu câte 15 minute pentru checkpoint.

---

## 1. Teorie (75 min)

### 1.1 Ce citești

- *Power Apps code apps overview* (ce sunt, stadiu preview/GA, limitări).
- *Quickstart: create a code app* (template Vite, `pac code init`, rulare locală, `pac code push`).
- *Connect your code app to data* / *Connect to Dataverse* (`pac code add-data-source`, servicii generate).
- *Code apps: architecture* și *system requirements / limitations*.
- Repository-ul oficial de exemple și template-uri pentru code apps (din documentație) — verifică README-ul pentru versiunea curentă a comenzilor.

### 1.2 Ce sunt code apps

O **code app** este o aplicație web single-page (de regulă React/Vue/TS cu Vite) scrisă în IDE-ul tău, cu tooling-ul tău, dar **găzduită și guvernată de Power Platform**:

```
            Dezvoltare locală                                     Power Platform (RCM-DEV)
 ┌──────────────────────────────────┐                  ┌──────────────────────────────────────────┐
 │ src/codeapps/recruitment-codeapp │  pac code push   │  App (tip: code app)                     │
 │  React + TS + Vite               │ ───────────────► │   - găzduire statică a build-ului (dist) │
 │  power.config.json               │                  │   - sharing ca la canvas apps            │
 │  src/generated/services|models   │                  │   - DLP, Conditional Access, quarantine  │
 │  Power Apps client library (npm) │                  │   - rulare în player-ul Power Apps       │
 └──────────────┬───────────────────┘                  └───────────────┬──────────────────────────┘
                │ npm run dev (localhost:3000)                          │
                ▼                                                       ▼
   Browser: apps.powerapps.com/play/... (local play)  ──►  Client library ─► Power Platform connectors
                                                                         ─► Dataverse (identitatea userului)
```

Elemente cheie:

- **Power Apps client library (SDK)** — pachet npm (în preview: `@microsoft/power-apps`; **verifică numele actual**) care oferă contextul aplicației și accesul la data sources prin infrastructura de **connectors** a Power Platform.
- **`power.config.json`** — generat de `pac code init`: ID-ul environment-ului, numele afișat, (după primul push) ID-ul aplicației, data sources/connection references. **Nu conține secrete.**
- **Servicii generate** — `pac code add-data-source` generează în `src/generated/` (structura poate diferi) un *model* TypeScript pentru tabel și un *service* cu metode CRUD tipizate (`getAll`, `get`, `create`, `update`, `delete`).
- **Autentificare** — utilizatorul este autentificat de Power Platform (Entra ID). Codul tău **nu** obține token-uri, nu are client secret, nu are connection string. Apelurile la Dataverse rulează în contextul utilizatorului → se aplică **rolurile de securitate Dataverse** (Ziua 4).
- **Guvernanță** — code apps beneficiază de aceleași mecanisme ca aplicațiile canvas: **DLP policies** pe connectori, **sharing limits**, Conditional Access, **app quarantine**, tenant isolation, eventual Managed Environments. Administratorul trebuie să **permită** code apps în environment.

### 1.3 Comparație — cum alegi

| Criteriu | Model-driven app | Canvas app | Custom page | PCF control | **Code app** |
|---|---|---|---|---|---|
| Cine construiește | Maker/dev (configurare) | Maker (low-code, Power Fx) | Maker (canvas în MDA) | Pro dev (TS) | **Pro dev (React/TS, orice framework SPA)** |
| UI | Generat din metadate (forms, views) | Pixel-perfect, Power Fx | Pagină canvas în model-driven | Componentă în form/view/canvas | **SPA completă, control total** |
| Date | Dataverse | Connectori (1000+) | Connectori | Prin host (`context`), `webAPI` | **Dataverse + connectori, servicii TS generate** |
| Tooling | App designer | Studio | Studio | VS Code, npm, PAC | **VS Code, npm, Vite, PAC (`pac code`)** |
| ALM | Soluții | Soluții | Soluții | Soluții (cdsproj) | **Soluții (verifică suport ALM curent) + Git normal** |
| Când | Proces de business pe date relaționale | App rapidă, mobilă, pe diverse surse | Dialog/pagină custom în MDA | Un control reutilizabil (câmp/grid) | **Experiență complexă, echipă de pro devs, cod existent React** |
| Licență utilizator | Premium dacă Dataverse | Standard/Premium după connectori | ca MDA | ca host-ul (premium dacă servicii externe) | **Power Apps Premium** |

Reguli rapide pentru examen:

- *„Un câmp sau un grid cu UI special într-un formular”* → **PCF**.
- *„Un dialog/pagină în model-driven app, construit de un maker”* → **custom page**.
- *„O aplicație web completă scrisă în React de o echipă de developeri, guvernată de Power Platform, fără secrete”* → **code app**.
- *„Back-office pe date relaționale cu formulare/vizualizări standard”* → **model-driven**.

### 1.4 Ciclul de viață

```
npm create vite / template ─► pac code init ─► npm i <client library> ─► pac code add-data-source
        ─► npm run dev (local play în contextul environment-ului) ─► npm run build ─► pac code push
        ─► share (utilizatori/grupuri Entra, roluri Dataverse) ─► (Ziua 25: CSP, monitorizare, ALM)
```

### 1.5 Limitări și atenționări (verifică lista curentă)

- Rulează în **browser** prin player-ul Power Apps; suportul în aplicația mobilă Power Apps / Power Apps for Windows a fost inițial absent — verifică.
- Nu toți connectorii/tipurile de operații sunt suportate (ex. anumite acțiuni Dataverse); verifică *Supported connectors*.
- Utilizatorii finali au nevoie de **Power Apps Premium** (sau licență echivalentă care include aplicații premium).
- Code apps trebuie **activate** de admin în environment.
- CSP (Content Security Policy) se configurează pentru code apps (Ziua 25).

---

## 2. Setări și instalări

### 2.1 Unelte locale

| Unealtă | Versiune | Comandă | Verificare | De ce |
|---|---|---|---|---|
| Node.js LTS | 22.x sau 24.x | `winget install OpenJS.NodeJS.LTS` | `node -v` | Vite, build |
| PAC CLI | **ultima** (comenzile `pac code` sunt recente) | `dotnet tool update --global Microsoft.PowerApps.CLI.Tool` | `pac --version`, `pac code help` | `init`, `add-data-source`, `push` |
| Git | — | — | `git --version` | Versionare |
| VS Code | ultima | — | — | Editor (opțional extensia *Power Platform Tools*, care include PAC) |
| Browser | Edge/Chrome actual | — | — | Local play; acceptă promptul *local network access* dacă apare |

> Dacă `pac code help` răspunde „unknown command”, PAC CLI este prea vechi.

### 2.2 Setarea de environment: activarea code apps

1. admin.powerplatform.microsoft.com → *Manage* → **Environments** → `RCM-DEV`.
2. **Settings** → *Product* → **Features**.
3. Găsește secțiunea **Power Apps code apps** (denumirea exactă poate varia, ex. *Enable code apps*) → **On** → *Save*.
4. **De ce:** guvernanță — adminul decide dacă în environment pot rula aplicații cu cod custom găzduit. Fără setare, `pac code push` sau rularea aplicației eșuează cu o eroare care indică faptul că code apps nu sunt activate.
5. **Verificare:** după activare, `pac code push` (Pasul 9) reușește; aplicația apare în *Apps* cu tipul *Code*.

### 2.3 Licențiere și acces

| Cine | Ce îi trebuie | Notă |
|---|---|---|
| Developer (tu) | Power Apps Developer Plan (Developer environment) | Suficient pentru `RCM-DEV` |
| Utilizatori finali | **Power Apps Premium** (sau per-app / pay-as-you-go, după politica tenantului) | Code apps sunt aplicații premium |
| Utilizatori finali | Rol Dataverse (`RCM Recruiter` / `RCM Sales Manager`) | Datele respectă rolurile |
| Admin | Rol *Power Platform admin* / *Environment admin* | Pentru setarea din 2.2 și DLP |

### 2.4 DLP

- Code apps folosesc connectori → **DLP policies** ale tenantului/environment-ului se aplică (Business / Non-business / Blocked).
- Dacă Dataverse e în grupul *Business* și adaugi un connector din grupul *Non-business*, aplicația poate fi blocată.
- Verificare: PPAC → *Security* → *Data and privacy* → **Data policies** (sau *Policies → Data policies*, după versiunea portalului) → politica aplicată pe `RCM-DEV`.

### 2.5 Autentificare PAC și ID-ul environment-ului

```powershell
pac auth list
pac auth select --index 1
pac org who            # notează Environment ID (GUID) și URL-ul
pac env list           # alternativ, pentru ID
```

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — scaffold React + TS + Vite (15 min)

Varianta A — template-ul oficial (recomandat; verifică URL-ul repo-ului în quickstart):

```powershell
cd C:\roweb\DynamicGit\Learn\src\codeapps
npx degit <repo-template-oficial-code-apps>/templates/vite recruitment-codeapp
cd recruitment-codeapp
npm install
```

Varianta B — Vite standard + configurare manuală:

```powershell
cd C:\roweb\DynamicGit\Learn\src\codeapps
npm create vite@latest recruitment-codeapp -- --template react-ts
cd recruitment-codeapp
npm install
```

Pentru varianta B, ajustează `vite.config.ts` conform quickstart-ului (portul local folosit de player și `base` relativ pentru build):

```ts
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
// În versiunile recente există un plugin Vite pentru code apps (ex. din pachetul client library
// sau un pachet separat) care pornește automat proxy-ul local și afișează URL-ul de local play.
// Verifică quickstart-ul și adaugă-l aici dacă există.

export default defineConfig({
  base: "./",
  server: { host: "::", port: 3000 },
  plugins: [react()],
});
```

### Pasul 2 — `pac code init` (10 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\codeapps\recruitment-codeapp
pac code init --displayName "Recruitment Code App" --environment <ENVIRONMENT-ID>
```

- Creează **`power.config.json`** cu environment-ul și numele afișat.
- Numele exacte ale parametrilor pot diferi (ex. `--displayname`, `-n`, `--environment`/`-env`) — verifică `pac code init --help`.
- Fără `--environment`, se folosește environment-ul profilului PAC activ.

### Pasul 3 — client library (5 min)

```powershell
npm install @microsoft/power-apps
```

- **Verifică numele pachetului** în quickstart-ul curent. În preview, client library-ul a fost publicat ca `@microsoft/power-apps`; serviciile generate îl importă (ex. `@microsoft/power-apps/data`).
- În versiunile timpurii era necesar un apel de inițializare (`initialize()` din modulul `app`) înainte de orice acces la date, de obicei într-un `PowerProvider` React. Versiunile mai noi pot face asta automat. Urmează template-ul versiunii tale.

### Pasul 4 — data sources Dataverse (15 min)

```powershell
pac code add-data-source -a dataverse -t rcm_candidate
pac code add-data-source -a dataverse -t rcm_application
```

- `-a` (`--apiId`) = `dataverse`; `-t` (`--table`) = **logical name** al tabelei.
- Rezultat (structura poate varia):

```
src/generated/
├── models/
│   ├── Rcm_candidatesModel.ts        # interfața TS cu coloanele (rcm_name, rcm_email, rcm_score, rcm_status, ...)
│   └── Rcm_applicationsModel.ts
└── services/
    ├── Rcm_candidatesService.ts      # getAll, get, create, update, delete
    └── Rcm_applicationsService.ts
```

- `power.config.json` primește intrările pentru data sources.
- **Deschide fișierele generate** și notează: numele exact al claselor, semnătura `getAll(options)` (ex. `select`, `filter`, `orderBy`, `top`), forma rezultatului (ex. `{ data, error }` / `success`) și cum e tipizat choice-ul `rcm_status` (număr sau enum generat). Codul de mai jos presupune forma tipică din preview; ajustează după fișierele tale.
- Nu edita manual fișierele generate — se regenerează.

### Pasul 5 — strat de servicii propriu (20 min)

Fișier: `src/codeapps/recruitment-codeapp/src/services/recruitment.ts`

```ts
import { Rcm_candidatesService } from "../generated/services/Rcm_candidatesService";
import { Rcm_applicationsService } from "../generated/services/Rcm_applicationsService";

export const CandidateStatus = {
  New: 105000000,
  Screening: 105000001,
  Interview: 105000002,
  Approved: 105000003,
  Rejected: 105000004,
} as const;
export type CandidateStatusValue = (typeof CandidateStatus)[keyof typeof CandidateStatus];

export const ApprovalStatus = { Pending: 105000000, Approved: 105000001, Rejected: 105000002 } as const;

export interface CandidateRow {
  id: string;
  name: string;
  email?: string;
  score?: number;
  status?: number;
}

export interface ApplicationRow {
  id: string;
  name?: string;
  approvalStatus?: number;
  job?: string;
}

/** Normalizează rezultatul serviciilor generate (forma exactă depinde de versiunea SDK). */
function unwrap<T>(result: { data?: T; error?: unknown; success?: boolean }): T {
  if (result.error || result.success === false || result.data === undefined) {
    const msg = (result.error as { message?: string })?.message ?? "Operația Dataverse a eșuat.";
    throw new Error(msg);
  }
  return result.data;
}

export async function listCandidates(statusFilter?: number): Promise<CandidateRow[]> {
  const result = await Rcm_candidatesService.getAll({
    select: ["rcm_candidateid", "rcm_name", "rcm_email", "rcm_score", "rcm_status"],
    filter: statusFilter !== undefined ? `rcm_status eq ${statusFilter}` : undefined,
    orderBy: ["rcm_name asc"],
    top: 100,
  });
  return unwrap(result).map((c) => ({
    id: c.rcm_candidateid,
    name: c.rcm_name,
    email: c.rcm_email ?? undefined,
    score: c.rcm_score ?? undefined,
    status: c.rcm_status as unknown as number,
  }));
}

export async function updateCandidateStatus(id: string, status: CandidateStatusValue): Promise<void> {
  // Trimite DOAR coloana modificată (ca la Web API: PATCH parțial)
  unwrap(await Rcm_candidatesService.update(id, { rcm_status: status } as never));
}

export async function listApplications(candidateId: string): Promise<ApplicationRow[]> {
  const result = await Rcm_applicationsService.getAll({
    select: ["rcm_applicationid", "rcm_name", "rcm_approvalstatus", "_rcm_jobopeningid_value"],
    filter: `_rcm_candidateid_value eq ${candidateId}`,
  });
  return unwrap(result).map((a: Record<string, unknown>) => ({
    id: a.rcm_applicationid as string,
    name: a.rcm_name as string | undefined,
    approvalStatus: a.rcm_approvalstatus as number | undefined,
    job: (a["_rcm_jobopeningid_value@OData.Community.Display.V1.FormattedValue"] as string) ?? undefined,
  }));
}
```

### Pasul 6 — executarea acțiunii `rcm_ApproveApplication` (20 min)

Aici documentația a evoluat cel mai mult. Implementează funcția într-un singur loc, ca să poți schimba strategia fără să atingi UI-ul.

Fișier: `src/codeapps/recruitment-codeapp/src/services/approval.ts`

```ts
/**
 * Execută aprobarea unei aplicații.
 *
 * Strategia A (preferată, dacă versiunea ta suportă): acțiuni Dataverse / Custom API
 *   expuse prin data source-ul Dataverse sau prin connectorul „Microsoft Dataverse”
 *   (operația de tip „Perform an unbound action”), adăugat cu:
 *     pac connection list
 *     pac code add-data-source -a shared_commondataserviceforapps -c <connectionId>
 *   Serviciul generat va avea o metodă pentru acțiunea unbound — verifică numele
 *   exact în src/generated/services (diferă între versiuni).
 *
 * Strategia B (fallback documentat în laborator): actualizezi rcm_approvalstatus
 *   la Pending→Approved și lași logica server-side (plugin pe rcm_application din
 *   Ziua 9–10 sau un flow) să aplice regulile. Logica autoritară rămâne pe server.
 */
import { Rcm_applicationsService } from "../generated/services/Rcm_applicationsService";
import { ApprovalStatus } from "./recruitment";

// Strategia A — exemplu ilustrativ; înlocuiește importul și apelul cu cele generate la tine.
// import { MicrosoftDataverseService } from "../generated/services/MicrosoftDataverseService";
// export async function approveApplication(id: string): Promise<string> {
//   const r = await MicrosoftDataverseService.PerformUnboundActionWithOrganization(
//     "<org-url>", "rcm_ApproveApplication", { item: { ApplicationId: id } });
//   if (r.error) throw new Error(r.error.message);
//   return (r.data as { ApprovalStatus?: string }).ApprovalStatus ?? "Unknown";
// }

// Strategia B — funcționează cu data source-ul Dataverse adăugat la Pasul 4.
export async function approveApplication(id: string): Promise<string> {
  const r = await Rcm_applicationsService.update(id, { rcm_approvalstatus: ApprovalStatus.Approved } as never);
  if ((r as { error?: { message?: string } }).error) {
    throw new Error((r as { error: { message?: string } }).error.message ?? "Aprobarea a eșuat");
  }
  return "Approved";
}
```

> Pentru examen reține principiul: code app-ul accesează Dataverse **prin connectori/data sources Power Platform, în contextul utilizatorului**, nu prin apeluri HTTP directe cu token-uri gestionate de tine.

### Pasul 7 — UI (30 min)

Fișier: `src/codeapps/recruitment-codeapp/src/App.tsx`

```tsx
import { useCallback, useEffect, useState } from "react";
import {
  listCandidates, listApplications, updateCandidateStatus,
  CandidateStatus, ApprovalStatus, type CandidateRow, type ApplicationRow, type CandidateStatusValue,
} from "./services/recruitment";
import { approveApplication } from "./services/approval";
import "./App.css";

const statusLabels: Record<number, string> = {
  [CandidateStatus.New]: "New",
  [CandidateStatus.Screening]: "Screening",
  [CandidateStatus.Interview]: "Interview",
  [CandidateStatus.Approved]: "Approved",
  [CandidateStatus.Rejected]: "Rejected",
};

export default function App() {
  const [candidates, setCandidates] = useState<CandidateRow[]>([]);
  const [filter, setFilter] = useState<number | undefined>(undefined);
  const [selected, setSelected] = useState<CandidateRow | null>(null);
  const [apps, setApps] = useState<ApplicationRow[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [info, setInfo] = useState<string | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      setCandidates(await listCandidates(filter));
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setLoading(false);
    }
  }, [filter]);

  useEffect(() => { void load(); }, [load]);

  async function select(c: CandidateRow) {
    setSelected(c);
    setApps([]);
    try {
      setApps(await listApplications(c.id));
    } catch (e) {
      setError((e as Error).message);
    }
  }

  async function changeStatus(c: CandidateRow, status: CandidateStatusValue) {
    try {
      await updateCandidateStatus(c.id, status);
      setInfo(`Status actualizat pentru ${c.name}.`);
      await load();
    } catch (e) {
      setError((e as Error).message); // ex. lipsă privilegiu Write → mesajul vine din Dataverse
    }
  }

  async function approve(a: ApplicationRow) {
    if (!window.confirm("Aprobi aplicația?")) return;
    try {
      const result = await approveApplication(a.id);
      setInfo(`Rezultat aprobare: ${result}`);
      if (selected) setApps(await listApplications(selected.id));
    } catch (e) {
      setError((e as Error).message);
    }
  }

  return (
    <main className="app">
      <h1>Recruitment — candidați</h1>

      <label>
        Filtru status:{" "}
        <select
          value={filter ?? ""}
          onChange={(e) => setFilter(e.target.value === "" ? undefined : Number(e.target.value))}
        >
          <option value="">Toate</option>
          {Object.entries(statusLabels).map(([v, l]) => <option key={v} value={v}>{l}</option>)}
        </select>
      </label>

      {loading && <p role="status">Se încarcă...</p>}
      {error && <p role="alert" className="error">{error}</p>}
      {info && <p role="status" className="info">{info}</p>}

      <table>
        <thead><tr><th>Nume</th><th>Email</th><th>Scor</th><th>Status</th></tr></thead>
        <tbody>
          {candidates.map((c) => (
            <tr key={c.id} className={selected?.id === c.id ? "selected" : ""}>
              <td><button className="link" onClick={() => select(c)}>{c.name}</button></td>
              <td>{c.email ?? "—"}</td>
              <td>{c.score ?? "—"}</td>
              <td>
                <select
                  aria-label={`Status ${c.name}`}
                  value={c.status ?? ""}
                  onChange={(e) => changeStatus(c, Number(e.target.value) as CandidateStatusValue)}
                >
                  {Object.entries(statusLabels).map(([v, l]) => <option key={v} value={v}>{l}</option>)}
                </select>
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      {selected && (
        <section>
          <h2>Aplicațiile lui {selected.name}</h2>
          {apps.length === 0 ? <p>Nicio aplicație.</p> : (
            <ul>
              {apps.map((a) => (
                <li key={a.id}>
                  {a.job ?? a.name ?? a.id} — {a.approvalStatus === ApprovalStatus.Pending ? "Pending"
                    : a.approvalStatus === ApprovalStatus.Approved ? "Approved" : "Rejected"}
                  {a.approvalStatus === ApprovalStatus.Pending && (
                    <button onClick={() => approve(a)}>Aprobă</button>
                  )}
                </li>
              ))}
            </ul>
          )}
        </section>
      )}
    </main>
  );
}
```

Fișier: `src/codeapps/recruitment-codeapp/src/App.css` (minimal)

```css
.app { font-family: "Segoe UI", sans-serif; padding: 16px; }
table { border-collapse: collapse; width: 100%; margin-top: 12px; }
th, td { border-bottom: 1px solid #e1dfdd; padding: 6px 8px; text-align: left; }
tr.selected { background: #eff6fc; }
.error { color: #a4262c; }
.info { color: #107c10; }
button.link { background: none; border: none; color: #0f6cbd; cursor: pointer; padding: 0; }
button:focus-visible, select:focus-visible { outline: 2px solid #0f6cbd; outline-offset: 2px; }
```

> Dacă template-ul tău folosește un `PowerProvider` care apelează inițializarea SDK-ului, păstrează-l în `main.tsx` în jurul lui `<App />`.

### Pasul 8 — rulare locală (15 min)

```powershell
npm run dev
```

- În funcție de versiune, scriptul `dev` pornește Vite **și** un proxy local pentru connectori (în preview: `pac code run` rulat în paralel; în versiuni noi, plugin-ul Vite face asta). Verifică `package.json`.
- În consolă apare un URL **Local Play** de forma (aproximativ):

```
https://apps.powerapps.com/play/e/<environmentId>/a/local?_localAppUrl=http://localhost:3000/&_localConnectionUrl=...
```

- Deschide-l **în același profil de browser** în care ești autentificat în tenant. Aplicația rulează în player-ul Power Apps, dar codul vine de pe `localhost:3000` (cu HMR).
- Dacă browserul cere permisiunea de *local network access*, acceptă — altfel player-ul nu poate încărca `localhost`.
- Deschiderea directă `http://localhost:3000` **nu** funcționează pentru date: lipsește contextul Power Platform (autentificare, connectori).

Testează:
1. Lista de candidați se încarcă; filtrul pe status funcționează.
2. Schimbă statusul unui candidat → mesaj de succes → verifică în aplicația model-driven că `rcm_status` s-a schimbat.
3. Selectează un candidat cu aplicații *Pending* → **Aprobă** → status actualizat.
4. Autentifică-te (sau cere unui coleg) ca `RCM Recruiter` fără Write pe `rcm_application` → aprobarea afișează eroarea de privilegiu din Dataverse (securitatea rămâne pe server).

### Pasul 9 — build și publicare (10 min)

```powershell
npm run build
pac code push
```

- `npm run build` → `dist/`.
- `pac code push` încarcă build-ul în environment și creează/actualizează aplicația (ID-ul aplicației se scrie în `power.config.json` la primul push). Output-ul afișează URL-ul aplicației.
- make.powerapps.com → *Apps* → **Recruitment Code App** apare (tip code app). Deschide-o.
- **Share**: *⋯ → Share* → adaugă utilizatori/grupuri Entra; utilizatorii au nevoie de **rol Dataverse** și **licență Power Apps Premium**.
- Adaugă aplicația în soluția `RecruitmentCRM` dacă versiunea curentă suportă code apps în soluții (*Add existing → App → Code app*; verifică documentația — subiect pentru Ziua 21/25).

### Pasul 10 — secrete și Git (5 min)

- Caută în proiect: nu trebuie să existe `client_secret`, token-uri, connection strings, chei API.

```powershell
cd C:\roweb\DynamicGit\Learn\src\codeapps\recruitment-codeapp
Select-String -Path .\src\**\*.ts, .\src\**\*.tsx -Pattern "secret|password|Bearer|apikey" -SimpleMatch
```

- `power.config.json` conține ID-uri (environment, app, connection references) — **nu secrete**; îl poți versiona. Dacă echipa folosește environment-uri diferite per developer, discută dacă îl versionați sau îl generați.
- `.gitignore` trebuie să conțină `node_modules/` și `dist/`.

```powershell
cd C:\roweb\DynamicGit\Learn
git add src/codeapps/recruitment-codeapp
git commit -m "Ziua 15: recruitment code app (React + TS + Dataverse)"
```

---

## 4. Testare și verificare (45 min)

- [ ] Setarea code apps este activă în `RCM-DEV` (PPAC → Settings → Features).
- [ ] `pac code help` listează `init`, `add-data-source`, `push` (și eventual `run`, `list`).
- [ ] `power.config.json` există și conține environment-ul corect.
- [ ] `src/generated` conține modele și servicii pentru `rcm_candidate` și `rcm_application`.
- [ ] Local play: lista de candidați, filtrul și actualizarea statusului funcționează.
- [ ] Aprobarea unei aplicații *Pending* funcționează și se vede în model-driven app.
- [ ] Un utilizator fără privilegii primește eroare controlată (securitatea Dataverse se aplică).
- [ ] `npm run build` + `pac code push` publică aplicația; apare în *Apps*.
- [ ] Aplicația a fost partajată cu cel puțin un utilizator/grup de test.
- [ ] Niciun secret în cod; `node_modules` și `dist` ignorate.
- [ ] Poți explica în 2 minute diferența code app / canvas / model-driven / custom page / PCF.
- [ ] [Testul zilei](../teste/ziua-15-test.md) ≥ 80%.

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| `pac code` necunoscut | PAC CLI vechi | `dotnet tool update --global Microsoft.PowerApps.CLI.Tool` |
| `pac code push` eșuează: code apps not enabled | Setarea din PPAC dezactivată | Activează *Power Apps code apps* în environment |
| Datele nu se încarcă pe `http://localhost:3000` | Lipsește contextul player-ului | Folosește URL-ul *Local Play* |
| Local play: pagină goală / eroare de rețea | Proxy-ul local nu rulează sau browserul blochează local network access | Verifică scriptul `dev` (Vite + proxy), acceptă permisiunea în browser, același profil |
| Erori TS în `src/generated` după upgrade SDK | Fișiere generate cu altă versiune | Regenerează data sources (`pac code delete-data-source` / `add-data-source` — verifică numele comenzilor) |
| `403` / „principal user is missing privilege” | Rol Dataverse insuficient | Ajustează rolul (Ziua 4) — nu ocoli din cod |
| Aplicația e blocată după adăugarea unui connector | **DLP** | Verifică data policy; connectorii trebuie să fie în același grup |
| Utilizatorii nu pot deschide aplicația | Lipsă licență Premium sau aplicația nepartajată | Licență + Share + rol |
| Filtru pe lookup nu întoarce nimic | Ai folosit `rcm_candidateid eq ...` | `_rcm_candidateid_value eq <guid>` |
| `npm run build` OK, dar aplicația publicată are 404 la assets | `base` absolut în Vite | `base: "./"` (sau setarea din template) |

## 6. Extensii opționale

1. **Paginare și căutare** în listă (top + skip token, dacă serviciul generat le expune).
2. **Fluent UI React v9** pentru un aspect consistent cu Power Platform (`@fluentui/react-components`).
3. **Office 365 Users connector** ca al doilea data source (`pac code add-data-source -a shared_office365users -c <connectionId>`) pentru a afișa profilul utilizatorului curent; observă cum conexiunea e creată de utilizator, nu în cod.
4. **Strategia A** pentru acțiune: încearcă connectorul Microsoft Dataverse și metoda de acțiune unbound; compară cu varianta B.
5. Pregătire pentru Ziua 25: notează ce ar trebui configurat la CSP (domeniile la care face apeluri aplicația) și ce telemetrie ai vrea (erori, timpi).

---

## Checkpoint săptămânal (30 min)

### Mini-demo săptămâna 3 (10–12 minute, cronometrat)

Prezintă (ideal cuiva sau înregistrează-te):

1. **Client API (Ziua 11):** formularul *Candidate* — status implicit, tab *Evaluation* ascuns/vizibil, notificări, OnSave blocat pentru *Approved* fără email.
2. **Xrm.WebApi + commands (Ziua 12):** comanda *Verifică aplicațiile* (OData + FetchXML), comanda *Aprobă* (confirm dialog → Custom API → refresh), butonul ascuns pentru aplicații aprobate.
3. **PCF (Ziua 13–14):** `CandidateScoreControl` pe `rcm_score` — tastatură, rating, benchmark, stare disabled; arată `RecruitmentPcfSolution` și zip-ul Release.
4. **Code app (Ziua 15):** listare, schimbare status, aprobare; arată că nu există secrete și că aplicația respectă rolurile.
5. Răspunde la 3 întrebări „de ce”: *de ce formContext și nu Xrm.Page?*, *de ce version bump în manifest?*, *când code app vs PCF vs custom page?*

### Checklist checkpoint

- [ ] Web resources (`rcm_/js/candidate.form.js`, `candidate.commands.js`, `application.commands.js`, `rcm_/html/approve.dialog.html`) sunt în soluția `RecruitmentCRM`.
- [ ] Comenzile moderne și component library-ul lor sunt în soluție.
- [ ] Controlul PCF este în `RecruitmentPcfSolution` (și/sau adăugat în `RecruitmentCRM`).
- [ ] Code app-ul publicat și partajat.
- [ ] Soluția exportată/unpacked actualizată (Ziua 1 workflow):

```powershell
cd C:\roweb\DynamicGit\Learn
pac solution export --name RecruitmentCRM --path .\out\RecruitmentCRM.zip --overwrite
pac solution unpack --zipfile .\out\RecruitmentCRM.zip --folder .\src\solutions\RecruitmentCRM --allowDelete --allowWrite
```

> Asigură-te că folderul `out/` este în `.gitignore`.

### Commit și tag

```powershell
cd C:\roweb\DynamicGit\Learn
git add .
git commit -m "Week 3: client scripts, commands, PCF, code app"
git tag week-3
git push origin main --tags     # dacă ai remote configurat
```

---

## 7. Sumar — ce trebuie reținut

- **Code apps** = SPA (React/TS/Vite) scrisă de pro devs, găzduită și guvernată de Power Platform; verifică stadiul **preview/GA** și limitările curente.
- Prerechizite: **setarea de environment** pentru code apps (PPAC → Settings → Features), **Power Apps Premium** pentru utilizatori, Node LTS, PAC CLI recent.
- Flux: scaffold Vite → **`pac code init`** (`power.config.json`) → client library npm → **`pac code add-data-source -a dataverse -t <logicalname>`** → `npm run dev` (Local Play) → `npm run build` → **`pac code push`** → Share.
- `add-data-source` generează **modele și servicii TypeScript tipizate** (`getAll`, `get`, `create`, `update`, `delete`); nu edita fișierele generate.
- Accesul la date trece prin **connectori Power Platform în contextul utilizatorului** → rolurile Dataverse se aplică; **fără token-uri, client secrets sau connection strings în cod**.
- `power.config.json` conține ID-uri, nu secrete.
- **DLP policies**, sharing, Conditional Access, quarantine se aplică code apps ca oricărei aplicații Power Apps.
- Local play: aplicația rulează în player-ul Power Apps cu cod servit de `localhost`; `localhost` direct nu are context de date.
- Alegere: câmp/grid custom → **PCF**; pagină/dialog în MDA de maker → **custom page**; app low-code multi-sursă → **canvas**; procese pe date relaționale → **model-driven**; app web completă scrisă de developeri → **code app**.
- Filtrarea după lookup rămâne OData standard: `_rcm_candidateid_value eq <guid>`.
- Acțiunile/Custom API din code apps: verifică suportul curent (data source Dataverse sau connectorul Microsoft Dataverse); logica autoritară rămâne server-side.
- Checkpoint: `git tag week-3` după mini-demo și export/unpack al soluției.
