# Ziua 21 — Solutions și ALM

> Săptămâna 5 · ~5,5 h · Traseu Microsoft Learn: *Design and deliver secure Power Platform solutions* → module de Application lifecycle management (ALM) cu Power Platform · Test: [ziua-21-test.md](../teste/ziua-21-test.md)

---

## Obiectivele zilei

La finalul zilei trebuie să poți:

1. Explica diferența dintre soluțiile **unmanaged** și **managed** și unde se folosește fiecare (DEV vs TEST/PROD).
2. Desena modelul de **solution layering**: *system layer → managed layers → unmanaged (active) layer* și explica „top wins” vs **merge** (forms, sitemap, ribbon/command bar).
3. Folosi **See solution layers** și **Remove active customizations** ca să repari un component „blocat” de o modificare unmanaged.
4. Analiza **dependencies** (Show dependencies, *Required by / Uses*) și rezolva o eroare de **missing dependency** la import.
5. Construi soluții **segmentate** (*Add existing* fără / cu *required components*, doar anumite coloane / forme).
6. Crea **environment variables** (inclusiv **Secret** din Azure Key Vault) și **connection references**; înțelege *default value* vs *current value* și **deployment settings file**.
7. Aplica **solution versioning** (`major.minor.build.revision`) și alege corect între **update**, **upgrade** (inclusiv *stage for upgrade* + *apply*) și **patch**.
8. Explica ce se întâmplă la **delete/uninstall** al unei soluții managed (pierdere de date!).
9. Rula **solution checker** din portal și cu `pac solution check`.
10. Propune o strategie de **publisher** și de **multiple solutions** pentru proiectul Recruitment CRM.

## Prerechizite

- Environment-urile `RCM-DEV` și `RCM-TEST` există (Ziua 1; dacă `RCM-TEST` nu e creat încă, vezi secțiunea 2.1).
- Soluția unmanaged `RecruitmentCRM` (publisher `recruitmentlab`, prefix `rcm`) conține tabelele din Ziua 2, aplicația model-driven din Ziua 3, rolurile din Ziua 4, pluginurile/Custom API din săptămâna 2, PCF-ul din Ziua 14, code app-ul din Ziua 15 și flow-urile din Ziua 16–17.
- PAC CLI instalat și autentificat (`pac auth list`).
- Un abonament Azure (pentru Key Vault; trial/Visual Studio subscription e suficient).
- Repository Git local `Learn/` cu commit-ul `week-4`.

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Managed vs unmanaged, layering, merge, dependencies, segmentare, env vars, connection references, versioning, update/upgrade/patch, checker |
| Laborator | 150 min | Env vars + Key Vault secret, connection references, export managed, import în RCM-TEST, test layering, upgrade vs update, patch, checker |
| Testare + întrebări | 60 min | Checklist secțiunea 4 + [testul zilei](../teste/ziua-21-test.md) |
| Recapitulare | 30 min | Sumar, notițe în `exam-prep/greseli/`, commit |

---

## 1. Teorie (90 min)

### 1.1 Module Microsoft Learn de parcurs

Caută pe Microsoft Learn (în traseul *Design and deliver secure Power Platform solutions* și în documentația „Application lifecycle management (ALM) with Microsoft Power Platform”):

- *Introduction to solutions* / *Solution concepts* (managed, unmanaged, layering)
- *Solution layers* și *Merge behavior*
- *Dependency tracking for solution components*
- *Use segmented solutions*
- *Environment variables overview* + *Use Azure Key Vault secrets*
- *Connection references*
- *Update solutions*, *Upgrade or update a solution*, *Create solution patches*
- *Use solution checker*
- *Organize your solutions* (single vs multiple solutions, publisher)

### 1.2 Managed vs unmanaged

| Aspect | Unmanaged | Managed |
|---|---|---|
| Unde | **DEV** (sursa adevărului; împreună cu Git) | **TEST / UAT / PROD** |
| Editabil | Da, componentele se modifică direct | Nu direct (doar dacă *managed properties* permit customizare; modificările creează un layer unmanaged deasupra) |
| Ștergere soluție | Șterge doar **containerul**; componentele rămân în environment | Șterge **componentele** și **datele** din tabelele/coloanele custom ale soluției |
| Export | Se poate exporta ca unmanaged sau managed | **Nu** se poate re-exporta (un managed nu devine sursă) |
| Layer | „Active” (unmanaged layer) – unul singur per component | Câte un layer per soluție managed |

> Regula de examen: **dezvolți unmanaged, livrezi managed**. Nu importa niciodată unmanaged în producție (componentele nu mai pot fi eliminate curat și modificările se suprascriu necontrolat).

**Managed properties**: pentru fiecare component (tabelă, coloană, formular) poți seta în DEV dacă poate fi customizat după ce e livrat managed (ex. *Can be customized* = False). Util pentru ISV-uri.

### 1.3 Solution layering

```
           Ce vede utilizatorul (runtime behavior) = rezultatul de sus
 ┌──────────────────────────────────────────────────────────┐
 │  Unmanaged layer  ("Active")  ← modificări directe în env  │  ← TOP
 ├──────────────────────────────────────────────────────────┤
 │  Managed layer: RecruitmentCRM 1.2.0.0  (instalată ultima) │
 ├──────────────────────────────────────────────────────────┤
 │  Managed layer: RecruitmentCRM_Patch_xxx / alt ISV         │
 ├──────────────────────────────────────────────────────────┤
 │  Managed layer: soluții Microsoft (ex. msdynce_*)          │
 ├──────────────────────────────────────────────────────────┤
 │  System layer (Dataverse de bază)                          │  ← BOTTOM
 └──────────────────────────────────────────────────────────┘
```

- **Managed layers** se ordonează după ordinea instalării (ultima instalată stă deasupra). Excepție: o soluție *upgrade-uită* își păstrează poziția; **patch-urile** stau deasupra soluției părinte.
- **Unmanaged layer** este unul singur și stă **mereu deasupra**. Orice modificare făcută direct în TEST/PROD (de ex. un admin schimbă eticheta unei coloane) ajunge aici și **ascunde** versiunile noi importate managed → „am importat soluția dar nu se vede modificarea”.
- **„Top wins”** pentru majoritatea componentelor (atribute, view-uri, web resources, plugin steps…): câștigă layer-ul cel mai de sus.
- **Merge** pentru: **forms**, **sitemap** (app navigation), **ribbon / command bar** (RibbonDiffXml), **model-driven app** (app module components). Aici platforma combină diferențele din toate layer-ele.

**See solution layers**: în make.powerapps.com → Solutions → (orice soluție) → selectezi componentul → `…` → **Advanced → See solution layers**. Vezi lista de layere, ordinea și proprietățile modificate în fiecare.

**Remove active customizations** (fostul „Remove unmanaged layer”): din același ecran, elimini layer-ul unmanaged al componentului → componentul revine la valoarea din cel mai de sus layer managed. **Ireversibil**: modificările unmanaged se pierd. Pentru tabele/coloane, *datele* nu se pierd, doar customizarea.

### 1.4 Dependencies

- Fiecare component poate avea dependențe: un formular folosește coloane, un view folosește o tabelă, un flow folosește o connection reference, un plugin step depinde de assembly.
- În portal: component → `…` → **Advanced → Show dependencies**. Tab-uri: **Required by** (cine depinde de mine — mă împiedică să fiu șters) și **Uses** (de cine depind).
- La **import**, dacă soluția face referire la un component care nu există în target și nu e în zip → eroare de tip *„The import of solution X failed. The following solution cannot be imported: X. Some dependencies are missing.”* cu lista componentelor lipsă (și soluția care le conține).
  - Remediere: (a) adaugi componentul în soluție (*Add required components*), (b) instalezi mai întâi soluția prerechizită, (c) elimini referința.
- **Ștergere blocată**: nu poți șterge un component (sau uninstala o soluție managed) cât timp alt component/alt managed solution depinde de el.
- `pac solution check` și „Solution checker” nu verifică dependențele de import — doar calitatea codului/configurației.

### 1.5 Segmented solutions și Add existing

Când adaugi o tabelă existentă (mai ales una standard ca `account`) în soluție:

```
Add existing → Table → account
 ├─ [ ] Include all objects        → toată tabela (toate coloanele, formele, view-urile)
 ├─ [x] Include table metadata     → doar setările tabelei (display name, audit…)
 └─ Select objects → doar coloanele / formele / view-urile alese (ex. doar formularul Main)
```

- **Segmentarea** = adaugi **doar** ce ai modificat. Avantaje: soluții mai mici, mai puține conflicte de layer, nu „revendici” componente standard pe care nu le-ai modificat.
- **Add required components**: după adăugare, portalul îți poate adăuga automat dependențele (ex. adaugi un formular → include coloanele custom folosite). Când adaugi un component existent, dialogul te întreabă dacă incluzi componentele necesare. **Atenție**: pentru tabele standard poate trage componente pe care nu vrei să le livrezi; preferă să adaugi *doar* componentele custom necesare.
- Regula: tabelele **custom** create de tine (prefix `rcm_`) se pot adăuga integral; tabelele **standard** (account, contact) se adaugă segmentat.

### 1.6 Environment variables

Componentă de soluție compusă din două tabele:

| Tabelă | Conținut | Observații |
|---|---|---|
| `environmentvariabledefinition` | schema name, tip, **default value** | Călătorește în soluție |
| `environmentvariablevalue` | **current value** (valoarea per environment) | Opțională; dacă există, **suprascrie** default value |

Tipuri: **Decimal number**, **Text**, **JSON**, **Yes/No**, **Data source** (ex. site SharePoint / listă, folosit de conectori) și **Secret** (referință la Azure Key Vault).

```
Valoarea efectivă = Current value (dacă există) ?? Default value
```

Best practice ALM:

1. În DEV setezi default + current pentru dezvoltare.
2. **Înainte de export**, **elimini current value din soluție** (portal: Environment variable → `…` → *Remove from this solution* pe valoare — sau pur și simplu nu o incluzi). Altfel valoarea DEV ajunge în TEST.
3. La import: în portal ești rugat să completezi valorile lipsă; în CI/CD furnizezi un **deployment settings file** (JSON).

**Secret (Azure Key Vault)** — valoarea nu stă în Dataverse; env var stochează *referința*:

```
/subscriptions/{subscriptionId}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/{vaultName}/secrets/{secretName}
```

Cerințe (verifică în documentație — se schimbă ocazional):
- Resource provider **`Microsoft.PowerPlatform`** înregistrat în abonamentul Azure.
- Utilizatorul care creează env var are acces de citire la Key Vault (rol **Key Vault Secrets User** sau echivalent în access policy).
- Aplicația enterprise **Dataverse** (service principal-ul platformei) are rolul **Key Vault Secrets User** pe vault (cu Azure RBAC) sau *Get* pe secrets (access policy).
- Secretele sunt consumate de cloud flows / conectori (custom connectors) și pot fi citite programatic cu mesajul `RetrieveEnvironmentVariableSecretValue` (privilegiu dedicat; nu se afișează în UI). Nu le citi din JavaScript client-side.

**Deployment settings file** (generat cu `pac solution create-settings`, detaliat în Ziua 22):

```json
{
  "EnvironmentVariables": [
    { "SchemaName": "rcm_ExternalCandidateApiUrl", "Value": "https://candidate-api-test.example.com" }
  ],
  "ConnectionReferences": [
    {
      "LogicalName": "rcm_sharedcommondataserviceforapps_a1b2c",
      "ConnectionId": "<connection-id-din-RCM-TEST>",
      "ConnectorId": "/providers/Microsoft.PowerApps/apis/shared_commondataserviceforapps"
    }
  ]
}
```

### 1.7 Connection references

- Un **connection reference** este componenta de soluție care **indică** spre o conexiune (connection) – conexiunea însăși **nu** e solution-aware și nu se exportă (conține credențiale).
- Flow-urile și aplicațiile canvas (solution-aware) folosesc connection reference-ul, nu conexiunea direct.
- La import în TEST: asociezi fiecare connection reference cu o conexiune existentă în TEST (portal: wizard; CI/CD: deployment settings file). Flow-urile se activează automat doar dacă toate referințele au conexiuni valide.
- Un connection reference per conector per „identitate” — de ex. unul pentru Dataverse (rulând ca service account), altul pentru Office 365 Outlook.
- Flow-urile create **în afara** soluției folosesc conexiuni directe; când le adaugi într-o soluție, convertește-le la connection references.

### 1.8 Versioning, update, upgrade, patch

Format: **`major.minor.build.revision`** (ex. `1.2.0.0`). Versiunea importată trebuie să fie **mai mare** decât cea instalată (altfel importul ca upgrade este respins; poți forța doar re-import aceeași versiune cu overwrite).

| Acțiune | Ce face cu componentele **eliminate** din noua versiune | Când |
|---|---|---|
| **Upgrade** (implicit la import managed în portal) | **Șterge** componentele care nu mai există în noua versiune (inclusiv coloane → date pierdute) | Livrare normală; curăță componentele vechi |
| **Stage for upgrade** + **Apply solution upgrade** | Importă noua versiune ca *holding solution* (`RecruitmentCRM_Upgrade`); ambele coexistă; după ce migrezi datele, *Apply* șterge vechea versiune și componentele scoase | Când trebuie să muți date dintr-o coloană care dispare |
| **Update** | **Nu** șterge componentele eliminate; doar adaugă/actualizează | Rar; când nu vrei ștergeri (componentele orfane rămân în layer) |
| **Patch** | Conține doar componentele modificate; se instalează **deasupra** părintelui | Hotfix mic, fără re-livrarea întregii soluții |

**Patch-uri**:
- Create din portal: soluție → `…` → **Clone a patch**. Versiunea patch-ului trebuie să aibă **același major.minor** ca părintele și build/revision mai mare (ex. părinte `1.2.0.0` → patch `1.2.1.0`).
- Cât timp există patch-uri, soluția părinte este blocată la modificări în DEV (modifici prin patch).
- **Clone solution** (`…` → *Clone solution*) **combină** părintele + toate patch-urile într-o nouă versiune (major/minor incrementat, ex. `1.3.0.0`). Importul ei ca upgrade în TEST elimină patch-urile.
- Recomandarea Microsoft actuală: patch-urile sunt utile dar adaugă complexitate; multe echipe preferă upgrade-uri complete cu versiuni mici. La examen însă patch/clone apar des.

### 1.9 Delete / uninstall

- **Uninstall managed**: șterge toate componentele care nu mai sunt prezente în alt layer, **inclusiv tabelele custom cu toate datele**. Nu există undo (doar restore de backup al environment-ului).
- Dacă alte soluții depind de componentele ei → uninstall blocat până le scoți pe acelea.
- **Delete unmanaged**: șterge doar soluția (containerul). Pentru a scăpa de componente, le ștergi individual.

### 1.10 Solution checker

- Analiză statică (plugins, web resources JS, flows, canvas apps, configurație) contra regulilor de best practice (ex. `il-use-autonumber-feature`, `web-use-strict-mode`, `meta-avoid-retrievemultiple-annotation`…).
- Portal: Solutions → soluție → **Solution checker → Run** → *View results* (export Excel).
- CLI: `pac solution check --path <zip> --geo Europe --outputDirectory <folder>` → arhivă SARIF.
- **Managed Environments** pot impune checker-ul la import (*Solution checker enforcement*: None / Warn / Block). Verifică setarea în Power Platform admin center.

### 1.11 Publisher și multiple solutions

- **Un singur publisher** pentru toată organizația/proiectul (`recruitmentlab`, prefix `rcm`). Componentele create sub un publisher își păstrează prefixul; schimbarea ulterioară e practic imposibilă.
- Același component livrat de **doi publisheri** diferiți = probleme de ownership la upgrade/uninstall.
- **Single solution**: recomandat pentru proiecte mici/medii (al nostru).
- **Multiple solutions** (ex. `RecruitmentCRMCore` → `RecruitmentCRMLogic` → `RecruitmentCRMUI`): dependențe într-o singură direcție, ordine de instalare fixă, util pentru echipe mari sau module reutilizabile. Evită dependențele circulare.
- Nu dezvolta în **Default Solution** / *Common Data Services Default Solution*; setează **preferred solution** în make.powerapps.com (Solutions → *Set preferred solution*) ca componentele noi (inclusiv agenți Copilot Studio, flows) să ajungă în `RecruitmentCRM`.

---

## 2. Setări și instalări

### 2.1 Environment-ul RCM-TEST

Dacă nu există:

1. https://admin.powerplatform.microsoft.com → **Manage → Environments → New**.
2. Name: `RCM-TEST`; Type: **Developer** (dacă ai încă un slot de Developer environment) sau **Sandbox** (necesită capacitate de tenant); Region: **Europe**; *Add a Dataverse data store*: **Yes**; limba și moneda de bază: aceleași ca în DEV (nu e obligatoriu pentru import, dar evită diferențe la coloanele currency și la etichete; limba de bază și moneda de bază nu se mai pot schimba după creare).
3. **De ce**: importul managed trebuie testat într-un environment curat, separat de DEV.
4. **Verificare**: `pac admin list` și `pac org who` după `pac auth create --name RCM-TEST --environment https://<org-test>.crm4.dynamics.com`.

```powershell
pac auth create --name RCM-DEV  --environment https://<org-dev>.crm4.dynamics.com
pac auth create --name RCM-TEST --environment https://<org-test>.crm4.dynamics.com
pac auth list
pac auth select --name RCM-DEV
```

### 2.2 Azure Key Vault pentru env var Secret

```powershell
az login
az account set --subscription "<subscription-id>"

# 1) Resource provider necesar pentru integrarea Power Platform – Key Vault
az provider register --namespace Microsoft.PowerPlatform
az provider show --namespace Microsoft.PowerPlatform --query registrationState   # "Registered"

# 2) Resource group + Key Vault cu Azure RBAC
az group create --name rg-rcm-lab --location westeurope
az keyvault create --name kv-rcm-lab-<sufix> --resource-group rg-rcm-lab --location westeurope --enable-rbac-authorization true

# 3) Secretul (API key fictiv pentru API-ul extern din Ziua 20)
#    Ca să poți scrie secretul, contul tău are nevoie de "Key Vault Secrets Officer"
$me = az ad signed-in-user show --query id -o tsv
$kv = az keyvault show --name kv-rcm-lab-<sufix> --query id -o tsv
az role assignment create --assignee $me --role "Key Vault Secrets Officer" --scope $kv
az keyvault secret set --vault-name kv-rcm-lab-<sufix> --name CandidateApiKey --value "lab-demo-key-123"

# 4) Rolul pentru service principal-ul Dataverse (enterprise app "Dataverse",
#    appId 00000007-0000-0000-c000-000000000000 – verifică în Entra ID > Enterprise applications)
$dvSp = az ad sp show --id 00000007-0000-0000-c000-000000000000 --query id -o tsv
az role assignment create --assignee-object-id $dvSp --assignee-principal-type ServicePrincipal --role "Key Vault Secrets User" --scope $kv
```

**De ce**: platforma citește secretul la runtime folosind identitatea Dataverse; tu ai nevoie de drept de citire pentru a crea referința. **Verificare**: `az role assignment list --scope $kv -o table`.

### 2.3 Setări în make.powerapps.com

- **Preferred solution**: Solutions → *Set preferred solution* → `Recruitment CRM`. Verificare: bannerul din Solutions arată soluția preferată.
- **Environment variables în soluții**: ecranul de import în portal cere valorile env var dacă nu au default/current. Nu e nimic de activat.

### 2.4 Setări în Power Platform admin center (opțional, dar recomandat)

- **Managed Environments** pe `RCM-TEST` (Environments → RCM-TEST → *Enable Managed Environments*): permite *Solution checker enforcement* (Warn), utile în Ziua 22 (Pipelines) și Ziua 25. Developer environment-urile pot fi Managed Environments; verifică cerințele de licență în documentație.

---

## 3. Laborator pas cu pas (150 min)

### Pas 1 — Inventarul soluției (10 min)

1. `make.powerapps.com` → `RCM-DEV` → Solutions → **Recruitment CRM** → *Objects*.
2. Verifică că există: tabelele `rcm_*`, aplicația model-driven, rolurile `RCM Recruiter / RCM Sales Manager / RCM Administrator`, plugin assembly + steps, Custom API `rcm_ApproveApplication`, PCF `CandidateScoreControl`, code app, cloud flows.
3. Pentru `account` și `contact`: deschide componenta și verifică dacă e adăugată **segmentat**. Dacă vezi „All objects”, elimin-o și adaug-o din nou: *Add existing → Table → account* → **debifează** *Include all objects* → *Select objects* → doar formularul și view-urile modificate + coloanele custom (dacă ai adăugat).
4. Notează în `docs/` (sau notițele tale) structura.

### Pas 2 — Environment variables (25 min)

În soluție → **New → More → Environment variable**:

| Display name | Schema name | Tip | Default value | Current value (DEV) |
|---|---|---|---|---|
| External Candidate API URL | `rcm_ExternalCandidateApiUrl` | Text | `https://localhost:7071` | `https://candidate-api-dev.example.com` |
| Max discount percent | `rcm_MaxDiscountPercent` | Decimal number | `15` | — |
| Feature flags | `rcm_FeatureFlags` | JSON | `{"enableAgent":false}` | `{"enableAgent":true}` |
| Candidate API key | `rcm_CandidateApiKey` | **Secret** | — (secret nu are default) | Azure Key Vault reference |

Pentru `rcm_CandidateApiKey`: Data type **Secret** → *Secret store*: **Azure Key Vault** → *New Azure Key Vault secret reference* → Subscription Id, Resource Group `rg-rcm-lab`, Key Vault name, Secret name `CandidateApiKey` → Save. Dacă primești eroare de permisiuni, revizitează 2.2.

Consumă `rcm_MaxDiscountPercent` în pluginul de discount (Ziua 6) — citire server-side:

```csharp
// RecruitmentCrm.Plugins/Helpers/EnvironmentVariableReader.cs  (net462)
using System.Linq;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Query;

namespace RecruitmentCrm.Plugins.Helpers
{
    public static class EnvironmentVariableReader
    {
        public static string GetValue(IOrganizationService service, string schemaName)
        {
            var query = new QueryExpression("environmentvariabledefinition")
            {
                ColumnSet = new ColumnSet("defaultvalue"),
                Criteria = { Conditions = { new ConditionExpression("schemaname", ConditionOperator.Equal, schemaName) } },
                TopCount = 1
            };
            var valueLink = query.AddLink("environmentvariablevalue", "environmentvariabledefinitionid",
                "environmentvariabledefinitionid", JoinOperator.LeftOuter);
            valueLink.Columns = new ColumnSet("value");
            valueLink.EntityAlias = "v";

            var def = service.RetrieveMultiple(query).Entities.FirstOrDefault();
            if (def == null) return null;

            var current = def.GetAttributeValue<AliasedValue>("v.value")?.Value as string;
            return !string.IsNullOrEmpty(current) ? current : def.GetAttributeValue<string>("defaultvalue");
        }
    }
}
```

```csharp
// în plugin-ul de discount (PreOperation, rcm_commercialoffer)
var raw = EnvironmentVariableReader.GetValue(service, "rcm_MaxDiscountPercent");
var maxDiscount = decimal.TryParse(raw, System.Globalization.NumberStyles.Number,
    System.Globalization.CultureInfo.InvariantCulture, out var d) ? d : 15m;
```

> Varianta client-side (JavaScript): `Xrm.Utility.getGlobalContext().getCurrentAppSettings()` nu citește env vars; folosește Xrm.WebApi pe `environmentvariabledefinitions` cu `$expand` la valori, sau o funcție dedicată. În Power Automate, env vars apar direct în panoul de conținut dinamic.

**Elimină current value-urile din soluție înainte de export**: în soluție, filtrează *Environment variable value* → pentru fiecare valoare `…` → **Remove → Remove from this solution** (nu *Delete from this environment*!). Valoarea rămâne în DEV, dar nu mai călătorește.

### Pas 3 — Connection references (15 min)

1. Deschide flow-ul de aprobare din Ziua 16 (în soluție). În designer, la fiecare acțiune Dataverse verifică în *Connection* că apare un **connection reference** (ex. `Recruitment Dataverse`), nu o conexiune personală.
2. Dacă nu: soluție → **New → More → Connection reference** → Display name `RCM Dataverse`, Connector **Microsoft Dataverse**, Connection: alege/creează una → Save. Apoi în flow → `…` → *Edit* → schimbă conexiunea la referință.
3. Repetă pentru Office 365 Outlook (dacă flow-ul trimite emailuri): `RCM Outlook`.
4. Notează **logical name**-ul fiecărui connection reference (Solution → connection reference → proprietăți), ex. `rcm_RCMDataverse` sau `rcm_sharedcommondataserviceforapps_xxxxx`. Îl vei folosi în deployment settings (Ziua 22).

### Pas 4 — Versionare și export managed (15 min)

1. Soluție → `…` → **Settings** (sau Edit) → Version: `1.0.0.0` → `1.1.0.0`.
2. **Publish all customizations**.
3. **Solution checker → Run** (5–10 min în fundal). Între timp continuă.
4. **Export solution** → *Publish* (dacă cere) → *Version* `1.1.0.0` → **Managed** → Export. Salvează `RecruitmentCRM_1_1_0_0_managed.zip` în `out/` (nu îl comite; adaugă `out/` în `.gitignore`).
5. Exportă și unmanaged (`RecruitmentCRM_1_1_0_0.zip`) — vei avea nevoie în Ziua 22 pentru `unpack --packagetype Both`.

Echivalent CLI (pregătire pentru mâine) — `scripts/Export-Solution.ps1`:

```powershell
# scripts/Export-Solution.ps1
param(
    [string]$SolutionName = "RecruitmentCRM",
    [string]$OutDir = "$PSScriptRoot/../out"
)
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

pac auth select --name RCM-DEV
pac solution export --name $SolutionName --path "$OutDir/$SolutionName.zip" --overwrite
pac solution export --name $SolutionName --path "$OutDir/${SolutionName}_managed.zip" --managed --overwrite
Write-Host "Export complet în $OutDir"
```

### Pas 5 — Import managed în RCM-TEST și dependențe (20 min)

1. `make.powerapps.com` → `RCM-TEST` → Solutions → **Import solution** → alege zip-ul managed → Next.
2. Ecranul **Connections**: asociază `RCM Dataverse` cu o conexiune nouă în TEST.
3. Ecranul **Environment variables**: completează `rcm_ExternalCandidateApiUrl` = `https://candidate-api-test.example.com`; pentru secret indică același Key Vault (sau un vault de test).
4. Import. Urmărește *Solution history* (Solutions → `…` → *See history*).
5. **Provoacă o eroare de dependență** (5 min, în DEV): creează o soluție nouă temporară `RcmDependencyDemo` (același publisher), adaugă **doar** formularul Main al `rcm_candidate` *fără* required components; exportă managed și importă în un environment unde `RecruitmentCRM` nu e instalat (sau citește doar mesajul la Solution checker/`Show dependencies`). În lipsa unui al treilea environment, rulează **Show dependencies** pe formular și notează coloanele marcate *Uses*.
6. În TEST: încearcă să ștergi o coloană a soluției managed → nu e permis (componentă managed). Notează mesajul.

### Pas 6 — Test layering și Remove active customizations (20 min)

1. În **RCM-TEST** (managed): deschide tabela `rcm_candidate` → coloana `rcm_score` → schimbă display name în „Scor (TEST)” → Save → Publish. Ai creat un **unmanaged layer**.
2. Deschide `Default Solution` → `rcm_candidate` → coloana → `…` → **Advanced → See solution layers**. Vei vedea:
   - `Active` (unmanaged) – Display name „Scor (TEST)”
   - `RecruitmentCRM` (managed) – Display name „Scor”
   - (eventual) `System`
3. În DEV schimbă descrierea coloanei, versiune `1.1.1.0`, exportă managed și importă în TEST ca upgrade. Verifică: display name încă „Scor (TEST)” → **unmanaged layer ascunde modificarea**.
4. Înapoi în *See solution layers* → selectează layer-ul `Active` → **Remove active customizations** → confirmă. Display name revine la „Scor”.
5. Test merge: în TEST adaugă un câmp nou pe formularul principal al candidatului (unmanaged). Importă din nou versiunea managed cu o altă modificare pe același formular. Observă că **ambele** modificări apar (forms = merge).

### Pas 7 — Upgrade vs update (20 min)

1. DEV: adaugă coloana temporară `rcm_tempnote` (Text) pe `rcm_candidate`, versiune `1.2.0.0`, export managed, import în TEST. Completează valoarea pe 2 candidați în TEST.
2. DEV: **șterge** `rcm_tempnote`, versiune `1.3.0.0`, export managed.
3. TEST: Import → pe ecranul de opțiuni (*Advanced settings*) alege **Update** (nu *Upgrade*). După import, coloana `rcm_tempnote` **încă există** (orfană în layer-ul managed).
4. Exportă din DEV versiunea `1.3.1.0` și importă cu **Upgrade** (implicit). Coloana dispare **cu datele**.
5. Variantă cu **Stage for upgrade**: importă bifând *Stage for upgrade* → apare `RecruitmentCRM_Upgrade` lângă `RecruitmentCRM` în listă. Acum poți rula un script de migrare a datelor. Apoi pe soluția de bază → **Apply upgrade**. Discută: de ce e util când o coloană e înlocuită de alta (ex. `rcm_status` text → choice).

### Pas 8 — Patch și clone (15 min)

1. DEV: soluție → `…` → **Clone a patch** → versiune propusă `1.3.2.0` (major.minor identice). Apare `RecruitmentCRM_Patch_xxxxx`.
2. Adaugă în patch doar view-ul *Active Candidates* modificat (adaugi coloana `rcm_score`).
3. Exportă patch-ul managed, importă în TEST. În *See solution layers* pe view vezi patch-ul **deasupra** părintelui.
4. DEV: pe părinte → **Clone solution** → versiune `1.4.0.0`. Patch-ul dispare, conținutul e integrat.
5. Importă `1.4.0.0` managed ca upgrade în TEST → patch-ul este eliminat automat din TEST.

### Pas 9 — Solution checker (10 min)

1. Portal: Solutions → Recruitment CRM → **Solution checker → View results**. Analizează cel puțin 3 probleme (ex. plugin cu `Thread.Sleep`, JS fără `"use strict"`, folosirea `Xrm.Page`).
2. CLI:

```powershell
pac solution check --path ./out/RecruitmentCRM.zip --geo Europe --outputDirectory ./out/checker
# rezultatul: un .zip cu fișier .sarif; deschide-l în VS Code cu extensia "SARIF Viewer"
```

3. Corectează o problemă (ex. scoate `Xrm.Page` din web resource) și re-rulează.

### Pas 10 — Commit (5 min)

```powershell
cd c:\roweb\DynamicGit\Learn
git add scripts/Export-Solution.ps1 src/plugins .gitignore
git commit -m "Ziua 21: env vars, connection references, export script"
```

Unpack-ul în `src/solutions/RecruitmentCRM` îl automatizezi mâine.

---

## 4. Testare și verificare

- [ ] `RecruitmentCRM` conține `account`/`contact` **segmentat** (nu „All objects”).
- [ ] Există 4 env vars `rcm_*`, inclusiv una **Secret** legată de Key Vault.
- [ ] Current value-urile **nu** sunt în soluție (verifică filtrul *Environment variable value* în soluție).
- [ ] Flow-urile folosesc connection references (`RCM Dataverse`).
- [ ] Soluția managed e importată în `RCM-TEST`, iar flow-urile sunt **On** acolo.
- [ ] Ai văzut în *See solution layers* layer-ele Active + RecruitmentCRM și ai rulat *Remove active customizations*.
- [ ] Ai demonstrat diferența Update vs Upgrade cu `rcm_tempnote`.
- [ ] Ai creat un patch, l-ai importat și apoi ai făcut *Clone solution*.
- [ ] `pac solution check` a generat un fișier SARIF.
- [ ] Poți explica oral, în 2 minute: managed vs unmanaged, layering, ce se pierde la uninstall.

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| „Am importat noua versiune dar nu se vede modificarea” | Layer **unmanaged** în target deasupra managed | *See solution layers* → *Remove active customizations*; interzice modificări directe în TEST/PROD |
| Import eșuat: *missing dependencies* | Component referit care nu e în zip și nici în target | Adaugă componentul (sau *Add required components*), instalează soluția prerechizită |
| Valoarea DEV a env var apare în TEST | Current value inclusă în soluție | Remove from this solution înainte de export; în CI/CD folosește settings file |
| Secret env var: eroare la salvare | Provider `Microsoft.PowerPlatform` neînregistrat / lipsă rol pe vault | Vezi 2.2 |
| Flow-uri **Off** după import | Connection references fără conexiune în target | Asociază conexiunile, apoi pornește flow-urile; în CI/CD settings file |
| „Solution version must be higher” | Versiunea zip ≤ cea instalată | Incrementează versiunea; pentru reimport aceeași versiune folosește overwrite |
| Coloană ștearsă din DEV încă în TEST | Import cu **Update** în loc de Upgrade | Re-import ca Upgrade (atenție la date) |
| Nu pot modifica soluția părinte în DEV | Există patch-uri | Lucrează în patch sau fă *Clone solution* |
| Uninstall managed blocat | Alt managed solution depinde de componentele ei | Uninstall întâi dependentul; verifică *Show dependencies* |
| Componente noi ajung în Default Solution | Nu ai setat preferred solution | Set preferred solution / creează din interiorul soluției |

## 6. Extensii opționale

- Configurează **Solution checker enforcement = Warn** în Managed Environments pe `RCM-TEST` și importă o soluție cu probleme.
- Împarte soluția în `RecruitmentCRMCore` (tabele, roluri) și `RecruitmentCRMApp` (app, PCF, flows) și observă dependențele cross-solution la import.
- Explorează tabela `msdyn_solutioncomponentsummary` / `solutioncomponent` cu Web API pentru a lista componentele programatic.
- Citește despre *Configuration Migration tool* (`pac data export/import`) pentru date de referință (ex. `rcm_skill`) — datele nu călătoresc în soluție.

## 7. Sumar — ce trebuie reținut

- **Unmanaged în DEV, managed în rest.** Managed nu se poate re-exporta; uninstall managed șterge componentele **și datele** (tabele/coloane custom).
- Layering: **System → managed layers (ordinea instalării, patch-uri peste părinte) → unmanaged „Active” mereu sus**. „Top wins”, cu excepția **forms, sitemap, ribbon/command bar, app module** care fac **merge**.
- Modificare invizibilă după import = **unmanaged layer**; soluția: **See solution layers → Remove active customizations** (ireversibil).
- **Show dependencies**: *Required by* blochează ștergerea; *missing dependencies* blochează importul → include componentul sau instalează soluția prerechizită.
- **Segmentare**: tabele standard adăugate cu *Select objects* / *Include table metadata*, nu „Include all objects”; atenție la *Add required components* pe tabele standard.
- Env vars: tipuri Decimal, Text, JSON, Yes/No, Data source, **Secret (Key Vault)**. Valoarea efectivă = **current ?? default**. Scoate current value din soluție; furnizează valori prin **deployment settings file**.
- Secret env var: necesită `Microsoft.PowerPlatform` resource provider, rol pe Key Vault pentru utilizator și pentru service principal-ul Dataverse; se citește prin `RetrieveEnvironmentVariableSecretValue`, nu în UI.
- **Connection references** sunt în soluție; **connections** nu. În target se mapează la conexiuni (wizard sau settings JSON); fără ele flow-urile rămân Off.
- Versiune `major.minor.build.revision`; importul trebuie să fie versiune mai mare.
- **Upgrade** șterge componentele eliminate; **Update** nu le șterge; **Stage for upgrade** creează `_Upgrade` holding solution → migrezi date → **Apply upgrade**.
- **Patch**: același major.minor, build/revision mai mare, stă deasupra părintelui; **Clone solution** comasează patch-urile într-o versiune nouă.
- **Solution checker**: portal sau `pac solution check --path … --geo …` → SARIF; Managed Environments îl pot impune (Warn/Block).
- Un singur **publisher** (prefix `rcm`); multiple solutions doar cu dependențe unidirecționale; setează **preferred solution**.
