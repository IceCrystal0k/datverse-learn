# Test Ziua 24 — Microsoft Foundry și MCP

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-24-foundry-mcp.md](../plan-zilnic/ziua-24-foundry-mcp.md)

**Instrucțiuni:** răspunde fără documentație. La „Alege DOUĂ/TREI” sunt necesare toate variantele corecte. Seriile „Soluția îndeplinește obiectivul?” au întrebări independente.

---

## Întrebarea 1
*Tip: alegere unică*

În arhitectura MCP, ce componentă menține o conexiune 1:1 cu un MCP server și rulează în interiorul aplicației care găzduiește LLM-ul?

- A. Host
- B. Client
- C. Server
- D. Transport

## Întrebarea 2
*Tip: alegere unică (scenariu)*

Contoso vrea să conecteze un MCP server găzduit în Azure la un agent Copilot Studio. Ce transport trebuie să implementeze serverul?

- A. stdio
- B. Streamable HTTP
- C. WebSocket
- D. gRPC

## Întrebarea 3
*Tip: alegere multiplă — Alege DOUĂ*

Care DOUĂ măsuri garantează tehnic că tool-ul `search_candidates` al unui MCP server custom nu poate modifica date în Dataverse?

- A. Setezi `readOnlyHint: true` în annotations-ul tool-ului.
- B. Serverul se autentifică la Dataverse cu un application user care are un rol cu doar privilegiul Read pe tabela necesară.
- C. Scrii în descrierea tool-ului „Nu modifică date”.
- D. Codul serverului nu conține nicio operație de scriere (doar GET către Web API).
- E. Agentul are instrucțiunea „Nu modifica date”.

## Întrebarea 4
*Tip: serie — Soluția îndeplinește obiectivul? (1/3)*

Obiectiv: un MCP server folosit de un agent pentru recruiteri trebuie să returneze fiecărui recruiter doar candidații la care are acces în Dataverse.

Soluție: serverul se autentifică la Dataverse cu client credentials (app-only) ale unei aplicații cu rol Read la nivel Organization.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (2/3)*

Același obiectiv.

Soluție: clientul trimite serverului un token Entra ID emis pentru serverul MCP; serverul folosește fluxul **on-behalf-of** pentru a obține un token Dataverse delegat al utilizatorului.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 6
*Tip: serie — Soluția îndeplinește obiectivul? (3/3)*

Același obiectiv.

Soluție: serverul primește tokenul utilizatorului (audience = serverul MCP) și îl trimite neschimbat în header-ul `Authorization` către Dataverse.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 7
*Tip: completare (hotspot) — C#*

Completează configurarea unui MCP server ASP.NET Core:

```csharp
builder.Services
    .AddMcpServer()
    .[1]()
    .WithTools<CandidateTools>();

var app = builder.Build();
app.[2]("/mcp");

[[3]]
public sealed class CandidateTools { /* ... */ }
```

[1]: `WithStdioServerTransport` · `WithHttpTransport` · `AddSignalR` · `WithSseClient`
[2]: `MapControllers` · `MapMcp` · `MapHub` · `UseMcp`
[3]: `McpServerToolType` · `ApiController` · `McpClient` · `Tool`

## Întrebarea 8
*Tip: alegere unică (scenariu)*

Fabrikam are nevoie de un agent cu un model fine-tuned, evaluări automate ale calității răspunsurilor, rețea privată în Azure și infrastructură definită în Bicep. Utilizatorii sunt dezvoltatori interni. Ce platformă recomanzi ca bază?

- A. Copilot Studio
- B. Microsoft Foundry
- C. Power Automate desktop flows
- D. Model-driven app cu JavaScript

## Întrebarea 9
*Tip: Da/Nu pentru 3 afirmații*

1. Dataverse MCP server (Microsoft) aplică securitatea Dataverse a utilizatorului autentificat.
2. Dataverse MCP server expune numai tools de citire.
3. Un client MCP non-Microsoft trebuie permis explicit în setările environment-ului pentru a folosi Dataverse MCP server.

## Întrebarea 10
*Tip: ordonare pași*

Ordonează pașii pentru a testa local și a conecta un MCP server custom la Copilot Studio (5 pași):

- A. Adaugi serverul în Copilot Studio prin *Model Context Protocol* (URL + autentificare).
- B. Rulezi serverul local (`dotnet run`).
- C. Expui serverul prin HTTPS (dev tunnel).
- D. Verifici tools cu MCP Inspector pe `http://localhost:5080/mcp`.
- E. Testezi în test pane și verifici apelul tool-ului.

## Întrebarea 11
*Tip: alegere unică*

În Microsoft Foundry, ce determină în principal dacă procesarea promptului rămâne în Uniunea Europeană?

- A. Numele proiectului
- B. Deployment type-ul modelului (ex. Data Zone Standard EU vs Global Standard)
- C. Limbajul SDK-ului
- D. Numărul de tools ale agentului

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ*

Ce DOUĂ primitive MCP sunt descrise corect?

- A. **Tools** — funcții pe care modelul decide să le apeleze.
- B. **Resources** — funcții care modifică întotdeauna date.
- C. **Prompts** — șabloane de prompt expuse de server, alese de utilizator.
- D. **Prompts** — instrucțiunile de sistem ale host-ului, ascunse serverului.

## Întrebarea 13
*Tip: alegere unică (scenariu)*

Un agent Foundry primește un tool MCP care poate trimite emailuri candidaților. Echipa vrea ca fiecare apel să fie confirmat de un om. Ce configurezi?

- A. `allowed_tools` gol
- B. Setarea de aprobare a tool-ului MCP pe „always” (require approval)
- C. `readOnlyHint: true`
- D. Un deployment type Provisioned

## Întrebarea 14
*Tip: completare (hotspot) — OpenAPI custom connector*

Completează definiția unui custom connector pentru un MCP server în Copilot Studio:

```yaml
paths:
  /mcp:
    [1]:
      summary: RCM MCP Server
      x-ms-agentic-protocol: [2]
      operationId: InvokeMCP
```

[1]: `get` · `post` · `put` · `patch`
[2]: `mcp-streamable-1.0` · `mcp-sse-1.0` · `mcp-stdio` · `openapi-3.0`

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** Clientul trăiește în host și are o conexiune dedicată cu un server. Host-ul e aplicația (Copilot Studio, VS Code); serverul expune capabilități; transportul e mecanismul de comunicare.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: B.** Serverele la distanță folosesc Streamable HTTP, iar Copilot Studio îl cere. stdio e pentru procese locale; WebSocket și gRPC nu sunt transporturi standard MCP.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: B și D.** Lipsa codului de scriere + o identitate fără privilegii de scriere sunt controale tehnice. A, C, E sunt indicii/instrucțiuni pe care modelul sau un host le poate ignora.
</details>

<details><summary>Întrebarea 4</summary>

**Nu.** App-only cu Read Organization returnează aceleași date tuturor, indiferent de utilizator.
</details>

<details><summary>Întrebarea 5</summary>

**Da.** OBO obține un token delegat Dataverse pentru utilizator, deci se aplică rolurile lui.
</details>

<details><summary>Întrebarea 6</summary>

**Nu.** Token passthrough e interzis de specificația MCP de autorizare: tokenul are audience-ul serverului MCP, nu al Dataverse (va fi respins), iar practica e nesigură.
</details>

<details><summary>Întrebarea 7</summary>

**[1] `WithHttpTransport`, [2] `MapMcp`, [3] `McpServerToolType`.** `WithStdioServerTransport` e pentru servere locale stdio; `MapMcp` expune endpoint-ul Streamable HTTP; `[McpServerToolType]` marchează clasa cu metode `[McpServerTool]`.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.** Fine-tuning, evaluări, rețea privată și IaC sunt puncte forte Foundry. Copilot Studio e SaaS low-code orientat spre makeri și canale M365.
</details>

<details><summary>Întrebarea 9</summary>

1. **Da** — rulează în contextul utilizatorului.
2. **Nu** — include și tools de creare/actualizare (de aceea trebuie guvernat: dezactivezi tools nedorite, DLP).
3. **Da** — clienții permiși se configurează în setările environment-ului (verifică interfața curentă).
</details>

<details><summary>Întrebarea 10</summary>

**Ordine: B → D → C → A → E.**
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.** Deployment type-ul (Global, Data Zone, Standard regional) determină unde poate fi procesată cererea.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A și C.** Resources sunt date citibile (nu funcții care modifică); prompts sunt șabloane expuse de server, alese de utilizator.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.** Aprobarea umană pe tool-ul MCP oprește execuția până la confirmare. A ar dezactiva toate tools; C e doar un indiciu și ar fi fals; D nu are legătură.
</details>

<details><summary>Întrebarea 14</summary>

**[1] `post`, [2] `mcp-streamable-1.0`.** Mesajele JSON-RPC se trimit prin POST, iar extensia `x-ms-agentic-protocol: mcp-streamable-1.0` indică platformei că operația este un endpoint MCP Streamable HTTP.
</details>
