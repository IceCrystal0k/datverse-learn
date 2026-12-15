# Ziua 14 — PCF: calitate (accesibilitate, stări, localizare), packaging și deployment

> Săptămâna 3 · ~5,5 h · Traseu Microsoft Learn: *Build professional Power Apps experiences* → *Implement PCF controls using TypeScript* / *Package, deploy and use code components* · Test: [ziua-14-test.md](../teste/ziua-14-test.md)

---

## Obiectivele zilei

1. Să faci controlul `CandidateScoreControl` **accesibil** (etichete, atribute ARIA, tastatură, focus vizibil) și robust (stări **loading / error / empty**, **validare**).
2. Să-l **localizezi** cu fișiere `.resx` (1033 engleză, 1048 română) și `context.resources.getString`.
3. Să creezi proiectul de soluție `RecruitmentPcfSolution` cu `pac solution init` și `pac solution add-reference`, să-l construiești cu `dotnet build` (Debug/Release, unmanaged/managed) și să imporți zip-ul.
4. Să folosești ciclul rapid de dezvoltare **`pac pcf push --publisher-prefix rcm`** și să înțelegi soluția temporară `PowerAppsTools_rcm`.
5. Să aplici regula **version bump** (manifest) pentru ca actualizările să apară.
6. Să adaugi controlul pe coloana `rcm_score` în **modern form designer** (secțiunea *Components*) și să știi ce setare de environment cere folosirea în **canvas apps**.

## Prerechizite

- Ziua 13: `src/pcf/CandidateScoreControl` construiește și rulează în harness.
- .NET SDK 10 (sau msbuild din VS Build Tools), PAC CLI autentificat pe `RCM-DEV` (`pac org who`).
- Formularul *Information* al `rcm_candidate` conține `rcm_score`.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Accesibilitate, stări, localizare, cdsproj, push vs solution, versionare, canvas |
| Laborator | 150 min | Îmbunătățiri control, resx, `pac pcf push`, `RecruitmentPcfSolution`, formular |
| Testare și întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-14-test.md) |
| Recapitulare | 30 min | Sumar |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

- *Code components best practices* (performanță, accesibilitate, stări, evitarea manipulării DOM din afara containerului).
- *Localize code components* (resx, LCID, `getString`).
- *Package a code component* (`pac solution init`, `add-reference`, msbuild/dotnet build, managed/unmanaged).
- *Debug code components* și `pac pcf push`.
- *Add code components to a column or table in model-driven apps* și *Code components for canvas apps*.

### 1.2 Accesibilitate în PCF — checklist

| Cerință | Implementare |
|---|---|
| Etichetă accesibilă | `aria-label` (sau `aria-labelledby`) pe elementul interactiv; folosește `context.mode.label` (eticheta coloanei de pe formular) |
| Valoare anunțată | Pentru slider: `aria-valuemin`, `aria-valuemax`, `aria-valuenow`, `aria-valuetext` („75 – Ridicat”) |
| Stare invalidă | `aria-invalid="true"` + mesaj legat prin `aria-describedby` |
| Mesaje dinamice | Zonă `role="status"` / `aria-live="polite"` pentru loading și rezultate; `role="alert"` pentru erori |
| Tastatură | Elemente native (`input`, `button`) sunt focusabile; săgeți/Home/End pe range; butoane +/- cu Enter/Space |
| Focus vizibil | Nu elimina outline-ul; `:focus-visible` |
| Contrast | Culori cu contrast ≥ 4.5:1; nu transmite informația doar prin culoare (badge cu text) |
| Disabled | `disabled` pe elemente native → excluse din tab order |

### 1.3 Stări: loading, error, empty, disabled

```
              ┌──────────┐ retrieve ok  ┌─────────┐
  init ──────►│ loading  │─────────────►│  ready  │
              └────┬─────┘              └─────────┘
                   │ eroare (rețea, privilegii, harness fără WebAPI)
                   ▼
              ┌──────────┐   UI rămâne utilizabil (slider funcționează),
              │  error   │   mesaj discret + log în consolă
              └──────────┘
  empty  = valoare null → „—” și fără badge
  disabled = context.mode.isControlDisabled || !security.editable
```

- Apelurile `context.webAPI` sunt **asincrone**; nu le face în fiecare `updateView` — o dată în `init` (sau cu cache).
- Erorile din funcționalități secundare (benchmark) nu trebuie să blocheze editarea valorii.

### 1.4 Validare

- Coloana are deja min/max (0–100), iar platforma validează la salvare. Controlul oferă feedback **imediat**: dacă valoarea (ex. tastată în input numeric) e în afara intervalului, afișează mesaj, `aria-invalid`, și **nu** apela `notifyOutputChanged()` cu valoarea invalidă.
- Validarea autoritară rămâne server-side (min/max coloană, plugin).

### 1.5 Localizare

- Fișiere `strings/<Nume>.<LCID>.resx` declarate în manifest: `<resx path="strings/CandidateScoreControl.1033.resx" version="1.0.0" />`.
- Cheile din manifest (`display-name-key`, `description-key`) sunt rezolvate din resx — apar în designer.
- În cod: `context.resources.getString("Rating_High")`.
- Platforma alege resx-ul după limba utilizatorului (*Personalization settings → Languages*), cu fallback pe 1033. Limba trebuie să fie activată în environment (language pack) ca utilizatorul s-o poată selecta.

### 1.6 Două căi de deployment

```
                  ┌───────────── Dev loop rapid ─────────────┐
 src/pcf/CandidateScoreControl ── pac pcf push --publisher-prefix rcm ──► soluție temporară
                  │                                          PowerAppsTools_rcm (unmanaged) în RCM-DEV
                  │
                  └───────────── Calea ALM ──────────────────┐
 src/pcf/RecruitmentPcfSolution (cdsproj)                    │
   pac solution init --publisher-name recruitmentlab --publisher-prefix rcm
   pac solution add-reference --path ../CandidateScoreControl
   dotnet build [-c Release]  ─► bin/<Config>/RecruitmentPcfSolution.zip ─► import (portal / pac solution import / pipeline)
```

**`pac pcf push`:**
- Construiește controlul, creează un zip temporar și îl importă într-o soluție unmanaged numită **`PowerAppsTools_<prefix>`** (aici `PowerAppsTools_rcm`), apoi publică.
- De ce soluție temporară: comanda nu știe în ce soluție vrei componenta, iar prefixul publisher-ului e necesar pentru numele componentei (`rcm_RecruitmentCrm.CandidateScoreControl`). Publisher-ul cu prefixul `rcm` trebuie să existe în environment.
- Versiunile recente PAC au și opțiunea `--solution-unique-name` pentru a împinge direct într-o soluție existentă (ex. `RecruitmentCRM`) — verifică `pac pcf push --help`.
- **Doar pentru dev.** Nu folosi în TEST/PROD; acolo importi soluții (managed) din pipeline.
- Componenta rămâne în environment; după push, adaug-o în soluția `RecruitmentCRM` (*Add existing → More → Developer → Custom control*) dacă vrei s-o transporți cu soluția principală — sau transport-o prin `RecruitmentPcfSolution`.

**Proiectul `.cdsproj`:**
- Este un proiect MSBuild (SDK `Microsoft.PowerApps.MSBuild.Solution`) care conține metadatele soluției (`src/Other/Solution.xml`) și referințe la `.pcfproj`.
- `dotnet build` → rulează build-ul npm al fiecărui `.pcfproj` referit și **SolutionPackager** → zip în `bin\Debug\` sau `bin\Release\`.
- **Debug vs Release:** configurația **Release** produce bundle-ul PCF în mod *production* (minificat, fără source maps de dezvoltare) — folosește-o pentru orice livrare. **Debug** generează bundle de dezvoltare, mai mare.
- **Unmanaged vs managed:** controlat de proprietatea **`SolutionPackageType`** din `.cdsproj` (`Unmanaged` implicit, `Managed`, `Both`). Mulți asociază „Release = managed”; în template-ul curent tipul pachetului se setează explicit cu `SolutionPackageType` (poți și din linia de comandă: `dotnet build -c Release /p:SolutionPackageType=Managed`). Verifică comentariile din `.cdsproj` generat de versiunea ta PAC.

### 1.7 Versionarea controlului

- Platforma cache-uiește componentele după versiune. Dacă importi un bundle nou cu **aceeași `version`** în manifest, utilizatorii (sau chiar import-ul) pot rămâne pe codul vechi.
- Regula: **la fiecare deploy care trebuie să ajungă la utilizatori, incrementezi `version`** (de obicei patch: `0.0.1` → `0.0.2`).
- Ajutor: `pac pcf version --strategy manifest` (incrementează patch-ul în manifest) sau `--patchversion <n>`; alte strategii: `gittags`, `filetracking`. Unele versiuni PAC incrementează automat la `pac pcf push` — verifică `pac pcf version --help` / `pac pcf push --help`.
- Versiunea **soluției** (`Solution.xml`) este separată și o crești pentru upgrade-uri de soluție (Ziua 21).

### 1.8 Unde poate fi folosit controlul

| Host | Cum | Setare necesară |
|---|---|---|
| Model-driven form (coloană) | Form designer → coloană → *Components* → *+ Component* | Nimic special |
| Model-driven view/subgrid (dataset) | View/subgrid → *Components* | — |
| Canvas app | Studio → *Insert* → *Get more components* → tab *Code* → import → *Insert* → *Code components* | **Allow publishing of canvas apps with code components** = On în environment (PPAC) |
| Power Pages | Prin configurarea formularelor/basic forms | Activare în Power Pages (verifică documentația) |

---

## 2. Setări și instalări

### 2.1 Local

| Unealtă | Verificare | Observație |
|---|---|---|
| .NET SDK 10 | `dotnet --list-sdks` | `dotnet build` pentru `.cdsproj` |
| PAC CLI | `pac --version`; `pac auth list` | Profil activ pe `RCM-DEV` |
| Node LTS | `node -v` | Build PCF |
| msbuild (alternativ) | `msbuild -version` în *Developer PowerShell for VS* | Dacă `dotnet build` dă erori de SDK pe stația ta |

### 2.2 Environment

1. **Publisher `recruitmentlab` cu prefix `rcm`** — există din Ziua 1. `pac pcf push --publisher-prefix rcm` îl folosește pe cel existent cu acest prefix.
2. **Canvas apps cu code components** (pentru exercițiul opțional 3.10):
   - admin.powerplatform.microsoft.com → *Manage* → *Environments* → `RCM-DEV` → **Settings** → *Product* → **Features** → **Allow publishing of canvas apps with code components** → *On* → *Save*.
   - **De ce:** din motive de guvernanță, adminul decide dacă se pot publica canvas apps care rulează cod custom.
   - **Verificare:** în canvas Studio, *Insert → Get more components* afișează tab-ul *Code*; publicarea aplicației nu dă eroare.
3. **Limba română** (pentru testarea resx 1048): PPAC → environment → *Settings* → *Product* → *Languages* (sau *Advanced settings → Administration → Languages*) → bifează **Romanian (1048)** → *Apply* (durează câteva minute). Apoi utilizatorul alege limba în *Personalization settings → Languages*. Opțional: poți verifica doar 1033.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — resurse resx (15 min)

Fișier: `src/pcf/CandidateScoreControl/CandidateScoreControl/strings/CandidateScoreControl.1033.resx`

```xml
<?xml version="1.0" encoding="utf-8"?>
<root>
  <resheader name="resmimetype"><value>text/microsoft-resx</value></resheader>
  <resheader name="version"><value>2.0</value></resheader>
  <resheader name="reader"><value>System.Resources.ResXResourceReader, System.Windows.Forms, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089</value></resheader>
  <resheader name="writer"><value>System.Resources.ResXResourceWriter, System.Windows.Forms, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089</value></resheader>
  <data name="CandidateScoreControl_Display_Key" xml:space="preserve"><value>Candidate score</value></data>
  <data name="CandidateScoreControl_Desc_Key" xml:space="preserve"><value>Slider with rating badge and benchmark for candidate score.</value></data>
  <data name="Score_Display_Key" xml:space="preserve"><value>Score</value></data>
  <data name="Score_Desc_Key" xml:space="preserve"><value>Bound numeric column (0-100).</value></data>
  <data name="MaxScore_Display_Key" xml:space="preserve"><value>Maximum score</value></data>
  <data name="MaxScore_Desc_Key" xml:space="preserve"><value>Upper bound of the slider.</value></data>
  <data name="Threshold_Display_Key" xml:space="preserve"><value>Threshold</value></data>
  <data name="Threshold_Desc_Key" xml:space="preserve"><value>Minimum score for a medium rating.</value></data>
  <data name="Rating_Display_Key" xml:space="preserve"><value>Rating</value></data>
  <data name="Rating_Desc_Key" xml:space="preserve"><value>Calculated rating (output).</value></data>
  <data name="Rating_Low" xml:space="preserve"><value>Low</value></data>
  <data name="Rating_Medium" xml:space="preserve"><value>Medium</value></data>
  <data name="Rating_High" xml:space="preserve"><value>High</value></data>
  <data name="Decrease" xml:space="preserve"><value>Decrease score</value></data>
  <data name="Increase" xml:space="preserve"><value>Increase score</value></data>
  <data name="Loading" xml:space="preserve"><value>Loading benchmark...</value></data>
  <data name="Benchmark" xml:space="preserve"><value>Average of all candidates: {0}</value></data>
  <data name="BenchmarkError" xml:space="preserve"><value>Benchmark unavailable.</value></data>
  <data name="OutOfRange" xml:space="preserve"><value>Value must be between {0} and {1}.</value></data>
</root>
```

Fișier: `.../strings/CandidateScoreControl.1048.resx` — același conținut, cu valorile în română:

```xml
  <data name="CandidateScoreControl_Display_Key" xml:space="preserve"><value>Scor candidat</value></data>
  <data name="CandidateScoreControl_Desc_Key" xml:space="preserve"><value>Slider cu badge de rating și benchmark pentru scorul candidatului.</value></data>
  <data name="Score_Display_Key" xml:space="preserve"><value>Scor</value></data>
  <data name="Score_Desc_Key" xml:space="preserve"><value>Coloană numerică legată (0-100).</value></data>
  <data name="MaxScore_Display_Key" xml:space="preserve"><value>Scor maxim</value></data>
  <data name="MaxScore_Desc_Key" xml:space="preserve"><value>Limita superioară a slider-ului.</value></data>
  <data name="Threshold_Display_Key" xml:space="preserve"><value>Prag</value></data>
  <data name="Threshold_Desc_Key" xml:space="preserve"><value>Scorul minim pentru rating mediu.</value></data>
  <data name="Rating_Display_Key" xml:space="preserve"><value>Rating</value></data>
  <data name="Rating_Desc_Key" xml:space="preserve"><value>Rating calculat (ieșire).</value></data>
  <data name="Rating_Low" xml:space="preserve"><value>Scăzut</value></data>
  <data name="Rating_Medium" xml:space="preserve"><value>Mediu</value></data>
  <data name="Rating_High" xml:space="preserve"><value>Ridicat</value></data>
  <data name="Decrease" xml:space="preserve"><value>Scade scorul</value></data>
  <data name="Increase" xml:space="preserve"><value>Crește scorul</value></data>
  <data name="Loading" xml:space="preserve"><value>Se încarcă media...</value></data>
  <data name="Benchmark" xml:space="preserve"><value>Media tuturor candidaților: {0}</value></data>
  <data name="BenchmarkError" xml:space="preserve"><value>Media nu este disponibilă.</value></data>
  <data name="OutOfRange" xml:space="preserve"><value>Valoarea trebuie să fie între {0} și {1}.</value></data>
```

(păstrează `<root>` și cele patru `resheader` identice cu fișierul 1033.)

### Pasul 2 — manifest: resx + versiune (5 min)

În `ControlManifest.Input.xml`:

```xml
<control namespace="RecruitmentCrm" constructor="CandidateScoreControl" version="0.0.2" ...>
  ...
  <resources>
    <code path="index.ts" order="1" />
    <css path="css/CandidateScoreControl.css" order="1" />
    <resx path="strings/CandidateScoreControl.1033.resx" version="1.0.0" />
    <resx path="strings/CandidateScoreControl.1048.resx" version="1.0.0" />
  </resources>
```

### Pasul 3 — CSS suplimentar (5 min)

Adaugă la `css/CandidateScoreControl.css`:

```css
.rcm-score__btn {
  min-width: 28px; height: 28px;
  border: 1px solid #8a8886; background: #fff; border-radius: 4px; cursor: pointer;
}
.rcm-score__btn:focus-visible,
.rcm-score__range:focus-visible { outline: 2px solid #0f6cbd; outline-offset: 2px; }
.rcm-score__btn:disabled { cursor: not-allowed; }
.rcm-score__wrap { display: flex; flex-direction: column; gap: 4px; width: 100%; }
.rcm-score__meta { font-size: 12px; color: #605e5c; }
.rcm-score__meta--error { color: #a4262c; }
.rcm-score--invalid .rcm-score__range { outline: 2px solid #a4262c; }
```

### Pasul 4 — `index.ts` îmbunătățit (40 min)

Înlocuiește `src/pcf/CandidateScoreControl/CandidateScoreControl/index.ts`:

```ts
import { IInputs, IOutputs } from "./generated/ManifestTypes";

type LoadState = "idle" | "loading" | "ready" | "error";

export class CandidateScoreControl implements ComponentFramework.StandardControl<IInputs, IOutputs> {
  private context!: ComponentFramework.Context<IInputs>;
  private notifyOutputChanged!: () => void;

  private wrap!: HTMLDivElement;
  private row!: HTMLDivElement;
  private range!: HTMLInputElement;
  private btnDec!: HTMLButtonElement;
  private btnInc!: HTMLButtonElement;
  private valueLabel!: HTMLSpanElement;
  private badge!: HTMLSpanElement;
  private meta!: HTMLDivElement;    // benchmark / loading / error (aria-live)
  private errorMsg!: HTMLDivElement; // validare (role=alert)

  private value: number | null = null;
  private min = 0;
  private max = 100;
  private threshold = 60;
  private rating = "";
  private loadState: LoadState = "idle";
  private benchmark: number | null = null;
  private destroyed = false;

  private readonly errorId = `rcm-score-err-${Math.random().toString(36).slice(2)}`;

  private onRangeInput = (): void => this.commit(Number(this.range.value));
  private onDec = (): void => this.commit((this.value ?? this.min) - 1);
  private onInc = (): void => this.commit((this.value ?? this.min) + 1);

  public init(
    context: ComponentFramework.Context<IInputs>,
    notifyOutputChanged: () => void,
    _state: ComponentFramework.Dictionary,
    container: HTMLDivElement
  ): void {
    this.context = context;
    this.notifyOutputChanged = notifyOutputChanged;
    context.mode.trackContainerResize(true);
    const r = context.resources;

    this.wrap = el("div", "rcm-score__wrap");
    this.row = el("div", "rcm-score");

    this.btnDec = el("button", "rcm-score__btn");
    this.btnDec.type = "button";
    this.btnDec.textContent = "−";
    this.btnDec.setAttribute("aria-label", r.getString("Decrease"));
    this.btnDec.addEventListener("click", this.onDec);

    this.range = el("input", "rcm-score__range");
    this.range.type = "range";
    this.range.step = "1";
    this.range.setAttribute("aria-describedby", this.errorId);
    this.range.addEventListener("input", this.onRangeInput);

    this.btnInc = el("button", "rcm-score__btn");
    this.btnInc.type = "button";
    this.btnInc.textContent = "+";
    this.btnInc.setAttribute("aria-label", r.getString("Increase"));
    this.btnInc.addEventListener("click", this.onInc);

    this.valueLabel = el("span", "rcm-score__value");
    this.valueLabel.setAttribute("aria-hidden", "true"); // valoarea e anunțată prin aria-valuetext

    this.badge = el("span", "rcm-score__badge");

    this.meta = el("div", "rcm-score__meta");
    this.meta.setAttribute("role", "status");
    this.meta.setAttribute("aria-live", "polite");

    this.errorMsg = el("div", "rcm-score__meta rcm-score__meta--error");
    this.errorMsg.id = this.errorId;
    this.errorMsg.setAttribute("role", "alert");

    this.row.append(this.btnDec, this.range, this.btnInc, this.valueLabel, this.badge);
    this.wrap.append(this.row, this.errorMsg, this.meta);
    container.appendChild(this.wrap);

    void this.loadBenchmark(); // o singură dată, nu în updateView
  }

  public updateView(context: ComponentFramework.Context<IInputs>): void {
    this.context = context;
    const p = context.parameters;

    this.min = p.score.attributes?.MinValue ?? 0;
    this.max = p.maxScore.raw ?? p.score.attributes?.MaxValue ?? 100;
    this.threshold = p.threshold.raw ?? 60;
    this.value = p.score.raw ?? null;

    this.range.min = String(this.min);
    this.range.max = String(this.max);
    this.range.value = String(this.value ?? this.min);
    this.range.setAttribute("aria-label", context.mode.label || context.resources.getString("Score_Display_Key"));

    const disabled = context.mode.isControlDisabled || p.score.security?.editable === false;
    [this.range, this.btnDec, this.btnInc].forEach((e) => (e.disabled = disabled));
    this.row.classList.toggle("rcm-score--disabled", disabled);

    const w = context.mode.allocatedWidth;
    this.row.classList.toggle("rcm-score--compact", w > 0 && w < 260);

    this.setValidation(null);
    this.render();
  }

  public getOutputs(): IOutputs {
    return { score: this.value ?? undefined, rating: this.rating };
  }

  public destroy(): void {
    this.destroyed = true;
    this.range?.removeEventListener("input", this.onRangeInput);
    this.btnDec?.removeEventListener("click", this.onDec);
    this.btnInc?.removeEventListener("click", this.onInc);
  }

  /* ---------- logică ---------- */

  /** Validează și trimite valoarea către platformă. */
  private commit(candidate: number): void {
    if (Number.isNaN(candidate) || candidate < this.min || candidate > this.max) {
      this.setValidation(this.format("OutOfRange", this.min, this.max));
      return; // NU notificăm platforma cu o valoare invalidă
    }
    this.setValidation(null);
    this.value = candidate;
    this.render();
    this.notifyOutputChanged();
  }

  private setValidation(message: string | null): void {
    this.errorMsg.textContent = message ?? "";
    this.errorMsg.hidden = !message;
    this.range.setAttribute("aria-invalid", message ? "true" : "false");
    this.row.classList.toggle("rcm-score--invalid", !!message);
  }

  private render(): void {
    const r = this.context.resources;
    this.rating =
      this.value === null
        ? ""
        : this.value >= this.threshold + 20
        ? r.getString("Rating_High")
        : this.value >= this.threshold
        ? r.getString("Rating_Medium")
        : r.getString("Rating_Low");

    this.valueLabel.textContent = this.value === null ? "—" : String(this.value);
    this.badge.textContent = this.rating;
    this.badge.hidden = this.rating === "";
    this.badge.className =
      "rcm-score__badge " +
      (this.value === null ? "" : this.value >= this.threshold + 20 ? "rcm-score__badge--high"
        : this.value >= this.threshold ? "rcm-score__badge--mid" : "rcm-score__badge--low");

    // ARIA pentru slider (input range are rol implicit "slider")
    this.range.setAttribute("aria-valuemin", String(this.min));
    this.range.setAttribute("aria-valuemax", String(this.max));
    this.range.setAttribute("aria-valuenow", String(this.value ?? this.min));
    this.range.setAttribute("aria-valuetext", this.value === null ? "—" : `${this.value} – ${this.rating}`);

    this.btnDec.disabled = this.range.disabled || (this.value ?? this.min) <= this.min;
    this.btnInc.disabled = this.range.disabled || (this.value ?? this.min) >= this.max;

    switch (this.loadState) {
      case "loading": this.meta.textContent = r.getString("Loading"); break;
      case "ready":   this.meta.textContent = this.benchmark === null ? "" : this.format("Benchmark", this.benchmark); break;
      case "error":   this.meta.textContent = r.getString("BenchmarkError"); break;
      default:        this.meta.textContent = "";
    }
  }

  /** Stare loading/error: media scorurilor tuturor candidaților (necesită uses-feature WebAPI). */
  private async loadBenchmark(): Promise<void> {
    this.loadState = "loading";
    this.render();
    try {
      const res = await this.context.webAPI.retrieveMultipleRecords(
        "rcm_candidate",
        "?$apply=aggregate(rcm_score with average as avgscore)"
      );
      if (this.destroyed) return;
      const avg = res.entities[0]?.avgscore;
      this.benchmark = typeof avg === "number" ? Math.round(avg) : null;
      this.loadState = "ready";
    } catch (e) {
      if (this.destroyed) return;
      console.warn("[CandidateScoreControl] benchmark failed", e);
      this.loadState = "error"; // controlul rămâne utilizabil
    }
    this.render();
  }

  private format(key: string, ...args: (string | number)[]): string {
    return args.reduce<string>((s, a, i) => s.replace(`{${i}}`, String(a)), this.context.resources.getString(key));
  }
}

function el<K extends keyof HTMLElementTagNameMap>(tag: K, className: string): HTMLElementTagNameMap[K] {
  const e = document.createElement(tag);
  e.className = className;
  return e;
}
```

> Dacă `$apply` nu este acceptat de `context.webAPI` în contextul tău, folosește FetchXML aggregate: `"?fetchXml=" + encodeURIComponent('<fetch aggregate="true"><entity name="rcm_candidate"><attribute name="rcm_score" alias="avgscore" aggregate="avg" /></entity></fetch>')`.

În harness, `context.webAPI` nu are backend → vei vedea starea **error** („Benchmark unavailable.”) — este exact testul pentru error state. Rulează:

```powershell
cd C:\roweb\DynamicGit\Learn\src\pcf\CandidateScoreControl
npm run build
npm start watch
```

Testează cu tastatura: Tab până la „−”, Enter; Tab la slider, săgeți / Home / End; Tab la „+”. Verifică cu un screen reader (Narrator: Win+Ctrl+Enter) că se anunță „Score, slider, 75 – High”.

### Pasul 5 — ciclu rapid cu `pac pcf push` (15 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\pcf\CandidateScoreControl
pac org who                       # confirmă RCM-DEV
pac pcf push --publisher-prefix rcm
```

- Observă în output: build, crearea soluției `PowerAppsTools_rcm`, import, publish.
- make.powerapps.com → *Solutions* → apare **PowerAppsTools_rcm** cu componenta *Custom control* `rcm_RecruitmentCrm.CandidateScoreControl`.
- Pentru o a doua iterație: modifică ceva vizibil (ex. textul butonului), **incrementează versiunea** în manifest (`0.0.3`) sau rulează `pac pcf version --strategy manifest`, apoi din nou `pac pcf push --publisher-prefix rcm`.

### Pasul 6 — adaugă controlul pe formular (15 min)

1. Solutions → `RecruitmentCRM` → *Tables* → **Candidate** → *Forms* → **Information** → editează.
2. Selectează câmpul **Score** (`rcm_score`) pe canvas.
3. Panoul *Properties* din dreapta → secțiunea **Components** → **+ Component** → alege **Candidate score** (numele din resx; dacă nu apare, *Get more components* și caută-l).
4. Configurare:
   - `Score` → legat automat de `rcm_score` (bound).
   - `Maximum score` → *Static value* 100; `Threshold` → 60.
   - Bifează **Web**, **Mobile**, **Tablet** (unde să fie folosit controlul în loc de cel implicit).
5. *Done* → **Save and publish**.
6. Deschide un candidat în aplicația *Recruitment CRM*: vezi slider-ul, badge-ul și media („Average of all candidates: 63” sau în română dacă ai setat limba).
7. Mută slider-ul → formularul devine dirty → *Save* → valoarea e salvată în `rcm_score`. Verifică cu `Xrm.WebApi` sau o vizualizare.
8. Deschide formularul ca utilizator `RCM Recruiter` cu înregistrare read-only (sau dezactivează câmpul în designer) → controlul apare disabled.

> Dacă vrei controlul în soluția principală: `RecruitmentCRM` → *Add existing* → *More* → *Developer* → **Custom control** → `rcm_RecruitmentCrm.CandidateScoreControl`. Formularul referă componenta — o dependență de care trebuie să ții cont la export.

### Pasul 7 — proiectul de soluție `RecruitmentPcfSolution` (20 min)

```powershell
New-Item -ItemType Directory -Force C:\roweb\DynamicGit\Learn\src\pcf\RecruitmentPcfSolution
cd C:\roweb\DynamicGit\Learn\src\pcf\RecruitmentPcfSolution
pac solution init --publisher-name recruitmentlab --publisher-prefix rcm
pac solution add-reference --path ..\CandidateScoreControl
```

- `pac solution init` creează `RecruitmentPcfSolution.cdsproj` și `src/Other/Solution.xml`, `Customizations.xml`, `Relationships.xml`. Numele unic al soluției = numele folderului (`RecruitmentPcfSolution`).
- Deschide `src/Other/Solution.xml` și verifică: `<UniqueName>RecruitmentPcfSolution</UniqueName>`, `<Version>1.0</Version>` (setează `1.0.0.0`), publisher `recruitmentlab` cu `<CustomizationPrefix>rcm</CustomizationPrefix>`. Ajustează `LocalizedName` (ex. *Recruitment PCF*) și **descrierea publisher-ului** să corespundă celui din environment (același `UniqueName` = `recruitmentlab`, același prefix și option value prefix `10500`).
- `add-reference` adaugă în `.cdsproj` un `<ProjectReference Include="..\CandidateScoreControl\CandidateScoreControl.pcfproj" />`.

Configurează tipul pachetului: deschide `RecruitmentPcfSolution.cdsproj` și găsește blocul comentat cu `SolutionPackageType`; decomentează și setează:

```xml
<PropertyGroup>
  <SolutionPackageType>Both</SolutionPackageType>
</PropertyGroup>
```

(`Both` produce `RecruitmentPcfSolution.zip` unmanaged și `RecruitmentPcfSolution_managed.zip`.)

Build:

```powershell
# Debug (dezvoltare)
dotnet build
# Release (bundle PCF de producție) — folosește-l pentru livrare
dotnet build -c Release
Get-ChildItem .\bin\Release\
```

Alternativ, cu VS Build Tools: `msbuild /t:build /restore` și `msbuild /p:configuration=Release`.

### Pasul 8 — import (10 min)

Pentru a evita conflictul cu componenta deja împinsă prin `pac pcf push` (aceeași componentă în altă soluție unmanaged — e permis, dar încurcă), poți șterge întâi soluția `PowerAppsTools_rcm` (*Delete* soluție unmanaged — componentele rămân în environment; vezi nota). Apoi:

```powershell
cd C:\roweb\DynamicGit\Learn\src\pcf\RecruitmentPcfSolution
pac solution import --path .\bin\Release\RecruitmentPcfSolution.zip --publish-changes
```

- În `RCM-DEV` importă **unmanaged** (environment-ul de dezvoltare).
- Varianta `_managed.zip` o păstrezi pentru `RCM-TEST` (Ziua 21–22). **Nu** importa managed în DEV peste componente unmanaged.
- Notă: ștergerea unei soluții unmanaged **nu** șterge componentele; ele rămân în *Default solution*. Pentru curățenie totală ar trebui șterse componentele explicit — nu e necesar aici.

### Pasul 9 — commit (5 min)

`pac solution init` generează un `.gitignore` care exclude `bin/` și `obj/`. Verifică și commit:

```powershell
cd C:\roweb\DynamicGit\Learn
git add src/pcf
git commit -m "Ziua 14: PCF a11y, resx, RecruitmentPcfSolution"
```

### Pasul 10 — (opțional) canvas app (15 min)

1. Verifică setarea **Allow publishing of canvas apps with code components** (2.2).
2. make.powerapps.com → *Create* → *Blank canvas app* → Studio.
3. *Insert* → **Get more components** → tab **Code** → selectează *Candidate score* → *Import*.
4. *Insert* → *Code components* → *Candidate score*. Setează `Score` = `Slider1.Value` sau o valoare fixă; adaugă un Label cu `CandidateScore1.rating` (proprietatea **output**).
5. Observă: în canvas, proprietatea `output` devine o proprietate citibilă; `context.webAPI` are suport limitat în canvas (vezi documentația) → benchmark-ul poate intra în starea error.

---

## 4. Testare și verificare (60 min)

- [ ] Butoanele și slider-ul sunt accesibile cu tastatura; focusul e vizibil.
- [ ] Narrator anunță eticheta, valoarea și rating-ul (`aria-valuetext`).
- [ ] Mesajul de validare are `role="alert"` și e legat prin `aria-describedby`; nu se trimite valoare invalidă.
- [ ] Harness: starea **error** pentru benchmark; în Dataverse: **loading** apoi **ready**.
- [ ] Textele vin din resx (1033 și, dacă ai activat limba, 1048).
- [ ] `pac pcf push --publisher-prefix rcm` creează/actualizează `PowerAppsTools_rcm`.
- [ ] Fără incrementarea versiunii, o modificare nu apare (testează conștient o dată) — cu version bump apare.
- [ ] Controlul e configurat pe `rcm_score` în *Components* (Web/Mobile/Tablet) și salvează valoarea.
- [ ] Controlul apare disabled pe formular read-only.
- [ ] `dotnet build -c Release` produce zip unmanaged (și managed cu `SolutionPackageType=Both`).
- [ ] `pac solution import` reușește în `RCM-DEV`.
- [ ] [Testul zilei](../teste/ziua-14-test.md) ≥ 80%.

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Modificările nu apar după import/push | Aceeași `version` în manifest; cache browser | Incrementează versiunea; hard refresh |
| `pac pcf push` eșuează: publisher not found | Nu există publisher cu prefixul `rcm` în environment | Verifică prefixul; `pac org who` pe environment corect |
| `dotnet build` → eroare SDK `Microsoft.PowerApps.MSBuild.Solution` | Restore eșuat (rețea/feed NuGet) | `dotnet restore`; verifică accesul la nuget.org |
| Build cdsproj: eroare npm | Build-ul PCF din spate a eșuat (lint/TS) | Rulează `npm run build` în proiectul PCF și corectează |
| Import: „publisher mismatch” / conflict | Publisher-ul din `Solution.xml` diferă de cel existent cu același prefix | Folosește același `UniqueName` `recruitmentlab` și prefix `rcm` |
| Componentă invizibilă în *Components* | Tipul coloanei nu e în `of-type`/`type-group` | Verifică tipul (`Whole.None`) |
| Cheile resx afișate ca text brut | resx lipsă din manifest sau cheie greșită | Adaugă `<resx>`; numele cheii identice |
| Canvas: nu poți publica | Setarea *Allow publishing of canvas apps with code components* dezactivată | Activeaz-o în PPAC |
| Managed importat în DEV blochează editarea | Ai importat `_managed.zip` | În DEV folosește unmanaged; managed doar în TEST/PROD |
| `context.webAPI` aruncă în model-driven | Lipsă `uses-feature WebAPI` sau privilegii Read pe `rcm_candidate` | Manifest + roluri |

## 6. Extensii opționale

1. **Strategii de versionare:** încearcă `pac pcf version --strategy gittags` și observă cum versiunea derivă din tag-uri.
2. **Pipeline-ready:** scrie `scripts/build-pcf.ps1` care rulează `npm ci`, `dotnet build -c Release` în `RecruitmentPcfSolution` și copiază zip-urile într-un folder `artifacts` (pregătire pentru Ziua 22).
3. **Teste de accesibilitate automate:** rulează Accessibility Insights for Web pe formular.
4. **Varianta virtuală:** portează UI-ul pe React + Fluent UI `Slider` ca virtual control și compară dimensiunea `bundle.js`.
5. **Proprietate `input` din altă coloană:** leagă `threshold` de o coloană (în model-driven proprietățile input pot fi legate de coloane ale aceleiași tabele) și observă `updateView` la schimbarea ei.

## 7. Sumar — ce trebuie reținut

- Accesibilitate PCF: etichete (`aria-label` / `context.mode.label`), `aria-valuetext`, `aria-invalid` + `aria-describedby`, `aria-live`/`role="status"`, elemente native pentru tastatură, focus vizibil, informație nu doar prin culoare.
- Stări: loading/error/empty/disabled; apelurile `context.webAPI` o dată (în `init`), nu în fiecare `updateView`; eroarea nu trebuie să blocheze editarea.
- Validare client-side: nu apela `notifyOutputChanged()` cu valori invalide; validarea autoritară rămâne în Dataverse.
- Localizare: `strings/<Control>.<LCID>.resx` declarate în manifest; `context.resources.getString`; cheile `display-name-key` sunt rezolvate din resx.
- **`pac pcf push --publisher-prefix rcm`** = build + import în soluția temporară unmanaged **`PowerAppsTools_rcm`**; doar pentru dev.
- ALM: `pac solution init --publisher-name recruitmentlab --publisher-prefix rcm` → `pac solution add-reference --path ../CandidateScoreControl` → `dotnet build` (sau `msbuild /t:build /restore`).
- **Release** = bundle PCF de producție; **unmanaged/managed** se controlează cu `SolutionPackageType` (`Unmanaged`/`Managed`/`Both`) în `.cdsproj`.
- Output: `bin/<Configuration>/<Solution>.zip` (și `_managed.zip`).
- **Incrementează `version` în manifest** la fiecare deploy; altfel platforma poate servi bundle-ul vechi (`pac pcf version` ajută).
- Pe formular: coloană → *Components* → *+ Component* → configurare proprietăți + Web/Mobile/Tablet → *Save and publish*.
- Canvas apps cu componente PCF cer setarea de environment **Allow publishing of canvas apps with code components**.
- Componentele unmanaged nu dispar la ștergerea soluției unmanaged; managed se importă doar în TEST/PROD.
- Publisher-ul din `Solution.xml` trebuie să corespundă celui din environment (același unique name și prefix).
