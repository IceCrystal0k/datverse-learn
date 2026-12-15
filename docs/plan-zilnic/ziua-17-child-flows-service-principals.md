# Ziua 17 — Child flows, retries și service principals

> Săptămâna 4 · ~5,5 h · Traseu Microsoft Learn: *Build automation and agent integrations* (child flows, error handling) + *Design and deliver secure Power Platform solutions* (application users, service principals) · Test: [ziua-17-test.md](../teste/ziua-17-test.md)

---

## Obiectivele zilei

1. Extragi logică reutilizabilă într-un **child flow** apelat cu **Run a Child Flow** și întorci rezultate cu **Respond to a PowerApp or flow**.
2. Înțelegi cerințele child flows: **ambele flow-uri în soluție**, conexiuni **încorporate** (nu „provided by run-only user”).
3. Configurezi și explici **retry policies**: Default (exponential, 4 reîncercări), Exponential interval, Fixed interval, None.
4. Creezi un **service principal**: app registration în Microsoft Entra ID + **application user** în Power Platform admin center + security role.
5. Creezi o **conexiune Dataverse cu service principal** și o legi printr-un **connection reference**.
6. Explici diferențele **user identity vs application identity**: autentificare, audit, licențiere, permisiuni, ciclu de viață.
7. Configurezi **Run only users** pentru flow-uri instant și discuți **flow-uri deținute de service principal**.

---

## Prerechizite

- Ziua 16 finalizată: flow-ul `RCM - Application Approval` și tabela `rcm_flowerrorlog` în soluția `RecruitmentCRM`.
- Drepturi de **Application Administrator** (sau Global Admin) în tenantul Entra ID pentru app registration. Într-un tenant de developer M365 le ai implicit.
- Drepturi de **System Administrator** în `RCM-DEV`.
- Proiectul `src/clients/RecruitmentCrm.SdkConsole` din Ziua 8 (pentru testul din cod).
- Ziua 5: diferența user-delegated vs app-only (OAuth client credentials).

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Child flows, retry policies, identități, application users, licențiere |
| Laborator | 150 min | App registration + application user, conexiune SP, child flow de logging, retry test, run-only users |
| Testare + întrebări | 60 min | Verificare audit `createdby`, scenarii de eșec + [testul zilei](../teste/ziua-17-test.md) |
| Recapitulare | 30 min | Sumar, tabel user vs app în notițe |

---

## 1. Teorie (90 min)

### 1.1 Microsoft Learn (≈40 min)

Citește din documentația Power Automate și Power Platform:

- *Create child flows* (secțiunea despre soluții și conexiuni);
- *Retry policies / Configure run after* (pagina de error handling);
- *Manage application users in the Power Platform admin center*;
- *Use single-tenant server-to-server authentication* (Dataverse developer docs);
- *Microsoft Dataverse connector — service principal authentication*;
- *Share a flow / Manage run-only users*.

### 1.2 Child flows

```
┌──────────────── Parent flow (automated) ────────────────┐
│  ... Scope_Catch                                        │
│        └─ Run a Child Flow: "RCM - Child - Log Error"   │──┐  inputs: FlowName, RunId,
│             ◄── outputs: LogId, Success ────────────────┼─┐│          ErrorMessage ...
└─────────────────────────────────────────────────────────┘ ││
                                                            ││
┌──────────────── Child flow (instant) ───────────────────┐ ││
│  Trigger: Manually trigger a flow (inputs tipizate)     │◄┘│
│  Add a new row (Dataverse, conexiune service principal) │  │
│  Respond to a PowerApp or flow (outputs) ───────────────┼──┘
└─────────────────────────────────────────────────────────┘
```

Reguli de reținut pentru examen:

| Regulă | Detaliu |
|---|---|
| Ambele în soluție | Acțiunea **Run a Child Flow** (grupul *Flows*, built-in) listează doar flow-uri **din soluții**. |
| Trigger child | **Manually trigger a flow** (în noul designer poate apărea cu altă etichetă; verifică în documentație). Și trigger-ele *Power Apps (V2)* sau *HTTP request* pot fi apelate, dar pentru child flows se folosește trigger-ul manual. |
| Răspuns | **Respond to a PowerApp or flow** întoarce outputs (Text, Number, Boolean, Email, Date, File) către părinte. Fără el, părintele nu primește valori de output. |
| Conexiuni | Child flow-ul trebuie să folosească conexiuni **încorporate** („Use this connection”), **nu** *Provided by run-only user*. Altfel apelul eșuează. |
| Timeout | Părintele așteaptă răspunsul child-ului; răspunsul trebuie trimis în limitele de timp ale acțiunii (pentru procese lungi: răspunde devreme, apoi continuă în child). |
| Fără recursivitate inutilă | Un child poate chema alt child; nu crea cicluri. |
| Licențiere | Fiecare child flow este un flow separat; licența se evaluează în contextul fiecăruia (verifică regulile actuale). |

**Când child flow vs. alternative:**

| Nevoie | Alegere |
|---|---|
| Logică reutilizată de mai multe flow-uri (logging, notificări, calcule) | Child flow |
| Logică de business sincronă, tranzacțională, pe server | Custom API / plugin (Zilele 6, 9) |
| Logică apelată și din cod extern, din Power Apps, din agenți | Custom API sau Azure Function (Ziua 18) |
| Un flow prea mare (limita de acțiuni / lizibilitate) | Child flows pe bucăți |

### 1.3 Retry policies

Se configurează per acțiune (*Settings → Networking → Retry policy* în noul designer). Se aplică pentru erori **tranzitorii**: **408, 429, 5xx** și erori de conectivitate. **Nu** se aplică pentru 400, 401, 403, 404.

| Tip | Comportament | JSON (code view) |
|---|---|---|
| **Default** | Exponential, **4 reîncercări**, intervale crescătoare (în ordinea secundelor–zecilor de secunde) | (fără `retryPolicy`) |
| **Exponential interval** | Tu setezi `count`, `interval`, opțional `minimumInterval`, `maximumInterval` | `{"type":"exponential","count":6,"interval":"PT10S","minimumInterval":"PT5S","maximumInterval":"PT1H"}` |
| **Fixed interval** | `count` reîncercări la interval fix | `{"type":"fixed","count":3,"interval":"PT30S"}` |
| **None** | Nicio reîncercare | `{"type":"none"}` |

- Intervalele sunt în format **ISO 8601** (`PT30S`, `PT5M`, `P1D`). `count` maxim: 90 (verifică).
- Dacă serverul trimite **`Retry-After`** (de ex. 429 de la Dataverse service protection limits), conectorul îl respectă.
- **Retry + idempotency:** o acțiune `POST` reîncercată poate crea duplicate dacă primul apel a reușit, dar răspunsul s-a pierdut. Pentru create folosește **Upsert cu alternate key** (Ziua 20) sau verificări prealabile.
- Retry ≠ error handling: după epuizarea reîncercărilor acțiunea e *Failed* → intră în joc Scope_Catch din Ziua 16.

### 1.4 Identități: user vs application

```
 USER IDENTITY (delegated)                      APPLICATION IDENTITY (app-only)
 ─────────────────────────                      ───────────────────────────────
 Om cu cont Entra + licență                      App registration / managed identity
 OAuth: auth code / device code                  OAuth: client credentials (secret / cert / FIC)
 Supus MFA, Conditional Access, parole           Fără MFA interactiv; protejezi secretul/certificatul
 Rolurile utilizatorului                         Rolurile APPLICATION USER-ului în environment
 Audit: createdby = Ion Popescu                  Audit: createdby = "# rcm-dataverse-integration"
 Conexiunea moare când omul pleacă               Independent de angajați
 Consumă licența utilizatorului                  Application user nu consumă licență; flow-urile
                                                 deținute de SP cer de regulă licență Process
```

**Application user** = rând în tabela `systemuser` cu `applicationid` = Client ID-ul app registration-ului (sau al managed identity). Nu are licență, nu se poate loga în UI, primește **security roles** ca orice utilizator și aparține unui **business unit**.

> Tehnic, îi poți atribui rolul *System Administrator*, dar **principiul least privilege** cere un rol dedicat (de ex. `RCM Administrator` sau un rol nou `RCM Integration`). La examen, „acordă System Administrator aplicației” este de obicei distractorul.

Pentru Dataverse, app registration-ul **nu are nevoie de API permissions** (Dynamics CRM *user_impersonation* este delegată); accesul vine din application user + roluri. Ai nevoie de API permissions doar pentru flow-uri delegate.

### 1.5 Conexiunea Dataverse cu service principal

În Power Automate, când adaugi o conexiune Dataverse poți alege **„Connect with Service Principal”** (sau similar) și completezi **Client ID**, **Client Secret**, **Tenant**. Toate acțiunile care folosesc acea conexiune rulează ca application user.

- Conexiunea se leagă de flow prin **connection reference** (în soluție) → la import în `RCM-TEST` poți lega alt SP.
- Trigger-ul Dataverse cu conexiune SP: funcționează; scope-ul *User* se referă atunci la rândurile deținute de application user.
- Secretul expiră (max 24 de luni în Entra) → **planifică rotația**; alternativă: certificat sau, pentru cod în Azure, managed identity (Ziua 18).

### 1.6 Run only users, owners și ownership de service principal

- **Owners (co-owners)**: pot edita flow-ul. Adăugarea unui grup Entra/Teams ca co-owner protejează flow-ul când creatorul pleacă.
- **Run only users** (doar flow-uri **instant**/manual, de ex. buton sau Power Apps): pentru fiecare conexiune alegi:
  - **Provided by run-only user** → acțiunile rulează cu identitatea celui care apasă butonul (fiecare are nevoie de licență pentru conectorii premium; auditul arată utilizatorul real);
  - **Use this connection (xyz)** → acțiunile rulează cu conexiunea proprietarului/SP-ului (atenție: escaladare de privilegii — utilizatorul poate face prin flow ce nu poate direct).
- Flow-urile automated rulează mereu cu conexiunile setate în flow (nu există „invoker” pentru un eveniment) — excepție: opțiunea **Run as** a trigger-ului Dataverse (*Flow owner* / *Row owner* / *Modifying user*), care schimbă identitatea pentru acțiunile Dataverse ulterioare.
- **Flow deținut de service principal**: un application user poate fi setat proprietar al unui flow din soluție (UI *Edit details → Owner*, sau Web API pe tabela `workflow`, `ownerid`). Avantaj: flow-ul nu mai depinde de un angajat. Licențiere: de regulă necesită **Power Automate Process** (per flow) — verifică documentația curentă de licențiere.

### 1.7 Comparație rapidă pentru examen

| Criteriu | User | Service principal (app user) |
|---|---|---|
| Autentificare | Interactivă, MFA | Client credentials (secret/cert/FIC) |
| Permisiuni Dataverse | Rolurile utilizatorului | Rolurile application user-ului |
| Audit | Numele omului | Numele aplicației |
| Licență | Licența utilizatorului | App user fără licență; flow → Process (de regulă) |
| API limits | Per user licențiat | Pool la nivel de tenant pentru utilizatori non-licențiați |
| Plecarea angajatului | Conexiunile se rup | Neafectat |
| Riscuri | Phishing, MFA fatigue | Scurgere de secret → rotație, certificat, MI |

---

## 2. Setări și instalări

### 2.1 App registration în Microsoft Entra ID (portal)

1. `entra.microsoft.com` → *Identity → Applications → App registrations → New registration*.
2. Name: **`rcm-dataverse-integration`**; *Supported account types*: **Single tenant**; fără Redirect URI. *Register*.
3. Notează din *Overview*: **Application (client) ID** și **Directory (tenant) ID**.
4. *Certificates & secrets → Client secrets → New client secret*: descriere `rcm-flows`, expirare **6 luni**. Copiază **Value** imediat (nu mai e afișat).
5. **Nu** adăuga API permissions pentru Dataverse (vezi 1.4).

**De ce single tenant:** aplicația accesează doar environment-ele tale; multi-tenant mărește suprafața de atac.

**Verificare:** *Enterprise applications* → caută `rcm-dataverse-integration` → există service principal-ul (obiectul creat automat în tenantul tău).

> **Alternativ cu Azure CLI** (îl instalezi oricum în Ziua 18):
>
> ```powershell
> az login --tenant <tenant-id>
> $appId = az ad app create --display-name rcm-dataverse-integration --sign-in-audience AzureADMyOrg --query appId -o tsv
> az ad sp create --id $appId
> az ad app credential reset --id $appId --display-name rcm-flows --years 1 --query password -o tsv
> ```
>
> Ultima comandă afișează secretul — nu-l lipi în fișiere din repo.

### 2.2 Application user în Power Platform admin center

1. `admin.powerplatform.microsoft.com` → *Manage → Environments* → `RCM-DEV` → *Settings → Users + permissions → Application users*.
2. **+ New app user → + Add an app** → selectează `rcm-dataverse-integration`.
3. *Business unit*: root BU.
4. *Security roles*: **`RCM Administrator`** (sau creează `RCM Integration` cu Create/Read/Write pe `rcm_candidate`, `rcm_application`, `rcm_approvalrequest`, `rcm_flowerrorlog`, nivel Organization). *Create*.

**De ce rol dedicat:** least privilege; auditul și eventualele incidente se limitează la tabelele RCM.

**Verificare:** lista *Application users* arată aplicația cu *State = Active*. În Advanced Find / view pe *Users* (filtru „Application Users”) apare `# rcm-dataverse-integration`.

> **Alternativ cu PAC CLI:** există `pac admin create-service-principal --environment <url>` care creează app registration + application user într-un pas (atribuie implicit un rol larg — verifică parametrii cu `pac admin create-service-principal --help` și schimbă rolul ulterior). Pentru examen, reține pașii din portal.

### 2.3 Secretul în aplicația console (User Secrets)

În `src/clients/RecruitmentCrm.SdkConsole`:

```powershell
cd C:\roweb\DynamicGit\Learn\src\clients\RecruitmentCrm.SdkConsole
dotnet user-secrets init
dotnet user-secrets set "Dataverse:Url" "https://<org>.crm4.dynamics.com"
dotnet user-secrets set "Dataverse:ClientId" "<client-id>"
dotnet user-secrets set "Dataverse:ClientSecret" "<secret>"
```

User secrets se stochează în `%APPDATA%\Microsoft\UserSecrets\<id>\secrets.json`, **în afara repo-ului**.

### 2.4 Conexiunea Power Automate cu service principal

1. `make.powerautomate.com` → `RCM-DEV` → *Data → Connections → + New connection* → **Microsoft Dataverse**.
2. Alege opțiunea de autentificare **Service principal** (eticheta poate fi „Connect with Service Principal”).
3. Completează *Client ID*, *Client Secret*, *Tenant*. *Create*.
4. Redenumește conexiunea (meniul „…”) în `RCM Dataverse SP`.

**Verificare:** conexiunea are status *Connected*.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Testează service principal-ul din cod (20 min)

Adaugă în `src/clients/RecruitmentCrm.SdkConsole` o clasă de test (pachete deja prezente din Ziua 8: `Microsoft.PowerPlatform.Dataverse.Client`; adaugă `Microsoft.Extensions.Configuration.UserSecrets` dacă lipsește).

```powershell
dotnet add package Microsoft.Extensions.Configuration.UserSecrets
```

`ServicePrincipalCheck.cs`:

```csharp
using Microsoft.Crm.Sdk.Messages;
using Microsoft.Extensions.Configuration;
using Microsoft.PowerPlatform.Dataverse.Client;
using Microsoft.Xrm.Sdk;
using Microsoft.Xrm.Sdk.Query;

namespace RecruitmentCrm.SdkConsole;

public static class ServicePrincipalCheck
{
    public static void Run()
    {
        var config = new ConfigurationBuilder()
            .AddUserSecrets(typeof(ServicePrincipalCheck).Assembly)
            .AddEnvironmentVariables()
            .Build();

        var connectionString =
            $"AuthType=ClientSecret;" +
            $"Url={config["Dataverse:Url"]};" +
            $"ClientId={config["Dataverse:ClientId"]};" +
            $"ClientSecret={config["Dataverse:ClientSecret"]}";

        using var client = new ServiceClient(connectionString);
        if (!client.IsReady)
        {
            throw new InvalidOperationException($"Conectare eșuată: {client.LastError}");
        }

        var who = (WhoAmIResponse)client.Execute(new WhoAmIRequest());
        var user = client.Retrieve("systemuser", who.UserId,
            new ColumnSet("fullname", "applicationid", "isdisabled"));

        Console.WriteLine($"UserId:        {who.UserId}");
        Console.WriteLine($"Nume:          {user.GetAttributeValue<string>("fullname")}");
        Console.WriteLine($"ApplicationId: {user.GetAttributeValue<Guid?>("applicationid")}");

        // Creează un rând de log pentru a vedea createdby în audit
        var log = new Entity("rcm_flowerrorlog")
        {
            ["rcm_name"] = $"SP test {DateTime.UtcNow:O}",
            ["rcm_errormessage"] = "Test conexiune service principal (Ziua 17)",
            ["rcm_source"] = new OptionSetValue(105000003)
        };
        var id = client.Create(log);
        Console.WriteLine($"Log creat: {id}");
    }
}
```

În `Program.cs` apelează `ServicePrincipalCheck.Run();` (de ex. pe un argument `--sp-check`) și rulează:

```powershell
dotnet run -- --sp-check
```

**Rezultat așteptat:** `Nume: # rcm-dataverse-integration`, iar în app-ul model-driven, rândul de log are *Created By* = aplicația.

Erori tipice: `AADSTS7000215` (secret greșit — ai copiat *Secret ID* în loc de *Value*), „The user is not a member of the organization” (lipsește application user-ul în environment), `0x80040220 Principal user is missing prvCreate...` (rolul nu are drept Create pe tabelă).

### Pasul 2 — Child flow „RCM - Child - Log Error” (35 min)

1. *Solutions → RecruitmentCRM → New → Automation → Cloud flow → Instant*.
2. Nume **`RCM - Child - Log Error`**, trigger **Manually trigger a flow**.
3. Adaugă inputs pe trigger:

| Tip | Nume | Obligatoriu |
|---|---|---|
| Text | `FlowName` | Da |
| Text | `RunId` | Da |
| Text | `RunUrl` | Nu |
| Text | `ErrorMessage` | Da |
| Text | `FailedAction` | Nu |
| Text | `RecordId` | Nu |
| Number | `Source` | Nu (implicit 105000000) |

4. Adaugă *Scope* `Scope_Try` cu acțiunea **Add a new row** (Dataverse) pe `Flow error logs`:
   - Conexiune: la prima acțiune Dataverse, alege conexiunea **`RCM Dataverse SP`**. În soluție se creează un connection reference nou; redenumește-l *RCM Dataverse SP* (display name).
   - *Name*: `concat(triggerBody()?['text'], ' / ', formatDateTime(utcNow(), 'yyyy-MM-dd HH:mm:ss'))`

> Atenție: în definiția trigger-ului manual, inputs au chei interne (`text`, `text_1`, `number` …), nu numele afișat. În designer selectează-le din *Dynamic content*; în expresii verifică cheia în *Peek code*. În exemplele de mai jos presupunem ordinea din tabel: `text` = FlowName, `text_1` = RunId, `text_2` = RunUrl, `text_3` = ErrorMessage, `text_4` = FailedAction, `text_5` = RecordId, `number` = Source.

   - *Flow name*: `triggerBody()?['text']`
   - *Run ID*: `triggerBody()?['text_1']`
   - *Run URL*: `triggerBody()?['text_2']`
   - *Error message*: `triggerBody()?['text_3']`
   - *Failed action*: `triggerBody()?['text_4']`
   - *Record ID*: `triggerBody()?['text_5']`
   - *Source*: `coalesce(triggerBody()?['number'], 105000000)`

5. După `Scope_Try`, două acțiuni **Respond to a PowerApp or flow**:
   - `Respond_success` (run after `Scope_Try` *is successful*): outputs `Success` (Yes/No) = `true`, `LogId` (Text) = `outputs('Add_a_new_row')?['body/rcm_flowerrorlogid']`.
   - `Respond_failure` (run after `Scope_Try` *has failed / has timed out*): `Success` = `false`, `LogId` = `''`.

   Ambele răspunsuri trebuie să aibă **aceleași** outputs (nume și tip) — altfel designerul semnalează eroare.

6. *Save*. Întoarce-te în pagina de detalii a flow-ului → *Run only users* → *Edit*: pentru conexiunea Dataverse alege **„Use this connection (RCM Dataverse SP)”** (nu *Provided by run-only user*). **De ce:** child flows nu pot folosi conexiuni furnizate de invocator.

### Pasul 3 — Apelează child flow-ul din flow-ul din Ziua 16 (20 min)

1. Deschide `RCM - Application Approval`.
2. În `Scope_Catch`, înlocuiește acțiunea *Add a new row* (log) cu **Run a Child Flow** (căutare: „child flow”, grupul *Flows*) → selectează `RCM - Child - Log Error`.
3. Mapează parametrii:
   - FlowName: `workflow()?['tags']?['flowDisplayName']`
   - RunId: `workflow()?['run']?['name']`
   - RunUrl: `variables('varRunUrl')`
   - ErrorMessage: `outputs('Compose_error')`
   - FailedAction: `coalesce(first(body('Filter_failed_actions'))?['name'], '?')`
   - RecordId: `variables('varApplicationId')`
   - Source: `105000000`
4. Actualizează mesajul Teams să includă `body('Run_a_Child_Flow')?['logid']` (cheia output-ului este de regulă numele în lowercase — verifică în *Peek code*/dynamic content).
5. *Save*. Rulează din nou testul de eroare provocată din Ziua 16.

**Verificare:** rândul de log are *Created By* = `# rcm-dataverse-integration`, deși flow-ul părinte rulează cu conexiunea ta → dovadă că child flow-ul folosește identitatea aplicației.

### Pasul 4 — Retry policies în practică (25 min)

Creează în soluție un flow instant de test **`RCM - Retry Lab`** (Manually trigger a flow).

1. Acțiune **HTTP** (conector premium built-in), redenumită `HTTP_503`:
   - Method: `GET`
   - URI: un endpoint de test care întoarce 503 (de exemplu `https://httpbin.org/status/503`, un serviciu public de test; sau Azure Function-ul din Ziua 18 cu un parametru de eroare).
2. *Settings → Retry policy*: **Fixed interval**, *Count* = `3`, *Interval* = `PT10S`.
3. Copie a acțiunii, `HTTP_404`, URI `.../status/404`, retry Fixed 3 × `PT10S`.
4. Copie, `HTTP_503_none`, retry **None**.
5. Toate trei în paralel (*Add a parallel branch*). Rulează.

Observă în istoric:

| Acțiune | Ce vezi | De ce |
|---|---|---|
| `HTTP_503` | ~30 s durată, *Retries: 3* în detalii | 5xx e tranzitorie → reîncercări |
| `HTTP_404` | eșec imediat, fără retry | 4xx (≠408/429) nu e tranzitorie |
| `HTTP_503_none` | eșec imediat | policy None |

6. Deschide *Peek code* pe `HTTP_503` și identifică:

```json
"retryPolicy": {
  "type": "fixed",
  "count": 3,
  "interval": "PT10S"
}
```

7. Schimbă în **Exponential interval** (`count` 4, `interval` `PT5S`, `maximumInterval` `PT1M`) și compară intervalele dintre reîncercări.

> **Discuție:** pentru acțiunile Dataverse (care întorc 429 la service protection limits cu `Retry-After`) păstrează **Default**. Pentru `POST` către sisteme fără idempotency, ia în calcul **None** + tratare în Catch, ca să nu creezi duplicate.

### Pasul 5 — Run only users și identitatea invocatorului (25 min)

1. Creează flow-ul instant **`RCM - Candidate Quick Note`** în soluție, trigger **Manually trigger a flow** cu input Text `CandidateEmail` și Text `Note`.
2. Acțiuni: *List rows* pe Candidates cu *Filter rows* `rcm_email eq '@{triggerBody()?['text']}'` și *Row count* 1; apoi *Update a row* pe primul rezultat (`first(outputs('List_rows')?['body/value'])?['rcm_candidateid']`), setând un câmp text de note (sau doar `rcm_phone` pentru test).
3. Conexiunea Dataverse: **conexiunea ta personală** (nu SP).
4. *Run only users → Edit* → adaugă un utilizator de test (din Ziua 4, cu rolul `RCM Recruiter`).
5. Scenariul A: conexiune Dataverse = **Provided by run-only user**. Utilizatorul de test rulează flow-ul (din *Shared with me* sau mobil) → *Modified By* = utilizatorul de test; dacă rolul lui nu permite Write pe acel candidat, flow-ul eșuează cu eroare de privilegii.
6. Scenariul B: schimbă în **Use this connection (contul tău)** → rulează din nou → *Modified By* = tu; flow-ul reușește chiar dacă recruiterul nu are drept direct → **escaladare de privilegii**.
7. Notează concluzia în `exam-prep/greseli/` sau în notițe.

### Pasul 6 — (Opțional) ownership de service principal (10 min)

1. În soluție, *Details* pe `RCM - Child - Log Error` → *Edit* → *Owner*: încearcă să selectezi application user-ul `# rcm-dataverse-integration` (opțiunea poate să nu fie disponibilă în toate versiunile UI; alternativ, Web API: `PATCH /api/data/v9.2/workflows(<id>)` cu `{"ownerid@odata.bind":"/systemusers(<app-user-id>)"}`).
2. Discută: ce se întâmplă cu conexiunile? (Conexiunile rămân ale creatorului dacă nu sunt de tip SP; pentru flow-uri complet independente de oameni folosește conexiuni SP + owner SP + grup de co-owners.)

### Pasul 7 — Export și commit (15 min)

```powershell
cd C:\roweb\DynamicGit\Learn
pac solution export --name RecruitmentCRM --path .\out\RecruitmentCRM.zip --overwrite
pac solution unpack --zipfile .\out\RecruitmentCRM.zip --folder .\src\solutions\RecruitmentCRM --packagetype Unmanaged --allowDelete true
git add src/solutions/RecruitmentCRM src/clients/RecruitmentCrm.SdkConsole
git commit -m "Day 17: child flow for error logging, service principal connection, retry lab"
```

Verifică în `Customizations.xml` (sau în folderul unpacked) că există connection reference-ul nou: caută `connectionreferencelogicalname` cu prefixul `rcm_`. **Secretul nu apare** în soluție — conexiunea nu este componentă de soluție, doar referința.

---

## 4. Testare și verificare

- [ ] `WhoAmI` din console întoarce application user-ul `# rcm-dataverse-integration`.
- [ ] Child flow-ul `RCM - Child - Log Error` este în soluție și folosește conexiunea `RCM Dataverse SP` prin connection reference.
- [ ] *Run only users* pe child flow: Dataverse = „Use this connection”.
- [ ] Flow-ul părinte apelează child-ul și primește `LogId` / `Success`.
- [ ] Rândul de log creat de child are *Created By* = aplicația.
- [ ] Retry lab: 503 se reîncearcă de 3 ori, 404 nu, None nu.
- [ ] Ai demonstrat diferența *Provided by run-only user* vs *Use this connection* (Modified By diferit).
- [ ] Secretul nu există în niciun fișier din repo (`git grep -i "clientsecret"` nu găsește valori).
- [ ] Soluția exportată și commit-uită.

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Child flow-ul nu apare în *Run a Child Flow* | Child-ul nu e în soluție sau nu are trigger manual | Creează/mută în `RecruitmentCRM`, trigger *Manually trigger a flow* |
| „The child flow uses connections provided by run-only users” / apel eșuat | Run only users = Provided by run-only user | Setează „Use this connection” |
| Părintele nu primește outputs | Lipsește *Respond to a PowerApp or flow* sau ramura de răspuns nu a rulat | Răspuns pe toate ramurile (succes și eșec) |
| `AADSTS7000215: Invalid client secret` | Ai copiat Secret ID / secret expirat | Generează secret nou, copiază *Value* |
| „User is not a member of the organization” | Lipsește application user în environment | PPAC → Application users |
| Erori de privilegii (`prvCreate…`) cu SP | Rol insuficient | Ajustează rolul application user-ului |
| Retry nu se aplică | Eroare 4xx (non-tranzitorie) | Tratează în Catch, corectează inputul |
| Duplicate după retry pe POST | Request reușit, răspuns pierdut | Upsert cu alternate key / None |
| Flow suspendat când pleacă angajatul | Conexiuni personale | Conexiuni SP + co-owners grup + owner SP |

---

## 6. Extensii opționale

1. **Certificat în loc de secret**: generează un certificat self-signed (`New-SelfSignedCertificate`), încarcă cheia publică în app registration și folosește `AuthType=Certificate;Thumbprint=...` în console.
2. **Federated identity credentials** (workload identity federation) pentru GitHub Actions — pregătire pentru Ziua 22.
3. **Child flow cu răspuns devreme**: child-ul răspunde imediat cu `Accepted`, apoi continuă o procesare lungă.
4. **Rol `RCM Integration` minimal** și test negativ: scoate dreptul Create pe `rcm_flowerrorlog` și observă cum child-ul întoarce `Success = false`.
5. **Monitorizare**: în PPAC → *Analytics / Monitor* (sau Power Automate *Process insights*), urmărește rata de eșec a flow-urilor.

---

## 7. Sumar — ce trebuie reținut

- **Run a Child Flow** apelează doar flow-uri **din soluții**; child-ul folosește trigger-ul **Manually trigger a flow** și întoarce date cu **Respond to a PowerApp or flow**.
- Child flows trebuie să folosească conexiuni **încorporate** („Use this connection”), nu *Provided by run-only user*.
- Toate ramurile child-ului (succes și eșec) trebuie să răspundă, cu **aceleași** outputs.
- **Retry policy**: Default = exponential, **4 reîncercări**; opțiuni Exponential, Fixed, None; intervale ISO 8601 (`PT10S`).
- Retry se aplică doar erorilor **tranzitorii** (408, 429, 5xx, conectivitate); 400/401/403/404 eșuează imediat.
- Retry pe `POST` poate crea duplicate → idempotency (Upsert cu alternate key).
- **Service principal** = app registration (client ID + secret/certificat) + **application user** în environment (PPAC → Application users) + **security role** (least privilege).
- Pentru Dataverse app-only nu ai nevoie de API permissions în Entra; accesul vine din application user + roluri.
- Conexiunea Dataverse poate folosi **service principal** (Client ID, Secret, Tenant); se leagă prin **connection reference**, configurabil per environment.
- Application user: fără licență, fără login interactiv, apare în audit ca aplicație; aparține unui business unit.
- **Run only users** (doar flow-uri instant): *Provided by run-only user* = identitatea invocatorului; *Use this connection* = identitatea proprietarului (risc de escaladare).
- Trigger-ul Dataverse are **Run as**: Flow owner / Row owner / Modifying user.
- Flow-urile deținute de **service principal** nu depind de angajați; licențiere de regulă **Process** (verifică).
- Secretele expiră (max 24 luni) → rotație; preferă certificat sau managed identity unde se poate.
