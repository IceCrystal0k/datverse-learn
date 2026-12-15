# Test Ziua 07 — Plugin execution context și images

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-07-execution-context-images.md](../plan-zilnic/ziua-07-execution-context-images.md)

**Instrucțiuni:** răspunde fără să consulți materialele. La întrebările cu cod, presupune că `context` este `IPluginExecutionContext`, iar alias-urile de images sunt cele indicate. Întrebările din seria „Soluția îndeplinește obiectivul?” se evaluează independent.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Un plugin pe Update la `rcm_candidate` trebuie să trimită o notificare doar când `rcm_status` trece din *Interview* în *Approved*. Logica trebuie să ruleze după salvarea datelor și fără apeluri suplimentare de citire. Ce configurezi?

- A. PreOperation, fără images; faci `Retrieve` pe candidat ca să afli statusul vechi.
- B. PostOperation, PreImage cu `rcm_status`; compari PreImage cu Target/PostImage.
- C. PostOperation, doar PostImage cu `rcm_status`.
- D. PreValidation, PostImage cu `rcm_status`.

## Întrebarea 2
*Tip: Da/Nu pentru afirmații*

| Afirmație | Da | Nu |
|---|---|---|
| S1. Un PreImage poate fi înregistrat pe un step de Create în PostOperation. | ☐ | ☐ |
| S2. Un PostImage poate fi înregistrat pe un step de Delete în PostOperation. | ☐ | ☐ |
| S3. Un PreImage poate fi înregistrat pe un step de Update în PreOperation. | ☐ | ☐ |

## Întrebarea 3
*Tip: hotspot / completare*

Completează codul. Pluginul trebuie să citească vechea valoare a unei coloane currency și să creeze o înregistrare cu securitatea utilizatorului în numele căruia rulează step-ul.

```csharp
var context = (IPluginExecutionContext)serviceProvider.GetService(typeof(IPluginExecutionContext));
var factory = (IOrganizationServiceFactory)serviceProvider.GetService(typeof(IOrganizationServiceFactory));
var service = factory.CreateOrganizationService([1]);

Entity pre = context.[2]["PreImage"];
decimal oldAmount = pre.GetAttributeValue<[3]>("rcm_amount")?.Value ?? 0m;
```

- [1]: `null` | `context.UserId` | `context.InitiatingUserId` | `Guid.Empty`
- [2]: `InputParameters` | `PreEntityImages` | `PostEntityImages` | `SharedVariables`
- [3]: `decimal` | `Money` | `double` | `OptionSetValue`

## Întrebarea 4
*Tip: alegere multiplă — Alege DOUĂ.*

Un step este configurat cu *Run in User's Context* = „Integration User”. Ana actualizează o înregistrare din UI. Care afirmații sunt adevărate? Fiecare răspuns corect reprezintă o parte din soluție.

- A. `context.UserId` este Integration User.
- B. `context.InitiatingUserId` este Integration User.
- C. `context.InitiatingUserId` este Ana.
- D. `CreateOrganizationService(context.UserId)` rulează cu privilegiile Anei.
- E. `CreateOrganizationService(null)` rulează ca Ana.

## Întrebarea 5
*Tip: alegere unică*

Code review pe următorul plugin:

```csharp
public class ScorePlugin : IPlugin
{
    private Entity _target;
    private ITracingService _tracing;

    public void Execute(IServiceProvider sp)
    {
        var ctx = (IPluginExecutionContext)sp.GetService(typeof(IPluginExecutionContext));
        _tracing = (ITracingService)sp.GetService(typeof(ITracingService));
        _target = (Entity)ctx.InputParameters["Target"];
        Recalculate();
    }
    private void Recalculate() { /* folosește _target și _tracing */ }
}
```

Sub sarcină, utilizatorii raportează scoruri salvate pe candidații greșiți. Care este cauza cea mai probabilă?

- A. Lipsește filtering attribute pe step.
- B. Instanța pluginului e reutilizată concurent, iar câmpurile `_target` și `_tracing` sunt suprascrise între cereri.
- C. `ITracingService` nu e thread-safe și trebuie înlocuit cu `ILogger`.
- D. Pluginul trebuie înregistrat async.

## Întrebarea 6
*Tip: serie Da/Nu — scenariul 1 din 3*

Pe Update la `rcm_commercialoffer` (PreOperation), regula de aprobare depinde de `rcm_amount` și `rcm_discountpercent`. Utilizatorii modifică uneori doar una dintre coloane. Trebuie să obții ambele valori efective cu cel mai mic cost.

**Soluția propusă:** adaugi pe step un PreImage cu cele două coloane. Pentru fiecare coloană folosești valoarea din `Target` dacă există acolo, altfel din PreImage.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 7
*Tip: serie Da/Nu — scenariul 2 din 3*

Același scenariu ca la întrebarea 6.

**Soluția propusă:** adaugi un PostImage cu cele două coloane pe step-ul de PreOperation și îl citești.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 8
*Tip: serie Da/Nu — scenariul 3 din 3*

Același scenariu ca la întrebarea 6.

**Soluția propusă:** în plugin apelezi `service.Retrieve("rcm_commercialoffer", id, new ColumnSet(true))` și combini rezultatul cu Target.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 9
*Tip: alegere unică*

Un plugin în PreOperation calculează o valoare costisitoare. Un al doilea plugin, înregistrat în PostOperation pe același mesaj și aceeași entitate, are nevoie de ea. Care e metoda recomandată?

- A. Un câmp `static` în clasa primului plugin.
- B. `context.SharedVariables["rcm_calc"] = value` în primul plugin, citit din `context.SharedVariables` în al doilea.
- C. Scrii valoarea într-o coloană temporară cu `service.Update()`.
- D. O transmiți prin `OutputParameters`.

## Întrebarea 10
*Tip: alegere unică*

Pe Update, utilizatorul a golit câmpul `rcm_discountpercent` în formular. Ce conține `Target` în PreOperation?

- A. Atributul nu apare în `Target`.
- B. `Target.Contains("rcm_discountpercent")` este `true`, iar valoarea este `null`.
- C. Valoarea este `0`.
- D. Valoarea veche, pentru că PreImage se combină automat cu Target.

## Întrebarea 11
*Tip: ordonare*

Aranjează pașii pentru a adăuga un PostImage pe un step existent și a-l folosi în cod:

1. În PRT: click dreapta pe step → *Register New Image*.
2. Alegi Image Type = Post Image, alias `PostImage` și coloanele necesare.
3. În cod citești `context.PostEntityImages["PostImage"]`, cu verificare `Contains`.
4. Verifici că step-ul este în stage PostOperation.
5. Faci build și actualizezi assembly-ul (`pac plugin push` sau *Update* în PRT).

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ.*

Ce poți găsi în `context.InputParameters` și `context.OutputParameters`? Fiecare răspuns corect reprezintă o soluție completă.

- A. La Delete, `InputParameters["Target"]` este o `EntityReference`.
- B. La Create, `InputParameters["id"]` conține Guid-ul noii înregistrări în PreOperation.
- C. La Create, `OutputParameters["id"]` este disponibil în PostOperation.
- D. La Update, `OutputParameters["Target"]` conține entitatea completă după salvare.

## Întrebarea 13
*Tip: alegere unică*

Un plugin trebuie să scrie un rând într-o tabelă de audit pe care utilizatorii obișnuiți nu au privilegiu de Create. Restul operațiilor din plugin trebuie să respecte securitatea utilizatorului. Ce faci?

- A. Creezi toate operațiile cu `CreateOrganizationService(null)`.
- B. Folosești `CreateOrganizationService(context.UserId)` pentru operațiile normale și `CreateOrganizationService(null)` doar pentru scrierea în tabela de audit.
- C. Acorzi tuturor utilizatorilor privilegiul Create pe tabela de audit.
- D. Înregistrezi pluginul în PreValidation, unde securitatea nu e verificată.

## Întrebarea 14
*Tip: alegere unică*

Ce proprietate a contextului folosești ca să afli dacă execuția curentă a fost declanșată de un alt plugin (și ce mesaj a avut acela)?

- A. `context.InitiatingUserId`
- B. `context.ParentContext`
- C. `context.OperationId`
- D. `context.OwningExtension`

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**

Ai nevoie de valoarea veche (PreImage) și de cea nouă (Target sau PostImage), după salvare (PostOperation).

- A: `Retrieve` e un apel suplimentar, iar PreOperation e înainte de salvare.
- C: PostImage arată doar valoarea nouă. Nu poți detecta tranziția din *Interview*.
- D: PostImage nu există în PreValidation.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: S1 Nu, S2 Nu, S3 Da.**

- S1: la Create nu există o stare „înainte”.
- S2: după Delete înregistrarea nu mai există.
- S3: PreImage pe Update e disponibil în PreOperation și PostOperation.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: [1] `context.UserId`, [2] `PreEntityImages`, [3] `Money`.**

- `UserId` = identitatea step-ului (*Run in User's Context*). `null` = SYSTEM. `InitiatingUserId` = utilizatorul real, care diferă de identitatea step-ului dacă step-ul e impersonat.
- Imaginile „pre” sunt în `PreEntityImages`.
- Coloanele currency sunt `Money`.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: A, C.**

- B: `InitiatingUserId` rămâne utilizatorul real, adică Ana.
- D: `context.UserId` e Integration User, deci serviciul rulează cu privilegiile lui.
- E: `null` înseamnă SYSTEM, nu Ana.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B.**

Platforma cache-uiește și reutilizează instanța pluginului concurent. Câmpurile de instanță devin stare partajată, deci apar race conditions.

- A: filtering attributes afectează doar când rulează pluginul, nu corectitudinea datelor.
- C: problema nu ține de tracing, ci de câmpuri.
- D: async nu elimină reutilizarea instanței.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: A (Da).**

Este tiparul „merge Target + PreImage”: fără apeluri suplimentare și corect pentru coloanele nemodificate.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B (Nu).**

PostImage nu este disponibil în PreOperation.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B (Nu).**

Funcționează tehnic, dar nu „cu cel mai mic cost”. Face un apel suplimentar și cere **toate** coloanele (`ColumnSet(true)`), anti-pattern de performanță. Images sunt soluția recomandată.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: B.**

`SharedVariables` există exact pentru transferul de date între pluginurile aceluiași pipeline.

- A: un `static` e partajat între cereri, deci nesigur.
- C: un Update suplimentar costă și poate declanșa recursivitate.
- D: `OutputParameters` reprezintă răspunsul mesajului, nu un canal între pluginuri.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**

Golirea câmpului trimite atributul cu valoare `null`. Diferența dintre „lipsă” și „null” contează în tiparul de merge.

- A: atributul lipsește doar dacă nu a fost modificat.
- C: `null` nu se convertește la 0.
- D: platforma nu face merge automat.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: 4 → 1 → 2 → 3 → 5.**

Ordinea 3 ↔ 1–2 poate fi și inversată în practică (scrii codul înainte). Ce contează: verifici întâi stage-ul (PostImage doar în PostOperation), înregistrezi image-ul cu alias-ul exact folosit în cod, apoi livrezi codul. Pe examen, varianta „verifică stage → configurează → cod → deploy” este cea așteptată.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A, C.**

- B: `id`-ul rezultat este în `OutputParameters`, după MainOperation.
- D: Update nu întoarce entitatea în `OutputParameters`. Pentru valorile de după salvare folosești PostImage.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**

Principiul privilegiului minim: SYSTEM doar unde e strict necesar.

- A: ocolește securitatea pentru tot.
- C: lărgește inutil privilegiile utilizatorilor.
- D: PreValidation rulează înaintea verificărilor de securitate ale operației principale, dar operațiile făcute din plugin cu un serviciu de utilizator sunt verificate normal. Nu e o soluție.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**

`ParentContext` conține contextul operației părinte (mesaj, entitate, stage), dacă există.

- A: identifică utilizatorul.
- C: este id-ul operației (relevant la async).
- D: `OwningExtension` identifică step-ul curent, nu părintele.
</details>
