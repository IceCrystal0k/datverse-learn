# Ziua 27 — Plugins, SDK și integrare (refacere de la zero + throttling)

> Săptămâna 6 · ~5,5 h · Resurse: Dataverse Developer Documentation (*Write a plug-in*, *Create and use custom APIs*, *Service protection API limits*, *Use ExecuteMultiple*, *Send parallel requests*), AB-400 skills measured (traseul 1 și 4) · Test: [ziua-27-test.md](../teste/ziua-27-test.md)

---

## Obiectivele zilei

1. Refaci **de la zero**, fără să deschizi codul din zilele 6–10, un plugin de validare și Custom API-ul `rcm_ApproveApplication`, în `src/rebuild/`.
2. Explici și recunoști cele **trei service protection API limits**, codurile lor de eroare și cum apar în Web API (HTTP 429 + `Retry-After`) și în SDK (`FaultException<OrganizationServiceFault>`).
3. Implementezi **retry cu exponential backoff care respectă `Retry-After`**: un `DelegatingHandler` pentru `HttpClient` și configurarea retry-ului built-in din `ServiceClient` (`MaxRetryCount`, `RetryPauseTime`).
4. Alegi strategia corectă pentru volum mare: batch (`ExecuteMultiple`, `CreateMultiple`/`UpdateMultiple`/`UpsertMultiple`, `$batch`), paralelism (`RecommendedDegreesOfParallelism`), affinity cookie.

## Prerechizite

- Ziua 6–10 parcurse (pipeline, images, SDK, Custom API, debugging).
- Visual Studio sau VS Code cu SDK-urile din matricea de versiuni (README §2.4): `net462` pentru plugin, `.NET 10` pentru console.
- `pac` actualizat; `pac tool prt` funcțional.
- Un application user (service principal) în `RCM-DEV` din Ziua 17, sau login interactiv.

## Agenda

| Interval | Durată | Activitate |
|---|---|---|
| 0:00–1:30 | 90 min | Recapitulare: pipeline, context, Custom API, SDK vs Web API, service protection limits |
| 1:30–1:45 | 15 min | Verificări environment |
| 1:45–2:45 | 60 min | Laborator A: plugin de la zero (cronometrat) |
| 2:45–3:30 | 45 min | Laborator B: Custom API de la zero (cronometrat) |
| 3:30–4:15 | 45 min | Laborator C: simulare throttling + retry |
| 4:15–5:00 | 45 min | Test zilnic + analiză |
| 5:00–5:30 | 30 min | Comparare cu cheat sheet, notițe, commit |

---

## 1. Teorie / recapitulare (90 min)

### 1.1 Ce recitești

| # | Subiect | Focus |
|---|---|---|
| 1 | Event execution pipeline | stages 10/20/30/40, sync/async, tranzacție, `Depth`, filtering attributes |
| 2 | `IPluginExecutionContext` | `InputParameters["Target"]`, `PreEntityImages`, `PostEntityImages`, `SharedVariables`, `InitiatingUserId` vs `UserId`, `ParentContext` |
| 3 | Custom API | tabelele `customapi`, `customapirequestparameter`, `customapiresponseproperty`; binding; `Is Function`; `Is Private`; *Allowed Custom Processing Step Type*; *Execute Privilege Name* |
| 4 | Service protection API limits | cele 3 limite, coduri, `Retry-After` |
| 5 | Batch & paralelism | `ExecuteMultiple`, `*Multiple` messages, `$batch`, `x-ms-dop-hint` |

### 1.2 Fișa pipeline (de memorat)

| Stage | Nume | Tranzacție | Sync/Async | Tipic pentru |
|---|---|---|---|---|
| 10 | PreValidation | În afara tranzacției principale (dacă operația nu e declanșată din altă operație aflată deja în tranzacție) | Sync | Validări ieftine, verificări de securitate custom |
| 20 | PreOperation | Da | Sync | Modifici `Target` înainte de scriere |
| 30 | MainOperation | Da | — | Doar pentru Custom API / virtual tables (data providers); nu înregistrezi step-uri aici pentru mesajele standard |
| 40 | PostOperation | Da (sync) / Nu (async) | Sync sau Async | Operații legate care au nevoie de ID; integrare post-commit (async) |

| Element de context | Reține |
|---|---|
| `Depth` | Crește la fiecare apel în lanț; limita implicită 8 → eroare de buclă infinită. Folosește-l ca plasă de siguranță, nu ca design. |
| Images | Pre-image disponibil pe Update/Delete; Post-image pe Create/Update doar în PostOperation. Înregistrezi doar coloanele necesare. |
| Filtering attributes | Step-ul de Update rulează doar dacă una din coloane e în request. Reduce execuțiile inutile. |
| `SharedVariables` | Transmit date între pluginurile din același pipeline (inclusiv Pre → Post). |
| Sandbox | Izolare parțială, **timeout 2 minute**, doar HTTPS outbound, fără acces la registry/fișiere locale, `net462`. |
| Excepții | `InvalidPluginExecutionException` → mesaj afișat utilizatorului + rollback (sync). Altele → mesaj generic. |
| Tracing | `ITracingService.Trace()` → Plugin Trace Log (dacă e activat: Off / Exception / All). |

### 1.3 Fișa Custom API

| Proprietate | Valori / efect |
|---|---|
| Unique name | Cu prefixul publisherului: `rcm_ApproveApplication` |
| Binding type | Global (unbound), Entity, EntityCollection |
| Is Function | `true` → GET în Web API, fără efecte secundare, trebuie să aibă cel puțin un response property; `false` → Action (POST) |
| Is Private | Ascunde API-ul din metadata ($metadata / CSDL), dar rămâne apelabil |
| Allowed Custom Processing Step Type | None / Async Only / Sync and Async — dacă alți developeri pot înregistra step-uri pe mesajul tău |
| Execute Privilege Name | Privilegiu necesar pentru apel (ex. un privilegiu custom/existent) |
| Plugin Type | Clasa care implementează logica (rulează în stage 30 Main Operation) |
| Request parameters | Tip (Boolean, DateTime, Decimal, Entity, EntityCollection, EntityReference, Float, Integer, Money, Picklist, String, StringArray, Guid), Is Optional |
| Response properties | Aceleași tipuri (fără Is Optional) |

Apel Web API (unbound action):

```http
POST [org]/api/data/v9.2/rcm_ApproveApplication
Content-Type: application/json

{ "ApplicationId": "00000000-0000-0000-0000-000000000001" }
```

Apel bound (dacă API-ul e bound la `rcm_application`): `POST [org]/api/data/v9.2/rcm_applications(<id>)/Microsoft.Dynamics.CRM.rcm_ApproveApplication`.

### 1.4 Service protection API limits

Evaluate **per utilizator** (inclusiv application user) **per web server**, pe o **fereastră glisantă de 5 minute (300 s)**. Valorile de mai jos sunt cele documentate la data redactării — **verifică în documentația *Service protection API limits***.

| Limită | Valoare (fereastră 300 s) | Cod eroare (int) | Hex | Mesaj tipic |
|---|---|---|---|---|
| Număr de requesturi | **6.000** | `-2147015902` | `0x80072322` | *Number of requests exceeded the limit of 6000 over time window of 300 seconds.* |
| Timp de execuție combinat | **20 de minute (1.200.000 ms)** | `-2147015903` | `0x80072321` | *Combined execution time of incoming requests exceeded limit of 1,200,000 milliseconds over time window of 300 seconds…* |
| Requesturi concurente | **52** | `-2147015898` | `0x80072326` | *Number of concurrent requests exceeded the limit of 52.* |

| Canal | Cum arată eroarea | Unde e durata de așteptare |
|---|---|---|
| Web API | **HTTP 429 Too Many Requests** | Header **`Retry-After`** (secunde) |
| SDK (`IOrganizationService`, .NET Framework/`CrmServiceClient`) | `FaultException<OrganizationServiceFault>` cu `ErrorCode` de mai sus | `fault.ErrorDetails["Retry-After"]` (`TimeSpan`) |
| `ServiceClient` (.NET) | Gestionat automat (retry intern) până la `MaxRetryCount` | Respectă `Retry-After` automat |

Diferențe importante:

- **Service protection limits** (5 min, per user/server, protejează platforma) ≠ **Power Platform request limits** (alocare pe 24 h per licență, entitlement). Examenul le poate pune în aceeași întrebare ca distractor.
- Requesturile făcute **din pluginuri** nu sunt contorizate separat ca requesturi externe, dar timpul lor de execuție se adaugă la timpul requestului care le-a declanșat (verifică formularea în doc).
- Limitele se aplică și la aplicațiile interactive (rar atinse), dar sunt tipice pentru **integrări bulk**.

### 1.5 Strategie la volum mare

| Tehnică | Reține |
|---|---|
| **`CreateMultiple` / `UpdateMultiple` / `UpsertMultiple`** | Cele mai performante mesaje bulk pentru o singură tabelă; pluginurile pot fi scrise pe aceste mesaje. Preferă-le pentru tabele care le suportă. |
| **`ExecuteMultipleRequest`** | Max **1000** requesturi per batch; `ContinueOnError`, `ReturnResponses`. Nu e tranzacțional (pentru atomicitate: `ExecuteTransactionRequest`). |
| **Web API `$batch`** | Max 1000 requesturi; changesets = tranzacționale. |
| **Batch ≠ ocolirea limitelor** | Batch-urile reduc overhead-ul de rețea, dar operațiile interne se contorizează la limite; batch-urile mari durează mult și pot depăși timpul de execuție. Documentația recomandă batch-uri mai mici **+ paralelism**. |
| **Paralelism** | Folosește `ServiceClient.RecommendedDegreesOfParallelism` (din headerul `x-ms-dop-hint`); nu depăși limita de concurență. |
| **Affinity cookie** | Pentru throughput mare, dezactivează-l (`EnableAffinityCookie = false`) ca requesturile să fie distribuite pe mai multe web servere. |
| **Retry** | Respectă **întotdeauna** `Retry-After`; nu reîncerca imediat; exponential backoff + jitter doar pentru erori tranzitorii fără `Retry-After` (503, 502, timeouts). |
| **Ramp-up** | Pornește cu paralelism mic și crește; serverul ajustează limita la cerere. |

---

## 2. Setări și instalări

Nu sunt instalări noi. Verifică:

- [ ] `dotnet --list-sdks` include .NET 10; Visual Studio are *.NET Framework 4.6.2 targeting pack*.
- [ ] `pac auth list` → profil activ pe `RCM-DEV`.
- [ ] `pac tool prt` pornește și se conectează.
- [ ] Plugin Trace Log activat pe **All** (*Settings → Administration → System Settings → Customization → Enable logging to plug-in trace log*), doar pe DEV.
- [ ] Creezi structura (fără să copiezi cod vechi):

```
src/rebuild/
├── RecruitmentCrm.Rebuild.Plugins/       # net462
├── RecruitmentCrm.Rebuild.Plugins.Tests/ # opțional
└── RecruitmentCrm.Rebuild.Throttling/    # net10.0 console
```

- [ ] **Dezactivează** în PRT step-urile vechi ale pluginului de discount și plugin type-ul Custom API-ului original, ca să nu se suprapună (le reactivezi la final). Alternativ, folosește nume noi: mesaj custom `rcm_ApproveApplicationV2`.

---

## 3. Laborator pas cu pas (150 min)

> Regulă: **fără** să deschizi `src/plugins/`. Ai voie la documentația Microsoft Learn și la IntelliSense. Cronometrează fiecare parte și notează timpul în `exam-prep/simulari/ziua-27-timpi.md`.

### Laborator A — Plugin de validare de la zero (60 min, țintă ≤ 45 min)

#### Cerințe (doar ce, nu cum)

| ID | Cerință |
|---|---|
| A1 | Proiect class library `net462`, NuGet `Microsoft.CrmSdk.CoreAssemblies`, assembly semnat cu strong name (sau plugin package, dacă alegi `pac plugin init` fără signing — vezi `pac plugin init --help`). |
| A2 | Clasa `CommercialOfferDiscountPlugin` rulează pe `Create` și `Update` ale `rcm_commercialoffer`, **PreOperation**, sync. |
| A3 | Pe Update rulează doar când se modifică `rcm_discountpercent` sau `rcm_amount` (filtering attributes). |
| A4 | Pe Update, dacă una din valori lipsește din `Target`, o ia din **pre-image** `PreImage` (nu din `Retrieve`). |
| A5 | Discount > 30 → `InvalidPluginExecutionException` cu mesaj clar. |
| A6 | Discount > 15 **sau** amount > 100.000 → setează `rcm_approvalrequired = true` în `Target`, altfel `false`. |
| A7 | Trace la intrare (mesaj, stage, depth, user) și la decizie. |
| A8 | Protecție `Depth > 1` → ieșire fără efect (dacă alt plugin face Update în lanț). |
| A9 | Înregistrare cu PRT: assembly, step Create, step Update + image. |
| A10 | Test: 3 cazuri (discount 10 → false; 20 → true; 35 → eroare) din UI și unul din Web API. |

#### Checklist de implementare

- [ ] Proiect creat și compilat (`net462`, x64/AnyCPU).
- [ ] Clasa implementează `IPlugin`, constructor fără stare mutabilă (pluginurile sunt **stateless**; instanța poate fi reutilizată și rulată concurent).
- [ ] Servicii obținute din `IServiceProvider`: `IPluginExecutionContext`, `ITracingService`, `IOrganizationServiceFactory` (doar dacă e nevoie).
- [ ] `Target` verificat ca `Entity` și `LogicalName` corect.
- [ ] Image înregistrat cu alias **exact** `PreImage` și doar coloanele `rcm_discountpercent`, `rcm_amount`.
- [ ] Mesaj de eroare pentru utilizator în limba echipei.
- [ ] Toate cele 4 teste trec; Trace Log arată traseul.

### Laborator B — Custom API de la zero (45 min, țintă ≤ 35 min)

#### Cerințe

| ID | Cerință |
|---|---|
| B1 | Custom API `rcm_ApproveApplicationV2` (sau reutilizezi numele original după ce dezactivezi vechiul plugin type), **Global (unbound)**, **Is Function = false**, Allowed Custom Processing Step Type = *Sync and Async*. |
| B2 | Request parameter `ApplicationId` (Guid, obligatoriu); response property `ApprovalStatus` (String). |
| B3 | Plugin type `ApproveApplicationApi`: citește aplicația (`rcm_stage`, `rcm_approvalstatus`, `rcm_candidateid`). |
| B4 | Dacă aplicația nu există → `InvalidPluginExecutionException`; dacă e deja Approved → returnează `"AlreadyApproved"` fără modificări. |
| B5 | Altfel: setează `rcm_approvalstatus = Approved`, creează `rcm_approvalrequest` cu `rcm_decision` și `rcm_requestedby = InitiatingUserId`, setează candidatul pe Approved — **toate în aceeași tranzacție**. |
| B6 | Returnează `"Approved"` în `OutputParameters["ApprovalStatus"]`. |
| B7 | Custom API, parametrii și plugin type-ul sunt în soluția `RecruitmentCRM`. |
| B8 | Test din Postman/REST Client (Web API) și din consola SDK (`OrganizationRequest`). |
| B9 | Test negativ: un ID inexistent → eroare 400 cu mesajul tău; verifici că nu au rămas înregistrări parțiale. |

#### Checklist

- [ ] Assembly înregistrat; Custom API creat (PRT *Register → Register New Custom API* sau maker portal *New → More → Other → Custom API*).
- [ ] Unique name cu prefixul `rcm_`; parametrii au *Unique Name* identic cu ce citești în cod (`ApplicationId`).
- [ ] Plugin type asociat **pe Custom API** (fără step separat).
- [ ] `$metadata` conține acțiunea (dacă nu e Private).
- [ ] Apel Web API reușit; răspunsul conține `ApprovalStatus`.
- [ ] Apel SDK reușit.
- [ ] Rollback verificat la eroare forțată (aruncă temporar o excepție după `Create` și verifică că nu există `rcm_approvalrequest` nou).

### Cheat sheet — scheletul minim (compară DUPĂ ce termini)

<details>
<summary>Plugin de validare (A)</summary>

```csharp
using System;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.Rebuild.Plugins
{
    public sealed class CommercialOfferDiscountPlugin : IPlugin
    {
        public void Execute(IServiceProvider serviceProvider)
        {
            var context = (IPluginExecutionContext)serviceProvider.GetService(typeof(IPluginExecutionContext));
            var tracing = (ITracingService)serviceProvider.GetService(typeof(ITracingService));

            tracing.Trace("Msg={0} Stage={1} Depth={2} User={3}",
                context.MessageName, context.Stage, context.Depth, context.InitiatingUserId);

            if (context.Depth > 1) return;
            if (!(context.InputParameters.TryGetValue("Target", out var t) && t is Entity target)) return;
            if (target.LogicalName != "rcm_commercialoffer") return;

            Entity pre = null;
            context.PreEntityImages.TryGetValue("PreImage", out pre);

            decimal discount = Get<decimal?>(target, pre, "rcm_discountpercent") ?? 0m;
            decimal amount = Get<Money>(target, pre, "rcm_amount")?.Value ?? 0m;

            if (discount > 30m)
                throw new InvalidPluginExecutionException(
                    $"Discountul de {discount}% depășește maximul permis de 30%.");

            bool approval = discount > 15m || amount > 100000m;
            target["rcm_approvalrequired"] = approval;
            tracing.Trace("Discount={0} Amount={1} ApprovalRequired={2}", discount, amount, approval);
        }

        private static T Get<T>(Entity target, Entity pre, string attr)
        {
            if (target.Contains(attr)) return target.GetAttributeValue<T>(attr);
            return pre != null ? pre.GetAttributeValue<T>(attr) : default(T);
        }
    }
}
```

Atenție: dacă utilizatorul golește explicit o coloană, `target.Contains(attr)` e `true` și valoarea e `null` — comportament dorit (nu cazi pe pre-image).
</details>

<details>
<summary>Custom API plugin (B)</summary>

```csharp
using System;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Query;

namespace RecruitmentCrm.Rebuild.Plugins
{
    public sealed class ApproveApplicationApi : IPlugin
    {
        private const int Approved = 105000001; // verifică valoarea reală a choice-ului tău (prefix 10500)

        public void Execute(IServiceProvider serviceProvider)
        {
            var context = (IPluginExecutionContext)serviceProvider.GetService(typeof(IPluginExecutionContext));
            var tracing = (ITracingService)serviceProvider.GetService(typeof(ITracingService));
            var factory = (IOrganizationServiceFactory)serviceProvider.GetService(typeof(IOrganizationServiceFactory));
            var service = factory.CreateOrganizationService(context.UserId); // contextul apelantului, nu SYSTEM

            if (!(context.InputParameters["ApplicationId"] is Guid appId) || appId == Guid.Empty)
                throw new InvalidPluginExecutionException("ApplicationId este obligatoriu.");

            Entity app;
            try
            {
                app = service.Retrieve("rcm_application", appId,
                    new ColumnSet("rcm_approvalstatus", "rcm_candidateid"));
            }
            catch (Exception ex)
            {
                tracing.Trace(ex.ToString());
                throw new InvalidPluginExecutionException($"Aplicația {appId} nu există sau nu ai acces.");
            }

            if (app.GetAttributeValue<OptionSetValue>("rcm_approvalstatus")?.Value == Approved)
            {
                context.OutputParameters["ApprovalStatus"] = "AlreadyApproved";
                return;
            }

            service.Update(new Entity("rcm_application", appId)
            {
                ["rcm_approvalstatus"] = new OptionSetValue(Approved)
            });

            service.Create(new Entity("rcm_approvalrequest")
            {
                ["rcm_applicationid"] = new EntityReference("rcm_application", appId),
                ["rcm_requestedby"] = new EntityReference("systemuser", context.InitiatingUserId),
                ["rcm_decision"] = new OptionSetValue(Approved) // adaptează la tipul coloanei tale
            });

            var candidate = app.GetAttributeValue<EntityReference>("rcm_candidateid");
            if (candidate != null)
            {
                service.Update(new Entity("rcm_candidate", candidate.Id)
                {
                    ["rcm_status"] = new OptionSetValue(105000003) // Approved — verifică valoarea
                });
            }

            context.OutputParameters["ApprovalStatus"] = "Approved";
        }
    }
}
```

Apel SDK (console .NET 10):

```csharp
var req = new OrganizationRequest("rcm_ApproveApplicationV2") { ["ApplicationId"] = appId };
var resp = await serviceClient.ExecuteAsync(req);
Console.WriteLine(resp.Results["ApprovalStatus"]);
```
</details>

Compară: ce ai uitat? (tipic: alias-ul imaginii, filtering attributes, `Depth`, contextul de user pentru `CreateOrganizationService`, unique name-ul parametrilor, adăugarea în soluție).

### Laborator C — Throttling și retry (45 min)

#### C.1 Simulare deterministă (fără să stresezi environment-ul)

Nu trebuie să lovești limitele reale ca să testezi logica de retry. Folosește un `HttpMessageHandler` fals care întoarce 429 de două ori, apoi 200.

```csharp
// RecruitmentCrm.Rebuild.Throttling/FakeThrottlingHandler.cs
using System.Net;

public sealed class FakeThrottlingHandler : HttpMessageHandler
{
    private int _calls;
    public int Calls => _calls;

    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
    {
        var n = Interlocked.Increment(ref _calls);
        if (n <= 2)
        {
            var r = new HttpResponseMessage((HttpStatusCode)429);
            r.Headers.RetryAfter = new System.Net.Http.Headers.RetryConditionHeaderValue(TimeSpan.FromSeconds(2));
            r.Content = new StringContent("{\"error\":{\"code\":\"0x80072322\",\"message\":\"Number of requests exceeded the limit of 6000 over time window of 300 seconds.\"}}");
            return Task.FromResult(r);
        }
        return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent("{\"value\":[]}") });
    }
}
```

#### C.2 `DelegatingHandler` cu exponential backoff care respectă `Retry-After`

```csharp
// RecruitmentCrm.Rebuild.Throttling/DataverseRetryHandler.cs
using System.Net;

public sealed class DataverseRetryHandler : DelegatingHandler
{
    private readonly int _maxRetries;
    private readonly TimeSpan _baseDelay;
    private readonly TimeSpan _maxDelay;

    public DataverseRetryHandler(int maxRetries = 5, TimeSpan? baseDelay = null, TimeSpan? maxDelay = null)
    {
        _maxRetries = maxRetries;
        _baseDelay = baseDelay ?? TimeSpan.FromSeconds(1);
        _maxDelay = maxDelay ?? TimeSpan.FromMinutes(2);
    }

    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
    {
        // Bufferizează conținutul ca să poată fi retrimis (StringContent/ByteArrayContent sunt deja re-citibile).
        if (request.Content is not null) await request.Content.LoadIntoBufferAsync();

        for (var attempt = 0; ; attempt++)
        {
            var response = await base.SendAsync(request, ct);

            if (!IsRetryable(response.StatusCode) || attempt >= _maxRetries)
                return response;

            var delay = GetDelay(response, attempt);
            Console.WriteLine($"[{(int)response.StatusCode}] retry {attempt + 1}/{_maxRetries} după {delay.TotalSeconds:F1}s");
            response.Dispose();
            await Task.Delay(delay, ct);
        }
    }

    private static bool IsRetryable(HttpStatusCode code) =>
        code is (HttpStatusCode)429 or HttpStatusCode.ServiceUnavailable
              or HttpStatusCode.BadGateway or HttpStatusCode.GatewayTimeout;

    private TimeSpan GetDelay(HttpResponseMessage response, int attempt)
    {
        // 1. Serverul spune cât să aștepți → respectă exact (prioritate absolută).
        var ra = response.Headers.RetryAfter;
        if (ra?.Delta is TimeSpan delta) return delta;
        if (ra?.Date is DateTimeOffset date)
        {
            var d = date - DateTimeOffset.UtcNow;
            if (d > TimeSpan.Zero) return d;
        }

        // 2. Altfel: exponential backoff cu jitter (full jitter).
        var exp = _baseDelay.TotalMilliseconds * Math.Pow(2, attempt);
        var capped = Math.Min(exp, _maxDelay.TotalMilliseconds);
        return TimeSpan.FromMilliseconds(Random.Shared.NextDouble() * capped);
    }
}
```

Program de test:

```csharp
// Program.cs
var fake = new FakeThrottlingHandler();
var http = new HttpClient(new DataverseRetryHandler(maxRetries: 5) { InnerHandler = fake })
{
    BaseAddress = new Uri("https://example.invalid/api/data/v9.2/")
};

var sw = System.Diagnostics.Stopwatch.StartNew();
var resp = await http.GetAsync("rcm_candidates?$select=rcm_name&$top=1");
Console.WriteLine($"Status final {(int)resp.StatusCode}, apeluri {fake.Calls}, durată {sw.Elapsed.TotalSeconds:F1}s");
// Așteptat: Status final 200, apeluri 3, durată ≈ 4s (2 × Retry-After 2s)
```

Pentru producție, cu `IHttpClientFactory`:

```csharp
services.AddTransient<DataverseRetryHandler>();
services.AddHttpClient("dataverse", c => c.BaseAddress = new Uri($"{orgUrl}/api/data/v9.2/"))
        .AddHttpMessageHandler<DataverseRetryHandler>();
```

> Alternativă: `Microsoft.Extensions.Http.Resilience` (Polly v8, `AddStandardResilienceHandler`/`AddResilienceHandler`) — strategia de retry HTTP poate respecta headerul `Retry-After` (verifică opțiunea `ShouldRetryAfterHeader` în versiunea ta). Ordinea handler-elor contează: handlerul de autentificare (token MSAL) trebuie să ruleze la fiecare încercare.

#### C.3 Retry în SDK

**`ServiceClient` (recomandat, .NET 10)** — are retry built-in pentru erorile de service protection și respectă `Retry-After`:

```csharp
using Microsoft.PowerPlatform.Dataverse.Client;

var client = new ServiceClient(connectionString)
{
    MaxRetryCount = 5,                          // de câte ori reîncearcă
    RetryPauseTime = TimeSpan.FromSeconds(3),   // pauza de bază când serverul NU trimite Retry-After
    EnableAffinityCookie = false                // throughput mare: distribuie pe mai multe servere
};

Console.WriteLine($"DOP recomandat: {client.RecommendedDegreesOfParallelism}");
```

> Valorile implicite ale `MaxRetryCount` și `RetryPauseTime` diferă între versiuni ale pachetului — **verifică în documentația `ServiceClient`** sau inspectează proprietățile la runtime.

**Retry manual** (pentru `IOrganizationService` generic, ex. în cod care primește interfața):

```csharp
using System.ServiceModel;
using Microsoft.Xrm.Sdk;

static readonly int[] ServiceProtectionCodes = { -2147015902, -2147015903, -2147015898 };

static async Task<T> ExecuteWithRetryAsync<T>(Func<T> action, int maxRetries = 5)
{
    for (var attempt = 0; ; attempt++)
    {
        try { return action(); }
        catch (FaultException<OrganizationServiceFault> ex)
            when (ServiceProtectionCodes.Contains(ex.Detail.ErrorCode) && attempt < maxRetries)
        {
            var wait = ex.Detail.ErrorDetails.TryGetValue("Retry-After", out var v) && v is TimeSpan ts
                ? ts
                : TimeSpan.FromSeconds(Math.Pow(2, attempt));
            await Task.Delay(wait);
        }
    }
}
```

#### C.4 (Opțional) Atinge limita reală de concurență

Doar pe `RCM-DEV`, cu volum mic de date: rulează 80 de requesturi `GET rcm_candidates?$top=1` în paralel (`Parallel.ForEachAsync` cu `MaxDegreeOfParallelism = 80`) **fără** retry handler și numără răspunsurile 429. Apoi repetă cu handlerul și cu `MaxDegreeOfParallelism = client.RecommendedDegreesOfParallelism`. Rezultatul real depinde de numărul de web servere; e posibil să nu primești 429 — nu insista, simularea C.1 e suficientă.

#### C.5 Ghid batch / paralelism (completează în notițe)

| Situație | Alegere |
|---|---|
| 50.000 de create pe o singură tabelă | `CreateMultipleRequest` în loturi de ~100–1000, paralel cu DOP recomandat |
| Upsert din sistem extern cu cheie externă | `UpsertMultipleRequest` / `UpsertRequest` cu alternate key `rcm_externalid` |
| Operații mixte pe tabele diferite, trebuie toate sau nimic | `ExecuteTransactionRequest` (max 1000) sau `$batch` cu changeset |
| Operații mixte, independente | `ExecuteMultipleRequest` cu `ContinueOnError = true` |
| Primești 429 / fault de service protection | Aștepți `Retry-After`, reduci paralelismul, nu reporni imediat toate thread-urile |

---

## 4. Testare și verificare

- [ ] Pluginul A refăcut în ≤ 45 min; toate cele 4 teste trec; Trace Log curat.
- [ ] Custom API B refăcut în ≤ 35 min; apel Web API + SDK reușite; rollback verificat.
- [ ] Am comparat codul cu cheat sheet-ul și am notat diferențele în `exam-prep/simulari/ziua-27-timpi.md`.
- [ ] `FakeThrottlingHandler` + `DataverseRetryHandler` → status final 200 după 3 apeluri, ≈ 4 s.
- [ ] Pot recita cele 3 limite (6.000 requests / 20 min execuție / 52 concurente, pe 5 min) și codurile `0x80072322`, `0x80072321`, `0x80072326`.
- [ ] Pot explica diferența service protection limits vs Power Platform request limits.
- [ ] `ServiceClient` configurat cu `MaxRetryCount`, `RetryPauseTime`, `EnableAffinityCookie = false`.
- [ ] Am reactivat step-urile originale (sau am păstrat V2 și am documentat).
- [ ] Commit: `git commit -m "day27: rebuild plugin + custom api, retry handler"`.
- [ ] [Testul zilei](../teste/ziua-27-test.md) ≥ 80%.

## 5. Capcane frecvente

1. **Retry imediat după 429.** Ignorarea `Retry-After` prelungește throttling-ul. Respectă valoarea exactă.
2. **Backoff exponențial fără plafon.** Pune un `maxDelay` și un număr maxim de încercări; altfel un job poate "atârna" ore.
3. **Retry pe erori non-tranzitorii.** 400/401/403/404 nu se reîncearcă (excepție: 401 cu token expirat → reîmprospătezi tokenul, nu aștepți).
4. **Batch-uri uriașe ca soluție anti-throttling.** Batch-urile nu ocolesc limitele și pot depăși timpul de execuție; preferă loturi mai mici în paralel.
5. **`CreateOrganizationService(null)` în Custom API.** Rulează ca SYSTEM și ocolește securitatea apelantului. Folosește `context.UserId` (sau `InitiatingUserId`) dacă vrei să respecți privilegiile.
6. **Image alias greșit** → `PreEntityImages` gol → `NullReferenceException` doar în producție.
7. **Câmpuri statice în plugin.** Instanțele sunt partajate între execuții concurente; starea mutabilă statică/de instanță produce bug-uri intermitente.
8. **Custom API cu `Is Function = true` care modifică date.** Function = GET, fără efecte secundare.
9. **Unique name-ul parametrului ≠ cheia din `InputParameters`.** E case-sensitive.
10. **Confuzia 429 vs 503.** 429 = service protection (cu `Retry-After`); 503 = indisponibilitate tranzitorie (backoff exponențial).

## 6. Extensii opționale

- Scrie unit tests pentru pluginul refăcut cu FakeXrmEasy (sau mock-uri manuale pe `IServiceProvider`), inclusiv cazul fără pre-image.
- Mută logica de retry într-un pachet intern `RecruitmentCrm.Resilience` și folosește-l în Azure Function (Ziua 18) și în sync-job (Ziua 20).
- Înregistrează un step **async** pe mesajul tău Custom API (permis prin *Sync and Async*) care trimite un eveniment în Service Bus.
- Rescrie sync-ul din Ziua 20 cu `UpsertMultipleRequest` și compară durata cu `ExecuteMultipleRequest`.
- Adaugă telemetrie (Application Insights) pentru fiecare retry: atributele `attempt`, `delay`, `statusCode`.

## 7. Sumar — ce trebuie reținut

- Plugin = `IPlugin.Execute(IServiceProvider)`, **stateless**, `net462`, sandbox cu **timeout 2 min**, doar HTTPS outbound.
- **PreOperation** modifici `Target`; **PostOperation** ai ID-ul; **async** doar în PostOperation, după commit.
- Folosește **filtering attributes** și **images** cu alias exact; evită `Retrieve` inutile.
- `InvalidPluginExecutionException` → mesaj afișat + rollback (în sync).
- **Custom API**: unique name cu prefix, binding Global/Entity/EntityCollection, `Is Function` = GET fără efecte, plugin type rulează în Main Operation, parametri tipizați, privilegiu opțional.
- Custom API din Web API: `POST /api/data/v9.2/rcm_ApproveApplication` (unbound) sau `.../entityset(id)/Microsoft.Dynamics.CRM.<name>` (bound).
- **Service protection limits** (per user, per web server, 5 min): **6.000 requests**, **20 min execuție combinată**, **52 concurente**.
- Coduri: `-2147015902` (0x80072322) requests, `-2147015903` (0x80072321) timp, `-2147015898` (0x80072326) concurență.
- Web API → **429 + `Retry-After`**; SDK → **`FaultException<OrganizationServiceFault>`** cu `ErrorDetails["Retry-After"]`.
- **`ServiceClient`** reîncearcă automat: `MaxRetryCount`, `RetryPauseTime`; folosește `RecommendedDegreesOfParallelism` și `EnableAffinityCookie = false` pentru throughput.
- **Retry corect**: `Retry-After` are prioritate; altfel exponential backoff + jitter + plafon; doar pentru erori tranzitorii.
- **Bulk**: `CreateMultiple/UpdateMultiple/UpsertMultiple` > `ExecuteMultiple` (max 1000, netranzacțional) ; `ExecuteTransaction` / changeset pentru atomicitate.
- Service protection limits ≠ Power Platform request limits (24 h, entitlement licență).
