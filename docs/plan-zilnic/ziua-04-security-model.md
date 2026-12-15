# Ziua 04 — Security model în Dataverse

> Săptămâna 1 · ~5,5 h · Traseu Microsoft Learn: *Dataverse security model* (din *Design and deliver secure Power Platform solutions*: business units, security roles, teams, column-level security, hierarchy security) · Test: [ziua-04-test.md](../teste/ziua-04-test.md)

---

## Obiectivele zilei

1. Explici straturile securității Power Platform: **Entra ID → licență → environment → security roles → record-level → column-level**.
2. Proiectezi **business units** și înțelegi legătura BU ↔ utilizator ↔ înregistrare.
3. Creezi rolurile `RCM Recruiter`, `RCM Sales Manager`, `RCM Administrator` cu privilegii și **niveluri de acces** corecte (User / Business Unit / Parent: Child BU / Organization).
4. Folosești **teams**: owner teams, access teams, **Microsoft Entra ID group teams**.
5. Testezi **sharing** și **assign**, inclusiv cascadarea prin relațiile parental din Ziua 2.
6. Configurezi **column-level security** (field security profiles) pe `rcm_jobopening.rcm_salarymax`.
7. Configurezi **hierarchy security** (manager hierarchy) și explici diferența față de position hierarchy.
8. Explici **modernized business units** (*record ownership across business units*, matrix data access).
9. Creezi **utilizatori de test** în Entra ID, le dai licență și acces la `RCM-DEV`, și controlezi **accesul la aplicație** prin security roles.

---

## Prerechizite (ce trebuie să existe din zilele anterioare)

- Modelul de date (Ziua 2) și aplicația model-driven *Recruitment CRM* (Ziua 3).
- Rol de **System Administrator** în `RCM-DEV` și drepturi în Entra ID să creezi utilizatori și grupuri (*User Administrator* / *Groups Administrator* sau *Global Administrator* în tenantul de test). Dacă nu le ai, cere administratorului 4 utilizatori de test și un grup de securitate.

---

## Agenda

| Bloc | Durată | Conținut |
|---|---|---|
| Teorie | 90 min | Straturi de securitate, BU, roluri, depth, teams, sharing, column security, hierarchy, modernized BU |
| Laborator | 150 min | Utilizatori de test, BU, roluri, app access, teams, sharing, column security, hierarchy |
| Testare + întrebări | 60 min | Matrice de test pe utilizatori + [testul zilei](../teste/ziua-04-test.md) |
| Recapitulare | 30 min | Sumar, sync soluție, commit |

---

## 1. Teorie (90 min)

### 1.1 Ce citești

- *Security concepts in Microsoft Dataverse*, *Security roles and privileges*, *Business units*.
- *Manage teams* (owner, access, Microsoft Entra ID group teams), *About team templates* (access teams).
- *Column-level security to control access* (field security profiles).
- *Hierarchy security to control access* (manager și position).
- *Matrix data access structure (modernized business units)*.
- *Control user access to environments: security groups and licenses*.

### 1.2 Straturile securității

```
1. Microsoft Entra ID          ── utilizatorul există și se poate autentifica (MFA, Conditional Access)
2. Licență                     ── are drept să folosească Power Apps/Dataverse
3. Environment                 ── e membru al environment-ului (security group opțional)
4. Security roles              ── CE poate face (privilegii pe tabele) și CÂT de larg (depth)
5. Record-level                ── ownership, BU, teams, sharing, hierarchy
6. Column-level                ── field security profiles pentru coloane sensibile
   (+ app access: aplicația model-driven e partajată prin security roles)
```

Accesul efectiv = **uniunea** tuturor rolurilor (directe + moștenite de la echipe), cu cel mai mare nivel de acces pentru fiecare privilegiu. Rolurile sunt **cumulative**, nu există „deny”.

### 1.3 Business units

```
rcmdevxx (root BU, creat automat, numele organizației)
├── Recruitment
│   └── Recruitment IT
└── Sales
```

- Fiecare **utilizator** aparține **exact unui** BU (cel care îi stabilește implicit perimetrul pentru depth).
- Fiecare **înregistrare user/team-owned** are `owningbusinessunit`. Clasic, acesta e BU-ul proprietarului. Cu modernized BU poate fi diferit.
- Fiecare BU are automat o **default team** (owner team) cu toți utilizatorii din BU.
- BU-urile nu se pot șterge cât timp au utilizatori/înregistrări; root BU nu se poate muta sau șterge.
- Schimbarea BU-ului unui utilizator elimină implicit rolurile asignate (există o setare de organizație care schimbă acest comportament — verifică).

### 1.4 Security roles, privilegii și depth

**Privilegii pe tabelă:** Create, Read, Write, Delete, **Append**, **Append To**, Assign, Share.

- **Append** — pe tabela care „se atașează” (copilul cu lookup-ul): poți seta lookup-ul pe `rcm_application`.
- **Append To** — pe tabela la care se atașează (părintele): poți lega aplicații de un `rcm_candidate`.
- Ca să creezi o aplicație pentru un candidat ai nevoie de *Create + Append* pe `rcm_application` și *Append To* pe `rcm_candidate` (plus *Read* pe ambele).

**Niveluri de acces (depth):**

```
None ○        — fără acces
User ◔        — (Basic) înregistrările proprii, ale echipelor din care face parte și cele partajate cu el/echipa
Business Unit ◑ — (Local) toate înregistrările din BU-ul utilizatorului
Parent: Child BU ◕ — (Deep) BU-ul utilizatorului + toate BU-urile copil
Organization ● — (Global) toate înregistrările din organizație
```

Pentru tabele **organization-owned** (ex. `rcm_skill`) există doar None sau Organization.

**Rolurile sunt per BU:** un rol creat în root BU este moștenit (copiat) automat în toate BU-urile copil. Asignezi utilizatorului rolul din BU-ul relevant.

**Member's privilege inheritance** (setare pe rol, relevantă la roluri asignate echipelor):
- *Team privileges only* — utilizatorul primește privilegiile doar în numele echipei. De exemplu, nivelul User se aplică înregistrărilor deținute de echipă.
- *Direct User (Basic) access level and Team privileges* — utilizatorul primește privilegiile de nivel User și pentru el însuși. Este necesar dacă vrei ca membrii unui Entra group team să poată deține/crea înregistrări proprii doar pe baza rolului echipei.

**Roluri predefinite de reținut:** *System Administrator* (tot, inclusiv customizări și toate coloanele securizate), *System Customizer* (customizări + acces la datele proprii), *Environment Maker* (creează aplicații, flows, conexiuni, fără acces la date de business), *Basic User*, *App Opener* (privilegiile minime pentru a deschide aplicații model-driven; bază recomandată pentru roluri custom — verifică recomandarea curentă).

### 1.5 Teams

| Tip | Poate deține înregistrări | Are security roles | Membership | Utilizare |
|---|---|---|---|---|
| **Owner team** | Da | Da | Manual | Echipe stabile care dețin date împreună |
| **Access team** | Nu | Nu | Per înregistrare, pe baza unui **access team template** | Colaborare ad-hoc pe o anumită înregistrare (ex. comisia de interviu a unui candidat) |
| **Entra ID group team** (security group sau Microsoft 365 group) | Da (tip Owner) / Nu (tip Access) | Da (pentru tipul Owner) | **Gestionat în Entra ID**; sincronizat la login și periodic | Administrare centralizată: adaugi omul în grupul Entra și primește rolul în Dataverse |

> Accesul prin sharing sau prin access team **nu depășește rolul**: utilizatorul trebuie să aibă privilegiul respectiv cel puțin la nivel **User** în rolurile sale. Sharing-ul extinde **perimetrul**, nu **tipul** de privilegiu.

### 1.6 Sharing și assign

- **Share** (*GrantAccess*) — dai acces la o înregistrare unui utilizator sau unei echipe, cu drepturi alese (Read, Write, Delete, Append, Assign, Share). Se stochează în **POA** (*PrincipalObjectAccess*). Folosit excesiv, sharing-ul degradează performanța → preferă BU, teams, hierarchy.
- **Assign** — schimbi proprietarul. Prin relațiile **Parental** (Ziua 2), assign și share se **propagă** la copii (candidat → aplicații).

### 1.7 Column-level security

```
rcm_jobopening.rcm_salarymax   [Enable column security = Yes]
          │
          ▼
Field Security Profile "RCM Salary Access"
   Read: Allowed · Update: Allowed · Create: Allowed
   Members: Carmen (user), echipa Sales Managers (team)
```

- Activezi *column security* pe coloană, apoi creezi un **field security profile** cu permisiuni **Read / Update / Create** per coloană și asignezi utilizatori sau echipe.
- Fără profil: utilizatorul vede coloana goală/mascată (*\*\*\*\*\*\**) și nu o poate seta, chiar dacă are acces la înregistrare.
- **System Administrator** are întotdeauna acces la toate coloanele securizate.
- Se aplică **peste tot**: UI, Web API, SDK, exporturi, flows rulate în contextul utilizatorului.
- Unele coloane nu pot fi securizate (ex. cheia primară; regulile s-au relaxat recent — verifică lista). Există și funcționalități mai noi de mascare parțială (*masking rules*) — verifică dacă sunt GA.

### 1.8 Hierarchy security

| | **Manager hierarchy** | **Position hierarchy** |
|---|---|---|
| Bază | Coloana *Manager* (`parentsystemuserid`) a utilizatorului | Tabela *Position*, la care utilizatorii sunt asignați |
| BU | Managerul trebuie să fie în **același BU sau în BU-ul părinte** al subordonatului | **Funcționează între BU-uri** |
| Acces | Subordonați direcți: Read, Write, Append, Append To (verifică lista exactă). Niveluri mai jos: **Read-only**. Limitat de **Depth** | Pozițiile superioare pe calea directă au acces similar asupra înregistrărilor deținute de pozițiile inferioare |
| Precondiție | Managerul are privilegiul cel puțin la nivel **User** pe tabelă | La fel |

Se activează în PPAC → environment → Settings → *Users + permissions* → **Hierarchy security**: alegi modelul, **Depth** (implicit 3) și **tabelele** pentru care se aplică (poți exclude tabele).

### 1.9 Modernized business units (matrix data access)

Feature-ul **Record ownership across business units** (PPAC → Settings → Product → Features) permite:
- să asignezi unui utilizator **roluri din mai multe BU-uri** (rol din BU-ul *Sales* pentru un utilizator din *Recruitment*);
- ca o înregistrare să aibă un **owning business unit diferit** de BU-ul proprietarului (`owningbusinessunit` devine editabil).

Așa modelezi organizații matriciale fără să multiplici utilizatorii sau să abuzezi de sharing. Odată activat, modelul clasic (BU-ul înregistrării = BU-ul proprietarului) nu mai e garantat. Verifică efectele în documentație înainte de activare într-un environment real.

---

## 2. Setări și instalări

**Nu există instalări noi pe mașina locală.** Azi ai multe **setări de tenant și environment**.

### 2.1 Utilizatori de test în Microsoft Entra ID

**De ce:** securitatea se testează doar cu utilizatori care **nu** sunt System Administrator. Adminul vede tot și ascunde toate erorile de configurare.

În **Microsoft Entra admin center** → *Identity → Users → All users → New user → Create new user*:

| Display name | UPN | Rol în lab | BU | Manager |
|---|---|---|---|---|
| Ana Recruiter | `ana.recruiter@<tenant>.onmicrosoft.com` | RCM Recruiter | Recruitment IT | Dan Teamlead |
| Bogdan Recruiter | `bogdan.recruiter@<tenant>.onmicrosoft.com` | RCM Recruiter | Recruitment IT | Dan Teamlead |
| Dan Teamlead | `dan.teamlead@<tenant>.onmicrosoft.com` | RCM Recruiter | Recruitment IT | Carmen |
| Carmen SalesManager | `carmen.salesmgr@<tenant>.onmicrosoft.com` | RCM Sales Manager | Recruitment | — |

Setează *Usage location* (ex. Romania), necesar pentru asignarea licențelor. Notează parolele temporare.

Grup de securitate: *Groups → New group* → Type **Security**, nume `RCM Recruiters`, membri: Ana, Bogdan, Dan.

Alternativ, cu Microsoft Graph PowerShell:

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
Connect-MgGraph -Scopes "User.ReadWrite.All","Group.ReadWrite.All"
$pwd = @{ Password = "Temp#Pass2026!"; ForceChangePasswordNextSignIn = $true }
New-MgUser -DisplayName "Ana Recruiter" -UserPrincipalName "ana.recruiter@<tenant>.onmicrosoft.com" `
  -MailNickname "ana.recruiter" -AccountEnabled -PasswordProfile $pwd -UsageLocation "RO"
```

### 2.2 Licențe

Utilizatorii au nevoie de o licență care le permite accesul la environment. Pentru un **Developer environment**, variantele uzuale sunt (verifică în documentația curentă despre accesul la Developer environments):
1. Fiecare utilizator de test se înscrie în **Power Apps Developer Plan** cu contul lui (login InPrivate pe pagina planului).
2. Administratorul asignează din **Microsoft 365 admin center** → *Billing → Licenses* o licență disponibilă în tenant (ex. Power Apps Developer Plan, dacă apare ca licență asignabilă, sau un **trial Power Apps Premium**).

**Verificare:** în M365 admin center → *Users → Active users* → utilizatorul → *Licenses and apps*.

### 2.3 Adăugarea utilizatorilor în environment

PPAC → *Environments* → `RCM-DEV` → *Settings* → *Users + permissions* → **Users** → **+ Add user** → caută utilizatorul → alege BU și roluri.

**De ce manual:** utilizatorii se sincronizează automat la prima accesare, dar adăugarea explicită îi creează imediat și îți permite să le asignezi BU și roluri înainte de primul login. Dacă environment-ul are un **security group**, doar membrii grupului pot fi adăugați.

**Verificare:** utilizatorul apare în listă ca *Enabled*. Dacă apare ca *Disabled* sau lipsește → licență lipsă sau nu e în security group.

### 2.4 Setări de environment folosite azi

| Setare | Unde | De ce |
|---|---|---|
| Business units | Settings → Users + permissions → Business units | Structura organizațională |
| Security roles | Settings → Users + permissions → Security roles | Editorul modern de roluri |
| Teams | Settings → Users + permissions → Teams | Owner/access/Entra group teams |
| Column security profiles | Settings → Users + permissions → Column security profiles (sau din soluție) | Field security |
| **Hierarchy security** | Settings → Users + permissions → Hierarchy security | Manager/position model, depth, tabele |
| **Record ownership across business units** | Settings → Product → Features | Modernized BU (opțional azi, cu atenție) |
| *Access teams* pe tabelă | Table properties → Advanced options → *Have an access team* (denumirea poate varia) | Necesar pentru access team templates |
| Auditing | Settings → Audit and logs | Să vezi cine a modificat ce în timpul testelor |

---

## 3. Laborator pas cu pas (150 min)

### Pasul 1 — Business units (10 min)

Settings → Business units → New:
1. `Recruitment` (parent: root BU).
2. `Recruitment IT` (parent: `Recruitment`).
3. `Sales` (parent: root BU).

### Pasul 2 — Rolul `RCM Recruiter` (25 min)

Settings → Security roles → **+ New role** (în root BU), nume `RCM Recruiter`. Recomandare: pornește dintr-o **copie a rolului App Opener** (*Copy* pe rolul existent), ca să ai privilegiile minime de sistem pentru aplicație (verifică denumirea rolului în environment). Alternativ, asignezi utilizatorilor și *Basic User*, pe lângă rolul custom. *Member's privilege inheritance*: **Direct User (Basic) access level and Team privileges**.

Privilegii pe tabelele custom (tab *Custom Entities* în editorul clasic sau filtrul pe tabele în editorul modern):

| Tabelă | Create | Read | Write | Delete | Append | Append To | Assign | Share |
|---|---|---|---|---|---|---|---|---|
| `rcm_candidate` | User | **User** | User | None | User | User | User | User |
| `rcm_application` | User | User | User | None | User | User | User | User |
| `rcm_jobopening` | None | **Organization** | None | None | None | Organization | None | None |
| `rcm_approvalrequest` | User | User | User | None | User | None | None | None |
| `rcm_skill` (org-owned) | None | Organization | None | None | None | Organization | — | — |
| `rcm_commercialoffer` | None | None | None | None | None | None | None | None |
| `account` | None | Organization | None | None | None | Organization | None | None |

> De ce **Read = User** pe candidat: vrem să demonstrăm că Ana nu vede candidații lui Bogdan până când nu intervin teams, sharing sau hierarchy. Într-un proiect real ai alege probabil Business Unit.

> De ce *Append To* pe `rcm_jobopening`: recruiterul leagă aplicații de posturi pe care nu le deține.

### Pasul 3 — Rolurile `RCM Sales Manager` și `RCM Administrator` (15 min)

**`RCM Sales Manager`** (copie din `RCM Recruiter`, apoi modifici):

| Tabelă | Create | Read | Write | Delete | Append | Append To | Assign | Share |
|---|---|---|---|---|---|---|---|---|
| `rcm_candidate` | Parent: Child BU | Parent: Child BU | Parent: Child BU | None | Parent: Child BU | Parent: Child BU | Parent: Child BU | Parent: Child BU |
| `rcm_application` | Parent: Child BU | Parent: Child BU | Parent: Child BU | None | Parent: Child BU | Parent: Child BU | Parent: Child BU | Parent: Child BU |
| `rcm_jobopening` | Parent: Child BU | Organization | Parent: Child BU | None | Parent: Child BU | Organization | Parent: Child BU | None |
| `rcm_approvalrequest` | Parent: Child BU | Parent: Child BU | Parent: Child BU | None | Parent: Child BU | Parent: Child BU | None | None |
| `rcm_commercialoffer` | Parent: Child BU | Parent: Child BU | Parent: Child BU | User | Parent: Child BU | Parent: Child BU | Parent: Child BU | Parent: Child BU |

**`RCM Administrator`**: **Organization** pe toate privilegiile (inclusiv Delete) pentru toate tabelele `rcm_*`, Read Organization pe `account`/`contact`. Nu îi dai privilegii de customizare. Administratorul de business ≠ System Administrator.

**Adaugă rolurile în soluție:** în soluția `Recruitment CRM` → *Add existing → Security role* → cele 3 roluri. Rolurile sunt componente de soluție și se transportă în `RCM-TEST`.

### Pasul 4 — Acces la aplicație (5 min)

maker portal → *Apps* → `Recruitment CRM` → **⋮ → Share** → selectează rolurile `RCM Recruiter`, `RCM Sales Manager`, `RCM Administrator`. (Echivalent în app designer: setările de partajare ale aplicației.)

**De ce:** o aplicație model-driven este vizibilă doar pentru utilizatorii care au cel puțin un rol asociat aplicației (sau System Administrator/Customizer).

### Pasul 5 — Asignează BU și roluri utilizatorilor (10 min)

Settings → Users → pentru fiecare utilizator:
1. *Change business unit* → BU din tabelul de la 2.1 (rolurile se pot pierde la schimbare, deci asignează rolurile **după** schimbarea BU-ului).
2. *Manage security roles* → rolul din tabel (din BU-ul utilizatorului).
3. Setează **Manager**: Ana și Bogdan → Dan; Dan → Carmen. Din PPAC → user → *Manager*, sau din formularul utilizatorului (*Advanced settings → Users*). Câmpul *Manager* se poate sincroniza din Entra ID dacă e setat acolo.

### Pasul 6 — Date de test cu proprietari diferiți (10 min)

Ca admin (sau login ca fiecare recruiter), creează:
- 2 candidați deținuți de **Ana** (*Ana-Cand-1*, *Ana-Cand-2*);
- 2 candidați deținuți de **Bogdan** (*Bogdan-Cand-1*, *Bogdan-Cand-2*);
- 1 candidat deținut de **Carmen** (*Carmen-Cand-1*).

Ca admin poți crea și apoi **Assign** către fiecare utilizator. Observă că aplicațiile (copii *Parental*) se reasignează odată cu candidatul.

### Pasul 7 — Test de bază (record ownership) (15 min)

Deschide o fereastră **InPrivate** pentru fiecare utilizator (sau profiluri Edge separate) și intră în aplicație (`main.aspx?appname=rcm_RecruitmentCRM`).

| Utilizator | Ce trebuie să vadă în *Active Candidates* |
|---|---|
| Ana | Doar Ana-Cand-1, Ana-Cand-2 |
| Bogdan | Doar Bogdan-Cand-* |
| Dan | Doar ce deține el (încă nimic — hierarchy vine la Pasul 11) |
| Carmen | Toți candidații din *Recruitment* + *Recruitment IT* (Parent: Child BU) |

Încearcă, ca Ana, să ștergi un candidat → butonul *Delete* lipsește sau dă eroare (Delete = None).

### Pasul 8 — Owner team și Entra ID group team (15 min)

**Owner team:** Settings → Teams → New:
- Name `Recruitment IT Owners`, BU `Recruitment IT`, Team type **Owner**, membri: Ana, Bogdan; rol: `RCM Recruiter`.
- Ca admin, **Assign** *Bogdan-Cand-2* către echipa `Recruitment IT Owners`.
- Ana vede acum *Bogdan-Cand-2*: nivelul User include înregistrările deținute de echipele din care face parte.

**Entra ID group team:** Settings → Teams → New:
- Name `RCM Recruiters (Entra)`, BU `Recruitment IT`, Team type **Microsoft Entra ID Security Group**, grupul `RCM Recruiters`, Membership type *Members and guests*; rol: `RCM Recruiter`.
- Test: elimină rolul direct al lui Dan (lasă-l doar în grupul Entra), fă logout/login cu Dan → are în continuare acces la aplicație prin rolul echipei. Membership-ul se actualizează la login; poate dura câteva minute.

> Discuție: cu *Member's privilege inheritance* = *Team privileges only*, Dan ar avea privilegiile doar pentru înregistrările echipei. N-ar putea crea candidați deținuți de el. De aceea am setat *Direct User (Basic) access level and Team privileges*.

### Pasul 9 — Sharing și access team (15 min)

**Sharing:** ca Ana, deschide *Ana-Cand-1* → **Share** → adaugă Bogdan cu **Read** (fără Write). Ca Bogdan: vede *Ana-Cand-1*, dar nu îl poate modifica.

**Access team:**
1. Tabela `rcm_candidate` → Properties → activează *access teams* (opțiunea din Advanced options).
2. Settings → *Access team templates* (în setările clasice: *Advanced settings → Security → Access Team Templates*) → New: Name `Interview Panel`, Entity `Candidate`, Access rights: Read, Write.
3. Pe main form Candidate → adaugă un subgrid: Table *Users*, relația bazată pe template (*Interview Panel*), View *Associated Record Team Members*. Publică.
4. Ca admin, pe *Bogdan-Cand-1* adaugă-l pe Dan în subgrid-ul *Interview Panel*. Dan vede și poate edita *Bogdan-Cand-1*.

### Pasul 10 — Column-level security pe `rcm_salarymax` (15 min)

1. Tabela `rcm_jobopening` → coloana `rcm_salarymax` → *Advanced options* → **Enable column security** → Save. (Coloana `rcm_salarymax_base` este gestionată automat — verifică comportamentul.)
2. Soluția `Recruitment CRM` → *New → More → Security → Column security profile* (sau Settings → Column security profiles): Name `RCM Salary Access`.
3. În profil → *Column permissions* → `rcm_salarymax` → Read: **Allowed**, Update: **Allowed**, Create: **Allowed**.
4. *Users* → adaugă Carmen. (Opțional: *Teams* → o echipă *Sales Managers*.)
5. Test:
   - Ana deschide un post → *Salary Max* apare mascat (cu lacăt), nu poate fi editat.
   - Carmen vede și editează valoarea.
   - În Web API (Ziua 5), Ana primește coloana `null` chiar dacă o cere în `$select`.

### Pasul 11 — Hierarchy security (manager) (15 min)

1. Settings → Users + permissions → **Hierarchy security** → *Enable Hierarchy Modeling* → model **Manager Hierarchy**, **Depth** = 3.
2. La tabele, asigură-te că `Candidate` și `Application` **nu** sunt excluse. Save.
3. Test ca Dan (manager direct al Anei și al lui Bogdan, rol `RCM Recruiter` cu Read = User):
   - Dan vede toți candidații Anei și ai lui Bogdan și îi poate modifica (subordonați direcți).
4. Test ca Carmen: ea are deja Parent: Child BU, deci vede oricum totul din Recruitment. Pentru a izola efectul ierarhiei, schimbă temporar rolul lui Carmen în `RCM Recruiter`. Carmen ar trebui să vadă înregistrările Anei/lui Bogdan **read-only** (nivelul 2 în ierarhie) și pe ale lui Dan cu drept de editare (subordonat direct). Revino apoi la `RCM Sales Manager`.

> Precondiție: Dan este în același BU cu subordonații (Recruitment IT), iar Carmen în BU-ul părinte (Recruitment). Ambele respectă regula „același BU sau BU părinte” a manager hierarchy.

### Pasul 12 — (Opțional, cu atenție) Modernized business units (5 min de citit, 10 min de test)

> Activează doar în `RCM-DEV`. Este o schimbare de comportament la nivel de environment.

1. PPAC → `RCM-DEV` → Settings → Product → Features → **Record ownership across business units** → On.
2. Users → Carmen → *Manage security roles* → alege BU-ul **Sales** din dropdown → asignează `RCM Sales Manager` și în contextul BU-ului Sales.
3. Creează o ofertă comercială și setează *Owning Business Unit* = Sales (coloana devine editabilă pe formular dacă o adaugi). Carmen o vede prin rolul din BU-ul Sales, deși ea aparține BU-ului Recruitment.

### Pasul 13 — Sync și commit (5 min)

```powershell
cd c:\roweb\DynamicGit\Learn
pac org who
pac solution sync --solution-folder src/solutions/RecruitmentCRM
git add src/solutions
git commit -m "Ziua 4: roluri RCM, column security profile, access team template"
```

> BU-urile, utilizatorii, echipele, sharing-ul și setările de hierarchy **nu** sunt componente de soluție: sunt date/configurare de environment. Le documentezi în `scripts/` sau le configurezi prin script/Configuration Migration Tool în fiecare environment. Rolurile, field security profiles (fără membri) și access team templates **sunt** componente de soluție. Notă: verifică dacă templates sunt transportabile prin soluție în versiunea ta — istoric nu erau.

---

## 4. Testare și verificare (60 min)

### 4.1 Matricea de acceptanță

- [ ] Ana vede doar candidații proprii + cei deținuți de echipa ei + cei partajați cu ea. *Verifică în InPrivate, vederea All Candidates.*
- [ ] Ana nu poate șterge candidați (Delete = None).
- [ ] Bogdan vede *Ana-Cand-1* read-only după share.
- [ ] Dan vede și editează candidații Anei și ai lui Bogdan (hierarchy, direct reports).
- [ ] Carmen (Sales Manager) vede toți candidații din *Recruitment* și *Recruitment IT*; nu vede candidați creați într-un BU frate (creează unul în *Sales* ca admin și verifică; testează **înainte** de Pasul 12, care îi dă lui Carmen un rol și în BU-ul Sales).
- [ ] Ana vede `rcm_salarymax` mascat; Carmen îl vede și îl editează.
- [ ] Utilizatorii fără rolurile RCM nu văd aplicația *Recruitment CRM* în lista de aplicații.
- [ ] Membrii grupului Entra `RCM Recruiters` primesc acces fără rol asignat direct.
- [ ] Access team: Dan are acces la *Bogdan-Cand-1* după ce a fost adăugat în *Interview Panel*.
- [ ] Rolurile și profilul de column security sunt în soluție; soluția e sincronizată și commit-uită.
- [ ] Poți folosi funcția **Check access** pe o înregistrare (dacă e disponibilă în meniul formularului — verifică) ca să explici de ce un utilizator are acces (rol, share, team, hierarchy).
- [ ] [Testul zilei](../teste/ziua-04-test.md) ≥ 80%.

### 4.2 Diagnostic sistematic când un utilizator „nu vede” ceva

```
1. Utilizatorul e Enabled în environment? (licență, security group)
2. Are un rol asociat aplicației?
3. Rolul are Read pe tabelă? La ce depth?
4. Cine e owner-ul înregistrării și în ce BU? (owningbusinessunit)
5. E membru într-o echipă care deține/are share pe înregistrare?
6. Hierarchy security activat pentru tabelă? Managerul e setat? BU compatibil?
7. Coloana e securizată? Are profil?
8. Cache: logout/login, InPrivate nou
```

---

## 5. Capcane frecvente și troubleshooting

| Simptom | Cauză | Rezolvare |
|---|---|---|
| Utilizatorul nu apare la *Add user* | Fără licență, nu e în security group-ul environment-ului sau sync întârziat | Verifică licența; așteaptă câteva minute; adaugă în grup |
| „You do not have permission to access these records” la deschiderea aplicației | Lipsesc privilegiile minime de sistem (ex. Read pe tabelele de sistem folosite de UI) | Pornește rolul din App Opener sau adaugă Basic User |
| Aplicația nu apare în lista utilizatorului | Rolul nu e asociat aplicației | *Share* pe aplicație cu rolul |
| După schimbarea BU-ului, utilizatorul nu mai are acces | Rolurile au fost eliminate la schimbarea BU | Reasignează rolurile după mutare |
| Share nu funcționează | Destinatarul nu are privilegiul respectiv nici măcar la nivel User | Adaugă privilegiul (minim User) în rolul lui |
| Hierarchy nu dă acces managerului | Managerul nu are Read minim User, tabela e exclusă sau managerul e într-un BU fără legătură | Corectează rolul, setările de hierarchy, BU-urile |
| Ana nu poate crea aplicație pentru un candidat al echipei | Lipsă *Append To* pe candidat sau *Append* pe aplicație | Adaugă privilegiile Append/Append To |
| Membrul unui Entra group team nu poate crea înregistrări proprii | Rolul echipei are *Team privileges only* | Setează *Direct User (Basic) access level and Team privileges* |
| Admin-ul vede coloana securizată, deci „merge” | System Administrator vede mereu coloanele securizate | Testează **doar** cu utilizatori non-admin |
| Coloana securizată apare goală în flow | Flow-ul rulează cu identitatea unui utilizator fără profil | Asignează profilul identității conexiunii (sau application user-ului) |
| Prea multe share-uri, performanță slabă | Model de securitate bazat pe sharing | Reproiectează cu BU/teams/hierarchy/modernized BU |

---

## 6. Extensii opționale (dacă rămâne timp)

1. **Position hierarchy**: creează pozițiile *Head of Recruitment* → *Team Lead* → *Recruiter*, asignează utilizatorii și comută modelul. Observă că funcționează și între BU-uri.
2. **Script de configurare** `scripts/assign-roles.ps1` folosind `pac admin assign-user` (verifică sintaxa cu `pac admin assign-user --help`) ca să automatizezi asignarea rolurilor în `RCM-TEST`.
3. **Audit**: activează auditul pe `rcm_candidate` și vezi istoricul schimbărilor făcute de Dan prin hierarchy.
4. **Rolul `RCM Integration`** (pregătire pentru Ziua 5) — dacă vrei least privilege strict pentru application user, în locul lui `RCM Administrator`.
5. Citește despre **Environment security groups** și **Managed Environments → sharing limits** (limitarea partajării aplicațiilor canvas).

---

## 7. Sumar — ce trebuie reținut

- Straturi: Entra ID → licență → environment (security group) → **security roles** → record-level (ownership, BU, teams, sharing, hierarchy) → **column-level**.
- Rolurile sunt **cumulative** (uniune, cel mai mare depth câștigă); nu există deny.
- Privilegii: Create, Read, Write, Delete, **Append** (pe copil), **Append To** (pe părinte), Assign, Share.
- Depth: **User** (proprii + echipele mele + partajate) → **Business Unit** → **Parent: Child BU** → **Organization**. Tabelele organization-owned au doar None/Organization.
- Fiecare utilizator aparține unui singur BU; schimbarea BU-ului poate elimina rolurile.
- **Owner team** deține înregistrări și are roluri; **access team** nu are roluri, oferă acces per înregistrare prin template; **Entra ID group team** = membership gestionat în Entra.
- *Member's privilege inheritance*: *Team privileges only* vs *Direct User (Basic) access level and Team privileges*.
- **Sharing/access teams nu depășesc rolul**: utilizatorul are nevoie de privilegiu cel puțin la nivel User. Sharing excesiv = probleme de performanță (POA).
- Assign/share se propagă prin relațiile **Parental**.
- **Column-level security**: enable pe coloană + field security profile (Read/Update/Create) asignat utilizatorilor/echipelor; se aplică în UI, API și SDK; **System Administrator vede mereu tot**.
- **Manager hierarchy**: bazat pe câmpul Manager; manager în același BU sau BU părinte; subordonați direcți = read/write, indirecți = read-only; limitat de Depth; managerul are nevoie de privilegiul minim User.
- **Position hierarchy**: funcționează între BU-uri.
- **Modernized BU** (*Record ownership across business units*): roluri din mai multe BU-uri pentru același utilizator, owning BU independent de owner → matrix data access.
- Aplicațiile model-driven sunt partajate prin **security roles**. Form-level security nu este securitate de date.
- Rolurile, column security profiles și aplicațiile sunt componente de soluție; **BU-urile, utilizatorii, echipele și share-urile nu sunt**.
