# PostgreSQL 19 für Stuttgart Live und Russ Live

## Ziel und Umfang

Beide Anwendungen sollen auf dem Mac, in GitHub Actions, in den isolierten
Kompatibilitätsprüfungen und auf dem gemeinsamen Hetzner-Host dieselbe
PostgreSQL-Hauptversion verwenden. Die Web- und Job-Images bleiben beim
Datenbankwechsel unverändert. Kein Austausch von Daten zwischen Umgebungen,
keine Änderung der Zugriffstrennung, kein Löschen alter Datenbestände.

## Ansätze und Entscheidung

Ein eigener lokaler Port für die beiden Apps würde andere Projekte isolieren,
aber parallele Konfigurationen verlangen. Gewählt ist der vollständige Wechsel
aller lokalen Datenbanken auf dem bisherigen Port mit erhaltener Version 18.
Für die 16 Anwendungsdatenbanken des Hosts ist das gemeinsame Wartungsfenster
nach erfolgreichen Tests und Backup freigegeben. Ein getrennter Termin würde
den Versionsunterschied verlängern. Wir verwenden pg_upgrade im Kopiermodus.
Das braucht mehr Platz als Hardlinks, lässt aber die alten Daten unabhängig.

## Betrieb und Abnahme

Zuerst lokale Sicherung und Kompatibilitätsprüfung, anschließend den Dienst
wechseln und alle Datenbanken, Rollen, Erweiterungen und beide Rails-Verbindungen
prüfen. Die CI beider Repositories und die Probe-Images verwenden PostgreSQL 19.
Ansible installiert auf Ubuntu 24.04 die Hauptversion explizit aus dem signierten
PostgreSQL-Repository. Ein bestehender Cluster wird nur im Wartungsfenster migriert.

Vor der Unterbrechung auf dem Host Sicherung und Wiederherstellung isoliert
testen. Beide Projekte, die Produktions- und Staging-Rollen sowie die Leserechte
von Russ berücksichtigen. Gemeinsame Deploy-Sperre halten, aktive Jobs prüfen,
Web- und Jobzugriffe anhalten, den letzten Stand sichern und migrieren.
Vor dem ersten Schreibzugriff Daten, Sichtbarkeit, Rechte und Port prüfen.
Bei Fehlern davor den erhaltenen 16er-Cluster starten. Nach ersten Schreibzugriffen
keinen veralteten Stand aktivieren. Dann Schreibzugriffe sperren und den neuen
Stand sichern und reparieren. Vier Healthchecks, Jobs, Backups und der
Ausschluss eines parallelen Autostarts schließen die Abnahme ab.

Für die Probe ist ein Zeitbudget von fünf Minuten vorgesehen. Für den
eigentlichen Wechsel planen wir höchstens zehn Minuten Unterbrechung ein.
Wenn nach fünf Minuten kein geprüfter neuer Cluster bereitsteht, beginnt
vor Freigabe für Schreibzugriffe die Rückkehr zum alten Cluster.
