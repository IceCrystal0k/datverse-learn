# Test Ziua 12 — Xrm.WebApi din JavaScript și commands

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-12-webapi-js-commands.md](../plan-zilnic/ziua-12-webapi-js-commands.md)

**Instrucțiuni:** răspunde fără documentație. Întrebările cu mai multe răspunsuri corecte specifică numărul. Evaluează independent fiecare soluție din serii. Notează greșelile în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică*

Ești developer Power Platform pentru Contoso. Un script de formular trebuie să citească toate aplicațiile (`rcm_application`) ale candidatului curent. Ce apel este corect?

- A. `Xrm.WebApi.retrieveMultipleRecords("rcm_applications", "?$filter=rcm_candidateid eq " + id)`
- B. `Xrm.WebApi.retrieveMultipleRecords("rcm_application", "?$select=rcm_name&$filter=_rcm_candidateid_value eq " + id)`
- C. `Xrm.WebApi.retrieveRecord("rcm_application", id, "?$filter=_rcm_candidateid_value eq " + id)`
- D. `Xrm.WebApi.retrieveMultipleRecords("rcm_application", "$filter=rcm_candidateid/id eq '" + id + "'")`

## Întrebarea 2
*Tip: completare cod (hotspot)*

Completează request-ul pentru Custom API-ul **unbound** `rcm_ApproveApplication` (input `ApplicationId` de tip Guid).

```ts
const req = {
  ApplicationId: id,
  getMetadata: () => ({
    boundParameter: [ SPAȚIU 1 ],
    parameterTypes: {
      ApplicationId: { typeName: [ SPAȚIU 2 ], structuralProperty: [ SPAȚIU 3 ] }
    },
    operationType: [ SPAȚIU 4 ],
    operationName: "rcm_ApproveApplication"
  })
};
const res = await Xrm.WebApi.online.execute(req);
```

Opțiuni:
- SPAȚIU 1: `null` / `"entity"` / `"rcm_application"`
- SPAȚIU 2: `"Edm.Guid"` / `"Edm.String"` / `"mscrm.rcm_application"`
- SPAȚIU 3: `1` / `4` / `5`
- SPAȚIU 4: `0` / `1` / `2`

## Întrebarea 3
*Tip: alegere unică*

Apelul `execute` din întrebarea 2 reușește (HTTP 200), dar variabila cu rezultatul nu conține `ApprovalStatus`. Codul este: `const res = await Xrm.WebApi.online.execute(req); alert(res.ApprovalStatus);`. Ce ar trebui să faci?

- A. Setezi `operationType: 1`, pentru că doar funcțiile întorc valori.
- B. Citești corpul răspunsului cu `const body = await res.json();` și folosești `body.ApprovalStatus`.
- C. Adaugi `ApprovalStatus` în `parameterTypes`.
- D. Folosești `Xrm.WebApi.retrieveRecord` după execute.

## Întrebarea 4
*Tip: alegere multiplă — Alege DOUĂ.*

O comandă modernă pe **Main grid** al tabelei Candidate trebuie să actualizeze candidații selectați și apoi să reîmprospăteze grid-ul. Ce parametri adaugi acțiunii JavaScript?

- A. `PrimaryControl`
- B. `SelectedControlSelectedItemIds`
- C. `SelectedControl`
- D. `PrimaryEntityTypeName`
- E. `CommandProperties`

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (5a)*

Obiectiv: butonul *Aprobă* de pe formularul Application trebuie să fie vizibil doar când `rcm_approvalstatus` este *Pending*, folosind modern commanding.

Soluție: în command designer setezi *Visibility* = **Show on condition from formula** cu `Self.Selected.Item.'Approval Status' = 'Approval Status (Applications)'.Pending`.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 6
*Tip: serie — Soluția îndeplinește obiectivul? (5b)*

Același obiectiv.

Soluție: în OnLoad-ul formularului apelezi `formContext.getControl("rcm_approve_button").setVisible(false)` când statusul nu este *Pending*.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 7
*Tip: serie — Soluția îndeplinește obiectivul? (5c)*

Același obiectiv, dar organizația folosește o comandă **clasică** (ribbon) pentru *Aprobă*.

Soluție: folosești Ribbon Workbench și adaugi o **Enable/Display rule** de tip *Value Rule* sau *Custom Rule* (JavaScript) care verifică statusul; apoi publici soluția.

Îndeplinește soluția obiectivul? Da / Nu

## Întrebarea 8
*Tip: alegere unică*

Înainte de aprobare trebuie să ceri confirmarea utilizatorului cu butoanele „Aprobă” și „Renunță”. Ce cod este corect?

- A. `if (confirm("Aprobi?")) { ... }`
- B. `const r = await Xrm.Navigation.openConfirmDialog({ text: "Aprobi?", confirmButtonLabel: "Aprobă", cancelButtonLabel: "Renunță" }); if (r.confirmed) { ... }`
- C. `const r = await Xrm.Navigation.openAlertDialog({ text: "Aprobi?" }); if (r) { ... }`
- D. `Xrm.Utility.confirmDialog("Aprobi?", onYes, onNo);`

## Întrebarea 9
*Tip: completare cod (hotspot)*

Deschide web resource-ul `rcm_/html/approve.dialog.html` ca dialog **centrat** de 480 px.

```ts
await Xrm.Navigation.navigateTo(
  { pageType: [ SPAȚIU 1 ], webresourceName: "rcm_/html/approve.dialog.html", data: "id=" + id },
  { target: [ SPAȚIU 2 ], position: [ SPAȚIU 3 ], width: { value: 480, unit: "px" } }
);
```

Opțiuni:
- SPAȚIU 1: `"webresource"` / `"custom"` / `"entityrecord"`
- SPAȚIU 2: `1` / `2`
- SPAȚIU 3: `1` / `2`

## Întrebarea 10
*Tip: Da/Nu pentru 3 afirmații*

1. `Xrm.WebApi.online.execute` poate fi folosit pentru a apela un Custom API când aplicația mobilă este offline.
2. `Xrm.WebApi.createRecord` într-o aplicație mobilă cu mobile offline configurat poate scrie în baza de date offline când dispozitivul nu are conexiune.
3. `Xrm.WebApi.isAvailableOffline("rcm_candidate")` indică dacă tabela face parte din profilul offline.

## Întrebarea 11
*Tip: alegere unică*

În comanda *Aprobă*, codul apelează `Xrm.Utility.showProgressIndicator(...)` și apoi `execute`. Când pluginul aruncă excepție, utilizatorul rămâne blocat cu overlay-ul de progres. Ce modificare rezolvă problema în mod robust?

- A. Apelezi `closeProgressIndicator()` imediat după `showProgressIndicator()`.
- B. Muți `closeProgressIndicator()` într-un bloc `finally` (sau îl apelezi și în `catch`).
- C. Înlocuiești `async/await` cu `.then()` fără `.catch()`.
- D. Setezi un timeout de 10 secunde cu `setTimeout(Xrm.Utility.closeProgressIndicator, 10000)`.

## Întrebarea 12
*Tip: ordonare pași*

Trebuie să adaugi pe formularul Application o comandă modernă care rulează `RcmApplicationCommands.approve`. Ordonează pașii:

1. Adaugi parametrul `PrimaryControl`.
2. Încarci `rcm_/js/application.commands.js` ca web resource și publici.
3. În App designer deschizi *Edit command bar* → *Main form* pentru Applications.
4. Creezi comanda nouă, alegi *Run JavaScript*, librăria și numele funcției.
5. *Save and Publish* și testezi.

## Întrebarea 13
*Tip: alegere unică*

Creezi o înregistrare `rcm_application` din JavaScript și primești eroarea *„An undeclared property 'rcm_candidateid' which only has property annotations in the payload...”*. Payload-ul conține `"rcm_candidateid@odata.bind": "/rcm_candidates(<guid>)"`. Ce ar trebui să faci?

- A. Înlocuiești entity set name cu logical name: `/rcm_candidate(<guid>)`.
- B. Folosești numele **navigation property** corect (de obicei Schema Name, ex. `rcm_CandidateId@odata.bind`).
- C. Pui GUID-ul între ghilimele simple.
- D. Setezi direct `"_rcm_candidateid_value": "<guid>"`.

## Întrebarea 14
*Tip: alegere multiplă — Alege DOUĂ.*

Ai adăugat comenzi moderne cu formule Power Fx de vizibilitate. După exportul soluției și importul în `RCM-TEST`, formulele nu funcționează. Ce două verificări sunt relevante?

- A. Component library-ul generat pentru comenzi este inclus în soluție.
- B. Web resource-ul JavaScript referit de comenzi este inclus în soluție.
- C. Environment-ul țintă are activată setarea *Allow publishing of canvas apps with code components*.
- D. Utilizatorii au licență Power Apps Premium pentru code apps.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** Logical name + `_rcm_candidateid_value` (proprietatea lookup din Web API) + `$select`.
- A: entity set name (`rcm_applications`) nu este acceptat de Xrm.WebApi; în plus lipsește `_..._value`.
- C: `retrieveRecord` citește o singură înregistrare după ID.
- D: lipsește `?`, sintaxa filtrului este invalidă și GUID-ul nu se pune în ghilimele.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns:** SPAȚIU 1 = `null`; SPAȚIU 2 = `"Edm.Guid"`; SPAȚIU 3 = `1` (PrimitiveType); SPAȚIU 4 = `0` (Action).
- `"entity"` se folosește pentru API-uri bound; `"mscrm.rcm_application"` + `5` (EntityType) pentru parametrul entity/EntityReference.
- `4` = Collection; `operationType 1` = Function, `2` = CRUD.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: B.** `execute` întoarce un obiect `Response` (fetch-like); outputul se citește cu `await res.json()`.
- A: Custom API-ul este action; acțiunile pot întoarce output.
- C: `parameterTypes` descrie inputurile.
- D: outputul nu este stocat într-o înregistrare.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: B și C.** ID-urile selectate pentru update și controlul grid pentru `refresh()`.
- A: `PrimaryControl` pe grid întoarce contextul grid-ului, nu ID-urile selectate (ar putea fi folosit pentru refresh, dar nu oferă direct selecția — combinația B+C e cea standard).
- D, E: nu ajută cerința.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: Da.** Vizibilitatea comenzilor moderne se configurează cu Power Fx; `Self.Selected.Item` reprezintă înregistrarea de pe formular.
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: Nu.** Butoanele din command bar nu sunt controale de formular; `getControl` nu le poate ascunde. Manipularea DOM ar fi nesuportată.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: Da.** Pentru comenzi clasice, display/enable rules (inclusiv Custom Rule JavaScript) editate cu Ribbon Workbench reprezintă abordarea suportată.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.** `openConfirmDialog` întoarce un Promise cu `{ confirmed }`.
- A: `window.confirm` nu este suportat/recomandat în Unified Interface.
- C: alert dialog are un singur buton.
- D: `Xrm.Utility.confirmDialog` este depreciat.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns:** SPAȚIU 1 = `"webresource"`; SPAȚIU 2 = `2` (dialog); SPAȚIU 3 = `1` (centrat). `target: 1` = inline, `position: 2` = panou lateral.
</details>

<details><summary>Întrebarea 10</summary>

1. **Nu.** `online.execute` necesită conexiune.
2. **Da.** CRUD prin Xrm.WebApi folosește baza offline când dispozitivul e offline și tabela e în profil.
3. **Da.**
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.** `finally` garantează închiderea indiferent de rezultat.
- A: overlay-ul nu ar mai apărea pe durata operației.
- C: fără `.catch()` eroarea nu e tratată deloc.
- D: hack nefiabil.
</details>

<details><summary>Întrebarea 12</summary>

**Ordine: 2 → 3 → 4 → 1 → 5.** Web resource-ul trebuie să existe înainte de a-l selecta ca librărie.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.** Partea stângă a `@odata.bind` este numele navigation property (case-sensitive), partea dreaptă folosește entity set name.
- A: în URI se folosește entity set name, deci A strică partea corectă.
- C: GUID-urile nu se pun în ghilimele în URI.
- D: `_..._value` este read-only (proprietate calculată în răspunsuri).
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: A și B.** Formulele Power Fx din comenzi depind de component library-ul generat, iar acțiunile JavaScript de web resource.
- C: setarea privește componentele PCF în canvas apps.
- D: licența code apps nu are legătură cu comenzile.
</details>
