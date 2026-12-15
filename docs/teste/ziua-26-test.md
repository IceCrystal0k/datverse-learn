# Test Ziua 26 — Arhitectură și securitate

> 15 întrebări · timp recomandat 30 min · prag de trecere 80% (țintă 85%) · Plan: [ziua-26-recap-arhitectura-securitate.md](../plan-zilnic/ziua-26-recap-arhitectura-securitate.md)

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Ofertele comerciale (`rcm_commercialoffer`) sunt create din aplicația model-driven, din importuri de date și dintr-un ERP prin Web API. Trebuie să împiedici salvarea oricărei oferte cu `rcm_discountpercent` mai mare de 20 și să afișezi un mesaj de eroare personalizat. Soluția trebuie să funcționeze pentru toate canalele.

Ce implementezi?

- A. Un client script pe evenimentul OnSave care apelează `executionContext.getEventArgs().preventDefault()`
- B. Un plugin sincron înregistrat în PreValidation pe Create și Update, care aruncă `InvalidPluginExecutionException`
- C. Un cloud flow automated pe *When a row is added or modified* care șterge oferta invalidă
- D. Un plugin asincron în PostOperation care aruncă `InvalidPluginExecutionException`

---

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ*

Un proces de verificare externă a candidaților durează între 4 și 12 minute și necesită acces la un serviciu aflat într-un VNet Azure. Utilizatorul nu trebuie să aștepte. Ce DOUĂ componente folosești împreună?

- A. Plugin sincron PostOperation care apelează serviciul
- B. Service endpoint Azure Service Bus cu step asincron
- C. Azure Function cu VNet integration
- D. Business rule cu scope Entity
- E. Custom API cu `Is Function = true`

---

## Întrebarea 3
*Tip: serie "Soluția îndeplinește obiectivul?"*

Trebuie ca Sales Managerii să poată citi și edita ofertele comerciale deținute de subordonații lor direcți, fără a le da acces la nivel de Business Unit.

Soluție: activezi hierarchy security cu modelul Manager hierarchy, incluzi tabela `rcm_commercialoffer` și te asiguri că rolul managerului are privilegiile Read și Write cu depth User pe tabelă.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 4
*Tip: serie "Soluția îndeplinește obiectivul?"*

Același obiectiv ca la întrebarea 3.

Soluție: creezi un client script pe formularul ofertei care, la OnLoad, verifică dacă userul curent este managerul ownerului și, dacă da, deblochează câmpurile.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

---

## Întrebarea 5
*Tip: alegere unică (scenariu)*

Coloana `rcm_salarymax` trebuie să fie vizibilă doar pentru membrii grupului HR. Recrutorii pot vedea restul coloanelor din `rcm_jobopening`. Restricția trebuie respectată și în exporturile Excel și în apelurile Web API.

Ce configurezi?

- A. Elimini coloana de pe formularul folosit de recrutori
- B. Activezi column security pe `rcm_salarymax` și creezi un field security profile cu Read pentru o echipă asociată grupului HR
- C. Creezi un business rule care golește coloana pentru recrutori
- D. Creezi un rol de securitate cu privilegiul Read = None pe `rcm_jobopening` pentru recrutori

---

## Întrebarea 6
*Tip: Da/Nu pentru 3 afirmații*

Pentru fiecare afirmație, alege Da sau Nu.

1. Un cloud flow automated declanșat de Dataverse poate anula (rollback) operația care l-a declanșat dacă flow-ul eșuează.
2. Un business rule cu scope *Entity* se execută și atunci când înregistrarea este actualizată prin Web API.
3. Un plugin asincron înregistrat în PostOperation rulează în aceeași tranzacție de bază de date cu operația principală.

---

## Întrebarea 7
*Tip: alegere unică (scenariu)*

Logica de aprobare a unei aplicații trebuie apelată dintr-un buton model-driven, dintr-o code app, dintr-un cloud flow și dintr-un agent Copilot Studio. Logica modifică trei tabele și trebuie să fie atomică. Ce construiești?

- A. Un cloud flow instant cu trigger HTTP
- B. Un Custom API cu un plugin type asociat
- C. Un Custom Process Action bazat pe un workflow clasic
- D. O Azure Function cu HTTP trigger

---

## Întrebarea 8
*Tip: alegere multiplă — Alege DOUĂ*

Când `rcm_status` devine Approved, trei sisteme independente trebuie notificate. Unul dintre ele este on-premises și disponibil doar în timpul programului. Niciun mesaj nu trebuie pierdut. Ce DOUĂ elemente fac parte din soluția recomandată?

- A. Azure Service Bus topic cu câte o subscription per sistem
- B. Un webhook sincron către fiecare sistem
- C. Consumatori idempotenți care tolerează mesaje duplicate
- D. Un plugin sincron care apelează pe rând cele trei API-uri
- E. Azure Event Hub cu un singur consumer group

---

## Întrebarea 9
*Tip: ordonare pași*

Configurezi column-level security pentru `rcm_candidate.rcm_phone` astfel încât doar echipa `Recruitment Team` să o poată citi. Pune pașii în ordine.

1. Adaugi echipa `Recruitment Team` în profil
2. Activezi *Column security* pe coloana `rcm_phone`
3. Setezi permisiunea Read = Allowed pentru `rcm_phone` în profil
4. Creezi field security profile-ul `RCM Contact Data`
5. Testezi cu un utilizator non-admin membru al echipei

---

## Întrebarea 10
*Tip: alegere unică (scenariu)*

Pe `rcm_application` ai nevoie de o coloană care afișează numele candidatului concatenat cu titlul postului (ambele din lookup-uri N:1). Valoarea trebuie să fie mereu actuală, fără cod și fără job-uri programate. Ce folosești?

- A. Rollup column
- B. Formula column (Power Fx)
- C. Plugin PostOperation care scrie valoarea
- D. Cloud flow programat la fiecare oră

---

## Întrebarea 11
*Tip: alegere unică (scenariu)*

Un recruiter este în BU `RCM-Recruitment`. Un manager este în BU `RCM-Sales`. Ambele BU sunt copii directe ale root BU. Managerul are rolul `RCM Sales Manager` cu Read = *Parent:Child Business Units* pe `rcm_candidate`, asignat în propriul BU. Candidatul este deținut de recruiter.

Poate managerul vedea candidatul?

- A. Da, pentru că Parent:Child BU include toate BU-urile surori
- B. Da, pentru că managerul are un rol cu depth mai mare decât recruiterul
- C. Nu, pentru că `RCM-Recruitment` nu este copil al `RCM-Sales`
- D. Nu, pentru că Parent:Child BU se aplică doar owner teams

---

## Întrebarea 12
*Tip: alegere unică (scenariu)*

Echipele ad-hoc de colaborare se formează pe fiecare aplicație (`rcm_application`), cu membri diferiți pe fiecare înregistrare. Organizația are 50.000 de aplicații active. Membrii trebuie să poată citi și edita doar aplicațiile la care sunt adăugați. Ce folosești?

- A. Owner team pentru fiecare aplicație
- B. Access team template pe `rcm_application`
- C. Sharing manual din butonul Share
- D. Un business unit pentru fiecare aplicație

---

## Întrebarea 13
*Tip: completare (hotspot)*

Completează cerințele de înregistrare pentru un plugin care trebuie să **modifice valoarea `rcm_score` înainte de salvare** fără un apel `Update` suplimentar.

| Setare | Valoare |
|---|---|
| Message | `Update` |
| Primary entity | `rcm_candidate` |
| Stage | **[1]** |
| Execution mode | **[2]** |
| Cum setezi valoarea | **[3]** |

Opțiuni pentru [1]: PreValidation · PreOperation · PostOperation
Opțiuni pentru [2]: Synchronous · Asynchronous
Opțiuni pentru [3]: `service.Update(entity)` · `target["rcm_score"] = value` · `context.OutputParameters["rcm_score"] = value`

---

## Întrebarea 14
*Tip: alegere unică (scenariu)*

O Azure Function trebuie să scrie în Dataverse fără ca secretele să fie stocate în cod sau în configurație. Ce combinație folosești?

- A. Client secret într-o variabilă de mediu a Function App și un application user
- B. Managed Identity a Function App și un application user în Dataverse cu application ID-ul identității
- C. Contul unui utilizator de serviciu cu MFA dezactivat
- D. O cheie de webhook transmisă ca query string

---

## Întrebarea 15
*Tip: Da/Nu pentru 3 afirmații*

1. Utilizatorii cu rolul System Administrator pot citi coloanele securizate prin column security chiar dacă nu au niciun field security profile.
2. Dacă un utilizator are două roluri, unul cu Read = Organization și unul cu Read = User pe aceeași tabelă, privilegiul efectiv este User.
3. O access team poate deține înregistrări.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**
Pluginul sync în PreValidation rulează pe server pentru toate canalele, iar `InvalidPluginExecutionException` anulează operația și afișează mesajul.
- A: client scriptul nu acoperă importul și Web API-ul.
- C: flow-ul rulează după commit; înregistrarea invalidă a existat, iar ștergerea ulterioară e o soluție fragilă.
- D: pluginul async rulează după commit, deci nu poate anula operația.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: B, C.**
Service Bus decuplează și garantează livrarea, iar step-ul async nu blochează userul. Azure Function cu VNet integration poate accesa serviciul privat și poate rula mai mult de 2 minute.
- A: plugin = limită 2 minute, fără VNet, iar sync blochează utilizatorul.
- D: business rule nu face apeluri externe.
- E: Custom API rulează tot în sandbox (2 minute), iar `Is Function` înseamnă doar GET fără efecte secundare.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: A (Da).**
Manager hierarchy oferă managerului Read/Write/Append/AppendTo la înregistrările direct reports, cu condiția ca managerul să aibă minimum User-level pe tabelă și ca tabela să fie inclusă în configurare.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B (Nu).**
Client scriptul nu acordă privilegii: dacă managerul nu are acces la înregistrare, aceasta nici nu apare. Logica din UI nu e securitate.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: B.**
Column security se aplică pe server, deci și în exporturi, Advanced Find și Web API. Profilul poate fi asignat unei echipe (inclusiv o Entra group team).
- A: scoaterea de pe formular nu e securitate.
- C: business rule modifică datele sau UI-ul, nu restricționează accesul.
- D: ar ascunde întreaga tabelă, nu o singură coloană.
</details>

<details><summary>Întrebarea 6</summary>

1. **Nu**: flow-ul rulează asincron, după commit.
2. **Da**: scope Entity înseamnă execuție server-side.
3. **Nu**: async rulează după commit, prin Async Service.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B.**
Custom API oferă un contract tipizat apelabil din toate canalele (Web API, SDK, `Xrm.WebApi`, conectorul Dataverse, Copilot Studio), iar logica din plugin rulează în tranzacție.
- A: flow-ul nu e atomic și are latență.
- C: Custom Process Action e mecanismul vechi; Microsoft recomandă Custom API.
- D: Function nu e tranzacțională cu Dataverse.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: A, C.**
Topic + subscriptions = fiecare consumator are propria copie durabilă. Livrarea e at-least-once, deci consumatorii trebuie să fie idempotenți.
- B: webhook-ul sincron blochează utilizatorul și eșuează când sistemul on-prem e offline.
- D: pluginul sync care cheamă trei API-uri produce cuplare, eșecuri parțiale și risc de timeout.
- E: Event Hub e pentru streaming de telemetrie; un singur consumer group nu separă cei trei consumatori.
</details>

<details><summary>Întrebarea 9</summary>

**Ordine: 2 → 4 → 3 → 1 → 5.**
Coloana trebuie să fie securizată ca să apară în profil. Creezi profilul, setezi permisiunile pe coloană, adaugi membrii și testezi cu un non-admin, pentru că adminul ocolește column security. Pașii 3 și 1 pot fi inversați fără efect practic; ordinea logică din portal este cea dată.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**
Formula column e calculată la citire, deci mereu actuală, fără cod și fără job.
- A: rollup agregă pe 1:N și rulează asincron.
- C: e cod inutil, iar valoarea rămâne veche dacă se schimbă titlul postului.
- D: are latență și consumă requests.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: C.**
Parent:Child BU se aplică BU-ului în care e asignat rolul și descendenților lui, nu BU-urilor surori. Soluții posibile: managerul în root BU, rol asignat în BU-ul `RCM-Recruitment` (modernized BU) sau hierarchy security.
- A: confundă descendenții cu BU-urile surori.
- B: depth-ul nu se compară între useri.
- D: e fals; depth-ul nu are legătură cu tipul de echipă.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**
Access teams sunt create pentru acces per înregistrare la volum mare, fără roluri și fără ownership.
- A: 50.000 de owner teams nu se pot administra.
- C: sharing-ul manual nu scalează și încarcă tabela PrincipalObjectAccess.
- D: e absurd ca model.
</details>

<details><summary>Întrebarea 13</summary>

**[1] PreOperation · [2] Synchronous · [3] `target["rcm_score"] = value`.**
În PreOperation, modificarea `Target` se salvează odată cu operația, fără apel suplimentar. `service.Update` ar genera un apel în plus și risc de recursivitate. `OutputParameters` nu se folosește pentru coloanele de pe Update.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**
Managed Identity nu necesită secrete. În Dataverse creezi un application user cu Application ID-ul identității și îi asignezi un rol.
- A: client secretul e tot un secret de rotit.
- C: e nesigur și încalcă bunele practici.
- D: cheia de webhook servește pentru Dataverse → endpoint, nu pentru autentificarea la Dataverse.
</details>

<details><summary>Întrebarea 15</summary>

1. **Da**: System Administrator are acces complet la coloanele securizate.
2. **Nu**: rolurile sunt cumulative, deci se aplică privilegiul cel mai larg (Organization).
3. **Nu**: access teams nu dețin înregistrări și nu au roluri; owner teams pot deține.
</details>
