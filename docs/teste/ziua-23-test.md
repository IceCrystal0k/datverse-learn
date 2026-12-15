# Test Ziua 23 — Copilot Studio și agenți

> 13 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-23-copilot-studio.md](../plan-zilnic/ziua-23-copilot-studio.md)

**Instrucțiuni:** răspunde fără documentație. La „Alege DOUĂ/TREI” toate variantele corecte sunt necesare. Întrebările dintr-o serie „Soluția îndeplinește obiectivul?” sunt independente.

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Contoso construiește un agent Copilot Studio pentru recruiteri. Fiecare recruiter trebuie să vadă prin agent doar candidații la care are acces în aplicația model-driven. Agentul folosește acțiunea Dataverse *List rows*. Ce configurezi?

- A. Maker-provided credentials, cu un cont de administrator.
- B. End user credentials pentru acțiune și autentificare Microsoft Entra ID pentru agent.
- C. No authentication și un filtru OData în instrucțiunile agentului.
- D. Un agent flow care rulează cu conexiunea autorului.

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ*

Agentul tău cu generative orchestration nu folosește niciodată tool-ul „Caută candidați”, deși utilizatorii pun întrebări relevante. Ce DOUĂ acțiuni sunt cele mai probabile să rezolve problema?

- A. Îmbunătățești numele și descrierea tool-ului, explicând când trebuie folosit.
- B. Adaugi trigger phrases la tool.
- C. Verifici că orchestration este setată pe generative.
- D. Activezi „Use general knowledge”.
- E. Publici agentul pe un canal nou.

## Întrebarea 3
*Tip: serie — Soluția îndeplinește obiectivul? (1/3)*

Obiectiv: agentul nu trebuie să poată modifica niciodată înregistrări Dataverse, nici prin prompt injection.

Soluție: adaugi în instructions „Nu modifica niciodată date”, dar păstrezi tool-ul *Update a row* pentru cazuri excepționale.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 4
*Tip: serie — Soluția îndeplinește obiectivul? (2/3)*

Același obiectiv.

Soluție: agentul are doar tools de citire, iar o data policy pentru environment blochează acțiunile *Add a new row*, *Update a row* și *Delete a row* ale conectorului Microsoft Dataverse.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (3/3)*

Același obiectiv.

Soluție: tool-ul *Update a row* folosește end-user credentials, iar utilizatorii au rol cu drept de Write.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 6
*Tip: alegere unică*

Vrei să publici agentul pe site-ul intern al companiei (custom website), cu sign-in Entra ID. Ce opțiune de autentificare alegi?

- A. No authentication
- B. Authenticate with Microsoft
- C. Authenticate manually (Microsoft Entra ID V2)
- D. Doar Teams suportă autentificarea

## Întrebarea 7
*Tip: Da/Nu pentru 3 afirmații*

1. Knowledge-ul Dataverse returnează doar date pe care utilizatorul autentificat le poate citi.
2. Pentru a testa agentul în test pane trebuie mai întâi să-l publici.
3. Un agent flow pornit din agent rulează implicit cu conexiunile configurate în flow, nu neapărat cu identitatea utilizatorului din chat.

## Întrebarea 8
*Tip: ordonare pași*

Ordonează pașii pentru a livra agentul din DEV în TEST (5 pași):

- A. Publici agentul în TEST.
- B. Adaugi agentul (și flow-urile lui) în soluția `RecruitmentCRM` din DEV.
- C. Imporți soluția managed în TEST cu settings file pentru connection references.
- D. Exporți soluția managed (sau rulezi pipeline-ul).
- E. Setezi preferred solution / creezi agentul în contextul soluției.

## Întrebarea 9
*Tip: alegere unică (scenariu)*

Fabrikam vrea să interzică în tot environment-ul PROD agenții care pot fi folosiți fără autentificare. Ce configurezi?

- A. Instructions în fiecare agent.
- B. O data policy care blochează conectorul *Chat without Microsoft Entra ID authentication in Copilot Studio*.
- C. Un security role fără privilegii pe tabela `bot`.
- D. Dezactivezi canalul Teams.

## Întrebarea 10
*Tip: alegere unică*

Care afirmație descrie corect diferența dintre **knowledge** Dataverse și tool-ul **List rows**?

- A. Knowledge poate modifica date, List rows doar citește.
- B. Knowledge e potrivit pentru întrebări deschise cu răspunsuri generate; List rows oferă control precis asupra tabelei, coloanelor și filtrului.
- C. List rows ignoră securitatea Dataverse.
- D. Knowledge funcționează doar cu No authentication.

## Întrebarea 11
*Tip: completare (hotspot)*

Configurezi tool-ul Dataverse *List rows*. Pentru fiecare input alege modul potrivit pentru un agent read-only sigur:

| Input | Mod |
|---|---|
| Table name | [1] |
| Select columns | [2] |
| Filter rows | [3] |

Opțiuni (pentru fiecare): `Custom value (fix, setat de maker)` · `Dynamically fill with AI`

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ*

Ce DOUĂ informații găsești în tab-ul *Analytics* al unui agent?

- A. Rata de escaladare și rezolvare a sesiunilor.
- B. Codul sursă al conectorilor folosiți.
- C. Utilizarea surselor de knowledge / tools și satisfacția utilizatorilor.
- D. Lista rolurilor de securitate ale fiecărui utilizator.

## Întrebarea 13
*Tip: alegere unică (scenariu)*

Un maker a creat agentul direct din Copilot Studio, fără preferred solution. La exportul soluției `RecruitmentCRM`, agentul lipsește. Ce faci?

- A. Recreezi agentul în TEST manual.
- B. În make.powerapps.com, în soluția `RecruitmentCRM`, folosești *Add existing → Agent* și exporți din nou.
- C. Exporți Default Solution.
- D. Agenții nu pot fi incluși în soluții.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** End-user credentials execută acțiunea cu identitatea utilizatorului, deci Dataverse aplică rolurile lui; autentificarea Entra ID e necesară ca agentul să știe cine e utilizatorul. A și D folosesc drepturile autorului/administratorului pentru toți. C nu identifică utilizatorul, iar instrucțiunile nu sunt un control de securitate.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A și C.** Orchestratorul generativ alege tools pe baza numelui și descrierii; în modul classic tools nu sunt selectate automat. B: trigger phrases sunt pentru topics clasice. D ar face agentul să răspundă din cunoștințe generale, nu să folosească tool-ul. E nu influențează selecția.
</details>

<details><summary>Întrebarea 3</summary>

**Nu.** Instrucțiunile pot fi ocolite; cât timp tool-ul de scriere există, riscul rămâne.
</details>

<details><summary>Întrebarea 4</summary>

**Da.** Lipsa capabilității + blocarea acțiunilor la nivel de politică sunt controale tehnice reale.
</details>

<details><summary>Întrebarea 5</summary>

**Nu.** Utilizatorii au Write, deci agentul poate modifica date.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: C.** Pentru custom website cu sign-in configurezi manual un provider (Entra ID V2). *Authenticate with Microsoft* acoperă canalele Microsoft (Teams, M365 Copilot, SharePoint, Power Apps), nu custom website. A nu identifică utilizatorul.
</details>

<details><summary>Întrebarea 7</summary>

1. **Da** — security trimming pe baza identității.
2. **Nu** — test pane folosește ultima versiune salvată; publish e pentru canale.
3. **Da** — de aceea agent flows pot deveni un vector de escaladare a privilegiilor.
</details>

<details><summary>Întrebarea 8</summary>

**Ordine: E → B → D → C → A.** Agentul trebuie să fie în soluție, soluția exportată și importată cu conexiunile mapate, apoi publicat în TEST.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: B.** Conectorul respectiv în DLP controlează agenții fără autentificare la nivel de environment. A nu e un control; C nu e mecanismul; D nu are legătură.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.** Ambele sunt read-only și respectă securitatea când rulează cu identitatea utilizatorului; diferența este controlul vs flexibilitate.
</details>

<details><summary>Întrebarea 11</summary>

**[1] Custom value, [2] Custom value, [3] Dynamically fill with AI.** Tabela și coloanele fixate limitează ce poate citi agentul; filtrul trebuie să varieze cu întrebarea, deci e completat de AI (cu descriere și exemple).
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A și C.** Analytics arată metrici de sesiune, escaladare, rezolvare, CSAT și utilizarea knowledge/tools. Nu arată cod sau roluri.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.** Agenții sunt solution-aware; îi poți adăuga ulterior în soluție. A rupe ALM-ul; C e anti-practică; D fals.
</details>
