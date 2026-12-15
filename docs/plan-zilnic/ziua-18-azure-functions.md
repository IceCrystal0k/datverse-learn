# Ziua 18 — Azure Functions și Managed Identity

> Săptămâna 4 · ~5,5 h · Traseu Microsoft Learn: *Extend Dataverse with code and Azure compute* (Azure Functions, autentificare către Dataverse) + documentația Azure Functions · Test: [ziua-18-test.md](../teste/ziua-18-test.md)

---

## Obiectivele zilei

1. Pregătești mediul Azure: subscription, resource group `rg-rcm-dev` în **West Europe**, uneltele locale (Azure CLI, Functions Core Tools v4, Azurite, .NET 10 SDK, extensia VS Code).
2. Creezi proiectul **`RecruitmentCrm.Functions`** (.NET 10, **isolated worker**) cu un **HTTP trigger** `VerifyCandidate` și un **Timer trigger** (NCRONTAB).
3. Înțelegi `Program.cs` (host builder), `host.json`, `local.settings.json` (niciodată în Git).
4. Compari planurile de hosting: **Flex Consumption**, Consumption, Premium, Dedicated.
5. Publici funcția (`func azure functionapp publish` sau VS Code).
6. Securizezi apelul: **function keys** vs **Easy Auth** (App Service Authentication cu Microsoft Entra ID).
7. Accesezi Dataverse **fără secrete** cu **system-assigned managed identity** + application user + `DefaultAzureCredential` + `ServiceClient` cu token provider.
8. Folosești **Key Vault references** pentru secretele rămase și **Application Insights** pentru monitorizare.

---

## Prerechizite

- Ziua 5 (OAuth, scope `https://<org>.crm4.dynamics.com/.default`) și Ziua 8 (`ServiceClient`).
- Ziua 17: application user + security role (azi repeți pentru managed identity).
- Un **Azure subscription**: *Azure free account* (credit inițial + servicii gratuite 12 luni), beneficiul **Visual Studio subscription** (credit lunar) sau un subscription de companie cu drept de *Contributor* pe un resource group. Contul Azure trebuie să fie în **același tenant Entra** ca environment-ul Power Platform (altfel managed identity nu poate fi application user în `RCM-DEV`).
- Rolul `RCM Administrator` (sau `RCM Integration` din Ziua 17).

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Modelul isolated worker, triggere/bindings, hosting plans, autentificare, managed identity |
| Laborator | 150 min | Instalări, proiect, funcții HTTP + Timer, deploy, MI → Dataverse, Easy Auth, Key Vault |
| Testare + întrebări | 60 min | Teste locale și în Azure + [testul zilei](../teste/ziua-18-test.md) |
| Recapitulare | 30 min | Sumar, ștergerea resurselor nefolosite (cost!) |

---

## 1. Teorie (90 min)

### 1.1 Microsoft Learn (≈45 min)

- *Azure Functions overview*, *Guide for running C# Azure Functions in the isolated worker model*;
- *Azure Functions hosting options* (în special *Flex Consumption plan*);
- *Timer trigger for Azure Functions* (NCRONTAB);
- *Securing Azure Functions* (keys, App Service Authentication);
- *Managed identities for Azure resources*; *Use Key Vault references*;
- Dataverse: *Build web applications using server-to-server (S2S) authentication* și pagina despre `ServiceClient`.

### 1.2 Arhitectura de azi

```
                  ┌──────────────────────────── Azure (rg-rcm-dev, West Europe) ───────────────────────────┐
 Power Automate / │  ┌───────────────────────────────┐        ┌─────────────────┐                          │
 custom connector │  │ Function App func-rcm-dev-xx  │        │ Key Vault        │  secrete rămase         │
 (Ziua 20) ──────►│  │  (Flex Consumption, .NET 10)  │──ref──►│ kv-rcm-dev-xx    │  (ex. API key extern)   │
  HTTPS + key/    │  │  • VerifyCandidate (HTTP)     │        └─────────────────┘                          │
  Entra token     │  │  • StaleCandidates (Timer)    │        ┌─────────────────┐                          │
                  │  │  System-assigned MI ──────────┼──────► │ App Insights     │  telemetrie              │
                  │  └──────────────┬────────────────┘        └─────────────────┘                          │
                  └─────────────────┼──────────────────────────────────────────────────────────────────────┘
                                    │ token Entra pentru https://<org>.crm4.dynamics.com/.default
                                    ▼                      (fără secret: MI)
                         Dataverse RCM-DEV  ── application user „func-rcm-dev-xx” + rol RCM
```

### 1.3 Isolated worker model

- Codul tău rulează într-un **proces .NET separat** de host-ul Functions; comunicare gRPC. Avantaje: controlezi versiunea .NET (azi **.NET 10**), middleware, DI complet, fără conflicte de dependențe cu host-ul.
- Modelul **in-process** a ieșit din suport (noiembrie 2026) → la examen și în proiecte noi: **isolated**.
- **ASP.NET Core integration** (`ConfigureFunctionsWebApplication()` + pachetul `Microsoft.Azure.Functions.Worker.Extensions.Http.AspNetCore`): poți folosi `HttpRequest` / `IActionResult`.
- Runtime-ul Functions este **v4**; Core Tools **v4**.

### 1.4 Triggere, bindings, timer

| Concept | Exemplu |
|---|---|
| Trigger (exact unul per funcție) | `HttpTrigger`, `TimerTrigger`, `ServiceBusTrigger` (Ziua 19), `QueueTrigger`, `EventHubTrigger` |
| Input/Output binding | `BlobInput`, `QueueOutput` etc. — Dataverse **nu** are binding oficial; folosești SDK/Web API |

**NCRONTAB** (6 câmpuri, cu secunde): `{second} {minute} {hour} {day} {month} {day-of-week}`

| Expresie | Semnificație |
|---|---|
| `0 */5 * * * *` | la fiecare 5 minute |
| `0 0 2 * * *` | zilnic la 02:00 (UTC implicit) |
| `0 30 9 * * 1-5` | 09:30 de luni până vineri |

- Fusul orar implicit este **UTC**. `WEBSITE_TIME_ZONE` funcționează pe Windows / unele planuri Linux dedicate, dar nu pe Consumption/Flex Linux (verifică documentația) → lucrează în UTC.
- Timer-ul folosește storage (`AzureWebJobsStorage`) pentru **singleton lock** — o singură instanță rulează execuția, chiar dacă aplicația are mai multe instanțe. Local ai nevoie de **Azurite**.
- `RunOnStartup = true` doar pentru debugging (în producție poate rula la fiecare scale-out/restart).
- `TimerInfo.IsPastDue` = execuție întârziată (de ex. după downtime).

### 1.5 Hosting plans (decembrie 2026)

| Plan | OS | Scalare | Timeout | VNet | Când |
|---|---|---|---|---|---|
| **Flex Consumption** | Linux | Scale to zero, per-funcție, instanțe *always ready* opționale, memorie aleasă (512 MB / 2 GB / 4 GB) | implicit 30 min, configurabil mai mult | Da | **Recomandat pentru serverless nou** |
| Consumption (Windows) | Windows | Scale to zero | implicit 5 min, max 10 min | Nu | Aplicații existente |
| Consumption (Linux) | Linux | Scale to zero | 5/10 min | Nu | **Legacy** — Microsoft a anunțat retragerea (2028) și nu mai primește versiuni noi de limbaj (deci nu .NET 10); migrează la Flex — verifică datele exacte în documentație |
| **Premium** (EP1–EP3) | Win/Linux | Instanțe pre-warmed, fără cold start | nelimitat (60 min garantat) | Da | Latență mică, execuții lungi |
| Dedicated (App Service plan) | Win/Linux | Manual / autoscale | nelimitat | Da | Ai deja un App Service plan |
| Container Apps | Linux | KEDA | — | Da | Mixezi cu alte containere |

**Atenție la examen:** indiferent de plan, un **HTTP trigger** trebuie să răspundă în ~**230 de secunde** (limita load balancer-ului Azure). Procesări lungi → pattern async (coadă / Durable Functions).

### 1.6 Autentificarea apelanților

| Mecanism | Cum | Când |
|---|---|---|
| `AuthorizationLevel.Anonymous` | Fără cheie | Doar împreună cu Easy Auth sau API Management în față |
| `AuthorizationLevel.Function` | Cheie per funcție sau host key, în header `x-functions-key` sau query `?code=` | Integrare simplă (webhook Dataverse în Ziua 19, custom connector cu API key) |
| `AuthorizationLevel.Admin` | Master key | Niciodată pentru clienți |
| **Easy Auth** (App Service Authentication, provider Microsoft) | Platforma validează token-ul Entra înainte să ajungă la cod; claims în header-ul `X-MS-CLIENT-PRINCIPAL` | Identitate reală, roluri de aplicație, audit; custom connector cu OAuth 2.0 Entra ID (Ziua 20) |
| API Management | Gateway în față | Rate limiting, transformări, mai multe API-uri |

Cheile sunt **secrete partajate** (fără identitate, rotație manuală). Easy Auth = „cine ești”, nu doar „știi parola”.

> Local (`func start`) cheile **nu** sunt verificate — orice apel trece. Testează autorizarea abia în Azure.

### 1.7 Managed identity către Dataverse

```
 Function (MI) ──► IMDS / endpoint MI local al platformei ──► Entra ID: token pentru
                                                             https://<org>.crm4.dynamics.com/.default
      │                                                                 │
      └────────────── Authorization: Bearer <token> ────────────────────┘──► Dataverse:
                                                                          caută systemuser cu
                                                                          applicationid = appId-ul MI
```

- **System-assigned MI**: legată de ciclul de viață al Function App-ului (se șterge odată cu ea). **User-assigned MI**: resursă separată, refolosibilă de mai multe aplicații.
- Fiecare MI are un **service principal** în Entra (vizibil în *Enterprise applications*, filtrul *Managed Identities*) cu un **Application ID**. Acest Application ID îl folosești pentru a crea **application user**-ul în `RCM-DEV` — exact ca în Ziua 17, dar **fără secret**.
- Cerința: același tenant pentru Azure și Power Platform.
- **Nu confunda** cu funcționalitatea *Power Platform managed identity* (identitate gestionată pentru pluginuri/Dataverse care accesează resurse Azure, configurată prin federated credentials) — aceea e direcția inversă (Dataverse → Azure). Azi facem Azure → Dataverse.
- În cod: `DefaultAzureCredential` (pachetul `Azure.Identity`) încearcă pe rând: variabile de mediu, workload identity, **managed identity**, Visual Studio, **Azure CLI**, Azure PowerShell, azd... → în Azure folosește MI, local folosește contul tău `az login`. Același cod, zero secrete.
- În producție, Microsoft recomandă să restrângi lanțul (de ex. `ManagedIdentityCredential` direct sau variabila `AZURE_TOKEN_CREDENTIALS`) pentru predictibilitate și performanță — verifică documentația `Azure.Identity`.
- `ServiceClient` acceptă un **token provider**: `new ServiceClient(Uri instanceUrl, Func<string, Task<string>> tokenProviderFunction, bool useUniqueInstance, ILogger logger)`.

### 1.8 Key Vault references și Application Insights

- App setting cu valoarea `@Microsoft.KeyVault(SecretUri=https://kv-rcm-dev-xx.vault.azure.net/secrets/external-api-key/)` sau `@Microsoft.KeyVault(VaultName=kv-rcm-dev-xx;SecretName=external-api-key)`. Platforma rezolvă secretul cu **identitatea aplicației** (MI) → codul citește doar `IConfiguration["ExternalApi:ApiKey"]`.
- Key Vault în modul **RBAC**: MI primește rolul **Key Vault Secrets User** pe vault.
- **Application Insights**: `APPLICATIONINSIGHTS_CONNECTION_STRING` în app settings; în isolated worker adaugi pachetele `Microsoft.ApplicationInsights.WorkerService` + `Microsoft.Azure.Functions.Worker.ApplicationInsights`. Vezi *Live metrics*, *Failures*, *Transaction search*, `traces` / `requests` în Logs (KQL).

---

## 2. Setări și instalări

### 2.1 Unelte locale (Windows, PowerShell)

| Unealtă | Comandă | Verificare |
|---|---|---|
| .NET 10 SDK | `winget install --id Microsoft.DotNet.SDK.10 -e` | `dotnet --list-sdks` arată `10.0.x` |
| Azure CLI | `winget install --id Microsoft.AzureCLI -e` | `az version` |
| Azure Functions Core Tools v4 | `winget install --id Microsoft.Azure.FunctionsCoreTools -e` sau `npm install -g azure-functions-core-tools@4 --unsafe-perm true` | `func --version` → `4.x` (o versiune recentă, care cunoaște `net10.0`) |
| Azurite | `npm install -g azurite` (sau extensia VS Code *Azurite*) | `azurite --version` |
| VS Code: extensii | *Azure Functions* (`ms-azuretools.vscode-azurefunctions`), *Azure Resources*, *C# Dev Kit* | apare iconița Azure în bara laterală |

Redeschide terminalul după instalare (PATH). **De ce Core Tools recent:** versiunile vechi nu oferă `--target-framework net10.0`; verifică cu `func init --help`.

> Visual Studio 2026 cu workload-ul *Azure development* oferă aceleași șabloane (*Azure Functions*, „.NET 10 Isolated”) dacă preferi IDE-ul.

### 2.2 Azure: login, subscription, resource group

```powershell
az login --tenant <tenant-id>           # același tenant ca Power Platform
az account list -o table
az account set --subscription "<numele sau id-ul subscription-ului>"
az group create --name rg-rcm-dev --location westeurope
```

**De ce `westeurope`:** environment-ul Power Platform e în regiunea Europe (`crm4`) — latență mică și rezidența datelor în UE.

Înregistrează resource provider-ii (o singură dată per subscription; durează câteva minute):

```powershell
az provider register --namespace Microsoft.Web
az provider register --namespace Microsoft.Storage
az provider register --namespace Microsoft.Insights
az provider register --namespace Microsoft.OperationalInsights
az provider register --namespace Microsoft.KeyVault
az extension add --name application-insights --upgrade
```

**Verificare:** `az group show -n rg-rcm-dev -o table` arată `Succeeded`.

### 2.3 Cost

Flex Consumption are un grant gratuit lunar de execuții; storage-ul, Key Vault și Application Insights costă cenți/lună la volumul unui laborator. Setează un **budget** în *Cost Management* (de ex. 10 EUR, alertă la 80%). La final de curs: `az group delete -n rg-rcm-dev`.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Creează proiectul (15 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\azure\functions
func init RecruitmentCrm.Functions --worker-runtime dotnet-isolated --target-framework net10.0
cd RecruitmentCrm.Functions
func new --name VerifyCandidate --template "HTTP trigger" --authlevel function
func new --name StaleCandidatesTimer --template "Timer trigger"

dotnet add package Microsoft.Azure.Functions.Worker.Extensions.Http.AspNetCore
dotnet add package Microsoft.Azure.Functions.Worker.Extensions.Timer
dotnet add package Microsoft.ApplicationInsights.WorkerService
dotnet add package Microsoft.Azure.Functions.Worker.ApplicationInsights
dotnet add package Azure.Identity
dotnet add package Microsoft.PowerPlatform.Dataverse.Client
```

Verifică `RecruitmentCrm.Functions.csproj`: `<TargetFramework>net10.0</TargetFramework>`, `<AzureFunctionsVersion>v4</AzureFunctionsVersion>`, `<OutputType>Exe</OutputType>`, pachetele `Microsoft.Azure.Functions.Worker` și `Microsoft.Azure.Functions.Worker.Sdk`. Dacă template-ul a generat fișierele funcțiilor în rădăcină, mută-le în `Functions/` (namespace `RecruitmentCrm.Functions.Functions`) — le rescriem mai jos.

`func init` generează și `.gitignore` care conține `local.settings.json`. **Verifică** — e esențial.

### Pasul 2 — `local.settings.json` (5 min)

```json
{
  "IsEncrypted": false,
  "Values": {
    "AzureWebJobsStorage": "UseDevelopmentStorage=true",
    "FUNCTIONS_WORKER_RUNTIME": "dotnet-isolated",
    "Dataverse__Url": "https://<org>.crm4.dynamics.com",
    "Verification__BlockedDomains": "example.invalid;spam.test",
    "StaleCandidatesSchedule": "0 0 2 * * *"
  }
}
```

- `__` (dublu underscore) devine `:` în `IConfiguration` → `Dataverse:Url`.
- `UseDevelopmentStorage=true` → Azurite.
- Fișierul **nu se urcă** în Azure la publish și **nu intră în Git**. În Azure aceleași chei devin *App settings*.

### Pasul 3 — Token provider pentru Dataverse (15 min)

`Services/DataverseTokenProvider.cs`:

```csharp
using Azure.Core;

namespace RecruitmentCrm.Functions.Services;

/// <summary>
/// Obține token-uri Entra pentru Dataverse folosind TokenCredential (managed identity în Azure,
/// contul Azure CLI local). Păstrează token-ul în cache până cu 5 minute înainte de expirare.
/// </summary>
public sealed class DataverseTokenProvider(TokenCredential credential)
{
    private readonly SemaphoreSlim _lock = new(1, 1);
    private AccessToken _cached;

    public async Task<string> GetTokenAsync(string instanceUri)
    {
        if (_cached.ExpiresOn > DateTimeOffset.UtcNow.AddMinutes(5))
        {
            return _cached.Token;
        }

        await _lock.WaitAsync();
        try
        {
            if (_cached.ExpiresOn > DateTimeOffset.UtcNow.AddMinutes(5))
            {
                return _cached.Token;
            }

            // Scope-ul este rădăcina organizației + "/.default"
            var resource = new Uri(instanceUri).GetLeftPart(UriPartial.Authority);
            var context = new TokenRequestContext([$"{resource}/.default"]);
            _cached = await credential.GetTokenAsync(context, CancellationToken.None);
            return _cached.Token;
        }
        finally
        {
            _lock.Release();
        }
    }
}
```

### Pasul 4 — `Program.cs` (15 min)

```csharp
using Azure.Core;
using Azure.Identity;
using Microsoft.Azure.Functions.Worker.Builder;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.PowerPlatform.Dataverse.Client;
using RecruitmentCrm.Functions.Services;

var builder = FunctionsApplication.CreateBuilder(args);

// ASP.NET Core integration pentru HTTP triggers (HttpRequest / IActionResult)
builder.ConfigureFunctionsWebApplication();

// Application Insights în procesul worker
builder.Services
    .AddApplicationInsightsTelemetryWorkerService()
    .ConfigureFunctionsApplicationInsights();

// Implicit, provider-ul App Insights reține doar Warning+; eliminăm regula ca să vedem și Information
builder.Logging.Services.Configure<LoggerFilterOptions>(options =>
{
    var rule = options.Rules.FirstOrDefault(r =>
        r.ProviderName == "Microsoft.Extensions.Logging.ApplicationInsights.ApplicationInsightsLoggerProvider");
    if (rule is not null)
    {
        options.Rules.Remove(rule);
    }
});

// Identitatea: MI în Azure, Azure CLI / VS local. Fără secrete.
builder.Services.AddSingleton<TokenCredential>(_ => new DefaultAzureCredential());
builder.Services.AddSingleton<DataverseTokenProvider>();

builder.Services.AddSingleton(sp =>
{
    var config = sp.GetRequiredService<IConfiguration>();
    var url = config["Dataverse:Url"]
              ?? throw new InvalidOperationException("Lipsește setarea Dataverse:Url");
    var tokens = sp.GetRequiredService<DataverseTokenProvider>();
    var logger = sp.GetRequiredService<ILogger<ServiceClient>>();

    return new ServiceClient(
        new Uri(url),
        tokenProviderFunction: tokens.GetTokenAsync,
        useUniqueInstance: true,
        logger: logger);
});

builder.Build().Run();
```

> `ServiceClient` înregistrat ca singleton este reutilizat între execuții (conexiune caldă). Pentru scenarii cu multe operații paralele poți folosi `serviceClient.Clone()` per operație — vezi documentația `ServiceClient`.

### Pasul 5 — HTTP trigger `VerifyCandidate` (25 min)

`Models/VerifyCandidateModels.cs`:

```csharp
namespace RecruitmentCrm.Functions.Models;

public sealed record VerifyCandidateRequest(Guid? CandidateId, string Email, string? ExternalId);

public sealed record VerifyCandidateResponse(
    string Email,
    bool Verified,
    int RiskScore,
    string Reason,
    DateTimeOffset CheckedAtUtc,
    bool DataverseUpdated);
```

`Functions/VerifyCandidateFunction.cs`:

```csharp
using System.Net.Mail;
using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Microsoft.PowerPlatform.Dataverse.Client;
using Microsoft.Xrm.Sdk;
using RecruitmentCrm.Functions.Models;

namespace RecruitmentCrm.Functions.Functions;

public sealed class VerifyCandidateFunction(
    ServiceClient dataverse,
    IConfiguration config,
    ILogger<VerifyCandidateFunction> logger)
{
    [Function("VerifyCandidate")]
    public async Task<IActionResult> Run(
        [HttpTrigger(AuthorizationLevel.Function, "post", Route = "candidates/verify")] HttpRequest req,
        CancellationToken cancellationToken)
    {
        VerifyCandidateRequest? input;
        try
        {
            input = await req.ReadFromJsonAsync<VerifyCandidateRequest>(cancellationToken);
        }
        catch (System.Text.Json.JsonException)
        {
            return new BadRequestObjectResult(new { error = "Body JSON invalid." });
        }

        if (input is null || string.IsNullOrWhiteSpace(input.Email) || !MailAddress.TryCreate(input.Email, out var mail))
        {
            return new BadRequestObjectResult(new { error = "Câmpul 'email' este obligatoriu și trebuie să fie valid." });
        }

        // --- Simularea sistemului extern de verificare ---
        var blocked = (config["Verification:BlockedDomains"] ?? string.Empty)
            .Split(';', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        var isBlocked = blocked.Contains(mail.Host, StringComparer.OrdinalIgnoreCase);

        // Scor deterministic (același e-mail => același scor), ca re-rularea să fie idempotentă
        var hash = SHA256.HashData(Encoding.UTF8.GetBytes(mail.Address.ToLowerInvariant()));
        var riskScore = isBlocked ? 100 : hash[0] % 60; // 0–59 pentru domenii permise
        var verified = riskScore < 50;
        var reason = isBlocked ? "Domeniu blocat" : verified ? "OK" : "Risc ridicat";

        // --- Scriere opțională în Dataverse (identitatea: managed identity) ---
        var updated = false;
        if (input.CandidateId is Guid candidateId)
        {
            var candidate = new Entity("rcm_candidate", candidateId)
            {
                ["rcm_score"] = 100 - riskScore
            };
            await dataverse.UpdateAsync(candidate, cancellationToken);
            updated = true;
        }

        logger.LogInformation("Verificare {Email}: verified={Verified}, risk={Risk}, updated={Updated}",
            mail.Address, verified, riskScore, updated);

        return new OkObjectResult(new VerifyCandidateResponse(
            mail.Address, verified, riskScore, reason, DateTimeOffset.UtcNow, updated));
    }
}
```

> Am setat `rcm_score` (0–100) ca „scor de încredere”. Dacă în Ziua 2 ai pus validare de business pe scor, ajustează formula.

### Pasul 6 — Timer trigger (15 min)

`Functions/StaleCandidatesTimerFunction.cs`:

```csharp
using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Logging;
using Microsoft.PowerPlatform.Dataverse.Client;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Query;

namespace RecruitmentCrm.Functions.Functions;

public sealed class StaleCandidatesTimerFunction(
    ServiceClient dataverse,
    ILogger<StaleCandidatesTimerFunction> logger)
{
    private const int StatusScreening = 105000001;
    private const int SourceAzureFunction = 105000001;

    // %StaleCandidatesSchedule% citește expresia NCRONTAB din app settings
    [Function("StaleCandidatesTimer")]
    public async Task Run([TimerTrigger("%StaleCandidatesSchedule%")] TimerInfo timer, CancellationToken ct)
    {
        if (timer.IsPastDue)
        {
            logger.LogWarning("Execuția timer-ului este întârziată (past due).");
        }

        var query = new QueryExpression("rcm_candidate")
        {
            ColumnSet = new ColumnSet("rcm_name", "rcm_email", "modifiedon"),
            Criteria =
            {
                Conditions =
                {
                    new ConditionExpression("rcm_status", ConditionOperator.Equal, StatusScreening),
                    new ConditionExpression("modifiedon", ConditionOperator.LessThan, DateTime.UtcNow.AddDays(-7))
                }
            },
            TopCount = 500
        };

        var result = await dataverse.RetrieveMultipleAsync(query, ct);
        logger.LogInformation("Candidați blocați în Screening de peste 7 zile: {Count}", result.Entities.Count);

        if (result.Entities.Count == 0)
        {
            return;
        }

        var names = string.Join(", ", result.Entities.Take(20).Select(e => e.GetAttributeValue<string>("rcm_name")));
        var log = new Entity("rcm_flowerrorlog")
        {
            ["rcm_name"] = $"StaleCandidates {DateTime.UtcNow:yyyy-MM-dd}",
            ["rcm_flowname"] = "RecruitmentCrm.Functions/StaleCandidatesTimer",
            ["rcm_errormessage"] = $"{result.Entities.Count} candidați în Screening > 7 zile: {names}",
            ["rcm_source"] = new OptionSetValue(SourceAzureFunction)
        };
        await dataverse.CreateAsync(log, ct);
    }
}
```

> Sintaxa `%Nume%` în atributul trigger-ului citește expresia din configurare (app settings în Azure, `Values` în local.settings.json). Am folosit o cheie simplă, fără ierarhie, ca să evităm ambiguitatea `:` vs `__`. Avantaj: schimbi programul fără redeploy.

### Pasul 7 — Rulează local (15 min)

Terminal 1:

```powershell
azurite --silent --location C:\roweb\DynamicGit\Learn\.azurite
```

(Adaugă `.azurite/` în `.gitignore`.)

Terminal 2:

```powershell
az login --tenant <tenant-id>   # DefaultAzureCredential va folosi acest cont local
cd C:\roweb\DynamicGit\Learn\src\azure\functions\RecruitmentCrm.Functions
func start
```

Terminal 3:

```powershell
$body = @{ email = "ana.pop@contoso.com"; candidateId = "<guid-candidat-din-RCM-DEV>" } | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri "http://localhost:7071/api/candidates/verify" -Body $body -ContentType "application/json"
```

**Rezultat:** JSON cu `verified`, `riskScore`; în Dataverse, scorul candidatului se actualizează, iar *Modified By* = **contul tău** (local, identitatea e utilizatorul tău Azure CLI).

Testează timer-ul manual (fără să aștepți ora 02:00) — endpoint-ul admin local:

```powershell
Invoke-RestMethod -Method Post -Uri "http://localhost:7071/admin/functions/StaleCandidatesTimer" -Body '{}' -ContentType "application/json"
```

### Pasul 8 — Infrastructura în Azure (20 min)

Salvează scriptul în `src/azure/infra/day18-functions.ps1`:

```powershell
# Ziua 18 – infrastructură Function App (rulează din PowerShell, după az login)
param(
    [Parameter(Mandatory)] [string] $Suffix,          # ex. "ap01" – unic global (litere mici + cifre)
    [Parameter(Mandatory)] [string] $DataverseUrl     # ex. "https://<org>.crm4.dynamics.com"
)

$ErrorActionPreference = "Stop"
$rg       = "rg-rcm-dev"
$location = "westeurope"
$storage  = "strcmdev$Suffix"
$func     = "func-rcm-dev-$Suffix"
$law      = "log-rcm-dev"
$appi     = "appi-rcm-dev"
$kv       = "kv-rcm-dev-$Suffix"

az group create -n $rg -l $location | Out-Null

az storage account create -n $storage -g $rg -l $location `
    --sku Standard_LRS --allow-blob-public-access false --min-tls-version TLS1_2 | Out-Null

az monitor log-analytics workspace create -g $rg -n $law -l $location | Out-Null
az monitor app-insights component create --app $appi -g $rg -l $location --workspace $law | Out-Null

# Flex Consumption, .NET 10 isolated (listează versiunile cu: az functionapp list-flexconsumption-runtimes -l westeurope)
az functionapp create -g $rg -n $func `
    --storage-account $storage `
    --flexconsumption-location $location `
    --runtime dotnet-isolated --runtime-version 10.0 `
    --app-insights $appi | Out-Null

# System-assigned managed identity
$principalId = az functionapp identity assign -g $rg -n $func --query principalId -o tsv
$appId = az ad sp show --id $principalId --query appId -o tsv
Write-Host "MI principalId (object id): $principalId"
Write-Host "MI appId (pentru application user în Power Platform): $appId"

# Key Vault cu RBAC
az keyvault create -n $kv -g $rg -l $location --enable-rbac-authorization true | Out-Null
$kvId = az keyvault show -n $kv --query id -o tsv
az role assignment create --role "Key Vault Secrets User" `
    --assignee-object-id $principalId --assignee-principal-type ServicePrincipal --scope $kvId | Out-Null

# App settings (fără secrete în clar)
az functionapp config appsettings set -g $rg -n $func --settings `
    "Dataverse__Url=$DataverseUrl" `
    "Verification__BlockedDomains=example.invalid;spam.test" `
    "StaleCandidatesSchedule=0 0 2 * * *" `
    "ExternalApi__ApiKey=@Microsoft.KeyVault(VaultName=$kv;SecretName=external-api-key)" | Out-Null

Write-Host "Gata: $func"
```

Rulează:

```powershell
cd C:\roweb\DynamicGit\Learn\src\azure\infra
.\day18-functions.ps1 -Suffix ap01 -DataverseUrl "https://<org>.crm4.dynamics.com"
```

Adaugă un secret de test în vault (contul tău are nevoie de rolul **Key Vault Secrets Officer** pe vault):

```powershell
$me = az ad signed-in-user show --query id -o tsv
$kvId = az keyvault show -n kv-rcm-dev-ap01 --query id -o tsv
az role assignment create --role "Key Vault Secrets Officer" --assignee-object-id $me --assignee-principal-type User --scope $kvId
az keyvault secret set --vault-name kv-rcm-dev-ap01 --name external-api-key --value "demo-key-ziua-20"
```

**Verificare Key Vault reference:** portal → Function App → *Settings → Environment variables* → `ExternalApi__ApiKey` are indicatorul verde *Key vault Reference* (status *Resolved*). Dacă e roșu: lipsă rol sau MI neactivă.

> **De ce RBAC și nu access policies:** RBAC este modelul recomandat, unificat cu restul Azure, auditat în Activity Log.

> Pentru `AzureWebJobsStorage` poți elimina și cheia storage-ului folosind identitatea (setări `AzureWebJobsStorage__accountName` + roluri *Storage Blob Data Owner* etc.). Flex Consumption creat din CLI poate configura deja asta — verifică în *Environment variables*.

### Pasul 9 — Application user pentru managed identity (10 min)

1. PPAC → `RCM-DEV` → *Settings → Users + permissions → Application users → + New app user → + Add an app*.
2. Caută după **appId**-ul afișat de script (managed identity apare ca enterprise application cu numele Function App-ului, `func-rcm-dev-ap01`).
3. BU root, rol `RCM Administrator` (sau `RCM Integration`). *Create*.

> Dacă MI nu apare în căutarea din PPAC (comportamentul UI se schimbă), alternativa este crearea prin Web API: `POST /api/data/v9.2/systemusers` cu `{"applicationid":"<appId>","businessunitid@odata.bind":"/businessunits(<root-bu-id>)"}` (făcut de un System Administrator), apoi atribuirea rolului. Verifică documentația *Manage application users*.

### Pasul 10 — Deploy și test în Azure (15 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\azure\functions\RecruitmentCrm.Functions
func azure functionapp publish func-rcm-dev-ap01
```

(Alternativ VS Code: paleta → *Azure Functions: Deploy to Function App...*.)

Ia cheia funcției și apelează:

```powershell
$key = az functionapp function keys list -g rg-rcm-dev -n func-rcm-dev-ap01 --function-name VerifyCandidate --query default -o tsv
$body = @{ email = "ion.ionescu@fabrikam.com"; candidateId = "<guid>" } | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri "https://func-rcm-dev-ap01.azurewebsites.net/api/candidates/verify" `
    -Headers @{ "x-functions-key" = $key } -Body $body -ContentType "application/json"
```

> Hostname-ul Function App-ului poate include un sufix unic de regiune în cazul aplicațiilor noi (*unique default hostname*). Copiază URL-ul exact din *Overview* sau: `az functionapp show -g rg-rcm-dev -n func-rcm-dev-ap01 --query defaultHostName -o tsv`.

**Verificare:** candidatul are *Modified By* = `func-rcm-dev-ap01` (application user-ul MI). Fără cheie → **401**.

### Pasul 11 — Easy Auth (opțional în laborator, obligatoriu pentru examen) (10 min)

1. Portal → Function App → *Settings → Authentication → Add identity provider → Microsoft*.
2. *Create new app registration* (nume `func-rcm-dev-ap01-auth`), *Current tenant – Single tenant*.
3. *Restrict access*: **Require authentication**; *Unauthenticated requests*: **HTTP 401** (pentru API-uri; nu redirect la login).
4. Salvează. Acum apelurile fără `Authorization: Bearer <token>` cu audiența `api://<client-id-auth>` primesc 401 înainte de cod.
5. Test cu token obținut din Azure CLI (necesită ca app registration-ul să expună un scope sau să accepte Azure CLI ca client autorizat — altfel folosești clientul din Ziua 5):

```powershell
$token = az account get-access-token --resource "api://<client-id-auth>" --query accessToken -o tsv
```

Discuție: cu Easy Auth poți seta funcția pe `AuthorizationLevel.Anonymous` (identitatea e verificată de platformă) sau păstra și cheia (defense in depth). În Ziua 20, custom connector-ul folosește OAuth 2.0 cu Entra ID către acest tip de API.

### Pasul 12 — Application Insights și commit (5 min)

Portal → `appi-rcm-dev` → *Logs*:

```kusto
requests
| where timestamp > ago(1h)
| project timestamp, name, resultCode, duration, success
| order by timestamp desc

traces
| where message startswith "Verificare"
| order by timestamp desc
```

```powershell
cd C:\roweb\DynamicGit\Learn
git status        # local.settings.json NU trebuie să apară
git add src/azure/functions src/azure/infra
git commit -m "Day 18: Azure Functions (.NET 10 isolated) with managed identity to Dataverse"
```

---

## 4. Testare și verificare

- [ ] `func --version` 4.x, `dotnet --list-sdks` conține 10.0.
- [ ] Proiectul țintește `net10.0`, isolated worker, `AzureFunctionsVersion` v4.
- [ ] `local.settings.json` este în `.gitignore` și nu apare în `git status`.
- [ ] `VerifyCandidate` local întoarce 200 pentru e-mail valid, 400 pentru body invalid.
- [ ] Timer-ul rulează manual prin endpoint-ul admin local și creează un rând de log dacă există candidați „stale”.
- [ ] Function App pe **Flex Consumption** în `rg-rcm-dev`, West Europe.
- [ ] Managed identity activă, application user creat, rol RCM atribuit.
- [ ] Apelul în Azure fără cheie → 401; cu cheie → 200; *Modified By* = MI.
- [ ] Key Vault reference *Resolved*.
- [ ] Application Insights arată requests și traces.
- [ ] Niciun secret în cod sau în repo.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| `func init` nu acceptă `net10.0` | Core Tools vechi | Actualizează Core Tools; `func init --help` |
| `Value cannot be null (AzureWebJobsStorage)` / timer nu pornește local | Azurite oprit | Pornește Azurite |
| `DefaultAzureCredential failed to retrieve a token` local | Nu ești logat cu `az login` sau tenant greșit | `az login --tenant <id>`; verifică `az account show` |
| Dataverse 401/403 în Azure | Lipsește application user pentru MI sau rol insuficient | Creează app user cu appId-ul MI |
| „The user is not a member of the organization” | Tenant diferit între Azure și Power Platform | Același tenant obligatoriu |
| Key Vault reference roșu | MI fără *Key Vault Secrets User* sau nume secret greșit | Rol pe vault, verifică `SecretName` |
| HTTP 500 fără detalii | Excepție nelogată | App Insights → *Failures*; `func azure functionapp logstream` (unde e suportat) |
| Timeout la ~230 s | Limita HTTP | Mută procesarea în coadă / Durable Functions |
| Timer rulează de două ori | `RunOnStartup = true` sau două aplicații pe același storage cu același nume de host | Elimină RunOnStartup; storage separat |
| Cold start mare | Scale to zero | Flex: *always ready instances*; Premium |
| Deploy reușit, funcții lipsă | Build pe alt TFM / lipsește `FUNCTIONS_WORKER_RUNTIME` | Verifică app settings și log-ul de deploy |

---

## 6. Extensii opționale

1. **User-assigned managed identity** în loc de system-assigned: `DefaultAzureCredential(new DefaultAzureCredentialOptions { ManagedIdentityClientId = "<client-id>" })`.
2. **Bicep** pentru infrastructură în `src/azure/infra/main.bicep` (deploy cu `az deployment group create`).
3. **Durable Functions** pentru verificare în mai mulți pași (fan-out/fan-in).
4. **Middleware** în isolated worker pentru corelare (`x-correlation-id`) și logging structurat.
5. **API Management** în fața funcției, cu politică de rate limiting — util în Ziua 20.

---

## 7. Sumar — ce trebuie reținut

- Azure Functions pentru .NET noi: **isolated worker model** (in-process e retras), runtime **v4**, .NET 10.
- `func init <nume> --worker-runtime dotnet-isolated --target-framework net10.0`; `func new --template "HTTP trigger" --authlevel function`.
- `Program.cs`: `FunctionsApplication.CreateBuilder(args)`, `ConfigureFunctionsWebApplication()`, DI, App Insights, `Build().Run()`.
- `local.settings.json` = doar local, **niciodată în Git**; în Azure devine *App settings*; `__` ↔ `:`.
- **NCRONTAB** are 6 câmpuri (cu secunde); fus orar implicit **UTC**; timer-ul are singleton lock prin storage (Azurite local).
- Hosting: **Flex Consumption** = recomandat pentru serverless nou (Linux, VNet, always ready); Linux Consumption este legacy (retragere anunțată); **Premium** = fără cold start; HTTP are limită de ~**230 s**.
- **Function keys** (`x-functions-key` / `?code=`) = secret partajat; **Easy Auth** = validare token Entra de către platformă, înainte de cod.
- Local, cheile nu sunt verificate.
- **Managed identity**: system-assigned (legată de resursă) vs user-assigned (refolosibilă); fără secrete, rotație automată.
- MI → Dataverse: creezi **application user** cu **appId**-ul MI + security role; Azure și Power Platform în **același tenant**.
- Cod: `DefaultAzureCredential` + `ServiceClient(Uri, Func<string, Task<string>> tokenProvider, ...)`, scope `https://<org>.crm4.dynamics.com/.default`.
- **Key Vault references**: `@Microsoft.KeyVault(VaultName=...;SecretName=...)`, MI cu rolul **Key Vault Secrets User**.
- **Application Insights** prin `APPLICATIONINSIGHTS_CONNECTION_STRING` + pachetele worker; KQL pe `requests` și `traces`.
- Nu confunda *Azure MI → Dataverse* (application user) cu *Power Platform managed identity* (Dataverse/pluginuri → Azure).
