# Größenprüfung für redaktionelle Uploads

Ein Direktupload legt zuerst einen Active-Storage-Eintrag an und überträgt danach die Datei. Lehnt nginx den zweiten Schritt wegen der Größe ab, bleibt der Eintrag ohne Datei zurück. Die Redaktion soll die Grenze bei der Auswahl erfahren und ihre bisherigen Medien behalten.

Die Prüfung im Backend läuft vor den bestehenden Upload-Controllern und beim Einfügen in Trix. Bei mehreren Bildern dürfen die passenden Dateien weiter hochgeladen werden. Die Fehlermeldung nennt Datei, Grenze und Abhilfe. Rails prüft die gemeldete Größe vor dem Anlegen des Eintrags zusätzlich. Die bisherige nginx-Grenze bleibt auch für den tatsächlichen Datenstrom wirksam.

Eine reine Browserprüfung ließe ältere Clients unberücksichtigt. Eine Prüfung allein in Rails käme erst nach der lokalen Dateiverarbeitung. Der gemeinsame Grenzwert für beide Prüfungen beträgt einschließlich 25 MiB. Er entspricht der maximalen Anfragegröße von nginx für einen einzelnen Direktupload.

Videos werden erst nach dem Upload komprimiert. Der gemeinsame Disk-Endpunkt unterscheidet beim Größenlimit keine Medientypen. Eine pauschale Erhöhung würde auch andere Anfragen betreffen. Größere Videoquellen brauchen eine gesonderte Entscheidung zu Uploadweg, Laufzeiten, temporärem Platz und Verarbeitung. Die Vorbereitung umfasst keine Änderung am Proxy, keine Bereinigung und keine nachträgliche Validierung bestehender Medien.
