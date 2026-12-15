# Test Ziua 01 — Setup și arhitectură Power Platform

> 13 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-01-setup-si-arhitectura.md](../plan-zilnic/ziua-01-setup-si-arhitectura.md)

**Instrucțiuni:** răspunde fără notițe și fără documentație. Notează răspunsurile pe o foaie, apoi verifică în secțiunea *Răspunsuri și explicații*. La întrebările de tip „Soluția îndeplinește obiectivul?”, fiecare întrebare din serie se evaluează independent. Întrebările pe care le greșești merg în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform la Contoso. Un coleg a creat mai multe tabele direct din pagina *Tables* din maker portal, fără să deschidă o soluție. Tabelele au schema names de forma `cr7f1_candidate`. Echipa vrea ca toate componentele viitoare create de coleg să aibă prefixul `rcm` fără ca acesta să fie nevoit să deschidă de fiecare dată soluția.

Ce ar trebui să faci?

- A. Schimbi prefixul publisher-ului *CDS Default Publisher* în `rcm`.
- B. Setezi soluția `RecruitmentCRM` (publisher cu prefix `rcm`) ca **preferred solution** pentru coleg.
- C. Redenumești schema name-ul tabelelor existente din `cr7f1_` în `rcm_`.
- D. Adaugi tabelele existente în soluția `RecruitmentCRM`.

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ. Fiecare răspuns corect reprezintă o parte din soluție.*

Creezi un Developer environment pentru un proiect care va rula 6 săptămâni, pentru o echipă din Germania. Ce setări trebuie alese corect **la creare**, pentru că nu mai pot fi schimbate ulterior?

- A. Moneda de bază (base currency)
- B. Numele afișat al environment-ului
- C. Limba de bază (base language)
- D. Security group-ul asociat environment-ului
- E. Activarea auditului

## Întrebarea 3
*Tip: alegere unică*

Ai instalat o soluție **managed** `RecruitmentCRM` în environment-ul de test. Soluția conține tabela `rcm_candidate`, în care testerii au introdus 500 de înregistrări. Dezinstalezi soluția managed.

Ce se întâmplă?

- A. Soluția este eliminată, dar tabela și datele rămân în environment ca componente unmanaged.
- B. Soluția și tabela sunt eliminate, iar datele din tabelă sunt șterse.
- C. Dezinstalarea eșuează, deoarece tabela conține date.
- D. Tabela rămâne, dar devine read-only.

## Întrebarea 4
*Tip: Soluția îndeplinește obiectivul? (seria 4–6, același scenariu)*

**Scenariu:** Fabrikam are un environment de producție în care rulează o soluție managed. Un utilizator cere urgent o coloană nouă pe formularul *Candidate*. Obiectiv: modificarea să ajungă în producție **fără a crea un strat unmanaged** în producție și fără a bloca upgrade-urile viitoare ale soluției.

**Soluție propusă:** Adaugi coloana direct în environment-ul de producție, din maker portal, apoi o publici.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 5
*Tip: Soluția îndeplinește obiectivul? (seria 4–6)*

**Soluție propusă:** Adaugi coloana în soluția unmanaged din environment-ul de dezvoltare, crești versiunea soluției, o exporți ca **managed** și o imporți (upgrade) în producție.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 6
*Tip: Soluția îndeplinește obiectivul? (seria 4–6)*

**Soluție propusă:** Adaugi coloana în environment-ul de dezvoltare, exporți soluția ca **unmanaged** și o imporți în producție peste soluția managed existentă.

Soluția îndeplinește obiectivul?

- A. Da
- B. Nu

## Întrebarea 7
*Tip: ordonare*

Trebuie să pui sub source control o soluție nou creată în `RCM-DEV`, pe o mașină pe care tocmai ai instalat .NET 10 SDK. Aranjează pașii în ordinea corectă.

1. `pac solution clone --name RecruitmentCRM --outputDirectory src/solutions`
2. `dotnet tool install --global Microsoft.PowerApps.CLI.Tool`
3. `git add` și `git commit`
4. `pac auth create --environment https://contoso-dev.crm4.dynamics.com`
5. `pac org who` (verifici environment-ul activ)

## Întrebarea 8
*Tip: completare (hotspot)*

Completează comenzile pentru a exporta soluția unmanaged din environment-ul activ și a o despacheta în fișiere care pot fi versionate.

```powershell
pac solution [ 1 ] --name RecruitmentCRM --path out/RecruitmentCRM.zip
pac solution [ 2 ] --zipfile out/RecruitmentCRM.zip --folder src/solutions/RecruitmentCRM/src --packagetype [ 3 ]
```

Opțiuni:
- [1]: `export` · `download` · `pack` · `clone`
- [2]: `extract` · `unpack` · `sync` · `import`
- [3]: `Managed` · `Unmanaged` · `Solution` · `Default`

## Întrebarea 9
*Tip: Da/Nu pentru afirmații*

Pentru fiecare afirmație, alege Da dacă este adevărată, altfel Nu.

| Afirmație | Da | Nu |
|---|---|---|
| S1. O soluție unmanaged poate fi exportată atât ca managed, cât și ca unmanaged. | ○ | ○ |
| S2. Default Solution conține doar componentele create de utilizatori, nu și pe cele de sistem. | ○ | ○ |
| S3. Option value prefix-ul publisher-ului determină valorile numerice implicite ale opțiunilor din coloanele choice create în soluțiile acelui publisher. | ○ | ○ |

## Întrebarea 10
*Tip: alegere unică*

Un developer rulează `pac solution import --path out/RecruitmentCRM_managed.zip`, dar soluția ajunge în environment-ul de dezvoltare în loc de cel de test. Pe mașină există două profiluri PAC (`rcm-dev` și `rcm-test`).

Ce trebuia să facă înainte de import?

- A. Să ruleze `pac auth clear` și apoi să importe.
- B. Să ruleze `pac auth select --name rcm-test` și să verifice cu `pac org who`.
- C. Să adauge parametrul `--managed` la import.
- D. Să ruleze `pac solution sync` pentru environment-ul de test.

## Întrebarea 11
*Tip: alegere multiplă — Alege DOUĂ.*

Pregătești mașina pentru un proiect care include **pluginuri Dataverse** și un **client consolă** care apelează Web API. Ce trebuie să instalezi/configurezi pentru a compila ambele tipuri de proiecte? Fiecare răspuns corect reprezintă o parte din soluție.

- A. .NET Framework 4.6.2 Developer Pack (sau reference assemblies pentru `net462`) pentru pluginuri
- B. .NET 10 SDK pentru clientul consolă
- C. .NET Framework 3.5 pentru pluginuri
- D. Node.js pentru a compila pluginurile C#
- E. .NET 10 runtime instalat în sandbox-ul Dataverse

## Întrebarea 12
*Tip: alegere unică*

Adaugi tabela standard `Account` în soluția ta doar pentru a modifica un singur formular. În dialogul *Add existing table* ai opțiunea *Include all objects*.

Ce ar trebui să faci și de ce?

- A. Bifezi *Include all objects*, ca soluția să fie completă și să nu lipsească dependențe.
- B. Nu bifezi *Include all objects*; selectezi doar formularul modificat, ca soluția să conțină doar componentele pe care le schimbi și să nu creeze straturi inutile peste toată tabela.
- C. Nu adaugi tabela; modifici formularul în Default Solution.
- D. Creezi o tabelă custom nouă `rcm_account`, pentru că tabelele standard nu pot fi adăugate în soluții.

## Întrebarea 13
*Tip: alegere unică*

Care afirmație descrie corect relația dintre environment, solution și publisher?

- A. Un publisher conține environment-uri; fiecare environment conține o singură soluție.
- B. O soluție aparține unui singur publisher și grupează componente dintr-un environment pentru transport; environment-ul este granița de izolare pentru date și securitate.
- C. O soluție este granița de securitate; utilizatorii primesc acces la soluții, nu la environment-uri.
- D. Un environment aparține unui publisher, iar prefixul publisher-ului devine subdomeniul URL-ului environment-ului.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.**

Preferred solution face ca toate componentele create în afara unei soluții să ajungă în soluția aleasă, cu prefixul publisher-ului ei (`rcm`).

- A — greșit: nu modifici publisher-ul implicit; în plus, schimbarea prefixului nu redenumește componentele existente și ar amesteca componente din proiecte diferite.
- C — greșit: schema name-ul nu se poate schimba după creare.
- D — greșit: adăugarea în soluție nu schimbă prefixul. Tabelele rămân `cr7f1_`, iar componentele viitoare tot în soluția implicită ar ajunge.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A, C.**

Moneda de bază și limba de bază se stabilesc la provizionarea Dataverse și nu se mai schimbă.

- B — se poate redenumi oricând.
- D — security group-ul se poate schimba din detaliile environment-ului.
- E — auditul se pornește și se oprește oricând din setări.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: B.**

Dezinstalarea unei soluții managed elimină componentele pe care le-a adus, deci și tabela cu datele ei. De aceea dezinstalarea managed în producție se face cu mare grijă.

- A — descrie ștergerea unei soluții **unmanaged**.
- C — dezinstalarea nu e blocată de date. Poate fi blocată de dependențe, de exemplu alte soluții care depind de componentă.
- D — nu există un astfel de comportament.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B (Nu).**

Modificarea directă în producție creează un strat **unmanaged (Active)** deasupra soluției managed. Viitoarele upgrade-uri ale acelei componente nu mai devin vizibile până nu elimini stratul activ.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: A (Da).**

Acesta este fluxul ALM corect: dezvolți în unmanaged, versionezi, exporți managed și faci upgrade în producție. Nu apare niciun strat unmanaged în producție.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: B (Nu).**

Importul unei soluții unmanaged în producție creează tot customizări unmanaged în stratul activ. Pe deasupra, componentele devin editabile și pot fi șterse accidental. În producție se importă **managed**.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: 2 → 4 → 5 → 1 → 3.**

Instalezi PAC CLI, creezi profilul de autentificare, verifici cu `pac org who` că ești în environment-ul corect, clonezi soluția, apoi faci commit. Clonarea nu se poate face înainte de autentificare. Verificarea vine înaintea oricărei operații pe soluții.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: [1] `export`, [2] `unpack`, [3] `Unmanaged`.**

- `download` nu există, `pack` face operația inversă (fișiere → zip), iar `clone` nu primește `--path` pentru zip.
- `extract` nu este o comandă pac. `sync` actualizează un folder clonat din environment, nu dintr-un zip. `import` încarcă un zip în environment.
- Zip-ul exportat implicit este unmanaged, deci `--packagetype Unmanaged`. `Managed` ar fi greșit pentru acest zip. `Solution` și `Default` nu sunt valori valide.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: S1 Da, S2 Nu, S3 Da.**

- S1: din environment-ul de dezvoltare poți exporta o soluție unmanaged în ambele forme. O soluție managed nu poate fi exportată.
- S2: Default Solution conține **toate** componentele, inclusiv cele de sistem.
- S3: cu prefixul `10500`, valorile încep de la `105000000`. Așa se evită coliziunile între publisheri.
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: B.**

Comenzile pac folosesc profilul activ. Trebuia selectat profilul `rcm-test` și verificat cu `pac org who`.

- A — `pac auth clear` șterge toate profilurile. Următorul import ar eșua sau ar cere reautentificare, dar nu garantează environment-ul corect.
- C — `--managed` nu stabilește environment-ul țintă. Tipul soluției vine din zip.
- D — `sync` actualizează un folder local dintr-o soluție, nu are legătură cu ținta importului.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: A, B.**

Pluginurile țintesc `net462`, iar consola .NET 10 are nevoie de SDK-ul .NET 10.

- C — .NET 3.5 nu e ținta suportată.
- D — Node.js nu compilează C#. Îl folosești pentru PCF și TypeScript.
- E — nu controlezi runtime-ul din sandbox, iar sandbox-ul rulează .NET Framework 4.6.2.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.**

Practica recomandată este să adaugi în soluție doar componentele modificate (*segmented solutions*). *Include all objects* aduce toate formularele, vederile și coloanele, iar la import în alt environment soluția devine un strat peste toate acestea.

- A — dependențele lipsă se rezolvă explicit, nu incluzând tot.
- C — Default Solution nu se folosește pentru dezvoltare.
- D — tabelele standard pot fi adăugate în soluții.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.**

- A — relația este inversă. Un environment conține multe soluții, iar publisherii nu conțin environment-uri.
- C — accesul se dă prin security roles în environment, nu prin soluții.
- D — URL-ul environment-ului este independent de publisher.
</details>
