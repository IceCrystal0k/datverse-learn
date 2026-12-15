# Ziua 25 — Code apps: deployment, monitoring și securitate

> Săptămâna 5 · ~5,5 h · Traseu Microsoft Learn: *Build professional Power Apps experiences* → *Deploy and operate secure Power Apps code apps* (și *Design and deliver secure Power Platform solutions* pentru Managed Environments) · Test: [ziua-25-test.md](../teste/ziua-25-test.md)

---

## Obiectivele zilei

1. Publici code app-ul React din Ziua 15 (`npm run build` + `pac code push`) și îl adaugi în soluția `RecruitmentCRM`.
2. Partajezi aplicația corect: **app sharing** (user / co-owner) + **security roles** Dataverse + licențe.
3. Configurezi **Content Security Policy (CSP)** pentru code apps (report-only → enforced) și înțelegi directivele.
4. Explici **connection consent** și efectul **DLP** asupra code apps.
5. Investighezi probleme cu **Power Apps Monitor**, **browser DevTools** (Network, Performance, Console) și **Application Insights** (export de telemetrie din admin center + SDK JavaScript în aplicația React).
6. Testezi performanța: **Lighthouse**, **bundle size**, **paginare**, **`$select`**; adaugi error handling și logging.
7. Cunoști funcțiile **Managed Environments** relevante: usage insights, sharing limits, solution checker enforcement, IP firewall etc.
8. Închei săptămâna cu **checkpoint**-ul și `git tag week-5`.

## Prerechizite

- Code app-ul din Ziua 15 în `src/codeapps/recruitment-codeapp` (React + TypeScript + Vite, inițializat cu `pac code init`, cu data source Dataverse pe `rcm_candidate` adăugat cu `pac code add-data-source`).
- În `RCM-DEV` funcționalitatea **code apps** activată (Ziua 15).
- Doi utilizatori de test cu roluri `RCM Recruiter` / `RCM Sales Manager` și licență **Power Apps Premium** (sau trial / Developer Plan pentru propriul cont — code apps sunt o funcționalitate premium; verifică cerințele de licență).
- Abonament Azure pentru o resursă **Application Insights**.
- Zilele 21–22: soluție versionată, pipeline funcțional.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Ciclul de viață code apps, sharing, CSP, consent, DLP, monitoring, App Insights, performanță, Managed Environments |
| Laborator | 150 min | Build + push, sharing, CSP, App Insights SDK, error boundary, investigații cu Monitor/DevTools/App Insights, performanță |
| Testare + întrebări | 60 min | Checklist + [test](../teste/ziua-25-test.md) |
| Recapitulare | 30 min | Checkpoint săptămânal, sumar, `git tag week-5` |

---

## 1. Teorie (90 min)

### 1.1 Module de parcurs

- *Power Apps code apps overview* și *Deploy and publish code apps* (comenzile `pac code`).
- *Content Security Policy for code apps* (configurare în Power Platform admin center).
- *Share a canvas app / code app* și *Security roles for Dataverse*.
- *Monitor overview* (Power Apps Monitor) și *Debug apps with browser tools*.
- *Export data to Application Insights* (Power Platform admin center → Data export) și *Application Insights JavaScript SDK*.
- *Managed Environments overview* (usage insights, limit sharing, solution checker, IP firewall).

### 1.2 Ciclul de viață al unui code app

```
 dev local                        build                           publicare                      runtime
┌─────────────────┐  npm run build  ┌───────────┐  pac code push  ┌─────────────────────┐   ┌──────────────────────────┐
│ Vite dev server │ ──────────────▶ │  dist/    │ ──────────────▶ │ App în RCM-DEV      │ ─▶│ Power Apps host (iframe) │
│ + Power Apps SDK│                 │ (static)  │                 │ (opțional în soluție)│   │  auth Entra ID, conexiuni│
│ (npm run dev)   │                 └───────────┘                 └─────────────────────┘   │  DLP, CSP, consent       │
└─────────────────┘                                                                          └──────────────────────────┘
```

- **Code app** = SPA (React/Vue/orice) găzduită de Power Apps. Codul rulează **în browser**; accesul la date se face prin **Power Apps SDK** (`@microsoft/power-apps`) și **conexiuni Power Platform** (Dataverse, conectori) — fără secrete în cod, autentificarea e a utilizatorului (Entra ID) gestionată de host.
- `power.config.json` (generat de `pac code init`) conține environment-ul, numele aplicației, data sources. Serviciile/modelele generate de `pac code add-data-source` stau într-un folder `src/generated` (structura exactă depinde de versiunea SDK).
- `pac code push` încarcă build-ul (`dist/`) ca nouă versiune a aplicației în environment. Poți publica direct într-o soluție (verifică opțiunea `--solutionName` cu `pac code push --help`); altfel adaugi aplicația cu *Add existing → App → Code app* (sau *Canvas app*, în funcție de cum o afișează portalul).
- ALM: code app-ul e component de soluție → călătorește cu pipeline-ul din Ziua 22. Codul sursă rămâne în Git, build-ul în pipeline.

### 1.3 Sharing și securitate

Trei straturi, toate necesare:

| Strat | Ce controlează | Unde |
|---|---|---|
| **App sharing** | Cine poate deschide aplicația (User) / edita și partaja (Co-owner) | make.powerapps.com → Apps → `…` → Share |
| **Security roles Dataverse** | Ce date vede/modifică utilizatorul (row/column level) | Dialogul Share poate atribui rolul; sau PPAC → Users |
| **Licențiere** | Dreptul de a rula o aplicație premium | Power Apps Premium / per app / pay-as-you-go |

- Partajarea aplicației **nu** dă acces la date; fără rol Dataverse, aplicația se deschide dar apelurile întorc 403.
- Partajează cu **grupuri de securitate Entra ID**, nu cu persoane individuale (mai ușor de administrat).
- **Conexiuni**: Dataverse folosește identitatea utilizatorului. Pentru alți conectori (ex. Office 365 Users), utilizatorul vede la prima rulare un dialog de **consent** pentru conexiune; până nu acceptă, apelurile eșuează. Administratorii pot sări consent-ul pentru anumiți conectori first-party (comandă PowerShell de admin pentru aplicații — verifică dacă se aplică și code apps).
- **DLP**: code apps respectă data policies — dacă aplicația folosește conectori din grupuri incompatibile sau blocați, lansarea e blocată (verifică în documentație momentul aplicării: la publicare și/sau la lansare).

### 1.4 Content Security Policy pentru code apps

- CSP = header HTTP care spune browserului de unde are voie pagina să încarce scripturi, stiluri, imagini, să facă `fetch`, să fie încadrată în iframe. Atenuează **XSS** și **exfiltrarea de date**.
- Pentru code apps, CSP se configurează de administrator la nivel de **environment** în **Power Platform admin center** (Environment → Settings → *Privacy + Security* → *Content security policy*, cu o secțiune dedicată code apps — **verifică locația exactă și starea preview/GA**; poate fi configurat și prin Power Platform API).
- Moduri: **Report-only** (încălcările doar raportate, nimic blocat — începi aici) și **Enforced** (încălcările sunt blocate). Poți configura un **endpoint de raportare** pentru încălcări.
- Directive tipice (verifică lista suportată):

| Directivă | Controlează | Exemplu pentru proiect |
|---|---|---|
| `default-src` | Fallback pentru celelalte | `'self'` |
| `script-src` | Surse JavaScript | `'self'` (fără `'unsafe-inline'`, fără CDN-uri necunoscute) |
| `style-src` | CSS | `'self'` (eventual `'unsafe-inline'` dacă librăria UI o cere) |
| `img-src` | Imagini | `'self' data: https://*.blob.core.windows.net` |
| `font-src` | Fonturi | `'self'` |
| `connect-src` | `fetch`/XHR/WebSocket | `'self' https://*.in.applicationinsights.azure.com` (pentru telemetrie) |
| `frame-src` | Iframe-uri încărcate de aplicație | `'none'` |
| `frame-ancestors` | Cine poate încadra aplicația | domeniile Power Apps / Teams (gestionate de platformă) |

- Consecință practică: dacă adaugi Application Insights SDK, trebuie să permiți endpoint-ul de ingestie în `connect-src`; altfel, în modul Enforced, telemetria e blocată (vezi eroarea CSP în Console). Accesul la API-uri externe direct prin `fetch` din code app e descurajat — folosește **conectori** (inclusiv custom connectors), care trec prin DLP.

### 1.5 Monitoring — ce unealtă pentru ce întrebare

| Întrebare | Unealtă |
|---|---|
| Ce apeluri face aplicația, cât durează, ce răspund? (sesiune live, pas cu pas) | **Power Apps Monitor** (Live monitor) — pentru model-driven și canvas; verifică suportul pentru code apps |
| Ce face JS-ul meu în browser? Erori, request-uri, timp de randare | **Browser DevTools**: Console, Network (filtru `api/data`, `$batch`, durate, status), Performance (flame chart), Application (storage), Lighthouse |
| Ce s-a întâmplat ieri la utilizatorul X? Tendințe, alerte, corelare | **Application Insights** |

**Power Apps Monitor**:
- Model-driven: deschizi aplicația cu parametrul `&monitor=true` în URL → apare butonul **Monitor** în command bar → sesiune în tab nou; vezi evenimente de form load, `RetrieveMultiple`, apeluri Web API, timpi KPI (FullLoad), erori de script.
- Canvas: din Power Apps Studio → *Advanced tools* → *Monitor*, sau din lista Apps → `…` → *Monitor* (*Live monitor*).
- Poți invita alți utilizatori în sesiune (ex. un utilizator care reproduce problema) — datele lor apar la tine. Sesiunile pot fi descărcate și partajate.

**Application Insights pentru Power Platform** (două surse):
1. **Data export din admin center** (PPAC → *Analytics* / *Data export* → *Application Insights* → New data export): trimite telemetrie de platformă — Dataverse (API calls, plugin execution, performanță formulare model-driven), Power Automate (cloud flow runs), alte surse în funcție de disponibilitate — într-o resursă App Insights per environment. **Necesită Managed Environments** (verifică). Tabelele: `requests`, `dependencies`, `exceptions`, `pageViews`, `traces`.
2. **SDK în aplicație**: canvas apps au setarea *Instrumentation key / connection string* în proprietățile aplicației; pentru **code apps** adaugi tu **Application Insights JavaScript SDK** (`@microsoft/applicationinsights-web`) în React.

- **Connection string**-ul App Insights **nu este un secret** (ajunge oricum în browser), dar este **specific environment-ului** (DEV/TEST/PROD) → îl ții în configurare (`VITE_APPINSIGHTS_CONNECTION_STRING` setat în pipeline), nu hardcodat. Atenție: oricine îl citește poate trimite telemetrie falsă — nu folosi App Insights ca sursă de audit.
- Confidențialitate: nu loga date personale (email, telefon candidat) în telemetrie; folosește ID-uri.

### 1.6 Performanță

- **`$select`** — cere doar coloanele afișate (în serviciul generat: opțiunea `select`). Fără ea, Dataverse returnează toate coloanele.
- **Paginare** — `top`/page size + continuare (`@odata.nextLink` / skip token prin SDK); nu încărca 5.000 de rânduri într-un grid.
- **Filtrare server-side** (`$filter`), nu în JavaScript după ce ai adus totul.
- **Bundle size** — `vite build` afișează dimensiunea; analizează cu un vizualizator (ex. `npx vite-bundle-visualizer`); **code splitting** cu `React.lazy` pentru pagini rar folosite; evită librării mari pentru funcții mici.
- **Lighthouse** (DevTools → Lighthouse) — Performance, Accessibility, Best practices; atenție, aplicația rulează în iframe-ul host-ului — rulează pe build-ul local (`vite preview`) pentru măsurători comparabile ale bundle-ului tău, și folosește tab-ul Performance pe aplicația publicată.
- **Debounce** la căutare (300 ms), **memoizare** (`useMemo`, `React.memo`), **virtualizare** pentru liste lungi.

### 1.7 Error handling și logging

- **Error boundary** React pentru erori de randare → mesaj prietenos + `trackException`.
- Wrapper pentru apelurile de date: `try/catch`, mesaj în UI, `trackException` cu proprietăți (operație, durată), fără date personale.
- Coduri tipice: **401** (sesiune expirată → host-ul reautentifică), **403** (lipsă rol), **429** (throttling — retry cu backoff, respectă `Retry-After`), **412** (concurență optimistă — vezi Ziua 8).
- Corelare: App Insights generează operation id; pentru request-uri către Dataverse prin SDK nu poți controla headerele, deci corelarea se face pe timp + utilizator.

### 1.8 Managed Environments — funcții relevante

| Funcție | Ce face |
|---|---|
| **Usage insights** | Email săptămânal (weekly digest) către admini cu aplicații/flows active, neutilizate, cele mai populare |
| **Limit sharing** | Restricționează partajarea aplicațiilor canvas (și, după caz, code apps — verifică): interzice partajarea cu grupuri de securitate / „Everyone”, limitează numărul de persoane |
| **Solution checker enforcement** | None / Warn / Block la importul soluțiilor |
| **Data policies view** | Vizibilitatea politicilor DLP aplicate environment-ului |
| **Maker welcome content** | Mesaj afișat makerilor la prima intrare |
| **IP firewall**, **IP cookie binding** | Acces la Dataverse doar din intervale IP permise; sesiuni legate de IP |
| **Customer-managed key**, **Lockbox**, **Extended backup** | Securitate și conformitate avansate |
| **Pipelines**, **Git integration**, **Export către App Insights** | ALM și monitorizare (Ziua 22, azi) |
| **Environment groups & rules** | Aplici aceleași reguli pe mai multe environment-uri |

---

## 2. Setări și instalări

### 2.1 Unelte

```powershell
pac --version                      # ultima versiune, cu comenzile "pac code"
pac code --help                    # verifică subcomenzile disponibile (init, add-data-source, push, list...)
node --version                     # v22.x / v24.x
cd c:\roweb\DynamicGit\Learn\src\codeapps\recruitment-codeapp
npm install @microsoft/applicationinsights-web @microsoft/applicationinsights-react-js
```

### 2.2 Power Platform admin center

1. **Code apps activate**: Environments → `RCM-DEV` (și `RCM-TEST`) → Settings → **Product → Features** → *Power Apps code apps* = **On** (denumirea poate varia). **De ce**: altfel `pac code push` / lansarea eșuează. Verificare: `pac code push` reușește.
2. **CSP pentru code apps**: Environments → `RCM-DEV` → Settings → **Product → Privacy + Security** → *Content security policy* → secțiunea pentru code apps → **Report-only** activ, adaugă `connect-src` pentru App Insights (vezi Pas 4). Verifică denumirile în documentație.
3. **Managed Environments** pe `RCM-TEST` (dacă nu l-ai activat în Ziua 21–22): Environments → `RCM-TEST` → *Enable Managed Environments* → bifează *Usage insights*, *Limit sharing* (ex. *Exclude sharing with security groups* = off, limită 20 persoane — pentru test), *Solution checker* = Warn.
4. **Data export → Application Insights** (necesită Managed Environment): PPAC → **Manage → Data export** (sau *Analytics → Data export*) → **App Insights → New data export** → alege `RCM-TEST`, abonamentul, resursa `appi-rcm-test`. Telemetria apare după un timp (până la 24 h pentru prima configurare — verifică).

### 2.3 Azure — resursa Application Insights

```powershell
az group create --name rg-rcm-monitor --location westeurope
az monitor log-analytics workspace create --resource-group rg-rcm-monitor --workspace-name log-rcm --location westeurope
$ws = az monitor log-analytics workspace show -g rg-rcm-monitor -n log-rcm --query id -o tsv
az monitor app-insights component create --app appi-rcm-dev --location westeurope --resource-group rg-rcm-monitor --workspace $ws --application-type web
az monitor app-insights component show --app appi-rcm-dev -g rg-rcm-monitor --query connectionString -o tsv
```

(comenzile `az monitor app-insights` pot necesita extensia `application-insights`: `az extension add --name application-insights`). Repetă pentru `appi-rcm-test`.

### 2.4 Configurarea per environment în aplicație

`src/codeapps/recruitment-codeapp/.env.development` (comis — nu e secret, dar e de DEV):

```dotenv
VITE_APPINSIGHTS_CONNECTION_STRING=InstrumentationKey=<guid>;IngestionEndpoint=https://westeurope-5.in.applicationinsights.azure.com/;LiveEndpoint=https://westeurope.livediagnostics.monitor.azure.com/
VITE_APP_ENV=DEV
```

Pentru TEST/PROD valoarea se injectează în pipeline (variabilă GitHub `APPINSIGHTS_CONNECTION_STRING_TEST`) înainte de `npm run build`. Adaugă `.env.local` în `.gitignore` pentru override-uri personale.

---

## 3. Laborator pas cu pas (150 min)

### Pas 1 — Build și push (15 min)

```powershell
cd c:\roweb\DynamicGit\Learn\src\codeapps\recruitment-codeapp
pac auth select --name RCM-DEV
npm ci
npm run build          # tsc -b && vite build → dist/
pac code push          # publică dist/ ca versiune nouă a aplicației (citește power.config.json)
```

1. Notează dimensiunea bundle-ului afișată de Vite (`dist/assets/index-*.js`, gzip).
2. make.powerapps.com → `RCM-DEV` → **Apps** → aplicația apare ca *Code app* → **Play**.
3. Adaug-o în soluție: Solutions → `RecruitmentCRM` → **Add existing → App** → alege code app-ul (sau folosește opțiunea de soluție a `pac code push`, dacă e disponibilă).
4. Rulează `export-and-commit` (Ziua 22) → în `src/solutions/RecruitmentCRM/src` apare componenta aplicației.

### Pas 2 — Sharing și roluri (15 min)

1. Apps → code app → `…` → **Share** → adaugă utilizatorul `recruiter@...` ca **User**; în același dialog, la *Data permissions*, atribuie rolul **RCM Recruiter** (dacă dialogul îl oferă; altfel PPAC → Users → Manage security roles).
2. Adaugă colegul `admin@...` ca **Co-owner**.
3. Testează în InPrivate cu `recruiter@...`:
   - aplicația se deschide; lista arată doar candidații permiși;
   - scoate temporar rolul `RCM Recruiter` → aplicația se deschide, dar lista dă eroare **403** (vezi în Network) → demonstrează diferența *app sharing* vs *data access*. Repune rolul.
4. Dacă aplicația folosește un conector în afara Dataverse (ex. *Office 365 Users* pentru poza utilizatorului), observă **dialogul de consent** la prima lansare.

### Pas 3 — Application Insights SDK (25 min)

`src/codeapps/recruitment-codeapp/src/telemetry.ts`:

```ts
import { ApplicationInsights, SeverityLevel } from "@microsoft/applicationinsights-web";
import { ReactPlugin } from "@microsoft/applicationinsights-react-js";

const connectionString = import.meta.env.VITE_APPINSIGHTS_CONNECTION_STRING as string | undefined;

export const reactPlugin = new ReactPlugin();

export const appInsights: ApplicationInsights | null = connectionString
  ? new ApplicationInsights({
      config: {
        connectionString,
        extensions: [reactPlugin],
        enableAutoRouteTracking: true,      // page views la schimbarea rutei (SPA)
        disableCookiesUsage: true,          // fără cookies de tracking
        disableAjaxTracking: false,         // dependențe fetch/XHR
        enableUnhandledPromiseRejectionTracking: true,
      },
    })
  : null;

if (appInsights) {
  appInsights.loadAppInsights();
  appInsights.addTelemetryInitializer((item) => {
    item.tags = item.tags ?? {};
    item.tags["ai.cloud.role"] = "recruitment-codeapp";
    item.data = { ...(item.data ?? {}), appEnv: import.meta.env.VITE_APP_ENV ?? "unknown" };
  });
}

export function logError(error: unknown, operation: string, extra?: Record<string, string>): void {
  const exception = error instanceof Error ? error : new Error(String(error));
  appInsights?.trackException({ exception, severityLevel: SeverityLevel.Error }, { operation, ...extra });
  console.error(`[${operation}]`, exception);
}

export async function tracked<T>(operation: string, fn: () => Promise<T>): Promise<T> {
  const start = performance.now();
  try {
    const result = await fn();
    appInsights?.trackEvent({ name: operation }, { durationMs: String(Math.round(performance.now() - start)), success: "true" });
    return result;
  } catch (err) {
    appInsights?.trackEvent({ name: operation }, { durationMs: String(Math.round(performance.now() - start)), success: "false" });
    logError(err, operation);
    throw err;
  }
}
```

`src/codeapps/recruitment-codeapp/src/ErrorBoundary.tsx`:

```tsx
import { Component, type ErrorInfo, type ReactNode } from "react";
import { logError } from "./telemetry";

type Props = { children: ReactNode };
type State = { hasError: boolean };

export class ErrorBoundary extends Component<Props, State> {
  state: State = { hasError: false };

  static getDerivedStateFromError(): State {
    return { hasError: true };
  }

  componentDidCatch(error: Error, info: ErrorInfo): void {
    logError(error, "render", { componentStack: info.componentStack ?? "" });
  }

  render() {
    if (this.state.hasError) {
      return (
        <div role="alert" style={{ padding: 16 }}>
          A apărut o eroare neașteptată. Reîncarcă aplicația; dacă problema persistă, contactează administratorul.
        </div>
      );
    }
    return this.props.children;
  }
}
```

`src/main.tsx` — împachetează aplicația:

```tsx
import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { AppInsightsContext } from "@microsoft/applicationinsights-react-js";
import { reactPlugin } from "./telemetry";
import { ErrorBoundary } from "./ErrorBoundary";
import App from "./App";

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <AppInsightsContext.Provider value={reactPlugin}>
      <ErrorBoundary>
        <App />
      </ErrorBoundary>
    </AppInsightsContext.Provider>
  </StrictMode>
);
```

> Dacă `main.tsx` din Ziua 15 conține deja un provider al Power Apps SDK (inițializare), păstrează-l și adaugă provider-ele de mai sus în interiorul lui.

Folosire în lista de candidați (serviciul generat de `pac code add-data-source`; numele exact al clasei și al opțiunilor — verifică în `src/generated`):

```ts
import { tracked } from "./telemetry";
import { Rcm_candidatesService } from "./generated/services/Rcm_candidatesService";

export async function loadCandidates(search: string) {
  const safe = search.replace(/'/g, "''");
  return tracked("loadCandidates", () =>
    Rcm_candidatesService.getAll({
      select: ["rcm_candidateid", "rcm_name", "rcm_status", "rcm_score"], // $select
      filter: safe ? `contains(rcm_name,'${safe}')` : undefined,          // filtrare pe server
      orderBy: ["rcm_score desc"],
      top: 50,                                                            // paginare / limită
    })
  );
}
```

Build + push din nou.

### Pas 4 — CSP report-only → enforced (20 min)

1. PPAC → `RCM-DEV` → CSP pentru code apps → **Report-only** On. Directive: `connect-src 'self'` (fără App Insights, intenționat).
2. Deschide aplicația → DevTools → **Console**: vezi mesaje *[Report Only] Refused to connect to 'https://westeurope-5.in.applicationinsights.azure.com/...'* — nimic blocat, doar raportat.
3. Adaugă `https://*.in.applicationinsights.azure.com` (și `https://*.livediagnostics.monitor.azure.com` dacă folosești Live Metrics) în `connect-src` → reîncarcă → mesajele dispar.
4. Comută pe **Enforced**. Verifică: telemetria ajunge (Network: request-uri `track` cu 200).
5. Test negativ: în cod adaugă temporar `fetch("https://example.com")` → în Enforced e blocat (eroare CSP în Console). Elimină codul.
6. Notează directivele finale în `src/codeapps/recruitment-codeapp/README.md`.

> Dacă interfața de CSP pentru code apps nu e disponibilă în tenantul tău, documentează pașii și verifică comportamentul implicit al platformei (ce domenii sunt permise by default) în documentație.

### Pas 5 — Investigație cu DevTools (20 min)

Scenariu: „Lista candidaților se încarcă greu.”

1. DevTools → **Network** → reîncarcă → filtrează după request-urile de date. Notează: număr de request-uri, dimensiunea răspunsului, durata.
2. Elimină temporar `select` din `loadCandidates` → rebuild/push (sau rulează local cu `npm run dev`) → compară dimensiunea răspunsului (toate coloanele, inclusiv formatted values). Repune `select`.
3. **Performance** → Record → reîncarcă → Stop: identifică *Long tasks* (> 50 ms), timpul de scripting vs rendering.
4. **Console**: verifică că nu există erori/warning-uri React (chei lipsă în liste, re-randări).
5. Simulează rețea lentă (*Network → Throttling → Slow 4G*) și verifică indicatorul de încărcare.

### Pas 6 — Investigație cu Power Apps Monitor (15 min)

Code app-ul folosește aceleași date ca aplicația model-driven; folosim Monitor pe model-driven (unde rulează PCF-ul din Ziua 14 și scripturile din Ziua 11):

1. Deschide aplicația **Recruitment CRM** (model-driven) și adaugă la URL `&monitor=true` → apare butonul **Monitor** → click → sesiune nouă în tab.
2. Deschide un formular de candidat → în Monitor vezi evenimentele de *Form load*, `RetrieveMultiple`, apeluri Web API, durate, erori de script (`console.error` din OnLoad).
3. Filtrează după categoria *Network* și sortează după durată → identifică cel mai lent request.
4. *Invite* → trimite link-ul sesiunii utilizatorului `recruiter@...` → el reproduce problema, tu vezi evenimentele lui.
5. Verifică dacă Monitor poate fi pornit și pentru code app (din lista Apps → `…` → Monitor) și notează rezultatul.

### Pas 7 — Application Insights: interogări (20 min)

Azure portal → `appi-rcm-dev` → **Logs** (KQL):

```kusto
// Erori din code app, ultimele 24 h
exceptions
| where timestamp > ago(24h)
| where cloud_RoleName == "recruitment-codeapp"
| project timestamp, operation = tostring(customDimensions.operation), type, outerMessage, user_Id
| order by timestamp desc
```

```kusto
// Durata operației loadCandidates (p50/p95)
customEvents
| where name == "loadCandidates"
| extend durationMs = todouble(customDimensions.durationMs), success = tostring(customDimensions.success)
| summarize count(), p50 = percentile(durationMs, 50), p95 = percentile(durationMs, 95) by success, bin(timestamp, 1h)
```

```kusto
// Dependențe (fetch/XHR) lente sau eșuate
dependencies
| where timestamp > ago(24h) and cloud_RoleName == "recruitment-codeapp"
| summarize count(), avg(duration), failures = countif(success == false) by target, name
| order by failures desc, avg_duration desc
```

1. Provoacă o eroare: în aplicație caută un text care declanșează un filtru invalid (ex. elimină temporar escaping-ul și caută `O'Brien`) → vezi excepția în `exceptions` cu `operation = loadCandidates`. Repune escaping-ul.
2. Creează o **alertă** (Alerts → New alert rule → Custom log search: `exceptions | where cloud_RoleName == "recruitment-codeapp"` > 5 în 15 min) — doar ca exercițiu.
3. Pentru `RCM-TEST` (după data export din PPAC): explorează tabelele `requests`/`dependencies` cu telemetria Dataverse (operații API, pluginuri) — dacă au apărut deja date.

### Pas 8 — Performanță: bundle și Lighthouse (15 min)

```powershell
npm run build
npx vite-bundle-visualizer      # deschide un treemap cu modulele din bundle
```

1. Identifică cel mai mare modul. Dacă e o pagină rar folosită (ex. „Statistici”), încarc-o lazy:

```tsx
import { lazy, Suspense } from "react";
const StatsPage = lazy(() => import("./pages/StatsPage"));
// ...
<Suspense fallback={<div>Se încarcă…</div>}><StatsPage /></Suspense>
```

2. `npm run build` → compară dimensiunea chunk-ului principal.
3. `npx vite preview` → DevTools → **Lighthouse** → Performance + Accessibility → notează scorurile (rețineți: datele nu se încarcă în afara host-ului, dar bundle-ul și accesibilitatea UI pot fi evaluate).
4. Notează rezultatele în README-ul aplicației.

### Pas 9 — Livrare prin pipeline (5 min)

Adaugă în `build-and-release.yml` (Ziua 22), înainte de pack, un job care construiește aplicația cu connection string-ul de TEST (opțional, dacă livrezi code app-ul prin soluție):

```yaml
      - uses: actions/setup-node@v4
        with:
          node-version: "22"
      - name: Build code app (TEST config)
        working-directory: src/codeapps/recruitment-codeapp
        env:
          VITE_APPINSIGHTS_CONNECTION_STRING: ${{ vars.APPINSIGHTS_CONNECTION_STRING_TEST }}
          VITE_APP_ENV: TEST
        run: |
          npm ci
          npm run build
```

> Cum ajunge build-ul în componenta de soluție (push în DEV apoi export, sau push direct în TEST) depinde de suportul ALM curent pentru code apps — verifică documentația. Varianta sigură: `pac code push` în DEV → export soluție → import managed în TEST; în acest caz connection string-ul trebuie citit la runtime (ex. dintr-o environment variable Dataverse), nu la build.

---

## 4. Testare și verificare

- [ ] `npm run build` + `pac code push` reușesc; aplicația e în soluția `RecruitmentCRM`.
- [ ] Utilizatorul recruiter rulează aplicația; fără rol Dataverse primește 403 (demonstrat), cu rol vede doar datele permise.
- [ ] CSP: ai văzut încălcări în Report-only, ai ajustat `connect-src`, ai trecut pe Enforced și telemetria funcționează.
- [ ] Application Insights primește `pageViews`, `customEvents` (`loadCandidates`) și `exceptions`.
- [ ] Connection string-ul vine din `import.meta.env`, nu e hardcodat în componente.
- [ ] Error boundary afișează mesajul prietenos la o eroare de randare provocată.
- [ ] Ai folosit Monitor (`&monitor=true`) pe aplicația model-driven și ai identificat cel mai lent request.
- [ ] Ai comparat răspunsul cu și fără `$select` în Network.
- [ ] Bundle-ul a scăzut după lazy loading.
- [ ] Usage insights și limit sharing configurate pe `RCM-TEST` (Managed Environment).

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| `pac code push` eșuează | Code apps neactivate în environment / profil PAC greșit | Activează funcționalitatea în PPAC; `pac auth select` |
| Aplicația se deschide, dar lista e goală/eroare 403 | Utilizatorul nu are security role | Atribuie rolul `RCM Recruiter`; sharing ≠ acces la date |
| „Nu aveți licență” la deschidere | Code apps sunt premium | Power Apps Premium / per app / pay-as-you-go |
| Telemetria nu ajunge | CSP `connect-src` blochează endpoint-ul App Insights | Adaugă `https://*.in.applicationinsights.azure.com` |
| Erori CSP doar în PROD | Report-only în TEST, Enforced în PROD | Aliniază modurile; testează Enforced înainte |
| Apeluri conector eșuează la primul run | Utilizatorul nu a dat consent pentru conexiune | Acceptă dialogul de consent; documentează pentru utilizatori |
| Aplicația blocată la lansare | Conflict DLP (conectori în grupuri diferite) | Revizuiește data policy |
| Lista lentă | Fără `$select`, fără paginare, filtrare client-side | `select`, `top`, `filter` pe server |
| Date personale în App Insights | Logare de obiecte complete | Loghează ID-uri și coduri, nu entități |
| Monitor nu arată nimic | Lipsește `&monitor=true` / sesiune în alt tab | Repornește cu parametrul; folosește *Play* din Monitor |
| Data export App Insights indisponibil | Environment-ul nu e Managed | Activează Managed Environments |

## 6. Extensii opționale

- **Live Metrics** în App Insights și un **workbook** cu erorile pe versiuni ale aplicației (`appVersion` în telemetry initializer).
- Retry cu backoff exponențial pentru 429 în wrapper-ul `tracked`.
- Testare automată E2E cu **Playwright** pe aplicația publicată (autentificare cu un cont de test).
- **Environment groups** în PPAC cu reguli comune (sharing, solution checker) pentru `RCM-TEST` și un viitor `RCM-PROD`.
- Aplicarea CSP și pentru **model-driven apps** (setarea separată din același ecran) și verificarea scripturilor din Ziua 11.

---

## Checkpoint săptămânal (Săptămâna 5)

Mini-demo de 15 minute (înregistrează-l sau prezintă-l unui coleg):

1. **ALM** (Ziua 21): arată layer-ele unei coloane în `RCM-TEST`, env vars cu valori diferite DEV/TEST, connection references.
2. **CI/CD** (Ziua 22): rulează `export-and-commit` → PR → merge → `build-and-release` → aprobare → import în `RCM-TEST`.
3. **Copilot Studio** (Ziua 23): întreabă agentul despre candidați cu doi utilizatori diferiți; demonstrează refuzul unei modificări.
4. **MCP / Foundry** (Ziua 24): `search_candidates` în MCP Inspector și din agentul Foundry; explică cele două hop-uri de autentificare.
5. **Code app** (Ziua 25): aplicația publicată, o eroare provocată și găsită în Application Insights, CSP Enforced.

- [ ] Checklist de progres: *Săptămâna 5 — Deployment, monitoring și agent AI* bifat.

```powershell
cd c:\roweb\DynamicGit\Learn
git status                         # nimic necomis, fără secrete
git add .
git commit -m "Săptămâna 5: ALM, CI/CD, Copilot Studio, MCP/Foundry, code app monitoring"
git tag week-5
git push origin main --tags
```

Notează în `exam-prep/greseli/` întrebările greșite din testele zilelor 21–25 — le reiei în Ziua 26–28.

---

## 7. Sumar — ce trebuie reținut

- Deploy code app: `npm run build` (→ `dist/`) apoi **`pac code push`**; code apps trebuie **activate în environment**; sunt aplicații **premium**; se includ în soluție pentru ALM.
- Code app = SPA în browser, acces la date prin **Power Apps SDK + conexiuni**, autentificare Entra ID gestionată de host → **fără secrete** în cod.
- Acces = **app sharing** (User / Co-owner) **+ security role Dataverse** + licență. Sharing fără rol → 403 pe date. Partajează cu grupuri Entra ID.
- Conectorii non-Dataverse cer **consent** la prima rulare; **DLP** se aplică și code apps (aplicația poate fi blocată).
- **CSP** pentru code apps: configurat de admin pe environment în PPAC; începe cu **Report-only**, apoi **Enforced**; `connect-src` controlează `fetch`/XHR (ex. endpoint-ul App Insights), `script-src` sursele JS, `frame-ancestors` cine poate încadra aplicația.
- **Power Apps Monitor**: sesiune live (model-driven cu `&monitor=true`, canvas din Studio/Apps), evenimente de rețea, durate, erori, poți invita utilizatori.
- **DevTools**: Network (request-uri, dimensiune, status 401/403/429), Performance (long tasks), Console (erori CSP/JS), Lighthouse.
- **Application Insights**: (1) **data export din PPAC** pentru telemetria platformei (Dataverse, flows) — necesită **Managed Environments**; (2) **JS SDK** în code app (`@microsoft/applicationinsights-web`, `trackException`, `trackEvent`, page views).
- Connection string App Insights **nu e secret**, dar e **per environment** → configurare (`VITE_*`, pipeline), nu hardcodat; nu loga date personale.
- Performanță: **`$select`**, filtrare pe server, **paginare/top**, bundle mic (**code splitting**), debounce, virtualizare.
- Error handling: **error boundary** + wrapper cu `try/catch` și logare; tratează 403 (rol), 429 (retry cu `Retry-After`), 412 (concurență).
- **Managed Environments**: usage insights (weekly digest), **limit sharing**, solution checker enforcement, IP firewall, data policies view, Pipelines, Git integration, export App Insights, environment groups.
