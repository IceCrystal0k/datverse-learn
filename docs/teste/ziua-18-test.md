# Test Ziua 18 — Azure Functions și Managed Identity

> 15 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-18-azure-functions.md](../plan-zilnic/ziua-18-azure-functions.md)

**Instrucțiuni:** răspunde fără documentație. La „Alege DOUĂ/TREI” se punctează doar combinația completă. Seriile „Soluția îndeplinește obiectivul?” se evaluează independent. Notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: completare (CLI) — alege opțiunea pentru fiecare spațiu*

Creezi un proiect Azure Functions pentru .NET 10 în modelul suportat pe termen lung:

```powershell
func init RecruitmentCrm.Functions --worker-runtime [1] --target-framework [2]
```

[1]: A. `dotnet` · B. `dotnet-isolated` · C. `csharp` · D. `node`

[2]: A. `net10.0` · B. `netcoreapp10` · C. `v4` · D. `net462`

---

## Întrebarea 2
*Tip: alegere unică (scenariu)*

Contoso vrea ca o Azure Function să actualizeze rânduri în Dataverse **fără niciun secret** stocat în cod, app settings sau Key Vault. Funcția și environment-ul Power Platform sunt în același tenant. Ce faci?

A. Creezi un app registration cu client secret și îl pui în app settings
B. Activezi system-assigned managed identity, creezi un application user cu appId-ul identității și îi atribui un security role
C. Activezi Easy Auth pe Function App
D. Folosești function key-ul ca parolă pentru Dataverse

---

## Întrebarea 3
*Tip: alegere unică*

Care expresie NCRONTAB rulează un timer trigger **la fiecare 15 minute**?

A. `*/15 * * * *`
B. `0 */15 * * * *`
C. `15 * * * * *`
D. `0 0 */15 * * *`

---

## Întrebarea 4
*Tip: Da/Nu pentru 3 afirmații*

1. `local.settings.json` este publicat automat în Azure ca App settings la `func azure functionapp publish`.
2. La rularea locală cu `func start`, cheile de autorizare (function keys) nu sunt verificate.
3. Un timer trigger folosește storage-ul din `AzureWebJobsStorage` pentru a garanta că o execuție programată rulează pe o singură instanță.

---

## Întrebarea 5
*Tip: alegere unică (scenariu)*

Fabrikam construiește o aplicație serverless nouă, cu scale to zero, care trebuie să acceseze resurse dintr-un VNet și să evite cold start-ul pentru o funcție critică, plătind doar pentru ce folosește în rest. Ce plan alegi?

A. Consumption (Linux)
B. Flex Consumption, cu always ready instances pentru funcția critică
C. Dedicated App Service plan cu o singură instanță
D. Consumption (Windows)

---

## Întrebarea 6
*Tip: serie „Soluția îndeplinește obiectivul?” (1/3)*

Obiectiv: un custom connector trebuie să apeleze funcția `VerifyCandidate` doar cu un token Microsoft Entra valid, validat **înainte** ca codul funcției să ruleze.

Soluție: setezi `AuthorizationLevel.Function` și distribui function key-ul către echipa care deține connectorul.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 7
*Tip: serie „Soluția îndeplinește obiectivul?” (2/3)*

Același obiectiv ca la întrebarea 6.

Soluție: configurezi App Service Authentication (Easy Auth) cu provider-ul Microsoft, *Require authentication* și răspuns **HTTP 401** pentru cereri neautentificate.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 8
*Tip: serie „Soluția îndeplinește obiectivul?” (3/3)*

Același obiectiv ca la întrebarea 6.

Soluție: în codul funcției citești header-ul `Authorization` și verifici că începe cu `Bearer `.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 9
*Tip: completare (C#) — alege opțiunea pentru fiecare spațiu*

```csharp
var credential = new [1]();
var client = new ServiceClient(
    new Uri("https://contoso.crm4.dynamics.com"),
    async uri => (await credential.GetTokenAsync(
        new TokenRequestContext(new[] { "[2]" }), default)).Token,
    useUniqueInstance: true);
```

[1]: A. `ClientSecretCredential` · B. `DefaultAzureCredential` · C. `UsernamePasswordCredential` · D. `InteractiveBrowserCredential`

[2]: A. `https://contoso.crm4.dynamics.com/.default` · B. `https://graph.microsoft.com/.default` · C. `user_impersonation` · D. `api://contoso/.default`

---

## Întrebarea 10
*Tip: ordonare*

Ordonează pașii pentru ca o Function App să acceseze Dataverse prin managed identity:

1. Atribui un security role application user-ului.
2. Activezi system-assigned managed identity pe Function App.
3. Afli Application ID-ul service principal-ului identității (Enterprise applications / `az ad sp show`).
4. Creezi application user-ul în Power Platform admin center cu acel Application ID.
5. Publici codul care folosește `DefaultAzureCredential`.

---

## Întrebarea 11
*Tip: alegere multiplă — Alege DOUĂ*

Function App-ul are setarea `ExternalApi__ApiKey = @Microsoft.KeyVault(VaultName=kv-rcm;SecretName=external-api-key)`, dar în portal referința apare *not resolved*. Care sunt cauze probabile? Alege DOUĂ.

A. Managed identity a Function App-ului nu are rolul *Key Vault Secrets User* pe vault.
B. Managed identity nu este activată pe Function App.
C. Lipsește pachetul NuGet `Azure.Security.KeyVault.Secrets` din proiect.
D. Funcția are `AuthorizationLevel.Function`.
E. Application Insights nu este configurat.

---

## Întrebarea 12
*Tip: alegere unică*

O funcție HTTP generează un raport care durează 6–8 minute. Clienții primesc eroare de timeout după aproximativ 4 minute, deși `functionTimeout` este setat la 30 de minute pe Flex Consumption. Ce recomanzi?

A. Mărești `functionTimeout` la 60 de minute
B. Treci pe planul Premium
C. Funcția HTTP pune cererea într-o coadă și răspunde imediat (202), iar procesarea se face de o funcție declanșată de coadă (sau Durable Functions)
D. Treci pe Consumption (Windows)

---

## Întrebarea 13
*Tip: alegere unică*

Care este diferența principală între system-assigned și user-assigned managed identity?

A. System-assigned suportă doar Key Vault
B. System-assigned este legată de ciclul de viață al resursei; user-assigned este o resursă separată, care poate fi atribuită mai multor resurse
C. User-assigned necesită client secret
D. Doar user-assigned poate fi application user în Dataverse

---

## Întrebarea 14
*Tip: alegere multiplă — Alege DOUĂ*

Care afirmații despre modelul isolated worker sunt corecte? Alege DOUĂ.

A. Codul rulează într-un proces separat de host-ul Functions, deci poți alege versiunea .NET independent.
B. Este necesar pentru .NET 10; modelul in-process nu mai este suportat.
C. Nu suportă dependency injection.
D. Funcționează doar pe planul Premium.
E. Necesită .NET Framework 4.6.2.

---

## Întrebarea 15
*Tip: alegere unică (scenariu)*

Local, `DefaultAzureCredential` funcționează și funcția scrie în Dataverse. După deploy, apelurile către Dataverse întorc eroare că utilizatorul nu există în organizație. Ce lipsește cel mai probabil?

A. `az login` pe server
B. Application user-ul pentru managed identity a Function App-ului în environment-ul Dataverse
C. Pachetul `Microsoft.Identity.Client`
D. Easy Auth

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: [1] B (`dotnet-isolated`), [2] A (`net10.0`).**
`dotnet` înseamnă in-process (retras); `csharp` e limbajul, nu worker runtime-ul în această comandă; `node` e alt limbaj. `v4` e versiunea runtime-ului Functions, nu TFM; `net462` e pentru pluginuri.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: B.**
Managed identity + application user = zero secrete gestionate de tine.
- A: introduce un secret.
- C: Easy Auth protejează apelurile **către** funcție, nu apelurile funcției către Dataverse.
- D: function key-ul nu este o identitate Entra.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: B.**
NCRONTAB are 6 câmpuri: secundă, minut, oră, zi, lună, zi a săptămânii. `0 */15 * * * *` = secunda 0, la fiecare 15 minute.
- A: are 5 câmpuri (format cron clasic) — nu e formatul corect aici.
- C: la secunda 15 a fiecărui minut.
- D: la fiecare 15 ore (orele 0 și 15).
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: 1 – Nu, 2 – Da, 3 – Da.**
`local.settings.json` e doar local (setările se publică explicit, de ex. `--publish-local-settings`, ceea ce nu e recomandat pentru secrete). Local, autorizarea prin chei e dezactivată. Timer-ul folosește lock în storage.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B.**
Flex Consumption: serverless, VNet integration, always ready instances pentru latență mică.
- A: legacy, fără VNet, retragere anunțată.
- C: fără scale to zero; plătești instanța permanent.
- D: fără VNet integration.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.**
Function key-ul este secret partajat, nu un token Entra.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: Da.**
Easy Auth validează token-ul la nivel de platformă înainte să ajungă cererea la cod.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: Nu.**
Verificarea prefixului nu validează semnătura, emitentul, audiența sau expirarea; și se face în cod, nu înainte.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: [1] B (`DefaultAzureCredential`), [2] A (`https://contoso.crm4.dynamics.com/.default`).**
`DefaultAzureCredential` folosește MI în Azure și Azure CLI local. Scope-ul Dataverse este URL-ul organizației + `/.default`.
- ClientSecret necesită secret; UsernamePassword este nesigur și incompatibil cu MFA; InteractiveBrowser nu merge pe server.
- Graph este alt resource; `user_impersonation` e un scope delegat fără resource; `api://contoso` nu este Dataverse.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: 2 → 3 → 4 → 1 → 5.**
Identitatea trebuie să existe înainte să-i afli appId-ul; application user-ul se creează, apoi primește rolul; codul publicat poate rula oricând, dar va funcționa doar după ce accesul e configurat (ordinea logică pune deploy-ul la final).
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: A, B.**
Platforma rezolvă referința cu identitatea aplicației; fără MI sau fără rol, rezolvarea eșuează.
- C: Key Vault references nu necesită SDK în cod.
- D, E: irelevante.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: C.**
HTTP trigger-ele au limita de ~230 s impusă de load balancer, indiferent de `functionTimeout` sau plan. Pattern-ul async (coadă / Durable) e soluția.
- A, B, D: nu schimbă limita HTTP.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**
- A: ambele pot accesa orice resursă care suportă autentificare Entra.
- C: niciuna nu necesită secret.
- D: ambele au service principal cu appId → ambele pot deveni application user.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: A, B.**
- C: isolated suportă DI complet.
- D: funcționează pe toate planurile.
- E: `net462` este pentru pluginuri Dataverse.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: B.**
Local identitatea era utilizatorul tău (care există în Dataverse); în Azure este MI, care nu are application user.
- A: nu se face `az login` pe server.
- C, D: irelevante pentru eroarea „user not in organization”.
</details>
