# Test Ziua 08 — Dataverse SDK și Organization Service

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-08-sdk-organization-service.md](../plan-zilnic/ziua-08-sdk-organization-service.md)

**Instrucțiuni:** răspunde fără documentație. La întrebările cu cod, presupune că `svc` este un `ServiceClient` conectat. Întrebările din seria „Soluția îndeplinește obiectivul?” se evaluează independent.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Construiești un serviciu Windows pe .NET 10 care sincronizează candidați noaptea, fără interacțiune umană. Ce combinație alegi?

- A. `CrmServiceClient` cu `AuthType=OAuth` și utilizatorul tău.
- B. `ServiceClient` cu `AuthType=ClientSecret` (sau `Certificate`) și un Application User în environment, cu rol de securitate.
- C. `ServiceClient` cu `AuthType=OAuth` și `LoginPrompt=Always`.
- D. `HttpClient` cu basic authentication (utilizator și parolă).

## Întrebarea 2
*Tip: hotspot / completare*

Completează bucla de paginare:

```csharp
var q = new QueryExpression("rcm_candidate")
{
    ColumnSet = new ColumnSet("rcm_name"),
    PageInfo = new PagingInfo { Count = 500, PageNumber = 1 }
};
q.AddOrder("rcm_candidateid", OrderType.Ascending);
while (true)
{
    var page = svc.RetrieveMultiple(q);
    Process(page.Entities);
    if (![1]) break;
    q.PageInfo.PageNumber[2];
    q.PageInfo.PagingCookie = [3];
}
```

- [1]: `page.TotalRecordCountLimitExceeded` | `page.MoreRecords` | `page.Entities.Any()`
- [2]: `++` | `= 1` | `+= 500`
- [3]: `page.PagingCookie` | `null` | `q.PageInfo.PagingCookie`

## Întrebarea 3
*Tip: alegere unică*

Trebuie să afișezi numărul de aplicații pentru fiecare job opening, calculat pe server. Ce API de interogare folosești?

- A. QueryByAttribute
- B. QueryExpression cu `LinkEntity`
- C. FetchXML cu `aggregate="true"` și `groupby`
- D. LINQ cu `GroupBy` pe `OrganizationServiceContext`

## Întrebarea 4
*Tip: serie Da/Nu — scenariul 1 din 3*

Importul a 200 de înregistrări `rcm_application` împreună cu actualizarea statusului candidaților trebuie să fie **atomic**: dacă o operație eșuează, nimic nu se salvează.

**Soluția propusă:** `ExecuteMultipleRequest` cu `ContinueOnError = false`.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 5
*Tip: serie Da/Nu — scenariul 2 din 3*

Același scenariu ca la întrebarea 4.

**Soluția propusă:** `ExecuteTransactionRequest` care conține toate cele 200 de `CreateRequest` și `UpdateRequest`-urile aferente.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: serie Da/Nu — scenariul 3 din 3*

Același scenariu ca la întrebarea 4.

**Soluția propusă:** un `CreateMultipleRequest` pentru aplicații, urmat de un `UpdateMultipleRequest` separat pentru candidați.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 7
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. Limitele de service protection se aplică per utilizator, inclusiv pentru application users. | ☐ | ☐ |
| S2. `CreateMultiple` ocolește pluginurile înregistrate pe Create, pentru performanță. | ☐ | ☐ |
| S3. Web API și Organization Service trec prin același event pipeline și aceleași verificări de securitate. | ☐ | ☐ |

## Întrebarea 8
*Tip: alegere multiplă — Alege TREI.*

Un job de import primește frecvent erori de service protection. Ce acțiuni reduc problema? Fiecare răspuns corect reprezintă o parte din soluție.

- A. Respecți valoarea `Retry-After` înainte de a reîncerca.
- B. Reduci numărul de cereri paralele.
- C. Folosești `CreateMultiple`/`UpdateMultiple` în loc de cereri individuale.
- D. Reîncerci imediat, în buclă, până reușește.
- E. Treci de pe SDK pe Web API, care nu are limite.

## Întrebarea 9
*Tip: alegere unică*

Care este limita implicită de înregistrări întoarse de un singur `RetrieveMultiple` pentru o tabelă standard, fără să setezi `PageInfo.Count`?

- A. 500
- B. 1.000
- C. 5.000
- D. 50.000

## Întrebarea 10
*Tip: ordonare*

Aranjează pașii pentru a folosi clase early-bound într-o aplicație console:

1. Scrii query-uri LINQ pe `RecruitmentContext` (de ex. `rcm_CandidateSet`).
2. Te autentifici cu `pac auth create` la RCM-DEV.
3. Rulezi `pac modelbuilder build` cu `--entitynamesfilter` și `--serviceContextName`.
4. Adaugi fișierele generate în proiect și compilezi.
5. După o schimbare de schemă, regenerezi clasele.

## Întrebarea 11
*Tip: alegere unică*

Ce face următorul cod?

```csharp
var req = new RetrieveRequest
{
    Target = new EntityReference("rcm_candidate", "rcm_email", "ana@example.com"),
    ColumnSet = new ColumnSet("rcm_name")
};
var e = ((RetrieveResponse)svc.Execute(req)).Entity;
```

- A. Aruncă excepție: `EntityReference` cere un Guid.
- B. Citește candidatul folosind alternate key-ul `rcm_email`.
- C. Face un RetrieveMultiple cu filtru pe `rcm_email` și întoarce primul rezultat.
- D. Creează candidatul, dacă nu există.

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ.*

În ce situații alegi Web API în locul SDK-ului .NET? Fiecare răspuns corect reprezintă o soluție completă.

- A. Integrare scrisă în Python sau Node.js.
- B. Plugin C# care trebuie să creeze înregistrări înrudite.
- C. Cod JavaScript într-un formular model-driven.
- D. Serviciu .NET 10 care are nevoie de early-bound types.

## Întrebarea 13
*Tip: alegere unică*

`ExecuteMultipleRequest` are `Settings.ReturnResponses = false` și `ContinueOnError = true`. După execuție, ce conține `ExecuteMultipleResponse.Responses`?

- A. Toate răspunsurile, câte unul pentru fiecare cerere.
- B. Doar elementele pentru cererile care au eșuat (cu `Fault`).
- C. Nimic: colecția e mereu goală.
- D. Doar primul răspuns.

## Întrebarea 14
*Tip: alegere unică*

Un client .NET primește `FaultException<OrganizationServiceFault>` cu codul `-2147015902`. Ce înseamnă și ce faci?

- A. Lipsă privilegii; adaugi rolul.
- B. S-a depășit limita de număr de cereri în fereastra de 5 minute; aștepți `Retry-After` din `ErrorDetails` și reîncerci.
- C. Deadlock SQL; reîncerci imediat.
- D. Timeout de plugin de 2 minute; optimizezi pluginul.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**

Un serviciu fără om folosește autentificare app-only (S2S), cu un Application User care are rol de securitate. `ServiceClient` este clientul modern pentru .NET 10.

- A: `CrmServiceClient` este vechi (doar .NET Framework), iar OAuth interactiv nu merge nesupravegheat.
- C: cere interacțiune umană.
- D: basic authentication (WS-Trust/Office365) nu mai e suportată.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: [1] `page.MoreRecords`, [2] `++`, [3] `page.PagingCookie`.**

`MoreRecords` indică dacă mai există pagini. Numărul paginii crește cu 1 (nu cu numărul de rânduri), iar cookie-ul vine din rezultatul paginii curente. `TotalRecordCountLimitExceeded` se referă la numărarea totală, nu la paginare.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: C.**

Agregările server-side (count + groupby) se fac cu FetchXML.

- A: QueryByAttribute face doar egalitate.
- B: QueryExpression nu face agregări.
- D: LINQ pentru Dataverse nu suportă `GroupBy` server-side complet.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B (Nu).**

`ExecuteMultiple` nu e tranzacțional. Cu `ContinueOnError = false` se oprește la prima eroare, dar cererile deja executate **rămân** salvate.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: A (Da).**

`ExecuteTransactionRequest` rulează totul într-o tranzacție. Limita este de 1.000 de cereri, iar 200 + update-urile aferente se încadrează (cu condiția să nu depășească 1.000).
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: B (Nu).**

Sunt două apeluri separate, fiecare cu tranzacția lui. Dacă al doilea eșuează, aplicațiile create de primul rămân.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: S1 Da, S2 Nu, S3 Da.**

- S1: limitele sunt per utilizator (și per server web).
- S2: bulk operations nu ocolesc pipeline-ul. Pluginurile de pe Create/Update rulează, iar pentru performanță poți înregistra pluginuri direct pe CreateMultiple.
- S3: SDK și Web API sunt două fațade peste același motor.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: A, B, C.**

- D: retry imediat agravează problema și prelungește blocarea.
- E: Web API are aceleași limite (HTTP 429).
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: C (5.000).**

500 și 1.000 sunt distractori. 50.000 este ordinul de mărime al limitei pentru agregările FetchXML, nu pentru paginare.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: 2 → 3 → 4 → 1 → 5.**

Generatorul folosește conexiunea `pac auth` activă. După generare, incluzi codul, îl folosești, iar la schimbări de schemă regenerezi.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.**

`EntityReference` are un constructor cu (logicalName, keyName, keyValue) pentru alternate keys.

- A: Guid-ul nu e obligatoriu.
- C: platforma face lookup direct pe cheie, nu un RetrieveMultiple al tău.
- D: crearea „dacă nu există” se face cu `UpsertRequest`, nu cu Retrieve.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A, C.**

Web API e independent de limbaj, iar JS din formular folosește `Xrm.WebApi` (peste Web API).

- B: pluginul folosește `IOrganizationService` din context.
- D: early-bound este o facilitate a SDK-ului .NET.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**

Cu `ReturnResponses = false`, colecția conține doar elementele cu eroare. Așa știi ce cereri trebuie reluate.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**

`-2147015902` (`0x80072322`) înseamnă „Number of requests exceeded the limit”. Faci retry după intervalul din `Retry-After`.

- A: lipsa privilegiilor are alt cod.
- C: nici deadlock-ul nu folosește acest cod, iar retry-ul imediat e greșit.
- D: timeout-ul de plugin are alt mesaj.
</details>
