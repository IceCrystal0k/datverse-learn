# Test Ziua 06 — Event execution pipeline

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-06-event-pipeline.md](../plan-zilnic/ziua-06-event-pipeline.md)

**Instrucțiuni:** răspunde fără să te uiți în plan sau în documentație. Notează-ți răspunsurile, apoi verifică-le la final. Întrebările din seria „Soluția îndeplinește obiectivul?” se evaluează independent: fiecare propune altă soluție pentru același scenariu. Întrebările greșite merg în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Când se salvează o ofertă comercială (`rcm_commercialoffer`), coloana `rcm_approvalrequired` trebuie calculată pe baza `rcm_discountpercent`. Calculul trebuie făcut în aceeași tranzacție, cu cel mai mic număr posibil de operații pe baza de date.

Unde înregistrezi pluginul și cum setezi valoarea?

- A. PostOperation sync; apelezi `service.Update()` pe înregistrare cu noua valoare.
- B. PreOperation sync; setezi valoarea în entitatea `Target` din `InputParameters`.
- C. PostOperation async; setezi valoarea în `Target`.
- D. PreValidation sync; apelezi `service.Update()` pe înregistrare.

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ.*

Care dintre afirmațiile despre stage-ul **PreValidation (10)** sunt adevărate? Fiecare răspuns corect reprezintă o parte din soluție.

- A. Pentru operația inițială, rulează în afara tranzacției bazei de date.
- B. Poate fi înregistrat în mod asincron.
- C. Rulează înainte ca platforma să verifice privilegiile de securitate ale utilizatorului.
- D. `OutputParameters` conține `id`-ul înregistrării create.
- E. Modificările pe `Target` sunt ignorate.

## Întrebarea 3
*Tip: serie Da/Nu — scenariul 1 din 3*

Un plugin înregistrat pe Update la `rcm_candidate` actualizează coloana `rcm_score` a aceluiași candidat cu `service.Update()`. După deploy, utilizatorii primesc erori care indică o buclă infinită.

**Soluția propusă:** setezi `rcm_status` ca filtering attribute pe step, iar pluginul scrie doar `rcm_score`.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 4
*Tip: serie Da/Nu — scenariul 2 din 3*

Același scenariu ca la întrebarea 3.

**Soluția propusă:** muți step-ul în PreOperation și setezi `rcm_score` în `Target`, în loc să apelezi `service.Update()`.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 5
*Tip: serie Da/Nu — scenariul 3 din 3*

Același scenariu ca la întrebarea 3.

**Soluția propusă:** treci step-ul pe Asynchronous în PostOperation, păstrând `service.Update()` fără filtering attributes.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: ordonare*

Trebuie să livrezi un plugin nou în soluția `RecruitmentCRM`, ca să poată fi importat în RCM-TEST. Aranjează pașii în ordinea corectă:

1. Adaugi plug-in assembly-ul și plug-in step-urile în soluția `RecruitmentCRM`.
2. Compilezi proiectul `net462` semnat cu `.snk`.
3. Înregistrezi assembly-ul cu PRT (Sandbox, Database).
4. Înregistrezi step-ul (message, entitate, stage, filtering attributes).
5. Exporți soluția.

## Întrebarea 7
*Tip: alegere unică*

Un plugin are nevoie de biblioteca `Newtonsoft.Json` și de o bibliotecă internă `Contoso.Pricing.dll`. Echipa vrea o soluție suportată, fără să copieze codul sursă al bibliotecilor în proiect. Ce ar trebui să faci?

- A. Lipești DLL-urile într-unul singur cu ILMerge și înregistrezi rezultatul ca assembly clasic.
- B. Înregistrezi fiecare DLL separat ca assembly clasic.
- C. Construiești un plugin package (NuGet) cu dependent assemblies și îl înregistrezi.
- D. Copiezi DLL-urile în GAC-ul serverului Dataverse prin PRT.

## Întrebarea 8
*Tip: hotspot / completare*

Completează `.csproj`-ul unui plugin clasic:

```xml
<PropertyGroup>
  <TargetFramework>[1]</TargetFramework>
  <SignAssembly>[2]</SignAssembly>
  <AssemblyOriginatorKeyFile>RecruitmentCrm.Plugins.snk</AssemblyOriginatorKeyFile>
</PropertyGroup>
<ItemGroup>
  <PackageReference Include="[3]" Version="9.0.2.*" />
</ItemGroup>
```

- [1]: `net10.0` | `netstandard2.0` | `net462` | `net8.0`
- [2]: `true` | `false`
- [3]: `Microsoft.PowerPlatform.Dataverse.Client` | `Microsoft.CrmSdk.CoreAssemblies` | `Microsoft.Xrm.Tooling.Connector`

## Întrebarea 9
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. O excepție aruncată într-un step PostOperation **sincron** face rollback la crearea înregistrării. | ☐ | ☐ |
| S2. O excepție aruncată într-un step PostOperation **asincron** face rollback la crearea înregistrării. | ☐ | ☐ |
| S3. Un step poate fi înregistrat asincron în PreOperation, dacă bifezi „Delete AsyncOperation if StatusCode = Successful”. | ☐ | ☐ |

## Întrebarea 10
*Tip: alegere unică*

Un plugin aruncă `throw new Exception("Clientul nu are limită de credit")` dintr-un step sync. Utilizatorii raportează că văd un mesaj generic, nu textul acesta. Ce ar trebui să schimbi?

- A. Mută step-ul în PreValidation.
- B. Aruncă `InvalidPluginExecutionException` cu mesajul dorit.
- C. Scrie mesajul cu `ITracingService.Trace()`.
- D. Activează Plugin Trace Log pe *All*.

## Întrebarea 11
*Tip: alegere unică*

Ai două pluginuri înregistrate pe Update / `rcm_application` / PreOperation / sync. Pluginul B trebuie să ruleze întotdeauna după pluginul A. Ce configurezi?

- A. Execution Order: A = 1, B = 2.
- B. Execution Order: A = 2, B = 1.
- C. Înregistrezi B în PostOperation async.
- D. Setezi Run in User's Context la SYSTEM pentru B.

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ.*

Ai nevoie de `id`-ul unei înregistrări nou create ca să creezi o înregistrare copil în aceeași tranzacție. Ce combinație e corectă? Fiecare răspuns corect reprezintă o parte din soluție.

- A. Înregistrezi step-ul pe Create, în PostOperation, sincron.
- B. Înregistrezi step-ul pe Create, în PreValidation.
- C. Citești `context.OutputParameters["id"]`.
- D. Citești `context.InputParameters["id"]`.
- E. Înregistrezi step-ul asincron.

## Întrebarea 13
*Tip: alegere unică*

Ai actualizat codul pluginului și ai schimbat `AssemblyVersion` din `1.0.0.0` în `2.0.0.0`. După înregistrarea din PRT vezi două assembly-uri, iar step-urile rulează în continuare codul vechi. De ce?

- A. PRT nu suportă actualizări; trebuie să ștergi totul de fiecare dată.
- B. Versiunea major/minor diferită face ca Dataverse să trateze assembly-ul ca pe unul nou; step-urile rămân pe tipurile din vechiul assembly.
- C. Assembly-ul nou nu e semnat.
- D. Trebuie să rulezi *Publish All Customizations*.

## Întrebarea 14
*Tip: alegere unică*

Un administrator vrea să vadă de ce un plugin asincron a eșuat ieri noaptea. Unde găsește cel mai direct starea și mesajul de eroare al execuției?

- A. În dialogul *Business Process Error* din formular.
- B. În *System Jobs* (tabela `asyncoperation`).
- C. În *Audit history* al înregistrării.
- D. În Solution history.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**

În PreOperation, `Target` este entitatea care urmează să fie scrisă. Ce setezi pe ea se salvează în aceeași operație, fără un apel suplimentar, și totul rulează în tranzacție.

- A: funcționează, dar adaugă un `Update` în plus. Acesta declanșează din nou pipeline-ul (risc de recursivitate) și costă performanță.
- C: în PostOperation înregistrarea e deja scrisă, deci modificarea `Target` e ignorată. În plus, async rulează după commit.
- D: PreValidation nu e în tranzacție (pentru operația inițială). Un `Update` pe o înregistrare care încă nu există (la Create) eșuează.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A, C.**

PreValidation rulează înaintea tranzacției (pentru operația inițială) și înaintea verificărilor de securitate.

- B: async e permis doar în PostOperation.
- D: `OutputParameters` se populează după MainOperation, deci sunt disponibile în PostOperation.
- E: modificările pe `Target` în PreValidation sunt păstrate și merg mai departe în pipeline.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: A (Da).**

Pluginul scrie doar `rcm_score`. Update-ul lui conține doar această coloană, deci step-ul filtrat pe `rcm_status` nu se mai declanșează. Lanțul recursiv se rupe. Trebuie însă ca `rcm_status` să fie coloana care contează pentru business.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: A (Da).**

Nu mai există niciun `Update` suplimentar. Valoarea se salvează odată cu operația originală, deci Depth nu mai crește. Este soluția preferată.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B (Nu).**

Async nu oprește recursivitatea: fiecare `Update` declanșează din nou step-ul async, care face iar `Update`. Depth se propagă și în execuțiile asincrone, deci bucla tot va fi detectată și oprită. Între timp se creează multe System Jobs.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: 2 → 3 → 4 → 1 → 5.**

Compilezi (assembly semnat), înregistrezi assembly-ul, apoi step-urile. Doar după ce există le poți adăuga în soluție, apoi exporți. PRT nu le pune automat în soluția ta.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: C.**

Plugin packages au fost create exact pentru dependent assemblies.

- A: ILMerge nu e suportat oficial.
- B: assembly-urile clasice înregistrate separat nu se încarcă unul pe altul ca dependențe în sandbox.
- D: nu ai acces la GAC sau la file system în Dataverse online.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: [1] `net462`, [2] `true`, [3] `Microsoft.CrmSdk.CoreAssemblies`.**

- Sandbox-ul suportă doar .NET Framework 4.6.2.
- Assembly-ul clasic trebuie semnat.
- `Microsoft.PowerPlatform.Dataverse.Client` este pentru clienți externi (.NET modern), nu pentru pluginuri.
- `Microsoft.Xrm.Tooling.Connector` este biblioteca veche de conectare (`CrmServiceClient`), tot pentru clienți.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: S1 Da, S2 Nu, S3 Nu.**

- S1: PostOperation sync face parte din tranzacție, deci excepția anulează inclusiv scrierea.
- S2: async rulează după commit, în tranzacție proprie. Înregistrarea rămâne, iar jobul e marcat Failed.
- S3: async e permis doar în PostOperation. Opțiunea „Delete AsyncOperation” se referă doar la curățarea joburilor reușite.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**

Doar `InvalidPluginExecutionException` transmite mesajul către utilizator.

- A: stage-ul nu schimbă felul în care e afișată excepția.
- C și D: tracing-ul e pentru diagnostic. Utilizatorul nu vede Trace Log-ul.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: A.**

Execution Order mai mic înseamnă că step-ul rulează mai devreme în același stage.

- B: inversează ordinea.
- C: schimbă semantica (după commit, fără tranzacție). Nu e ce s-a cerut.
- D: impersonarea nu influențează ordinea.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A, C.**

`id`-ul există după MainOperation. Îl găsești în `OutputParameters["id"]`, în PostOperation. Sincron, ca să fie în aceeași tranzacție.

- B: în PreValidation `id`-ul nu există încă (dacă nu l-a trimis clientul).
- D: `InputParameters` conține `Target`, nu `id`-ul rezultat.
- E: async rulează în afara tranzacției.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**

Identitatea assembly-ului include versiunea major.minor. Ca să actualizezi în loc, păstrezi major.minor și schimbi build/revision. Altfel trebuie să muți step-urile pe noile tipuri.

- A: PRT suportă *Update Assembly*.
- C: un assembly nesemnat nici nu s-ar fi înregistrat.
- D: pluginurile nu au nevoie de Publish.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**

Execuțiile async sunt joburi în `asyncoperation`, vizibile în *System Jobs*, cu stare și mesaj de eroare.

- A: dialogul apare doar pentru erori sync.
- C: auditul arată modificări de date, nu erori de plugin.
- D: Solution history arată importuri și exporturi de soluții.
</details>
