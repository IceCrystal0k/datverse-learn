# Test Ziua 11 — Model-driven Client API

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-11-client-api.md](../plan-zilnic/ziua-11-client-api.md)

**Instrucțiuni:** răspunde fără să deschizi documentația. Unele întrebări au mai multe răspunsuri corecte (este specificat). La întrebările din seria „Soluția îndeplinește obiectivul?” evaluează fiecare soluție independent. Notează întrebările greșite în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Pe formularul *Candidate* ai înregistrat funcția `RcmCandidate.onLoad` la evenimentul OnLoad. La deschiderea formularului apare eroarea `Cannot read properties of undefined (reading 'getFormContext')`. Codul funcției începe cu `const fc = executionContext.getFormContext();`.

Ce ar trebui să faci?

- A. Înlocuiești `executionContext.getFormContext()` cu `Xrm.Page`.
- B. Activezi opțiunea **Pass execution context as first parameter** pentru handler.
- C. Adaugi librăria la *Dependent libraries* ale coloanei `rcm_status`.
- D. Activezi **Async onload handler** în setările aplicației.

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ. Fiecare răspuns corect reprezintă parte din soluție.*

Trebuie ca, atunci când statusul candidatului devine *Interview*, coloana `rcm_score` să devină vizibilă și obligatorie. Ce metode folosești?

- A. `formContext.getControl("rcm_score").setVisible(true)`
- B. `formContext.getAttribute("rcm_score").setVisible(true)`
- C. `formContext.getAttribute("rcm_score").setRequiredLevel("required")`
- D. `formContext.getControl("rcm_score").setRequiredLevel("required")`
- E. `formContext.getAttribute("rcm_score").setDisabled(false)`

## Întrebarea 3
*Tip: serie — Soluția îndeplinește obiectivul? (3a)*

Obiectiv: în handler-ul OnSave al formularului *Candidate*, salvarea trebuie anulată dacă un candidat *Approved* nu are email.

Soluție: în handler apelezi `executionContext.getEventArgs().preventDefault()` când condiția este îndeplinită.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 4
*Tip: serie — Soluția îndeplinește obiectivul? (3b)*

Același obiectiv ca la întrebarea 3.

Soluție: în handler returnezi `false` din funcție când condiția este îndeplinită.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (3c)*

Același obiectiv ca la întrebarea 3.

Soluție: în handler-ul OnSave apelezi `formContext.ui.setFormNotification("Email obligatoriu", "ERROR", "email_req")` când condiția este îndeplinită, fără alte apeluri.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 6
*Tip: completare cod (hotspot)*

Completează codul pentru a afișa un avertisment la nivel de formular și a-l elimina ulterior.

```ts
export function onScoreChange(ctx: Xrm.Events.EventContext) {
  const fc = ctx.[ SPAȚIU 1 ]();
  const score = fc.getAttribute("rcm_score").getValue();
  if (score !== null && score < 40) {
    fc.ui.[ SPAȚIU 2 ]("Scor scăzut", [ SPAȚIU 3 ], "rcm_low");
  } else {
    fc.ui.clearFormNotification([ SPAȚIU 4 ]);
  }
}
```

Opțiuni:
- SPAȚIU 1: `getEventSource` / `getFormContext` / `getContext`
- SPAȚIU 2: `setFormNotification` / `setNotification` / `addGlobalNotification`
- SPAȚIU 3: `"WARNING"` / `2` / `"RECOMMENDATION"`
- SPAȚIU 4: `"Scor scăzut"` / `"rcm_low"` / nimic (fără argument)

## Întrebarea 7
*Tip: alegere unică*

În OnLoad, codul setează `formContext.getAttribute("rcm_status").setValue(105000000)`. Handler-ul OnChange înregistrat pe `rcm_status` nu rulează. Ce ar trebui să faci pentru ca logica OnChange să ruleze?

- A. Apelezi `formContext.data.refresh(false)` după `setValue`.
- B. Apelezi `formContext.getAttribute("rcm_status").fireOnChange()` după `setValue`.
- C. Setezi `setSubmitMode("always")` pe atribut.
- D. Înlocuiești `setValue` cu `formContext.getControl("rcm_status").setValue(...)`.

## Întrebarea 8
*Tip: Da/Nu pentru 3 afirmații*

Pentru fiecare afirmație, alege Da dacă este adevărată, altfel Nu.

1. `Xrm.Utility.getGlobalContext().getClientUrl()` este înlocuitorul recomandat pentru `Xrm.Page.context.getServerUrl()`.
2. Un HTML web resource de pe formular poate folosi în mod suportat `parent.Xrm.Page` pentru a citi valori din formular.
3. Accesarea elementelor formularului prin `document.querySelector` este suportată dacă folosești selectori stabili (`data-id`).

## Întrebarea 9
*Tip: alegere unică*

Ai un handler OnSave care returnează un `Promise` și apelează `Xrm.WebApi.retrieveMultipleRecords` pentru a verifica duplicatele. Salvarea are loc întotdeauna înainte ca verificarea să se termine. Ce ar trebui să faci?

- A. Folosești `await` în handler; platforma așteaptă implicit orice funcție `async`.
- B. Activezi **Async save handler** în setările aplicației model-driven.
- C. Activezi feature-ul în Power Platform admin center → Settings → Features → *Async handlers*.
- D. Înregistrezi handler-ul pe evenimentul PostSave.

## Întrebarea 10
*Tip: alegere unică*

Continuare a întrebării 9: după activarea setării corecte, ce limită de timp aplică platforma pentru Promise-ul returnat?

- A. 2 secunde
- B. 10 secunde
- C. 30 secunde
- D. 2 minute (ca la pluginurile sincrone)

## Întrebarea 11
*Tip: ordonare pași*

Trebuie să livrezi un script TypeScript nou pe formularul *Candidate*. Pune pașii în ordinea corectă:

1. Adaugi librăria în *Form libraries* și înregistrezi `RcmCandidate.onLoad` cu execution context.
2. Rulezi `npm run build` (tsc + esbuild IIFE cu `--global-name=RcmCandidate`).
3. Publici personalizările.
4. Creezi/actualizezi web resource-ul `rcm_/js/candidate.form.js` în soluția `RecruitmentCRM`.
5. Testezi în aplicație cu hard refresh.

## Întrebarea 12
*Tip: alegere unică*

Un script apelează `formContext.getAttribute("rcm_externalid")` și primește `null`, deși coloana există în tabelă și are valoare. Care este cauza cea mai probabilă?

- A. Coloana este alternate key și nu poate fi citită din Client API.
- B. Coloana nu este adăugată pe formular.
- C. Utilizatorul nu are rolul *System Administrator*.
- D. Trebuie folosit `formContext.data.entity.attributes.get("rcm_externalid")`, care citește direct din Dataverse.

## Întrebarea 13
*Tip: alegere multiplă — Alege DOUĂ.*

Vrei să depanezi rapid modificări în `candidate.form.js` fără să încarci și să publici web resource-ul la fiecare iterație. Ce abordări sunt potrivite?

- A. Fiddler AutoResponder care răspunde la URL-ul web resource-ului cu fișierul local.
- B. Browser DevTools *Local Overrides* pentru fișierul web resource.
- C. Editarea fișierului direct în tabela `webresource` prin Web API, fără publicare.
- D. Rularea `pac pcf push` pentru fișierul JS.

## Întrebarea 14
*Tip: alegere unică*

Pe formular, `rcm_score` apare atât în header, cât și în tab-ul *Evaluation*. Codul `formContext.getControl("rcm_score").setVisible(false)` ascunde doar controlul din tab. Cum ascunzi ambele controale cu un cod robust?

- A. `formContext.getAttribute("rcm_score").setVisible(false)`
- B. `formContext.getAttribute("rcm_score").controls.forEach(c => c.setVisible(false))`
- C. `formContext.ui.controls.get("rcm_score").setVisible(false)` de două ori
- D. `formContext.getControl("rcm_score*").setVisible(false)`

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** Fără bifa *Pass execution context as first parameter*, primul argument este `undefined`.
- A: `Xrm.Page` este depreciat; examenul cere evitarea lui.
- C: dependent libraries nu au legătură cu parametrul contextului.
- D: async onload afectează doar așteptarea Promise-urilor, nu parametrii.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A și C.** Vizibilitatea este pe **control**, obligativitatea pe **attribute**.
- B: atributele nu au `setVisible`.
- D: controalele nu au `setRequiredLevel`.
- E: `setDisabled` este pe control și nu face coloana obligatorie.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: Da.** `getEventArgs().preventDefault()` în OnSave este mecanismul suportat de anulare a salvării (cu condiția ca handler-ul să primească execution context).
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: Nu.** Valoarea returnată de handler este ignorată (`return false` era un pattern din versiuni vechi / formulare HTML). Trebuie `preventDefault()`.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: Nu.** O notificare la nivel de formular (`ui.setFormNotification`), chiar cu nivel `"ERROR"`, este doar informativă și **nu** blochează salvarea. Ar fi trebuit `preventDefault()` (sau o notificare pe control cu `control.setNotification`, care blochează salvarea cât timp e afișată).
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns:** SPAȚIU 1 = `getFormContext`; SPAȚIU 2 = `setFormNotification`; SPAȚIU 3 = `"WARNING"`; SPAȚIU 4 = `"rcm_low"`.
- `getEventSource` întoarce obiectul care a declanșat evenimentul (atributul), nu formularul.
- `setNotification` există pe control, nu pe `ui`; `addGlobalNotification` este pe `Xrm.App`.
- Nivelurile form notification sunt string-uri `"ERROR"`, `"WARNING"`, `"INFO"`; `"RECOMMENDATION"` apare la `control.addNotification`.
- `clearFormNotification` primește `uniqueId`; fără argument nu elimină notificarea.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B.** `setValue` din cod nu declanșează OnChange; `fireOnChange()` îl declanșează explicit.
- A: `refresh` reîncarcă datele, nu declanșează OnChange.
- C: submit mode controlează trimiterea la salvare.
- D: controlul nu are `setValue`.
</details>

<details><summary>Întrebarea 8</summary>

1. **Da.** `getServerUrl` este depreciat; folosește `getClientUrl()`.
2. **Nu.** `parent.Xrm` este depreciat; pasează formContext explicit (ex. `getContentWindow()` și o funcție de inițializare).
3. **Nu.** Orice manipulare DOM a formularului este nesuportată, indiferent de selectori.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: B.** Așteptarea Promise-urilor în OnSave/OnLoad se activează per aplicație (App designer → Settings → Features → *Async save handler*).
- A: fără setare, platforma nu așteaptă Promise-ul.
- C: nu este o setare la nivel de environment în admin center.
- D: PostSave rulează după salvare — prea târziu pentru a o împiedica.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B — 10 secunde.** După timeout, platforma continuă. 2 minute este limita pluginurilor sincrone, nu a scripturilor client.
</details>

<details><summary>Întrebarea 11</summary>

**Ordine: 2 → 4 → 1 → 3 → 5.** Compilezi, încarci web resource-ul, îl atașezi formularului și înregistrezi handler-ul, publici, apoi testezi. (Pașii 4 și 1 pot fi intercalați în practică, dar publicarea vine după ambele.)
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.** Client API expune doar coloanele prezente pe formular (pot fi ascunse).
- A: alternate key nu afectează Client API.
- C: lipsa privilegiilor ar împiedica deschiderea înregistrării sau ar afecta field security, nu ar face atributul `null` pentru orice coloană.
- D: `attributes.get` este echivalentul lui `getAttribute`, nu citește din server.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A și B.** Ambele servesc fișierul local în locul celui de pe server, doar în browserul tău.
- C: formularul folosește versiunea publicată; în plus nu e un flux de depanare.
- D: `pac pcf push` este pentru componente PCF, nu pentru web resources JS.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.** `attribute.controls` conține toate controalele legate de atribut (inclusiv `header_rcm_score`).
- A: atributul nu are `setVisible`.
- C: `get("rcm_score")` întoarce același control de fiecare dată.
- D: wildcard-urile nu sunt suportate.
</details>
