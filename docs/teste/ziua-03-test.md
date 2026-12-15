# Test Ziua 03 — Model-driven apps și Power Fx

> 13 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-03-model-driven-apps.md](../plan-zilnic/ziua-03-model-driven-apps.md)

**Instrucțiuni:** răspunde fără notițe. La întrebările cu mai multe răspunsuri, numărul cerut este precizat. Fiecare întrebare dintr-o serie „Soluția îndeplinește obiectivul?” se evaluează independent.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer la Contoso. Pe tabela `rcm_jobopening`, coloana `rcm_salarymax` nu trebuie să poată fi modificată când `rcm_status` = Closed. Modificările vin din formulare, din importuri Excel și dintr-o integrare care folosește Web API. Vrei o soluție care să rezolve **toate sursele**.

Ce ar trebui să faci?

- A. Creezi o business rule cu scope *All Forms* care blochează (Lock) coloana când statusul este Closed.
- B. Creezi o business rule cu scope *Entity* care blochează (Lock) coloana când statusul este Closed.
- C. Implementezi validarea pe server (de exemplu un plugin PreOperation sau PreValidation pe Update) care aruncă eroare dacă se modifică salariul unui post închis.
- D. Ascunzi coloana din formular pentru posturile închise.

## Întrebarea 2
*Tip: alegere unică*

Utilizatorii se plâng că butonul **+ New → Application** din bara de navigare deschide formularul complet, deși ai creat un formular *Quick create* pentru `rcm_application` și l-ai publicat.

Care este cea mai probabilă cauză?

- A. Formularele quick create funcționează doar pentru tabele organization-owned.
- B. Pe tabela `rcm_application` nu este activată opțiunea *Allow quick create*.
- C. Quick create funcționează doar din subgrid-uri, niciodată din bara de navigare.
- D. Trebuie creată o business rule cu scope Entity pentru formularul quick create.

## Întrebarea 3
*Tip: Soluția îndeplinește obiectivul? (seria 3–5, același scenariu)*

**Scenariu:** Pe formularul *Application*, recruiterii trebuie să vadă emailul, telefonul și scorul candidatului selectat, fără să deschidă candidatul și fără să poată modifica aceste valori de pe formularul aplicației. Nu se dorește duplicarea datelor.

**Soluție propusă:** Adaugi pe formularul Application un control *Quick view* legat de lookup-ul `rcm_candidateid`, care afișează un quick view form al Candidate cu cele trei coloane.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 4
*Tip: Soluția îndeplinește obiectivul? (seria 3–5)*

**Soluție propusă:** Adaugi pe `rcm_application` trei coloane noi (email, telefon, scor) și o business rule care le copiază din candidat la salvare.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 5
*Tip: Soluția îndeplinește obiectivul? (seria 3–5)*

**Soluție propusă:** Adaugi pe formularul Application un subgrid al tabelei Candidate, filtrat pe candidatul curent, cu cele trei coloane.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: completare (hotspot)*

Creezi o comandă modernă pe **Main grid** pentru Candidates, care mută toți candidații selectați în Screening și care este vizibilă doar dacă există cel puțin o selecție. Completează formulele.

```powerfx
// OnSelect
[ 1 ](
    Self.Selected.[ 2 ],
    Patch(Candidates, ThisRecord, { Status: 'Status (Candidates)'.Screening })
);

// Visible
[ 3 ](Self.Selected.AllItems) > 0
```

Opțiuni:
- [1]: `ForAll` · `Filter` · `With` · `Concurrent`
- [2]: `Item` · `AllItems` · `Records` · `Rows`
- [3]: `CountRows` · `Len` · `IsEmpty` · `Count`

## Întrebarea 7
*Tip: alegere unică*

Ai creat o comandă Power Fx în aplicația *Recruitment CRM* din `RCM-DEV`. După exportul soluției și importul în `RCM-TEST`, aplicația și butonul apar, dar click-ul pe buton nu face nimic sau dă eroare.

Ce componentă lipsește cel mai probabil din soluție?

- A. Business rule-ul asociat tabelei
- B. Component library-ul în care sunt stocate formulele comenzilor
- C. Quick Find view-ul tabelei
- D. Dashboard-ul aplicației

## Întrebarea 8
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. Dacă asignezi un main form doar rolului *RCM Sales Manager*, recruiterii nu mai pot citi coloanele de pe acel formular prin Advanced Find sau Web API. | ○ | ○ |
| S2. Personal views sunt date ale utilizatorului și nu se transportă ca parte a unei soluții. | ○ | ○ |
| S3. Coloanele în care caută bara de căutare a unei vederi sunt definite prin *Find columns* din Quick Find view. | ○ | ○ |

## Întrebarea 9
*Tip: alegere multiplă — Alege DOUĂ.*

O business rule cu scope **Entity** pe `rcm_candidate` conține mai multe acțiuni. Care DOUĂ acțiuni se aplică și când înregistrarea este actualizată prin Web API (fără formular)? Fiecare răspuns corect este o soluție completă.

- A. Show error message
- B. Set column value
- C. Show/Hide column
- D. Lock/Unlock column
- E. Set business required

## Întrebarea 10
*Tip: ordonare*

Trebuie să adaugi în aplicație o tabelă nouă, *Approval Request*, vizibilă în meniul din stânga sub grupul *Procese*, cu o vedere implicită dedicată. Aranjează pașii în ordine.

1. Publici aplicația și o testezi cu *Play*.
2. Creezi vederea publică *Open Approval Requests* pe tabela `rcm_approvalrequest`.
3. Adaugi tabela ca pagină în app designer și o plasezi în Navigation, în grupul *Procese*.
4. În app designer, în setările tabelei, selectezi vederile incluse și setezi vederea implicită.

## Întrebarea 11
*Tip: alegere unică*

Pe main form-ul Candidate vrei un subgrid cu competențele candidatului (relația N:N `rcm_candidate_skill`), în care utilizatorii să poată adăuga competențe existente. Ce configurezi?

- A. Un subgrid cu tabela *Skills*, *Show related records* activat, folosind relația `rcm_candidate_skill`.
- B. Un quick view form al tabelei Skill.
- C. O coloană lookup către Skill pe Candidate.
- D. Un subgrid al tabelei *Skills* cu *Show related records* dezactivat și o vedere filtrată după nume.

## Întrebarea 12
*Tip: completare (hotspot)*

Completează tabelul cu locația corectă a comenzii moderne pentru fiecare cerință.

| Cerință | Locație |
|---|---|
| Buton pe formularul unui candidat deschis | [ 1 ] |
| Buton deasupra listei *Applications* din meniul principal | [ 2 ] |
| Buton deasupra subgrid-ului *Applications* de pe formularul candidatului | [ 3 ] |

Opțiuni pentru fiecare: `Main form` · `Main grid` · `Subgrid view` · `Associated view`

## Întrebarea 13
*Tip: alegere unică*

Un utilizator are două main forms disponibile pentru `rcm_candidate`: *Information* și *Recruiter Form*. Ambele sunt asignate rolurilor lui. Care este formularul afișat implicit?

- A. Formularul creat cel mai recent
- B. Primul formular din *form order* la care utilizatorul are acces (sau ultimul formular folosit, dacă aplicația reține alegerea)
- C. Întotdeauna formularul *Information*
- D. Un formular ales aleator la fiecare deschidere

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: C.**

Doar logica de pe server se aplică tuturor surselor: UI, import și Web API.

- A — o business rule cu scope All Forms rulează doar în formulare.
- B — acțiunea *Lock* este exclusiv de client, deci nu rulează pe server nici cu scope Entity. Cu scope Entity rulează pe server doar acțiunile set/clear/default value și error message. Nici un *Show error message* pe server n-ar acoperi cerința: business rules nu pot compara valoarea veche cu cea nouă, deci n-ar detecta „modificarea” salariului.
- D — ascunderea coloanei din formular nu este securitate.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: B.**

Fără *Allow quick create* activat pe tabelă, platforma deschide main form-ul.

- A — quick create funcționează pentru tabele cu orice ownership.
- C — quick create apare și din *+ New*, nu doar din subgrid-uri.
- D — business rules nu controlează ce formular se deschide.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: A (Da).**

Quick view form-ul afișează read-only datele înregistrării referite prin lookup, fără să le duplice.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B (Nu).**

Soluția duplică datele, ceea ce scenariul interzice explicit. În plus, business rules nu pot citi coloane din alte înregistrări (retrieve din candidat).
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B (Nu).**

Un subgrid afișează înregistrări **copil** dintr-o relație 1:N sau N:N, pornind de la înregistrarea curentă. Candidatul este **părintele** aplicației (N:1), deci nu se afișează prin subgrid în acest mod. Instrumentul potrivit este quick view-ul.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: [1] `ForAll`, [2] `AllItems`, [3] `CountRows`.**

- [1] `ForAll` iterează selecția. `Filter` doar filtrează, `With` creează un context, iar `Concurrent` rulează formule în paralel, nu iterează un tabel.
- [2] Pe grid, selecția multiplă este `Self.Selected.AllItems`. `Item` reprezintă o singură înregistrare, iar `Records` și `Rows` nu există.
- [3] `CountRows` numără înregistrările unui tabel. `Len` lucrează pe text. `IsEmpty` întoarce boolean, deci `> 0` n-ar avea sens. `Count` numără valori numerice dintr-o coloană.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B.**

Formulele Power Fx ale comenzilor moderne sunt stocate într-o component library care trebuie inclusă în soluție.

- A, C, D — nu afectează execuția comenzii.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: S1 Nu, S2 Da, S3 Da.**

- S1: asignarea formularelor pe roluri controlează doar ce formular vezi. Datele rămân accesibile pe alte căi. Pentru protecția datelor folosești column-level security.
- S2: personal views (`userquery`) sunt date, nu metadata de soluție.
- S3: *Find columns* din Quick Find view definesc coloanele în care se caută.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: A, B.**

Pe server rulează acțiunile de tip set/clear/default value și error message.

- C, D, E — Show/Hide, Lock/Unlock și Set business required sunt concepte de UI. Nu au sens fără formular.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: 2 → 3 → 4 → 1.**

Vederea trebuie să existe înainte s-o poți selecta. Adaugi tabela în aplicație și în navigare, configurezi vederile incluse și pe cea implicită, apoi publici și testezi. Pasul 3 se poate face și înaintea pasului 2, dar selectarea vederii (pasul 4) cere ca vederea să existe deja. Ordinea de mai sus este singura care funcționează fără întoarceri.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: A.**

Un subgrid cu *Show related records*, pe relația N:N, permite *Add existing*.

- B — quick view-ul este read-only și funcționează doar prin lookup.
- C — un lookup ar transforma relația în N:1, adică o singură competență per candidat.
- D — fără *Show related records*, subgrid-ul afișează toate competențele, nu doar pe cele asociate candidatului.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: [1] Main form, [2] Main grid, [3] Subgrid view.**

*Associated view* este lista deschisă din tab-ul *Related* al unei înregistrări, nu subgrid-ul încorporat în formular.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**

Platforma folosește *form order* filtrat după rolurile utilizatorului. Dacă utilizatorul schimbă formularul din selector, aplicația poate reține ultima alegere. Dacă nu are acces la niciun formular, se folosește formularul marcat ca *fallback*.

- A, C, D — nu descriu comportamentul platformei.
</details>
