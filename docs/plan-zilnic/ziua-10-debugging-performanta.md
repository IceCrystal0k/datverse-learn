# Ziua 10 — Plugin debugging, performanță și unit testing

> Săptămâna 2 · ~5,5 h · Traseu Microsoft Learn: *Extend Dataverse with code and Azure compute* — *Debug a plug-in*, *Tracing and logging*, *Best practices for plug-ins* · Test: [ziua-10-test.md](../teste/ziua-10-test.md)

## Obiectivele zilei

1. Folosești **Plugin Trace Log** (Off / Exception / All) și citești o intrare ca să diagnostichezi o eroare.
2. Folosești **Plugin Profiler** din PRT: instalare, profilare step, **replay în Visual Studio** cu breakpoints.
3. Cunoști **limitele sandbox-ului**: timeout de 2 minute, fără file system/registry, rețea doar HTTP/HTTPS către host-uri cu nume DNS, fără IP-uri și localhost.
4. Reproduci și repari: o excepție netratată, **recursivitate**, o operație costisitoare și un timeout.
5. Aplici regulile de **performanță**: images în loc de retrieve, `ColumnSet` minimal, filtering attributes, fără `ExecuteMultiple` în pluginuri, apeluri externe cu timeout.
6. Creezi proiectul **`src/plugins/RecruitmentCrm.Plugins.Tests`** (net462) cu teste unitare bazate pe Moq (și cunoști FakeXrmEasy, inclusiv licențierea).
7. Închei săptămâna cu **checkpoint**: mini-demo + `git tag week-2`.

## Prerechizite (ce trebuie să existe din zilele anterioare)

| Element | Din ziua | Verificare |
|---|---|---|
| `RecruitmentCrm.Plugins` cu `ValidateOfferDiscountPlugin`, `OfferChangeAuditPlugin`, `ApproveApplicationApi`, `StageComparisonPlugin` | 06–09 | `dotnet build` |
| Plug-in trace log activ | 06 | System Settings |
| Custom API `rcm_ApproveApplication` | 09 | Postman |
| Visual Studio 2022/2026 (pentru profiler/debugger) | 06 | — |
| `rcm_candidate` cu `rcm_score` (0–100) | 02 | — |

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Trace log, profiler, sandbox, recursivitate, best practices, unit testing |
| Laborator | 150 min | plugin „defect” de diagnostic, profiler + replay, fix-uri, proiect de teste |
| Testare + întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-10-test.md) |
| Recapitulare + checkpoint | 30 min | Mini-demo săptămânal, `git tag week-2` |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

În documentația Dataverse (*Developer → Plug-ins*):

- **Debug plug-ins** (*Use the Plug-in Profiler*);
- **Tracing and logging** (*Plug-in trace log*);
- **Best practices and guidance regarding plug-in and workflow development** (fiecare regulă are o pagină scurtă: evită `ExecuteMultiple` în plugin, evită `ColumnSet(true)`, `KeepAlive=false`, stateless, timeouts...);
- **Plug-in isolation, trusts, and statistics** (sandbox);
- **Access external web resources** (rețeaua din sandbox);
- **Analyze plug-in performance** / plug-in analytics în Power Platform admin center.

Pe Learn: secțiunea despre debugging din traseul *Extend Dataverse with code and Azure compute*.

### 1.2 Plugin Trace Log

| Setare (*System Settings → Customization → Enable logging to plug-in trace log*) | Ce se scrie | Când |
|---|---|---|
| **Off** | nimic | — |
| **Exception** | doar execuțiile care aruncă excepție | **producție** |
| **All** | toate execuțiile | dezvoltare și diagnostic punctual |

O intrare din `plugintracelog` conține:

| Câmp | Ce îți spune |
|---|---|
| `typename` | clasa pluginului |
| `messagename`, `primaryentity` | mesajul și tabela |
| `mode` / `operationtype` | sync/async; plugin / workflow activity |
| `depth` | adâncimea: Depth 5–8 înseamnă suspiciune de recursivitate |
| `performanceexecutionstarttime`, **`performanceexecutionduration`** | durata în ms: primul indicator de performanță |
| **`messageblock`** | ce ai scris cu `ITracingService.Trace` |
| **`exceptiondetails`** | stack trace-ul excepției |
| `correlationid` | leagă toate execuțiile declanșate de aceeași cerere |
| `requestid` | id-ul cererii |

- Intrările se șterg automat după aproximativ **24 de ore**, printr-un job de bulk delete. Verifică perioada actuală.
- Tracing-ul **nu** costă dacă setarea e *Off*. Nu e nevoie să-l elimini din cod.
- Async: mesajele de trace apar și în System Job-ul eșuat.

### 1.3 Plugin Profiler — debug cu breakpoints

Nu poți atașa un debugger la sandbox-ul din cloud. Profilerul **capturează contextul de execuție**: input-uri, images și răspunsurile la apelurile `IOrganizationService`. Apoi îl **redă local**, în procesul PRT, unde atașezi Visual Studio.

```
1. PRT: Install Profiler  (instalează soluția „Plug-in Profiler” în environment)
2. PRT: selectezi step-ul → Start Profiling
        - Persist to Entity  (profilul se salvează în tabela Plug-in Profile)  ← recomandat
        - Exception          (profilul e livrat ca excepție către utilizator)
3. Reproduci scenariul în UI / API
4. PRT: Debug (Replay Plug-in Execution) → alegi profilul + DLL-ul local (cu .pdb)
5. Visual Studio: Debug → Attach to Process → PluginRegistration.exe
6. PRT: Start Execution → breakpoint-urile din VS se activează
7. PRT: Stop Profiling; la final Uninstall Profiler
```

Condiții:

- DLL-ul local trebuie să fie **același cod** cu cel înregistrat (aceeași versiune, build Debug cu `.pdb`).
- La replay, apelurile către `IOrganizationService` sunt **simulate** cu răspunsurile înregistrate. Nu se scrie nimic în Dataverse. Dacă schimbi codul și faci alte apeluri decât cele capturate, replay-ul poate eșua.
- Profilerul se activează per step. **Oprește-l** după diagnostic, pentru că adaugă overhead.

### 1.4 Limitele sandbox-ului

| Limită | Detaliu (verifică valorile curente în documentație) |
|---|---|
| **Timeout** | **2 minute** per execuție (sync și async) → *The plug-in execution failed because the operation has timed-out at the Sandbox Host* |
| **Încredere parțială** | fără acces la **file system**, **registry**, event log, procese, GAC; reflection limitată |
| **Rețea** | doar **HTTP/HTTPS** (porturile 80/443), către **host-uri cu nume DNS**. **Fără adrese IP**, fără `localhost`. Preferă HTTPS. |
| **Dependențe** | doar assembly-ul tău (clasic) sau assembly-urile din plugin package; fără ILMerge |
| **Framework** | .NET Framework 4.6.2 |
| **Thread-uri** | nu porni thread-uri sau task-uri paralele care trăiesc după `Execute` |
| **Mărime assembly** | limită de ordinul a 16 MB |

> Pentru tot ce depășește aceste limite (procesări lungi, librării native, rețea privată) folosește **async → Azure** prin Service Bus / webhook (Ziua 19) sau o Azure Function (Ziua 18). Pluginul doar declanșează.

### 1.5 Recursivitate — cauze și remedii

```
Update candidat (Depth 1)
  └─ plugin PostOperation fără filtering → service.Update(score+1) (Depth 2)
       └─ același plugin → service.Update(...) (Depth 3)
            └─ ... Depth > 8 într-o oră → platforma oprește lanțul
```

| Remediu | Prioritate | Comentariu |
|---|---|---|
| Modifică `Target` în **PreOperation** în loc de `service.Update` | 1 | elimină apelul suplimentar |
| **Filtering attributes** care nu includ coloanele scrise de plugin | 1 | step-ul nu se mai declanșează |
| **Compară valorile** (scrii doar dacă diferă) | 2 | idempotență |
| Flag în `SharedVariables` (verificat și în `ParentContext.SharedVariables`) | 3 | protecție pentru lanțuri complexe între pluginuri |
| `if (context.Depth > 1) return;` | ultimul | blochează și apeluri legitime (flow-uri, alte pluginuri, Custom API) |

### 1.6 Best practices de performanță

| Regulă | De ce |
|---|---|
| **Images** în loc de `Retrieve` pe înregistrarea curentă | un apel mai puțin; valoare veche corectă |
| **`ColumnSet` minimal**; niciodată `new ColumnSet(true)` | mai puține date, mai puține join-uri; insensibil la coloane noi |
| **Filtering attributes** pe Update | pluginul nu se încarcă inutil |
| **Fără `ExecuteMultipleRequest`/`ExecuteTransactionRequest` în pluginuri** | nu aduc beneficii în contextul pluginului; pot cauza timeouts și blocaje; ești deja în tranzacție |
| Sync doar când trebuie să **blochezi** sau să **modifici** operația | restul merge async și nu adaugă latență utilizatorului |
| Apeluri externe: `HttpClient` cu **timeout** explicit (mult sub 2 min), `KeepAlive = false` (recomandare din documentație), HTTPS | nu consumi tot timeout-ul sandbox-ului |
| Fără `Thread.Sleep`, polling sau așteptări | blochezi worker-ul și ții tranzacția deschisă (lock-uri SQL) |
| Pluginuri **stateless** | instanțe reutilizate concurent |
| Tranzacții scurte | lock-uri mai scurte, mai puține deadlock-uri |
| Pluginuri pe `CreateMultiple`/`UpdateMultiple` pentru încărcări masive | o execuție per lot, nu per înregistrare |

### 1.7 Unit testing pentru pluginuri

Pluginurile depind doar de interfețe (`IServiceProvider`, `IPluginExecutionContext`, `IOrganizationService`, `ITracingService`). Le poți testa izolat.

| Abordare | Pro | Contra |
|---|---|---|
| **Moq / fakes manuale** | gratuit, control total, fără dependențe de licență | scrii mai mult cod de setup; nu simulezi query-uri complexe |
| **FakeXrmEasy v1** (`FakeXrmEasy.9`) | context in-memory: CRUD, QueryExpression, FetchXML; `ExecutePluginWithTarget<T>` | versiune veche, nemaiîntreținută activ (verifică) |
| **FakeXrmEasy v2+/v3** | modern, middleware, multe mesaje suportate | **licențiere**: dual license (RPL-1.5 open source sau comercială). Trebuie setată explicit licența în cod (`SetLicense(...)`), iar uzul comercial cere abonament. Verifică termenii actuali pe site-ul proiectului. |

Proiectul de teste țintește **net462**, ca să încarce assembly-ul pluginului exact cum îl compilezi. Alternativ, multi-target (`net462;net48`). Rulează pe Windows, cu .NET Framework 4.8 instalat.

---

## 2. Setări și instalări

### 2.1 Pachete NuGet pentru proiectul de teste

| Pachet | Versiune (verifică pe NuGet) | De ce |
|---|---|---|
| `Microsoft.NET.Test.Sdk` | 17.x | host-ul de teste pentru `dotnet test` |
| `xunit` | 2.9.x | framework de testare (v2 suportă net462) |
| `xunit.runner.visualstudio` | **2.8.2** | runner-ul. Liniile 3.x cer .NET Framework 4.7.2+, deci pentru net462 rămâi pe 2.8.x (verifică) |
| `Moq` | 4.20.x | mock-uri pentru interfețele SDK |
| `Microsoft.CrmSdk.CoreAssemblies` | 9.0.2.* | tipurile SDK (vin și tranzitiv din proiectul de plugin; explicit e mai clar) |
| `Microsoft.NETFramework.ReferenceAssemblies` | 1.0.3 | doar dacă build-ul cere reference assemblies (VS Code / fără targeting pack) |

Alternativ, MSTest (`MSTest.TestFramework` + `MSTest.TestAdapter`) funcționează la fel de bine pe net462.

### 2.2 Visual Studio pentru profiler

- Build **Debug**, cu simboluri: `<DebugType>full</DebugType>` sau `portable` (VS 2022+ suportă portable PDB pentru .NET Framework).
- *Tools → Options → Debugging → General* → debifează **Enable Just My Code** dacă breakpoint-urile nu se activează.

### 2.3 Setări în environment

| Setare | Valoare | De ce |
|---|---|---|
| Plug-in trace log | **All** (azi), apoi **Exception** | vezi toate execuțiile în laborator |
| Plug-in Profiler (soluție) | instalat din PRT (pasul 5) | replay |
| Auditing (opțional) | activ pe `rcm_candidate` | vezi câte update-uri a generat recursivitatea |

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Pluginul „defect” de diagnostic (20 min)

Un singur plugin de laborator, controlat prin unsecure configuration. Simulează pe rând cele patru probleme.

```csharp
// src/plugins/RecruitmentCrm.Plugins/Diagnostics/DiagnosticsLabPlugin.cs
using System;
using System.Threading;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Query;

namespace RecruitmentCrm.Plugins.Diagnostics
{
    /// <summary>
    /// PLUGIN DE LABORATOR – NU îl include în soluție.
    /// Step: Update / rcm_candidate / PostOperation / Sync / FĂRĂ filtering attributes (intenționat).
    /// Unsecure config: "null" | "recurse" | "expensive" | "slow"
    /// </summary>
    public class DiagnosticsLabPlugin : PluginBase
    {
        private readonly string _mode;

        public DiagnosticsLabPlugin(string unsecureConfiguration, string secureConfiguration)
            : base(typeof(DiagnosticsLabPlugin))
        {
            _mode = (unsecureConfiguration ?? "none").Trim().ToLowerInvariant();
        }

        protected override void ExecuteDataversePlugin(ILocalPluginContext localContext)
        {
            var ctx = localContext.PluginExecutionContext;
            var service = localContext.PluginUserService;
            var target = (Entity)ctx.InputParameters["Target"];
            localContext.Trace($"Mode={_mode} Depth={ctx.Depth} Attrs=[{string.Join(",", target.Attributes.Keys)}]");

            switch (_mode)
            {
                case "null":
                    // 1. Excepție netratată: rcm_phone nu e în Target la majoritatea update-urilor
                    string phone = target.GetAttributeValue<string>("rcm_phone");
                    localContext.Trace($"Lungime telefon: {phone.Length}");   // NullReferenceException
                    break;

                case "recurse":
                    // 2. Recursivitate: Update pe aceeași înregistrare, fără filtering attributes
                    var current = service.Retrieve(target.LogicalName, target.Id, new ColumnSet("rcm_score"));
                    int score = current.GetAttributeValue<int?>("rcm_score") ?? 0;
                    service.Update(new Entity(target.LogicalName, target.Id) { ["rcm_score"] = (score + 1) % 101 });
                    break;

                case "expensive":
                    // 3. Operație costisitoare: ColumnSet(true) + RetrieveMultiple fără filtru, în buclă
                    for (int i = 0; i < 5; i++)
                    {
                        var all = service.RetrieveMultiple(new QueryExpression("rcm_candidate") { ColumnSet = new ColumnSet(true) });
                        localContext.Trace($"Iterația {i}: {all.Entities.Count} candidați (toate coloanele)");
                    }
                    break;

                case "slow":
                    // 4. Timeout: depășește limita de 2 minute a sandbox-ului
                    Thread.Sleep(TimeSpan.FromSeconds(130));
                    break;
            }
        }
    }
}
```

Build, update assembly în PRT (bifează noua clasă), apoi înregistrează **un** step: Update / `rcm_candidate` / PostOperation / Sync / **fără** filtering attributes / unsecure config `null`.

### Pasul 2 — Scenariul A: excepție netratată + Trace Log (15 min)

1. Modifică scorul unui candidat din UI. Apare o eroare **generică**, de tipul *An unexpected error occurred from ISV code*, nu un mesaj de business. Cu `PluginBase` din pac, mesajul poate conține detalii. Observă ce vede utilizatorul.
2. Deschide *Plug-In Trace Log* → ultima intrare pentru `DiagnosticsLabPlugin`:
   - `messageblock`: vezi `Mode=null ... Attrs=[rcm_score,...]`. Trace-ul s-a oprit înainte de „Lungime telefon”;
   - `exceptiondetails`: `System.NullReferenceException` + stack trace cu linia din `DiagnosticsLabPlugin`.
3. **Fix-ul corect** (doar notează-l, pluginul e de laborator): `if (string.IsNullOrEmpty(phone)) return;`. Excepțiile tehnice se prind și se transformă în `InvalidPluginExecutionException` cu mesaj util.

### Pasul 3 — Scenariul B: recursivitate (15 min)

1. *Update Step* → unsecure config = `recurse`.
2. Modifică un candidat din UI. Eroarea e de tip **infinite loop** (Depth). Dacă nu apare imediat, verifică Trace Log-ul.
3. În Trace Log: mai multe intrări cu același `correlationid` și **Depth 1, 2, 3, …**. Notează la ce Depth s-a oprit.
4. **Fix-ul corect** — pluginul real `CandidateScoreNormalizerPlugin`:

```csharp
// src/plugins/RecruitmentCrm.Plugins/Candidates/CandidateScoreNormalizerPlugin.cs
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.Plugins.Candidates
{
    /// <summary>
    /// Create + Update / rcm_candidate / PreOperation / Sync. Update: filtering attributes = rcm_score.
    /// Normalizează scorul în intervalul 0..100 FĂRĂ service.Update → fără recursivitate.
    /// </summary>
    public class CandidateScoreNormalizerPlugin : PluginBase
    {
        public CandidateScoreNormalizerPlugin(string unsecureConfiguration, string secureConfiguration)
            : base(typeof(CandidateScoreNormalizerPlugin)) { }

        public CandidateScoreNormalizerPlugin() : base(typeof(CandidateScoreNormalizerPlugin)) { }

        protected override void ExecuteDataversePlugin(ILocalPluginContext localContext)
        {
            var ctx = localContext.PluginExecutionContext;
            if (!(ctx.InputParameters.Contains("Target") && ctx.InputParameters["Target"] is Entity target)) return;
            if (!target.Contains("rcm_score")) return;

            int? score = target.GetAttributeValue<int?>("rcm_score");
            if (score == null) return;

            int normalized = score.Value < 0 ? 0 : score.Value > 100 ? 100 : score.Value;
            if (normalized != score.Value)
            {
                target["rcm_score"] = normalized;   // PreOperation: se salvează odată cu operația
                localContext.Trace($"Scor normalizat {score} -> {normalized}");
            }
        }
    }
}
```

Înregistrează-l pe Create + Update (PreOperation, filtering `rcm_score`) și adaugă-l în soluție. Coloana `rcm_score` are deja min/max 0–100 în metadate. Pluginul e didactic: arată tiparul și protejează importurile care ocolesc validarea UI.

### Pasul 4 — Scenariul C: operație costisitoare (10 min)

1. Config = `expensive`. Modifică un candidat. Dacă ai rulat `seed` în Ziua 8, ai peste 1.200 de candidați.
2. Trace Log → `performanceexecutionduration`: notează durata (ms). Compară cu o execuție `none`.
3. Discută (în notițe): ce ar trebui să facă codul? Răspuns: `ColumnSet` doar cu coloanele necesare, filtru, `TopCount`, sau images/date deja în context. Ideal, deloc în sync.

### Pasul 5 — Plugin Profiler + replay în Visual Studio (30 min)

1. Config = `null` (scenariul A, ca să ai o excepție de urmărit).
2. PRT → **Install Profiler** (bara de sus). Instalarea poate dura un minut. Apare nodul *Plug-in Profiler* în arbore.
3. Selectează step-ul `DiagnosticsLabPlugin: Update of rcm_candidate` → **Start Profiling** → *Profiler Storage*: **Persist to Entity** → OK. Step-ul are acum o iconiță de profiler.
4. Reproduce: modifică scorul unui candidat din UI. Eroarea apare la fel.
5. PRT → **Debug** (sau *Replay Plug-in Execution*):
   - *Profile*: alege înregistrarea de profil cea mai recentă (butonul de download/listare);
   - *Assembly Location*: `src\plugins\RecruitmentCrm.Plugins\bin\Debug\net462\RecruitmentCrm.Plugins.dll`;
   - *Plug-in*: `RecruitmentCrm.Plugins.Diagnostics.DiagnosticsLabPlugin`.
6. Visual Studio: deschide proiectul → pune breakpoint pe linia cu `phone.Length` → **Debug → Attach to Process** → `PluginRegistration.exe` (Managed .NET Framework code).
7. PRT: **Start Execution**. VS se oprește la breakpoint. Inspectează `target.Attributes`, `ctx.Depth`, `ctx.InputParameters`. Vezi că `phone` este `null`.
8. PRT: **Stop Profiling** pe step.
9. Repetă scenariul cu `OfferChangeAuditPlugin` (Ziua 7). Profilează step-ul, modifică discountul unei oferte și fă replay. Observă că `PreEntityImages`/`PostEntityImages` sunt populate din profil și că `service.Create(note)` din replay nu creează nimic în Dataverse.
10. La final: **Uninstall Profiler**. Elimină soluția și tabela de profil.

> Dacă VS nu oprește la breakpoint: DLL-ul local diferă de cel înregistrat (rebuild după înregistrare?), lipsește `.pdb`, *Just My Code* e activ sau ai atașat alt proces.

### Pasul 6 — Scenariul D: timeout (10 min, opțional)

1. Config = `slow`. Modifică un candidat. După ~2 minute: eroare de **timeout la Sandbox Host**.
2. Trace Log: `performanceexecutionduration` ≈ 120.000 ms și excepția de timeout.
3. Concluzie: orice depinde de un sistem extern lent se mută async și în afara Dataverse (Azure Function / Service Bus).

### Pasul 7 — Curățenie (5 min)

- **Șterge** step-ul `DiagnosticsLabPlugin` (sau dezactivează-l).
- Verifică că `DiagnosticsLabPlugin` și `StageComparisonPlugin` **nu** au step-uri în soluție.
- Plug-in trace log → **Exception** (setarea de „producție”, chiar și în DEV, dacă nu depanezi activ).

### Pasul 8 — Proiectul de teste (40 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\plugins
dotnet new xunit -n RecruitmentCrm.Plugins.Tests -o RecruitmentCrm.Plugins.Tests
cd RecruitmentCrm.Plugins.Tests
```

Înlocuiește `.csproj`-ul generat (șablonul țintește .NET modern) cu:

```xml
<!-- src/plugins/RecruitmentCrm.Plugins.Tests/RecruitmentCrm.Plugins.Tests.csproj -->
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net462</TargetFramework>
    <LangVersion>latest</LangVersion>
    <IsPackable>false</IsPackable>
    <IsTestProject>true</IsTestProject>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="Microsoft.NET.Test.Sdk" Version="17.*" />
    <PackageReference Include="xunit" Version="2.9.*" />
    <PackageReference Include="xunit.runner.visualstudio" Version="2.8.2" />
    <PackageReference Include="Moq" Version="4.20.*" />
    <PackageReference Include="Microsoft.CrmSdk.CoreAssemblies" Version="9.0.2.*" />
    <PackageReference Include="Microsoft.NETFramework.ReferenceAssemblies" Version="1.0.3" PrivateAssets="All" />
  </ItemGroup>
  <ItemGroup>
    <ProjectReference Include="..\RecruitmentCrm.Plugins\RecruitmentCrm.Plugins.csproj" />
  </ItemGroup>
</Project>
```

Șterge `UnitTest1.cs`. Opțional, creează un fișier solution care grupează proiectele:

```powershell
cd C:\roweb\DynamicGit\Learn\src\plugins
dotnet new sln -n RecruitmentCrm.Plugins
dotnet sln add RecruitmentCrm.Plugins\RecruitmentCrm.Plugins.csproj RecruitmentCrm.Plugins.Tests\RecruitmentCrm.Plugins.Tests.csproj
```

> În SDK-urile .NET recente, `dotnet new sln` poate crea un fișier `.slnx` (formatul nou). Ambele formate funcționează cu `dotnet build`/`dotnet test`.

**Fake-ul de context (Moq):**

```csharp
// src/plugins/RecruitmentCrm.Plugins.Tests/Fakes/PluginTestHarness.cs
using System;
using System.Collections.Generic;
using Microsoft.Xrm.Sdk;
using Moq;

namespace RecruitmentCrm.Plugins.Tests.Fakes
{
    /// <summary>Construiește un IServiceProvider fals pentru execuția unui plugin.</summary>
    public sealed class PluginTestHarness
    {
        public ParameterCollection InputParameters { get; } = new ParameterCollection();
        public ParameterCollection OutputParameters { get; } = new ParameterCollection();
        public ParameterCollection SharedVariables { get; } = new ParameterCollection();
        public EntityImageCollection PreImages { get; } = new EntityImageCollection();
        public EntityImageCollection PostImages { get; } = new EntityImageCollection();
        public Mock<IOrganizationService> Service { get; } = new Mock<IOrganizationService>();
        public List<string> Traces { get; } = new List<string>();

        public string MessageName { get; set; } = "Update";
        public string PrimaryEntityName { get; set; } = "rcm_commercialoffer";
        public Guid PrimaryEntityId { get; set; } = Guid.NewGuid();
        public int Stage { get; set; } = 20;
        public int Depth { get; set; } = 1;
        public Guid UserId { get; set; } = Guid.NewGuid();

        public IServiceProvider Build()
        {
            var context = new Mock<IPluginExecutionContext>();
            context.SetupGet(c => c.MessageName).Returns(() => MessageName);
            context.SetupGet(c => c.PrimaryEntityName).Returns(() => PrimaryEntityName);
            context.SetupGet(c => c.PrimaryEntityId).Returns(() => PrimaryEntityId);
            context.SetupGet(c => c.Stage).Returns(() => Stage);
            context.SetupGet(c => c.Depth).Returns(() => Depth);
            context.SetupGet(c => c.UserId).Returns(() => UserId);
            context.SetupGet(c => c.InitiatingUserId).Returns(() => UserId);
            context.SetupGet(c => c.InputParameters).Returns(InputParameters);
            context.SetupGet(c => c.OutputParameters).Returns(OutputParameters);
            context.SetupGet(c => c.SharedVariables).Returns(SharedVariables);
            context.SetupGet(c => c.PreEntityImages).Returns(PreImages);
            context.SetupGet(c => c.PostEntityImages).Returns(PostImages);

            var tracing = new Mock<ITracingService>();
            tracing.Setup(t => t.Trace(It.IsAny<string>(), It.IsAny<object[]>()))
                   .Callback<string, object[]>((format, args) =>
                        Traces.Add(args == null || args.Length == 0 ? format : string.Format(format, args)));

            var factory = new Mock<IOrganizationServiceFactory>();
            factory.Setup(f => f.CreateOrganizationService(It.IsAny<Guid?>())).Returns(Service.Object);

            var provider = new Mock<IServiceProvider>();
            provider.Setup(p => p.GetService(typeof(IPluginExecutionContext))).Returns(context.Object);
            provider.Setup(p => p.GetService(typeof(ITracingService))).Returns(tracing.Object);
            provider.Setup(p => p.GetService(typeof(IOrganizationServiceFactory))).Returns(factory.Object);
            // orice alt serviciu (ILogger, IServiceEndpointNotificationService) → null (Moq loose)
            return provider.Object;
        }
    }
}
```

> Dacă `PluginBase`-ul generat de pac cere și alte servicii (de ex. `ILogger`) și nu tolerează `null`, adaugă un `Setup` care întoarce un mock pentru acel tip.

**Teste pentru `ValidateOfferDiscountPlugin`:**

```csharp
// src/plugins/RecruitmentCrm.Plugins.Tests/Offers/ValidateOfferDiscountPluginTests.cs
using System;
using Microsoft.Xrm.Sdk;
using Moq;
using RecruitmentCrm.Plugins.Offers;
using RecruitmentCrm.Plugins.Tests.Fakes;
using Xunit;

namespace RecruitmentCrm.Plugins.Tests.Offers
{
    public class ValidateOfferDiscountPluginTests
    {
        private static Entity Offer(Guid id) => new Entity(ValidateOfferDiscountPlugin.EntityName, id);

        [Fact]
        public void Create_DiscountPeste30_AruncaInvalidPluginExecutionException()
        {
            var h = new PluginTestHarness { MessageName = "Create" };
            var target = Offer(Guid.Empty);
            target[ValidateOfferDiscountPlugin.DiscountAttr] = 45m;
            h.InputParameters["Target"] = target;

            var ex = Assert.Throws<InvalidPluginExecutionException>(
                () => new ValidateOfferDiscountPlugin().Execute(h.Build()));
            Assert.Contains("30", ex.Message);
        }

        [Theory]
        [InlineData(10, false)]
        [InlineData(15, false)]
        [InlineData(20, true)]
        public void Create_SeteazaApprovalRequired_InFunctieDeDiscount(int discount, bool expected)
        {
            var h = new PluginTestHarness { MessageName = "Create" };
            var target = Offer(Guid.Empty);
            target[ValidateOfferDiscountPlugin.DiscountAttr] = (decimal)discount;
            target[ValidateOfferDiscountPlugin.AmountAttr] = new Money(1000m);
            h.InputParameters["Target"] = target;

            new ValidateOfferDiscountPlugin().Execute(h.Build());

            Assert.Equal(expected, target.GetAttributeValue<bool>(ValidateOfferDiscountPlugin.ApprovalRequiredAttr));
        }

        [Fact]
        public void Update_DoarAmount_FolosesteDiscountulDinPreImage_FaraRetrieve()
        {
            var h = new PluginTestHarness { MessageName = "Update" };
            var id = h.PrimaryEntityId;
            var target = Offer(id);
            target[ValidateOfferDiscountPlugin.AmountAttr] = new Money(150000m);   // 10% din 150k = 15k > 10k
            h.InputParameters["Target"] = target;

            var pre = Offer(id);
            pre[ValidateOfferDiscountPlugin.DiscountAttr] = 10m;
            pre[ValidateOfferDiscountPlugin.AmountAttr] = new Money(50000m);
            pre[ValidateOfferDiscountPlugin.ApprovalRequiredAttr] = false;
            h.PreImages["PreImage"] = pre;

            new ValidateOfferDiscountPlugin().Execute(h.Build());

            Assert.True(target.GetAttributeValue<bool>(ValidateOfferDiscountPlugin.ApprovalRequiredAttr));
            Assert.True((bool)h.SharedVariables[ValidateOfferDiscountPlugin.SharedKeyApprovalChanged]);
            h.Service.Verify(s => s.Retrieve(It.IsAny<string>(), It.IsAny<Guid>(), It.IsAny<Microsoft.Xrm.Sdk.Query.ColumnSet>()), Times.Never);
        }

        [Fact]
        public void Update_FaraPreImage_AruncaEroareDeConfigurare()
        {
            var h = new PluginTestHarness { MessageName = "Update" };
            var target = Offer(h.PrimaryEntityId);
            target[ValidateOfferDiscountPlugin.DiscountAttr] = 5m;
            h.InputParameters["Target"] = target;

            var ex = Assert.Throws<InvalidPluginExecutionException>(() => new ValidateOfferDiscountPlugin().Execute(h.Build()));
            Assert.Contains("PreImage", ex.Message);
        }

        [Fact]
        public void Update_FaraColoaneRelevante_NuFaceNimic()
        {
            var h = new PluginTestHarness { MessageName = "Update" };
            var target = Offer(h.PrimaryEntityId);
            target["rcm_name"] = "Doar numele";
            h.InputParameters["Target"] = target;

            new ValidateOfferDiscountPlugin().Execute(h.Build());

            Assert.False(target.Contains(ValidateOfferDiscountPlugin.ApprovalRequiredAttr));
        }
    }
}
```

**Teste pentru `ApproveApplicationApi`:**

```csharp
// src/plugins/RecruitmentCrm.Plugins.Tests/CustomApis/ApproveApplicationApiTests.cs
using System;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Query;
using Moq;
using RecruitmentCrm.Plugins.CustomApis;
using RecruitmentCrm.Plugins.Tests.Fakes;
using Xunit;

namespace RecruitmentCrm.Plugins.Tests.CustomApis
{
    public class ApproveApplicationApiTests
    {
        private static PluginTestHarness Harness(Guid appId, int approvalStatus)
        {
            var h = new PluginTestHarness { MessageName = ApproveApplicationApi.MessageName, PrimaryEntityName = "none", Stage = 30 };
            h.InputParameters[ApproveApplicationApi.InApplicationId] = appId;

            var app = new Entity("rcm_application", appId)
            {
                ["rcm_approvalstatus"] = new OptionSetValue(approvalStatus),
                ["rcm_candidateid"] = new EntityReference("rcm_candidate", Guid.NewGuid())
            };
            h.Service.Setup(s => s.Retrieve("rcm_application", appId, It.IsAny<ColumnSet>())).Returns(app);
            return h;
        }

        [Fact]
        public void Pending_Aproba_ActualizeazaAplicatiaSiCandidatul_CreeazaCerere()
        {
            var appId = Guid.NewGuid();
            var h = Harness(appId, 105000000);

            new ApproveApplicationApi().Execute(h.Build());

            Assert.Equal("Approved", h.OutputParameters[ApproveApplicationApi.OutApprovalStatus]);
            h.Service.Verify(s => s.Update(It.Is<Entity>(e => e.LogicalName == "rcm_application")), Times.Once);
            h.Service.Verify(s => s.Update(It.Is<Entity>(e => e.LogicalName == "rcm_candidate")), Times.Once);
            h.Service.Verify(s => s.Create(It.Is<Entity>(e => e.LogicalName == "rcm_approvalrequest")), Times.Once);
        }

        [Fact]
        public void DejaAprobata_EsteIdempotenta()
        {
            var appId = Guid.NewGuid();
            var h = Harness(appId, 105000001);

            new ApproveApplicationApi().Execute(h.Build());

            Assert.Equal("AlreadyApproved", h.OutputParameters[ApproveApplicationApi.OutApprovalStatus]);
            h.Service.Verify(s => s.Update(It.IsAny<Entity>()), Times.Never);
            h.Service.Verify(s => s.Create(It.IsAny<Entity>()), Times.Never);
        }

        [Fact]
        public void Respinsa_AruncaExceptie()
        {
            var h = Harness(Guid.NewGuid(), 105000002);
            Assert.Throws<InvalidPluginExecutionException>(() => new ApproveApplicationApi().Execute(h.Build()));
        }

        [Fact]
        public void FaraApplicationId_AruncaExceptie()
        {
            var h = new PluginTestHarness { MessageName = ApproveApplicationApi.MessageName, Stage = 30 };
            Assert.Throws<InvalidPluginExecutionException>(() => new ApproveApplicationApi().Execute(h.Build()));
        }
    }
}
```

Rulează:

```powershell
cd C:\roweb\DynamicGit\Learn\src\plugins
dotnet test RecruitmentCrm.Plugins.Tests
```

Rezultat așteptat: toate testele trec (în jur de 11, cu `Theory`).

**Varianta FakeXrmEasy (citește, nu e obligatoriu să rulezi).** Exemplu în stilul v1 (`FakeXrmEasy.9`):

```csharp
// Exemplu ilustrativ – API-ul diferă între v1 și v2/v3; verifică documentația versiunii alese.
var fakeContext = new XrmFakedContext();
var target = new Entity("rcm_commercialoffer") { Id = Guid.NewGuid(), ["rcm_discountpercent"] = 20m };
fakeContext.ExecutePluginWithTarget<ValidateOfferDiscountPlugin>(target);   // cere constructor fără parametri
Assert.True(target.GetAttributeValue<bool>("rcm_approvalrequired"));
```

În v2/v3 contextul se construiește prin `MiddlewareBuilder` și trebuie setată licența (`.SetLicense(FakeXrmEasyLicense.RPL_1_5)` sau `Commercial`, în funcție de termenii acceptați). Verifică pe site-ul proiectului.

### Pasul 9 — Commit (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn
git add src/plugins
git commit -m "Ziua 10: DiagnosticsLabPlugin, CandidateScoreNormalizerPlugin, proiect unit tests (xUnit + Moq, net462)"
```

---

## 4. Testare și verificare (60 min)

- [ ] Ai găsit în Plugin Trace Log `NullReferenceException` cu stack trace și `messageblock`.
- [ ] Ai reprodus recursivitatea și ai văzut în trace Depth crescător cu același `correlationid`.
- [ ] Ai măsurat diferența de `performanceexecutionduration` între `expensive` și `none`.
- [ ] Ai făcut replay cu Plugin Profiler și te-ai oprit la breakpoint în Visual Studio.
- [ ] Ai dezinstalat profilerul și ai șters step-urile de laborator.
- [ ] `CandidateScoreNormalizerPlugin` e înregistrat (PreOperation, filtering `rcm_score`) și e în soluție.
- [ ] `dotnet test` trece pe net462.
- [ ] Trace log revenit pe *Exception*.
- [ ] Poți enumera din memorie limitele sandbox-ului și 6 best practices de performanță.
- [ ] [Testul zilei](../teste/ziua-10-test.md) ≥ 80%.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Nicio intrare în Trace Log | setarea e *Off* / *Exception* și nu a fost excepție / fereastra de 24h a trecut | pune *All*; reproduce |
| Trace-ul se oprește brusc | excepție imediat după ultima linie / buffer depășit | vezi `exceptiondetails`; mesaje mai scurte |
| PRT: *Install Profiler* eșuează | lipsă privilegii / soluție veche blocată | rol System Administrator; dezinstalează soluția veche de profiler |
| Replay: *Assembly mismatch* / breakpoint gol | DLL local ≠ DLL înregistrat; lipsește `.pdb` | rebuild Debug, update assembly, apoi profilează din nou |
| Replay eșuează după ce ai schimbat codul | codul face alte apeluri `IOrganizationService` decât cele înregistrate în profil | profilează din nou cu codul nou |
| Timeout după 2 minute | apel extern lent, buclă, `Thread.Sleep` | async + Azure; timeout explicit pe `HttpClient` |
| `SecurityException` / *Request for the permission of type ... failed* | acces la file system, registry, reflection restricționată | elimină operația; mută-o în afara sandbox-ului |
| Apel HTTP eșuează din plugin | IP în loc de nume DNS, port nestandard, `localhost` | folosește un host cu nume DNS, HTTPS 443 |
| Teste: *Could not load file or assembly Microsoft.Xrm.Sdk* | versiuni diferite ale SDK între proiecte | aceeași versiune `Microsoft.CrmSdk.CoreAssemblies` |
| Teste: runner-ul nu găsește testele pe net462 | `xunit.runner.visualstudio` 3.x | folosește 2.8.x sau multi-target net472+ |
| FakeXrmEasy v2/v3: excepție de licență la runtime | licența nu e setată | `SetLicense(...)` conform termenilor |

---

## 6. Extensii opționale

1. Adaugă la `PluginBase` măsurarea duratei (`Stopwatch`) și scrie în trace un avertisment dacă execuția depășește 2 secunde.
2. Configurează **Application Insights** pentru Dataverse (export din PPAC) și folosește `ILogger` din plugin (Ziua 25).
3. Deschide **plug-in analytics** în Power Platform admin center (*Analytics → Dataverse → Plug-ins*; locația poate varia): execuții, durată medie, rată de eșec.
4. Scrie un test care verifică faptul că `OfferChangeAuditPlugin` **nu** creează notă când valorile sunt egale.
5. Adaugă pasul `dotnet test` în pipeline-ul CI (Ziua 22).

---

## Checkpoint săptămânal (vineri) — Săptămâna 2

**Mini-demo (10–15 min, înregistrează-te sau prezintă unui coleg):**

1. **Pipeline:** creează o ofertă cu discount 45% → blocată. Cu 20% → *Approval required = Yes*. Explică de ce PreOperation.
2. **Images:** modifică doar amount-ul → approval recalculat fără retrieve; nota de audit cu valori vechi/noi.
3. **SDK:** `dotnet run -- query` (paginare) și `dotnet run -- fetch` (agregare).
4. **Custom API:** apel din Postman (`Approved` → `AlreadyApproved`) și din cloud flow.
5. **Debugging:** arată o intrare de Trace Log și explică profiler replay.
6. **Teste:** `dotnet test` verde.
7. **ALM:** în soluția `RecruitmentCRM` sunt assembly-ul, step-urile, images, Custom API-ul (cu parametri/proprietăți). **Nu** sunt pluginurile de laborator.

**Commit și tag:**

```powershell
cd C:\roweb\DynamicGit\Learn
pac solution export --name RecruitmentCRM --path .\out\RecruitmentCRM.zip --overwrite
pac solution unpack --zipfile .\out\RecruitmentCRM.zip --folder .\src\solutions\RecruitmentCRM --allowDelete
git add -A
git status            # verifică: fără secrete, fără bin/obj, fără out/*.zip (adaugă-le în .gitignore)
git commit -m "Săptămâna 2: plugins, images, SDK, Custom API, debugging, unit tests"
git tag -a week-2 -m "Checkpoint săptămâna 2 – server-side extensibility"
git push origin main --tags      # dacă ai remote configurat; înlocuiește main cu branch-ul tău
```

**Autoevaluare (bifează sincer):**

- [ ] Pot scrie de la zero, fără ajutor, un plugin PreOperation cu validare și înregistrarea lui.
- [ ] Pot explica images (disponibilitate mesaj × stage) fără să mă uit.
- [ ] Pot crea un Custom API și știu ce câmpuri sunt imutabile.
- [ ] Pot alege între QueryExpression / FetchXML / LINQ și pot implementa paginarea.
- [ ] Pot diagnostica un plugin cu Trace Log și profiler.
- [ ] Media testelor zilelor 6–10 ≥ 80%. Dacă nu, notează temele în `exam-prep/greseli/`.

---

## 7. Sumar — ce trebuie reținut

- **Plugin Trace Log:** Off / **Exception** (producție) / **All** (diagnostic). Intrările conțin `messageblock`, `exceptiondetails`, `depth`, `performanceexecutionduration`, `correlationid` și se șterg automat (~24h).
- **Plugin Profiler:** Install Profiler → Start Profiling (Persist to Entity) → reproduci → Debug/Replay cu DLL-ul local → Attach VS la **PluginRegistration.exe** → Stop + Uninstall.
- Replay-ul **nu** scrie în Dataverse. Folosește răspunsurile capturate, iar DLL-ul local trebuie să corespundă celui înregistrat.
- **Sandbox:** timeout **2 minute**; fără file system/registry; doar HTTP/HTTPS către host-uri cu **nume DNS** (fără IP, fără localhost); .NET Framework 4.6.2; fără ILMerge (folosești plugin packages).
- **Recursivitate:** remediile sunt, în ordine, Target în PreOperation, filtering attributes, compararea valorilor, flag în SharedVariables. `Depth > 1` e doar ultima plasă de siguranță.
- Detecția buclelor: **Depth > 8 într-o oră** → platforma oprește execuția.
- **Performanță:** images în loc de Retrieve; **ColumnSet minimal** (niciodată `ColumnSet(true)`); filtering attributes; sync doar când e necesar.
- **Nu folosi `ExecuteMultiple`/`ExecuteTransaction` în pluginuri.** Ești deja în tranzacție, iar batch-ul poate duce la timeouts.
- Apeluri externe: timeout explicit, `KeepAlive=false`, HTTPS. Procesările lungi se mută async în Azure.
- Excepțiile tehnice se prind, se trasează și se transformă în **`InvalidPluginExecutionException`** cu mesaj util.
- Unit testing: **Moq** (fake `IServiceProvider`/context/service/tracing) sau **FakeXrmEasy** (v1 liber; v2+/v3 cu licență RPL/comercială setată în cod).
- Proiectul de teste țintește **net462** (sau multi-target). Atenție la versiunile runner-ului compatibile cu .NET Framework.
- Pluginurile de laborator nu ajung niciodată în soluție. Verifică soluția înainte de export.
