# Ziua 06 — Event execution pipeline

> Săptămâna 2 · ~5,5 h · Traseu Microsoft Learn: *Extend Dataverse with code and Azure compute* — modulele despre plug-ins și *Event framework* · Test: [ziua-06-test.md](../teste/ziua-06-test.md)

## Obiectivele zilei

La finalul zilei trebuie să poți:

1. Explica **event execution pipeline**: stages 10 / 20 / 30 / 40, ce rulează în tranzacție și ce nu.
2. Crea corect un proiect de plugin: **.NET Framework 4.6.2**, `Microsoft.CrmSdk.CoreAssemblies`, semnat cu strong name. Știi de ce sunt obligatorii toate trei.
3. Alege între un **assembly clasic** și un **plugin package** (NuGet cu dependent assemblies).
4. Înregistra assembly-ul și step-urile cu **Plugin Registration Tool** (`pac tool prt`): message, primary entity, filtering attributes, stage, mod sync/async, execution order, user context.
5. Implementa pluginul `ValidateOfferDiscountPlugin` pe `rcm_commercialoffer.rcm_discountpercent` și compara efectul lui în PreValidation, PreOperation și PostOperation.
6. Explica **Depth**, detecția buclelor infinite, **InvalidPluginExecutionException** și diferența sync/async (async service, System Jobs).
7. Adăuga assembly-ul și step-urile în soluția `RecruitmentCRM`. Fără asta, nu ai ALM.

## Prerechizite (ce trebuie să existe din zilele anterioare)

| Element | Din ziua | Verificare rapidă |
|---|---|---|
| Environment `RCM-DEV` + `pac auth` activ | 01 | `pac auth list` arată profilul marcat `*`; `pac org who` |
| Soluția `RecruitmentCRM`, publisher `recruitmentlab` (prefix `rcm`) | 01 | make.powerapps.com → Solutions |
| Tabela `rcm_commercialoffer` cu `rcm_accountid`, `rcm_amount` (currency), `rcm_discountpercent` (decimal), `rcm_approvalrequired` (yes/no) | 02 | Tabela apare în soluție, cu toate cele 4 coloane |
| App-ul model-driven *Recruitment CRM* | 03 | Dacă nu ai pus încă *Ofertă comercială* în sitemap, adaug-o acum |
| Rolul `RCM Sales Manager` | 04 | Folosit la testul cu „run in user's context” |
| Repository Git în `Learn/` | 01 | `git status` |

> Dacă `rcm_commercialoffer` lipsește (în Ziua 2 te-ai concentrat pe tabelele de recrutare), creeaz-o acum din soluție: *New → Table*, display name *Ofertă comercială*, apoi cele patru coloane de mai sus. La `rcm_discountpercent` folosește tipul **Decimal**, cu precizie 2, min 0, max 100.
>
> **Alternativă:** dacă lucrezi într-un environment cu Dynamics 365 Sales, poți înregistra același plugin pe `opportunity`. Acolo discountul există deja ca `discountpercentage` (pe opportunity/quote). Codul diferă doar prin logical name-uri. Vezi README, îmbunătățirea #1.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Event framework, pipeline stages, tranzacții, sync/async, Depth, înregistrare |
| Laborator | 150 min | Proiect plugin, `ValidateOfferDiscountPlugin`, PRT, experiment comparativ pe 3 stages, solutie |
| Testare + întrebări | 60 min | Checklist de acceptanță + [testul zilei](../teste/ziua-06-test.md) |
| Recapitulare | 30 min | Sumar, notițe în `exam-prep/greseli/`, commit |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

Pe Microsoft Learn, traseul **Extend Dataverse with code and Azure compute**, modulele despre plug-ins (introducere în plug-ins, scrierea și înregistrarea unui plug-in). În documentația Dataverse (*Power Apps → Developer → Dataverse*), citește secțiunile:

- **Event framework** (stages, tranzacții, mesaje suportate);
- **Write a plug-in** și **Register a plug-in**;
- **Tutorial: Write and register a plug-in**;
- **Asynchronous service** (ca să înțelegi System Jobs);
- **Plug-in packages / dependent assemblies**.

### 1.2 Ce este un plugin

Un plugin este o clasă .NET care implementează `Microsoft.Xrm.Sdk.IPlugin`:

```csharp
public interface IPlugin
{
    void Execute(IServiceProvider serviceProvider);
}
```

Dataverse instanțiază clasa și apelează `Execute` de fiecare dată când un **mesaj** (Create, Update, Delete, Assign, SetState, un Custom API etc.) ajunge la etapa la care ai înregistrat un **step**. Toate operațiile de date trec prin acest pipeline, indiferent de unde vin: UI, Web API, SDK, Power Automate sau import.

> Pentru examen: logica dintr-un plugin sincron **nu poate fi ocolită de niciun client**. Asta o deosebește de business rules sau client script, care rulează doar în anumite UI-uri.

### 1.3 Pipeline-ul de execuție

```
 Client (UI / Web API / SDK / Flow)
        │  mesaj: Update rcm_commercialoffer
        ▼
 ┌──────────────────────────────────────────────────────────────┐
 │ Stage 10  PreValidation   ← ÎN AFARA tranzacției DB*          │
 │           (înainte de verificările de securitate)            │
 ├──────────────────────── BEGIN TRANSACTION ───────────────────┤
 │ Stage 20  PreOperation    ← în tranzacție; poți modifica      │
 │                             Target fără Update suplimentar   │
 │ Stage 30  MainOperation   ← operația de platformă (scrierea)  │
 │                             nu poți înregistra aici, cu       │
 │                             excepția Custom API / virtual    │
 │                             table data providers             │
 │ Stage 40  PostOperation   ← în tranzacție (doar sync);        │
 │                             OutputParameters disponibile     │
 ├──────────────────────── COMMIT ──────────────────────────────┤
 │ Stage 40  PostOperation ASYNC ← după commit, prin async       │
 │                                 service (System Jobs)        │
 └──────────────────────────────────────────────────────────────┘
 * Dacă operația a fost declanșată de un alt plugin care rulează deja
   în tranzacție, PreValidation va fi inclus în tranzacția acelui apel.
```

| Stage | Nr. | Tranzacție | Sync/Async | Utilizare tipică |
|---|---|---|---|---|
| PreValidation | 10 | **Nu** (pentru operația inițială) | doar sync | validări care anulează devreme, fără cost de rollback; rulează **înainte** de verificarea privilegiilor |
| PreOperation | 20 | Da | doar sync | modifici `Target` (setezi valori calculate) fără un `Update` suplimentar; validări care au nevoie de tranzacție |
| MainOperation | 30 | Da | — | rezervat platformei; Custom API își pune aici pluginul |
| PostOperation | 40 | Da (sync) / Nu (async) | sync sau async | acțiuni după scriere: creezi înregistrări înrudite, ai nevoie de `id` (OutputParameters), integrări |

**Reguli de reținut:**

- **Async** se poate înregistra **doar în PostOperation**.
- O excepție aruncată în orice step sync din stage 20, 30 sau 40 **face rollback la întreaga tranzacție**, inclusiv la scrierile făcute de alte pluginuri sync în aceeași tranzacție.
- O excepție în PreValidation oprește operația înainte să înceapă tranzacția, deci nu există nimic de anulat.
- Modificările făcute pe `Target` în stage 10 sau 20 **sunt salvate**. În stage 40 înregistrarea e deja scrisă: modificările pe `Target` nu mai au niciun efect. Ai nevoie de un `service.Update(...)` separat, care e mai scump și declanșează din nou pipeline-ul.

### 1.4 Excepții și mesaje către utilizator

```csharp
throw new InvalidPluginExecutionException("Discountul nu poate depăși 30%.");
```

- `InvalidPluginExecutionException` este excepția „oficială”. Mesajul ei ajunge la utilizator: dialogul *Business Process Error* în UI, sau răspunsul de eroare din Web API (HTTP 400, cu `error.message`).
- Orice altă excepție netratată ajunge la client ca eroare generică, iar detaliile se pierd. Prinde excepțiile tehnice, scrie-le în trace și transformă-le în `InvalidPluginExecutionException`.
- Există și un constructor cu `OperationStatus` și cod de eroare, dar pentru examen contează mesajul și rollback-ul.
- La un step **async**, excepția nu ajunge la utilizator: System Job-ul trece în **Failed** și găsești mesajul în detaliile jobului.

### 1.5 Depth și buclele infinite

`context.Depth` crește cu 1 de fiecare dată când un plugin sau un workflow emite un mesaj care declanșează alt plugin. Primul apel venit de la client are `Depth = 1`.

```
User Update offer (Depth 1) → plugin face service.Update(offer) (Depth 2)
   → același plugin → Update (Depth 3) → ... → Depth > 8 într-o oră → abort
```

- Platforma consideră că e o buclă infinită când **adâncimea depășește 8 într-un interval de o oră**. Arată o eroare de tipul „infinite loop detected”. În Dataverse online, valorile acestea nu se pot configura.
- `Depth` **nu** e o soluție de design: `if (context.Depth > 1) return;` blochează și apelurile legitime, de exemplu un flow care face update. Folosește-l doar ca plasă de siguranță. Soluțiile corecte sunt filtering attributes, compararea valorilor vechi cu cele noi și modificarea `Target` în PreOperation în loc de `Update`.

### 1.6 Filtering attributes

Pe step-urile de **Update** alegi coloanele care declanșează pluginul. Dacă `Target` nu conține niciuna dintre ele, pluginul **nu rulează deloc**: nu se încarcă, nu se plătește execuția.

- Fără filtering attributes, pluginul rulează la **orice** update, inclusiv la cele făcute de alte pluginuri, ceea ce duce ușor la recursivitate.
- Atenție: unele clienți trimit în `Target` toate coloanele, chiar și pe cele nemodificate. Formularul model-driven trimite doar coloanele modificate (dirty), dar un client SDK sau un import poate trimite tot. Pluginul trebuie să compare valorile, nu doar să le verifice prezența.

### 1.7 Sync vs async

| | Sincron | Asincron |
|---|---|---|
| Când rulează | în timpul cererii; clientul așteaptă | după commit, preluat de **Async Service** |
| Tranzacție | aceeași cu operația | separată |
| Poate anula operația | Da (excepție → rollback) | Nu |
| Impact asupra utilizatorului | latență directă | niciunul; eroarea apare în System Jobs |
| Monitorizare | Plugin Trace Log | *Settings → System Jobs* (tabela `asyncoperation`) + Trace Log |
| Opțiune specifică | — | **Delete AsyncOperation if StatusCode = Successful** (curăță jobul reușit) |

> Bifează **Delete AsyncOperation if StatusCode = Successful** pe aproape orice step async. Altfel, tabela `asyncoperation` crește și consumă capacitate de stocare.

### 1.8 Înregistrarea: assembly → plugin type → step → image

```
PluginAssembly / PluginPackage (DLL sau .nupkg, stocat în DB)
 └── PluginType (clasa ValidateOfferDiscountPlugin)
      └── SdkMessageProcessingStep (Update / rcm_commercialoffer / stage 20 / sync)
           ├── filtering attributes, execution order, run-as user, config
           └── SdkMessageProcessingStepImage (PreImage / PostImage) ← Ziua 7
```

Opțiunile unui step în PRT:

| Câmp | Semnificație |
|---|---|
| **Message** | Create, Update, Delete, Assign, SetState, Retrieve, RetrieveMultiple, un Custom API... |
| **Primary Entity** | logical name-ul tabelei (`rcm_commercialoffer`); gol = pentru toate tabelele (rar, periculos) |
| **Secondary Entity** | doar la anumite mesaje, de exemplu `Associate` |
| **Filtering Attributes** | doar la Update (și la câteva alte mesaje) |
| **Event Pipeline Stage** | PreValidation / PreOperation / PostOperation |
| **Execution Mode** | Synchronous / Asynchronous (async doar în Post) |
| **Execution Order** | rank (întreg); mai mic = rulează primul între step-urile din același stage |
| **Run in User's Context** | *Calling User* (implicit) sau un utilizator anume (impersonare): devine `context.UserId` |
| **Deployment** | Server (implicit); Offline doar pentru scenarii Outlook vechi |
| **Unsecure / Secure configuration** | string-uri transmise constructorului pluginului; secure config nu se exportă în soluție |
| **Delete AsyncOperation if successful** | doar la async |

### 1.9 Assembly clasic vs plugin package

| | Assembly clasic (DLL) | Plugin package (NuGet `.nupkg`) |
|---|---|---|
| Ce încarci | un singur DLL | pachet NuGet: assembly-ul tău + **dependent assemblies** (de ex. Newtonsoft.Json, propriile biblioteci) |
| Strong name | **obligatoriu** | nu e necesar pentru assembly-urile din pachet (verifică în documentație dacă s-a schimbat) |
| ILMerge (DLL-uri lipite într-unul singur) | **nesuportat oficial** | nu mai e necesar: pachetul rezolvă problema dependențelor |
| Unelte | PRT, `pac plugin push --type Assembly` | PRT (*Register New Package*), `pac plugin push --type Nuget` |
| Componentă în soluție | Plug-in assembly | Plug-in package (assembly-ul apare legat de pachet) |

Limita de mărime pentru un assembly este 16 MB (verifică limitele curente în documentație). Izolarea este întotdeauna **Sandbox** și stocarea **Database** în Dataverse online.

---

## 2. Setări și instalări

### 2.1 Visual Studio sau VS Code pentru `net462`

**Ce instalezi:**

- **Visual Studio 2022 (17.8+) sau 2026**, workload-ul **.NET desktop development**. Din *Individual components*, bifează **.NET Framework 4.6.2 targeting pack**. Pe Windows 11, .NET Framework 4.8.x este instalat ca runtime, dar *targeting pack*-ul pentru 4.6.2 trebuie adăugat separat.
- **Alternativă:** VS Code cu *C# Dev Kit* și .NET 10 SDK. SDK-ul modern poate compila `net462` dacă găsește reference assemblies. Proiectul generat de `pac plugin init` le aduce prin NuGet (`Microsoft.NETFramework.ReferenceAssemblies`). Dacă primești eroarea *MSB3644: reference assemblies for .NETFramework,Version=v4.6.2 were not found*, adaugă pachetul manual:

```powershell
dotnet add package Microsoft.NETFramework.ReferenceAssemblies --version 1.0.3
```

**De ce `net462`:** sandbox-ul Dataverse încarcă pluginurile într-un proces .NET Framework 4.x, cu încredere parțială. Assembly-urile .NET (Core) / .NET 5+ **nu sunt suportate**. Dacă compilezi pentru `net472` sau `net48`, înregistrarea poate funcționa uneori, dar varianta documentată și suportată este 4.6.2. Rămâi pe ea.

**Verificare:**

```powershell
dotnet --list-sdks          # trebuie să apară 10.0.x
pac --version               # PAC CLI instalat în Ziua 1
```

### 2.2 PAC CLI și Plugin Registration Tool

```powershell
dotnet tool update --global Microsoft.PowerApps.CLI.Tool   # aduce ultima versiune
pac auth list                                              # profilul RCM-DEV activ
pac tool list                                              # arată prt, cmt, pd
pac tool prt                                               # descarcă (prima dată) și pornește PRT
```

**De ce:** din 2023 PRT nu se mai descarcă din pachetul SDK. `pac tool prt` descarcă ultima versiune NuGet a PRT (`Microsoft.CrmSdk.XrmTooling.PluginRegistrationTool`) într-un cache local și o pornește. **Verificare:** se deschide fereastra *Plugin Registration Tool* cu butonul *+ CREATE NEW CONNECTION*.

### 2.3 Setări în environment

| Setare | Unde | De ce |
|---|---|---|
| **Plug-in trace log = All** | *Power Platform admin center → Environments → RCM-DEV → Settings → Product → Features*, sau în app-ul clasic *Settings → Administration → System Settings → Customization → Enable logging to plug-in trace log* | Vezi `ITracingService.Trace(...)` și pentru execuții reușite. Detalii în Ziua 10. În producție folosește *Exception*. |
| Rol System Administrator / System Customizer pentru contul tău | PPAC → Users | Înregistrarea assembly-urilor cere privilegii pe `pluginassembly` și `sdkmessageprocessingstep` |
| Preferred solution = `RecruitmentCRM` (opțional) | make.powerapps.com → Solutions → *Set preferred solution* | Componentele create în portal intră automat în soluție. **Nu te baza pe asta pentru PRT**: verifică și adaugă manual (pasul 3.10). |

Verificare trace log: *Advanced settings → Settings → Customization → Plug-In Trace Log* (sau tabela `plugintracelog` în *Advanced find*) apare în meniu.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Creează proiectul cu `pac plugin init` (15 min)

```powershell
cd C:\roweb\DynamicGit\Learn
mkdir src\plugins\RecruitmentCrm.Plugins
cd src\plugins\RecruitmentCrm.Plugins
pac plugin init --author "Recruitment Lab"
```

**Ce generează** (structura poate varia ușor între versiunile PAC):

| Fișier | Rol |
|---|---|
| `RecruitmentCrm.Plugins.csproj` | proiect SDK-style, `<TargetFramework>net462</TargetFramework>`, referințe NuGet `Microsoft.CrmSdk.CoreAssemblies` și `Microsoft.PowerApps.MSBuild.Plugin` (generează și `.nupkg` la build) |
| `PluginBase.cs` | clasă abstractă care implementează `IPlugin`, creează `LocalPluginContext` (context, tracing, servicii) și apelează `ExecuteDataversePlugin(...)` |
| `Plugin1.cs` | exemplu de plugin derivat din `PluginBase`; îl redenumim |
| `*.snk` | cheia pentru strong-name signing (`<SignAssembly>true</SignAssembly>` + `<AssemblyOriginatorKeyFile>`) |

> Cu `--skip-signing` nu se generează `.snk`. Nu folosi opțiunea: azi înregistrăm assembly-ul clasic, care **trebuie** semnat.

Deschide `.csproj` și verifică (adaugă ce lipsește):

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net462</TargetFramework>
    <RootNamespace>RecruitmentCrm.Plugins</RootNamespace>
    <AssemblyName>RecruitmentCrm.Plugins</AssemblyName>
    <SignAssembly>true</SignAssembly>
    <AssemblyOriginatorKeyFile>RecruitmentCrm.Plugins.snk</AssemblyOriginatorKeyFile>
    <LangVersion>latest</LangVersion>
    <!-- versiunea assembly-ului: schimbarea major/minor = assembly NOU în Dataverse -->
    <AssemblyVersion>1.0.0.0</AssemblyVersion>
    <FileVersion>1.0.0.0</FileVersion>
    <!-- generate de pac pentru plugin package -->
    <PackageId>RecruitmentCrm.Plugins</PackageId>
    <Version>1.0.0</Version>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="Microsoft.CrmSdk.CoreAssemblies" Version="9.0.2.*" PrivateAssets="All" />
    <PackageReference Include="Microsoft.PowerApps.MSBuild.Plugin" Version="1.*" PrivateAssets="All" />
  </ItemGroup>
</Project>
```

> Folosește numele real al fișierului `.snk` generat (poate fi `RecruitmentCrm.Plugins.snk` sau altul). Versiunile cu `*` sunt floating: în proiecte reale fixează exact versiunile (verifică ultima versiune pe NuGet).
>
> **`LangVersion latest` pe `net462`:** poți folosi sintaxă C# modernă care nu cere runtime nou (pattern matching, `is not null`, expresii `switch`). Nu ai voie la API-uri care nu există în .NET Framework (de ex. `System.Text.Json` fără pachet, `HttpClient` cu metode .NET 5+).
>
> **Versionarea assembly-ului:** Dataverse identifică un assembly după nume + versiune major.minor + culture + public key token. Dacă schimbi doar build/revision (1.0.**1**.0), înregistrarea existentă se **actualizează**. Dacă schimbi major/minor (1.**1**.0.0), PRT îl tratează ca assembly **nou**, iar step-urile vechi rămân pe versiunea veche.

#### Varianta manuală (fără `pac plugin init`)

```powershell
dotnet new classlib -n RecruitmentCrm.Plugins -f net8.0 -o src\plugins\RecruitmentCrm.Plugins
# editează csproj: <TargetFramework>net462</TargetFramework> (șablonul nu oferă net462 direct)
cd src\plugins\RecruitmentCrm.Plugins
dotnet add package Microsoft.CrmSdk.CoreAssemblies
dotnet add package Microsoft.NETFramework.ReferenceAssemblies --version 1.0.3
# cheie strong-name: din VS → Project Properties → Build → Strong naming → Sign the assembly → <New...>
# sau cu sn.exe (Developer PowerShell for VS):
sn -k RecruitmentCrm.Plugins.snk
```

Apoi adaugă `SignAssembly` și `AssemblyOriginatorKeyFile` ca mai sus și scrie singur `PluginBase` (pasul 2).

**De ce strong name:** Dataverse identifică assembly-urile clasice după *full name*, care include public key token-ul. Fără semnătură, PRT refuză înregistrarea cu o eroare de tipul *assembly must be signed*.

### Pasul 2 — `PluginBase` (10 min)

Păstrează `PluginBase.cs` generat de pac. Restul laboratorului folosește membrii lui: `ILocalPluginContext.PluginExecutionContext`, `.TracingService`, `.PluginUserService`, `.InitiatingUserService`, `.OrgSvcFactory` și `.Trace(...)`. Dacă ai ales varianta manuală, creează `PluginBase.cs` cu un echivalent minimal:

```csharp
// src/plugins/RecruitmentCrm.Plugins/PluginBase.cs  (doar pentru varianta manuală)
using System;
using System.Runtime.CompilerServices;
using System.ServiceModel;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.Plugins
{
    public interface ILocalPluginContext
    {
        IPluginExecutionContext PluginExecutionContext { get; }
        ITracingService TracingService { get; }
        IOrganizationServiceFactory OrgSvcFactory { get; }
        IOrganizationService PluginUserService { get; }      // context.UserId
        IOrganizationService InitiatingUserService { get; }  // context.InitiatingUserId
        IServiceProvider ServiceProvider { get; }
        void Trace(string message, [CallerMemberName] string method = null);
    }

    public sealed class LocalPluginContext : ILocalPluginContext
    {
        public LocalPluginContext(IServiceProvider serviceProvider)
        {
            ServiceProvider = serviceProvider ?? throw new InvalidPluginExecutionException(nameof(serviceProvider));
            PluginExecutionContext = (IPluginExecutionContext)serviceProvider.GetService(typeof(IPluginExecutionContext));
            TracingService = (ITracingService)serviceProvider.GetService(typeof(ITracingService));
            OrgSvcFactory = (IOrganizationServiceFactory)serviceProvider.GetService(typeof(IOrganizationServiceFactory));
            PluginUserService = OrgSvcFactory.CreateOrganizationService(PluginExecutionContext.UserId);
            InitiatingUserService = OrgSvcFactory.CreateOrganizationService(PluginExecutionContext.InitiatingUserId);
        }

        public IPluginExecutionContext PluginExecutionContext { get; }
        public ITracingService TracingService { get; }
        public IOrganizationServiceFactory OrgSvcFactory { get; }
        public IOrganizationService PluginUserService { get; }
        public IOrganizationService InitiatingUserService { get; }
        public IServiceProvider ServiceProvider { get; }

        public void Trace(string message, [CallerMemberName] string method = null)
            => TracingService?.Trace(method == null ? message : $"[{method}] {message}");
    }

    public abstract class PluginBase : IPlugin
    {
        protected string PluginClassName { get; }

        protected PluginBase(Type pluginClassName) => PluginClassName = pluginClassName.ToString();

        public void Execute(IServiceProvider serviceProvider)
        {
            var local = new LocalPluginContext(serviceProvider);
            local.Trace($"Entered {PluginClassName}.Execute() " +
                        $"Message={local.PluginExecutionContext.MessageName} " +
                        $"Stage={local.PluginExecutionContext.Stage} Depth={local.PluginExecutionContext.Depth}");
            try
            {
                ExecuteDataversePlugin(local);
            }
            catch (FaultException<OrganizationServiceFault> ex)
            {
                local.Trace($"OrganizationServiceFault: {ex}");
                throw new InvalidPluginExecutionException($"Eroare în {PluginClassName}: {ex.Detail.Message}", ex);
            }
            finally
            {
                local.Trace($"Exiting {PluginClassName}.Execute()");
            }
        }

        protected virtual void ExecuteDataversePlugin(ILocalPluginContext localPluginContext) { }
    }
}
```

> `InvalidPluginExecutionException` aruncată din `ExecuteDataversePlugin` nu e prinsă de `catch`-ul pentru `FaultException`, deci ajunge neschimbată la platformă. Exact asta vrem.

### Pasul 3 — Pluginul `ValidateOfferDiscountPlugin` (25 min)

Regula de business:

- discount < 0 sau > 30% → **blocat** (`InvalidPluginExecutionException`);
- discount > 15% → se setează automat `rcm_approvalrequired = true`;
- altfel → `rcm_approvalrequired = false`.

Șterge `Plugin1.cs` și creează:

```csharp
// src/plugins/RecruitmentCrm.Plugins/Offers/ValidateOfferDiscountPlugin.cs
using System;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.Plugins.Offers
{
    /// <summary>
    /// Step-uri: Create și Update pe rcm_commercialoffer, PreOperation (20), Synchronous.
    /// Update: filtering attributes = rcm_discountpercent.
    /// </summary>
    public class ValidateOfferDiscountPlugin : PluginBase
    {
        public const string EntityName = "rcm_commercialoffer";
        public const string DiscountAttr = "rcm_discountpercent";
        public const string ApprovalRequiredAttr = "rcm_approvalrequired";
        public const decimal MaxDiscount = 30m;
        public const decimal ApprovalThreshold = 15m;

        // pac generează un constructor cu (unsecure, secure); îl păstrăm
        public ValidateOfferDiscountPlugin(string unsecureConfiguration, string secureConfiguration)
            : base(typeof(ValidateOfferDiscountPlugin)) { }

        public ValidateOfferDiscountPlugin() : base(typeof(ValidateOfferDiscountPlugin)) { }

        protected override void ExecuteDataversePlugin(ILocalPluginContext localContext)
        {
            if (localContext == null) throw new ArgumentNullException(nameof(localContext));
            var context = localContext.PluginExecutionContext;

            // 1. Gărzi: rulăm doar unde trebuie
            if (context.PrimaryEntityName != EntityName) return;
            if (context.MessageName != "Create" && context.MessageName != "Update") return;
            if (!context.InputParameters.Contains("Target") ||
                !(context.InputParameters["Target"] is Entity target)) return;

            // 2. Pe Update, Target conține DOAR coloanele trimise de client
            if (!target.Contains(DiscountAttr))
            {
                localContext.Trace("Discountul nu este în Target – nimic de validat.");
                return;
            }

            decimal discount = target.GetAttributeValue<decimal?>(DiscountAttr) ?? 0m;
            localContext.Trace($"Discount primit: {discount}% (Stage {context.Stage})");

            // 3. Validare dură → excepție → operația se anulează
            if (discount < 0m || discount > MaxDiscount)
            {
                throw new InvalidPluginExecutionException(
                    $"Discountul de {discount}% nu este permis. Valoarea maximă este {MaxDiscount}%.");
            }

            // 4. În PreOperation modificăm Target – se salvează odată cu înregistrarea, fără Update suplimentar
            bool approvalRequired = discount > ApprovalThreshold;
            target[ApprovalRequiredAttr] = approvalRequired;
            localContext.Trace($"rcm_approvalrequired setat la {approvalRequired}.");
        }
    }
}
```

**De ce verificăm `MessageName` și `PrimaryEntityName`:** clasa poate fi înregistrată greșit pe alt mesaj sau altă tabelă (greșeală frecventă în PRT). Gărzile ieftine o fac robustă.

**De ce nu folosim câmpuri de instanță:** Dataverse **cache-uiește instanța** pluginului și o refolosește în paralel pe mai multe thread-uri. Orice stare pusă în câmpuri ar fi împărțită între cereri. Detalii în Ziua 7.

### Pasul 4 — Pluginul de experiment `StageComparisonPlugin` (15 min)

Îl folosim ca să vezi pe viu diferențele dintre stages. Comportamentul se controlează prin **unsecure configuration** (un string setat pe step în PRT):

```csharp
// src/plugins/RecruitmentCrm.Plugins/Diagnostics/StageComparisonPlugin.cs
using System;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.Plugins.Diagnostics
{
    /// <summary>
    /// Plugin DE LABORATOR. Unsecure config: "trace" | "modify" | "throw".
    /// Nu îl lăsa activ după experiment.
    /// </summary>
    public class StageComparisonPlugin : PluginBase
    {
        private readonly string _mode; // readonly, setat în constructor = OK (nu e stare per-request)

        public StageComparisonPlugin(string unsecureConfiguration, string secureConfiguration)
            : base(typeof(StageComparisonPlugin))
        {
            _mode = string.IsNullOrWhiteSpace(unsecureConfiguration) ? "trace" : unsecureConfiguration.Trim().ToLowerInvariant();
        }

        protected override void ExecuteDataversePlugin(ILocalPluginContext localContext)
        {
            var ctx = localContext.PluginExecutionContext;
            string stageName = ctx.Stage == 10 ? "PreValidation" : ctx.Stage == 20 ? "PreOperation" : ctx.Stage == 40 ? "PostOperation" : ctx.Stage.ToString();
            localContext.Trace($"{stageName} | Mode={_mode} | Sync={(ctx.Mode == 0)} | Depth={ctx.Depth} | " +
                               $"InTransaction={ctx.IsInTransaction} | User={ctx.UserId} | Initiating={ctx.InitiatingUserId}");

            if (!(ctx.InputParameters.Contains("Target") && ctx.InputParameters["Target"] is Entity target)) return;

            switch (_mode)
            {
                case "modify":
                    // Efect în 10/20; FĂRĂ efect în 40 (înregistrarea e deja scrisă)
                    target["rcm_name"] = $"[{stageName}] {target.GetAttributeValue<string>("rcm_name")}";
                    break;
                case "throw":
                    throw new InvalidPluginExecutionException($"Excepție de test aruncată din {stageName}.");
            }

            if (ctx.Stage == 40 && ctx.MessageName == "Create" && ctx.OutputParameters.Contains("id"))
                localContext.Trace($"OutputParameters[id] = {ctx.OutputParameters["id"]}");
        }
    }
}
```

> `context.Mode`: 0 = synchronous, 1 = asynchronous. `IsInTransaction` îți arată direct dacă stage-ul rulează în tranzacție. Coloana primară a tabelei custom este `rcm_name`. Dacă ai creat-o cu alt nume (de ex. `rcm_title`), adaptează codul.

### Pasul 5 — Build (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\plugins\RecruitmentCrm.Plugins
dotnet build -c Debug
```

Rezultat așteptat: `bin\Debug\net462\RecruitmentCrm.Plugins.dll` și, datorită `Microsoft.PowerApps.MSBuild.Plugin`, un `RecruitmentCrm.Plugins.1.0.0.nupkg` în `bin\Debug` (locația exactă poate varia). Azi folosim **DLL-ul** (assembly clasic).

Verifică semnătura (Developer PowerShell for VS):

```powershell
sn -T bin\Debug\net462\RecruitmentCrm.Plugins.dll   # afișează "Public key token is ..."
```

### Pasul 6 — Conectează PRT (5 min)

1. `pac tool prt`.
2. *+ CREATE NEW CONNECTION* → **Office 365** → bifează *Display list of available organizations* și *Show Advanced*. Lasă *Online Region* pe *Don't know* sau alege *EMEA*.
3. Autentifică-te cu contul tău. Din listă alege organizația **RCM-DEV**.
4. În arbore apar *Assemblies*, *Packages*, *Service Endpoints* etc.

### Pasul 7 — Înregistrează assembly-ul (10 min)

1. *Register → Register New Assembly*.
2. Pasul 1: alege `bin\Debug\net462\RecruitmentCrm.Plugins.dll`. Apar cele două clase: `ValidateOfferDiscountPlugin` și `StageComparisonPlugin`. Bifează-le pe amândouă.
3. Pasul 3 – *Isolation Mode*: **Sandbox** (singura opțiune în online).
4. Pasul 4 – *Location*: **Database** (assembly-ul e stocat în Dataverse, deci se poate exporta în soluție).
5. *Register Selected Plugins*. Confirmarea arată „1 assembly, 2 plugins registered”.

### Pasul 8 — Înregistrează step-urile pluginului principal (15 min)

Click dreapta pe `RecruitmentCrm.Plugins.Offers.ValidateOfferDiscountPlugin` → *Register New Step*:

| Câmp | Step 1 | Step 2 |
|---|---|---|
| Message | `Create` | `Update` |
| Primary Entity | `rcm_commercialoffer` | `rcm_commercialoffer` |
| Filtering Attributes | — (nu există la Create) | **doar** `rcm_discountpercent` |
| Event Pipeline Stage | **PreOperation** | **PreOperation** |
| Execution Mode | Synchronous | Synchronous |
| Execution Order | 1 | 1 |
| Run in User's Context | Calling User | Calling User |
| Deployment | Server | Server |

> **Filtering attributes:** în dialog, click pe `...` → debifează *Select All* → bifează doar `rcm_discountpercent`. Un step de Update fără filtering attributes rulează la *orice* modificare a ofertei. Este cea mai frecventă problemă de performanță la examen și în proiecte.

### Pasul 9 — Testează în UI (10 min)

În *Recruitment CRM* → *Oferte comerciale*:

1. Creează o ofertă cu discount 10 → se salvează, *Approval required* = **No**.
2. Modifică discountul la 20 → *Approval required* devine **Yes** (refresh dacă nu apare imediat).
3. Pune discount 45 → dialog *Business Process Error* cu mesajul tău, iar înregistrarea **nu** se salvează.
4. Modifică doar `rcm_amount` → pluginul **nu** rulează. Verifică în Plugin Trace Log că nu există intrare nouă pentru `ValidateOfferDiscountPlugin`.

Plugin Trace Log: *Advanced settings* (roata dințată → *Advanced settings*) → *Settings → Customization → Plug-In Trace Log*, sau în app-ul tău, dacă ai adăugat tabela `Plug-in Trace Log`.

### Pasul 10 — Adaugă componentele în soluție (10 min)

PRT înregistrează componentele în **Default Solution**, nu în soluția ta. Pentru ALM:

1. make.powerapps.com → *Solutions* → `RecruitmentCRM` → *Add existing* → *More* → *Developer* → **Plug-in assembly** → `RecruitmentCrm.Plugins`. Denumirile meniurilor se schimbă des: caută *Plug-in assembly* și *Plug-in step* în categoria *Developer* sau *Other*.
2. *Add existing* → *More* → *Developer* → **Plug-in step** → selectează cele 2 step-uri ale `ValidateOfferDiscountPlugin`. Nu adăuga step-urile de experiment.

Alternativă cu PAC CLI. Tipurile de componentă sunt: 91 = PluginAssembly, 92 = SDKMessageProcessingStep. Id-urile le copiezi din PRT (*Properties*).

```powershell
pac solution add-solution-component --solutionUniqueName RecruitmentCRM --component <pluginassemblyid> --componentType 91
pac solution add-solution-component --solutionUniqueName RecruitmentCRM --component <stepid> --componentType 92
```

> Assembly-ul în soluție **nu** aduce automat step-urile. Fără step-uri, după import în RCM-TEST ai codul, dar nimic nu îl apelează.

### Pasul 11 — Experimentul comparativ pe 3 stages (25 min)

Pe `StageComparisonPlugin` înregistrează **trei** step-uri pe `Create` / `rcm_commercialoffer`, toate sync: **PreValidation**, **PreOperation**, **PostOperation**. Folosește unsecure configuration-ul din tabel, rundă cu rundă. Modifici configurația cu *Update Step*.

| Rundă | Config pe step-ul testat | Ce faci | Ce observi |
|---|---|---|---|
| A | `trace` pe toate 3 | creezi o ofertă | în Trace Log: ordinea 10 → 20 → (ValidateOfferDiscount la 20) → 40; `IsInTransaction` = False la 10, True la 20/40; `OutputParameters[id]` doar la 40 |
| B | `modify` pe step-ul **PreValidation** | creezi „Oferta B” | numele salvat începe cu `[PreValidation]` |
| C | `modify` doar pe **PostOperation** | creezi „Oferta C” | numele salvat **nu** se schimbă: Target-ul modificat în 40 e ignorat |
| D | `throw` doar pe **PostOperation** | creezi „Oferta D” | eroare în UI, iar înregistrarea **nu există**: rollback, deși scrierea (stage 30) avusese loc |
| E | `throw` pe **PreValidation** | creezi „Oferta E” | eroare imediat; nici `ValidateOfferDiscountPlugin` nu rulează (nu apare în trace) |
| F | step-ul PostOperation trecut pe **Asynchronous** (*Update Step*), config `throw` | creezi „Oferta F” | înregistrarea **se salvează**; în *Advanced settings → Settings → System Jobs* apare un job **Failed** cu mesajul excepției |

La runda F, bifează apoi *Delete AsyncOperation if StatusCode = Successful*, pune config `trace` și creează încă o ofertă. Jobul reușit dispare din System Jobs.

**Ordinea de execuție:** schimbă *Execution Order* al step-ului PreOperation din experiment la 0 și apoi la 2. Observă în trace cum se mută față de `ValidateOfferDiscountPlugin` (order 1).

La final, **dezactivează** (click dreapta → *Disable*) sau **șterge** cele trei step-uri de experiment.

### Pasul 12 — Actualizarea codului cu `pac plugin push` (5 min)

Modifică mesajul excepției, crește `FileVersion`/`AssemblyVersion` la `1.0.0.1` (doar build/revision) și apoi:

```powershell
dotnet build -c Debug
# pluginId = Id-ul assembly-ului înregistrat (PRT → Properties → Id) sau:
pac plugin list   # dacă versiunea ta de pac oferă comanda; altfel ia Id-ul din PRT
pac plugin push --pluginId <pluginassemblyid> --pluginFile .\bin\Debug\net462\RecruitmentCrm.Plugins.dll --type Assembly
```

> `pac plugin push` **actualizează** un assembly/pachet deja înregistrat. Nu creează step-uri și nu înregistrează assembly-uri noi. Prima înregistrare se face cu PRT (sau prin cod).

### Pasul 13 — Commit (5 min)

Adaugă un `.gitignore` pentru `bin/` și `obj/` (dacă nu ai unul din Ziua 1), apoi:

```powershell
cd C:\roweb\DynamicGit\Learn
git add src/plugins/RecruitmentCrm.Plugins
git commit -m "Ziua 6: ValidateOfferDiscountPlugin + StageComparisonPlugin (net462, signed)"
```

> `.snk`-ul se comite de obicei în repo pentru pluginuri (nu e un secret de securitate, ci o identitate a assembly-ului). În organizații stricte poate sta într-un secure file în pipeline. Decizia se discută în Ziua 22.

---

## 4. Testare și verificare (60 min)

Criterii de acceptanță:

- [ ] Proiectul compilează pe `net462`; DLL-ul are public key token (`sn -T`).
- [ ] În PRT: assembly `RecruitmentCrm.Plugins`, isolation Sandbox, location Database.
- [ ] Step Create + step Update (filtering `rcm_discountpercent`), ambele PreOperation sync.
- [ ] Discount 45 → mesajul tău în dialog, înregistrarea nu se salvează.
- [ ] Discount 20 → `rcm_approvalrequired = Yes`, fără niciun `Update` suplimentar în cod.
- [ ] Update doar pe `rcm_amount` → nicio intrare nouă în Trace Log pentru plugin.
- [ ] Ai rulat rundele A–F și ai notat rezultatele (tabel în notițe).
- [ ] Assembly-ul și cele 2 step-uri apar în soluția `RecruitmentCRM`.
- [ ] Ai făcut cel puțin un `pac plugin push` reușit.
- [ ] Step-urile de experiment sunt dezactivate/șterse.
- [ ] Poți explica oral, în 2 minute: stages, tranzacție, Depth, filtering attributes, sync vs async.
- [ ] Ai rezolvat [testul zilei](../teste/ziua-06-test.md) cu ≥ 80%.

**Test din Web API** (folosește colecția Postman din Ziua 5): `PATCH /api/data/v9.2/rcm_commercialoffers(<id>)` cu `{"rcm_discountpercent": 50}`. Trebuie să primești **400** cu mesajul pluginului. Asta demonstrează că logica nu poate fi ocolită din API.

---

## 5. Capcane frecvente și troubleshooting

| Eroare / simptom | Cauză | Rezolvare |
|---|---|---|
| PRT: *Assembly must be signed* / *strong name* | lipsește `SignAssembly`/`.snk` | activează semnarea, rebuild |
| PRT: *Could not load file or assembly* / tipurile nu apar | ai compilat `net6+`/`net8` | `<TargetFramework>net462</TargetFramework>` |
| *MSB3644 reference assemblies not found* | lipsește targeting pack-ul 4.6.2 | instalează-l din VS Installer sau adaugă `Microsoft.NETFramework.ReferenceAssemblies` |
| La runtime: *Could not load file or assembly 'Newtonsoft.Json'...* | dependență care nu e în sandbox | folosește plugin package (dependent assemblies) sau elimină dependența; ILMerge nu e suportat |
| Pluginul nu rulează la update | filtering attributes greșite, step dezactivat, entitate greșită | verifică step-ul în PRT; caută intrarea în Trace Log |
| Pluginul rulează la fiecare update | lipsesc filtering attributes | setează-le |
| Modificarea din `Target` nu se salvează | step-ul e în PostOperation | mută în PreOperation (sau PreValidation) |
| *This workflow job was canceled because the workflow that started it included an infinite loop* / eroare de Depth | pluginul face `Update` pe aceeași înregistrare la fiecare rulare | modifică `Target` în PreOperation; filtering attributes; compară valorile; ca ultimă soluție, gardă pe `Depth` |
| Utilizatorul vede eroare generică, nu mesajul tău | ai aruncat `Exception`/`NullReferenceException` | aruncă `InvalidPluginExecutionException`; prinde și trasează restul |
| Step async eșuat, dar nimeni nu știe | async nu ajunge la UI | monitorizează System Jobs, alerte, Trace Log |
| După import în TEST nu se întâmplă nimic | ai adăugat assembly-ul în soluție, dar nu și step-urile | adaugă *Plug-in step* în soluție |
| `pac plugin push` eșuează cu *plugin type not found* | ai redenumit/șters o clasă care are step-uri | înregistrează noua clasă din PRT; șterge întâi step-urile clasei vechi |
| Schimbi versiunea 1.0 → 1.1 și apar două assembly-uri | major/minor diferit = assembly nou | ține major.minor fix, incrementează build/revision |

---

## 6. Extensii opționale

1. Înregistrează același plugin pe **`opportunity`** (dacă ai un environment cu Sales). Generalizează-l: citește logical name-ul coloanei de discount din unsecure configuration.
2. Fă ca pragul de 30% să fie configurabil printr-o **environment variable** (`rcm_MaxOfferDiscount`). O citești din plugin prin query pe `environmentvariabledefinition`/`environmentvariablevalue` (Ziua 21).
3. Construiește **plugin package**-ul (`.nupkg` generat la build), înregistrează-l din PRT cu *Register New Package*, într-un environment de test separat, și compară ce apare în soluție.
4. Rulează un import de 50 de oferte (CSV) și observă în Trace Log că pluginul rulează pentru fiecare înregistrare.

---

## 7. Sumar — ce trebuie reținut

- **Stages:** 10 PreValidation (în afara tranzacției pentru operația inițială, înainte de security checks), 20 PreOperation (în tranzacție), 30 MainOperation (platforma; doar Custom API/data providers), 40 PostOperation (în tranzacție dacă e sync).
- **Async** există doar în **PostOperation**, după commit, prin Async Service; erorile apar în **System Jobs** și nu fac rollback.
- **Modifici `Target` în 10/20** ca să schimbi date fără `Update` suplimentar. În 40 modificarea e ignorată.
- `InvalidPluginExecutionException` = mesaj vizibil utilizatorului + **rollback complet** al tranzacției (stages 20–40, sync).
- **Depth** crește la fiecare apel în lanț; peste **8 într-o oră** platforma oprește execuția ca buclă infinită.
- **Filtering attributes** (doar Update): fără ele pluginul rulează la orice modificare, deci risc de recursivitate și cost.
- **Execution order:** valoarea mai mică rulează prima între step-urile din același stage și mesaj.
- **Run in User's Context** schimbă `context.UserId` (impersonare). `InitiatingUserId` rămâne utilizatorul real.
- Pluginurile: **.NET Framework 4.6.2**, `Microsoft.CrmSdk.CoreAssemblies`, **strong name** pentru assembly clasic; Sandbox + Database în online.
- **Dependențe externe → plugin package (NuGet)**. ILMerge nu e suportat.
- PRT: `pac tool prt`. Actualizarea codului: `pac plugin push --pluginId ... --type Assembly|Nuget`. Prima înregistrare și step-urile se fac în PRT.
- PRT scrie în Default Solution. **Adaugă manual assembly-ul ȘI step-urile în soluție.**
- **Delete AsyncOperation if StatusCode = Successful** pe step-urile async, ca să nu umpli `asyncoperation`.
- Major/minor diferit în versiunea assembly-ului = assembly nou. Build/revision = update in place.
