# Test Ziua 10 — Plugin debugging, performanță și unit testing

> 15 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-10-debugging-performanta.md](../plan-zilnic/ziua-10-debugging-performanta.md)

**Instrucțiuni:** răspunde fără documentație. Este ultimul test din Săptămâna 2. Câteva întrebări recapitulează zilele 6–9. Întrebările din seria „Soluția îndeplinește obiectivul?” se evaluează independent.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. În producție, un plugin eșuează ocazional. Administratorul vrea date de diagnostic fără să încarce sistemul cu loguri pentru execuțiile reușite. Ce setare de Plug-in trace log recomanzi?

- A. Off
- B. Exception
- C. All
- D. Verbose

## Întrebarea 2
*Tip: ordonare*

Aranjează pașii pentru a depana cu breakpoints un plugin din Dataverse online:

1. În Visual Studio: *Attach to Process* → `PluginRegistration.exe`.
2. În PRT: *Install Profiler*.
3. Reproduci scenariul în aplicație.
4. În PRT: selectezi step-ul → *Start Profiling* (Persist to Entity).
5. În PRT: *Debug / Replay*, alegi profilul și DLL-ul local cu `.pdb`, apoi *Start Execution*.

## Întrebarea 3
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. Pe durata replay-ului din Plugin Profiler, apelurile `service.Create()` din plugin creează înregistrări reale în Dataverse. | ☐ | ☐ |
| S2. Un plugin în sandbox poate apela `https://api.contoso.com/verify`. | ☐ | ☐ |
| S3. Un plugin în sandbox poate apela `http://10.0.0.15:8080/verify`. | ☐ | ☐ |

## Întrebarea 4
*Tip: serie Da/Nu — scenariul 1 din 3*

Un plugin PostOperation sync pe Update la `rcm_candidate` recalculează `rcm_score` și apelează `service.Update()` pe același candidat. Step-ul nu are filtering attributes. Utilizatorii primesc erori de buclă infinită. Trebuie să elimini bucla, păstrând recalcularea la fiecare modificare relevantă (inclusiv cele venite din flow-uri).

**Soluția propusă:** adaugi la începutul pluginului `if (context.Depth > 1) return;`.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 5
*Tip: serie Da/Nu — scenariul 2 din 3*

Același scenariu ca la întrebarea 4.

**Soluția propusă:** muți pluginul în PreOperation și setezi `rcm_score` în `Target`. Adaugi filtering attributes cu coloanele de intrare ale calculului (fără `rcm_score`).

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: serie Da/Nu — scenariul 3 din 3*

Același scenariu ca la întrebarea 4.

**Soluția propusă:** treci step-ul pe Asynchronous.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 7
*Tip: alegere multiplă — Alege TREI.*

Code review: care practici trebuie corectate într-un plugin sincron? Fiecare răspuns corect reprezintă o parte din soluție.

- A. `service.Retrieve("rcm_candidate", id, new ColumnSet(true))`
- B. Un `ExecuteMultipleRequest` cu 300 de `UpdateRequest` trimis din plugin.
- C. `HttpClient` fără timeout explicit către un serviciu extern lent.
- D. Citirea valorii vechi dintr-un PreImage configurat cu două coloane.
- E. `tracing.Trace("Discount: {0}", discount)`.

## Întrebarea 8
*Tip: alegere unică*

Un plugin sincron se termină după aproximativ 120 de secunde cu eroarea *The plug-in execution failed because the operation has timed-out at the Sandbox Host*. Pluginul apelează un sistem extern de verificare care răspunde uneori în 3 minute. Ce soluție recomanzi?

- A. Crești timeout-ul pluginului din PRT la 5 minute.
- B. Muți apelul extern în afara pluginului sync: de exemplu, publici un mesaj (Service Bus/webhook) sau declanșezi async o Azure Function care face verificarea și actualizează Dataverse.
- C. Rulezi apelul extern pe un thread nou, ca pluginul să se termine imediat.
- D. Înregistrezi pluginul în PreValidation, unde nu se aplică timeout-ul.

## Întrebarea 9
*Tip: alegere unică*

În Plugin Trace Log vezi pentru aceeași cerere 8 intrări ale aceluiași plugin, cu același `correlationid` și `depth` de la 1 la 8. Ce indică?

- A. Opt utilizatori au modificat aceeași înregistrare.
- B. Un lanț recursiv: pluginul își declanșează propria execuție.
- C. Pluginul e înregistrat de opt ori.
- D. Trace log e setat pe *All*, care dublează intrările.

## Întrebarea 10
*Tip: hotspot / completare*

Completează testul unitar Moq pentru un plugin:

```csharp
var context = new Mock<IPluginExecutionContext>();
var input = new ParameterCollection { ["Target"] = target };
context.SetupGet(c => c.[1]).Returns(input);

var factory = new Mock<IOrganizationServiceFactory>();
factory.Setup(f => f.CreateOrganizationService(It.IsAny<[2]>())).Returns(service.Object);

var provider = new Mock<IServiceProvider>();
provider.Setup(p => p.GetService(typeof([3]))).Returns(context.Object);
```

- [1]: `InputParameters` | `OutputParameters` | `SharedVariables`
- [2]: `Guid` | `Guid?` | `string`
- [3]: `IExecutionContext` | `IPluginExecutionContext` | `IOrganizationService`

## Întrebarea 11
*Tip: alegere multiplă — Alege DOUĂ.*

Ce afirmații despre unit testing-ul pluginurilor sunt corecte? Fiecare răspuns corect reprezintă o soluție completă.

- A. FakeXrmEasy v2/v3 cere setarea explicită a unui tip de licență în cod. Uzul comercial necesită licență comercială.
- B. Proiectul de teste trebuie să țintească .NET 10, pentru că pluginurile rulează pe .NET 10 în sandbox.
- C. Poți testa un plugin fără Dataverse, cu mock-uri pentru `IServiceProvider`, `IPluginExecutionContext`, `IOrganizationServiceFactory` și `ITracingService`.
- D. Testele unitare înlocuiesc nevoia de Plugin Trace Log în producție.

## Întrebarea 12
*Tip: alegere unică*

*Recapitulare Ziua 7.* Pluginul tău trebuie să afle vechea valoare a `rcm_discountpercent` într-un step PostOperation pe Update, cu cel mai mic cost. Ce faci?

- A. `service.Retrieve(...)` pe ofertă în PostOperation.
- B. Configurezi un PreImage cu `rcm_discountpercent` pe step.
- C. Citești `context.OutputParameters["rcm_discountpercent"]`.
- D. Configurezi un PostImage cu `rcm_discountpercent`.

## Întrebarea 13
*Tip: alegere unică*

*Recapitulare Ziua 6/9.* După importul soluției în RCM-TEST, Custom API-ul `rcm_ApproveApplication` întoarce o eroare că implementarea (plugin type) nu există. Care e cauza cea mai probabilă?

- A. Custom API-ul nu are step înregistrat.
- B. Plugin assembly-ul care conține tipul nu a fost inclus în soluție (sau într-o soluție importată înainte).
- C. Custom API-ul trebuia marcat `IsPrivate`.
- D. Plugin trace log este *Off* în RCM-TEST.

## Întrebarea 14
*Tip: alegere unică*

Un plugin are nevoie de o bibliotecă terță (NuGet) pentru validarea IBAN-urilor. Sandbox-ul aruncă *Could not load file or assembly*. Care e soluția suportată?

- A. ILMerge pentru a combina assembly-urile.
- B. Înregistrarea ca plugin package (NuGet) cu dependent assemblies.
- C. Copierea DLL-ului în `C:\Windows\Temp` din plugin, apoi încărcarea lui cu `Assembly.LoadFrom`.
- D. Schimbarea isolation mode în *None*.

## Întrebarea 15
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. `performanceexecutionduration` din Plugin Trace Log îți arată cât a durat execuția pluginului. | ☐ | ☐ |
| S2. Plugin Profiler trebuie lăsat activ permanent în producție, pentru diagnostic rapid. | ☐ | ☐ |
| S3. Instanța unei clase plugin poate fi reutilizată de platformă pentru mai multe execuții concurente. | ☐ | ☐ |

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B (Exception).**

Logurile se scriu doar când pluginul aruncă excepție, deci au impact minim.

- A: nu oferă date.
- C: loghează tot, ceea ce e util în dezvoltare, dar prea mult pentru producție.
- D: nu există nivelul Verbose.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: 2 → 4 → 3 → 5 → 1.**

Instalezi profilerul, profilezi step-ul, reproduci (se creează profilul), apoi pornești replay-ul. În practică atașezi VS la `PluginRegistration.exe` înainte de *Start Execution*. Ordinea așteptată la examen păstrează pașii 5 și 1 împreună, la final: alegi profilul și DLL-ul, atașezi VS, pornești execuția.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: S1 Nu, S2 Da, S3 Nu.**

- S1: replay-ul folosește răspunsurile capturate și nu scrie în Dataverse.
- S2: HTTPS către un host cu nume DNS este permis.
- S3: adresele IP și porturile nestandard nu sunt permise.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B (Nu).**

Bucla se oprește, dar se blochează și recalcularea pentru update-urile venite din flow-uri sau din alte pluginuri (Depth > 1). Nu respectă cerința.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: A (Da).**

Nu mai există un `Update` suplimentar. Filtering attributes declanșează pluginul doar la modificarea coloanelor relevante, inclusiv din flow-uri.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: B (Nu).**

Async nu oprește recursivitatea: fiecare `Update` declanșează un nou job. Bucla continuă până la detecția de Depth.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: A, B, C.**

- A: `ColumnSet(true)` e un anti-pattern.
- B: nu folosi `ExecuteMultiple` în pluginuri.
- C: fără timeout, riști să consumi tot timeout-ul sandbox-ului.
- D și E: sunt bune practici.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.**

Timeout-ul de 2 minute e fix. Procesările lungi se mută în afara sandbox-ului, asincron.

- A: nu există setare de timeout per step în online.
- C: thread-urile care trăiesc după `Execute` nu sunt suportate, iar contextul devine invalid.
- D: timeout-ul se aplică în toate stage-urile.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: B.**

Același `correlationid` și Depth crescător până la 8 indică recursivitate.

- A: utilizatori diferiți ar avea cereri și corelații diferite.
- C: step-uri duplicate ar avea același Depth.
- D: setarea *All* nu dublează intrările.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: [1] `InputParameters`, [2] `Guid?`, [3] `IPluginExecutionContext`.**

- `Target` este în `InputParameters`.
- `CreateOrganizationService` primește `Guid?` (`null` = SYSTEM).
- Pluginul cere serviciul `IPluginExecutionContext`.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: A, C.**

- B: pluginurile rulează pe .NET Framework 4.6.2, deci testele țintesc net462 (sau multi-target).
- D: testele unitare nu înlocuiesc diagnosticul în producție.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**

PreImage conține valoarea veche, fără apel suplimentar.

- A: în PostOperation, `Retrieve` întoarce deja valoarea nouă și costă un apel.
- C: Update nu pune coloane în `OutputParameters`.
- D: PostImage conține valoarea nouă.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**

Custom API-ul referă un plugin type, iar acesta există doar dacă assembly-ul e importat.

- A: Custom API nu are nevoie de step.
- C: `IsPrivate` nu are legătură cu existența implementării.
- D: trace log nu influențează execuția.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**

Plugin packages suportă dependent assemblies.

- A: ILMerge nu e suportat.
- C: file system-ul nu e accesibil din sandbox.
- D: isolation mode *None* nu e disponibil în Dataverse online.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: S1 Da, S2 Nu, S3 Da.**

- S1: durata este în milisecunde.
- S2: profilerul adaugă overhead. Îl activezi punctual și apoi îl dezinstalezi.
- S3: din acest motiv pluginurile trebuie să fie stateless.
</details>
