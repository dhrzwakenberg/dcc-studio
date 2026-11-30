# DCC Studio

De lokale browserapp voor Drone Coding Challenge. Bedien Crazyflie-drones, bekijk sensordata, breng een kamer in kaart en schrijf Python-scripts. Gebruik de simulator om zonder Crazyradio of drone te oefenen.

## Binnen Drone Coding Challenge

Drone Coding Challenge (DCC) leert beginners programmeren met de Bitcraze Crazyflie. Buzz is de leerassistent.

| Onderdeel | Verantwoordelijkheid |
| --- | --- |
| [DCC Course](https://github.com/dhrzwakenberg/drone-coding-challenge) | Nederlandstalige lessen, opdrachten, voorbeelden, illustraties en docentmateriaal. |
| **DCC Studio** | Lokale leer- en programmeeromgeving met simulator, Python-editor en dronebesturing. |
| [DCC Buzz](https://github.com/dhrzwakenberg/dcc-buzz) | Buzz als browsercomponent, met animaties, expressies en Buzz Playground. |
| [DCC Buzz Brain](https://github.com/dhrzwakenberg/dcc-buzz-brain) | Lokale gespreks- en coachingslaag, cursuscontext en Buzz Brain Lab. |

Zie de [gedeelde DCC-standaarden](https://github.com/dhrzwakenberg/drone-coding-challenge/blob/main/instructor/DCC-STANDARDS.md) voor terminologie, stijl en ontwikkelafspraken.

Op `main` draait de Studio-basis met het paneel, de editor, waypoints en de simulator. De [integratienotities](docs/INTEGRATION.md) beschrijven de geplande koppeling met het lesmateriaal en Buzz.

## Starten met simulatie

De doelomgeving is Ubuntu 24.04 LTS met Python 3.12 en `pip` in een lokale `.venv`.
Voer deze opdrachten uit vanuit de hoofdmap van DCC Studio. Python met venv-ondersteuning is vereist.

```bash
python3.12 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m pip check
CF_NO_DEFAULT_PASSWORD=1 .venv/bin/python start_interface.py --sim --host 127.0.0.1 --no-browser
```

Open [http://127.0.0.1:8080](http://127.0.0.1:8080), tenzij in je lokale instellingen een andere
poort staat. In Windows PowerShell maak je de omgeving met `py -3.12 -m venv .venv` en gebruik je
`.\.venv\Scripts\python.exe` voor dezelfde Python-opdrachten. Zet
`$env:CF_NO_DEFAULT_PASSWORD = "1"` in de PowerShell-sessie voordat je de app start.
Gebruik Ubuntu voor de cursusuitrol. Op Windows zijn stoppen en noodstop van Python-scripts
en de afsluitcode van het paneel bekende beperkingen.

Na installatie werken de lokale app, simulator en editor offline. Het online handleidingpaneel
en het ophalen van updates hebben internet nodig. Voor een offline installatie gebruik je een
voorbereide wheelmap voor het juiste besturingssysteem en Python 3.12 met
`python -m pip install --no-index --find-links <wheelmap> -r requirements.txt`.

## Installeren op cursuslaptops

De optionele Ubuntu-installer gebruikt sudo voor systeempakketten, udev en bij `--service` ook
systemd en polkit. De desktopstarter en service starten standaard in hardwaremodus.

```bash
./install_ubuntu.sh
```

Open daarna **http://localhost:8080**. Na de eerste installatie één keer uit- en inloggen
(of herstarten), omdat je dan in de groep `plugdev` zit. Zonder die groep mag je sessie de
Crazyradio niet gebruiken. Steek de Crazyradio na de installatie opnieuw in de USB-poort.

Automatisch starten bij het opstarten van de computer (systemd):

```bash
./install_ubuntu.sh --service
systemctl status crazyflie-panel          # status
journalctl -u crazyflie-panel -f          # logboek
sudo systemctl restart crazyflie-panel    # na het wijzigen van poort of luisteradres
```

**Admin-wachtwoord.** De geïmporteerde versie heeft een gedeeld standaardwachtwoord. Stel vóór
ingebruikname een eigen wachtwoord of lokaal beheerd preset in. Met `CF_NO_DEFAULT_PASSWORD=1`
en zonder bestaand wachtwoord biedt `/admin` het instelformulier. Een preset met wachtwoordhash
heeft voorrang op een lokaal wachtwoord. Houd `admin.json` en `deploy/admin_preset.json` lokaal.

**Voor meerdere laptops met een eigen gedeeld wachtwoord:**

```bash
python3 set_admin_password.py     # één keer, op je eigen computer: maakt deploy/admin_preset.json
```
Kopieer daarna de hele map (met dat bestand erin) naar elke laptop en draai daar
`./install_ubuntu.sh --service`. Het wachtwoord staat alleen als hash in `deploy/admin_preset.json`
en geldt op elke laptop. Wijzigen kan op de admin-pagina; de nieuwe hash komt dan in dat bestand, dat je daarna naar de andere laptops kopieert. Andere sleutels in dat bestand,
zoals `"manual_url"`, gelden als standaardwaarde op elke laptop.

Wat de installatie met `--service` regelt:
- het paneel start bij het opstarten van de laptop, en de browser opent bij het inloggen;
- een icoon **DCC Studio** op het bureaublad en in het programmamenu start het paneel
  (of opent het, als het al draait);
- afsluiten kan alleen via **Admin → Paneel afsluiten** (de drones moeten dan op de grond staan).
  Gewone gebruikers mogen de service wel starten maar niet stoppen. Iemand met sudo-rechten
  kan het systeem altijd nog zelf stoppen.

### Updaten van alle laptops (git)

Gebruik `./update.sh` vanuit een schone `main` van de goedgekeurde DCC Studio-repository met
`origin` en een bestaande `.venv`. Het script werkt alleen via een fast-forward bij, installeert
de Python-afhankelijkheden en herstart zo nodig de service met sudo. Voer dit uit wanneer alle
drones zijn geland en scripts zijn gestopt. `upstream` verwijst naar de oorspronkelijke bron.

**Schoon starten.** Op Linux kan een nieuwe laptopboot instellingen, vluchten, waypoints, cache
en eigen scripts wissen. Deze instelling staat standaard aan. Zet **Schoon starten na opstarten
laptop** in Admin uit op ontwikkelmachines waar je gegevens wilt bewaren.

Test of de Crazyradio gezien wordt: `lsusb | grep -i 1915` (moet een regel geven).

## Wat zit er in het paneel

| Onderdeel | Waar |
|---|---|
| Besturing, kaart, sensoren, decks, motortest, missie | tab **Panel** |
| Python-editor met console en noodstop | tab **Scripts** |
| Waypoints bewerken | tab **Waypoints** |
| Online handleiding | knop **Handleiding** bovenin |
| Systeeminstellingen, wachtwoord, radio-adressen | knop **Admin** (`/admin`) |

### Scripts schrijven en uitvoeren

Kies in de tab **Scripts** een bestand of maak er een met **Nieuw**. `Ctrl+S` slaat op,
`Ctrl+Enter` voert uit. De uitvoer staat in de console, foutmeldingen in het rood.

- Scripts staan in `scripts/`. Er staan drie voorbeelden in (accu lezen, 5 seconden hoveren, en
  een voorbeeld dat ook zonder drone werkt).
- `import cf_script` geeft de radio-adressen uit de instellingen: `cf_script.uri("A")`.
- Gebruik `cflib` zoals in de Bitcraze-voorbeelden (`SyncCrazyflie`, `MotionCommander`).
- De Crazyradio kan maar door één programma tegelijk gebruikt worden. Is een drone verbonden
  met het paneel, dan vraagt het paneel eerst of die verbinding dicht mag. Een drone die vliegt
  houdt het script tegen.
- **Noodstop** (in de console, bovenin, of de spatiebalk) vraagt het paneel de missie en de
  handbesturing te beëindigen. Op Ubuntu beëindigt het paneel ook het scriptproces en probeert
  het na een lopend hardwarescript de drones een stopcommando te sturen.
- In simulatie (`--sim`) werken scripts die een echte drone nodig hebben niet. De voorbeelden
  melden dat netjes.

### Admin

Als er nog geen wachtwoord geldt, vraagt `/admin` om er een te kiezen van minstens 8 tekens.
Een lokaal wachtwoord wordt als scrypt-hash bewaard in `admin.json`. Na 5 foute pogingen is
inloggen een minuut geblokkeerd.

Instelbaar: handleiding-URL, radio-adres per drone (radio, kanaal, snelheid, adres), poort
en het luisteradres, scriptmap, maximale scripttijd en automatisch openen van de browser.

### Handleiding, waypoints en volledig scherm

- **Handleiding:** de knop opent een zijpaneel rechts (geen nieuw tabblad). Standaard staan daar de
  Bitcraze-tutorials. Het webadres pas je aan op de admin-pagina. Pagina's van bitcraze.io gaan via
  het paneel zelf, in een afgeschermd venster; andere sites worden direct getoond en kunnen
  weigeren om ingesloten te worden. De laptop heeft internet nodig.
- **Waypoints:** in het tabblad Waypoints pas je de route aan met een menu: punten toevoegen, X en Y typen,
  omhoog/omlaag schuiven, verwijderen, opslaan. Rechts zie je de route. Kies daarna bij Missie het patroon
  **Eigen route**. De drone vliegt de punten achter elkaar en blijft op het laatste punt hangen tot de missietijd
  om is. Punten zijn in meters vanaf de startplek (X vooruit, Y links). De oude kaarteditor staat nog achter
  de knop onderaan. De route staat in `data/route.json` en wordt bij schoon starten gewist.
- **Positie en gyroscoop:** de drone bepaalt zijn positie met de Kalman-schatter in de firmware. Die
  combineert de gyroscoop en versnellingsmeter met het Flow deck (beweging over de vloer) en de
  hoogtemeter. Alleen met de gyroscoop kan een positie niet: die geeft draaisnelheid, en na een paar
  seconden loopt een positie uit de versnelling zelf weg. Vóór opstijgen en vóór een missie wacht het paneel
  nu tot de gyroscoop en versnellingsmeter stilstaan, zet de Kalman-schatter aan, reset de positie en wacht
  tot de schatting rustig is. Drijft hij daarna toch weg: zorg voor een vloer met een patroon (geen
  effen kleur of glanzend), genoeg licht, hoogte tussen 0,2 en 3 m en een schoon Flow deck.
- **Volledig scherm:** het icoon, de browser bij het inloggen en `start_interface.py` openen het paneel
  in volledig scherm (Chrome/Chromium: F11 om te stoppen; Firefox kioskmodus: Alt+F4 sluit het
  venster). Uitzetten kan op de admin-pagina. De knop ⛶ rechtsboven schakelt volledig scherm.

### Veiligheid van het paneel

- Gebruik `127.0.0.1`. DCC Studio is bedoeld voor vertrouwde lokale gebruikers. Host- en
  Origin-controles beperken toegang vanuit andere websites. Het admin-wachtwoord beschermt
  alleen beheertaken. Besturing en uitvoering van Python-scripts zijn bereikbaar voor clients die
  de app mogen benaderen. Scripts draaien met de rechten van het DCC Studio-proces.

---

## Kamer in kaart brengen

Eén of meer Crazyflies (met Flow deck v2 en Multi-ranger deck) vliegen zelf door een
kamer en maken er een plattegrond van. Elke drone vliegt op zijn eigen hoogte en in
zijn eigen strook van de kamer. Na de vlucht krijg je een kaart, exportbestanden en
een verslag.

### In zes stappen

(Op Ubuntu: zie hierboven. Voor Windows gelden de `.bat`-bestanden.)

1. **Installeren.** Gebruik Python 3.12. Op Windows heeft de Crazyradio
   een USB-driver nodig: installeer die één keer met Zadig (zie de Bitcraze-handleiding
   "Crazyradio on Windows").
2. **Proberen zonder drones.** Dubbelklik `start_simulatie.bat`. De eerste keer worden de
   Python-pakketten geïnstalleerd. De browser opent vanzelf. Druk op **Start** en kijk hoe
   twee nepdrones de nepkamer in kaart brengen.
3. **Instellen.** Dubbelklik `start.bat` (echte drones) en klik rechtsboven op
   **Instellingen**. Vul in:
   - de lengte en breedte van de kamer
   - per drone het radio-adres, de vlieghoogte en de startplek. Meet de startplek vanaf de
     hoek linksonder van de kamer (x langs de lengte, y langs de breedte).
4. **Zoeken en testen.** Zet de drones aan. De interface zoekt bij het opstarten zelf
   naar drones en laat zien welke gevonden zijn. Klik **Zoeken, verbinden en motortest**:
   alle gevonden drones worden verbonden, gecontroleerd, en daarna draaien bij elke drone
   de motoren één voor één kort. Een nieuwe drone die nog niet in de instellingen staat,
   voeg je toe met **Toevoegen**. Zonder interface: dubbelklik `zoek_en_test.bat`.
5. **Klaarzetten.** Zet elke drone plat op zijn startplek met de neus in de x-richting
   (of de richting die je bij "Richting" invulde). Zet de drones aan.
6. **Starten.** Druk op **Start**. De rest gaat vanzelf: verbinden, controle, opstijgen,
   verkennen, landen, kaart en verslag. **Noodstop** (of de spatiebalk) laat alles landen.

De resultaten staan in `data/<datum_tijd>/` en onder **Eerdere vluchten** in de interface.

### Wat je krijgt na een vlucht

| Bestand | Inhoud |
|---|---|
| `verslag.md` | samenvatting: dekking, duur, afstand, accu, kleinste afstand tussen drones |
| `kaart.png` | kaart per drone en samen |
| `kaart_raster.csv` | elke kaartcel met kans op bezet (voor Excel of Python) |
| `punten.csv`, `puntenwolk.ply` | gemeten punten op muren en obstakels, als 3D-puntenwolk (MeshLab, CloudCompare) |
| `drone_A.csv`, ... | alle ruwe metingen, 20 per seconde |
| `logboek.txt` | elke melding met tijd |
| `info.json` | instellingen die bij deze vlucht hoorden |

Onder **Eerdere vluchten** kun je een vlucht opnieuw afspelen op de live kaart (1x, 4x, 10x).
Kaart en verslag opnieuw maken: `python build_map.py data/<map>`.

### Zoeken en motortest

- **Zoeken:** de Crazyradio zoekt op alle kanalen. Hij vindt alleen drones waarvan hij het
  adres kent, daarom zoekt hij op het standaardadres (E7E7E7E7E7) en op elk adres uit de
  instellingen. Dat duurt een paar seconden per adres.
- **Motortest:** elke motor draait 0,8 s op laag vermogen (12000 van 65535), te weinig om op
  te stijgen. De test controleert of elke motor het vermogen echt krijgt. Of de motor ook
  draait, zie en hoor je zelf: kijk tijdens de test naar de drone. Noodstop of
  **Motoren uit** breekt de test af.
- Een motor die "geen vermogen" krijgt: de firmware ondersteunt `motorPowerSet` niet, of er
  is iets mis met de verbinding. Draait een motor niet terwijl hij wel vermogen krijgt,
  controleer dan de stekker van die motor en of de propeller vrij draait.

### Veiligheid tijdens een missie

- **Noodstop** bovenaan (spatiebalk) stopt de missie en laat alle drones landen.
  **Motoren uit** per drone zet de motoren direct uit; de drone valt dan.
- **Controle voor de start:** accu, decks, sensordata, recht op de grond, niets boven de drone,
  radiokwaliteit. Een drone die niet door de controle komt, stijgt niet op.
- **Accu:** onder de ingestelde spanning landt de drone vanzelf, ook bij handbesturing.
- **Radio weg:** de interface probeert 3 keer opnieuw te verbinden. Hangt de drone dan nog
  in de lucht, dan landt hij. Zonder commando's stopt een Crazyflie zelf na ongeveer 2 seconden.
- **Afstand:** drones komen niet dichter bij elkaar dan de ingestelde afstand. De laagste drone
  wacht, de hoogste heeft voorrang.
- **Kamer:** drones blijven binnen de kamer, op de ingestelde afstand van de rand. Ook bij
  handbesturing kun je niet de kamer uit vliegen.
- **Uitval:** valt een drone uit, dan vliegt de rest door en neemt zijn strook over.

### Zoekpatronen

- **Muur volgen:** zoekt een muur en houdt die rechts. Goed voor de omtrek van de kamer.
- **Raster:** vliegt heen en weer in banen van 50 cm. Snelste dekking in een lege kamer.
- **Willekeurig stuiteren:** rechtdoor tot er iets voor zit, dan een willekeurige draai.
  Werkt ook in een rommelige kamer.

De missie stopt als het ingestelde deel van de kamer gezien is (standaard 90 %) of als de
vliegtijd op is.

## Handbesturing in de interface

Kies een drone (1, 2, ...), klik **Controle voor de start**, dan `T` om op te stijgen.
`W A S D` bewegen, `Q E` draaien, `R F` hoger en lager, `L` landen.
Rechts zie je het 3D-model, de afstandssensoren, gyro, versnelling, motoren, LED's en
kun je elke parameter lezen en schrijven.

## Zonder interface

```
python main.py                 hele missie, wacht op Enter voor het opstijgen
python main.py --drones A      alleen drone A
python main.py --sim --yes     met nepdrones, zonder te wachten
python simulate.py             snelle simulatie (een paar seconden)
python simulate.py --fail A:30 drone A valt na 30 s uit
python zoek_en_test.py         zoeken, verbinden en motortest (of zoek_en_test.bat)
python test_sensors.py A       sensoren van A uitlezen zonder te vliegen (of test_sensoren.bat)
python test_alles.py           test instellingen, veiligheid, simulatie en exports
```

## Ontwikkelen

Zie [ARCHITECTURE.md](ARCHITECTURE.md) voor de modules en gegevensstroom, [CONTRIBUTING.md](CONTRIBUTING.md) voor de werkwijze en simulatietests, en [docs/INITIAL_REVIEW.md](docs/INITIAL_REVIEW.md) voor de bevindingen en backlog. De [integratienotities](docs/INTEGRATION.md) beschrijven de grenzen tussen de vier DCC-onderdelen.

## Andere drones en decks testen

Elke Crazyflie verbindt, welke decks er ook op zitten. Bij het verbinden leest de app welke
decks erop zitten (chips op de dronekaart). Rechts onder **Decks** staat per deck een test:

| Deck | Test |
|---|---|
| Buzzer | speelt een deuntje; ook zelf geluiden kiezen en afspelen |
| LED-ring | rood, groen, blauw, wit en koplampen; ook zelf effect en kleur kiezen |
| AI-deck | camerabeeld via wifi (zie hieronder) |
| Micro SD | controleert of de kaart klaar is om te loggen |
| Flow deck / Z-ranger | drone optillen: de hoogte moet meeveranderen |
| Multi-ranger | hand voor elke sensor houden |
| Active marker | LED's even aan |
| alle andere | herkend; lees en schrijf hun parameters en volg hun logwaarden |

Onder **Logwaarden volgen** kies je elke sensorwaarde die de firmware kent (tot 6 tegelijk).
Het parameterveld vult zich met alle parameters van die drone.

**Zoeken, verbinden en motortest** doet ook de decktests die geen handwerk nodig hebben
(buzzer, LED-ring, SD-kaart, marker).

Een drone zonder Flow-, Lighthouse- of Loco-deck kan niet zelf blijven hangen. Die kun je
verbinden en testen, maar opstijgen weigert de app. Aan het in kaart brengen doen alleen
drones mee met een Flow deck (of ander positiedeck) en een Multi-ranger.

**AI-deck camera:** zet het voorbeeld `wifi-img-streamer` uit `aideck-gap8-examples` op het
AI-deck. Verbind de pc met de wifi van het AI-deck (standaard 192.168.4.1, poort 5000), of
vul het IP-adres in als het AI-deck op je eigen netwerk zit. Klik **Camera aan**.

## Motoren draaien bij de motortest, maar niet bij opstijgen

De motortest stuurt de motoren rechtstreeks aan. Opstijgen gaat via de **supervisor** in de
firmware, en die laat de motoren pas draaien als de drone gearmd is en niets mis is.
De app leest die toestand uit (regel **Firmware** rechts) en armt de drone zelf vlak voor
het opstijgen. Lukt het toch niet, dan staat in het logboek waarom:

| Firmware | Wat te doen |
|---|---|
| vergrendeld | na een noodstop of crash: drone uit en weer aan |
| gecrasht | recht neerzetten; lukt het niet, uit en weer aan |
| ligt scheef | plat en recht neerzetten |
| controle niet gehaald | decks controleren, uit en weer aan |
| onbekend | oude firmware: update via de cfclient (Connect > Bootloader) |

Meldt hij dat cflib niet kan armen: `python -m pip install -U cflib`.

## Bekende beperkingen

- De positiemeting met het Flow deck kan afdrijven. Na een paar minuten kan de positie tientallen centimeters afwijken.
  Houd vluchten kort en zet de drones steeds op dezelfde plek. Met het Lighthouse-systeem
  wordt de kaart veel nauwkeuriger.
- Vliegt een drone boven een andere, dan meet het Flow deck van de bovenste de onderste als
  vloer en verspringt zijn hoogte. De stroken zijn er om dat te voorkomen.
- Simulatie controleert het softwaregedrag. Fysieke hardware vraagt afzonderlijke
  validatie door de verantwoordelijke begeleider.
- Kantelt de neus in het 3D-model de verkeerde kant op, zet dan `PITCH_SIGN` bovenaan
  `web/drone3d.js` op -1.
