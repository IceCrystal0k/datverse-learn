# Test Ziua 21 — Solutions și ALM

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-21-solutions-alm.md](../plan-zilnic/ziua-21-solutions-alm.md)

**Instrucțiuni:** răspunde fără să deschizi documentația. Notează-ți răspunsurile, apoi verifică secțiunea de la final. Pentru întrebările „Alege DOUĂ/TREI”, fiecare răspuns corect valorează parțial, dar întrebarea e considerată corectă doar dacă le-ai ales pe toate. Pentru seriile „Soluția îndeplinește obiectivul?”, fiecare întrebare din serie e independentă. Notează întrebările greșite în `exam-prep/greseli/`.

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Contoso livrează soluția `HRCore` ca managed în producție. Un administrator a modificat direct în producție eticheta coloanei `Salary` pe formularul principal. Echipa importă versiunea 2.1 a soluției, care redenumește coloana în „Base salary”. Utilizatorii văd în continuare vechea etichetă a administratorului.

Ce trebuie să faci pentru ca utilizatorii să vadă eticheta din versiunea 2.1, cu efort minim?

- A. Reimporți versiunea 2.1 cu opțiunea **Update**.
- B. Folosești **See solution layers** pe component și rulezi **Remove active customizations**.
- C. Dezinstalezi soluția `HRCore` și o reinstalezi.
- D. Exporți soluția din producție ca unmanaged și o reimporți.

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ*

Pentru care DOUĂ tipuri de componente platforma **combină (merge)** modificările din mai multe layere, în loc să aplice regula „top wins”?

- A. Model-driven app forms
- B. Coloane (attributes) – display name
- C. Site map
- D. Plug-in steps
- E. Views

## Întrebarea 3
*Tip: serie — Soluția îndeplinește obiectivul? (1/3)*

Fabrikam are o variabilă de mediu `fab_ApiUrl` cu default value `https://api-dev.fabrikam.com`. Obiectiv: în TEST și PROD să fie folosite URL-uri diferite, fără a modifica soluția între environment-uri.

Soluție: incluzi în soluție o **current value** pentru `fab_ApiUrl` cu URL-ul de PROD și exporți soluția managed.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 4
*Tip: serie — Soluția îndeplinește obiectivul? (2/3)*

Același scenariu ca la Întrebarea 3.

Soluție: scoți current value din soluție înainte de export și furnizezi valorile per environment printr-un **deployment settings file** la `pac solution import --settings-file`.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (3/3)*

Același scenariu ca la Întrebarea 3.

Soluție: schimbi **default value** în DEV înainte de fiecare export, câte un export pentru TEST și unul pentru PROD.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 6
*Tip: alegere unică (scenariu)*

Contoso a eliminat coloana `con_legacycode` din versiunea 3.0 a soluției managed `Sales Ext`. Înainte ca coloana să dispară din producție, datele ei trebuie copiate într-o coloană nouă `con_code`, adăugată tot în 3.0.

Ce opțiune de import folosești?

- A. Import ca **Update**, apoi ștergi manual coloana.
- B. Import cu **Stage for upgrade**, rulezi migrarea datelor, apoi **Apply solution upgrade**.
- C. Import ca **Upgrade** (implicit), apoi rulezi migrarea.
- D. Creezi un **patch** care elimină coloana.

## Întrebarea 7
*Tip: alegere unică*

Soluția părinte `RecruitmentCRM` are versiunea `2.3.0.0`. Care versiune este validă pentru un **patch** creat cu *Clone a patch*?

- A. `2.4.0.0`
- B. `3.0.0.0`
- C. `2.3.1.0`
- D. `2.2.9.0`

## Întrebarea 8
*Tip: Da/Nu pentru 3 afirmații*

Evaluează fiecare afirmație:

1. Dezinstalarea unei soluții **managed** care conține o tabelă custom șterge și înregistrările din acea tabelă.
2. Ștergerea unei soluții **unmanaged** șterge toate componentele din ea.
3. O soluție managed importată poate fi exportată din nou din target ca unmanaged.

## Întrebarea 9
*Tip: ordonare pași*

Trebuie să livrezi un hotfix pentru un view, apoi să revii la livrarea normală a soluției. Ordonează pașii (5 pași):

- A. Clone solution pe părinte (versiune nouă `1.5.0.0`).
- B. Clone a patch din soluția părinte `1.4.0.0`.
- C. Importă `1.5.0.0` managed ca upgrade în PROD.
- D. Adaugă view-ul modificat în patch și exportă patch-ul managed.
- E. Importă patch-ul în PROD.

## Întrebarea 10
*Tip: alegere multiplă — Alege TREI*

Creezi o variabilă de mediu de tip **Secret** care referă un secret din Azure Key Vault. Ce TREI condiții sunt necesare?

- A. Resource provider-ul `Microsoft.PowerPlatform` este înregistrat în abonamentul Azure.
- B. Service principal-ul Dataverse are permisiune de citire a secretelor în Key Vault.
- C. Secretul este copiat și în default value a variabilei.
- D. Utilizatorul care creează variabila are acces de citire la secretul din Key Vault.
- E. Key Vault-ul este în același resource group cu environment-ul Power Platform.

## Întrebarea 11
*Tip: alegere unică (scenariu)*

Importul soluției `RecruitmentCRM` în TEST eșuează cu mesajul că lipsesc dependențe: un formular folosește coloana `rcm_externalid`, care nu există în TEST. Coloana există în DEV, dar nu e în soluție.

Care este cea mai bună acțiune?

- A. Creezi manual coloana în TEST, apoi reimporți.
- B. În DEV, adaugi coloana în soluție (sau rulezi *Add required components* pe formular), exporți din nou și imporți.
- C. Imporți cu opțiunea *Overwrite unmanaged customizations*.
- D. Imporți soluția ca unmanaged.

## Întrebarea 12
*Tip: completare (hotspot)*

Completează comanda care rulează solution checker local pe arhiva exportată, pentru regiunea Europe:

```
pac solution [1] --path ./out/RecruitmentCRM.zip [2] Europe --outputDirectory ./out/checker
```

Opțiuni [1]: `validate` · `check` · `analyze` · `lint`
Opțiuni [2]: `--region` · `--geo` · `--location` · `--environment`

## Întrebarea 13
*Tip: alegere unică*

Adaugi tabela standard `account` în soluția ta, pentru că ai modificat doar formularul *Account Main* și un view. Ce opțiune este recomandată?

- A. *Include all objects*
- B. *Select objects* — doar formularul și view-ul modificate (fără a include toată tabela)
- C. Creezi o tabelă custom nouă care copiază `account`
- D. Adaugi `account` cu *Add required components* bifat, ca să incluzi tot ce folosește

## Întrebarea 14
*Tip: alegere unică (scenariu)*

Un flow cloud din soluție folosește conectorul Dataverse. După importul managed în TEST, flow-ul este **Off** și nu poate fi pornit. Ce lipsește cel mai probabil?

- A. Conexiunea a fost exportată cu credențiale expirate.
- B. Connection reference-ul nu este asociat unei conexiuni din TEST.
- C. Variabila de mediu nu are default value.
- D. Soluția trebuie importată ca unmanaged pentru flow-uri.

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** Modificarea administratorului a creat un **unmanaged (Active) layer** care stă mereu deasupra layer-elor managed, deci ascunde versiunea 2.1. *Remove active customizations* elimină acel layer și componentul preia valoarea din cel mai de sus layer managed.

- A: Update nu atinge layer-ul unmanaged; eticheta rămâne ascunsă.
- C: Uninstall șterge datele din componentele custom — efort și risc mari.
- D: Un managed nu se poate exporta ca unmanaged sursă; și ar strica ALM-ul.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A și C.** Forms, site map, ribbon/command bar și model-driven app modules folosesc **merge**. Coloanele, plug-in steps și views urmează „top wins”.
</details>

<details><summary>Întrebarea 3</summary>

**Răspuns: Nu.** Current value inclusă în soluție călătorește în **toate** environment-urile — TEST ar primi URL-ul de PROD. Valorile per environment trebuie furnizate la import.
</details>

<details><summary>Întrebarea 4</summary>

**Răspuns: Da.** Aceasta este practica recomandată: soluția conține doar definiția (și eventual default value), iar fiecare pipeline de environment folosește propriul settings file.
</details>

<details><summary>Întrebarea 5</summary>

**Răspuns: Nu.** Obiectivul cere ca soluția să nu fie modificată între environment-uri; exporturi diferite înseamnă artefacte diferite (nerepetabil, fragil).
</details>

<details><summary>Întrebarea 6</summary>

**Răspuns: B.** *Stage for upgrade* importă 3.0 ca holding solution (`Sales Ext_Upgrade`); ambele versiuni coexistă, deci coloana veche și cea nouă există simultan. Migrezi datele, apoi *Apply solution upgrade* șterge versiunea veche și coloana eliminată.

- A: Update nu șterge, dar ștergerea manuală a unei coloane managed nu e posibilă/recomandată.
- C: Upgrade direct șterge coloana veche (și datele) înainte să poți migra.
- D: Patch-urile nu elimină componente din părinte.
</details>

<details><summary>Întrebarea 7</summary>

**Răspuns: C.** Patch-ul păstrează **major.minor** al părintelui (`2.3`) și are build/revision mai mare. `2.4.0.0` și `3.0.0.0` sunt versiuni de tip *Clone solution*; `2.2.9.0` e mai mică.
</details>

<details><summary>Întrebarea 8</summary>

1. **Da** — uninstall managed șterge tabela și datele (dacă tabela nu e în alt layer).
2. **Nu** — ștergerea unei soluții unmanaged șterge doar containerul; componentele rămân.
3. **Nu** — soluțiile managed nu pot fi exportate; sursa rămâne DEV/Git.
</details>

<details><summary>Întrebarea 9</summary>

**Ordine: B → D → E → A → C.** Creezi patch-ul, adaugi componentul și exporți, îl instalezi în PROD; apoi în DEV comasezi patch-urile cu *Clone solution* și livrezi versiunea nouă ca upgrade (care elimină patch-ul în PROD).
</details>

<details><summary>Întrebarea 10</summary>

**Răspuns: A, B, D.** Integrarea Key Vault necesită provider-ul `Microsoft.PowerPlatform`, acces pentru identitatea Dataverse (citire la runtime) și acces de citire pentru utilizatorul care creează referința.

- C: Secretul **nu** se pune în default value — ar anula scopul.
- E: Nu există o astfel de cerință; environment-ul Power Platform nu e într-un resource group.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.** Dependența trebuie rezolvată la sursă, astfel încât artefactul să fie complet și repetabil.

- A: Coloana creată manual în TEST ar fi unmanaged, cu alt layer — conflict la următoarele importuri.
- C: Overwrite unmanaged customizations nu adaugă componente lipsă.
- D: Unmanaged în TEST încalcă ALM-ul și nu rezolvă dependența.
</details>

<details><summary>Întrebarea 12</summary>

**[1] `check`, [2] `--geo`.** `pac solution check` trimite soluția la serviciul Power Apps Checker; `--geo` alege regiunea serviciului. `--environment` există la alte comenzi, dar nu alege geografia checker-ului.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.** Pentru tabele standard folosești **segmentarea** — doar componentele modificate. A și D trag componente nemodificate (conflicte de layer, soluție mare). C este o anti-practică.
</details>

<details><summary>Întrebarea 14</summary>

**Răspuns: B.** Conexiunile nu călătoresc în soluții; connection reference-ul trebuie asociat cu o conexiune din TEST (wizard de import sau `ConnectionReferences` în settings file). A: conexiunile nu se exportă. C: env vars nu blochează pornirea flow-ului din acest motiv. D: fals.
</details>
