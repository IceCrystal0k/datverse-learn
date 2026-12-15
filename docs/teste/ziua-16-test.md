# Test Ziua 16 — Power Automate avansat

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-16-power-automate.md](../plan-zilnic/ziua-16-power-automate.md)

**Instrucțiuni:** răspunde fără să deschizi documentația. Pentru întrebările „Alege DOUĂ/TREI” punctajul se acordă doar pentru combinația completă. La seriile „Soluția îndeplinește obiectivul?” fiecare întrebare se evaluează independent. Verifică răspunsurile la final și notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Contoso folosește tabela `rcm_application`. Un cloud flow trebuie să pornească **doar** când coloana `rcm_approvalstatus` este modificată și noua valoare este *Pending* (105000000). Modificările altor coloane nu trebuie să creeze run-uri. Ce configurezi pe trigger-ul *When a row is added, modified or deleted*?

A. Change type = Modified; Filter rows = `rcm_approvalstatus eq 105000000`; Select columns gol
B. Change type = Modified; Select columns = `rcm_approvalstatus`; Filter rows = `rcm_approvalstatus eq 105000000`
C. Change type = Added or Modified; trigger condition `@equals(triggerOutputs()?['body/rcm_approvalstatus'], 105000000)`; Select columns gol
D. Change type = Modified; Select columns = `rcm_approvalstatus`; o acțiune *Condition* ca primă acțiune

---

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ*

Ce beneficii obții creând un cloud flow **din interiorul** soluției `RecruitmentCRM`, față de *My flows*? Alege DOUĂ.

A. Flow-ul folosește connection references, care se leagă de conexiuni diferite în fiecare environment.
B. Flow-ul rulează sincron, în tranzacția Dataverse.
C. Flow-ul poate fi apelat ca child flow din alt flow din soluție.
D. Flow-ul nu mai necesită licență pentru conectori premium.
E. Flow-ul nu mai poate fi editat după export.

---

## Întrebarea 3
*Tip: completare (expresii) — alege opțiunea pentru fiecare spațiu*

Vrei să construiești titlul unei aprobări din numele candidatului obținut de acțiunea `Get candidate` și scorul acestuia, cu valoarea 0 dacă scorul lipsește:

```text
concat('Candidat: ', [1]('Get_candidate')?['body/rcm_name'], ' / scor ', string([2](outputs('Get_candidate')?['body/rcm_score'], 0)))
```

[1]: A. `triggerOutputs` · B. `outputs` · C. `variables` · D. `actions`

[2]: A. `if` · B. `first` · C. `coalesce` · D. `empty`

---

## Întrebarea 4
*Tip: serie „Soluția îndeplinește obiectivul?” (1/3)*

Obiectiv: dacă orice acțiune dintr-un grup de acțiuni eșuează, flow-ul trebuie să scrie un rând în `rcm_flowerrorlog`, iar run-ul să apară *Failed* în istoric.

Soluție: pui acțiunile în `Scope_Try`. Adaugi `Scope_Catch` configurat cu *Run after* = *has failed* și *has timed out* pe `Scope_Try`, care creează rândul de log. După Catch nu mai adaugi nimic.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 5
*Tip: serie „Soluția îndeplinește obiectivul?” (2/3)*

Același obiectiv ca la întrebarea 4.

Soluție: `Scope_Try` + `Scope_Catch` (*Run after* = *has failed*, *has timed out*) care creează rândul de log și se încheie cu acțiunea **Terminate** cu Status = *Failed*.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 6
*Tip: serie „Soluția îndeplinește obiectivul?” (3/3)*

Același obiectiv ca la întrebarea 4.

Soluție: configurezi pe fiecare acțiune din flow un *Retry policy* de tip *Fixed interval* cu 10 reîncercări și nu folosești scope-uri.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 7
*Tip: alegere unică*

În `Scope_Catch` vrei să afli **ce acțiune** din `Scope_Try` a eșuat și mesajul de eroare. Ce expresie folosești ca sursă pentru o acțiune *Filter array*?

A. `outputs('Scope_Try')`
B. `body('Scope_Try')`
C. `result('Scope_Try')`
D. `workflow()?['run']`

---

## Întrebarea 8
*Tip: alegere unică (scenariu)*

Fabrikam are un flow de aprobare pentru oferte comerciale. Oferta trebuie aprobată de **toți** cei trei manageri; dacă oricare respinge, oferta e respinsă. Ce tip de aprobare alegi în *Start and wait for an approval*?

A. Approve/Reject – First to respond
B. Approve/Reject – Everyone must approve
C. Custom Responses – Wait for one response
D. Trei acțiuni *Send email with options* în paralel

---

## Întrebarea 9
*Tip: Da/Nu pentru 3 afirmații*

Pentru fiecare afirmație, alege Da sau Nu.

1. Dacă o trigger condition întoarce `false`, run-ul apare în istoricul de rulări cu statusul *Cancelled*.
2. Mai multe trigger conditions definite separat pe același trigger sunt combinate cu AND.
3. *Filter rows* pe trigger-ul Dataverse este evaluat de Dataverse, înainte ca Power Automate să creeze un run.

---

## Întrebarea 10
*Tip: alegere unică*

Un flow folosește *List rows* pe `rcm_candidate` și primește doar primele 5.000 de rânduri, deși tabela are 18.000. Ce schimbare minimă rezolvă problema fără a scrie logică de paginare manuală?

A. Setezi *Row count* = 18000
B. Activezi *Pagination* în *Settings* pe acțiune și setezi *Threshold* = 20000
C. Activezi *Concurrency control* pe trigger
D. Pui *List rows* într-un *Do until* cu `$skip`

---

## Întrebarea 11
*Tip: ordonare*

Ordonează pașii pentru a crea un flow de aprobare solution-aware care tratează erorile corect:

1. Adaugi `Scope_Catch` cu *Run after* = *has failed / has timed out*.
2. Creezi flow-ul din *Solutions → RecruitmentCRM → New → Automation → Cloud flow*.
3. Configurezi trigger-ul Dataverse cu *Select columns* și *Filter rows*.
4. Adaugi acțiunile de business în `Scope_Try`.
5. Adaugi *Terminate* (Failed) după logarea erorii.

---

## Întrebarea 12
*Tip: alegere unică (scenariu)*

Un flow pornește la modificarea `rcm_status` pe `rcm_candidate` și, la final, face *Update a row* pe același candidat, setând `rcm_status` la o valoare calculată. Observi zeci de run-uri pentru o singură modificare. Care este cea mai bună corecție?

A. Activezi concurrency control cu degree of parallelism = 1
B. Adaugi o trigger condition care exclude modificările făcute de contul cu care rulează flow-ul (`_modifiedby_value`)
C. Schimbi *Scope* din Organization în User
D. Muți actualizarea într-un *Apply to each*

---

## Întrebarea 13
*Tip: alegere multiplă — Alege DOUĂ*

Un client întreabă de ce un flow care folosește trigger-ul Dataverse cere licență suplimentară, în timp ce un flow cu Outlook și Teams nu cere. Ce afirmații sunt corecte? Alege DOUĂ.

A. Microsoft Dataverse este conector premium.
B. Approvals este conector premium.
C. Un utilizator cu Power Automate Premium poate rula flow-uri cu conectori premium.
D. Orice licență Microsoft 365 include conectori premium.
E. Conectorii premium sunt gratuiți dacă flow-ul e în soluție.

---

## Întrebarea 14
*Tip: alegere unică*

Vrei ca run-urile unui flow să fie procesate **strict unul câte unul**, deoarece fiecare run incrementează un contor pe același rând `account`. Ce configurezi?

A. *Retry policy* = None
B. *Concurrency control* pe trigger = On, *Degree of parallelism* = 1
C. *Apply to each* cu concurrency 50
D. Scope = User pe trigger

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**
*Select columns* face ca trigger-ul pentru Modified să reacționeze doar la schimbarea coloanelor listate, iar *Filter rows* restrânge la valoarea Pending — ambele evaluate de Dataverse, fără run-uri inutile.
- A: fără Select columns, orice modificare a unei aplicații deja Pending (de ex. alt câmp) declanșează flow-ul.
- C: trigger condition filtrează valoarea, dar nu „care coloană s-a schimbat”; în plus Added nu era cerut.
- D: Condition în flow creează totuși un run pentru fiecare modificare (consum de requests, istoric poluat).
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A, C.**
Flow-urile din soluții folosesc connection references (legate la import per environment) și pot fi apelate cu *Run a Child Flow*.
- B: cloud flows sunt mereu asincrone, în afara tranzacției.
- D: licențierea nu depinde de soluție.
- E: un flow dintr-o soluție unmanaged rămâne editabil; doar managed limitează personalizarea.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: [1] B (`outputs`), [2] C (`coalesce`).**
`outputs('Nume_actiune')` citește output-ul unei acțiuni; `coalesce()` întoarce prima valoare non-null.
- `triggerOutputs` nu primește nume de acțiune; `variables` citește variabile; `actions('X')` întoarce obiectul acțiunii (status, inputs, outputs), nu calea `body/...` direct.
- `if` necesită trei argumente; `first` ia primul element dintr-un array; `empty` întoarce boolean.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: Nu.**
Logarea funcționează, dar Catch reușește, iar run-ul apare *Succeeded* — nu se îndeplinește cerința „run-ul să apară Failed”. Lipsește *Terminate* cu status Failed.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: Da.**
Scope_Catch rulează doar la eșec/timeout, scrie logul, iar Terminate (Failed) marchează run-ul ca eșuat.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.**
Retry policy reîncearcă doar erorile tranzitorii (408, 429, 5xx); nu scrie log și nu tratează erorile permanente (400, 404). Nu există niciun mecanism de logare.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: C.**
`result('Scope_Try')` întoarce un array cu rezultatul fiecărei acțiuni de prim nivel (name, status, error, outputs).
- A/B: un Scope nu are outputs/body utile pentru acest scop.
- D: `workflow()` dă metadate despre flow și run, nu statusul acțiunilor.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.**
*Everyone must approve*: toți aprobă → Approve; un singur Reject → outcome Reject.
- A: primul răspuns decide.
- C: răspunsuri custom, primul decide.
- D: posibil, dar reinventezi Approvals, fără auditul și centrul de aprobări.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: 1 – Nu, 2 – Da, 3 – Da.**
1. Când trigger condition e falsă nu se creează run; evaluarea apare doar în trigger history ca neexecutată (skipped).
2. Condițiile multiple sunt AND; pentru OR folosești `@or()` într-o singură condiție.
3. Filter rows (și Select columns) sunt evaluate de Dataverse.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**
Pagination urmărește automat `@odata.nextLink` până la pragul setat.
- A: *Row count* (`$top`) nu depășește dimensiunea paginii; nu urmărește nextLink.
- C: concurrency nu are legătură cu paginarea.
- D: funcționează, dar e logică manuală (iar Dataverse folosește paging cookie / skip token, nu `$skip`).
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: 2 → 3 → 4 → 1 → 5.**
Creezi flow-ul în soluție, configurezi trigger-ul, adaugi acțiunile în Try, apoi Catch cu run after și, la final, Terminate pentru a marca run-ul Failed.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**
Excluzi modificările făcute de identitatea flow-ului — se rupe bucla la nivel de trigger.
- A: serializează run-urile, dar bucla continuă.
- C: Scope User limitează la rândurile deținute de proprietarul flow-ului; nu rezolvă recursivitatea și poate rupe procesul.
- D: irelevant.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A, C.**
Dataverse este premium; Power Automate Premium (per user) acoperă conectorii premium.
- B: Approvals este standard.
- D: licențele M365 includ doar conectori standard.
- E: soluția nu schimbă licențierea.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**
Concurrency control cu degree = 1 pune run-urile în coadă, unul câte unul.
- A: retry nu are legătură cu paralelismul run-urilor.
- C: crește paralelismul în interiorul unui run.
- D: Scope User filtrează rândurile după proprietar, nu serializează.
</details>
