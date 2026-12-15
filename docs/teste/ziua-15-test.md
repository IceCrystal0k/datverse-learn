# Test Ziua 15 — Power Apps code apps

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-15-code-apps.md](../plan-zilnic/ziua-15-code-apps.md)

**Instrucțiuni:** răspunde fără documentație. Respectă numărul de răspunsuri cerut. Evaluează independent soluțiile din serii. Code apps au evoluat rapid (preview → GA); întrebările testează principiile stabile. Notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Echipa de developeri are o aplicație React existentă și vrea s-o ofere utilizatorilor interni, cu date din Dataverse, guvernată prin politicile Power Platform (DLP, sharing) și fără a gestiona secrete sau token-uri în cod. Ce ar trebui să recomanzi?

- A. Un control PCF dataset adăugat într-o model-driven app.
- B. O Power Apps **code app**.
- C. O canvas app în care rescrii UI-ul cu Power Fx.
- D. O aplicație React găzduită în Azure Static Web Apps, cu un app registration și client secret pentru Dataverse.

## Întrebarea 2
*Tip: ordonare*

Ordonează pașii pentru a crea și publica code app-ul `recruitment-codeapp`:

1. `pac code add-data-source -a dataverse -t rcm_candidate`
2. Scaffold React + TypeScript cu Vite
3. `npm run build`
4. `pac code init --displayName "Recruitment Code App"`
5. `pac code push`
6. `npm run dev` și testare prin URL-ul Local Play

## Întrebarea 3
*Tip: alegere multiplă — Alege DOUĂ. Fiecare răspuns corect reprezintă parte din soluție.*

`pac code push` eșuează în `RCM-TEST`, iar după rezolvare utilizatorii de business nu pot rula aplicația. Ce două elemente trebuie asigurate?

- A. Activarea code apps în setările environment-ului (Power Platform admin center → Settings → Features).
- B. Licență **Power Apps Premium** (sau echivalentă) pentru utilizatorii finali.
- C. Setarea *Allow publishing of canvas apps with code components*.
- D. Activarea *Async onload handler* în aplicație.
- E. Un client secret în `power.config.json`.

## Întrebarea 4
*Tip: serie — Soluția îndeplinește obiectivul? (4a)*

Obiectiv: code app-ul trebuie să citească și să actualizeze `rcm_candidate` respectând rolurile Dataverse ale utilizatorului, fără secrete în cod.

Soluție: rulezi `pac code add-data-source -a dataverse -t rcm_candidate` și folosești serviciul TypeScript generat (`getAll`, `update`).

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (4b)*

Același obiectiv.

Soluție: creezi un app registration în Entra ID cu client secret, pui secretul într-un fișier `.env` inclus în build și apelezi Web API-ul Dataverse cu MSAL (client credentials).

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 6
*Tip: serie — Soluția îndeplinește obiectivul? (4c)*

Același obiectiv.

Soluție: apelezi `fetch("https://<org>.crm4.dynamics.com/api/data/v9.2/rcm_candidates")` din code app, bazându-te pe cookie-ul de sesiune al utilizatorului.

Îndeplinește soluția obiectivul (în mod suportat)? Da / Nu

## Întrebarea 7
*Tip: completare comandă (hotspot)*

```
pac code [ SPAȚIU 1 ] --displayName "Recruitment Code App"
pac code [ SPAȚIU 2 ] -a [ SPAȚIU 3 ] -t [ SPAȚIU 4 ]
pac code [ SPAȚIU 5 ]
```

Opțiuni:
- SPAȚIU 1: `init` / `create` / `new`
- SPAȚIU 2: `add-data-source` / `add-connection` / `add-reference`
- SPAȚIU 3: `dataverse` / `sql` / `webapi`
- SPAȚIU 4: `rcm_candidate` / `rcm_candidates` / `Candidate`
- SPAȚIU 5: `push` / `deploy` / `publish`

## Întrebarea 8
*Tip: alegere unică*

Rulezi `npm run dev` și deschizi `http://localhost:3000`. UI-ul apare, dar apelurile către Dataverse eșuează. Ce ar trebui să faci?

- A. Adaugi un token Bearer în header-ele serviciilor generate.
- B. Deschizi URL-ul **Local Play** afișat în consolă (`apps.powerapps.com/play/...`) în profilul de browser autentificat.
- C. Rulezi `pac code push` și testezi doar în environment.
- D. Dezactivezi CORS în browser.

## Întrebarea 9
*Tip: Da/Nu pentru 3 afirmații*

1. `power.config.json` conține ID-uri (environment, aplicație, data sources) și nu ar trebui să conțină secrete.
2. Politicile DLP ale Power Platform nu se aplică code apps, deoarece acestea sunt cod custom.
3. Fișierele din `src/generated` pot fi editate manual; modificările se păstrează la regenerarea data source-urilor.

## Întrebarea 10
*Tip: alegere unică*

Un maker trebuie să adauge un dialog de aprobare cu câteva câmpuri în aplicația model-driven *Recruitment CRM*, fără cod TypeScript. Ce alegi?

- A. Code app
- B. Custom page
- C. Control PCF virtual
- D. HTML web resource

## Întrebarea 11
*Tip: alegere unică*

Pe formularul *Candidate* trebuie înlocuit câmpul `rcm_score` cu un slider cu rating, reutilizabil pe alte formulare. Ce alegi?

- A. Code app
- B. Custom page
- C. Control PCF field
- D. Canvas app încorporată

## Întrebarea 12
*Tip: completare cod (hotspot)*

Completează apelul serviciului generat pentru a lista aplicațiile unui candidat.

```ts
const result = await Rcm_applicationsService.getAll({
  select: ["rcm_applicationid", "rcm_approvalstatus"],
  filter: `[ SPAȚIU 1 ] eq ${candidateId}`
});
```

Opțiuni:
- SPAȚIU 1: `_rcm_candidateid_value` / `rcm_candidateid` / `rcm_candidateid/id`

## Întrebarea 13
*Tip: alegere multiplă — Alege DOUĂ.*

Un utilizator `RCM Recruiter` apasă *Aprobă* în code app și primește o eroare de privilegii. Ce afirmații sunt corecte?

- A. Comportamentul este corect: apelurile rulează în contextul utilizatorului și respectă rolurile Dataverse.
- B. Soluția corectă este ajustarea rolului de securitate (dacă utilizatorul trebuie să poată aproba), nu ocolirea din cod.
- C. Trebuie adăugat un service principal cu drepturi de admin în code app.
- D. Eroarea apare deoarece code apps rulează întotdeauna ca owner-ul aplicației.

## Întrebarea 14
*Tip: alegere unică*

Trebuie ca aplicația să afișeze și profilul utilizatorului curent din Office 365. Care este abordarea potrivită pentru o code app?

- A. Adaugi connectorul Office 365 Users ca data source (`pac code add-data-source` cu API-ul connectorului și o conexiune) și folosești serviciul generat.
- B. Apelezi Microsoft Graph cu un client secret stocat în `vite.config.ts`.
- C. Citești profilul din `localStorage` al browserului.
- D. Ceri utilizatorului să introducă manual datele.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** Code apps permit cod React existent, cu găzduire, autentificare și guvernanță Power Platform, fără secrete.
- A: PCF este o componentă, nu o aplicație completă.
- C: rescrierea în Power Fx pierde codul existent.
- D: funcționează tehnic, dar cere gestionarea secretelor și nu beneficiază de guvernanța Power Platform (DLP, sharing).
</details>

<details><summary>Întrebarea 2</summary>

**Ordine: 2 → 4 → 1 → 6 → 3 → 5.**
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: A și B.**
- C: privește componente PCF în canvas apps.
- D: setare model-driven pentru scripturi.
- E: nu se folosesc secrete.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: Da.** Data source-ul Dataverse rulează în contextul utilizatorului, cu servicii tipizate, fără secrete.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: Nu.** Secretul ajunge în bundle-ul client (expus oricui), iar client credentials rulează ca aplicație, nu ca utilizator → rolurile utilizatorului nu se aplică.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.** Code app-ul rulează pe alt domeniu decât Dataverse; abordarea suportată este prin data sources/connectori ai client library-ului, nu apeluri HTTP directe la Web API.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns:** `init`, `add-data-source`, `dataverse`, `rcm_candidate` (logical name), `push`.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.** Contextul (autentificare, connectori) este furnizat de player-ul Power Apps prin URL-ul Local Play.
- A: nu gestionezi token-uri.
- C: încetinește ciclul de dezvoltare inutil.
- D: nu rezolvă lipsa contextului și e periculos.
</details>

<details><summary>Întrebarea 9</summary>

1. **Da.**
2. **Nu.** DLP se aplică pe connectorii folosiți de code apps.
3. **Nu.** Fișierele generate sunt suprascrise; pune logica proprie în fișiere separate (ex. `src/services`).
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.** Custom page = pagină canvas low-code integrată în model-driven app, deschisă și ca dialog (`navigateTo` cu `pageType: "custom"`).
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: C.** Un control reutilizabil legat de o coloană este cazul tipic pentru PCF field.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns:** `_rcm_candidateid_value` — convenția OData Dataverse pentru valoarea unui lookup.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A și B.**
- C: ar ocoli securitatea și ar introduce secrete.
- D: datele Dataverse sunt accesate în contextul utilizatorului care rulează aplicația.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: A.** Connectorii se adaugă ca data sources; conexiunea aparține utilizatorului și e gestionată de Power Platform.
- B: secret expus în client.
- C, D: nu sunt surse de încredere.
</details>
