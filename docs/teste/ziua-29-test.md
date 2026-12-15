# Test Ziua 29 — Mock exam #1 (AB-400)

> 45 întrebări · timp recomandat 100 min · prag de trecere 80% (țintă 85%) · Plan: [ziua-29-simulare-examen.md](../plan-zilnic/ziua-29-simulare-examen.md)

**Reguli de simulare:** fără notițe, fără pauze. Întrebările 6–7 și 18–19 sunt serii "Soluția îndeplinește obiectivul?": după ce răspunzi la una, nu te întorci. Întrebările 40–45 formează case study-ul **Fabrikam Recruitment**: după ce îl termini, nu te mai întorci la el.

Domenii (cele 5 trasee AB-400):
- **LP1**: Extend Dataverse with code and Azure compute
- **LP2**: Build professional Power Apps experiences
- **LP3**: Build automation and agent integrations
- **LP4**: Integrate Dataverse with services and external data
- **LP5**: Design and deliver secure Power Platform solutions

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*
*Domeniu: LP1*

La crearea unei oferte comerciale (`rcm_commercialoffer`) trebuie creată automat o înregistrare `rcm_approvalrequest` legată de ofertă. Dacă crearea cererii eșuează, nici oferta nu trebuie salvată. Unde înregistrezi pluginul?

- A. Create, PreValidation, sincron
- B. Create, PreOperation, sincron
- C. Create, PostOperation, sincron
- D. Create, PostOperation, asincron

---

## Întrebarea 2
*Tip: alegere unică (scenariu)*
*Domeniu: LP5*

Echipa importă soluția `RecruitmentCRM` în `RCM-TEST`. Cerințe: componentele să nu poată fi modificate direct în TEST, iar dezinstalarea să elimine toate componentele soluției. Cum exporți soluția din DEV?

- A. Unmanaged, cu opțiunea de a include toate dependențele
- B. Managed
- C. Unmanaged, apoi blochezi customizările din TEST prin roluri
- D. Ca patch unmanaged

---

## Întrebarea 3
*Tip: completare cod*
*Domeniu: LP2*

Completează handler-ul OnChange înregistrat cu opțiunea *Pass execution context as first parameter*. Secțiunea `interview` din tab-ul `general` trebuie să fie vizibilă doar când statusul are valoarea 105000002.

```javascript
function onStatusChange(executionContext) {
    const formContext = executionContext.[1]();
    const status = formContext.getAttribute("rcm_status").[2]();
    formContext.ui.tabs.get("general").sections.get("interview").[3](status === 105000002);
}
```

Opțiuni [1]: `getFormContext` · `getContext` · `getEventSource`
Opțiuni [2]: `getValue` · `getText` · `getSelectedOption`
Opțiuni [3]: `setVisible` · `setDisplayState` · `setDisabled`

---

## Întrebarea 4
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

Înregistrezi un webhook către un API existent. API-ul validează fiecare request după headerul `x-api-key`. Ce tip de autentificare alegi în Plugin Registration Tool?

- A. WebhookKey
- B. HttpQueryString
- C. HttpHeader
- D. SASKey

---

## Întrebarea 5
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Un flow trimite cererea de aprobare a unei oferte către trei manageri. Decizia primului manager care răspunde trebuie să fie cea finală. Ce tip de aprobare configurezi în acțiunea *Start and wait for an approval*?

- A. Approve/Reject – Everyone must approve
- B. Approve/Reject – First to respond
- C. Custom Responses – Wait for all responses
- D. Sequential approval cu trei acțiuni separate

---

## Întrebarea 6
*Tip: serie "Soluția îndeplinește obiectivul?"*
*Domeniu: LP1*

Un plugin folosește o librărie NuGet terță (ex. un parser JSON care nu e inclus în sandbox). Trebuie să înregistrezi pluginul într-un mod suportat de Microsoft.

Soluție: combini librăria și assembly-ul pluginului într-un singur DLL cu ILMerge și înregistrezi DLL-ul rezultat.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 7
*Tip: serie "Soluția îndeplinește obiectivul?"*
*Domeniu: LP1*

Același obiectiv ca la întrebarea 6.

Soluție: creezi proiectul cu `pac plugin init`, construiești un **plugin package** (NuGet) care conține assembly-ul și dependențele, și îl înregistrezi cu Plugin Registration Tool.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 8
*Tip: completare (CLI)*
*Domeniu: LP5*

Generezi un fișier de setări pentru connection references și environment variables, apoi imporți soluția în TEST folosindu-l. Completează comenzile.

```powershell
pac solution [1] --solution-zip .\out\RecruitmentCRM_managed.zip --settings-file .\config\test.json
pac solution import --path .\out\RecruitmentCRM_managed.zip --[2] .\config\test.json
```

Opțiuni [1]: `create-settings` · `check` · `publish`
Opțiuni [2]: `settings-file` · `deployment-settings` · `config`

---

## Întrebarea 9
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

Adaugi un buton în command bar-ul formularului `rcm_application` cu acțiune JavaScript. Funcția are nevoie de contextul formularului pentru a citi coloanele. Ce parametru configurezi în command designer?

- A. `SelectedControl`
- B. `PrimaryControl`
- C. `Xrm.Page`
- D. `PrimaryEntityTypeName`

---

## Întrebarea 10
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

Un sistem extern trebuie să preia la fiecare 15 minute doar candidații creați, modificați sau șterși de la ultima sincronizare, prin Web API. Ce abordare folosești?

- A. Filtrezi după `modifiedon` mai mare decât ultima rulare
- B. Activezi Change Tracking pe tabelă, trimiți headerul `Prefer: odata.track-changes` și folosești `@odata.deltaLink` la rulările următoare
- C. Înregistrezi un plugin asincron care scrie modificările într-un fișier
- D. Folosești `$expand` pe tabela de audit

---

## Întrebarea 11
*Tip: completare cod*
*Domeniu: LP1*

Completează paginarea unui `QueryExpression` care poate întoarce peste 5.000 de rânduri.

```csharp
var query = new QueryExpression("rcm_candidate") { ColumnSet = new ColumnSet("rcm_name") };
query.PageInfo = new PagingInfo { Count = 5000, PageNumber = 1 };
EntityCollection page;
do
{
    page = service.RetrieveMultiple(query);
    Process(page.Entities);
    query.PageInfo.PageNumber++;
    query.PageInfo.[1] = page.[2];
} while (page.[3]);
```

Opțiuni [1] / [2]: `PagingCookie` · `TotalRecordCount` · `MinActiveRowVersion`
Opțiuni [3]: `MoreRecords` · `TotalRecordCountLimitExceeded` · `Entities.Any()`

---

## Întrebarea 12
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Un flow de producție actualizează candidați în Dataverse. În prezent folosește conexiunea personală a unui developer, care pleacă din companie. Flow-ul trebuie să continue să funcționeze fără dependență de un cont de utilizator. Ce faci?

- A. Partajezi flow-ul cu un alt developer
- B. Creezi o conexiune Dataverse autentificată cu un service principal (app registration) care are application user și rol în environment, și actualizezi connection reference-ul
- C. Exporți flow-ul ca pachet .zip legacy și îl reimporți
- D. Dezactivezi MFA pentru contul developerului

---

## Întrebarea 13
*Tip: alegere multiplă — Alege DOUĂ*
*Domeniu: LP5*

Configurezi Power Platform Pipelines (in-product) pentru a muta `RecruitmentCRM` din DEV în TEST și PROD. Ce DOUĂ cerințe trebuie îndeplinite?

- A. Environment-urile țintă (TEST, PROD) sunt Managed Environments
- B. Există un environment gazdă (host) pentru pipeline-uri, unde se configurează pipeline-ul și etapele
- C. Repository-ul GitHub are un workflow YAML pentru fiecare etapă
- D. Soluția este exportată manual ca managed înainte de fiecare rulare
- E. Toate environment-urile sunt de tip Developer

---

## Întrebarea 14
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

Un buton *Schedule interview* din command bar-ul `rcm_candidate` trebuie să fie vizibil doar când `rcm_status` = Interview. Cerința: fără JavaScript. Ce folosești?

- A. O regulă de afișare (display rule) în Ribbon Workbench cu JavaScript custom
- B. Formula Power Fx în proprietatea *Visible* a comenzii în command designer
- C. Un business rule care ascunde butonul
- D. Un PCF care înlocuiește command bar-ul

---

## Întrebarea 15
*Tip: Da/Nu pentru 3 afirmații*
*Domeniu: LP4*

Despre alternate keys în Dataverse:

1. După crearea unui alternate key, Dataverse creează asincron un index; cheia poate fi folosită după ce statusul devine Active.
2. Un alternate key poate include o coloană Multiple lines of text (memo).
3. În Web API poți adresa o înregistrare prin cheia alternativă, de exemplu `rcm_candidates(rcm_email='a@b.com')`.

---

## Întrebarea 16
*Tip: ordonare pași*
*Domeniu: LP1*

Depanezi în Visual Studio un plugin sincron care eșuează doar în environment, folosind Plugin Profiler. Pune pașii în ordine.

1. Reproduci operația în aplicație (ex. salvezi oferta) și salvezi profilul generat
2. Instalezi Plugin Profiler din Plugin Registration Tool
3. În PRT alegi *Debug* (Replay) cu profilul salvat și assembly-ul local, apoi pornești execuția
4. Pornești profilarea (*Start Profiling*) pe step-ul pluginului
5. Atașezi debugger-ul Visual Studio la procesul Plugin Registration Tool și setezi breakpoint-uri

---

## Întrebarea 17
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Un flow parcurge 500 de aplicații cu *Apply to each* (concurrency control = 20) și incrementează o variabilă `approvedCount`. Totalul afișat la final este uneori mai mic decât cel real. Ce corectezi?

- A. Mărești concurrency la 50
- B. Dezactivezi concurrency control sau înlocuiești variabila cu o agregare după buclă (ex. `length()` pe un array filtrat)
- C. Adaugi o acțiune *Delay* în buclă
- D. Muti flow-ul într-o soluție

---

## Întrebarea 18
*Tip: serie "Soluția îndeplinește obiectivul?"*
*Domeniu: LP5*

În `RCM-TEST` (soluție managed), cineva a modificat direct formularul `rcm_candidate`. Noua versiune managed importată nu își afișează modificările pe formular. Trebuie ca formularul să reflecte soluția managed.

Soluție: în *Solution layers* pentru formular, elimini stratul unmanaged activ (*Remove active customizations*).

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 19
*Tip: serie "Soluția îndeplinește obiectivul?"*
*Domeniu: LP5*

Același obiectiv ca la întrebarea 18.

Soluție: dezinstalezi soluția managed și imporți în TEST versiunea **unmanaged** a soluției.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 20
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

Datele despre contracte sunt într-o bază Azure SQL a sistemului de facturare. Recrutorii trebuie să le vadă în aplicația model-driven, legate de `account`, fără a copia datele în Dataverse. Ce folosești?

- A. Un dataflow programat care importă zilnic datele
- B. O virtual table (de ex. prin virtual connector provider pentru SQL Server)
- C. Un plugin pe Retrieve care citește din SQL
- D. Elastic table

---

## Întrebarea 21
*Tip: completare cod*
*Domeniu: LP1*

O Azure Function (.NET 10 isolated) obține un token pentru Dataverse cu Managed Identity. Completează codul.

```csharp
var credential = new [1]();
var token = await credential.GetTokenAsync(
    new TokenRequestContext(new[] { "[2]" }));
```

Opțiuni [1]: `DefaultAzureCredential` · `ClientSecretCredential` · `UsernamePasswordCredential`
Opțiuni [2]: `https://fabrikam.crm4.dynamics.com/.default` · `https://graph.microsoft.com/.default` · `https://fabrikam.crm4.dynamics.com/user_impersonation`

---

## Întrebarea 22
*Tip: completare cod*
*Domeniu: LP2*

Completează apelul care întoarce aplicațiile unui candidat (lookup `rcm_candidateid`).

```javascript
const result = await Xrm.WebApi.retrieveMultipleRecords(
    "rcm_application",
    "?$select=rcm_stage&$filter=[1] eq " + candidateId);
result.[2].forEach(a => console.log(a.rcm_stage));
```

Opțiuni [1]: `_rcm_candidateid_value` · `rcm_candidateid` · `rcm_candidateid/id`
Opțiuni [2]: `entities` · `value` · `records`

---

## Întrebarea 23
*Tip: alegere unică (scenariu)*
*Domeniu: LP3*

Ai un MCP server care expune tool-uri read-only pentru căutarea candidaților. Un agent Copilot Studio trebuie să le folosească, iar orchestratorul să le aleagă automat după descriere. Ce faci?

- A. Copiezi codul tool-urilor într-un topic
- B. Adaugi MCP server-ul ca tool în agent (conexiune către endpoint-ul MCP) și folosești generative orchestration
- C. Exporți tool-urile ca fișier PDF și îl adaugi ca knowledge
- D. Creezi un cloud flow programat care apelează MCP server-ul la fiecare oră

---

## Întrebarea 24
*Tip: alegere unică (scenariu)*
*Domeniu: LP1*

Un plugin apelează cu `HttpClient` un serviciu intern la adresa `https://10.20.30.40/api/score`. În sandbox-ul Dataverse apelul eșuează, deși serviciul e public și accesibil din internet. Cauza cea mai probabilă?

- A. Sandbox-ul nu permite apeluri către adrese IP; trebuie folosit un nume DNS
- B. Pluginurile nu pot face apeluri HTTPS
- C. `HttpClient` nu există în .NET Framework 4.6.2
- D. Lipsește privilegiul *prvExternalCall* din rolul userului

---

## Întrebarea 25
*Tip: completare (YAML)*
*Domeniu: LP5*

Completează job-ul GitHub Actions care construiește soluția managed din sursă și o importă în TEST.

```yaml
- uses: microsoft/powerplatform-actions/[1]@v1
  with:
    solution-folder: src/solutions/RecruitmentCRM
    solution-file: out/RecruitmentCRM_managed.zip
    solution-type: Managed
- uses: microsoft/powerplatform-actions/[2]@v1
  with:
    environment-url: ${{ vars.TEST_URL }}
    app-id: ${{ vars.CLIENT_ID }}
    client-secret: ${{ secrets.CLIENT_SECRET }}
    tenant-id: ${{ vars.TENANT_ID }}
    solution-file: out/RecruitmentCRM_managed.zip
```

Opțiuni [1] / [2]: `pack-solution` · `unpack-solution` · `export-solution` · `import-solution` · `publish-solution`

(Versiunea `@v1` e orientativă; verifică versiunea curentă a acțiunilor.)

---

## Întrebarea 26
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

Fiecare modificare a unei aplicații trebuie transmisă în timp real către un pipeline de procesare a fluxurilor (stream processing), cu volum mare și mai mulți cititori independenți care citesc în paralel din partiții. Ce tip de service endpoint înregistrezi în Dataverse?

- A. Webhook
- B. Azure Service Bus queue
- C. Azure Event Hub
- D. Azure Service Bus two-way relay

---

## Întrebarea 27
*Tip: alegere multiplă — Alege DOUĂ*
*Domeniu: LP2*

Un control PCF de tip dataset afișează aplicațiile. Utilizatorul trebuie să poată încărca mai multe înregistrări decât prima pagină. Ce DOUĂ elemente folosești?

- A. `context.parameters.<dataset>.paging.hasNextPage`
- B. `context.parameters.<dataset>.paging.loadNextPage()`
- C. `Xrm.Page.data.refresh()`
- D. `context.webAPI.retrieveMultipleRecords` cu `$skip`
- E. `notifyOutputChanged()` pentru a încărca pagina următoare

---

## Întrebarea 28
*Tip: Da/Nu pentru 3 afirmații*
*Domeniu: LP1*

1. Un plugin PreOperation poate transmite o valoare unui plugin PostOperation din același pipeline prin `SharedVariables`.
2. *Secure configuration* a unui step este exportată împreună cu soluția.
3. Un post-image pe mesajul Create este disponibil pentru un step înregistrat în PostOperation.

---

## Întrebarea 29
*Tip: completare (expresie)*
*Domeniu: LP3*

Completezi într-un flow textul unui email: data curentă în format `2026-12-15` și comentariul din trigger sau `N/A` dacă lipsește.

```
@{[1](utcNow(), 'yyyy-MM-dd')} – @{[2](triggerBody()?['rcm_comments'], 'N/A')}
```

Opțiuni [1]: `formatDateTime` · `convertTimeZone` · `addDays`
Opțiuni [2]: `coalesce` · `if` · `empty`

---

## Întrebarea 30
*Tip: alegere unică (scenariu)*
*Domeniu: LP5*

Pipeline-ul de CI/CD se autentifică în TEST cu un app registration Entra ID (client ID + certificat). Importul eșuează cu o eroare de acces. Ce lipsește cel mai probabil?

- A. Licența Power Apps Premium pentru app registration
- B. Un application user în environment-ul TEST, asociat app registration-ului, cu un rol de securitate adecvat
- C. Adăugarea app registration-ului ca owner al subscripției Azure
- D. Activarea MFA pentru app registration

---

## Întrebarea 31
*Tip: alegere unică (scenariu)*
*Domeniu: LP4*

Construiești un custom connector pentru un API protejat de Microsoft Entra ID. Fiecare utilizator trebuie să apeleze API-ul cu propria identitate. Ce tip de autentificare configurezi în connector?

- A. API Key
- B. Basic authentication
- C. OAuth 2.0 cu identity provider Microsoft Entra ID (Azure Active Directory), cu resource URL-ul API-ului
- D. No authentication, cu cheia în header-ul definit prin policy

---

## Întrebarea 32
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

În OnSave al formularului `rcm_application`, trebuie să verifici cu `Xrm.WebApi` (asincron) că postul este încă deschis și să anulezi salvarea dacă nu. Care este abordarea suportată?

- A. Folosești `XMLHttpRequest` sincron
- B. Activezi *Async save handler* în setările aplicației, handler-ul returnează un `Promise`, iar la eșec apelezi `getEventArgs().preventDefault()`
- C. Folosești `setTimeout` pentru a amâna salvarea
- D. Muți verificarea în OnLoad

---

## Întrebarea 33
*Tip: alegere unică (scenariu)*
*Domeniu: LP1*

Publici un Custom API ca parte a unui produs ISV. Clienții nu trebuie să poată înregistra pluginuri proprii pe mesajul tău, pentru a nu-i altera comportamentul. Ce setezi?

- A. Is Private = true
- B. Allowed Custom Processing Step Type = None
- C. Is Function = true
- D. Binding Type = Global

---

## Întrebarea 34
*Tip: alegere multiplă — Alege DOUĂ*
*Domeniu: LP3*

Un flow apelează un API extern cu o cheie secretă. Cheia nu trebuie să apară în definiția flow-ului și nici în istoricul rulărilor. Ce DOUĂ măsuri iei?

- A. Folosești o environment variable de tip Secret care referă un secret din Azure Key Vault
- B. Activezi *Secure inputs* și *Secure outputs* pe acțiunile care folosesc secretul
- C. Pui cheia într-o variabilă `Initialize variable` la începutul flow-ului
- D. Pui cheia într-o environment variable de tip Text
- E. Stochezi cheia într-o coloană a unei tabele Dataverse vizibile tuturor

---

## Întrebarea 35
*Tip: alegere unică (scenariu)*
*Domeniu: LP5*

Organizația vrea să împiedice flow-urile și aplicațiile din `RCM-*` să combine conectorul Dataverse cu conectori de social media sau cu servicii personale de stocare. Ce configurezi?

- A. Un rol de securitate fără privilegii pe tabelele Dataverse
- B. O politică DLP pentru environment-uri, cu Dataverse în grupul Business și conectorii respectivi în Non-business sau Blocked
- C. Un environment security group
- D. Column-level security pe toate tabelele

---

## Întrebarea 36
*Tip: ordonare pași*
*Domeniu: LP4*

Expui un API extern către flow-uri printr-un custom connector, cu ALM corect. Pune pașii în ordine.

1. Configurezi securitatea (ex. OAuth 2.0) în wizard
2. Imporți definiția OpenAPI în wizard-ul de custom connector, în soluția `RecruitmentCRM`
3. Testezi operațiile din tab-ul *Test*, creând o conexiune
4. Publici API-ul extern cu o definiție OpenAPI validă
5. Folosești connectorul într-un flow solution-aware, prin connection reference

---

## Întrebarea 37
*Tip: alegere unică (scenariu)*
*Domeniu: LP2*

Formularul `rcm_candidate` se încarcă greu doar pentru unii utilizatori. Vrei să vezi ce requesturi, scripturi și controale rulează în sesiunea lor, în timp real. Ce instrument folosești?

- A. Plugin Trace Log
- B. Monitor (Power Apps), atașat la sesiunea aplicației model-driven
- C. Solution checker
- D. Application Insights al Azure Function

---

## Întrebarea 38
*Tip: alegere unică (scenariu)*
*Domeniu: LP5*

Field security profile-ul `RCM Salary Viewers` este inclus în soluția managed importată în TEST. După import, managerii din TEST nu văd `rcm_salarymax`. Ce faci?

- A. Reimporți soluția cu opțiunea de suprascriere
- B. Adaugi utilizatorii sau echipele managerilor în profil, direct în TEST (asignările de membri nu sunt transportate de soluție)
- C. Dezactivezi column security pe coloană
- D. Asignezi managerilor rolul System Administrator

---

## Întrebarea 39
*Tip: alegere unică (scenariu)*
*Domeniu: LP1*

Un plugin asincron nu pare să ruleze: valorile nu se actualizează, iar utilizatorul nu vede nicio eroare. Unde verifici primul?

- A. Run history din Power Automate
- B. *System Jobs* (async operations), unde job-ul pluginului apare cu status și mesaj de eroare
- C. Consola browserului
- D. Audit history al înregistrării

---

## Case study — Fabrikam Recruitment (întrebările 40–45)

### Background

Fabrikam Recruitment este o agenție de recrutare din UE, cu 400 de recrutori organizați în trei regiuni: **North**, **South** și **Central**. Fiecare regiune are un manager regional. Fabrikam a adoptat Dynamics 365 / Dataverse pentru gestionarea candidaților și a plasărilor.

### Current environment

- Trei environment-uri: `FAB-DEV` (unmanaged), `FAB-UAT`, `FAB-PROD`. Soluțiile sunt exportate manual din DEV și importate manual, cu editarea manuală a URL-urilor după import.
- Publisher: `fab`. Tabele custom: `fab_candidate`, `fab_placement`.
- Sistemul de salarizare (payroll) rulează on-premises și este disponibil doar în timpul programului. Are acces outbound la Azure.
- Fabrikam are un abonament Azure cu Key Vault și o echipă .NET.
- Politicile de recrutare sunt documente într-o bibliotecă SharePoint.

### Requirements

- **R1.** Recrutorii văd doar candidații din regiunea lor. Managerii regionali văd toți candidații din regiunea lor.
- **R2.** Coloana `fab_salaryexpectation` este vizibilă doar managerilor regionali, inclusiv în exporturi și în API.
- **R3.** Când o plasare (`fab_placement`) devine *Confirmed*, payroll-ul trebuie să primească evenimentul. Niciun eveniment nu se poate pierde, chiar dacă payroll-ul e offline peste noapte.
- **R4.** La crearea unui candidat se rulează un background check extern care durează până la 15 minute și cere autentificare cu certificat client.
- **R5.** Pe formularul candidatului, recrutorii vor un indicator vizual (gauge) al potrivirii competențelor, reutilizabil pe mai multe formulare și tabele.
- **R6.** În Teams, recrutorii vor un asistent care răspunde la întrebări despre politici și despre statusul candidaților, fără a expune date la care nu au acces.
- **R7.** Deployment-urile trebuie automatizate din GitHub. URL-ul serviciului de background check diferă pe fiecare environment și nu trebuie editat manual după import.

### Technical constraints

- Minimizarea codului custom acolo unde o funcționalitate standard îndeplinește cerința.
- Toate componentele sunt solution-aware, cu prefixul `fab`.
- Niciun secret în cod sau în configurația aplicațiilor; se preferă Managed Identity.
- Pluginurile nu trebuie să depășească limitele sandbox.

---

## Întrebarea 40
*Tip: case study — alegere multiplă, Alege DOUĂ*
*Domeniu: LP5*

Ce DOUĂ configurări îndeplinesc R1 și R2?

- A. Un business unit per regiune; rolul recrutorilor cu Read = Business Unit pe `fab_candidate`; managerii regionali în BU-ul regiunii, cu Read = Business Unit (sau Parent:Child BU)
- B. Column security pe `fab_salaryexpectation` și un field security profile cu Read pentru managerii regionali
- C. Trei formulare diferite pe regiune, fiecare cu un filtru pe regiune
- D. Un business rule care ascunde `fab_salaryexpectation` pentru recrutori
- E. Rolul recrutorilor cu Read = Organization și views filtrate pe regiune

---

## Întrebarea 41
*Tip: case study — alegere unică*
*Domeniu: LP5*

Cum îndeplinești R7?

- A. Hardcodezi URL-ul în plugin, câte o versiune de assembly per environment
- B. O environment variable `fab_BackgroundCheckUrl` în soluție, valori per environment într-un deployment settings file folosit de workflow-ul GitHub Actions la import
- C. Editezi URL-ul în fiecare environment după import, cu un checklist
- D. Stochezi URL-ul într-o coloană a unui rând de configurare creat manual

---

## Întrebarea 42
*Tip: case study — alegere unică*
*Domeniu: LP4*

Cum îndeplinești R3?

- A. Webhook sincron pe Update `fab_placement`, către un endpoint al payroll-ului
- B. Service endpoint Azure Service Bus (queue), step asincron pe Update `fab_placement` cu filtering attribute pe status; un consumator on-premises citește coada când e online și procesează idempotent
- C. Plugin sincron care apelează payroll-ul și aruncă excepție dacă e offline
- D. Cloud flow programat la miezul nopții care trimite toate plasările

---

## Întrebarea 43
*Tip: case study — alegere unică*
*Domeniu: LP1*

Cum îndeplinești R4, respectând constrângerile tehnice?

- A. Plugin sincron PostOperation pe Create `fab_candidate` care apelează serviciul cu certificatul stocat în secure configuration
- B. Plugin asincron care face polling pe serviciu până la 15 minute
- C. Step asincron pe Create care trimite contextul în Service Bus (sau webhook async); o Azure Function cu Managed Identity citește certificatul din Key Vault, apelează serviciul și scrie rezultatul în Dataverse printr-un application user
- D. Client script OnSave care apelează serviciul din browser

---

## Întrebarea 44
*Tip: case study — alegere unică*
*Domeniu: LP2*

Cum îndeplinești R5?

- A. Un web resource HTML inserat pe fiecare formular, cu cod duplicat
- B. Un control PCF de tip field, legat de o coloană numerică, configurat pe formularele dorite
- C. O code app separată deschisă dintr-un link
- D. Un business rule care colorează câmpul

---

## Întrebarea 45
*Tip: case study — alegere unică*
*Domeniu: LP3*

Cum îndeplinești R6?

- A. Un agent Copilot Studio publicat în Teams, cu knowledge din biblioteca SharePoint și un tool Dataverse, cu autentificare *Authenticate with Microsoft*, astfel încât datele să fie accesate cu identitatea utilizatorului
- B. Un agent Copilot Studio fără autentificare, cu conexiune Dataverse a administratorului
- C. Un bot în Azure care citește o copie zilnică a datelor exportată în CSV
- D. Un cloud flow care trimite zilnic un email cu toți candidații

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: C.**
În PostOperation sync ai ID-ul ofertei, deci poți seta lookup-ul pe cererea de aprobare. Totul e în aceeași tranzacție, iar o excepție anulează și oferta.
- A și B: ID-ul nu e garantat disponibil (poate fi setat explicit în Pre, dar nu e patternul standard), iar înregistrarea părinte nu există încă în baza de date pentru a crea un rând legat.
- D: async rulează după commit și nu poate anula operația.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: B.**
Soluțiile managed se folosesc în TEST/PROD: nu sunt editabile direct (fără strat unmanaged), iar dezinstalarea elimină componentele.
- A și D: soluțiile unmanaged nu se dezinstalează curat; componentele rămân.
- C: rolurile nu înlocuiesc modelul managed.
</details>

<details><summary>Întrebarea 3</summary>

**[1] `getFormContext` · [2] `getValue` · [3] `setVisible`.**
Pentru un choice, `getValue` întoarce valoarea numerică, iar `getText` eticheta. `setDisplayState` e pentru tab-uri (expandat/restrâns), iar `setDisabled` se aplică controalelor.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: C.**
HttpHeader trimite perechile cheie/valoare configurate ca headere HTTP.
- A: WebhookKey trimite cheia ca query string `code` (stilul Azure Functions).
- B: HttpQueryString trimite parametri în query string.
- D: SASKey e pentru Service Bus, nu pentru webhook.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B.**
*First to respond* finalizează la primul răspuns.
- A: așteaptă aprobarea tuturor.
- C: așteaptă toate răspunsurile.
- D: secvențialitatea nu e cerută.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: B (Nu).**
ILMerge nu e suportat pentru assembly-urile de plugin. Soluția suportată sunt plugin packages / dependent assemblies.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: A (Da).**
Plugin packages (NuGet) permit includerea dependențelor și sunt înregistrate cu PRT sau `pac plugin push`.
</details>

<details><summary>Întrebarea 8</summary>

**[1] `create-settings` · [2] `settings-file`.**
`create-settings` generează JSON-ul cu connection references și environment variables, iar `import --settings-file` aplică valorile la import.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: B.**
`PrimaryControl` transmite formContext-ul (pe formular) sau grid-ul principal.
- A: `SelectedControl` e pentru grid-ul selectat (subgrid/view).
- C: `Xrm.Page` e depreciat.
- D: transmite doar numele tabelei.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**
Change tracking întoarce create/update/**delete** de la ultimul token.
- A: filtrul pe `modifiedon` nu detectează ștergerile și poate rata rânduri din cauza diferențelor de timp.
- C: e complicat și fragil.
- D: auditul nu e destinat sincronizării.
</details>

<details><summary>Întrebarea 11</summary>

**[1] `PagingCookie` · [2] `PagingCookie` · [3] `MoreRecords`.**
Cookie-ul de paginare face paginarea eficientă, iar `MoreRecords` arată dacă mai există pagini. `TotalRecordCount` e doar un număr.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**
Conexiunea cu service principal elimină dependența de un utilizator. Connection reference-ul permite schimbarea fără editarea flow-ului.
- A: partajarea mută dependența la alt om.
- C: nu rezolvă identitatea.
- D: e nesigur.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A, B.**
Pipelines au nevoie de un host (environment cu aplicația Power Platform Pipelines sau host-ul implicit al platformei — verifică opțiunile curente), iar țintele trebuie să fie Managed Environments.
- C: GitHub nu e necesar.
- D: Pipelines exportă automat.
- E: tipul Developer nu e o cerință.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**
Modern commanding permite formule Power Fx pentru *Visible*, fără JS.
- A: folosește JS.
- C: business rules nu controlează butoanele.
- D: PCF ar fi exagerat.
</details>

<details><summary>Întrebarea 15</summary>

1. **Da**: indexul se creează asincron (status Pending → Active; Failed în caz de duplicate).
2. **Nu**: tipurile permise sunt Decimal, Whole number, Single line of text, Date and time, Lookup, Choice; memo nu.
3. **Da**: e sintaxa de adresare prin cheie alternativă.
</details>

<details><summary>Întrebarea 16</summary>

**Ordine: 2 → 4 → 1 → 5 → 3.**
Instalezi profiler-ul, pornești profilarea, reproduci și salvezi profilul, atașezi VS la PRT, apoi rulezi replay-ul. Pașii 5 și 3 se fac practic împreună: atașezi debugger-ul înainte de *Start Execution*.
</details>

<details><summary>Întrebarea 17</summary>

**Răspuns: B.**
Variabilele sunt globale pentru run; iterațiile paralele produc race conditions.
- A: agravează problema.
- C: nu garantează nimic.
- D: soluția nu are legătură.
</details>

<details><summary>Întrebarea 18</summary>

**Răspuns: A (Da).**
Stratul unmanaged activ stă deasupra celui managed. Eliminarea lui expune versiunea managed.
</details>

<details><summary>Întrebarea 19</summary>

**Răspuns: B (Nu).**
Pierzi beneficiile managed, iar un unmanaged în TEST e anti-pattern. Problema reală (stratul activ) se rezolvă cu varianta din întrebarea 18.
</details>

<details><summary>Întrebarea 20</summary>

**Răspuns: B.**
Virtual tables afișează date externe ca tabele Dataverse, fără replicare.
- A: copiază datele.
- C: nu e suportat ca pattern.
- D: elastic tables stochează datele în Dataverse (Cosmos DB în spate).
</details>

<details><summary>Întrebarea 21</summary>

**[1] `DefaultAzureCredential` · [2] `https://fabrikam.crm4.dynamics.com/.default`.**
`DefaultAzureCredential` folosește Managed Identity în Azure și credențialele developerului local. Scope-ul este URL-ul org-ului + `/.default`, nu Graph.
</details>

<details><summary>Întrebarea 22</summary>

**[1] `_rcm_candidateid_value` · [2] `entities`.**
Lookup-urile se filtrează prin proprietatea `_<name>_value`. `Xrm.WebApi.retrieveMultipleRecords` întoarce `{ entities, nextLink }`; `value` apare în răspunsul brut al Web API, nu în Xrm.WebApi.
</details>

<details><summary>Întrebarea 23</summary>

**Răspuns: B.**
Copilot Studio suportă adăugarea unui MCP server ca tool; tool-urile expuse devin disponibile orchestratorului. Verifică cerințele de transport (ex. streamable HTTP) în documentația curentă.
- A, C, D: nu integrează tool-urile.
</details>

<details><summary>Întrebarea 24</summary>

**Răspuns: A.**
Sandbox-ul permite doar HTTP/HTTPS către nume de host (fără IP-uri și fără localhost).
- B: HTTPS e permis.
- C: `HttpClient` există.
- D: privilegiul nu există.
</details>

<details><summary>Întrebarea 25</summary>

**[1] `pack-solution` · [2] `import-solution`.**
Din folderul sursă (unpacked) construiești zip-ul managed cu `pack-solution`, apoi îl imporți. `export-solution`/`unpack-solution` se folosesc în direcția DEV → Git.
</details>

<details><summary>Întrebarea 26</summary>

**Răspuns: C.**
Event Hub e destinat streamingului cu volum mare, partiții și consumer groups.
- A: webhook = un endpoint.
- B: queue = un consumator logic, fără partiționare pentru streaming.
- D: relay two-way e pentru răspuns sincron.
</details>

<details><summary>Întrebarea 27</summary>

**Răspuns: A, B.**
API-ul de paginare al dataset-ului se folosește din control.
- C: depreciat.
- D: ocolește dataset-ul (posibil, dar nu e mecanismul dataset).
- E: `notifyOutputChanged` e pentru output-uri.
</details>

<details><summary>Întrebarea 28</summary>

1. **Da.**
2. **Nu**: secure configuration nu se exportă (e protejată); unsecure configuration se exportă.
3. **Da**: post-image-urile sunt disponibile în PostOperation.
</details>

<details><summary>Întrebarea 29</summary>

**[1] `formatDateTime` · [2] `coalesce`.**
`coalesce` întoarce primul argument non-null. `if` + `empty` ar funcționa, dar e mai lung și nu încape în șablon.
</details>

<details><summary>Întrebarea 30</summary>

**Răspuns: B.**
Service principal-ul are nevoie de application user și rol în fiecare environment.
- A: application users nu necesită licență.
- C: nu are legătură cu Dataverse.
- D: MFA nu se aplică service principals.
</details>

<details><summary>Întrebarea 31</summary>

**Răspuns: C.**
OAuth 2.0 cu Entra ID oferă delegare per utilizator.
- A, B, D: credențiale partajate, fără identitatea userului.
</details>

<details><summary>Întrebarea 32</summary>

**Răspuns: B.**
Async save handlers permit returnarea unui Promise (cu timeout — verifică valoarea în documentație).
- A: XHR sincron e depreciat și blochează UI-ul.
- C: nu blochează salvarea.
- D: nu acoperă momentul salvării.
</details>

<details><summary>Întrebarea 33</summary>

**Răspuns: B.**
*None* interzice înregistrarea de step-uri custom pe mesaj.
- A: Private doar ascunde API-ul din metadata.
- C și D: nu au legătură.
</details>

<details><summary>Întrebarea 34</summary>

**Răspuns: A, B.**
Secretul vine din Key Vault prin env var de tip Secret, iar Secure inputs/outputs ascund valorile din run history.
- C, D, E: expun cheia.
</details>

<details><summary>Întrebarea 35</summary>

**Răspuns: B.**
DLP-ul clasifică conectorii; conectorii din grupuri diferite nu pot fi combinați, iar cei din Blocked nu pot fi folosiți.
- A: rolurile nu controlează conectorii.
- C: environment security group controlează cine poate fi user în environment.
- D: column security nu are legătură.
</details>

<details><summary>Întrebarea 36</summary>

**Ordine: 4 → 2 → 1 → 3 → 5.**
Ai nevoie de API și de definiția OpenAPI, creezi connectorul în soluție, configurezi securitatea, testezi, apoi îl consumi prin connection reference.
</details>

<details><summary>Întrebarea 37</summary>

**Răspuns: B.**
Monitor capturează evenimentele aplicației (requesturi, timpi, erori) în timp real, inclusiv pentru sesiunea altui utilizator, cu acordul lui.
- A: Plugin Trace Log acoperă doar pluginurile.
- C: Solution checker face analiză statică.
- D: Application Insights al Function nu are legătură cu formularul.
</details>

<details><summary>Întrebarea 38</summary>

**Răspuns: B.**
Profilul (definiția și permisiunile pe coloane) e solution-aware, dar asignarea userilor și echipelor este configurație per environment.
- A: nu adaugă membri.
- C: elimină protecția.
- D: încalcă least privilege.
</details>

<details><summary>Întrebarea 39</summary>

**Răspuns: B.**
Pluginurile async rulează ca system jobs (async operations), iar eșecurile apar acolo cu mesajul de eroare. Plugin Trace Log ajută suplimentar.
- A: run history e pentru flows.
- C: async rulează pe server, nu în browser.
- D: auditul nu arată erorile pluginurilor.
</details>

<details><summary>Întrebarea 40</summary>

**Răspuns: A, B.**
BU per regiune + depth BU acoperă R1; column security acoperă R2, inclusiv în exporturi și API.
- C: formularele nu sunt securitate.
- D: business rule ascunde doar în UI.
- E: Read = Organization expune toți candidații prin API și Advanced Find.
</details>

<details><summary>Întrebarea 41</summary>

**Răspuns: B.**
Environment variables + deployment settings automatizează configurația per mediu.
- A: încalcă ALM.
- C: încalcă cerința "fără editare manuală".
- D: rândurile de date nu sunt transportate de soluție și sunt create manual.
</details>

<details><summary>Întrebarea 42</summary>

**Răspuns: B.**
Coada durabilă păstrează mesajele cât payroll-ul e offline. Consumatorul on-prem face pull outbound (are acces outbound la Azure). Un singur consumator logic → queue e suficientă.
- A: webhook-ul sincron blochează utilizatorul și eșuează când payroll-ul e offline.
- C: idem, plus rollback la confirmare.
- D: nu e în timp real și riscă pierderi sau duplicate fără mecanism.
</details>

<details><summary>Întrebarea 43</summary>

**Răspuns: C.**
Durata de 15 min exclude pluginurile; Managed Identity + Key Vault elimină secretele; procesarea e asincronă.
- A: depășește 2 min și pune certificatul în configurație.
- B: polling 15 min depășește timeout-ul.
- D: certificatul ajunge în browser și nu acoperă crearea prin API.
</details>

<details><summary>Întrebarea 44</summary>

**Răspuns: B.**
Un PCF field este reutilizabil și configurabil pe orice formular sau tabelă cu o coloană compatibilă.
- A: e cod duplicat.
- C: e o aplicație separată, nu un indicator pe formular.
- D: business rule nu poate desena un gauge.
</details>

<details><summary>Întrebarea 45</summary>

**Răspuns: A.**
Autentificarea cu Microsoft + tool cu credențialele userului face ca securitatea Dataverse să se aplice; SharePoint e knowledge pentru politici.
- B: expune date.
- C: e o copie neguvernată, cu date învechite.
- D: nu e un asistent și expune toate datele.
</details>

---

## Scor pe domenii

Bifează întrebările corecte și calculează procentul pe fiecare domeniu.

| Domeniu | Întrebări | Total | Corecte | % |
|---|---|---|---|---|
| LP1 — Extend Dataverse with code and Azure compute | 1, 6, 7, 11, 16, 21, 24, 28, 33, 39, 43 | 11 | | |
| LP2 — Build professional Power Apps experiences | 3, 9, 14, 22, 27, 32, 37, 44 | 8 | | |
| LP3 — Build automation and agent integrations | 5, 12, 17, 23, 29, 34, 45 | 7 | | |
| LP4 — Integrate Dataverse with services and external data | 4, 10, 15, 20, 26, 31, 36, 42 | 8 | | |
| LP5 — Design and deliver secure Power Platform solutions | 2, 8, 13, 18, 19, 25, 30, 35, 38, 40, 41 | 11 | | |
| **Total** | | **45** | | |

Interpretare: **≥ 85%** pe domeniu = solid; **70–84%** = recitește sumarele zilelor aferente; **< 70%** = refă laboratorul principal al domeniului și notează fiecare greșeală în `exam-prep/greseli/`. Pentru întrebările cu mai multe părți (hotspot, Da/Nu, ordonare), acordă punctul doar dacă toate părțile sunt corecte; poți nota separat creditul parțial.
