# Test Ziua 19 — Dataverse events, webhooks și Service Bus

> 15 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-19-webhooks-service-bus.md](../plan-zilnic/ziua-19-webhooks-service-bus.md)

**Instrucțiuni:** răspunde fără documentație. La „Alege DOUĂ/TREI” se punctează doar combinația completă. Seriile „Soluția îndeplinește obiectivul?” se evaluează independent. Notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Contoso vrea să trimită schimbările de status ale candidaților către un sistem extern scris în Node.js, care poate fi offline câteva ore pe noapte. Mesajele nu trebuie pierdute. Ce configurezi în Dataverse?

A. Webhook sincron către API-ul Node.js
B. Service endpoint de tip **Queue** (Azure Service Bus), format **JSON**, step asincron
C. Service endpoint de tip **TwoWay** (Azure Relay)
D. Service endpoint de tip Queue cu format **.NETBinary**

---

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ*

Înregistrezi un service endpoint Service Bus pentru Dataverse respectând least privilege. Ce faci? Alege DOUĂ.

A. Creezi o politică SAS la nivelul queue-ului.
B. Acorzi politicii doar dreptul **Send**.
C. Folosești politica `RootManageSharedAccessKey` a namespace-ului.
D. Acorzi politicii drepturile Send, Listen și Manage.
E. Dezactivezi autentificarea pe queue.

---

## Întrebarea 3
*Tip: completare (PRT) — alege opțiunea pentru fiecare spațiu*

Configurezi un step care publică în Service Bus doar când se schimbă statusul candidatului:

- Message: `Update` · Primary Entity: `rcm_candidate`
- Filtering Attributes: **[1]**
- Event Pipeline Stage: **[2]**
- Execution Mode: **[3]**

[1]: A. toate atributele · B. `rcm_status` · C. `rcm_candidateid` · D. `modifiedon`

[2]: A. PreValidation · B. PreOperation · C. PostOperation · D. MainOperation

[3]: A. Synchronous · B. Asynchronous

---

## Întrebarea 4
*Tip: Da/Nu pentru 3 afirmații*

1. Webhook-urile Dataverse trimit payload-ul ca `RemoteExecutionContext` serializat în JSON.
2. Tipul de autentificare **WebhookKey** adaugă cheia în query string ca parametru `code`, format compatibil cu Azure Functions.
3. Un webhook înregistrat pe un step asincron care eșuează anulează operația de salvare a utilizatorului.

---

## Întrebarea 5
*Tip: alegere unică*

Consumatorul primește evenimentul de `Update`, dar `InputParameters["Target"]` nu conține `rcm_name` și `rcm_email`, deși ai nevoie de ele. Cum rezolvi fără apel suplimentar la Dataverse?

A. Adaugi `rcm_name` și `rcm_email` la filtering attributes
B. Înregistrezi un **Post Image** pe step cu acele coloane
C. Schimbi formatul mesajului în XML
D. Treci step-ul pe Synchronous

---

## Întrebarea 6
*Tip: serie „Soluția îndeplinește obiectivul?” (1/3)*

Obiectiv: consumatorul Service Bus trebuie să nu trimită de două ori aceeași notificare către sistemul extern, chiar dacă primește același eveniment de mai multe ori.

Soluție: setezi `AutoCompleteMessages = true` pe `ServiceBusProcessor`.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 7
*Tip: serie „Soluția îndeplinește obiectivul?” (2/3)*

Același obiectiv ca la întrebarea 6.

Soluție: înainte de a trimite notificarea, consumatorul inserează atomic o cheie derivată din `OperationId` și `PrimaryEntityId` într-un dedupe store; dacă inserarea eșuează pentru că cheia există, finalizează mesajul fără să trimită notificarea.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 8
*Tip: serie „Soluția îndeplinește obiectivul?” (3/3)*

Același obiectiv ca la întrebarea 6.

Soluție: folosești `CorrelationId` din context ca cheie de deduplicare.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 9
*Tip: alegere unică*

Un mesaj din coadă provoacă excepție la fiecare procesare. Queue-ul are setările implicite. Ce se întâmplă cu el?

A. Rămâne în coadă la nesfârșit
B. Este șters după prima eroare
C. După depășirea **MaxDeliveryCount** (implicit 10) este mutat în **dead-letter queue**
D. Este trimis înapoi la Dataverse, care marchează step-ul ca dezactivat

---

## Întrebarea 10
*Tip: completare (C#) — alege opțiunea pentru fiecare spațiu*

```csharp
var serializer = new [1](typeof(RemoteExecutionContext));
var ctx = (RemoteExecutionContext)serializer.ReadObject(message.Body.ToStream());
// ... procesare reușită
await args.[2](message);
```

[1]: A. `BinaryFormatter` · B. `DataContractJsonSerializer` · C. `XmlSerializer` · D. `JsonConvert`

[2]: A. `AbandonMessageAsync` · B. `DeferMessageAsync` · C. `CompleteMessageAsync` · D. `DeadLetterMessageAsync`

---

## Întrebarea 11
*Tip: ordonare*

Ordonează pașii pentru a publica schimbările de status într-o coadă Service Bus și a le consuma:

1. Înregistrezi un step async PostOperation pe `Update` `rcm_candidate` pentru service endpoint.
2. Creezi namespace-ul, queue-ul și politica SAS cu Send.
3. Pornești consumatorul care folosește `ServiceBusProcessor` cu peek-lock.
4. Înregistrezi service endpoint-ul în PRT cu connection string-ul politicii și format JSON.
5. Adaugi un Post Image pe step.

---

## Întrebarea 12
*Tip: alegere unică (scenariu)*

Fabrikam are trei sisteme care trebuie să primească fiecare, independent, toate evenimentele de status ale candidaților, cu posibilitatea de a filtra pe tipul de status. Ce destinație folosești?

A. Un queue Service Bus citit de toate cele trei sisteme
B. Un **topic** Service Bus cu câte o subscription (cu filtre) pentru fiecare sistem
C. Trei webhook-uri sincrone
D. Un Event Hub cu un singur consumer group partajat

---

## Întrebarea 13
*Tip: alegere multiplă — Alege DOUĂ*

Care afirmații despre webhook-urile Dataverse înregistrate **sincron** sunt corecte? Alege DOUĂ.

A. Dacă endpoint-ul întoarce eroare, operația din Dataverse este anulată (rollback).
B. Endpoint-ul are la dispoziție un timp limitat (aproximativ 60 de secunde).
C. Dataverse reîncearcă automat de 10 ori înainte de a anula operația.
D. Webhook-ul sincron poate modifica valorile din Target înainte de salvare.
E. Sunt recomandate pentru notificări către sisteme lente.

---

## Întrebarea 14
*Tip: alegere unică*

Webhook receiver-ul detectează că evenimentul primit a fost deja procesat (duplicat). Ce răspuns HTTP ar trebui să întoarcă?

A. 409 Conflict, ca Dataverse să știe că e duplicat
B. 500, ca Dataverse să încerce din nou mai târziu
C. 200 OK (sau alt 2xx), ca Dataverse să considere livrarea reușită
D. 404 Not Found

---

## Întrebarea 15
*Tip: alegere unică (scenariu)*

Un analist vrea ca un flow low-code să trimită în Service Bus doar candidații cu `rcm_score >= 70` când statusul devine Approved, fără să folosească Plugin Registration Tool. Ce recomanzi?

A. Service endpoint cu filtering attribute `rcm_score`
B. Cloud flow cu trigger Dataverse (select columns, filter rows) și acțiunea Azure Service Bus *Send message*
C. Webhook sincron
D. Azure Synapse Link

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**
Coada păstrează mesajele cât timp consumatorul e offline; JSON e interoperabil cu Node.js; step-ul async nu blochează utilizatorii.
- A: sync blochează și eșuează când sistemul e offline.
- C: TwoWay (Relay) cere un listener activ — mesajele nu sunt păstrate.
- D: .NETBinary e greu de consumat din afara .NET.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A, B.**
Politică pe queue, doar Send.
- C, D: drepturi excesive (Manage permite administrarea namespace-ului).
- E: imposibil și nesigur.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: [1] B (`rcm_status`), [2] C (PostOperation), [3] B (Asynchronous).**
Service endpoint-urile Service Bus se înregistrează async, iar async este permis doar în PostOperation. Filtering attribute pe coloana relevantă evită mesajele inutile. MainOperation nu e disponibil pentru înregistrare.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: 1 – Da, 2 – Da, 3 – Nu.**
Step-ul async rulează după commit; eșecul lui nu afectează operația utilizatorului (doar sync face rollback).
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B.**
Target conține doar coloanele trimise în request; Post Image adaugă valorile cerute în context.
- A: filtering attributes doar decid *când* se declanșează step-ul.
- C, D: nu schimbă conținutul Target.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.**
Auto-complete doar confirmă mesajul după handler; nu împiedică procesarea duplicatelor trimise de Dataverse sau relivrările.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: Da.**
Insert atomic într-un dedupe store, cu cheie unică per eveniment = idempotency la consumator.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: Nu.**
`CorrelationId` este comun tuturor operațiilor din același lanț (de ex. un plugin care actualizează alte rânduri) — evenimente diferite ar fi considerate duplicate.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: C.**
La fiecare abandon/lock expirat, DeliveryCount crește; peste MaxDeliveryCount (implicit 10), mesajul ajunge în DLQ cu motivul `MaxDeliveryCountExceeded`.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: [1] B (`DataContractJsonSerializer`), [2] C (`CompleteMessageAsync`).**
Payload-ul JSON urmează contractul DataContract; după succes, mesajul se finalizează.
- `BinaryFormatter` este depreciat/nesigur și pentru .NETBinary; `XmlSerializer` nu e pentru JSON; `JsonConvert` (Newtonsoft) nu știe formatul DataContract (`__type`, liste key/value) fără mapare manuală.
- Abandon relivrează; Defer amână; DeadLetter mută în DLQ.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: 2 → 4 → 1 → 5 → 3.**
Infrastructura întâi, apoi endpoint-ul, step-ul, image-ul (se adaugă pe step existent), iar consumatorul la final (poate porni și mai devreme — mesajele așteaptă în coadă).
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**
Topic + subscriptions = pub/sub; fiecare subscription primește o copie, cu filtre proprii.
- A: într-o coadă, fiecare mesaj e consumat de un singur receptor (competing consumers).
- C: sincron, fragil.
- D: un consumer group partajat nu oferă citire independentă; în plus, Event Hub nu are filtre per subscription.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: A, B.**
- C: sync nu are retry; eșecul se propagă imediat.
- D: webhook-ul nu poate modifica Target (poate doar să eșueze operația).
- E: invers — sistemele lente trebuie tratate async.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: C.**
Pentru Dataverse, orice non-2xx înseamnă eșec → reîncercări inutile. Duplicatul a fost deja procesat, deci livrarea e „reușită”.
</details>

<details><summary>Întrebarea 15</summary>

**Răspuns: B.**
Power Automate oferă trigger Dataverse cu filtre și conectorul Azure Service Bus — low-code, fără PRT.
- A: necesită PRT, iar filtering attributes nu evaluează valori (`>= 70`).
- C: sincron și tot PRT.
- D: Synapse Link exportă date pentru analiză, nu evenimente în Service Bus.
</details>
