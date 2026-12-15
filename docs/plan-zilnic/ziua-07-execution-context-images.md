# Ziua 07 — Plugin execution context și images

> Săptămâna 2 · ~5,5 h · Traseu Microsoft Learn: *Extend Dataverse with code and Azure compute* — *Understand the execution context*, *Entity images* · Test: [ziua-07-test.md](../teste/ziua-07-test.md)

## Obiectivele zilei

1. Cunoști membrii importanți din `IPluginExecutionContext`: `InputParameters`, `OutputParameters`, `PreEntityImages`, `PostEntityImages`, `SharedVariables`, `Depth`, `MessageName`, `Stage`, `Mode`, `UserId`, `InitiatingUserId`, `ParentContext`.
2. Știi pe dinafară **unde sunt disponibile images** (mesaj × stage).
3. Folosești corect `ITracingService` și `IOrganizationServiceFactory`: `CreateOrganizationService(context.UserId)` față de `null` (SYSTEM).
4. Scrii pluginuri **stateless**, fără câmpuri de instanță mutabile.
5. Aplici tiparul **merge Target + PreImage** ca să afli valoarea „efectivă” a unei coloane, fără `Retrieve`.
6. Extinzi pluginul din Ziua 6 și creezi `OfferChangeAuditPlugin`. Acesta compară valorile vechi cu cele noi și scrie o notă de audit, cu tracing și tratarea erorilor.

## Prerechizite (ce trebuie să existe din zilele anterioare)

| Element | Din ziua | Verificare |
|---|---|---|
| Proiectul `src/plugins/RecruitmentCrm.Plugins` (net462, semnat) | 06 | `dotnet build` trece |
| `ValidateOfferDiscountPlugin` înregistrat: Create + Update, PreOperation | 06 | PRT |
| Plug-in trace log = *All* în RCM-DEV | 06 | System Settings → Customization |
| PRT funcțional (`pac tool prt`) | 06 | se conectează la RCM-DEV |
| Assembly + step-uri în soluția `RecruitmentCRM` | 06 | Solution → Plug-in assemblies / steps |
| Un al doilea utilizator în environment (sau rolul `RCM Sales Manager` atribuit unui coleg/cont de test) | 04 | PPAC → Users |

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Execution context, images, servicii, statelessness |
| Laborator | 150 min | Refactor cu PreImage, `OfferChangeAuditPlugin`, SharedVariables, UserId vs InitiatingUserId |
| Testare + întrebări | 60 min | Checklist + [testul zilei](../teste/ziua-07-test.md) |
| Recapitulare | 30 min | Sumar, commit |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

În documentația Dataverse (*Developer → Plug-ins*):

- **Understand the execution context**;
- **Entity images** (*pre-images and post-images*);
- **Use the tracing service** (Tracing and logging);
- **Write a plug-in** — secțiunea despre design stateless;
- **Pass data between plug-ins** (SharedVariables);
- **Impersonate a user** (Run in User's Context).

Pe Learn, în același traseu *Extend Dataverse with code and Azure compute*, recitește partea despre execution context și images.

### 1.2 Serviciile din `IServiceProvider`

```csharp
public void Execute(IServiceProvider serviceProvider)
{
    var context = (IPluginExecutionContext)serviceProvider.GetService(typeof(IPluginExecutionContext));
    var tracing = (ITracingService)serviceProvider.GetService(typeof(ITracingService));
    var factory = (IOrganizationServiceFactory)serviceProvider.GetService(typeof(IOrganizationServiceFactory));
    var service = factory.CreateOrganizationService(context.UserId);
    // opțional: ILogger (Application Insights) – Microsoft.Xrm.Sdk.PluginTelemetry.ILogger
    // opțional: IServiceEndpointNotificationService – trimite context către Azure Service Bus (Ziua 19)
}
```

| Serviciu | La ce folosește |
|---|---|
| `IPluginExecutionContext` | totul despre evenimentul curent |
| `ITracingService` | scrie în Plugin Trace Log (și în System Job pentru async). Mesajele sunt reținute doar dacă trace log e activ. |
| `IOrganizationServiceFactory` | creează `IOrganizationService` cu identitatea dorită |
| `ILogger` | telemetrie în Application Insights, dacă environment-ul are export configurat |
| `IServiceEndpointNotificationService` | postează contextul către un service endpoint |

### 1.3 `IPluginExecutionContext` — membrii care contează

| Proprietate | Ce conține | Capcane |
|---|---|---|
| `MessageName` | `"Create"`, `"Update"`, `"Delete"`, `"Assign"`, `"rcm_ApproveApplication"`... | string; compară exact |
| `PrimaryEntityName` | logical name (`rcm_commercialoffer`) | — |
| `PrimaryEntityId` | Guid-ul înregistrării | la Create în pre-stages poate fi `Guid.Empty` |
| `Stage` | 10, 20, 30, 40 | — |
| `Mode` | 0 = sync, 1 = async | — |
| `Depth` | adâncimea apelului | 1 = venit direct de la client |
| `InputParameters` | parametrii cererii: `Target` (Entity la Create/Update; **EntityReference** la Delete), `ColumnSet` la Retrieve, `Query` la RetrieveMultiple, parametrii unui Custom API | la Update, `Target` conține **doar coloanele trimise** |
| `OutputParameters` | rezultatul: `id` la Create, `BusinessEntity` la Retrieve, `BusinessEntityCollection` la RetrieveMultiple, response properties la Custom API | populate doar **după** MainOperation (stage 40) |
| `PreEntityImages` / `PostEntityImages` | snapshot-uri configurate pe step, indexate după **alias** | goale dacă nu ai înregistrat image-ul |
| `SharedVariables` | dicționar care trece între pluginurile **aceluiași pipeline** (de ex. Pre → Post) | pentru variabile puse în alt pipeline (parent), caută în `ParentContext.SharedVariables` |
| `UserId` | utilizatorul **în numele căruia rulează step-ul** (*Run in User's Context*) | = InitiatingUserId dacă step-ul e pe *Calling User* |
| `InitiatingUserId` | utilizatorul care a pornit efectiv operația | nu se schimbă cu impersonarea step-ului |
| `BusinessUnitId`, `OrganizationId`, `CorrelationId` | identificatori | `CorrelationId` leagă execuțiile în lanț; folosit și la detecția buclelor |
| `IsInTransaction` | dacă rulează în tranzacția DB | — |
| `ParentContext` | contextul operației care a declanșat-o pe aceasta | la Create, de exemplu, operațiile interne de Assign/SetState pot avea parent |
| `OperationCreatedOn`, `OperationId` | pentru async: momentul și id-ul jobului | — |

> Interfețele noi (`IPluginExecutionContext2` ... `7`) adaugă de exemplu identitatea Entra a inițiatorului, informații despre portal sau user agent. Le obții prin cast: `if (context is IPluginExecutionContext2 c2) ...`. Lista exactă diferă între versiunile SDK, deci verifică în documentație. Pentru examen contează membrii din tabel.

### 1.4 `UserId` vs `InitiatingUserId` și factory-ul

```
Ana (Sales) salvează oferta
   │
   ├─ step cu Run in User's Context = Calling User
   │     UserId = Ana · InitiatingUserId = Ana
   │
   └─ step cu Run in User's Context = "Integration User"
         UserId = Integration User · InitiatingUserId = Ana
```

| Apel | Rulează ca | Când |
|---|---|---|
| `factory.CreateOrganizationService(context.UserId)` | utilizatorul step-ului; respectă rolurile lui | implicit, varianta recomandată |
| `factory.CreateOrganizationService(context.InitiatingUserId)` | utilizatorul care a inițiat | când step-ul e impersonat, dar o anumită operație trebuie verificată pe drepturile utilizatorului real |
| `factory.CreateOrganizationService(null)` | **SYSTEM** (privilegii depline) | doar pentru operații pe care utilizatorul nu are voie să le facă direct, cu justificare clară (de ex. scrierea unui log de audit) |
| `factory.CreateOrganizationService(someUserGuid)` | impersonare explicită | rar; necesită ca utilizatorul de bază să aibă privilegiul „Act on behalf of another user” în anumite scenarii |

> La examen, `null` = SYSTEM user. Riscul: ocolești securitatea. Folosește-l punctual.

### 1.5 Images — snapshot-uri fără `Retrieve`

Un **image** este o copie a înregistrării, configurată pe step: ce coloane conține și sub ce alias.

- **PreImage**: valorile **înainte** de operație.
- **PostImage**: valorile **după** operație. Include și coloanele calculate de platformă sau de alte pluginuri din PreOperation.

**Disponibilitatea images (de memorat):**

| Mesaj | Stage | PreImage | PostImage |
|---|---|---|---|
| Create | PreValidation / PreOperation | ❌ (înregistrarea nu există încă) | ❌ |
| Create | PostOperation | ❌ | ✅ |
| Update | PreValidation / PreOperation | ✅ | ❌ |
| Update | PostOperation | ✅ | ✅ |
| Delete | PreValidation / PreOperation | ✅ | ❌ |
| Delete | PostOperation | ✅ | ❌ (înregistrarea nu mai există) |

> **Regula scurtă:** PreImage nu există la Create. PostImage nu există la Delete și există **doar în PostOperation**. Images sunt suportate și pe alte mesaje care au un `Target` (Assign, SetState, Merge etc.). Verifică lista exactă în documentație. Pentru PreValidation la Update/Delete, verifică ce suportă PRT-ul tău.

**De ce images și nu `Retrieve`:**

- platforma le obține eficient, în aceeași execuție;
- nu consumi un apel suplimentar și nu crești durata tranzacției;
- PreImage este singura metodă sigură de a vedea valoarea veche în PostOperation (un `Retrieve` acolo ar întoarce deja valoarea nouă).

**Bune practici:** pune în image **doar coloanele de care ai nevoie**. Folosește alias-uri constante (`"PreImage"`, `"PostImage"`) și citește-le defensiv: `context.PreEntityImages.TryGetValue("PreImage", out var pre)` sau `Contains(...)`.

### 1.6 Tiparul „merge Target + PreImage”

La Update, `Target` conține doar ce s-a modificat. Ca să aplici o regulă care depinde de **două** coloane (discount și amount) când utilizatorul modifică doar una, ai nevoie de valoarea efectivă:

```
efectiv[col] = Target.Contains(col) ? Target[col] : PreImage[col]
```

```csharp
var effective = new Entity(target.LogicalName, target.Id);
if (preImage != null)
    foreach (var a in preImage.Attributes) effective[a.Key] = a.Value;
foreach (var a in target.Attributes) effective[a.Key] = a.Value;   // Target câștigă
```

Atenție la **null explicit**: `Target["rcm_discountpercent"] = null` înseamnă „utilizatorul a golit câmpul”, nu „nu s-a modificat”. `target.Contains(col)` este `true` și valoarea e `null`.

### 1.7 Pluginuri stateless

Dataverse **păstrează în cache instanța** clasei pluginului și o poate folosi **simultan** pe mai multe thread-uri.

```csharp
public class BadPlugin : IPlugin
{
    private IPluginExecutionContext _context;   // ❌ partajat între cereri concurente
    private int _counter;                       // ❌ race condition
    public void Execute(IServiceProvider sp) { _context = ...; _counter++; }
}
```

- ✅ Ai voie la câmpuri `readonly` setate în constructor din unsecure/secure configuration. Sunt identice pentru toate cererile.
- ✅ Tot ce ține de cerere (context, servicii, entități) e **variabilă locală** sau parametru.
- ❌ Nu ai voie la `static` mutabil pentru cache. Dacă totuși cache-uiești ceva (de ex. metadate), fă-l thread-safe și acceptă că poate dispărea oricând, odată cu procesul sandbox.

### 1.8 `ITracingService`

```csharp
tracing.Trace("Discount vechi {0}, nou {1}", oldValue, newValue);
```

- Mesajele apar în **Plugin Trace Log** (`plugintracelog`) dacă setarea e *Exception* sau *All*. Pentru async, apar și în detaliile System Job-ului dacă jobul eșuează.
- Bufferul de trace per execuție este limitat (în jur de 10 KB; verifică limita curentă). Ce depășește limita se trunchiază, deci scrie mesaje scurte și utile.
- Nu scrie date personale sau secrete în trace. Trace log-urile pot fi citite de administratori.

---

## 2. Setări și instalări

Nu instalezi nimic nou. Ai nevoie de:

| Setare | Unde / cum | De ce | Verificare |
|---|---|---|---|
| **Notes activate pe `rcm_commercialoffer`** | make.powerapps.com → Solutions → `RecruitmentCRM` → Tables → *Ofertă comercială* → *Properties* → *Advanced options* → bifează **Enable attachments (including notes and files)** → Save → Publish | `OfferChangeAuditPlugin` creează o `annotation` (notă) legată de ofertă. Fără opțiunea asta, crearea eșuează (`objectid` nu acceptă tabela). | Pe formularul ofertei apare tab-ul *Timeline* cu notele. Dacă formularul nu are *Timeline*, adaugă controlul în form designer. |
| Un utilizator „de serviciu” pentru impersonare | folosește un al doilea utilizator existent (de ex. cel cu rolul `RCM Sales Manager`) | experimentul *Run in User's Context* | apare în dropdown-ul din PRT |
| Plugin trace log = *All* | rămâne din Ziua 6 | vezi trace-urile de azi | — |

> **Notă:** opțiunea *Enable attachments* **nu se poate dezactiva** după ce o activezi. Pe o tabelă de laborator nu contează. În proiecte reale, gândește-te înainte.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Helper pentru images și valori efective (15 min)

```csharp
// src/plugins/RecruitmentCrm.Plugins/Common/ContextExtensions.cs
using System;
using Microsoft.Xrm.Sdk;

namespace RecruitmentCrm.Plugins.Common
{
    public static class ContextExtensions
    {
        public const string PreImageAlias = "PreImage";
        public const string PostImageAlias = "PostImage";

        public static Entity GetTargetEntity(this IPluginExecutionContext ctx) =>
            ctx.InputParameters.Contains("Target") ? ctx.InputParameters["Target"] as Entity : null;

        public static Entity GetPreImage(this IPluginExecutionContext ctx, string alias = PreImageAlias) =>
            ctx.PreEntityImages != null && ctx.PreEntityImages.Contains(alias) ? ctx.PreEntityImages[alias] : null;

        public static Entity GetPostImage(this IPluginExecutionContext ctx, string alias = PostImageAlias) =>
            ctx.PostEntityImages != null && ctx.PostEntityImages.Contains(alias) ? ctx.PostEntityImages[alias] : null;

        /// <summary>Valoarea efectivă: din Target dacă e prezentă (chiar și null), altfel din PreImage.</summary>
        public static T GetEffectiveValue<T>(Entity target, Entity preImage, string attribute)
        {
            if (target != null && target.Contains(attribute)) return target.GetAttributeValue<T>(attribute);
            return preImage != null ? preImage.GetAttributeValue<T>(attribute) : default(T);
        }

        /// <summary>Entitate care combină PreImage cu Target (Target câștigă).</summary>
        public static Entity Merge(Entity target, Entity preImage)
        {
            if (target == null) throw new ArgumentNullException(nameof(target));
            var merged = new Entity(target.LogicalName, target.Id);
            if (preImage != null)
                foreach (var kv in preImage.Attributes) merged[kv.Key] = kv.Value;
            foreach (var kv in target.Attributes) merged[kv.Key] = kv.Value;
            return merged;
        }
    }
}
```

### Pasul 2 — Refactor `ValidateOfferDiscountPlugin` cu PreImage (25 min)

Regula nouă (schimbare de business): aprobarea e necesară dacă discountul > 15% **sau** valoarea discountului (`amount × discount / 100`) > 10.000. Pluginul trebuie să ruleze și când se modifică **doar** `rcm_amount`. Discountul vine atunci din PreImage, fără `Retrieve`.

Înlocuiește conținutul fișierului:

```csharp
// src/plugins/RecruitmentCrm.Plugins/Offers/ValidateOfferDiscountPlugin.cs
using System;
using Microsoft.Xrm.Sdk;
using RecruitmentCrm.Plugins.Common;

namespace RecruitmentCrm.Plugins.Offers
{
    /// <summary>
    /// Create + Update pe rcm_commercialoffer, PreOperation, Sync.
    /// Update: filtering attributes = rcm_discountpercent, rcm_amount;
    ///         PreImage "PreImage" cu rcm_discountpercent, rcm_amount, rcm_approvalrequired.
    /// </summary>
    public class ValidateOfferDiscountPlugin : PluginBase
    {
        public const string EntityName = "rcm_commercialoffer";
        public const string DiscountAttr = "rcm_discountpercent";
        public const string AmountAttr = "rcm_amount";
        public const string ApprovalRequiredAttr = "rcm_approvalrequired";
        public const string SharedKeyApprovalChanged = "rcm_ApprovalFlagChanged";

        public const decimal MaxDiscount = 30m;
        public const decimal ApprovalThreshold = 15m;
        public const decimal DiscountValueThreshold = 10000m;

        public ValidateOfferDiscountPlugin(string unsecureConfiguration, string secureConfiguration)
            : base(typeof(ValidateOfferDiscountPlugin)) { }

        public ValidateOfferDiscountPlugin() : base(typeof(ValidateOfferDiscountPlugin)) { }

        protected override void ExecuteDataversePlugin(ILocalPluginContext localContext)
        {
            var ctx = localContext.PluginExecutionContext;
            if (ctx.PrimaryEntityName != EntityName) return;
            if (ctx.MessageName != "Create" && ctx.MessageName != "Update") return;

            Entity target = ctx.GetTargetEntity();
            if (target == null) return;

            if (!target.Contains(DiscountAttr) && !target.Contains(AmountAttr))
            {
                localContext.Trace("Nici discount, nici amount în Target – ies.");
                return;
            }

            Entity pre = ctx.MessageName == "Update" ? ctx.GetPreImage() : null;
            if (ctx.MessageName == "Update" && pre == null)
            {
                // configurare greșită a step-ului: preferăm să eșuăm vizibil decât să decidem greșit
                throw new InvalidPluginExecutionException(
                    "Configurare plugin invalidă: lipsește PreImage 'PreImage' pe step-ul de Update.");
            }

            decimal discount = ContextExtensions.GetEffectiveValue<decimal?>(target, pre, DiscountAttr) ?? 0m;
            decimal amount = ContextExtensions.GetEffectiveValue<Money>(target, pre, AmountAttr)?.Value ?? 0m;
            localContext.Trace($"Valori efective: discount={discount}%, amount={amount}");

            if (discount < 0m || discount > MaxDiscount)
                throw new InvalidPluginExecutionException(
                    $"Discountul de {discount}% nu este permis. Valoarea maximă este {MaxDiscount}%.");

            decimal discountValue = Math.Round(amount * discount / 100m, 2);
            bool approvalRequired = discount > ApprovalThreshold || discountValue > DiscountValueThreshold;

            bool previous = pre?.GetAttributeValue<bool?>(ApprovalRequiredAttr) ?? false;
            target[ApprovalRequiredAttr] = approvalRequired;

            // comunicăm către PostOperation (același pipeline) că flag-ul s-a schimbat
            ctx.SharedVariables[SharedKeyApprovalChanged] = previous != approvalRequired;
            localContext.Trace($"discountValue={discountValue}; approvalRequired {previous} -> {approvalRequired}");
        }
    }
}
```

**Observații:**

- Pe Create nu există PreImage, iar `GetEffectiveValue` citește direct din `Target`.
- Pentru `Money` folosim `GetAttributeValue<Money>(...)?.Value`. `rcm_amount` e currency, deci tipul în SDK e `Money`.
- `SharedVariables` acceptă valori serializabile simple (bool, string, int, Guid, EntityReference...). Nu pune obiecte complexe.

### Pasul 3 — `OfferChangeAuditPlugin` (PostOperation, Pre + Post images) (30 min)

Scrie o notă pe ofertă atunci când discountul se schimbă efectiv. Pune în notă valoarea veche, valoarea nouă și cine a făcut modificarea.

```csharp
// src/plugins/RecruitmentCrm.Plugins/Offers/OfferChangeAuditPlugin.cs
using System;
using System.ServiceModel;
using Microsoft.Xrm.Sdk;
using RecruitmentCrm.Plugins.Common;

namespace RecruitmentCrm.Plugins.Offers
{
    /// <summary>
    /// Update pe rcm_commercialoffer, PostOperation, Synchronous, execution order 1.
    /// Filtering attributes: rcm_discountpercent, rcm_amount.
    /// PreImage  "PreImage"  : rcm_discountpercent, rcm_amount
    /// PostImage "PostImage" : rcm_discountpercent, rcm_amount, rcm_approvalrequired, rcm_name
    /// </summary>
    public class OfferChangeAuditPlugin : PluginBase
    {
        public OfferChangeAuditPlugin(string unsecureConfiguration, string secureConfiguration)
            : base(typeof(OfferChangeAuditPlugin)) { }

        public OfferChangeAuditPlugin() : base(typeof(OfferChangeAuditPlugin)) { }

        protected override void ExecuteDataversePlugin(ILocalPluginContext localContext)
        {
            var ctx = localContext.PluginExecutionContext;
            if (ctx.MessageName != "Update" || ctx.Stage != 40) return;

            Entity pre = ctx.GetPreImage();
            Entity post = ctx.GetPostImage();
            if (pre == null || post == null)
                throw new InvalidPluginExecutionException("OfferChangeAuditPlugin: lipsesc PreImage/PostImage pe step.");

            decimal? oldDiscount = pre.GetAttributeValue<decimal?>(ValidateOfferDiscountPlugin.DiscountAttr);
            decimal? newDiscount = post.GetAttributeValue<decimal?>(ValidateOfferDiscountPlugin.DiscountAttr);
            decimal? oldAmount = pre.GetAttributeValue<Money>(ValidateOfferDiscountPlugin.AmountAttr)?.Value;
            decimal? newAmount = post.GetAttributeValue<Money>(ValidateOfferDiscountPlugin.AmountAttr)?.Value;

            // Target poate conține coloana chiar dacă valoarea nu s-a schimbat → comparăm efectiv
            if (oldDiscount == newDiscount && oldAmount == newAmount)
            {
                localContext.Trace("Valorile nu s-au schimbat efectiv – nu scriu nota.");
                return;
            }

            bool approvalChanged = ctx.SharedVariables.Contains(ValidateOfferDiscountPlugin.SharedKeyApprovalChanged)
                                   && (bool)ctx.SharedVariables[ValidateOfferDiscountPlugin.SharedKeyApprovalChanged];

            string text =
                $"Discount: {Format(oldDiscount)}% → {Format(newDiscount)}%\n" +
                $"Valoare: {Format(oldAmount)} → {Format(newAmount)}\n" +
                $"Aprobare necesară: {post.GetAttributeValue<bool?>(ValidateOfferDiscountPlugin.ApprovalRequiredAttr)}" +
                (approvalChanged ? " (MODIFICAT)" : string.Empty) + "\n" +
                $"Modificat de (InitiatingUserId): {ctx.InitiatingUserId}; rulează ca (UserId): {ctx.UserId}; Depth: {ctx.Depth}";

            var note = new Entity("annotation")
            {
                ["subject"] = "Audit modificare ofertă",
                ["notetext"] = text,
                ["objectid"] = new EntityReference(ctx.PrimaryEntityName, ctx.PrimaryEntityId)
            };

            try
            {
                // rulează cu identitatea step-ului (UserId), deci respectă securitatea
                Guid noteId = localContext.PluginUserService.Create(note);
                localContext.Trace($"Notă creată: {noteId}");
            }
            catch (FaultException<OrganizationServiceFault> ex)
            {
                localContext.Trace($"Eroare la crearea notei: {ex.Detail.ErrorCode:X} {ex.Detail.Message}");
                throw new InvalidPluginExecutionException(
                    "Nu s-a putut salva nota de audit pentru ofertă. Contactează administratorul.", ex);
            }
        }

        private static string Format(decimal? value) => value.HasValue ? value.Value.ToString("0.##") : "(gol)";
    }
}
```

> **De ce sync și nu async?** `SharedVariables` puse în PreOperation se văd sigur în PostOperation sync, în același pipeline. Nota apare imediat în timeline. Dacă latența contează, poți trece step-ul pe async. Pierzi atunci rollback-ul comun și te expui la erori „silențioase”. Testează dacă SharedVariables ajung și în contextul async: documentația spune că sunt serializate odată cu contextul, dar verifică.

### Pasul 4 — Build și actualizarea assembly-ului (10 min)

```powershell
cd C:\roweb\DynamicGit\Learn\src\plugins\RecruitmentCrm.Plugins
# incrementează FileVersion / AssemblyVersion build/revision (ex. 1.0.1.0), NU major/minor
dotnet build -c Debug
```

În PRT: selectează assembly-ul → *Update* → alege DLL-ul nou → bifează noua clasă `OfferChangeAuditPlugin` → *Update Selected Plugins*. `pac plugin push` actualizează doar DLL-ul. Clasa nouă devine plugin type la update în PRT; verifică dacă versiunea ta de `pac plugin push` adaugă automat tipurile noi.

### Pasul 5 — Actualizează step-ul de Update al validării + PreImage (10 min)

1. În PRT, pe step-ul `Update` al `ValidateOfferDiscountPlugin` → *Update Step* → Filtering Attributes: `rcm_discountpercent`, **`rcm_amount`**.
2. Click dreapta pe step → **Register New Image**:
   - Image Type: **Pre Image**;
   - Name și Entity Alias: **`PreImage`** (alias-ul e cheia din cod);
   - Parameters (coloane): `rcm_discountpercent`, `rcm_amount`, `rcm_approvalrequired`.
3. *Register Image*.

### Pasul 6 — Înregistrează `OfferChangeAuditPlugin` (10 min)

1. *Register New Step*: Update / `rcm_commercialoffer` / **PostOperation** / Synchronous / order 1 / filtering: `rcm_discountpercent`, `rcm_amount`.
2. *Register New Image* → **Both** (Pre și Post) sau două imagini separate:
   - Pre, alias `PreImage`: `rcm_discountpercent`, `rcm_amount`;
   - Post, alias `PostImage`: `rcm_discountpercent`, `rcm_amount`, `rcm_approvalrequired`, `rcm_name`.
3. Adaugă noul step în soluția `RecruitmentCRM` (*Add existing → Plug-in step*). Images sunt subcomponente ale step-ului și vin odată cu el.

### Pasul 7 — Teste funcționale (20 min)

| # | Acțiune | Rezultat așteptat |
|---|---|---|
| 1 | Ofertă nouă: amount 50.000, discount 10% | Approval = **No** (valoare discount 5.000) |
| 2 | Modifici **doar** amount la 150.000 | Approval = **Yes** (15.000 > 10.000); notă nouă: „Valoare: 50000 → 150000 … (MODIFICAT)”. În trace, discountul a venit din PreImage. |
| 3 | Modifici discountul la 10 din nou (aceeași valoare) din Web API: `PATCH` cu `{"rcm_discountpercent":10}` | pluginul de audit rulează (coloana e în Target), dar **nu** scrie notă: valorile nu s-au schimbat |
| 4 | Discount 35% | eroare de validare; **nicio notă** (rollback) |
| 5 | Șterge temporar PreImage-ul de pe step-ul de validare și modifică amount | eroare clară „lipsește PreImage”. Reînregistrează image-ul. |

### Pasul 8 — Experiment `UserId` vs `InitiatingUserId` (15 min)

1. *Update Step* pe `OfferChangeAuditPlugin` → **Run in User's Context** = al doilea utilizator (de ex. cel cu `RCM Sales Manager`).
2. Modifică discountul unei oferte cu contul tău.
3. În notă: `InitiatingUserId` = tu, `UserId` = utilizatorul selectat. *Created By* al notei = utilizatorul selectat, pentru că `PluginUserService` folosește `context.UserId`.
4. Dacă utilizatorul impersonat **nu** are privilegiul *Create* pe `Note` (Annotation), operația eșuează. Ai demonstrat că serviciul creat cu `UserId` respectă securitatea.
5. Opțional: schimbă temporar în cod `localContext.OrgSvcFactory.CreateOrganizationService(null)` și observă că *Created By* al notei devine **SYSTEM**. Revino apoi la `PluginUserService`.
6. Pune step-ul înapoi pe **Calling User**.

### Pasul 9 — `ParentContext` și Depth (10 min)

Adaugă temporar în `OfferChangeAuditPlugin`, la început:

```csharp
var parent = ctx.ParentContext;
int level = 0;
while (parent != null)
{
    localContext.Trace($"Parent[{level++}]: {parent.MessageName} {parent.PrimaryEntityName} Stage={parent.Stage}");
    parent = parent.ParentContext;
}
```

Fă un update al ofertei dintr-un **cloud flow** sau dintr-un alt plugin (dacă ai), apoi direct din UI. Compară `Depth` și lanțul de parent contexts din trace. Șterge codul după experiment.

### Pasul 10 — Commit (5 min)

```powershell
cd C:\roweb\DynamicGit\Learn
git add src/plugins/RecruitmentCrm.Plugins
git commit -m "Ziua 7: PreImage merge, OfferChangeAuditPlugin (Pre/Post images, SharedVariables)"
```

Exportă și despachetează soluția (comenzi din Ziua 1). Așa vezi în Git cum arată step-urile și images în XML:

```powershell
pac solution export --name RecruitmentCRM --path .\out\RecruitmentCRM.zip --overwrite
pac solution unpack --zipfile .\out\RecruitmentCRM.zip --folder .\src\solutions\RecruitmentCRM --allowDelete
```

Caută în `src/solutions/RecruitmentCRM/SdkMessageProcessingSteps/` fișierele `.xml`. Conțin `FilteringAttributes`, `Stage`, `Mode` și imaginile.

---

## 4. Testare și verificare (60 min)

- [ ] `ValidateOfferDiscountPlugin` pe Update are filtering `rcm_discountpercent, rcm_amount` și PreImage `PreImage`.
- [ ] Modificarea doar a amount-ului recalculează approval, fără niciun `Retrieve` în cod.
- [ ] `OfferChangeAuditPlugin` scrie nota doar când valorile se schimbă efectiv.
- [ ] O validare eșuată nu lasă notă orfană (rollback demonstrat).
- [ ] Trace-ul arată valorile efective și sursa lor.
- [ ] Ai demonstrat diferența `UserId` / `InitiatingUserId` și efectul `CreateOrganizationService(null)`.
- [ ] Clasele nu au câmpuri de instanță mutabile (verifică manual codul).
- [ ] Step-ul nou e în soluție; în XML-ul unpacked vezi images.
- [ ] Poți reproduce din memorie tabelul de disponibilitate a images.
- [ ] [Testul zilei](../teste/ziua-07-test.md) ≥ 80%.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| `KeyNotFoundException` la `PreEntityImages["PreImage"]` | image neînregistrat sau alias diferit (`preimage` ≠ `PreImage`) | verifică alias-ul în PRT; citește defensiv cu `Contains` |
| PreImage lipsește la Create | nu există prin definiție | tratează explicit Create (`pre == null`) |
| PostImage gol în PreOperation | PostImage există doar în PostOperation | mută step-ul sau folosește Target |
| PostImage nu conține coloana | coloana nu e în lista de *Parameters* a image-ului | adaug-o în image (evită *All attributes*) |
| `InvalidCastException` la `GetAttributeValue<decimal>` pe currency | tipul este `Money` | `GetAttributeValue<Money>(...)?.Value` |
| Choice citit ca `int` → excepție | tipul este `OptionSetValue` | `GetAttributeValue<OptionSetValue>(...)?.Value` |
| Rezultate aleatorii sub sarcină | stare în câmpuri de instanță | mută totul în variabile locale |
| `SharedVariables` gol în PostOperation | pluginul care setează rulează în alt pipeline (de ex. cel părinte) sau după cel care citește | verifică stage/order; caută în `ParentContext.SharedVariables` |
| *Principal user is missing prvCreateNote privilege* | step impersonat pe un user fără privilegii | acordă privilegiul sau rulează ca alt user |
| Nota nu se poate crea pe ofertă | tabela nu are notes activate | *Enable attachments* pe tabelă |
| Trace log trunchiat | ai depășit bufferul de trace | mesaje concise; nu loga entități întregi |

---

## 6. Extensii opționale

1. Fă `OfferChangeAuditPlugin` **async** (cu *Delete AsyncOperation if successful*) și compară: latența în UI, ce se întâmplă cu SharedVariables, unde apar erorile.
2. Adaugă un step pe **Delete** `rcm_commercialoffer` în PreValidation, cu PreImage. Blochează ștergerea dacă `rcm_approvalrequired = true`. De ce PreValidation e potrivit pentru Delete? Pentru că rulează înaintea cascadelor.
3. Folosește `ILogger` (`Microsoft.Xrm.Sdk.PluginTelemetry.ILogger`) în locul tracing-ului, dacă environment-ul are Application Insights conectat (Ziua 25).
4. Scrie o metodă generică `HasChanged(Entity target, Entity pre, string attr)` care tratează corect `Money`, `OptionSetValue`, `EntityReference` și `null`.

---

## 7. Sumar — ce trebuie reținut

- `InputParameters["Target"]` = `Entity` la Create/Update (pe Update **doar coloanele trimise**), `EntityReference` la Delete.
- `OutputParameters` se populează după MainOperation: `id` la Create, rezultatul Retrieve/RetrieveMultiple, output-ul Custom API.
- **PreImage:** nu există la Create. **PostImage:** doar în PostOperation, nu există la Delete.
- Images = snapshot-uri configurate pe step (alias + coloane). Sunt mai ieftine și mai corecte decât `Retrieve`. Pune doar coloanele necesare.
- **Merge Target + PreImage** dă valoarea efectivă când regula depinde de mai multe coloane.
- `UserId` = identitatea step-ului (*Run in User's Context*); `InitiatingUserId` = utilizatorul real care a pornit operația.
- `CreateOrganizationService(context.UserId)` respectă securitatea. `CreateOrganizationService(null)` = **SYSTEM**, folosit punctual.
- `SharedVariables` transmit date între pluginurile aceluiași pipeline (Pre → Post). Pentru un pipeline părinte, caută în `ParentContext`.
- `Depth` și `ParentContext` arată lanțul de apeluri. Primul apel de la client are Depth 1.
- **Stateless:** instanța pluginului e cache-uită și folosită concurent, deci nu ține date despre cerere în câmpuri. Câmpurile readonly din config sunt OK.
- `ITracingService` scrie în Plugin Trace Log (Off/Exception/All). Bufferul e limitat, deci mesajele trebuie să fie concise și fără date sensibile.
- Tipuri SDK: currency → `Money`, choice → `OptionSetValue`, lookup → `EntityReference`, yes/no → `bool`.
- Images sunt subcomponente ale step-ului. Vin în soluție odată cu step-ul.
