# Ansible für Hetzner App-Host

Dieses Verzeichnis konfiguriert den gemeinsamen Hetzner-Host für Stuttgart Live
und Russ Live. Die aktuelle Architektur und die Freigaberegeln für Produktion und
Staging stehen in [INFRA.md](../../INFRA.md). Host-Eingriffe sind von den
App-Deployments über GitHub getrennt.

## Voraussetzungen

- Ansible `>= 2.16`
- Collections aus [requirements.yml](requirements.yml)

Installation der Collections:

```bash
cd infra/ansible
ansible-galaxy collection install -r requirements.yml
```

## Logaufbewahrung für beide Websites

Das Journal `live-web` ist für die Web- und Job-Container beider Anwendungen
sowie den gemeinsamen Kamal-Proxy vorgesehen. Docker sendet die Ausgabe über
den lokalen Socket `/run/website-log-filter.sock` an einen Filter. Er baut
neue Einträge ausschließlich aus zugelassenen technischen Feldern auf,
etwa Routenmuster, HTTP-Status, Laufzeit und Fehlerklasse. Die Ausgabe ohne
bekanntes Format wird verworfen oder als allgemeines Fehlersignal erfasst.
Hinweise von Docker zu fehlgeschlagenen Logzustellungen werden bereits vor
dem Systemjournal abgefangen, da sie den ursprünglichen Logtext enthalten
können. Für den Abruf als `admin` gilt `sudo journalctl --namespace=live-web`.

Vor dem ersten Staging-Deploy mit dem Syslog-Treiber den Host-Eingriff
gemäß [Betriebsrunbook](../../docs/operations/domainumzug-und-staging.md)
koordinieren und den Filter unter der gemeinsamen Host-Sperre einrichten.
Das Journal liegt auf der Systemplatte und enthält ausschließlich die
gefilterten Einträge. Der Filtersocket startet beim Booten vor Docker.
Die Bereinigung rotiert auch aktive Dateien und löscht ältere Archive
stündlich ab sechs Tagen. Nach dem Systemstart läuft sie erneut.

```bash
ansible-playbook --syntax-check playbooks/website_log_retention.yml
ansible-playbook -u admin playbooks/website_log_retention.yml
```

Die Ansible-Rolle legt die Docker-Systemd-Konfiguration ab. Im selben
Wartungsfenster und unter der gemeinsamen Sperre Docker kontrolliert neu starten,
damit die Filterregeln für Docker-eigene Logmeldungen wirksam werden. Der Neustart
betrifft beide Produktions- und Staging-Umgebungen. In dieser Zeit konkurrierende
Deployments aussetzen und anschließend Zustand und Erreichbarkeit aller Ziele
prüfen.

Vor der Freigabe `website-log-retention.timer` und
`website-log-filter.socket` auf dem Host prüfen. Beim Staging-Test werden
synthetische IP-Adressen, E-Mail-Adressen und URL-Parameter über beide Apps
und den Proxy geschickt. Im Journal sind nur die technischen Angaben
zulässig. Sie bleiben nach einem Neustart abrufbar. Die Rollen müssen
den Treiber `syslog`, das Format `rfc5424micro`, den Filtersocket und
`cache-disabled=true` verwenden.

Beide Repositories konfigurieren denselben Proxy. Nach der Staging-Prüfung
und im freigegebenen Wartungsfenster muss er einmal unter der gemeinsamen
Host-Sperre mit der neuen Konfiguration neu erstellt werden. Die App-Releases
laufen über die jeweiligen GitHub-Freigaben. Danach die Rolle und den
Logging-Treiber des Proxys sowie beider Apps prüfen. Für Rückfälle nur einen
geprüften Stand mit diesem Logpfad und der anonymisierten externen Ausgabe
verwenden.

Nach dem Wechsel die Logkopien aus Übergangscontainern und den davon
betroffenen Sicherungen erfassen und bereinigen. Für die Freigabe nach dem
Wiederherstellen älterer Datenbankdumps müssen deren personenbezogene
Protokoll- und Fehlerdetails zuerst bereinigt sein.

## Inventory

Das Inventory kann aus Terraform-Outputs erzeugt werden:

```bash
script/render_hetzner_inventory.sh
```

Oder manuell gepflegt werden unter:

- [hosts.yml](inventories/production/hosts.yml)

## Reihenfolge

Zuerst den Basis-Host härten:

```bash
cd infra/ansible
ansible-playbook -i inventories/production/hosts.yml -u root playbooks/bootstrap.yml
```

Danach aus der Repository-Wurzel Docker, PostgreSQL und Backups einrichten:

```bash
script/ansible_app_host_production
```

Das Wrapper-Skript liest `DB_PASSWORD` direkt aus `.env` und ruft `app_host.yml`
mit dem gehärteten `admin`-Benutzer und dem Standard-Schlüssel
`~/.ssh/stgt-live-hetzner-admin` auf.

## PostgreSQL 19 auf Ubuntu 24.04

Auf einem neuen Host installiert die Rolle `postgres` Server und Client aus
dem [signierten PGDG-Archiv](https://www.postgresql.org/download/linux/ubuntu/).
APT lässt daraus nur die benötigten Pakete zu. Der Schlüssel ist an diese
Quelle gebunden. Bei einem Schlüsselwechsel zuerst den veröffentlichten
Fingerabdruck prüfen und dann die SHA-256-Prüfsumme in der Rolle aktualisieren.
Die Ubuntu-Metapakete `postgresql` und `postgresql-contrib` würden Version 16
auswählen. Die Erweiterungen liefert bereits `postgresql-19`.

Bei einem bestehenden Cluster auf einer älteren Hauptversion bricht die Rolle
vor der Paketinstallation ab. Nur `19/main` darf aktiv sein und automatisch
starten. Weitere Cluster müssen gestoppt sein und einen anderen Port haben.
Die erlaubten Zustände prüft aus dem Repository-Stamm
`ansible-playbook -i localhost, test/ops/postgres_clusters.yml`.

Ein Versionswechsel ist eine separate Wartung
für beide Projekte und beide Umgebungen. Die folgenden Schritte ergänzen das
[Betriebsrunbook](../../docs/operations/domainumzug-und-staging.md).

1. Mit `pg_lsclusters` und `df -h` Bestand und freien Platz prüfen. Konfiguration
   und vollständiges Cluster-Backup sichern. Das Backup mit `pg_verifybackup`
   prüfen und die Migration auf einer isolierten Kopie ohne TCP erproben.
2. Unter der gemeinsamen Deploy-Sperre die Paketquelle wie in der Rolle einrichten.
   Vor der Installation den automatischen leeren Cluster über
   `create_main_cluster = false` in einer temporären Datei unter
   `/etc/postgresql-common/createcluster.d/` unterbinden. Nach der Installation
   diese Datei entfernen. Mit `pg_lsclusters` die Ausgangslage bestätigen.
3. Laufende Jobs abschließen lassen, Web- und Job-Container anhalten und die
   verbleibenden DB-Verbindungen prüfen. Den ruhenden Stand sichern. Mit
   `pg_upgradecluster -v 19 --method=upgrade 16 main` im Kopiermodus wechseln.
   Keine Hardlinks verwenden. Den alten Cluster gestoppt und auf manuellem
   Start belassen. Port 5432, HBA-Regeln, Rollen, Tabellen, Erweiterungen und
   Russ-Leserechte vor dem ersten Schreibzugriff vergleichen.
4. Bei einem Fehler vor der Freigabe den neuen Cluster stoppen, in dessen
   `start.conf` auf `manual` setzen und auf einen freien Alternativport legen.
   Erst danach für den alten Cluster Port 5432 und `auto` wiederherstellen,
   `systemctl daemon-reload` ausführen und ihn starten. Mit `pg_lsclusters`
   die eindeutige Portzuordnung und den einzigen aktiven Cluster prüfen.
   Nach ersten Schreibzugriffen auf 19 weitere Zugriffe sperren und den
   aktuellen Stand sichern und reparieren.
   Ein einfacher Rückwechsel würde neue Daten verlieren.
5. Die beiden Offsite-Dienste, Dump-Skripte, isolierten Restore-Tests und
   `needrestart` auf den aktiven Cluster ausrichten. Container wieder starten,
   viermal `/up`, Jobs, Staging-Trennung, Backups und Restore prüfen. Erst dann
   die eigene Sperre freigeben. Statistiken nach den Hinweisen von `pg_upgrade`
   aktualisieren. Den Altbestand bis zur gesonderten Freigabe aufbewahren.

Mit `apt-cache policy postgresql-19` regelmäßig verfügbare Updates prüfen.
Bei Paketupdates mögliche Neustarts im gemeinsamen Wartungsfenster einplanen.

## PostgreSQL-Neustarts nach Paketupdates

Ubuntu führt nach automatischen Bibliotheksupdates über `needrestart` auch
Dienstneustarts aus. Die Base-Rolle stellt deshalb ausschließlich den Neustart
von `postgresql@19-main.service` zurück. Sicherheitsupdates und die übrigen
Neustartregeln bleiben aktiv; ausstehende PostgreSQL-Neustarts werden weiterhin
gemeldet. Die gezielte Konfiguration lässt sich aus der Repository-Wurzel prüfen:

```bash
ANSIBLE_CONFIG=infra/ansible/ansible.cfg ansible-playbook \
  -i infra/ansible/inventories/production/hosts.yml \
  -u admin --private-key ~/.ssh/stgt-live-hetzner-admin \
  infra/ansible/playbooks/bootstrap.yml --tags needrestart --check --diff
```

Zum Anwenden nach der Prüfung `--check --diff` weglassen. Diese beiden Aufgaben
starten keinen Dienst neu. Nach Bibliotheksupdates den ausstehenden DB-Neustart
zeitnah in einem abgestimmten Wartungsfenster nachholen, damit auch der laufende
Prozess die aktualisierten Bibliotheken verwendet. Alle Produktions- und
Staging-Apps teilen diese PostgreSQL-Instanz: konkurrierende Deployments und
Refreshs aussetzen, die gemeinsame Deploy-Sperre halten und anschließend die
Readiness beider Produktionen sowie laufende Jobprozesse prüfen. Ablauf und
Sperren stehen im [Betriebsrunbook](../../docs/operations/domainumzug-und-staging.md).
Die Ausnahme betrifft `needrestart`; PostgreSQL-Paketupdates oder manuelle
Neustarts können den Dienst weiterhin unterbrechen.

## Wichtige Variablen

Nicht-sensitive Defaults liegen in:

- [all.yml](inventories/production/group_vars/all.yml)

Diese Werte solltest du vor dem ersten Lauf prüfen:

- `deploy_user_authorized_keys`
- `postgres_app_password`
- `postgres_russ_live_readonly_password`, wenn `russ-live.de` auf die Stuttgart-Primärdatenbank lesen soll
- `postgres_russ_live_operational_password`, wenn `russ-live.de` eigene Queue-/Cache-/Cable-Datenbanken auf diesem Host nutzt
- `backup_storage_enabled`
- `backup_storage_source`

Die Russ-Live-Werte sind additiv. Ohne beide Passwörter bleibt das bestehende Stuttgart-Setup unverändert; wenn einer der beiden Werte gesetzt ist, müssen beide gesetzt sein.

## Hinweise zum Media-Proxy

Der produktive Media-Proxy läuft bewusst nicht als zusätzlicher Host-Webserver. `kamal-proxy` bleibt TLS- und Routing-Schicht auf dem Host, während `nginx` im App-Container öffentliche `/media/...`-Requests direkt aus dem Docker-Volume `stuttgart_live_de_storage` beantwortet.

Für Backups bleibt deshalb derselbe Storage-Pfad relevant:

- `/var/lib/docker/volumes/stuttgart_live_de_storage/_data`

## Staging getrennt einrichten

Das eigenständige Playbook `playbooks/staging.yml` legt ausschließlich acht
Staging-Datenbanken, drei eingeschränkte Rollen, das Staging-Medienvolume und
die gemeinsame Deploy-Sperre an. Es installiert keine Pakete, ändert keine
Produktionsrollen/-datenbanken und startet PostgreSQL oder den Proxy nicht neu.
Neue HBA-Regeln betreffen ausschließlich die drei Staging-Rollen; ein Reload
aktiviert sie nach erfolgreicher Syntaxprüfung.

Lege eine lokale, nicht versionierte YAML-Datei mit Dateirechten `0600` an.
Sie enthält ausschließlich drei unterschiedliche, mindestens 32 Zeichen lange
Staging-Passwörter: `staging_stuttgart_db_password`, `staging_russ_reader_password`
und `staging_russ_operational_password`. Produktionspasswörter und `.env` werden
für diesen Aufruf nicht übernommen. Die Werte stehen nicht in Prozessargumenten.

```bash
ANSIBLE_CONFIG=infra/ansible/ansible.cfg ansible-playbook \
  -i infra/ansible/inventories/production/hosts.yml \
  infra/ansible/playbooks/staging.yml --syntax-check
script/ansible_app_host_staging --vars-file /geschuetzter/pfad/staging.yml --check
script/ansible_app_host_staging --vars-file /geschuetzter/pfad/staging.yml
```

Check-Modus zeigt Ressourcen und HBA-Änderungen. Grants werden erst beim echten
Lauf nach Anlage der Datenbanken ausgeführt; ihre tatsächliche Wirkung muss nach
der bereinigten Datenübernahme im jeweiligen Staging-Container mit
`bin/rails runner script/ops/check_staging_acl.rb` bestätigt werden. Erst danach
dürfen Web-/Jobprozesse starten. Auch ein späteres Restore muss die Reader-Grants
wiederherstellen und diese Prüfung wiederholen.

Die Sperre liegt unter `/var/lock/live-deploy/global.lock`, ist für beide Projekte
und Umgebungen gemeinsam und wird durch eine offene SSH-/flock-Sitzung gehalten.
Ein tmpfiles-Eintrag stellt das Verzeichnis nach Neustarts wieder her. Automatische
Deployments dürfen den gemeinsamen Kamal-Proxy nicht eigenmächtig neu starten.

Bei unterbrochenen oder fehlgeschlagenen Host-Mutationen bleibt zusätzlich
`/var/lock/live-deploy/active-operation` bestehen. Diese Markierung niemals
pauschal löschen. Diagnose und gezielte Wiederaufnahme stehen im
[Betriebsrunbook](../../docs/operations/domainumzug-und-staging.md#unterbrochene-host-operation-klären).
