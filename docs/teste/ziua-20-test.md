# Test Ziua 20 — Change Tracking, Upsert și Custom Connectors

> 15 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-20-upsert-custom-connectors.md](../plan-zilnic/ziua-20-upsert-custom-connectors.md)

**Instrucțiuni:** răspunde fără documentație. La „Alege DOUĂ/TREI” se punctează doar combinația completă. Seriile „Soluția îndeplinește obiectivul?” se evaluează independent. Notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Contoso are un API .NET 10 care expune un document generat de `Microsoft.AspNetCore.OpenApi` (OpenAPI 3.1). Importul ca custom connector din fișier eșuează. Ce faci?

A. Redenumești fișierul în `swagger.json`
B. Generezi documentul în format **OpenAPI 2.0** (de ex. Swashbuckle cu serializare 2.0) și îl imporți
C. Creezi connectorul cu autentificare OAuth 2.0
D. Activezi *Code* în connector

---

## Întrebarea 2
*Tip: completare (HTTP) — alege opțiunea pentru fiecare spațiu*

Vrei să **creezi** un candidat cu ID-ul extern `EXT-200` doar dacă **nu există**; dacă există, cererea trebuie să eșueze:

```http
[1] [org]/api/data/v9.2/rcm_candidates([2])
[3]
Content-Type: application/json

{ "rcm_name": "Dan Marin", "rcm_email": "dan.marin@contoso.com" }
```

[1]: A. `POST` · B. `PATCH` · C. `PUT` · D. `MERGE`

[2]: A. `'EXT-200'` · B. `rcm_externalid='EXT-200'` · C. `rcm_externalid eq 'EXT-200'` · D. `$filter=rcm_externalid eq 'EXT-200'`

[3]: A. `If-Match: *` · B. `If-None-Match: *` · C. `Prefer: return=representation` · D. `Prefer: odata.track-changes`

---

## Întrebarea 3
*Tip: Da/Nu pentru 3 afirmații*

1. `PATCH /rcm_candidates(rcm_externalid='EXT-001')` cu `If-Match: *` întoarce `404 Not Found` dacă rândul nu există.
2. `PATCH /rcm_candidates(rcm_externalid='EXT-001')` cu `If-None-Match: *` întoarce `412 Precondition Failed` dacă rândul există.
3. Un alternate key poate fi folosit imediat după creare, indiferent de starea indexului.

---

## Întrebarea 4
*Tip: serie „Soluția îndeplinește obiectivul?” (1/3)*

Obiectiv: un job nocturn importă 20.000 de candidați din sistemul extern; re-rularea job-ului (de ex. după un eșec la jumătate) nu trebuie să creeze duplicate.

Soluție: pentru fiecare candidat, job-ul face `CreateRequest` și prinde excepțiile de duplicate key pe `rcm_email`, ignorându-le.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 5
*Tip: serie „Soluția îndeplinește obiectivul?” (2/3)*

Același obiectiv ca la întrebarea 4.

Soluție: job-ul construiește entități cu `new Entity("rcm_candidate", "rcm_externalid", id)` și le trimite în loturi prin `UpsertMultipleRequest`.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 6
*Tip: serie „Soluția îndeplinește obiectivul?” (3/3)*

Același obiectiv ca la întrebarea 4.

Soluție: job-ul șterge toți candidații cu `rcm_externalid` completat, apoi îi recreează cu `CreateMultipleRequest`.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 7
*Tip: alegere unică*

Activezi change tracking pe `rcm_candidate`. Ce cerere Web API inițializează urmărirea modificărilor?

A. `GET .../rcm_candidates?$select=rcm_name&$filter=modifiedon gt 2026-12-01` cu `Prefer: odata.track-changes`
B. `GET .../rcm_candidates?$select=rcm_name` cu `Prefer: odata.track-changes`
C. `GET .../rcm_candidates?$deltatoken=0`
D. `GET .../rcm_candidates?$select=rcm_name&$orderby=modifiedon desc` cu `Prefer: odata.include-annotations="*"`

---

## Întrebarea 8
*Tip: completare (C#) — alege opțiunea pentru fiecare spațiu*

```csharp
var request = new [1]
{
    EntityName = "rcm_candidate",
    Columns = new ColumnSet("rcm_name", "rcm_externalid"),
    PageInfo = new PagingInfo { Count = 500, PageNumber = 1 },
    [2] = savedToken
};
var response = (RetrieveEntityChangesResponse)service.Execute(request);
foreach (var change in response.EntityChanges.Changes)
{
    if (change is [3] deleted) { /* ... */ }
}
var nextToken = response.EntityChanges.[4];
```

[1]: A. `RetrieveMultipleRequest` · B. `RetrieveEntityChangesRequest` · C. `RetrieveRecordChangeHistoryRequest` · D. `RetrieveAuditDetailsRequest`

[2]: A. `DeltaToken` · B. `DataVersion` · C. `RowVersion` · D. `PagingCookie`

[3]: A. `NewOrUpdatedItem` · B. `RemovedOrDeletedItem` · C. `EntityReference` · D. `DeletedEntity`

[4]: A. `DataToken` · B. `PagingCookie` · C. `MoreRecords` · D. `DataVersion`

---

## Întrebarea 9
*Tip: alegere multiplă — Alege DOUĂ*

Ce opțiuni de autentificare poți configura în tab-ul *Security* al unui custom connector? Alege DOUĂ.

A. API Key (în header sau query)
B. OAuth 2.0 cu provider-ul Microsoft Entra ID
C. Managed identity a Function App-ului care găzduiește API-ul
D. SAS key Azure Service Bus
E. Certificat client Kerberos

---

## Întrebarea 10
*Tip: ordonare*

Ordonează pașii pentru a folosi un API extern dintr-un cloud flow, compatibil cu ALM:

1. Folosești acțiunea connectorului într-un cloud flow creat în soluție (se creează un connection reference).
2. Generezi documentul OpenAPI 2.0 al API-ului.
3. Creezi custom connectorul **din soluția** `RecruitmentCRM`, importând fișierul OpenAPI.
4. Configurezi security (API Key) și testezi o operație cu o conexiune nouă.

---

## Întrebarea 11
*Tip: alegere unică (scenariu)*

Fabrikam vrea ca un custom connector să adauge automat un header `x-tenant: fabrikam` la toate cererile, fără să scrie cod și fără să modifice API-ul. Ce folosești?

A. O policy *Set HTTP header* în connector
B. Secțiunea *Code* cu o clasă `ScriptBase`
C. Un parametru obligatoriu în fiecare acțiune
D. O environment variable Dataverse

---

## Întrebarea 12
*Tip: alegere unică*

Un upsert prin Web API pe `rcm_candidates(rcm_externalid='EXT-300')` (rând inexistent) eșuează cu eroare de **duplicate key**, deși nu există niciun candidat cu `EXT-300`. Care este cauza cea mai probabilă?

A. Change tracking nu este activat
B. Body-ul conține un `rcm_email` care există deja pe alt candidat, iar `rcm_email` este și el alternate key
C. Lipsește header-ul `If-Match: *`
D. Indexul alternate key-ului `rcm_externalid` este *Active*

---

## Întrebarea 13
*Tip: alegere multiplă — Alege DOUĂ*

Un sync job folosește `RetrieveEntityChangesRequest`. Ce practici sunt corecte? Alege DOUĂ.

A. Salvezi `DataToken` doar după ce ai procesat cu succes toate paginile.
B. Salvezi `DataToken` înainte de a procesa modificările, ca să nu-l pierzi.
C. Când token-ul este expirat, rulezi o sincronizare completă (fără `DataVersion`).
D. Folosești `$filter` pe `modifiedon` împreună cu change tracking pentru a reduce volumul.
E. Change tracking îți spune exact ce coloane s-au modificat.

---

## Întrebarea 14
*Tip: alegere unică*

Care comandă PAC CLI creează un custom connector și îl adaugă într-o soluție, pornind de la fișierele de definiție?

A. `pac solution add-reference --path apiDefinition.swagger.json`
B. `pac connector create --api-definition-file apiDefinition.swagger.json --api-properties-file apiProperties.json --solution-unique-name RecruitmentCRM`
C. `pac connector init --solution RecruitmentCRM`
D. `pac data import --data apiDefinition.swagger.json`

---

## Întrebarea 15
*Tip: alegere unică (scenariu)*

După ce sync job-ul face `pull` (extern → Dataverse), rularea `push` (Dataverse → extern, pe baza change tracking) retrimite către sistemul extern toți candidații tocmai importați. Ce reduce cel mai bine acest „ecou”?

A. Dezactivezi change tracking după fiecare pull
B. În push, ignori rândurile modificate de identitatea sync job-ului sau compari valorile cu cele din sistemul extern înainte de PUT
C. Folosești `CreateMultiple` în loc de `UpsertMultiple`
D. Ștergi delta token-ul la fiecare rulare

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**
Wizard-ul de custom connector cere OpenAPI 2.0.
- A: numele fișierului nu contează.
- C, D: autentificarea și codul nu rezolvă formatul.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: [1] B (`PATCH`), [2] B (`rcm_externalid='EXT-200'`), [3] B (`If-None-Match: *`).**
Upsert-ul Web API folosește `PATCH` pe adresa cu alternate key; `If-None-Match: *` blochează update-ul (412 dacă există).
- `POST` creează mereu (fără semantica cheii în URL); `PUT` actualizează o singură proprietate; `MERGE` nu se folosește.
- `'EXT-200'` fără nume de cheie nu e valid (nu e GUID); sintaxa `eq` și `$filter` nu se folosesc în segmentul de cheie.
- `If-Match: *` = doar update; `return=representation` doar întoarce rândul; `track-changes` e pentru delta.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: 1 – Da, 2 – Da, 3 – Nu.**
Indexul alternate key-ului se construiește asincron; cheia e utilizabilă doar când statusul e *Active*.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: Nu.**
Se bazează pe o cheie secundară și pe excepții; candidații existenți nu sunt actualizați, iar cei fără e-mail sau cu e-mail schimbat pot fi duplicați. Este lent (20.000 de request-uri individuale, multe eșuate).
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: Da.**
Upsert pe cheia naturală `rcm_externalid` este idempotent; `UpsertMultiple` e eficient pentru volum.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.**
Delete + recreate schimbă GUID-urile (rupe lookup-urile, aplicațiile, istoricul), iar un eșec la jumătate lasă date lipsă. Nu este idempotent în sens util.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B.**
Cererea inițială: `$select` + `Prefer: odata.track-changes` → primești `@odata.deltaLink`.
- A, D: `$filter` și `$orderby` nu sunt permise cu change tracking (iar D nici nu cere tracking).
- C: delta token-ul vine de la server; nu îl inventezi.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: [1] B, [2] B, [3] B, [4] A.**
`RetrieveEntityChangesRequest` cu `DataVersion`; ștergerile vin ca `RemovedOrDeletedItem`; noul token este `DataToken`.
- `RetrieveRecordChangeHistoryRequest` / `RetrieveAuditDetailsRequest` țin de audit; `PagingCookie` e pentru paginare, nu pentru versiune.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: A, B.**
Opțiunile sunt No authentication, Basic, API Key, OAuth 2.0 (inclusiv Microsoft Entra ID).
- C: managed identity a resursei Azure nu este o metodă de autentificare a connectorului către API.
- D, E: nu sunt opțiuni ale custom connectors.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: 2 → 3 → 4 → 1.**
Definiția OpenAPI întâi, connectorul în soluție, apoi security + test, iar la final flow-ul (care creează connection reference-ul).
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: A.**
Policy-urile sunt transformări declarative, fără cod.
- B: funcționează, dar cere cod.
- C: mută responsabilitatea la fiecare utilizator al acțiunii.
- D: o environment variable nu modifică singură cererile connectorului.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**
Create-ul declanșat de upsert trebuie să respecte toate alternate keys ale tabelei; `rcm_email` duplicat produce eroarea.
- A: change tracking nu influențează scrierea.
- C: `If-Match: *` ar transforma cererea în update-only (404).
- D: un index Active este starea corectă.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A, C.**
- B: dacă procesarea eșuează după salvare, modificările se pierd.
- D: `$filter` nu e permis cu change tracking.
- E: change tracking întoarce starea curentă a rândului, nu lista coloanelor modificate (pentru asta ai audit).
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**
`pac connector create` primește fișierele de definiție și proprietăți și, opțional, soluția țintă (verifică parametrii cu `--help`).
- A: comandă pentru referințe de proiect, nu connectori.
- C: `init` generează fișiere de pornire local, nu creează connectorul în environment.
- D: import de date, nu de connectori.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: B.**
Filtrarea după `modifiedby` sau compararea valorilor elimină retrimiterile inutile.
- A: pierzi modificările reale ale utilizatorilor.
- C: ar crea duplicate la re-rulare.
- D: forțează full sync de fiecare dată — mai mult ecou, nu mai puțin.
</details>
