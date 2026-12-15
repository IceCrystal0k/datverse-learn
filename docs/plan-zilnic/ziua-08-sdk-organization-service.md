# Ziua 08 — Dataverse SDK și Organization Service

> Săptămâna 2 · ~5,5 h · Traseu Microsoft Learn: *Extend Dataverse with code and Azure compute* — modulul despre Dataverse SDK pentru .NET / Organization Service · Test: [ziua-08-test.md](../teste/ziua-08-test.md)

## Obiectivele zilei

1. Te conectezi la Dataverse dintr-o aplicație **.NET 10** cu `ServiceClient` (`Microsoft.PowerPlatform.Dataverse.Client`). Folosești trei tipuri de connection string: OAuth interactiv, ClientSecret și Certificate.
2. Lucrezi și **late-bound** (`Entity`), și **early-bound** (clase generate cu `pac modelbuilder build`).
3. Interoghezi cu **QueryExpression**, **QueryByAttribute**, **FetchXML** și **LINQ**. Știi când e potrivit fiecare.
4. Tratezi **paginarea** (`PagingInfo`, `PagingCookie`, `MoreRecords`, limita de 5.000).
5. Folosești operații în lot: `ExecuteMultipleRequest`, `ExecuteTransactionRequest`, `CreateMultiple`/`UpdateMultiple`.
6. Compari Organization Service cu Web API. Explici **service protection limits** și strategia de retry.

## Prerechizite (ce trebuie să existe din zilele anterioare)

| Element | Din ziua | Verificare |
|---|---|---|
| Tabela `rcm_candidate` cu `rcm_name`, `rcm_email` (alternate key), `rcm_phone`, `rcm_score`, `rcm_status`, `rcm_externalid` | 02 | Solution → Tables → Candidat → Keys |
| Câțiva candidați de test | 02–03 | view-ul *Active Candidates* |
| App registration Entra ID + **Application User** în RCM-DEV cu rol `RCM Administrator` (sau System Administrator, în laborator) | 05 | PPAC → Environment → Settings → Users + permissions → Application users |
| `src/clients/RecruitmentCrm.WebApiClient` (pentru comparație) | 05 | — |
| .NET 10 SDK, PAC CLI | 01 | `dotnet --list-sdks`, `pac --version` |

> **Valorile choice:** în acest plan presupunem `rcm_status`: New = 105000000, Screening = 105000001, Interview = 105000002, Approved = 105000003, Rejected = 105000004 (prefixul de opțiuni este 10500). Verifică valorile reale în *Table → Columns → Status → Choices* și ajustează constantele.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | SDK vs Web API, ServiceClient, query APIs, paginare, bulk, limite |
| Laborator | 150 min | `RecruitmentCrm.SdkConsole`: conectare, query-uri, paginare, update, bulk, early-bound |
| Testare + întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-08-test.md) |
| Recapitulare | 30 min | Sumar, commit |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

În documentația Dataverse (*Developer*):

- **Use the Dataverse SDK for .NET** (Organization Service, `IOrganizationService`);
- **Build queries with QueryExpression**, **Query data using FetchXml**, **Build queries with LINQ**, **QueryByAttribute**;
- **Page results** (QueryExpression și FetchXML);
- **Late-bound and early-bound programming**, **Generate early-bound classes** (`pac modelbuilder`);
- **Execute multiple requests** (ExecuteMultiple), **Execute messages in a single transaction** (ExecuteTransaction);
- **Use bulk operation messages** (CreateMultiple, UpdateMultiple, UpsertMultiple, DeleteMultiple);
- **Service protection API limits**;
- documentația **ServiceClient** / *Dataverse.Client*.

Pe Learn: traseul *Extend Dataverse with code and Azure compute*, modulul despre SDK.

### 1.2 Arhitectura

```
 Aplicația ta (.NET 10)                Dataverse
 ┌─────────────────────────┐           ┌──────────────────────────────┐
 │ ServiceClient           │  HTTPS    │ Organization Service         │
 │ (IOrganizationService,  │ ────────► │  endpoint .../XRMServices/   │
 │  IOrganizationService-  │  OAuth    │  2011/Organization.svc/web   │
 │  Async2)                │  token    │  ▼                           │
 │  - MSAL intern          │           │ Event pipeline (pluginuri!)  │
 │  - retry 429 intern     │           │  ▼                           │
 └─────────────────────────┘           │ Azure SQL / storage          │
                                       └──────────────────────────────┘
 Același pipeline ca Web API (/api/data/v9.2) → aceleași pluginuri, aceeași securitate.
```

- `IOrganizationService` are 7 metode: `Create`, `Retrieve`, `RetrieveMultiple`, `Update`, `Delete`, `Associate`/`Disassociate` și **`Execute(OrganizationRequest)`**. Prin `Execute` trimiți orice mesaj (inclusiv Custom API).
- `ServiceClient` (din `Microsoft.PowerPlatform.Dataverse.Client`) este clientul modern pentru .NET 6+ și .NET Framework 4.6.2+. Înlocuiește `CrmServiceClient` (`Microsoft.Xrm.Tooling.Connector`), care merge doar pe .NET Framework.
- `ServiceClient` este **thread-safe pentru reutilizare**. Creează unul per aplicație (singleton) și folosește `Clone()` dacă vrei instanțe separate pentru paralelism.
- **În pluginuri nu folosești `ServiceClient`.** Acolo primești `IOrganizationService` din `IOrganizationServiceFactory` (Ziua 7).

### 1.3 Connection strings pentru `ServiceClient`

| Tip | Exemplu | Când |
|---|---|---|
| **OAuth (interactiv, user-delegated)** | `AuthType=OAuth;Url=https://<org>.crm4.dynamics.com;Username=ana@contoso.onmicrosoft.com;AppId=51f81489-12ee-4a9e-aaae-a2591f45987d;RedirectUri=app://58145B91-0C36-4500-8554-080854F2AC97;LoginPrompt=Auto` | dezvoltare, unelte rulate de un om. AppId/RedirectUri de mai sus sunt valorile de exemplu Microsoft, **doar pentru dev/test** (verifică în documentație). În producție, propriul app registration. |
| **ClientSecret (app-only, S2S)** | `AuthType=ClientSecret;Url=https://<org>.crm4.dynamics.com;ClientId=<appId>;ClientSecret=<secret>` | servicii, joburi. Necesită **Application User** în environment, cu rol de securitate. |
| **Certificate (app-only)** | `AuthType=Certificate;Url=https://<org>.crm4.dynamics.com;ClientId=<appId>;Thumbprint=<thumbprint>;StoreName=My` | ca ClientSecret, dar mai sigur (fără secret text). Certificatul e în store-ul local sau în Key Vault. |

> În Azure (Ziua 18) vei folosi **Managed Identity**, prin constructorul `ServiceClient(Uri, Func<string, Task<string>> tokenProvider)` cu `DefaultAzureCredential`. Nu ai nevoie de connection string cu secret.

### 1.4 Late-bound vs early-bound

| | Late-bound (`Entity`) | Early-bound (clase generate) |
|---|---|---|
| Cod | `e["rcm_score"] = 80` | `c.rcm_Score = 80` |
| Erori de nume | la runtime | la compilare |
| IntelliSense | nu | da |
| Schimbări de schemă | nu cer regenerare | trebuie regenerat (`pac modelbuilder build`) |
| Cod generic (orice tabelă) | ideal | incomod |
| LINQ | `CreateQuery("rcm_candidate")` | `ctx.rcm_CandidateSet` |
| Pluginuri | foarte folosit (fără dependențe) | posibil (clasele sunt incluse în assembly) |

Generare (PAC CLI; opțiunile pot varia, verifică `pac modelbuilder build help`):

```powershell
pac modelbuilder build `
  --outdirectory .\Model `
  --namespace RecruitmentCrm.SdkConsole.Model `
  --entitynamesfilter "rcm_candidate;rcm_application;rcm_jobopening" `
  --serviceContextName RecruitmentContext
```

### 1.5 Cele patru moduri de a interoga

| API | Puncte forte | Limitări |
|---|---|---|
| **QueryExpression** | obiectual, compus dinamic, `LinkEntity` pentru join-uri, `FilterExpression` imbricate | verbos; nu suportă direct agregări |
| **QueryByAttribute** | foarte simplu: egalitate pe una sau mai multe coloane (AND) | doar egalitate, fără OR, fără join |
| **FetchXML** | **agregări** (count, sum, avg, groupby), îl poți copia din Advanced Find / view-uri, funcționează identic în Web API (`?fetchXml=`) | string XML, trebuie construit atent |
| **LINQ** (`OrganizationServiceContext`) | sintaxă familiară C# | se traduce în QueryExpression; operatori limitați (fără `GroupBy` complet, join-uri limitate); context cu tracking de stare |

### 1.6 Paginare

- `RetrieveMultiple` întoarce **implicit maxim 5.000 de înregistrări** per pagină (pentru tabele standard). Dacă sunt mai multe, `EntityCollection.MoreRecords = true` și primești un `PagingCookie`.
- Pentru pagina următoare: `PageInfo.PageNumber++` și `PageInfo.PagingCookie = result.PagingCookie`. Cu FetchXML: atributele `page`, `count`, `paging-cookie` pe `<fetch>`.
- **Ordonează mereu** după o coloană unică (de exemplu, id-ul primar), ca paginarea să fie stabilă.
- Agregările FetchXML au o limită separată (de ordinul a 50.000 de înregistrări procesate). Verifică limita curentă.
- `TotalRecordCount` (cu `ReturnTotalRecordCount = true`) e limitat și el la 5.000 și e costisitor.

```
Page 1 (500) ─► MoreRecords=true, PagingCookie="<cookie page='1'...>"
Page 2 (500) ─► MoreRecords=true, PagingCookie=...
...
Page N (≤500) ─► MoreRecords=false  → stop
```

### 1.7 Operații în lot

| Mesaj | Ce face | Tranzacție | Limită (verifică) |
|---|---|---|---|
| `ExecuteMultipleRequest` | trimite până la **1.000** de cereri într-un apel HTTP; `ContinueOnError`, `ReturnResponses` | **Nu**: fiecare cerere e independentă | 1.000 cereri/lot; număr limitat de ExecuteMultiple concurente |
| `ExecuteTransactionRequest` | până la 1.000 de cereri, **toate sau nimic** | **Da** | 1.000 |
| `CreateMultipleRequest`, `UpdateMultipleRequest`, `UpsertMultipleRequest` | operație nativă pe un set de înregistrări din **aceeași tabelă**; cel mai bun throughput | per apel | dimensiune lot recomandată de ordinul sutelor; testează |
| `DeleteMultipleRequest` | ștergere în lot | — | inițial doar pentru **elastic tables**; verifică suportul pentru tabele standard |

- Bulk operations (`CreateMultiple` etc.) funcționează pe **tabele standard și elastic**. Pe elastic tables sunt modul recomandat de încărcare.
- Pluginurile înregistrate pe `Create`/`Update` rulează și pentru `CreateMultiple`/`UpdateMultiple`: pipeline-urile mesajelor sunt unificate pentru tabelele standard. Pentru performanță maximă, Microsoft recomandă să înregistrezi pluginurile direct pe `CreateMultiple`/`UpdateMultiple` și să iterezi `Targets`. Verifică detaliile în documentația *bulk operations*.
- **Nu folosi `ExecuteMultiple` în pluginuri.** Detalii în Ziua 10.

### 1.8 Organization Service (SDK) vs Web API

| Criteriu | SDK (`ServiceClient`) | Web API (REST/OData) |
|---|---|---|
| Platforme | .NET (Framework 4.6.2+, .NET 6+) | orice limbaj care face HTTP |
| Tipuri | `Entity`, `EntityReference`, `Money`, `OptionSetValue`, early-bound | JSON; adnotări OData; `@odata.bind` pentru lookups |
| Autentificare | gestionată de ServiceClient (MSAL intern) | o gestionezi tu (MSAL, `Authorization: Bearer`) |
| Query | QueryExpression, FetchXML, LINQ, QueryByAttribute | `$select`, `$filter`, `$expand`, `$orderby`, `$top`, FetchXML |
| Paginare | `PagingCookie` / `MoreRecords` | `Prefer: odata.maxpagesize` + `@odata.nextLink` |
| Batch | `ExecuteMultiple`, `ExecuteTransaction` | `$batch` (changesets = tranzacție) |
| Bulk | `CreateMultipleRequest`... | acțiunile `CreateMultiple`... |
| Retry 429 | implicit în ServiceClient (configurabil) | manual (header `Retry-After`) |
| Pluginuri | nu se folosește ServiceClient; în plugin ai `IOrganizationService` | — |
| Performanță | similară; ambele trec prin același pipeline | similară |
| Client-side JS / PCF / Power Automate | nu | da (`Xrm.WebApi`, conectorul Dataverse) |

> Pe examen: în .NET (servicii, Azure Functions, console) alege SDK-ul. Pentru alt limbaj, pentru JS în browser sau pentru integrare fără dependențe .NET, alege Web API. Ambele au **aceleași limite** și aceeași securitate.

### 1.9 Service protection limits și retry

Limitele se evaluează **per utilizator** (inclusiv application user), **per server web**, pe o fereastră glisantă de **5 minute**:

| Limită | Valoare (verifică în documentație) | Cod eroare |
|---|---|---|
| Număr de cereri | **6.000** în 5 minute | `-2147015902` (`0x80072322`) |
| Timp de execuție combinat | **20 de minute** (1.200 s) în 5 minute | `-2147015903` (`0x80072321`) |
| Cereri concurente | **52** | `-2147015898` (`0x80072326`) |

- Web API întoarce **HTTP 429 Too Many Requests** cu header-ul **`Retry-After`**. SDK-ul aruncă `FaultException<OrganizationServiceFault>`, iar în `Detail.ErrorDetails["Retry-After"]` găsești un `TimeSpan`.
- `ServiceClient` face **retry automat** la aceste erori: proprietățile `MaxRetryCount` și `RetryPauseTime`. Verifică valorile implicite în versiunea ta.
- Strategie: respectă `Retry-After` și nu face retry imediat. Reduce paralelismul. Folosește bulk operations. Pentru throughput mare, mai mulți application users.
- Pe lângă acestea există limite de **API requests per 24h** (licențiere / Power Platform requests). Sunt alt subiect: țin de capacitate, nu de protecția serviciului.

---

## 2. Setări și instalări

### 2.1 Proiectul console

```powershell
cd C:\roweb\DynamicGit\Learn
dotnet new console -n RecruitmentCrm.SdkConsole -f net10.0 -o src\clients\RecruitmentCrm.SdkConsole
cd src\clients\RecruitmentCrm.SdkConsole
dotnet add package Microsoft.PowerPlatform.Dataverse.Client
dotnet add package Microsoft.Extensions.Configuration
dotnet add package Microsoft.Extensions.Configuration.UserSecrets
dotnet add package Microsoft.Extensions.Configuration.EnvironmentVariables
dotnet user-secrets init
```

| Pachet | De ce |
|---|---|
| `Microsoft.PowerPlatform.Dataverse.Client` | `ServiceClient`, conține și tipurile `Microsoft.Xrm.Sdk` (`Entity`, `QueryExpression`...) și mesajele din `Microsoft.Crm.Sdk.Messages` |
| `Microsoft.Extensions.Configuration.*` | citești connection string-ul din **user secrets** (dev) sau din variabile de mediu (CI), **niciodată din cod** |

> Fără `-f net10.0`, `dotnet new` folosește framework-ul implicit al SDK-ului instalat. Verifică `<TargetFramework>net10.0</TargetFramework>` în `.csproj`.

### 2.2 Connection string în user secrets

Varianta app-only (refolosești app registration-ul din Ziua 5):

```powershell
dotnet user-secrets set "Dataverse:ConnectionString" "AuthType=ClientSecret;Url=https://<org>.crm4.dynamics.com;ClientId=<appId>;ClientSecret=<secret>"
```

Sau varianta interactivă (utilizatorul tău):

```powershell
dotnet user-secrets set "Dataverse:ConnectionString" "AuthType=OAuth;Url=https://<org>.crm4.dynamics.com;Username=<upn>;AppId=51f81489-12ee-4a9e-aaae-a2591f45987d;RedirectUri=app://58145B91-0C36-4500-8554-080854F2AC97;LoginPrompt=Auto"
```

**De ce user secrets:** fișierul stă în `%APPDATA%\Microsoft\UserSecrets\<id>\secrets.json`, în afara repository-ului. Nu poți comite accidental secretul.

**Verificare:** `dotnet user-secrets list` arată cheia.

### 2.3 Setări în environment

| Setare | De ce | Verificare |
|---|---|---|
| Application User (din Ziua 5) are rol cu privilegii Read/Write/Create pe `rcm_candidate`, `rcm_application` | app-only respectă securitatea Dataverse ca orice utilizator | `whoami` (pasul 3) întoarce UserId-ul aplicației; query-ul nu dă *Principal user is missing privilege* |
| Alternate key `rcm_email` activ (status *Active*) | retrieve/upsert pe cheie alternativă | *Table → Keys*: status Active (nu *Pending* / *Failed*) |

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Conexiunea (15 min)

```csharp
// src/clients/RecruitmentCrm.SdkConsole/DataverseConnection.cs
using Microsoft.Extensions.Configuration;
using Microsoft.PowerPlatform.Dataverse.Client;

namespace RecruitmentCrm.SdkConsole;

public static class DataverseConnection
{
    public static ServiceClient Create()
    {
        var config = new ConfigurationBuilder()
            .AddUserSecrets(typeof(DataverseConnection).Assembly)
            .AddEnvironmentVariables(prefix: "RCM_")   // RCM_Dataverse__ConnectionString în CI
            .Build();

        string? cs = config["Dataverse:ConnectionString"];
        if (string.IsNullOrWhiteSpace(cs))
            throw new InvalidOperationException("Lipsește Dataverse:ConnectionString (user-secrets sau RCM_Dataverse__ConnectionString).");

        var client = new ServiceClient(cs);
        if (!client.IsReady)
            throw new InvalidOperationException($"Conectare eșuată: {client.LastError}", client.LastException);

        // retry la service protection limits (valori explicite pentru laborator)
        client.MaxRetryCount = 5;
        client.RetryPauseTime = TimeSpan.FromSeconds(5);
        return client;
    }
}
```

### Pasul 2 — Constante și model late-bound (5 min)

```csharp
// src/clients/RecruitmentCrm.SdkConsole/Candidates.cs
namespace RecruitmentCrm.SdkConsole;

public static class Candidate
{
    public const string EntityName = "rcm_candidate";
    public const string Id = "rcm_candidateid";
    public const string Name = "rcm_name";
    public const string Email = "rcm_email";
    public const string Phone = "rcm_phone";
    public const string Score = "rcm_score";
    public const string Status = "rcm_status";
    public const string ExternalId = "rcm_externalid";

    public static class StatusValues
    {
        public const int New = 105000000;
        public const int Screening = 105000001;
        public const int Interview = 105000002;
        public const int Approved = 105000003;
        public const int Rejected = 105000004;
    }
}
```

### Pasul 3 — `CandidateService`: query-uri, paginare, update, bulk (60 min)

```csharp
// src/clients/RecruitmentCrm.SdkConsole/CandidateService.cs
using System.Xml.Linq;
using Microsoft.Crm.Sdk.Messages;
using Microsoft.PowerPlatform.Dataverse.Client;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Client;
using Microsoft.Xrm.Sdk.Messages;
using Microsoft.Xrm.Sdk.Query;

namespace RecruitmentCrm.SdkConsole;

public sealed class CandidateService(ServiceClient svc)
{
    // ---------- 0. Cine sunt? ----------
    public async Task<Guid> WhoAmIAsync()
    {
        var resp = (WhoAmIResponse)await svc.ExecuteAsync(new WhoAmIRequest());
        Console.WriteLine($"UserId={resp.UserId} BU={resp.BusinessUnitId} Org={svc.ConnectedOrgFriendlyName}");
        return resp.UserId;
    }

    // ---------- 1. Seed: CreateMultiple ----------
    public async Task SeedAsync(int count)
    {
        const int batchSize = 200;
        for (int offset = 0; offset < count; offset += batchSize)
        {
            var targets = new EntityCollection { EntityName = Candidate.EntityName };
            for (int i = offset; i < Math.Min(offset + batchSize, count); i++)
            {
                targets.Entities.Add(new Entity(Candidate.EntityName)
                {
                    [Candidate.Name] = $"Test Candidat {i:0000}",
                    [Candidate.Email] = $"test.{i:0000}.{Guid.NewGuid():N}@example.com",
                    [Candidate.Score] = Random.Shared.Next(0, 101),
                    [Candidate.Status] = new OptionSetValue(Candidate.StatusValues.Screening)
                });
            }
            var resp = (CreateMultipleResponse)await svc.ExecuteAsync(new CreateMultipleRequest { Targets = targets });
            Console.WriteLine($"CreateMultiple: {resp.Ids.Length} create (offset {offset}).");
        }
    }

    // ---------- 2. QueryExpression + paginare ----------
    public async Task<List<Entity>> GetScreeningCandidatesAsync(int minScore, int pageSize = 500)
    {
        var query = new QueryExpression(Candidate.EntityName)
        {
            ColumnSet = new ColumnSet(Candidate.Name, Candidate.Email, Candidate.Score, Candidate.Status),
            Criteria =
            {
                Conditions =
                {
                    new ConditionExpression(Candidate.Status, ConditionOperator.Equal, Candidate.StatusValues.Screening),
                    new ConditionExpression(Candidate.Score, ConditionOperator.GreaterEqual, minScore),
                    new ConditionExpression("statecode", ConditionOperator.Equal, 0)
                }
            },
            PageInfo = new PagingInfo { Count = pageSize, PageNumber = 1 }
        };
        query.AddOrder(Candidate.Score, OrderType.Descending);
        query.AddOrder(Candidate.Id, OrderType.Ascending); // ordine stabilă

        var all = new List<Entity>();
        while (true)
        {
            EntityCollection page = await svc.RetrieveMultipleAsync(query);
            all.AddRange(page.Entities);
            Console.WriteLine($"Pagina {query.PageInfo.PageNumber}: {page.Entities.Count} (MoreRecords={page.MoreRecords})");
            if (!page.MoreRecords) break;
            query.PageInfo.PageNumber++;
            query.PageInfo.PagingCookie = page.PagingCookie;
        }
        return all;
    }

    // ---------- 3. QueryExpression cu LinkEntity (join) ----------
    public async Task PrintApplicationsWithJobAsync()
    {
        var q = new QueryExpression("rcm_application") { ColumnSet = new ColumnSet("rcm_stage", "rcm_approvalstatus"), TopCount = 20 };
        var cand = q.AddLink(Candidate.EntityName, "rcm_candidateid", Candidate.Id, JoinOperator.Inner);
        cand.EntityAlias = "c";
        cand.Columns = new ColumnSet(Candidate.Name);
        var job = q.AddLink("rcm_jobopening", "rcm_jobopeningid", "rcm_jobopeningid", JoinOperator.LeftOuter);
        job.EntityAlias = "j";
        job.Columns = new ColumnSet("rcm_title");

        foreach (var e in (await svc.RetrieveMultipleAsync(q)).Entities)
        {
            string? c = (string?)e.GetAttributeValue<AliasedValue>("c.rcm_name")?.Value;
            string? j = (string?)e.GetAttributeValue<AliasedValue>("j.rcm_title")?.Value;
            Console.WriteLine($"{c} → {j} | {(e.FormattedValues.TryGetValue("rcm_approvalstatus", out var fv) ? fv : "-")}");
        }
    }

    // ---------- 4. QueryByAttribute și alternate key ----------
    public async Task<Entity?> FindByEmailAsync(string email)
    {
        var qba = new QueryByAttribute(Candidate.EntityName) { ColumnSet = new ColumnSet(Candidate.Name, Candidate.Score) };
        qba.AddAttributeValue(Candidate.Email, email);
        return (await svc.RetrieveMultipleAsync(qba)).Entities.FirstOrDefault();
    }

    public async Task<Entity> RetrieveByAlternateKeyAsync(string email)
    {
        var request = new RetrieveRequest
        {
            Target = new EntityReference(Candidate.EntityName, Candidate.Email, email),
            ColumnSet = new ColumnSet(Candidate.Name, Candidate.Score)
        };
        return ((RetrieveResponse)await svc.ExecuteAsync(request)).Entity;
    }

    // ---------- 5. FetchXML: agregare + paginare ----------
    public async Task PrintCountByStatusAsync()
    {
        const string fetch = """
            <fetch aggregate="true">
              <entity name="rcm_candidate">
                <attribute name="rcm_candidateid" alias="total" aggregate="count" />
                <attribute name="rcm_status" alias="status" groupby="true" />
              </entity>
            </fetch>
            """;
        var result = await svc.RetrieveMultipleAsync(new FetchExpression(fetch));
        foreach (var e in result.Entities)
        {
            var status = (OptionSetValue?)e.GetAttributeValue<AliasedValue>("status")?.Value;
            var total = (int)e.GetAttributeValue<AliasedValue>("total").Value;
            string label = e.FormattedValues.TryGetValue("status", out var f) ? f : status?.Value.ToString() ?? "(gol)";
            Console.WriteLine($"Status {label}: {total}");
        }
    }

    public async Task<int> CountWithFetchPagingAsync(int pageSize = 500)
    {
        const string template = """
            <fetch>
              <entity name="rcm_candidate">
                <attribute name="rcm_name" />
                <order attribute="rcm_candidateid" />
                <filter><condition attribute="statecode" operator="eq" value="0" /></filter>
              </entity>
            </fetch>
            """;
        int page = 1, total = 0;
        string? cookie = null;
        while (true)
        {
            var doc = XDocument.Parse(template);
            var fetchEl = doc.Root!;
            fetchEl.SetAttributeValue("page", page);
            fetchEl.SetAttributeValue("count", pageSize);
            if (cookie != null) fetchEl.SetAttributeValue("paging-cookie", cookie); // XDocument face escape automat

            var result = await svc.RetrieveMultipleAsync(new FetchExpression(doc.ToString()));
            total += result.Entities.Count;
            if (!result.MoreRecords) break;
            page++;
            cookie = result.PagingCookie;
        }
        return total;
    }

    // ---------- 6. LINQ (late-bound) ----------
    public void PrintTopCandidatesLinq()
    {
        using var ctx = new OrganizationServiceContext(svc);
        var top = (from c in ctx.CreateQuery(Candidate.EntityName)
                   where c.GetAttributeValue<int?>(Candidate.Score) >= 90
                   orderby c.GetAttributeValue<int?>(Candidate.Score) descending
                   select new { Name = c.GetAttributeValue<string>(Candidate.Name), Score = c.GetAttributeValue<int?>(Candidate.Score) })
                  .Take(10)
                  .ToList();
        top.ForEach(t => Console.WriteLine($"LINQ: {t.Name} ({t.Score})"));
    }

    // ---------- 7. Update individual ----------
    public async Task MoveToInterviewAsync(Guid candidateId)
    {
        var update = new Entity(Candidate.EntityName, candidateId)
        {
            [Candidate.Status] = new OptionSetValue(Candidate.StatusValues.Interview) // trimite DOAR coloanele modificate
        };
        await svc.UpdateAsync(update);
    }

    // ---------- 8. ExecuteMultiple (fără tranzacție) ----------
    public async Task BulkUpdateWithExecuteMultipleAsync(IEnumerable<Entity> candidates)
    {
        var request = new ExecuteMultipleRequest
        {
            Settings = new ExecuteMultipleSettings { ContinueOnError = true, ReturnResponses = false },
            Requests = new OrganizationRequestCollection()
        };
        foreach (var c in candidates.Take(1000)) // max 1000 cereri / lot
        {
            request.Requests.Add(new UpdateRequest
            {
                Target = new Entity(Candidate.EntityName, c.Id) { [Candidate.Score] = Math.Min(100, c.GetAttributeValue<int>(Candidate.Score) + 1) }
            });
        }
        var resp = (ExecuteMultipleResponse)await svc.ExecuteAsync(request);
        // cu ReturnResponses=false, Responses conține DOAR erorile
        foreach (var item in resp.Responses.Where(r => r.Fault != null))
            Console.WriteLine($"Cererea #{item.RequestIndex} a eșuat: {item.Fault.Message}");
        Console.WriteLine($"ExecuteMultiple terminat. IsFaulted={resp.IsFaulted}");
    }

    // ---------- 9. ExecuteTransaction (totul sau nimic) ----------
    public async Task CreateApplicationTransactionallyAsync(Guid candidateId, Guid jobOpeningId)
    {
        var tx = new ExecuteTransactionRequest
        {
            ReturnResponses = true,
            Requests = new OrganizationRequestCollection
            {
                new CreateRequest
                {
                    Target = new Entity("rcm_application")
                    {
                        ["rcm_candidateid"] = new EntityReference(Candidate.EntityName, candidateId),
                        ["rcm_jobopeningid"] = new EntityReference("rcm_jobopening", jobOpeningId)
                    }
                },
                new UpdateRequest
                {
                    Target = new Entity(Candidate.EntityName, candidateId) { [Candidate.Status] = new OptionSetValue(Candidate.StatusValues.Interview) }
                }
            }
        };
        var resp = (ExecuteTransactionResponse)await svc.ExecuteAsync(tx);
        Console.WriteLine($"Aplicație creată: {((CreateResponse)resp.Responses[0]).id}");
    }

    // ---------- 10. UpdateMultiple ----------
    public async Task RejectLowScoresAsync(IEnumerable<Entity> candidates)
    {
        var targets = new EntityCollection { EntityName = Candidate.EntityName };
        foreach (var c in candidates.Where(c => c.GetAttributeValue<int>(Candidate.Score) < 20).Take(500))
            targets.Entities.Add(new Entity(Candidate.EntityName, c.Id) { [Candidate.Status] = new OptionSetValue(Candidate.StatusValues.Rejected) });
        if (targets.Entities.Count == 0) return;
        await svc.ExecuteAsync(new UpdateMultipleRequest { Targets = targets });
        Console.WriteLine($"UpdateMultiple: {targets.Entities.Count} respinși.");
    }
}
```

> `CreateMultipleRequest`/`UpdateMultipleRequest` sunt în `Microsoft.Xrm.Sdk.Messages`, în versiunile recente ale SDK-ului. Dacă tipurile nu sunt găsite, actualizează `Microsoft.PowerPlatform.Dataverse.Client` la ultima versiune. `CreateMultiple` cere ca `EntityCollection.EntityName` să fie setat.

### Pasul 4 — `Program.cs` cu comenzi (15 min)

```csharp
// src/clients/RecruitmentCrm.SdkConsole/Program.cs
using System.ServiceModel;
using Microsoft.Xrm.Sdk;
using RecruitmentCrm.SdkConsole;

string command = args.Length > 0 ? args[0].ToLowerInvariant() : "help";

try
{
    using var svc = DataverseConnection.Create();
    var candidates = new CandidateService(svc);

    switch (command)
    {
        case "whoami": await candidates.WhoAmIAsync(); break;
        case "seed": await candidates.SeedAsync(args.Length > 1 ? int.Parse(args[1]) : 1200); break;
        case "query":
            var list = await candidates.GetScreeningCandidatesAsync(minScore: 0);
            Console.WriteLine($"Total Screening: {list.Count}");
            break;
        case "join": await candidates.PrintApplicationsWithJobAsync(); break;
        case "fetch":
            await candidates.PrintCountByStatusAsync();
            Console.WriteLine($"Total activi (FetchXML paging): {await candidates.CountWithFetchPagingAsync()}");
            break;
        case "linq": candidates.PrintTopCandidatesLinq(); break;
        case "find":
            var e = await candidates.RetrieveByAlternateKeyAsync(args[1]);
            Console.WriteLine($"{e.Id} {e.GetAttributeValue<string>(Candidate.Name)}");
            break;
        case "bulk":
            var screening = await candidates.GetScreeningCandidatesAsync(0);
            await candidates.BulkUpdateWithExecuteMultipleAsync(screening);
            await candidates.RejectLowScoresAsync(screening);
            break;
        default:
            Console.WriteLine("Comenzi: whoami | seed [n] | query | join | fetch | linq | find <email> | bulk");
            break;
    }
}
catch (FaultException<OrganizationServiceFault> ex)
{
    Console.Error.WriteLine($"Dataverse fault 0x{ex.Detail.ErrorCode:X8}: {ex.Detail.Message}");
    if (ex.Detail.ErrorDetails.TryGetValue("Retry-After", out var retry))
        Console.Error.WriteLine($"Service protection limit: reîncearcă după {retry}");
    Environment.ExitCode = 1;
}
```

### Pasul 5 — Rulare și observare (20 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\clients\RecruitmentCrm.SdkConsole
dotnet run -- whoami
dotnet run -- seed 1200      # 6 apeluri CreateMultiple a câte 200
dotnet run -- query          # trebuie să vezi minim 3 pagini a câte 500
dotnet run -- fetch
dotnet run -- linq
dotnet run -- find test.0001...@example.com   # copiază un email real din UI
dotnet run -- join
dotnet run -- bulk
```

Observă:

1. `whoami` cu ClientSecret întoarce **UserId-ul application user-ului**, nu al tău.
2. `query` afișează `MoreRecords=true` până la ultima pagină.
3. În app, *Created By* la candidații din seed = application user.
4. Dacă pluginurile din Ziua 6–7 ar fi pe `rcm_candidate`, ar rula și pentru `CreateMultiple`. Bulk ops nu ocolesc pipeline-ul.

### Pasul 6 — Early-bound cu `pac modelbuilder` (20 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\clients\RecruitmentCrm.SdkConsole
pac auth list            # profilul activ trebuie să fie RCM-DEV
pac modelbuilder build `
  --outdirectory .\Model `
  --namespace RecruitmentCrm.SdkConsole.Model `
  --entitynamesfilter "rcm_candidate;rcm_application;rcm_jobopening" `
  --serviceContextName RecruitmentContext
dotnet build
```

Generatorul creează câte un fișier per tabelă, choice-urile ca `enum` și clasa `RecruitmentContext : OrganizationServiceContext`. Numele claselor și proprietăților derivă din **schema names** (de ex. `rcm_Candidate`, `rcm_Score`). Deschide fișierele generate și adaptează snippet-ul:

```csharp
// Exemplu – adaptează numele la cele generate efectiv
using RecruitmentCrm.SdkConsole.Model;

using var ctx = new RecruitmentContext(svc);
var interviewing = ctx.rcm_CandidateSet
    .Where(c => c.rcm_Score >= 80)
    .Select(c => new { c.rcm_Name, c.rcm_Score })
    .ToList();

// conversie din late-bound
Entity raw = await svc.RetrieveAsync("rcm_candidate", someId, new Microsoft.Xrm.Sdk.Query.ColumnSet(true));
var typed = raw.ToEntity<rcm_Candidate>();
```

> Fișierele generate se comit în Git, dar **nu le modifica manual**. Regenerează-le după fiecare schimbare de schemă. În CI poți verifica că sunt la zi. Codul generat include atributul `ProxyTypesAssembly`, ca SDK-ul să materializeze direct tipurile early-bound.

### Pasul 7 — Comparație cu Web API (10 min)

Fă același query (candidați în Screening, scor ≥ 80, 500 per pagină) cu clientul din Ziua 5:

```http
GET /api/data/v9.2/rcm_candidates?$select=rcm_name,rcm_email,rcm_score&$filter=rcm_status eq 105000001 and rcm_score ge 80&$orderby=rcm_score desc
Prefer: odata.maxpagesize=500, odata.include-annotations="OData.Community.Display.V1.FormattedValue"
```

Urmezi `@odata.nextLink` până nu mai apare. Completează în notițe un tabel cu: linii de cod, tratarea paginării, tratarea erorilor/429, tipuri.

### Pasul 8 — Commit (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn
git add src/clients/RecruitmentCrm.SdkConsole
git commit -m "Ziua 8: SdkConsole (.NET 10, ServiceClient) - QueryExpression, FetchXML, LINQ, paging, bulk"
```

Verifică înainte cu `git diff --cached` că nu ai comis niciun secret. User secrets nu sunt în repository.

---

## 4. Testare și verificare (60 min)

- [ ] `dotnet run -- whoami` funcționează cu ClientSecret **și** cu OAuth (schimbi secretul și rulezi din nou).
- [ ] `seed 1200` creează 1.200 de candidați prin `CreateMultiple`.
- [ ] `query` parcurge cel puțin 3 pagini. Ultima are `MoreRecords=false`.
- [ ] Paginarea FetchXML dă același total ca un view filtrat identic din UI.
- [ ] Agregarea FetchXML afișează numărul de candidați per status.
- [ ] Retrieve prin alternate key funcționează.
- [ ] `ExecuteMultiple` cu `ContinueOnError=true` raportează erorile individuale. Testează cu un Id inexistent introdus intenționat.
- [ ] `ExecuteTransaction`: dacă a doua cerere eșuează (de ex. Id de candidat greșit), nu se creează nici aplicația.
- [ ] Early-bound compilează și rulează un query LINQ.
- [ ] Poți explica tabelul SDK vs Web API și cele trei service protection limits.
- [ ] Niciun secret în Git.
- [ ] [Testul zilei](../teste/ziua-08-test.md) ≥ 80%.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| `IsReady=false`, *AADSTS700016 application not found* | ClientId greșit / alt tenant | verifică app registration-ul |
| Conectare reușită, dar *The user is not a member of the organization* | lipsește Application User în environment | PPAC → Application users → New app user + rol |
| *Principal user is missing prvReadrcm_candidate privilege* | rolul aplicației nu are privilegii | adaugă privilegiile în rol |
| Ai primit exact 5.000 de rânduri și credeai că ai tot | nu ai tratat `MoreRecords` | buclă de paginare |
| Paginare cu duplicate/rânduri lipsă | lipsește o ordonare stabilă / unică | `AddOrder` pe id |
| `InvalidCastException` la `(int)aliased.Value` | agregarea întoarce alt tip / valoare null | verifică tipul (`AliasedValue.Value`) și null |
| FetchXML: *Invalid XML* la paging cookie | cookie-ul nu a fost escaped | folosește `XDocument.SetAttributeValue` sau `SecurityElement.Escape` |
| *Number of requests exceeded the limit of 6000 over time window of 300 seconds* | paralelism excesiv | respectă `Retry-After`, reduce paralelismul, folosește bulk |
| `CreateMultiple`: *EntityName must be set* | `EntityCollection.EntityName` lipsă | setează-l |
| `ExecuteMultiple` în paralel: *the server is busy* / limită de concurență | prea multe ExecuteMultiple simultane | limitează concurența, preferă `CreateMultiple` |
| LINQ: *Invalid 'where' condition* | operator netradus (de ex. metodă C# custom în `where`) | simplifică expresia sau folosește QueryExpression |
| Early-bound: `ToEntity<T>` aruncă excepție | logical name diferit / generare veche | regenerează cu `pac modelbuilder build` |

---

## 6. Extensii opționale

1. Implementează **UpsertMultiple** pe `rcm_externalid` (alternate key). Rulează de două ori și verifică că nu apar duplicate (pregătire pentru Ziua 20).
2. Rulează `seed` cu 4 task-uri paralele, fiecare cu `svc.Clone()`, și măsoară timpul. Ridică paralelismul până apar erori 429 și observă retry-ul automat.
3. Folosește `RetrieveMultiple` cu `QueryExpression` care are `NoLock = true`. Ce înseamnă și când e acceptabil?
4. Construiește un `ServiceClient` cu `DefaultAzureCredential` (`Azure.Identity`) și autentificare `az login`, fără connection string (pregătire pentru Managed Identity, Ziua 18).

---

## 7. Sumar — ce trebuie reținut

- `ServiceClient` (`Microsoft.PowerPlatform.Dataverse.Client`) este clientul SDK modern pentru .NET 6+/10. `CrmServiceClient` este vechi, doar .NET Framework. În pluginuri folosești `IOrganizationService` din factory.
- `IOrganizationService`: Create, Retrieve, RetrieveMultiple, Update, Delete, Associate, Disassociate + **Execute** (orice mesaj, inclusiv Custom API).
- Connection strings: `AuthType=OAuth` (interactiv), `ClientSecret` și `Certificate` (app-only; cer **Application User** cu rol).
- **Late-bound** = flexibil, generic. **Early-bound** = siguranță la compilare. Se generează cu `pac modelbuilder build` și se regenerează după schimbări de schemă.
- QueryExpression = dinamic/joins; QueryByAttribute = doar egalitate; **FetchXML = agregări** și portabil în Web API; LINQ = se traduce în QueryExpression.
- Paginare: max **5.000**/pagină; `MoreRecords` + `PagingCookie` + `PageNumber++`; ordine stabilă.
- `ExecuteMultiple` = max 1.000 cereri, **fără tranzacție** (`ContinueOnError`); `ExecuteTransaction` = max 1.000, **totul sau nimic**.
- `CreateMultiple`/`UpdateMultiple`/`UpsertMultiple` = cel mai bun throughput, o singură tabelă per apel, tabele standard și elastic. Pluginurile rulează în continuare.
- Service protection (per user, per server, 5 min): **6.000 cereri**, **20 min execuție**, **52 concurente**. Web API dă 429 + `Retry-After`. SDK: `FaultException` cu `ErrorDetails["Retry-After"]`.
- `ServiceClient` face retry automat (`MaxRetryCount`, `RetryPauseTime`). Reutilizează instanța; `Clone()` pentru paralelism.
- SDK și Web API trec prin **același pipeline și aceeași securitate**. Alegerea ține de platformă și limbaj, nu de funcționalitate.
- Secretele stau în user secrets / Key Vault / variabile de mediu. Niciodată în cod sau în Git.
