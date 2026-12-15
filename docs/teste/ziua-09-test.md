# Test Ziua 09 — Custom API

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-09-custom-api.md](../plan-zilnic/ziua-09-custom-api.md)

**Instrucțiuni:** răspunde fără documentație. Întrebările din seria „Soluția îndeplinește obiectivul?” se evaluează independent. La final, compară cu explicațiile și notează conceptele greșite.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Trebuie să expui operația „aprobă aplicația”. Trebuie să poată fi apelată dintr-un cloud flow, din JavaScript-ul unui formular și dintr-un sistem extern. Logica e în C#. Echipa vrea să împiedice ca alte soluții să înregistreze pluginuri sincrone pe această operație. Ce ar trebui să creezi?

- A. Un plugin pe mesajul Update al tabelei `rcm_application`, filtrat pe `rcm_approvalstatus`.
- B. Un Custom Process Action cu un pas custom workflow activity.
- C. Un Custom API cu `AllowedCustomProcessingStepType = AsyncOnly` și un plugin setat ca Plugin Type.
- D. Un Custom API cu `IsPrivate = true`.

## Întrebarea 2
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. Pluginul care implementează un Custom API trebuie înregistrat cu un step în stage MainOperation. | ☐ | ☐ |
| S2. După creare, poți schimba `IsFunction` din No în Yes. | ☐ | ☐ |
| S3. Un Custom API cu `IsPrivate = true` nu poate fi apelat de niciun utilizator. | ☐ | ☐ |

## Întrebarea 3
*Tip: hotspot / completare*

Completează pluginul Custom API:

```csharp
var ctx = localContext.PluginExecutionContext;
Guid id = (Guid)ctx.[1]["ApplicationId"];
// ... logica ...
ctx.[2]["ApprovalStatus"] = [3];
```

- [1]: `InputParameters` | `SharedVariables` | `PreEntityImages`
- [2]: `InputParameters` | `OutputParameters` | `SharedVariables`
- [3]: `new OptionSetValue(1)` | `"Approved"` | `new EntityReference("rcm_application", id)`

(Response property-ul `ApprovalStatus` este declarat de tip String.)

## Întrebarea 4
*Tip: alegere unică*

Ai creat un Custom API cu `BindingType = Entity` și `BoundEntityLogicalName = rcm_application`. Cum obții în plugin înregistrarea pe care a fost apelat?

- A. `ctx.InputParameters["Target"]`, ca `EntityReference`.
- B. `ctx.PrimaryEntityId` este mereu `Guid.Empty`; trebuie trimis un parametru suplimentar.
- C. `ctx.PreEntityImages["Target"]`.
- D. `ctx.InputParameters["Id"]`, ca `Guid`.

## Întrebarea 5
*Tip: serie Da/Nu — scenariul 1 din 3*

Ai nevoie de o operație **read-only** care calculează un scor pentru un candidat. Trebuie apelată cu **HTTP GET** din Web API.

**Soluția propusă:** Custom API cu `IsFunction = Yes`, un request parameter `CandidateId` (Guid) și un response property `Score` (Integer).

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: serie Da/Nu — scenariul 2 din 3*

Același scenariu ca la întrebarea 5.

**Soluția propusă:** Custom Process Action cu argument de intrare `CandidateId` și argument de ieșire `Score`.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 7
*Tip: serie Da/Nu — scenariul 3 din 3*

Același scenariu ca la întrebarea 5.

**Soluția propusă:** Custom API cu `IsFunction = Yes`, request parameter `CandidateId`, **fără** niciun response property. Scorul este scris într-o coloană a candidatului.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 8
*Tip: ordonare*

Aranjează pașii pentru a livra un Custom API nou în RCM-TEST:

1. Creezi înregistrarea Custom API (unique name, binding, plugin type) în soluție.
2. Implementezi și compilezi clasa plugin; actualizezi/înregistrezi assembly-ul cu PRT.
3. Adaugi request parameters și response properties.
4. Te asiguri că plugin assembly-ul este în aceeași soluție (sau într-una importată înainte).
5. Exporți soluția și o imporți în RCM-TEST.

## Întrebarea 9
*Tip: alegere multiplă — Alege DOUĂ.*

Care sunt modalități corecte de a invoca un Custom API global `rcm_ApproveApplication`? Fiecare răspuns corect reprezintă o soluție completă.

- A. `POST [org]/api/data/v9.2/rcm_ApproveApplication` cu body `{"ApplicationId":"<guid>"}`.
- B. `svc.Execute(new OrganizationRequest("rcm_ApproveApplication") { ["ApplicationId"] = id })`.
- C. `PATCH [org]/api/data/v9.2/rcm_applications(<id>)` cu `{"rcm_ApproveApplication": true}`.
- D. Acțiunea Power Automate *Perform a bound action* pe tabela `rcm_application`.

## Întrebarea 10
*Tip: alegere unică*

În Power Automate, acțiunea *Perform an unbound action* nu afișează `rcm_ValidateCandidate`, deși API-ul funcționează din Postman. Care e cauza cea mai probabilă, dintre următoarele?

- A. API-ul are `IsPrivate = Yes`.
- B. Pluginul nu are step înregistrat.
- C. API-ul folosește parametri Guid.
- D. Power Automate suportă doar Custom Process Actions.

## Întrebarea 11
*Tip: alegere unică*

Un apel la Custom API actualizează o aplicație, apoi creează o înregistrare `rcm_approvalrequest`. Crearea eșuează cu o excepție. Ce se întâmplă cu update-ul aplicației?

- A. Rămâne salvat, pentru că MainOperation nu e tranzacțional.
- B. Se anulează (rollback), pentru că pluginul din MainOperation rulează în tranzacția mesajului.
- C. Rămâne salvat doar dacă API-ul e de tip function.
- D. Se reia automat de Async Service.

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ.*

Ce câmpuri ale unui Custom API **nu** pot fi modificate după creare? Fiecare răspuns corect reprezintă o parte din soluție.

- A. `BindingType`
- B. `DisplayName`
- C. `AllowedCustomProcessingStepType`
- D. `PluginTypeId`
- E. `Description`

## Întrebarea 13
*Tip: alegere unică*

Vrei ca doar utilizatorii cu rolul `RCM Sales Manager` să poată apela `rcm_ApproveApplication`, chiar dacă alți utilizatori au drept de Write pe `rcm_application`. Ce configurezi?

- A. `IsPrivate = Yes`.
- B. `ExecutePrivilegeName` cu un privilegiu pe care îl are doar rolul `RCM Sales Manager`.
- C. `AllowedCustomProcessingStepType = None`.
- D. Verifici în plugin dacă `ctx.Depth == 1`.

## Întrebarea 14
*Tip: alegere unică*

Ce tip de request parameter declari pentru un parametru care primește o valoare de choice (opțiune) și cu ce tip .NET îl citești în plugin?

- A. Integer → `int`
- B. Picklist → `OptionSetValue`
- C. String → `string`
- D. EntityReference → `EntityReference`

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: C.**

Custom API este mesajul reutilizabil, apelabil din flow, JS și sisteme externe. `AsyncOnly` blochează step-urile sincrone ale altora. Doar step-urile async sunt permise.

- A: un plugin pe Update nu expune o operație distinctă.
- B: Custom Process Action nu oferă control asupra step-urilor altora și e abordarea clasică.
- D: `IsPrivate` doar ascunde API-ul din metadate și nu controlează pluginurile.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: S1 Nu, S2 Nu, S3 Nu.**

- S1: implementarea se leagă prin `PluginTypeId`, fără step.
- S2: `IsFunction` este imutabil.
- S3: un API privat e doar ascuns din metadate. Poate fi apelat de cine îi știe numele și are drepturi.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: [1] `InputParameters`, [2] `OutputParameters`, [3] `"Approved"`.**

Parametrii de intrare vin în `InputParameters`, cei de ieșire se scriu în `OutputParameters`, cu tipul declarat (String → `string`).
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: A.**

La un API bound pe entitate, platforma pune în `InputParameters["Target"]` un `EntityReference`.

- B: nu e nevoie de parametru suplimentar.
- C: Custom API nu are images configurate.
- D: nu există parametrul `"Id"`.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: A (Da).**

O function se apelează cu GET, nu are efecte secundare și are cel puțin un response property.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: B (Nu).**

Custom Process Actions sunt mereu acțiuni (POST). Nu pot fi function.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B (Nu).**

O function trebuie să întoarcă cel puțin un response property. Scrierea într-o coloană e un efect secundar, deci încalcă natura read-only.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: 2 → 1 → 3 → 4 → 5.**

Plugin type-ul trebuie să existe înainte să-l selectezi pe Custom API. Apoi adaugi parametrii și proprietățile, verifici că assembly-ul e în soluție și exporți. (Poți crea API-ul și fără Plugin Type, apoi îl setezi. Ordinea de mai sus e cea mai directă.)
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: A, B.**

- C: un Custom API nu e o coloană.
- D: pentru un API global se folosește *Perform an unbound action*, nu *bound*.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: A.**

API-urile private nu apar în metadate, deci nici în Power Automate.

- B: Custom API nu are nevoie de step.
- C: Guid este un tip suportat.
- D: Power Automate suportă Custom APIs.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.**

Pluginul din MainOperation rulează în tranzacție. Excepția anulează toate scrierile din mesaj.

- A: MainOperation este tranzacțional.
- C: tipul (action sau function) nu schimbă semantica tranzacției.
- D: nu există reîncercare automată pentru operații sync.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A, C.**

`DisplayName`, `Description` și `PluginTypeId` se pot modifica. `BindingType` și `AllowedCustomProcessingStepType` sunt imutabile.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**

`ExecutePrivilegeName` cere ca apelantul să aibă un anumit privilegiu, acordat prin rol.

- A: ascunde API-ul, dar nu îl securizează.
- C: privește pluginurile altora, nu apelanții.
- D: `Depth` nu are legătură cu rolul.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**

Tipul Picklist (9) ajunge în plugin ca `OptionSetValue`.

- A: Integer ar pierde semantica de choice.
- C: String ar pierde validarea și semantica.
- D: EntityReference este pentru lookup-uri.
</details>
