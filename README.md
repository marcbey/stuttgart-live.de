# stuttgart-live.de

`stuttgart-live.de` ist ein lokales Stadtmagazin für Veranstaltungen, Kultur und Freizeittipps in Stuttgart. Die Anwendung sammelt Termine aus verschiedenen Quellen, führt sie redaktionell zusammen und veröffentlicht sie in einer schnellen, klaren Oberfläche.

Das Repository enthält die komplette Anwendung: öffentliche Website, redaktionelles Backend, Importlogik, Hintergrundjobs und die wichtigsten Deploy- und Betriebsbausteine.

## Kurzüberblick

- Ruby 4.0.10 (Sicherheitskorrekturen für reguläre Ausdrücke und Zeichenumwandlung)
- Ruby on Rails 8.1 (mindestens Sicherheits-Patch 8.1.4.1)
- Puma 8.2.0 und msgpack 1.8.7 enthalten die für diesen Stand erforderlichen Sicherheitskorrekturen. Alle Gem-Versionen stehen in `Gemfile.lock`.
- `websocket-driver` 0.9.2 sowie `ws` 7.5.14/8.23.1 schließen die gemeldeten WebSocket-Sicherheitslücken; die `ws`-Pakete gehören zu den Lighthouse-Prüfwerkzeugen.
- DOMPurify 3.5.1 enthält die Sicherheitskorrekturen für die HTML-Bereinigung im Editor; Yarn- und Bun-Lockfile halten dieselben geprüften Paketversionen fest.
- PostgreSQL 19
- Hotwire mit Turbo und Stimulus
- Tailwind CSS 4 und esbuild
- Active Storage und Action Text
- Solid Queue, Solid Cache und Solid Cable
- Deployment mit Kamal auf Hetzner
- Tests mit Minitest, Capybara und Selenium

Die App ist bewusst ein klassischer Rails-Monolith. Das hält die Komplexität niedrig und sorgt dafür, dass redaktionelle Abläufe, Importe und öffentliche Ausgabe auf demselben Domänenmodell arbeiten.

Die öffentliche Website sperrt ältere Browser nicht anhand ihrer Versionsnummer. So können auch Geräte wie das iPhone 8 mit Safari unter iOS 16 die Inhalte aufrufen. Für Backoffice und Anmeldung gilt weiterhin die Rails-Anforderung an moderne Browser. Bei Änderungen am Frontend müssen die öffentlichen Kernfunktionen deshalb auch mit einem älteren mobilen Browserprofil geprüft werden.

## Was die Anwendung abdeckt

- Öffentliche Website mit Event-Listen, Event-Detailseiten, News und statischen Inhaltsseiten
- Redaktionelles Backend für Events, Venues, statische Seiten, Bilder, Blog, Benutzer und Importquellen
- Import-Pipeline für externe Anbieter wie Easyticket, Eventim und Reservix
- Redaktionelle Qualitätssicherung mit Inbox, Änderungsprotokollen und Vollständigkeitsprüfungen
- Manuelles Social-Publishing für Event-Posts auf Facebook und Instagram
- Newsletter-Anmeldung mit Double-Opt-In, optionalem Mailjet-Sync und redaktionellen Newsletter-Drafts

Der große Highlight-Slider auf der Startseite mischt seine Bilder bei jedem Seitenaufruf zufällig. Bei mehreren Bildern beginnt er im selben Browser-Tab mit einem anderen Bild als beim vorherigen Aufruf, sofern der Browser Sitzungsspeicher erlaubt. Er zeigt alle Bilder einmal in dieser Reihenfolge, bevor der Durchlauf erneut beginnt. Der automatische Wechsel läuft auch weiter, wenn der Mauszeiger darüber steht oder die Pfeile angeklickt wurden. Über die Pause-/Play-Taste lässt sich der automatische Wechsel steuern. Tastaturfokus pausiert den Slider; die Systemeinstellung „Bewegung reduzieren“ verhindert den automatischen Start.

Im Tagestipp („Heute in Stuttgart“) stehen die heutigen Highlights zuerst: sowohl Events unserer hinterlegten Veranstalter als auch redaktionell markierte Highlights. Innerhalb der Highlights und anschließend bei den übrigen Events gilt die Reihenfolge nach Beginn. Diese Reihenfolge bleibt auch beim Nachladen erhalten.

Auf Event-Detailseiten erscheinen ausschließlich die hochgeladenen Sliderbilder, sobald diese für Stuttgart Live freigegeben sind. Das Eventbild bleibt für die Event-Kacheln erhalten. Ohne freigegebene Sliderbilder zeigt die Detailseite weiterhin das Eventbild beziehungsweise das bisherige Import-Ersatzbild. Bei nur einem Sliderbild entfallen die Wechselpfeile.

Fest eingebaute Markennennungen im Fließtext erscheinen als **STUTTGART**LIVE, ohne Leerzeichen und nur mit fettem „STUTTGART“. In reinen Textfeldern wie Seitentiteln, Metadaten, E-Mail-Betreff und Teilen-Texten lautet der Name „STUTTGART LIVE“. Die Header- und Footer-Logos sowie redaktionell gepflegte Seiteninhalte bleiben davon unabhängig. Das Footer-Logo steht weiterhin zweizeilig.

Unter `/backend/users` können Admins Benutzer anlegen, bearbeiten und nach Bestätigung löschen. Der letzte Admin bleibt immer erhalten; auch seine Admin-Rolle kann nicht entfernt werden. Beim Löschen eines Benutzers werden seine Sitzungen beendet. Wer das eigene Konto löscht, wird abgemeldet; dafür muss ein weiterer Admin vorhanden sein. Benutzer mit eigenen Blogbeiträgen können nicht gelöscht werden, solange ihnen diese Beiträge zugeordnet sind. Newsletter und Social-Publishing-Verläufe bleiben erhalten. Noch wartende Social-Veröffentlichungen dieses Benutzers werden mit einem verständlichen Fehler beendet und können anschließend von einem anderen Benutzer erneut gestartet werden.

## Wie das System grob funktioniert

Ein typischer Ablauf für Events sieht so aus:

1. Externe Quellen liefern Rohdaten.
2. Importläufe holen diese Daten in die Anwendung.
3. Services gleichen Dubletten und Änderungen ab.
4. Die Redaktion prüft, ergänzt und veröffentlicht die Inhalte im Backend.
5. Öffentliche Seiten lesen die freigegebenen Daten aus und zeigen sie Besucherinnen und Besuchern an.

Wichtige fachliche Bausteine sind dabei:

- `Event` als zentrales Veröffentlichungsmodell
- `Venue` als eigener Veranstaltungsort mit Name, Beschreibung, Logo, Link und Adresse
- `EventImage`, `EventOffer` und `EventChangeLog` für ergänzende Event-Daten
- `ImportSource`, `ImportRun` und `RawEventImport` für Rohdaten, Importläufe und Laufprotokolle
- `EventLlmEnrichment`, statische `Genre`-Zuordnungen und freie `SubGenre`-Zuordnungen für nachgelagerte LLM-basierte Qualitäts- und Strukturierungsschritte
- `BlogPost` für redaktionelle Inhalte
- `NewsletterSubscriber` für Newsletter-Anmeldungen und `NewsletterIssue` für redaktionelle Newsletter-Ausgaben

## Wie die Importer funktionieren

Die Import-Pipeline arbeitet bewusst zweistufig:

1. Die Provider-Importer holen Rohdaten von den externen Quellen und speichern sie in `raw_event_imports`.
2. Der Merge-Import liest diese Rohimporte, führt Dubletten providerübergreifend zusammen und schreibt daraus `events`, `event_offers` und `event_images`.

Dadurch bleiben die gelieferten Quelldaten nachvollziehbar gespeichert, während das öffentliche Event-Modell trotzdem nur einen bereinigten zusammengeführten Datensatz pro Termin bekommt.

### Gemeinsames Verhalten aller Provider-Importer

Easyticket, Eventim und Reservix folgen demselben Grundmuster:

- Jeder Lauf erzeugt einen `ImportRun` mit Zählern für `fetched`, `filtered`, `imported`, `upserted` und `failed`.
- Vor dem eigentlichen Start werden hängengebliebene alte Läufe derselben Quelle automatisch als fehlgeschlagen oder abgebrochen markiert.
- Jeder Importer prüft eine konfigurierbare Orts-Whitelist aus der jeweiligen `ImportSource`.
- Treffer außerhalb der Whitelist werden nicht importiert; die dabei gesehenen Städte werden im Run-Metadatenblock als `filtered_out_cities` festgehalten.
- Pro Quelldatensatz wird ein `RawEventImport` angelegt. Innerhalb der aktiven Retention bleibt diese Rohhistorie append-only; der tägliche Retention-Job behält aber immer den neuesten Rohimport pro Quelle und `source_identifier` und löscht ältere Versionen nach 14 Tagen, wenn bereits ein neuerer Snapshot vorhanden ist.
- Fehler einzelner Datensätze landen in `import_run_errors`, ohne den kompletten Lauf sofort abzubrechen.

Die Run-Koordination ist bewusst generisch über `ImportRun`, `source_type` und Registry-Konfiguration aufgebaut. Je nach Jobtyp laufen Jobs exklusiv oder als serielle Warteschlange. Das LLM-Enrichment nutzt diese Infrastruktur bereits: Es gibt dort immer höchstens einen aktiven Lauf, weitere Anforderungen werden als `queued` eingereiht.

Für den täglichen Betrieb startet `Importing::DailyRunJob` die aktiven Provider standardmäßig über `config/recurring.yml` jeden Tag um `03:05` Uhr. Der tägliche Merge läuft anschließend über `Merging::DailyRunJob` standardmäßig um `04:05` Uhr. Das tägliche LLM-Enrichment wird separat über `Importing::LlmEnrichment::DailyRunJob` standardmäßig um `05:05` Uhr eingereiht. Diese drei täglichen Wrapper-Jobs bleiben in `config/recurring.yml` statisch definiert, lassen sich im Backend unter `Queue` aber jeweils per Checkbox aktivieren oder deaktivieren; manuelle Starts bleiben davon unberührt. Danach räumt `Events::Retention::PruneStaleUnpublishedEventsJob` um `06:05` Uhr nicht veröffentlichte Events auf, deren `start_at` länger als einen Monat zurückliegt; `Events::Retention::PrunePastRawEventImportsJob` löscht anschließend um `06:35` Uhr alte `raw_event_imports`. Dabei werden erst überholte Rohimport-Snapshots gelöscht, wenn sie älter als 14 Tage sind und ein neuerer Snapshot mit derselben Quelle und `source_identifier` existiert; pro Lauf ist diese Bereinigung begrenzt, damit große Aufräumläufe die Datenbank nicht unnötig belasten. Anschließend löscht derselbe Job weiterhin Rohimporte für Events, deren normalisiertes Eventdatum länger als einen Monat vorbei ist. Historische Event-Detailseiten bleiben dabei erhalten, weil die Public-Seite aus `events` liest und der Merge die relevanten Quellinformationen in `events.source_snapshot` ablegt. Manuell lassen sich die Provider-Läufe im Backend unter den Importquellen oder per Rake-Task starten:

```bash
bin/rake importing:easyticket:run
bin/rake importing:eventim:run
bin/rake importing:reservix:run
```

### Easyticket

Der Easyticket-Importer lädt zunächst einen Event-Dump und verarbeitet anschließend jeden Datensatz einzeln. Wenn im Dump noch keine brauchbaren Bildkandidaten enthalten sind, wird zusätzlich ein Detail-Request ausgeführt und als `detail_payload` am `RawEventImport` gespeichert. Die Termin-ID `id` trennt einzelne Vorstellungen. Fehlt sie, verwendet der Import `event_id:datum`.

Bei Tageskarten kann die technische Uhrzeit das Ende bezeichnen. Wenn Easy Ticket die Anzeige der Uhrzeit deaktiviert (`show_event_time = 0`), prüft der Merge die Öffnungszeiten im importierten Text. Bei genau einem eindeutigen Zeitfenster am selben Tag muss die gelieferte Uhrzeit einer der beiden Grenzen entsprechen. Dann zeigt Stuttgart Live Beginn und Ende an und markiert den Termin erst nach der Schließzeit als abgelaufen. Ansonsten bleibt die Zeit intern zur Sortierung erhalten und öffentlich erscheint nur das Datum. Der nächste vollständige Merge prüft auch bestehende Termine mit noch vorhandenen Rohimporten.

Die Buchungsinformationen für den konkreten Termin haben Vorrang vor den allgemeinen Öffnungszeiten einer Reihe. Bei einem erkannten Zeitfenster blendet die Detailseite widersprechende, alleinstehende Öffnungszeiten aus dem Importtext aus. Der gespeicherte Text bleibt erhalten. Interne Ersatzwerte bestätigen keine Öffnungszeiten. Bei ausgeblendeter Uhrzeit gilt der Termin erst am Folgetag als abgelaufen.

Im Editor kannst du eine ausgeblendete Uhrzeit nach Rücksprache mit dem Veranstalter bestätigen oder ändern. Ein geänderter Beginn bei Easy-Ticket-Events bleibt bei späteren Importen erhalten. Um wieder die Anbieterzeit zu übernehmen, entferne den Haken bei „Beginn bestätigen und vor Importen schützen“ und speichere. Die Übernahme erfolgt beim nächsten Merge.

### Eventim

Der Eventim-Importer verarbeitet den Feed streamend. Dadurch muss nicht erst die komplette Quelle im Speicher liegen, bevor der Lauf beginnen kann. Auch hier wird pro passendem Feed-Eintrag ein `RawEventImport` geschrieben; die `source_identifier` setzt sich typischerweise aus externer Event-ID und Datum zusammen.

Wenn Eventim für dieselbe Vorstellung eine neue externe Event-ID liefert, bleiben alte und neue Rohimporte nachvollziehbar erhalten. Der Merge konsolidiert daraus aber nur ein öffentliches Haupt-Ticketangebot, sofern `esid`, Startzeit und Venue dieselbe Eventim-Vorstellung beschreiben. Zusatzprodukte wie VIP-, Package- oder Upgrade-Angebote werden dabei nicht als führender öffentlicher Ticketlink verwendet, solange ein Hauptangebot vorhanden ist.

### Reservix

Der Reservix-Importer arbeitet inkrementell. Er merkt sich in der `ImportSourceConfig` einen Checkpoint aus `lastupdate` und der zuletzt verarbeiteten Event-ID. Der nächste Lauf fragt die API mit leichtem Zeitüberlapp erneut ab, überspringt aber bereits bekannte Datensätze anhand dieses Checkpoints. Zusätzlich werden nur buchbare Events übernommen.

### Wie der Merge-Import funktioniert

Der Merge-Import ist der zweite Schritt nach den Provider-Läufen. Er wird im Backend über "Importierte Events synchronisieren" gestartet und läuft technisch als eigener `ImportRun` mit `source_type = "merge"`. Zusätzlich ist standardmäßig ein täglicher automatischer Lauf um `04:05` Uhr (`Europe/Berlin`) konfiguriert.

Der Ablauf ist:

1. Zuerst wird je Quelle nur der aktuellste `RawEventImport` pro `source_identifier` berücksichtigt.
2. Daraus baut `Merging::SyncFromImports::RecordBuilder` normierte Import-Records mit vereinheitlichten Feldern wie Artist, Titel, Startzeit, Venue, Preisen, Links und Bildern.
3. Diese Records werden providerübergreifend über einen Dublettenschlüssel gruppiert. Der Schlüssel besteht aus normalisiertem Artist-Namen und Startzeit.
4. Innerhalb einer Gruppe gilt eine Provider-Priorität. Höher priorisierte Quellen liefern bevorzugt die führenden Feldwerte; zusätzliche Ticketangebote und Bilder aus den anderen Quellen bleiben trotzdem erhalten.
5. `EventUpserter` sucht zuerst ein bestehendes `Event` über `source_fingerprint` oder den gespeicherten `source_snapshot`. Falls nichts passt, wird ein neues Event angelegt.
6. Danach werden `event_offers`, Genres und Bilder synchronisiert und ein Änderungslog mit `merged_create` oder `merged_update` geschrieben.

`Venue` ist dabei ein eigenes Domänenmodell. Der Merge arbeitet weiterhin mit Venue-Namen aus den Rohimporten, löst diese Namen beim Schreiben aber auf bestehende `venues` auf oder legt fehlende Venues automatisch neu an. Das Matching ist dabei bewusst flexibler als ein reiner Exaktvergleich: Varianten wie `Porsche Arena Stuttgart`, `Porsche-Arena` und `Porsche-Arena Stuttgart` werden als dieselbe Venue erkannt, während fachlich unterschiedliche Unterorte wie `Im Wizemann` und `Im Wizemann (Halle)` getrennt bleiben. Wenn sich der Venue-Name in späteren Rohdaten ändert, wird die Venue-Zuordnung des Events entsprechend auf die passende Venue umgehängt, sofern die Location nicht im Event-Editor manuell festgelegt wurde.

Im Backend gibt es für Venues einen eigenen Verwaltungsbereich unter `/backend/venues`. Die Liste startet dort bewusst leer und zeigt erst nach einer Suche Treffer an. Die Suche läuft bereits während des Tippens und aktualisiert die Trefferliste per Turbo, ohne dass die komplette Seite neu geladen werden muss. Gesucht wird nach Venue-Name, Adresse, Beschreibung und externer URL.

Die Option „VVS-Ticket“ an einer Venue blendet auf den zugehörigen Event-Detailseiten das VVS-Logo mit einem erklärenden Hinweis ein. Ein Klick auf das Logo klappt zuerst den Hinweis auf oder wieder zu. Der Link „Mehr Infos bei VVS“ im Hinweis öffnet die [VVS-Kombiticket-Seite](https://www.vvs.de/tickets-und-abos/kombiticket) in einem neuen Tab; ein eigener Link pro Venue muss nicht gepflegt werden.

Auch die öffentliche Event-Suche versteht strukturierte Zeitphrasen wie `heute`, `morgen`, `diese Woche`, `dieses Wochenende` oder `am Wochenende`, kombiniert mit einer Venue wie `am Wochenende im Goldmark´s Stuttgart`. Wichtig dabei: Das Wochenende ist in dieser Suche bewusst als Freitag bis Sonntag definiert.

Suchvorschläge und die Vorschau gemerkter Events zeigen Datum, Uhrzeit und Location, damit du verschiedene Termine desselben Acts unterscheiden kannst. Ohne Treffer kannst du die Suche direkt ändern oder alle Events öffnen. Deine Merkliste wird in diesem Browser gespeichert; über die Teilenfunktion kannst du sie weitergeben.

Beim Teilen enthält die Nachricht alle verfügbaren gemerkten Events, auch längere Listen für die interne Arbeit. Unter einer Überschrift mit Eventanzahl stehen nummerierte Einträge; Datum und Location folgen jeweils in eigenen Zeilen, eine Leerzeile trennt die Events. Der Link am Ende öffnet die Auswahl mit Bildern und weiteren Infos. Die Nachricht bleibt einfacher Text und benötigt keinen zusätzlichen HTML-Mailversand. Für die Linkvorschau liefert die Seite die Anzahl der verfügbaren Events, eine kurze Beschreibung und das erste verfügbare Eventfoto; ohne Foto erscheint das türkisfarbene Herz von STUTTGART LIVE. Berücksichtigt werden nur veröffentlichte Termine ab heute. Ob die Vorschau als Bildkarte erscheint und der Begleittext übernommen wird, entscheidet die empfangende App. Über den gemerkten Events stehen „Merkliste teilen“, „Link kopieren“, „Merkliste leeren“; Teilen und Kopieren sind gruppiert, Leeren ist optisch abgesetzt. Im Herz-Menü und mobil auch über den gemerkten Events stehen die kurzen Beschriftungen „Teilen“, „Kopieren“, „Leeren“ mit jeweils einem Icon davor in einer Reihe. „Link kopieren“ kopiert direkt nur den Link, auch wenn das Gerät einen Teilen-Dialog unterstützt.

In der Lane „Deine Events“ steht das Herz vor der Überschrift. Mit dem X im weißen Kreis entfernst du ein Event aus deiner Merkliste; auf den anderen Eventkarten bleibt das Herz zum Merken erhalten.

„Merkliste leeren“ steht an der Merkliste auf der Startseite und auf der Seite „Deine Events“, im Herz-Menü kurz als „Leeren“. Nach einer Bestätigung entfernt der Button alle gemerkten Events dieses Browsers; Zähler und Karten aktualisieren sich sofort. Bei einer geöffneten geteilten Auswahl wird zusätzlich die Auswahl im aktuellen Tab geschlossen. Bereits verschickte Links bleiben gültig. Bei leerer Merkliste wird der Button ausgeblendet.

Auf der eigenen Seite „Deine Events“ stehen alle verfügbaren gemerkten oder geteilten Events in einem Raster untereinander: mobil zwei Spalten, auf größeren Bildschirmen bis zu sechs. Dort entfällt die zusätzliche Lane-Überschrift, die Merkliste-Aktionen bleiben über dem Raster sichtbar; die Übersicht braucht kein seitliches Scrollen.

Der allgemeine Infotext über STUTTGART LIVE mit dem Newsletter-Hinweis neben der Überschrift erscheint nur auf der Startseite. Auf den Serviceseiten beginnt der Kopfbereich direkt mit dem jeweiligen Seitentitel.

Bei der Eingabe von `Russ Live` erscheint ein direkter Link zur Russ-Live-Übersicht. Beim Absenden dieser Suche öffnet sich die Übersicht direkt. Groß- und Kleinschreibung sowie zusätzliche Leerzeichen spielen dabei keine Rolle; längere Suchanfragen bleiben normale Event-Suchen.

Die öffentliche Suche lädt Vorschläge erst beim Öffnen des Suchfelds nach. Mehrere Suchfelder derselben Seite teilen sich die Empfehlungen für denselben Datumsfilter; nach einem Ladefehler lässt sich das Öffnen erneut versuchen. Ein übernommener Suchbegriff bleibt im Formular erhalten. Navigation und Seitenaufruf lösen keine unsichtbare Suche aus.

Zusätzlich zum exakten Dublettenschlüssel gibt es ein optionales Ähnlichkeits-Matching für Artist-Namen und prägnante Titelvarianten bei gleicher oder sehr naher Startzeit. Damit kann der Merge-Import Fälle wie `Vier Pianisten - Ein Konzert` und `Vier Pianisten`, `Gregory Porter & Orchestra` und `Gregory Porter` oder einen kurzen Veranstaltungstitel innerhalb eines längeren Provider-Titels als denselben Termin erkennen. Titel-Varianten werden dabei nur bei passender Venue zusammengeführt. Dieses Verhalten lässt sich im Backend unter `Einstellungen` über das Setting `Ähnlichkeits-Matching für Event-Dubletten` ein- oder ausschalten.

Wichtig für das Verhalten im Backend:

- Neue oder aktualisierte automatisch gemergte Events werden nur dann direkt veröffentlicht, wenn die Pflichtfelder inklusive Bild vorhanden sind.
- Eine fehlende Ticket-URL bleibt als Vollständigkeits-Hinweis sichtbar, blockiert die Veröffentlichung aber nicht.
- Fehlen dafür wichtige Informationen, landet das Event stattdessen in `needs_review`.
- Erhält ein bestehendes `needs_review`-Event in einem späteren Merge nun alle Pflichtdaten, wird es automatisch nach `published` gehoben.
- Bereits automatisch veröffentlichte Events fallen ebenfalls zurück auf `needs_review`, wenn sie nach einem späteren Merge nicht mehr vollständig genug sind.
- Der Button zum Starten des Merge-Imports wird im Backend hervorgehoben, sobald seit dem letzten erfolgreichen Merge neue erfolgreiche Provider-Imports vorliegen.

Die Event-Status und ihre sichtbaren Labels sind dabei:

| Technischer Status | Sichtbares Label | Bedeutung |
| --- | --- | --- |
| `imported` | `importiert` | Interner Ausgangszustand des Modells. Im regulären redaktionellen Workflow spielt dieser Status normalerweise keine aktive Rolle mehr. |
| `needs_review` | `Draft` beziehungsweise `Drafts` in Filtern | Das Event ist noch nicht veröffentlichungsreif. Es fehlen Pflichtangaben, es braucht redaktionelle Prüfung oder beides. |
| `ready_for_publish` | `Unpublished` | Das Event ist fachlich veröffentlichungsreif, aber noch nicht veröffentlicht. |
| `published` | `Published` | Das Event ist veröffentlicht und öffentlich sichtbar, sobald `published_at` erreicht ist. Liegt `published_at` in der Zukunft, ist das Event bis dahin geplant, aber noch nicht öffentlich live. |
| `rejected` | `Rejected` | Das Event wurde bewusst verworfen und soll nicht veröffentlicht werden. |

Wichtig für Updates bestehender Events:

- Bei jedem Merge-Update werden Beginn und gegebenenfalls Schließzeit, `doors_at`, `min_price`, `max_price`, `primary_source`, `source_fingerprint` und `source_snapshot` neu aus den aktuellen Importdaten gesetzt. Ein redaktionell geschützter Beginn und die zugehörige Schließzeit bleiben erhalten.
- Die Banderole wird ausschließlich im Event-Editor gepflegt. Anbieter-Texte werden weder beim Anlegen noch bei späteren Importen in dieses Feld übernommen. Ein leer gespeichertes Feld bleibt leer, eigene Texte bleiben erhalten. Die Migration dieser Korrektur entfernt bereits gespeicherte Platzhalter mit dem genauen Text „Rabatt-Text“ (auch mit umgebenden Leerzeichen); andere Texte bleiben unverändert. Früher durch Imports überschriebene eigene Texte müssen bei Bedarf erneut im Editor eingetragen werden.
- Linkvorschauen für geteilte Events sowie Suchmaschinen-Beschreibungen verwenden lesbaren Text ohne HTML-Tags. Absätze und Zeilenumbrüche werden zu Leerzeichen, HTML-Zeichen wie `&amp;` zu normalen Zeichen. Die formatierte Eventbeschreibung bleibt erhalten. Bereits zwischengespeicherte Vorschauen bei Messenger-Diensten können bis zur erneuten Abfrage noch den alten Text zeigen.
- Das sichtbare Event-Feld `venue` verweist intern auf eine `Venue`. Im Editor gibt es dafür ein Search-as-you-type-Feld mit Vorschlägen aus den vorhandenen Venues; freie Eingaben legen beim Speichern bei Bedarf automatisch eine neue Venue an.
- Eine im Event-Editor geänderte Location und die Location manuell angelegter Events bleiben bei späteren Importen erhalten. Dafür merkt sich das Event die redaktionelle Zuordnung (`venue_manually_assigned`). Das Speichern einer unveränderten importierten Location setzt dieses Merkmal nicht: Solche Locations werden weiterhin vom Anbieter aktualisiert. Bereits vor dieser Änderung überschriebene Korrekturen werden nicht automatisch wiederhergestellt; nach der Veröffentlichung der Korrektur die gewünschte Location erneut auswählen und speichern.
- `primary_source` bleibt bei bereits zusammengeführten Events auf der höchst priorisierten vorhandenen Quelle. Standardmäßig gilt dabei `easyticket` vor `eventim` vor `reservix`.
- `source_snapshot` wird quellenübergreifend zusammengeführt, statt bei späteren Merges nur noch den zuletzt verarbeiteten Provider zu enthalten.
- `event_offers` werden quellenweise auf den aktuellen Importstand synchronisiert: bestehende passende Offers werden aktualisiert, neue angelegt und nur Offers derselben gerade verarbeiteten Quelle entfernt, wenn sie dort nicht mehr vorkommen.
- Eventim-Offers werden innerhalb desselben Merges zusätzlich konsolidiert: Mehrere Hauptangebote derselben Eventim-Vorstellung werden auf den neuesten Rohimport reduziert; erkannte Zusatzprodukte wie VIP- oder Package-Angebote ersetzen dieses Hauptangebot nicht.
- Das optionale Feld „Preis“ im Event-Editor ersetzt den Importpreis auf Karten, Listen und der Detailseite, zum Beispiel mit `ab 49,00 €`. Ein leerer Eintrag stellt die automatische Preisanzeige wieder her. Der manuelle Preis bleibt bei späteren Importen erhalten und ändert die Ticketverfügbarkeit nicht.
- Der Editor bleibt nach Save, Publish und Unpublish beim bearbeiteten Event, auch wenn es anschließend nicht mehr zum Filter der Seitenleiste passt. „Auto next“ wurde entfernt. „Zurück“ führt zur Seite, von der der Editor geöffnet wurde; ohne bekannte Herkunft zur Startseite.
- Im Event-Editor kann die sichtbare Ticket-URL zusätzlich als manueller Override gespeichert werden. Dieser Override wird als eigenes `event_offer` mit `source = manual` angelegt oder aktualisiert und überschreibt keine importierten Offers direkt.
- Ein bloßes erneutes Speichern einer unveränderten importierten Ticket-URL erzeugt dabei bewusst kein zusätzliches manuelles Offer.
- Ein manuell korrigierter Ticketlink gilt für den bearbeiteten Termin und hat im Editor sowie öffentlich Vorrang. Er bleibt bei erneuten Imports erhalten, während die Anbieter-Angebote im Hintergrund weiter aktualisiert werden. Andere Termine derselben Reihe behalten ihre eigenen Ticketlinks. Ein leer gespeichertes Ticketfeld ohne manuelle Ausverkauft-Markierung entfernt die Korrektur und verwendet wieder den Anbieter-Link.
- Auf Desktop zeigt die öffentliche Detailseite unter „Tickets sichern“ in kleiner Schrift „Weiterleitung zu …“ mit dem Ticketanbieter. Mobil ist der Hinweis samt Pfeil ausgeblendet, damit die feste Buttonleiste kompakt bleibt. Der Anbietername richtet sich nach der tatsächlich verlinkten Domain; unbekannte Ziele heißen neutral „Ticketanbieter“. Screenreader erhalten zusätzlich den Hinweis, dass der Link einen neuen Tab öffnet.
- Easy-Ticket-Veranstaltungslinks führen für Russ und Music Circus in den [MRuss-Shop](https://partnershop.easyticket.de/3b38659fef6bcc38e100c728435ba8e9), für andere Veranstalter in den [ETS-Gesamt-Einzelshop](https://partnershop.easyticket.de/c2b3ee865fb7464a68403f97966923d8). Die Veranstaltung im Link bleibt erhalten. Die Zuordnung erfolgt beim Anzeigen anhand der Veranstalter-Kennungen, Namen und zusammengeführten Importquellen; sie gilt auch für bestehende Events und manuelle Easy-Ticket-Links, ohne erneuten Import. Russ nutzt die vorhandenen `sks_promoter_ids`; Music Circus wird unter anderem an Easy-Ticket-Kennung `141` und Eventim-Kennung `36` erkannt. Links ohne erkennbare Veranstaltungsnummer führen zur passenden Shop-Startseite. Andere Ticketanbieter und reine Dokumentlinks bleiben unverändert.
- Hinweise aus dem Feld `Banderole`, etwa „Tickets an der Abendkasse“, erscheinen auf der Event-Detailseite unter dem Preis. Fehlt ein Preis, steht der Hinweis am Ende der Veranstaltungsdaten. Der allgemeine Platzhalter „Tickets“ wird ausgeblendet.
- Bei Highlights mit mehreren Terminen einer Event-Reihe erscheinen alle kommenden Termine als anklickbare Termin-Wolken mit Datum und Uhrzeit, volle Stunden beispielsweise als „20 Uhr“. Der geöffnete Termin ist in einem dunkleren Grau mit ausgegrauter Schrift markiert und auf dem Desktop nicht verlinkt. Auf dem Desktop stehen vier Wolken pro Zeile unter den Ticket-Aktionen, mobil steht stattdessen ein Termin-Dropdown unter Preis und Banderole. Die Auswahl öffnet die gewählte Vorstellung. Jeder Link öffnet die Detailseite des jeweiligen Termins. Die Kalenderauswahl neben dem Datum bleibt zusätzlich erhalten; andere Events behalten die kompakte Terminauswahl.
- Ist kein Ticketkauf möglich, steht der Grund dort als rote Wolke, etwa „Ausverkauft“, „Abgesagt“, „Abgelaufen“ oder „Tickets aktuell nicht verfügbar“. Der Button behält die Beschriftung „Tickets sichern“, ist grau und deaktiviert.
- Die öffentliche Ticketverfügbarkeit wird dabei nicht nur über `sold_out` abgeleitet, sondern zusätzlich über provider-spezifische Verfügbarkeits-Signale im Offer-Metadatum `availability_status`.
- Für `Eventim` gilt aktuell:
  - `eventStatus = 1` wird als `canceled` interpretiert und im Frontend als `Abgesagt` angezeigt.
  - Fehlt dieses Absage-Signal, aber es existiert keine `pricecategory` mehr mit `inventory = buchbar`, wird das Offer als `sold_out` behandelt und im Frontend als `Ausverkauft` angezeigt.
  - `Abgesagt` hat immer Vorrang vor `Ausverkauft`. Ein abgesagtes Event zeigt deshalb keinen Ticket-Link mehr, selbst wenn parallel noch manuelle Ticketdaten existieren.
  - Bei Events mit gepflegter `Ticket Sonderlocke` bleibt dieser Hinweis zusätzlich sichtbar, wenn das führende Status-Offer gleichzeitig `canceled` und `sold_out` signalisiert.
- Der führende öffentliche Status eines Events wird immer aus dem priorisierten öffentlichen Ticket-Status-Offer gelesen. Dadurch bleiben Fälle wie `Melrose Avenue = Ausverkauft` und `Juliano = Abgesagt` technisch sauber getrennt.
- Bilder werden ebenfalls quellenweise auf den aktuellen Merge-Stand synchronisiert.
- `title`, `artist_name`, `city`, `promoter_id`, `promoter_name`, `youtube_url`, `homepage_url`, `facebook_url` und `event_info` werden bei einem bestehenden Event durch den Merge nicht überschrieben. Diese Felder werden nur beim erstmaligen Anlegen aus den Importdaten vorbelegt.
- Manuelle redaktionelle Änderungen an genau diesen nicht überschriebenen Feldern bleiben bei späteren Merge-Läufen deshalb erhalten.
- Aktuell liefert nur `Reservix` einen lesbaren Veranstalternamen für `promoter_name`; `Eventim` und `Easyticket` liefern im aktuellen Rohdatenmodell weiterhin nur IDs.

Für die öffentliche Sichtbarkeit gilt zusätzlich:

- Gäste sehen ein `published`-Event erst ab `published_at`.
- Eingeloggte Redaktionsnutzer können die Event-Detailseite auch vor diesem Zeitpunkt öffnen, um geplante Veröffentlichungen zu prüfen.

Der Merge kann außerdem inkrementell auf Basis eines Zeitpunkts laufen. In diesem Fall werden nur Fingerprints neu gebaut, die seit `last_run_at` von neuen Rohimporten berührt wurden; für diese Gruppen wird aber jeweils wieder der aktuelle Gesamtstand aller Quellen zusammengeführt.

### Wie Social-Publishing für Events funktioniert

Das Backend unterstützt getrennte Drafts für Instagram und Facebook. Die Redaktion bearbeitet pro Event je Plattform einen eigenen Draft mit eigenem Status, eigenem Fehlerzustand und eigenem Publish-Versuch. Beim Öffnen des Social-Tabs legt die App fehlende Drafts automatisch an; neue Eventbilder erzeugen editierbare Social-Drafts neu, damit das aktuelle Eventbild verwendet wird.

Die Meta-Verbindungen werden dabei nicht über statische Einmal-Tokens in Credentials oder ENV gefahren, sondern über persistierte Onboarding- und Lifecycle-Flows im Backend-Tab `Einstellungen -> Meta Publishing`. Dort verbindet ein Admin Instagram und Facebook unabhängig voneinander. Details dazu stehen in [docs/META_ONBOARDING.md](docs/META_ONBOARDING.md).

Die [Einrichtungsanleitung für Marc und Chantal](docs/SOCIAL_MEDIA_EINRICHTUNG.md) führt mit klaren Zuständigkeiten vom Testbetrieb zu den echten Konten. Marc übernimmt Konfiguration und Deployment unserer Anwendung; Chantal verwaltet die technische Meta-App und verbindet anschließend die Facebook-Seite [Stuttgart Live](https://www.facebook.com/Stuttgart.LIVE/) und das Instagram-Konto [@stuttgart.live.concert](https://www.instagram.com/stuttgart.live.concert/).

Für den OAuth-Callback kann optional eine feste Redirect-URL über `meta.instagram_redirect_uri` bzw. `META_INSTAGRAM_REDIRECT_URI` gesetzt werden. Der Name ist historisch Instagram-spezifisch, die URL gilt aber für Instagram- und Facebook-Onboarding.

Sobald eine feste Redirect-URL gesetzt ist, muss der jeweilige Connect-Flow auch auf genau diesem Host gestartet werden. Der serverseitige OAuth-`state` hängt an der Session des Start-Hosts; ein lokal gestarteter Flow kann deshalb nicht sauber auf einer anderen Callback-Domain beendet werden.

In Produktion lautet die Callback-URL `https://stuttgart-live.de/backend/meta_connection/callback`. Bei einem Domainwechsel müssen die Rails-Credentials und die erlaubten Redirect-URLs für Facebook und Instagram im Meta-App-Dashboard gemeinsam angepasst werden. Ein gesetzter Credentials-Wert hat Vorrang vor `META_INSTAGRAM_REDIRECT_URI`. Die korrigierten Credentials durchlaufen den regulären Ablauf über PR, Main-CI, Staging und Produktionsfreigabe. Bestehende Testverbindungen bleiben dabei gespeichert und werden erst durch den anschließenden Kontowechsel ersetzt.

Die Redaktion arbeitet dabei direkt im Event-Editor im Tab `Social`:

1. Beim Öffnen des Tabs existieren Instagram- und Facebook-Draft normalerweise bereits automatisch.
2. Ein Draft baut serverseitig eine Caption aus Eventdaten und wählt ein öffentlich erreichbares Bild.
3. Caption sowie die beiden Bildtext-Zeilen für Artist und Meta-Zeile können danach manuell angepasst werden. „Status im Bild“ ist anfangs mit „NEW“ vorbelegt. Wird das Feld geleert und gespeichert, entfällt die farbige Statuswolke im Vorschaubild und im veröffentlichten Bild; das Herz bleibt sichtbar.
4. Drafts können bei Bedarf manuell neu erzeugt werden; beim Hinzufügen oder Ändern des Eventbilds werden nicht veröffentlichte Drafts automatisch neu gebaut.
5. Die Veröffentlichung läuft direkt aus dem jeweiligen Plattform-Draft. Status, Fehler und externe IDs werden getrennt pro Plattform am jeweiligen `EventSocialPost` gespeichert.

Wichtig für die Generierung:

- Als Ziel-URL wird die kanonische öffentliche Event-URL verwendet.
- Als Bildquelle gilt zuerst das redaktionelle Eventbild, danach ein Promotion-Banner und danach ein Import-/Fallback-Bild.
- Der serverseitig gerenderte Bildtext folgt typografisch der `Unsere Highlights`-Kachel: `Oswald` für den Artist und `Archivo Narrow` für Datum und Venue; der Event-Titel wird im Bild nicht separat gerendert.
- Die Caption enthält Artist oder Titel, Datum, Venue, einen kurzen Call-to-Action und die Event-URL.
- Browser laden Oswald und Archivo Narrow lokal über die Asset-Pipeline als komprimierte WOFF2-Webfonts. Die vollständige Zeichenabdeckung und Schriftmetriken bleiben dabei erhalten. Serverseitige Renderjobs verwenden weiterhin TTF-Dateien; diese Runtime-Fonts werden für Fontconfig/Pango zusätzlich im Docker-Image installiert.

Wichtig für die Veröffentlichung:

- Gesendet werden nur Events, die bereits öffentlich live sind. Ein geplantes `published_at` in der Zukunft reicht nicht.
- Instagram wird über den direkt verbundenen persistierten Instagram-Professional-Account per Media-Container und anschließendem `media_publish` veröffentlicht. Wenn eine Facebook-Seite verbunden ist, lädt die App das Social-Card-Bild vorher als unveröffentlichte Page-Photo hoch und verwendet die daraus entstehende Facebook-CDN-URL für den Instagram-Container. Das umgeht Fetch-Probleme der Instagram-API mit der eigenen App-Domain; es veröffentlicht keinen Facebook-Post.
- Facebook wird über die separat verbundene und ausgewählte Facebook-Seite direkt über die Facebook-Graph-API veröffentlicht.
- Ein Facebook-/Token-/Seitenfehler blockiert nur Facebook-Publishing. Für Instagram kann eine kaputte Facebook-Seitenverbindung zusätzlich den optionalen Bild-Relay verhindern; ohne Relay versucht Instagram weiterhin die direkte Bild-URL.
- Fehlgeschlagene Posts bleiben sichtbar und können nach einer Korrektur der Konfiguration erneut gesendet werden.

Wichtig für Betrieb und Architektur:

- Onboarding und Publishing sind strikt getrennt.
- Instagram und Facebook sind getrennte Meta-Verbindungen mit getrennten Tokens und Health Checks.
- Die Instagram-Graph-API-Payload für Bildposts bleibt ein normaler Image-Container mit `image_url`; `media_type` wird für reguläre Feed-Fotos nicht gesetzt.
- Token-Gültigkeit wird regelmäßig geprüft, serverseitige Refresh-Versuche laufen über einen wiederkehrenden Job, und `reauth_required` blockiert Publishing explizit statt implizit zu scheitern.

### Wie Event-Reihen funktionieren

Zusätzlich zum eigentlichen Termin-Merge kennt die Anwendung das separate fachliche Konzept `EventSeries`. Eine Event-Reihe gruppiert mehrere logisch zusammengehörige Events, ohne sie zu einem einzelnen Termin zusammenzuführen. Das ist bewusst unabhängig vom Dubletten-Merge: Der Merge beantwortet die Frage "Sind das dieselben Termine aus verschiedenen Quellen?", die Event-Reihe beantwortet die Frage "Gehören mehrere unterschiedliche Termine inhaltlich zusammen?".

Technisch besteht das Modell aus:

- `event_series` als eigene Tabelle mit `origin`, optionalem `name` sowie bei importierten Reihen `source_type` und `source_key`
- `events.event_series_id` als optionale Zuordnung eines Events zu genau einer Event-Reihe
- `events.event_series_assignment` zur Unterscheidung zwischen automatischer Import-Zuordnung (`auto`) und redaktionellen Entscheidungen (`manual`, `manual_none`)

Fachlich wichtig:

- Eine Event-Reihe kann importiert oder manuell angelegt sein.
- Ein Event kann höchstens einer Event-Reihe gleichzeitig zugeordnet sein.
- Event-Reihen werden gelöscht, wenn ihnen nach einer Änderung gar kein Event mehr zugeordnet ist.
- Die Existenz einer gespeicherten Event-Reihe und ihre öffentliche Wirkung sind bewusst nicht dasselbe.

### Wie Importer Event-Reihen erkennen

Die automatische Erkennung passiert schon beim Rohimport. Der Importer versucht dabei nicht, freie Heuristiken über Titel oder Artist-Namen abzuleiten, sondern übernimmt nur explizite Provider-Signale.

Aktuell gilt:

- `Eventim`: Wenn der Feed `esid` liefert, wird dieser Wert als stabiler Reihen-Schlüssel verwendet. `esname` dient als Reihenname. Der `eventserie`-Kontext aus dem Feed wird beim Expandieren auf die einzelnen Termine mitgenommen.
- `Reservix`: Wenn im Payload `references.eventgroup[].id` vorhanden ist, wird diese ID als Reihen-Schlüssel verwendet. `references.eventgroup[].name` wird als Reihenname übernommen.
- `Easyticket`: Der Importer übernimmt `event_id` als Reihen-Schlüssel; die einzelnen Vorstellungen werden weiterhin als eigene Events gespeichert.

Die Provider-Signale werden zunächst als `Importing::EventSeriesReference` normalisiert. `EventSeriesResolver` sorgt dann dafür, dass für einen gegebenen provider-spezifischen Schlüssel genau eine importierte `EventSeries` existiert.

Wichtig für die Einordnung:

- Eventim-Signale sind derzeit meist sehr stabil, aber in der Praxis sehr häufig vorhanden. Nicht jedes so erkannte Bündel ist automatisch eine redaktionell sinnvolle "Reihe" im engeren Sinn.
- Reservix-`eventgroup` ist fachlich unzuverlässiger. In manchen Fällen verhält sich dieses Feld eher wie ein Veranstalter- oder Container-Schlüssel als wie eine echte Reihe. Die Zuordnung bleibt deshalb technisch nachvollziehbar, muss redaktionell aber kritisch betrachtet werden.

### Wie der Merge Event-Reihen persistiert

Beim Merge wird die Serien-Referenz aus den aktuellen Rohimporten erneut gelesen und an das kanonische `Event` gehängt. Die Event-Reihe ist damit Teil des regulären Merge-Stands, ähnlich wie `source_snapshot`, `primary_source` oder Ticket-Offers.

Die Regeln dafür sind:

- Ist in den aktuellen Import-Records eine Reihen-Referenz vorhanden, wird das Event dieser `EventSeries` zugeordnet.
- Ist keine Reihen-Referenz mehr vorhanden und das Event hing bisher an einer importierten Reihe, wird die Zuordnung entfernt.
- Manuelle redaktionelle Entscheidungen haben Vorrang: Sobald ein Event `event_series_assignment = manual` oder `manual_none` hat, überschreibt der Merge diese Serien-Entscheidung nicht mehr.
- Im `source_snapshot` wird die aktuelle Serien-Herkunft mitgespeichert, damit später nachvollziehbar bleibt, aus welchem Provider-Signal die Zuordnung stammt.

Dadurch bleiben folgende Fälle sauber getrennt:

- automatische Import-Zuordnung zu einer erkannten Reihe
- manuelle redaktionelle Umgruppierung in eine andere Reihe
- manuelles bewusstes Herauslösen aus einer importierten Reihe

### Wie die Redaktion Event-Reihen im Backend verwaltet

Im Backend lassen sich Event-Reihen über die Event-Liste manuell pflegen. Die bestehende Filterung und Mehrfachauswahl ist dabei der primäre Arbeitsweg.

Die wichtigsten Abläufe sind:

- Bulk-Aktion `Als Event-Reihe zusammenfassen`: legt eine neue manuelle `EventSeries` an und ordnet alle ausgewählten Events dieser Reihe zu
- Bulk-Aktion `Aus Event-Reihe lösen`: entfernt die ausgewählten Events wieder aus ihrer aktuellen Reihe
- leere Reihen werden bei solchen Änderungen automatisch bereinigt

Die Herkunft einer Reihe bleibt sichtbar:

- importierte Reihen kommen aus den Provider-Signalen
- manuelle Reihen stammen aus der redaktionellen Bulk-Aktion

Für die Badge-Logik im Backend gilt bewusst eine redaktionelle Regel:

- In `events_list` und im Event-Editor wird `Event-Reihe` angezeigt, wenn zur `event_series_id` insgesamt mindestens zwei Events im Datenbestand existieren.
- Dabei wird nicht nach `published`, `published_at` oder Vergangenheit/Zukunft gefiltert.
- Das Backend bewertet also die gespeicherte redaktionelle Struktur, nicht die öffentliche Sichtbarkeit.

### Wie Event-Reihen im Frontend wirken

Für eine Zeitspanne auf der Kachel kann die Redaktion im Event-Editor das optionale Feld **Datumsanzeige auf der Kachel** ausfüllen, zum Beispiel mit `10.–14.02.27`. Bei einer Event-Reihe gilt der Eintrag gemeinsam für alle Termine und lässt sich bei jedem Termin bearbeiten. Er bleibt auch am 13.02. sichtbar, während die gemeinsame Kachel zum nächsten anstehenden Termin führt. Ohne Event-Reihe gilt der Text nur für das bearbeitete Event. Beginn, Ticketlinks, Kalender und die einzelnen Vorstellungen bleiben unverändert. Ist das Feld leer, erscheint wieder das normale Datum.

Solange eine manuelle Datumsanzeige eingetragen ist, behält der Import die bisherige Reihenzuordnung der betroffenen Termine bei – auch wenn der Anbieter eine andere oder keine Reihe mehr liefert. Ein Einzeltermin mit eigener Datumsanzeige bleibt entsprechend ein Einzeltermin. Preise und andere automatisch gepflegte Importdaten werden weiterhin aktualisiert. Nach dem Leeren der Datumsanzeige folgt die Reihenzuordnung beim nächsten Import wieder dem Anbieter, sofern die Redaktion sie nicht zusätzlich manuell festgelegt hat. Bereits verlorene Zeiträume lassen sich damit nicht rekonstruieren und müssen einmal erneut eingetragen werden.

Im öffentlichen Frontend gilt eine strengere, sichtbarkeitsbezogene Regel als im Backend. Für die Termin-Wolke auf Karten und in Listen muss eine Event-Reihe mindestens zwei öffentlich sichtbare Termine ab heute haben. Ist nur noch ein Termin übrig, entfällt die Wolke.

Öffentlich sichtbar bedeutet:

- `status = published`
- `published_at <= jetzt`

Für die Termin-Wolke zählen alle veröffentlichten Termine ab Beginn des heutigen Tages in der Zeitzone der Anwendung, auch außerhalb der gerade angezeigten Lane. Vergangene Termine zählen dafür nicht mit; ihre Zuordnung zur Reihe und die Terminübersicht bleiben erhalten.

Die konkreten Auswirkungen sind:

- Karten und Listen-Items bekommen die Banderole `Event-Reihe`, wenn ihre `event_series_id` öffentlich wirksam ist.
- Homepage-Lanes wie Highlights, `Alle Veranstaltungen in Stuttgart`, `Tagestipp` und die Genre-Lanes deduplizieren Event-Reihen auf einen Repräsentanten, verwenden für die Badge-Entscheidung aber die globale öffentliche Wirksamkeit der Reihe.
- Die Related-Genre-Lane auf der Event-Detailseite folgt derselben globalen Frontend-Regel.
- Die dedizierte Event-Reihen-Lane auf der Event-Detailseite zeigt alle veröffentlichten sichtbaren Events derselben Reihe, inklusive vergangener Termine, chronologisch sortiert.

Wichtig ist der Unterschied zwischen gespeicherter Zuordnung und öffentlicher Wirkung:

- Eine importierte oder manuell angelegte Event-Reihe kann im Datenmodell existieren, obwohl öffentlich aktuell nur ein einziges sichtbares Event dazugehört.
- In diesem Fall bleibt die Zuordnung im Backend sichtbar, im Frontend erscheint aber keine `Event-Reihe`-Banderole.
- Sobald ein zweiter veröffentlichter Termin ab heute vorhanden ist, erscheint die Termin-Wolke automatisch wieder.

### Wie das LLM-Enrichment funktioniert

Das LLM-Enrichment läuft auf bereits gemergten `events` und ist damit bewusst ein nachgelagerter Qualitätsschritt. Es erzeugt keine neuen Events und verändert keine Rohimporte, sondern ergänzt vorhandene Datensätze um zusätzliche redaktionelle Informationen.
Standardmäßig ist ein täglicher automatischer Lauf um `05:05` Uhr (`Europe/Berlin`) konfiguriert. Dieser Scheduler bleibt inkrementell und verarbeitet nur zukünftige Events ohne bestehendes Enrichment. Im Backend gibt es zusätzlich zwei manuelle Startmöglichkeiten: `LLM-Enrichment starten` reiht denselben inkrementellen Lauf ein, `Alle zukünftigen Events neu anreichern` startet einen bewussten Voll-Lauf für zukünftige Events und überschreibt vorhandene LLM-Enrichments.

Der Ablauf ist:

1. Zuerst wählt der Job geeignete bestehende Events aus. Inkrementelle Läufe nehmen zukünftige Events ohne Enrichment, der manuelle Voll-Lauf nimmt alle zukünftigen Events ab seinem Startzeitpunkt.
2. Jedes Event wird einzeln über die OpenAI Responses API verarbeitet. Pro Versuch wartet der Client bis zu fünf Minuten. Bei automatischen Wiederholungen meldet der Importer weiter Fortschritt, damit die Warteschlange den laufenden Import nicht vorzeitig freigibt. Scheitert die Anfrage endgültig an einem Timeout, stoppt der Lauf am betroffenen Event.
3. Vor diesem Call baut der Importer für `homepage_link`, `instagram_link`, `facebook_link` und `youtube_link` einen Suchkontext über den konfigurierten Web-Search-Provider auf.
4. Für jedes dieser vier Felder werden bis zu 10 Suchtreffer mit kontextreichen Feldern wie Titel, Snippet, angezeigtem Link, Quelle und zusätzlicher Ergebnisbeschreibung in den Prompt übernommen.
5. Das LLM liefert `genre`, `event_description`, `venue_description`, `venue_address`, `venue_external_url` sowie die vier Search-Linkfelder als Structured Output zurück. Die Struktur wird technisch per JSON Schema erzwungen; der Prompt bleibt die fachliche Anleitung. Nur die vier Search-Linkfelder dürfen aus den mitgelieferten Suchtreffern gewählt werden; `venue_external_url` kommt direkt aus Prompt und LLM-Response.
6. Anschließend wird geprüft, ob die zurückgegebenen Search-Links tatsächlich in den gelieferten Kandidatenlisten enthalten sind; `venue_external_url` wird technisch validiert.
7. Das Ergebnis wird normalisiert und als `event_llm_enrichments` am jeweiligen Event gespeichert.
8. Der Lauf protokolliert Auswahlmenge, übersprungene Events, erfolgreiche Enrichments, abgeschlossene OpenAI-Calls, Web-Search-Metriken, Cursor-Metadaten und Fehler im zugehörigen `ImportRun`. Zusätzlich speichert der Job eine API-Call-Liste mit OpenAI-Requests, Web-Search-Requests und Web-Search-Cache-Hits, die auf der Job-Detailseite sichtbar ist.

Fachlich ist wichtig:

- Das Enrichment arbeitet auf dem bestehenden Event-Bestand nach dem Merge.
- `event_description` bündelt die belastbaren Informationen zu Artist, Projekt/Produktion und konkretem Eventformat in einem einzigen zusammenhängenden Beschreibungstext.
- `EventLlmEnrichment.venue`, `venue_description`, `venue_external_url` und `venue_address` bleiben als Rohdaten erhalten.
- Auf öffentlichen Event-Detailseiten erscheinen die Location-Adresse, Website und Route im Infobereich. Der beschreibende Location-Text wird dort nicht angezeigt; er bleibt im Backend gespeichert.
- `homepage_link`, `instagram_link`, `facebook_link` und `youtube_link` werden vom LLM nur aus den gelieferten Top-10-Kandidaten des konfigurierten Search-Providers ausgewählt.
- `venue_external_url` wird direkt vom LLM aus Venue-Name und Event-Kontext ermittelt und anschließend technisch validiert.
- Die Search Provider `serpapi` und `openwebninja` bleiben austauschbar; beide liefern denselben normalisierten Suchkontext an den Prompt.
- Hat ein Event bereits eine zugeordnete `Venue`, ändert ein LLM-Lauf weder die Venue-Zuordnung noch `Venue.name`.
- Passt `EventLlmEnrichment.venue` zu der bereits zugeordneten `Venue`, dürfen `Venue.description`, `Venue.external_url` und `Venue.address` aus dem Enrichment nur dann ergänzt werden, wenn das jeweilige Venue-Feld noch leer ist. Bereits gepflegte Werte werden nicht überschrieben.
- Weicht `EventLlmEnrichment.venue` von der bereits zugeordneten `Venue` ab, bleibt die bestehende Venue vollständig unverändert.
- Hat ein Event noch keine zugeordnete `Venue`, darf aus `EventLlmEnrichment.venue` eine passende Venue gesucht oder neu angelegt und dem Event zugeordnet werden.
- In genau diesem Fallback-Fall dürfen zusätzlich `Venue.description`, `Venue.external_url` und `Venue.address` aus `EventLlmEnrichment.venue_description`, `venue_external_url` und `venue_address` gesetzt werden; auch hier werden bereits vorhandene Werte der gefundenen oder neu angelegten Venue nicht überschrieben.
- Im Event-Editor kann zusätzlich ein manueller LLM-Enrichment-Lauf für genau ein einzelnes gespeichertes Event gestartet werden. Dieser Lauf überschreibt vorhandene Enrichment-Daten bewusst, umgeht den Web-Search-Cache und reiht sich ebenfalls seriell in die bestehende LLM-Queue ein.
- Fehlgeschlagene oder abgebrochene Sammelläufe können im Backend fortgesetzt werden. Die Fortsetzung erzeugt einen neuen `ImportRun`, übernimmt den ursprünglichen Auswahlzeitpunkt und startet beim zuletzt begonnenen Event erneut. Wenn kein aktuelles Event gespeichert wurde, geht es nach dem letzten erfolgreich abgeschlossenen Event weiter. Auch nach einem inkrementellen Lauf verarbeitet die Fortsetzung ab dieser Stelle bereits angereicherte Events erneut. Dabei können zusätzliche API-Kosten entstehen.
- Es dient der redaktionellen Verdichtung, nicht der Dubletten-Erkennung.
- Modellname und Prompt-Vorlage werden über `app_settings` im Backend konfiguriert.
- Fehlerhafte Einzelantworten sollen im Laufprotokoll sichtbar sein, ohne zwangsläufig den kompletten Prozess unbrauchbar zu machen.

Im Backend spiegeln die Run-Status dabei die fachliche Koordination wider:

- `queued`: Der Lauf ist angelegt und wartet auf seinen Platz in der seriellen Queue.
- `running`: Der Worker hat den Lauf übernommen und verarbeitet ihn aktiv.
- `stopping`: Für einen laufenden Run wurde ein kooperativer Stop angefordert.
- `canceled`: Der Lauf wurde vor oder während der Verarbeitung beendet.
- `failed`: Der Lauf ist mit einem Fehler oder Timeout beendet worden.

Queued LLM-Enrichment-Runs lassen sich im Backend abbrechen, bevor sie gestartet werden. Der nächste wartende Run rückt dann automatisch nach. Abgebrochene oder fehlgeschlagene Voll-Läufe bleiben als Audit-Trail erhalten; eine Fortsetzung wird immer als neuer Queue-Run eingereiht.

Für Merge-, Provider- und LLM-Läufe gilt außerdem: Wenn ein Run nach einem Stop-Wunsch oder allgemein nach Start über seine Heartbeat-/Stale-Timeouts hinaus keine Fortschrittsupdates mehr schreibt, wird er beim nächsten Aufruf der Importer-Übersicht automatisch freigegeben statt dauerhaft auf `running` oder `stopping` zu hängen.

### Wie Genres und Sub-Genres funktionieren

Events haben zwei getrennte Genre-Ebenen:

1. `genres` sind statische Obergenres aus der festen Liste im Code. Sie steuern die Homepage-Genre-Lanes, Genre-Lane-Routen, Suche, Related-Lanes und die primäre Genre-Zuordnung eines Events.
2. `sub_genres` sind freie, fachliche Sub-Genres. Sie ersetzen die früheren freien Event-Genres und werden für präzisere Detailansichten und die Textsuche genutzt.

Das LLM-Enrichment ermittelt pro Event beide Ebenen in einem Lauf. Dabei muss `genres` 1 bis 3 Werte aus der statischen Liste enthalten, während `sub_genres` 1 bis 4 frei abgeleitete fachliche Begriffe enthält. Bei jedem erfolgreichen Enrichment-Lauf werden die bestehenden Genre- und Sub-Genre-Zuordnungen des Events ersetzt.

Die Auswahl der Homepage-Genre-Lanes wird im Backend unter `Einstellungen` aus der statischen Genre-Liste gepflegt. Dieselbe Auswahl steuert auch die kompakte Genre-Navigation auf der Startseite; wenn dort keine Genres aktiviert sind, erscheinen auf der Startseite keine Genre-Lanes und keine Genre-Navigation. Dort kann zusätzlich eine Genre-Tag-Cloud aktiviert werden, die unter den Genre-Lanes weitere statische Genres mit kommenden öffentlichen Events verlinkt. Es gibt keinen separaten Genre-Gruppierungsjob und keine Snapshot-Auswahl mehr.

Die aufklappbare Genre-Liste in der Suche zeigt auf Desktop und Mobil alle öffentlichen Genres in der festgelegten Reihenfolge, unabhängig von der Auswahl der Homepage-Lanes.

Öffentliche Eventlisten und Suchergebnisse starten mit höchstens 20 Kacheln und laden weitere beim Scrollen oder über „Mehr Events laden“ nach. Die Suche zeigt weiterhin die Gesamtzahl der Treffer und behält einzelne Termine einer Event-Reihe sowie ihre Trefferreihenfolge bei. Für eine Suchanfrage wird der aufwendige Textabgleich einmal ausgeführt; Trefferzahl, Kacheln und Seitennavigation verwenden dessen Event-IDs innerhalb derselben Anfrage wieder. „Heute in Stuttgart“ enthält ausschließlich Veranstaltungen des aktuellen Tages in der Zeitzone der Anwendung. Die Seite „Alles aus Stuttgart“ zeigt ohne Filter alle veröffentlichten Termine ab heute in chronologischer Reihenfolge, auch über Monatsgrenzen hinweg. Die Filterleiste zeigt „Alles“, Genre, Location, Monat und Kalender in dieser Reihenfolge; „Alles“ setzt sämtliche Filter zurück. Ohne Monatsauswahl steht dort „Monat“. Über „Tag wählen“ lässt sich ein einzelner Tag oder ein Zeitraum auswählen: Im Modus „Zeitraum“ zuerst das Startdatum, dann das Enddatum anklicken. Beide Tage sind eingeschlossen, auch über Monatsgrenzen hinweg. Dieselbe Umschaltung zwischen „Einzelner Tag“ und „Zeitraum“ gibt es im Kalender am Suchfeld. Ein erneuter Klick auf den jeweiligen Kalender-Button schließt den geöffneten Kalender. Auf der Startseite erscheint dieselbe Filterleiste beim Scrollen unter dem Header, auf Desktop ohne „Alles“-Button; eine Auswahl führt direkt zur entsprechend gefilterten Seite „Alles aus Stuttgart“. Auf dem Handy reicht die Filterleiste über die volle Bildschirmbreite und bleibt einzeilig mit „Alles“, Genre, Location und dem Kalender ohne Text. Auf der Startseite ist „Alles“ hell und nicht als aktiv markiert; der Button führt zur vollständigen Übersicht. Der Monatsbutton entfällt mobil. Beim Scrollen dockt sie unter dem Header an. Genre und Location lassen sich im jeweiligen Dropdown über ein Suchfeld eingrenzen; erst die Auswahl eines Eintrags filtert die Veranstaltungen. Eine zusätzliche „Heute in Stuttgart“-Lane gibt es auf dieser Seite nicht. Die zusätzliche Genre- und News-Leiste entfällt im Header auf allen öffentlichen Seiten, auch beim Scrollen; Logo, Suche, Merkliste und Menü bleiben sichtbar. Auf Desktop führt der feste Header-Button „Alles aus Stuttgart“ auf allen öffentlichen Seiten direkt zur Übersicht – vor und nach dem Scrollen. Der Menüeintrag heißt ebenfalls „Alles aus Stuttgart“. Rechts neben der Überschrift lässt sich über zwei dezente Symbole zwischen Liste und Kacheln mit Bild wechseln; die aktive Ansicht ist schwarz markiert. Auf Desktop wandert die Umschaltung beim Andocken in die Filterleiste und beim Zurückscrollen wieder an die Überschrift. Mobil bleibt sie neben der Überschrift. Die Standardansicht ist die Liste; beim Umschalten bleiben die Filter erhalten, beim Filtern und Nachladen bleibt die gewählte Ansicht bestehen.

Beim Nachladen muss derselbe Kartentyp wie in der ersten Reihe verwendet werden (`design_cards`). Wenn nur die erste Reihe korrekt aussieht und weitere Reihen zusammengedrückt erscheinen, zuerst den Kartenmodus der Nachlade-Anfrage prüfen.

Promotion Banner für Events und News werden im jeweiligen Backend-Editor im Tab `Einstellungen` gepflegt. Mehrere Banner können gleichzeitig aktiv sein. Die `Lane-Position` ist 1-basiert und bestimmt, vor welcher sichtbaren Startseiten-Lane der Banner erscheint; Positionen hinter der letzten sichtbaren Lane werden vor dem Slot für gespeicherte Events angehängt.

Der Tourtitel (`Titel` im Event-Editor) ist optional und kann auch bei bestehenden Events geleert werden. Der Künstlername bleibt erforderlich.

Abgesagte Events erscheinen nicht im Highlightbereich der Startseite (Slider, Kacheln und Event-Videos). In „Alles aus Stuttgart“ und auf ihrer Detailseite bleiben sie mit dem Hinweis „Abgesagt“ sichtbar. Ausverkaufte Events bleiben weiterhin als Highlights sichtbar. Maßgeblich ist derselbe öffentliche Ticketstatus wie auf der Detailseite, einschließlich manueller Ticket-Übersteuerungen.

Die Startseiten-Highlights passen ihre Auswahl an die Bildschirmbreite an: Zwischen 768 und 1279 Pixeln stehen vier größere Event-Kacheln neben dem Hauptslider. Auf Laptopbreiten von 1280 bis 1535 Pixeln hat das Kachelraster drei Spalten und rechts daneben die hochkantige Video-Kachel. Dafür werden weniger Events gezeigt; breite und hohe Bildformate bleiben erhalten. Slider, Kacheln und Video wachsen dort gemeinsam bis knapp an den unteren Rand des anfangs sichtbaren Browserfensters. Ab 1536 Pixeln erscheint das vollständige Raster mit vier Spalten und Video. Auf dem Handy bleibt die horizontal scrollbar angeordnete Event-Reihe erhalten. Zur vollständigen Übersicht führen die Überschrift `Unsere Highlights` und der Link `Alle Highlights anzeigen`, der mobil unter den Highlight-Kacheln steht.

Die Genre-Reihen auf der Startseite lassen sich auf größeren Bildschirmen wie „Heute in Stuttgart“ über Vor- und Zurück-Pfeile durchblättern. Weitere Events werden bei Bedarf nachgeladen. Auf dem Handy werden die Reihen durch Wischen bedient.

Mobil bleibt die Seite im Hintergrund stehen, solange Menü, Suche oder Merkliste geöffnet sind. Längere Inhalte lassen sich innerhalb des geöffneten Bereichs scrollen. Nach dem Schließen bleibt die vorherige Seitenposition erhalten.

### Kennzahlen in "Importer Jobs"

Im Backend zeigen die Tabellen `Importer Jobs` und `Importer Job #...` absichtlich verschiedene Ebenen der Import-Pipeline. Die Spalten haben dieselbe Bedeutung wie die Hover-Texte im UI:

- `Raw Imports`: Provider-Importer zeigen hier die Anzahl der in diesem Lauf geschriebenen `RawEventImport`-Zeilen. Beim Merge ist es die Anzahl der aktuellen normierten Import-Records nach Auswahl des neuesten Rohimports je `source_identifier`.
- `Merge Groups`: Nur beim Merge befüllt. Zeigt, wie viele providerübergreifende Gruppen nach Dublettenzusammenführung über normalisierten Artist-Namen und Startzeit entstanden sind.
- `Filtered`: Nur bei Provider-Läufen befüllt. Zeigt, wie viele Quelldatensätze die Orts- und Importfilter passiert haben.
- `Inserts`: Bei Provider-Läufen entspricht das den geschriebenen Rohimporten dieses Laufs. Beim Merge ist es die Anzahl neu angelegter `Event`-Datensätze.
- `Updates`: Nur beim Merge befüllt. Zählt bestehende `Event`-Datensätze, die in diesem Lauf aktualisiert wurden. Dabei überschreibt der Merge `start_at`, `doors_at`, `venue`, `min_price`, `max_price`, `primary_source`, `source_fingerprint` und `source_snapshot`. Die Banderole bleibt unverändert.
- `Similarity Duplicates`: Nur beim Merge befüllt. Das ist keine zusätzliche dritte Menge neben `Inserts` und `Updates`, sondern eine Teilmenge der `Updates`. Gezählt werden nur Fälle, in denen das Ähnlichkeits-Matching einen Import-Record einem bestehenden Event zuordnet.
- `Collapsed Records`: Nur beim Merge befüllt. Das ist `Raw Imports - Merge Groups` und zeigt, wie viele aktuelle Rohimporte schon vor dem finalen Event-Upsert zu gemeinsamen Merge-Gruppen zusammengefasst wurden.

Wichtig für die Interpretation:

- Die Summen der Provider-Läufe sind nicht direkt mit `Inserts + Updates` aus dem Merge vergleichbar.
- Gründe dafür sind erstens mehrere Rohimporte derselben Quelle mit identischem `source_identifier`, von denen im Merge nur die jeweils neueste Version berücksichtigt wird, und zweitens die providerübergreifende Gruppierung mehrerer Quellen auf denselben Termin.
- `Similarity Duplicates` sind bereits in `Updates` enthalten und dürfen deshalb nicht zusätzlich aufaddiert werden.
- Der angezeigte Status eines Jobs ist nicht nur ein Active-Job-Snapshot, sondern Teil der fachlichen Run-Koordination. Besonders bei LLM-Enrichment zeigen `queued`, `running` und `stopping`, wie mehrere Anforderungen seriell über dieselbe Import-Queue abgearbeitet werden.
- Bei LLM-Enrichment-Runs zeigt die Job-Detailseite zusätzlich die dokumentierten API Calls. Dort sind OpenAI-Aufrufe, Web-Search-Aufrufe und Web-Search-Cache-Hits mit Provider, Operation, Status, Event-Bezug, Dauer und Payload-Details sichtbar.

## Wo man im Code typischerweise hinschaut

- `app/controllers/public` für öffentliche Seiten
- `app/controllers/backend` für Redaktion und Administration
- `app/models` für Domänenlogik und Persistenz
- `app/services` für fachliche Abläufe wie Import, Merge, Blog und Newsletter
- `app/queries` für Listen- und Lesezugriffe
- `app/jobs` für Hintergrundverarbeitung
- `app/javascript/controllers` für Stimulus-Verhalten
- `lib/tasks` für operative Rake-Tasks

## Lesende RUSS-Live-API für Russ Team

`GET /api/v1/russ-live/events?from=2027-01-01&to=2027-12-31` liefert alle
veröffentlichten RUSS-Live-Einzeltermine im eingeschlossenen Berliner Datumsbereich.
Sie verwendet dieselbe Veranstalterzuordnung wie `/russ-live`, stabile Termin-IDs
und die vorhandenen Event-/Reihendaten. Die Antwort ist vollständig und hat keine
Seitennavigation. Das Limit beträgt 60 Anfragen pro IP und Minute; Fehler liefern
400, 401, 429 oder 5xx und dürfen keinen lokalen Bestand ersetzen.

Jeder Abruf benötigt den geheimen Header `X-Russ-Live-Api-Key`. Der GitHub-Ablauf
übergibt `STAGING_RUSS_LIVE_API_TOKEN` aus dem Environment `staging` beziehungsweise
`RUSS_LIVE_API_TOKEN` aus `production` als geheime Laufzeitvariable
`RUSS_LIVE_API_TOKEN` an die App. Diese Werte müssen getrennt eingerichtet sein;
ohne ausreichend langen Wert bricht die Deployment-Vorbereitung ab.
Alternativ liest die App `russ_live_api.token` aus Rails-Credentials; ein dort
vorhandener Wert hat Vorrang und muss mit dem Integrationspartner übereinstimmen.
Einen zufälligen Schlüssel mit mindestens 32 Bytes
verwenden, etwa 64 Hex-Zeichen aus `openssl rand -hex 32`, und ausschließlich
serverseitig beim autorisierten Dienst speichern. Ohne ausreichend langen
konfigurierten Schlüssel bleibt die API geschlossen (503); ein fehlender oder
falscher Client-Schlüssel führt zu 401. Staging verwendet einen eigenen Schlüssel
und benötigt zusätzlich den bestehenden Basic-Auth-Zugang. Einrichtung,
Schlüsselwechsel und konkrete Aufrufe für beide Umgebungen beschreibt der
[API-Vertrag](docs/api/russ-live-v1.md#aufrufe-durch-russ-team).

Russ Team darf seinen Bestand im Zeitraum erst nach einem erfolgreichen,
vollständig geprüften Abruf übernehmen; bei Fehlern behält es seine Daten.
Der [API-Vertrag für die Integration](docs/api/russ-live-v1.md) erklärt
IDs, Absagen, Änderungszeitpunkte, Abgleich und lokale Beispielaufrufe.
Dort sind auch [OpenAPI](docs/api/russ-live-v1.openapi.yaml) und
[synthetische Beispiele](docs/api/examples/russ-live-events.json) verlinkt.
Die Migration ergänzt lediglich den API-Änderungszeitpunkt an vorhandenen Events;
es gibt keine zweite Konzertliste. Vor dem lokalen Start `mise exec -- bin/rails db:migrate`
ausführen. Produktion und Staging folgen weiterhin dem regulären GitHub-Ablauf.

## Lokal entwickeln

### Voraussetzungen

- Ruby 4.0.10 in der Projektversion
- PostgreSQL 19
- Node.js und npm
- ein lokales Bildverarbeitungs-Backend für Active Storage, bevorzugt `libvips`, alternativ ImageMagick
- Poppler mit `pdftoppm` für die PDF-Vorschauen in den Integrationstests (`brew install poppler` unter macOS, `sudo apt-get install poppler-utils` unter Ubuntu)
- FFmpeg für die serverseitige Komprimierung redaktionell hochgeladener Highlight-Videos

Für die lokale Entwicklung und für den Produktionscontainer gilt dieselbe Ruby-Version. Kamal rollt die App als Docker-Image aus; der Produktionshost selbst braucht deshalb kein separates systemweites Ruby 4.

Wenn beim Laden von Bildvarianten Fehler wie `executable not found: "convert"` auftreten, fehlt lokal meist das ImageMagick-Kommandozeilenwerkzeug. In diesem Projekt ist `libvips` die bevorzugte Option; ohne `libvips` oder ImageMagick können verkleinerte Vorschaubilder und Web-Varianten nicht erzeugt werden.

### Bilder und Videos hochladen

Im Backend sind pro Direktupload **bis einschließlich 25 MiB** erlaubt (26.214.400 Byte). Größere Dateien meldet der Browser vor dem Hochladen. Eine vorhandene Vorschau und die bisherige Auswahl im Editor bleiben erhalten. Beim Einfügen eines zu großen Bildes bleibt markierter Text stehen. Bei einer Mehrfachauswahl werden die passenden Bilder weiterverarbeitet.

**Logos** werden mit dem Formular übertragen. Beim Sammelimport teilen sich alle Dateien eine Anfrage. Der Browser zählt die Formulardaten mit und reserviert etwas Platz für die Übertragung der einzelnen Felder. Bei einer Warnung die Logos verkleinern oder auf mehrere Importe verteilen. Wird ein zu großer Ersatz ausgewählt, bleibt die vorige Auswahl im Feld erhalten.

**Highlight-Videos** in MP4, MOV oder WebM vor dem Hochladen bei Bedarf kürzen oder stärker komprimieren. FFmpeg erstellt das weboptimierte MP4 erst beim Speichern. Ein 80-MB-Video würde daher bereits beim Upload abgelehnt. Die Grenze gilt für Videos im Hoch- und Querformat, auch in den Homepage-Einstellungen.

**Technik und Grenzen.** [Rails](app/controllers/concerns/direct_upload_limit.rb) prüft die gemeldete Größe vor dem Anlegen des Active-Storage-Eintrags und liefert die Grenze an die [Browserprüfung](app/javascript/controllers/upload_limit_controller.js). [nginx](config/nginx.conf.template) begrenzt die tatsächliche Anfrage. Eine Anpassung für größere Videos braucht eine eigene Prüfung von Übertragungsdauer, temporärem Speicher und FFmpeg-Last. Der gemeinsame Uploadpfad hat derzeit dieselbe Grenze für alle Dateitypen. Abgebrochene Übertragungen können weiterhin Einträge ohne Datei hinterlassen. Die Größenprüfung bereinigt keine vorhandenen Einträge oder Dateien.

### Schnellstart

Auf einem neuen Mac installieren und starten `brew install postgresql@19`
und `brew services start postgresql@19` den Datenbankserver. Bei einem
bestehenden Cluster zuerst alle Datenbanken sichern und mit `pg_upgrade`
oder Dump und Restore übernehmen. Stuttgart und Russ verwenden standardmäßig
denselben lokalen Server auf Port 5432. Prüfe mit
`psql -d postgres -c 'SHOW server_version'` die Serverversion und mit
`pg_dump --version` den Backup-Client. Beide sollten Version 19 melden.

```bash
mise exec -- bin/setup
mise exec -- bin/dev
```

`bin/dev` startet die lokale Entwicklungsumgebung mit Rails, Job-Verarbeitung sowie JavaScript- und CSS-Watchern.

### Wichtige Kommandos

```bash
mise exec -- bin/rails test
mise exec -- bin/rails console
mise exec -- bin/rake -T
mise exec -- bin/ci
```

### KI-gestützte Entwicklung

Das Repository ist für Codex mit dem [Superpowers-Plugin](https://github.com/obra/Superpowers) vorbereitet.

Superpowers ergänzt Codex um verpflichtende Skill-Workflows für Planung, Umsetzung, Debugging und Verifikation. Die Codex-Feature-Flag `multi_agent = true` ist aktiviert, damit Skills mit Subagents wie `dispatching-parallel-agents` und `subagent-driven-development` `spawn_agent`, `wait_agent` und `close_agent` nutzen können. Wenn ein Skill auf eine Aufgabe passt, muss er vor der eigentlichen Arbeit gelesen und befolgt werden.

### Locust / Lasttest

Für vorsichtige Read-only-Lasttests gibt es ein manuelles Locust-Skript unter `test/locust/locustfile.py`. Es ist bewusst nicht Teil von `bin/ci` und testet nur öffentliche `GET`-Seiten.

Lokal gegen die Entwicklungsumgebung:

```bash
bin/dev
locust -f test/locust/locustfile.py --host http://127.0.0.1:3000
```

Konservativer headless Smoke-Test lokal:

```bash
locust -f test/locust/locustfile.py \
  --host http://127.0.0.1:3000 \
  --headless \
  --users 2 \
  --spawn-rate 1 \
  --run-time 1m
```

Konservativer headless Smoke-Test gegen Production:

```bash
locust -f test/locust/locustfile.py \
  --host https://stuttgart-live.de \
  --headless \
  --users 3 \
  --spawn-rate 1 \
  --run-time 2m
```

Wichtig für den Ablauf:

- Der Host wird immer explizit über `--host` gesetzt und nicht im Skript fest verdrahtet.
- `on_start` entdeckt Event- und News-Detailseiten aus den öffentlichen HTML-Listen. Wenn keine Detailseiten gefunden werden, fällt der Test automatisch auf stabile Index-Seiten zurück.
- Für erste Production-Läufe nur kleine Nutzerzahlen, niedrige Spawn-Rate und kurze Laufzeiten verwenden. Keine aggressiven Ramp-ups ohne vorherige Abstimmung.
- Bei der Auswertung zuerst auf HTTP-Fehlerquote, p95/p99 sowie einzelne auffällige Request-Gruppen wie `GET /events/:slug` und `GET /news/:slug` schauen.

Für lokales oder staging-nahes Profiling von `/` und `/events` lassen sich zusätzlich opt-in Header aktivieren:

```bash
curl -sD - -o /dev/null \
  -H 'X-Stuttgart-Live-Profile: 1' \
  'http://127.0.0.1:3000/events?filter=all'
```

Die Antwort enthält dann `X-Stuttgart-Live-Profile` und `Server-Timing` mit Wall-Time, View-Zeit und SQL-Zeit. Das ist nur für gezielte Analyse gedacht und bewusst nicht standardmäßig aktiv.

### Reproduzierbare Performancechecks

`script/performance/measure.mjs` misst anonyme vollständige Navigationen seriell mit Lighthouse 13.5.0 und einem installierten Chrome. Voraussetzungen sind Node 24 und die mit `yarn install --frozen-lockfile` installierten Dev-Abhängigkeiten. Es wird kein Browser heruntergeladen. Chrome wird automatisch gefunden; alternativ `CHROME_PATH` setzen oder `--chrome-path /pfad/zu/chrome` übergeben. Jeder Aufruf verwendet einen neuen Browser mit frischem Profil und Storage-Reset; Einwilligung, Scrollen und Interaktionen gehören nicht zu diesem Test.

Der kleine öffentliche Check umfasst Startseite, News und FAQ:

```sh
node script/performance/measure.mjs --base-url https://stuttgart-live.de \
  --profile mobile --repeats 3 --connection fixed --server-cache unknown \
  --output output/performance/public
```

Für den vollständigen Vergleich enthält `script/performance/routes-audit.json` die acht öffentlichen Audit-Routen. Veraltete Inhalte vor einem neuen Vergleich durch repräsentative öffentliche Seiten ersetzen und für Vorher/Nachher dieselbe Auswahl verwenden. Eigene JSON-Listen haben die Form `[{"id":"event","path":"/events/beispiel"}]`; die ID ist eine generische Kategorie ohne private Angaben. Routen bleiben auf derselben Basisdomain, URL-Zugangsdaten sind nicht erlaubt.

```sh
node script/performance/measure.mjs --base-url https://stuttgart-live.de \
  --urls script/performance/routes-audit.json --profile mobile,desktop --repeats 3 \
  --connection mobile-5g --server-cache unknown \
  --output output/performance/before-5g
```

Für einen lokalen Vergleich dieselben Optionen mit `--base-url http://localhost:3000 --connection loopback` verwenden. Den Entwicklungsserver mit `mise exec -- bin/dev` auf Port 3000 starten. Entwicklungsmodus und Servercaches unterscheiden sich von Produktion; daraus folgt kein Produktionsvergleich. Optional dokumentiert `--release <Git-SHA>` den tatsächlich gemessenen Serverrelease, andernfalls steht dort `unknown`.

Mobile nutzt direktes DevTools-Throttling: 412 × 823, DPR 1.75, Latenz 562.5 ms, Download 1474.5600000000002 Kbit/s, Upload 675 Kbit/s und CPU-Faktor 4. Desktop nutzt 1350 × 940, DPR 1, keine künstliche Netzwerkdrosselung und CPU-Faktor 1. Die gespeicherten Simulationswerte für RTT/Throughput steuern diese Messung nicht. Ausgewertet werden beobachtete Tracewerte, kein simulierter LCP-Ersatz. Die tatsächliche Browser-UA und die emulierte UA stehen je Lauf im JSON; Chrome-Updates können Vergleiche beeinflussen.

`--connection` muss `mobile-5g`, `fixed`, `github-runner`, `loopback` oder `unknown` sein. Der Servercache wird nur deklariert, niemals durch die CLI geleert: `--server-cache cold|warm|mixed|unknown` angeben. Kalte und warme Serverzustände separat und kontrolliert prüfen. Die historische Messung vom 20. Oktober über die gestörte DSL-Verbindung ist keine gepaarte Vorhermessung für spätere 5G-Läufe. Vor einer Auslieferung eine frische Baseline auf dem unveränderten Produktionsrelease erfassen; nachher Verbindung, Browser, Profil und Servercachezustand gleich halten und deklarieren. Während einer Messung keine CI, Bildbuilds oder schweren lokalen Jobs ausführen. Für laufende Trends denselben Runner verwenden; Netzwerkidentität und Bandbreite werden nicht ermittelt.

Unter dem ignorierten, vom Docker-Build ausgeschlossenen `output/performance/` entstehen `summary.json`, `runs.csv` und `summary.html`. Sie enthalten ausgewählte Zahlen, generische Routen-IDs, Werkzeug-/Profilmetadaten sowie Fehlerkategorien; keine Roh-LHR, Traces, Seitentitel, vollständigen URLs, Queries, Header, Cookies oder Netzwerkfehlertexte. Eingabelisten mit privaten Pfaden separat behandeln und niemals als Artefakte hochladen. JSON/CSV enthalten je Lauf auch Transferbytes und Requestzahl, soweit Lighthouse sie liefert. Mediane und gültige Samples/Versuche je Route und Profil bleiben sichtbar; Fehler werden nicht als schnelle Nullwerte gewertet. Drei Läufe sind ein Diagnosesignal, kein „Good“-Nachweis.

Exitcode **0** bedeutet Labormedian LCP ≤ 2500 ms und CLS ≤ 0,1; **2** bedeutet eine Überschreitung dieser Budgets. FCP ≤ 1800 ms und TTFB ≈ 800 ms sind ausgewiesene Diagnoseziele, TBT wird separat ohne erfundenes Budget berichtet. **1** bedeutet Infrastruktur-, Transport-, Browser-, Timeout- oder Messdatenfehler und hat Vorrang vor Code 2; gleichzeitig erkannte Budgetüberschreitungen bleiben im Bericht. Standardtimeout ist 120 Sekunden je Navigation (`--timeout-ms` 10000–300000); `--repeats` erlaubt 1–10. Bei Ablauf beendet der Worker auch einen noch startenden Chrome; spätestens nach zwei zusätzlichen Sekunden erzwingt der Elternprozess das Ende der eigenen erfassten Prozessgruppe und des Workers. Es gibt keine automatischen Wiederholungen fehlgeschlagener Abrufe. Fehlende Feld-INP-Werte werden niemals aus TBT oder synthetischen Interaktionen ersetzt: Feldziel bleibt INP ≤ 200 ms und wird ausschließlich mit den nachfolgend beschriebenen echten Nutzerwerten bewertet.

Der Workflow **Public Performance Check** läuft montags und manuell auf GitHub mit neun seriellen mobilen Navigationen für Startseite/News/FAQ und sieben Tagen Artefaktaufbewahrung. Er benötigt keine neuen Secrets und nimmt keine produktiven Schreibaktionen vor. Er ist ein Diagnoseworkflow; die bestehenden Main-Checks, Staging-Nachweise und menschlichen Produktionsfreigaben bleiben der Auslieferungsweg. Navigationstests ersetzen weder Feldbeobachtung noch Server-/Queue- und Kapazitätsdiagnose auf dem CX33.

### Reale Web Vitals mit Analytics-Einwilligung

Auf öffentlichen Seiten lädt die App die fest versionierte Standardbibliothek `web-vitals` 6.2.3 erst nach Analytics-Einwilligung und nur mit einem auf dem aktuellen Host freigegebenen, bereits konfigurierten GA4-Ziel. Gespeicherte Zustimmung funktioniert ebenso wie eine spätere Auswahl im Datenschutzdialog. Ohne Zustimmung, ohne Ziel oder nach Widerruf werden keine Metrikereignisse gesendet; ein Widerruf während des Ladens verhindert auch die Registrierung. Backend, Login und Passwortseiten verwenden Backend-Assets und nehmen an dieser Messung nicht teil. Es gibt keinen neuen Collector oder zusätzlichen Trackingdienst.

Das GA4-Ereignis `web_vital` enthält `metric_name` (LCP, INP, CLS, FCP, TTFB), `metric_value` (aktueller Gesamtwert), `value` (numerisches Delta seit dem vorherigen Report), `metric_unit` (`ms`, bei CLS `score`), `metric_id` (zufällige ID der einzelnen Messung), `device_segment` (mobile bis 767 px, tablet bis 1023 px, sonst desktop), `route_pattern`, `release` und `navigation_type`. `release` ist ausschließlich eine validierte Git-SHA aus `SENTRY_RELEASE`, sonst `unknown`. Die Route ist eine Rails-Routenvorlage wie `/events/:slug`, niemals ein aufgelöster Eventname. Diese Ereignisse überschreiben außerdem den geerbten GA-Seitenkontext mit der Routenvorlage und leerem Titel/Referrer. Suchbegriffe, URL-Parameter, vollständige URLs, DOM-Inhalte und Nutzer-/Sitzungskennungen werden vom Adapter nicht übertragen. Das verändert die bestehenden Analytics-Seitenaufrufe nicht.

Die Population sind vollständige Dokumentaufrufe und echte BFCache-Wiederherstellungen. Die Beobachter werden pro Dokument einmal registriert, ohne zusätzliche Turbo- oder Soft-Navigation-Messpopulation. Bei später Zustimmung können gepufferte Browserwerte zum ursprünglichen Dokument gehören; dessen Routenvorlage bleibt auch nach Turbo-Wechseln erhalten. BFCache erhält neue Metrik-IDs und die Route zum Zeitpunkt der Wiederherstellung. Wird die Bibliothek erstmals nach einer bereits abgeschlossenen BFCache-Wiederherstellung durch Zustimmung geladen, kann sie diese vergangene Persisted-Pageshow-Population nicht rückwirkend rekonstruieren. Vor Metrik-Callbacks wird die gespeicherte Einwilligung erneut angewendet, damit auch ein Widerruf in einem anderen Dokument gilt. Spätere Turbo-Wechsel ändern diese Zuordnung nicht. Messungen können mehrere Reports mit derselben ID liefern; nicht unterstützte Browser-APIs, Hintergrundaufrufe ohne Paint und Besuche ohne Interaktion liefern gegebenenfalls nicht alle Werte. INP benötigt echte Interaktionen. Diese Werte messen keine asynchrone Suchantwortlatenz; dafür bleiben gezielte Anfrage-/Servermessungen erforderlich.

Für die Auswertung in GA4 ereignisbezogene benutzerdefinierte Dimensionen für `metric_name`, `metric_unit`, `device_segment`, `route_pattern`, `release` und `navigation_type` sowie eine benutzerdefinierte Messgröße für `metric_value` anlegen. Die hochkardinale `metric_id` für die Gruppierung im Export behalten, statt sie als gewöhnliche Berichtsdimension zu registrieren. Für Verteilungen im BigQuery-Export oder einer geeigneten API-Auswertung je Metrik-ID die Deltas summieren; alternativ pro ID den letzten Gesamtwert verwenden. Erst diese einzelnen Messungen nach Metrik, Gerät und Routenvorlage gruppieren und das 75. Perzentil bestimmen. Ein Mittelwert über Ereigniszeilen oder deren p75 würde wiederholte Reports übergewichten. Beim Delta-Ansatz können Widerruf, geschlossene Tabs und verlorene Reports unvollständige Reihen ergeben.

Immer Anzahl der Messungen, Zeitraum und Geräte-/Routenverteilung mit ausweisen: Nur zustimmende Besuche auf freigegebenen Hosts werden erfasst, also keine vollständige oder unverzerrte Nutzerpopulation. Nach einem Release sind 24 Stunden und sieben Tage erste Signale; für eine belastbare Einordnung zusätzlich das vollständige rollierende 28-Tage-Fenster betrachten. Lokale Browser- oder Labortests belegen die Integration, keinen repräsentativen Feld-INP und keine garantierte Einstufung als „Good“. Die Dimensionen und Exporte werden im Analytics-Konto eingerichtet; die App legt sie nicht automatisch an.

## Wichtige Konfiguration

Nicht jede Variable wird in jeder Umgebung gebraucht. Für den Alltag sind diese Gruppen wichtig:

- `config/credentials.yml.enc`: `EASYTICKET_*`, `EVENTIM_USER`, `EVENTIM_PASS`, `EVENTIM_FEED_KEY`, `RESERVIX_API_KEY`, `RESERVIX_EVENTS_API`, `SERPAPI_API_KEY`, `openwebninja.api_key`, `mailjet.api_key`, `mailjet.secret_key`, `mailjet.list_id`, optional `mailjet.api_endpoint`, optional `mailjet.sender`, `SMTP_*`, `mailer.from`, `sentry.dsn`, `meta.app_id`, `meta.app_secret`, optional `meta.instagram_app_id`, `meta.instagram_app_secret`, `meta.instagram_redirect_uri`
- Google Analytics Measurement-ID: `config.x.google_analytics_measurement_id` in `config/application.rb`; sie wird nur auf den erlaubten Produktionshosts an das öffentliche Consent-Frontend durchgereicht.
- `config/deploy.hetzner.shared.yml`: `APP_HOST`, `KAMAL_WEB_HOST`, `KAMAL_SSH_HOST_KEY`
- lokale `.env`: `DB_PASSWORD`, `KAMAL_REGISTRY_PUSH_TOKEN`, `KAMAL_REGISTRY_PULL_PASSWORD`, optional `HCLOUD_TOKEN` für Hetzner-Terraform und optional `SENTRY_AUTH_TOKEN` für lokale Sentry-Release-Kommandos
- lokale Datei `config/master.key`: Schlüssel für `config/credentials.yml.enc`
- GitHub-Environment-Secrets für Deployments im Environment `production`: `DB_PASSWORD`, `RAILS_MASTER_KEY`, `KAMAL_REGISTRY_PULL_PASSWORD`, `KAMAL_SSH_PRIVATE_KEY`, `SENTRY_AUTH_TOKEN`
- GitHub-Repository-Secret für den Codex-Issue-Workflow: `OPENAI_API_KEY`
- GitHub-Variablen für Sentry-Releases im Environment `production`: `SENTRY_ORG=sks-russ` und `SENTRY_PROJECT=stuttgart-live`

Ohne vollständige Mailjet-Konfiguration funktioniert die lokale Speicherung von Newsletter-Anmeldungen weiterhin, nur der externe Sync bleibt aus. Die Mailjet-Kontaktliste wird nicht automatisch angelegt; lege sie in Mailjet an und trage die List-ID als `mailjet.list_id` oder `MAILJET_LIST_ID` ein. Für Kampagnen-Drafts ermittelt die App die aktive Mailjet-Sender-ID zur Newsletter-Absenderadresse (`newsletter.from` oder `NEWSLETTER_FROM`, standardmäßig `newsletter@stuttgart-live.de`). Sie weicht nicht auf eine andere aktive Absenderadresse aus. Alternativ kann die Sender-ID direkt als `mailjet.sender` oder `MAILJET_SENDER` gesetzt werden. Newsletter-Anmeldungen nutzen Double-Opt-In: Erst nach Klick auf den Bestätigungslink wird die Adresse als bestätigt markiert und zu Mailjet synchronisiert. Optional gewählte Newsletter-Interessen werden lokal gespeichert und als Mailjet-Contact-Properties synchronisiert. Vor dem Kontaktabgleich legt die App fehlende boolesche Eigenschaften für Tracking-Einwilligungen und gewählte Interessen automatisch an. Vorhandene Eigenschaften werden über ihren exakten Namen in allen Ergebnisseiten geprüft; der Mailjet-Endpunkt unterstützt keinen Namensfilter.

Newsletter-Ausgaben werden im Backend unter `Newsletter` gepflegt. Dort lassen sich Events und News auswählen, sortieren, als Mailjet-Kampagnenentwurf erstellen oder aktualisieren und als Testmail versenden. Eine Ausgabe kann technisch optional ein Thema aus den öffentlichen Hauptgenres bekommen. Bei thematischen Ausgaben kann der Button `Mit 10 ...-Events füllen` passende kommende Events automatisch ergänzen; vorhandene redaktionell ausgewählte Inhalte bleiben erhalten. Zusätzlich können Wochenmix-Testdrafts erzeugt werden: Die gruppierten Varianten nehmen die Header-Genres in der Website-Reihenfolge, wählen pro Genre wahlweise bis zu drei oder bis zu sechs kommende veröffentlichte Events aus und rendern oben ein Sprungmenü zu den Genre-Abschnitten. Die gemischte Variante wählt insgesamt zehn Events aus allen Header-Genres aus und zeigt das jeweilige Genre direkt am Event. Bei allen Varianten werden Highlights bevorzugt. Der Betreff wird auch als Header-Text unter dem Logo verwendet. Der Text über den Genre-Sprungmarken kann pro Ausgabe separat gepflegt werden. Der Wochenmix unterstützt außerdem einen persönlichen heißen Team-Tipp mit Vorname, rundem Teamfoto und Text. Optional kann dafür ein veröffentlichtes Event ausgewählt werden, das mit Bild, Künstlername und dem Textlink `→ Zum Event` dargestellt und nicht als regulärer Newsletter-Inhalt ergänzt wird. Wenn für ein Newsletter-Interesse eine Mailjet-Segment-ID gespeichert ist oder erfolgreich angelegt werden kann, wird diese beim Kampagnen-Draft als Segmentierung genutzt. Testmails gehen fest an `katharinaschopper@russ-live.de`, `mail@inorange.org` und `chantalerler@russ-live.de`; es gibt bewusst kein freies Testmail-Feld. Der Button `Testliste senden` nutzt die konfigurierte interne Mailjet-Liste und ist aktiv, sobald eine Mailjet-List-ID vorhanden ist; bei Bedarf kann er mit `newsletter.test_list_send_enabled=false` in den Credentials oder `NEWSLETTER_TEST_LIST_SEND_ENABLED=false` bewusst gesperrt werden. Der finale Versand an die Mailjet-Liste ist technisch vorbereitet, aber standardmäßig blockiert. Er funktioniert erst, wenn `newsletter.final_send_enabled` in den Credentials oder `NEWSLETTER_FINAL_SEND_ENABLED=true` gesetzt ist.

Unter „Persönliche Empfehlung“ wählst du bei „Empfohlen von“ die Person aus. Die Auswahl setzt die Bezeichnung auf „Empfehlung“; der Newsletter ergänzt automatisch „von“ und den Vornamen. Die Bezeichnung und das Zitat bleiben frei bearbeitbar. Paul und Johanna stehen nicht mehr zur Auswahl. Name, Rolle und Teambild werden aus dem Profil übernommen; separate Eingabefelder dafür entfallen. Beim Wechsel der Person wird ein bisher manuell hinterlegtes Porträt durch das Teambild ersetzt. Ohne ausgewählte Person wird keine Empfehlung angezeigt. Ein verlinktes Tipp-Event erscheint mit Künstlername, Eventbild, Genre, Datum, Uhrzeit, Location, Tour-Untertitel und „Zum Event“-Link; ohne verfügbares Bild bleiben Angaben und Link sichtbar.

Die Event-Auswahl beim Wochentipp und unter „Event hinzufügen“ zeigt die nächsten bis zu 100 veröffentlichten Highlights ab dem heutigen Tag, nach Datum sortiert. Das Datum steht jeweils vor Künstler und Titel. Die Auswahl wird bei jedem Seitenaufruf aus der aktuellen Highlight-Liste geladen. Eine bereits gespeicherte Wochentipp-Verknüpfung bleibt auch bei vergangenen oder nicht mehr als Highlight geführten Events erhalten; solche Events werden nicht erneut zum Hinzufügen angeboten.
Für echte lokale Mailjet-Testmails an externe Geräte muss der Newsletter eine öffentlich erreichbare Basis-URL für Bilder und Links bekommen. Setze dafür lokal `NEWSLETTER_PUBLIC_URL`, zum Beispiel auf eine Tunnel-URL von ngrok oder Cloudflare Tunnel. Ohne diese Variable zeigen Newsletter-Bilder in lokalen Testmails auf `localhost:3000` und sind auf dem Handy oder in weitergeleiteten Mails nicht erreichbar.
Neue Wochenmix-Ausgaben starten mit „unsere Event-Highlights der Woche, handverlesen statt wahllos zusammengestellt.“ und in der nächsten Zeile „Regelmäßig frisch. Persönlich für dich.“. Das Herz dahinter verwendet das PNG-Favicon der Website; bereits gespeicherte Einleitungstexte bleiben redaktionell unverändert.

Event-Verweise im Newsletter erscheinen als schlanke Textlinks „→ Zum Event“ ohne Rahmen oder Hintergrundfläche, auch mobil und im persönlichen Tipp. Im gemischten Wochenmix stehen auf dem Desktop Datum, Uhrzeit und Location in einer eigenen Zeile unter dem Genre. Die Abstände zwischen Angaben, Künstlername, Tour-Untertitel und Event-Link sind kompakt; ohne Untertitel entsteht keine zusätzliche Leerzeile. Mobil stehen die Künstlernamen im Wochenmix über der gesamten Eventkarte. Darunter erscheinen das kleinere Bild und die kompakten Angaben mit Datum und Uhrzeit (z. B. `20.11.26, 20 Uhr`, bei Bedarf `20:30 Uhr`) sowie Ort und Event-Link. Tour-Untertitel entfallen nur mobil; Desktop und Textfassung behalten sie.
Die persönliche Empfehlung zeigt auf dem Desktop die Zeile „Empfehlung von …“ über dem Zitat und das kleine runde Porträt links daneben. Mobil entfällt diese Zeile; das Porträt sitzt oben links neben der ersten Zitatzeile. Neue Wochenmix-Entwürfe beginnen mit „Mein ganz persönlicher Tipp für euch:“. Die Checkbox „Empfehlung anzeigen“ ist standardmäßig aktiviert; ohne Haken entfällt der gesamte Bereich in Vorschau, HTML-Mail und Textfassung. Seine gespeicherten Angaben bleiben erhalten und erscheinen nach erneutem Aktivieren wieder.

Der helltürkise Empfehlungsbereich reicht über die gesamte Newsletter-Breite. Seine Bilder und Eventangaben sind an der folgenden Eventliste ausgerichtet. Das Eventbild ist wie im gemischten Wochenmix 112 Pixel breit, mobil 88 Pixel. Fehlt ein Eventbild, nutzt der Text die ganze Breite. Der Newsletter verwendet keine horizontalen Trennlinien; Abstände und Hintergrundfarbe gliedern die Inhalte. Im gemischten Wochenmix folgen die Events direkt ohne zusätzliche Zwischenüberschrift.

Nach einer Newsletter-Layoutänderung eine neue Testmail erzeugen: Bereits zugestellte E-Mails ändern sich nicht. Hintergrund und Abstände des Wochenmixes liegen auf E-Mail-Tabellenzellen, damit Outlook sie zuverlässig übernehmen kann. Die Darstellung zusätzlich in Outlook Desktop und auf dem Handy kontrollieren; die Browser-Vorschau allein reicht dafür nicht aus.

Newsletter und ihre Bestätigungs-/Einstellungsmails verwenden `STUTTGART LIVE <newsletter@stuttgart-live.de>` als Absender. Bei Bedarf lässt sich dieser unabhängig von den Systemmails über `newsletter.from` in den Credentials oder `NEWSLETTER_FROM` ändern. Vor dem Versand muss diese Adresse in Mailjet registriert und bestätigt sein, einschließlich der Domain-Authentifizierung (SPF/DKIM). Kampagnen weichen nicht auf eine andere aktive Absenderadresse aus. Bestehende Mailjet-Drafts vor dem Versand erneut synchronisieren.

Die Double-Opt-In-Bestätigungsmails für Newsletter-Anmeldungen werden bei vorhandener Mailjet-Konfiguration direkt über die Mailjet-Send-API verschickt. Dadurch funktionieren lokale Tests auch dann, wenn SMTP vom lokalen Netzwerk blockiert wird.

Wenn Mailjet das Tageslimit für den Versand meldet, versucht die Warteschlange den Versand der Bestätigungsmail nach etwa 24 Stunden erneut. Nach zwei Wiederholungen bleibt ein anhaltender Fehler in Solid Queue sichtbar. Prüfe dann das Tageslimit für den verwendeten API-Schlüssel in Mailjet, bevor du fehlgeschlagene Jobs erneut startest.

### Systemmails

In Produktion verschickt der Job-Container Magic-Links über [Mailjet SMTP](https://dev.mailjet.com/docs/smtp-relay/configuration) mit `STUTTGART LIVE <no-reply@stuttgart-live.de>` als Absender. Rails verbindet sich mit `in-v3.mailjet.com` auf Port 587 und verlangt STARTTLS. Öffnungs- und Klicktracking sind deaktiviert.

Der Versand verwendet dieselben Mailjet-Schlüssel wie der Newsletter (`mailjet.api_key` und `mailjet.secret_key`, alternativ `MAILJET_API_KEY` und `MAILJET_SECRET_KEY`). Bei einem Kontowechsel auch den Systemabsender oder die gesamte Domain in Mailjet bestätigen. Die bisherigen Werte für `SMTP_*` und `mailer.from` haben in Produktion keine Wirkung.

Staging fängt alle Mails in Mailpit ab. Lokal versendet Rails Systemmails nur bei konfiguriertem SMTP-Zugang. Dafür muss das SMTP-Konto den Absender aus `mailer.from` oder `MAILER_FROM` akzeptieren.

### Newsletter-Einwilligungen und Tracking

Die kompakten E-Mail-Felder auf der Website öffnen zunächst die ausführliche Anmeldung. Erst mit der erforderlichen Newsletter-Zustimmung wird eine Bestätigungsmail angefordert. Die separate Tracking-Checkbox ist freiwillig und nicht vorausgewählt. Beide freigegebenen Texte sowie der Kurztext stehen auf der Anmeldeseite; die Bestätigungsmail verwendet den vorgegebenen Betreff und Text.

Die Tracking-Einwilligung benennt die Südwestdeutsche Konzertdirektion Erwin Russ GmbH als Verantwortliche und Mailjet als eingesetzten Newsletter-Dienst. Sie weist ausdrücklich darauf hin, dass die Einwilligung freiwillig ist und separat über die Tracking-Einstellungen oder durch Mitteilung an StuttgartLIVE widerrufen werden kann, ohne den Newsletter abzubestellen.

Anmeldeanfrage, Double-Opt-In-Bestätigung und spätere Tracking-Änderungen werden mit E-Mail-Adresse, Zeitpunkt, Quelle, Textversion und vollständigem Text als `NewsletterConsentEvent` gespeichert. Diese Nachweise werden durch Änderungen nicht überschrieben. Neue Einwilligungen werden erst nach Bestätigung wirksam. Der Bestätigungslink gilt sieben Tage; eine erneute Anmeldung macht ältere Links ungültig. Alte, noch unbestätigte Anmeldungen ohne Einwilligungsnachweis müssen das neue Formular erneut durchlaufen. Bereits bestätigte Kontakte behalten ihren Status, erhalten aber keine nachträgliche Tracking-Einwilligung.

Der Link **Tracking-Einstellungen** im Newsletter führt zu einer eigenen Seite. Nach Anforderung erhält der Kontakt eine ungetrackte E-Mail mit einem zwei Tage gültigen Zugangslink. Änderungen betreffen nur das Tracking, nicht das Abonnement. Die Newsletter-Abmeldung bleibt beim Mailjet-Abmeldelink `[[UNSUB_LINK_DE]]`. Ein Tracking-Widerruf verändert keine Listenzugehörigkeit und kann eine abgemeldete Adresse nicht erneut anmelden. Die Einstellungsseiten verwenden keine Analyse-Skripte und dürfen nicht zwischengespeichert werden.

Newsletter-Formulare verwenden die Referrer-Policy `same-origin`: Externe Seiten erhalten keinen Referrer, interne Formularanfragen behalten die für den Rails-CSRF-Schutz nötige Herkunftsangabe. `no-referrer` darf hier nicht verwendet werden, weil Browser sonst `Origin: null` senden und Rails die Anmeldung mit 422 ablehnt. Die Formular-Regressionstests prüfen diese Abläufe ausdrücklich mit aktiviertem CSRF-Schutz. Allgemeine Fehlerseiten verwenden ein schlankes eigenes Layout ohne die alte Navigation, Analyse-Skripte oder datenbankabhängige Inhaltsbereiche.

**Sicherer Zwischenstand für Mailjet:** Die App überträgt die dokumentierte Auswahl getrennt als boolesche Kontakteigenschaften `stuttgartlive_open_tracking_consent` und `stuttgartlive_click_tracking_consent`. Das sind eigene Nachweisfelder, **nicht** Mailjets native Tracking-Schalter. Deshalb deaktiviert die App Öffnungs- und Klicktracking derzeit für **alle** von ihr erzeugten Mails: per Send-API-Optionen bei Bestätigungs-/Einstellungsmails, per SMTP-Headern beim SMTP-Fallback und per Kampagnen-Headern bei Newsletter-Drafts. Auch vor dem finalen Versand wird der Draft erneut synchronisiert. Eine positive Checkbox aktiviert noch keine personenbezogene Messung.

Vor einer späteren Aktivierung muss Marc die native, kontaktbezogene Steuerung im tatsächlichen Mailjet-Konto integrieren und mit dem Datenschutzbeauftragten prüfen. Mailjet dokumentiert getrennte Systempräferenzen für Open/Click; eigene Kontakteigenschaften allein steuern diese nicht. Die öffentlichen Hinweise zu Import/Export (`mjoptinopen`, `mjoptinclick`) sind kein verifizierter API-Schreibvertrag. Es werden deshalb keine unbestätigten API-Felder verwendet. Erst nach einem geprüften Abgleich inklusive Widerrufen, sicheren Vorgaben für Bestandskontakte und einem Test der tatsächlich zugestellten E-Mail darf die pauschale Tracking-Sperre im Code geändert werden.

Vor dem Einsatz bitte im Mailjet-Konto zusätzlich kontrollieren:

- Konto-/API-Key-Tracking für manuell erstellte Kampagnen und Automationen deaktivieren. Die App kann Mails außerhalb ihres eigenen Versandwegs nicht absichern; bestehende, bereits versendete Mails werden nicht verändert.
- Unbestätigte und aus Ticketkäufen stammende Kontakte nicht in Versandlisten übernehmen. EasyTicket-Käuferdaten werden durch diese Änderung weder importiert noch als Newsletter-Einwilligung behandelt. Eine Bestandskunden-Ausnahme ist kein automatischer Importgrund und muss im Einzelfall rechtlich geprüft werden.
- Bestandskontakte ohne getrennten Nachweis nicht zum Tracking freigeben. Eine spätere Einwilligungsabfrage nur ungetrackt versenden; diese Änderung löst keine solche Kampagne aus.
- Absendergesellschaft, Datenschutzerklärung, Abmeldelink, Preference-Link und Warteschlange für Mailjet-Sync prüfen. Der neue Anmeldetext nennt die Südwestdeutsche Konzertdirektion Erwin Russ GmbH; bisherige Newsletter-Absenderangaben müssen dazu passen.
- Aufbewahrungs- und Löschfristen der Nachweise mit dem Datenschutzbeauftragten festlegen. Ein Löschen eines lokalen Abonnenten entfernt auch dessen lokale Nachweise; eine Mailjet-Abmeldung ist davon unabhängig.

Mailjet-Referenzen: [Kontaktbezogene Einwilligung](https://documentation.mailjet.com/hc/en-us/articles/51109335532571-Email-Tracking-Pixels-and-Consent-CNIL-and-Garante-Guidance), [Tracking-Header](https://dev.mailjet.com/docs/smtp-relay/custom-headers/). Eine Live-Konto-Prüfung oder ein echter E-Mail-Testversand ist damit nicht ersetzt.

### Credentials bearbeiten

Zum Hinzufügen oder Ändern von Einträgen in `config/credentials.yml.enc` öffnest du die Rails-Credentials mit dem im Projekt verwendeten Ruby über `mise`:

```bash
EDITOR="code --wait" mise exec -- bin/rails credentials:edit
```

Dann ergänzt du den gewünschten Schlüssel im YAML, zum Beispiel:

```yml
openai:
  api_key: sk-...
```

Für neue Meta-Verknüpfungen müssen die App-Credentials und die erlaubten
Redirect-URLs in Meta Developers gemeinsam
`https://stuttgart-live.de/backend/meta_connection/callback` verwenden.
Die beim Umzug zunächst zurückgestellte App-Anpassung ist inzwischen über den
regulären Freigabeweg veröffentlicht. Die Domain-Nachkontrolle hat keine neue
OAuth-Verknüpfung oder Veröffentlichung bei Meta ausgeführt. Einzelheiten stehen
im [Umzugsrunbook](docs/operations/domainumzug-und-staging.md).

Für das Social-Publishing liegen nur die App-Zugangsdaten in den Rails-Credentials und nicht in `app_settings`. Facebook nutzt die Meta-App. Instagram kann eine eigene Instagram-Platform-App-ID benötigen; wenn keine eigenen Instagram-Werte gesetzt sind, fällt die App auf `meta.app_id` und `meta.app_secret` zurück:

```yml
meta:
  app_id: "..."
  app_secret: "..."
  instagram_app_id: "..."
  instagram_app_secret: "..."
  instagram_redirect_uri: "https://stuttgart-live.de/backend/meta_connection/callback"
```

Nach dem Speichern und Schließen des Editors schreibt Rails die verschlüsselte Datei automatisch zurück. Voraussetzung ist eine vorhandene lokale `config/master.key`.

Zusätzlich gibt es Laufzeitkonfiguration in der Datenbank über `app_settings`. Diese Werte werden im Admin-Bereich unter `Einstellungen` gepflegt und sind bewusst nicht in Credentials oder Umgebungsvariablen abgelegt. Aktuell liegen dort unter anderem:

- `sks_promoter_ids` für SKS-Filter und Sortierung
- `sks_organizer_notes` für den Standardtext bei SKS-Events ohne eigene Veranstalterhinweise
- `llm_enrichment_model`, `llm_enrichment_prompt_template`, `llm_enrichment_temperature` und `llm_enrichment_web_search_provider` für den Enrichment-Job; der OpenAI-Aufruf läuft über die Responses API und erzwingt die Antwortstruktur per Structured Outputs JSON Schema. Projektseitig ist für `llm_enrichment_temperature` standardmäßig `1` gesetzt und entspricht damit dem OpenAI-API-Default. Niedrigere Werte liefern stabilere, höhere Werte variantenreichere Antworten. Standardmäßig bleibt `serpapi` für die Websuche aktiv; alternativ kann im Backend auf OpenWebNinja umgestellt werden, sofern `openwebninja.api_key` oder lokal `OPENWEBNINJA_API_KEY` hinterlegt ist. Dieser Wert muss ein direkter OpenWebNinja-API-Key für `api.openwebninja.com` sein; RapidAPI-Schlüssel funktionieren mit diesem Provider nicht. Fehlende oder abgelehnte Provider-Schlüssel brechen den Enrichment-Lauf sichtbar ab, damit lokale Konfigurationsprobleme nicht nur als leere Link-Kandidaten erscheinen. Die Websuche wird für `homepage_link`, `instagram_link`, `facebook_link` und `youtube_link` gleichermaßen verwendet. Erfolgreiche Websuche-Responses werden 1 Woche über `Rails.cache` zwischengespeichert, um doppelte externe Requests bei Event-Reihen zu reduzieren; Cache-Hits werden trotzdem im zugehörigen Import-Run dokumentiert. Das Enrichment schreibt außerdem statische `genres` und freie `sub_genres` direkt an das Event.
- `homepage_genre_lane_slugs` für die öffentlich sichtbaren Homepage-Genre-Lanes aus der statischen Genre-Liste
- `homepage_genre_tag_cloud_enabled` für die optionale Tag-Cloud mit übrigen Homepage-Genres
- `merge_artist_similarity_matching_enabled` für das quellenübergreifende Ähnlichkeits-Matching von Artist-Namen und prägnanten Titelvarianten im Merge-Import bei gleicher oder sehr naher Startzeit

Genre-Labels auf Eventkarten und in der Veranstaltungstabelle werden nur bei gemischten Hauptgenres innerhalb derselben Liste angezeigt. Bei einem einzigen Hauptgenre entfallen die wiederholten Labels; nachgeladene Events werden automatisch mitberücksichtigt. Ticketstatus wie „Ausverkauft“ bleiben sichtbar.

„Stuttgart im Mix“ erscheint automatisch, sobald kommende öffentliche Events mit Genre-Zuordnung verfügbar sind. Die Lane mischt Events aus allen Genres; dafür muss unter **Einstellungen → Homepage Genre-Lanes** kein Genre ausgewählt werden. Die dortige Auswahl steuert nur die zusätzlichen einzelnen Genre-Lanes. Die aktivierte Genre-Tag-Cloud zeigt zwischen „Stuttgart im Mix“ und „Unter 30 €“ die übrigen Genres mit kommenden öffentlichen Events und funktioniert auch ohne ausgewählte Genre-Lanes.

Die erste Kachel in „Stuttgart im Mix“ zeigt ein gepflegtes Querformatvideo eines kommenden veröffentlichten Events, ansonsten den lokalen Mamma-Mia-Clip (20 Sekunden). Der Standardclip verlinkt auf „MAMMA MIA! – Das Musical“ am 5. Mai 2027. Das Video startet stumm; über die Schalter lassen sich Wiedergabe und Ton getrennt steuern.

Sind mehrere passende Event-Videos vorhanden, laufen sie in zufällig gemischten Runden nacheinander: Für Hoch- und Querformat zählen jeweils alle hochgeladenen Videos veröffentlichter Events ab dem heutigen Tag, unabhängig von den gerade angezeigten Event-Reihen. Vergangene, unveröffentlichte und erst später freizugebende Events bleiben ausgeschlossen. Jeder Clip läuft einmal pro Runde; auch am Rundenwechsel wird derselbe Clip nicht direkt wiederholt. Die Reihenfolge wird pro Videokachel für den aktuellen Browser-Tab gespeichert und beim Neuladen fortgesetzt, sofern der Browser Sitzungsspeicher erlaubt. Ein einzelner verfügbarer Clip endet nach einmaligem Abspielen und kann per Play-Taste erneut gestartet werden. Vorschaubild, Beschriftung und Event-Link wechseln passend mit. Beim Standbild und bei pausierter Wiedergabe zeigen Hoch- und Querformatvideos immer die vorhandenen Veranstaltungsangaben (Datum, Titel, Untertitel und Ort). Erst während der laufenden Wiedergabe gilt die jeweilige Einstellung zur Texteinblendung.

Zwischen zwei Clips erscheint für zwei Sekunden ein stummer, dunkler Trenner nur mit der Stuttgart-Live-Wortmarke. Er gilt für die mobilen und die Desktop-Videokacheln. Pause und Wegscrollen halten auch den Trenner an; bei „Bewegung reduzieren“ bleibt die Wortmarke unbewegt. Bei nur einem verfügbaren Clip erscheint kein Trenner.

Für das Hochformatvideo bei den Highlights dient der LEA-Tourtrailer als Standard, wenn weder ein Eventvideo noch ein Video unter **Homepage Highlight-Video** hinterlegt ist. Der Standardtrailer verlinkt auf LEA am 25. April 2027. Auch dieses Video startet stumm mit zuschaltbarem Ton und eigener Pause-Taste; die Einstellung zum Ein- und Ausblenden bleibt wirksam.

Der Highlight-Slider startet ohne automatische Wechsel; Pfeile und Wischen bleiben direkt bedienbar. Erst „Animation starten“ aktiviert automatische Wechsel. Lane- und Suchseiten laden die ersten vier Kartenbilder bevorzugt, damit beide zunächst sichtbaren mobilen Reihen früh verfügbar sind. Weitere Karten und nachgeladene Ergebnisse bleiben verzögert. Auf Newsseiten und Eventdetails wird weiterhin jeweils das erste Bild bevorzugt geladen. Das Logo auf Unterseiten lädt die Startseite nicht vorsorglich.

Auf Mobilgeräten unter 768 Pixeln steht eine Videokachel unter dem großen Slider an erster Stelle der horizontalen Highlight-Reihe. Sie spielt ausschließlich Hochformatvideos der kommenden veröffentlichten Events; fehlen gepflegte Clips, gilt das bisherige Standardvideo. Die schmale 9:16-Kachel hat dieselbe Höhe wie die benachbarten Eventkarten und zeigt das Video vollständig. Beim Wischen scrollt sie mit den Events weg. Die Desktop-Hochformatkachel bleibt ab 1280 Pixeln sichtbar. Videos laden ihre MP4-Quelle erst bei sichtbarer Wiedergabe; außerhalb des sichtbaren Bereichs wird die Quelle entfernt. „Daten sparen“ und „Bewegung reduzieren“ verhindern automatisches Laden und Abspielen, erlauben aber den ausdrücklichen Start per Play-Taste.

Bei aktivierter Systemeinstellung „Bewegung reduzieren“ starten diese Videos und der Highlight-Slider ohne automatische Bewegung. Eine ausdrücklich gewählte Pause bleibt auch nach weiterer Bedienung erhalten. Der Slider hat eine eigene Pause-Taste; mit der Taste `S` lässt sich das sichtbare Suchfeld fokussieren.

Im Kalender „Weitere Termine“ öffnet ein Klick auf einen Tag mit genau einem Termin direkt dessen Eventseite. Ab zwei Terminen wird die Uhrzeit darunter gewählt und ein Hinweis eingeblendet. Ein Klick außerhalb schließt den Kalender.

### Meta-Setup für Social-Publishing

Damit Social-Posts aus dem Backend zuverlässig auf Instagram und Facebook funktionieren, muss das externe Meta-Setup zur hinterlegten App und den Ziel-Accounts passen:

- ein Instagram-Professional-Konto, also `Business` oder `Creator`
- eine konfigurierte Meta-App mit Instagram API with Instagram Login und Facebook Pages-Zugriff
- App-Domain `stuttgart-live.de`, Website-URL `https://stuttgart-live.de/` und erlaubte OAuth-Redirect-URL `https://stuttgart-live.de/backend/meta_connection/callback` für Facebook und Instagram
- Instagram-Scopes `instagram_business_basic` und `instagram_business_content_publish`
- Facebook-Scopes `pages_show_list`, `pages_read_engagement` und `pages_manage_posts`
- gültige App-Konfiguration für den serverseitigen OAuth- und Token-Refresh-Flow
- je ein im Backend erfolgreich durchlaufener Instagram- und Facebook-Connect-Flow
- eine ausgewählte Facebook-Seite, die vom verbindenden Facebook-Login verwaltet werden darf

Die Anwendung erwartet je eine globale Instagram- und Facebook-Verbindung. Es gibt also weiterhin keinen OAuth-Connect-Flow pro Redaktionsnutzer, aber Instagram und Facebook können unabhängig voneinander verbunden, getrennt, neu verbunden und geprüft werden. Das Trennen einer Verbindung entfernt die gespeicherte Plattform-Verbindung aus der Datenbank; bei Facebook werden damit auch die gespeicherten Facebook-Seiten und Page-Tokens aufgeräumt.

Wenn ein Token rotiert oder die Berechtigungen ungültig werden, reicht es in der Regel, die Verbindung im Backend neu aufzubauen und anschließend einen Test-Post erneut zu senden.

Im Social-Tab prüft die App beide Meta-Verbindungen zusätzlich aktiv gegen die jeweiligen APIs. Dadurch werden abgelaufene oder falsch berechtigte Tokens schon vor dem Enqueue eines Publish-Jobs sichtbar. Direktes Facebook-Publishing ist nur aktiv, wenn in `Meta Publishing` genau eine Facebook-Seite ausgewählt ist.
Wenn keine gültige Verbindung mehr vorhanden ist, zeigt der Social-Tab direkt getrennte Buttons für `Instagram verbinden` und `Facebook verbinden`.

Beim Erzeugen eines Social-Drafts rendert die App zusätzlich ein eigenes Kartenbild im Highlight-Stil aus dem ausgewählten Eventbild:

- ein 4:5-Instagram-Bild (`publish_image_instagram`)

Die Redaktionsvorschau im Backend verwendet dasselbe 4:5-Instagram-Bild wie der Publish-Upload. Lange Artist-, Titel- und Venue-Texte werden serverseitig mit `...` gekürzt, damit das Layout nicht ausbricht.

### Typische Arbeitsweisen

Mit der aktuellen Struktur gibt es vier übliche Betriebsmodi:

- lokale Entwicklung: Rails liest App-Konfiguration aus `config/credentials.yml.enc`; dafür braucht die App vor allem `config/master.key`
- lokale Hetzner-Infrastruktur: Terraform nutzt lokal `HCLOUD_TOKEN`, typischerweise aus `.env` oder der Shell
- lokaler Produktions-Deploy: Kamal nutzt lokal `DB_PASSWORD` und `KAMAL_REGISTRY_PUSH_TOKEN` aus `.env` sowie `config/master.key`
- GitHub-Produktions-Deploy: GitHub Actions nutzt `DB_PASSWORD`, `RAILS_MASTER_KEY`, `KAMAL_REGISTRY_PULL_PASSWORD` und `KAMAL_SSH_PRIVATE_KEY` aus GitHub-Secrets; für den Build-Push nach GHCR verwendet der Workflow das temporäre `github.token`

Für Sentry gilt zusätzlich:

- die Laufzeit-App liest die DSN aus `config/credentials.yml.enc` und meldet Produktionsfehler an das Sentry-Projekt `sks-russ/stuttgart-live`
- die App erstellt vor dem Versand ein Fehlerereignis aus einer erlaubten Fehlerklasse und gegebenenfalls einer Stelle im Anwendungscode. Request-Daten, ursprüngliche Fehlermeldungen und Benutzerinformationen werden verworfen. Strukturierte Logs und Traces bleiben in Sentry deaktiviert.
- der Produktions-Container bekommt `SENTRY_ENVIRONMENT=production`
- der Produktions-Deploy setzt `SENTRY_RELEASE` automatisch auf die deployte Git-SHA
- nach erfolgreichem GitHub-Deploy meldet der Workflow Git-SHA und Deployment-Umgebung per `sentry-cli` an Sentry. Die Commit-Historie und die Daten der Commit-Autoren werden dabei nicht übertragen.
- der aktive Uptime-Monitor prüft jede Minute `https://stuttgart-live.de/up` in der Umgebung `production`; abgeschaltete Testdomains gehören nicht in diese Verfügbarkeitsprüfung

Wenn du lokal sowohl entwickelst als auch Hetzner-Infrastruktur steuerst und manuell nach Produktion deployen willst, reicht aktuell in `.env` in der Regel:

```dotenv
DB_PASSWORD=...
HCLOUD_TOKEN=...
KAMAL_REGISTRY_PUSH_TOKEN=...
KAMAL_REGISTRY_PULL_PASSWORD=...
```

### Öffentliche Fehlerseiten

Bei einer unbekannten Seitenadresse zeigt die 404-Seite den gewohnten Header mit Suche, Merkliste und Menü sowie bis zu sechs kommende, veröffentlichte Highlights. Der Startseiten-Button lädt die Startseite vollständig neu, damit der Rückweg auch aus einer fehlgeschlagenen Teilnavigation funktioniert.

Sind die dafür benötigten Daten oder Ansichten nicht verfügbar, wird automatisch die einfache Fehlerseite ohne JavaScript und Datenbankinhalte angezeigt. Auch die Fehlerseiten für 400, 422 und 500 bleiben unabhängig davon nutzbar. Die dynamische 404-Ansicht lässt sich lokal unter `/errors/404` prüfen; `public/404.html` bleibt die statische Notfallseite.

### Begleitformular als PDF

Der Link „Begleitformular PDF“ öffnet direkt ein zweiseitiges A4-Dokument, ohne Header, Navigation oder Backend-Schaltflächen. Auch bestehende Links auf `/begleitformular` liefern das PDF. Veranstaltung, Datum und Spielstätte werden aus dem Veranstaltungslink übernommen; ohne diese Angaben bleiben die entsprechenden Felder ausfüllbar. Persönliche Angaben werden im PDF-Programm eingetragen und dort gespeichert oder gedruckt, nicht an die Website übertragen. Die beiden Unterschriftslinien sind für handschriftliche Unterschriften vorgesehen.

Das Dokument wird mit Prawn in Rails erzeugt. Layout und Hinweistexte stehen in `app/services/public/guardian_form_pdf.rb`; Schriften und Logo werden lokal eingebunden. Die Felder sind hellgrau und zusätzlich umrandet, damit die Zuordnung auch auf Schwarzweiß-Ausdrucken erkennbar bleibt. PDF-Programme können interaktive Felder am Bildschirm zusätzlich mit ihrer eigenen Hervorhebungsfarbe markieren. Für die Textprüfung in den Tests wird neben `pdftoppm` auch `pdftotext` aus dem bereits benötigten Poppler-Paket verwendet.

## Qualitätssicherung

Der Standardweg für Prüfungen ist:

```bash
mise exec -- bin/ci
```

`bin/ci` bündelt Setup, Linting, Security-Checks, die Node-Regressionstests unter `test/javascript/` einschließlich Messparser sowie Rails- und Seed-Tests. Browserharnesses unter `test/browser/` werden gezielt separat ausgeführt, da sie einen vorbereiteten lokalen App-Datenbestand benötigen. Die Rails-Tests laufen dort mit aktiviertem Bullet, damit N+1-Queries den Lauf fehlschlagen lassen. Vor einem Push sollte dieser Lauf grün sein.

Bei Updates von JavaScript-Bibliotheken müssen `yarn.lock` (Installation und App-Build) und `bun.lock` (Sicherheitsprüfung) dieselben korrigierten Versionen enthalten. Anschließend mit `yarn install --frozen-lockfile` installieren und den vollständigen `bin/ci`-Lauf ausführen, damit die tatsächlich verwendeten Bibliotheken und der Sicherheitscheck zusammenpassen. Beim Texteditor Trix ist außerdem dessen eigenes Update nötig, da er DOMPurify bereits mitliefert.

Die von Capybara verwendete URI-Bibliothek `addressable` benötigt wegen bekannter Sicherheitslücken mindestens Version `2.10.0`. Diese Untergrenze ist im Gemfile festgelegt; `Gemfile.lock` hält die konkret geprüfte Version fest.

Die Hetzner-Tests nutzen ein temporäres Benutzerverzeichnis für ihre Test-Schlüssel. Dabei übernehmen sie den tatsächlich verwendeten mise-Datenpfad und die Ruby-Version des Testprozesses, sodass auch auf macOS die Projektversion verwendet wird. Zusätzliche Umgebungsvariablen sind für den regulären Prüflauf nicht erforderlich.

Für reine Designänderungen auf Kathis lokalem Rechner ohne Docker gibt es einen ausdrücklich gewählten Prüfmodus:

```bash
LOCAL_DESIGN_CHECKS=1 mise exec -- bundle exec bin/ci
```

Dieser Modus lässt nur die drei Infrastruktur-Testdateien `test/lib/hetzner_check_test.rb`, `test/lib/compatibility_copy_test.rb` und `test/services/staging/data_sanitizer_test.rb` aus. Alle übrigen Rails-Tests mit Bullet, Setup, Linting, Sicherheitsprüfungen und Seed-Prüfung bleiben aktiv. Die ausgelassenen Dateien werden im Protokoll genannt. Für Änderungen an Infrastruktur oder Datenübernahme ist weiterhin der vollständige Prüflauf nötig.

Ohne diese Variable bleibt `bin/ci` vollständig. In GitHub Actions beziehungsweise bei gesetztem `CI` wird der lokale Modus abgewiesen; dort bleiben auch die Infrastrukturtests verpflichtend.

Wenn du Bullet lokal gezielt im Testlauf aktivieren willst:

```bash
BULLET=1 mise exec -- bin/rails test
```

## Deployment und Betrieb

Produktion läuft auf Hetzner; GitHub Actions steuert die Auslieferung mit Kamal.
App-Versionen durchlaufen Main-CI, Staging und anschließend die manuelle
Produktionsfreigabe. Auch Rollbacks verwenden den GitHub-Freigabeablauf. Lokale
Kamal-Kommandos dienen der Betriebsdiagnose, etwa dem Lesen von Status und Logs.
Der vollständige Ablauf steht unter „CI, Staging und Produktionsfreigabe über GitHub“.

Zusätzlich gibt es einen GitHub-Actions-Workflow für kleine automatisierte Bugfixes aus Issues: Wenn ein GitHub-Issue das Label `codex-fix` erhält, rendert der Workflow aus Titel und Beschreibung einen Codex-Prompt, lässt Codex den kleinstmöglichen Fix im Repository umsetzen, führt danach `bin/ci` aus und eröffnet nur bei erfolgreicher Verifikation automatisch einen Pull Request gegen den Default-Branch. Die PR-Beschreibung verlinkt das auslösende Issue und übernimmt Codex' abschließende Erklärung zu Problem und Lösung. Dafür müssen im Repository das Secret `OPENAI_API_KEY` sowie die GitHub-Einstellung zum Erstellen von Pull Requests durch Actions aktiviert sein.

Bestehende Codex-PRs lassen sich danach per Kommentar nachschärfen: Ein neuer PR-Kommentar oder Inline-Review-Kommentar, der mit `/codex fix` oder `/codex address` beginnt, startet einen zweiten Workflow auf dem bestehenden PR-Branch. Der Workflow übernimmt PR-Titel, PR-Body und den auslösenden Kommentar als Prompt, lädt zusätzlich GitHub-hosted Screenshots aus PR-Body und Kommentar vor dem Codex-Lauf lokal herunter, führt erneut `bin/ci` aus und pusht nur bei erfolgreicher Verifikation zurück in denselben PR. Aus Sicherheitsgründen reagieren diese Slash-Kommandos nur auf Kommentare von `OWNER`, `MEMBER` oder `COLLABORATOR`, nur bei PRs aus demselben Repository und nur auf Screenshots von GitHub-eigenen Hosts.

Der Issue-Workflow für `codex-fix` lädt GitHub-hosted Screenshots aus dem Issue-Body auf dieselbe Weise lokal herunter und gibt sie Codex zusätzlich als Bild-Inputs mit. Reine externe Bild-Links außerhalb der von GitHub gehosteten Asset-Domains werden bewusst ignoriert.

Das Skript `script/github_set_production_secrets` setzt dafür sowohl die benötigten Production-Environment-Secrets als auch das Repository-Secret `OPENAI_API_KEY` aus der lokalen `.env`.

Webprozess und Job-Verarbeitung laufen in Production getrennt. Kamal startet eine `web`-Rolle für den öffentlichen Traffic und zusätzlich eine `job`-Rolle mit `bin/jobs`, damit Queue-Arbeit nicht mehr im selben Puma-Prozess um dieselben Threads konkurriert.

Öffentliche Event-Karten laden gespeicherte Bildvarianten einschließlich ihrer Dateien gesammelt vor. Auch Genre-Vorschläge und die Terminanzahl für Serien-Badges werden gesammelt ermittelt. Event-Listen sowie Event- und News-Detailseiten vermeiden dadurch zusätzliche Datenbankabfragen pro Karte; Karten ohne sichtbares Serien-Badge benötigen keine Termin-Zählung.
Für den CX33 verwendet die Produktionskonfiguration `WEB_CONCURRENCY=3` und `RAILS_MAX_THREADS=2`: drei Ruby-Worker mit insgesamt sechs Anfrageslots. Die Datenbank-Pools bleiben explizit auf `DB_POOL=3` und `QUEUE_DB_POOL=3`; sie werden je Prozess und Datenbank bedarfsgesteuert verbunden. Die getrennte Job-Rolle behält einen Worker mit drei Threads. Staging verwendet weiterhin sein eigenes kleineres Profil.
Öffentliche Active-Storage-Bilder laufen in Production nicht mehr über Rails-Streaming: Rails erzeugt pfadsignierte `/media/...`-URLs, `nginx` im App-Container validiert diese URLs und liefert die Dateien direkt aus `/rails/storage` aus. Die URL bleibt für dieselbe gespeicherte Datei oder Variante dauerhaft stabil, damit Browser-Caches zwischen frischen HTML-Renders greifen. Lokale Entwicklung und Tests bleiben beim Rails-Proxy für Active Storage.

### Öffentliche Seiten: Caches, Bilder und Schriften

Detail- und Listenseiten laden für die gemeinsame Navigation keine zusätzlichen Startseiten-Lanes. Nur „alles aus stuttgart“ lädt zusätzlich die dort sichtbaren Tagestipps. Monats-, Genre- und Location-Filter lesen ihre Auswahlwerte ohne Bild- und Angebotsdaten; Bilder werden erst für die tatsächlich ausgegebenen Karten vorgeladen. Das gilt auch für die Empfehlungen auf Eventdetails. Angebotsverknüpfungen, die etwa für die Auswahl verfügbarer Unter-30-Euro-Tickets benötigt werden, bleiben erhalten.

Anonyme moderne Kartengruppen der Startseite, Eventlisten und Suche nutzen in Produktion Solid Cache für höchstens 15 Minuten. Die Eventauswahl wird trotzdem bei jeder Anfrage neu geprüft. Änderungen an Events, Angeboten, Genres, Bildern und fertiggestellten Bildvarianten sowie Anbieterprioritäten und Venue-Zuordnungen erzeugen neue Fragmentkeys; Filter, Linkparameter, Serienanzahlen, Bildpriorität, Host und Medienmodus werden getrennt gehalten. Angemeldete Redakteure rendern diese Gruppen ohne gemeinsamen Cache. Der kanonische Venue-Index bleibt bei Alias-Zuordnungen auch bei einem Treffer nötig und wird einmal je Anfrage geladen.

Für eine lokale Cache-Diagnose mit `mise exec -- bin/rails dev:cache` das Entwicklungscaching einschalten und den Server neu starten; nach dem Vergleich mit demselben Befehl wieder ausschalten und neu starten. Zwei identische anonyme Anfragen vergleichen und dabei Fragmenttreffer sowie Renderdauer beobachten. Zusätzliche Fragmentlogs lassen sich lokal über `config.action_controller.enable_fragment_cache_logging = true` aktivieren. Die stabilen Medienlinks laufen nicht zeitlich ab; nach einer Rotation des Signaturschlüssels müssen vorhandene Fragmente mit `Rails.cache.clear` in der betroffenen Umgebung geleert werden, damit sie sofort neue Links ausgeben.

Öffentliche Bilder verwenden ausschließlich bereits fertige lokale Varianten. Neue oder ersetzte Event-, Banner- und Newsbilder werden über die Queue `public_images` vorbereitet; bis dahin bleibt die vorhandene Originalquelle sichtbar. Fehlen bei einem Newsbild sowohl Original als auch fertige Varianten im Storage, bleiben Liste und Artikel ohne Bild aufrufbar. Importbilder behalten ihre Anbieter-URL als Fallback. Meldet ein Anbieter HTTP 404 oder 410, wird der Vorbereitungsjob ohne erneuten Versuch verworfen; vorübergehende Netzwerk- und Serverfehler werden weiterhin wiederholt. Automatisch werden nur Bilder bereits veröffentlichter Events ab heute heruntergeladen, auch beim Veröffentlichen eines Events; Rohimporte lösen keine Bilddownloads aus. Bei einer geänderten Quelle werden alte lokale Ausgaben sofort ignoriert. Rechteangaben, Fokus und Zoom bleiben erhalten. Logos und Bilder im Fließtext verwenden vorhandene Varianten oder ihr Original; für sie gibt es keinen neuen automatischen Backfill. PDFs und Videos im Fließtext zeigen eine vorhandene Bildvorschau; fehlt diese, erscheint ein Dateilink.

Ein Bildjob verarbeitet höchstens vier Größen, begrenzt Eingaben auf 12 MiB und 24 Millionen Pixel und akzeptiert JPEG, PNG, WebP und GIF. Downloads haben insgesamt höchstens 25 Sekunden einschließlich DNS, Weiterleitungen und eines Wiederholungsversuchs; private Netzadressen und unsichere URLs werden abgewiesen. Netzwerkfehler werden im Hintergrund höchstens dreimal versucht. Nicht unterstützte oder beschädigte Bilder bleiben bei ihrer vorhandenen Quelle; weitere gültige Bildslots desselben Events oder Beitrags werden trotzdem vorbereitet. Die HTML-Anfrage lädt keine neue Datei vom Anbieter und erzeugt keine Bildvariante.

Produktion und Staging erhalten dasselbe Volume `stuttgart_live_de_public_image_lock` unter `/rails/public-image-lock`. Es enthält ausschließlich den Arbeitslock, keine Bilder oder Geschäftsdaten. Ein nicht blockierender Dateilock begrenzt öffentliche Bildarbeit auf einen aktiven Job pro Host, zusätzlich zur Queue-Begrenzung. Das Image legt den Ordner für Benutzer 1000 an. Der Lockpfad muss bei allen beteiligten Workern auf dasselbe Volume zeigen; ein fehlender oder nicht beschreibbarer Mount darf nicht durch einen privaten Lockpfad ersetzt werden. Datenbanken und Medienvolumes bleiben getrennt. Die Staging-Sperre für externe Importe gilt weiterhin.

Bestehende Eventbilder werden nur ausdrücklich und in kleinen Schritten nachgezogen. Zuerst die Auswahl prüfen, beispielsweise lokal:

```sh
LIMIT=5 EVENT_SLUGS=mein-event mise exec -- bin/rails public_images:backfill
```

Der Standard ist ein Dry-run ohne Downloads oder Jobs. `LIMIT` muss zwischen 1 und 100 liegen und begrenzt die Anzahl eingereihter Datensätze; optional schränken kommagetrennte `EVENT_SLUGS` oder `EVENT_IDS` die Auswahl ein. Nur veröffentlichte Events ab heute sind zugelassen. Für eine freigegebene Auswahl denselben Aufruf ausdrücklich um `DRY_RUN=false` ergänzen; die Arbeit läuft anschließend asynchron über den Worker. Zunächst wenige repräsentative Events vorbereiten, Queue, CPU, RAM, Antwortzeiten und Bilddateigrößen prüfen und erst danach den nächsten kleinen Lauf einreihen. Mehrere Backfill-Aufrufe umgehen den gemeinsamen Arbeitslock nicht. Es gibt keinen Fortschrittscursor für aufeinanderfolgende Aufrufe: Ohne gezielt wechselnde `EVENT_IDS` oder `EVENT_SLUGS` kann derselbe Anfang der Auswahl erneut eingereiht werden. Die nächste kleine Auswahl deshalb ausdrücklich angeben und erledigte Events selbst nachhalten. Presseexport und Backend-Renderer behalten ihre bestehenden synchronen Schnittstellen.

Auf öffentlichen Seiten mit dem neuen Header steht der Backend-Menübutton für angemeldete Nutzer direkt in der Kopfzeile: auf dem Desktop vor „Alles aus Stuttgart“, mobil zwischen Logo und Suche. Das Menü bietet weiterhin die zur Benutzerrolle passenden Einträge.

Öffentliche Seiten und Backend/Auth behalten getrennte CSS- und JavaScript-Einstiege. `frontend.css` enthält die gemeinsamen Basisstile und die öffentlichen Seitenstile, sodass öffentliche Seiten nur eine blockierende CSS-Datei anfordern. Backend und Login verwenden weiterhin `shared.css` und `backend.css`. Oswald und Archivo Narrow kommen als lokale WOFF2-Dateien aus der Asset-Pipeline; es werden keine externen Schrift-CDNs geladen. Die TTF-Dateien bleiben für serverseitige Renderjobs im Image.

#### Queue-, Proxy- und Kapazitätsdiagnose auf dem CX33

nginx schreibt `proxy_timing` als JSON mit eigener Request-ID, Release, Status,
festen Routenkategorien sowie Gesamt-, Upstream-, Verbindungs- und Headerzeit in
Sekunden. Rails ergänzt `request_timing`: `queue_ms` misst die Zeit vom
nginx-Eingang bis zur Middleware, `app_ms` bis zur Rückgabe der Rack-Antwort.
Die Auslieferung eines Streaming-Bodys ist nur in der nginx-Gesamtzeit enthalten.
Diese Queuezeit umfasst auch Proxy- und vorgelagerte Middlewarearbeit; sie ist
kein isolierter Puma-Backlogwert. nginx überschreibt eingehende Startzeit und
Request-ID. Fehlende, ungültige, zukünftige oder über fünf Minuten alte Startwerte
liefern `queue_ms: null`; sie dürfen nicht als null Millisekunden aggregiert werden.
`at` ist die Unixzeit. Die Releasekennung akzeptiert ausschließlich einen Git-SHA.

Die neuen Metriklogs enthalten keine rohen Pfade, Querystrings, IP-Adressen,
Useragents, Cookies oder Tokens. Pfade wie Passwort-Reset und signierte Medien
werden ausschließlich als feste Kategorien geschrieben. Bestehende Rails-Logs
und nginx-Fehlerdiagnosen sind davon unabhängig und dürfen nicht ungeprüft als
Performanceartefakte exportiert werden. nginx behält seine Fehlerdiagnose bei;
Crawlerablehnungen erzeugen keine zusätzlichen rohen Requestzeilen im Fehlerlog.
Docker begrenzt die kombinierten Rails-/nginx-Logs jedes produktiven App-Containers
auf drei Dateien à 10 MB. Das ist eine Größenbegrenzung, keine garantierte Anzahl
Tage; vor einem Vergleich rechtzeitig ausschließlich die beiden JSON-Ereignisse
sichern und sensible bestehende Logzeilen verwerfen.

Der Produktions-Webcontainer bietet Puma-Statistiken nur unter
`/rails/tmp/puma-control/stats.sock`. Verzeichnis und Socket sind ausschließlich
für den Containerbenutzer zugänglich (0700). Es gibt keinen öffentlichen
Steuerport; selbst am Socket sind Steueraktionen gesperrt. Im ausgewählten
Webcontainer genügt für eine lesende Diagnose:

```bash
docker exec WEB_CONTAINER curl --silent --fail \
  --unix-socket /rails/tmp/puma-control/stats.sock http://localhost/stats
```

`backlog`, `running`, `pool_capacity` und die Workerstatistiken mit
`queue_ms`/`app_ms` vergleichen. Die `pools` jeder Rails-Timingzeile enthalten nur
lokale Zähler (`size`, `busy`, `idle`, `dead`, `waiting`) bereits registrierter
Active-Record-Pools; die Messung öffnet keine DB-Verbindung und fragt keine Daten
ab. Die Arrayeinträge sind keine Datenbanknamen und keine hostweiten Werte.
Die theoretischen Limits und aktuelle PostgreSQL-Verbindungen müssen separat
über den freigegebenen lesenden Diagnoseweg geprüft werden.

Für nicht notwendige Trainings-/SEO-Crawler (`GPTBot`, `ClaudeBot`, `Bytespider`,
`CCBot`, `AhrefsBot`, `SemrushBot`, `MJ12bot`, `DotBot`) gilt pro nginx-Container
zusammen ein dynamisches Budget von einer Anfrage pro Sekunde mit drei zusätzlichen
Burstplätzen. Darüber antwortet nginx sofort mit 429 und `Retry-After: 2`; bei
nachlassender Last wird das Budget wieder frei. Die Useragent-Angabe ist eine
unverifizierte Klassifizierung und kann umgangen werden. Google, Bing,
`Claude-SearchBot`, `OAI-SearchBot`, `ChatGPT-User`, Social-Vorschauen und normale
Browser werden von dieser Regel nicht begrenzt. Assets, Medien und der exakte
Healthcheck `/up` bleiben ausgenommen. Staging erhält kein Crawlerlimit, damit
Basic Auth weiterhin vor jeder Inhalts-/Fehlerantwort greift. `robots.txt` bittet
kooperative Crawler zusätzlich, `/search` und `/events/search_overlay` auszulassen.

Am 22. Oktober 2026 wurden auf dem bestehenden CX33 (vier vCPU, 7.751 MiB RAM)
die Profile 2 × 3, 3 × 3 und 3 × 2 verglichen. Acht repräsentative Routen erhielten
je ein, zwei und vier gleichzeitige Anfragen, zweimal sechs Sekunden je Profil
und Messpunkt. Die Reihenfolge war 2 × 3 → 3 × 3 → 3 × 2 → 3 × 2 → 3 × 3 → 2 × 3.
Die folgende Tabelle fasst beide Wiederholungen bei vier gleichzeitigen Anfragen
zusammen; p95 bezeichnet die Antwortzeit, die 95 % der Anfragen unterschreiten.

| Seite | Anfragen/s 2 × 3 | Anfragen/s 3 × 2 | p95 2 × 3 | p95 3 × 2 |
| --- | ---: | ---: | ---: | ---: |
| Startseite | 3,87 | 5,57 | 1.448 ms | 1.056 ms |
| Highlights | 19,79 | 27,13 | 337 ms | 254 ms |
| Genre | 19,84 | 28,08 | 296 ms | 206 ms |
| Eventdetail | 11,59 | 16,55 | 519 ms | 354 ms |
| Newsübersicht | 21,60 | 32,11 | 286 ms | 198 ms |
| Newsartikel | 16,16 | 23,57 | 367 ms | 244 ms |
| Suche | 5,16 | 5,54 | 938 ms | 802 ms |
| FAQ | 18,66 | 25,69 | 332 ms | 239 ms |

**Gewählt ist 3 × 2:** Unter dieser Last stiegen die Durchsätze um 7–49 %, die
p95-Zeiten sanken um 15–34 %. 3 × 3 bot insgesamt keinen zusätzlichen Vorteil;
3 × 2 behält die bisherigen sechs Anfrageslots und hatte auf sieben der acht
Routen die niedrigere p95 als 3 × 3. Bei geringer Last gab es keinen allgemeinen
Gewinn: FAQ-p95 lag mit einem Client bei 203 statt 168 ms, mit zwei Clients bei
181 statt 167 ms. Die kurzen Wiederholungen schwankten; sie begründen keine
statistische Sicherheit oder Zusage für jede Lastsituation.

Alle 10.930 Anfragen der 144 Messpunkte lieferten HTTP 200; die erfassten lokalen
Poolzähler zeigten keine wartenden Kunden. Die begleitende PostgreSQL-Stichprobe
beobachtete höchstens 53 Verbindungen ohne ihren eigenen Diagnosezugang bei
`max_connections=100` und keinen Zuwachs von Primary-Tempdateien. Sie begann erst
während des zweiten Blocks; diese Werte sind keine vollständigen Spitzenwerte.
Daraus ergibt sich kein Anlass, DB-Pools, PostgreSQL-Speicher oder Jobparallelität
zu erhöhen. Leere Ready-/Blocked-/Claimed-Queues im vorherigen passiven Zeitfenster
waren ebenfalls kein Hinweis auf fehlende Jobkapazität.

Die Last kam direkt vom Host auf kurzlebige zusätzliche Puma-Prozesse mit dem
unveränderten veröffentlichten Image `6c3c0018`. Die normalen acht Web-/Job-Rollen
beider Anwendungen und Umgebungen liefen weiter. `Connection: close` entsprach
dem tatsächlich gerenderten nginx-Upstream-Verhalten. Eine frühere Reihe mit
Keepalive wurde getrennt aufbewahrt und nicht eingerechnet. Die Zeiten enthalten
keinen Browser, TLS oder nginx und sind **keine LCP-Messung**; DSL und WLAN gehen
nicht in die Antwortzeiten ein. Direkte Anfragen haben keinen gültigen
nginx-Startzeitstempel; ihr `queue_ms: null` ist keine gemessene Queuezeit von null.

Im gesamten Versuch blieben mindestens 1.657 MiB `MemAvailable`, während der alte
Webprozess und das jeweilige Versuchsprofil gleichzeitig liefen. Die
Host-CPU war während der Messfenster im Mittel rund 51–58 % ausgelastet, mit
kurzen Ausschlägen bis 100 %. Das ist ein Vergleich mit approximierter
Web-Überlappung, kein Nachweis eines echten Container-Rollouts. Der separat
beobachtete Stuttgart-Jobpeak von rund 2.015 MiB und Spitzen anderer Rollen
wurden nicht gezielt gleichzeitig erzeugt. Als konservatives Risikoszenario:
Der Jobpeak lag rund 1.196 MiB über seiner Momentaufnahme. Zieht man diese
Differenz vom niedrigsten 3-×-2-Messwert (1.682 MiB) ab, bleiben nur rund
486 MiB. Das ist keine gemessene Gleichzeitigkeit; cgroup-Peaks enthalten auch
Dateicache. Es reicht aber ausdrücklich nicht als Nachweis von 1 GiB Reserve
bei gleichzeitigen Spitzen. Vor einer produktiven Freigabe ist dieser
Rolloutvorbehalt zu klären. Die zusätzliche Last veränderte auch den historischen
Speicher-Peak des Webcontainers; dieser ist kein Wert für den normalen Dauerbetrieb.

Kamal ersetzt Web- und Job-Rolle mit ausdrücklich gesetztem
`boot.parallel_roles: false` nacheinander. Innerhalb einer Rolle überlappen neuer
und alter Container weiterhin bis zum Drain. Vor Freigabe beide Anwendungen in
Produktion und Staging, alle Ruby-Prozesse, PostgreSQL sowie Rollout und Rollback
berücksichtigen; Pools sind je Prozess und Datenbank konfiguriert und keine
hostweiten Limits. Nach Auslieferung Antwortzeiten, Fehler, Puma-Backlog,
Poolwartezeiten, CPU-/Memory-Pressure und die minimale RAM-Reserve prüfen.
Dauerhaft über 100 ms Queue-p95, wartende Poolkunden, steigende 5xx oder weniger
als 1 GiB Reserve verlangen eine erneute Bewertung. Den echten Rollout und
Jobspitzen separat beobachten; die kurze Reihe garantiert deren Reserve nicht.

Die Konfiguration durchläuft Main-CI, Staging und die menschliche
Production-Freigabe. Bei einer Verschlechterung über den dokumentierten
GitHub-Rollback auf das vorherige geprüfte Image mit seiner Konfiguration
zurückgehen. `PRODUCTION_DOMAIN_MODE` und das Staging-`noindex`-Profil bleiben
unverändert.

Der Hetzner-Host ist für mehrere Kamal-Apps vorbereitet. `stuttgart-live.de` bleibt der Eigentümer der fachlichen Produktionsdatenbank und des Docker-Volumes `stuttgart_live_de_storage`. Weitere Apps wie `russ-live.de` dürfen diese Primärdatenbank nur mit einem separaten read-only PostgreSQL-Benutzer lesen und dasselbe Storage-Volume mounten. Queue, Cache und Cable bleiben je App getrennt, damit Worker und Laufzeitdaten nicht zwischen Projekten kollidieren.

Die Ziel-IP und der gepinnte SSH-Host-Key stehen versioniert in [config/deploy.hetzner.shared.yml](config/deploy.hetzner.shared.yml).
Produktion ist unter `https://stuttgart-live.de/` erreichbar. Das GitHub-Environment
`production` verwendet `PRODUCTION_DOMAIN_MODE=live`; `www.stuttgart-live.de`
leitet mit HTTP 308 und erhaltenem Pfad sowie Querystring zur Hauptdomain weiter.
Kamal verwaltet HTTPS automatisch und speichert die Zertifikate im persistenten
Volume `kamal-proxy-config`. Kamal setzt `APP_HOST` zur Laufzeit im Container.
Die aktuellen DNS-Werte, der bisherige WordPress-Rückweg und der Stand der
Abschlussbereinigung stehen im [Betriebsrunbook](docs/operations/domainumzug-und-staging.md#betriebsstand-nach-dem-domainumzug).

### Staging und Suchindex

Die getrennte Staging-Umgebung `https://staging.stuttgart-live.de/` erzwingt
Basic Auth und `STAGING_NOINDEX=true`. nginx setzt dort global den Header
`X-Robots-Tag: noindex, nofollow`, auch für `sitemap.xml`, Assets, Media-Dateien
und den Healthcheck `/up`. Produktion unter der neuen Hauptdomain wird indexiert.
Die automatische TLS-Verwaltung ist übernommen; das Übergangsprofil
`live_preissued` wird im laufenden Betrieb nicht mehr verwendet.

Die Search-Console-Verifizierungsdatei [public/google8f1bf564d79d9e2c.html](public/google8f1bf564d79d9e2c.html) muss nach dem Domainwechsel unter `https://stuttgart-live.de/google8f1bf564d79d9e2c.html` mit `200 OK` erreichbar sein. Den Status der bestehenden Domain- oder URL-Präfix-Property separat im zuständigen Google-Konto prüfen. Die öffentliche Produktion bleibt indexierbar; Staging behält Basic Auth und `noindex`.

### Was lokal wichtig ist

Für manuelle Produktions-Kommandos brauchst du lokal:

- `config/master.key`
- die versionierte Datei `config/deploy.hetzner.shared.yml`
- eine lokale `.kamal/secrets.hetzner`
- den SSH-Key `~/.ssh/stgt-live-hetzner-github` für den Benutzer `deploy`
- optional den SSH-Key `~/.ssh/stgt-live-hetzner-admin` für Host-Administration als `admin`
- eine `.env` mit `DB_PASSWORD`, `KAMAL_REGISTRY_PUSH_TOKEN` und `KAMAL_REGISTRY_PULL_PASSWORD`
- eine `.env` mit `MEDIA_PROXY_SECRET`, wenn du das Produktions-Setup lokal gegen Hetzner prüfst oder deployen willst
- optional `RUSS_LIVE_PRIMARY_DB_PASSWORD` und `RUSS_LIVE_OPERATIONAL_DB_PASSWORD`, wenn du das Host-Setup für `russ-live.de` per Ansible ergänzen willst

Für lokale Sentry-Release-Meldungen zusätzlich:

- `SENTRY_AUTH_TOKEN` in `.env` oder in der Shell
- optional `SENTRY_ORG` und `SENTRY_PROJECT` zum Überschreiben der Standardwerte `sks-russ` und `stuttgart-live`

Der aktuell konfigurierte Zielhost ist `46.225.224.194`.

Vor manuellen Kamal-Eingriffen sollte immer dieser Check laufen:

```bash
bin/hetzner-check
```

Das Skript liest die versionierte Hetzner-Konfiguration, prüft die lokalen SSH-Keys sowie die Vollständigkeit von `.kamal/secrets.hetzner` gegen `config/deploy.hetzner.yml` und bricht bei Abweichungen sofort ab.

Wichtig: Die lokale `.kamal/secrets.hetzner` ist hier keine Klartext-Secret-Datei. Sie ist ignoriert und löst nur die Deploy-Secrets aus `.env` und `config/master.key` auf. Die App-Konfiguration für Importer, Newsletter und SMTP kommt aus `config/credentials.yml.enc`. Als Vorlage dient `.kamal/secrets.hetzner.example`.

GitHub Actions nutzt diese lokale Datei nicht. Der Workflow erzeugt zur Laufzeit eine eigene `.kamal/secrets.hetzner` aus den in GitHub hinterlegten Secrets.

### CI, Staging und Produktionsfreigabe über GitHub

Die gemeinsame Architektur und die verbleibenden Betriebsnachweise stehen in
[INFRA.md](INFRA.md); Host-Eingriffe und Domainwechsel im
[Betriebsrunbook](docs/operations/domainumzug-und-staging.md).

Pull Requests und `main` durchlaufen die vollständigen Prüfungen mit
`mise exec -- bin/ci`. Meldet ein Abhängigkeitsaudit eine verwundbare Bibliothek,
aktualisiere sie gezielt, übernimm das zugehörige Lockfile und führe die vollständige
CI erneut aus.
Vor einem lokalen Release-Check aktualisiert `mise exec -- bundle exec bundler-audit check --update`
die Sicherheitsdatenbank, damit neue Meldungen auch lokal berücksichtigt werden.

Bei einem Push auf `main` baut ein zweiter Job parallel
das Image mit dem SHA-Tag dieses Commits und hält dessen Digest im Artefakt
`main-image` fest. Erst wenn Prüfungen und Build erfolgreich sind, startet
`Deploy Staging`. Der Workflow checkt exakt den geprüften Commit aus, übernimmt
das Image aus demselben CI-Lauf und prüft reale nginx-HTTP-Antworten, bevor
Staging-Secrets bereitgestellt werden. Die reguläre PR-CI veröffentlicht kein
Image; es gibt keinen `latest`-Tag als Freigabegrundlage.

Der HTTPS-Smoke-Test am laufenden Staging prüft per `HEAD` die erste Medien-URL,
deren Pfad mit `/media/` beginnt. Diese URL muss auf eine der beiden
Staging-Domains zeigen.

Für eine Vorschau vor dem Merge öffnest du **Actions → Deploy PR Staging → Run
workflow**, lässt den Branch auf **main** und gibst die PR-Nummer ohne `#` ein.
Der PR muss offen sein, aus diesem Repository stammen und nach `main` zeigen.
Der neueste `Main Checks`-Lauf für seinen aktuellen Commit muss erfolgreich sein;
Fork-PRs sind für diesen manuellen Ablauf nicht zugelassen.

Ein Branch braucht dafür zunächst einen offenen Pull Request nach `main`. Der
PR bestimmt den zu deployenden Branch; die Branch-Auswahl des Workflows bleibt
auf `main`. Der Workflow muss zuvor selbst nach `main` übernommen worden sein.
Nach weiteren Pushes in den PR-Branch wartest du erneut auf die grüne CI und
startest den Workflow für dieselbe PR-Nummer noch einmal.

Alternativ startest du den Deploy mit der GitHub CLI, hier für den Beispiel-PR
`123`:

```bash
gh workflow run deploy-pr-staging.yml \
  --repo marcbey/stuttgart-live.de --ref main -f pr_number=123
```

Der Workflow baut das App-Image des gewählten PR-Commits und prüft vor dem Deploy
erneut PR, CI und Image-Digest. Ein inzwischen geänderter oder geschlossener PR
benötigt einen neuen Lauf. Deploy-Steuerung, Kamal-Konfiguration und HTTP-Prüfungen
kommen aus dem beim Workflow-Start festgelegten Main-Commit. Änderungen an diesen
Steuerdateien werden daher erst nach ihrem Merge wirksam. Die Zusammenfassung
des erfolgreichen Laufs verlinkt PR, CI und
[Staging](https://staging.stuttgart-live.de/) und nennt Commit sowie Digest.

PR-Vorschauen verwenden dieselbe Staging-Umgebung und dieselben Deploy-Sperren wie
Main-Deployments. Sie ersetzen den dort laufenden Stand. Nach dem Merge wird der
neue Main-Stand weiterhin automatisch auf Staging deployt. Ein PR-Deploy erzeugt
keinen Produktionsnachweis und startet keine Produktionsfreigabe; dafür bleibt
der vollständige Main-CI-/Staging-Ablauf erforderlich. Daten und bereits
ausgeführte Migrationen werden beim Wechsel des Images nicht zurückgesetzt.

Installierte Gems werden in CI, Staging und beim Produktionsdeploy anhand von
Betriebssystem, Architektur, Ruby-Version und `Gemfile.lock` wiederverwendet.
Produktion liest den Cache passend zum festgelegten Kontrollcode und führt
weiterhin `bundle install` aus. Docker speichert
zusätzlich die Build-Layer einschließlich der Zwischenstufen im GitHub-Actions-Cache.
Ein fehlender Cache führt zu einer regulären Neuinstallation beziehungsweise einem
vollständigen Build. Der erste Lauf füllt die Caches; Laufzeitvergleiche sind erst
bei Folgeläufen mit unveränderten Abhängigkeiten aussagekräftig.

CI-Läufe aus der Zeit vor dieser Umstellung enthalten noch kein `main-image`.
Ein daraus gestarteter Staging-Deploy bricht ab; ein neuer Push auf `main` muss
zuerst einen erfolgreichen Lauf mit Image-Artefakt erzeugen. Es gibt keinen
automatischen Neubau als Ersatz für einen fehlenden Build-Nachweis.

Jeder neue Web- und Job-Container hält den geprüften Digest im Label
`live.release_digest` fest. So bleiben wiederholte Deployments desselben Commits
eindeutig, auch wenn Docker mehrere Build-Nachweise für identische Image-Bytes
kennt. Das Label muss weiterhin zu den lokalen Image-Digests und zur laufenden
Image-ID passen. Ältere Container ohne Label werden nur bei genau einem Digest
akzeptiert; mehrdeutige Altcontainer benötigen einen frischen regulären Deploy.

Ein erfolgreicher `Deploy Staging` auf `main` startet automatisch
[`Deploy Production`](https://github.com/marcbey/stuttgart-live.de/actions/workflows/deploy-production.yml).
Die Vorbereitung prüft den Staging-Nachweis und zeigt in der Laufzusammenfassung
die aktuelle Produktionsversion, den Kandidaten, den Versionsvergleich und die
zugehörigen Pull Requests. Danach wartet der Produktionsjob auf **Review
deployments** für das Environment `production`. Marc (`marcbey`) oder Katharina
(`kasch0`) kann die Freigabe erteilen; eine der beiden Freigaben reicht aus.
Beide dürfen auch einen selbst gestarteten Rollback freigeben. Für diesen Ablauf
brauchen sie Repository-Schreibzugriff und müssen als erforderliche Reviewer im
Environment eingetragen sein. Administratoren dürfen den Schutz nicht umgehen.

Ändert sich während der Wartezeit der Produktionsstand, muss die Freigabe mit
aktuellem Versionsvergleich neu vorbereitet werden.

Neuere erfolgreiche Staging-Versionen ersetzen ältere noch wartende automatische
Produktionsfreigaben. Laufende Deployments werden dabei nicht abgebrochen.
Wartende Freigaben blockieren weder Staging noch das andere Projekt. Vor dem
eigentlichen Deploy prüft der Ablauf erneut, ob der freigegebene Stand weiterhin
aktuell ist; ein inzwischen überholter normaler Freigabelauf wird abgewiesen.

Vorbereitung und Deployment prüfen Repository, Main-CI, Artefakt, Konfiguration,
aktuellen Registry-Digest und die Kompatibilität zum tatsächlich produktiven
anderen Projekt. Der Deploy verwendet das geprüfte Image ohne Neubau und den
bei der Vorbereitung festgelegten Kontrollcode. Nach dem Kamal-Pull und nach dem
Start müssen Digest und laufende Container übereinstimmen. Beide Projekte und
Umgebungen teilen sich die Host-Sperre; ein Fehler löst keinen gemeinsamen
Proxy-Neustart aus.

Die Produktionsjobs verwenden die vorhandene Buildx-CLI nur zum Prüfen der
Registry-Manifeste und starten dafür keinen zusätzlichen BuildKit-Container.
Die abschließende Prüfung aller laufenden App-Rollen bündelt die Docker-Abfragen
in einer SSH-Verbindung; Image-ID, Digest-Label sowie fehlende oder doppelte
Rollen werden weiterhin geprüft. Die erforderlichen Prüfungen nach der Freigabe
bleiben erhalten, damit zwischenzeitliche Änderungen erkannt werden.

Die GitHub-Environments `staging` und `production` müssen vor Aktivierung des
Ablaufs eingerichtet sein. `production` verlangt die oben genannte Freigabe,
erlaubt Selbstfreigaben und beschränkt Deployments auf `main`. Die Vorbereitung
nutzt aus `staging` nur den SSH-Key zum Lesen der laufenden Versionen und zum
geordneten Ersetzen wartender Freigaben; sie erzeugt kein Staging-Deployment und
erhält keine Produktions-Secrets. Anwendungsschlüssel und Datenbankpasswörter
sind getrennt. Für Staging-Deployments werden ausschließlich diese ausdrücklich
benannten Secrets verwendet:

- `STAGING_RAILS_MASTER_KEY` und `STAGING_PEER_RAILS_MASTER_KEY`
- `STAGING_DB_PASSWORD`
- `STAGING_MEDIA_PROXY_SECRET`, gemeinsam mit Russ-Staging
- `STAGING_BASIC_AUTH_HTPASSWD` und `STAGING_HTTP_AUTH` (`benutzer:passwort`)
- `STAGING_SSH_PRIVATE_KEY` und `STAGING_KAMAL_REGISTRY_PULL_PASSWORD`
- optional `STAGING_SENTRY_AUTH_TOKEN`

Das Production-Environment verwendet weiterhin `RAILS_MASTER_KEY`, `DB_PASSWORD`,
`MEDIA_PROXY_SECRET`, `KAMAL_SSH_PRIVATE_KEY` und `KAMAL_REGISTRY_PULL_PASSWORD`.
Sentry ist optional. Bei gesetztem `SENTRY_AUTH_TOKEN` verwendet die Meldung
`SENTRY_ORG` und `SENTRY_PROJECT` und nennt das tatsächliche Deployment-Ziel.
GitHub Actions installiert bei Bedarf `sentry-cli` 3.8.3 für die bestehenden
Release-Kommandos.
Der Produktionsworkflow meldet den Release nach Freigabe der gemeinsamen
Host-Sperre. Schlägt die Meldung fehl, erscheint eine Warnung mit der
ausgerollten Git-SHA im Actions-Log und der Produktionslauf bleibt erfolgreich.
Der Ruby-Pin wird in CI und Deploy über mise gelesen. Domain, Server-IP und
SSH-Host-Key kommen aus den versionierten Zielprofilen.

Der Nachweis wird 14 Tage als `staging-release` aufbewahrt. Fehlende, abgelaufene
oder nachträglich ersetzte Artefakte werden abgewiesen. Eine reguläre
Freigabe (`promote`) verlangt zusätzlich den neuesten erfolgreichen Staging-Lauf
und dessen weiterhin laufendes Staging-Image. Ein ausdrücklich gewählter
`rollback` darf einen älteren gültigen Nachweis verwenden und überspringt nur
diese beiden Aktualitätsprüfungen. Image-Digest, Konfiguration und der aktuelle
Produktions-Peer bleiben auch beim Rollback geprüft. Der gewählte Code muss mit
dem aktuellen Datenbankschema kompatibel sein; Migrationen werden nicht
rückgängig gemacht. Bei einem anderen produktiven Peer ist ein neuer
Staging-Nachweis erforderlich. Die geprüfte Staging-Kombination und der geprüfte
Produktions-Peer können
unterschiedliche Commits haben; dadurch lassen sich die beiden Projekte
nacheinander freigeben.

Beim Domainwechsel wird Russ zuerst vollständig öffentlich abgenommen. Danach
braucht Stuttgart einen frischen regulären Main-CI-/Staging-Nachweis gegen diese
Russ-Produktionsversion. Die anschließenden Domain-/TLS-Profile verwenden dasselbe
geprüfte Image. Das [Umzugsrunbook](docs/operations/domainumzug-und-staging.md)
beschreibt die STRATO-Weiterleitung und die akzeptierte Übergangszeit durch den
bisherigen Stuttgart-IPv6-Eintrag mit 24 Stunden TTL.

Für die Kompatibilitätsprobe wird nur das Schema des produktiven Peers mit dessen
bestehender Datenbankrolle schreibgeschützt gelesen; Produktionszeilen und
Produktionsschlüssel werden nicht exportiert. Die Daten stammen aus Staging und
werden beim Export erneut maskiert. Eine kurzlebige Docker-Umgebung ohne externes
Netzwerk lädt die passenden Schemata und Daten in PostgreSQL 19 und prüft beide
konkreten Images einschließlich gemeinsamer Anmeldung. Alle drei Images werden
in einem gemeinsamen Archiv übertragen, sodass gemeinsame Dateischichten nur
einmal übertragen werden. Jede Image-Identität wird anschließend einzeln geprüft.
Die festen Staging-Namen und -Profile bleiben auch dort erhalten. Medien und
HTTPS werden zusätzlich auf der vollständigen geschützten Staging-Umgebung
geprüft. Der Image-Vergleich berücksichtigt die leeren
Standardfelder, die ältere Docker-Versionen ergänzen; geänderte Laufzeitwerte,
unbekannte Zusatzfelder und Dateischichten führen weiterhin zum Abbruch. Der Lauf nennt
die jeweilige Prüfphase, ohne Daten oder Schlüssel auszugeben. Schemamigrationen müssen
weiterhin auf die Verträglichkeit mit laufenden Web-/Job-Prozessen geprüft werden;
eine Code-Rückkehr setzt keine Datenbank zurück.

Die HTTPS-Prüfung erlaubt Staging pro Leseversuch bis zu 60 Sekunden, damit auch
eine kalte Seite auf den bewusst kleinen Ressourcen fertig rendern kann.
Produktion behält 15 Sekunden. Ein hängender Staging-Aufruf führt weiterhin zum
Abbruch; der Prüfclient protokolliert die Phase und die Fehlerklasse ohne Nutzdaten.

### Die wichtigsten Kommandos

Für die reguläre Freigabe den automatisch gestarteten `Deploy Production`-Lauf
öffnen, die Versionszusammenfassung prüfen und `production` freigeben. Ein
manueller Rollback wird auf `main` mit der Run-ID des gewünschten erfolgreichen
[`Deploy Staging`](https://github.com/marcbey/stuttgart-live.de/actions/workflows/deploy-staging.yml)-Laufs gestartet:

```bash
gh workflow run deploy-production.yml --ref main -f staging_run_id=RUN_ID -f mode=rollback
```

Alternativ in GitHub Actions **Run workflow** öffnen, Branch `main`,
`staging_run_id` und Modus `rollback` wählen. Auch dieser Lauf zeigt zuerst die
Versionen und wartet danach auf dieselbe Produktionsfreigabe. Für eine bewusst
manuell gestartete reguläre Freigabe `mode=promote` verwenden; dafür gelten die
Aktualitätsprüfungen des automatischen Ablaufs.

Direkte lokale Deploys sind kein Ersatz für diesen Freigabenachweis. Für das
initiale Staging-Bootstrap gelten die dokumentierten Betriebsprüfungen; auch dabei
werden Version und Digest fest vorgegeben und die gemeinsame Sperre verwendet.

Status und Logs:

```bash
bin/kamal details -d hetzner
bin/kamal app containers -d hetzner
bin/kamal app version -d hetzner
```

Rails protokolliert Fehler in Web- und Job-Containern mit Schweregrad und
zugelassener Fehlerklasse. Anfrageinhalte, freie Fehlermeldungen und
Benutzerangaben werden vor der Ausgabe verworfen. Neue Login-Ereignisse
enthalten nur das Ergebnis. Stündliche Jobs entfernen alte Einträge aus
`login_attempts` und alte Fehlerdetails aus Solid Queue ab sechs Tagen.
Fehlgeschlagene Jobs können weiterhin erneut gestartet werden.

Die nginx-Zugriffslogs enthalten technische Zeitmessungen und Routenmuster.
Die gefilterten Containerlogs beider Apps und des gemeinsamen Proxys werden
über das [Websitejournal](infra/ansible/README.md#logaufbewahrung-für-beide-websites)
abgerufen. Das Journal bleibt auf der Systemplatte über Neustarts hinweg
abrufbar. Seine Einträge werden stündlich ab sechs Tagen gelöscht.

Als Host-Administrator liest du die letzten Einträge mit
`sudo journalctl --namespace=live-web --since '15 min ago'`.

Anfragen mit widersprüchlichen Client-IP-Headern werden mit der öffentlichen Fehlerseite und HTTP 400 abgewiesen. Die Rails-Prüfung auf IP-Spoofing bleibt dabei aktiv; ungültige Header erreichen weder Anmeldung noch reguläre Seitenverarbeitung.

Rails-Konsole, Shell und Tasks im laufenden Container:

```bash
bin/hetzner-check
bin/kamal app exec --interactive --reuse "bin/rails console" -d hetzner
bin/hetzner-check
bin/kamal app exec --interactive --reuse "bash" -d hetzner
bin/hetzner-check
bin/kamal app exec --reuse "bin/rake <namespace>:<task>" -d hetzner
bin/hetzner-check
bin/kamal app exec --reuse "bin/rails runner 'puts Event.count'" -d hetzner
bin/hetzner-check
bin/kamal app exec --reuse "bin/rails db:migrate" -d hetzner
```

`--interactive` brauchst du für Konsole und Shell. `--reuse` sorgt dafür, dass das Kommando im bereits laufenden Container statt in einem frischen Einmal-Container ausgeführt wird.

### SSH auf den Server

Für Container-nahe Eingriffe als `deploy`:

```bash
ssh -i ~/.ssh/stgt-live-hetzner-github deploy@46.225.224.194
```

Für Host-Administration als `admin`:

```bash
ssh -i ~/.ssh/stgt-live-hetzner-admin admin@46.225.224.194
```

Nützliche Host-Kommandos:

```bash
docker ps
docker logs <container_id>
docker inspect <container_id>
sudo systemctl status docker
sudo journalctl -u docker -n 200 --no-pager
```

### Datenbank und Uploads

PostgreSQL 19 läuft direkt auf dem gemeinsamen Host für Produktion und Staging.
Der [Betriebsablauf für PostgreSQL](infra/ansible/README.md#postgresql-19-auf-ubuntu-2404)
beschreibt die Paketquelle und den Wechsel der Hauptversion. Die App nutzt in Produktion folgende Datenbanken:

- `stuttgart_live_de_production`
- `stuttgart_live_de_production_cache`
- `stuttgart_live_de_production_queue`
- `stuttgart_live_de_production_cable`

Automatische Bibliotheksupdates dürfen PostgreSQL nicht ungeplant neu starten:
Die Ansible-Base-Rolle stellt deshalb den Neustart von `postgresql@19-main.service`
durch `needrestart` gezielt zurück. Updates werden weiterhin installiert; ein
ausstehender PostgreSQL-Neustart muss anschließend in einem abgestimmten
Wartungsfenster für alle Apps auf dem Host nachgeholt werden. Anwendung und
Prüfschritte sind im [Ansible-Betriebsablauf](infra/ansible/README.md) beschrieben.

Für `russ-live.de` legt das Host-Setup zusätzlich getrennte Operational-Datenbanken an:

- `russ_live_de_production`
- `russ_live_de_production_cache`
- `russ_live_de_production_queue`
- `russ_live_de_production_cable`

`russ_live_de_production` ist die writable Russ-Domain-Datenbank für eigene
Russ-Live-Modelle, Sessions und Login-Audit-Daten. `russ-live.de` liest
`stuttgart_live_de_production` zusätzlich nur über den PostgreSQL-Benutzer
`russ_live_de_reader`. Dieser Benutzer bekommt `CONNECT`, `USAGE` und `SELECT`,
aber keine Schreibrechte. Migrationen für Stuttgarts Primärdatenbank laufen
ausschließlich aus diesem Repository.

Uploads liegen im Docker-Volume `stuttgart_live_de_storage`. Der Host-Pfad dafür ist üblicherweise `/var/lib/docker/volumes/stuttgart_live_de_storage/_data`. Lokale Datenbank-Backups liegen standardmäßig unter `/var/backups/stuttgart-live`; der tägliche Backup-Cronjob schreibt sein Log nach `/var/log/stuttgart-live-db-backup.log`.
Öffentliche Bild-URLs zeigen in Production auf signierte `/media/...`-Pfade. Dieselbe gespeicherte Datei oder Variante bleibt URL-stabil; wenn ein Bild im Backend ersetzt wird oder eine neue Active-Storage-Variante entsteht, rendert Rails eine neue URL. Damit wird kein manuelles Cache-Purging für den Media-Pfad benötigt.

Datenbankzugriff auf dem Host:

```bash
sudo -u postgres psql
sudo -u postgres psql -l
sudo -u postgres psql stuttgart_live_de_production
sudo -u postgres pg_dump stuttgart_live_de_production > /tmp/stuttgart_live_de_production.sql
```

Event-Bestand lokal leeren, ohne die Importtabellen anzufassen:

```bash
bin/rails events:maintenance:purge_all
```

Der Task löscht `events` samt Relationen und event-bezogene `import_event_images`, lässt aber `raw_event_imports` unverändert.

Kompletter lokaler Reset von Events, Importläufen, Rohimporten und Solid-Queue-Jobzustand:

```bash
bin/rails events:maintenance:purge_all_with_imports
```

Der Task leert zusätzlich `import_runs`, `import_run_errors`, `raw_event_imports` sowie die laufzeitbezogenen `solid_queue_*`-Tabellen. Importquellen, Whitelists und wiederkehrende Queue-Definitionen aus `config/recurring.yml` bleiben erhalten; Reservix-Checkpoints werden zurückgesetzt.

Gezielter Reset für LLM-Enrichment-Daten, Event-Genre/Sub-Genre-Zuordnungen, die zugehörigen LLM-Läufe und passende Queue-Jobs:

```bash
bin/rails events:maintenance:reset_llm_enrichment
```

Der Task löscht alle Einträge aus `event_llm_enrichments`, `event_genres` und `event_sub_genres`, entfernt die zugehörigen `import_runs` mit `source_type = "llm_enrichment"` samt `import_run_errors` und räumt passende `solid_queue_jobs` inklusive ihrer Laufzeitzustände ab. Andere Importläufe und Queue-Jobs bleiben erhalten.

Russ-Live-Freigaben für alle Events zurücksetzen:

```bash
mise exec -- bin/rails events:maintenance:reset_publish_on_russ_live
```

Der Task setzt `events.publish_on_russ_live` überall auf `NULL`. Damit sind bestehende Events nicht mehr explizit für Russ Live freigegeben oder gesperrt und müssen redaktionell neu bewertet werden.

Bestehende Venue-Dubletten anhand des flexiblen Venue-Matchings zusammenführen:

```bash
mise exec -- bin/rails venues:maintenance:backfill_duplicates
```

Der Task gruppiert bestehende Venues über denselben Match-Key wie der Merge-Import, hängt Events auf eine kanonische Venue um, übernimmt fehlende Metadaten und ein vorhandenes Logo und löscht anschließend redundante Dubletten wie `LKA-Longhorn Stuttgart` neben `LKA-Longhorn`.

Bestehende Eventim-Ticketangebote aus aktuellen Rohimporten reparieren:

```bash
DRY_RUN=1 mise exec -- bin/rails importing:eventim:repair_ticket_offers
mise exec -- bin/rails importing:eventim:repair_ticket_offers
```

Der Task nutzt dieselbe Eventim-Konsolidierung wie der Merge. Im Dry-Run meldet er pro Event-Reihe, welche stale Offers entfernt, welche fehlenden Offers angelegt und welche gemischten Eventim-Serien als uneindeutig übersprungen würden. Manuelle Ticket-Overrides werden dabei nicht verändert.

### Produktionsdatenbank aus lokalem Dump wiederherstellen

Dieser Eingriff betrifft auch Russ, das die Stuttgart-Datenbank mitliest.
Beide Produktions-Apps und alle Deployments für das Wartungsfenster koordinieren;
Datenbankmutationen unter der gemeinsamen Host-Sperre ausführen. Vor dem
Wiederanlauf die Russ-Reader-Grants wiederherstellen und beide Apps prüfen.
Die folgenden Stuttgart-Kommandos allein ersetzen diese Koordination nicht.

Die lokalen Dumps unter `/var/backups/stuttgart-live` werden im PostgreSQL-Custom-Format erstellt. Sie müssen deshalb mit `pg_restore` zurückgespielt werden, nicht mit `psql < dump.sql`. Ein Restore überschreibt produktive Daten und gehört in ein bewusstes Wartungsfenster.

Zuerst auf dem Host prüfen, welche Dumps vorhanden sind. Für einen vollständigen Stand sollten die vier Datenbanken mit demselben Zeitstempel verwendet werden:

```bash
ssh -i ~/.ssh/stgt-live-hetzner-admin admin@46.225.224.194
sudo find /var/backups/stuttgart-live -maxdepth 1 -type f -name "*.dump" -printf "%TY-%Tm-%Td %TH:%TM %s %f\n" | sort
```

Vor einem produktiven Restore sollte mindestens der Hauptdump einmal in eine temporäre Datenbank geladen werden:

```bash
DUMP=/var/backups/stuttgart-live/stuttgart_live_de_production-YYYYMMDD-HHMMSS.dump
sudo -u postgres createdb --owner=stuttgart_live_de stuttgart_live_de_restore_check
sudo -u postgres pg_restore --dbname=stuttgart_live_de_restore_check --no-owner --role=stuttgart_live_de "$DUMP"
sudo -u postgres psql stuttgart_live_de_restore_check -c "select count(*) from events;"
sudo -u postgres dropdb stuttgart_live_de_restore_check
```

Für den eigentlichen Restore die App zuerst stoppen, damit währenddessen keine Container in die Datenbanken schreiben:

```bash
bin/hetzner-check
bin/kamal app stop -d hetzner
```

Dann auf dem Host die bestehenden Datenbanken trennen, neu anlegen und die passenden Dumps zurückspielen:

```bash
ssh -i ~/.ssh/stgt-live-hetzner-admin admin@46.225.224.194
BACKUP_DIR=/var/backups/stuttgart-live
STAMP=YYYYMMDD-HHMMSS

sudo -u postgres psql -v ON_ERROR_STOP=1 <<'SQL'
SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE datname IN (
  'stuttgart_live_de_production',
  'stuttgart_live_de_production_cache',
  'stuttgart_live_de_production_queue',
  'stuttgart_live_de_production_cable'
) AND pid <> pg_backend_pid();

DROP DATABASE IF EXISTS stuttgart_live_de_production;
DROP DATABASE IF EXISTS stuttgart_live_de_production_cache;
DROP DATABASE IF EXISTS stuttgart_live_de_production_queue;
DROP DATABASE IF EXISTS stuttgart_live_de_production_cable;
CREATE DATABASE stuttgart_live_de_production OWNER stuttgart_live_de;
CREATE DATABASE stuttgart_live_de_production_cache OWNER stuttgart_live_de;
CREATE DATABASE stuttgart_live_de_production_queue OWNER stuttgart_live_de;
CREATE DATABASE stuttgart_live_de_production_cable OWNER stuttgart_live_de;
SQL

for db in \
  stuttgart_live_de_production \
  stuttgart_live_de_production_cache \
  stuttgart_live_de_production_queue \
  stuttgart_live_de_production_cable
do
  sudo -u postgres pg_restore --dbname="$db" --no-owner --role=stuttgart_live_de "$BACKUP_DIR/$db-$STAMP.dump"
done
exit
```

Danach die App wieder starten und prüfen:

```bash
bin/hetzner-check
bin/kamal app start -d hetzner --version <VERSION>
curl -I https://stuttgart-live.de
```

### Produktionsdatenbank neu aufsetzen

Auch hier gelten die Voraussetzungen des Restore-Abschnitts: Beide
Produktions-Apps einschließlich Russ koordinieren, konkurrierende Deployments
für das Wartungsfenster aussetzen und Datenbankmutationen unter der gemeinsamen
Host-Sperre ausführen. Anschließend Russ-Reader-Grants wiederherstellen und beide
Apps prüfen. Die folgende Befehlsfolge ist ausschließlich der Stuttgart-Baustein;
sie ist allein keine vollständige Wiederherstellungsanleitung für den gemeinsamen Host.

Ein vollständiges Neuaufsetzen der Produktionsdatenbanken ist ein Host-Eingriff und darf nicht nur als App-User per `db:setup` erfolgen. Der Datenbankbenutzer der Anwendung hat bewusst kein `CREATEDB`.

Stuttgart-Baustein nach Erfüllung dieser Voraussetzungen:

1. App kontrolliert stoppen:

```bash
bin/hetzner-check
bin/kamal app stop -d hetzner
```

2. Datenbanken auf dem Host als `postgres` neu anlegen:

```bash
ssh -i ~/.ssh/stgt-live-hetzner-admin admin@46.225.224.194
sudo -u postgres psql -v ON_ERROR_STOP=1 <<'SQL'
DROP DATABASE IF EXISTS stuttgart_live_de_production;
DROP DATABASE IF EXISTS stuttgart_live_de_production_cache;
DROP DATABASE IF EXISTS stuttgart_live_de_production_queue;
DROP DATABASE IF EXISTS stuttgart_live_de_production_cable;
CREATE DATABASE stuttgart_live_de_production OWNER stuttgart_live_de;
CREATE DATABASE stuttgart_live_de_production_cache OWNER stuttgart_live_de;
CREATE DATABASE stuttgart_live_de_production_queue OWNER stuttgart_live_de;
CREATE DATABASE stuttgart_live_de_production_cable OWNER stuttgart_live_de;
SQL
exit
```

3. Schema und Seeds aus der App laden:

```bash
bin/hetzner-check
bin/kamal app exec -d hetzner -- bin/rails db:schema:load db:seed
```

4. Vorherigen Release-Container oder einen frischen Deploy wieder hochfahren und prüfen:

```bash
bin/hetzner-check
bin/kamal app start -d hetzner --version <VERSION>
curl -I https://stuttgart-live.de
```

`bin/rails db:setup` ist für dieses Produktions-Setup nicht der richtige Weg, weil das Kommando Datenbanken anlegen will.

### Wenn es Probleme gibt

Für die meisten Störungen reicht diese Reihenfolge:

1. `bin/kamal details -d hetzner` prüfen
2. Als Host-Administrator `sudo journalctl --namespace=live-web --since '15 min ago'` ansehen
3. bei App-Fehlern per `bin/kamal app exec --interactive --reuse "bin/rails console" -d hetzner` in die Konsole
4. bei Host-Problemen per SSH `docker ps` und `systemctl status docker` prüfen
5. einen weiterhin gültigen, schema-kompatiblen Staging-Nachweis für die gewünschte Version über `Deploy Production` freigeben

### Rückkehr zu einem älteren Code-Stand

Dafür in `Deploy Production` auf `main` den Modus `rollback` und einen weiterhin
gültigen Staging-Lauf für die gewünschte Version auswählen; das Kommando steht
oben unter „Die wichtigsten Kommandos“. Vorher prüfen, dass dessen Code mit dem
inzwischen vorhandenen Datenbankschema arbeitet und der aktuelle Produktions-Peer
im Nachweis enthalten ist. Die Freigabe durch Marc oder Katharina bleibt
erforderlich. Bei abweichendem Schema, geändertem Produktions-Peer oder
abgelaufenem Artefakt zuerst einen neuen konkreten Staging-Nachweis erstellen.
Ein Code-Rollback setzt weder Datenbank noch Uploads zurück.

Der zeitlich begrenzte Rückweg zum bisherigen WordPress beim Domainwechsel ist
ein eigener DNS-Rückweg: ausschließlich die gesicherten Web-Einträge
wiederherstellen. Er verändert weder Rails-Daten noch Microsoft-365-Einträge.


## Weiterführende Dateien

Wenn du tiefer einsteigen willst, sind diese Dateien meist die besten Startpunkte:

- `config/routes.rb` für die fachliche Struktur der HTTP-Oberfläche
- `app/services` für zentrale Geschäftslogik
- `app/queries` für Listen- und Lesezugriffe
- `app/jobs` für Hintergrundverarbeitung
- `config/ci.rb` für den CI-Ablauf
- `config/deploy.hetzner.yml` für das Produktions-Deployment
- `HETZNER.md`, `INFRA.md` und `infra/ansible/README.md` für Infrastrukturdetails

## Alte URLs für den Domainwechsel vorbereiten

Der Redirect-Dienst bearbeitet ausschließlich öffentliche GET-/HEAD-Anfragen, die die App regulär mit 404 beantwortet. Vorhandene Seiten haben Vorrang. Insbesondere wird ein WordPress-Kurzlink wie `/?p=429061` auf einer erfolgreichen Startseitenantwort nicht umgeleitet. Die Auflösung erfolgt vollständig lokal; fehlende Artikel, Veranstaltungen oder Dateien werden dabei nicht importiert.

Die Inventarisierung muss stattfinden, solange `stuttgart-live.de` noch den alten öffentlichen WordPress-Bestand ausliefert. Nach dem Domainwechsel würde derselbe Aufruf bereits die neue App erreichen. `SOURCE_URL` akzeptiert ausschließlich die alten Hosts `stuttgart-live.de` und `www.stuttgart-live.de`, keine beliebigen Ersatzhosts.

```bash
# Kleiner erster Lauf: maximal 20 Inhalts-/Dateiabrufe, keine unbegrenzte Vollinventur
MAX_PAGES=20 mise exec -- bin/rails legacy_redirects:inventory
# Fortsetzen: bereits erfolgreich erfasste Quellen und deren Links werden wiederverwendet
MAX_PAGES=10000 mise exec -- bin/rails legacy_redirects:inventory
# Bereits erfasste Seiten bewusst erneut abrufen
REFRESH=1 MAX_PAGES=10000 mise exec -- bin/rails legacy_redirects:inventory
# Vorhandene Blog-Quell-URLs übernehmen und bekannte Quellen lokal auflösen
mise exec -- bin/rails legacy_redirects:prepare
mise exec -- bin/rails legacy_redirects:report
SAMPLES=100 mise exec -- bin/rails legacy_redirects:benchmark
```

Der Import startet beim Sitemap-Index, berücksichtigt `robots.txt` und folgt öffentlichen internen Inhaltslinks und Bild-/PDF-Verweisen. Er arbeitet nacheinander mit höchstens zwei Abrufen pro Sekunde, kurzen Zeitlimits, höchstens zwei Wiederholungen und fünf Weiterleitungen. HTML ist auf 2 MB, Dateien auf 25 MB begrenzt. Pro Lauf werden höchstens 1.000 Sitemaps und 100.000 verschiedene Quellen entdeckt; `MAX_PAGES` begrenzt zusätzlich die Inhalts-/Dateiabrufe (Standard 10.000). Ein unterbrochener Lauf lässt sich mit demselben Befehl fortsetzen. HTTP-Fehler bleiben sichtbar und werden beim nächsten Lauf erneut versucht. Technische Sitemap- oder Robots-Fehler brechen den Lauf ab, damit ein unvollständiger Bestand nicht als erfolgreich erscheint.

Die lokale Vorbereitung mit `legacy_redirects:prepare` allein übernimmt nur bereits bekannte Quellen und vorhandene Blog-Quell-URLs. Sie crawlt keine alten Eventseiten. Für Event-Weiterleitungen muss deshalb zuerst die Inventarisierung gelaufen sein. Eine ausschließlich mit Blog-Zuordnungen gefüllte Verwaltung ist noch keine vollständige Vorbereitung des Umzugs.

Zur Abnahme mindestens eine echte alte Event-URL ohne manuelle Zuordnung prüfen: Quelle per GET und HEAD mit 301, `Location` direkt auf die kanonische Event-Detailseite, Ziel öffentlich mit 200. Beispielsweise gehört `/events/luvre47/` nach erfolgreicher Inventarisierung zu `/events/luvre47-2026-10-23`; Suchparameter wie `?q=luvre47` gehören nicht zum kanonischen Weiterleitungsziel. Im Backend müssen Herkunft „Automatisch“, Inhaltstyp „Event“ und belastbare Quelldaten sichtbar sein.

Alte Überschriften dürfen Künstler und Programm gemeinsam enthalten, auch wenn die neue App sie getrennt speichert. Dieser Vergleich benötigt weiterhin passende Termin-/Ortsdaten und übereinstimmende bekannte Uhrzeiten. Widersprüchliche Jahres- oder Ausgabenangaben bleiben ausgeschlossen; aus einer reinen Künstlerüberschrift wird kein Reihenersatz abgeleitet.

Nach der Vorbereitung lassen sich unter **Backend → Weiterleitungen** (`/backend/redirects`, nur für Admins) Zuordnungen prüfen, manuell ändern oder deaktivieren. Manuelle Entscheidungen bleiben auch beim erneuten Import erhalten. Unklare Treffer, alte Ortsseiten ohne Gegenstück und fehlende Inhalte bleiben ungelöst und liefern weiterhin 404. Veranstaltungen benötigen belastbare Termin-/Ortsdaten; ein gleicher Künstler allein genügt nicht. Dateien erhalten nur bei belegter Zuordnung oder identischer Prüfsumme ein vorhandenes öffentliches Ziel.

`tmp/legacy_redirects/report.json` und `report.csv` unterscheiden gültige Redirects, bereits aktuelle öffentliche Pfade, ungelöste Quellen, Sperren und Abruffehler. Die Prüfung der Ziele erfolgt anhand der lokalen Veröffentlichungsregeln; `current_public_200` ist eine lokale Bewertung, kein durchgeführter HTTP-Aufruf. Eine tatsächliche HTTP-Abnahme erfolgt separat, beispielsweise mit `curl -I https://stuttgart-live.de/ALTE-URL` nach der Umschaltung beziehungsweise gegen die passend konfigurierte Vorschau. Der Import ändert weder DNS noch TLS.

Der Benchmark schreibt `tmp/legacy_redirects/benchmark.json`. Er misst den lokalen Resolver getrennt mit vorbereitetem Zustand und mit zurückgesetzten automatischen Zuordnungen innerhalb zurückgerollter Datenbanktransaktionen. Manuelle Regeln bleiben auch bei kalten Stichproben unmittelbar verbindlich. Netzwerk und die reguläre 404-Verarbeitung der App sind ausgeschlossen. Die Ergebnisse belegen keine Produktionslatenz: Die Ziele p95 unter 20 ms für gespeicherte und unter 100 ms für erstmalige Auflösung müssen unter produktionsnaher Last gesondert geprüft werden.

## Getrennte Umgebungen betreiben

Das Kamal-Ziel `staging` verwendet weiterhin `RAILS_ENV=production`, aber
`APP_ENVIRONMENT=staging`. Datenbanken, PostgreSQL-Rollen, Credentials und das
Medienvolume sind von Produktion getrennt. Beide Staging-Apps teilen sich nur
`stuttgart_live_de_staging_storage`; Russ liest ausschließlich die
Stuttgart-Staging-Datenbank. Produktionswerte in geerbten Datenbank-URLs werden
beim Start abgelehnt.

Das Produktionsziel bleibt `hetzner`; sein Hostprofil wird über
`PRODUCTION_DOMAIN_MODE` gewählt. Das Staging-Ziel schaltet selbst keine
Produktionsdomain um.
Für Staging müssen eigene `config/credentials/staging.yml.enc` sowie ein eigener
Schlüssel bereitgestellt werden; der Produktionsschlüssel ist kein Ersatz.
Das Beispiel `.kamal/secrets.staging.example` liest ausschließlich ausdrücklich
bereitgestellte Staging-Werte. `bin/hetzner-check --destination staging` lädt
keine Produktions-`.env` und lehnt `.kamal/secrets-common` für Staging ab. Der bisherige Check verwendet `--destination hetzner`.

Die Staging-Umgebungen sind eingerichtet. Bei einem Neuaufbau müssen zuerst
Datenbanken, bereinigte Daten, Zugriffsschutz und Deployment-Prüfungen vollständig
vorliegen; der Bereitstellungsablauf steht im gemeinsamen Betriebsrunbook.

Staging versendet E-Mails ausschließlich an das gemeinsame interne Mailpit-Postfach.
Die Oberfläche ist auf Hetzner nur über `127.0.0.1:8025` erreichbar. Für den lokalen
Zugriff: `ssh -N -L 8025:127.0.0.1:8025 deploy@46.225.224.194`, danach
`http://localhost:8025` öffnen. Mailpit hält höchstens 1.000 Nachrichten und hat
keinen externen SMTP-Relay. Das Image ist auf einen Digest festgelegt (siehe
[offizielle Docker-Dokumentation](https://mailpit.axllent.org/docs/install/docker/)).
Automatische wiederkehrende Jobs sind in Staging ausgeschaltet; lokale manuelle
Jobs bleiben möglich. Mailjet-, Meta-, externe Import- und kostenpflichtige
KI-Aufrufe werden an den echten Client-Grenzen blockiert, auch bei versehentlich
vorhandenen API-Zugangsdaten. Öffentliche Tracking-Pixel bleiben in Staging aus.

Das Staging-Ziel benötigt zusätzlich `STAGING_BASIC_AUTH_HTPASSWD` als vollständige
htpasswd-Zeile (`Benutzer:Hash`). Für das kryptografisch zufällige Staging-Passwort
(mindestens 32 Zeichen) SHA-512-crypt verwenden. Den Hash auf dem Linux-Host mit
`openssl passwd -6 -stdin` erzeugen; das System-OpenSSL von macOS unterstützt
diese Option nicht.
Den Benutzernamen vor den erzeugten Hash setzen. nginx prüft diesen Hash bei jedem
Bild, Skript und Stylesheet erneut; ein teurer Bcrypt-Hash bremst deshalb die gesamte
Seite. `STAGING_HTTP_AUTH` muss weiterhin denselben Benutzer und dasselbe Passwort
enthalten. Der Hash wird als Secret behandelt; das Startskript schreibt ihn mit
Dateirechten `0600`.
Fehlt er, startet nginx nicht. In Staging gelten Basic Auth und `noindex, nofollow`
auch für Assets, Medien und Fehlerantworten. Antworten werden dort nicht öffentlich
zwischengespeichert. Ausschließlich der exakte Healthcheck `/up` bleibt öffentlich
und enthält keine Anwendungsdaten. nginx prüft dabei den Rails-Healthcheck von
Puma, damit ein noch nicht gestarteter oder defekter App-Prozess nicht als bereit gilt.

Das Staging-Deployment aktiviert `MEDIA_PROXY_ENABLED=true`, damit öffentliche
Bilder wie in Produktion über signierte `/media/`-Pfade direkt von nginx kommen.
Ohne diese Einstellung bleiben Bildbereiche mit erzwungener Medienauslieferung
leer; die übrigen Bilder belasten Rails mit einzelnen Proxy-Aufrufen.

`APP_ALLOWED_HOSTS` enthält die erlaubten Hostnamen als kommagetrennte Liste.
`CANONICAL_REDIRECT_ENABLED=false` hält die Weiterleitung bis zum Umschaltfenster
ausgeschaltet. Bei aktivierter Weiterleitung führen erlaubte Alias-Hosts mit
HTTP 308 auf den festen HTTPS-Host aus `APP_HOST`; Pfad und Suchparameter bleiben
erhalten. Fremde Hosts werden abgewiesen. Die bisherige Produktionsdomain und ihre
Medien-Signierschlüssel bleiben bis zur geplanten Umschaltung erhalten.

Nach jedem Image-Build muss die Laufzeitprüfung mit
`APP_IMAGE=<gebautes-image> mise exec -- ruby test/ops/nginx_runtime_check.rb`
bestehen. Sie startet isolierte Testcontainer mit synthetischen Daten und
prüft Weiterleitungen, Zugriffsschutz sowie beide Medien-Signaturverfahren.
Sie prüft auch das von Kamal benötigte `service`-Label und ruft `bin/jobs --help`
sowie `bin/rails server --help` auf, um Fehler beim Laden der Gems vor dem
Deployment zu erkennen.

Alle Deployments beider Projekte und Umgebungen müssen dieselbe Sperre auf dem
Hetzner-Host halten. Der Wrapper `mise exec -- script/ops/deploy_with_lock --host
46.225.224.194 --key ~/.ssh/stgt-live-hetzner-github -- BEFEHL` hält sie während
des gesamten Befehls. Geht die SSH-Verbindung verloren, wird der verwaltete
Prozess samt Unterprozessen beendet. Gemeinsame Proxy-Neustarts gehören in einen
separat koordinierten Host-Eingriff und nicht in einen automatischen Deploy-Retry.

Die tatsächlichen Staging-Rechte werden nach Einrichtung und Datenübernahme mit
`bin/rails runner script/ops/check_staging_acl.rb` im jeweiligen Staging-Container
geprüft. Schreibprüfungen verwenden ausschließlich `WHERE FALSE` und Rollback;
Produktionsdatenbanken werden nur auf die erwartete Verbindungsverweigerung geprüft.

### Bereinigte Staging-Daten manuell erneuern

Ein Refresh ersetzt ausschließlich die acht Staging-Datenbanken und das gemeinsame
Staging-Medienvolume. Produktionsdatenbanken und Produktionsmedien bleiben die
Lesequellen. Die Staging-Apps bleiben währenddessen aus; sie starten ohne eine gültige
`/rails/storage/.staging-ready.json` weder Web noch Worker. Offline-Runner und
Migrationen sind weiterhin möglich. Ein fehlgeschlagener Refresh startet keine alten
Container neu. Nach Erfolg startet der reguläre Deployment-Ablauf die Apps.

1. Aus `config/staging-refresh.example.json` ein eigenes Manifest erstellen. Eine neue
   `snapshot_id` vergeben, beide Registry-Images mit vollständigem SHA256-Digest und
   den SHA256 der jeweiligen Schema-Datei eintragen. Die Schema-Versionen müssen zur
   laufenden Produktion und zu diesen Images passen. Bei abweichenden Schemata erst
   die Kompatibilität klären; das Tool bricht vor der Datenübernahme ab.
2. Auf dem Server unter `/etc/live-staging/` eigene `stuttgart_live_de.env` und
   `russ_live_de.env` sowie `staging-admin-password` vorbereiten: Eigentümer `root`,
   Modus `0600`, keine Symlinks. Die Env-Dateien enthalten ausschließlich vollständige
   Staging-Profile und deren separate Secrets. Das Admin-Passwort hat 32–72 Zeichen
   und wird über STDIN an den Offline-Runner übergeben. Produktions-Secrets dürfen
   in diesen Dateien nicht vorkommen. Der Admin meldet sich anschließend in beiden
   Apps als `staging-admin@example.invalid` an.
3. Lokal zunächst `mise exec -- bin/staging-refresh --snapshot /pfad/manifest.json`
   ausführen und den Plan prüfen. Erst mit zusätzlichem `--execute` werden Änderungen
   vorgenommen. Der SSH-Admin-Key muss vorhanden sein; die Host-Identität wird strikt
   gegen `known_hosts` geprüft. Das Tool protokolliert Phasennamen, keine Datensätze
   oder Secret-Werte.

Der Refresh hält dieselbe serverseitige Dateisperre wie beide Deployments. Die
privilegierte Verbindung hält sie über alle Phasen; bei einem Verbindungsabbruch
bleibt eine noch laufende Phase weiterhin unter dieser Sperre. Zuerst werden die
Staging-Dienste gestoppt und ihre Readiness entfernt. Zwei Medienkopien umrahmen
konsistente `pg_dump`-Snapshots je fachlicher Datenbank. Dumps werden ohne fremde
Owner und ACLs wiederhergestellt. Cache, Queue und Cable entstehen leer. Das Tool
bereinigt zuerst Stuttgart, stellt Russ' Leserechte wieder her, bereinigt Russ,
migriert mit den angegebenen Images und prüft abschließend Rollen, Daten und alle
referenzierten Medien. Fehlende Medien erfordern einen neuen vollständigen Refresh.

Kopierte Nutzer behalten ihre IDs für Fremdschlüssel, erhalten synthetische Angaben,
unbekannte neue Passwörter und verlieren Adminrechte. Nur ein neu angelegter
Staging-Admin erhält ein bekanntes eigenes Passwort. Sessions, Login-Versuche,
Newsletter-Empfänger/Einwilligungen und Social-Verbindungen samt verschlüsselten
Tokens werden ohne Entschlüsselung entfernt. Import-Rohdaten, Fehler und
Laufprotokolle verschwinden; öffentliche LLM-Ergebnisse verweisen anschließend auf
einen leeren synthetischen Importlauf. Private Redaktionsnotizen, externe
Newsletter-IDs und freie Crawl-Metadaten werden entfernt. Bestehende Legacy-Ziel-
Zuordnungen, Veröffentlichungsfreigaben, Event-IDs und Medienzuordnungen bleiben.
Das gilt auch für importierte öffentliche Bildverweise, die direkt einem bestehenden
Event zugeordnet sind: Ohne sie bleiben Karten ohne redaktionelles Bild leer. Nur
Bildverweise auf Rohimporte oder fehlende Events werden gelöscht; Cache-Fehler und
Cache-Zeitstempel der erhaltenen Bildverweise werden bereinigt.
Kontakt- und Teamangaben in Russ werden synthetisch. Die Staging-Kopie ist für
Layout- und Funktionstests gedacht und keine Inhaltsfreigabe echter Kontaktdaten.
Die Medienprüfung kontrolliert Dateien, Größe und Prüfsummen für alle durch
Attachments oder Varianten referenzierten Active-Storage-Blobs sowie die eigenen
Medienpfade von Russ. Unverknüpfte, unvollständige Upload-Einträge können bereits
in Produktion ohne Datei existieren und blockieren diese Prüfung nicht.

Erst nach allen Prüfungen wird die Readiness atomisch veröffentlicht. Rohdumps
liegen bis dahin unter `/var/lib/live-staging-refresh/<snapshot_id>/` mit privaten
Rechten und werden vor der Freigabe gelöscht. Bei einem Fehler bleiben sie dort
für die geschützte Diagnose; anschließend manuell entfernen. Das ersetzt keine
Produktionssicherung und deren Wiederherstellungsprobe.

Die Sanitizer-Tests laden vollständige Schemata mit echten Fremdschlüsseln in
isolierte PostgreSQL-19.0-Container. Deshalb benötigt auch `bin/ci` eine laufende
Docker-Engine; es gibt für diese Prüfungen keinen stillen Skip.


Der Domainwechsel verwendet ausschließlich die Production-Environment-Variable
`PRODUCTION_DOMAIN_MODE`: `legacy` (Standard) erhält den bisherigen schopp3r-Host;
`prepared` bedient Hauptdomain und `www` mit vorab ausgestelltem Zertifikat,
ohne kanonische Weiterleitung und mit noindex; `live_preissued` aktiviert
308-Weiterleitungen und Indexierung mit demselben Zertifikat; `live` wechselt
nach bestätigter DNS-Propagation zur automatischen Zertifikatsverwaltung.
Für die beiden Zwischenmodi müssen `SSL_CERTIFICATE_PEM` (vollständige Kette) und
`SSL_PRIVATE_KEY_PEM` als Production-Environment-Secrets vorhanden sein; sie
werden ausschließlich dem Proxy übergeben. Schlüssel, Laufzeit und beide SANs
werden vor dem Deploy geprüft. Jeder Lauf protokolliert Modus, Hosts,
Weiterleitung, Indexierung und TLS-Art. Derselbe geprüfte Commit/Digest kann
zur Änderung dieser Laufzeitwerte erneut freigegeben werden; Kamal ersetzt dabei
auch Container derselben Version. Die beiden Modi mit Vorabzertifikat prüfen HTTPS direkt gegen die feste
Hetzner-IP mit unverändertem TLS-Hostnamen. Die öffentliche DNS-Prüfung folgt
separat beim Livegang. Ab `prepared` sind die schopp3r-Adressen nicht mehr Teil
des Proxy-Ziels. Staging behält unabhängig davon sein festes, geschütztes Profil.

Der gemeinsame [Betriebsablauf für Domainwechsel, DNS-Abgleich und Staging](docs/operations/domainumzug-und-staging.md)
beschreibt die Bereitstellung, den technischen Microsoft-365-DNS-Abgleich und den gezielten Rückweg.


Freigabemanifeste verwenden Schema-Version 2: `paired_app` und
`compatible_peers` enthalten jeweils Image-Name, Commit und Digest. Ein neu
gebautes Peer-Image mit unverändertem Commit benötigt einen neuen Nachweis.
Nach einem Deploy-/Refresh-Abbruch bleibt die Operationsmarkierung
`/var/lock/live-deploy/active-operation` bestehen und sperrt weitere Eingriffe.
Erst nach bestätigtem Ende aller bisherigen Host-Mutationen administrativ gemäß
gemeinsamem Runbook freigeben; es gibt keine automatische Ablaufzeit.

`mise install` stellt neben Ruby und Python auch das gepinnte Bun für den
JavaScript-Sicherheitsaudit in `bin/ci` bereit. Dadurch führt GitHub dieselben
vollständigen Prüfungen wie die lokale Umgebung aus.

### Statische Landingpages

Die eigenständigen Angebotsseiten liegen unter `public/ovo` und
`public/mamma-mia` und sind unter `/ovo/` beziehungsweise `/mamma-mia/` erreichbar.
Auch Aufrufe ohne abschließenden Schrägstrich funktionieren. Bilder, Stylesheets
und Skripte im HTML verwenden deshalb Pfade ab der Website-Wurzel (etwa
`/ovo/ovo-business.jpg`), damit der Browser sie bei beiden URL-Varianten findet.
Nur benötigte Webdateien werden veröffentlicht. Die mit versionierten
Mamma-Mia-Ordner `Vorlagen` und `gallery` sowie lokale Zugangsdaten-Notizen
sind über `.dockerignore` vom App-Image ausgeschlossen. Änderungen durchlaufen denselben PR-, CI- und
Staging-Ablauf wie die übrige Website.

Die Landingpages öffnen als eigenständige Seiten. Das OVO-Plakat bleibt
zentriert und maximal 1.000 Pixel breit, mit schwarzem Hintergrund daneben.
Der Zurück-Link liegt über die gesamte Browserbreite in
einem etwa 50 Pixel hohen, fest überlagerten schwarzen Streifen mit weißer
Schrift und führt zur übermittelten Herkunftsseite.
Fehlt diese Information (etwa beim direkten Öffnen), führt er zur Startseite.
Sprunglinks innerhalb der Landingpage verändern dieses Ziel nicht.
Die gemeinsame Navigation liegt in `public/landingpages`.

Mamma Mia lädt ihre Schriftdateien lokal aus der Asset-Pipeline. Die Dateinamen
enthalten einen Inhalts-Hash und `.digested`, damit Propshaft die in der
statischen `fonts.css` verwendeten URLs beim Build beibehält. Beim Austausch
einer Schrift müssen Hash und CSS-Verweis zusammen aktualisiert werden; die
Schriftlizenzen liegen neben den Dateien in `app/assets/fonts`.
