# Größenprüfung für Uploads in Stuttgart Live

**Ziel** ist eine verständliche Rückmeldung vor der Übertragung und vor dem Anlegen eines zu großen Direktuploads. [Entwurf und Videoabwägung](../specs/2026-12-18-uploadpruefung-design.md).

1. Den echten Active-Storage-Endpunkt in einem Rails-Integrationstest mit 25 MiB und einem Byte darüber ansprechen. Die zunächst ungewollte Neuanlage belegen. Die Prüfung vor die Erstellung setzen und JSON-Antwort, Grenzfall und Zahl der Einträge kontrollieren.
2. Die Browserprüfung mit Node für einzelne und gemischte Auswahlen, Trix und Videos absichern. Im Backend die Auswahl vor den vorhandenen Stimulus-Aktionen prüfen. Die Grenze aus Rails übernehmen und mit nginx abgleichen.
3. Video-Hinweise und README an den tatsächlichen Ablauf anpassen. Mit synthetischen Dateien die Meldung, den Netzverkehr und das Beibehalten einer gültigen Auswahl prüfen. RuboCop, JavaScript-Tests und die Projekt-CI lokal ausführen.

Die lokale Testdatenbank ist von den übrigen Umgebungen getrennt. Bestehende Uploads bleiben erhalten.
