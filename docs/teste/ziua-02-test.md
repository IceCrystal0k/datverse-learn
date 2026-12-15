# Test Ziua 02 — Modelarea datelor în Dataverse

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-02-modelarea-datelor.md](../plan-zilnic/ziua-02-modelarea-datelor.md)

**Instrucțiuni:** răspunde fără notițe. La întrebările cu mai multe răspunsuri, numărul de răspunsuri cerute este precizat. Fiecare întrebare din seriile „Soluția îndeplinește obiectivul?” se evaluează independent.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer la Contoso. Creezi o tabelă `rcm_interviewslot` pentru intervalele de interviu. Cerința: fiecare recruiter trebuie să vadă doar intervalele proprii și pe cele ale echipei lui, iar managerii trebuie să poată reasigna intervale între recruiteri.

Ce opțiune de ownership alegi?

- A. Organization owned, iar accesul îl controlezi prin formulare diferite.
- B. User or team owned.
- C. Organization owned, iar mai târziu o schimbi în user or team owned dacă e nevoie.
- D. Oricare; ownership-ul nu influențează securitatea la nivel de înregistrare.

## Întrebarea 2
*Tip: alegere unică*

O companie de logistică trebuie să stocheze în Dataverse aproximativ 50 de milioane de evenimente de telemetrie pe lună. Fiecare eveniment trebuie șters automat după 90 de zile, iar schema include un payload JSON variabil. Nu este nevoie de relații N:N și nici de business rules.

Ce tip de tabelă recomanzi?

- A. Tabelă standard
- B. Tabelă virtuală peste un SQL Server on-premises
- C. Tabelă elastic
- D. Tabelă activity

## Întrebarea 3
*Tip: alegere multiplă — Alege DOUĂ.*

Tabela `rcm_jobopening` trebuie să afișeze numărul de aplicații active. Valoarea este folosită într-un dashboard actualizat zilnic. Care DOUĂ afirmații despre o coloană **rollup** sunt adevărate în acest context? Fiecare răspuns corect reprezintă o afirmație completă.

- A. Valoarea se actualizează sincron, în aceeași tranzacție în care se creează aplicația.
- B. Valoarea este stocată în baza de date și recalculată asincron de system jobs.
- C. Un utilizator poate forța recalcularea din formular.
- D. Rollup-ul poate agrega doar coloane din tabele părinte (N:1).
- E. Rollup-ul nu poate folosi filtre pe înregistrările copil.

## Întrebarea 4
*Tip: Soluția îndeplinește obiectivul? (seria 4–6, același scenariu)*

**Scenariu:** Între `rcm_candidate` și `rcm_jobopening` trebuie modelată o relație în care un candidat aplică la mai multe posturi și un post are mai mulți candidați. Pentru fiecare pereche candidat–post trebuie stocate etapa (Applied, Interview, Offer) și statusul aprobării.

**Soluție propusă:** Creezi o relație N:N nativă între `rcm_candidate` și `rcm_jobopening` și adaugi coloanele `rcm_stage` și `rcm_approvalstatus` pe intersect table.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 5
*Tip: Soluția îndeplinește obiectivul? (seria 4–6)*

**Soluție propusă:** Creezi tabela custom `rcm_application` cu două lookup-uri (`rcm_candidateid`, `rcm_jobopeningid`) și coloanele `rcm_stage` și `rcm_approvalstatus`.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: Soluția îndeplinește obiectivul? (seria 4–6)*

**Soluție propusă:** Adaugi pe `rcm_candidate` o coloană *Choices* (multi-select) cu toate posturile deschise și o coloană text în care recruiterul notează etapa pentru fiecare post.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 7
*Tip: alegere unică*

Utilizatorii nu trebuie să poată șterge un `rcm_jobopening` cât timp există `rcm_application` asociate. Aplicațiile nu trebuie să fie șterse sau modificate automat.

Ce comportament configurezi pe relația `rcm_jobopening` (1) → `rcm_application` (N)?

- A. Parental
- B. Referential, Remove Link
- C. Referential, Restrict Delete
- D. Custom cu Delete = Cascade All

## Întrebarea 8
*Tip: completare (hotspot)*

Un job de sincronizare trebuie să citească un candidat după email, fără să cunoască GUID-ul. Completează cererea Web API și precizează ce trebuie să existe în Dataverse.

```http
GET [org]/api/data/v9.2/[ 1 ]([ 2 ]='ana.popescu@example.com')?$select=rcm_name,rcm_score
```

Precondiție în Dataverse: [ 3 ]

Opțiuni:
- [1]: `rcm_candidate` · `rcm_candidates` · `Candidates` · `rcm_Candidate`
- [2]: `rcm_email` · `rcm_Email` · `Email` · `emailaddress1`
- [3]: o *duplicate detection rule* pe `rcm_email` · o **alternate key activă** pe `rcm_email` · un index creat de tine în Azure SQL · nicio precondiție

## Întrebarea 9
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. O relație N:N nativă creează o intersect table căreia îi poți adăuga coloane proprii din maker portal. | ○ | ○ |
| S2. Când adaugi o coloană Currency pe o tabelă, Dataverse adaugă automat coloane pentru monedă și cursul de schimb. | ○ | ○ |
| S3. Un global choice poate fi refolosit de coloane din tabele diferite, iar o valoare nouă adăugată în el devine disponibilă în toate aceste coloane. | ○ | ○ |

## Întrebarea 10
*Tip: alegere unică*

Pe `rcm_candidate` trebuie afișată imediat, la deschiderea formularului, eticheta „High / Medium / Low”, calculată din `rcm_score`. Valoarea nu trebuie stocată și nu trebuie să depindă de joburi asincrone. Echipa preferă abordarea recomandată pentru dezvoltări noi.

Ce folosești?

- A. Coloană rollup
- B. Coloană formula (Power Fx)
- C. Plugin asincron PostOperation care scrie într-o coloană text
- D. Business rule care setează valoarea în formular

## Întrebarea 11
*Tip: alegere multiplă — Alege DOUĂ.*

Creezi o alternate key pe `rcm_candidate.rcm_externalid`. Statusul cheii rămâne **Failed**. Care DOUĂ acțiuni sunt necesare pentru a o activa? Fiecare răspuns corect este parte din soluție.

- A. Identifici și elimini sau corectezi înregistrările cu valori duplicate în `rcm_externalid`.
- B. Schimbi ownership-ul tabelei în organization owned.
- C. Reactivezi cheia (Reactivate) după curățarea datelor.
- D. Transformi coloana în coloană calculată.
- E. Dezactivezi auditul pe tabelă.

## Întrebarea 12
*Tip: ordonare*

Construiești de la zero relația *Application → Candidate* astfel încât lookup-ul să aibă logical name-ul `rcm_candidateid`, iar ștergerea candidatului să șteargă aplicațiile. Aranjează pașii în ordine.

1. Editezi relația creată și setezi comportamentul **Parental**.
2. Verifici că lucrezi în soluția `Recruitment CRM` (prefix `rcm`).
3. În *Advanced options* modifici schema name-ul în `rcm_CandidateId`.
4. Adaugi pe `rcm_application` o coloană nouă de tip Lookup cu tabela țintă *Candidate*.
5. Salvezi coloana și publici customizările.

## Întrebarea 13
*Tip: completare (hotspot)*

Completează interogarea FetchXML care întoarce aplicațiile cu statusul *Pending* (`105000000`) împreună cu numele candidatului.

```xml
<fetch>
  <entity name="rcm_application">
    <attribute name="rcm_name" />
    <filter>
      <condition attribute="rcm_approvalstatus" operator="[ 1 ]" value="105000000" />
    </filter>
    <link-entity name="rcm_candidate" from="[ 2 ]" to="[ 3 ]" alias="c">
      <attribute name="rcm_name" />
    </link-entity>
  </entity>
</fetch>
```

Opțiuni:
- [1]: `eq` · `equals` · `=` · `like`
- [2]: `rcm_candidateid` (cheia primară a candidatului) · `rcm_applicationid` · `rcm_name` · `ownerid`
- [3]: `rcm_candidateid` (lookup-ul de pe aplicație) · `rcm_applicationid` · `rcm_jobopeningid` · `createdby`

## Întrebarea 14
*Tip: alegere unică*

O coloană `rcm_interviewdate` de tip *Date and time* are behavior *User local*. Recruiterii din București și Londra văd ore diferite pentru același interviu și cer ca data să fie afișată identic pentru toți, indiferent de fusul orar. Ce trebuie să știi înainte să schimbi behavior-ul în *Time zone independent*?

- A. Schimbarea este reversibilă oricând, fără efect asupra datelor.
- B. Schimbarea din User local în Time zone independent (sau Date only) este ireversibilă și nu convertește automat valorile deja stocate.
- C. Behavior-ul nu se poate schimba niciodată după creare.
- D. Time zone independent este disponibil doar pentru tabele elastic.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**

Doar tabelele user/team owned permit privilegii pe niveluri (User, BU etc.), Assign și Share.

- A — formularele nu sunt un mecanism de securitate.
- C — ownership-ul este **ireversibil**.
- D — ownership-ul este exact ce determină modelul de securitate la nivel de înregistrare.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: C.**

Tabelele elastic sunt construite pe Azure Cosmos DB pentru volume și throughput mari. Au time to live (TTL) pentru ștergere automată și coloane JSON pentru schemă flexibilă. Lipsa N:N și a business rules nu contează în acest scenariu.

- A — o tabelă standard nu este optimizată pentru acest volum și nu are TTL.
- B — o tabelă virtuală lasă datele în altă sursă, ceea ce scenariul nu cere, iar un SQL on-premises nu rezolvă volumul.
- D — tabelele activity modelează interacțiuni (email, task), nu telemetrie.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: B, C.**

Rollup-ul este stocat și recalculat asincron. Utilizatorul îl poate recalcula din formular, iar codul prin `CalculateRollupField`.

- A — rollup-ul **nu** este sincron.
- D — este invers: rollup-ul agregă înregistrări **copil (1:N)**. Datele din părinte (N:1) le folosesc coloanele calculated și formula.
- E — rollup-ul acceptă filtre, de exemplu doar aplicații active.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B (Nu).**

Intersect table-ul unei relații N:N native conține doar cheile celor două tabele. Nu i se pot adăuga coloane.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: A (Da).**

Este un N:N manual: o tabelă intermediară cu două relații N:1 și atribute proprii. Exact așa este modelată `rcm_application`.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: B (Nu).**

O coloană Choices nu e o relație reală. Valorile sunt statice, nu există integritate referențială, iar atributele per pereche nu pot fi stocate structurat.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: C.**

Restrict Delete blochează ștergerea părintelui cât timp are copii și nu propagă nimic.

- A — Parental ar șterge aplicațiile odată cu postul.
- B — Remove Link ar permite ștergerea și ar goli lookup-ul.
- D — Cascade All pe Delete ar șterge copiii.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: [1] `rcm_candidates`, [2] `rcm_email`, [3] o alternate key activă pe `rcm_email`.**

- [1] Web API folosește **entity set name**, de regulă pluralul logical name-ului. `rcm_candidate` este logical name-ul, iar `Candidates` și `rcm_Candidate` nu sunt nume valide de entity set.
- [2] Cheia se specifică prin **logical name**, cu litere mici. `rcm_Email` este forma de schema name, `Email` este display name-ul, iar `emailaddress1` este coloana de pe `contact`.
- [3] Adresarea după cheie funcționează doar dacă există o alternate key **activă**. O duplicate detection rule nu permite adresarea, iar indexurile SQL nu sunt accesibile în Dataverse.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: S1 Nu, S2 Da, S3 Da.**

- S1: intersect table-ul N:N nativ nu poate avea coloane proprii.
- S2: Dataverse adaugă `transactioncurrencyid`, `exchangerate` și coloana `_base`.
- S3: acesta este scopul global choice-ului.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**

Coloana formula se calculează la citire, nu se stochează și este recomandată pentru coloane derivate noi.

- A — rollup-ul este asincron și agregă înregistrări copil.
- C — pluginul asincron stochează valoarea și introduce o întârziere.
- D — business rule-ul ar seta valoarea doar în UI (dacă scope-ul nu e Entity) și ar stoca rezultatul. Cerința spune explicit că valoarea nu se stochează.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: A, C.**

Cheia eșuează când datele existente încalcă unicitatea. Corectezi datele, apoi reactivezi cheia.

- B — ownership-ul nu are legătură cu cheile și, oricum, nu se poate schimba.
- D — coloanele calculate nu pot face parte din chei.
- E — auditul nu influențează crearea indexului.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: 2 → 4 → 3 → 5 → 1.**

Întâi verifici contextul (soluția și prefixul). Creezi lookup-ul, ajustezi schema name-ul **înainte** de salvare, apoi salvezi și publici. Comportamentul relației se setează pe relația care se creează odată cu lookup-ul, deci după salvare. Comportamentul se poate modifica ulterior; schema name-ul nu.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: [1] `eq`, [2] `rcm_candidateid` (PK candidat), [3] `rcm_candidateid` (lookup pe aplicație).**

- [1] Operatorii FetchXML sunt cuvinte-cheie precum `eq`, `ne`, `like`, `in`. `equals` și `=` nu sunt valide, iar `like` este pentru potriviri pe text.
- [2] `from` este coloana din entitatea legată (candidatul), adică cheia lui primară.
- [3] `to` este coloana din entitatea părinte din fetch (aplicația), adică lookup-ul către candidat. Celelalte opțiuni leagă coloane fără legătură între ele.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**

Trecerea din *User local* în *Date only* sau *Time zone independent* este permisă o singură dată și e ireversibilă. Valorile existente rămân stocate cum au fost (în UTC), iar pentru ajustarea lor există o operație dedicată de conversie.

- A — schimbarea nu este reversibilă.
- C — o schimbare este permisă, dar numai pornind din User local.
- D — behavior-ul nu are legătură cu tabelele elastic.
</details>
