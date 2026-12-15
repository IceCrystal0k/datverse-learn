# Test Ziua 17 — Child flows, retries și service principals

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-17-child-flows-service-principals.md](../plan-zilnic/ziua-17-child-flows-service-principals.md)

**Instrucțiuni:** răspunde fără documentație. La „Alege DOUĂ/TREI” se punctează doar combinația completă. Seriile „Soluția îndeplinește obiectivul?” se evaluează independent. Notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Contoso are trei flow-uri care trebuie să scrie erori în aceeași tabelă de log, cu aceeași logică. Vrei o singură implementare reutilizabilă, apelată din flow-uri și care întoarce ID-ul rândului creat. Ce folosești?

A. Un child flow cu trigger *Manually trigger a flow* și acțiunea *Respond to a PowerApp or flow*, apelat cu *Run a Child Flow*
B. Un flow automated pe tabela de log, declanșat la *Added*
C. Copiezi acțiunile în fiecare flow cu *Copy to my clipboard*
D. Un classic workflow Dataverse real-time

---

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ*

Ai creat un child flow, dar acțiunea *Run a Child Flow* din flow-ul părinte nu îl listează sau apelul eșuează. Care sunt cauze posibile? Alege DOUĂ.

A. Child flow-ul a fost creat în *My flows*, nu într-o soluție.
B. Child flow-ul folosește conexiuni setate pe *Provided by run-only user*.
C. Child flow-ul folosește conectorul Approvals.
D. Flow-ul părinte are concurrency control activat.
E. Child flow-ul are mai mult de 10 acțiuni.

---

## Întrebarea 3
*Tip: completare (JSON) — alege opțiunea pentru fiecare spațiu*

Vrei ca o acțiune HTTP să fie reîncercată de exact 3 ori, la câte 30 de secunde:

```json
"retryPolicy": {
  "type": "[1]",
  "count": 3,
  "interval": "[2]"
}
```

[1]: A. `exponential` · B. `fixed` · C. `default` · D. `linear`

[2]: A. `30` · B. `00:00:30` · C. `PT30S` · D. `30s`

---

## Întrebarea 4
*Tip: Da/Nu pentru 3 afirmații*

1. Politica de retry implicită (Default) a unei acțiuni este exponențială, cu 4 reîncercări.
2. O acțiune care primește HTTP 404 este reîncercată conform politicii Default.
3. Un răspuns HTTP 429 cu header `Retry-After` este tratat ca eroare tranzitorie.

---

## Întrebarea 5
*Tip: ordonare*

Ordonează pașii pentru ca un flow să acceseze Dataverse cu identitatea unei aplicații:

1. Creezi în Power Automate o conexiune Dataverse de tip service principal (Client ID, Client Secret, Tenant).
2. Creezi app registration-ul în Microsoft Entra ID și un client secret.
3. Creezi application user-ul în Power Platform admin center și îi atribui un security role.
4. Legi conexiunea de connection reference-ul din soluție.

---

## Întrebarea 6
*Tip: serie „Soluția îndeplinește obiectivul?” (1/3)*

Obiectiv: un serviciu backend trebuie să creeze rânduri în `rcm_candidate` din `RCM-DEV` folosind client credentials, cu cele mai mici privilegii necesare.

Soluție: creezi app registration-ul, adaugi API permission *Dynamics CRM → user_impersonation* cu admin consent și nu creezi application user.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 7
*Tip: serie „Soluția îndeplinește obiectivul?” (2/3)*

Același obiectiv ca la întrebarea 6.

Soluție: creezi app registration-ul cu un client secret, creezi application user-ul în `RCM-DEV` și îi atribui un rol custom cu Create/Read pe `rcm_candidate`.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 8
*Tip: serie „Soluția îndeplinește obiectivul?” (3/3)*

Același obiectiv ca la întrebarea 6.

Soluție: creezi app registration-ul, creezi application user-ul și îi atribui rolul *System Administrator*.

Îndeplinește obiectivul? **Da / Nu**

---

## Întrebarea 9
*Tip: alegere unică (scenariu)*

Fabrikam are un flow instant, partajat cu 200 de recruiteri ca *run-only users*. Auditul trebuie să arate **recruiterul care a rulat flow-ul**, iar flow-ul nu trebuie să permită acțiuni pe care recruiterul nu le-ar putea face direct. Cum configurezi conexiunea Dataverse?

A. Use this connection (contul proprietarului)
B. Provided by run-only user
C. Conexiune service principal
D. Schimbi proprietarul flow-ului într-un grup Entra

---

## Întrebarea 10
*Tip: alegere multiplă — Alege TREI*

Care sunt diferențe reale între un application user și un utilizator obișnuit în Dataverse? Alege TREI.

A. Application user-ul nu consumă o licență de utilizator.
B. Application user-ul nu se poate autentifica interactiv în model-driven app.
C. Application user-ul ignoră security roles și are acces complet.
D. Înregistrările create de application user apar în audit cu numele aplicației.
E. Application user-ul nu aparține niciunui business unit.

---

## Întrebarea 11
*Tip: alegere unică*

Un child flow răspunde părintelui doar pe ramura de succes. Când child-ul eșuează, ce se întâmplă cel mai probabil în părinte?

A. Părintele primește outputs goale și continuă cu succes.
B. Acțiunea *Run a Child Flow* eșuează (sau expiră), iar părintele intră pe ramura de eroare.
C. Părintele reia automat child-ul de 4 ori, apoi îl marchează Succeeded.
D. Child-ul este convertit automat în flow asincron.

---

## Întrebarea 12
*Tip: alegere unică (scenariu)*

Un flow automated critic a fost creat de un angajat care pleacă din companie. Vrei ca flow-ul să continue să funcționeze, indiferent de conturile angajaților. Ce combinație este cea mai potrivită?

A. Exporti flow-ul ca ZIP și îl reimporți sub contul managerului
B. Conexiuni de tip service principal prin connection references, application user ca owner și un grup ca co-owner
C. Adaugi angajatul ca run-only user
D. Dezactivezi MFA pentru contul angajatului

---

## Întrebarea 13
*Tip: completare (C#) — alege opțiunea pentru fiecare spațiu*

Conectare la Dataverse ca aplicație din .NET 10:

```csharp
var cs = "AuthType=[1];Url=https://contoso.crm4.dynamics.com;ClientId=" + id + ";ClientSecret=" + secret;
using var client = new [2](cs);
var who = (WhoAmIResponse)client.Execute(new WhoAmIRequest());
```

[1]: A. `OAuth` · B. `ClientSecret` · C. `Office365` · D. `AD`

[2]: A. `CrmServiceClient` · B. `OrganizationServiceProxy` · C. `ServiceClient` · D. `HttpClient`

---

## Întrebarea 14
*Tip: alegere unică*

Un flow face `POST` către un API extern care nu suportă idempotency. Din cauza unui timeout de rețea, uneori răspunsul se pierde deși API-ul a creat resursa. Ce schimbare reduce riscul de duplicate?

A. Retry policy Fixed, count 10
B. Retry policy None pe acea acțiune și tratarea eșecului în Scope_Catch (verificare înainte de recreare)
C. Concurrency control = 1 pe trigger
D. Pagination activat pe acțiune

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: A.**
Child flow-ul cu trigger manual și *Respond to a PowerApp or flow* este mecanismul de reutilizare care întoarce valori.
- B: un trigger pe tabela de log nu poate fi „apelat” și nu întoarce valori.
- C: duplicare de logică, mentenanță grea.
- D: workflow-urile clasice sunt legacy și nu se apelează din cloud flows în acest mod.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A, B.**
*Run a Child Flow* listează doar flow-uri din soluții, iar child-ul trebuie să folosească conexiuni încorporate.
- C: Approvals poate fi folosit în child (deși așteptarea lungă e o problemă de design, nu de listare).
- D, E: irelevante.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: [1] B (`fixed`), [2] C (`PT30S`).**
Fixed interval cu interval ISO 8601.
- `exponential` crește intervalele; `default`/`linear` nu sunt tipuri valide în JSON (Default = absența `retryPolicy`).
- Intervalul se exprimă în ISO 8601; celelalte formate sunt invalide.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: 1 – Da, 2 – Nu, 3 – Da.**
404 nu este tranzitorie; 429 este, iar `Retry-After` este respectat.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: 2 → 3 → 1 → 4.**
Fără app registration nu ai Client ID; fără application user conexiunea nu are acces la environment; conexiunea se leagă apoi de connection reference.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.**
`user_impersonation` este permisiune delegată; pentru client credentials ai nevoie de application user în environment. Fără el, autentificarea reușește în Entra dar Dataverse respinge accesul.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: Da.**
App registration + application user + rol custom minimal = acces app-only cu least privilege.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: Nu.**
Funcționează tehnic, dar încalcă cerința „cele mai mici privilegii necesare”.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: B.**
*Provided by run-only user* rulează acțiunile cu identitatea invocatorului → audit corect, fără escaladare de privilegii.
- A și C: acțiunile rulează cu altă identitate, auditul arată proprietarul / aplicația, iar recruiterul poate face mai mult decât are voie.
- D: ownership-ul nu schimbă identitatea conexiunii.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: A, B, D.**
- C: application user-ul este supus security roles ca orice utilizator.
- E: application user-ul aparține unui business unit (îl alegi la creare).
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.**
Fără răspuns, părintele nu primește rezultatul așteptat; acțiunea *Run a Child Flow* eșuează (sau expiră), iar părintele trebuie să trateze eroarea. De aceea răspunzi pe toate ramurile.
- A, C, D: comportamente inexistente.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**
Conexiunile SP și ownership-ul SP elimină dependența de conturi personale; grupul de co-owners asigură mentenanța.
- A: mută problema pe alt om.
- C: run-only nu ajută la flow-uri automated.
- D: nesigur și irelevant — conexiunile tot se rup când contul e dezactivat.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: [1] B (`ClientSecret`), [2] C (`ServiceClient`).**
`ServiceClient` (pachetul `Microsoft.PowerPlatform.Dataverse.Client`) este clientul pentru .NET modern; `AuthType=ClientSecret` pentru client credentials.
- `OAuth` este pentru flux delegat (user); `Office365` și `AD` sunt depreciate.
- `CrmServiceClient` și `OrganizationServiceProxy` sunt pentru .NET Framework; `HttpClient` nu primește connection string.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.**
Fără idempotency la server, reîncercarea automată poate dubla resursa; dezactivezi retry și tratezi controlat (verifici existența înainte de recreare).
- A: crește riscul de duplicate.
- C, D: irelevante.
</details>
