# Ziua 20 — Change Tracking, Upsert și Custom Connectors

> Săptămâna 4 · ~5,5 h · Traseu Microsoft Learn: *Integrate Dataverse with services and external data* (custom connectors, alternate keys, upsert, change tracking) · Test: [ziua-20-test.md](../teste/ziua-20-test.md)

---

## Obiectivele zilei

1. Construiești un **API extern** .NET 10 (minimal API) în `src/integrations/external-candidate-api` care expune un document **OpenAPI 2.0 (Swagger)** — formatul cerut de custom connectors.
2. Creezi un **custom connector** din fișierul OpenAPI, în soluția `RecruitmentCRM`: security (API key / OAuth 2.0 / Entra ID), actions, test, policies, (pe scurt) code.
3. Cunoști uneltele CLI: **`paconn`** și **`pac connector`**.
4. Folosești connectorul într-un cloud flow, prin **connection reference**.
5. Faci **Upsert** cu **alternate key** în Web API (`PATCH /rcm_candidates(rcm_externalid='EXT-001')`, semantica `If-Match` / `If-None-Match`) și SDK (`UpsertRequest`, `UpsertMultipleRequest`).
6. Activezi **change tracking** și citești doar modificările: Web API (`Prefer: odata.track-changes`, delta link) și SDK (`RetrieveEntityChangesRequest`, `DataVersion`).
7. Scrii un **sync job idempotent** în `src/integrations/sync-job`: reexecutarea nu creează duplicate.
8. Închei săptămâna cu **checkpoint-ul** și `git tag week-4`.

---

## Prerechizite

- Ziua 2: alternate keys pe `rcm_candidate`: `rcm_email` și **`rcm_externalid`**. Verifică azi că indexul cheii este **Active** (vezi 2.3).
- Ziua 5 (Web API, token), Ziua 8 (`ServiceClient`), Ziua 17 (service principal), Ziua 18 (managed identity, `DefaultAzureCredential`).
- Ziua 16: flow-urile în soluție, connection references.
- Python 3.x (doar dacă folosești `paconn`).

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | OpenAPI 2.0, custom connectors, alternate keys + Upsert, change tracking, sync idempotent |
| Laborator | 150 min | API extern, custom connector + flow, Upsert în Web API/SDK, sync job cu change tracking |
| Testare + întrebări | 60 min | Re-rulare sync, test connector + [testul zilei](../teste/ziua-20-test.md) |
| Recapitulare | 30 min | Checkpoint săptămânal, `git tag week-4`, sumar |

---

## 1. Teorie (90 min)

### 1.1 Microsoft Learn (≈40 min)

- *Custom connectors overview*, *Create a custom connector from an OpenAPI definition*, *Custom connector policies*, *Write code in a custom connector*, *Use the Microsoft Power Platform Connectors CLI* (paconn);
- *Include custom connectors in solutions*;
- Dataverse: *Define alternate keys*, *Use Upsert to create or update a record* (Web API și SDK), *Use UpsertMultiple*, *Use change tracking to synchronize data with external systems*, *Use the Web API to track changes*.

### 1.2 Arhitectura

```
 ┌────────────────────────────┐   OpenAPI 2.0    ┌───────────────────────────────┐
 │ External Candidate API     │ ───────────────► │ Custom connector               │
 │ (.NET 10 minimal API)      │  swagger.json    │ "RCM Candidate Verification"   │
 │  GET  /candidates          │                  │  (în soluția RecruitmentCRM)   │
 │  GET  /candidates/{id}     │ ◄── X-API-Key ── │  acțiune: VerifyCandidate      │
 │  PUT  /candidates/{id}     │                  └──────────────┬────────────────┘
 │  POST /verifications       │                                 │ connection reference
 └─────────────┬──────────────┘                                 ▼
               │ GET /candidates                    Cloud flow "RCM - Verify Candidate"
               ▼
 ┌────────────────────────────┐  UpsertMultiple (alternate key rcm_externalid)
 │ Sync job (.NET 10 console) │ ─────────────────────────────────────────────► Dataverse
 │  pull  : extern → DV       │ ◄───────────────────────────────────────────── rcm_candidate
 │  push  : DV → extern       │  RetrieveEntityChanges (DataVersion / delta token)
 └────────────────────────────┘   token salvat local: state/datatoken.txt
```

### 1.3 Custom connectors

**Ce sunt:** un wrapper peste un API REST, descris prin **OpenAPI 2.0 (Swagger)** sau colecție Postman, care apare în Power Automate, Power Apps, Copilot Studio și Logic Apps ca orice conector.

| Element | Detaliu |
|---|---|
| **Format** | Wizard-ul de import acceptă **OpenAPI 2.0**. Fișiere OpenAPI 3.x trebuie convertite (sau, unde e suportat, importate cu limitări — verifică documentația). |
| **General** | Host, base URL, schema (HTTPS), icon, descriere; opțional **on-premises data gateway** |
| **Security** | **No authentication**, **Basic**, **API Key** (header sau query), **OAuth 2.0** (provideri generici sau **Microsoft Entra ID**) |
| **Definition** | Actions (operationId, summary, description, **visibility**: important / advanced / internal / none), triggers (webhook sau polling), references, parametri, răspunsuri, extensii `x-ms-*` |
| **Policies** | Transformări fără cod: *Set HTTP header*, *Set host URL*, *Set query string parameter*, *Route request*, *Convert object to array* etc. — de ex. host diferit per environment |
| **Code** | Clasă C# `Script : ScriptBase`, metoda `ExecuteAsync()`; transformă request/response; limite stricte (timp de execuție de câteva secunde, dimensiune) — verifică documentația |
| **Test** | Creezi o conexiune și testezi fiecare operație din wizard |
| **ALM** | Creat **în soluție** → exportabil; flow-urile folosesc **connection reference** pentru conexiunea la el |
| **Licențiere** | Custom connectors sunt **premium** |
| **Certificare** | Poți trimite connectorul la certificare Microsoft (devine public) — nu e necesar pentru uz intern |

Fișierele unui connector (format `paconn` / `pac connector`):

- `apiDefinition.swagger.json` — definiția OpenAPI 2.0 (+ extensii `x-ms-*`);
- `apiProperties.json` — parametrii de conexiune (API key, OAuth), icon brand color, policies;
- `icon.png`, opțional `script.csx`.

**Exemplu de cod (C# script)** — adaugă un header de corelare și normalizează răspunsul:

```csharp
public class Script : ScriptBase
{
    public override async Task<HttpResponseMessage> ExecuteAsync()
    {
        this.Context.Request.Headers.TryAddWithoutValidation("x-correlation-id", this.Context.CorrelationId);
        var response = await this.Context.SendAsync(this.Context.Request, this.CancellationToken)
                                         .ConfigureAwait(false);
        if (this.Context.OperationId == "VerifyCandidate" && response.IsSuccessStatusCode)
        {
            var body = JObject.Parse(await response.Content.ReadAsStringAsync().ConfigureAwait(false));
            body["verifiedText"] = (bool)body["verified"] ? "DA" : "NU";
            response.Content = CreateJsonContent(body.ToString());
        }
        return response;
    }
}
```

### 1.4 OpenAPI 2.0 din .NET 10

- **`Microsoft.AspNetCore.OpenApi`** (built-in în .NET 9+) generează **OpenAPI 3.x** (implicit 3.1 în .NET 10; poate fi coborât la 3.0) — **nu** produce 2.0.
- **Swashbuckle.AspNetCore** poate serializa documentul ca **Swagger 2.0**: în versiunile recente `app.UseSwagger(o => o.OpenApiVersion = OpenApiSpecVersion.OpenApi2_0)`; în versiunile mai vechi `o.SerializeAsV2 = true`. API-ul Swashbuckle s-a schimbat la v10 (namespace-ul `Microsoft.OpenApi` în loc de `Microsoft.OpenApi.Models`) — verifică versiunea instalată.
- Alternative: conversie 3 → 2 cu unelte (de ex. API Management poate exporta în format compatibil Power Platform), sau scrierea manuală a definiției.
- **`operationId`** devine numele acțiunii; **`summary`** devine titlul afișat. În minimal APIs: `.WithName("VerifyCandidate")` și `.WithSummary("...")`.

### 1.5 Alternate keys și Upsert

**Alternate key** = una sau mai multe coloane cu valori unice, susținute de un **index** construit asincron (status *Pending → Active*, sau *Failed* dacă există duplicate). Permite identificarea unui rând fără GUID — esențial pentru integrări (`rcm_externalid` = ID-ul din sistemul extern).

**Web API:**

```http
PATCH [org]/api/data/v9.2/rcm_candidates(rcm_externalid='EXT-001')
Content-Type: application/json
OData-MaxVersion: 4.0
OData-Version: 4.0

{ "rcm_name": "Ana Pop", "rcm_email": "ana.pop@contoso.com", "rcm_score": 82 }
```

| Header | Comportament | Rând există | Rând nu există |
|---|---|---|---|
| *(niciunul)* | **Upsert** | Update → `204` | Create → `204` (cu `Prefer: return=representation`: `200` vs `201`) |
| `If-Match: *` | **Doar update** | Update | **`404 Not Found`** |
| `If-None-Match: *` | **Doar create** | **`412 Precondition Failed`** | Create |
| `If-Match: W/"<etag>"` | Optimistic concurrency | Update doar dacă versiunea coincide, altfel `412` | `404` |

- La create prin Upsert, valoarea cheii din URL este folosită pentru rândul nou (nu e nevoie s-o repeți în body; dacă o repeți, trebuie să fie identică).
- Chei compuse: `rcm_candidates(rcm_externalid='EXT-001',rcm_email='a@b.com')` (dacă ai definit o cheie cu ambele coloane).
- Lookup-uri prin alternate key: `"rcm_CandidateId@odata.bind": "/rcm_candidates(rcm_externalid='EXT-001')"`.
- **Capcană:** `rcm_email` este și el alternate key → un create prin Upsert pe `rcm_externalid` nou, dar cu un e-mail existent pe alt rând, eșuează cu **duplicate key**.

**SDK:**

```csharp
var target = new Entity("rcm_candidate", "rcm_externalid", "EXT-001")
{
    ["rcm_name"] = "Ana Pop",
    ["rcm_email"] = "ana.pop@contoso.com"
};
var response = (UpsertResponse)service.Execute(new UpsertRequest { Target = target });
Console.WriteLine(response.RecordCreated ? "Creat" : "Actualizat");
```

- `Entity(logicalName, keyName, keyValue)` sau `Entity(logicalName, KeyAttributeCollection)` pentru chei compuse.
- **`UpsertMultipleRequest`** (`Targets` = `EntityCollection` cu `EntityName` setat) — operație în bloc, mult mai rapidă decât `ExecuteMultiple` cu `UpsertRequest`; batch-uri de ordinul sutelor. `CreateMultiple` / `UpdateMultiple` / `UpsertMultiple` declanșează pluginurile înregistrate pe mesajele respective (și pe Create/Update — verifică nota despre pluginuri pe mesajele *Multiple*).
- `ExecuteMultipleRequest` (max 1000 de request-uri, `ContinueOnError`) rămâne opțiunea pentru mixuri de operații.

### 1.6 Change tracking

- Se activează **per tabelă**: *Table properties → Advanced options → **Track changes***. (Necesar și pentru alte funcționalități: Synapse Link, Fabric Link, offline mobile.)
- **Web API:** prima cerere cu header-ul `Prefer: odata.track-changes` întoarce datele + `@odata.deltaLink` (cu `$deltatoken=`). Următoarea cerere pe delta link întoarce doar rândurile **create/modificate** și cele **șterse** (`"@odata.context": "...$deletedEntity"`, `"id"`, `"reason": "deleted"`), plus un nou delta link.
- Restricții: cu change tracking poți folosi `$select` (și `odata.maxpagesize`), dar **nu** `$filter`, `$orderby`, `$expand`, `$top`.
- **SDK:** `RetrieveEntityChangesRequest` cu `EntityName`, `Columns`, `PageInfo` (`Count`, `PageNumber`, `PagingCookie`) și **`DataVersion`** (null la prima rulare = sincronizare completă). Răspunsul: `EntityChanges.Changes` (`NewOrUpdatedItem` / `RemovedOrDeletedItem`), `MoreRecords`, `PagingCookie`, **`DataToken`** (îl salvezi pentru rularea următoare).
- Token-urile **expiră** (perioadă de retenție configurată la nivel de organizație, implicit câteva zile — verifică valoarea) → la eroare de token expirat faci **full sync**.
- Change tracking îți spune *ce s-a schimbat*, nu *ce coloană*; întoarce starea curentă a rândului.

### 1.7 Sync idempotent — principii

```
 PULL (extern → Dataverse)                       PUSH (Dataverse → extern)
 ─────────────────────────                       ─────────────────────────
 GET /candidates                                  RetrieveEntityChanges(DataVersion = token)
   └─► pentru fiecare: Entity cu cheia              └─► pentru fiecare NewOrUpdated: PUT extern
       rcm_externalid  ─► UpsertMultiple                (idempotent: PUT = înlocuire)
 Re-rulare = aceleași chei ⇒ update, nu create     └─► salvezi DataToken DOAR după succes
```

- Cheia naturală (`rcm_externalid`) + Upsert ⇒ re-rularea nu creează duplicate.
- Salvezi token-ul **după** ce ai procesat cu succes pagina/lotul (altfel pierzi modificări).
- **Ecoul**: pull-ul tău modifică rânduri → apar în change tracking → push le retrimite. Apărare: compari valorile (sau un hash) înainte de PUT, ori ignori modificările făcute de identitatea sync job-ului (`modifiedby`).

---

## 2. Setări și instalări

### 2.1 Unelte

| Unealtă | Comandă | Verificare | De ce |
|---|---|---|---|
| .NET 10 SDK | (Ziua 18) | `dotnet --list-sdks` | API, sync job |
| PAC CLI | `dotnet tool update --global Microsoft.PowerApps.CLI.Tool` | `pac connector help` | `pac connector create/update/download` |
| paconn (opțional) | `pip install paconn` (Python 3) | `paconn --help` | CLI clasic pentru connectors |
| Dev tunnels (opțional) | `winget install Microsoft.devtunnel` | `devtunnel --version` | Expune API-ul local către connector |
| REST Client / Postman | (Ziua 5) | — | Teste Upsert / change tracking în Web API |

> `paconn` creează/actualizează connectori în environment, dar pentru connectori **în soluții** e de preferat crearea din soluție sau `pac connector create --solution-unique-name RecruitmentCRM`. Verifică opțiunile cu `pac connector create --help`.

### 2.2 Activează change tracking pe `rcm_candidate`

1. `make.powerapps.com` → *Solutions → RecruitmentCRM → Tables → Candidate → Properties → Advanced options*.
2. Bifează **Track changes**. *Save*, *Publish*.

**Verificare (Web API):** o cerere `GET .../rcm_candidates?$select=rcm_name` cu `Prefer: odata.track-changes` întoarce `@odata.deltaLink`. Dacă primești eroare că tabela nu are change tracking activat, setarea nu e salvată/publicată.

### 2.3 Verifică alternate key-ul `rcm_externalid`

1. *Tables → Candidate → Keys*: cheia (de ex. `rcm_key_externalid`) pe coloana `rcm_externalid`.
2. Status: **Active**. Dacă e *Failed*, există valori duplicate (sau goale în unele scenarii) — curăță datele și *Reactivate*.

```http
GET [org]/api/data/v9.2/EntityDefinitions(LogicalName='rcm_candidate')/Keys?$select=SchemaName,KeyAttributes,EntityKeyIndexStatus
```

`EntityKeyIndexStatus` trebuie să fie `Active`.

### 2.4 Unde rulează API-ul extern

Custom connectorul apelează API-ul din cloud, deci API-ul trebuie să fie accesibil public prin HTTPS:

- **Varianta A (recomandată):** Azure App Service în `rg-rcm-dev` (F1/B1) — comanda la Pasul 3;
- **Varianta B:** dev tunnel spre `localhost` (doar pentru testare; URL-ul se schimbă la fiecare tunel nou dacă nu folosești tunel persistent);
- (Pentru API-uri on-premises: **on-premises data gateway** în connector.)

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — API-ul extern (30 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\integrations\external-candidate-api
dotnet new web -n RecruitmentCrm.ExternalCandidateApi -f net10.0
cd RecruitmentCrm.ExternalCandidateApi
dotnet add package Swashbuckle.AspNetCore
dotnet user-secrets init
dotnet user-secrets set "ApiKey" "demo-key-ziua-20"
```

`Program.cs`:

```csharp
using System.Collections.Concurrent;
using Microsoft.OpenApi;   // Swashbuckle 10+ (Microsoft.OpenApi 2.x). În versiuni mai vechi: Microsoft.OpenApi.Models

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(o =>
{
    o.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "RCM Candidate Verification API",
        Version = "1.0",
        Description = "API extern simulat pentru laboratorul AB-400 (Ziua 20)"
    });
    // Numele "api_key" trebuie să corespundă cu parametrul de conexiune din apiProperties.json
    o.AddSecurityDefinition("api_key", new OpenApiSecurityScheme
    {
        Type = SecuritySchemeType.ApiKey,
        In = ParameterLocation.Header,
        Name = "X-API-Key",
        Description = "Cheia API"
    });
});

var app = builder.Build();

// Documentul OpenAPI 2.0 (Swagger) – formatul cerut de custom connectors
app.UseSwagger(o => o.OpenApiVersion = OpenApiSpecVersion.OpenApi2_0);
app.UseSwaggerUI();

// Date în memorie (simulează sistemul extern)
var store = new ConcurrentDictionary<string, ExternalCandidate>(StringComparer.OrdinalIgnoreCase);
foreach (var c in Seed.Candidates)
{
    store[c.ExternalId] = c;
}

var api = app.MapGroup("/").AddEndpointFilter(async (ctx, next) =>
{
    var expected = app.Configuration["ApiKey"];
    var provided = ctx.HttpContext.Request.Headers["X-API-Key"].ToString();
    if (string.IsNullOrEmpty(expected) || provided != expected)
    {
        return Results.Unauthorized();
    }
    return await next(ctx);
});

api.MapGet("/candidates", (DateTimeOffset? modifiedSince) =>
        store.Values
            .Where(c => modifiedSince is null || c.ModifiedOnUtc > modifiedSince)
            .OrderBy(c => c.ExternalId))
    .WithName("ListCandidates")
    .WithSummary("Listează candidații din sistemul extern")
    .Produces<IEnumerable<ExternalCandidate>>();

api.MapGet("/candidates/{externalId}", (string externalId) =>
        store.TryGetValue(externalId, out var c) ? Results.Ok(c) : Results.NotFound())
    .WithName("GetCandidate")
    .WithSummary("Obține un candidat după ID-ul extern")
    .Produces<ExternalCandidate>()
    .Produces(StatusCodes.Status404NotFound);

api.MapPut("/candidates/{externalId}", (string externalId, CandidateUpdate update) =>
    {
        var updated = store.AddOrUpdate(externalId,
            id => new ExternalCandidate(id, update.Name, update.Email, update.Phone, update.Score, DateTimeOffset.UtcNow),
            (id, existing) => existing with
            {
                Name = update.Name, Email = update.Email, Phone = update.Phone,
                Score = update.Score, ModifiedOnUtc = DateTimeOffset.UtcNow
            });
        return Results.Ok(updated);   // PUT = înlocuire → idempotent
    })
    .WithName("UpsertCandidate")
    .WithSummary("Creează sau înlocuiește un candidat în sistemul extern")
    .Produces<ExternalCandidate>();

api.MapPost("/verifications", (VerificationRequest req) =>
    {
        if (string.IsNullOrWhiteSpace(req.Email) || !req.Email.Contains('@'))
        {
            return Results.BadRequest(new { error = "Email invalid" });
        }
        var risk = Math.Abs(req.Email.ToLowerInvariant().GetHashCode() % 60);   // simulare
        var domainBlocked = req.Email.EndsWith("@spam.test", StringComparison.OrdinalIgnoreCase);
        var result = new VerificationResult(req.Email, !domainBlocked && risk < 50, domainBlocked ? 100 : risk,
            DateTimeOffset.UtcNow);
        return Results.Ok(result);
    })
    .WithName("VerifyCandidate")
    .WithSummary("Verifică un candidat după e-mail")
    .WithDescription("Întoarce dacă e-mailul candidatului trece verificarea și un scor de risc 0–100.")
    .Produces<VerificationResult>()
    .Produces(StatusCodes.Status400BadRequest);

app.Run();

public sealed record ExternalCandidate(string ExternalId, string Name, string Email, string? Phone, int Score,
    DateTimeOffset ModifiedOnUtc);
public sealed record CandidateUpdate(string Name, string Email, string? Phone, int Score);
public sealed record VerificationRequest(string Email);
public sealed record VerificationResult(string Email, bool Verified, int RiskScore, DateTimeOffset CheckedAtUtc);

internal static class Seed
{
    public static readonly ExternalCandidate[] Candidates =
    [
        new("EXT-001", "Ana Pop", "ana.pop@contoso.com", "+40700000001", 82, DateTimeOffset.UtcNow),
        new("EXT-002", "Ion Ionescu", "ion.ionescu@fabrikam.com", "+40700000002", 67, DateTimeOffset.UtcNow),
        new("EXT-003", "Maria Georgescu", "maria.g@contoso.com", null, 91, DateTimeOffset.UtcNow),
        new("EXT-004", "Radu Stan", "radu.stan@fabrikam.com", "+40700000004", 45, DateTimeOffset.UtcNow),
        new("EXT-005", "Elena Dobre", "elena.dobre@contoso.com", "+40700000005", 74, DateTimeOffset.UtcNow)
    ];
}
```

> `string.GetHashCode()` este randomizat per proces în .NET — scorul se schimbă la restart. Pentru laborator e acceptabil; pentru un rezultat stabil folosește SHA-256 ca în Ziua 18.

Rulează și descarcă definiția:

```powershell
dotnet run --urls http://localhost:5080
# alt terminal:
Invoke-WebRequest http://localhost:5080/swagger/v1/swagger.json -OutFile ..\apiDefinition.swagger.json
Get-Content ..\apiDefinition.swagger.json -TotalCount 5    # trebuie să vezi "swagger": "2.0"
```

Test rapid:

```powershell
Invoke-RestMethod http://localhost:5080/candidates -Headers @{ "X-API-Key" = "demo-key-ziua-20" }
```

### Pasul 2 — Ajustează definiția pentru connector (10 min)

Deschide `src/integrations/external-candidate-api/apiDefinition.swagger.json` și verifică/editează:

1. `"host"` — îl setezi după deploy (Pasul 3); `"schemes": ["https"]`; `"basePath": "/"`.
2. `"securityDefinitions": { "api_key": { "type": "apiKey", "name": "X-API-Key", "in": "header" } }`.
3. Adaugă la nivel de rădăcină (dacă lipsește): `"security": [ { "api_key": [] } ]`.
4. Fiecare operație are `operationId` (`ListCandidates`, `GetCandidate`, `UpsertCandidate`, `VerifyCandidate`) și `summary`.
5. Opțional, pe `VerifyCandidate` adaugă `"x-ms-visibility": "important"`.

### Pasul 3 — Publică API-ul (15 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\integrations\external-candidate-api\RecruitmentCrm.ExternalCandidateApi
az webapp up -g rg-rcm-dev -n app-rcm-extapi-ap01 --location westeurope --sku F1 --runtime "DOTNETCORE:10.0" --os-type Linux
az webapp config appsettings set -g rg-rcm-dev -n app-rcm-extapi-ap01 --settings "ApiKey=demo-key-ziua-20"
```

(Verifică runtime-urile disponibile cu `az webapp list-runtimes --os-type linux`. Pentru „producție”, cheia ar veni dintr-o Key Vault reference, ca în Ziua 18.)

Actualizează `"host"` în `apiDefinition.swagger.json` cu hostname-ul aplicației (din `az webapp show -g rg-rcm-dev -n app-rcm-extapi-ap01 --query defaultHostName -o tsv`).

> Varianta B: `devtunnel host -p 5080 --allow-anonymous` și folosești host-ul tunelului.

### Pasul 4 — Custom connector în soluție (25 min)

1. *Solutions → RecruitmentCRM → New → Automation → Custom connector*.
2. *Import an OpenAPI file* → `apiDefinition.swagger.json`. Nume: **`RCM Candidate Verification`** (logical name va primi prefixul `rcm_`).
3. **General**: verifică *Scheme* HTTPS, *Host*, *Base URL* `/`; încarcă un icon, culoare.
4. **Security**: *API Key* → *Parameter label* `API Key`, *Parameter name* `X-API-Key`, *Parameter location* **Header**.
   - Pentru examen: alternativa **OAuth 2.0 → Microsoft Entra ID** cere *Client ID*, *Client secret* (al unei aplicații client), *Resource URL* (Application ID URI al API-ului, de ex. `api://<client-id-api>`), *Tenant ID*; după salvare primești un **Redirect URL** care trebuie adăugat în app registration-ul clientului. Așa se protejează un API cu Easy Auth (Ziua 18).
5. **Definition**: verifică acțiunile; pentru `VerifyCandidate` setează *Visibility* = *important*; verifică schema răspunsului (`verified`, `riskScore`). Poți adăuga o **policy** *Set HTTP header* `x-source: power-platform`.
6. **Code** (opțional): activează și lipește scriptul din 1.3; selectează operația `VerifyCandidate`.
7. *Create connector*.
8. **Test**: *+ New connection* → introdu `demo-key-ziua-20` → selectează `VerifyCandidate` → body `{ "email": "ana.pop@contoso.com" }` → *Test operation* → `200` cu `verified`.

**Alternativa CLI** (pentru repo/CI):

```powershell
cd C:\roweb\DynamicGit\Learn\src\integrations\custom-connectors\CandidateVerification
# descarcă connectorul creat din portal (fișierele apiDefinition, apiProperties, icon)
pac connector list
pac connector download --connector-id <id> --outputDirectory .
# după modificări:
pac connector update --connector-id <id> --api-definition-file .\apiDefinition.swagger.json --api-properties-file .\apiProperties.json
```

Cu `paconn`:

```powershell
paconn login
paconn download --environment <environment-id> --connector-id <id> --dest .
paconn validate --api-def .\apiDefinition.swagger.json
paconn update --environment <environment-id> --connector-id <id> --api-def .\apiDefinition.swagger.json --api-prop .\apiProperties.json --icon .\icon.png
```

(Parametrii exacți pot diferi între versiuni — `pac connector <cmd> --help` / `paconn <cmd> --help`.)

`apiProperties.json` relevant pentru API key arată aproximativ așa:

```json
{
  "properties": {
    "connectionParameters": {
      "api_key": {
        "type": "securestring",
        "uiDefinition": {
          "displayName": "API Key",
          "description": "Cheia pentru RCM Candidate Verification API",
          "tooltip": "Introdu cheia API",
          "constraints": { "tabIndex": 2, "clearText": false, "required": "true" }
        }
      }
    },
    "iconBrandColor": "#0F6CBD",
    "capabilities": [],
    "publisher": "Recruitment Lab",
    "stackOwner": "Recruitment Lab"
  }
}
```

**Nu** comite valori de chei: `apiProperties.json` conține doar *definiția* parametrului, nu valoarea.

### Pasul 5 — Flow care folosește connectorul (15 min)

1. *Solutions → RecruitmentCRM → New → Automation → Cloud flow → Instant*: **`RCM - Verify Candidate`**, trigger *Manually trigger a flow* cu input Text `CandidateId` (GUID).
2. *Get a row by ID* (Dataverse) → Candidates → `triggerBody()?['text']`, select `rcm_email`.
3. Acțiunea **RCM Candidate Verification → Verifică un candidat după e-mail** (`VerifyCandidate`), body: `email` = `outputs('Get_a_row_by_ID')?['body/rcm_email']`.
4. *Update a row* → Candidates → `rcm_score` = `sub(100, body('Verifica_un_candidat_dupa_e-mail')?['riskScore'])` (numele acțiunii depinde de summary — alege-l din *Dynamic content*).
5. *Save* → *Test → Manually* cu GUID-ul unui candidat.

**Verificare:** în soluție apare un **connection reference** nou pentru connector (de ex. `rcm_RCMCandidateVerification`), iar connectorul este componentă a soluției.

### Pasul 6 — Upsert în Web API (15 min)

Fișier `postman/` sau REST Client `src/integrations/sync-job/upsert.http` (fără token în fișier — folosește variabilă):

```http
@org = https://<org>.crm4.dynamics.com
@token = {{$dotenv DATAVERSE_TOKEN}}

### 1. Upsert – creează (dacă EXT-100 nu există)
PATCH {{org}}/api/data/v9.2/rcm_candidates(rcm_externalid='EXT-100')
Authorization: Bearer {{token}}
Content-Type: application/json
OData-MaxVersion: 4.0
OData-Version: 4.0
Prefer: return=representation

{ "rcm_name": "Test Upsert", "rcm_email": "test.upsert@contoso.com", "rcm_score": 60 }

### 2. Același request – acum actualizează (200 în loc de 201)
PATCH {{org}}/api/data/v9.2/rcm_candidates(rcm_externalid='EXT-100')
Authorization: Bearer {{token}}
Content-Type: application/json
Prefer: return=representation

{ "rcm_score": 65 }

### 3. Doar create – trebuie să întoarcă 412
PATCH {{org}}/api/data/v9.2/rcm_candidates(rcm_externalid='EXT-100')
Authorization: Bearer {{token}}
Content-Type: application/json
If-None-Match: *

{ "rcm_name": "Nu ar trebui creat" }

### 4. Doar update – trebuie să întoarcă 404
PATCH {{org}}/api/data/v9.2/rcm_candidates(rcm_externalid='EXT-999')
Authorization: Bearer {{token}}
Content-Type: application/json
If-Match: *

{ "rcm_score": 10 }

### 5. Change tracking – prima cerere
GET {{org}}/api/data/v9.2/rcm_candidates?$select=rcm_name,rcm_email,rcm_externalid,rcm_score
Authorization: Bearer {{token}}
Prefer: odata.track-changes
```

Token-ul îl obții cu `az account get-access-token --resource https://<org>.crm4.dynamics.com --query accessToken -o tsv` și îl pui în `.env` (în `.gitignore`).

Notează codurile: 201 → 200 → 412 → 404. Pentru cererea 5, copiază `@odata.deltaLink`, modifică un candidat în UI, șterge `EXT-100`, apoi apelează delta link-ul: vezi rândul modificat și `$deletedEntity` pentru cel șters.

### Pasul 7 — Sync job idempotent (35 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\integrations\sync-job
dotnet new console -n RecruitmentCrm.SyncJob -f net10.0
cd RecruitmentCrm.SyncJob
dotnet add package Microsoft.PowerPlatform.Dataverse.Client
dotnet add package Azure.Identity
dotnet add package Microsoft.Extensions.Configuration.UserSecrets
dotnet add package Microsoft.Extensions.Configuration.EnvironmentVariables
dotnet user-secrets init
dotnet user-secrets set "Dataverse:Url" "https://<org>.crm4.dynamics.com"
dotnet user-secrets set "ExternalApi:BaseUrl" "https://<host-api>"
dotnet user-secrets set "ExternalApi:ApiKey" "demo-key-ziua-20"
```

Adaugă `state/` în `.gitignore`.

`Program.cs`:

```csharp
using System.Net.Http.Json;
using Azure.Core;
using Azure.Identity;
using Microsoft.Extensions.Configuration;
using Microsoft.PowerPlatform.Dataverse.Client;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Messages;
using Microsoft.Xrm.Sdk.Query;

var config = new ConfigurationBuilder()
    .AddUserSecrets<Program>()
    .AddEnvironmentVariables()
    .Build();

var dataverseUrl = config["Dataverse:Url"] ?? throw new InvalidOperationException("Dataverse:Url lipsește");
var command = args.FirstOrDefault() ?? "pull";

// Identitate: az login local; în Azure, managed identity (Ziua 18). Fără secrete pentru Dataverse.
TokenCredential credential = new DefaultAzureCredential();
using var dataverse = new ServiceClient(new Uri(dataverseUrl), async uri =>
{
    var resource = new Uri(uri).GetLeftPart(UriPartial.Authority);
    var token = await credential.GetTokenAsync(new TokenRequestContext([$"{resource}/.default"]), default);
    return token.Token;
});

using var http = new HttpClient { BaseAddress = new Uri(config["ExternalApi:BaseUrl"]!) };
http.DefaultRequestHeaders.Add("X-API-Key", config["ExternalApi:ApiKey"]);

switch (command)
{
    case "pull":
        await SyncJob.PullAsync(http, dataverse);
        break;
    case "push":
        await SyncJob.PushChangesAsync(http, dataverse, Path.Combine(AppContext.BaseDirectory, "state", "datatoken.txt"));
        break;
    default:
        Console.WriteLine("Utilizare: dotnet run -- pull | push");
        break;
}

public sealed record ExternalCandidate(string ExternalId, string Name, string Email, string? Phone, int Score,
    DateTimeOffset ModifiedOnUtc);

public static class SyncJob
{
    private const int BatchSize = 100;

    /// <summary>Extern → Dataverse. Idempotent: cheia alternativă rcm_externalid + UpsertMultiple.</summary>
    public static async Task PullAsync(HttpClient http, ServiceClient dataverse)
    {
        var candidates = await http.GetFromJsonAsync<List<ExternalCandidate>>("candidates") ?? [];
        Console.WriteLine($"Primit {candidates.Count} candidați din API-ul extern.");

        int created = 0, updated = 0;
        foreach (var batch in candidates.Chunk(BatchSize))
        {
            var targets = new EntityCollection { EntityName = "rcm_candidate" };
            foreach (var c in batch)
            {
                var e = new Entity("rcm_candidate", "rcm_externalid", c.ExternalId)
                {
                    ["rcm_externalid"] = c.ExternalId,   // aceeași valoare ca în KeyAttributes
                    ["rcm_name"] = c.Name,
                    ["rcm_email"] = c.Email,
                    ["rcm_phone"] = c.Phone,
                    ["rcm_score"] = c.Score
                };
                targets.Entities.Add(e);
            }

            var response = (UpsertMultipleResponse)await dataverse.ExecuteAsync(
                new UpsertMultipleRequest { Targets = targets });

            foreach (var r in response.Results)
            {
                if (r.RecordCreated) created++; else updated++;
            }
        }

        Console.WriteLine($"Pull terminat: create={created}, update={updated}");
    }

    /// <summary>Dataverse → extern. Citește doar modificările de la ultimul DataToken.</summary>
    public static async Task PushChangesAsync(HttpClient http, ServiceClient dataverse, string tokenFile)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(tokenFile)!);
        var dataVersion = File.Exists(tokenFile) ? await File.ReadAllTextAsync(tokenFile) : null;
        Console.WriteLine(dataVersion is null ? "Prima rulare: sincronizare completă." : $"DataVersion: {dataVersion}");

        var request = new RetrieveEntityChangesRequest
        {
            EntityName = "rcm_candidate",
            Columns = new ColumnSet("rcm_externalid", "rcm_name", "rcm_email", "rcm_phone", "rcm_score"),
            PageInfo = new PagingInfo { Count = 500, PageNumber = 1, ReturnTotalRecordCount = false },
            DataVersion = dataVersion
        };

        int pushed = 0, deleted = 0, skipped = 0;
        while (true)
        {
            var response = (RetrieveEntityChangesResponse)await dataverse.ExecuteAsync(request);
            var changes = response.EntityChanges;

            foreach (var change in changes.Changes)
            {
                switch (change)
                {
                    case NewOrUpdatedItem item:
                        var e = item.NewOrUpdatedEntity;
                        var externalId = e.GetAttributeValue<string>("rcm_externalid");
                        if (string.IsNullOrEmpty(externalId))
                        {
                            skipped++;   // candidat creat doar în Dataverse, fără corespondent extern
                            continue;
                        }
                        // PUT = înlocuire completă → idempotent (re-trimiterea nu dublează nimic)
                        var body = new
                        {
                            name = e.GetAttributeValue<string>("rcm_name"),
                            email = e.GetAttributeValue<string>("rcm_email"),
                            phone = e.GetAttributeValue<string>("rcm_phone"),
                            score = e.GetAttributeValue<int?>("rcm_score") ?? 0
                        };
                        var put = await http.PutAsJsonAsync($"candidates/{Uri.EscapeDataString(externalId)}", body);
                        put.EnsureSuccessStatusCode();
                        pushed++;
                        break;

                    case RemovedOrDeletedItem removed:
                        // Rândul nu mai există: avem doar EntityReference (Id), fără coloane
                        Console.WriteLine($"Șters în Dataverse: {removed.RemovedItem.Id}");
                        deleted++;
                        break;
                }
            }

            if (changes.MoreRecords)
            {
                request.PageInfo.PageNumber++;
                request.PageInfo.PagingCookie = changes.PagingCookie;
                continue;
            }

            // Salvăm token-ul DOAR după ce toate paginile au fost procesate cu succes
            await File.WriteAllTextAsync(tokenFile, changes.DataToken);
            break;
        }

        Console.WriteLine($"Push terminat: trimise={pushed}, șterse={deleted}, ignorate={skipped}");
    }
}
```

> **Nota despre `rcm_externalid` în Attributes:** la `UpsertMultiple`, setăm cheia atât în `KeyAttributes` (prin constructor), cât și în `Attributes`, cu aceeași valoare — documentația `UpsertMultiple` are o notă specifică pentru tabelele standard (vs elastic); verifică comportamentul curent.

> **Ștergeri în push:** pentru a propaga ștergerea către sistemul extern ai nevoie de maparea GUID → `rcm_externalid` (rândul nu mai există). Soluții: tabelă locală de mapare, sau soft delete (status Inactive) în loc de delete.

Rulează:

```powershell
az login --tenant <tenant-id>
dotnet run -- pull     # prima dată: create=5 (sau update pentru cele existente)
dotnet run -- pull     # a doua oară: create=0, update=5  ← fără duplicate
dotnet run -- push     # prima rulare: full sync, salvează token-ul
# modifică scorul unui candidat EXT-00x în model-driven app
dotnet run -- push     # trimite doar candidatul modificat
```

**Verificare duplicate (Web API):**

```http
GET [org]/api/data/v9.2/rcm_candidates?$filter=startswith(rcm_externalid,'EXT-')&$select=rcm_externalid&$count=true
```

`@odata.count` rămâne 5 (+ `EXT-100` dacă nu l-ai șters) după oricâte rulări `pull`.

### Pasul 8 — Commit (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn
pac solution export --name RecruitmentCRM --path .\out\RecruitmentCRM.zip --overwrite
pac solution unpack --zipfile .\out\RecruitmentCRM.zip --folder .\src\solutions\RecruitmentCRM --packagetype Unmanaged --allowDelete true
git add src/integrations src/solutions/RecruitmentCRM
git status   # verifică: fără .env, fără state/, fără secrete
git commit -m "Day 20: external OpenAPI API, custom connector, upsert with alternate keys, change tracking sync job"
```

---

## 4. Testare și verificare

- [ ] `swagger.json` are `"swagger": "2.0"`, `securityDefinitions.api_key`, `operationId` pe fiecare operație.
- [ ] API-ul răspunde 401 fără `X-API-Key`.
- [ ] Custom connectorul `RCM Candidate Verification` este în soluția `RecruitmentCRM`; *Test operation* întoarce 200.
- [ ] Flow-ul `RCM - Verify Candidate` folosește connectorul printr-un connection reference și actualizează `rcm_score`.
- [ ] Upsert Web API: 201 → 200 → 412 (`If-None-Match: *`) → 404 (`If-Match: *`).
- [ ] Change tracking activat; delta link întoarce modificări și `$deletedEntity`.
- [ ] `dotnet run -- pull` rulat de două ori: a doua oară `create=0`; numărul de rânduri `EXT-*` neschimbat.
- [ ] `dotnet run -- push` după o modificare trimite doar rândul modificat.
- [ ] Fișierele cu token/secrete (`.env`, `state/`) nu sunt în Git.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Importul OpenAPI eșuează | Document OpenAPI 3.x | Generează 2.0 (Swashbuckle `OpenApiVersion = OpenApi2_0` / `SerializeAsV2`) |
| Acțiuni cu nume ciudate | Lipsește `operationId`/`summary` | `.WithName()` / `.WithSummary()` |
| 401 din connector | Numele header-ului diferă (`X-API-Key`) sau lipsește `security` în definiție | Aliniază securityDefinitions + Security tab |
| Connector creat în afara soluției | Creat din *Data → Custom connectors* | Adaugă-l în soluție (*Add existing*) sau recreează din soluție |
| Upsert: „key not found / invalid key” | Index alternate key *Pending/Failed* | Așteaptă *Active*, curăță duplicatele |
| Upsert create eșuează cu duplicate key | Alt alternate key (`rcm_email`) are deja valoarea | Curăță datele / reconciliază pe e-mail |
| `If-Match: *` întoarce 404 | Rândul nu există — comportament corect | Fără header pentru upsert |
| Change tracking: eroare la prima cerere | *Track changes* neactivat / nepublicat | Activează pe tabelă |
| Eroare „version stamp expired” | Token prea vechi | Full sync (`DataVersion = null`) |
| `$filter` cu `odata.track-changes` dă eroare | Nesuportat | Doar `$select`; filtrezi în cod |
| Push trimite înapoi ce a adus pull | Ecou | Compară valori / ignoră `modifiedby` = identitatea job-ului |
| Duplicate după re-rulare | Create în loc de Upsert / cheie greșită | Upsert pe `rcm_externalid` |

---

## 6. Extensii opționale

1. **Trigger webhook în custom connector** (`x-ms-trigger: single`, `x-ms-notification-url`) — API-ul extern notifică flow-ul când apare un candidat nou.
2. **OAuth 2.0 cu Entra ID**: protejează API-ul cu Easy Auth și configurează connectorul cu provider-ul Microsoft Entra ID.
3. **Policy *Set host URL*** pe baza unei environment variable, pentru host diferit în `RCM-TEST`.
4. **Sync job ca Timer trigger** în `RecruitmentCrm.Functions` (Ziua 18), cu token-ul păstrat în Azure Table Storage.
5. **Optimistic concurrency** în push: `If-Match` cu ETag-ul rândului (`@odata.etag`) la update-uri din Web API.
6. Măsoară diferența de timp dintre 1000 × `UpsertRequest` (sau `ExecuteMultiple`) și `UpsertMultiple`.

---

## Checkpoint săptămânal (Săptămâna 4)

**Mini-demo (15–20 min)** — arată cap-coadă, ca pentru un client:

1. Aplicație setată *Pending* → aprobare în Teams/Outlook → statusuri actualizate (Ziua 16).
2. Eroare provocată → child flow-ul scrie în `rcm_flowerrorlog` ca `# rcm-dataverse-integration` (Ziua 17).
3. `VerifyCandidate` în Azure, apelată cu cheie, scrie în Dataverse ca managed identity (Ziua 18).
4. Schimbare de status → mesaj în Service Bus → consumator; duplicat ignorat; poison în DLQ; webhook primit (Ziua 19).
5. Flow cu custom connector; `pull` rulat de două ori fără duplicate; `push` cu change tracking (Ziua 20).

**Întrebări de autoevaluare** (răspunde oral, fără notițe):

- Când aleg flow vs plugin vs Azure Function vs webhook/Service Bus?
- Ce identitate rulează fiecare componentă din demo și unde se vede în audit?
- Unde poate apărea un duplicat în arhitectura de azi și cum îl previn?

**Git:**

```powershell
cd C:\roweb\DynamicGit\Learn
git status                      # curat, fără secrete
git log --oneline -5
git tag -a week-4 -m "Săptămâna 4: Power Automate, Azure Functions, Service Bus, webhooks, custom connector, sync"
git push origin main --tags     # dacă ai remote (ramura poate fi master/main)
```

**Cost Azure:** oprește resursele pe care nu le mai folosești în Săptămâna 5 (`az functionapp stop`, `az webapp stop`) sau notează că vei șterge `rg-rcm-dev` la final.

---

## 7. Sumar — ce trebuie reținut

- Custom connectors se creează din **OpenAPI 2.0 (Swagger)** sau colecție Postman; `Microsoft.AspNetCore.OpenApi` produce 3.x, deci folosești **Swashbuckle** cu serializare 2.0 sau convertești.
- `operationId` = numele acțiunii, `summary` = eticheta; **visibility** (important/advanced/internal) controlează afișarea.
- Security în connector: **No auth, Basic, API Key (header/query), OAuth 2.0** (inclusiv **Microsoft Entra ID**: client ID/secret, resource URL, redirect URL de adăugat în app registration).
- **Policies** = transformări fără cod (headere, host, routing); **Code** = C# `ScriptBase.ExecuteAsync`, cu limite stricte de timp/dimensiune.
- Creează connectorul **în soluție**; flow-urile îl folosesc prin **connection reference**; custom connectors sunt **premium**.
- CLI: `paconn` (login/create/update/download/validate) și `pac connector` (init/create/update/download/list).
- **Alternate key** = index unic construit asincron (*Pending → Active / Failed*); permite adresarea fără GUID.
- **Upsert Web API**: `PATCH /rcm_candidates(rcm_externalid='EXT-001')`; fără header = upsert; `If-Match: *` = doar update (**404** dacă lipsește); `If-None-Match: *` = doar create (**412** dacă există).
- **SDK**: `new Entity("rcm_candidate", "rcm_externalid", "EXT-001")` + `UpsertRequest` (`RecordCreated`); în bloc **`UpsertMultipleRequest`** (EntityCollection cu `EntityName`).
- **Change tracking** se activează per tabelă (*Track changes*); Web API: `Prefer: odata.track-changes` → `@odata.deltaLink`, ștergeri ca `$deletedEntity`; fără `$filter/$orderby/$expand/$top`.
- **SDK**: `RetrieveEntityChangesRequest` cu `DataVersion`; răspuns cu `NewOrUpdatedItem` / `RemovedOrDeletedItem`, `MoreRecords`, `PagingCookie`, **`DataToken`**.
- Salvează token-ul **după** procesarea completă; la token expirat faci **full sync**.
- Sync idempotent = cheie naturală + Upsert (pull) + PUT/înlocuire (push) + protecție împotriva ecoului.
- Alternate keys multiple (`rcm_email` + `rcm_externalid`) pot face un upsert-create să eșueze cu **duplicate key**.
