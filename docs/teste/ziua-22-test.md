# Test Ziua 22 — Power Platform CLI și CI/CD

> 14 întrebări · timp recomandat 25 min · prag de trecere 80% · Plan: [ziua-22-cicd.md](../plan-zilnic/ziua-22-cicd.md)

**Instrucțiuni:** răspunde fără documentație. La „Alege DOUĂ/TREI” întrebarea e corectă doar cu toate variantele corecte. Seriile „Soluția îndeplinește obiectivul?” au întrebări independente. La completări alege câte o opțiune pentru fiecare spațiu.

---

## Întrebarea 1
*Tip: alegere unică (scenariu)*

Contoso vrea să stocheze soluția `SalesExt` în Git astfel încât din aceeași sursă să poată construi atât varianta unmanaged (pentru a reface DEV) cât și varianta managed (pentru PROD). Ce comandă folosești după export?

- A. `pac solution unpack --zipfile SalesExt.zip --folder src --packagetype Unmanaged`
- B. `pac solution unpack --zipfile SalesExt.zip --folder src --packagetype Both`
- C. `pac solution pack --zipfile SalesExt.zip --folder src --packagetype Both`
- D. `pac solution export --name SalesExt --path SalesExt.zip --managed`

## Întrebarea 2
*Tip: alegere multiplă — Alege DOUĂ*

Configurezi un pipeline GitHub Actions care importă o soluție în environment-ul TEST folosind un service principal. Ce DOUĂ configurări sunt obligatorii?

- A. Un **application user** pentru aplicația Entra în environment-ul TEST, cu un security role potrivit.
- B. Permisiunea delegată `user_impersonation` pe Dynamics CRM cu admin consent.
- C. O metodă de autentificare a aplicației (client secret, certificat sau federated credential).
- D. O licență Power Apps per user asignată aplicației.
- E. Un cont de utilizator cu MFA dezactivat.

## Întrebarea 3
*Tip: completare (hotspot) — YAML*

Completează workflow-ul GitHub:

```yaml
steps:
  - uses: actions/checkout@v4
  - uses: microsoft/powerplatform-actions/[1]@v1
  - uses: microsoft/powerplatform-actions/import-solution@v1
    with:
      environment-url: ${{ vars.RCM_TEST_URL }}
      app-id: ${{ vars.PP_APP_ID }}
      client-secret: ${{ [2].PP_CLIENT_SECRET }}
      tenant-id: ${{ vars.PP_TENANT_ID }}
      solution-file: out/RecruitmentCRM_managed.zip
      use-deployment-settings-file: true
      deployment-settings-file: [3]
```

[1]: `who-am-i` · `actions-install` · `setup-pac` · `pac-install`
[2]: `vars` · `env` · `secrets` · `inputs`
[3]: `deploymentSettings.test.json` · `customizations.xml` · `Solution.xml` · `.env`

## Întrebarea 4
*Tip: serie — Soluția îndeplinește obiectivul? (1/3)*

Obiectiv: un pipeline Azure DevOps importă soluția în TEST, iar flow-urile cloud trebuie să fie pornite automat, fără pași manuali.

Soluție: folosești `PowerPlatformImportSolution@2` cu `UseDeploymentSettingsFile: true` și un fișier care mapează fiecare connection reference la o conexiune existentă în TEST, partajată cu service principal-ul.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 5
*Tip: serie — Soluția îndeplinește obiectivul? (2/3)*

Același obiectiv.

Soluție: exporți soluția din DEV cu conexiunile incluse, ca să fie create automat în TEST.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 6
*Tip: serie — Soluția îndeplinește obiectivul? (3/3)*

Același obiectiv.

Soluție: după import, un administrator deschide fiecare flow în TEST și selectează conexiunea.

Îndeplinește obiectivul? **Da / Nu**

## Întrebarea 7
*Tip: ordonare pași*

Ordonează pașii unui pipeline „build from source” pentru TEST (6 pași):

- A. Import în TEST cu deployment settings file
- B. Instalează PAC CLI (Tool Installer / actions-install)
- C. Compilează proiectul de pluginuri
- D. Rulează solution checker pe arhivă
- E. Checkout din Git
- F. Pack managed din folderul unpacked

## Întrebarea 8
*Tip: alegere unică*

Ce produce `pac solution create-settings`?

- A. Un fișier `.cdsproj` pentru build cu `dotnet build`.
- B. Un fișier JSON cu secțiunile `EnvironmentVariables` și `ConnectionReferences`, pe baza unei soluții.
- C. Un fișier XML de mapare pentru SolutionPackager.
- D. Un profil de autentificare PAC.

## Întrebarea 9
*Tip: alegere unică (scenariu)*

Fabrikam a interzis stocarea secretelor de lungă durată în GitHub. Pipeline-ul trebuie totuși să se autentifice în Dataverse ca service principal. Ce recomanzi?

- A. Un cont de serviciu cu parolă stocată în GitHub Secrets.
- B. Un certificat stocat ca fișier în repository.
- C. Workload identity federation: federated credential în app registration pentru repo/environment GitHub și `id-token: write` în workflow.
- D. Un client secret cu expirare de 24 de luni.

## Întrebarea 10
*Tip: Da/Nu pentru 3 afirmații*

1. Power Platform Pipelines necesită ca environment-urile țintă să fie Managed Environments.
2. Power Platform Pipelines compilează proiectele de pluginuri C# din repository înainte de livrare.
3. Dataverse Git integration permite commit al modificărilor de soluție direct din make.powerapps.com.

## Întrebarea 11
*Tip: alegere unică*

Care este diferența dintre `pac solution version` și `pac solution online-version`?

- A. Nu există diferență; sunt aliasuri.
- B. `version` modifică versiunea în fișierele locale ale soluției unpacked; `online-version` modifică versiunea soluției în environment.
- C. `version` afișează versiunea PAC CLI; `online-version` verifică update-uri.
- D. `online-version` funcționează doar pentru soluții managed.

## Întrebarea 12
*Tip: alegere multiplă — Alege DOUĂ*

În Azure DevOps, care DOUĂ afirmații despre Power Platform Build Tools sunt corecte?

- A. Primul task din fiecare job care folosește Build Tools trebuie să fie *Power Platform Tool Installer*.
- B. Service connection-ul trebuie să fie de tip *Azure Resource Manager*.
- C. Service connection-ul de tip *Power Platform* păstrează URL-ul environment-ului și datele aplicației.
- D. Task-urile funcționează doar pe agenți self-hosted.
- E. Import-ul necesită un cont de utilizator interactiv.

## Întrebarea 13
*Tip: alegere unică (scenariu)*

Workflow-ul de export rulează `unpack-solution` cu `solution-type: Both` și eșuează. Exportul a produs doar `out/RecruitmentCRM.zip`. Care e cauza?

- A. `Both` nu e suportat în GitHub Actions.
- B. Lipsește exportul managed `out/RecruitmentCRM_managed.zip` în același folder.
- C. Folderul țintă trebuie să fie gol.
- D. Soluția trebuie publicată înainte de unpack.

## Întrebarea 14
*Tip: completare (hotspot) — CLI*

Completează comanda care importă soluția și face upgrade într-un singur pas, publicând modificările:

```
pac solution import --path out/RecruitmentCRM_managed.zip [1] [2] --settings-file deploymentSettings.test.json
```

[1]: `--stage-and-upgrade` · `--convert-to-managed` · `--holding` · `--patch`
[2]: `--publish-changes` · `--publish-all` · `--activate` · `--commit`

---

## Răspunsuri și explicații

<details><summary>Întrebarea 1</summary>

**Răspuns: B.** `--packagetype Both` (cu `SalesExt.zip` și `SalesExt_managed.zip` în același folder) produce o sursă din care poți împacheta ambele variante. A pierde informațiile managed. C este *pack*, nu unpack. D doar exportă.
</details>

<details><summary>Întrebarea 2</summary>

**Răspuns: A și C.** Accesul app-only la Dataverse e dat de application user + security role; aplicația are nevoie de o credențială. B (delegated) nu e necesar pentru app-only. D: application users nu necesită licență. E: conturile de utilizator nu se folosesc în CI.
</details>

<details><summary>Întrebarea 3</summary>

**[1] `actions-install`, [2] `secrets`, [3] `deploymentSettings.test.json`.** PAC CLI trebuie instalat întâi; secretul vine din `secrets`; settings file este JSON-ul generat de `create-settings`. `who-am-i` doar verifică autentificarea.
</details>

<details><summary>Întrebarea 4</summary>

**Da.** Settings file mapează connection references; dacă conexiunile există și sunt accesibile identității care importă, flow-urile se activează automat.
</details>

<details><summary>Întrebarea 5</summary>

**Nu.** Conexiunile (credențialele) nu sunt solution-aware și nu se exportă.
</details>

<details><summary>Întrebarea 6</summary>

**Nu.** Pasul manual încalcă cerința „fără pași manuali”.
</details>

<details><summary>Întrebarea 7</summary>

**Ordine: E → C → B → F → D → A.** (B poate fi și imediat după E; important: PAC înainte de pack, pluginul compilat înainte de pack, checker pe arhivă înainte de import.) Răspunsul E → B → C → F → D → A este de asemenea acceptat.
</details>

<details><summary>Întrebarea 8</summary>

**Răspuns: B.** A e rezultatul `pac solution init`/`clone`; C e un mapping file scris manual; D e `pac auth create`.
</details>

<details><summary>Întrebarea 9</summary>

**Răspuns: C.** OIDC elimină secretul stocat: GitHub emite un token scurt pe care Entra îl acceptă pe baza subject-ului federat. A, B, D implică secrete de lungă durată (B chiar în repo).
</details>

<details><summary>Întrebarea 10</summary>

1. **Da** — Pipelines cer Managed Environments (verifică regula exactă pentru environment-ul sursă în documentație).
2. **Nu** — Pipelines exportă soluția din environment; nu compilează cod.
3. **Da** — panoul *Source control* din Solutions permite commit/pull.
</details>

<details><summary>Întrebarea 11</summary>

**Răspuns: B.** `version` lucrează pe fișierele locale (Solution.xml), util înainte de `pack`; `online-version` setează versiunea în environment, util înainte de `export`.
</details>

<details><summary>Întrebarea 12</summary>

**Răspuns: A și C.** Tool Installer pregătește PAC CLI pe agent; service connection-ul *Power Platform* păstrează URL + credențiale. B: tip greșit. D: merg pe agenți Microsoft-hosted. E: se folosește SPN.
</details>

<details><summary>Întrebarea 13</summary>

**Răspuns: B.** Unpack Both caută `<Name>_managed.zip` lângă `<Name>.zip`. Celelalte nu sunt cerințe (pentru suprascriere există `overwrite-files`).
</details>

<details><summary>Întrebarea 14</summary>

**[1] `--stage-and-upgrade`, [2] `--publish-changes`.** `--stage-and-upgrade` importă ca holding și aplică upgrade-ul; `--publish-changes` publică după import. `--convert-to-managed` e o opțiune legacy pentru alt scenariu; celelalte nu există sub această formă.
</details>
