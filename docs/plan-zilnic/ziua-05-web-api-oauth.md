# Ziua 05 — Dataverse Web API și OAuth

> Săptămâna 1 · ~5,5 h · Traseu Microsoft Learn: *Use the Dataverse Web API* (+ *Authenticate with Microsoft Entra ID*, *Service protection API limits*) · Test: [ziua-05-test.md](../teste/ziua-05-test.md)

---

## Obiectivele zilei

1. Explici fluxurile OAuth 2.0 folosite cu Dataverse: **delegated** (Authorization Code + PKCE, interactive) vs **app-only** (Client Credentials, S2S).
2. Creezi **app registrations** în Microsoft Entra ID: redirect URIs, public client flows, API permission *Dynamics CRM — user_impersonation*, admin consent, client secret vs certificat.
3. Creezi un **Application User** în Power Platform admin center și îi dai un security role.
4. Configurezi **Postman** pentru ambele fluxuri și apelezi `WhoAmI`.
5. Scrii un client **C# .NET 10** cu **MSAL** (`Microsoft.Identity.Client`) + `HttpClient`, care face CRUD pe `rcm_candidate` folosind `$select`, `$filter`, `$expand`, `$orderby`, `$top`, paginare (`Prefer: odata.maxpagesize`, `@odata.nextLink`), `Prefer: return=representation`, formatted values, `@odata.bind`.
6. Tratezi erorile și **throttling-ul (429 + Retry-After)**.
7. Păstrezi secretele în **dotnet user-secrets**, niciodată în repository.
8. Faci **checkpoint-ul săptămânii 1**: mini-demo și `git tag week-1`.

---

## Prerechizite (ce trebuie să existe din zilele anterioare)

- Tabelele `rcm_candidate`, `rcm_jobopening`, `rcm_application` cu lookup-urile `rcm_CandidateId` și `rcm_JobOpeningId` (Ziua 2), date de test.
- Rolurile `RCM Recruiter`, `RCM Sales Manager`, `RCM Administrator` (Ziua 4) și utilizatorul de test Ana.
- .NET 10 SDK, Postman, VS Code (Ziua 1). Drepturi în Entra ID să creezi app registrations (rol *Application Developer* sau *Cloud Application Administrator*; pentru admin consent: *Privileged Role Administrator* / *Global Administrator* sau *Cloud Application Administrator*, în funcție de permisiune).

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | OAuth 2.0/OIDC, delegated vs app-only, application users, Web API (OData v4), headere, interogări, limite |
| Laborator | 150 min | App registrations, application user, Postman, client C# cu MSAL, CRUD, paginare, retry |
| Testare + întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-05-test.md) |
| Recapitulare + checkpoint | 30 min | Mini-demo săptămâna 1, `git tag week-1` |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

- *Use the Microsoft Dataverse Web API* (overview, *Compose HTTP requests and handle errors*, *Query data using the Web API*, *Create/Retrieve/Update/Delete table rows*, *Associate and disassociate table rows*, *Page results*).
- *Authenticate with Microsoft Dataverse web services*, *Use OAuth with Dataverse*, *Use single-tenant server-to-server authentication*.
- *Manage application users in the Power Platform admin center*.
- *Service protection API limits*.
- Documentația MSAL.NET: *Acquire tokens interactively*, *Client credentials flow*.

### 1.2 Delegated vs app-only

```
DELEGATED (user + app)                         APP-ONLY (S2S, doar app)
───────────────────────────────────────        ───────────────────────────────────────
Utilizatorul se autentifică (browser, MFA)     Nu există utilizator interactiv
Grant: Authorization Code + PKCE               Grant: Client Credentials
       (sau device code)                       Credential: client secret / certificat /
App: public client (fără secret) sau                       managed identity (în Azure)
     confidential client
Permisiune Entra: Dynamics CRM →               Permisiune Entra: NU e nevoie de API
  user_impersonation (Delegated)                 permissions pentru Dataverse
Identitatea în Dataverse = UTILIZATORUL        Identitatea în Dataverse = APPLICATION USER
Securitate = rolurile utilizatorului           Securitate = rolurile application user-ului
Licență: utilizatorul are licență              Application user-ul NU consumă licență
Exemple: aplicație desktop, Postman, SPA       Exemple: job de sync, Azure Function,
                                                         integrare backend
```

**Scope-ul** cerut la token: `https://<org>.crm4.dynamics.com/.default` (sau, pentru delegated, `https://<org>.crm4.dynamics.com/user_impersonation`). Pentru **client credentials** se folosește **obligatoriu** `/.default`.

**Application user** = un `systemuser` special în Dataverse, legat de **Application (client) ID**-ul app registration-ului. Fără application user (și fără rol), un token app-only valid primește tot **401/403** de la Dataverse.

**Impersonare din app-only:** un application user cu privilegiul *Act on Behalf of Another User* poate trimite headerul `CallerObjectId: <Entra object id al utilizatorului>`. Operația se execută cu securitatea acelui utilizator (verifică headerele suportate: `CallerObjectId`, istoric și `MSCRMCallerID`).

### 1.3 Fluxul Authorization Code + PKCE

```
Client (Postman/console)                  Microsoft Entra ID                      Dataverse
   │ 1. code_verifier (random), code_challenge = SHA256(verifier)
   │ 2. GET /authorize?client_id&redirect_uri&scope&code_challenge ──►│
   │                                     login + MFA + consent        │
   │ ◄──────────── 3. redirect_uri?code=...                           │
   │ 4. POST /token (code + code_verifier) ─────────────────────────►│
   │ ◄──────────── 5. access_token (JWT, aud = https://<org>.crm4...) + refresh_token
   │ 6. GET /api/data/v9.2/WhoAmI   Authorization: Bearer <token> ─────────────────────────►│
   │ ◄─────────────────────────────────────────────────────────── 7. { UserId, BusinessUnitId, OrganizationId }
```

PKCE protejează schimbul codului pentru **public clients** (fără secret). Endpoint-uri v2.0:
- `https://login.microsoftonline.com/<tenantId>/oauth2/v2.0/authorize`
- `https://login.microsoftonline.com/<tenantId>/oauth2/v2.0/token`

**Tipul de platformă din app registration decide cum se răscumpără codul:**

| Platformă (Authentication) | Răscumpărare cod | Folosit azi pentru |
|---|---|---|
| **Mobile and desktop applications** | Public client, fără secret, PKCE | MSAL interactive (`http://localhost`) și Postman cu PKCE |
| **Web** | Confidential, **cu secret/certificat** | Aplicații server-side; Postman *Authorization Code* cu secret |
| **Single-page application** | Doar prin cereri cross-origin din browser | SPA-uri (nu Postman desktop) |

### 1.4 Web API (OData v4) — esențialul

- Endpoint: `https://<org>.crm4.dynamics.com/api/data/v9.2/`. Metadata: `.../api/data/v9.2/$metadata` (CSDL — entity sets, navigation properties, acțiuni).
- Resurse = **entity set names** (de regulă pluralul logical name-ului): `rcm_candidates`, `rcm_jobopenings`, `rcm_applications`.
- Headere standard:

```http
Accept: application/json
OData-MaxVersion: 4.0
OData-Version: 4.0
Content-Type: application/json            (la POST/PATCH)
Authorization: Bearer <access_token>
If-None-Match: null                       (opțional: dezactivează cache-ul la GET în unele scenarii)
```

| Operație | Cerere | Răspuns |
|---|---|---|
| Create | `POST rcm_candidates` | `204 No Content` + header `OData-EntityId: .../rcm_candidates(<guid>)` |
| Create + return | `POST rcm_candidates?$select=...` + `Prefer: return=representation` | `201 Created` + body |
| Retrieve | `GET rcm_candidates(<guid>)?$select=...` | `200` |
| Retrieve după cheie alternativă | `GET rcm_candidates(rcm_email='ana@x.com')` | `200` |
| Update | `PATCH rcm_candidates(<guid>)` + **`If-Match: *`** | `204` (fără `If-Match: *`, un PATCH pe un id inexistent **creează** înregistrarea = upsert) |
| Upsert | `PATCH rcm_candidates(rcm_externalid='EXT-1')` (fără If-Match) | `204` (Ziua 20) |
| Delete | `DELETE rcm_candidates(<guid>)` | `204` |
| Funcție | `GET WhoAmI` | `200` |

**Interogări:**

```
$select=rcm_name,rcm_email,rcm_score            ← întotdeauna! (performanță)
$filter=rcm_score ge 60 and statecode eq 0
$filter=contains(rcm_name,'Pop')
$filter=rcm_status eq 105000001                  ← choice = valoarea numerică
$filter=_rcm_candidateid_value eq <guid>         ← lookup = _<logical>_value
$filter=Microsoft.Dynamics.CRM.LastXDays(PropertyName='createdon',PropertyValue=7)
$orderby=rcm_score desc,rcm_name asc
$top=10
$count=true                                      ← @odata.count (limitat la 5000)
$expand=rcm_CandidateId($select=rcm_name,rcm_email)   ← navigation property (single-valued)
?fetchXml=<fetch ...>                            ← FetchXML URL-encoded (Ziua 2)
```

- **Logical names** (lowercase) în `$select`/`$filter`/`$orderby`; **navigation property names** (case-sensitive, de regulă schema name-ul lookup-ului, ex. `rcm_CandidateId`) în `$expand` și `@odata.bind`.
- **Lookup binding:** `"rcm_CandidateId@odata.bind": "/rcm_candidates(<guid>)"` sau cu cheie alternativă `"/rcm_candidates(rcm_email='ana@x.com')"`.
- **Formatted values:** `Prefer: odata.include-annotations="OData.Community.Display.V1.FormattedValue"` (sau `"*"`) → pentru choice primești și `rcm_status@OData.Community.Display.V1.FormattedValue: "Screening"`; pentru lookup și `@Microsoft.Dynamics.CRM.lookuplogicalname`.
- **Paginare:** `Prefer: odata.maxpagesize=50` → răspunsul conține `@odata.nextLink` (URL absolut, conține un cookie de paginare). Îl urmezi **neschimbat** până nu mai apare. Maxim 5000 de înregistrări pe pagină.
- **Erori:** body `{"error":{"code":"0x80040217","message":"..."}}`. Status-uri tipice: 400 (cerere invalidă), 401 (token lipsă/invalid), 403 (lipsă privilegiu), 404, 412 (If-Match eșuat), 429 (throttling).

### 1.5 Service protection limits (throttling)

Evaluate **per utilizator (inclusiv application user), per server web**, pe o fereastră glisantă de 5 minute (verifică valorile curente):

| Limită | Valoare | Cod eroare |
|---|---|---|
| Număr de cereri | 6.000 / 5 min | `0x80072322` |
| Timp de execuție cumulat | 20 min / 5 min | `0x80072321` |
| Cereri concurente | 52 | `0x80072326` |

Răspuns: **HTTP 429 Too Many Requests** cu header **`Retry-After`** (secunde). Clientul **trebuie** să aștepte cel puțin `Retry-After` și să reîncerce. Strategii: respectă Retry-After, reduce paralelismul, folosește `$batch`/`ExecuteMultiple` cu moderație, distribuie încărcarea pe mai mulți application users doar dacă e justificat. Separat există și *API request limits* legate de licențe (entitlements, pe 24 h).

---

## 2. Setări și instalări

### 2.1 Ce instalezi

| Unealtă | Comandă | De ce |
|---|---|---|
| .NET 10 SDK | (instalat în Ziua 1) `dotnet --list-sdks` | Clientul console |
| Postman desktop | (instalat în Ziua 1) | OAuth 2.0 interactiv + client credentials; folosește **aplicația desktop**, nu varianta web |
| Pachete NuGet | vezi Pasul 5 | `Microsoft.Identity.Client` (MSAL), `Microsoft.Extensions.Configuration.UserSecrets`, `Microsoft.Extensions.Configuration.EnvironmentVariables` |
| Alternativă la Postman | Bruno sau extensia VS Code *REST Client* | Fără cont cloud |

### 2.2 App registration 1 — delegated: `rcm-webapi-delegated`

**Microsoft Entra admin center** → *Identity → Applications → App registrations → New registration*:

| Câmp | Valoare | De ce |
|---|---|---|
| Name | `rcm-webapi-delegated` | |
| Supported account types | *Accounts in this organizational directory only* (single tenant) | Lab-ul folosește un singur tenant |
| Redirect URI | Platformă **Public client/native (mobile & desktop)**, `http://localhost` | MSAL.NET interactive folosește browserul sistemului cu redirect loopback |

După creare:

1. **Overview** → notează *Application (client) ID* și *Directory (tenant) ID*.
2. **Authentication** → *Mobile and desktop applications* → adaugă a doua redirect URI: `https://oauth.pstmn.io/v1/callback` (Postman, *Authorize using browser*).
3. **Authentication** → *Advanced settings* → **Allow public client flows = Yes**. Opțiunea permite fluxurile fără redirect URI (device code, ROPC, IWA) pentru această aplicație. E necesară pentru extensia cu device code flow (Secțiunea 6). Pentru Authorization Code + PKCE, redirect URI-urile de pe platforma *Mobile and desktop* sunt oricum tratate ca public client (fără secret). Verifică în documentație dacă Postman cere explicit această setare în tenantul tău.
4. **API permissions** → *Add a permission* → *APIs my organization uses* (sau *Microsoft APIs*) → **Dynamics CRM** → *Delegated permissions* → bifează **user_impersonation** → *Add permissions*.
5. **Grant admin consent for <tenant>** (dacă ai rolul). Fără admin consent, fiecare utilizator vede un prompt de consimțământ la primul login (dacă tenantul permite user consent). Altfel apare eroarea *AADSTS65001* / *Need admin approval*.

> Permisiunea *Microsoft Graph → User.Read* adăugată implicit poate rămâne; nu e folosită pentru Dataverse.

**Verificare:** API permissions arată *Dynamics CRM · user_impersonation · Delegated · Granted for <tenant>* (bifă verde).

### 2.3 App registration 2 — app-only: `rcm-integration-s2s`

1. *New registration* → Name `rcm-integration-s2s`, single tenant, **fără** redirect URI.
2. **Certificates & secrets** → *Client secrets* → *New client secret* → descriere `lab-2026-12`, expirare 6 luni → **copiază Value imediat** (nu mai poate fi văzută ulterior; *Secret ID* nu este secretul).
3. **API permissions**: **nu adăuga** permisiuni pentru Dataverse. Accesul vine din application user + security role. (*Dynamics CRM* nu are application permissions.)

**Client secret vs certificat:**

| | Client secret | Certificat |
|---|---|---|
| Ce este | String partajat | Cheie privată locală + cheie publică încărcată în Entra |
| Risc | Se scurge ușor (log-uri, repo, chat) | Cheia privată nu părăsește mașina/Key Vault |
| Expirare | Max 24 luni (recomandat scurt) | Valabilitatea certificatului |
| MSAL | `.WithClientSecret(secret)` | `.WithCertificate(X509Certificate2)` |
| Recomandat pentru | Lab-uri, prototipuri | Producție (sau, mai bine, **managed identity** în Azure — Ziua 18) |

Opțional, certificat self-signed pentru test:

```powershell
$cert = New-SelfSignedCertificate -Subject "CN=rcm-integration-s2s" -CertStoreLocation "Cert:\CurrentUser\My" `
        -KeyExportPolicy Exportable -KeySpec Signature -KeyLength 2048 -NotAfter (Get-Date).AddMonths(6)
Export-Certificate -Cert $cert -FilePath "$env:USERPROFILE\rcm-integration-s2s.cer"   # încarci .cer în Entra (NU în repo)
```

### 2.4 Application user în Power Platform admin center

PPAC → *Environments* → `RCM-DEV` → *Settings* → *Users + permissions* → **Application users** → **+ New app user**:

1. *+ Add an app* → caută `rcm-integration-s2s` (după nume sau Application ID) → Add.
2. *Business unit*: root BU.
3. *Security roles*: **`RCM Administrator`** (pentru lab: CRUD la nivel Organization pe tabelele `rcm_*`). Într-un proiect real creezi un rol dedicat cu **least privilege**, de exemplu `RCM Integration`.
4. *Create*.

**De ce:** Dataverse mapează claim-ul `appid` din token pe application user. Rolul decide ce poate face integrarea. Application user-ul nu are licență, nu se poate loga interactiv și apare în `WhoAmI` ca un `systemuser` distinct.

**Verificare:** lista *Application users* arată aplicația cu *State: Active* și rolul asignat.

> Nu asigna *System Administrator* unui application user decât dacă e strict necesar (de exemplu pentru unelte de deployment). În pipeline-urile ALM (Ziua 22) vei folosi un service principal cu drepturi mai largi, separat de cel de integrare.

### 2.5 Secrete: dotnet user-secrets

User-secrets stochează perechi cheie/valoare în `%APPDATA%\Microsoft\UserSecrets\<UserSecretsId>\secrets.json`, **în afara repository-ului**. Sunt pentru dezvoltare locală. În Azure folosești Key Vault / managed identity. Comenzile sunt la Pasul 5.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Explorare rapidă în browser (5 min)

Ești autentificat în aplicația model-driven, deci browserul trimite cookie-ul de sesiune:

```
https://<org>.crm4.dynamics.com/api/data/v9.2/WhoAmI
https://<org>.crm4.dynamics.com/api/data/v9.2/$metadata#rcm_candidates
https://<org>.crm4.dynamics.com/api/data/v9.2/EntityDefinitions(LogicalName='rcm_application')?$select=EntitySetName&$expand=ManyToOneRelationships($select=ReferencingAttribute,ReferencingEntityNavigationPropertyName)
```

Ultima cerere îți confirmă **numele navigation property-urilor** (`ReferencingEntityNavigationPropertyName`), de exemplu `rcm_CandidateId`. Îl vei folosi în `@odata.bind` și `$expand`.

### Pasul 2 — Postman: delegated cu Authorization Code (PKCE) (20 min)

1. Postman → *Environments* → New `RCM-DEV`:

| Variabilă | Valoare (Initial = Current, fără secrete) |
|---|---|
| `url` | `https://<org>.crm4.dynamics.com` |
| `tenantId` | Directory (tenant) ID |
| `clientId` | Client ID `rcm-webapi-delegated` |
| `s2sClientId` | Client ID `rcm-integration-s2s` |
| `s2sClientSecret` | **doar în Current value** (sau Postman Vault) — nu în Initial value, nu în export |

2. Colecție nouă `RCM Dataverse` → tab *Authorization* (la nivel de colecție):

| Câmp | Valoare |
|---|---|
| Auth Type | OAuth 2.0 |
| Add auth data to | Request Headers |
| Grant type | **Authorization Code (With PKCE)** |
| Callback URL | `https://oauth.pstmn.io/v1/callback` · bifează **Authorize using browser** |
| Auth URL | `https://login.microsoftonline.com/{{tenantId}}/oauth2/v2.0/authorize` |
| Access Token URL | `https://login.microsoftonline.com/{{tenantId}}/oauth2/v2.0/token` |
| Client ID | `{{clientId}}` |
| Client Secret | (gol) |
| Code Challenge Method | SHA-256 |
| Scope | `{{url}}/.default offline_access` |
| Client Authentication | Send client credentials in body |

3. *Get New Access Token* → login în browser (contul tău) → *Use Token*. Decodează tokenul (opțional, local, de exemplu cu un decoder JWT offline): `aud` = `https://<org>.crm4.dynamics.com`, `scp` = `user_impersonation`, `upn` = tu.

4. Headere la nivel de colecție (tab *Headers* nu există la colecție; pune-le în fiecare request sau folosește un *Pre-request script*):

```javascript
// Pre-request Script (colecție)
pm.request.headers.upsert({ key: "Accept", value: "application/json" });
pm.request.headers.upsert({ key: "OData-MaxVersion", value: "4.0" });
pm.request.headers.upsert({ key: "OData-Version", value: "4.0" });
```

5. Request-uri de creat în colecție (folderul *Delegated*):

```http
GET {{url}}/api/data/v9.2/WhoAmI

GET {{url}}/api/data/v9.2/rcm_candidates?$select=rcm_name,rcm_email,rcm_score,rcm_status&$filter=rcm_score ge 60&$orderby=rcm_score desc&$top=5
Prefer: odata.include-annotations="OData.Community.Display.V1.FormattedValue"

POST {{url}}/api/data/v9.2/rcm_candidates?$select=rcm_candidateid,rcm_name
Content-Type: application/json
Prefer: return=representation

{ "rcm_name": "Postman Test", "rcm_email": "postman.test@example.com", "rcm_score": 70, "rcm_status": 105000000 }

PATCH {{url}}/api/data/v9.2/rcm_candidates({{candidateId}})
Content-Type: application/json
If-Match: *

{ "rcm_status": 105000001 }

GET {{url}}/api/data/v9.2/rcm_candidates(rcm_email='postman.test@example.com')?$select=rcm_name,rcm_status

DELETE {{url}}/api/data/v9.2/rcm_candidates({{candidateId}})
```

Pe request-ul POST, în tab-ul *Tests* (*Post-response*), salvează id-ul:

```javascript
pm.environment.set("candidateId", pm.response.json().rcm_candidateid);
```

### Pasul 3 — Postman: app-only cu Client Credentials (10 min)

Folder *AppOnly* în colecție, cu Authorization propriu:

| Câmp | Valoare |
|---|---|
| Grant type | **Client Credentials** |
| Access Token URL | `https://login.microsoftonline.com/{{tenantId}}/oauth2/v2.0/token` |
| Client ID | `{{s2sClientId}}` |
| Client Secret | `{{s2sClientSecret}}` |
| Scope | `{{url}}/.default` |
| Client Authentication | Send as Basic Auth header (sau în body) |

`GET {{url}}/api/data/v9.2/WhoAmI` → `UserId` este **id-ul application user-ului**, diferit de al tău. Tokenul conține `roles`/`appid`, dar **nu** `scp` sau `upn`.

Test negativ: dezactivează temporar application user-ul în PPAC (sau elimină-i rolul) → cererea întoarce 401/403. Reactivează.

Exportă colecția în `postman/RCM-Dataverse.postman_collection.json`. **Nu** exporta environment-ul cu secretul; dacă vrei să-l versionezi, golește `s2sClientSecret` înainte.

### Pasul 4 — Proiectul C# (10 min)

```powershell
cd c:\roweb\DynamicGit\Learn
dotnet new console -n RecruitmentCrm.WebApiClient -o src/clients/RecruitmentCrm.WebApiClient -f net10.0
cd src/clients/RecruitmentCrm.WebApiClient
dotnet add package Microsoft.Identity.Client
dotnet add package Microsoft.Extensions.Configuration.UserSecrets
dotnet add package Microsoft.Extensions.Configuration.EnvironmentVariables
dotnet user-secrets init
New-Item -ItemType Directory -Force Auth, Http | Out-Null
```

`RecruitmentCrm.WebApiClient.csproj` (după comenzi; versiunile pachetelor sunt cele rezolvate de `dotnet add package`):

```xml
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0</TargetFramework>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
    <RootNamespace>RecruitmentCrm.WebApiClient</RootNamespace>
    <UserSecretsId><!-- GUID generat de dotnet user-secrets init --></UserSecretsId>
  </PropertyGroup>

  <ItemGroup>
    <!-- adăugate de dotnet add package -->
    <PackageReference Include="Microsoft.Identity.Client" Version="..." />
    <PackageReference Include="Microsoft.Extensions.Configuration.UserSecrets" Version="..." />
    <PackageReference Include="Microsoft.Extensions.Configuration.EnvironmentVariables" Version="..." />
  </ItemGroup>

</Project>
```

### Pasul 5 — Secretele (5 min)

```powershell
cd c:\roweb\DynamicGit\Learn\src\clients\RecruitmentCrm.WebApiClient
dotnet user-secrets set "Dataverse:Url" "https://<org>.crm4.dynamics.com"
dotnet user-secrets set "Dataverse:TenantId" "<tenant-guid>"
dotnet user-secrets set "Dataverse:Delegated:ClientId" "<client-id rcm-webapi-delegated>"
dotnet user-secrets set "Dataverse:AppOnly:ClientId" "<client-id rcm-integration-s2s>"
dotnet user-secrets set "Dataverse:AppOnly:ClientSecret" "<secret value>"
dotnet user-secrets list
```

> Tenant ID și Client ID nu sunt secrete propriu-zise, dar le ții împreună cu secretul pentru simplitate. **Client secret-ul nu apare niciodată în cod, în `appsettings.json` sau în Git.**

### Pasul 6 — Token providers cu MSAL (15 min)

`src/clients/RecruitmentCrm.WebApiClient/Auth/TokenProviders.cs`:

```csharp
using Microsoft.Identity.Client;

namespace RecruitmentCrm.WebApiClient.Auth;

public interface ITokenProvider
{
    Task<string> GetTokenAsync(CancellationToken ct = default);
}

/// <summary>Delegated: utilizatorul se autentifică interactiv (Authorization Code + PKCE, gestionat de MSAL).</summary>
public sealed class DelegatedTokenProvider : ITokenProvider
{
    private readonly IPublicClientApplication _app;
    private readonly string[] _scopes;

    public DelegatedTokenProvider(string tenantId, string clientId, string dataverseUrl)
    {
        _app = PublicClientApplicationBuilder.Create(clientId)
            .WithAuthority(AzureCloudInstance.AzurePublic, tenantId)
            .WithRedirectUri("http://localhost") // trebuie înregistrat pe platforma Mobile and desktop
            .Build();
        _scopes = [$"{dataverseUrl.TrimEnd('/')}/.default"];
    }

    public async Task<string> GetTokenAsync(CancellationToken ct = default)
    {
        var account = (await _app.GetAccountsAsync()).FirstOrDefault();
        try
        {
            // din cache (sau reînnoit cu refresh token) — fără UI
            var silent = await _app.AcquireTokenSilent(_scopes, account).ExecuteAsync(ct);
            return silent.AccessToken;
        }
        catch (MsalUiRequiredException)
        {
            // prima rulare sau sesiune expirată: deschide browserul sistemului
            var interactive = await _app.AcquireTokenInteractive(_scopes)
                .WithPrompt(Prompt.SelectAccount)
                .ExecuteAsync(ct);
            return interactive.AccessToken;
        }
    }
}

/// <summary>App-only (S2S): client credentials. Identitatea în Dataverse = application user.</summary>
public sealed class AppOnlyTokenProvider : ITokenProvider
{
    private readonly IConfidentialClientApplication _app;
    private readonly string[] _scopes;

    public AppOnlyTokenProvider(string tenantId, string clientId, string clientSecret, string dataverseUrl)
    {
        _app = ConfidentialClientApplicationBuilder.Create(clientId)
            .WithClientSecret(clientSecret)               // producție: .WithCertificate(cert) sau managed identity
            .WithAuthority(AzureCloudInstance.AzurePublic, tenantId)
            .Build();
        _scopes = [$"{dataverseUrl.TrimEnd('/')}/.default"]; // obligatoriu /.default pentru client credentials
    }

    public async Task<string> GetTokenAsync(CancellationToken ct = default)
    {
        // MSAL păstrează tokenul în cache-ul aplicației și îl reînnoiește automat înainte de expirare
        var result = await _app.AcquireTokenForClient(_scopes).ExecuteAsync(ct);
        return result.AccessToken;
    }
}
```

> Cache-ul MSAL este aici doar în memorie: la fiecare rulare a consolei delegated se deschide browserul o dată. Pentru cache persistent există pachetul `Microsoft.Identity.Client.Extensions.Msal`.

### Pasul 7 — Handlere HTTP: autentificare și retry pentru 429 (15 min)

`src/clients/RecruitmentCrm.WebApiClient/Http/Handlers.cs`:

```csharp
using System.Net;
using System.Net.Http.Headers;
using RecruitmentCrm.WebApiClient.Auth;

namespace RecruitmentCrm.WebApiClient.Http;

/// <summary>Adaugă Bearer token la fiecare cerere (inclusiv la reîncercări).</summary>
public sealed class AuthHeaderHandler(ITokenProvider tokens) : DelegatingHandler
{
    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
    {
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", await tokens.GetTokenAsync(ct));
        return await base.SendAsync(request, ct);
    }
}

/// <summary>
/// Respectă service protection limits: la 429 (sau 503) așteaptă Retry-After și reîncearcă.
/// </summary>
public sealed class RetryHandler(int maxRetries = 3) : DelegatingHandler
{
    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
    {
        for (var attempt = 0; ; attempt++)
        {
            var response = await base.SendAsync(request, ct);

            var retryable = response.StatusCode is HttpStatusCode.TooManyRequests or HttpStatusCode.ServiceUnavailable;
            if (!retryable || attempt >= maxRetries)
                return response;

            // Dataverse trimite Retry-After în secunde; fallback exponențial dacă lipsește
            var delay = response.Headers.RetryAfter?.Delta ?? TimeSpan.FromSeconds(Math.Pow(2, attempt + 1));
            Console.WriteLine($"  [retry] HTTP {(int)response.StatusCode}, aștept {delay.TotalSeconds:N0}s " +
                              $"(încercarea {attempt + 1}/{maxRetries})");
            response.Dispose();
            await Task.Delay(delay, ct);
        }
    }
}
```

> Ordinea în pipeline: `RetryHandler` → `AuthHeaderHandler` → `SocketsHttpHandler`. La fiecare reîncercare se ia tokenul din nou (dacă a expirat între timp, MSAL îl reînnoiește). Corpul cererilor este `StringContent` (buffered), deci poate fi retrimis. Alternativă de producție: `Microsoft.Extensions.Http.Resilience` (Polly) cu `IHttpClientFactory`.

### Pasul 8 — `DataverseClient` (20 min)

`src/clients/RecruitmentCrm.WebApiClient/DataverseClient.cs`:

```csharp
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using RecruitmentCrm.WebApiClient.Auth;
using RecruitmentCrm.WebApiClient.Http;

namespace RecruitmentCrm.WebApiClient;

public sealed class DataverseClient(HttpClient http)
{
    public const string FormattedValue = "OData.Community.Display.V1.FormattedValue";

    public static HttpClient CreateHttpClient(string dataverseUrl, ITokenProvider tokens)
    {
        var pipeline = new RetryHandler(maxRetries: 3)
        {
            InnerHandler = new AuthHeaderHandler(tokens)
            {
                InnerHandler = new SocketsHttpHandler { PooledConnectionLifetime = TimeSpan.FromMinutes(5) }
            }
        };

        var client = new HttpClient(pipeline)
        {
            BaseAddress = new Uri($"{dataverseUrl.TrimEnd('/')}/api/data/v9.2/"),
            Timeout = TimeSpan.FromMinutes(2)
        };
        client.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
        client.DefaultRequestHeaders.Add("OData-MaxVersion", "4.0");
        client.DefaultRequestHeaders.Add("OData-Version", "4.0");
        return client;
    }

    public Task<JsonObject> WhoAmIAsync(CancellationToken ct = default) =>
        SendForJsonAsync(new HttpRequestMessage(HttpMethod.Get, "WhoAmI"), ct);

    /// <summary>POST simplu: 204 No Content, id-ul vine în headerul OData-EntityId.</summary>
    public async Task<Guid> CreateAsync(string entitySet, JsonObject body, CancellationToken ct = default)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, entitySet) { Content = ToContent(body) };
        using var response = await http.SendAsync(request, ct);
        await EnsureSuccessAsync(response, ct);

        // ex.: https://org.crm4.dynamics.com/api/data/v9.2/rcm_applications(00000000-0000-0000-0000-000000000000)
        var entityId = response.Headers.GetValues("OData-EntityId").First();
        var open = entityId.LastIndexOf('(') + 1;
        return Guid.Parse(entityId.AsSpan(open, entityId.Length - open - 1));
    }

    /// <summary>POST cu Prefer: return=representation: 201 Created + înregistrarea în body.</summary>
    public Task<JsonObject> CreateAndReturnAsync(string entitySet, JsonObject body, string select, CancellationToken ct = default)
    {
        var request = new HttpRequestMessage(HttpMethod.Post, $"{entitySet}?$select={select}") { Content = ToContent(body) };
        request.Headers.TryAddWithoutValidation("Prefer", "return=representation");
        return SendForJsonAsync(request, ct);
    }

    public Task<JsonObject> RetrieveAsync(string entitySet, Guid id, string query, CancellationToken ct = default)
    {
        var request = new HttpRequestMessage(HttpMethod.Get, $"{entitySet}({id})?{query}");
        request.Headers.TryAddWithoutValidation("Prefer", $"odata.include-annotations=\"{FormattedValue}\"");
        return SendForJsonAsync(request, ct);
    }

    /// <summary>PATCH cu If-Match: * — actualizează doar dacă există (altfel 404), fără upsert accidental.</summary>
    public async Task UpdateAsync(string entitySet, Guid id, JsonObject body, CancellationToken ct = default)
    {
        using var request = new HttpRequestMessage(HttpMethod.Patch, $"{entitySet}({id})") { Content = ToContent(body) };
        request.Headers.TryAddWithoutValidation("If-Match", "*");
        using var response = await http.SendAsync(request, ct);
        await EnsureSuccessAsync(response, ct);
    }

    public async Task DeleteAsync(string entitySet, Guid id, CancellationToken ct = default)
    {
        using var request = new HttpRequestMessage(HttpMethod.Delete, $"{entitySet}({id})");
        using var response = await http.SendAsync(request, ct);
        await EnsureSuccessAsync(response, ct);
    }

    /// <summary>Paginare server-side: Prefer odata.maxpagesize + urmărirea @odata.nextLink.</summary>
    public async IAsyncEnumerable<JsonArray> QueryPagesAsync(
        string entitySet, string query, int pageSize = 50,
        [EnumeratorCancellation] CancellationToken ct = default)
    {
        string? url = $"{entitySet}?{query}";
        while (url is not null)
        {
            var request = new HttpRequestMessage(HttpMethod.Get, url);
            request.Headers.TryAddWithoutValidation("Prefer",
                $"odata.maxpagesize={pageSize}, odata.include-annotations=\"{FormattedValue}\"");

            var json = await SendForJsonAsync(request, ct);
            yield return json["value"]!.AsArray();

            // URL absolut, cu paging cookie — se folosește exact cum e primit
            url = json["@odata.nextLink"]?.GetValue<string>();
        }
    }

    private async Task<JsonObject> SendForJsonAsync(HttpRequestMessage request, CancellationToken ct)
    {
        using (request)
        {
            using var response = await http.SendAsync(request, ct);
            await EnsureSuccessAsync(response, ct);
            return (await response.Content.ReadFromJsonAsync<JsonObject>(cancellationToken: ct))!;
        }
    }

    private static StringContent ToContent(JsonObject body) =>
        new(body.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task EnsureSuccessAsync(HttpResponseMessage response, CancellationToken ct)
    {
        if (response.IsSuccessStatusCode) return;

        var raw = await response.Content.ReadAsStringAsync(ct);
        string code = string.Empty, message = raw;
        try
        {
            var error = JsonNode.Parse(raw)?["error"];
            code = error?["code"]?.GetValue<string>() ?? string.Empty;
            message = error?["message"]?.GetValue<string>() ?? raw;
        }
        catch (JsonException)
        {
            // body non-JSON (ex. eroare de gateway) — păstrăm textul brut
        }
        throw new DataverseException(response.StatusCode, code, message);
    }
}

public sealed class DataverseException(HttpStatusCode status, string code, string message)
    : Exception($"HTTP {(int)status} {status} [{code}] {message}")
{
    public HttpStatusCode Status { get; } = status;
    public string Code { get; } = code;
}
```

### Pasul 9 — `Program.cs`: scenariul complet (25 min)

`src/clients/RecruitmentCrm.WebApiClient/Program.cs`:

```csharp
using System.Text.Json.Nodes;
using Microsoft.Extensions.Configuration;
using RecruitmentCrm.WebApiClient;
using RecruitmentCrm.WebApiClient.Auth;

const int StatusNew = 105000000, StatusScreening = 105000001;
const int StageApplied = 105000000, ApprovalPending = 105000000;

var config = new ConfigurationBuilder()
    .AddUserSecrets<Program>()
    .AddEnvironmentVariables(prefix: "RCM_")   // ex. RCM_Dataverse__Url în CI
    .Build();

string Require(string key) => config[key] ?? throw new InvalidOperationException($"Lipsește configurarea '{key}'.");

var url = Require("Dataverse:Url");
var tenantId = Require("Dataverse:TenantId");
var mode = (args.FirstOrDefault() ?? "delegated").ToLowerInvariant();

ITokenProvider tokens = mode == "apponly"
    ? new AppOnlyTokenProvider(tenantId, Require("Dataverse:AppOnly:ClientId"), Require("Dataverse:AppOnly:ClientSecret"), url)
    : new DelegatedTokenProvider(tenantId, Require("Dataverse:Delegated:ClientId"), url);

using var http = DataverseClient.CreateHttpClient(url, tokens);
var dv = new DataverseClient(http);
var fv = DataverseClient.FormattedValue;

try
{
    // 1. WhoAmI — cine sunt în Dataverse?
    var me = await dv.WhoAmIAsync();
    Console.WriteLine($"[{mode}] UserId={me["UserId"]}  BusinessUnitId={me["BusinessUnitId"]}");

    // 2. CREATE cu return=representation
    var email = $"webapi.{DateTime.UtcNow:yyyyMMddHHmmss}@example.com";
    var created = await dv.CreateAndReturnAsync("rcm_candidates", new JsonObject
    {
        ["rcm_name"] = "Candidat Web API",
        ["rcm_email"] = email,
        ["rcm_score"] = 72,
        ["rcm_status"] = StatusNew
    }, select: "rcm_candidateid,rcm_name,rcm_email,rcm_score");
    var candidateId = Guid.Parse(created["rcm_candidateid"]!.GetValue<string>());
    Console.WriteLine($"Creat candidat {candidateId} ({email})");

    // 3. RETRIEVE cu $select + formatted values
    var candidate = await dv.RetrieveAsync("rcm_candidates", candidateId,
        "$select=rcm_name,rcm_score,rcm_status,rcm_scorelevel,createdon,_ownerid_value");
    Console.WriteLine($"Status = {candidate["rcm_status"]} ('{candidate[$"rcm_status@{fv}"]}'), " +
                      $"Owner = '{candidate[$"_ownerid_value@{fv}"]}', ScoreLevel = {candidate["rcm_scorelevel"]}");

    // 4. UPDATE (PATCH + If-Match: *)
    await dv.UpdateAsync("rcm_candidates", candidateId, new JsonObject
    {
        ["rcm_score"] = 88,
        ["rcm_status"] = StatusScreening
    });
    Console.WriteLine("Actualizat: scor 88, status Screening");

    // 5. QUERY: $select, $filter, $orderby, $top
    Console.WriteLine("\nTop 5 candidați activi cu scor >= 60:");
    await foreach (var page in dv.QueryPagesAsync("rcm_candidates",
        "$select=rcm_name,rcm_score,rcm_status&$filter=rcm_score ge 60 and statecode eq 0&$orderby=rcm_score desc&$top=5"))
    {
        foreach (var c in page)
            Console.WriteLine($"  {c!["rcm_name"],-25} {c["rcm_score"],3}  {c[$"rcm_status@{fv}"]}");
    }

    // 6. PAGINARE: 2 înregistrări pe pagină, urmând @odata.nextLink
    Console.WriteLine("\nToți candidații, câte 2 pe pagină:");
    var pageNo = 0;
    await foreach (var page in dv.QueryPagesAsync("rcm_candidates", "$select=rcm_name&$orderby=rcm_name", pageSize: 2))
    {
        pageNo++;
        Console.WriteLine($"  Pagina {pageNo}: {string.Join(", ", page.Select(c => c!["rcm_name"]?.ToString()))}");
    }

    // 7. LOOKUP BINDING: aplicație pentru primul post deschis
    Guid? jobId = null;
    await foreach (var page in dv.QueryPagesAsync("rcm_jobopenings", "$select=rcm_title&$top=1"))
    {
        if (page.Count > 0) jobId = Guid.Parse(page[0]!["rcm_jobopeningid"]!.GetValue<string>());
        break;
    }
    if (jobId is null) throw new InvalidOperationException("Nu există niciun rcm_jobopening. Creează unul (Ziua 2).");

    var applicationId = await dv.CreateAsync("rcm_applications", new JsonObject
    {
        // navigation property (case-sensitive) @odata.bind = "/<entity set>(<id>)"
        ["rcm_CandidateId@odata.bind"] = $"/rcm_candidates({candidateId})",
        ["rcm_JobOpeningId@odata.bind"] = $"/rcm_jobopenings({jobId})",
        ["rcm_stage"] = StageApplied,
        ["rcm_approvalstatus"] = ApprovalPending
    });
    Console.WriteLine($"\nCreată aplicația {applicationId}");

    // 8. $expand pe lookup-uri (single-valued navigation properties)
    var app = await dv.RetrieveAsync("rcm_applications", applicationId,
        "$select=rcm_name,rcm_stage" +
        "&$expand=rcm_CandidateId($select=rcm_name,rcm_email),rcm_JobOpeningId($select=rcm_title)");
    Console.WriteLine($"{app["rcm_name"]}: {app["rcm_CandidateId"]?["rcm_name"]} -> " +
                      $"{app["rcm_JobOpeningId"]?["rcm_title"]} (stage: {app[$"rcm_stage@{fv}"]})");

    // 9. Filtru pe lookup: _<logical name>_value
    await foreach (var page in dv.QueryPagesAsync("rcm_applications",
        $"$select=rcm_name&$filter=_rcm_candidateid_value eq {candidateId}"))
        Console.WriteLine($"Aplicații ale candidatului: {page.Count}");

    // 10. Eroare controlată: email duplicat (alternate key rcm_key_email)
    try
    {
        await dv.CreateAsync("rcm_candidates", new JsonObject { ["rcm_name"] = "Duplicat", ["rcm_email"] = email });
    }
    catch (DataverseException ex)
    {
        Console.WriteLine($"\nEroare așteptată (duplicate key): {ex.Status} [{ex.Code}]");
    }

    // 11. DELETE — relația Parental șterge și aplicația (Ziua 2)
    await dv.DeleteAsync("rcm_candidates", candidateId);
    Console.WriteLine("Candidat (și aplicațiile lui) șters.");
}
catch (DataverseException ex)
{
    Console.Error.WriteLine($"Eroare Dataverse: {ex.Message}");
    Environment.ExitCode = 1;
}
```

Rulare:

```powershell
cd c:\roweb\DynamicGit\Learn\src\clients\RecruitmentCrm.WebApiClient
dotnet build
dotnet run                 # delegated: se deschide browserul pentru login
dotnet run -- apponly      # app-only: application user rcm-integration-s2s
```

Compară output-ul celor două rulări: `UserId` diferit, iar `Owner` al candidatului creat este tu, respectiv application user-ul (ex. *# rcm-integration-s2s*).

### Pasul 10 — Test de securitate cu delegated (10 min)

1. Rulează `dotnet run` și autentifică-te ca **Ana** (fereastra de selectare cont, Prompt.SelectAccount).
2. Observă:
   - Query-ul „Top 5” întoarce doar candidații Anei, ai echipei și cei partajați (Read = User, Ziua 4).
   - Crearea aplicației reușește doar dacă Ana are Append/Append To (Ziua 4).
   - **Delete eșuează** cu 403 (Delete = None pentru `RCM Recruiter`) → mesajul conține privilegiul lipsă (ex. `prvDeletercm_candidate`).
3. Cere `rcm_jobopenings?$select=rcm_title,rcm_salarymax` ca Ana → `rcm_salarymax` vine `null` (column security, Ziua 4).

### Pasul 11 — Commit (5 min)

```powershell
cd c:\roweb\DynamicGit\Learn
git status        # verifică: niciun secrets.json, niciun bin/obj
git add src/clients/RecruitmentCrm.WebApiClient postman/RCM-Dataverse.postman_collection.json
git commit -m "Ziua 5: client Web API .NET 10 cu MSAL (delegated + app-only), colecție Postman"
```

---

## 4. Testare și verificare (60 min)

- [ ] App registration `rcm-webapi-delegated`: redirect URIs `http://localhost` și `https://oauth.pstmn.io/v1/callback` (Mobile and desktop), *Dynamics CRM · user_impersonation* (Delegated) cu admin consent — *Entra admin center*.
- [ ] App registration `rcm-integration-s2s` cu client secret, **fără** API permissions pentru Dataverse.
- [ ] Application user activ în `RCM-DEV` cu rolul `RCM Administrator` — *PPAC → Application users*.
- [ ] Postman delegated: `WhoAmI` întoarce `UserId`-ul tău; token cu `scp = user_impersonation`.
- [ ] Postman app-only: `WhoAmI` întoarce `UserId`-ul application user-ului.
- [ ] Console: `dotnet run` și `dotnet run -- apponly` rulează toți cei 11 pași fără erori neașteptate.
- [ ] Output-ul conține formatted values (ex. `'Screening'`) și numele owner-ului.
- [ ] Paginarea afișează mai multe pagini de câte 2.
- [ ] `$expand` arată numele candidatului și titlul postului.
- [ ] Ca Ana: delete → 403; `rcm_salarymax` → `null`.
- [ ] `git log -p` și `git ls-files` nu conțin secrete (caută după secret, `ClientSecret`, `secrets.json`).
- [ ] Poți explica în 2 minute delegated vs app-only și rolul application user-ului.
- [ ] [Testul zilei](../teste/ziua-05-test.md) ≥ 80%.

---

## 5. Capcane frecvente și troubleshooting

| Simptom / eroare | Cauză | Rezolvare |
|---|---|---|
| `AADSTS50011: redirect URI mismatch` | URI-ul din cerere nu e înregistrat exact (slash final, http vs https) | Adaugă exact `http://localhost` / `https://oauth.pstmn.io/v1/callback` |
| `AADSTS7000218: request body must contain client_assertion or client_secret` | Redirect-ul Postman e înregistrat pe platforma **Web** (confidential) | Mută-l pe *Mobile and desktop* sau trimite client secret |
| `AADSTS9002327: Tokens issued for the 'Single-Page Application' client-type may only be redeemed via cross-origin requests` | Redirect înregistrat ca **SPA** și folosit din Postman desktop | Folosește platforma *Mobile and desktop* |
| `AADSTS65001` / *Need admin approval* | Lipsește consimțământul pentru `user_impersonation` | *Grant admin consent* |
| `AADSTS70011: invalid scope` la client credentials | Ai cerut `.../user_impersonation` | Pentru app-only: **`https://<org>.crm4.dynamics.com/.default`** |
| 401 cu token app-only valid | Nu există application user sau e dezactivat | Creează/activează application user-ul în PPAC |
| 403 `prv...` la app-only | Application user-ul nu are rol sau privilegiu | Adaugă rol/privilegiu (least privilege) |
| 401 cu token delegated | `aud` greșit (ex. token pentru Graph) sau alt environment | Scope = URL-ul exact al environment-ului |
| `Could not find a property named 'rcm_CandidateId'` la `$select` | Navigation property folosit în `$select` | `$select=_rcm_candidateid_value`; navigation property doar în `$expand`/`@odata.bind` |
| `An undeclared property 'rcm_candidateid' ... @odata.bind` | Ai folosit logical name în bind | Folosește navigation property-ul `rcm_CandidateId` (verifică în `$metadata`) |
| PATCH a creat o înregistrare nouă | PATCH pe id inexistent = upsert | Adaugă `If-Match: *` |
| 412 Precondition Failed | `If-Match: *` și înregistrarea nu există (sau ETag diferit) | Comportament corect; verifică id-ul |
| 429 Too Many Requests | Service protection limits | Respectă `Retry-After`, scade paralelismul |
| Formatted values lipsesc | Lipsește headerul `Prefer: odata.include-annotations` | Adaugă-l (vezi `RetrieveAsync`) |
| Secretul a ajuns într-un commit | `appsettings.json` sau script cu secret | **Rotește imediat secretul** în Entra; curăță istoria Git; folosește user-secrets |

---

## 6. Extensii opționale (dacă rămâne timp)

1. **Certificat în loc de secret**: încarcă `.cer` în `rcm-integration-s2s`, folosește `.WithCertificate(X509CertificateLoader.LoadCertificateFromFile(...))` sau certificatul din `Cert:\CurrentUser\My` (căutat după thumbprint, configurat în user-secrets).
2. **Impersonare app-only**: dă application user-ului privilegiul *Act on Behalf of Another User* (într-un rol de test) și trimite headerul `CallerObjectId: <object id Ana>`. Observă că query-ul întoarce doar ce vede Ana.
3. **`$batch`**: creează 3 candidați într-un changeset tranzacțional (multipart/mixed). Observă rollback-ul la eroare.
4. **Throttling controlat**: lansează 100 de cereri `WhoAmI` în paralel (`Task.WhenAll`) și observă dacă apare 429 și cum reacționează `RetryHandler`. Nu rula asta pe un environment partajat.
5. **Device code flow** (`AcquireTokenWithDeviceCode`) pentru scenarii fără browser (de aceea ai activat *Allow public client flows*).
6. **Associate N:N** prin Web API: `POST rcm_candidates(<id>)/rcm_candidate_skill/$ref` cu `{"@odata.id": "<url>/api/data/v9.2/rcm_skills(<id>)"}` (numele collection-valued navigation property — verifică în `$metadata`).
7. Compară cu `ServiceClient` (`Microsoft.PowerPlatform.Dataverse.Client`) — pregătire pentru Ziua 8.

---

## Checkpoint săptămânal — Săptămâna 1

### Mini-demo (15 min, cronometrat, ca pentru un client)

1. **Arhitectură (2 min):** `RCM-DEV`, publisher `rcm`, soluția `RecruitmentCRM` unmanaged, sursa în Git (`src/solutions/RecruitmentCRM`), `pac org who`.
2. **Model de date (3 min):** tabelele din README, relații (parental vs restrict delete), N:N `rcm_candidate_skill`, alternate keys, formula/rollup.
3. **Aplicația (3 min):** creezi un candidat și o aplicație exclusiv din UI (quick create, quick view, business rule, comanda *Move to Screening*).
4. **Securitate (4 min):** InPrivate ca Ana (vede doar ce e al ei, salariul mascat), ca Dan (hierarchy), ca Carmen (Parent: Child BU).
5. **Integrare (3 min):** `dotnet run -- apponly` + `dotnet run` (ca Ana) și diferența dintre rezultate.

### Închiderea săptămânii în Git

```powershell
cd c:\roweb\DynamicGit\Learn
pac org who
pac solution sync --solution-folder src/solutions/RecruitmentCRM
git add -A
git status                      # ultima verificare: fără secrete, zip-uri, bin/obj
git commit -m "Săptămâna 1: Dataverse, model-driven app, securitate, Web API"
git tag -a week-1 -m "Checkpoint săptămâna 1: CRM funcțional, Dataverse și securitate"
git push origin main --tags     # dacă ai remote
```

### Autoevaluare (bifează sincer)

- [ ] Pot explica environment / solution / publisher și managed / unmanaged fără notițe.
- [ ] Pot alege tipul de tabelă, ownership-ul și tipul de relație pentru un scenariu nou.
- [ ] Știu ce rulează pe client și ce pe server (business rule scope).
- [ ] Pot diagnostica de ce un utilizator nu vede o înregistrare (checklist-ul din Ziua 4).
- [ ] Pot obține un token delegated și unul app-only și știu ce identitate vede Dataverse în fiecare caz.
- [ ] Media testelor din zilele 1–5 ≥ 80%; întrebările greșite sunt notate în `exam-prep/greseli/`.

---

## 7. Sumar — ce trebuie reținut

- **Delegated** = utilizator + aplicație (Authorization Code + PKCE / device code), permisiunea **Dynamics CRM → user_impersonation**, se aplică rolurile **utilizatorului**.
- **App-only (S2S)** = Client Credentials cu secret/certificat (sau managed identity), **fără API permissions** pentru Dataverse; identitatea este un **Application User** creat în PPAC, cu security role; nu consumă licență.
- Scope: `https://<org>.crm4.dynamics.com/.default`. La client credentials, **doar `/.default`**.
- Platforma din app registration contează: **Mobile and desktop** = public client cu PKCE (MSAL `http://localhost`, Postman `https://oauth.pstmn.io/v1/callback`); **Web** = cere secret; **SPA** = doar cross-origin din browser.
- Admin consent elimină prompturile de consimțământ pentru permisiunile delegated.
- Certificatul (sau managed identity) este preferat secretului în producție; secretele locale stau în **dotnet user-secrets**, niciodată în Git.
- Endpoint: `/api/data/v9.2/`; headere `OData-MaxVersion: 4.0`, `OData-Version: 4.0`, `Accept: application/json`.
- `$select` mereu; `$filter` cu logical names, choice = valoare numerică, lookup = `_<col>_value`; `$expand` și `@odata.bind` cu **navigation property** (case-sensitive).
- POST → **204 + OData-EntityId**; cu `Prefer: return=representation` → **201 + body**.
- PATCH fără `If-Match: *` poate face **upsert**; cu `If-Match: *` doar update (412/404 dacă nu există).
- Paginare: `Prefer: odata.maxpagesize=N` + urmezi **`@odata.nextLink` neschimbat**; formatted values prin `Prefer: odata.include-annotations="OData.Community.Display.V1.FormattedValue"`.
- Throttling: **429 + Retry-After**; limite per utilizator/5 min (cereri, timp de execuție, concurență); clientul trebuie să aștepte și să reîncerce.
- `WhoAmI` arată identitatea efectivă (UserId, BusinessUnitId, OrganizationId) — primul test după orice configurare de autentificare.
- Impersonare din app-only: headerul `CallerObjectId` + privilegiul *Act on Behalf of Another User*.
