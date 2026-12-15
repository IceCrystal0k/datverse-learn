# Ziua 24 — Microsoft Foundry și MCP

> Săptămâna 5 · ~5,5 h · Traseu Microsoft Learn: *Build automation and agent integrations* → Microsoft Foundry (fost Azure AI Foundry), Foundry Agent Service, Model Context Protocol · Test: [ziua-24-test.md](../teste/ziua-24-test.md)

---

## Obiectivele zilei

1. Creezi un **proiect Microsoft Foundry**, faci **deployment** la un model și construiești un agent demonstrativ în **Foundry Agent Service**.
2. Explici arhitectura **MCP**: host / client / server, primitivele **tools / resources / prompts**, transporturile **stdio** vs **Streamable HTTP**.
3. Construiești în `src/ai/mcp-server` un **MCP server minimal în C# (.NET 10)** cu un tool **read-only** `search_candidates` care interoghează Dataverse Web API cu o **identitate de aplicație limitată la citire**.
4. Testezi serverul cu **MCP Inspector**.
5. Conectezi serverul la **Copilot Studio** (MCP onboarding / custom connector, Streamable HTTP) și la un **agent Foundry**.
6. Compari **Dataverse MCP server** (Microsoft) cu un MCP server custom.
7. Explici **autentificarea și autorizarea tools**: OAuth, scopes/audience, least privilege, aprobare umană pentru tools de scriere.
8. Știi când alegi **Copilot Studio** vs **Foundry**.

## Prerechizite

- Ziua 5 (Web API + OAuth, app-only vs delegated) și Ziua 17 (service principals) — reluăm conceptele.
- Ziua 23: agentul `Recruitment Assistant` cu generative orchestration.
- Abonament Azure cu drept de creare resurse (Contributor) și de asignare roluri (pentru Foundry, rolul **Azure AI User** / **Azure AI Developer** pe proiect — verifică denumirile curente).
- .NET 10 SDK, Node.js LTS (pentru MCP Inspector), VS Code sau Visual Studio.
- **Dev tunnels CLI** (`devtunnel`) pentru a expune serverul local prin HTTPS.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Foundry (resource, project, deployments, Agent Service, tools), MCP, securitate, comparație |
| Laborator | 150 min | App identity read-only, MCP server C#, Inspector, dev tunnel, Copilot Studio, agent Foundry |
| Testare + întrebări | 60 min | Checklist + [test](../teste/ziua-24-test.md) |
| Recapitulare | 30 min | Sumar, commit |

---

## 1. Teorie (90 min)

### 1.1 Module de parcurs

- *What is Microsoft Foundry?* și *Create a project* (portalul Foundry).
- *Deploy models* (deployment types: Global Standard, Data Zone Standard, Standard regional, Provisioned).
- *Foundry Agent Service overview*, *Tools* (file search, code interpreter, grounding, Azure AI Search, OpenAPI, Azure Functions, MCP).
- *Model Context Protocol* — documentația MCP (specificația oficială, modelcontextprotocol.io) și *MCP C# SDK*.
- *Extend your agent with Model Context Protocol* (Copilot Studio).
- *Connect to Dataverse with Model Context Protocol* (Dataverse MCP server).

### 1.2 Microsoft Foundry pe scurt

```
Azure subscription
└── Resource group rg-rcm-ai
    └── Foundry resource (Microsoft.CognitiveServices/accounts, kind AIServices)
        ├── Model deployments  (ex. "gpt-chat" → model din catalog, versiune, SKU)
        ├── Connections        (Azure AI Search, Storage, Bing, Key Vault…)
        └── Project  rcm-agents
            ├── Agents (Foundry Agent Service): instructions + model + tools
            ├── Threads / conversations, runs, evaluations, tracing (App Insights)
            └── Endpoint proiect: https://<resource>.services.ai.azure.com/api/projects/rcm-agents
```

- Microsoft a redenumit **Azure AI Foundry → Microsoft Foundry**; portalul și SDK-urile au trecut prin schimbări (proiecte „hub-based” → proiecte pe **Foundry resource**). Verifică în documentație experiența curentă a portalului.
- **Deployment type** contează pentru rezidența datelor: *Global Standard* poate procesa oriunde; *Data Zone Standard (EU)* păstrează procesarea în zona UE. Pentru un client european, alege Data Zone dacă politica cere.
- **Modele**: alege un model de chat disponibil în regiunea ta, cu suport pentru tool calling (ex. familia GPT-4.1 / GPT-5 „mini” pentru cost redus — verifică catalogul; modelele se retrag periodic).
- **Foundry Agent Service**: agenți server-side gestionați (stare conversație, apeluri de tools, tracing), cu tools: *File search*, *Code interpreter*, *Grounding with Bing*, *Azure AI Search*, *OpenAPI*, *Azure Functions*, **MCP** (verifică ce e preview), *connected agents* / workflows multi-agent.
- Autentificare la Foundry: **Entra ID** (`DefaultAzureCredential`) + roluri RBAC pe proiect; cheile API sunt de evitat.

### 1.3 MCP — Model Context Protocol

```
┌──────────────── HOST (aplicația cu LLM) ─────────────────┐
│ Copilot Studio / Foundry agent / VS Code / Claude Desktop │
│   ┌──────────┐    ┌──────────┐                            │
│   │ client 1 │    │ client 2 │   (un client per server)   │
│   └────┬─────┘    └────┬─────┘                            │
└────────┼───────────────┼──────────────────────────────────┘
         │ JSON-RPC 2.0  │
   stdio │               │ Streamable HTTP (POST/GET pe un singur endpoint, ex. /mcp)
         ▼               ▼
  ┌────────────┐   ┌──────────────────────────┐
  │ MCP server │   │ MCP server RCM (C#)      │──▶ Dataverse Web API (app identity, Read only)
  │ local      │   │ tool: search_candidates  │
  └────────────┘   └──────────────────────────┘
```

| Concept | Ce este | Exemplu |
|---|---|---|
| **Host** | Aplicația utilizatorului care rulează LLM-ul | Copilot Studio, Foundry, VS Code |
| **Client** | Componenta din host care vorbește cu **un** server | conexiunea MCP din Copilot Studio |
| **Server** | Expune capabilități | `RecruitmentCrm.McpServer` |
| **Tools** | Funcții apelabile de model (*model-controlled*) | `search_candidates` |
| **Resources** | Date citibile identificate prin URI (*application-controlled*) | `rcm://jobopenings/open` |
| **Prompts** | Șabloane de prompt alese de utilizator (*user-controlled*) | „Rezumat candidat” |

Ciclul: `initialize` (negociere versiune protocol + capabilities) → `tools/list` → `tools/call` → rezultat (`content`, opțional `structuredContent`, `isError`).

**Transporturi**:
- **stdio**: serverul rulează ca proces local pornit de host; comunicare pe stdin/stdout. Simplu, fără rețea; nu e potrivit pentru Copilot Studio/Foundry (cloud).
- **Streamable HTTP**: server la distanță, un endpoint HTTP (POST pentru mesaje, răspuns JSON sau stream SSE; GET opțional pentru notificări). Înlocuiește vechiul transport **HTTP+SSE** (deprecated). **Copilot Studio cere Streamable HTTP** (verifică în documentație).

**Tool annotations** (`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`) sunt **indicii** pentru host (ex. să ceară confirmare), **nu** control de securitate.

### 1.4 Autentificare și autorizare

Două „hop”-uri distincte:

```
 Client MCP ──(1) auth către MCP server──▶ MCP server ──(2) auth către Dataverse──▶ Dataverse
```

1. **Client → server**: specificația MCP definește autorizare bazată pe **OAuth 2.1** pentru transportul HTTP: serverul MCP este *resource server*, publică *Protected Resource Metadata*, validează **audience**-ul tokenului (tokenul trebuie emis pentru serverul MCP, nu pentru altă resursă). Alternativ, în scenarii simple: **API key** în header (suportat de Copilot Studio și Foundry). **Nu face token passthrough** (nu trimite mai departe la Dataverse tokenul primit de la client).
2. **Server → Dataverse**:
   - **App-only** (azi): app registration `rcm-mcp-reader` + application user cu rol custom `RCM MCP Reader` (doar **Read** pe `rcm_candidate`). Toți utilizatorii agentului văd aceleași date → potrivit doar pentru date necritice sau dacă serverul aplică propriile reguli.
   - **On-behalf-of (OBO)**: serverul schimbă tokenul utilizatorului (audience = MCP server) într-un token Dataverse delegat → se aplică securitatea utilizatorului. Mai complex, dar corect pentru date sensibile (extensie opțională).
   - În Azure: **Managed Identity** în loc de secret (application user creat pe Application ID-ul identității).

**Autorizarea tools**:
- Expune doar tools necesare; **read-only by design** (serverul nu are cod de scriere, iar identitatea nu are privilegii de scriere — două niveluri).
- Pentru tools de scriere: **aprobare umană** (Foundry: `require_approval`; Copilot Studio: confirmare la apelul tool-ului — verifică opțiunea), rol separat, audit.
- Validează **inputurile** (lungimi, enumerări, injecție OData), limitează `top`, returnează doar coloanele necesare (minimizare date personale).
- În host, activează doar tools dorite (Copilot Studio permite on/off per tool al serverului MCP).

### 1.5 Dataverse MCP server vs MCP server custom

| | **Dataverse MCP server** (Microsoft) | **MCP server custom** (al nostru) |
|---|---|---|
| Ce oferă | Tools generice: listare/descriere tabele, interogare, căutare, creare/actualizare înregistrări (verifică lista curentă) | Exact tools-urile de business pe care le scrii (`search_candidates`) |
| Activare | PPAC → environment → Settings → Features → permite clienți MCP (Copilot Studio implicit; alți clienți se adaugă explicit) — verifică denumirea | Găzduire proprie (App Service, Container Apps, Functions) |
| Identitate | Utilizatorul autentificat (securitatea Dataverse se aplică) | Ce alegi tu: app-only, OBO, MI |
| Control | Suprafață mare (inclusiv scriere) → dezactivează tools nedorite, DLP | Suprafață minimă, logică și validare proprii |
| Efort | Zero cod | Cod + hosting + securitate |
| Status | Preview / GA în funcție de funcționalitate și client — **verifică în documentație**; consumul din clienți non-Microsoft poate fi taxat | — |

Regula: pentru acces ad-hoc la date cu securitatea utilizatorului → Dataverse MCP server; pentru operații de business controlate, agregări, combinare cu alte sisteme → server custom.

### 1.6 Copilot Studio vs Microsoft Foundry

| Criteriu | Copilot Studio | Microsoft Foundry |
|---|---|---|
| Persona | Maker / fusion team / pro-dev | Pro-dev / AI engineer |
| Mod de lucru | SaaS low-code, designer vizual, topics | Cod (SDK Python/C#/JS/Java, REST) + portal |
| Modele | Gestionate de platformă (alegere limitată) | Catalog larg (OpenAI, open-source, parteneri), fine-tuning, deployment types |
| Date / tools | Peste 1.000 de conectori Power Platform, knowledge Dataverse/SharePoint, agent flows, MCP | Azure AI Search, OpenAPI, Functions, MCP, code interpreter, orice cod |
| Canale | Teams, M365 Copilot, web, Direct Line out-of-the-box | Le construiești tu (sau publici spre M365/Teams prin integrare — verifică) |
| Guvernanță | DLP Power Platform, Managed Environments, ALM prin soluții | Azure RBAC, Azure Policy, networking privat, evaluations, tracing |
| ALM | Soluții Dataverse | IaC (Bicep/Terraform) + cod în Git |
| Facturare | Licențe / Copilot Credits | Consum Azure (tokens, resurse) |
| Când | Agent pentru utilizatori de business peste date M365/Dataverse | Logică AI complexă, control fin al modelului, evaluare, scenarii multi-agent |

Ele se **combină**: un agent Foundry poate fi conectat ca agent în Copilot Studio, iar ambele pot consuma același MCP server.

---

## 2. Setări și instalări

### 2.1 Unelte

```powershell
dotnet --list-sdks                           # 10.0.x
node --version                               # v22+ (pentru npx @modelcontextprotocol/inspector)
winget install Microsoft.devtunnel           # Dev tunnels CLI
devtunnel user login                         # cont Microsoft / Entra
dotnet new install Microsoft.Extensions.AI.Templates   # opțional: template "mcpserver" (verifică numele)
```

### 2.2 Identitate de aplicație read-only pentru Dataverse

1. Entra ID → **App registrations → New** → `rcm-mcp-reader` (single tenant) → Register → **Client secret** (expirare scurtă; în Azure vei folosi Managed Identity).
2. make.powerapps.com → `RCM-DEV` → Solutions → `RecruitmentCRM` → **New → Security → Security role** → `RCM MCP Reader`:
   - Tab *Custom Entities*: **Candidat (rcm_candidate) → Read: Organization** (sau Business Unit). Nimic altceva (fără Create/Write/Delete/Append/Assign/Share).
   - Dacă primești erori de privilegii la interogare, adaugă doar privilegiile minime raportate în mesaj (notează-le).
3. PPAC → `RCM-DEV` → **Application users → New app user** → `rcm-mcp-reader` → BU rădăcină → rol **RCM MCP Reader** (doar acesta).
4. **De ce**: chiar dacă cineva ar adăuga cod de scriere în server sau ar abuza tool-ul, Dataverse refuză orice altceva decât citirea candidaților.
5. **Verificare** cu Postman (colecția din Ziua 5, grant type *Client Credentials*, scope `https://<org-dev>.crm4.dynamics.com/.default`): `GET .../api/data/v9.2/rcm_candidates?$top=1` → 200; `PATCH` pe un candidat → **403** (`prvWritercm_candidate`).

### 2.3 Microsoft Foundry

1. https://ai.azure.com → **Create project** (sau *Create new* → *Microsoft Foundry resource*) → Project name `rcm-agents`, resource nou `rcm-foundry-<sufix>`, resource group `rg-rcm-ai`, regiune **Sweden Central** sau altă regiune UE cu modelele dorite (verifică disponibilitatea).
2. **Models + endpoints → Deploy model → Deploy base model** → alege un model de chat cu tool calling → Deployment name `gpt-chat` → Deployment type **Data Zone Standard** (EU) dacă e disponibil, altfel Global Standard → quota TPM mică (ex. 10–30K).
3. **RBAC**: pe proiect/resource, contul tău are *Azure AI User* (sau rolul indicat de portal pentru construirea agenților). Pentru aplicații, folosește managed identity cu același rol.
4. Verificare: în **Playground → Chat**, modelul `gpt-chat` răspunde.

### 2.4 Copilot Studio și Dataverse MCP server

- Copilot Studio: agentul din Ziua 23 are **generative orchestration** (obligatoriu pentru MCP).
- (Opțional, pentru comparație) PPAC → `RCM-DEV` → **Settings → Product → Features** → secțiunea **Dataverse Model Context Protocol** → *Allow MCP clients to interact with Dataverse MCP server* → On; în *Advanced settings* vezi lista de clienți permiși. Verifică denumirile în documentație — funcționalitatea a evoluat rapid.

---

## 3. Laborator pas cu pas (150 min)

### Pas 1 — Proiectul MCP server (15 min)

```powershell
cd c:\roweb\DynamicGit\Learn\src\ai\mcp-server
dotnet new web -n RecruitmentCrm.McpServer -f net10.0
cd RecruitmentCrm.McpServer
dotnet add package ModelContextProtocol.AspNetCore --prerelease   # verifică dacă există deja o versiune stabilă
dotnet add package Azure.Identity
dotnet user-secrets init
dotnet user-secrets set "Dataverse:ClientSecret" "<secret rcm-mcp-reader>"
dotnet user-secrets set "Mcp:ApiKey" "<o valoare aleatoare lungă>"
```

> Pachetul `ModelContextProtocol` (SDK-ul C# oficial, dezvoltat cu Microsoft) a fost mult timp **prerelease**; API-urile s-au schimbat între versiuni. Dacă un tip nu compilează, verifică README-ul pachetului și exemplele din repo-ul `modelcontextprotocol/csharp-sdk`.

`appsettings.json` (fără secrete):

```json
{
  "Logging": { "LogLevel": { "Default": "Information", "Microsoft.AspNetCore": "Warning" } },
  "Urls": "http://localhost:5080",
  "Dataverse": {
    "EnvironmentUrl": "https://<org-dev>.crm4.dynamics.com",
    "TenantId": "<tenant-id>",
    "ClientId": "<client-id rcm-mcp-reader>"
  },
  "Mcp": {
    "ApiKey": ""
  }
}
```

### Pas 2 — Codul (35 min)

`DataverseOptions.cs`:

```csharp
namespace RecruitmentCrm.McpServer;

public sealed class DataverseOptions
{
    public string EnvironmentUrl { get; set; } = "";
    public string TenantId { get; set; } = "";
    public string ClientId { get; set; } = "";
    /// <summary>Doar local (user-secrets). În Azure rămâne gol și se folosește Managed Identity.</summary>
    public string? ClientSecret { get; set; }
}
```

`DataverseCandidateClient.cs`:

```csharp
using System.Net.Http.Headers;
using System.Text.Json;
using Azure.Core;
using Microsoft.Extensions.Options;

namespace RecruitmentCrm.McpServer;

public sealed record CandidateDto(string Name, string? Status, int? Score);

public sealed class DataverseCandidateClient
{
    private readonly HttpClient _http;
    private readonly TokenCredential _credential;
    private readonly string _scope;

    public DataverseCandidateClient(HttpClient http, TokenCredential credential, IOptions<DataverseOptions> options)
    {
        _http = http;
        _credential = credential;
        _scope = options.Value.EnvironmentUrl.TrimEnd('/') + "/.default";
    }

    public async Task<IReadOnlyList<CandidateDto>> SearchAsync(
        string? nameContains, int? statusValue, int? minScore, int top, CancellationToken ct)
    {
        var filters = new List<string> { "statecode eq 0" };
        if (!string.IsNullOrWhiteSpace(nameContains))
            filters.Add($"contains(rcm_name,'{EscapeODataString(nameContains)}')");
        if (statusValue is not null)
            filters.Add($"rcm_status eq {statusValue.Value}");
        if (minScore is not null)
            filters.Add($"rcm_score ge {minScore.Value}");

        var url = "rcm_candidates"
                + "?$select=rcm_name,rcm_status,rcm_score"
                + "&$filter=" + Uri.EscapeDataString(string.Join(" and ", filters))
                + "&$orderby=" + Uri.EscapeDataString("rcm_score desc")
                + "&$top=" + top;

        // Azure.Identity păstrează tokenul în cache și îl reîmprospătează automat.
        AccessToken token = await _credential.GetTokenAsync(new TokenRequestContext(new[] { _scope }), ct);

        using var request = new HttpRequestMessage(HttpMethod.Get, url);
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token.Token);
        request.Headers.Add("Prefer", "odata.include-annotations=\"OData.Community.Display.V1.FormattedValue\"");

        using HttpResponseMessage response = await _http.SendAsync(request, ct);
        if (!response.IsSuccessStatusCode)
        {
            var body = await response.Content.ReadAsStringAsync(ct);
            throw new HttpRequestException($"Dataverse a răspuns {(int)response.StatusCode}: {body}");
        }

        await using var stream = await response.Content.ReadAsStreamAsync(ct);
        using JsonDocument doc = await JsonDocument.ParseAsync(stream, cancellationToken: ct);

        var result = new List<CandidateDto>();
        foreach (JsonElement row in doc.RootElement.GetProperty("value").EnumerateArray())
        {
            string name = row.GetProperty("rcm_name").GetString() ?? "";
            string? status = row.TryGetProperty("rcm_status@OData.Community.Display.V1.FormattedValue", out var s)
                ? s.GetString() : null;
            int? score = row.TryGetProperty("rcm_score", out var sc) && sc.ValueKind == JsonValueKind.Number
                ? sc.GetInt32() : null;
            result.Add(new CandidateDto(name, status, score));
        }
        return result;
    }

    // OData: apostroful se dublează în literali string.
    private static string EscapeODataString(string value) => value.Replace("'", "''");
}
```

`CandidateTools.cs`:

```csharp
using System.ComponentModel;
using System.Text.Json;
using ModelContextProtocol.Server;

namespace RecruitmentCrm.McpServer;

[McpServerToolType]
public sealed class CandidateTools
{
    // Valorile choice rcm_status (prefix publisher 10500) – verifică în Dataverse.
    private static readonly Dictionary<string, int> StatusValues = new(StringComparer.OrdinalIgnoreCase)
    {
        ["New"] = 105000000,
        ["Screening"] = 105000001,
        ["Interview"] = 105000002,
        ["Approved"] = 105000003,
        ["Rejected"] = 105000004
    };

    private readonly DataverseCandidateClient _dataverse;
    private readonly ILogger<CandidateTools> _logger;

    public CandidateTools(DataverseCandidateClient dataverse, ILogger<CandidateTools> logger)
    {
        _dataverse = dataverse;
        _logger = logger;
    }

    [McpServerTool(Name = "search_candidates", Title = "Search candidates",
                   ReadOnly = true, Destructive = false, Idempotent = true, OpenWorld = false)]
    [Description("Caută candidați în Recruitment CRM (Dataverse) după nume, status și scor minim. " +
                 "Returnează doar nume, status și scor. Nu modifică date.")]
    public async Task<string> SearchCandidates(
        [Description("Text conținut în numele candidatului (opțional).")] string? name = null,
        [Description("Status: New, Screening, Interview, Approved sau Rejected (opțional).")] string? status = null,
        [Description("Scor minim 0-100 (opțional).")] int? minScore = null,
        [Description("Număr maxim de rezultate, 1-25. Implicit 10.")] int top = 10,
        CancellationToken cancellationToken = default)
    {
        // Validare strictă a inputurilor venite de la model.
        if (name is { Length: > 100 })
            return Error("Parametrul 'name' este prea lung (max 100 caractere).");

        int? statusValue = null;
        if (!string.IsNullOrWhiteSpace(status))
        {
            if (!StatusValues.TryGetValue(status.Trim(), out var v))
                return Error($"Status necunoscut '{status}'. Valori permise: {string.Join(", ", StatusValues.Keys)}.");
            statusValue = v;
        }

        if (minScore is < 0 or > 100)
            return Error("minScore trebuie să fie între 0 și 100.");

        top = Math.Clamp(top, 1, 25);

        _logger.LogInformation("search_candidates name={Name} status={Status} minScore={MinScore} top={Top}",
            name, status, minScore, top);

        var candidates = await _dataverse.SearchAsync(name, statusValue, minScore, top, cancellationToken);
        return JsonSerializer.Serialize(new { count = candidates.Count, candidates });
    }

    private static string Error(string message) => JsonSerializer.Serialize(new { error = message });
}
```

> Proprietățile `ReadOnly`, `Destructive`, `Idempotent`, `OpenWorld`, `Title` ale atributului `[McpServerTool]` mapează pe *tool annotations*. Dacă versiunea ta de SDK nu le are, elimină-le — sunt doar indicii. Pentru erori poți folosi și `throw new McpException(...)`, care produce un rezultat cu `isError: true` (verifică comportamentul în versiunea ta).

`Program.cs`:

```csharp
using System.Security.Cryptography;
using System.Text;
using Azure.Core;
using Azure.Identity;
using Microsoft.Extensions.Options;
using RecruitmentCrm.McpServer;

var builder = WebApplication.CreateBuilder(args);

builder.Services.Configure<DataverseOptions>(builder.Configuration.GetSection("Dataverse"));

builder.Services.AddSingleton<TokenCredential>(sp =>
{
    var o = sp.GetRequiredService<IOptions<DataverseOptions>>().Value;
    // Local: client secret din user-secrets (identitatea rcm-mcp-reader, rol doar Read).
    // Azure: Managed Identity (fără secret) — creează application user pentru identitatea respectivă.
    return string.IsNullOrEmpty(o.ClientSecret)
        ? new ManagedIdentityCredential(ManagedIdentityId.SystemAssigned)
        : new ClientSecretCredential(o.TenantId, o.ClientId, o.ClientSecret);
});

builder.Services.AddHttpClient<DataverseCandidateClient>((sp, http) =>
{
    var o = sp.GetRequiredService<IOptions<DataverseOptions>>().Value;
    http.BaseAddress = new Uri(o.EnvironmentUrl.TrimEnd('/') + "/api/data/v9.2/");
    http.DefaultRequestHeaders.Add("OData-MaxVersion", "4.0");
    http.DefaultRequestHeaders.Add("OData-Version", "4.0");
    http.DefaultRequestHeaders.Accept.ParseAdd("application/json");
    http.Timeout = TimeSpan.FromSeconds(30);
});

builder.Services
    .AddMcpServer()
    .WithHttpTransport(options => options.Stateless = true) // Streamable HTTP, fără sesiuni pe server
    .WithTools<CandidateTools>();

var app = builder.Build();

// Protecție minimă pentru laborator: API key în header (serverul va fi expus printr-un tunnel public).
// În producție: OAuth 2.1 / Entra ID conform specificației MCP de autorizare.
var apiKey = app.Configuration["Mcp:ApiKey"];
app.Use(async (context, next) =>
{
    if (context.Request.Path.StartsWithSegments("/mcp") && !string.IsNullOrEmpty(apiKey))
    {
        var provided = context.Request.Headers["x-api-key"].ToString();
        var ok = CryptographicOperations.FixedTimeEquals(
            Encoding.UTF8.GetBytes(provided), Encoding.UTF8.GetBytes(apiKey));
        if (!ok)
        {
            context.Response.StatusCode = StatusCodes.Status401Unauthorized;
            return;
        }
    }
    await next();
});

app.MapGet("/health", () => Results.Ok("ok"));
app.MapMcp("/mcp");

app.Run();
```

> `ManagedIdentityId.SystemAssigned` există în versiunile recente `Azure.Identity`; în versiuni mai vechi folosește `new ManagedIdentityCredential()`. **Nu** folosi `DefaultAzureCredential` local fără secret: ar lua identitatea ta de developer (cu drepturi de administrator), anulând principiul least privilege.

### Pas 3 — Rulare și MCP Inspector (15 min)

```powershell
cd c:\roweb\DynamicGit\Learn\src\ai\mcp-server\RecruitmentCrm.McpServer
dotnet run
# alt terminal:
npx @modelcontextprotocol/inspector
```

1. Inspector se deschide în browser (URL afișat în consolă, cu token de sesiune).
2. **Transport Type**: *Streamable HTTP*; **URL**: `http://localhost:5080/mcp`; la *Authentication* / *Headers* adaugă `x-api-key` = valoarea din user-secrets → **Connect**.
3. Tab **Tools → List Tools** → vezi `search_candidates`, schema JSON a parametrilor și annotations (`readOnlyHint: true`).
4. **Run tool**: `{ "minScore": 80, "status": "Interview" }` → rezultat JSON.
5. Teste negative: `status = "Hired"` → mesaj de eroare; `name = "O'Brien"` → fără eroare OData (escaping); fără header → 401.
6. Verifică least privilege: modifică temporar codul să facă `PATCH` → Dataverse răspunde 403. Revino la cod.

### Pas 4 — Expunere prin dev tunnel (10 min)

```powershell
devtunnel host -p 5080 --allow-anonymous
# notează URL-ul: https://<id>-5080.<region>.devtunnels.ms
```

`--allow-anonymous` permite accesul fără login la tunnel (Copilot Studio/Foundry nu pot face login interactiv); protecția rămâne API key-ul. Oprește tunnel-ul după laborator. Testează din Inspector și cu URL-ul public.

### Pas 5 — Conectare la Copilot Studio (25 min)

**Varianta A — MCP onboarding wizard** (recomandată, verifică în portal):

1. Copilot Studio → `Recruitment Assistant` → **Tools → + Add a tool → New tool → Model Context Protocol**.
2. *Server name*: `RCM MCP Server`; *Server description*: „Caută candidați în Recruitment CRM. Doar citire.”; *Server URL*: `https://<id>-5080.<region>.devtunnels.ms/mcp`.
3. *Authentication*: **API key** → tip *Header*, nume `x-api-key` → Create → creează conexiunea introducând cheia → **Add to agent**.
4. În lista de tools a serverului vezi `search_candidates`; poți activa/dezactiva tools individuale.

**Varianta B — custom connector** (make.powerapps.com → Custom connectors → *Import an OpenAPI file* sau *Import from GitHub → Custom → MCP-Streamable-HTTP*):

```yaml
swagger: "2.0"
info:
  title: RCM MCP Server
  description: Caută candidați în Recruitment CRM. Doar citire.
  version: "1.0.0"
host: <id>-5080.<region>.devtunnels.ms
basePath: /
schemes:
  - https
paths:
  /mcp:
    post:
      summary: RCM MCP Server
      x-ms-agentic-protocol: mcp-streamable-1.0
      operationId: InvokeMCP
      responses:
        "200":
          description: Success
securityDefinitions:
  api_key:
    type: apiKey
    in: header
    name: x-api-key
security:
  - api_key: []
```

> Custom connector-ul e solution-aware → adaugă-l în `RecruitmentCRM` (cu `host` parametrizat prin env var pentru TEST — verifică suportul pentru environment variables în custom connectors). DLP: conectorul custom trebuie să fie în același grup (Business) cu ceilalți conectori ai agentului.

5. Test pane: „Arată-mi candidații în Interview cu scor de peste 80.” → activity map arată apelul MCP `search_candidates`. Compară cu tool-ul *List rows* din Ziua 23: cine aplică securitatea? (MCP-ul nostru = app-only → toți văd aceleași date!)

### Pas 6 — Agent Foundry (25 min)

1. https://ai.azure.com → proiect `rcm-agents` → **Agents → New agent**.
2. Model deployment: `gpt-chat`; Name `rcm-foundry-agent`; Instructions:

```text
Ești un asistent de recrutare. Pentru orice întrebare despre candidați folosește tool-ul MCP
search_candidates. Nu inventa date. Nu ai capacitatea de a modifica date. Răspunde concis, în română.
```

3. **Tools → Add → Model Context Protocol (MCP)** (dacă e disponibil în portal; altfel prin SDK — verifică): Server label `rcm`, Server URL `https://<id>-5080.<region>.devtunnels.ms/mcp`, header `x-api-key`, **Allowed tools**: `search_candidates`, **Require approval**: *always* pentru prima rulare (observă cererea de aprobare), apoi *never* pentru tools read-only.
4. **Playground**: „Care sunt cei mai buni 3 candidați?” → vezi apelul de tool, argumentele generate și rezultatul în panoul de detalii (tracing).
5. Opțional: adaugă **Code interpreter** și cere „Fă un grafic cu distribuția scorurilor” (datele vin prin MCP, graficul prin code interpreter).
6. Notează în `src/ai/foundry-agent/README.md`: modelul, deployment type, instrucțiunile, configurația tool-ului MCP, observații despre aprobare.

> Pentru varianta din cod, SDK-urile Foundry (ex. `Azure.AI.Projects` / `Azure.AI.Agents.Persistent` pentru .NET, `azure-ai-projects` pentru Python) definesc un tip de tool MCP cu `server_label`, `server_url`, `allowed_tools` și setări de aprobare și headere per rulare. API-ul s-a schimbat în 2025–2026 — copiază exemplul curent din documentație în `src/ai/foundry-agent` în loc să-l scrii din memorie.

### Pas 7 — Commit (5 min)

```powershell
cd c:\roweb\DynamicGit\Learn
git add src/ai/mcp-server src/ai/foundry-agent
git commit -m "Ziua 24: MCP server read-only search_candidates + agent Foundry"
```

Verifică înainte că nu ai comis secrete (`git diff --cached | Select-String -Pattern "secret|ApiKey"`). `appsettings.json` trebuie să aibă `ApiKey` gol; valorile reale stau în user-secrets.

---

## 4. Testare și verificare

- [ ] Application user `rcm-mcp-reader` are **doar** rolul `RCM MCP Reader`; un PATCH primește 403.
- [ ] `dotnet run` pornește serverul; `/health` răspunde `ok`.
- [ ] MCP Inspector listează `search_candidates` cu `readOnlyHint: true` și rulează tool-ul.
- [ ] Inputurile invalide sunt respinse; numele cu apostrof funcționează.
- [ ] Fără `x-api-key` serverul răspunde 401.
- [ ] Copilot Studio apelează tool-ul MCP prin Streamable HTTP.
- [ ] Agentul Foundry apelează tool-ul MCP; ai văzut fluxul de aprobare.
- [ ] Poți explica cele două hop-uri de autentificare și de ce nu se face token passthrough.
- [ ] Poți completa tabelul Copilot Studio vs Foundry din memorie.

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Copilot Studio nu se conectează la server | Transport SSE vechi / URL fără `/mcp` / HTTP nu HTTPS | Streamable HTTP, URL complet, tunnel HTTPS |
| Tool-ul MCP nu apare în Copilot Studio | Orchestration classic | Activează generative orchestration |
| 401 de la Dataverse | Scope greșit (`/user_impersonation` sau URL greșit) | Scope `https://<org>.crm4.dynamics.com/.default` pentru client credentials |
| 403 / *principal user is missing prvRead...* | Application user fără rol sau rol incomplet | Atribuie `RCM MCP Reader`; adaugă doar privilegiul lipsă |
| Eroare OData la nume cu apostrof | Lipsă escaping | Dublează apostroful; nu concatena input nevalidat |
| Toți utilizatorii agentului văd aceleași date | App-only auth | Acceptabil doar pentru date nesensibile; altfel OBO / Dataverse MCP server / connector cu end-user credentials |
| Compilare eșuată după update SDK MCP | API prerelease schimbat | Fixează versiunea pachetului; vezi exemplele SDK |
| Foundry: model indisponibil | Regiune / cotă | Altă regiune UE sau alt model; cere cotă |
| Inspector nu se conectează | Token de sesiune Inspector lipsă / port ocupat | Folosește URL-ul complet afișat în consolă |
| Serverul folosește identitatea ta personală | `DefaultAzureCredential` local | Client secret dedicat sau Managed Identity |

## 6. Extensii opționale

- Găzduiește serverul în **Azure Container Apps** sau **App Service** cu **Managed Identity** și application user pentru MI; elimină secretul.
- Înlocuiește API key cu **Entra ID OAuth** (serverul validează JWT cu audience `api://rcm-mcp-server`), apoi **OBO** către Dataverse pentru securitatea per utilizator.
- Adaugă o **resource** MCP `rcm://jobopenings/open` și un **prompt** „Rezumat candidat”.
- Varianta TypeScript cu `@modelcontextprotocol/sdk` (`McpServer`, `registerTool`, `StreamableHTTPServerTransport`) și compară.
- Conectează **Dataverse MCP server** în Copilot Studio și dezactivează tools de scriere; compară răspunsurile cu serverul custom.
- Configurează VS Code (GitHub Copilot, agent mode) cu `.vscode/mcp.json` pentru serverul local.

## 7. Sumar — ce trebuie reținut

- **Microsoft Foundry** (fost Azure AI Foundry): Foundry resource → projects → model deployments → **Foundry Agent Service** (instructions + model + tools: file search, code interpreter, Azure AI Search, OpenAPI, Functions, MCP). Auth Entra ID + RBAC.
- **Deployment type** influențează rezidența datelor: Global vs **Data Zone (EU)** vs regional.
- **MCP**: host → client (1:1 cu serverul) → server; primitive **tools** (model-controlled), **resources** (application-controlled), **prompts** (user-controlled); JSON-RPC 2.0.
- Transporturi: **stdio** (local) vs **Streamable HTTP** (remote, endpoint unic); HTTP+SSE e deprecated. **Copilot Studio cere Streamable HTTP** și generative orchestration.
- C#: `ModelContextProtocol.AspNetCore` → `AddMcpServer().WithHttpTransport().WithTools<T>()`, `app.MapMcp()`, tools cu `[McpServerToolType]` / `[McpServerTool]` + `[Description]`.
- Tool annotations (`readOnlyHint`, `destructiveHint`) sunt **indicii**, nu securitate. Securitatea reală = cod fără scriere + identitate fără privilegii de scriere.
- Două hop-uri: client→server (OAuth 2.1 / API key, validare audience, **fără token passthrough**) și server→Dataverse (app-only, OBO sau Managed Identity).
- **App-only** = toți utilizatorii văd aceleași date; pentru securitate per utilizator folosește **OBO**, Dataverse MCP server sau conectori cu end-user credentials.
- Least privilege: application user cu rol custom **doar Read** pe tabelele necesare; validare input, `top` limitat, coloane minime.
- Tools de scriere doar cu **aprobare umană** (Foundry `require_approval`), audit și rol dedicat.
- **Dataverse MCP server**: tools generice (inclusiv scriere), identitatea utilizatorului, activat din PPAC pe environment, clienți permiși explicit; verifică statusul preview/GA și facturarea.
- În Copilot Studio, un server MCP se adaugă prin **MCP onboarding wizard** sau **custom connector** cu `x-ms-agentic-protocol: mcp-streamable-1.0`.
- **Copilot Studio** = SaaS low-code, conectori, canale M365, DLP, ALM prin soluții; **Foundry** = pro-code, catalog de modele, evaluări, rețelistică Azure, IaC. Se pot combina.
- **MCP Inspector** (`npx @modelcontextprotocol/inspector`) e unealta standard de test pentru servere MCP.
