# Ziua 29 — Simulare examen și analiză

> Săptămâna 6 · ~5,5 h · Resurse: AB-400 practice assessment de pe Microsoft Learn (dacă este disponibilă; planul original o menționează prin AI Skills Navigator), AB-400 study guide / *Skills measured*, pagina oficială a examenului (durată, limbi, programare) · Test: [ziua-29-test.md](../teste/ziua-29-test.md) — **Mock exam #1**

---

## Obiectivele zilei

1. Susții **în condiții de examen** (cronometrat, fără notițe, fără pauze) mock exam-ul #1: 45 de întrebări, 100 de minute, inclusiv un case study.
2. Susții evaluarea oficială de practică (practice assessment) de pe Microsoft Learn, **dacă este disponibilă** pentru AB-400.
3. Completezi **jurnalul de greșeli** în `exam-prep/greseli/` pentru fiecare întrebare greșită sau ghicită.
4. Mapezi greșelile pe cele **5 trasee (domenii)** și identifici **trei domenii de îmbunătățit**, cu câte o acțiune concretă.
5. Ești pregătit logistic pentru ziua examenului (Pearson VUE online sau la centru).

**Țintă:** ≥ 85% la mock #1 și la practice assessment. Pragul de trecere al examenelor Microsoft este 700 din 1000 (scalat, nu procent direct) — 85% la simulări îți dă marjă.

## Prerechizite

- Zilele 26–28 parcurse; testele zilnice 26–28 trecute cu ≥ 80%.
- Un interval de **100 de minute fără întreruperi** (telefon pe silențios, notificări oprite).
- Cont Microsoft Learn (profilul tău, același cu cel folosit la programarea examenului).
- Folderele `exam-prep/simulari/` și `exam-prep/greseli/`.

## Agenda

| Interval | Durată | Activitate |
|---|---|---|
| 0:00–1:30 | 90 min | Strategie de examen, logistică, recapitulare *high-yield* (secțiunea 1) |
| 1:30–1:40 | 10 min | Pregătirea mediului de simulare (secțiunea 2) |
| 1:40–3:20 | 100 min | **Mock exam #1** (testul zilei), condiții reale |
| 3:20–4:10 | 50 min | Corectare + jurnal de greșeli + mapare pe domenii |
| 4:10–5:10 | 60 min | Practice assessment oficial (dacă e disponibil) **sau** refacerea greșelilor din testele 1–28 pe domeniile slabe |
| 5:10–5:30 | 20 min | Plan de remediere pentru mâine + checklist logistic |

---

## 1. Teorie / recapitulare (90 min)

### 1.1 Formatul examenelor Microsoft — ce să aștepți

> Verifică pe pagina oficială a examenului AB-400: durata, numărul aproximativ de întrebări, limbile disponibile și dacă examenul are laboratoare. Informațiile de mai jos sunt valabile pentru examenele role-based Microsoft în general.

| Aspect | Ce reții |
|---|---|
| Scor | Scală 1–1000, **trecere la 700**. Nu e procent: întrebările au ponderi diferite. |
| Număr de întrebări | De obicei 40–60 (variază). Unele întrebări pot fi nepunctate (în evaluare). |
| Durată | Pagina examenului indică timpul; de regulă ~100 min pentru întrebări + timp pentru NDA/instrucțiuni/survey (verifică pentru AB-400). |
| Penalizări | **Nu** există punctaj negativ. Nu lăsa nicio întrebare fără răspuns. |
| Credit parțial | Întrebările cu mai multe puncte (alegere multiplă, hotspot, ordonare) pot oferi credit parțial (Microsoft documentează acest lucru per tip — verifică *Exam duration and question types*). |
| Mark for review | Disponibil pentru majoritatea întrebărilor; le revezi la final în ecranul de review. |
| Case study | Secțiune separată cu scenariu (tab-uri: Overview, Current environment, Requirements…). **În interiorul case study-ului** poți naviga între întrebări; **după ce ieși din secțiune nu te mai poți întoarce** (verifică pe pagina *Exam duration and question types*). |
| Serii "Solution meets the goal" | Același scenariu, soluții diferite. **După ce răspunzi și treci mai departe, nu te poți întoarce** la întrebarea respectivă; apar ca secțiune separată. |
| Microsoft Learn în timpul examenului | Pentru examenele **role-based și specialty**, Microsoft permite acces la Microsoft Learn (open-book, într-o fereastră din interfața examenului), **fără timp suplimentar**. Nu se aplică examenelor Fundamentals. **Verifică dacă AB-400 este eligibil** și ce domenii sunt accesibile. |
| Rezultat | Scor afișat imediat la final (de regulă), cu performanța pe domenii. |
| Reprogramare / anulare | Fără cost cu suficient timp înainte (de obicei > 24 h — verifică politica curentă). |
| Reînnoire | Certificările role-based expiră după 1 an; reînnoirea e gratuită, online, prin evaluarea de reînnoire de pe Learn (în fereastra de 6 luni dinainte de expirare). |

### 1.2 Managementul timpului

| Regulă | Detaliu |
|---|---|
| Buget | 100 min / 45 întrebări ≈ **2 min/întrebare**; case study ≈ 15 min pentru 6 întrebări. |
| Prima trecere | Răspunzi la tot; dacă o întrebare durează > 3 min, alegi cel mai bun răspuns, **mark for review**, mergi mai departe. |
| Case study | Citește întâi **întrebarea**, apoi caută în scenariu doar secțiunea relevantă (Requirements / Technical constraints). Nu citi tot scenariul de la început. |
| Serii Da/Nu | Fiecare soluție se evaluează **independent**; pot fi mai multe soluții corecte sau niciuna. |
| Microsoft Learn în examen | Folosește-l doar pentru verificarea unui detaliu precis (nume de proprietate, sintaxă). Căutarea consumă timp — nu învăța din el în examen. |
| Final | Rezervă 10 min pentru review-ul întrebărilor marcate. Schimbă un răspuns doar dacă ai un motiv concret, nu din nesiguranță. |

### 1.3 Tehnica de eliminare a distractorilor

1. **Identifică constrângerea dominantă** (tranzacție, fără cod, cost minim, efort minim de administrare, securitate, UI).
2. Elimină variantele care **încalcă** constrângerea (ex. "minimize custom code" elimină pluginul dacă există o variantă fără cod corectă).
3. Elimină variantele **depreciate** (Xrm.Page, OrganizationServiceProxy, Custom Process Action pentru logică nouă, Azure Functions in-process, ILMerge pentru pluginuri).
4. Între două variante corecte tehnic, alege-o pe cea **recomandată de Microsoft** (best practice din documentație) sau cu **efort minim**, dacă enunțul o cere.
5. Atenție la cuvintele **"MOST"**, **"FIRST"**, **"minimize"**, **"least privilege"**.

### 1.4 Recapitulare *high-yield* (30 min)

Recitește doar sumarele (secțiunea 7) din aceste zile, în ordine:

| Prioritate | Zile | Motiv |
|---|---|---|
| 1 | 6, 7, 9, 26, 27 | Pipeline, context, Custom API, decizii de arhitectură, throttling |
| 2 | 4, 21, 22 | Securitate, ALM, CI/CD |
| 3 | 11–15, 28 | Client API, PCF, code apps |
| 4 | 16–20 | Flows, Azure, integrare |
| 5 | 23–25 | Copilot Studio, Foundry, MCP, code apps deploy |

### 1.4.1 Fișa celor 25 de fapte "high-yield"

Citește-o de două ori: înainte de mock și cu o seară înainte de examen.

| # | Fapt | Zi |
|---|---|---|
| 1 | Stages: 10 PreValidation, 20 PreOperation, 30 Main (Custom API/data providers), 40 PostOperation; async doar în 40 | 6 |
| 2 | Plugin sandbox: timeout 2 min, `net462`, doar HTTP/HTTPS către nume DNS, stateless | 6, 10 |
| 3 | Pre-image pe Update/Delete; post-image doar în PostOperation; pe Delete, `Target` = `EntityReference` | 7 |
| 4 | `Depth` maxim implicit 8; PreOperation + `Target` evită update-uri recursive | 7, 10 |
| 5 | Secure configuration nu se exportă cu soluția; unsecure da | 7 |
| 6 | Dependențe plugin: plugin packages (NuGet), nu ILMerge | 9 |
| 7 | Custom API: `Is Function` = GET fără efecte; `Is Private` ascunde din metadata; *Allowed Custom Processing Step Type* = None blochează step-urile altora | 9 |
| 8 | Service protection: 6.000 requests / 20 min execuție / 52 concurente, per user per server, 5 min; 429 + `Retry-After` | 27 |
| 9 | `ServiceClient` (.NET modern) vs `CrmServiceClient` (.NET Framework); `OrganizationServiceProxy` depreciat | 8 |
| 10 | `ExecuteMultiple` (max 1000, netranzacțional) vs `ExecuteTransaction` (atomic) vs `*Multiple` (performanță pe o tabelă) | 8, 27 |
| 11 | Upsert: PATCH pe cheie; `If-Match: *` = doar update; `If-None-Match: *` = doar create | 20 |
| 12 | Change tracking: activat pe tabelă + `Prefer: odata.track-changes` + delta link (include ștergerile) | 20 |
| 13 | Webhook auth: HttpHeader, WebhookKey (query `code`), HttpQueryString; payload `RemoteExecutionContext` | 19 |
| 14 | Service Bus queue = un consumator logic; topic = mai mulți; Event Hub = streaming; consumatori idempotenți | 19 |
| 15 | `formContext` din `executionContext.getFormContext()` sau `PrimaryControl`; `Xrm.Page` depreciat | 11, 12 |
| 16 | Notificare pe control (`setNotification`) blochează salvarea; OnSave asincron cere *Async save handler* | 11 |
| 17 | PCF: `notifyOutputChanged` → `getOutputs`; incrementezi `version`; `feature-usage` pentru WebAPI | 13, 14 |
| 18 | Code apps: conectori + identitatea userului, fără secrete, Power Apps Premium | 15, 25 |
| 19 | Flow: solution-aware, connection references, trigger filters, Try/Catch cu run after, max 30 zile | 16 |
| 20 | Child flow: *Respond to a PowerApp or flow*, fără conexiuni run-only user | 17 |
| 21 | Copilot Studio: generative orchestration, tools (connector, flow, REST, MCP), *Authenticate with Microsoft* pentru date per user, republish după import | 23 |
| 22 | Securitate: roluri cumulative; depth User < BU < Parent:Child < Org; access team fără roluri; column security ocolită de admin | 4, 26 |
| 23 | Hierarchy: manager = R/W la direct reports, read-only mai jos; necesită minimum User-level | 4, 26 |
| 24 | ALM: managed în TEST/PROD; upgrade șterge componentele eliminate; update nu; patch = delta; env vars + deployment settings | 21, 22 |
| 25 | Pipelines: țintele = Managed Environments; Build Tools încep cu Tool Installer; GitHub: `microsoft/powerplatform-actions` | 22 |

### 1.5 Logistica zilei de examen

#### Online (Pearson VUE OnVUE)

- [ ] Rulează **system test-ul** OnVUE pe calculatorul și rețeaua pe care le vei folosi, cu câteva zile înainte și din nou în ziua examenului.
- [ ] Calculator personal, nu de serviciu (VPN-urile, proxy-urile și politicile corporate blochează adesea aplicația).
- [ ] **Un singur monitor**; deconectează monitoarele suplimentare.
- [ ] Webcam, microfon, conexiune stabilă (de preferat prin cablu).
- [ ] Act de identitate valabil, emis de guvern (pașaport / carte de identitate), cu numele **identic** cu cel din profilul de certificare.
- [ ] Camera: liniștită, ușa închisă, birou gol (fără hârtii, telefoane, ceasuri inteligente, căști). Vei face fotografii ale camerei (de obicei 4 laturi) și ale actului.
- [ ] **Check-in** se deschide cu ~30 min înainte; începe devreme — dacă întârzii, poți pierde examenul.
- [ ] Nu ieși din cadrul camerei, nu citi cu voce tare, nu-ți acoperi gura. Pauzele: verifică politica Microsoft pentru examenul tău (în general, ieșirea din cadru fără permisiune invalidează examenul).
- [ ] Ai la îndemână tabla albă din interfață (whiteboard digital) pentru notițe.

#### La centru de testare

- [ ] Ajungi cu 15–30 min înainte.
- [ ] Actele de identitate cerute de centru (unele centre cer două).
- [ ] Obiectele personale rămân în dulap; primești materiale pentru notițe de la centru.

#### Indiferent de variantă

- [ ] Somn normal, fără "toceală" în ultima seară.
- [ ] Cunoști răspunsurile la întrebările de proces: confirmarea NDA, cum funcționează *mark for review*, ce înseamnă secțiunile fără întoarcere.
- [ ] Dacă apare o problemă tehnică online, folosește chat-ul cu proctorul; nu închide aplicația.

---

## 2. Setări și instalări

Nu sunt instalări noi. Pregătește mediul de simulare:

- [ ] Închide toate taburile, IDE-ul, Teams/Slack; telefonul în altă cameră.
- [ ] Deschide [testul zilei](../teste/ziua-29-test.md) **fără** să derulezi la răspunsuri (opțional: copiază doar întrebările într-un fișier separat sau ascunde secțiunea de răspunsuri).
- [ ] Cronometru setat la **100 de minute**.
- [ ] Foaie de răspuns: `exam-prep/simulari/mock-01-raspunsuri.md` cu numerele 1–45 și o coloană *Marcat (?)*.
- [ ] Pentru open-book: dacă AB-400 permite Microsoft Learn, poți simula această condiție permițând **doar** learn.microsoft.com, cu limita de 5 căutări. Notează câte ai folosit.
- [ ] Verifică environment-ul `RCM-DEV` — nu e necesar azi, dar notează orice componentă care nu funcționează pentru demo-ul de mâine.

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Mock exam #1 (100 min)

1. Pornește cronometrul. Răspunde în ordine. Notează `?` la întrebările nesigure.
2. Când ajungi la **case study (Fabrikam Recruitment)**: tratează-l ca secțiune separată; după ce treci de ultima lui întrebare, **nu mai reveni** la ea (simulezi regula reală).
3. La seria *"Soluția îndeplinește obiectivul?"*, nu reveni la întrebările deja răspunse.
4. La 90 de minute: oprește-te din întrebări noi și revizuiește întrebările marcate.
5. La 100 de minute: stop. Întrebările fără răspuns = greșite.

### Pasul 2 — Corectare (15 min)

1. Deschide secțiunea *Răspunsuri și explicații*.
2. În foaia de răspuns, marchează: ✔ corect, ✘ greșit, **G** = corect dar ghicit (tratează-l ca greșit în analiză).
3. Completează tabelul **Scor pe domenii** de la finalul testului.

### Pasul 3 — Jurnalul de greșeli (25 min)

Creează în `exam-prep/greseli/` un fișier (ex. `jurnal-greseli.md` sau `.csv`) — **un rând per întrebare greșită sau ghicită**, din orice sursă (teste zilnice, mock-uri, practice assessment). Coloanele recomandate:

| Coloană | Conținut | Exemplu |
|---|---|---|
| `ID` | Număr secvențial | `G-031` |
| `Data` | Data sesiunii | `2026-12-15` |
| `Sursă` | Test zi / mock / practice assessment | `Mock #1` |
| `Întrebare` | Numărul întrebării + rezumat de 1 rând | `Q17 – webhook auth` |
| `Domeniu` | Unul din cele 5 trasee (LP1–LP5) | `LP4 Integrare` |
| `Subiect (skill)` | Subiectul din *skills measured* | `Configure webhooks` |
| `Tip întrebare` | Unică, multiplă, Da/Nu, ordonare, hotspot, case study | `Hotspot` |
| `Răspunsul meu` | Ce ai ales | `HttpQueryString` |
| `Răspuns corect` | Răspunsul bun | `WebhookKey` |
| `Cauză` | Una din: **K** lipsă cunoștințe · **C** confuzie între concepte · **R** citire greșită / cuvânt-cheie ratat · **T** presiune de timp · **G** ghicit | `C` |
| `Conceptul corect` | Regula într-o frază, cu cuvintele tale | `WebhookKey trimite cheia ca query string "code"` |
| `Documentație` | Titlul paginii Microsoft Learn recitite (fără URL-uri inventate) | `Use webhooks to create external handlers for server events` |
| `Acțiune` | Relectură / refacere laborator / flashcard | `Refac Ziua 19 pasul 3` |
| `Re-test` | Data + rezultat la reîntâlnirea conceptului | `2026-12-16 ✔` |

> Nu copia explicația din test. Scrie conceptul **cu cuvintele tale** — asta fixează informația.

### Pasul 4 — Maparea pe domenii (10 min)

1. Numără greșelile (✘ + G) pe fiecare domeniu, din tabelul *Scor pe domenii*.
2. Calculează procentul pe domeniu: `corecte / total domeniu × 100`.
3. Sortează domeniile crescător după procent → primele 3 sunt **domeniile de îmbunătățit** (criteriul de succes al zilei).
4. Pentru fiecare domeniu slab, grupează greșelile pe **cauză**:
   - majoritar **K** → recitești documentația și refaci laboratorul zilei respective;
   - majoritar **C** → construiești un tabel de comparație (ex. webhook vs Service Bus vs Event Hub);
   - majoritar **R/T** → exersezi tehnica de citire (constrângerea dominantă) pe încă 10 întrebări.
5. Scrie în `exam-prep/simulari/mock-01-analiza.md`:

```markdown
# Mock #1 — analiză
Scor total: __/45 (__%)
| Domeniu | Corecte/Total | % | Cauză dominantă | Acțiune pentru Ziua 30 |
|---|---|---|---|---|
| LP1 Extend Dataverse with code and Azure compute | | | | |
| LP2 Build professional Power Apps experiences | | | | |
| LP3 Build automation and agent integrations | | | | |
| LP4 Integrate Dataverse with services and external data | | | | |
| LP5 Design and deliver secure Power Platform solutions | | | | |
Top 3 domenii de îmbunătățit:
1.
2.
3.
```

### Pasul 5 — Practice assessment oficial (60 min, în intervalul 4:10–5:10)

1. Caută pe Microsoft Learn pagina examenului AB-400 și secțiunea *Practice assessment* (sau resursa menționată în planul original, AI Skills Navigator). **Dacă este disponibilă**, susține-o în modul de examen (cu cronometru), nu în modul de practică cu răspunsurile afișate.
2. Notează scorul în `exam-prep/simulari/practice-assessment.md`.
3. Adaugă în jurnalul de greșeli fiecare întrebare greșită (cu sursa `Practice assessment`).
4. **Dacă nu este disponibilă:** refă toate întrebările greșite din testele zilnice ale celor 3 domenii slabe (din jurnal) și, dacă ai timp, testele zilnice ale zilelor-cheie (6, 9, 21, 22).

### Pasul 6 — Plan pentru Ziua 30 (20 min)

- Alege **3 subiecte** concrete (nu domenii întregi) de recitit dimineață, 20 min fiecare.
- Notează componentele din proiect pe care trebuie să le repari înainte de demo.

---

## 4. Testare și verificare

- [ ] Mock #1 susținut în 100 de minute, fără notițe, cu regulile pentru case study și seria Da/Nu respectate.
- [ ] Scor mock #1: ___/45 = ___% (țintă ≥ 85% ⇒ ≥ 39 corecte).
- [ ] Tabelul *Scor pe domenii* completat.
- [ ] Fiecare întrebare greșită sau ghicită are un rând în jurnalul din `exam-prep/greseli/`, cu cauză și concept corect.
- [ ] Am identificat 3 domenii de îmbunătățit, fiecare cu o acțiune concretă.
- [ ] Practice assessment oficial susținut (dacă e disponibil): scor ___%.
- [ ] Checklist logistic completat; system test OnVUE rulat (dacă examenul e online).
- [ ] Commit: `git commit -m "day29: mock 1 + error log"`.

## 5. Capcane frecvente

1. **Corectare "îngăduitoare".** Un răspuns ghicit corect e o lacună. Marchează-l **G**.
2. **Simulare cu pauze sau cu notițe.** Scorul devine nerelevant pentru examen.
3. **Revenirea la case study după ce l-ai părăsit.** La examenul real nu poți; antrenează disciplina.
4. **Citirea întregului case study înainte de întrebări.** Pierzi 5–10 min; citește țintit.
5. **Schimbarea răspunsurilor la review fără motiv.** Statistic, primul instinct informat e mai des corect.
6. **Memorarea răspunsurilor din mock-uri.** Examenul real are alte formulări. Învață *regula*, nu varianta.
7. **Ignorarea logisticii.** Probleme tipice: nume diferit pe act vs profil, VPN corporate, al doilea monitor, telefon pe birou.
8. **Folosirea excesivă a Microsoft Learn în examen** (dacă e permis): costă timp; nu există timp suplimentar.

## 6. Extensii opționale

- Transformă fiecare rând din jurnalul de greșeli într-un flashcard (Anki sau similar): față = situația, verso = regula.
- Rescrie 5 întrebări greșite cu formulare nouă și alte variante; explică-le cuiva.
- Fă un "speed round": 20 de întrebări din testele zilnice în 20 de minute.
- Parcurge pagina *Skills measured* și marchează fiecare bullet cu verde/galben/roșu; roșu → încă o întrebare de exercițiu.

## 7. Sumar — ce trebuie reținut

- Ținta la simulări e **≥ 85%**; pragul real este **700/1000** (scalat), fără penalizare pentru răspunsuri greșite.
- **Nu lăsa nicio întrebare fără răspuns**; folosește *mark for review* și revizuiește la final.
- **Case study**: citește întâi întrebarea, apoi secțiunea relevantă; după ce ieși din secțiune, nu te mai întorci.
- **Seria "Solution meets the goal"**: evaluezi fiecare soluție independent; nu te poți întoarce la ele.
- Buget de timp: ~2 min/întrebare, ~15 min pentru case study, 10 min rezervă pentru review.
- Eliminarea distractorilor: constrângerea dominantă → variante depreciate → best practice / efort minim.
- **Jurnalul de greșeli** are cauza (K/C/R/T/G), conceptul cu cuvintele tale și acțiunea de remediere.
- Maparea pe cele 5 domenii îți arată **unde** pierzi puncte; cauza îți arată **cum** să remediezi.
- Microsoft Learn open-book: disponibil la examenele role-based/specialty, fără timp suplimentar; verifică eligibilitatea AB-400.
- Online (OnVUE): system test, un monitor, cameră curată, act identic cu profilul, check-in cu 30 min înainte.
- La centru: ajungi devreme, acte cerute de centru, obiectele în dulap.
- Certificarea role-based se reînnoiește anual, gratuit, prin evaluare online pe Microsoft Learn.
