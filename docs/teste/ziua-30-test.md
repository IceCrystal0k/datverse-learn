# Test Ziua 30 — Mock exam #2 (AB-400)

> 45 întrebări · timp recomandat 100 min · prag de trecere 80% (țintă 85%) · Plan: [ziua-30-simulare-finala.md](../plan-zilnic/ziua-30-simulare-finala.md)

**Reguli de simulare:** fără notițe, fără pauze. Întrebările 9–10 și 36–37 sunt serii "Soluția îndeplinește obiectivul?": după ce răspunzi la una, nu te întorci. Întrebările 40–45 formează case study-ul **Contoso Staffing**: după ce îl termini, nu te mai întorci la el. Nicio întrebare nu se repetă din mock #1.

Domenii:
- **LP1**: Extend Dataverse with code and Azure compute
- **LP2**: Build professional Power Apps experiences
- **LP3**: Build automation and agent integrations
- **LP4**: Integrate Dataverse with services and external data
- **LP5**: Design and deliver secure Power Platform solutions

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*
*Domeniu: LP1*

La ștergerea unui `rcm_candidate`, un plugin trebuie să scrie într-un tabel de audit custom numele și emailul candidatului șters. Cum obții valorile?

- A. Din `InputParameters["Target"]` ca `Entity`, în PostOperation
- B. Dintr-un **pre-image** cu `rcm_name` și `rcm_email`, într-un step pe Delete (PreValidation sau PreOperation, ori PostOperation folosind imaginea)
- C. Din post-image, în PostOperation
- D. Cu `Retrieve` pe candidat în PostOperation

---

## Întrebarea 2
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Un flow automated pe `rcm_application` (*When a row is added, modified or deleted*) nu pornește când un alt recruiter modifică o aplicație care nu e deținută de proprietarul flow-ului. Ce setare corectezi?

- A. Change type
- B. Scope (setezi *Organization*)
- C. Select columns
- D. Concurrency control

---

## Întrebarea 3
*Tip: completare cod*
*Domeniu: LP2*

Câmpul `rcm_email` trebuie să afișeze o eroare lângă control și să blocheze salvarea cât timp formatul e invalid.

```javascript
const ctrl = formContext.getControl("rcm_email");
if (!valid) {
    ctrl.[1]("Adresa de email nu este validă.", "emailFmt");
} else {
    ctrl.[2]("emailFmt");
}
```

Opțiuni [1]: `setNotification` · `addNotification` · `setFormNotification`
Opțiuni [2]: `clearNotification` · `clearFormNotification` · `removeNotification`

---

## Întrebarea 4
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

O integrare trebuie să actualizeze candidații existenți după `rcm_externalid`, dar **să nu creeze** candidați noi dacă cheia nu există (rândurile necunoscute se raportează separat). Ce request Web API folosești?

- A. `PATCH rcm_candidates(rcm_externalid='X')` fără headere condiționale
- B. `PATCH rcm_candidates(rcm_externalid='X')` cu `If-Match: *`
- C. `PATCH rcm_candidates(rcm_externalid='X')` cu `If-None-Match: *`
- D. `POST rcm_candidates` cu `Prefer: return=representation`

---

## Întrebarea 5
*Tip: alegere unică (scenariu)*
*Domeniu: LP1*

Un plugin trebuie să creeze înregistrări de log deținute întotdeauna de contul de serviciu `svc-recruitment`, indiferent de utilizatorul care a declanșat operația, fără cod suplimentar de impersonare. Ce configurezi?

- A. *Run in User's Context* = `svc-recruitment` pe step
- B. `CreateOrganizationService(null)` în plugin
- C. Step asincron
- D. Rolul System Administrator pentru toți utilizatorii

---

## Întrebarea 6
*Tip: completare (hotspot)*
*Domeniu: LP1*

Un plugin înregistrat pe mesajul **Associate** trebuie să ruleze doar pentru relația N:N `rcm_candidate_skill`. Completează codul.

```csharp
if (context.MessageName != "Associate") return;
var rel = (Relationship)context.InputParameters["[1]"];
if (rel.SchemaName != "rcm_candidate_skill") return;
var target = (EntityReference)context.InputParameters["Target"];
var related = (EntityReferenceCollection)context.InputParameters["[2]"];
```

Opțiuni [1] / [2]: `Relationship` · `RelatedEntities` · `Target` · `RelationshipName` · `Related`

---

## Întrebarea 7
*Tip: completare (FetchXML)*
*Domeniu: LP1*

Vrei numărul de aplicații per post deschis. Completează FetchXML.

```xml
<fetch [1]="true">
  <entity name="rcm_application">
    <attribute name="rcm_applicationid" aggregate="[2]" alias="cnt" />
    <attribute name="rcm_jobopeningid" [3]="true" alias="job" />
  </entity>
</fetch>
```

Opțiuni [1]: `aggregate` · `distinct` · `grouping`
Opțiuni [2]: `count` · `sum` · `countcolumn-distinct`
Opțiuni [3]: `groupby` · `orderby` · `partition`

---

## Întrebarea 8
*Tip: Da/Nu pentru 3 afirmații*
*Domeniu: LP1*

1. Un Custom API poate fi apelat dintr-un cloud flow prin conectorul Dataverse (de exemplu, acțiunea *Perform an unbound action*).
2. Un Custom API cu `Is Function = true` poate fi creat fără niciun response property.
3. Unique name-ul unui Custom API poate fi modificat după creare, fără a-l recrea.

---

## Întrebarea 9
*Tip: serie "Soluția îndeplinește obiectivul?"*
*Domeniu: LP1*

Un plugin are nevoie de URL-ul unui serviciu extern, diferit în DEV, TEST și PROD. Valoarea trebuie gestionată prin ALM, fără recompilare și fără editarea step-urilor după fiecare import.

Soluție: definești o environment variable în soluție, setezi valoarea per mediu prin deployment settings, iar pluginul citește valoarea curentă a variabilei din Dataverse.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 10
*Tip: serie "Soluția îndeplinește obiectivul?"*
*Domeniu: LP1*

Același obiectiv ca la întrebarea 9.

Soluție: pui URL-ul ca constantă în cod și compilezi câte un assembly pentru fiecare mediu.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 11
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

Dintr-un buton al formularului `rcm_application` vrei să deschizi o **custom page** (`rcm_interviewplanner_xxxxx`) ca dialog centrat, transmițând ID-ul aplicației. Ce API folosești?

- A. `Xrm.Navigation.openForm`
- B. `Xrm.Navigation.navigateTo` cu `pageType: "custom"` și `target: 2`
- C. `window.open` către URL-ul aplicației
- D. `Xrm.Navigation.openAlertDialog`

---

## Întrebarea 12
*Tip: completare (manifest)*
*Domeniu: LP2*

Construiești un PCF **virtual** care folosește React și Fluent UI furnizate de platformă (nu incluse în bundle). Completează manifestul.

```xml
<control namespace="RecruitmentCrm" constructor="SkillChips" version="1.0.0"
         display-name-key="SkillChips" control-type="[1]">
  ...
  <resources>
    <code path="index.ts" order="1" />
    <[2] name="React" version="16.14.0" />
    <[2] name="Fluent" version="9.46.2" />
  </resources>
</control>
```

Opțiuni [1]: `virtual` · `standard` · `react`
Opțiuni [2]: `platform-library` · `library` · `dependency`

(Versiunile sunt orientative; verifică versiunile suportate în documentație.)

---

## Întrebarea 13
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Un flow automated de importanță critică rulează pentru întreaga organizație, folosește conectori premium și nu trebuie legat de licența unui anumit utilizator. Ce licențiere este potrivită?

- A. Licența Microsoft 365 a proprietarului
- B. O licență Power Automate per flow (Process) asociată flow-ului
- C. Power Apps Developer Plan
- D. Nicio licență, flow-urile automated sunt gratuite

---

## Întrebarea 14
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

Un service endpoint Service Bus trimite contextul către o coadă. Consumatorul este o aplicație .NET 10 care nu trebuie să depindă de assembly-urile SDK .NET Framework pentru deserializare. Ce *Message Format* alegi la înregistrare?

- A. .NET Binary
- B. JSON
- C. XML
- D. Protobuf

---

## Întrebarea 15
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

Pe formularul `rcm_application` vrei să afișezi, doar pentru citire, emailul, telefonul și scorul candidatului selectat în lookup, fără cod. Ce folosești?

- A. Un web resource HTML
- B. Un quick view form al `rcm_candidate`, inserat pe formularul aplicației
- C. Un PCF dataset
- D. Trei formula columns pe `rcm_application`

---

## Întrebarea 16
*Tip: alegere multiplă — Alege DOUĂ*
*Domeniu: LP5*

Care DOUĂ sunt tipuri valide de environment variable în Dataverse?

- A. Secret (Azure Key Vault)
- B. Data source
- C. Lookup
- D. Image
- E. Currency

---

## Întrebarea 17
*Tip: Da/Nu pentru 3 afirmații*
*Domeniu: LP3*

1. Bucla *Do until* are implicit o limită de 60 de iterații și un timeout de o oră (PT1H).
2. *Apply to each* rulează implicit secvențial (concurrency control dezactivat).
3. Un run de cloud flow poate dura maxim 90 de zile.

---

## Întrebarea 18
*Tip: completare (CRON)*
*Domeniu: LP1*

O Azure Function cu timer trigger trebuie să ruleze zilnic la 02:00. Completează expresia NCRONTAB (format cu 6 câmpuri: secundă, minut, oră, zi, lună, zi a săptămânii).

```csharp
[Function("NightlySync")]
public async Task Run([TimerTrigger("[1]")] TimerInfo timer) { ... }
```

Opțiuni: `0 0 2 * * *` · `0 2 * * *` · `2 0 0 * * *` · `0 */2 * * * *`

---

## Întrebarea 19
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

Echipa de BI vrea rapoarte analitice pe toate datele de recrutare, actualizate aproape în timp real, fără a încărca environment-ul operațional cu interogări grele. Ce recomanzi?

- A. Rapoarte Power BI cu DirectQuery pe Dataverse pentru toate analizele
- B. Azure Synapse Link pentru Dataverse sau Link to Microsoft Fabric
- C. Un plugin care copiază fiecare rând într-un fișier CSV
- D. Export manual în Excel zilnic

---

## Întrebarea 20
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

Un control PCF folosește `context.webAPI.retrieveMultipleRecords`, dar în runtime `context.webAPI` nu este disponibil. Ce lipsește din manifest?

- A. `<uses-feature name="WebAPI" required="true" />` în `<feature-usage>`
- B. `usage="bound"` pe proprietate
- C. `control-type="virtual"`
- D. Un `<css>` în resources

---

## Întrebarea 21
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

O soluție IoT scrie milioane de evenimente de check-in ale candidaților la interviuri. Datele trebuie șterse automat după 90 de zile, iar scrierile au volum foarte mare. Ce tip de tabelă alegi?

- A. Standard table cu un job de ștergere în masă
- B. Elastic table cu time to live (`ttlinseconds`)
- C. Virtual table
- D. Activity table

---

## Întrebarea 22
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Un agent Copilot Studio este publicat pe site-ul public al companiei și răspunde doar din pagini publice de cariere. Vizitatorii nu au cont. Ce autentificare configurezi?

- A. *Authenticate with Microsoft*
- B. *No authentication*
- C. *Authenticate manually* cu Entra ID
- D. Certificat client

---

## Întrebarea 23
*Tip: ordonare pași*
*Domeniu: LP5*

Configurezi un pipeline Azure DevOps care exportă soluția din DEV în Git. Pune task-urile (Power Platform Build Tools) în ordine.

1. Power Platform Unpack Solution
2. Power Platform Tool Installer
3. Power Platform Export Solution
4. Commit și push al folderului unpacked în repository
5. Power Platform Who Am I (verificarea conexiunii)

---

## Întrebarea 24
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Un agent Copilot Studio trebuie să apeleze un cloud flow care calculează disponibilitatea unui intervievator și să primească rezultatul în conversație. Cum construiești flow-ul?

- A. Flow cu trigger-ul dedicat apelului din agent (ex. *When an agent calls the flow*) și acțiunea de răspuns către agent, în aceeași soluție/environment, adăugat ca tool
- B. Flow programat care scrie rezultatul într-un fișier citit de agent
- C. Flow cu trigger Dataverse pe o tabelă temporară
- D. Flow cu trigger HTTP, apelat prin knowledge source

(Numele trigger-ului și al acțiunii s-au schimbat în timp; verifică denumirile curente.)

---

## Întrebarea 25
*Tip: alegere multiplă — Alege DOUĂ*
*Domeniu: LP4*

Despre Web API `$batch`, care DOUĂ afirmații sunt corecte?

- A. Operațiile dintr-un changeset sunt executate tranzacțional: toate reușesc sau niciuna
- B. Requesturile GET pot fi incluse într-un changeset
- C. Un batch poate conține maxim 1000 de requesturi
- D. Un batch ocolește service protection API limits
- E. Batch-urile sunt suportate doar de Organization Service

---

## Întrebarea 26
*Tip: alegere unică (scenariu)*
*Domeniu: LP1*

Două pluginuri sincrone sunt înregistrate pe Update `rcm_candidate`, PreOperation. Pluginul A normalizează emailul; pluginul B validează emailul normalizat. Cum garantezi ordinea?

- A. Înregistrezi B asincron
- B. Setezi *Execution Order* mai mic pe step-ul lui A decât pe cel al lui B
- C. Muți A în PostOperation
- D. Combini cele două assembly-uri cu ILMerge

---

## Întrebarea 27
*Tip: alegere unică (scenariu)*
*Domeniu: LP5*

Doar membrii grupului Entra `RCM-TEST-Users` trebuie să poată fi adăugați ca utilizatori în `RCM-TEST`, chiar dacă alți angajați au licențe. Ce configurezi?

- A. O politică DLP
- B. Un security group asociat environment-ului (environment security group)
- C. Un rol de securitate fără privilegii
- D. Hierarchy security

---

## Întrebarea 28
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

Un web resource TypeScript compilat definește `namespace RecruitmentCrm.Candidate { export function onLoad(ctx) {...} }`. Pe formular, ce nume de funcție configurezi la handler-ul OnLoad?

- A. `onLoad`
- B. `RecruitmentCrm.Candidate.onLoad`
- C. `Candidate.onLoad()`
- D. `window.onLoad`

---

## Întrebarea 29
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Developerii vor ca GitHub Copilot din VS Code să poată interoga tabelele Dataverse din `RCM-DEV` prin MCP, cu permisiunile propriului utilizator, scriind cât mai puțin cod. Ce folosești?

- A. Dataverse MCP server, activat pentru environment și cu clientul permis în setările de administrare
- B. Un MCP server custom care folosește un client secret de System Administrator
- C. Export zilnic al datelor în CSV pentru Copilot
- D. Un plugin care trimite datele către VS Code

(Verifică în documentație pașii actuali de activare a Dataverse MCP server și lista clienților permiși.)

---

## Întrebarea 30
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

Mesajele dintr-o coadă Service Bus care eșuează repetat la procesare (peste *MaxDeliveryCount*) nu mai apar în coadă. Unde le găsești pentru investigare și reprocesare?

- A. În Plugin Trace Log
- B. În dead-letter queue (subcoada DLQ) a cozii
- C. În System Jobs din Dataverse
- D. Sunt șterse definitiv

---

## Întrebarea 31
*Tip: Da/Nu pentru 3 afirmații*
*Domeniu: LP4*

Pentru un webhook înregistrat pe Update `rcm_candidate`:

1. Dacă step-ul e **sincron** și endpoint-ul întoarce HTTP 500, operația Dataverse eșuează și se face rollback.
2. Dacă step-ul e **asincron** și endpoint-ul e indisponibil, Dataverse reîncearcă livrarea.
3. Payload-ul trimis endpoint-ului conține doar ID-ul înregistrării, fără context.

---

## Întrebarea 32
*Tip: completare (CLI)*
*Domeniu: LP5*

Ai o soluție existentă în DEV și vrei să creezi local un proiect sursă care poate fi construit, apoi să-l actualizezi periodic cu modificările din environment.

```powershell
pac solution [1] --name RecruitmentCRM --outputDirectory .\src\solutions
# ... după modificări în DEV:
pac solution [2]
```

Opțiuni [1] / [2]: `clone` · `sync` · `init` · `export` · `pack`

---

## Întrebarea 33
*Tip: alegere unică (scenariu)*
*Domeniu: LP5*

În PROD (soluție managed `RecruitmentCRM` 1.2.0.0) trebuie livrată urgent o corecție la un singur formular, fără a redistribui toată soluția. Ulterior, corecția va fi inclusă în versiunea următoare. Ce folosești?

- A. Un patch al soluției (ex. 1.2.1.0) cu doar formularul modificat, iar apoi *Clone solution* pentru a consolida patch-urile în 1.3.0.0
- B. Modifici formularul direct în PROD
- C. O soluție nouă, separată, cu alt publisher
- D. Dezinstalezi și reinstalezi soluția

---

## Întrebarea 34
*Tip: alegere multiplă — Alege DOUĂ*
*Domeniu: LP5*

Care DOUĂ funcționalități sunt disponibile doar în **Managed Environments**?

- A. Limitarea partajării aplicațiilor canvas (sharing limits)
- B. Impunerea Solution checker la importul soluțiilor (solution checker enforcement)
- C. Politici DLP
- D. Roluri de securitate Dataverse
- E. Environment variables

---

## Întrebarea 35
*Tip: alegere unică (scenariu)*
*Domeniu: LP1*

Construiești o aplicație console .NET 10 care citește și scrie în Dataverse prin SDK. Ce pachet folosești?

- A. `Microsoft.CrmSdk.XrmTooling.CoreAssembly` (`CrmServiceClient`)
- B. `Microsoft.PowerPlatform.Dataverse.Client` (`ServiceClient`)
- C. `Microsoft.Xrm.Sdk.Client.OrganizationServiceProxy`
- D. Un serviciu SOAP generat cu `svcutil`

---

## Întrebarea 36
*Tip: serie "Soluția îndeplinește obiectivul?"*
*Domeniu: LP5*

Versiunea 2.0 a soluției managed `RecruitmentCRM` elimină tabela `rcm_legacyscore` și un flow vechi. După deployment în TEST, componentele eliminate nu trebuie să mai existe.

Soluție: imporți versiunea 2.0 ca **upgrade** (opțiunea implicită *Upgrade*).

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 37
*Tip: serie "Soluția îndeplinește obiectivul?"*
*Domeniu: LP5*

Același obiectiv ca la întrebarea 36.

Soluție: imporți versiunea 2.0 cu opțiunea **Update** (fără upgrade).

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 38
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Un agent trebuie să răspundă la întrebări pe baza a 20.000 de documente tehnice, cu căutare vectorială, alegerea modelului și evaluări automate ale calității răspunsurilor. Echipa are developeri Python/.NET și abonament Azure. Ce platformă e cea mai potrivită pentru agent?

- A. Microsoft Foundry (Agent Service) cu un tool de căutare (ex. Azure AI Search / file search) și evaluări
- B. Un business rule
- C. Un cloud flow cu condiții
- D. Un PCF cu căutare locală

---

## Întrebarea 39
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

O code app a fost publicată cu `pac code push`. Un recruiter primește eroare când o deschide. Ce două lucruri verifici întâi?

- A. Că aplicația a fost partajată cu utilizatorul și că utilizatorul are licența necesară (Power Apps Premium), apoi consimțământul la conexiuni
- B. Că utilizatorul are rolul System Administrator și Visual Studio instalat
- C. Că aplicația conține client secret-ul în `.env`
- D. Că utilizatorul a instalat Node.js

---

## Case study — Contoso Staffing (întrebările 40–45)

### Background

Contoso Staffing furnizează personal medical temporar pentru spitale din două țări (România și Ungaria). 250 de coordonatori alocă asistente pe ture (`con_shift`). Fiecare tură are un cod unic `con_shiftcode` generat de sistemul de programare al spitalului.

### Current environment

- Un singur environment de producție, cu customizări făcute direct în producție (unmanaged). Publisher `con`.
- Turele sosesc printr-un import CSV manual, noaptea, care uneori creează duplicate.
- Formularele folosesc JavaScript vechi bazat pe `Xrm.Page`.
- Flow-urile de notificare aparțin unui fost angajat; unele au încetat să funcționeze.
- Contoso are abonament Azure și Azure DevOps.

### Requirements

- **R1.** Turele noi și modificate se sincronizează din API-ul REST al spitalului (care acceptă un parametru `modifiedSince`) la fiecare 10 minute, fără duplicate.
- **R2.** La asignarea unei asistente pe o tură, plata se calculează ca ore × tarif × multiplicator (din tabela de configurare `con_ratecard`). Valoarea trebuie să fie corectă imediat după salvare, inclusiv când asignarea vine prin API, iar o eroare de calcul trebuie să anuleze asignarea.
- **R3.** Coordonatorii vor, în view-ul de ture al aplicației model-driven, un panou de planificare drag-and-drop în locul grid-ului standard.
- **R4.** Orele suplimentare sunt aprobate de supervizori din Teams; aprobarea poate dura până la 2 zile.
- **R5.** Se introduc environment-urile DEV, TEST, PROD, cu deployment automatizat din Azure DevOps. Flow-urile nu trebuie să depindă de conturi personale.
- **R6.** Doar ofițerii de conformitate pot vedea `con_licensenumber` al asistentelor. Coordonatorii văd doar turele din țara lor.

### Technical constraints

- Minimizarea codului custom.
- Scripturile existente trebuie migrate la API-uri suportate.
- Niciun secret în cod; se preferă Managed Identity și service principals.

---

## Întrebarea 40
*Tip: case study — alegere unică*
*Domeniu: LP4*

Cum îndeplinești R1?

- A. Un plugin pe Retrieve `con_shift` care apelează API-ul spitalului
- B. O Azure Function cu timer trigger la 10 minute care cere turele cu `modifiedSince` și le scrie în Dataverse cu **Upsert** pe alternate key `con_shiftcode`, autentificată cu Managed Identity
- C. Importul CSV manual, rulat de două ori pe zi
- D. Un webhook din Dataverse către spital

---

## Întrebarea 41
*Tip: case study — alegere unică*
*Domeniu: LP1*

Cum îndeplinești R2?

- A. Cloud flow automated la asignare care calculează plata
- B. Plugin sincron PreOperation pe Create/Update al asignării (filtering attributes relevante), care citește `con_ratecard`, calculează plata, o setează în `Target` și aruncă `InvalidPluginExecutionException` la eroare
- C. Rollup column pe tură
- D. Client script OnSave care calculează plata

---

## Întrebarea 42
*Tip: case study — alegere unică*
*Domeniu: LP2*

Cum îndeplinești R3?

- A. Un control PCF de tip **dataset** configurat pe view-ul de ture
- B. Un business rule pe formularul turei
- C. Un web resource HTML deschis într-o fereastră nouă
- D. O formula column

---

## Întrebarea 43
*Tip: case study — alegere unică*
*Domeniu: LP3*

Cum îndeplinești R4?

- A. Plugin sincron care așteaptă răspunsul supervizorului
- B. Cloud flow solution-aware cu acțiunea *Start and wait for an approval* (Approvals), declanșat de cererea de ore suplimentare, cu trigger filtrat
- C. Azure Function care trimite email și face polling
- D. Business rule care setează statusul Approved

---

## Întrebarea 44
*Tip: case study — alegere multiplă, Alege DOUĂ*
*Domeniu: LP5*

Ce DOUĂ acțiuni fac parte din soluția pentru R5?

- A. Toate componentele într-o soluție unmanaged în DEV, livrate ca managed în TEST/PROD prin pipeline Azure DevOps cu Power Platform Build Tools
- B. Connection references în soluție, mapate în fiecare mediu la conexiuni create cu un service principal / cont de serviciu
- C. Continuarea dezvoltării direct în PROD, cu export periodic ca backup
- D. Flow-urile partajate cu toți coordonatorii ca co-owneri
- E. Copierea environment-ului PROD peste TEST la fiecare deployment

---

## Întrebarea 45
*Tip: case study — Da/Nu pentru 3 afirmații*
*Domeniu: LP5*

Pentru R6, evaluează fiecare afirmație:

1. Un business unit per țară, cu rolul coordonatorilor având Read = Business Unit pe `con_shift`, îndeplinește partea despre ture.
2. Eliminarea `con_licensenumber` de pe formularele coordonatorilor îndeplinește partea despre numărul de licență.
3. Column security pe `con_licensenumber`, cu un field security profile (Read) asignat unei echipe a ofițerilor de conformitate, îndeplinește partea despre numărul de licență.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**
Pe Delete, `Target` este un `EntityReference` (doar ID). Valorile coloanelor vin din pre-image. Post-image nu există pe Delete.
- A: `Target` nu e `Entity` pe Delete.
- C: post-image nu există pe Delete.
- D: în PostOperation înregistrarea e deja ștearsă.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: B.**
Scope-ul (User / Business Unit / Parent-Child BU / Organization) stabilește pentru rândurile căror owneri se declanșează flow-ul. Cu *User* reacționează doar la rândurile proprietarului flow-ului.
- A, C, D: nu filtrează după owner.
</details>

<details><summary>Întrebarea 3</summary>

**[1] `setNotification` · [2] `clearNotification`.**
Notificarea de eroare pe control blochează salvarea până la ștergere.
- `addNotification` e pentru notificări cu acțiuni (recommendation).
- `setFormNotification` e la nivel de formular și nu blochează salvarea.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B.**
`If-Match: *` permite doar update; dacă rândul nu există, răspunsul e 404 (fără create).
- A: e upsert complet (creează).
- C: permite doar create.
- D: creează mereu.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: A.**
*Run in User's Context* face ca `IOrganizationService` creat cu `context.UserId` să ruleze ca acel user.
- B: SYSTEM nu e contul de serviciu cerut, iar ownerul ar fi altul.
- C: async nu schimbă identitatea.
- D: e absurd.
</details>

<details><summary>Întrebarea 6</summary>

**[1] `Relationship` · [2] `RelatedEntities`.**
Mesajele Associate/Disassociate au parametrii `Target` (EntityReference), `Relationship` și `RelatedEntities` (EntityReferenceCollection). Step-ul se înregistrează de obicei fără primary entity, iar filtrarea pe relație se face în cod.
</details>

<details><summary>Întrebarea 7</summary>

**[1] `aggregate` · [2] `count` · [3] `groupby`.**
`aggregate="true"` pe `<fetch>` activează agregarea, iar `groupby="true"` grupează după post. `count` numără rândurile. `sum` nu se aplică unui ID. Varianta `countcolumn-distinct` nu există: în FetchXML, `countcolumn` (valori non-null) se combină cu atributul separat `distinct="true"`.
</details>

<details><summary>Întrebarea 8</summary>

1. **Da**: acțiunile *Perform an unbound action* / *Perform a bound action* expun Custom API-urile.
2. **Nu**: o funcție trebuie să returneze ceva (cel puțin un response property).
3. **Nu**: unique name-ul și alte proprietăți-cheie (binding, Is Function) nu pot fi modificate după creare; trebuie recreat API-ul.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: A (Da).**
Environment variables sunt mecanismul ALM pentru configurație per mediu. Pluginul citește valoarea (din `environmentvariablevalue` / definiția implicită, de exemplu printr-o interogare sau funcția dedicată — verifică opțiunile curente).
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B (Nu).**
Cere recompilare per mediu și încalcă principiul "build once, deploy many".
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.**
`navigateTo` suportă `pageType: "custom"` (custom pages), cu `target: 2` = dialog și opțiuni de poziție și dimensiune.
- A: `openForm` deschide formulare de tabelă.
- C: `window.open` iese din contextul aplicației.
- D: `openAlertDialog` afișează doar un mesaj.
</details>

<details><summary>Întrebarea 12</summary>

**[1] `virtual` · [2] `platform-library`.**
Controalele virtuale folosesc React și Fluent partajate de platformă, declarate prin `platform-library`, ceea ce reduce dimensiunea bundle-ului.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**
Licența per flow (Process) acoperă flow-ul indiferent de utilizatori. Verifică denumirile actuale ale planurilor de licențiere.
- A: Microsoft 365 nu include conectori premium.
- C: Developer Plan nu e pentru producție.
- D: e fals.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**
JSON se deserializează fără tipurile SDK .NET Framework.
- A: .NET Binary cere `RemoteExecutionContext` din SDK și serializer-ul binar.
- C: XML e posibil, dar mai greoi.
- D: nu e o opțiune.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: B.**
Quick view form afișează read-only coloanele înregistrării din lookup, fără cod.
- A și C: implică cod.
- D: ar funcționa parțial, dar adaugă coloane inutile; quick view e mecanismul dedicat.
</details>

<details><summary>Întrebarea 16</summary>

**Răspuns: A, B.**
Tipurile valide sunt Decimal number, JSON, Text, Yes/No, Data source, Secret. Lookup, Image și Currency nu sunt tipuri de environment variable.
</details>

<details><summary>Întrebarea 17</summary>

1. **Da.**
2. **Da**: concurrency e dezactivat implicit.
3. **Nu**: limita e de 30 de zile.
</details>

<details><summary>Întrebarea 18</summary>

**Răspuns: `0 0 2 * * *`.**
Azure Functions folosește NCRONTAB cu secunde.
- `0 2 * * *` are doar 5 câmpuri.
- `2 0 0 * * *` = la 00:00:02.
- `0 */2 * * * *` = la fiecare 2 minute.
</details>

<details><summary>Întrebarea 19</summary>

**Răspuns: B.**
Synapse Link / Link to Fabric exportă continuu datele într-un lake, separat de environment-ul operațional.
- A: DirectQuery încarcă Dataverse.
- C și D: soluții fragile și manuale.
</details>

<details><summary>Întrebarea 20</summary>

**Răspuns: A.**
Funcționalitățile WebAPI/Utility trebuie declarate în `feature-usage`. Celelalte opțiuni nu au legătură cu disponibilitatea `context.webAPI`.
</details>

<details><summary>Întrebarea 21</summary>

**Răspuns: B.**
Elastic tables sunt destinate volumului mare și suportă TTL pentru ștergerea automată.
- A: costisitor la acest volum.
- C: datele rămân externe.
- D: activity tables nu au legătură.
</details>

<details><summary>Întrebarea 22</summary>

**Răspuns: B.**
Vizitatorii anonimi și datele publice nu necesită autentificare.
- A și C: cer cont.
- D: nu e o opțiune pentru utilizatori finali.
</details>

<details><summary>Întrebarea 23</summary>

**Ordine: 2 → 5 → 3 → 1 → 4.**
Tool Installer trebuie să fie primul task. Who Am I validează service connection-ul. Urmează export, unpack, commit.
</details>

<details><summary>Întrebarea 24</summary>

**Răspuns: A.**
Flow-urile apelate de agent folosesc trigger-ul și acțiunea de răspuns dedicate și sunt adăugate ca tool.
- B, C, D: nu returnează rezultatul în conversație.
</details>

<details><summary>Întrebarea 25</summary>

**Răspuns: A, C.**
Changeset-urile sunt atomice, iar limita este de 1000 de requesturi per batch.
- B: GET nu poate fi în changeset.
- D: batch-urile nu ocolesc limitele.
- E: `$batch` e o funcționalitate Web API (OData).
</details>

<details><summary>Întrebarea 26</summary>

**Răspuns: B.**
*Execution Order* (rank) ordonează step-urile din același stage, crescător.
- A: B ar rula după commit, deci validarea nu ar mai putea bloca salvarea.
- C: A ar rula după B.
- D: ILMerge nu e suportat și nu stabilește ordinea.
</details>

<details><summary>Întrebarea 27</summary>

**Răspuns: B.**
Security group-ul environment-ului limitează cine poate fi user în acel environment.
- A: DLP controlează conectorii.
- C: rolul nu împiedică adăugarea.
- D: hierarchy security nu are legătură.
</details>

<details><summary>Întrebarea 28</summary>

**Răspuns: B.**
Handler-ul folosește numele complet calificat, fără paranteze.
- A: funcția nu e globală.
- C: parantezele și namespace-ul incomplet sunt greșite.
- D: nu e funcția ta.
</details>

<details><summary>Întrebarea 29</summary>

**Răspuns: A.**
Dataverse MCP server expune tabelele către clienți MCP permiși, cu identitatea utilizatorului, fără cod custom.
- B: încalcă least privilege și folosește un secret.
- C și D: nu sunt soluții potrivite.
</details>

<details><summary>Întrebarea 30</summary>

**Răspuns: B.**
Mesajele care depășesc `MaxDeliveryCount` (sau expiră, dacă e configurat) ajung în dead-letter queue.
- A și C: aparțin Dataverse, nu consumatorului.
- D: e fals.
</details>

<details><summary>Întrebarea 31</summary>

1. **Da**: un webhook sync face parte din tranzacție; un răspuns non-2xx produce eroare și rollback.
2. **Da**: async e procesat ca system job, cu retry.
3. **Nu**: payload-ul este `RemoteExecutionContext` complet (InputParameters, images, user etc.), serializat JSON.
</details>

<details><summary>Întrebarea 32</summary>

**[1] `clone` · [2] `sync`.**
`clone` creează proiectul local (`.cdsproj` + surse) dintr-o soluție existentă, iar `sync` îl actualizează cu modificările din environment.
- `init` creează un proiect gol.
- `export` și `pack` sunt alte etape.
</details>

<details><summary>Întrebarea 33</summary>

**Răspuns: A.**
Patch-urile livrează doar delta. *Clone solution* consolidează soluția de bază și patch-urile într-o versiune nouă.
- B: creează un strat unmanaged în PROD.
- C: fragmentează ALM-ul.
- D: dezinstalarea șterge și datele.
</details>

<details><summary>Întrebarea 34</summary>

**Răspuns: A, B.**
Sharing limits și solution checker enforcement sunt funcționalități Managed Environments. DLP, roluri și environment variables sunt disponibile în orice environment.
</details>

<details><summary>Întrebarea 35</summary>

**Răspuns: B.**
`ServiceClient` din `Microsoft.PowerPlatform.Dataverse.Client` suportă .NET modern.
- A: `CrmServiceClient` e pentru .NET Framework.
- C: `OrganizationServiceProxy` e depreciat.
- D: nu e suportat.
</details>

<details><summary>Întrebarea 36</summary>

**Răspuns: A (Da).**
Upgrade-ul elimină componentele care nu mai există în noua versiune. Atenție: ștergerea unei tabele șterge și datele ei.
</details>

<details><summary>Întrebarea 37</summary>

**Răspuns: B (Nu).**
*Update* înlocuiește componentele existente, dar nu le șterge pe cele eliminate din soluție.
</details>

<details><summary>Întrebarea 38</summary>

**Răspuns: A.**
Foundry oferă control pro-code asupra modelului, căutării vectoriale și evaluărilor.
- B, C, D: nu sunt platforme de agenți.
</details>

<details><summary>Întrebarea 39</summary>

**Răspuns: A.**
Code apps se comportă ca aplicațiile Power Apps: necesită partajare, licență premium și consimțământ la conexiuni.
- B, C, D: sunt irelevante sau nesigure.
</details>

<details><summary>Întrebarea 40</summary>

**Răspuns: B.**
Timer-ul la 10 minute + `modifiedSince` dau sincronizarea incrementală. Upsert pe alternate key elimină duplicatele, iar Managed Identity elimină secretele.
- A: un plugin pe Retrieve nu e un mecanism de sincronizare și depinde de citiri.
- C: e procesul actual, cu duplicate.
- D: direcția e greșită.
</details>

<details><summary>Întrebarea 41</summary>

**Răspuns: B.**
Plugin sync = valoare corectă imediat, pe toate canalele, cu rollback la eroare. Setarea în `Target` evită un update suplimentar.
- A: rulează după commit.
- C: rollup e asincron și doar agregă.
- D: nu acoperă API-ul.
</details>

<details><summary>Întrebarea 42</summary>

**Răspuns: A.**
PCF dataset înlocuiește vizualizarea grid-ului unui view sau subgrid.
- B, C, D: nu oferă panoul drag-and-drop integrat în view.
</details>

<details><summary>Întrebarea 43</summary>

**Răspuns: B.**
Aprobare umană, durată de 2 zile (sub limita de 30 de zile), Teams nativ.
- A: plugin-ul are limită de 2 minute.
- C: înseamnă reinventarea Approvals.
- D: nu există aprobare reală.
</details>

<details><summary>Întrebarea 44</summary>

**Răspuns: A, B.**
ALM corect (unmanaged → managed, pipeline) și connection references cu identități non-personale.
- C: perpetuează problema.
- D: co-ownerii nu schimbă identitatea conexiunii.
- E: copierea suprascrie datele TEST și nu e un deployment.
</details>

<details><summary>Întrebarea 45</summary>

1. **Da**: BU per țară + depth BU limitează turele vizibile.
2. **Nu**: scoaterea de pe formular nu e securitate; câmpul rămâne accesibil prin API, views, export.
3. **Da**: column security se aplică server-side.
</details>

---

## Scor pe domenii

| Domeniu | Întrebări | Total | Corecte | % |
|---|---|---|---|---|
| LP1 — Extend Dataverse with code and Azure compute | 1, 5, 6, 7, 8, 9, 10, 18, 26, 35, 41 | 11 | | |
| LP2 — Build professional Power Apps experiences | 3, 11, 12, 15, 20, 28, 39, 42 | 8 | | |
| LP3 — Build automation and agent integrations | 2, 13, 17, 22, 24, 29, 38, 43 | 8 | | |
| LP4 — Integrate Dataverse with services and external data | 4, 14, 19, 21, 25, 30, 31, 40 | 8 | | |
| LP5 — Design and deliver secure Power Platform solutions | 16, 23, 27, 32, 33, 34, 36, 37, 44, 45 | 10 | | |
| **Total** | | **45** | | |

Compară cu tabelul din mock #1 ([ziua-29-test.md](ziua-29-test.md)). **≥ 85%** pe domeniu = pregătit; **75–84%** = remediere țintită 1–2 zile; **< 75%** = reia laboratoarele principale ale domeniului înainte de programarea examenului. La întrebările cu mai multe părți, acordă punctul doar dacă toate părțile sunt corecte.
