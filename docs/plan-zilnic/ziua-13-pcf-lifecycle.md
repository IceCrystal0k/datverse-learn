# Ziua 13 — PCF: lifecycle și manifest

> Săptămâna 3 · ~5,5 h · Traseu Microsoft Learn: *Build professional Power Apps experiences* → *Get started with Power Apps component framework* / *Build a Power Apps component* · Test: [ziua-13-test.md](../teste/ziua-13-test.md)

---

## Obiectivele zilei

1. Să instalezi și să verifici tooling-ul PCF: **Node.js LTS**, **PAC CLI**, **.NET SDK** (pentru `dotnet build` pe `.cdsproj` mâine) sau Visual Studio Build Tools (msbuild).
2. Să creezi proiectul `CandidateScoreControl` cu `pac pcf init` în `src/pcf/CandidateScoreControl`.
3. Să înțelegi **ControlManifest.Input.xml** în detaliu: `control`, `property` (usage `bound` / `input` / `output`), `of-type`, `of-type-group`, `resources` (code / css / resx), `feature-usage` / `uses-feature`, `platform-library` (controale virtuale React).
4. Să implementezi lifecycle-ul **`init` → `updateView` → `getOutputs` → `destroy`** și să folosești `notifyOutputChanged`, `context.parameters`, `context.mode.isControlDisabled`, `trackContainerResize`.
5. Să rulezi `npm run build` și **test harness-ul** (`npm start watch`).
6. Să explici diferența **field vs dataset** și **standard vs virtual** (React + Fluent UI ca platform libraries).

## Prerechizite

- Coloana `rcm_score` (Whole number, min 0, max 100) pe `rcm_candidate`.
- PAC CLI instalat din Ziua 1 (`pac --version`).
- Cunoștințe TypeScript (le ai) — azi accentul este pe **contractul** dintre control și platformă.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Arhitectura PCF, manifest, lifecycle, field vs dataset, standard vs virtual |
| Laborator | 150 min | Instalare, `pac pcf init`, manifest, `index.ts`, CSS, test harness |
| Testare și întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-13-test.md) |
| Recapitulare | 30 min | Sumar |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

- *Power Apps component framework overview* — ce este, unde rulează (model-driven, canvas, Power Pages), licențiere (componentele care se conectează la servicii externe / folosesc date premium cer licență premium pentru utilizatori).
- *Create your first component* (tutorialul *LinearInputControl*) — este aproape identic cu laboratorul de azi.
- *Manifest schema reference* — elementele `control`, `property`, `type-group`, `resources`, `feature-usage`, `platform-library`.
- *Component lifecycle* / *StandardControl interface* — `init`, `updateView`, `getOutputs`, `destroy`.
- *React controls & platform libraries* — controale virtuale.

### 1.2 Arhitectură

```
                 ┌──────────────────────── Host (model-driven form / canvas app) ───────────────────────┐
                 │                                                                                      │
 Dataverse ◄────►│  Framework runtime  ── context (parameters, mode, utils, webAPI, resources, ...) ──► │
  (rcm_score)    │        ▲                                                                   │        │
                 │        │ getOutputs() ◄── notifyOutputChanged() ◄── utilizatorul schimbă   │        │
                 │        │                                            valoarea în control    ▼        │
                 │   ┌─────┴────────────────── CandidateScoreControl (bundle.js) ─────────────────────┐  │
                 │   │ init(context, notifyOutputChanged, state, container)   — o singură dată       │  │
                 │   │ updateView(context)  — la fiecare schimbare (valoare, resize, disabled, ...) │  │
                 │   │ getOutputs()         — platforma cere valorile după notifyOutputChanged       │  │
                 │   │ destroy()            — cleanup la ieșirea din formular                        │  │
                 │   └───────────────────────────────────────────────────────────────────────────────┘  │
                 └──────────────────────────────────────────────────────────────────────────────────────┘
```

Fluxul unei modificări făcute de utilizator:

```
user mută slider-ul ─► handler DOM în control ─► this.value = 75 ─► notifyOutputChanged()
      ─► platforma apelează getOutputs() → { score: 75 } ─► valoarea intră în rcm_score (dirty)
      ─► platforma apelează updateView(context) cu context.parameters.score.raw = 75
```

Reguli de aur:

- **`init`** creează DOM-ul, atașează handler-ele, salvează referințele (`container`, `notifyOutputChanged`). **Nu** te baza pe valori finale aici — pot sosi în primul `updateView`.
- **`updateView`** trebuie să fie **idempotent** și ieftin: re-sincronizează UI-ul cu `context`. Este apelat des (valoare, layout, `isControlDisabled`, resize…). Verifică `context.updatedProperties` dacă vrei optimizare.
- **`getOutputs`** întoarce doar proprietățile `bound`/`output`; **nu** îl apelezi tu — platforma îl apelează după `notifyOutputChanged()`.
- **`destroy`** elimină event listener-ele, timer-ele, abonamentele, root-urile React.
- Nu chema `notifyOutputChanged()` din `updateView` pentru valoarea primită din platformă → buclă inutilă.

### 1.3 Manifestul (ControlManifest.Input.xml)

```xml
<manifest>
  <control namespace="RecruitmentCrm" constructor="CandidateScoreControl" version="0.0.1"
           display-name-key="..." description-key="..." control-type="standard">
    <external-service-usage enabled="false" />          <!-- true → componentă premium (servicii externe) -->
    <type-group name="numbers"> <type>Whole.None</type> <type>Decimal</type> ... </type-group>
    <property name="score" of-type-group="numbers" usage="bound" required="true" ... />
    <property name="maxScore" of-type="Whole.None" usage="input" default-value="100" ... />
    <property name="rating" of-type="SingleLine.Text" usage="output" ... />
    <resources>
      <code path="index.ts" order="1" />
      <css path="css/CandidateScoreControl.css" order="1" />
      <resx path="strings/CandidateScoreControl.1033.resx" version="1.0.0" />
      <!-- virtual: <platform-library name="React" version="..." /> <platform-library name="Fluent" version="..." /> -->
    </resources>
    <feature-usage>
      <uses-feature name="WebAPI" required="true" />
      <uses-feature name="Utility" required="true" />
    </feature-usage>
  </control>
</manifest>
```

| Element / atribut | Semnificație | Capcane |
|---|---|---|
| `namespace` + `constructor` | Identitatea controlului (`RecruitmentCrm.CandidateScoreControl`); `constructor` = numele clasei exportate | Nu le redenumi după deploy — devine alt control |
| `version` | `major.minor.patch` | **Trebuie incrementată** ca platforma să încarce bundle-ul nou (Ziua 14) |
| `control-type` | `standard` (DOM propriu, poate împacheta React propriu) sau `virtual` (React furnizat de platformă) | — |
| `property usage="bound"` | Legată de o coloană; citire + scriere | Pe formular, maparea se face la o coloană de tipul compatibil |
| `property usage="input"` | Valoare statică sau, în canvas, expresie; doar citire | Configurată în designer (ex. `maxScore` = 100) |
| `property usage="output"` | Doar ieșire (vizibilă mai ales în canvas ca proprietate a controlului) | Valoarea vine din `getOutputs()` |
| `of-type` | Tipul exact: `Whole.None`, `Decimal`, `FP`, `Currency`, `SingleLine.Text`, `SingleLine.Email`, `Multiple`, `TwoOptions`, `OptionSet`, `DateAndTime.DateOnly`, `Lookup.Simple`… | Tipul determină pe ce coloane poate fi pus controlul |
| `of-type-group` + `type-group` | Permite mai multe tipuri pentru aceeași proprietate | Folosești fie `of-type`, fie `of-type-group` |
| `required` | Proprietatea trebuie configurată | — |
| `resources/code` | Fișierul de intrare (index.ts) | Exact un `code` |
| `resources/css`, `resx`, `img` | Stiluri, string-uri localizate, imagini | resx: câte un fișier per LCID (1033, 1048…) |
| `feature-usage/uses-feature` | Declari ce API-uri ale platformei folosești: `WebAPI`, `Utility`, `Device.captureImage`, `Device.getCurrentPosition`… | Fără declarare, `context.webAPI` / `context.utils` pot lipsi sau arunca |
| `platform-library` | Doar pentru `control-type="virtual"`: React și Fluent UI furnizate de platformă | Versiunile acceptate sunt fixate de platformă — vezi manifestul generat |
| `external-service-usage` | Declari domeniile externe accesate | `enabled="true"` → componenta este **premium** |

### 1.4 `context` — ce primești

| Membru | Ce conține |
|---|---|
| `context.parameters.<prop>` | `raw` (valoarea), `formatted`, `error`, `errorMessage`, `attributes` (metadata: `MinValue`, `MaxValue`, `Precision`, `DisplayName`…), `security` (`editable`, `readable`) |
| `context.mode` | `isControlDisabled`, `isVisible`, `label`, `allocatedWidth` / `allocatedHeight`, `trackContainerResize(bool)`, `setControlState`, `setFullScreen` |
| `context.updatedProperties` | Array cu ce s-a schimbat de la ultimul `updateView` (ex. `"score"`, `"layout"`) |
| `context.resources` | `getString("key")` din resx, `getResource` pentru imagini |
| `context.utils` | `lookupObjects`, `getEntityMetadata`, `hasEntityPrivilege` (necesită `Utility`) |
| `context.webAPI` | `retrieveMultipleRecords`, `createRecord`… (necesită `WebAPI`) |
| `context.navigation` | `openAlertDialog`, `openForm`… |
| `context.formatting`, `context.userSettings`, `context.client`, `context.device` | Formatare, setări utilizator, info client, capabilități dispozitiv |

### 1.5 Field vs dataset

| | Field (`--template field`) | Dataset (`--template dataset`) |
|---|---|---|
| Se leagă de | O coloană (sau câteva proprietăți) | O **listă de înregistrări** (view / subgrid / canvas collection) |
| Manifest | `<property usage="bound" .../>` | `<data-set name="..." >` cu `property-set` opționale |
| API | `context.parameters.x.raw` | `context.parameters.ds.sortedRecordIds`, `records`, `paging`, `sorting`, `filtering`, `openDatasetItem`, `setSelectedRecordIds` |
| Exemplu | slider, star rating, input formatat | grid custom, kanban, galerie |

### 1.6 Standard vs virtual

| | Standard | Virtual (React) |
|---|---|---|
| Interfață TS | `ComponentFramework.StandardControl<IInputs, IOutputs>` | `ComponentFramework.ReactControl<IInputs, IOutputs>` |
| DOM | Primești `container: HTMLDivElement` și îl gestionezi tu | **Nu** primești container; `updateView` **întoarce** un `React.ReactElement` |
| React / Fluent | Le împachetezi în bundle (dacă le folosești) → bundle mare, câte o copie per control | Furnizate de platformă prin `<platform-library>` → bundle mic, o singură instanță partajată |
| `control-type` | `standard` | `virtual` |
| Creare | `--framework none` | `--framework react` |
| Performanță | Bună pentru controale simple | Mai bună pentru multe instanțe/griduri; render integrat cu arborele React al host-ului |

> Pentru examen: *„Vrei bundle mic și React/Fluent partajat cu platforma”* → **virtual control** cu `platform-library`.

---

## 2. Setări și instalări

### 2.1 Unelte

| Unealtă | Versiune | Instalare | Verificare | De ce |
|---|---|---|---|---|
| Node.js LTS | 22.x sau 24.x | `winget install OpenJS.NodeJS.LTS` | `node -v` | Build-ul PCF (`pcf-scripts`, webpack) rulează pe Node |
| PAC CLI | ultima | `dotnet tool install --global Microsoft.PowerApps.CLI.Tool` (sau `dotnet tool update --global Microsoft.PowerApps.CLI.Tool`) | `pac --version`, `pac pcf help` | `pac pcf init`, `pac pcf push`, `pac solution` |
| .NET SDK | 10.x (LTS) | `winget install Microsoft.DotNet.SDK.10` | `dotnet --list-sdks` | `dotnet build` pe `.pcfproj` / `.cdsproj` (Ziua 14) |
| *alternativ* VS Build Tools | 2022/2026, workload *.NET build tools* | Visual Studio Installer | `msbuild -version` (din Developer PowerShell) | `msbuild /t:build /restore` — varianta clasică din documentație |
| VS Code | ultima | — | — | Editor; extensia *Power Platform Tools* oferă PAC CLI integrat |
| Git | — | — | `git --version` | Versionare |

> Ai deja .NET 10 pentru Azure Functions/console (vezi matricea din README). Același SDK construiește `.cdsproj`; nu trebuie .NET Framework pentru PCF.

Verificare rapidă:

```powershell
node -v
npm -v
pac --version
dotnet --list-sdks
pac pcf init --help
```

### 2.2 Setări în environment

- **Pentru model-driven apps nu este necesară nicio setare** ca să folosești componente PCF pe formulare.
- **Pentru canvas apps** (Ziua 14, opțional azi): Power Platform admin center → *Manage* → *Environments* → `RCM-DEV` → **Settings** → *Product* → **Features** → **Allow publishing of canvas apps with code components** = *On*. Fără ea, nu poți importa/publica canvas apps care conțin componente PCF.
- Azi lucrezi **local** (test harness), deci nu ai nevoie de conexiune la environment decât pentru verificarea `pac auth list`.

### 2.3 Autentificare PAC (verificare)

```powershell
pac auth list
pac auth select --index 1        # profilul pentru RCM-DEV
pac org who
```

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — inițializare proiect (15 min)

```powershell
New-Item -ItemType Directory -Force C:\roweb\DynamicGit\Learn\src\pcf\CandidateScoreControl
cd C:\roweb\DynamicGit\Learn\src\pcf\CandidateScoreControl
pac pcf init --namespace RecruitmentCrm --name CandidateScoreControl --template field --framework none --run-npm-install
```

- `--framework none` → control **standard** (DOM propriu). Cu `--framework react` obții un control **virtual** (vezi extensia 6.1).
- `--run-npm-install` rulează `npm install` imediat.
- Unele versiuni PAC acceptă și `--outputDirectory`; aici rulăm direct în folderul gol.

Structura rezultată:

```
src/pcf/CandidateScoreControl/
├── CandidateScoreControl.pcfproj      # proiect MSBuild (folosit de cdsproj în Ziua 14)
├── package.json                       # scripturi: build, start, rebuild, refreshTypes, lint
├── tsconfig.json, eslint config, .gitignore
├── node_modules/
└── CandidateScoreControl/
    ├── ControlManifest.Input.xml
    ├── index.ts
    └── generated/ManifestTypes.d.ts   # generat la build din manifest (IInputs/IOutputs)
```

### Pasul 2 — manifestul (25 min)

Înlocuiește conținutul `src/pcf/CandidateScoreControl/CandidateScoreControl/ControlManifest.Input.xml`:

```xml
<?xml version="1.0" encoding="utf-8" ?>
<manifest>
  <control namespace="RecruitmentCrm"
           constructor="CandidateScoreControl"
           version="0.0.1"
           display-name-key="CandidateScoreControl_Display_Key"
           description-key="CandidateScoreControl_Desc_Key"
           control-type="standard">

    <external-service-usage enabled="false" />

    <!-- Permitem controlul pe mai multe tipuri numerice -->
    <type-group name="numbers">
      <type>Whole.None</type>
      <type>Decimal</type>
      <type>FP</type>
    </type-group>

    <!-- Legată de coloana rcm_score -->
    <property name="score"
              display-name-key="Score_Display_Key"
              description-key="Score_Desc_Key"
              of-type-group="numbers"
              usage="bound"
              required="true" />

    <!-- Configurabile în designer -->
    <property name="maxScore"
              display-name-key="MaxScore_Display_Key"
              description-key="MaxScore_Desc_Key"
              of-type="Whole.None"
              usage="input"
              required="false"
              default-value="100" />

    <property name="threshold"
              display-name-key="Threshold_Display_Key"
              description-key="Threshold_Desc_Key"
              of-type="Whole.None"
              usage="input"
              required="false"
              default-value="60" />

    <!-- Doar ieșire: eticheta calculată (utilă în canvas) -->
    <property name="rating"
              display-name-key="Rating_Display_Key"
              description-key="Rating_Desc_Key"
              of-type="SingleLine.Text"
              usage="output" />

    <resources>
      <code path="index.ts" order="1" />
      <css path="css/CandidateScoreControl.css" order="1" />
      <!-- resx adăugat în Ziua 14 -->
    </resources>

    <!-- Folosite în Ziua 14 (benchmark prin WebAPI) -->
    <feature-usage>
      <uses-feature name="WebAPI" required="true" />
      <uses-feature name="Utility" required="true" />
    </feature-usage>
  </control>
</manifest>
```

> Cât timp nu ai resx, `display-name-key` este afișat ca atare (cheia). Ziua 14 adaugă fișierele de resurse.

Generează tipurile:

```powershell
npm run refreshTypes
```

Verifică `CandidateScoreControl/generated/ManifestTypes.d.ts`: `IInputs` conține `score: ComponentFramework.PropertyTypes.NumberProperty`, `maxScore`, `threshold`, `rating`; `IOutputs` conține `score?: number`, `rating?: string`.

### Pasul 3 — CSS (10 min)

Fișier: `src/pcf/CandidateScoreControl/CandidateScoreControl/css/CandidateScoreControl.css`

```css
.rcm-score {
  display: flex;
  align-items: center;
  gap: 12px;
  width: 100%;
  font-family: "Segoe UI", sans-serif;
  box-sizing: border-box;
}
.rcm-score__range { flex: 1 1 auto; min-width: 80px; }
.rcm-score__value {
  min-width: 3ch;
  font-weight: 600;
  text-align: right;
}
.rcm-score__badge {
  padding: 2px 8px;
  border-radius: 10px;
  font-size: 12px;
  color: #fff;
  white-space: nowrap;
}
.rcm-score__badge--low  { background: #a4262c; }
.rcm-score__badge--mid  { background: #8a6d00; }
.rcm-score__badge--high { background: #107c10; }
.rcm-score--compact .rcm-score__badge { display: none; }
.rcm-score--disabled { opacity: 0.6; }
```

### Pasul 4 — `index.ts` cu lifecycle complet (45 min)

Fișier: `src/pcf/CandidateScoreControl/CandidateScoreControl/index.ts`

```ts
import { IInputs, IOutputs } from "./generated/ManifestTypes";

type Rating = "Scăzut" | "Mediu" | "Ridicat" | "";

export class CandidateScoreControl implements ComponentFramework.StandardControl<IInputs, IOutputs> {
  private container!: HTMLDivElement;
  private notifyOutputChanged!: () => void;

  private root!: HTMLDivElement;
  private range!: HTMLInputElement;
  private valueLabel!: HTMLSpanElement;
  private badge!: HTMLSpanElement;

  private value: number | null = null;
  private rating: Rating = "";
  private threshold = 60;

  // păstrăm referința ca s-o putem elimina în destroy()
  private onInput = (): void => {
    this.value = Number(this.range.value);
    this.render();              // feedback instant în UI
    this.notifyOutputChanged(); // cere platformei să apeleze getOutputs()
  };

  /** Apelat o singură dată. */
  public init(
    context: ComponentFramework.Context<IInputs>,
    notifyOutputChanged: () => void,
    state: ComponentFramework.Dictionary,
    container: HTMLDivElement
  ): void {
    this.container = container;
    this.notifyOutputChanged = notifyOutputChanged;

    // vrem allocatedWidth actualizat la resize → updateView va fi apelat
    context.mode.trackContainerResize(true);

    this.root = document.createElement("div");
    this.root.className = "rcm-score";

    this.range = document.createElement("input");
    this.range.type = "range";
    this.range.className = "rcm-score__range";
    this.range.step = "1";
    this.range.addEventListener("input", this.onInput);

    this.valueLabel = document.createElement("span");
    this.valueLabel.className = "rcm-score__value";

    this.badge = document.createElement("span");
    this.badge.className = "rcm-score__badge";

    this.root.append(this.range, this.valueLabel, this.badge);
    this.container.appendChild(this.root);
  }

  /** Apelat la fiecare schimbare relevantă: valoare, input-uri, disabled, resize. */
  public updateView(context: ComponentFramework.Context<IInputs>): void {
    const p = context.parameters;

    // limite: din input-ul maxScore sau din metadata coloanei
    const metaMin = p.score.attributes?.MinValue;
    const metaMax = p.score.attributes?.MaxValue;
    const max = p.maxScore.raw ?? metaMax ?? 100;
    const min = metaMin ?? 0;
    this.range.min = String(min);
    this.range.max = String(max);

    this.threshold = p.threshold.raw ?? 60;

    // valoarea venită din platformă (nu chemăm notifyOutputChanged aici!)
    this.value = p.score.raw ?? null;
    this.range.value = String(this.value ?? min);

    // stare disabled: formular read-only, coloană securizată, control dezactivat
    const disabled = context.mode.isControlDisabled || p.score.security?.editable === false;
    this.range.disabled = disabled;
    this.root.classList.toggle("rcm-score--disabled", disabled);

    // layout responsiv cu trackContainerResize
    const width = context.mode.allocatedWidth;
    this.root.classList.toggle("rcm-score--compact", width > 0 && width < 220);

    this.render();
  }

  /** Platforma îl apelează după notifyOutputChanged(). */
  public getOutputs(): IOutputs {
    return {
      score: this.value ?? undefined,
      rating: this.rating,
    };
  }

  /** Cleanup. */
  public destroy(): void {
    this.range?.removeEventListener("input", this.onInput);
  }

  /* ---------- privat ---------- */

  private render(): void {
    this.valueLabel.textContent = this.value === null ? "—" : String(this.value);

    this.rating = this.computeRating(this.value);
    this.badge.textContent = this.rating;
    this.badge.className =
      "rcm-score__badge " +
      (this.rating === "Ridicat"
        ? "rcm-score__badge--high"
        : this.rating === "Mediu"
        ? "rcm-score__badge--mid"
        : "rcm-score__badge--low");
    this.badge.hidden = this.rating === "";
  }

  private computeRating(v: number | null): Rating {
    if (v === null) return "";
    if (v >= this.threshold + 20) return "Ridicat";
    if (v >= this.threshold) return "Mediu";
    return "Scăzut";
  }
}
```

Puncte de discutat (notează-le):

- `notifyOutputChanged()` este chemat **doar** din handler-ul de interacțiune, nu din `updateView`.
- `getOutputs()` întoarce `undefined` (nu `null`) pentru „fără valoare” la proprietăți numerice opționale în `IOutputs`. Dacă vrei să golești coloana, `undefined` → platforma o tratează ca null; verifică comportamentul în harness.
- `trackContainerResize(true)` face ca `allocatedWidth/allocatedHeight` să fie populate și `updateView` să fie apelat la redimensionare (cu `"layout"` în `updatedProperties`).
- `state` din `init` și `context.mode.setControlState()` permit păstrarea stării între navigări în aceeași sesiune (rar folosit).

### Pasul 5 — build (10 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\pcf\CandidateScoreControl
npm run build
```

- Rezultat: `out/controls/CandidateScoreControl/` cu `bundle.js`, manifestul procesat (`ControlManifest.xml`) și CSS.
- Build-ul rulează și **ESLint** (în template-urile recente) — erorile de lint opresc build-ul; citește mesajul.
- Erori uzuale: tipuri lipsă după schimbarea manifestului → `npm run refreshTypes`.

### Pasul 6 — test harness (25 min)

```powershell
npm start watch
```

- Se deschide `http://localhost:8181` (portul poate diferi). Panoul din dreapta: **Data Inputs** — setezi `score`, `maxScore`, `threshold`, tipul (`Whole.None`/`Decimal`/`FP` din type-group) și dimensiunea containerului.
- Experimente:
  1. Mută slider-ul → în *Data Outputs* vezi `score` și `rating` actualizate (dovada că `getOutputs` e apelat după `notifyOutputChanged`).
  2. Schimbă `score` din panoul de input → `updateView` re-sincronizează UI-ul.
  3. Setează `threshold` = 80 → badge-ul se schimbă.
  4. Micșorează lățimea containerului sub 220 px → badge-ul dispare (resize tracking).
  5. Pune breakpoint în DevTools pe `updateView` și observă `context.updatedProperties`.
- `watch` reconstruiește la fiecare salvare a fișierelor din proiect.
- **Limitări harness:** `context.webAPI` și `context.utils` nu au date reale (sunt stub-uri/neimplementate); formatarea și `isControlDisabled` se simulează parțial. Testele cu Dataverse se fac după deploy (Ziua 14).

### Pasul 7 — `.gitignore` și commit (10 min)

Template-ul PCF include `.gitignore` cu `node_modules`, `out`, `generated`. Verifică:

```powershell
Get-Content C:\roweb\DynamicGit\Learn\src\pcf\CandidateScoreControl\.gitignore
cd C:\roweb\DynamicGit\Learn
git add src/pcf/CandidateScoreControl
git commit -m "Ziua 13: CandidateScoreControl (PCF field, standard)"
```

### Pasul 8 — exercițiu de înțelegere (10 min)

Adaugă temporar `console.log` în fiecare metodă de lifecycle și notează ordinea în care apar în consola harness-ului la: încărcare, schimbare din panou, interacțiune cu slider-ul, resize. Compară cu diagrama din 1.2.

---

## 4. Testare și verificare (60 min)

- [ ] `pac --version`, `node -v`, `dotnet --list-sdks` funcționează.
- [ ] Proiectul există în `src/pcf/CandidateScoreControl` cu `CandidateScoreControl.pcfproj`.
- [ ] Manifestul are `score` (bound, `of-type-group`), `maxScore`/`threshold` (input), `rating` (output), `css`, `feature-usage`.
- [ ] `npm run refreshTypes` generează `IInputs`/`IOutputs` corecte.
- [ ] `npm run build` trece (inclusiv lint).
- [ ] În harness, mutarea slider-ului actualizează *Data Outputs*.
- [ ] Schimbarea `score` din panou actualizează UI-ul fără a declanșa bucle (`notifyOutputChanged` nu e chemat din `updateView`).
- [ ] Layout-ul compact apare sub 220 px.
- [ ] `destroy()` elimină listener-ul.
- [ ] Poți explica oral diferența field/dataset și standard/virtual.
- [ ] [Testul zilei](../teste/ziua-13-test.md) ≥ 80%.

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| `pac` nu e recunoscut | Tool global neinstalat sau PATH neactualizat | Redeschide terminalul; `dotnet tool list -g` |
| `pac pcf init` eșuează „directory not empty” | Folderul conține deja fișiere | Rulează în folder gol |
| Erori TS după modificarea manifestului | `ManifestTypes.d.ts` vechi | `npm run refreshTypes` sau `npm run build` |
| Build oprit de ESLint | Reguli din template | Corectează; doar temporar poți ajusta regula în config |
| Harness pe alt port / nu pornește | Port ocupat | Închide procesul vechi; vezi output-ul pentru port |
| Valoarea nu ajunge în Dataverse | Lipsește `notifyOutputChanged()` sau `getOutputs()` nu întoarce proprietatea bound | Verifică numele proprietății (`score`) |
| Buclă/re-render continuu | `notifyOutputChanged()` chemat din `updateView` | Cheamă-l doar la interacțiune |
| `context.webAPI` undefined în model-driven | Lipsă `<uses-feature name="WebAPI" />` | Adaugă în manifest și incrementează versiunea |
| Control virtual: „React is not defined” / dublu React | Ai importat React în bundle **și** ai declarat `platform-library` greșit | Folosește template-ul `--framework react` și nu modifica versiunile fără documentație |
| `allocatedWidth` = -1 | Nu ai apelat `trackContainerResize(true)` | Apelează-l în `init` |

## 6. Extensii opționale

1. **Control virtual React:** într-un folder temporar (în afara `src/pcf/CandidateScoreControl`, ex. `src/rebuild/pcf-react-test`, sau doar local) rulează `pac pcf init --namespace RecruitmentCrm --name CandidateScoreReact --template field --framework react --run-npm-install`. Studiază manifestul generat: `control-type="virtual"` și `<platform-library name="React" .../>`, `<platform-library name="Fluent" .../>`; `index.ts` implementează `ReactControl` și `updateView` întoarce `React.createElement(...)`. Notează versiunile din manifest — sunt cele suportate de platformă la momentul generării.
2. **Dataset control (doar citire):** generează un proiect `--template dataset` și citește `context.parameters.sampleDataSet.sortedRecordIds` și `records[id].getFormattedValue("rcm_name")`.
3. **`of-type="Whole.None"` vs type-group:** elimină type-group-ul și observă în harness că dispare selectorul de tip.
4. **`context.updatedProperties`:** optimizează `updateView` ca să nu recalculeze limitele dacă doar `"layout"` s-a schimbat.

## 7. Sumar — ce trebuie reținut

- Tooling PCF: **Node LTS** + **PAC CLI** (`pac pcf init`) + **.NET SDK** (`dotnet build`) sau msbuild din VS Build Tools pentru `.pcfproj`/`.cdsproj`.
- `pac pcf init --namespace <ns> --name <name> --template field|dataset --framework none|react --run-npm-install`.
- Manifestul definește identitatea (`namespace`, `constructor`, `version`), tipul (`control-type` standard/virtual), proprietățile, resursele și feature-urile folosite.
- `usage`: **bound** (legat de coloană, read/write), **input** (doar citire, configurat), **output** (doar ieșire, util în canvas).
- `of-type` = un tip; `of-type-group` + `<type-group>` = mai multe tipuri pentru aceeași proprietate.
- `resources`: exact un `code`, plus `css`, `resx` (per LCID), `img`; `platform-library` doar pentru controale virtuale.
- `feature-usage/uses-feature` (`WebAPI`, `Utility`, `Device.*`) trebuie declarate pentru a folosi API-urile respective.
- Lifecycle: `init` (o dată, DOM + handler-e) → `updateView` (des, idempotent) → `getOutputs` (chemat de platformă după `notifyOutputChanged`) → `destroy` (cleanup).
- **Nu** chema `notifyOutputChanged()` din `updateView`.
- `context.parameters.x.raw` / `.formatted` / `.attributes` (metadata) / `.security`; `context.mode.isControlDisabled`, `allocatedWidth` (cu `trackContainerResize(true)`).
- `npm run build` → `out/controls/...`; `npm start watch` → test harness local cu reîncărcare.
- Field = o valoare/coloană; dataset = colecție de înregistrări (view/subgrid).
- Virtual (React) = `ReactControl`, `updateView` întoarce element React, React/Fluent partajate prin platform libraries → bundle mic.
- `external-service-usage enabled="true"` face componenta premium.
