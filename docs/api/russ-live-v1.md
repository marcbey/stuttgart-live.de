# RUSS-Live-API v1 – Vertrag für Russ Team

Russ Team kann das bisherige HTML-Auslesen durch einen serverseitigen GET auf
`/api/v1/russ-live/events?from=2027-01-01&to=2027-12-31` ersetzen.
Die API ist ausschließlich lesend und nur mit gültigem API-Schlüssel erreichbar.
Produktion verwendet `https://stuttgart-live.de`. Staging benötigt zusätzlich
den bestehenden Basic-Auth-Zugang.

Die maschinenlesbare Definition steht in [russ-live-v1.openapi.yaml](russ-live-v1.openapi.yaml).
Sie verwendet [OpenAPI 3.1.1](https://spec.openapis.org/oas/v3.1.1.html).
[Synthetische Daten](examples/russ-live-events.json), eine
[leere Antwort](examples/russ-live-empty.json) und ein
[Fehlerbeispiel](examples/russ-live-error.json) liegen daneben.

## Zugang einrichten

Jede Anfrage sendet den geheimen Schlüssel im Header `X-Russ-Live-Api-Key`.
Er gehört ausschließlich in die serverseitige Geheimnisverwaltung des
autorisierten Dienstes, niemals in Browser-JavaScript, URLs oder das Repository.
Über das Netzwerk ausschließlich HTTPS verwenden. Der Besitz des Schlüssels
berechtigt zum Abruf; der Name des Clients oder dessen User-Agent wird nicht
als Identitätsnachweis verwendet. Website-Sitzungen gewähren keinen Zugriff.

Für jede Umgebung einen eigenen zufälligen Schlüssel erzeugen, beispielsweise
mit `openssl rand -hex 32` (64 Hex-Zeichen), und sicher an den Integrationspartner
übergeben. Die App akzeptiert nur konfigurierte Zeichenketten mit mindestens
32 Bytes. Diese Längenprüfung ersetzt keine zufällige Erzeugung.
Der reguläre GitHub-Ablauf verwendet getrennte Environment-Secrets:

| GitHub-Environment | Secret | Laufzeitvariable in der App |
| --- | --- | --- |
| `staging` | `STAGING_RUSS_LIVE_API_TOKEN` | `RUSS_LIVE_API_TOKEN` |
| `production` | `RUSS_LIVE_API_TOKEN` | `RUSS_LIVE_API_TOKEN` |

Die Übergabe erfolgt erst im jeweiligen Deployment-Schritt, nicht beim Image-Bau.
Staging übernimmt ausschließlich seinen ausdrücklich gesetzten Schlüssel.
Fehlt der Wert oder ist er zu kurz, bricht die Vorbereitung vor dem Deploy ab.
Die bestehenden Freigaberegeln bleiben bestehen. Das Einrichten eines Secrets
allein startet keinen Deploy und ändert keinen laufenden Container.

Alternativ kann die App den Wert aus Rails-Credentials lesen:

```yaml
russ_live_api:
  token: <geheimer Schlüssel dieser Umgebung>
```

Produktion verwendet `config/credentials.yml.enc`, Staging
`config/credentials/staging.yml.enc`. Die bestehenden Credential- und
GitHub-Freigabeabläufe aus der README gelten weiterhin. Die Implementierung
enthält keinen voreingestellten Schlüssel. Als Fallback liest die App
`RUSS_LIVE_API_TOKEN` aus ihrer Prozessumgebung. Ein vorhandener Credential-Wert
hat Vorrang: keinen abweichenden alten Wert dort belassen, wenn die
Environment-Secrets genutzt werden. Ein fehlender oder zu kurzer effektiver
Schlüssel sperrt die API mit 503.

Zum Schlüsselwechsel den Wert in der jeweiligen Geheimnisverwaltung ändern und
die App über den vorgesehenen Ablauf neu starten beziehungsweise deployen.
Anschließend akzeptiert sie nur den neuen Schlüssel; der Client muss denselben
Wert erhalten. Bei einem rollenden Deployment kann vorübergehend noch eine alte
Instanz laufen. Alte Schlüssel sind erst nach Abschluss des Rollouts vollständig
ungültig. Es gibt aktuell einen Schlüssel pro Umgebung, keine separaten
Client-Konten oder überlappende Schlüsselgültigkeit.

## Aufrufe durch Russ Team

Russ Team speichert den erhaltenen Schlüssel in seiner serverseitigen
Geheimnisverwaltung, getrennt nach Umgebung. Die folgenden Beispiele erwarten
ihn in der Prozessvariable `RUSS_LIVE_API_TOKEN`; der Wert wird über Standardeingabe
an curl übergeben und nicht in dessen Argumentliste geschrieben.

Produktion:

```bash
printf 'X-Russ-Live-Api-Key: %s\n' "$RUSS_LIVE_API_TOKEN" |
  curl --fail-with-body --silent --show-error \
    --user-agent 'RussTeam/1.0' --header @- \
    'https://stuttgart-live.de/api/v1/russ-live/events?from=2027-01-01&to=2027-12-31'
```

Staging verwendet seinen eigenen API-Schlüssel. `STAGING_HTTP_AUTH` enthält
zusätzlich den bestehenden Basic-Auth-Zugang als `Benutzer:Passwort`:

```bash
printf 'X-Russ-Live-Api-Key: %s\n' "$RUSS_LIVE_API_TOKEN" |
  curl --fail-with-body --silent --show-error \
    --user-agent 'RussTeam/1.0' --header @- --user "$STAGING_HTTP_AUTH" \
    'https://staging.stuttgart-live.de/api/v1/russ-live/events?from=2027-01-01&to=2027-12-31'
```

Für eine interaktive Staging-Probe kann `--user "$STAGING_USER"` nur den
Benutzernamen übergeben; curl fragt das Passwort dann verdeckt ab.
Die Aufrufe funktionieren erst, wenn die API samt Secret-Übergabe in der
jeweiligen Umgebung über den vorgesehenen Ablauf ausgerollt wurde.
Ein API-Schlüssel ersetzt keinen Staging-Basic-Auth-Zugang. Fehlende Basic Auth
kann schon vor Rails eine HTML-Fehlerantwort liefern.

## Lokal aufrufen

Einen eigenen Entwicklungsschlüssel in beiden Terminals als
`RUSS_LIVE_API_TOKEN` setzen. Falls bereits ein Credential-Wert vorhanden ist,
verwendet die App diesen; der Client muss dann denselben Wert senden.

```bash
mise exec -- bin/rails db:migrate
mise exec -- bin/dev
# In einem zweiten Terminal:
curl --fail-with-body --silent --show-error \
  --header "X-Russ-Live-Api-Key: $RUSS_LIVE_API_TOKEN" \
  'http://localhost:3000/api/v1/russ-live/events?from=2027-01-01&to=2027-12-31'
```

Auf Staging den Header unverändert senden und zusätzlich HTTP Basic Auth
verwenden. Der API-Schlüssel belegt deshalb nicht den `Authorization`-Header.

`from` und `to` sind Pflichtparameter: jeweils ein einzelnes gültiges Datum
`YYYY-MM-DD`, Jahr 0001–9999, `from <= to`. Beide Grenzen gehören zum Zeitraum.
Die Auswahl richtet sich ausschließlich nach dem Beginn des Einzeltermins in
`Europe/Berlin`. Intern gilt das halboffene Intervall vom Berliner Tagesbeginn
von `from` bis zum Berliner Tagesbeginn nach `to`, einschließlich der Zeitumstellungen.

Es gibt keine Seitennavigation, keine maximale Zeilenzahl und keine Begrenzung
auf zukünftige Termine. Parameter wie `page` oder `cursor` beeinflussen die
Antwort nicht. Eine erfolgreiche Antwort enthält immer den vollständigen Bestand
des Zeitraums, sortiert nach `date`, dann lexikografisch nach `id`.

## Daten und Identitäten

Die Auswahl nutzt wie `/russ-live` die vorhandenen Scopes `Event.published_live`
und `Event.sks_promoters`: Status `published`, Freigabezeitpunkt leer oder erreicht,
Veranstalter-ID beziehungsweise das bisherige ID-Fallback in `promoter_name`
in der konfigurierten SKS-Liste. Das separate Merkmal `publish_on_russ_live` ist
kein Filter dieser Seite und deshalb auch kein API-Filter. Eine Anmeldung
schaltet keine Vorschauinhalte frei. Andere Veröffentlichungszustände und
zukünftige Freigaben sind ausgeschlossen. Ein eigenes Privat-Merkmal besitzt
das bestehende Veranstaltungsmodell nicht; nicht öffentliche Inhalte bleiben
über diese Veröffentlichungsregeln ausgeschlossen.

| Feld | Bedeutung |
| --- | --- |
| `id` | Stabile Einzeltermin-ID, derzeit `termin-<Event.id>`. Als undurchsichtige Zeichenkette speichern. |
| `event_id` | Zugehörige Veranstaltung: `reihe-<EventSeries.id>` bei vorhandener Reihe, sonst `veranstaltung-<Event.id>`. |
| `title` | Künstler und Programm mit ` – ` verbunden; identische Teile nur einmal, HTML entfernt, Zeichenreferenzen aufgelöst. |
| `date` | Lokales Datum des tatsächlichen Beginns in Berlin. |
| `url` | Absoluter HTTPS-Link zur Detailseite des Einzeltermins, ohne Suchparameter. Host aus `APP_HOST`, lokal standardmäßig `stuttgart-live.de`. |
| `status` | `cancelled`, wenn die bestehende öffentliche Ticketstatus-Logik eine Absage liefert, sonst `scheduled`. Auch ausverkaufte oder vergangene Termine bleiben `scheduled`, solange nicht abgesagt. |
| `updated_at` | UTC-Zeitpunkt der letzten Änderung an den für die API relevanten Quelldaten, mit Mikrosekunden. |

Ein gespeichertes `Event` ist bereits ein Einzeltermin. Reihen liefern **alle**
passenden veröffentlichten Events, auch mehrere Vorstellungen am selben Tag.
Datumsanzeigetexte auf Karten erzeugen keine weiteren Termine. Mehrtägige Reihen
müssen wie bisher durch ihre tatsächlichen Einzeltermine gepflegt sein; eine bloße
Spannenbeschriftung belegt keine zusätzlichen Konzerttage.

Titel-, Slug- und Terminänderungen erhalten beide IDs. Der bestehende Import
findet verschobene Termine über ihre stabilen Anbieterreferenzen wieder.
Ein absichtliches Löschen und Neuanlegen erzeugt eine neue Identität. Eine
redaktionelle Änderung der Reihenzuordnung ändert `event_id`, behält aber `id`.
Russ Team darf weder aus Titel/Datum deduplizieren noch alle Termine mit gleicher
`event_id` auf einen Datensatz reduzieren.

`updated_at` stammt aus `events.public_api_updated_at`. Es wird bei Änderungen
an Künstler, Programm, Slug, Beginn, Reihenzuordnung, Veröffentlichung und
Veranstalterzuordnung sowie an den Quellen der Absageentscheidung fortgeschrieben.
Dazu gehören Anlage/Entfernung relevanter Ticketangebote, deren Anbieter,
Priorität und Absagestatus sowie Änderungen der Anbieterprioritäten. Auch eine
Änderung eines nachrangigen Statusangebots darf den Zeitpunkt fortschreiben,
obwohl das ausgewählte öffentliche Angebot gleich bleibt. Private Notizen,
Ticketpreise und reine Importdurchläufe verändern ihn nicht. Für Bestandsdaten
setzt die Migration den jüngsten bekannten Quellzeitpunkt als Ausgangswert;
eine rückwirkend exakte Änderungshistorie existiert nicht. Direkte SQL-Schreibzugriffe,
`update_all` und `update_columns` müssen bei Änderungen dieser Felder den
API-Zeitpunkt ausdrücklich mitführen, da sie Modell-Callbacks umgehen.

## Verbindlicher Abgleich in Russ Team

1. Den benötigten Zeitraum mit genau einer GET-Anfrage vollständig einlesen.
2. HTTP 200, JSON, `schema_version == 1`, `timezone == "Europe/Berlin"`,
   identische Bereichsgrenzen, eindeutige IDs und `total == events.length`
   prüfen. Unbekannte zusätzliche Felder dürfen ignoriert werden.
3. Erst danach den gesamten lokalen Bestand **innerhalb dieses Zeitraums**
   atomar ersetzen beziehungsweise anhand von `id` aktualisieren und fehlende
   Termine daraus entfernen. Eine erfolgreiche leere Antwort entfernt alle
   zuvor bekannten Termine dieses Bereichs.
4. Bei Netzwerkabbruch, Timeout, ungültigem/unvollständigem JSON, unbekannter
   Schemaversion oder jedem Fehlerstatus den bisherigen Bestand unverändert behalten.

Die Antwort ist ein aktueller vollständiger öffentlicher Bestand, kein Delta und
kein Löschprotokoll. Ein verschwundener Termin kann zurückgezogen, gelöscht,
umgruppiert oder aus dem Bereich verschoben worden sein. Deshalb den gesamten
benötigten Planungshorizont regelmäßig neu abrufen und IDs beim Übernehmen global
abgleichen. Außerhalb des angefragten Bereichs darf aus Abwesenheit nichts
abgeleitet werden. `updated_at` ersetzt diesen vollständigen Abgleich nicht.
Mehrere separat abgerufene Zeiträume sind keine gemeinsame Momentaufnahme.

## Fehler, Last und Konsistenz

Die App antwortet immer mit `application/json`, setzt `Cache-Control: no-store`
und liefert keine internen Fehlerdetails. Erfolgreich leere Ergebnisse sind
HTTP 200 mit `total: 0` und `events: []`. Fehler enthalten ausschließlich
`{"error":{"code":"…","message":"…"}}`, keine scheinbar erfolgreiche Liste.

| HTTP | `error.code` | Bedeutung |
| --- | --- | --- |
| 400 | `invalid_date_range` | Fehlendes/ungültiges Datum oder umgekehrter Zeitraum. |
| 401 | `unauthorized` | API-Schlüssel fehlt oder ist falsch. Schlüsselkonfiguration prüfen; den lokalen Bestand behalten. |
| 429 | `rate_limit_exceeded` | Mehr als 60 Abrufe pro IP innerhalb von 60 Sekunden; `Retry-After: 60`. |
| 503 | `temporarily_unavailable` | Server-Schlüssel nicht gültig konfiguriert, Datenbank nicht erreichbar oder Datenbankabfrage fehlgeschlagen; `Retry-After: 60`. |
| 500 | `internal_error` | Anderer technischer Fehler. |

Das Abruflimit verwendet Rails' vorhandenen Cache, in Produktion Solid Cache
in der separaten Cache-Datenbank. Gespeichert wird nur ein Zähler pro IP für diese
Controller-Schnittstelle, unabhängig vom Datumsbereich. Die erste Anfrage startet
ein festes 60-Sekunden-Fenster; weitere Anfragen verlängern es nicht. Auch ungültige
und nicht authentifizierte Anfragen zählen. Ab dem 61. Abruf gilt 429;
`Retry-After: 60` ist eine konservative Wartezeit, keine sekundengenaue Restzeit.
Die Prüfung läuft vor der Authentifizierung, sodass ein überschrittenes Limit
auch eine Anfrage ohne Schlüssel mit 429 beantwortet.

Solid Cache teilt den Zähler zwischen den App-Prozessen. Cache-Löschung oder
Verdrängung kann ihn zurücksetzen. Bei bestimmten vorübergehenden Cache-Fehlern
kann die Zählung ausfallen und das Limit vorübergehend nicht greifen. Die
Authentifizierung ist davon unabhängig: Ohne gültigen Schlüssel werden auch
dann keine Veranstaltungsdaten geliefert. Weder Schlüsselprüfungen noch
JSON-Antworten werden zwischengespeichert.

Nach 429/503 mindestens `Retry-After` abwarten,
sonst mit begrenzten Wiederholungen und wachsendem Abstand erneut versuchen.
Der normale Abgleich benötigt nur einen Abruf pro geplantem Intervall.
Vorgeschaltete Infrastruktur kann eigene Fehlerantworten (auch HTML) liefern;
auch diese sind niemals ein gültiger Datenbestand. Ein aussagekräftiger User-Agent
wie `RussTeam/1.0` vermeidet die Zuordnung zu den separat gedrosselten Crawlern.

Ereignisse und Angebote werden in einer PostgreSQL-Transaktion mit
`REPEATABLE READ` geladen und vollständig vor dem JSON-Rendern zusammengestellt.
Es gibt weder Streaming von Teilantworten noch gespeicherte API-Ergebnislisten.
Die bestehenden zentralen Veranstalter- und Anbieterregeln bleiben maßgeblich.
Eine übergroße Antwort oder ein Ressourcenfehler muss als fehlgeschlagener Abruf
behandelt werden; die API schneidet Ergebnisse nicht stillschweigend ab.
