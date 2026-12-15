# Test Ziua 13 — PCF lifecycle și manifest

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-13-pcf-lifecycle.md](../plan-zilnic/ziua-13-pcf-lifecycle.md)

**Instrucțiuni:** răspunde fără documentație. Respectă numărul de răspunsuri cerut. Evaluează independent soluțiile din serii. Notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Construiești un control PCF care afișează și modifică valoarea coloanei `rcm_score`. Utilizatorul mută slider-ul, UI-ul se actualizează, dar valoarea nu ajunge în formular (formularul nu devine dirty). Metoda `getOutputs()` întoarce `{ score: this.value }`. Ce lipsește cel mai probabil?

- A. Apelul `context.mode.trackContainerResize(true)` în `init`.
- B. Apelul `notifyOutputChanged()` în handler-ul evenimentului `input`.
- C. Apelul `this.getOutputs()` la finalul `updateView`.
- D. Declararea `<uses-feature name="WebAPI" />` în manifest.

## Întrebarea 2
*Tip: completare cod (hotspot) — manifest*

Completează manifestul astfel încât proprietatea `score` să fie legată de o coloană numerică (whole number **sau** decimal), iar `maxScore` să fie configurabilă în designer.

```xml
<type-group name="numbers">
  <type>Whole.None</type>
  <type>Decimal</type>
</type-group>
<property name="score" [ SPAȚIU 1 ]="numbers" usage="[ SPAȚIU 2 ]" required="true" ... />
<property name="maxScore" of-type="Whole.None" usage="[ SPAȚIU 3 ]" default-value="100" ... />
```

Opțiuni:
- SPAȚIU 1: `of-type` / `of-type-group` / `type-group`
- SPAȚIU 2: `bound` / `input` / `output`
- SPAȚIU 3: `bound` / `input` / `output`

## Întrebarea 3
*Tip: ordonare*

Ordonează metodele de lifecycle în ordinea în care sunt apelate pentru scenariul: formularul se încarcă, utilizatorul modifică o dată valoarea, apoi închide formularul.

1. `getOutputs()`
2. `init()`
3. `destroy()`
4. `updateView()` (prima randare)
5. `updateView()` (după ce platforma a preluat noua valoare)

## Întrebarea 4
*Tip: alegere multiplă — Alege DOUĂ.*

Ce afirmații despre `updateView` sunt corecte?

- A. Este apelat o singură dată, după `init`.
- B. Poate fi apelat la schimbarea valorii, a stării disabled sau la redimensionarea containerului.
- C. Trebuie să fie idempotent: re-sincronizează UI-ul cu `context`.
- D. Trebuie să apeleze `notifyOutputChanged()` pentru a confirma valoarea primită.
- E. Este singurul loc în care se poate crea DOM-ul controlului.

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (5a)*

Obiectiv: controlul trebuie să folosească `context.webAPI.retrieveMultipleRecords` pe un formular model-driven.

Soluție: adaugi în manifest `<feature-usage><uses-feature name="WebAPI" required="true" /></feature-usage>`, incrementezi versiunea și redeploy.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 6
*Tip: serie — Soluția îndeplinește obiectivul? (5b)*

Același obiectiv.

Soluție: setezi `<external-service-usage enabled="true">` cu domeniul environment-ului.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 7
*Tip: serie — Soluția îndeplinește obiectivul? (5c)*

Același obiectiv.

Soluție: în loc de `context.webAPI`, folosești `Xrm.WebApi` global din interiorul controlului.

Îndeplinește soluția obiectivul (în mod suportat, inclusiv pentru canvas)? Da / Nu

## Întrebarea 8
*Tip: alegere unică*

Echipa vrea controale PCF cu Fluent UI care să aibă bundle cât mai mic și să partajeze aceeași instanță React cu platforma. Ce ar trebui să facă?

- A. Control standard cu React și Fluent UI incluse în bundle prin webpack.
- B. Control **virtual** (`control-type="virtual"`) cu `<platform-library name="React" />` și `<platform-library name="Fluent" />`.
- C. Control dataset cu `--framework none`.
- D. HTML web resource cu React încărcat din CDN.

## Întrebarea 9
*Tip: completare comandă (hotspot)*

Completează comanda pentru a crea un control **field** standard (fără React) și a instala imediat pachetele npm.

```
pac pcf [ SPAȚIU 1 ] --namespace RecruitmentCrm --name CandidateScoreControl --template [ SPAȚIU 2 ] --framework [ SPAȚIU 3 ] [ SPAȚIU 4 ]
```

Opțiuni:
- SPAȚIU 1: `init` / `new` / `create`
- SPAȚIU 2: `field` / `dataset` / `standard`
- SPAȚIU 3: `none` / `react` / `standard`
- SPAȚIU 4: `--run-npm-install` / `--install` / `--npm`

## Întrebarea 10
*Tip: Da/Nu pentru 3 afirmații*

1. O proprietate cu `usage="output"` poate fi legată de o coloană Dataverse pe un formular model-driven pentru a fi salvată.
2. Pentru ca `context.mode.allocatedWidth` să fie actualizat la redimensionare, controlul apelează `context.mode.trackContainerResize(true)`.
3. `context.parameters.score.attributes.MaxValue` poate expune limita maximă definită pe coloana Dataverse.

## Întrebarea 11
*Tip: alegere unică*

Construiești un control care afișează înregistrările unei vizualizări ca un kanban, cu paginare și selecție. Ce template folosești?

- A. `field`
- B. `dataset`
- C. `field` cu `of-type="Lookup.Simple"`
- D. `virtual`

## Întrebarea 12
*Tip: alegere unică*

După ce ai adăugat o proprietate nouă în manifest, TypeScript raportează că `context.parameters.threshold` nu există. Ce faci?

- A. Rulezi `npm run refreshTypes` (sau `npm run build`) pentru a regenera `ManifestTypes.d.ts`.
- B. Adaugi manual proprietatea în `IInputs` din `index.ts`.
- C. Rulezi `pac pcf push`.
- D. Ștergi `node_modules` și reinstalezi.

## Întrebarea 13
*Tip: alegere multiplă — Alege DOUĂ.*

Ce tool-uri sunt necesare pe stația de dezvoltare pentru a crea, construi și împacheta (în Ziua 14) un control PCF într-o soluție?

- A. Node.js LTS
- B. PAC CLI
- C. .NET Framework 4.6.2 Developer Pack
- D. Azure Functions Core Tools

## Întrebarea 14
*Tip: alegere unică*

În `destroy()` ce ar trebui să faci?

- A. Apelezi `notifyOutputChanged()` pentru a salva ultima valoare.
- B. Elimini event listener-ele, timer-ele și eventualele root-uri React create de control.
- C. Ștergi containerul primit în `init` din DOM-ul formularului.
- D. Nimic; platforma colectează automat totul.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** Platforma apelează `getOutputs()` doar după ce controlul semnalează schimbarea prin `notifyOutputChanged()`.
- A: resize tracking nu are legătură cu ieșirile.
- C: `getOutputs` nu se apelează manual; rezultatul ar fi ignorat.
- D: WebAPI nu este necesar pentru scrierea proprietății bound.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns:** SPAȚIU 1 = `of-type-group`; SPAȚIU 2 = `bound`; SPAȚIU 3 = `input`.
- `of-type` acceptă un singur tip; `type-group` este elementul care definește grupul, nu atributul proprietății.
- `output` nu poate fi legat de coloană pentru citire/scriere.
</details>

<details><summary>Întrebarea 3</summary>

**Ordine: 2 → 4 → 1 → 5 → 3.** `init`, prima randare, după interacțiune `notifyOutputChanged` → `getOutputs`, platforma trimite noua valoare → `updateView`, la final `destroy`.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B și C.**
- A: este apelat de multe ori.
- D: ar crea bucle; `notifyOutputChanged` se apelează doar la interacțiune.
- E: DOM-ul se creează de regulă în `init`.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: Da.** Feature-ul `WebAPI` trebuie declarat; incrementarea versiunii asigură încărcarea manifestului nou.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.** `external-service-usage` declară apeluri către domenii externe (și face componenta premium); nu activează `context.webAPI`.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: Nu.** `Xrm` nu este disponibil în canvas apps, iar dependența de obiecte globale ale host-ului nu este abordarea suportată pentru PCF. Folosește `context.webAPI`.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.** Controalele virtuale folosesc React și Fluent furnizate de platformă.
- A: bundle mare, câte o copie React per control.
- C: dataset nu răspunde cerinței; `none` nu folosește React.
- D: web resource-urile nu sunt componente PCF și CDN-urile externe ridică probleme de CSP/securitate.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns:** `init`, `field`, `none`, `--run-npm-install`.
</details>

<details><summary>Întrebarea 10</summary>

1. **Nu.** Pentru legare de coloană se folosește `bound`.
2. **Da.**
3. **Da.** `attributes` expune metadata coloanei (ex. `MinValue`, `MaxValue`) în model-driven.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.** Dataset = colecție de înregistrări, cu paginare, sortare, selecție.
- `virtual` nu este un template, ci un tip de control (framework react).
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A.** `ManifestTypes.d.ts` se generează din manifest.
- B: fișierul generat ar fi suprascris și ar ieși din sincron cu manifestul.
- C, D: nu regenerează tipurile.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A și B.** Node rulează build-ul, PAC CLI creează proiectele (plus .NET SDK sau msbuild pentru `cdsproj`).
- C: .NET Framework 4.6.2 este pentru pluginuri.
- D: nu are legătură cu PCF.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**
- A: `destroy` nu este momentul pentru a trimite date.
- C: containerul aparține platformei.
- D: listener-ele globale și timer-ele pot produce memory leaks.
</details>
