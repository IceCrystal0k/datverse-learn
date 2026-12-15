# Test Ziua 14 — PCF packaging și deployment

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-14-pcf-packaging.md](../plan-zilnic/ziua-14-pcf-packaging.md)

**Instrucțiuni:** răspunde fără documentație. Respectă numărul de răspunsuri cerut. Evaluează independent soluțiile din serii. Notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Ai modificat codul controlului `CandidateScoreControl`, ai reconstruit soluția și ai importat-o cu succes în environment, dar utilizatorii văd în continuare comportamentul vechi, chiar și după hard refresh. Ce ar trebui să faci?

- A. Republici toate personalizările.
- B. Incrementezi atributul `version` al elementului `control` din manifest, reconstruiești și reimporți.
- C. Ștergi soluția și o imporți ca managed.
- D. Golești cache-ul serverului din Power Platform admin center.

## Întrebarea 2
*Tip: ordonare*

Trebuie să împachetezi controlul într-o soluție pentru pipeline. Ordonează comenzile (rulate din `src/pcf/RecruitmentPcfSolution`):

1. `dotnet build -c Release`
2. `pac solution add-reference --path ../CandidateScoreControl`
3. `pac solution init --publisher-name recruitmentlab --publisher-prefix rcm`
4. `pac solution import --path ./bin/Release/RecruitmentPcfSolution.zip`

## Întrebarea 3
*Tip: alegere unică*

Rulezi `pac pcf push --publisher-prefix rcm` în `RCM-DEV`. În ce soluție ajunge componenta?

- A. În soluția `RecruitmentCRM`, pentru că are același prefix.
- B. Într-o soluție unmanaged temporară numită `PowerAppsTools_rcm`.
- C. Doar în *Default Solution*, fără o soluție dedicată.
- D. Într-o soluție managed numită `CandidateScoreControl`.

## Întrebarea 4
*Tip: serie — Soluția îndeplinește obiectivul? (4a)*

Obiectiv: echipa vrea să livreze controlul PCF în `RCM-TEST` ca parte a unui proces ALM repetabil.

Soluție: developerul rulează `pac pcf push --publisher-prefix rcm` cu profilul PAC conectat la `RCM-TEST`.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (4b)*

Același obiectiv.

Soluție: proiect `.cdsproj` cu referință la `.pcfproj`, build în pipeline cu `dotnet build -c Release` și `SolutionPackageType` = `Managed`, apoi import al zip-ului managed în `RCM-TEST`.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 6
*Tip: serie — Soluția îndeplinește obiectivul? (4c)*

Același obiectiv.

Soluție: exporți manual soluția `PowerAppsTools_rcm` ca unmanaged din `RCM-DEV` și o imporți în `RCM-TEST`.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 7
*Tip: alegere multiplă — Alege DOUĂ.*

Un maker nu poate publica o canvas app care conține controlul PCF. În model-driven controlul funcționează. Ce două acțiuni pot fi necesare?

- A. Activarea setării **Allow publishing of canvas apps with code components** pentru environment.
- B. Importul componentei în canvas Studio prin *Get more components* → tab *Code*.
- C. Setarea `control-type="virtual"` în manifest.
- D. Activarea *Async onload handler* în aplicația canvas.

## Întrebarea 8
*Tip: completare cod (hotspot) — accesibilitate*

Completează codul pentru ca slider-ul să fie anunțat corect de screen readers și eroarea de validare să fie asociată elementului.

```ts
this.range.setAttribute("[ SPAȚIU 1 ]", `${value} – ${rating}`);
this.range.setAttribute("aria-invalid", isInvalid ? "true" : "false");
this.range.setAttribute("[ SPAȚIU 2 ]", this.errorId);
this.errorMsg.setAttribute("role", "[ SPAȚIU 3 ]");
```

Opțiuni:
- SPAȚIU 1: `aria-valuetext` / `aria-label` / `title`
- SPAȚIU 2: `aria-describedby` / `aria-controls` / `aria-owns`
- SPAȚIU 3: `alert` / `presentation` / `tooltip`

## Întrebarea 9
*Tip: Da/Nu pentru 3 afirmații*

1. Configurația Release a `.cdsproj` produce bundle-ul PCF optimizat pentru producție.
2. Tipul pachetului (unmanaged/managed/ambele) se controlează cu proprietatea `SolutionPackageType`.
3. Ștergerea soluției unmanaged `PowerAppsTools_rcm` șterge automat controlul din environment.

## Întrebarea 10
*Tip: alegere unică*

Vrei ca textele controlului (etichete, mesaje) să apară în română pentru utilizatorii care au limba română setată. Ce faci?

- A. Detectezi limba cu `navigator.language` și folosești un dicționar în `index.ts`.
- B. Adaugi `strings/CandidateScoreControl.1048.resx`, îl declari în `<resources>` cu `<resx>` și folosești `context.resources.getString`.
- C. Adaugi atributul `lang="ro"` în elementul `control` din manifest.
- D. Traduci manual controlul prin *Export translations* din soluție.

## Întrebarea 11
*Tip: alegere unică*

Controlul încarcă media scorurilor prin `context.webAPI` și apelul durează ~1 s. Ce implementare este cea mai potrivită?

- A. Apelul în fiecare `updateView`, pentru date mereu proaspete.
- B. Apelul o singură dată (în `init`), cu stare loading afișată într-o zonă `aria-live`, și stare error care nu blochează editarea valorii.
- C. Apel sincron (XMLHttpRequest sincron) în `init` ca valoarea să fie disponibilă la prima randare.
- D. Apelul în `getOutputs` pentru a returna și media.

## Întrebarea 12
*Tip: completare comandă (hotspot)*

```
pac solution init --publisher-name [ SPAȚIU 1 ] --publisher-prefix [ SPAȚIU 2 ]
pac solution [ SPAȚIU 3 ] --path ..\CandidateScoreControl
```

Opțiuni:
- SPAȚIU 1: `recruitmentlab` / `Recruitment Lab` / `rcm`
- SPAȚIU 2: `rcm` / `rcm_` / `recruitmentlab`
- SPAȚIU 3: `add-reference` / `add-solution-component` / `add-control`

## Întrebarea 13
*Tip: alegere unică*

Pe formularul *Candidate*, după ce selectezi coloana `rcm_score` în modern form designer, componenta *Candidate score* nu apare în lista de componente disponibile pentru coloană, deși apare în environment. Cauza cea mai probabilă?

- A. Proprietatea bound are `of-type="SingleLine.Text"`, incompatibil cu coloana whole number.
- B. Controlul nu are `uses-feature WebAPI`.
- C. Lipsește fișierul resx 1033.
- D. Formularul nu are activat *Async onload handler*.

## Întrebarea 14
*Tip: alegere multiplă — Alege DOUĂ.*

Importul `RecruitmentPcfSolution.zip` în `RCM-DEV` eșuează cu o eroare legată de publisher. Ce verifici?

- A. `UniqueName` al publisher-ului din `Solution.xml` este `recruitmentlab`.
- B. `CustomizationPrefix` din `Solution.xml` este `rcm`.
- C. Ai rulat `npm start watch` înainte de build.
- D. Environment-ul are setarea canvas apps cu code components activă.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** Platforma folosește versiunea din manifest pentru a decide dacă încarcă un bundle nou.
- A: publicarea nu schimbă versiunea componentei.
- C: managed în același environment nu rezolvă și e anti-pattern în DEV.
- D: nu există o astfel de opțiune relevantă.
</details>

<details><summary>Întrebarea 2</summary>

**Ordine: 3 → 2 → 1 → 4.** Inițializezi proiectul de soluție, adaugi referința, construiești, imporți.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: B.** `pac pcf push` folosește soluția temporară `PowerAppsTools_<prefix>` (dacă nu specifici o soluție țintă în versiunile care permit asta).
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: Nu.** `pac pcf push` este pentru dezvoltare; creează componente unmanaged în soluția temporară, nu un proces ALM repetabil.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: Da.** Build reproductibil, pachet managed, import în environment-ul țintă — calea ALM recomandată.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.** Pas manual, soluție unmanaged în TEST și soluția temporară a uneltelor — nu respectă ALM.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: A și B.**
- C: canvas apps acceptă și controale standard.
- D: setarea există în model-driven apps, nu are legătură.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns:** `aria-valuetext`, `aria-describedby`, `alert`.
- `aria-label` ar înlocui eticheta, nu valoarea; `title` nu e fiabil pentru screen readers.
- `aria-controls`/`aria-owns` au alte semantici.
- `presentation` elimină semantica; `tooltip` nu anunță imediat eroarea.
</details>

<details><summary>Întrebarea 9</summary>

1. **Da.**
2. **Da.**
3. **Nu.** Componentele unmanaged rămân în environment după ștergerea soluției unmanaged.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.** Mecanismul standard de localizare PCF este resx per LCID.
- A: ocolește setarea de limbă a utilizatorului din platformă.
- C: atributul nu există.
- D: *Export translations* privește etichetele componentelor de soluție (tabele, coloane, formulare), nu string-urile din cod.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.**
- A: `updateView` este apelat des → request-uri inutile.
- C: XHR sincron blochează UI-ul și este depreciat.
- D: `getOutputs` trebuie să fie sincron și rapid.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns:** `recruitmentlab`, `rcm`, `add-reference`.
- `--publisher-name` este numele unic (fără spații); prefixul nu include `_`.
- `add-solution-component` adaugă componente existente din environment într-o soluție; nu referențiază un proiect PCF local.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A.** Disponibilitatea pe o coloană depinde de compatibilitatea tipului proprietății bound.
- B, C, D: nu influențează lista de componente compatibile.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: A și B.** Publisher-ul din soluție trebuie să corespundă celui existent (nume unic și prefix).
- C: harness-ul nu influențează pachetul.
- D: setarea privește canvas apps.
</details>
