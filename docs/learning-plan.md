# **Plan de învățare AB-400 — Power Platform Developer**

C# / JavaScript avansat

Dynamics începător–intermediar

# **30 de zile · 165 de ore · 6 săptămâni**

5 zile pe săptămână, 5,5 ore pe zi

Pentru profilul tău, aș schimba semnificativ abordarea: **nu vei învăța programare, ci modul în care Microsoft Power Platform execută, securizează, extinde și livrează codul tău.**

Vei folosi C# pentru plugins și Custom APIs, JavaScript/TypeScript pentru client scripting și PCF, iar Azure pentru integrare. Vom dedica mai puțin timp funcționalităților low-code elementare și mai mult arhitecturii și dezvoltării.

## **Proiectul practic pe care îl construiești**

## **Recruitment CRM & Approval Platform**

O aplicație Dynamics 365 / Dataverse pentru gestionarea clienților, candidaților, oportunităților și aprobărilor comerciale.

La final vei avea o soluție cu logică server-side, UI custom, integrări, automatizări, deployment și o componentă AI.

**Structura zilnică:** 90 de minute Microsoft Learn și documentație, 150 de minute implementare, 60 de minute testare și întrebări de examen, 30 de minute recapitulare.

## **Cele 5 trasee oficiale Microsoft Learn**

Microsoft a publicat trasee dedicate noii programe AB-400. Acestea sunt baza planului, completate cu laboratoare practice.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://learn.microsoft.com\&sz=32)

Microsoft Learn+1



**1**

Extend Dataverse with code and Azure compute

Plugins, Custom APIs, Dataverse SDK, Azure Functions

**2**

Build professional Power Apps experiences

JavaScript, PCF, code apps, deployment

**3**

Build automation and agent integrations

Cloud flows, Copilot Studio, Microsoft Foundry

**4**

Integrate Dataverse with services and external data

Webhooks, events, sync, custom connectors

**5**

Design and deliver secure Power Platform solutions

Arhitectură, securitate, ALM și CI/CD

Primele două linkuri duc direct la trasee; celelalte trei duc la pagina oficială AB-400, unde sunt listate traseele respective.

## **Săptămâna 1 — Dataverse, model-driven apps și securitate**

**Obiectiv:** să înțelegi ce oferă platforma înainte să începi să o extinzi cu cod.

ZIUA 1

**Setup și arhitectură Power Platform**

Get started with Microsoft Power Platform development

**Laborator:** Configurează un developer environment, instalează PAC CLI, creează o soluție unmanaged cu publisher propriu și un repository Git.

Te poți conecta cu PAC CLI, poți exporta soluția și poți explica diferența dintre environment, solution și publisher.

ZIUA 2

**Modelarea datelor în Dataverse**

Dataverse: tables, columns, relationships, choices, alternate keys

**Laborator:** Creează tabelele Candidate, Job Opening, Application și Approval Request, cu relații 1:N și N:N unde sunt justificate.

Poți crea, modifica și interoga înregistrări și explici când folosești standard, custom, virtual sau elastic tables.

ZIUA 3

**Model-driven apps și Power Fx**

Model-driven app designer, forms, views, commands

**Laborator:** Construiește Recruitment CRM, cu formulare, views, sitemap, business rules și o comandă simplă Power Fx.

Poți crea un candidat și o aplicație pentru un job exclusiv din UI.

ZIUA 4

**Security model**

Dataverse security model

**Laborator:** Definește rolurile Recruiter, Sales Manager și Administrator. Testează record ownership, sharing, teams și business units.

Un recruiter vede doar datele permise, iar managerul poate accesa datele echipei conform configurației.

ZIUA 5

**Dataverse Web API și OAuth**

Use the Dataverse Web API

**Laborator:** Folosește Postman sau C# HttpClient pentru CRUD, $select, $filter, $expand și paginare; testează autentificarea prin Entra ID.

Poți realiza operații CRUD autentificate și explici diferența dintre user-delegated și app-only authentication.

## **Săptămâna 2 — Plugins C#, Custom APIs și SDK**

**Obiectiv:** să devii confortabil cu extensibilitatea server-side Dataverse.

ZIUA 6

**Event execution pipeline**

Event framework

**Laborator:** Implementează un plugin care validează discountul unei oportunități. Înregistrează-l în PreOperation și compară cu PreValidation și PostOperation.

Poți descrie stages, transactions, depth, filtering attributes și sync/async.

ZIUA 7

**Plugin execution context și images**

Understand the execution context

**Laborator:** Extinde pluginul pentru a compara valorile vechi și noi folosind PreImage și PostImage. Adaugă tracing și tratarea erorilor.

Pluginul detectează modificările relevante fără retrieve-uri inutile.

ZIUA 8

**Dataverse SDK și Organization Service**

Organization Service

**Laborator:** Scrie un serviciu C# care citește și actualizează candidați, folosește QueryExpression și FetchXML și tratează paginarea.

Poți compara Organization Service cu Web API și demonstra ambele abordări.

ZIUA 9

**Custom API**

Create and use Custom APIs

**Laborator:** Creează API-ul ApproveApplication cu input ApplicationId și output ApprovalStatus. Implementează logica în C#.

Custom API poate fi invocat dintr-un client extern și întoarce rezultatul corect.

ZIUA 10

**Plugin debugging și performanță**

Debug a plug-in

**Laborator:** Folosește Plugin Trace Log și profiler. Simulează excepții, recursivitate și operații costisitoare.

Poți diagnostica un plugin defect, explica limitele sandbox și evita recursivitatea.

## **Săptămâna 3 — JavaScript, PCF și Power Apps code apps**

**Obiectiv:** să implementezi interfețe personalizate, nu doar formulare standard.

ZIUA 11

**Model-driven Client API**

Apply client-side logic in model-driven Power Apps

**Laborator:** Adaugă scripturi OnLoad, OnChange și OnSave. Afișează notificări și controlează vizibilitatea câmpurilor.

Folosești formContext corect și nu depinzi de API-uri client depreciate.

ZIUA 12

**Web API din JavaScript și commands**

Xrm.WebApi reference

**Laborator:** Implementează o comandă pentru verificarea aplicațiilor unui candidat și un dialog de confirmare pentru aprobare.

Operațiile sunt asincrone, cu error handling, iar butoanele au comportament corect.

ZIUA 13

**PCF lifecycle și manifest**

Power Apps component framework

**Laborator:** Creează un control PCF TypeScript pentru afișarea scorului unui candidat. Explorează init, updateView, getOutputs și destroy.

Controlul se construiește local și actualizează valoarea asociată.

ZIUA 14

**PCF packaging și deployment**

Implement PCF controls using TypeScript

**Laborator:** Adaugă validare, accesibilitate și tratarea stărilor de încărcare. Împachetează și instalează componenta în soluție.

Controlul este vizibil și funcțional într-un formular Dataverse.

ZIUA 15

**Power Apps code apps**

Build Dataverse experiences with Power Apps code apps

**Laborator:** Construiește o aplicație React/TypeScript care listează candidați, actualizează statusuri și execută o acțiune Dataverse.

Aplicația folosește conexiuni Power Platform și nu conține secrete hardcodate.

## **Săptămâna 4 — Power Automate, Azure și integrări**

**Obiectiv:** să construiești procese automate și integrări robuste cu sisteme externe.

ZIUA 16

**Power Automate avansat**

Power Automate documentation

**Laborator:** Creează un flow de aprobare a candidaților, cu expresii, condiții, trigger filters și scope-uri pentru tratarea erorilor.

Flow-ul procesează aprobări și respingeri, iar execuțiile eșuate sunt înregistrate.

ZIUA 17

**Child flows, retries și service principals**

Create child flows

**Laborator:** Extrage logica reutilizabilă într-un child flow. Configurează retry policies și testează autentificarea Dataverse prin service principal.

Poți explica diferențele dintre identitatea utilizatorului și cea a aplicației.

ZIUA 18

**Azure Functions și Managed Identity**

Azure Functions overview

**Laborator:** Creează o Azure Function care primește un candidat și simulează verificarea într-un sistem extern. Adaugă un timer trigger și autentificare securizată.

Funcția poate fi invocată, iar autentificarea nu depinde de secrete introduse în cod.

ZIUA 19

**Dataverse events, webhooks și Service Bus**

Azure integration with Dataverse

**Laborator:** Publică un eveniment la schimbarea statusului unui candidat. Consumă-l printr-un webhook sau Azure Service Bus.

Evenimentul ajunge la consumator; poți explica retry, duplicate delivery și idempotency.

ZIUA 20

**Change Tracking, Upsert și Custom Connectors**

Custom connectors overview

**Laborator:** Creează un API extern OpenAPI, construiește un custom connector și sincronizează date folosind alternate keys și Upsert.

Reexecutarea sincronizării nu produce duplicate, iar connectorul poate fi consumat dintr-un flow.

## **Săptămâna 5 — ALM, Copilot Studio și Microsoft Foundry**

**Obiectiv:** să poți livra soluția într-un mediu real și să integrezi funcționalitățile AI introduse în AB-400.

ZIUA 21

**Solutions și ALM**

Application lifecycle management

**Laborator:** Organizează componentele în solutions, adaugă environment variables și connection references. Testează solution layering și dependencies.

Poți exporta o soluție managed și explici cum se actualizează sau dezinstalează.

ZIUA 22

**Power Platform CLI și CI/CD**

Power Platform CLI

**Laborator:** Configurează un pipeline Azure DevOps sau GitHub Actions pentru export, unpack, build și import într-un al doilea mediu.

Deploymentul este repetabil fără operații manuale de configurare a componentelor.

ZIUA 23

**Copilot Studio și agenți**

Microsoft Copilot Studio

**Laborator:** Construiește un agent care răspunde la întrebări despre candidați și folosește un tool controlat pentru a consulta Dataverse.

Agentul poate răspunde pe baza datelor autorizate, fără a modifica înregistrări nepermis.

ZIUA 24

**Microsoft Foundry și MCP**

Microsoft Foundry documentation

**Laborator:** Construiește un agent demonstrativ și un MCP server minimal, cu un tool read-only pentru căutarea candidaților. Explorează integrarea cu Copilot Studio.

Poți explica autentificarea, autorizarea toolurilor și diferența dintre Copilot Studio și Foundry.

ZIUA 25

**Code apps deployment, monitoring și securitate**

Deploy and operate secure Power Apps code apps

**Laborator:** Publică aplicația React, configurează CSP, instrumentează monitorizarea și testează performanța și erorile.

Poți investiga o problemă folosind Monitor, browser DevTools și Application Insights.

## **Săptămâna 6 — Recapitulare, scenarii și simulări AB-400**

**Obiectiv:** să transformi experiența practică în capacitatea de a răspunde la întrebările de arhitectură și implementare din examen.

ZIUA 26

**Arhitectură și securitate**

AB-400 Study Guide

**Laborator:** Rezolvă 10 scenarii de alegere între plugin, flow, client script, Custom API și Azure Function. Reconfigurează rolurile de securitate fără tutorial.

Minimum 8/10 decizii justificate corect.

ZIUA 27

**Plugins, SDK și integrare**

Dataverse Developer Documentation

**Laborator:** Refă un plugin și un Custom API de la zero. Simulează un API throttling error și implementează retry corespunzător.

Poți implementa și depana componentele fără instrucțiuni pas cu pas.

ZIUA 28

**PCF, code apps, flows și agenți**

Build professional Power Apps experiences

**Laborator:** Recreează un control PCF simplu, conectează o code app la Dataverse și explică un scenariu cu un agent Copilot Studio.

Poți demonstra funcționarea componentelor și explica lifecycle-ul fiecăreia.

ZIUA 29

**Simulare examen și analiză**

AB-400 Practice Assessment

**Laborator:** Susține evaluarea oficială disponibilă prin AI Skills Navigator. Notează întrebările greșite și recitește documentația corespunzătoare.

Țintă de pregătire: minimum 85% la simulare; identifici trei domenii de îmbunătățit.

ZIUA 30

**Simulare finală și verificarea proiectului**

Official AB-400 skills measured

**Laborator:** Susține încă o evaluare, parcurge toate obiectivele din programa oficială și demonstrează proiectul cap-coadă.

Minimum 85% la simulare și toate funcționalitățile esențiale demonstrate.

## **Cum aș distribui efectiv cele 165 de ore**

0 h8 h16 h24 h32 hDataverse & securitatePlugins & APIsJavaScript, PCF & code appsFlows & AzureALM & AIRecapitulare & examen

Distribuție recomandată, nu ponderi oficiale de examen.

Aceasta este distribuția calendaristică. În practică, în săptămâna a șasea vei reveni mai ales asupra subiectelor unde ai avut dificultăți.

## **Evaluarea progresului**

**Checklist de progres**

0/6 etape

Săptămâna 1

CRM funcțional, Dataverse și securitate

Săptămâna 2

Plugins C# și Custom API

Săptămâna 3

PCF, JavaScript și code app

Săptămâna 4

Automatizări și integrări externe

Săptămâna 5

Deployment, monitoring și agent AI

Săptămâna 6

Simulări și proiect complet

&#x20;Copiază progresul

## **Trei recomandări pentru profilul tău**

1. **Nu petrece prea mult timp în UI designer.** Este important să înțelegi model-driven apps, dar avantajul tău competitiv este dezvoltarea componentelor care nu pot fi implementate eficient doar prin configurare.
2. **Nu trata Dynamics ca pe o aplicație .NET obișnuită.** Înțelegerea pipeline-ului Dataverse, tranzacțiilor, limitelor platformei, securității și lifecycle-ului soluțiilor contează mai mult decât sintaxa C#.
3. **Nu ignora code apps și agenții AI.** Sunt părți importante ale noii programe AB-400, iar experiența ta de dezvoltare îți permite să le abordezi direct.

**Ținta finală:** după aceste șase săptămâni, ar trebui să poți participa la un proiect Dynamics 365 ca developer, să implementezi extensii și integrări independent și să ai o bază solidă pentru examenul AB-400.

Aș începe cu **Ziua 1 — Setup, solutions, environments și Power Platform CLI**, fără să sari peste ea: conceptele acestea sunt fundația tuturor laboratoarelor următoare.

If you want, I can:

- Detaliază planul pentru prima săptămână
- Propune un exemplu de plugin C# cu debugging
- Sugerează o provocare practică pentru PCF