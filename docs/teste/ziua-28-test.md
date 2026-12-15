# Test Ziua 28 — PCF, code apps, flows și agenți

> 15 întrebări · timp recomandat 30 min · prag de trecere 80% (țintă 85%) · Plan: [ziua-28-recap-pcf-codeapps-agenti.md](../plan-zilnic/ziua-28-recap-pcf-codeapps-agenti.md)

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Un control PCF afișează corect valoarea `rcm_score`, dar când utilizatorul o modifică din control și salvează formularul, valoarea din Dataverse nu se schimbă. `getOutputs()` returnează corect `{ value: this._value }`. Care este cauza cea mai probabilă?

- A. Proprietatea are `usage="bound"` în manifest
- B. Controlul nu apelează callback-ul `notifyOutputChanged` primit în `init`
- C. `destroy()` nu este implementat
- D. Controlul nu folosește React

---

## Întrebarea 2
*Tip: ordonare pași*

Împachetezi un control PCF într-o soluție pentru deployment prin pipeline. Pune pașii în ordine.

1. `pac solution add-reference --path ..\ScoreStepper`
2. `pac pcf init --namespace RecruitmentCrm --name ScoreStepper --template field`
3. `dotnet build` în folderul proiectului de soluție
4. `pac solution init --publisher-name recruitmentlab --publisher-prefix rcm`
5. `npm run build` pentru a valida controlul

---

## Întrebarea 3
*Tip: alegere unică (scenariu)*

Ai făcut o modificare în `index.ts` al unui control PCF deja instalat, ai reconstruit soluția și ai importat-o. Formularul afișează în continuare comportamentul vechi, chiar după golirea cache-ului browserului. Ce ai omis cel mai probabil?

- A. Să incrementezi atributul `version` al controlului în `ControlManifest.Input.xml`
- B. Să rulezi `npm start watch`
- C. Să adaugi `feature-usage` `WebAPI`
- D. Să schimbi `control-type` în `virtual`

---

## Întrebarea 4
*Tip: completare (hotspot)*

Completează manifestul pentru o proprietate legată de o coloană Whole number și un parametru de configurare text.

```xml
<property name="value" of-type="[1]" usage="[2]" required="true" />
<property name="label" of-type="SingleLine.Text" usage="[3]" required="false" />
```

Opțiuni [1]: `Whole.None` · `Decimal` · `Lookup.Simple`
Opțiuni [2] / [3]: `bound` · `input` · `output`

---

## Întrebarea 5
*Tip: Da/Nu pentru 3 afirmații*

Despre Power Apps code apps:

1. Code apps accesează Dataverse prin conectori Power Platform folosind identitatea utilizatorului autentificat, fără a stoca secrete în aplicație.
2. Valorile din fișierul `.env` al proiectului Vite sunt protejate după build și nu pot fi citite de utilizatori.
3. Utilizatorii finali ai unei code app care folosește Dataverse au nevoie de licență Power Apps Premium (sau echivalent).

---

## Întrebarea 6
*Tip: alegere unică (scenariu)*

Echipa vrea o aplicație React completă (rutare, librării npm, design system propriu) pentru recrutori, dar cu guvernanța Power Platform: DLP, partajare, Conditional Access, acces la Dataverse fără backend propriu. Ce alegi?

- A. O aplicație React găzduită în Azure Static Web Apps cu MSAL
- B. Un control PCF dataset pe o pagină de formular
- C. O Power Apps code app
- D. Un web resource HTML în model-driven app

---

## Întrebarea 7
*Tip: alegere multiplă — Alege DOUĂ*

Un cloud flow declanșat la modificarea `rcm_candidate` rulează de mii de ori pe zi, deși logica trebuie executată doar când `rcm_status` devine Approved. Ce DOUĂ configurări reduc rulările inutile?

- A. *Select columns* = `rcm_status` în trigger
- B. O condiție (Condition) imediat după trigger
- C. *Filter rows* (sau trigger condition) care verifică valoarea Approved
- D. Mărirea concurenței trigger-ului
- E. Mutarea flow-ului într-o altă soluție

---

## Întrebarea 8
*Tip: serie "Soluția îndeplinește obiectivul?"*

Vrei ca orice eroare dintr-un grup de acțiuni ale unui flow să fie înregistrată într-un tabel de log, iar flow-ul să se încheie cu status Failed.

Soluție: pui acțiunile într-un scope *Try*, adaugi un scope *Catch* configurat cu *run after* = *has failed* și *has timed out*, scrii logul în *Catch*, apoi adaugi o acțiune *Terminate* cu status *Failed*.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 9
*Tip: serie "Soluția îndeplinește obiectivul?"*

Același obiectiv ca la întrebarea 8.

Soluție: configurezi retry policy = *None* pe fiecare acțiune și adaugi o acțiune de log după scope, cu *run after* = *is successful*.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 10
*Tip: alegere unică (scenariu)*

Un child flow funcționează când e rulat manual, dar parent flow-ul nu îl poate apela din soluție. Child flow-ul folosește o conexiune configurată ca *provided by run-only user*. Ce corectezi?

- A. Muți child flow-ul în afara soluției
- B. Configurezi child flow-ul să folosească conexiunea din connection reference (nu run-only user) și te asiguri că are acțiunea *Respond to a PowerApp or flow*
- C. Transformi child flow-ul într-un flow programat
- D. Ștergi trigger-ul *Manually trigger a flow*

---

## Întrebarea 11
*Tip: alegere unică (scenariu)*

Un agent Copilot Studio publicat în Teams folosește un tool Dataverse *List rows* configurat cu conexiunea autorului (System Administrator). Recrutorii văd candidați la care nu au acces în aplicația model-driven. Ce schimbi?

- A. Adaugi instrucțiunea "Nu afișa candidați la care userul nu are acces" în system prompt
- B. Configurezi autentificarea *Authenticate with Microsoft* și tool-ul să folosească credențialele utilizatorului final
- C. Treci agentul pe classic orchestration
- D. Ștergi knowledge source-ul SharePoint

---

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ*

Mutați agentul Copilot Studio din `RCM-DEV` în `RCM-TEST` prin soluție managed. Ce DOUĂ acțiuni sunt necesare pentru ca agentul să funcționeze în TEST?

- A. Maparea connection references la conexiuni din TEST și setarea environment variables
- B. Republicarea (publish) agentului în environment-ul țintă
- C. Recrearea manuală a tuturor topic-urilor
- D. Convertirea soluției în unmanaged
- E. Dezactivarea generative orchestration

---

## Întrebarea 13
*Tip: alegere unică (scenariu)*

Un agent trebuie să aprobe aplicații apelând `rcm_ApproveApplication`. Cerința de conformitate: nicio aprobare nu se execută fără acordul explicit al utilizatorului în conversație. Ce abordare respectă cerința cu efort minim?

- A. Tool care apelează Custom API-ul, cu confirmarea utilizatorului activată înainte de execuție
- B. Un cloud flow programat care aprobă toate aplicațiile Pending
- C. Knowledge source cu documentul de politici de aprobare
- D. Un PCF care afișează un buton de aprobare în Teams

---

## Întrebarea 14
*Tip: completare (expresie)*

Completezi trigger condition-ul unui flow astfel încât să ruleze doar când `rcm_status` are valoarea 105000003.

```
@equals(triggerOutputs()?['[1]']?['rcm_status'], [2])
```

Opțiuni [1]: `body` · `headers` · `outputs`
Opțiuni [2]: `105000003` · `'Approved'` · `triggerBody()`

---

## Întrebarea 15
*Tip: alegere unică (scenariu)*

O organizație are nevoie de un agent cu orchestrare custom în cod, evaluări sistematice ale răspunsurilor, alegerea modelului și integrare cu servicii Azure private. Agentul trebuie să poată fi apelat și de un agent Copilot Studio existent. Ce platformă alegi pentru agentul nou?

- A. Copilot Studio cu classic topics
- B. Microsoft Foundry (Agent Service), expus ca tool/agent conectat către Copilot Studio
- C. Un cloud flow cu acțiuni AI Builder
- D. Un web resource JavaScript

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**
Fără `notifyOutputChanged()`, framework-ul nu apelează `getOutputs()` și formularul nu primește valoarea.
- A: `bound` este corect pentru o proprietate legată de coloană.
- C: `destroy` face doar cleanup.
- D: React e opțional.
</details>

<details><summary>Întrebarea 2</summary>

**Ordine: 2 → 5 → 4 → 1 → 3.**
Inițializezi și validezi controlul, creezi proiectul de soluție (`.cdsproj`) într-un folder separat, adaugi referința, apoi `dotnet build` produce zip-ul soluției.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: A.**
Platforma folosește versiunea controlului pentru a decide dacă actualizează resursele. Fără incrementare, poate păstra bundle-ul vechi.
- B: e doar harness-ul local.
- C și D: nu au legătură cu actualizarea.
</details>

<details><summary>Întrebarea 4</summary>

**[1] `Whole.None` · [2] `bound` · [3] `input`.**
`Decimal` și `Lookup.Simple` sunt alte tipuri. `output` se folosește pentru proprietăți doar de ieșire, iar un parametru de configurare e `input`.
</details>

<details><summary>Întrebarea 5</summary>

1. **Da.**
2. **Nu**: tot ce e inclus în bundle-ul client e public.
3. **Da**: e o aplicație premium. Verifică în documentația de licențiere curentă.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: C.**
Code apps oferă dezvoltare code-first cu guvernanța Power Platform și conectori.
- A: ar necesita gestionare proprie a autentificării și nu e guvernată de DLP.
- B: PCF e un control, nu o aplicație completă.
- D: web resource-ul e legacy și limitat la model-driven.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: A, C.**
*Select columns* declanșează flow-ul doar la modificarea `rcm_status`. *Filter rows* / trigger condition evaluează valoarea înainte de a crea run-ul.
- B: Condition după trigger tot creează un run (și consumă).
- D: concurența nu reduce numărul de rulări.
- E: soluția nu influențează declanșarea.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: A (Da).**
Este pattern-ul standard Try/Catch. Fără *Terminate Failed*, flow-ul ar apărea Succeeded, pentru că eroarea a fost "tratată".
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: B (Nu).**
*run after = is successful* nu rulează la eșec, iar dezactivarea retry-ului doar crește numărul de eșecuri.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**
Child flow-urile nu pot folosi conexiuni furnizate de run-only user. Trebuie să returneze un răspuns (*Respond to a PowerApp or flow*) și să fie în soluție.
- A: de fapt trebuie să fie în soluție.
- C și D: elimină mecanismul de apelare.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.**
Cu credențialele utilizatorului final, Dataverse aplică rolurile și column security.
- A: un prompt nu e control de securitate.
- C: modul de orchestrare nu schimbă identitatea.
- D: nu are legătură.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A, B.**
Conexiunile și env vars sunt specifice mediului, iar agentul trebuie publicat în țintă.
- C: topic-urile vin în soluție.
- D: în TEST se lucrează cu managed.
- E: nu are legătură.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A.**
Confirmarea explicită înainte de execuția tool-ului îndeplinește cerința.
- B: aprobă automat, fără acord.
- C: knowledge-ul nu execută acțiuni.
- D: PCF nu rulează în conversația din Teams.
</details>

<details><summary>Întrebarea 14</summary>

**[1] `body` · [2] `105000003`.**
Datele rândului sunt în `body`, iar choice-ul se compară după valoarea numerică, nu după etichetă.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: B.**
Foundry oferă control pro-code: modele, evaluări, rețea Azure. Agentul poate fi conectat la Copilot Studio (connected agent / tool — verifică opțiunile curente).
- A: classic topics nu oferă orchestrare custom.
- C și D: nu sunt platforme de agenți.
</details>
