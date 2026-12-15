# Test Ziua 25 — Code apps: deployment, monitoring și securitate

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-25-codeapps-deploy-monitoring.md](../plan-zilnic/ziua-25-codeapps-deploy-monitoring.md)

**Instrucțiuni:** răspunde fără documentație. La „Alege DOUĂ/TREI” sunt necesare toate variantele corecte. Seriile „Soluția îndeplinește obiectivul?” au întrebări independente.

---

## Întrebarea 1
*Tip: ordonare pași*

Ordonează pașii pentru a publica pentru prima dată un code app React într-un environment nou (5 pași):

- A. `pac code push`
- B. Activezi funcționalitatea code apps în setările environment-ului (Power Platform admin center).
- C. `npm run build`
- D. `pac auth create` / `pac auth select` pentru environment-ul țintă
- E. Partajezi aplicația cu utilizatorii și le atribui security roles

## Întrebarea 2
*Tip: alegere unică (scenariu)*

Contoso a partajat un code app cu grupul „Recruiters”. Utilizatorii pot deschide aplicația, dar lista de candidați afișează o eroare, iar în DevTools apar răspunsuri **403** de la Dataverse. Care este cauza cea mai probabilă?

- A. CSP blochează apelurile către Dataverse.
- B. Utilizatorii nu au un security role Dataverse cu Read pe `rcm_candidate`.
- C. Aplicația nu a fost publicată cu `pac code push`.
- D. Connection string-ul Application Insights lipsește.

## Întrebarea 3
*Tip: serie — Soluția îndeplinește obiectivul? (1/3)*

Obiectiv: echipa vrea să activeze CSP pentru code apps în PROD fără a risca întreruperea aplicațiilor existente, identificând mai întâi încălcările.

Soluție: activezi CSP în modul **Report-only** și analizezi încălcările raportate înainte de a trece la Enforced.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 4
*Tip: serie — Soluția îndeplinește obiectivul? (2/3)*

Același obiectiv.

Soluție: activezi direct modul **Enforced** cu `default-src 'self'` în PROD și corectezi problemele raportate de utilizatori.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (3/3)*

Același obiectiv.

Soluție: activezi Enforced mai întâi într-un environment de TEST cu aceleași aplicații, după o perioadă de Report-only, și abia apoi în PROD.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 6
*Tip: alegere unică (scenariu)*

După activarea CSP în modul Enforced, telemetria Application Insights din code app nu mai ajunge. Console arată *Refused to connect to 'https://westeurope-5.in.applicationinsights.azure.com/v2/track'*. Ce directivă ajustezi?

- A. `script-src`
- B. `frame-ancestors`
- C. `connect-src`
- D. `img-src`

## Întrebarea 7
*Tip: alegere multiplă — Alege DOUĂ*

Ce DOUĂ afirmații despre connection string-ul Application Insights folosit într-un code app sunt corecte?

- A. Este un secret și trebuie stocat în Azure Key Vault, citit la runtime de browser.
- B. Ajunge oricum în browser, deci nu e secret, dar e specific environment-ului și trebuie ținut în configurare.
- C. Trebuie hardcodat în componenta React principală.
- D. Poate fi injectat la build printr-o variabilă de mediu (ex. `VITE_APPINSIGHTS_CONNECTION_STRING`) setată în pipeline.
- E. Permite citirea datelor din Dataverse.

## Întrebarea 8
*Tip: alegere unică (scenariu)*

Un utilizator raportează că formularul de candidat din aplicația model-driven se încarcă foarte greu doar la el. Vrei să vezi, în timp real, evenimentele și apelurile de rețea din sesiunea lui. Ce folosești?

- A. Solution checker
- B. Power Apps Monitor, cu sesiune la care îl inviți pe utilizator
- C. Usage insights din Managed Environments
- D. `pac solution check`

## Întrebarea 9
*Tip: Da/Nu pentru 3 afirmații*

1. Exportul telemetriei Power Platform către Application Insights din admin center necesită Managed Environments.
2. Partajarea unui code app cu un utilizator îi acordă automat acces de citire la toate tabelele Dataverse folosite.
3. Code apps respectă data policies (DLP) ale environment-ului.

## Întrebarea 10
*Tip: completare (hotspot) — TypeScript*

Completează codul care încarcă lista de candidați eficient:

```ts
Rcm_candidatesService.getAll({
  [1]: ["rcm_candidateid", "rcm_name", "rcm_status", "rcm_score"],
  [2]: `contains(rcm_name,'${safe}')`,
  [3]: 50,
});
```

[1]: `select` · `expand` · `columns` · `fields`
[2]: `filter` · `search` · `where` · `query`
[3]: `top` · `skip` · `limit` · `count`

*(Folosește numele opțiunilor OData mapate de serviciul generat.)*

## Întrebarea 11
*Tip: alegere multiplă — Alege TREI*

Fabrikam vrea să reducă timpul de încărcare al unui code app cu o listă de 20.000 de candidați. Ce TREI măsuri ajută cel mai mult?

- A. Ceri doar coloanele afișate (`$select`).
- B. Încarci toate înregistrările o singură dată și filtrezi în JavaScript.
- C. Paginare (top + continuare) și filtrare pe server.
- D. Code splitting cu `React.lazy` pentru paginile rar folosite.
- E. Dezactivezi CSP.

## Întrebarea 12
*Tip: alegere unică*

Care funcție a Managed Environments trimite administratorilor un rezumat săptămânal cu aplicațiile și flow-urile cele mai folosite și cele inactive?

- A. Limit sharing
- B. Usage insights
- C. IP firewall
- D. Solution checker enforcement

## Întrebarea 13
*Tip: alegere unică (scenariu)*

Code app-ul folosește conectorul *Office 365 Users* pentru a afișa poza utilizatorului. La prima lansare, utilizatorii văd un dialog care le cere permisiunea pentru conexiune. Ce reprezintă acest dialog?

- A. O eroare CSP.
- B. Connection consent — utilizatorul permite aplicației să folosească conexiunea în numele lui.
- C. O cerere de licență Power Apps Premium.
- D. Un avertisment DLP care blochează aplicația.

## Întrebarea 14
*Tip: alegere unică (scenariu)*

Vrei ca erorile de randare dintr-un component React al code app-ului să afișeze un mesaj prietenos și să fie trimise în Application Insights. Ce implementezi?

- A. Un `try/catch` în jurul `createRoot(...).render(...)`.
- B. Un **error boundary** (`componentDidCatch`) care apelează `trackException`.
- C. `window.alert` în fiecare component.
- D. Un plugin Dataverse PostOperation.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Ordine: B → D → C → A → E.** Funcționalitatea trebuie activată în environment, PAC autentificat pe el, build-ul produs, apoi publicat și partajat. (D poate preceda B — nu contează ordinea între ele, dar ambele înainte de push.)
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: B.** Sharing-ul permite deschiderea aplicației; datele necesită security role. A ar produce erori CSP în Console, nu 403. C: aplicația se deschide, deci e publicată. D nu afectează datele.
</details>

<details><summary>Întrebarea 3</summary>

**Da.** Report-only raportează încălcările fără a bloca nimic.
</details>

<details><summary>Întrebarea 4</summary>

**Nu.** Enforced direct în PROD poate întrerupe aplicațiile — contrar obiectivului.
</details>

<details><summary>Întrebarea 5</summary>

**Da.** Validarea în TEST după Report-only reduce riscul în PROD (abordare incrementală).
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: C.** `connect-src` controlează `fetch`/XHR/beacon către endpoint-uri. `script-src` ar conta doar dacă SDK-ul ar fi încărcat de pe un CDN; `frame-ancestors` controlează cine încadrează aplicația; `img-src` imaginile.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: B și D.** Connection string-ul e vizibil în browser, deci nu e secret, dar diferă pe environment și se configurează. A: browserul nu poate citi sigur din Key Vault și nu e necesar. C: anti-practică. E: fals.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.** Monitor oferă sesiuni live și permite invitarea utilizatorului pentru a-i vedea evenimentele. Celelalte sunt analize statice sau rapoarte agregate.
</details>

<details><summary>Întrebarea 9</summary>

1. **Da** — data export către App Insights este o funcție Managed Environments (verifică eventuale schimbări).
2. **Nu** — accesul la date vine din security roles.
3. **Da** — DLP se aplică conectorilor folosiți de code apps.
</details>

<details><summary>Întrebarea 10</summary>

**[1] `select`, [2] `filter`, [3] `top`.** Corespund `$select`, `$filter`, `$top`. `expand` aduce înregistrări corelate; `skip` nu e folosit de Dataverse pentru paginare (se folosește continuarea / paging cookie).
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: A, C, D.** Mai puține coloane, mai puține rânduri pe pagină cu filtrare pe server și un bundle inițial mai mic. B mută volumul în browser (mai lent); E slăbește securitatea fără beneficiu de performanță.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: B.** Usage insights trimite weekly digest. Limit sharing restricționează partajarea; IP firewall restricționează accesul după IP; solution checker enforcement controlează importurile.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.** Consent-ul permite aplicației să folosească conexiunea utilizatorului pentru acel conector. Nu e CSP, licență sau DLP (DLP ar bloca aplicația, nu ar cere permisiune).
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.** Error boundary prinde erorile de randare din subarbore și poate loga excepția. Un `try/catch` în jurul `render` nu prinde erorile din randările ulterioare; C e o practică proastă; D nu are legătură cu UI-ul.
</details>
