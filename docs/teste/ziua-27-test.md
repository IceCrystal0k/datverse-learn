# Test Ziua 27 — Plugins, SDK și integrare

> 15 întrebări · timp recomandat 30 min · prag de trecere 80% (țintă 85%) · Plan: [ziua-27-recap-plugins-sdk.md](../plan-zilnic/ziua-27-recap-plugins-sdk.md)

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Un job de integrare care folosește Web API primește răspunsul HTTP 429 cu headerul `Retry-After: 18`. Ce trebuie să facă clientul?

- A. Să reîncerce imediat, cu un thread suplimentar, pentru a recupera timpul pierdut
- B. Să aștepte cel puțin 18 secunde înainte de a retrimite requestul și să reducă paralelismul
- C. Să reîmprospăteze tokenul OAuth și să reîncerce imediat
- D. Să comute pe Organization Service, care nu are limite

---

## Întrebarea 2
*Tip: completare (hotspot)*

Completează tabelul cu limitele service protection documentate (fereastră glisantă de 5 minute, per utilizator, per web server).

| Limită | Valoare |
|---|---|
| Număr de requesturi | **[1]** |
| Timp de execuție combinat | **[2]** |
| Requesturi concurente | **[3]** |

Opțiuni: 52 · 600 · 6.000 · 60.000 · 20 de minute · 2 minute · 24 de ore

---

## Întrebarea 3
*Tip: alegere multiplă — Alege DOUĂ*

O aplicație console .NET 10 folosește `ServiceClient` pentru a importa 300.000 de înregistrări. Vrei throughput maxim fără a provoca erori repetate de service protection. Ce DOUĂ acțiuni faci?

- A. Setezi `EnableAffinityCookie = false`
- B. Trimiți toate înregistrările într-un singur `ExecuteMultipleRequest`
- C. Folosești `RecommendedDegreesOfParallelism` pentru a stabili numărul de thread-uri
- D. Dezactivezi retry-ul built-in setând `MaxRetryCount = 0` pentru a evita întârzierile
- E. Creezi câte un `ServiceClient` nou pentru fiecare înregistrare

---

## Întrebarea 4
*Tip: completare cod*

Completează filtrul de excepție pentru retry-ul manual în SDK.

```csharp
catch (FaultException<[1]> ex)
    when (ex.Detail.ErrorCode == -2147015902 && attempt < max)
{
    var wait = (TimeSpan)ex.Detail.[2]["Retry-After"];
    await Task.Delay(wait);
}
```

Opțiuni [1]: `OrganizationServiceFault` · `InvalidPluginExecutionException` · `HttpRequestException`
Opțiuni [2]: `ErrorDetails` · `InnerFault` · `TraceText`

---

## Întrebarea 5
*Tip: alegere unică (scenariu)*

Un plugin pe `Update` al `rcm_commercialoffer` trebuie să compare vechea valoare a `rcm_discountpercent` cu cea nouă. Utilizatorul modifică doar `rcm_amount`. Pluginul trebuie să ruleze doar când se modifică discountul. Ce configurație minimizează execuțiile și apelurile?

- A. Step fără filtering attributes; `Retrieve` al înregistrării în plugin
- B. Filtering attribute `rcm_discountpercent`; pre-image cu coloana `rcm_discountpercent`
- C. Filtering attribute `rcm_amount`; post-image cu toate coloanele
- D. Step async fără image; `RetrieveMultiple` pe istoric

---

## Întrebarea 6
*Tip: serie "Soluția îndeplinește obiectivul?"*

Creezi un Custom API `rcm_GetCandidateScore` care returnează scorul calculat al unui candidat, fără nicio modificare de date. Trebuie să poată fi apelat cu HTTP GET din Web API.

Soluție: setezi **Is Function = true**, binding **Entity** pe `rcm_candidate` și un response property `Score` de tip Integer.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 7
*Tip: serie "Soluția îndeplinește obiectivul?"*

Același obiectiv ca la întrebarea 6.

Soluție: setezi **Is Function = false** și **Is Private = true**.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 8
*Tip: ordonare pași*

Creezi de la zero un Custom API cu logică în C#. Pune pașii în ordine.

1. Creezi request parameter-ul `ApplicationId` și response property-ul `ApprovalStatus`
2. Scrii clasa `IPlugin` și compilezi assembly-ul `net462`
3. Înregistrezi assembly-ul cu Plugin Registration Tool
4. Creezi Custom API-ul și setezi Plugin Type la clasa ta
5. Apelezi `POST /api/data/v9.2/rcm_ApproveApplication` pentru test

---

## Întrebarea 9
*Tip: alegere unică (scenariu)*

Un Custom API trebuie să respecte privilegiile utilizatorului care îl apelează: dacă userul nu are Write pe `rcm_application`, operația trebuie să eșueze. În plugin, cum obții `IOrganizationService`?

- A. `factory.CreateOrganizationService(null)`
- B. `factory.CreateOrganizationService(context.UserId)`
- C. Creezi un `ServiceClient` cu client secret în plugin
- D. `new OrganizationServiceProxy(...)` cu credențialele adminului

---

## Întrebarea 10
*Tip: Da/Nu pentru 3 afirmații*

1. `ExecuteMultipleRequest` execută toate requesturile într-o singură tranzacție; dacă unul eșuează, toate sunt anulate.
2. Un plugin sincron care depășește 2 minute de execuție este oprit de sandbox și operația eșuează.
3. Power Platform request limits (alocarea pe 24 de ore) și service protection API limits sunt același mecanism.

---

## Întrebarea 11
*Tip: alegere unică (scenariu)*

Un sistem extern sincronizează candidați. Fiecare candidat are un `rcm_externalid` unic, definit ca alternate key. Jobul poate fi rerulat după un eșec la jumătate. Ce request Web API garantează că rerularea nu produce duplicate?

- A. `POST /rcm_candidates` cu `rcm_externalid` în body
- B. `PATCH /rcm_candidates(rcm_externalid='EXT-001')` fără headere `If-Match`/`If-None-Match`
- C. `PATCH /rcm_candidates(rcm_externalid='EXT-001')` cu `If-None-Match: *`
- D. `PUT /rcm_candidates(rcm_externalid='EXT-001')/rcm_name`

---

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ*

Un handler `DelegatingHandler` implementează retry pentru Web API. Pentru care DOUĂ coduri HTTP este potrivită reîncercarea automată?

- A. 400 Bad Request
- B. 403 Forbidden
- C. 429 Too Many Requests
- D. 503 Service Unavailable
- E. 404 Not Found

---

## Întrebarea 13
*Tip: alegere unică (scenariu)*

Trei operații (update aplicație, create cerere de aprobare, update candidat) trebuie efectuate dintr-un client extern ca **tot sau nimic**, într-un singur apel, fără a scrie un plugin. Ce folosești?

- A. `ExecuteMultipleRequest` cu `ContinueOnError = false`
- B. `ExecuteTransactionRequest`
- C. Trei apeluri `UpdateAsync` secvențiale cu try/catch
- D. `UpsertMultipleRequest`

---

## Întrebarea 14
*Tip: alegere unică (scenariu)*

Un plugin înregistrat pe Update `rcm_candidate` face `service.Update()` pe același candidat. După deployment, utilizatorii primesc o eroare legată de o buclă infinită. Care este cea mai bună corecție?

- A. Mărești limita `MaxDepth` a organizației
- B. Muti pluginul în PreOperation și setezi valoarea direct în `Target`, eliminând `service.Update()`
- C. Faci pluginul asincron
- D. Adaugi `Thread.Sleep` pentru a evita concurența

---

## Întrebarea 15
*Tip: alegere unică (scenariu)*

O Azure Function procesează mesaje Service Bus publicate de Dataverse și scrie în Dataverse. Uneori, după un 429, mesajul e reprocesat și apar înregistrări `rcm_approvalrequest` duplicate. Ce rezolvă problema la rădăcină?

- A. Dezactivezi retry-ul din Function
- B. Faci consumatorul idempotent (ex. Upsert pe o alternate key derivată din ID-ul mesajului sau verificarea `CorrelationId`)
- C. Măreşti `MaxDeliveryCount` al cozii
- D. Treci step-ul Dataverse pe sincron

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**
`Retry-After` indică timpul minim de așteptare, iar reducerea paralelismului previne noi erori.
- A: agravează throttling-ul.
- C: 429 nu are legătură cu tokenul (aceea ar fi 401).
- D: Organization Service are aceleași limite, raportate ca fault-uri.
</details>

<details><summary>Întrebarea 2</summary>

**[1] 6.000 · [2] 20 de minute · [3] 52.**
Valorile sunt cele documentate la data redactării (verifică în documentație). Cele 2 minute sunt timeout-ul pluginurilor, iar cele 24 de ore aparțin Power Platform request limits.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: A, C.**
Fără affinity cookie, requesturile se distribuie pe mai multe web servere, iar limitele sunt per server. DOP-ul recomandat vine din headerul `x-ms-dop-hint`.
- B: un singur batch nu poate avea peste 1000 de requesturi și nu ocolește limitele.
- D: fără retry, jobul eșuează la primul 429.
- E: e costisitor (autentificare, conexiuni); un `ServiceClient` se reutilizează sau se clonează.
</details>

<details><summary>Întrebarea 4</summary>

**[1] `OrganizationServiceFault` · [2] `ErrorDetails`.**
Durata de așteptare este în `ErrorDetails["Retry-After"]` ca `TimeSpan`. `InvalidPluginExecutionException` se aruncă din plugin, iar `HttpRequestException` aparține de HttpClient.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B.**
Filtering attribute-ul împiedică execuția când se schimbă doar `rcm_amount`. Pre-image-ul dă vechea valoare fără `Retrieve`, iar noua valoare e în `Target`.
- A: execută pluginul la orice update și face un apel în plus.
- C: filtrează pe coloana greșită.
- D: varianta async fără image nu are vechea valoare.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: A (Da).**
Function = GET, fără efecte secundare, cu cel puțin un response property. Binding-ul Entity e valid: `GET .../rcm_candidates(<id>)/Microsoft.Dynamics.CRM.rcm_GetCandidateScore()`.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B (Nu).**
Is Function = false înseamnă Action, adică POST, nu GET. Is Private doar ascunde API-ul din metadata.
</details>

<details><summary>Întrebarea 8</summary>

**Ordine: 2 → 3 → 4 → 1 → 5.**
Plugin type-ul trebuie să existe (assembly înregistrat) ca să-l poți selecta pe Custom API. Parametrii se creează după Custom API, pentru că referă Custom API-ul părinte. Testul vine la final. Variantă acceptată: 4 și 1 înainte de 2–3, cu setarea Plugin Type ulterior; ordinea dată e cea mai directă.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: B.**
Cu `context.UserId`, operațiile respectă privilegiile utilizatorului (sau ale userului configurat pe step).
- A: `null` = SYSTEM, ocolește securitatea.
- C: în plugin nu creezi `ServiceClient`; în plus, secretul în cod e o vulnerabilitate.
- D: `OrganizationServiceProxy` e învechit și nu se folosește în plugin.
</details>

<details><summary>Întrebarea 10</summary>

1. **Nu**: `ExecuteMultiple` nu e tranzacțional; pentru atomicitate se folosește `ExecuteTransactionRequest`.
2. **Da**: timeout-ul sandbox e de 2 minute.
3. **Nu**: request limits sunt alocări pe 24 h legate de licență; service protection limits sunt pe 5 minute și protejează platforma.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.**
PATCH pe alternate key fără headere condiționale = **Upsert**: creează dacă nu există, actualizează dacă există.
- A: POST creează mereu (sau dă eroare de duplicate key).
- C: `If-None-Match: *` blochează update-ul (doar create), deci rerularea dă eroare 412.
- D: PUT pe o singură proprietate actualizează doar o coloană a unei înregistrări existente.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: C, D.**
429 (service protection, cu `Retry-After`) și 503 (indisponibilitate tranzitorie) sunt erori tranzitorii. 400, 403 și 404 sunt erori permanente; reîncercarea produce același rezultat.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**
`ExecuteTransactionRequest` execută toate requesturile într-o tranzacție (max 1000).
- A: `ContinueOnError = false` oprește execuția la prima eroare, dar nu anulează ce s-a executat deja.
- C: secvența nu e atomică.
- D: `UpsertMultiple` lucrează pe o singură tabelă și nu acoperă operații mixte.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**
Setarea în `Target` în PreOperation elimină apelul care redeclanșează pluginul. Verificarea `Depth` e doar o plasă de siguranță.
- A: mărirea limitei ascunde bug-ul.
- C: varianta async tot buclează, doar mai lent.
- D: e absurd.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: B.**
Livrarea e at-least-once, deci duplicatele sunt normale și trebuie tratate prin idempotență.
- A: fără retry se pierd mesaje.
- C: mai multe livrări înseamnă mai multe duplicate.
- D: sync blochează utilizatorul și nu elimină duplicatele la consumator.
</details>
