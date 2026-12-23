# tim-26
# CartMap

Multiplatformska aplikacija za poređenje cena proizvoda i planiranje kupovine na osnovu lokacije. Korisnici sastavljaju liste za kupovinu, porede cenu cele korpe u obližnjim supermarketima i na mapi pronalaze prodavnice koje im najviše odgovaraju. Cene i podaci o prodavnicama preuzimaju se iz dostupnih izvora i API-ja, a administratori kroz backoffice prate i uređuju katalog i podatke koji se prikazuju u sistemu.

## Tim

| Ime i prezime | Broj indeksa | GitHub nalog |
| --- | --- | --- |
| Anja Aprcović | 70/24 SI | [anjaaprcovic7024](https://github.com/anjaaprcovic7024) |
| Luka Stoiljković | 116/24 SI | [lukastoiljkovic](https://github.com/lukastoiljkovic) |

## Zahtevi za temu

1. **Uloge.** Kupci koriste mobilnu aplikaciju za sastavljanje lista, pregled cena i pronalaženje prodavnica, dok administratori kroz backoffice upravljaju katalogom proizvoda, podacima o prodavnicama i proverom podataka o cenama. Članovi domaćinstva mogu da dele listu za kupovinu i da je zajednički ažuriraju.
2. **Stanja.** Lista za kupovinu prolazi kroz najmanje četiri stanja: u pripremi, spremna za kupovinu, kupovina u toku i završena. Korisnik može da menja stavke i količine dok priprema listu, a zatim da označava proizvode kao kupljene.
3. **Pravila.** Svaka stavka liste ima količinu i konkretno pakovanje proizvoda, a ukupna cena korpe računa se prema cenama u izabranim prodavnicama. Više članova domaćinstva može istovremeno da menja istu deljenu listu. Server proverava da li je korisnik član liste i da li stavka već postoji. Dozvoljava dodavanje i izmenu stavki samo članovima liste. Ako dva člana istovremeno dodaju isti proizvod u istom pakovanju, server objedinjuje njihove izmene sabiranjem količina, umesto da kreira duplikat. Odbija izmene korisnika koji nisu članovi liste, kao i izmene liste koja je već završena. Server takođe proverava ispravnost i ažurnost podataka o cenama pre nego što ih prikaže korisnicima.
4. **Rad bez mreže.** Korisnik može da otvori prethodno sačuvanu listu i bez internet veze da označava proizvode kao kupljene, menja količine i dodaje nove stavke. Sve izmene se lokalno čuvaju na uređaju, a kada se internet veza ponovo uspostavi, aplikacija ih šalje serveru na proveru i sinhronizaciju. Ako neka izmena nije dozvoljena prema pravilima deljene liste, server je odbija i aplikacija obaveštava korisnika.
5. **Posao za osoblje.** Administratori kroz backoffice na većem ekranu pregledaju i uređuju katalog proizvoda, prodavnice, cenovnike i status osvežavanja podataka iz povezanih izvora. To podrazumeva rad sa većim brojem zapisa i pregledima koji nisu pogodni za mali ekran telefona.
6. **Javni sadržaj.** Javni veb bez prijave prikazuje proizvode, njihove uporedive cene, prodavnice i dostupne ponude. Ovaj sadržaj je koristan i korisnicima koji još nemaju nalog, a može da se indeksira u pretraživačima.

## Delovi sistema

| Deo | Korisnici | Tehnologija | Platforme |
| --- | --- | --- | --- |
| Mobilna aplikacija | kupci | Flutter | Android |
| Backoffice | administratori | Flutter | Windows, veb (Chrome) |
| Javni veb | svi posetioci | Jaspr | pregledač |
| Server | mobilna aplikacija, backoffice i javni veb | Relic 1.2.0, PostgreSQL | Linux (Docker) |
| Domenski paket | svi delovi sistema | Dart | sve |

Svi delovi sistema koriste isti domenski paket napisan u Dartu, u kome se nalaze zajednički modeli i domenska pravila. Server čuva podatke, obrađuje izmene, proverava pravila i usklađuje izmene koje dolaze od više korisnika. Podaci o cenama i prodavnicama mogu da se preuzimaju iz dostupnih API-ja; server ih obrađuje i čuva podatke potrebne za poređenje cena i prikaz vremena poslednjeg ažuriranja.

## Osnovni tok korišćenja

1. Korisnik pretražuje proizvode i dodaje ih na listu za kupovinu.
2. Aplikacija poredi cenu proizvoda i ukupnu cenu korpe u prodavnicama u izabranom radijusu od lokacije ili adrese korisnika.
3. Korisnik pregleda prodavnice na mapi i može da uporedi kupovinu cele korpe u jednoj prodavnici sa raspodelom kupovine na više prodavnica.
4. Tokom kupovine označava kupljene proizvode; lista se zatim označava kao završena.
5. Ako nema internet, korisnik može da nastavi rad sa prethodno sačuvanom listom, a izmene se sinhronizuju kada se veza vrati.

## Struktura repozitorijuma

| Folder | Šta je |
| --- | --- |
| `apps/mobile` | Flutter aplikacija za kupce (Android) |
| `apps/backoffice` | Flutter aplikacija za administratore (Windows i veb) |
| `apps/server` | server u Dartu na Relic-u, migracije baze i početni podaci |
| `packages/domain` | čist Dart paket: model, stanja, pravila, prava (`AccessPolicy`), izračunavanja |
| `packages/use_cases` | portovi (repozitorijumi) koje implementiraju lažni podaci i HTTP klijent |
| `packages/blocs` | Bloc-ovi za mobilnu aplikaciju i backoffice, uključujući prijavu |
| `packages/api_contract` | ugovor klijent-server: putanje, kodovi grešaka, JSON oblici; ne uvozi domen, Flutter ni `dart:io` |
| `packages/api_mapping` | prevod domen ↔ ugovor u oba smera, i za greške; koriste ga klijenti i server |
| `packages/api_client` | HTTP repozitorijumi, isti kod za oba klijenta, na VM-u i u pregledaču |
| `plugins/network_status` | sopstveni Flutter plugin: da li telefon ima mrežu i kada se to promeni (Kotlin, Pigeon) |

Projekat je monorepo sa pub workspace-om (`pubspec.yaml` u korenu).

## Pokretanje

Potrebni su Docker (Docker Desktop na Windows-u i macOS-u) i Flutter.

### Baza i server

Iz korena repozitorijuma, iz čistog klona:

```sh
cp .env.example .env    # Windows: copy .env.example .env
docker compose up -d
```

`compose.yaml` podiže tri servisa:

| Servis | Šta radi | Adresa |
| --- | --- | --- |
| `db` | PostgreSQL 17 | `localhost:5436` |
| `migrate` | dbmate primeni migracije iz `apps/server/migrations`, pa izlazi | nema |
| `server` | server u Dartu na Relic-u, slika iz `apps/server/Dockerfile` | http://localhost:8080 |

Kada je baza prazna, server upisuje početne podatke. Lozinka baze, `DEMO_PASSWORD`, `JWT_SECRET`, ključ izvora cena i portovi su u `.env`, koji nije u git-u.

Provera: `docker compose ps -a` (servis `migrate` je `Exited (0)`) i `curl localhost:8080/health` (odgovor `ok`; u PowerShell-u `curl.exe`).

| Komanda | Šta radi |
| --- | --- |
| `docker compose logs server` | ispis servera; `logs migrate` za migracije |
| `docker compose up -d --build server` | nova slika servera posle izmene u `apps/server` ili u paketima |
| `docker compose down` | gasi sistem, podaci ostaju |
| `docker compose down -v` | gasi sistem i briše bazu; sledeći `up -d` kreće od nule |
| `docker compose stop server` | zaustavlja server (provera poruke „Server nije dostupan“) |

Server bez kontejnera, za debugger: `docker compose stop server`, pa u `apps/server` pokrenuti `dart run bin/server.dart`.

Istek prijave: u `.env` postaviti `SESSION_TTL_MINUTES=1`, pa `docker compose up -d server`.

### Aplikacije

Prvo `flutter pub get` u korenu. Svaka aplikacija u svom terminalu:

```sh
cd apps/mobile
flutter run                          # Android emulator nalazi server na 10.0.2.2:8080
```

```sh
cd apps/backoffice
flutter run -d windows               # desktop
flutter run -d chrome --web-port 8081   # pregledač; port mora biti u CORS_ORIGINS
```

Telefon na mreži: `flutter run --dart-define=SERVER_URL=http://<IP računara>:8080`. Bez servera, nad lažnim podacima: `--dart-define=CARTMAP_FAKE=true`.

Posle izmene tabela u `apps/mobile/lib/data/local/local_database.dart`, kod za bazu se pravi ponovo iz `apps/mobile`: `dart run build_runner build`.

Provera rada bez mreže: prijaviti se i sačekati da se liste učitaju, pa `docker compose stop server`, ugasiti aplikaciju i otvoriti je ponovo. Liste i prijava su iz lokalne baze, a traka na vrhu kaže kada su podaci poslednji put osveženi.

Provera reda: dok server stoji, na listi `l7` (Pekara i mlečni) označiti proizvod kao kupljen i dodati novi. Stavke pišu „čeka slanje“. Posle `docker compose start server` aplikacija ih sama pošalje (najviše oko 15 sekundi).

Automatski testovi rada bez mreže (lokalna baza, red, ponovljeno slanje, sukobi, odjava, nadogradnja baze): u `apps/mobile` pokrenuti `flutter test`.

Provera plugina: na emulatoru uključiti režim rada u avionu, pa označiti proizvod kao kupljen. Stiže poruka „Nema mreže“, a stavka piše „čeka slanje“. Kada se režim isključi, stiže poruka „Veza je ponovo uspostavljena“ i stavka se pošalje odmah.

### Demo nalozi

Lozinka za sve naloge je `DEMO_PASSWORD` iz `.env` (u `.env.example`: `cartmap-demo`).

| Nalog | Uloga | Aplikacija | Napomena |
| --- | --- | --- | --- |
| `kupac1` | kupac | mobilna | član svih lista l1–l10 |
| `kupac2` | kupac | mobilna | član deljenih lista l1, l5, l7, l9 |
| `kupac3` | kupac | mobilna | član samo liste l11; za proveru tuđe liste |
| `admin1` | administrator | backoffice | |

### Pozivi mimo aplikacije

Istovremeno dodavanje istog proizvoda na deljenu listu (prolazi samo jedan poziv):

```sh
cd apps/server
dart run tool/concurrent_add.dart
```

Primeri sa `curl`-om (bash; token iz odgovora na prijavu):

```sh
TOKEN=$(curl -s localhost:8080/api/v1/sessions -H 'Content-Type: application/json' \
  -d '{"username":"kupac1","password":"cartmap-demo"}' | sed 's/.*"token":"\([^"]*\)".*/\1/')

# pravilo iz domena: količina van granica -> 422 quantity-out-of-range, min 1, max 99
curl -s localhost:8080/api/v1/lists/l2/items -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' -d '{"productId":"mleko","quantity":150}'

# ista izmena poslata dva puta sa istim ključem -> količina se poveća samo jednom
for i in 1 2; do curl -s localhost:8080/api/v1/lists/l2/items -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' -H 'Idempotency-Key: proba-1' -d '{"productId":"mleko","quantity":2}'; done

# akcija backoffice-a od kupca -> 403 not-allowed
curl -s localhost:8080/api/v1/prices/price-0/status -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' -d '{"status":"approved"}'

# tuđa lista (l11 je od kupac3) -> 403 not-a-member
curl -s localhost:8080/api/v1/lists/l11/items -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' -d '{"productId":"hleb","quantity":1}'
```

## Odluke za KT2

**Pravilo koje zavisi od drugih korisnika.** Vrsta: ograničen broj. Kada dva člana deljene liste dodaju isti proizvod u istom pakovanju, količine se sabiraju u jednu stavku, a zbir ne sme da pređe 99 (`ItemTotalTooLarge`). Konačno odlučuje server: izmena liste ide u transakciji koja listu prvo zaključa (`SELECT ... FOR UPDATE`), pa domen proveri pravilo nad svežim podacima. Drugi istovremeni poziv čeka prvi i vidi njegov zbir. Baza ima `PRIMARY KEY (list_id, product_id)` (nema duplikata) i `CHECK (quantity BETWEEN 1 AND 99)` kao poslednju zaštitu. Odbačeno: samo `INSERT ... ON CONFLICT DO UPDATE` sa `CHECK`-om u bazi, jer bi pravilo tada živelo u SQL-u, a ne u domenu, i ne bi pokrilo stanje liste (završena lista).

**Šta vidi onaj ko je zakasnio.** Poruku iz domena („Na listi bi bilo 120 komada, a najviše je 99…“), a aplikacija odmah ponovo učita liste, pa vidi i tuđu izmenu. Isto važi za završenu listu i za cenu koju je drugi administrator već odbio.

**Kupljeno se šalje kao stanje** (`{"bought": true}`), ne kao „prebaci“, pa dva ista istovremena poziva daju isti rezultat. Odbačeno: toggle, gde bi dva klika poništila jedan drugi.

**Šta od zapisa vidi koja uloga.** Kupac vidi samo liste kojima je član i samo potvrđene cene; administrator vidi sve cene, a liste kupaca ne vidi. Sve je u `AccessPolicy` u domenu.

**Novac, vreme i stanja na mreži.** Cena je ceo broj dinara (`priceRsd`), vreme je ISO 8601 u UTC-u, a stanja i uloge su imena iz domena (`preparing`, `approved`, `shopper`…). Odbačeno: decimalni broj za cenu (greške zaokruživanja) i lokalno vreme bez zone.

**Deo velike liste.** Cene se traže sa `offset` i `limit` (najviše 200), a odgovor nosi i `total`; klijent učitava stranice dok ne dobije sve.

**Ko sme šta.** Kupac: svoje liste i prijava cene (čeka potvrdu). Administrator: potvrda i odbijanje cene, unos cene, preuzimanje cena iz izvora. Kada kupac pozove akciju administratora mimo aplikacije, server vraća `403 not-allowed`; tuđa lista daje `403 not-a-member`.

**Prijava.** Server izdaje JWT potpisan tajnom iz `.env` i proverava ga pri svakom pozivu; ko poziva, zna samo iz te prijave. Mobilna i desktop backoffice čuvaju token u bezbednom skladištu platforme (`flutter_secure_storage`), a backoffice u pregledaču dobija HttpOnly kolačić, jer JavaScript tada ne može da ga pročita. Lozinke su u bazi samo kao Argon2id heš.

**Kako klijent saznaje za tuđu promenu.** Osvežavanjem: dugme „Osveži“ u backoffice-u i „Osveži“ u meniju mobilne aplikacije, i automatski posle svakog odbijenog poziva. Odbačeno za KT2: WebSocket ili periodično osvežavanje.

**Spoljni servisi.** Izvor cena i pretragu adrese poziva samo server, iza portova `PriceFeed` i `Geocoder`. Ključ izvora cena je samo u `.env` servera; za KT2 izvor je lažna implementacija (`FakePriceFeed`). Cene iz izvora stižu kao „na čekanju“ i administrator ih potvrđuje.

**Stara verzija aplikacije.** Greška sa kodom koji klijent ne poznaje ne ruši aplikaciju: Bloc prikaže opštu poruku („Server nije dozvolio ovu akciju…“) i ponovo učita podatke.

## Odluke za KT3

### Koji klijent radi bez mreže: mobilna aplikacija

**Čiji posao staje.** Posao kupca u prodavnici. Signal se gubi baš tamo gde je lista potrebna: u marketima u podrumu tržnog centra, između metalnih polica, u hipermarketu na obodu grada. Bez liste kupac ne zna šta je ostalo da se kupi i koliko, a članovi domaćinstva ne znaju šta je već kupljeno.

**Koliko dugo.** Od nekoliko minuta do oko sat vremena, koliko traje kupovina. Veza se obično vrati na izlazu iz prodavnice ili na parkingu.

**Šta kupac tada mora da vidi i uradi.** Vidi svoje liste i detalj liste: stavke, količine, šta je već kupljeno i poslednje poznate cene korpe po prodavnicama, uz vreme kada su osvežene. Označava proizvode kao kupljene i dodaje proizvod koji je zaboravio (ako ga već ima na listi, količine se sabiraju, kao u KT2).

**Koliko uređaja menja iste podatke.** Deljenu listu menja svaki član domaćinstva sa svog telefona, obično dva do četiri uređaja (u demo podacima `kupac1` i `kupac2` dele liste l1, l5, l7 i l9). Tipičan slučaj: jedan je u prodavnici bez signala i označava kupljeno, drugi je kod kuće i dodaje stavke. Zato sukobi postoje i rešava ih server (stavka 3).

**Zašto ne backoffice.** Administrator radi sa katalogom i cenama za stolom, na stabilnoj mreži, i kada veze nema ništa hitno ne čeka: potvrda cene može da sačeka sat vremena, kupovina ne može. Potvrda cene je i odluka koja mora da se donese nad svežim podacima sa servera. Da je izabran backoffice, lokalna baza i red bi išli u `apps/backoffice` (desktop), a mobilna aplikacija bi ostala samo uz mrežu.

### Šta radi bez mreže, a šta namerno ne

| Ekran ili akcija | Bez mreže | Zašto |
| --- | --- | --- |
| Moje liste (pregled) | da, iz lokalne baze | kupac mora da nađe listu u prodavnici |
| Detalj liste | da, iz lokalne baze | stavke, količine, kupljeno; cene korpe sa vremenom osvežavanja |
| Označi kao kupljeno | da, ide u red | glavni posao u prodavnici; šalje se kao stanje (`bought: true`), pa je ponovljeno slanje bezbedno |
| Dodaj proizvod na listu | da, ide u red | zaboravljena stavka; proizvodi se biraju iz lokalnog kataloga |
| Nova lista | ne | nije potrebna da bi se kupovina završila |
| Promena stanja liste (npr. završena) | ne | utiče na sve članove; server odlučuje dok svi vide isto stanje |
| Prijava cene | ne | server proverava ažurnost cene u trenutku prijave; kupac može da je pošalje kasnije |
| Mapa prodavnica | ne | pločice mape i prodavnice u radijusu dolaze sa mreže |

### Šta se čuva na uređaju

Lokalna baza je SQLite preko paketa `drift`, samo u mobilnoj aplikaciji (Android), u folderu aplikacije koji korisnik ne vidi. U njoj su:

- liste kojima je prijavljeni kupac član, sa stavkama;
- katalog: proizvodi, prodavnice i potvrđene cene, da bi dodavanje proizvoda i cena korpe radili bez mreže;
- prijavljeni korisnik (id, ime, uloga), da se aplikacija bez mreže otvori sa prijavom; token ostaje u bezbednom skladištu kao u KT2;
- vreme poslednjeg uspešnog osvežavanja, da bude tačno i posle gašenja aplikacije;
- red neposlatih operacija, svaka sa korisnikom koji ju je napravio.

Liste, katalog i korisnik se čuvaju kao JSON iz ugovora (`api_contract`), jedna lista po redu, uz vreme osvežavanja. Odbačeno: posebna tabela za svaki tip (stavke, proizvodi, cene), jer aplikacija ne pretražuje lokalnu bazu po tim poljima, a svaka promena ugovora bi tražila migraciju na telefonu. Ekrani čitaju samo tok iz baze (`LocalFirstShoppingLists` iza porta `ShoppingListFeed`), a server puni bazu.

Koliko unapred: ne preuzima se ništa unapred osim onoga što kupac već ima. Osvežava se pri otvaranju, na zahtev („Osveži“) i posle svake uspešne akcije.

### Red neposlatih izmena

**Šta ide u red.** Označavanje kupljenog i dodavanje proizvoda, uvek, i kada mreža postoji. Domen prvo proveri pravilo nad lokalnim stanjem, izmena se upiše u tabelu `outbox` i odmah vidi na ekranu, pa se šalje u pozadini redom kojim je nastala. Dok ne stigne potvrda, stavka piše „čeka slanje“.

**Šta se prikazuje.** Lokalna baza čuva poslednje stanje sa servera i red odvojeno, a ekran dobija stanje sa servera na koje su primenjene izmene iz reda (`applyOperation` u domenu). Zato se tuđa izmena i neposlata izmena vide zajedno, a odbijena izmena nestane čim izađe iz reda. Odbačeno: upisivati izmenu pravo u sačuvanu listu, jer bi sledeće osvežavanje pregazilo neposlato a odbijena izmena bi morala ručno da se vraća.

**Kada se šalje.** Odmah posle izmene, pri otvaranju, na „Osveži“, čim plugin javi da se mreža vratila i na svakih 15 sekundi dok u redu nešto čeka. Promena stanja liste prvo isprazni red, da server ne bi dobio „završena“ pre poslednjeg „kupljeno“.

**Ponovljeno slanje.** Ako se odgovor izgubi, aplikacija ne zna da li je izmena primenjena, pa je šalje ponovo. Svaka izmena nosi ključ u zaglavlju `Idempotency-Key`. Server ključ upisuje u istoj transakciji u kojoj menja listu; kada isti ključ stigne ponovo, izmenu ne primenjuje, nego vraća trenutno stanje liste. Bez toga bi se količina sabrala dva puta. Isti ključ za drugu izmenu daje `422 idempotency-key-reused`. Ključevi se čuvaju 7 dana. Odbačeno: ključ u posebnoj transakciji, jer bi pad servera između dve transakcije ostavio primenjenu izmenu bez ključa.

**Sukobi na deljenoj listi.** Odlučuje server, po istim pravilima kao u KT2:

| Dok je kupac bio bez mreže | Šta se desi |
| --- | --- |
| drugi član dodao isti proizvod | količine se saberu |
| zbir bi prešao 99 | izmena se odbija (`item-total-too-large`) |
| oba člana označila isti proizvod kao kupljen | isti rezultat, nema sukoba |
| jedan označio, a drugi skinuo oznaku | važi izmena koja je na server stigla poslednja |
| drugi član završio listu | izmena se odbija (`list-completed`, `list-not-in-shopping`) |

**Odbijena izmena.** Kupac vidi traku sa izmenom, listom i razlogom, i stanje sa servera. Traka ostaje i posle gašenja aplikacije, dok kupac ne klikne „U redu“. Odbijena izmena ne zaustavlja ostale u redu.

### Plugin za stanje mreže

**Zašto ova mogućnost uređaja.** Red neposlatih izmena treba da se pošalje čim kupac izađe iz prodavnice i telefon ponovo uhvati mrežu. Bez toga aplikacija bi to saznala tek sledećim pokušajem, posle najviše 15 sekundi, ili kada kupac sam klikne „Osveži“. Plugin `plugins/network_status` pita Android da li telefon ima mrežu i javlja svaku promenu.

**Kako radi.** Dart i Kotlin razgovaraju preko koda koji pravi Pigeon iz `pigeons/network_api.dart`: `NetworkApi.current()` vraća trenutno stanje, a događaj `changes` šalje promene. Na Androidu `NetworkStatusPlugin` koristi `ConnectivityManager.registerDefaultNetworkCallback`, i prijavljuje se samo dok neko sluša. Mreža je dostupna samo kada Android kaže da ima internet i da je veza proverena (`NET_CAPABILITY_VALIDATED`), pa Wi-Fi u marketu koji traži prijavu ne važi kao mreža. Događaji iz Androida stižu na pozadinskoj niti, a plugin ih šalje Flutteru na glavnoj niti. Dozvola `ACCESS_NETWORK_STATE` je u manifestu plugina, pa je Android doda aplikaciji sam.

**Šta aplikacija radi sa tim.** Kada se mreža vrati, aplikacija pošalje red i osveži liste, uz poruku „Veza je ponovo uspostavljena“. Kada se mreža izgubi, kupac dobije poruku da se izmene čuvaju na telefonu. Pokušaj na 15 sekundi ostaje, jer mreža može postojati i kada server nije dostupan (`docker compose stop server`). Odbačeno: ne pokušavati slanje dok plugin kaže da mreže nema, jer bi neki Wi-Fi bez provere u ustanovi zaustavio red iako je server dostupan.

**Druge platforme.** Mobilna aplikacija je samo za Android. Na ostalim platformama plugin registruje Dart klasu `UnknownNetworkStatus`, koja odgovara „nepoznato“ i ne šalje promene, pa aplikacija tamo radi kao i pre.

Kod iz Pigeon-a se pravi ponovo iz `plugins/network_status`: `dart run pigeon --input pigeons/network_api.dart`. Testovi: `flutter test` u istom folderu.

### Odjava i istek prijave

- **Odjava.** Brišu se liste, katalog, korisnik i vreme osvežavanja. Neposlate operacije ostaju u bazi, vezane za korisnika koji ih je napravio, i šalju se tek kada se on ponovo prijavi; drugi korisnik ih ne vidi i ne šalju se u njegovo ime.
- **Odjava bez mreže.** Aplikacija pre odjave kaže koliko izmena nije poslato i da će biti poslate kada se isti nalog ponovo prijavi uz mrežu. Ako nema neposlatih izmena, odjava ide odmah.
- **Istek prijave.** Podaci ostaju na ekranu (kupac je možda usred kupovine), red staje, a aplikacija traži ponovnu prijavu. Ako se prijavi drugi nalog, podaci prethodnog se brišu kao pri odjavi.

## Plan po kontrolnim tačkama

### KT1 (4. 11.) — urađeno
Zahtevi: 1, 2, 3 (klijentski deo), 5. Podaci su lažni i čuvaju se u memoriji.

- **Domenski paket**: model liste i stavki, četiri stanja liste i dozvoljeni prelazi, pravila koja vraćaju tip greške, izračunavanja (cena korpe po prodavnicama, prodavnice u radijusu pešačenja).
- **Bloc-ovi**: lista za kupca i obrada cena u backoffice-u; podaci stižu kroz portove.
- **Mobilna aplikacija**: donja traka sa tri taba (Mapa, Moje liste, Moj profil); mapa sa pretragom prodavnica, zumom i radijusom pešačenja koji se uključuje i isključuje; trenutna lokacija ili izabrana adresa, koja se pamti na uređaju; kreiranje i izmena lista, promena stanja, označavanje kupljenog.
- **Backoffice**: tabela cena sa bočnim panelom, potvrda i odbijanje cena, unos nove cene, rad tastaturom, raspored koji prati širinu prozora.

### KT2 (novembar) — urađeno
Zahtevi: 1, 3 (serverski deo).

- Server (Relic 1.2.0) i PostgreSQL u Docker Compose-u, migracije i početni podaci.
- Korisnici i uloge (kupac, administrator), prijava sa JWT-om, bezbedno skladište tokena.
- Deljene liste: server ponovo proverava pravila i sabira količine i kada pozivi stignu istovremeno.
- Provera cena: kupac prijavljuje cenu, administrator je potvrđuje; cene iz spoljnog izvora iza porta.
- Zajednički ugovor, mapiranje i HTTP klijent za oba klijenta; lažni repozitorijumi i dalje rade.

### KT3 (23. 12.) — urađeno
Zahtev: 4.

- Rad bez mreže u mobilnoj aplikaciji: lokalna baza (drift), red operacija sa idempotentnim ključem, sukobi na deljenim listama, odbijanje nedozvoljenih izmena.
- Sopstveni plugin za mogućnost uređaja, u `plugins/network_status`: stanje mreže na Androidu, kada se mreža vrati red se šalje odmah.

### KT4 (januar) — planirano
Zahtev: 6.

- Javni veb (Jaspr), testiranje i isporuka (Google Play, veb).