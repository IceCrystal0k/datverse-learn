# Test Ziua 05 — Dataverse Web API și OAuth

> 15 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-05-web-api-oauth.md](../plan-zilnic/ziua-05-web-api-oauth.md)

**Instrucțiuni:** răspunde fără notițe. În întrebări, `<org>` înseamnă URL-ul environment-ului (`https://contoso.crm4.dynamics.com`). Fiecare întrebare dintr-o serie „Soluția îndeplinește obiectivul?” se evaluează independent.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer la Contoso. Un serviciu backend, care rulează noaptea fără niciun utilizator logat, trebuie să creeze înregistrări `rcm_candidate` în Dataverse. Ai creat un app registration cu un client secret, iar serviciul obține token-uri prin client credentials. Apelurile întorc **401 Unauthorized**, deși tokenul este valid și are audiența corectă.

Ce trebuie să faci?

- A. Adaugi permisiunea delegated *Dynamics CRM — user_impersonation* și acorzi admin consent.
- B. Creezi un **application user** în environment pentru acest app registration și îi asignezi un security role potrivit.
- C. Schimbi scope-ul în `https://<org>/user_impersonation`.
- D. Activezi *Allow public client flows* pe app registration.

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ.*

Configurezi Postman desktop să obțină un token **delegated** pentru Dataverse prin *Authorization Code (With PKCE)*, fără client secret, folosind callback-ul `https://oauth.pstmn.io/v1/callback`. Ce DOUĂ configurări sunt necesare în app registration? Fiecare răspuns corect este parte din soluție.

- A. Redirect URI `https://oauth.pstmn.io/v1/callback` pe platforma *Mobile and desktop applications*.
- B. Redirect URI `https://oauth.pstmn.io/v1/callback` pe platforma *Single-page application*.
- C. API permission *Dynamics CRM → user_impersonation* (Delegated).
- D. API permission *Dynamics CRM* de tip Application.
- E. Un client secret introdus în Postman.

## Întrebarea 3
*Tip: completare (hotspot)*

Completează codul care obține un token app-only pentru Dataverse cu MSAL.NET.

```csharp
var app = [ 1 ].Create(clientId)
    .WithClientSecret(secret)
    .WithAuthority(AzureCloudInstance.AzurePublic, tenantId)
    .Build();

var result = await app.[ 2 ](new[] { "[ 3 ]" }).ExecuteAsync();
```

Opțiuni:
- [1]: `PublicClientApplicationBuilder` · `ConfidentialClientApplicationBuilder` · `ManagedIdentityApplicationBuilder` · `DataverseClientBuilder`
- [2]: `AcquireTokenInteractive` · `AcquireTokenSilent` · `AcquireTokenForClient` · `AcquireTokenOnBehalfOf`
- [3]: `https://contoso.crm4.dynamics.com/.default` · `https://contoso.crm4.dynamics.com/user_impersonation` · `https://graph.microsoft.com/.default` · `Dynamics.ReadWrite`

## Întrebarea 4
*Tip: Soluția îndeplinește obiectivul? (seria 4–6, același scenariu)*

**Scenariu:** Un job de sincronizare citește toți candidații activi (aproximativ 23.000) prin Web API. Obiectiv: să primească **toate** înregistrările, în pagini de maximum 1.000.

**Soluție propusă:** Trimiți `GET rcm_candidates?$select=rcm_name,rcm_email&$filter=statecode eq 0` cu headerul `Prefer: odata.maxpagesize=1000` și, cât timp răspunsul conține `@odata.nextLink`, trimiți un GET exact la acel URL.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 5
*Tip: Soluția îndeplinește obiectivul? (seria 4–6)*

**Soluție propusă:** Trimiți `GET rcm_candidates?$select=rcm_name,rcm_email&$filter=statecode eq 0&$top=1000` și repeți cererea cu `$skip=1000`, `$skip=2000` și așa mai departe.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: Soluția îndeplinește obiectivul? (seria 4–6)*

**Soluție propusă:** Trimiți o singură cerere `GET rcm_candidates?$select=rcm_name,rcm_email&$filter=statecode eq 0&$count=true` și citești toate înregistrările din `value`.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 7
*Tip: completare (hotspot)*

Creezi o aplicație `rcm_application` legată de un candidat și un post existente și vrei să primești înregistrarea creată în răspuns. Lookup-ul are schema name `rcm_CandidateId` și logical name `rcm_candidateid`.

```http
POST <org>/api/data/v9.2/rcm_applications?$select=rcm_name
Content-Type: application/json
Prefer: [ 1 ]

{
  "[ 2 ]": "/rcm_candidates(7f1c2a10-0000-0000-0000-000000000001)",
  "rcm_JobOpeningId@odata.bind": "/rcm_jobopenings(9a0b3c20-0000-0000-0000-000000000002)",
  "rcm_stage": 105000000
}
```

Status-ul HTTP de succes așteptat: [ 3 ]

Opțiuni:
- [1]: `return=representation` · `return=minimal` · `odata.maxpagesize=1` · `respond-async`
- [2]: `rcm_CandidateId@odata.bind` · `rcm_candidateid@odata.bind` · `_rcm_candidateid_value` · `rcm_candidateid`
- [3]: `201 Created` · `204 No Content` · `200 OK` · `202 Accepted`

## Întrebarea 8
*Tip: alegere unică*

Un client trimite `PATCH <org>/api/data/v9.2/rcm_candidates(3b2e...)` cu un body valid. GUID-ul nu corespunde niciunei înregistrări. Echipa constată că s-a creat un candidat nou, cu acel GUID. Cerința: dacă înregistrarea nu există, operația trebuie să eșueze.

Ce modifici?

- A. Adaugi headerul `If-None-Match: *`.
- B. Adaugi headerul `If-Match: *`.
- C. Folosești `PUT` în loc de `PATCH`.
- D. Adaugi `Prefer: return=representation`.

## Întrebarea 9
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. Un application user consumă o licență Power Apps la fel ca un utilizator obișnuit. | ○ | ○ |
| S2. Într-un apel delegated, Dataverse aplică security roles ale utilizatorului autentificat, nu ale aplicației. | ○ | ○ |
| S3. Pentru a filtra aplicațiile după candidat se poate folosi `$filter=_rcm_candidateid_value eq <guid>`. | ○ | ○ |

## Întrebarea 10
*Tip: alegere unică*

Integrarea voastră primește intermitent **HTTP 429** de la Dataverse în timpul importurilor mari. Răspunsul conține headerul `Retry-After: 18`.

Ce ar trebui să facă clientul?

- A. Să reîncerce imediat, de maximum 10 ori.
- B. Să aștepte cel puțin 18 secunde înainte de a reîncerca și să reducă numărul de cereri paralele.
- C. Să ceară un token nou, pentru că 429 înseamnă token expirat.
- D. Să treacă pe alt endpoint (`/api/data/v9.1/`), care are limite separate.

## Întrebarea 11
*Tip: ordonare*

Configurezi de la zero autentificarea **app-only** pentru un job de integrare. Aranjează pașii în ordine.

1. Creezi application user-ul în Power Platform admin center pentru app registration și îi asignezi un security role.
2. Înregistrezi aplicația în Microsoft Entra ID (single tenant).
3. Apelezi `GET /api/data/v9.2/WhoAmI` pentru a verifica identitatea.
4. Adaugi un client secret sau un certificat la app registration.
5. Obții un token cu client credentials și scope-ul `https://<org>/.default`.

## Întrebarea 12
*Tip: alegere unică*

Un client Web API afișează statusul candidatului ca număr (`105000001`). Utilizatorii vor eticheta („Screening”), în limba utilizatorului, fără ca aplicația să mențină propriul mapping.

Ce faci?

- A. Adaugi `$expand=rcm_status`.
- B. Trimiți headerul `Prefer: odata.include-annotations="OData.Community.Display.V1.FormattedValue"` și citești `rcm_status@OData.Community.Display.V1.FormattedValue`.
- C. Folosești `$select=rcm_status_label`.
- D. Interoghezi tabela `stringmap` la fiecare cerere și faci join în client.

## Întrebarea 13
*Tip: alegere multiplă — Alege DOUĂ.*

Echipa vrea să elimine riscul ca secretul aplicației de integrare să ajungă în repository. Care DOUĂ practici sunt potrivite? Fiecare răspuns corect este o soluție completă pentru contextul respectiv.

- A. În dezvoltare locală, stochezi secretul cu `dotnet user-secrets`.
- B. Pui secretul în `appsettings.json` și adaugi fișierul în `.gitignore` după primul commit.
- C. Pentru un serviciu care rulează în Azure, folosești managed identity sau un certificat din Key Vault în locul unui client secret.
- D. Codifici secretul în Base64 în cod.
- E. Trimiți secretul echipei pe chat și îl introduce fiecare în cod.

## Întrebarea 14
*Tip: alegere unică*

Un job app-only trebuie să creeze înregistrări **în numele** unui anumit recruiter, astfel încât securitatea acestuia să fie respectată și înregistrările să apară create de el. Nu vrei ca jobul să facă login interactiv.

Ce folosești?

- A. Trimiți headerul `CallerObjectId` cu object ID-ul utilizatorului din Entra, iar application user-ul are privilegiul *Act on Behalf of Another User*.
- B. Schimbi grant-ul în Authorization Code.
- C. Pui UPN-ul utilizatorului în claim-ul `scp` al tokenului.
- D. Dai application user-ului rolul System Administrator.

## Întrebarea 15
*Tip: completare (hotspot)*

Completează interogarea care întoarce primele 10 aplicații cu statusul *Pending* (`105000000`), ordonate descrescător după data creării, împreună cu numele și emailul candidatului.

```http
GET <org>/api/data/v9.2/rcm_applications?$select=rcm_name,createdon
  &$filter=[ 1 ] eq 105000000
  &$orderby=createdon [ 2 ]
  &$top=10
  &$expand=[ 3 ]($select=rcm_name,rcm_email)
```

Opțiuni:
- [1]: `rcm_approvalstatus` · `rcm_ApprovalStatus` · `Approval Status` · `_rcm_approvalstatus_value`
- [2]: `desc` · `descending` · `DESC NULLS LAST` · `-1`
- [3]: `rcm_CandidateId` · `rcm_candidateid` · `_rcm_candidateid_value` · `rcm_candidates`

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**

Pentru S2S, Dataverse mapează aplicația pe un application user, iar fără el (și fără rol) cererile sunt respinse.

- A — permisiunea delegated nu se folosește în client credentials.
- C — scope-ul `user_impersonation` nu e valid pentru client credentials, unde se folosește `/.default`.
- D — *Allow public client flows* privește fluxurile publice (device code, ROPC), nu S2S.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A, C.**

Platforma *Mobile and desktop* permite răscumpărarea codului fără secret (public client + PKCE). Permisiunea delegated `user_impersonation` este necesară pentru acces delegated la Dataverse.

- B — SPA cere cereri cross-origin din browser (AADSTS9002327 din Postman desktop).
- D — Dynamics CRM nu oferă permisiuni de tip Application.
- E — scenariul cere explicit fluxul fără secret.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: [1] `ConfidentialClientApplicationBuilder`, [2] `AcquireTokenForClient`, [3] `https://contoso.crm4.dynamics.com/.default`.**

- [1] Aplicația are secret, deci e confidential client. `PublicClientApplicationBuilder` nu are `WithClientSecret`, `ManagedIdentityApplicationBuilder` e pentru resurse Azure, iar `DataverseClientBuilder` nu există.
- [2] `AcquireTokenForClient` implementează client credentials. `Interactive` și `Silent` sunt fluxuri cu utilizator, iar `OnBehalfOf` cere un token de utilizator primit de un API.
- [3] Client credentials cere `/.default` pe resursa Dataverse. `user_impersonation` e delegated, Graph e altă resursă, iar `Dynamics.ReadWrite` nu există.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: A (Da).**

Acesta este mecanismul corect de paginare: `odata.maxpagesize` plus `@odata.nextLink` urmat neschimbat.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B (Nu).**

Dataverse Web API **nu suportă `$skip`**. Paginarea se face prin `@odata.nextLink`, care conține un paging cookie. În plus, `$top` limitează rezultatul total și nu generează pagini.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: B (Nu).**

Fără paginare, o cerere întoarce cel mult 5.000 de înregistrări, iar `@odata.count` este limitat tot la 5.000. Nu primești toate cele 23.000 și nu respecți nici limita de 1.000 pe pagină.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: [1] `return=representation`, [2] `rcm_CandidateId@odata.bind`, [3] `201 Created`.**

- [1] `return=representation` face ca răspunsul să conțină înregistrarea. `return=minimal` este comportamentul implicit (204), `maxpagesize` se aplică interogărilor, iar `respond-async` nu e potrivit aici.
- [2] Binding-ul folosește **navigation property**-ul (case-sensitive, aici `rcm_CandidateId`). Logical name-ul și `_value` nu sunt acceptate pentru bind.
- [3] Cu `return=representation`, crearea întoarce 201 cu body. Fără acest header ar întoarce 204 cu `OData-EntityId`.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.**

`If-Match: *` cere ca resursa să existe. Altfel cererea eșuează (404/412) și nu se face upsert.

- A — `If-None-Match: *` face invers: previne **update-ul** și permite doar crearea.
- C — PUT actualizează o singură proprietate și nu rezolvă problema.
- D — doar returnează body-ul.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: S1 Nu, S2 Da, S3 Da.**

- S1: application users nu necesită licență.
- S2: în fluxul delegated, identitatea în Dataverse este utilizatorul.
- S3: lookup-urile se filtrează prin proprietatea `_<logical>_value`.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**

429 înseamnă că s-au atins service protection limits. Clientul respectă `Retry-After` și reduce presiunea.

- A — reîncercarea imediată agravează problema.
- C — tokenul nu e cauza. Un token expirat dă 401.
- D — limitele nu depind de versiunea endpoint-ului.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: 2 → 4 → 1 → 5 → 3.**

Application user-ul cere ca app registration-ul să existe, iar secretul se poate adăuga înainte sau după crearea application user-ului. Ordinea dată este cea logică: identitate, credential, mapare în Dataverse, token, verificare. Tokenul poate fi obținut și înainte de pasul 1, dar Dataverse l-ar respinge, deci verificarea are sens doar la final.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**

Adnotarea FormattedValue întoarce eticheta localizată în limba utilizatorului.

- A — `$expand` se aplică navigation properties, nu choice-urilor.
- C — `rcm_status_label` nu există.
- D — interogarea `stringmap` duplică logica platformei și e ineficientă.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A, C.**

- A — user-secrets stochează secretul în afara repository-ului pentru dezvoltare locală.
- C — managed identity sau un certificat din Key Vault elimină secretul partajat în Azure.
- B — după primul commit, secretul e deja în istoria Git.
- D — Base64 nu e criptare.
- E — secretul ajunge în cod și pe chat.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: A.**

Impersonarea prin `CallerObjectId`, cu privilegiul *Act on Behalf of Another User*, execută operația în contextul de securitate al utilizatorului.

- B — Authorization Code cere login interactiv.
- C — claim-urile tokenului nu pot fi manipulate de client.
- D — System Administrator nu respectă securitatea recruiterului și încalcă least privilege.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: [1] `rcm_approvalstatus`, [2] `desc`, [3] `rcm_CandidateId`.**

- [1] `$filter` folosește logical name-ul coloanei choice. `rcm_ApprovalStatus` este schema name-ul, `Approval Status` display name-ul, iar `_..._value` se folosește doar la lookup-uri.
- [2] OData acceptă doar `asc`/`desc`.
- [3] `$expand` folosește navigation property-ul (case-sensitive). `rcm_candidateid` este logical name-ul coloanei, `_value` este o proprietate scalară, iar `rcm_candidates` este un entity set.
</details>
