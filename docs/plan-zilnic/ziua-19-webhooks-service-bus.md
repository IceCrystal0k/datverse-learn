# Ziua 19 — Dataverse events, webhooks și Azure Service Bus

> Săptămâna 4 · ~5,5 h · Traseu Microsoft Learn: *Integrate Dataverse with services and external data* (Azure integration, service endpoints, webhooks) · Test: [ziua-19-test.md](../teste/ziua-19-test.md)

---

## Obiectivele zilei

1. Înregistrezi un **service endpoint** Azure Service Bus (queue) în Dataverse cu **Plugin Registration Tool**, autentificat prin **SAS key** cu drept **Send**.
2. Alegi **message format** (.NETBinary / JSON / XML) și înregistrezi un **step asincron** pe `Update` al `rcm_candidate`, filtrat pe `rcm_status`.
3. Scrii un consumator **.NET 10 Worker** cu `Azure.Messaging.ServiceBus` care deserializează **`RemoteExecutionContext`** (JSON).
4. Înregistrezi un **webhook** (auth: HttpHeader / WebhookKey / HttpQueryString) către o **Azure Function HTTP** din `src/azure/webhook-receiver`.
5. Explici **sync vs async**, **retry**, **at-least-once delivery**, **duplicate delivery**, **idempotency**, **dead-letter queue**.
6. Compari opțiunile: Service Bus queue/topic, Event Hub, webhook, Power Automate.

---

## Prerechizite

- Ziua 6–7: pipeline-ul de evenimente, stages, filtering attributes, images, `IExecutionContext`.
- Ziua 18: Azure CLI, Core Tools, Azurite, `rg-rcm-dev`, Function App, storage account `strcmdev<suffix>`.
- PAC CLI cu `pac tool prt` funcțional (Ziua 6).
- Choice `rcm_status`: New 105000000, Screening 105000001, Interview 105000002, Approved 105000003, Rejected 105000004.

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Service endpoints, contracte, formate, garanții de livrare, idempotency |
| Laborator | 150 min | Service Bus + consumator, webhook + Function, dedupe, DLQ |
| Testare + întrebări | 60 min | Livrări duplicate simulate, poison message + [testul zilei](../teste/ziua-19-test.md) |
| Recapitulare | 30 min | Sumar, tabel comparativ în notițe |

---

## 1. Teorie (90 min)

### 1.1 Microsoft Learn (≈40 min)

Din *Integrate Dataverse with services and external data* și documentația Dataverse:

- *Azure integration* (overview), *Work with Microsoft Dataverse data in your Azure solution*;
- *Configure Azure integration with Dataverse* / *Register a service endpoint*;
- *Use webhooks to create external handlers for server events*;
- *Write a listener application for an Azure solution*;
- *Azure Service Bus: dead-letter queues, duplicate detection, message sessions*.

### 1.2 Arhitectura

```
 Utilizator schimbă rcm_status
          │
          ▼
 ┌─────────────────────────── Dataverse RCM-DEV ────────────────────────────┐
 │  Update rcm_candidate ──► Stage 40 PostOperation                          │
 │      step ASYNC (filtering attribute: rcm_status)  ──► System Job         │
 │        ├─ handler: Service Endpoint "RCM Service Bus" ──┐ (asyncoperation)│
 │        └─ handler: Webhook "RCM Webhook Receiver" ──────┼──┐              │
 └──────────────────────────────────────────────────────────┼──┼────────────┘
                                         RemoteExecutionContext (JSON)
                                                            │  │ HTTPS POST + ?code=<key>
                         ┌──────────────────────────────────┘  ▼
                         ▼                          ┌──────────────────────────────┐
         ┌──────────────────────────────┐           │ Azure Function (HTTP)        │
         │ Service Bus sb-rcm-dev-xx    │           │ webhook-receiver             │
         │ queue: rcm-candidate-status  │           └──────────────────────────────┘
         │  └─ $DeadLetterQueue         │
         └──────────────┬───────────────┘
                        │ AMQP, peek-lock
                        ▼
         ┌──────────────────────────────┐   dedupe   ┌─────────────────────────┐
         │ RecruitmentCrm.ServiceBus-   │──────────► │ Azure Table "processed" │
         │ Consumer (.NET 10 Worker)    │            │ (RowKey = cheia event.) │
         └──────────────────────────────┘            └─────────────────────────┘
```

### 1.3 Service endpoints: tipuri (designation / contract)

| Contract | Destinație | Observații |
|---|---|---|
| **Queue** | Service Bus queue | Un consumator logic; mesaje persistente; cel mai folosit |
| **Topic** | Service Bus topic + subscriptions | Pub/sub: mai mulți consumatori, filtre pe subscription |
| **OneWay** / **TwoWay** / **REST** | Azure Relay (listener activ) | Legacy; TwoWay poate întoarce un string către plugin; listenerul trebuie să fie online |
| **EventHub** | Azure Event Hubs | Volum mare, streaming, consumer groups; fără DLQ per mesaj |
| **Webhook** | Orice endpoint HTTPS | Nu e „service endpoint” Service Bus, dar se înregistrează tot ca `serviceendpoint` (contract Webhook) |

**Message format** (doar pentru Service Bus / Event Hub):

| Format | Consumator |
|---|---|
| **.NETBinary** | Doar .NET cu tipurile SDK (serializare binară) — implicit istoric, evită-l pentru consumatori moderni |
| **JSON** | Orice limbaj; deserializare cu `DataContractJsonSerializer` în .NET |
| **XML** | Orice limbaj; `DataContractSerializer` |

Webhook-urile trimit **întotdeauna JSON**.

**Autentificare service endpoint:** SAS Key (nume politică + cheie) sau SAS Token. Politica are nevoie de drept **Send** (nu Manage/Listen) — least privilege. Creează politica la nivel de **queue/topic**, nu de namespace.

### 1.4 Ce se trimite: `RemoteExecutionContext`

Este un `IPluginExecutionContext` serializat: `MessageName` (Update), `PrimaryEntityName` (rcm_candidate), `PrimaryEntityId`, `InputParameters["Target"]` (doar coloanele modificate!), `PreEntityImages` / `PostEntityImages` (dacă ai înregistrat images), `UserId`, `InitiatingUserId`, `OrganizationId`, `OperationId`, `CorrelationId`, `RequestId`, `Depth`, `Stage`, `Mode`, `ParentContext`, `OperationCreatedOn`.

Fragment JSON (simplificat):

```json
{
  "BusinessUnitId": "…",
  "CorrelationId": "…",
  "Depth": 1,
  "InitiatingUserId": "…",
  "InputParameters": [
    { "key": "Target", "value": {
        "__type": "Entity:http://schemas.microsoft.com/xrm/2011/Contracts",
        "Attributes": [
          { "key": "rcm_status", "value": {
              "__type": "OptionSetValue:http://schemas.microsoft.com/xrm/2011/Contracts", "Value": 105000003 } },
          { "key": "rcm_candidateid", "value": "…" }
        ],
        "Id": "…", "LogicalName": "rcm_candidate" } }
  ],
  "MessageName": "Update",
  "Mode": 1,
  "OperationId": "…",
  "PostEntityImages": [ { "key": "PostImage", "value": { "Attributes": [ … ] } } ],
  "PrimaryEntityId": "…",
  "PrimaryEntityName": "rcm_candidate",
  "Stage": 40,
  "UserId": "…"
}
```

Webhook-ul primește și headere utile: `x-ms-dynamics-organization`, `x-ms-dynamics-entity-name`, `x-ms-dynamics-request-name`, `x-ms-correlation-request-id`, `x-ms-dynamics-msg-size-exceeded` (prezent când payload-ul depășește limita de ~256 KB și a fost trunchiat — anumite proprietăți, ca images și ParentContext, sunt eliminate). Service Bus primește în plus proprietăți custom pe mesaj (organizație, entitate, mesaj, utilizator — sub forma unor chei URI `http://schemas.microsoft.com/xrm/2011/Claims/...`; verifică lista exactă în documentație).

### 1.5 Sync vs async

| | **Async** (recomandat) | **Sync** (doar webhook) |
|---|---|---|
| Execuție | Prin System Job (`asyncoperation`), după commit | În tranzacție, utilizatorul așteaptă |
| Eșec | Job reîncercat, apoi *Failed*; datele rămân salvate | Operația utilizatorului **eșuează** (rollback) |
| Timeout | — | ~**60 s** pentru webhook sync |
| Service Bus | Doar async (step async PostOperation) | — |
| Când | Notificări, integrare, sync | Validare externă care trebuie să blocheze salvarea (rar; preferă plugin + Custom API) |

Async steps se înregistrează doar în **PostOperation** (stage 40).

### 1.6 Garanții de livrare, retry, idempotency

```
 Dataverse ─(1)─► Service Bus  ─(2)─► Consumer
     │  retry dacă SB indisponibil     │ peek-lock: mesajul e „închiriat” (lock duration)
     │                                 │ Complete → șters
     │                                 │ Abandon / excepție / lock expirat → livrat din nou
     │                                 │ DeliveryCount > MaxDeliveryCount (implicit 10) → DLQ
```

- **At-least-once:** atât livrarea Dataverse → endpoint, cât și Service Bus → consumator pot produce **duplicate**. Exemple: webhook-ul a procesat dar a răspuns după timeout → Dataverse reîncearcă; consumatorul a procesat dar a murit înainte de `Complete` → mesajul revine.
- **Ordinea** nu e garantată (async jobs paralele; pentru ordine pe aceeași entitate → Service Bus **sessions** cu `SessionId` = id-ul entității, setat de un plugin custom; sau logică bazată pe `modifiedon`/versiune).
- **Idempotency** = procesarea repetată a aceluiași eveniment are același efect ca o singură procesare. Tehnici:
  - **Dedupe store**: salvezi cheia evenimentului procesat; inserare atomică (insert-if-not-exists) → dacă există, ignori.
  - Cheia: **`OperationId`** din context (id-ul system job-ului; aceleași reîncercări ale aceluiași job îl păstrează), eventual combinată cu `PrimaryEntityId`; alternativ cheie de business (`candidateId + rcm_status + modifiedon`). **`CorrelationId` singur nu e potrivit** — e comun pentru toate operațiile din același lanț de request-uri.
  - Operații naturale idempotente: *set status = X* (nu *increment*), **Upsert cu alternate key** (Ziua 20).
  - Service Bus **duplicate detection** (pe queue, fereastră de timp) — funcționează doar dacă expeditorul setează un `MessageId` determinist; nu te baza pe el ca singură apărare.
- **Retry în Dataverse:** dacă endpoint-ul e indisponibil sau răspunde cu eroare, system job-ul trece în *Waiting* și e reîncercat cu intervale crescătoare; după epuizare devine *Failed* (vezi *Settings → System jobs*). Valorile exacte (număr, intervale) nu sunt contract public — verifică documentația.
- **Dead-letter queue** (`<queue>/$DeadLetterQueue`): mesaje care au depășit `MaxDeliveryCount`, au expirat (dacă e activat) sau au fost trimise explicit (`DeadLetterMessageAsync`) — *poison messages*. Trebuie monitorizată și reprocesată.

### 1.7 Când ce folosești

| Nevoie | Alegere |
|---|---|
| Garantarea livrării, decuplare, consumator care poate fi offline | **Service Bus queue** |
| Mai mulți consumatori independenți | **Service Bus topic** |
| Volum foarte mare, analytics/streaming | **Event Hub** |
| Endpoint HTTP simplu, fără infrastructură de mesagerie | **Webhook** (async) |
| Condiții complexe înainte de publicare, payload custom | **Plugin** care apelează `IServiceEndpointNotificationService.Execute(...)` sau trimite direct |
| Low-code, fără PRT | **Power Automate**: trigger Dataverse + conector *Azure Service Bus → Send message* (premium, latență mai mare, licențiere per flow/user) |
| Export pentru analiză (nu evenimente) | Azure Synapse Link / Microsoft Fabric Link |

---

## 2. Setări și instalări

### 2.1 Unelte

Nimic nou față de Ziua 18 (Azure CLI, Core Tools, Azurite, .NET 10). Plugin Registration Tool:

```powershell
pac tool prt
```

(Prima rulare descarcă PRT; se deschide aplicația WPF.)

Opțional, **Service Bus Explorer** din portalul Azure (*Service Bus namespace → Queues → queue → Service Bus Explorer*) pentru a vedea mesajele și DLQ.

### 2.2 Azure Service Bus — script `src/azure/infra/day19-servicebus.ps1`

```powershell
# Ziua 19 – Service Bus namespace + queue + politică SAS doar cu Send
param([Parameter(Mandatory)] [string] $Suffix)

$ErrorActionPreference = "Stop"
$rg = "rg-rcm-dev"; $location = "westeurope"
$ns = "sb-rcm-dev-$Suffix"
$queue = "rcm-candidate-status"

# Standard: necesar pentru topics; Basic suportă doar queues
az servicebus namespace create -g $rg -n $ns -l $location --sku Standard | Out-Null

az servicebus queue create -g $rg --namespace-name $ns -n $queue `
    --max-delivery-count 10 `
    --lock-duration PT1M `
    --enable-dead-lettering-on-message-expiration true `
    --default-message-time-to-live P7D | Out-Null

# Politică la nivel de queue, doar Send – pentru Dataverse
az servicebus queue authorization-rule create -g $rg --namespace-name $ns --queue-name $queue `
    -n dataverse-send --rights Send | Out-Null

$cs = az servicebus queue authorization-rule keys list -g $rg --namespace-name $ns --queue-name $queue `
    -n dataverse-send --query primaryConnectionString -o tsv
Write-Host "Connection string pentru PRT (NU îl salva în repo):"
Write-Host $cs

# Consumatorul folosește Entra ID (fără SAS): rol Data Receiver pentru contul tău (local)
$me = az ad signed-in-user show --query id -o tsv
$queueId = az servicebus queue show -g $rg --namespace-name $ns -n $queue --query id -o tsv
az role assignment create --role "Azure Service Bus Data Receiver" `
    --assignee-object-id $me --assignee-principal-type User --scope $queueId | Out-Null
```

```powershell
cd C:\roweb\DynamicGit\Learn\src\azure\infra
.\day19-servicebus.ps1 -Suffix ap01
```

**De ce politică doar Send pe queue:** dacă cheia ajunge pe mâini greșite, atacatorul poate doar trimite în acea coadă, nu citi sau administra namespace-ul.

**De ce consumatorul fără SAS:** folosește `DefaultAzureCredential` + rolul *Azure Service Bus Data Receiver* (în Azure: managed identity). Dataverse, în schimb, folosește SAS la service endpoint (suportul pentru alte metode de autentificare la service endpoints poate apărea — verifică documentația).

**Verificare:** portal → namespace → *Queues* → `rcm-candidate-status`, *Max delivery count = 10*; *Shared access policies* pe queue → `dataverse-send` (Send).

### 2.3 Table storage pentru dedupe

Folosim Azure Table Storage (Azurite local, storage-ul din Ziua 18 în Azure). Pentru rularea locală nu e nevoie de nimic în plus (Azurite expune Table pe portul 10002).

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Înregistrează service endpoint-ul (15 min)

1. `pac tool prt` → *Create New Connection* → *Office 365* → login → alege `RCM-DEV`.
2. *Register → Register New Service Endpoint*.
3. Lipește connection string-ul afișat de script (*Let's Start with the connection string from Azure Service Bus Portal*) → *Next*. PRT completează *Namespace Address* (`sb://sb-rcm-dev-ap01.servicebus.windows.net/`), *SAS Key Name* (`dataverse-send`), *SAS Key*, *Path* (`rcm-candidate-status`).
4. Completează:
   - *Name*: `RCM Service Bus - Candidate Status`
   - *Designation Type*: **Queue**
   - *Message Format*: **JSON**
   - *User Information Sent*: **UserId**
5. *Save*.

### Pasul 2 — Înregistrează step-ul asincron (10 min)

1. Click dreapta pe endpoint → *Register New Step*.
2. *Message*: `Update`; *Primary Entity*: `rcm_candidate`.
3. *Filtering Attributes*: doar **`rcm_status`** (**De ce:** fără filtru, orice modificare a candidatului publică un mesaj).
4. *Event Pipeline Stage*: **PostOperation**; *Execution Mode*: **Asynchronous**.
5. *Delete AsyncOperation if StatusCode = Successful*: bifat (nu umple tabela `asyncoperation`; debifează temporar dacă vrei să inspectezi job-urile reușite).
6. *Register New Step*.
7. Click dreapta pe step → *Register New Image*: *Post Image*, alias `PostImage`, atribute `rcm_name`, `rcm_email`, `rcm_status`, `modifiedon`. **De ce:** `Target` conține doar coloanele modificate; consumatorul are nevoie de nume și e-mail fără un apel înapoi la Dataverse.

**Test rapid:** schimbă statusul unui candidat în model-driven app → portal → queue → *Active message count* = 1. În *Service Bus Explorer → Peek* vezi JSON-ul.

### Pasul 3 — Consumatorul .NET 10 (40 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\azure\servicebus-consumer
dotnet new worker -n RecruitmentCrm.ServiceBusConsumer -f net10.0
cd RecruitmentCrm.ServiceBusConsumer
dotnet add package Azure.Messaging.ServiceBus
dotnet add package Azure.Identity
dotnet add package Azure.Data.Tables
dotnet add package Microsoft.PowerPlatform.Dataverse.Client
```

> `Microsoft.PowerPlatform.Dataverse.Client` aduce tipurile `Microsoft.Xrm.Sdk` (inclusiv `RemoteExecutionContext`, `Entity`, `OptionSetValue`) pentru .NET modern. Nu folosim conexiunea la Dataverse în consumator.

`appsettings.json`:

```json
{
  "Logging": { "LogLevel": { "Default": "Information", "Microsoft.Hosting.Lifetime": "Information" } },
  "ServiceBus": {
    "FullyQualifiedNamespace": "sb-rcm-dev-ap01.servicebus.windows.net",
    "QueueName": "rcm-candidate-status"
  },
  "Dedupe": {
    "ConnectionString": "UseDevelopmentStorage=true",
    "TableName": "processedevents"
  }
}
```

(Fără secrete: Service Bus prin Entra ID, storage local prin Azurite. În Azure, `Dedupe:ConnectionString` se înlocuiește cu un endpoint + MI.)

`RemoteContextParser.cs`:

```csharp
using System.Runtime.Serialization.Json;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.ServiceBusConsumer;

public static class RemoteContextParser
{
    private static readonly DataContractJsonSerializer Serializer = new(typeof(RemoteExecutionContext));

    /// <summary>Deserializează payload-ul JSON trimis de Dataverse (service endpoint sau webhook).</summary>
    public static RemoteExecutionContext Parse(BinaryData body)
    {
        using var stream = body.ToStream();
        return (RemoteExecutionContext)(Serializer.ReadObject(stream)
            ?? throw new InvalidDataException("Payload gol."));
    }

    public static Entity? GetPostImage(RemoteExecutionContext ctx) =>
        ctx.PostEntityImages.TryGetValue("PostImage", out var image) ? image : null;

    public static int? GetStatus(RemoteExecutionContext ctx)
    {
        if (ctx.InputParameters.TryGetValue("Target", out var t) && t is Entity target &&
            target.TryGetAttributeValue<OptionSetValue>("rcm_status", out var status))
        {
            return status.Value;
        }
        return GetPostImage(ctx)?.GetAttributeValue<OptionSetValue>("rcm_status")?.Value;
    }
}
```

> Dacă `DataContractJsonSerializer` aruncă erori de tip „known type” pe anumite payload-uri, alternativa este parsarea manuală cu `System.Text.Json` (`JsonDocument`) a câmpurilor de care ai nevoie (`PrimaryEntityId`, `OperationId`, `InputParameters`). Structura JSON e cea din secțiunea 1.4.

`DedupeStore.cs`:

```csharp
using Azure;
using Azure.Data.Tables;

namespace RecruitmentCrm.ServiceBusConsumer;

public sealed class DedupeStore
{
    private readonly TableClient _table;

    public DedupeStore(IConfiguration config)
    {
        _table = new TableClient(config["Dedupe:ConnectionString"], config["Dedupe:TableName"]);
        _table.CreateIfNotExists();
    }

    /// <summary>
    /// Încearcă să marcheze evenimentul ca procesat. Întoarce false dacă există deja (duplicat).
    /// AddEntity este atomic: dacă RowKey există, serviciul răspunde 409 Conflict.
    /// </summary>
    public async Task<bool> TryMarkProcessedAsync(string key, string details, CancellationToken ct)
    {
        try
        {
            var entity = new TableEntity("candidate-status", key)
            {
                ["Details"] = details,
                ["ProcessedAtUtc"] = DateTimeOffset.UtcNow
            };
            await _table.AddEntityAsync(entity, ct);
            return true;
        }
        catch (RequestFailedException ex) when (ex.Status == 409)
        {
            return false;
        }
    }

    /// <summary>Șterge marcajul dacă procesarea a eșuat după marcare, ca reîncercarea să poată rula.</summary>
    public Task UnmarkAsync(string key, CancellationToken ct) =>
        _table.DeleteEntityAsync("candidate-status", key, ETag.All, ct);
}
```

`Worker.cs`:

```csharp
using Azure.Identity;
using Azure.Messaging.ServiceBus;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.ServiceBusConsumer;

public sealed class Worker(IConfiguration config, DedupeStore dedupe, ILogger<Worker> logger) : BackgroundService
{
    private const int StatusApproved = 105000003;

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await using var client = new ServiceBusClient(
            config["ServiceBus:FullyQualifiedNamespace"], new DefaultAzureCredential());

        await using var processor = client.CreateProcessor(config["ServiceBus:QueueName"], new ServiceBusProcessorOptions
        {
            AutoCompleteMessages = false,   // confirmăm explicit, după procesare
            MaxConcurrentCalls = 4,
            PrefetchCount = 0
        });

        processor.ProcessMessageAsync += HandleMessageAsync;
        processor.ProcessErrorAsync += args =>
        {
            logger.LogError(args.Exception, "Eroare Service Bus ({Source})", args.ErrorSource);
            return Task.CompletedTask;
        };

        await processor.StartProcessingAsync(stoppingToken);
        try
        {
            await Task.Delay(Timeout.Infinite, stoppingToken);
        }
        catch (OperationCanceledException)
        {
            // oprire normală
        }
        await processor.StopProcessingAsync();
    }

    private async Task HandleMessageAsync(ProcessMessageEventArgs args)
    {
        var msg = args.Message;
        RemoteExecutionContext ctx;

        try
        {
            ctx = RemoteContextParser.Parse(msg.Body);
        }
        catch (Exception ex)
        {
            // Payload care nu va putea fi procesat niciodată: direct în DLQ, nu-l mai reîncercăm
            await args.DeadLetterMessageAsync(msg, "InvalidPayload", ex.Message);
            return;
        }

        // Cheia de idempotency: OperationId (system job) + id-ul entității; fallback MessageId
        var key = ctx.OperationId != Guid.Empty
            ? $"{ctx.OperationId:N}-{ctx.PrimaryEntityId:N}"
            : msg.MessageId;

        var image = RemoteContextParser.GetPostImage(ctx);
        var name = image?.GetAttributeValue<string>("rcm_name") ?? "?";
        var status = RemoteContextParser.GetStatus(ctx);

        if (!await dedupe.TryMarkProcessedAsync(key, $"{name}/{status}", args.CancellationToken))
        {
            logger.LogWarning("Duplicat ignorat: {Key} (DeliveryCount={Count})", key, msg.DeliveryCount);
            await args.CompleteMessageAsync(msg);
            return;
        }

        try
        {
            // Simulare „poison message” pentru laborator
            if (name.Contains("POISON", StringComparison.OrdinalIgnoreCase))
            {
                throw new InvalidOperationException("Candidat de test POISON – eșec simulat.");
            }

            // Logica de business (idempotentă): notificare sistem extern, e-mail etc.
            logger.LogInformation(
                "Candidat {Name} ({Id}) -> status {Status}. Approved={IsApproved}. Message={MessageId}, Delivery={Count}",
                name, ctx.PrimaryEntityId, status, status == StatusApproved, msg.MessageId, msg.DeliveryCount);

            await args.CompleteMessageAsync(msg);
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Procesare eșuată pentru {Key}; mesajul va fi relivrat", key);
            await dedupe.UnmarkAsync(key, args.CancellationToken);
            await args.AbandonMessageAsync(msg);   // DeliveryCount++ ; peste MaxDeliveryCount → DLQ
        }
    }
}
```

`Program.cs`:

```csharp
using RecruitmentCrm.ServiceBusConsumer;

var builder = Host.CreateApplicationBuilder(args);
builder.Services.AddSingleton<DedupeStore>();
builder.Services.AddHostedService<Worker>();

var host = builder.Build();
host.Run();
```

Rulează (Azurite pornit, `az login` făcut):

```powershell
cd C:\roweb\DynamicGit\Learn\src\azure\servicebus-consumer\RecruitmentCrm.ServiceBusConsumer
dotnet run
```

Schimbă statusul unui candidat → în consolă apare linia „Candidat … -> status …”.

> **Atenție la ordinea marcare / procesare:** am ales „marchează, apoi procesează, iar la eșec șterge marcajul”. Dacă procesul moare între marcare și finalizare, evenimentul rămâne marcat și nu se mai reprocesează. Varianta mai robustă: stare `InProgress`/`Done` cu timeout, sau efecte secundare ele însele idempotente. Discută trade-off-ul — la examen contează conceptul.

### Pasul 4 — Simulează duplicate și poison messages (15 min)

1. **Duplicat:** în *Service Bus Explorer → Send messages*, copiază body-ul JSON al unui mesaj deja procesat (din peek-ul de la Pasul 2) și retrimite-l → consumatorul afișează „Duplicat ignorat”.
2. **Poison:** redenumește un candidat în `Test POISON` și schimbă-i statusul → mesajul e abandonat de 10 ori → ajunge în **DLQ**. Verifică în portal: *Dead-letter message count = 1*, *DeadLetterReason = MaxDeliveryCountExceeded*.
3. **Payload invalid:** trimite manual un mesaj cu body `{"x":1}` → DLQ cu reason `InvalidPayload`.
4. Discută: cum reprocesezi DLQ? (un job care citește din `rcm-candidate-status/$DeadLetterQueue` după corectare și retrimite în coada principală, sau Service Bus Explorer → *Re-send*).

### Pasul 5 — Webhook receiver (Azure Function) (30 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\azure\webhook-receiver
func init RecruitmentCrm.WebhookReceiver --worker-runtime dotnet-isolated --target-framework net10.0
cd RecruitmentCrm.WebhookReceiver
func new --name CandidateStatusWebhook --template "HTTP trigger" --authlevel function
dotnet add package Microsoft.Azure.Functions.Worker.Extensions.Http.AspNetCore
dotnet add package Azure.Data.Tables
dotnet add package Microsoft.PowerPlatform.Dataverse.Client
```

`Program.cs`:

```csharp
using Microsoft.Azure.Functions.Worker.Builder;
using Microsoft.Extensions.Hosting;

var builder = FunctionsApplication.CreateBuilder(args);
builder.ConfigureFunctionsWebApplication();
builder.Build().Run();
```

`CandidateStatusWebhook.cs`:

```csharp
using System.Runtime.Serialization.Json;
using Azure;
using Azure.Data.Tables;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.WebhookReceiver;

public sealed class CandidateStatusWebhook(IConfiguration config, ILogger<CandidateStatusWebhook> logger)
{
    private static readonly DataContractJsonSerializer Serializer = new(typeof(RemoteExecutionContext));

    [Function("CandidateStatusWebhook")]
    public async Task<IActionResult> Run(
        [HttpTrigger(AuthorizationLevel.Function, "post", Route = "dataverse/candidate-status")] HttpRequest req,
        CancellationToken ct)
    {
        // Headere trimise de Dataverse
        var org = req.Headers["x-ms-dynamics-organization"].ToString();
        var entity = req.Headers["x-ms-dynamics-entity-name"].ToString();
        var message = req.Headers["x-ms-dynamics-request-name"].ToString();
        var truncated = req.Headers.ContainsKey("x-ms-dynamics-msg-size-exceeded");

        RemoteExecutionContext ctx;
        try
        {
            ctx = (RemoteExecutionContext)Serializer.ReadObject(req.Body)!;
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Payload invalid");
            // 400: eroare permanentă. (Pentru webhook async, Dataverse tratează orice non-2xx ca eșec.)
            return new BadRequestResult();
        }

        var key = $"{ctx.OperationId:N}-{ctx.PrimaryEntityId:N}";
        var table = new TableClient(config["AzureWebJobsStorage"], "webhookprocessed");
        await table.CreateIfNotExistsAsync(ct);

        try
        {
            await table.AddEntityAsync(new TableEntity("candidate-status", key), ct);
        }
        catch (RequestFailedException ex) when (ex.Status == 409)
        {
            logger.LogWarning("Webhook duplicat ignorat: {Key}", key);
            return new OkResult();   // răspundem 2xx: altfel Dataverse ar reîncerca la nesfârșit
        }

        logger.LogInformation("Webhook {Message} pe {Entity} din {Org}: id={Id}, truncated={Truncated}, depth={Depth}",
            message, entity, org, ctx.PrimaryEntityId, truncated, ctx.Depth);

        // Procesare rapidă; munca grea → pune într-o coadă și răspunde imediat
        return new OkResult();
    }
}
```

**Publicare:** webhook-ul are nevoie de URL public. Două variante:

- **A — Function App nouă** (recomandat pentru laborator; adaugă comanda în `src/azure/infra/day19-servicebus.ps1` sau rulează direct):

```powershell
az functionapp create -g rg-rcm-dev -n func-rcm-wh-dev-ap01 --storage-account strcmdevap01 `
    --flexconsumption-location westeurope --runtime dotnet-isolated --runtime-version 10.0
cd C:\roweb\DynamicGit\Learn\src\azure\webhook-receiver\RecruitmentCrm.WebhookReceiver
func azure functionapp publish func-rcm-wh-dev-ap01
az functionapp function keys list -g rg-rcm-dev -n func-rcm-wh-dev-ap01 --function-name CandidateStatusWebhook --query default -o tsv
```

- **B — Dev tunnel** pentru debugging local: `devtunnel host -p 7071 --allow-anonymous` (instalare: `winget install Microsoft.devtunnel`) și folosești URL-ul tunelului. Doar pentru testare.

### Pasul 6 — Înregistrează webhook-ul (10 min)

1. PRT → *Register → Register New Web Hook*.
2. *Name*: `RCM Webhook Receiver`; *Endpoint URL*: `https://<host-ul-func-rcm-wh>/api/dataverse/candidate-status` (fără `?code=`).
3. *Authentication*: **WebhookKey**; *Value*: cheia funcției. (Dataverse adaugă `?code=<cheie>` — exact formatul pe care îl așteaptă Azure Functions.)
   - Alternative: **HttpHeader** (perechi cheie/valoare trimise ca headere, de ex. `x-functions-key: <cheie>` sau un header custom verificat de API), **HttpQueryString** (perechi trimise în query string).
4. *Save*. Click dreapta → *Register New Step*: `Update`, `rcm_candidate`, filtering attributes `rcm_status`, **PostOperation**, **Asynchronous**. Adaugă imaginea `PostImage` ca la Pasul 2.
5. Schimbă statusul unui candidat → App Insights / log stream arată mesajul „Webhook Update pe rcm_candidate…”.

### Pasul 7 — Observă retry și sync (15 min)

1. **Async + endpoint căzut:** oprește Function App-ul (`az functionapp stop -g rg-rcm-dev -n func-rcm-wh-dev-ap01`), schimbă un status. În model-driven app → *Settings → Advanced settings → System jobs* (sau Power Platform admin center) → job-ul `RCM Webhook Receiver` apare *Waiting*/reîncercare, apoi *Failed* dacă endpoint-ul rămâne căzut. Repornește aplicația: job-urile în așteptare se finalizează.

> Pentru a vedea job-urile reușite, debifează *Delete AsyncOperation if StatusCode = Successful* pe step.

2. **Sync (demonstrativ):** editează temporar step-ul webhook → *Execution Mode = Synchronous*, stage *PostOperation*. Oprește aplicația → schimbă statusul → utilizatorul primește **eroare** și modificarea **nu se salvează** (rollback). Revino la **Asynchronous** și repornește aplicația.

### Pasul 8 — Commit și curățenie (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn
git add src/azure/infra/day19-servicebus.ps1 src/azure/servicebus-consumer src/azure/webhook-receiver
git commit -m "Day 19: Service Bus service endpoint consumer and webhook receiver with idempotency"
```

Înregistrările din PRT (service endpoint, webhook, steps) sunt componente Dataverse: adaugă-le în soluția `RecruitmentCRM` (*Add existing → Developer → Service Endpoint* și *Plug-in step* — denumirile pot varia) ca să călătorească în ALM. **Atenție:** SAS key-ul și cheia webhook-ului ajung în soluție la export — în Ziua 21 discutăm cum le gestionezi per environment (reînregistrare/actualizare post-import, environment variables de tip secret unde e posibil).

---

## 4. Testare și verificare

- [ ] Queue `rcm-candidate-status` cu politica `dataverse-send` (doar Send) există.
- [ ] Service endpoint *Queue*, format **JSON**, step async PostOperation pe `Update` `rcm_candidate`, filtrat pe `rcm_status`.
- [ ] Modificarea altor coloane (de ex. `rcm_phone`) nu produce mesaje.
- [ ] Consumatorul primește mesajul, deserializează `RemoteExecutionContext`, citește PostImage.
- [ ] Mesajul retrimis manual este recunoscut ca duplicat.
- [ ] Candidatul `POISON` ajunge în DLQ după 10 livrări.
- [ ] Webhook-ul primește payload-ul cu autentificare WebhookKey; fără cheie → 401.
- [ ] Endpoint căzut → system job în retry/Failed; datele utilizatorului salvate (async).
- [ ] Webhook sync căzut → salvarea eșuează (rollback) — apoi revenit la async.
- [ ] Niciun connection string / cheie în repo.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| PRT: eroare la salvarea endpoint-ului | Connection string fără `EntityPath` sau politică la namespace cu alt nume de queue | Folosește connection string-ul politicii de pe queue |
| Mesajele nu apar în coadă | Step înregistrat pe alt mesaj/entitate, filtering attribute greșit, step dezactivat | Verifică step-ul; vezi System jobs pentru erori |
| System job *Failed*: „unauthorized” | SAS key regenerat / politică fără Send | Actualizează endpoint-ul în PRT |
| `SerializationException` în consumator | Format .NETBinary sau XML în loc de JSON | Setează JSON pe endpoint |
| Target nu conține numele candidatului | Target are doar coloanele modificate | Post image |
| Mesaje procesate de două ori | At-least-once | Dedupe store / operații idempotente |
| Mesajul revine mereu | Excepție înainte de Complete / lock expirat (procesare > lock duration) | Fixează eroarea; mărește lock duration sau reînnoiește lock-ul |
| DLQ plină | Poison messages nemonitorizate | Alertă pe *dead-lettered messages*, job de reprocesare |
| Webhook 401 | Cheie greșită sau WebhookKey pe un API care așteaptă header | Alege tipul de auth potrivit receiver-ului |
| Webhook sync blochează utilizatorii | Endpoint lent (> ~60 s) sau căzut | Async; sync doar când e strict necesar |
| `x-ms-dynamics-msg-size-exceeded` prezent | Payload > ~256 KB | Nu te baza pe images/ParentContext; fă retrieve după id |

---

## 6. Extensii opționale

1. **Topic** `rcm-candidate-events` cu două subscriptions (notificări, analytics) și un **SQL filter** pe o proprietate custom.
2. **Plugin custom** care publică doar când `rcm_score >= 70`, folosind `IServiceEndpointNotificationService.Execute(new EntityReference("serviceendpoint", id), context)`.
3. **Consumatorul ca Azure Function** cu `ServiceBusTrigger` (binding identity-based: setarea `ServiceBusConnection__fullyQualifiedNamespace`) în `RecruitmentCrm.Functions`.
4. **Event Hub** endpoint (designation *EventHub*, format JSON) și comparație de cost/semantică.
5. **Sessions** (`RequiresSession`) pentru ordonare per candidat — de ce nu poți seta `SessionId` direct din service endpoint-ul standard?
6. Power Automate: flow cu trigger Dataverse + *Azure Service Bus → Send message* și compară latența cu service endpoint-ul.

---

## 7. Sumar — ce trebuie reținut

- **Service endpoint** (PRT → *Register New Service Endpoint*): contract **Queue / Topic / EventHub / OneWay / TwoWay / REST**; autentificare **SAS** cu drept **Send**, la nivel de entitate (queue/topic).
- **Message format**: .NETBinary (doar .NET), **JSON** (interoperabil), XML. Webhook-urile trimit mereu JSON.
- Payload-ul este **`RemoteExecutionContext`** (context de plugin serializat); `Target` conține doar coloanele modificate → folosește **images**.
- Step-urile către Service Bus sunt **async**, **PostOperation**; folosește **filtering attributes** (`rcm_status`).
- **Webhook**: auth **HttpHeader**, **WebhookKey** (adaugă `?code=` — ideal pentru Azure Functions), **HttpQueryString**; headere `x-ms-dynamics-*`; limită ~256 KB (`x-ms-dynamics-msg-size-exceeded`).
- **Sync webhook**: în tranzacție, timeout ~60 s, eșecul **anulează** operația; **async**: system job cu retry, apoi *Failed*.
- Livrarea este **at-least-once** → duplicate posibile la ambele capete; ordinea nu e garantată.
- **Idempotency**: dedupe store cu insert atomic, cheie din **`OperationId`** (+ entity id) sau cheie de business; **nu** `CorrelationId` singur; operații de tip „set”, Upsert.
- Service Bus: **peek-lock**, `CompleteMessageAsync`, `AbandonMessageAsync`, `DeadLetterMessageAsync`; **MaxDeliveryCount** implicit 10 → **DLQ**.
- Consumatorul se autentifică cu **Entra ID** (`DefaultAzureCredential` + *Azure Service Bus Data Receiver*), nu cu SAS.
- **Topic** pentru mai mulți consumatori; **Event Hub** pentru volum mare/streaming; **Power Automate** pentru low-code (premium, latență mai mare).
- Webhook receiver-ul răspunde **2xx rapid** (inclusiv pentru duplicate); munca grea se mută într-o coadă.
- Service endpoint-urile, webhook-urile și step-urile se adaugă în **soluție**; cheile lor sunt sensibile la export.
