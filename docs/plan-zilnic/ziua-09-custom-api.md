# Ziua 09 — Custom API

> Săptămâna 2 · ~5,5 h · Traseu Microsoft Learn: *Extend Dataverse with code and Azure compute* — modulul despre Custom APIs (*Create and use Custom APIs*) · Test: [ziua-09-test.md](../teste/ziua-09-test.md)

## Obiectivele zilei

1. Alegi corect între **Custom API**, **Custom Process Action** (clasic) și **plugin pe un mesaj standard**.
2. Cunoști câmpurile tabelei `customapi`: `UniqueName`, `BindingType`, `BoundEntityLogicalName`, `IsFunction`, `IsPrivate`, `AllowedCustomProcessingStepType`, `ExecutePrivilegeName`, `PluginTypeId`. Știi care **nu se mai pot modifica** după creare.
3. Definești **request parameters** și **response properties**, cu tipurile corecte.
4. Creezi `rcm_ApproveApplication` (input `ApplicationId` Guid, output `ApprovalStatus` string) din **maker portal** și știi să-l creezi și din **cod** sau din **PRT**.
5. Implementezi pluginul care rulează în **MainOperation** (stage 30). Nu are nevoie de step.
6. Invoci API-ul din **Web API**, din **SDK** (`OrganizationRequest`) și din **Power Automate** (*Perform an unbound action*). Pregătești invocarea din JavaScript (Ziua 12).

## Prerechizite (ce trebuie să existe din zilele anterioare)

| Element | Din ziua | Verificare |
|---|---|---|
| Tabelele `rcm_application` (cu `rcm_candidateid`, `rcm_jobopeningid`, `rcm_stage`, `rcm_approvalstatus`) și `rcm_approvalrequest` (cu `rcm_applicationid`, `rcm_comments`) | 02 | Solution → Tables |
| Choice `rcm_approvalstatus`: Pending = 105000000, Approved = 105000001, Rejected = 105000002 | 02 | **verifică valorile reale** și ajustează constantele |
| Proiectul `RecruitmentCrm.Plugins` înregistrat în RCM-DEV | 06–07 | PRT |
| `RecruitmentCrm.SdkConsole` cu conexiune funcțională | 08 | `dotnet run -- whoami` |
| Postman (sau alt client) cu token pentru Web API | 05 | un `GET WhoAmI` reușit |
| Câteva aplicații cu status *Pending* | 03 | view în app |

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Custom API vs alternative, metadate, tipuri, binding, function vs action, securitate |
| Laborator | 150 min | Plugin, definire API (portal + cod), invocare Web API / SDK / Power Automate |
| Testare + întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-09-test.md) |
| Recapitulare | 30 min | Sumar, commit |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

În documentația Dataverse (*Developer → Custom APIs*):

- **Create and use Custom APIs**;
- **Compare Custom Process Action and Custom API**;
- **Create a Custom API using the maker portal / with code / with solution files / with PRT**;
- **Custom API tables** (CustomAPI, CustomAPIRequestParameter, CustomAPIResponseProperty);
- **Write a plug-in for a Custom API**;
- **Use a Custom API** (Web API, SDK, Power Automate).

Pe Learn: modulul despre Custom APIs din *Extend Dataverse with code and Azure compute*.

### 1.2 Ce este un Custom API

Un **mesaj nou** în Dataverse, definit de tine prin date (înregistrări în tabele de metadate). Logica e implementată de un plugin. După creare:

- apare automat în **Web API** (ca *action* sau *function* OData) și în metadatele `$metadata`;
- se poate apela din **SDK** cu `OrganizationRequest`;
- apare în **Power Automate** (conectorul Dataverse: *Perform an unbound/bound action*);
- se poate apela din **JavaScript** (`Xrm.WebApi.online.execute`), din **PCF**, din **code apps**;
- poate primi **pluginuri suplimentare** (pre/post), dacă îi permiți asta.

```
POST /api/data/v9.2/rcm_ApproveApplication   { "ApplicationId": "..." }
        │
        ▼
 ┌──────────────── pipeline pentru mesajul rcm_ApproveApplication ───────────────┐
 │ Stage 10 PreValidation  ← pluginuri ale altora (dacă AllowedCustomProcessing   │
 │ Stage 20 PreOperation     StepType = SyncAndAsync)                             │
 │ Stage 30 MAIN OPERATION ← pluginul TĂU (PluginTypeId pe customapi) – fără step │
 │ Stage 40 PostOperation  ← sync/async (în funcție de AllowedCustomProcessing…) │
 └────────────────────────────────────────────────────────────────────────────────┘
        │
        ▼
 200 OK  { "ApprovalStatus": "Approved" }
```

### 1.3 Custom API vs Custom Process Action vs plugin pe mesaj standard

| Criteriu | **Custom API** | **Custom Process Action** (clasic) | **Plugin pe mesaj standard** (Create/Update...) |
|---|---|---|---|
| Ce definește | un mesaj nou, ca date (`customapi`) | un mesaj nou, ca proces (workflow clasic de tip Action) | nimic nou: reacționează la un mesaj existent |
| Logica principală | plugin în **MainOperation** | pașii workflow-ului (no-code) + pluginuri pe mesaj | plugin în Pre/Post |
| **Function** (GET, fără efecte) | ✅ `IsFunction` | ❌ doar action | — |
| **Private** (ascuns din metadate) | ✅ `IsPrivate` | ❌ | — |
| Binding | Global, Entity, **EntityCollection** | Global, Entity | — |
| Control asupra pluginurilor altora | ✅ `AllowedCustomProcessingStepType` (None / AsyncOnly / SyncAndAsync) | ❌ | — |
| Privilegiu de execuție dedicat | ✅ `ExecutePrivilegeName` | ❌ | — |
| Localizare nume/descriere | ✅ | limitat | — |
| Recomandare Microsoft | **varianta preferată pentru API-uri noi scrise de developeri** | când logica e no-code sau pentru compatibilitate | când vrei să intervii în operații standard |

**Regulă de decizie pentru examen:**

- „Vreau o operație de business reutilizabilă (*ApproveApplication*), apelabilă din flow, JS, aplicații externe, cu logică în C#” → **Custom API**.
- „Când se salvează X, verifică/modifică Y” → **plugin pe Create/Update**.
- „Un analist vrea să construiască logica fără cod, ca mesaj apelabil” → **Custom Process Action**. Alternativa modernă: un flow instant apelat prin HTTP sau un child flow.

### 1.4 Tabela `customapi` — câmpurile

| Câmp (display / logical) | Valori | Modificabil după creare? | Notă |
|---|---|---|---|
| **Unique Name** (`uniquename`) | `rcm_ApproveApplication` | ❌ | include **prefixul publisher-ului**; devine numele mesajului |
| Name (`name`) | text | ✅ | nume prietenos |
| Display Name / Description | text localizabil | ✅ | apar în Power Automate |
| **Binding Type** (`bindingtype`) | 0 = **Global**, 1 = **Entity**, 2 = **EntityCollection** | ❌ | Entity → primește `Target` (EntityReference) |
| **Bound Entity Logical Name** (`boundentitylogicalname`) | ex. `rcm_application` | ❌ | obligatoriu la Entity / EntityCollection |
| **Is Function** (`isfunction`) | da/nu | ❌ | function = **GET**, fără efecte secundare; trebuie să aibă cel puțin un response property |
| **Is Private** (`isprivate`) | da/nu | ✅ | ascuns din `$metadata` / Power Automate; tot apelabil de cine știe numele |
| **Allowed Custom Processing Step Type** (`allowedcustomprocessingsteptype`) | 0 = **None**, 1 = **Async Only**, 2 = **Sync and Async** | ❌ | cine (altcineva) poate înregistra step-uri pe mesaj |
| **Execute Privilege Name** (`executeprivilegename`) | ex. un privilegiu existent `prv...` | ✅ | apelantul trebuie să aibă privilegiul |
| **Plugin Type** (`plugintypeid`) | lookup `plugintype` | ✅ | clasa care implementează logica; poate fi goală temporar (API fără logică) |
| Workflow SDK Step Enabled (`workflowsdkstepenabled`) | da/nu | ❌ | permite folosirea ca pas în workflow-uri clasice (verifică) |

> Ce e marcat ❌ nu se poate schimba. Trebuie să ștergi și să recreezi API-ul. La fel pentru request parameters și response properties: tipul, unique name-ul și `IsOptional` sunt imutabile. Proiectează înainte.

### 1.5 Request parameters și response properties

**`customapirequestparameter`**: `uniquename` (fără prefix, ex. `ApplicationId`), `name`, `displayname`, `description`, `type`, `isoptional`, `logicalentityname` (pentru Entity/EntityReference), `customapiid`.

**`customapiresponseproperty`**: aceleași câmpuri, minus `isoptional`.

| Cod `type` | Tip | Tip .NET în `InputParameters`/`OutputParameters` |
|---|---|---|
| 0 | Boolean | `bool` |
| 1 | DateTime | `DateTime` |
| 2 | Decimal | `decimal` |
| 3 | Entity | `Entity` |
| 4 | EntityCollection | `EntityCollection` |
| 5 | EntityReference | `EntityReference` |
| 6 | Float | `double` |
| 7 | Integer | `int` |
| 8 | Money | `Money` |
| 9 | Picklist | `OptionSetValue` |
| 10 | String | `string` |
| 11 | StringArray | `string[]` |
| 12 | Guid | `Guid` |

> Pentru `rcm_ApproveApplication`: request `ApplicationId` = **Guid (12)**, obligatoriu; response `ApprovalStatus` = **String (10)**.
>
> **Design alternativ (bound):** `BindingType = Entity`, `BoundEntityLogicalName = rcm_application`. Atunci nu mai ai nevoie de `ApplicationId`: înregistrarea vine în `InputParameters["Target"]` ca `EntityReference`. Apelul Web API devine `POST /rcm_applications(<id>)/Microsoft.Dynamics.CRM.rcm_ApproveApplication`. Am păstrat varianta globală, conform convențiilor din README. Bound este o alegere la fel de bună și apare des la examen.

### 1.6 Action vs Function în Web API

| | Action (`IsFunction = false`) | Function (`IsFunction = true`) |
|---|---|---|
| Verb HTTP | **POST** | **GET** |
| Parametri | în body JSON | în URL: `rcm_Fn(P1=@p1)?@p1=...` |
| Efecte secundare | permise | **nu** (doar citire) |
| Power Automate | *Perform an unbound/bound action* | nu apare ca acțiune (verifică) |

### 1.7 Securitate

- Pluginul Custom API rulează în **contextul apelantului**: `context.UserId` = utilizatorul care a apelat. `PluginUserService` respectă rolurile lui. Dacă utilizatorul nu are *Write* pe `rcm_application`, update-ul din plugin eșuează. E un comportament bun.
- `ExecutePrivilegeName` blochează **chiar și apelul** pentru cine nu are privilegiul. Platforma nu permite privilegii complet custom, așa că se folosește de obicei privilegiul unei tabele dedicate (de ex. *Write* pe o tabelă „marker”). Verifică documentația pentru recomandarea curentă.
- `IsPrivate = true` **nu** e un mecanism de securitate. Doar ascunde API-ul din metadate. Folosește-l pentru API-uri interne pe care nu vrei să le susții public.

---

## 2. Setări și instalări

| Ce | Cum | De ce | Verificare |
|---|---|---|---|
| Nicio instalare nouă | — | folosești proiectele din Ziua 6–8 | — |
| Soluția `RecruitmentCRM` ca **preferred solution** | make.powerapps.com → Solutions → *Set preferred solution* | înregistrările `customapi` create din portal intră direct în soluție | bannerul „Preferred solution: Recruitment CRM” |
| (Opțional) Power Automate cu conexiune Dataverse | make.powerautomate.com → Connections | testul din pasul 8 | conexiunea e *Connected* |
| Postman: environment cu `url` și token | din Ziua 5 | invocare Web API | `GET {{url}}/api/data/v9.2/WhoAmI` → 200 |

> **Cache de metadate:** după crearea sau modificarea unui Custom API, Web API și Power Automate pot avea nevoie de câteva minute ca să-l vadă. Uneori ajută reîmprospătarea conexiunii în flow. Nu te grăbi să concluzionezi că ai greșit.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Pluginul `ApproveApplicationApi` (30 min)

```csharp
// src/plugins/RecruitmentCrm.Plugins/CustomApis/ApproveApplicationApi.cs
using System;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Query;

namespace RecruitmentCrm.Plugins.CustomApis
{
    /// <summary>
    /// Implementarea Custom API rcm_ApproveApplication (MainOperation, stage 30).
    /// Se leagă prin câmpul PluginTypeId al înregistrării customapi – NU are step.
    /// Input:  ApplicationId (Guid, obligatoriu)
    /// Output: ApprovalStatus (String): "Approved" | "AlreadyApproved"
    /// </summary>
    public class ApproveApplicationApi : PluginBase
    {
        public const string MessageName = "rcm_ApproveApplication";
        public const string InApplicationId = "ApplicationId";
        public const string OutApprovalStatus = "ApprovalStatus";

        private const int ApprovalPending = 105000000;
        private const int ApprovalApproved = 105000001;
        private const int ApprovalRejected = 105000002;
        private const int CandidateApproved = 105000003;

        public ApproveApplicationApi(string unsecureConfiguration, string secureConfiguration)
            : base(typeof(ApproveApplicationApi)) { }

        public ApproveApplicationApi() : base(typeof(ApproveApplicationApi)) { }

        protected override void ExecuteDataversePlugin(ILocalPluginContext localContext)
        {
            var ctx = localContext.PluginExecutionContext;

            if (!string.Equals(ctx.MessageName, MessageName, StringComparison.OrdinalIgnoreCase))
                throw new InvalidPluginExecutionException($"ApproveApplicationApi a fost apelat pentru mesajul greșit: {ctx.MessageName}");

            if (!ctx.InputParameters.Contains(InApplicationId) || !(ctx.InputParameters[InApplicationId] is Guid applicationId)
                || applicationId == Guid.Empty)
                throw new InvalidPluginExecutionException("Parametrul ApplicationId este obligatoriu.");

            localContext.Trace($"Aprobare aplicație {applicationId} de către {ctx.UserId} (Stage {ctx.Stage}, Depth {ctx.Depth})");

            // Serviciul rulează cu identitatea apelantului → se respectă securitatea
            IOrganizationService service = localContext.PluginUserService;

            Entity application = service.Retrieve("rcm_application", applicationId,
                new ColumnSet("rcm_approvalstatus", "rcm_candidateid"));

            int current = application.GetAttributeValue<OptionSetValue>("rcm_approvalstatus")?.Value ?? ApprovalPending;
            string result;

            switch (current)
            {
                case ApprovalApproved:
                    result = "AlreadyApproved";
                    localContext.Trace("Aplicația era deja aprobată – operație idempotentă, nu modific nimic.");
                    break;

                case ApprovalRejected:
                    throw new InvalidPluginExecutionException("Aplicația a fost respinsă și nu mai poate fi aprobată.");

                default:
                    service.Update(new Entity("rcm_application", applicationId)
                    {
                        ["rcm_approvalstatus"] = new OptionSetValue(ApprovalApproved)
                    });

                    var candidateRef = application.GetAttributeValue<EntityReference>("rcm_candidateid");
                    if (candidateRef != null)
                    {
                        service.Update(new Entity(candidateRef.LogicalName, candidateRef.Id)
                        {
                            ["rcm_status"] = new OptionSetValue(CandidateApproved)
                        });
                    }

                    service.Create(new Entity("rcm_approvalrequest")
                    {
                        ["rcm_applicationid"] = new EntityReference("rcm_application", applicationId),
                        ["rcm_comments"] = $"Aprobat prin Custom API la {DateTime.UtcNow:u} (UserId {ctx.UserId})."
                    });

                    result = "Approved";
                    break;
            }

            ctx.OutputParameters[OutApprovalStatus] = result;   // numele = uniquename-ul response property
            localContext.Trace($"ApprovalStatus = {result}");
        }
    }
}
```

**Puncte de reținut:**

- MainOperation rulează **în tranzacție**. Dacă `Create` pe `rcm_approvalrequest` eșuează, se anulează și update-urile.
- `OutputParameters[...]` trebuie să folosească **exact** unique name-ul response property-ului și tipul declarat (`string`).
- Operația e **idempotentă**: un al doilea apel întoarce `AlreadyApproved` fără efecte. Contează pentru retry-uri din flow-uri și integrări (Ziua 19).
- `Retrieve` aici este justificat: un Custom API global nu are images.

### Pasul 2 — Build și update assembly (10 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\plugins\RecruitmentCrm.Plugins
# incrementează build/revision (ex. 1.0.2.0)
dotnet build -c Debug
```

În PRT: assembly → *Update* → bifează noua clasă `ApproveApplicationApi` → *Update Selected Plugins*. Clasa apare ca **plugin type**. **Nu** înregistra niciun step pe ea.

### Pasul 3 — Creează Custom API din maker portal (25 min)

1. make.powerapps.com → *Solutions* → `RecruitmentCRM` → **New → More → Other → Custom API**. Se deschide un formular model-driven clasic.
2. Completează:

| Câmp | Valoare |
|---|---|
| Unique Name | `rcm_ApproveApplication` |
| Name | `ApproveApplication` |
| Display Name | `Aprobă aplicația` |
| Description | `Aprobă o aplicație și actualizează candidatul` |
| Binding Type | **Global** |
| Bound Entity Logical Name | (gol) |
| Is Function | **No** |
| Is Private | **No** |
| Allowed Custom Processing Step Type | **Sync and Async** |
| Execute Privilege Name | (gol deocamdată) |
| Plugin Type | `RecruitmentCrm.Plugins.CustomApis.ApproveApplicationApi` |

3. *Save*.
4. În soluție: **New → More → Other → Custom API Request Parameter**:

| Câmp | Valoare |
|---|---|
| Custom API | `rcm_ApproveApplication` |
| Unique Name | `ApplicationId` |
| Name | `ApplicationId` |
| Display Name | `Id aplicație` |
| Type | **Guid** |
| Is Optional | **No** |

5. **New → More → Other → Custom API Response Property**:

| Câmp | Valoare |
|---|---|
| Custom API | `rcm_ApproveApplication` |
| Unique Name | `ApprovalStatus` |
| Name | `ApprovalStatus` |
| Display Name | `Status aprobare` |
| Type | **String** |

6. Verifică în soluție: apar 3 componente (Custom API, Request Parameter, Response Property). Verifică și assembly-ul. Dacă nu e deja, adaugă-l (*Add existing → Plug-in assembly*).

> **De ce Sync and Async?** Permite altor echipe să adauge validări sau notificări pe mesajul tău (de ex. un step PostOperation async care trimite email). Alege **None** când API-ul face ceva sensibil și nu vrei ca altcineva să intervină sincron în tranzacția lui. Atenție: valoarea nu se mai poate schimba.

### Pasul 4 — Verifică metadatele (5 min)

Browser sau Postman:

```http
GET {{url}}/api/data/v9.2/$metadata#rcm_ApproveApplication
```

Mai simplu: caută în `$metadata` (XML mare) `Action Name="rcm_ApproveApplication"`:

```xml
<Action Name="rcm_ApproveApplication">
  <Parameter Name="ApplicationId" Type="Edm.Guid" Nullable="false" />
  <ReturnType Type="mscrm.rcm_ApproveApplicationResponse" Nullable="false" />
</Action>
```

În PRT: dacă afișezi *Messages* (sau la *Register New Step*, în lista de mesaje) apare `rcm_ApproveApplication`. Platforma a creat automat `sdkmessage`.

### Pasul 5 — Invocare din Web API (15 min)

```http
POST {{url}}/api/data/v9.2/rcm_ApproveApplication
Authorization: Bearer {{token}}
Content-Type: application/json
Accept: application/json
OData-MaxVersion: 4.0
OData-Version: 4.0

{
  "ApplicationId": "00000000-0000-0000-0000-000000000000"
}
```

Înlocuiește cu Id-ul unei aplicații *Pending*. Răspuns așteptat:

```json
{
  "@odata.context": "https://<org>.crm4.dynamics.com/api/data/v9.2/$metadata#Microsoft.Dynamics.CRM.rcm_ApproveApplicationResponse",
  "ApprovalStatus": "Approved"
}
```

Teste:

| Caz | Rezultat |
|---|---|
| Aplicație Pending | 200, `Approved`; aplicația și candidatul actualizați; o `rcm_approvalrequest` nouă |
| Același Id din nou | 200, `AlreadyApproved` |
| Aplicație Rejected | 400 cu mesajul tău |
| Id inexistent | 404/400: `rcm_application With Id = ... Does Not Exist` |
| Body fără `ApplicationId` | 400 de la platformă (parametru obligatoriu), înainte de plugin |

Salvează cererea în colecția din `postman/` (fără token).

### Pasul 6 — Invocare din SDK (15 min)

Adaugă în `CandidateService` sau într-o clasă nouă:

```csharp
// src/clients/RecruitmentCrm.SdkConsole/ApplicationApi.cs
using Microsoft.PowerPlatform.Dataverse.Client;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.SdkConsole;

public sealed class ApplicationApi(ServiceClient svc)
{
    public async Task<string> ApproveAsync(Guid applicationId)
    {
        var request = new OrganizationRequest("rcm_ApproveApplication")
        {
            ["ApplicationId"] = applicationId
        };
        OrganizationResponse response = await svc.ExecuteAsync(request);
        return (string)response.Results["ApprovalStatus"];
    }
}
```

Și în `Program.cs`, un caz nou:

```csharp
case "approve":
    var status = await new ApplicationApi(svc).ApproveAsync(Guid.Parse(args[1]));
    Console.WriteLine($"ApprovalStatus: {status}");
    break;
```

```powershell
cd C:\roweb\DynamicGit\Learn\src\clients\RecruitmentCrm.SdkConsole
dotnet run -- approve <applicationId>
```

**Early-bound pentru mesaje (opțional):**

```powershell
pac modelbuilder build --outdirectory .\Model --namespace RecruitmentCrm.SdkConsole.Model `
  --entitynamesfilter "rcm_candidate;rcm_application;rcm_jobopening" `
  --generatesdkmessages --messagenamesfilter "rcm_ApproveApplication" `
  --serviceContextName RecruitmentContext
```

Se generează `rcm_ApproveApplicationRequest` / `rcm_ApproveApplicationResponse`, cu proprietăți tipate. Verifică numele opțiunilor cu `pac modelbuilder build help`.

### Pasul 7 — Varianta „din cod” a definirii API-ului (20 min)

Ca să înțelegi că un Custom API e **doar date**, creează din cod un al doilea API, de test: `rcm_GetApplicationSummary`, o **function** cu parametrul `ApplicationId` și răspunsul `Summary`. Fără plugin, ca demonstrație de metadate.

```csharp
// src/clients/RecruitmentCrm.SdkConsole/CustomApiSetup.cs
using Microsoft.PowerPlatform.Dataverse.Client;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Messages;

namespace RecruitmentCrm.SdkConsole;

public sealed class CustomApiSetup(ServiceClient svc)
{
    private const string Solution = "RecruitmentCRM";

    public async Task CreateSummaryFunctionAsync()
    {
        var api = new Entity("customapi")
        {
            ["uniquename"] = "rcm_GetApplicationSummary",
            ["name"] = "GetApplicationSummary",
            ["displayname"] = "Rezumat aplicație",
            ["description"] = "Demo: Custom API creat din cod",
            ["bindingtype"] = new OptionSetValue(0),                    // Global
            ["isfunction"] = true,                                      // GET
            ["isprivate"] = false,
            ["allowedcustomprocessingsteptype"] = new OptionSetValue(0) // None
            // ["plugintypeid"] = new EntityReference("plugintype", <id>) – de adăugat când există implementarea
        };
        Guid apiId = await CreateInSolutionAsync(api);

        await CreateInSolutionAsync(new Entity("customapirequestparameter")
        {
            ["customapiid"] = new EntityReference("customapi", apiId),
            ["uniquename"] = "ApplicationId",
            ["name"] = "ApplicationId",
            ["displayname"] = "Id aplicație",
            ["type"] = new OptionSetValue(12), // Guid
            ["isoptional"] = false
        });

        await CreateInSolutionAsync(new Entity("customapiresponseproperty")
        {
            ["customapiid"] = new EntityReference("customapi", apiId),
            ["uniquename"] = "Summary",
            ["name"] = "Summary",
            ["displayname"] = "Rezumat",
            ["type"] = new OptionSetValue(10) // String
        });

        Console.WriteLine($"Custom API creat: {apiId}");
    }

    private async Task<Guid> CreateInSolutionAsync(Entity entity)
    {
        var request = new CreateRequest { Target = entity };
        request.Parameters["SolutionUniqueName"] = Solution; // adaugă componenta direct în soluție
        var response = (CreateResponse)await svc.ExecuteAsync(request);
        return response.id;
    }
}
```

Adaugă `case "setup-api": await new CustomApiSetup(svc).CreateSummaryFunctionAsync(); break;` în `Program.cs` și rulează. Apoi:

- verifică în soluție cele 3 componente noi;
- `GET {{url}}/api/data/v9.2/rcm_GetApplicationSummary(ApplicationId=@id)?@id=<guid>` întoarce o eroare că API-ul nu are implementare (plugin type gol). Asta confirmă că mesajul există. Mesajul exact poate varia;
- **șterge** API-ul de test (*Delete from this environment*) după experiment, ca să nu rămână în soluție.

> **Alternativa PRT:** versiunile recente de PRT au *Register → Register New Custom API*, cu un formular care creează API-ul, parametrii și proprietățile dintr-un singur dialog. Încearcă-l pentru comparație.
>
> **Alternativa „solution files”:** după `pac solution unpack`, API-urile apar în folderul `customapis/` ca XML. Pot fi create și editate direct acolo, apoi împachetate. Uită-te în `src/solutions/RecruitmentCRM/customapis/` după următorul unpack.

### Pasul 8 — Invocare din Power Automate (15 min)

1. make.powerautomate.com → în soluția `RecruitmentCRM` → *New → Automation → Cloud flow → Instant* (*Manually trigger a flow*), cu un input text `ApplicationId`.
2. Adaugă acțiunea Dataverse **Perform an unbound action**.
3. *Action Name*: `rcm_ApproveApplication`. Dacă nu apare, așteaptă câteva minute (cache de metadate) sau reîncarcă designerul.
4. Câmpul `ApplicationId` apare automat. Mapează-l la input.
5. Adaugă *Compose* cu `outputs('Perform_an_unbound_action')?['body/ApprovalStatus']` (numele acțiunii poate diferi; folosește dynamic content).
6. *Test → Manually* cu un Id *Pending* → vezi `Approved`. Rulează din nou → `AlreadyApproved`.

> Un API cu **IsPrivate = Yes** nu apare în lista de acțiuni. Un API **bound** se apelează cu *Perform a bound action*.

### Pasul 9 — Pluginuri suplimentare pe mesajul tău (10 min)

Pentru că ai ales *Sync and Async*, poți înregistra un step pe mesajul `rcm_ApproveApplication`. Folosește `StageComparisonPlugin` din Ziua 6, cu config `trace`:

- PRT → *Register New Step* → Message: `rcm_ApproveApplication`, Primary Entity: *none* (API global), Stage: **PostOperation**, Sync.
- Apelează API-ul și verifică în Trace Log: `StageComparisonPlugin` la stage 40 vede `OutputParameters["ApprovalStatus"]`.
- **Șterge** step-ul după experiment.

### Pasul 10 — Pregătire pentru JavaScript (Ziua 12) (2 min)

Notează forma apelului pe care o vei folosi în Ziua 12:

```javascript
const request = {
  ApplicationId: { guid: applicationId },
  getMetadata: () => ({
    boundParameter: null,
    operationType: 0,              // 0 = Action, 1 = Function, 2 = CRUD
    operationName: "rcm_ApproveApplication",
    parameterTypes: { ApplicationId: { typeName: "Edm.Guid", structuralProperty: 1 } }
  })
};
const response = await Xrm.WebApi.online.execute(request);
const body = await response.json();   // { ApprovalStatus: "Approved" }
```

> Forma exactă pentru tipul Guid (string sau obiect `{ guid }`) se verifică în Ziua 12, în documentația `Xrm.WebApi.online.execute`.

### Pasul 11 — Export și commit (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn
pac solution export --name RecruitmentCRM --path .\out\RecruitmentCRM.zip --overwrite
pac solution unpack --zipfile .\out\RecruitmentCRM.zip --folder .\src\solutions\RecruitmentCRM --allowDelete
git add src/plugins src/clients src/solutions postman
git commit -m "Ziua 9: Custom API rcm_ApproveApplication (plugin, metadata, SDK/Web API/flow)"
```

Verifică în `src/solutions/RecruitmentCRM/customapis/rcm_ApproveApplication/` fișierele XML ale API-ului, parametrului și proprietății.

---

## 4. Testare și verificare (60 min)

- [ ] `rcm_ApproveApplication` există în soluție cu request parameter `ApplicationId` (Guid, obligatoriu) și response property `ApprovalStatus` (String).
- [ ] Plugin Type este setat. **Nu** există niciun step înregistrat pentru `ApproveApplicationApi`.
- [ ] Web API: Pending → `Approved`; repetat → `AlreadyApproved`; Rejected → 400 cu mesaj clar.
- [ ] SDK: `dotnet run -- approve <id>` întoarce statusul.
- [ ] Power Automate: *Perform an unbound action* funcționează.
- [ ] Rollback: forțează temporar o excepție după `Update` (de ex. un `throw` după prima scriere) și verifică că aplicația rămâne *Pending*. Elimină apoi codul.
- [ ] Un utilizator cu rol fără *Write* pe `rcm_application` primește eroare de privilegii (rulează din SDK cu OAuth ca acel utilizator).
- [ ] Poți explica de ce nu se mai pot schimba `BindingType`, `IsFunction`, `AllowedCustomProcessingStepType`.
- [ ] Ai șters API-ul de test `rcm_GetApplicationSummary` și step-ul de experiment.
- [ ] [Testul zilei](../teste/ziua-09-test.md) ≥ 80%.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Web API: *Resource not found for the segment 'rcm_ApproveApplication'* | cache de metadate / unique name greșit / API privat apelat cu altă formă | așteaptă, verifică `uniquename` (case-sensitive în URL) |
| Răspuns 200 fără `ApprovalStatus` | pluginul nu a setat `OutputParameters` / nume greșit | folosește exact unique name-ul proprietății |
| *The value of 'ApprovalStatus' is of incorrect type* | ai pus alt tip decât cel declarat | respectă tipul (String → `string`) |
| API-ul nu face nimic | Plugin Type gol | setează `plugintypeid` |
| Ai înregistrat și un step pe stage 30 / pluginul rulează de 2 ori | ai tratat Custom API ca pe un mesaj standard | șterge step-ul: implementarea se leagă doar prin Plugin Type |
| Nu poți schimba Binding Type / Is Function | câmpuri imutabile | șterge și recreează (atenție la dependențe, de ex. flow-uri) |
| Nu apare în Power Automate | `IsPrivate = Yes`, function, cache | verifică setările; reîncarcă |
| `KeyNotFoundException` la `InputParameters["ApplicationId"]` | parametru opțional nefurnizat / nume diferit | `Contains` + nume exact |
| Import în TEST eșuează: *plugin type not found* | soluția are Custom API, dar nu și assembly-ul | adaugă assembly-ul în aceeași soluție (sau într-o soluție dependentă importată înainte) |
| *Principal user is missing prv...* la apel | `ExecutePrivilegeName` setat și utilizatorul nu are privilegiul | acordă privilegiul prin rol |

---

## 6. Extensii opționale

1. Adaugă un parametru opțional `Comments` (String, `IsOptional = Yes`) și salvează-l în `rcm_approvalrequest.rcm_comments`. Parametrii se pot adăuga, dar nu se pot modifica.
2. Creează o variantă **bound** `rcm_ApproveApplicationBound` (Binding Type = Entity, `rcm_application`) și citește `InputParameters["Target"]` ca `EntityReference`. Apel: `POST /rcm_applications(<id>)/Microsoft.Dynamics.CRM.rcm_ApproveApplicationBound`.
3. Setează `ExecutePrivilegeName` la un privilegiu pe care doar `RCM Sales Manager` îl are (de ex. un privilegiu pe o tabelă marker dedicată). Testează cu un Recruiter.
4. **Plugin package:** într-un proiect separat (ex. `RecruitmentCrm.Plugins.Packaged`, într-un environment de test), adaugă o dependență NuGet (de ex. un pachet de validare). Construiește `.nupkg`-ul și înregistrează-l cu *Register New Package* în PRT. Leagă Custom API-ul de un tip din pachet. Observă că poți folosi dependențe fără ILMerge.
5. Implementează `rcm_GetApplicationSummary` ca function reală. Ce se întâmplă dacă încerci să faci un `Update` dintr-un plugin de function? Răspuns: e permis tehnic, dar încalcă contractul. Nu o face.

---

## 7. Sumar — ce trebuie reținut

- **Custom API** = mesaj nou definit ca date (`customapi` + `customapirequestparameter` + `customapiresponseproperty`), cu logică într-un plugin din **MainOperation (30)**, legat prin **Plugin Type**. **Fără step.**
- Preferat față de **Custom Process Action**: function (GET), private, binding EntityCollection, control asupra pluginurilor altora, privilegiu de execuție.
- **Plugin pe mesaj standard** = reacționezi la Create/Update. **Custom API** = expui o operație de business nouă.
- `UniqueName` include prefixul (`rcm_`). Parametrii **nu** au prefix (`ApplicationId`).
- **BindingType**: Global (0), Entity (1, primește `Target` ca EntityReference), EntityCollection (2). Bound entity obligatoriu la 1 și 2.
- **IsFunction** = GET, fără efecte secundare, minim un response property. Altfel e action = POST.
- **IsPrivate** ascunde API-ul din metadate. **Nu** e securitate. Securitatea vine din **ExecutePrivilegeName** + rolurile apelantului.
- **AllowedCustomProcessingStepType**: None / AsyncOnly / SyncAndAsync decide dacă alții pot înregistra step-uri pe mesaj.
- Imutabile după creare: UniqueName, BindingType, BoundEntityLogicalName, IsFunction, AllowedCustomProcessingStepType (+ tip/nume/opțional la parametri). Se recreează.
- Tipuri: Guid (12), String (10), EntityReference (5), Entity (3), Picklist (9 → `OptionSetValue`), Money (8)...
- Invocare: Web API `POST /api/data/v9.2/rcm_ApproveApplication`; SDK `new OrganizationRequest("rcm_ApproveApplication") { ["ApplicationId"] = id }`; Power Automate *Perform an unbound action*; JS `Xrm.WebApi.online.execute`.
- Pluginul rulează ca **apelantul** și în tranzacție. Excepția = 400 + rollback. Proiectează operația **idempotent**.
- Pentru ALM, adaugă în soluție **și** Custom API-ul (cu parametri și proprietăți), **și** plugin assembly-ul.
