# Test Ziua 04 — Security model în Dataverse

> 15 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-04-security-model.md](../plan-zilnic/ziua-04-security-model.md)

**Instrucțiuni:** răspunde fără notițe. La întrebările cu mai multe răspunsuri, numărul cerut este precizat. Fiecare întrebare dintr-o serie „Soluția îndeplinește obiectivul?” se evaluează independent.

Context comun: structura de BU este `Root → Recruitment → Recruitment IT` și `Root → Sales`.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer la Contoso. Managerul de recrutare, din BU-ul *Recruitment*, trebuie să vadă toți candidații din *Recruitment* și din *Recruitment IT*, dar nu și pe cei din *Sales*. Recruiterii din *Recruitment IT* trebuie să vadă doar candidații proprii.

Ce nivel de acces pentru privilegiul **Read** pe `rcm_candidate` dai rolului managerului?

- A. User
- B. Business Unit
- C. Parent: Child Business Units
- D. Organization

## Întrebarea 2
*Tip: alegere unică*

Ana are rolul `RCM Recruiter`, cu Read = User pe `rcm_candidate`. Un coleg partajează (Share) cu ea un candidat, cu drept de **Write**. Rolul Anei **nu** conține deloc privilegiul Write pe `rcm_candidate` (nivel None).

Ce se întâmplă când Ana încearcă să modifice candidatul?

- A. Poate modifica, pentru că share-ul acordă Write.
- B. Nu poate modifica, pentru că sharing-ul nu poate depăși privilegiile din roluri; ar avea nevoie de Write cel puțin la nivel User.
- C. Poate modifica doar câmpurile de pe formular.
- D. Poate modifica doar dacă e în același BU cu proprietarul.

## Întrebarea 3
*Tip: Soluția îndeplinește obiectivul? (seria 3–5, același scenariu)*

**Scenariu:** Coloana `rcm_salarymax` de pe `rcm_jobopening` trebuie să fie vizibilă și editabilă doar pentru Sales Managers. Recruiterii trebuie să vadă posturile, dar nu și salariul, **inclusiv** când folosesc Advanced Find, exportul în Excel sau un client Web API.

**Soluție propusă:** Activezi column security pe `rcm_salarymax`, creezi un field security profile cu Read/Update/Create = Allowed și îl asignezi echipei *Sales Managers*.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 4
*Tip: Soluția îndeplinește obiectivul? (seria 3–5)*

**Soluție propusă:** Creezi un main form fără coloana `rcm_salarymax` și îl asignezi doar rolului `RCM Recruiter`.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 5
*Tip: Soluția îndeplinește obiectivul? (seria 3–5)*

**Soluție propusă:** Creezi o business rule cu scope Entity care ascunde coloana când utilizatorul curent nu este Sales Manager.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: alegere multiplă — Alege DOUĂ.*

Implementezi **manager hierarchy security** pentru `rcm_candidate`. Dan este managerul Anei, dar nu vede candidații ei. Rolul lui Dan are Read = User pe `rcm_candidate`. Care DOUĂ cauze pot explica problema? Fiecare răspuns corect este o cauză completă.

- A. Tabela `rcm_candidate` este exclusă din setările hierarchy security.
- B. Dan este într-un BU care nu este nici BU-ul Anei, nici BU-ul părinte al acestuia.
- C. Rolul lui Dan are Read = User, iar hierarchy security cere Organization.
- D. Hierarchy security funcționează doar pentru tabele organization-owned.
- E. Ana nu are licență Power Apps.

## Întrebarea 7
*Tip: alegere unică*

O companie are recrutori care lucrează pentru mai multe divizii, aflate în BU-uri diferite. Ierarhia de raportare nu urmează structura de BU. Responsabilii de nivel superior trebuie să vadă înregistrările echipelor din subordine, indiferent de BU.

Ce model recomanzi?

- A. Manager hierarchy
- B. Position hierarchy
- C. Sharing manual pe fiecare înregistrare
- D. Rol cu Read = Organization pentru toți

## Întrebarea 8
*Tip: completare (hotspot)*

Completează tabelul cu tipul de echipă potrivit pentru fiecare cerință.

| Cerință | Tip echipă |
|---|---|
| Membrii sunt gestionați de echipa IT în Entra ID; noii angajați trebuie să primească automat rolul `RCM Recruiter` | [ 1 ] |
| Pentru fiecare candidat, un set diferit de intervievatori primește temporar Read/Write doar pe acel candidat | [ 2 ] |
| O echipă stabilă trebuie să **dețină** împreună un set de posturi deschise | [ 3 ] |

Opțiuni pentru fiecare: `Owner team` · `Access team` · `Microsoft Entra ID group team` · `Default business unit team`

## Întrebarea 9
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. Un utilizator poate aparține simultan mai multor business units fără vreo funcționalitate suplimentară activată. | ○ | ○ |
| S2. Un utilizator cu rolul System Administrator vede întotdeauna valorile coloanelor securizate cu column-level security. | ○ | ○ |
| S3. Pentru o tabelă organization-owned, privilegiul Read poate fi setat doar la None sau Organization. | ○ | ○ |

## Întrebarea 10
*Tip: alegere multiplă — Alege DOUĂ.*

Ana trebuie să creeze o înregistrare `rcm_application` și să o lege de un candidat existent, deținut de echipa ei. Are deja Create și Read pe `rcm_application` și Read pe `rcm_candidate`. Ce privilegii îi mai lipsesc? Fiecare răspuns corect este parte din soluție.

- A. Append pe `rcm_application`
- B. Append To pe `rcm_candidate`
- C. Assign pe `rcm_candidate`
- D. Share pe `rcm_application`
- E. Write pe `rcm_candidate`

## Întrebarea 11
*Tip: alegere unică*

Dan face parte din grupul Entra `RCM Recruiters`, mapat la un Entra ID group team de tip Owner cu rolul `RCM Recruiter`. Dan nu are roluri directe. Poate deschide aplicația și vede înregistrările deținute de echipă, dar primește eroare când creează un candidat care să fie deținut de el.

Ce modifici?

- A. Schimbi tipul echipei în Access team.
- B. Setezi pe rolul `RCM Recruiter` opțiunea *Member's privilege inheritance* = *Direct User (Basic) access level and Team privileges*.
- C. Activezi hierarchy security.
- D. Dai rolului Read = Organization.

## Întrebarea 12
*Tip: ordonare*

Configurezi column-level security pentru `rcm_salarymax`. Aranjează pașii în ordine.

1. Testezi cu un utilizator non-admin care nu e în profil și cu unul care e în profil.
2. Activezi *column security* pe coloana `rcm_salarymax`.
3. Asignezi utilizatori sau echipe profilului.
4. Creezi un field security profile și setezi Read/Update/Create pentru coloană.

## Întrebarea 13
*Tip: alegere unică*

Carmen aparține BU-ului *Recruitment*. Ea trebuie să gestioneze și ofertele comerciale din BU-ul *Sales*, cu aceleași drepturi ca un Sales Manager acolo. Nu vrei să creezi un al doilea cont și nici să partajezi înregistrări manual. Activezi *Record ownership across business units*.

Ce faci apoi?

- A. O muți pe Carmen în root BU și îi dai Read = Organization.
- B. Îi asignezi rolul `RCM Sales Manager` în contextul BU-ului *Sales*, pe lângă rolul din *Recruitment*.
- C. Creezi o access team pentru fiecare ofertă.
- D. Activezi position hierarchy.

## Întrebarea 14
*Tip: alegere unică*

Un utilizator nou, cu licență și cu rolul `RCM Recruiter`, nu vede aplicația *Recruitment CRM* în lista de aplicații. Alți recruiteri o văd.

Care este cea mai probabilă cauză?

- A. Utilizatorul nu are column security profile.
- B. Utilizatorul nu a fost adăugat ca utilizator activ în environment sau rolul i-a fost asignat într-un BU diferit, înainte de mutarea lui în BU-ul final, și s-a pierdut.
- C. Aplicațiile model-driven se partajează doar cu utilizatori individuali, nu cu roluri.
- D. Hierarchy security nu este activat.

## Întrebarea 15
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. Rolurile de securitate și field security profiles pot fi incluse într-o soluție. | ○ | ○ |
| S2. Business units și apartenența utilizatorilor la echipe se transportă automat cu soluția. | ○ | ○ |
| S3. Când un candidat este reasignat altui utilizator, aplicațiile lui legate prin relație Parental sunt reasignate și ele. | ○ | ○ |

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: C.**

Parent: Child BU acoperă BU-ul utilizatorului (*Recruitment*) și BU-urile lui copil (*Recruitment IT*).

- A — User ar limita managerul la înregistrările proprii.
- B — Business Unit ar exclude *Recruitment IT*.
- D — Organization ar include și *Sales*.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: B.**

Sharing-ul extinde perimetrul (la ce înregistrări ai acces), dar nu acordă un tip de privilegiu pe care rolul nu îl are deloc. Ana are nevoie de Write cel puțin la nivel User.

- A — share-ul singur nu acordă Write peste rol.
- C — formularul nu e un mecanism de autorizare.
- D — BU-ul proprietarului nu contează aici, pentru că accesul vine din share.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: A (Da).**

Column-level security se aplică pe toate canalele: UI, Advanced Find, export și API.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B (Nu).**

Formularele asignate pe roluri nu protejează datele. Valoarea rămâne accesibilă prin Advanced Find, export și API.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B (Nu).**

Show/Hide este o acțiune de UI, care nu rulează pe server. În plus, business rules nu pot verifica rolul utilizatorului. Și chiar ascunsă, coloana rămâne accesibilă prin API.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: A, B.**

- A — tabelele excluse nu primesc acces ierarhic.
- B — în manager hierarchy, managerul trebuie să fie în același BU sau în BU-ul părinte al subordonatului.
- C — este suficient nivelul User.
- D — hierarchy se aplică tabelelor user/team-owned.
- E — licența Anei nu influențează ce vede Dan.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B.**

Position hierarchy funcționează între BU-uri și nu depinde de câmpul Manager.

- A — manager hierarchy are restricția de BU.
- C — sharing-ul manual nu scalează și degradează performanța.
- D — Read = Organization încalcă principiul least privilege.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: [1] Microsoft Entra ID group team, [2] Access team, [3] Owner team.**

*Default business unit team* conține automat toți utilizatorii BU-ului, deci nu se potrivește niciunei cerințe specifice.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: S1 Nu, S2 Da, S3 Da.**

- S1: un utilizator aparține unui singur BU. Cu modernized BU poate primi roluri din alte BU-uri, dar tot aparține unui singur BU.
- S2: System Administrator are acces complet la coloanele securizate.
- S3: tabelele organization-owned nu au niveluri intermediare.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: A, B.**

Legarea unui copil de un părinte cere Append pe copil (`rcm_application`) și Append To pe părinte (`rcm_candidate`).

- C — Assign servește la schimbarea proprietarului.
- D — Share nu este necesar pentru operația cerută.
- E — Write pe candidat nu e necesar, pentru că setezi lookup-ul pe aplicație.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.**

Cu *Team privileges only*, membrul primește privilegiile doar în contextul echipei. Opțiunea *Direct User (Basic) access level and Team privileges* îi permite să lucreze cu nivelul User pentru propriile înregistrări.

- A — o access team nu are roluri.
- C, D — nu rezolvă problema de creare. D ar încălca și least privilege.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: 2 → 4 → 3 → 1.**

Coloana trebuie să fie securizată ca să apară în permisiunile profilului. Apoi creezi profilul, asignezi membrii și testezi cu utilizatori non-admin.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**

Modernized BU permite asignarea rolurilor din alte BU-uri, adică matrix data access.

- A — mutarea în root BU și Read = Organization îi acordă mult mai mult decât trebuie.
- C — access team-urile per ofertă nu scalează.
- D — position hierarchy nu modelează drepturi de tip Sales Manager pe alt BU.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**

Cauzele tipice: utilizatorul nu e activ în environment sau și-a pierdut rolurile la schimbarea BU-ului.

- A — profilul de column security nu influențează vizibilitatea aplicației.
- C — aplicațiile model-driven se partajează **prin roluri**.
- D — hierarchy security nu influențează accesul la aplicație.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: S1 Da, S2 Nu, S3 Da.**

- S1: rolurile și field security profiles sunt componente de soluție. Membrii profilului nu se transportă.
- S2: BU-urile, echipele și membership-ul sunt configurare sau date de environment, nu componente de soluție.
- S3: comportamentul Parental propagă Assign la înregistrările copil.
</details>
