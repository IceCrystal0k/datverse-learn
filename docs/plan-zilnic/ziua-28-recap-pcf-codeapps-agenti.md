# Ziua 28 — PCF, code apps, flows și agenți (recapitulare practică)

> Săptămâna 6 · ~5,5 h · Resurse: AB-400 study guide (traseele 2 și 3: *Build professional Power Apps experiences*, *Build automation and agent integrations*), documentația *Power Apps component framework*, *Power Apps code apps*, *Power Automate*, *Microsoft Copilot Studio* · Test: [ziua-28-test.md](../teste/ziua-28-test.md)

---

## Obiectivele zilei

1. Recreezi **cronometrat** (țintă ≤ 45 min) un control PCF simplu, de la `pac pcf init` până la controlul vizibil pe formular.
2. Conectezi o code app (proiect nou, minimal) la Dataverse și citești/actualizezi candidați fără secrete în cod.
3. Explici **oral, în 5 minute**, un scenariu cu un agent Copilot Studio: knowledge, tools, autentificare, securitate, publicare, ALM.
4. Poți recita lifecycle-ul complet pentru: **plugin, PCF, code app, cloud flow, agent Copilot Studio, soluție (ALM)** — fișele din secțiunea 1.

## Prerechizite

- Zilele 13–17 și 23–25 parcurse (PCF, code apps, flows, Copilot Studio, deployment).
- Node.js LTS, PAC CLI actualizat, `pac auth` activ pe `RCM-DEV`.
- Code apps activate în environment (setare de admin în Power Platform admin center — vezi secțiunea 2).
- Agentul *Recruitment Assistant* din Ziua 23 (sau notițele despre el).

## Agenda

| Interval | Durată | Activitate |
|---|---|---|
| 0:00–1:30 | 90 min | Recapitulare: cele 6 fișe de lifecycle + comparații |
| 1:30–1:45 | 15 min | Verificări environment |
| 1:45–2:35 | 50 min | Laborator A: PCF de la zero (cronometrat) |
| 2:35–3:25 | 50 min | Laborator B: code app → Dataverse |
| 3:25–4:15 | 50 min | Laborator C: scenariul agentului Copilot Studio (explicație + verificare în portal) |
| 4:15–5:00 | 45 min | Test zilnic |
| 5:00–5:30 | 30 min | Recapitulare, commit |

---

## 1. Teorie / recapitulare (90 min)

### 1.1 Ce recitești

| # | Subiect | Focus |
|---|---|---|
| 1 | PCF manifest și lifecycle | `control-type`, `usage` (bound/input/output), `of-type`, `feature-usage` (WebAPI, Utility), `init` / `updateView` / `getOutputs` / `destroy`, `notifyOutputChanged` |
| 2 | PCF packaging | `pac pcf push` vs `pac solution init` + `add-reference` + build; versiunea controlului |
| 3 | Code apps | arhitectura (app React/TS găzduită de Power Apps), data sources prin conectori, `pac code ...`, licențiere, CSP |
| 4 | Cloud flows | triggere Dataverse, trigger conditions, `runAfter` + scopes, child flows, connection references, concurrency |
| 5 | Copilot Studio | generative orchestration, topics, knowledge, tools (connector, flow, prompt, REST, MCP), autentificare, canale, solution ALM |

### 1.2 Fișa lifecycle — Plugin

| Fază | Ce se întâmplă | Unelte / comenzi |
|---|---|---|
| Dezvoltare | Class library `net462`, `IPlugin`, strong name (sau plugin package NuGet pentru dependențe) | VS, `pac plugin init` |
| Testare unitară | Mock `IServiceProvider` / FakeXrmEasy | xUnit/MSTest |
| Înregistrare | Assembly/package → plugin type → **step** (message, table, stage, mode, filtering attributes, images, user context) | `pac tool prt`, `pac plugin push` (update) |
| Execuție | Pipeline: PreValidation → PreOperation → Main → PostOperation; sync în tranzacție, async prin Async Service | — |
| Diagnostic | Plugin Trace Log, Plugin Profiler (replay în debugger), System Jobs (async) | PRT, *Settings → Plug-in Trace Log* |
| ALM | Assembly + steps adăugate în soluție → export managed → import | `pac solution export/import` |
| Update | Versiune assembly (major/minor schimbă identitatea — verifică regulile de versionare) | `pac plugin push` |
| Retragere | Ștergi step-urile, apoi plugin type-ul și assembly-ul (sau prin upgrade de soluție managed) | — |

### 1.3 Fișa lifecycle — PCF

| Fază | Ce se întâmplă | Comenzi |
|---|---|---|
| Inițializare | Proiect TS cu manifest, `index.ts`, `package.json` | `pac pcf init --namespace RecruitmentCrm --name X --template field\|dataset --run-npm-install` |
| Dezvoltare | Editezi `ControlManifest.Input.xml` + `index.ts` (opțional React; *virtual control* cu React/Fluent partajat de platformă) | — |
| Build | Generează `ManifestTypes.d.ts` și bundle-ul | `npm run build` |
| Test local | Test harness în browser cu valori simulate | `npm start watch` |
| Deploy rapid (dev) | Împinge controlul într-o soluție temporară în environment | `pac pcf push --publisher-prefix rcm` |
| Împachetare | Proiect de soluție `.cdsproj` care referă proiectul PCF | `pac solution init --publisher-name recruitmentlab --publisher-prefix rcm` → `pac solution add-reference --path ..\X` → `dotnet build` (sau `msbuild /t:build /restore`) |
| Configurare | Formular → coloană → *Components* → adaugi controlul (web/phone/tablet) | Form designer |
| Runtime | `init` (o dată) → `updateView` (la fiecare schimbare de date/dimensiune) → `notifyOutputChanged()` → `getOutputs()` → `destroy()` | — |
| Update | **Incrementezi `version` în manifest**, altfel platforma poate servi versiunea veche din cache | — |

### 1.4 Fișa lifecycle — Code app

> Code apps au fost introduse în preview în 2025; verifică în documentație statusul (GA/preview), comenzile `pac code` și numele pachetului SDK înainte de examen.

| Fază | Ce se întâmplă | Comenzi (verifică `pac code help`) |
|---|---|---|
| Prerechizite | Admin activează code apps în environment; userii au licență **Power Apps Premium**; Node.js LTS | PPAC |
| Scaffold | Proiect Vite React + TypeScript (sau template oficial) | `npm create vite@latest` / template |
| Inițializare | Leagă proiectul de environment, creează `power.config.json` | `pac code init --displayName "..."` |
| Date | Adaugi surse de date prin **conectori** (Dataverse, SQL, Office 365 Users…); se generează modele și servicii TypeScript | `pac code add-data-source -a dataverse -t rcm_candidate` |
| Dezvoltare locală | Rulezi local, autentificat prin Power Platform (fără secrete) | `npm run dev` (+ `pac code run` în versiunile mai vechi) |
| Build & publish | Bundle static publicat ca aplicație în environment | `npm run build` → `pac code push` |
| Partajare | Ca orice canvas app: share cu useri/grupuri; conexiunile se consimt la prima rulare | make.powerapps.com |
| Guvernanță | DLP pe conectori, Conditional Access, CSP configurabil, Managed Environments, sharing limits | PPAC |
| Monitorizare | Browser DevTools, Monitor, Application Insights (dacă instrumentezi) | — |
| ALM | Aplicația poate fi adăugată în soluție și mutată ca celelalte componente (verifică suportul curent) | `pac solution` |

### 1.5 Fișa lifecycle — Cloud flow

| Fază | Ce reține |
|---|---|
| Creare | **Întotdeauna într-o soluție** (solution-aware) → folosește connection references și environment variables |
| Trigger | Dataverse *When a row is added, modified or deleted*: change type, table, scope (User/BU/Parent-child BU/Organization), **select columns**, **filter rows** (OData) |
| Trigger conditions | Expresii în Settings, ex. `@equals(triggerOutputs()?['body/rcm_status'], 105000003)` — evită runs inutile |
| Logică | Expresii WDL (`if`, `coalesce`, `formatDateTime`), Apply to each (concurrency), Do until |
| Erori | **Scopes Try/Catch/Finally** cu *Configure run after* (has failed / has timed out / is skipped); `result('Try')` pentru detalii |
| Retry | Retry policy per acțiune: default exponential (4 încercări — verifică), fixed, none |
| Reutilizare | **Child flows** (*Manually trigger a flow* + *Respond to a PowerApp or flow*), apelate cu *Run a Child Flow*; ambele în aceeași soluție; conexiunile child-ului nu pot fi "run-only user provided" |
| Identitate | Connection a ownerului / a invocatorului; pentru producție: **service principal** sau cont de serviciu ca owner |
| Durată | Max 30 de zile per run |
| Licență | Conectori premium (Dataverse, HTTP, custom) → Power Automate Premium / Process / drepturi din context |
| ALM | Export în soluție managed; la import mapezi connection references și setezi environment variables (deployment settings file) |
| Monitorizare | Run history, Power Automate analytics, alertare pe eșecuri (ex. flow care loghează în `rcm_*` sau Teams) |

### 1.6 Fișa lifecycle — Agent Copilot Studio

| Fază | Ce reține |
|---|---|
| Creare | Agent în environment (de preferat **în soluție**); instrucțiuni (system prompt), model, limbă |
| Orchestrare | **Generative orchestration**: LLM-ul alege tools/topics/knowledge pe baza descrierilor; **classic**: topics cu trigger phrases |
| Knowledge | Site-uri publice, SharePoint, fișiere, **tabele Dataverse**, conectori; respectă permisiunile userului când autentificarea e cu Microsoft |
| Tools (actions) | Conector (ex. Dataverse *List rows*), **agent flow** / cloud flow, prompt, REST API (OpenAPI), **MCP server**, alți agenți |
| Topics | Conversații deterministe (escaladare, confirmări, formulare adaptive card) |
| Autentificare | *No authentication*, *Authenticate with Microsoft* (Entra ID, implicit pentru Teams/M365), *Authenticate manually* (OAuth custom) |
| Securitate | Tools cu acțiuni de scriere → confirmare explicită a userului; DLP pentru conectori; tool-uri read-only unde se poate |
| Testare | Test pane cu activity map / trace al orchestrării |
| Publicare | **Publish** explicit → canale: Teams și Microsoft 365 Copilot, website, Direct Line, etc. |
| Monitorizare | Analytics (sesiuni, rezolvare, escaladare), transcripturi în Dataverse (`conversationtranscript`) |
| ALM | Exporți soluția cu agentul + connection references + environment variables; după import, **republish** în ținta |

### 1.7 Fișa lifecycle — Soluție (ALM)

| Pas | Ce faci | Comenzi / instrumente |
|---|---|---|
| 1 | Lucrezi **unmanaged** în DEV, în soluția `RecruitmentCRM`, cu publisher `rcm` | make.powerapps.com |
| 2 | Componente noi doar prin soluție; env vars + connection references pentru config | — |
| 3 | Source control: clone/sync sau export + unpack | `pac solution clone`, `pac solution sync`, `pac solution export` + `pac solution unpack`; sau Dataverse Git integration |
| 4 | Verificare calitate | `pac solution check` (Solution checker) |
| 5 | Build managed | `pac solution pack --packagetype Managed` sau export managed din DEV |
| 6 | Config per mediu | `pac solution create-settings` → deployment settings JSON (connection refs + env vars) |
| 7 | Deploy | `pac solution import --path ... --settings-file ...` / Power Platform Build Tools / GitHub Actions / **Power Platform Pipelines** |
| 8 | Upgrade | Import ca **upgrade** (șterge componentele eliminate) sau **stage for upgrade** + apply; **update** (păstrează componentele vechi); **patch** (doar delta) |
| 9 | Layering | Managed peste managed, unmanaged active layer deasupra; evită customizări unmanaged în TEST/PROD |
| 10 | Retragere | Uninstall soluție managed → șterge componentele și **datele** din tabelele ei |

### 1.8 Comparație rapidă UI: PCF vs code app vs canvas vs web resource

| Criteriu | PCF | Code app | Canvas app | Web resource HTML/JS |
|---|---|---|---|---|
| Limbaj | TS (+React) | TS/React (orice framework web) | Power Fx | JS/HTML |
| Unde rulează | În formular/view/canvas | Aplicație standalone în Power Apps | Standalone / embedded | În formular, dialog |
| Acces date | Context (bound), `context.webAPI` | Conectori Power Platform generați | Conectori | `Xrm.WebApi` |
| Reutilizabil | Da, configurabil | Nu (aplicație) | Componente canvas | Limitat |
| Când | Control custom pe un câmp/grid | Experiență completă code-first cu guvernanța Power Platform | Low-code rapid | Legacy, dialoguri simple |

---

## 2. Setări și instalări

Nu sunt instalări noi. Verifică:

- [ ] `node -v` (LTS 22.x/24.x), `npm -v`, `pac --version` actualizat (`dotnet tool update --global Microsoft.PowerApps.CLI.Tool`).
- [ ] `pac auth list` → `RCM-DEV` activ.
- [ ] Code apps activate: *Power Platform admin center → Environments → RCM-DEV → Settings → Product → Features* (sau secțiunea dedicată code apps — **verifică locația exactă**).
- [ ] Contul tău are licență Power Apps Premium (sau Developer Plan, care acoperă propriul environment de dezvoltare).
- [ ] Agentul *Recruitment Assistant* există și e în soluția `RecruitmentCRM` (sau în `RecruitmentAI`).
- [ ] Folderul `src/rebuild/` există (din Ziua 27). Azi adaugi `src/rebuild/pcf/` și `src/rebuild/codeapp/`.

---

## 3. Laborator pas cu pas (150 min)

### Laborator A — PCF de la zero, cronometrat (50 min, țintă ≤ 45 min)

**Control:** `ScoreStepper` — câmp bound pe `rcm_score` (Whole number), cu butoane −/+ (pas configurabil), valoare limitată la 0–100 și culoare: roșu < 40, galben 40–69, verde ≥ 70.

#### Cerințe

| ID | Cerință |
|---|---|
| A1 | `pac pcf init` în `src/rebuild/pcf/ScoreStepper`, template `field`, namespace `RecruitmentCrm`. |
| A2 | Manifest: proprietate `value` (`Whole.None`, `bound`, required), proprietate `step` (`Whole.None`, `input`, default 5). |
| A3 | `init`: construiești DOM-ul (fără framework), salvezi `notifyOutputChanged`. |
| A4 | `updateView`: citești `context.parameters.value.raw`, actualizezi textul și culoarea; respecți `context.mode.isControlDisabled`. |
| A5 | Click −/+ → recalculezi, limitezi 0–100, apelezi `notifyOutputChanged()`. |
| A6 | `getOutputs` returnează `{ value: this._value }`. |
| A7 | `destroy`: elimini event listener-ele. |
| A8 | Butoanele au `aria-label`; controlul e utilizabil din tastatură. |
| A9 | Test în harness (`npm start watch`), apoi `pac pcf push --publisher-prefix rcm`. |
| A10 | Adaugi controlul pe formularul `rcm_candidate` pentru `rcm_score`; modifici, salvezi, verifici valoarea în Dataverse. |

#### Pași scurți

```powershell
mkdir src/rebuild/pcf/ScoreStepper; cd src/rebuild/pcf/ScoreStepper
pac pcf init --namespace RecruitmentCrm --name ScoreStepper --template field --run-npm-install
# editezi ControlManifest.Input.xml și index.ts
npm run build
npm start watch          # test harness
pac pcf push --publisher-prefix rcm
```

<details>
<summary>Cheat sheet — manifest (compară după)</summary>

```xml
<?xml version="1.0" encoding="utf-8" ?>
<manifest>
  <control namespace="RecruitmentCrm" constructor="ScoreStepper" version="0.0.1"
           display-name-key="ScoreStepper" description-key="Stepper pentru scorul candidatului"
           control-type="standard">
    <property name="value" display-name-key="Value" description-key="Scor 0-100"
              of-type="Whole.None" usage="bound" required="true" />
    <property name="step" display-name-key="Step" description-key="Pas"
              of-type="Whole.None" usage="input" required="false" default-value="5" />
    <resources>
      <code path="index.ts" order="1" />
      <css path="css/ScoreStepper.css" order="1" />
    </resources>
  </control>
</manifest>
```
</details>

<details>
<summary>Cheat sheet — index.ts (compară după)</summary>

```typescript
import { IInputs, IOutputs } from "./generated/ManifestTypes";

export class ScoreStepper implements ComponentFramework.StandardControl<IInputs, IOutputs> {
    private _container!: HTMLDivElement;
    private _label!: HTMLSpanElement;
    private _minus!: HTMLButtonElement;
    private _plus!: HTMLButtonElement;
    private _notify!: () => void;
    private _value: number | undefined;
    private _step = 5;

    private _onMinus = () => this.change(-this._step);
    private _onPlus = () => this.change(this._step);

    public init(context: ComponentFramework.Context<IInputs>, notifyOutputChanged: () => void,
                state: ComponentFramework.Dictionary, container: HTMLDivElement): void {
        this._notify = notifyOutputChanged;
        this._container = container;
        this._minus = this.button("−", "Scade scorul", this._onMinus);
        this._label = document.createElement("span");
        this._label.className = "rcm-score";
        this._label.setAttribute("aria-live", "polite");
        this._plus = this.button("+", "Crește scorul", this._onPlus);
        container.append(this._minus, this._label, this._plus);
    }

    public updateView(context: ComponentFramework.Context<IInputs>): void {
        this._value = context.parameters.value.raw ?? undefined;
        this._step = context.parameters.step.raw ?? 5;
        const disabled = context.mode.isControlDisabled;
        this._minus.disabled = disabled;
        this._plus.disabled = disabled;
        this.render();
    }

    public getOutputs(): IOutputs {
        return { value: this._value };
    }

    public destroy(): void {
        this._minus.removeEventListener("click", this._onMinus);
        this._plus.removeEventListener("click", this._onPlus);
    }

    private change(delta: number): void {
        const next = Math.min(100, Math.max(0, (this._value ?? 0) + delta));
        if (next === this._value) return;
        this._value = next;
        this.render();
        this._notify();
    }

    private render(): void {
        const v = this._value;
        this._label.textContent = v === undefined ? "—" : String(v);
        this._label.dataset.band = v === undefined ? "none" : v < 40 ? "low" : v < 70 ? "mid" : "high";
    }

    private button(text: string, aria: string, handler: () => void): HTMLButtonElement {
        const b = document.createElement("button");
        b.type = "button";
        b.textContent = text;
        b.setAttribute("aria-label", aria);
        b.addEventListener("click", handler);
        return b;
    }
}
```

CSS minim: `.rcm-score[data-band="low"]{background:#fde7e9}` etc.
</details>

**Notează timpul** și ce ai uitat (tipic: `notifyOutputChanged` neapelat → valoarea nu se salvează; versiunea neincrementată la al doilea push; `usage="input"` pentru proprietatea legată → nu se poate lega de coloană).

### Laborator B — Code app conectată la Dataverse (50 min)

> Comenzile `pac code` și numele pachetului SDK s-au schimbat în timpul preview-ului. Rulează `pac code --help` și urmează documentația curentă dacă diferă.

#### Cerințe

| ID | Cerință |
|---|---|
| B1 | Proiect nou React + TypeScript în `src/rebuild/codeapp/` (Vite). |
| B2 | `pac code init` cu display name *Recruitment Rebuild*. |
| B3 | Data source Dataverse pentru `rcm_candidate`; se generează model + serviciu TS. |
| B4 | Pagina listează primii 20 de candidați (nume, status, scor), sortați după scor desc. |
| B5 | Un buton *Mark as Screening* actualizează `rcm_status` pentru candidatul selectat. |
| B6 | Fără secrete, fără tokenuri sau URL-uri de org hardcodate în cod; autentificarea e preluată de host. |
| B7 | Erorile (ex. lipsă privilegiu) sunt afișate prietenos. |
| B8 | `npm run build` + `pac code push`; aplicația apare în *Apps* și rulează pentru un user de test cu rolul `RCM Recruiter`. |

#### Pași orientativi

```powershell
cd src/rebuild
npm create vite@latest codeapp -- --template react-ts
cd codeapp; npm install
pac code init --displayName "Recruitment Rebuild"
pac code add-data-source -a dataverse -t rcm_candidate
npm run dev        # rulare locală (vezi doc pentru pasul de autentificare locală)
npm run build
pac code push
```

Exemplu de utilizare a serviciului generat (numele exacte depind de generator — verifică fișierele din `src/generated/`):

```typescript
import { Rcm_candidatesService } from "./generated/services/Rcm_candidatesService";

const result = await Rcm_candidatesService.getAll({
  select: ["rcm_candidateid", "rcm_name", "rcm_status", "rcm_score"],
  orderBy: ["rcm_score desc"],
  top: 20,
});
if (!result.success) { /* afișează result.error */ }

await Rcm_candidatesService.update(id, { rcm_status: 105000001 }); // Screening — verifică valoarea
```

#### Verificări

- [ ] `git grep -i "secret\|client_secret\|Bearer "` în `src/rebuild/codeapp` nu întoarce nimic.
- [ ] Userul de test fără Write pe `rcm_candidate` primește mesajul prietenos (securitatea Dataverse se aplică — code app-ul folosește identitatea userului).
- [ ] Aplicația apare în listă și poate fi partajată.

### Laborator C — Scenariul agentului Copilot Studio (50 min)

#### C.1 Scenariul de explicat

> **Context:** Recrutorii vor să întrebe în Teams: *"Ce candidați cu scor peste 70 avem pentru postul Senior .NET Developer?"* și *"Aprobă aplicația lui Ion Popescu."* Agentul trebuie să răspundă doar cu datele pe care userul are voie să le vadă și să nu aprobe nimic fără confirmare. Politicile de recrutare sunt într-o bibliotecă SharePoint.

Pregătește o explicație de **5 minute** (cronometrează-te cu voce tare) care acoperă tabelul:

| Element | Ce spui (model) |
|---|---|
| Tip agent | Agent Copilot Studio în `RCM-DEV`, în soluție, cu **generative orchestration** |
| Instrucțiuni | Rol, ton, ce nu face (nu aprobă fără confirmare, nu inventează date) |
| Knowledge | Biblioteca SharePoint cu politici; opțional tabela `rcm_jobopening` ca knowledge Dataverse |
| Tool 1 (read) | Conector Dataverse *List rows* pe `rcm_candidate`, cu filtru OData construit din input; descriere clară ca orchestratorul să-l aleagă |
| Tool 2 (write) | Apel al Custom API `rcm_ApproveApplication` (prin conectorul Dataverse *Perform an unbound action* sau un agent flow) cu **confirmare** înainte de execuție |
| Autentificare | *Authenticate with Microsoft* → tool-urile rulează cu credențialele userului (conexiunea userului) → securitatea Dataverse (roluri, column security) se aplică automat |
| Topic | *Escaladare la Sales Manager* (determinist), *Fallback* |
| Securitate | DLP: conectorii Dataverse și SharePoint în același grup (Business); fără conector HTTP neaprobat; Custom API cu privilegiu dedicat |
| Canal | Publish → Teams și Microsoft 365 Copilot |
| ALM | Agent + connection references + env vars în soluție; export managed → import în `RCM-TEST` → republish |
| Monitorizare | Analytics, transcripturi, rată de escaladare |
| Alternativă | Foundry Agent Service când ai nevoie de control complet pe model/cod/orchestrare; Dataverse MCP server sau MCP custom pentru a expune tool-uri și altor clienți |

#### C.2 Verificare în portal

- [ ] Deschide agentul, verifică modul de orchestrare, knowledge și tool-urile.
- [ ] În test pane, pune întrebarea read-only; urmărește în activity map ce tool a fost ales.
- [ ] Testează cu un user care **nu** are acces la anumite candidați → răspunsul nu îi conține.
- [ ] Testează acțiunea de aprobare → apare confirmarea; după confirmare, verifică `rcm_approvalrequest` creat.
- [ ] Verifică în soluție: agentul, connection references, env vars.

#### C.3 Întrebări-capcană pe care să le poți răspunde

1. *De ce nu folosești o conexiune de tip maker (credențialele autorului) pentru tool-ul de citire?* — Pentru că toți userii ar vedea datele cu privilegiile autorului.
2. *Ce se întâmplă după import în TEST?* — Mapezi conexiunile, setezi env vars, **republici** agentul.
3. *Când alegi topic în loc de generative orchestration?* — Pentru fluxuri deterministe, reglementate, cu pași obligatorii.
4. *Copilot Studio vs Foundry?* — Copilot Studio: SaaS low-code, canale M365, guvernanță Power Platform. Foundry: pro-code, modele/evaluări/agenți custom, infrastructură Azure.

---

## 4. Testare și verificare

- [ ] PCF refăcut în ≤ 45 min; valoarea se salvează în Dataverse; controlul respectă starea disabled.
- [ ] Versiunea manifestului incrementată la al doilea push și modificarea vizibilă.
- [ ] Code app publicată, listează și actualizează candidați, fără secrete.
- [ ] Am susținut explicația de 5 minute a agentului (înregistrată sau în fața cuiva).
- [ ] Pot recita fiecare din cele 6 fișe de lifecycle fără să mă uit (verifică cu un coleg sau cu flashcards).
- [ ] Commit: `git commit -m "day28: rebuild pcf + codeapp, agent scenario"`.
- [ ] [Testul zilei](../teste/ziua-28-test.md) ≥ 80%.

## 5. Capcane frecvente

1. **PCF: `notifyOutputChanged` uitat** → `getOutputs` nu e apelat → valoarea nu ajunge în formular.
2. **PCF: versiunea neincrementată** → modificările nu apar după import.
3. **PCF: `usage="input"`** pentru proprietatea principală → nu poate fi legată de coloană (trebuie `bound`).
4. **PCF: logică grea în `updateView`** — e apelat des (resize, orice schimbare de context); compară valorile înainte de re-render.
5. **`pac pcf push` în producție.** E pentru dezvoltare; pentru ALM folosești proiectul de soluție și pipeline-ul.
6. **Code apps: secrete în `.env` incluse în bundle.** Tot ce e în bundle e public. Autentificarea e a hostului.
7. **Code apps: licențiere.** Userii au nevoie de Power Apps Premium (aplicație care folosește conectori/Dataverse).
8. **Flow: child flow cu conexiuni "provided by run-only user"** → nu funcționează ca child; folosește conexiunile din connection references.
9. **Flow: trigger fără filtru** → runs la fiecare modificare, consum de requests, bucle (flow care actualizează același rând).
10. **Agent: tool de scriere fără confirmare** sau cu autentificare de maker → escaladare de privilegii.
11. **Agent: uitat republish după import** → canalele servesc versiunea veche sau nimic.

## 6. Extensii opționale

- Transformă `ScoreStepper` în **virtual control** cu React + Fluent UI (folosind React-ul partajat de platformă) și compară dimensiunea bundle-ului.
- Adaugă `feature-usage` `WebAPI` și afișează lângă scor numărul de aplicații ale candidatului (`context.webAPI.retrieveMultipleRecords`).
- În code app, adaugă un al doilea data source (Office 365 Users) și afișează ownerul candidatului.
- Expune Custom API-ul ca tool printr-un MCP server (Ziua 24) și conectează-l la agent; compară cu tool-ul conector.
- Creează un pipeline Power Platform Pipelines care mută soluția cu PCF + code app + agent în `RCM-TEST`.

## 7. Sumar — ce trebuie reținut

- **PCF lifecycle**: `init` (o dată, construiești DOM, salvezi `notifyOutputChanged`) → `updateView` (la orice schimbare) → `notifyOutputChanged()` → `getOutputs()` → `destroy()` (cleanup).
- **Manifest**: `control-type` standard/virtual, `usage` bound/input/output, `of-type` corect (Whole.None, SingleLine.Text…), `feature-usage` pentru WebAPI/Utility; **incrementezi `version`** la fiecare release.
- **PCF deploy**: `pac pcf push` pentru dev; `pac solution init` + `add-reference` + `dotnet build` pentru ALM.
- **Code app**: React/TS găzduit de Power Apps, date prin **conectori** cu identitatea userului, fără secrete; `pac code init` / `add-data-source` / `push`; userii au nevoie de Power Apps Premium; verifică statusul preview/GA.
- **Cloud flow**: solution-aware, connection references, env vars, trigger filters/conditions, scopes Try/Catch cu run after, child flows în aceeași soluție, max 30 zile.
- **Agent Copilot Studio**: generative orchestration alege tools după descriere; knowledge + tools + topics; **Authenticate with Microsoft** → datele respectă securitatea userului; confirmare pentru acțiuni de scriere; publish + republish după import.
- **Copilot Studio vs Foundry**: low-code SaaS cu canale M365 vs pro-code pe Azure, control complet.
- **Soluție ALM**: unmanaged în DEV → source control (clone/sync/unpack sau Git integration) → solution checker → managed → deployment settings → import (upgrade/update/patch) → layering.
- **Upgrade** elimină componentele scoase din soluție; **update** nu; **patch** = doar delta; uninstall managed = șterge și datele.
- Alegerea UI: PCF = control reutilizabil într-un formular/grid; code app = aplicație completă code-first; canvas = low-code; web resource = legacy/dialoguri.
