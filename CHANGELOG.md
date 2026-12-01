# Changelog

Alle nennenswerten Änderungen. Versionen folgen [SemVer](https://semver.org/lang/de/); bis 1.0 sind Änderungen an
der API ohne Ankündigung möglich. Docker-Images tragen dieselben Tags wie die Releases.

## [Unreleased]

## [1.2.1] – 2026-12-01

### App
- Fotoansicht: lange Beschreibungen zeigen «Mehr» und lassen sich aufklappen; vorher wurden sie nach drei Zeilen ohne
  Hinweis abgeschnitten, wenn der Text an einem Zeilenumbruch endete

### Projekt
- Lizenz von MIT auf AGPL-3.0 umgestellt (`LICENSE`, `package.json`); Versionen bis 1.2.0 bleiben unter MIT

## [1.2.0] – 2026-10-12

Fotobuch als druckfertiges PDF (Assistent, Seiten prüfen mit Ausschnitt und Zoom, PDF auf Knopfdruck), Beschreibung
direkt beim Hochladen, «Passwort vergessen» per E-Mail.

### Server
- Fotobuch als Entwurf: Status `DRAFT` → `RENDERING` → `READY` (oder `FAILED`); Anlegen und jede Änderung ergeben einen
  Entwurf ohne Rendern, das Druck-PDF entsteht erst über `POST /books/:id/render` («PDF erstellen»); ein Rendern,
  während dem das Buch geändert wurde, wird verworfen; `urls.coverPhoto` für Karten im Entwurf; Migration
  `m17_book_draft_upload_caption` (bestehende Bücher behalten ihren Stand)
- Upload mit Beschreibung: `caption` in `POST /families/:id/uploads`, wird beim Abschluss aufs Foto gesetzt
- Fotobuch-Vorschau meldet im Header `x-book-slots` das Seitenverhältnis jedes Fotoplatzes (für den Ausschnitt-Rahmen)
- Fotobuch als druckfertiges PDF (ADR-0004): `POST /families/:id/books` mit Format (21 × 21, A4 quer, 30 × 30),
  Textmodus (keine, Beschreibungen, Beschreibungen + Kommentare) und Monaten; automatischer Layoutvorschlag (Umschlag,
  Kapitel pro Monat, Vorlagen eins/zwei/vier/Bild mit Text), Rendern im Worker (`render-book`), Seitenvorschauen,
  Push an den Ersteller; neues Mitglieder- und Einladungs-Flag `canCreateBooks`; Migration `m15_photo_books`
- Fotobuch-Anordnung wählbar (`layout`: ein Foto pro Seite, gemischt, Collage) und neue Vorlage `auto`: 1–6 Fotos in
  Reihen oder Spalten nach Seitenverhältnis, ohne Beschnitt; Tage bleiben zusammen, ein Highlight pro Monat (nicht
  das Umschlagfoto); Assistenten-Routen für Monate mit Fotos, Fotos zum Abwählen und Seitenschätzung;
  `excludeMediaIds` beim Anlegen; Migration `m16_book_layout`
- Fotobuch-Texte über Pango statt SVG: Emojis erscheinen farbig (Schrift `fonts-noto-color-emoji` im Image), Zeilen
  werden nach echter Textbreite umbrochen
- Fotobuch «Bild mit Text» neu gestaltet: Text direkt unter dem Foto in Fotobreite (Querformat) oder daneben an der
  Unterkante (Hochformat), Kommentare als Zitate mit Akzentlinie; Fotos mit kurzem Text bleiben in Collagen, der Text
  steht unter jedem Foto und die Reihen machen ihm Platz (Seiten mit Text höchstens 3 bzw. 4 Fotos)
- Fotobuch-Ausschnitt: `crop` {x, y, zoom} pro Foto und für das Umschlagfoto; ohne Angabe schneidet der Server auf
  den bildwichtigsten Bereich (sharp «attention») statt auf die Mitte; Hochformat auf dem Umschlag gerahmt statt
  beschnitten; `POST /books/:id/preview-page` rendert eine bearbeitete Seite als WebP, ohne zu speichern
- Passwort vergessen per E-Mail: `POST /auth/password-reset` und `…/confirm`, Token 30 Minuten, einmalig, alle
  Sitzungen enden; SMTP über `SMTP_*`/`MAIL_FROM`/`PUBLIC_URL`, `GET /meta` meldet `features.passwordReset`;
  Migration `m14_password_reset`

### App
- Fotobuch-Editor: Ausschnitt-Rahmen zeigt genau den gedruckten Bereich (Seitenverhältnis des Platzes, gleiche Rechnung
  wie der Server); «Austauschen» tauscht zwei Fotos des Buchs samt Beschreibung und Ausschnitt; auf schmalen Handys
  Ausschnitt als Symbol
- Upload-Assistent: nach der Auswahl eine Übersicht mit Vorschaubild und Beschreibung pro Datei, «Gleiche
  Beschreibung für alle»; Web liest die Dateien sofort (Safari)
- Upload-Assistent (Build 38): «Hochladen» rückt über die Tastatur und steht auch oben; die Eingabetaste heisst «Fertig»
  und schliesst die Tastatur (in Build 37 blieb man mit offener Tastatur hängen)
- Fotobuch: nach «Erstellen» direkt «Seiten prüfen»; «PDF erstellen» im Editor und im Buch; Hinweis «Entwurf» bzw.
  «seit dem letzten PDF geändert»; das Buch fragt nach, solange das PDF entsteht
- Fotobuch: Karte «Fotobuch erstellen» in den Sammlungen und in den Einstellungen; Assistent in drei Schritten:
  Zeitraum (nur Jahre und Monate mit Fotos), Fotos abwählen (auch «nur kommentierte»), Gestaltung mit Anordnung,
  Format, Texten, Titel und Seitenschätzung; Kontroll-Assistent «Seiten prüfen»: jede Seite mit Vorschau,
  Ausschnitt per Tipp auf den wichtigen Bildteil und Zoom, Fotos entfernen oder auf die Nachbarseite schieben,
  Text pro Seite ausblenden, Umschlagfoto und Titel wählen; Buchbildschirm mit Seitenvorschau,
  PDF teilen oder laden, umbenennen, nochmals rendern, löschen; neues Recht «Darf Fotobücher erstellen» im
  Rechte-Editor, in Einladungen und auf der Einladungsseite; Push «Fotobuch fertig» öffnet das Buch
- «Passwort vergessen?» im Login (E-Mail eingeben, Link kommt per Mail); Screen `/reset?token=…` zum Setzen des neuen
  Passworts, deutsch und englisch

## [1.1.0] – 2026-10-08

Die App spricht Deutsch und Englisch und folgt der Systemsprache des Geräts; Deutsch bleibt Standard.

### Server
- Fehlertexte nach `Accept-Language` (Katalog `src/lib/messages.en.ts`), Push-Texte nach Sprache des Geräts
  (`POST /devices` mit `locale`, Migration `m13_device_locale`), Rückblick-Titel und «An diesem Tag» je Sprache

### App
- Rund 400 Oberflächentexte in `lib/l10n/app_de.arb` und `app_en.arb`; Datums- und Zahlenformate nach Sprache
- Store-Einträge in App Store und Google Play auf Deutsch und Englisch, englische Screenshots

## [1.0.1] – 2026-10-07

Erstes Update nach der App-Store-Freigabe von 1.0.0.

### App
- App meldet Deutsch als Sprache (App Store zeigte «EN»); Build 35

### Server
- Push trägt als Badge die Anzahl ungelesener Einträge des Empfängers (vorher immer 1)
- `GET /meta` (öffentlich): Version und Betreiber aus `OPERATOR_NAME`/`OPERATOR_EMAIL`; die Datenschutzseite holt sich
  die verantwortliche Stelle von dort statt sie fest einzubauen

### Repo
- Vorbereitung für die Veröffentlichung: MIT-Lizenz, englische README mit Screenshots, keine persönlichen Daten
  mehr im Repo (Domain kommt aus `API_BASE_URL` in `firebase.env` in Entitlements und Manifest, Kontaktdaten des
  Store-Eintrags in `ios/asc.env`); `set_domain.sh` entfällt

### App
- Zahl auf dem App-Symbol (iOS) folgt dem Ungelesen-Zähler und verschwindet nach dem Öffnen des Verlaufs; Build 31
- Store-Builds belegen den Server im Login nicht mehr vor (`API_BASE_URL` nur noch optional für Familien-Builds);
  Universal/App Links kommen aus `APP_LINK_DOMAIN`; Build 32
- Pinch-Zoom im Foto-Viewer funktioniert wieder: «Wischen nach unten schliesst» gibt bei zwei Fingern den Zoom frei
  (iOS gemeldet, Android gleicher Code); Build 33
- Login-Screen belegt die Server-Adresse aus dem Build vor (`API_BASE_URL` in `firebase.env`); Einladungs-Screen erklärt
  falsche Codes und verlinkt zur Anmeldung (Rückmeldung von App Review); Build 30

## [1.0.0] – 2026-09-15

Erste Version für App Store und Google Play (offener Test). Seit der ersten Beta:

### Server
- Rückblick-Videos (Monat, Jahr, Sekunden-Film) per ffmpeg im Worker, automatisch am Monatsersten / 2. Januar
  und per Knopf; «An diesem Tag»; Musik von Kevin MacLeod (CC BY 4.0) mit Nachweis im Abspann
- Export als ZIP (gesamt oder pro Monat) mit Originalen, `index.json` und Kommentaren; signierter Link
- Profilbilder (`PUT /me/avatar`, 512×512 WebP), `avatarUrl` in allen Benutzer-DTOs
- Kommentare bearbeiten; Familien- und globale Admins moderieren alle Kommentare (ADR-0003);
  Kommentar-Push an alle Mitglieder
- Timeline-Filter `type` und `commented`
- `GET /families/:id/storage`: belegter Speicher pro Familie (Fotos/Videos), freier Platz unter `MEDIA_ROOT` für Admins
- `GET /admin/families` liefert Fotos, Videos und Bytes pro Album; Fehlermeldungen sprechen von «Album»
- Caddy liefert `/.well-known/apple-app-site-association` als JSON (Universal Links)
- Robustes Löschen auf FUSE-Dateisystemen (Unraid), fehlgeschlagene Medien werden beim Start neu eingereiht,
  Bildformat wird an den Bytes erkannt; Image auf Debian Trixie (libheif 1.19, ffmpeg 7.1) für iOS-17/18-HEIC
- Unbrauchbarer Firebase-Schlüssel legt die API nicht mehr lahm; `SECRETS_PATH` für Stack-Manager

### App
- Redesign «Kinderbuch»: neues Logo und App-Icon, Vanille/Koralle/Lagune/Sonne, Baloo 2 und Nunito gebündelt
- Push auf iOS (APNs-Registrierung, Token-Typ aus dem Profil) und Android
- Sammlungen-Leiste: «An diesem Tag», Rückblicke, «Rückblick erstellen»; Rückblick-Player mit Teilen
- Export in den Einstellungen (auf dem Handy in der App geladen, dann Teilen-Blatt)
- Profilbild wählen; Avatare bei Kommentaren, Aktivität, Mitgliedern; «Zuletzt im Album»
- Kommentare bearbeiten/löschen, Sprechblasen, Text-Emoji (♥️ ✈️ ⚠️ …) farbig, Sheet weicht der Tastatur aus
- Start hängt nicht mehr bei unerreichbarem Server; Server wechseln in den Einstellungen
- Einladungs-Screen erklärt das neue Konto; Version in den Einstellungen; Filter-Chips; Einstellungen im
  neuen Design; Android-Build mit Release-Signierung
- Einstellungen → «Speicherplatz»: Verbrauch des Albums nach Fotos/Videos, für Admins zusätzlich freier Platz auf dem Server
- Play-Store-Eintrag mit Screenshots; Android-Name «Familienalbum»; Build 21 auf beiden Plattformen
- Begriff «Album» statt «Familie» in allen Texten; Album umbenennen (Album-Admin) in Mitglieder und Verwaltung → Alben
- Verwaltung → Alben zeigt Fotos, Videos und belegten Speicher pro Album
- Einladung als Link teilen (`https://<server>/invite?code=…&server=…`): öffnet die Web-App mit vorbelegtem Server
  und Code, prüft die Einladung sofort und bietet «In der App öffnen» (Schema `familienalbum://`); Universal/App Links
  per `tool/set_domain.sh <domain>` und `web/.well-known/`; «Einladen» in der Hauptmaske nutzt denselben Teilen-Dialog; Build 23
- Automatischer Upload nur mit Recht «Hochladen»: Schalter sonst gesperrt, Album-Auswahl zeigt nur erlaubte Alben,
  bei Entzug des Rechts schaltet sich der Auto-Upload ab (auch im Hintergrund-Lauf, der das Recht vor jedem Upload prüft); Build 24
- `tool/testflight_upload.mjs`: IPA per App-Store-Connect-API hochladen, auf Verarbeitung warten, Testhinweise setzen,
  Build an die TestFlight-Gruppe hängen (kein Xcode-Organizer mehr nötig); Build 25 als erster Durchlauf
- Universal Links / App Links für die eigene Domain: Einladungslink öffnet die installierte App direkt; Build 26
- App Store Connect per Skript gepflegt (`tool/asc_listing.mjs`): Untertitel, Kategorie Foto & Video, Datenschutz-URL,
  Beschreibung, Keywords, TestFlight-Beschreibung, zehn Screenshots (6,7" und 6,5"); App nur noch für iPhone (kein iPad)
- App Store: Copyright, Inhaltsrechte, Preis kostenlos (Basisregion CH), Build 28 ohne iPad an Version 1.0
- Version 1.0.0 (Build 29) auf allen Plattformen; App-Store-Version heisst ebenfalls 1.0.0
- Konto löschen (globaler Admin): `DELETE /admin/users/:id` anonymisiert das Konto, Fotos und Kommentare bleiben als
  «Gelöschtes Konto»; in der App unter Benutzer mit Sicherheitsabfrage; Migration `m12_user_deleted`; Build 27

## [0.1.0-beta.1] – 2026-09-05

Erste Beta für den Familientest: Server im Dauerbetrieb, Web-App und iOS-App im Einsatz.

### Server
- Auth mit E-Mail/Argon2id, Access- und Refresh-Token mit Rotation und Wiederverwendungs-Erkennung
- Familien, Mitglieder-Rechte, Einladungslinks; globale Admins verwalten Benutzer und Familien
- Chunk-Upload (wiederaufnehmbar, Duplikat-Erkennung per SHA-256), HEIC/HEIF-Umwandlung, iPhone-Videos mit
  nicht dekodierbaren Tonspuren, Rotation aus den Stream-Metadaten
- Worker mit BullMQ/Redis: Thumbnails 400/1600 als WebP, Video-Preview H.264 bis 1080p, Poster-Frame
- Timeline nach Monat, signierte Medien-URLs, Kommentare, Push-Digest über Firebase Cloud Messaging (optional)
- Aufnahme-Metadaten (EXIF bzw. QuickTime-Tags) als Auszug gespeichert; Aufnahmedatum einzeln oder gesammelt
  setzen/verschieben
- Aktivitäts-Verlauf (Upload-Serien, Kommentare), Ungelesen-Zähler pro Mitglied
- RFC-7807-Fehler, OpenAPI aus den Zod-Schemas, 180 Integrationstests (Vitest + Testcontainers)

### App (Flutter: iOS, Android, Web)
- Immersive Timeline mit Mosaik, Vollbild mit Wischen/Zoom/Tastatur, Videos mit Spulen, Mehrfachauswahl
- Upload mit Warteschlange, Wiederholung und Fortsetzung; Auto-Upload im Hintergrund (iOS, Android)
- Info-Sheet mit Kamera, Belichtung, Ort (Karte) und Datei; Dialog „Datum und Uhrzeit ändern“ (setzen/verschieben)
- Original in die Fotos-Mediathek sichern oder teilen (nativ), Teilen-Blatt bzw. Download im Browser
- Aktivität: Glocke mit Zähler, Verlauf nach Tagen, Sprung zum Foto oder Kommentar
- Verwaltung in der App: Mitglieder-Rechte, Einladungen, Benutzer, Familien
- Hell/Dunkel, Branding (Icon, Splash), Server-URL im Login wählbar

### Betrieb
- Docker-Compose-Stack: PostgreSQL 16, Redis 7, API, Worker, Caddy mit Web-Build, Cloudflare Tunnel (Profil)
- Images aus GitHub Actions in der GitHub Container Registry (`familienalbum-api`, `familienalbum-web`)
- Alle Werte per Variablen-Ersetzung (kompatibel mit Dockhand/Portainer), Standard-Port 8090
- Entrypoint übergibt den Medien-Mount dem Laufzeit-Benutzer; Migrationen und Nach-Einreihen beim Start
- Backup-Skript (`pg_dump` + `rsync`)

### Bekannte Einschränkungen
- Push braucht ein eigenes Firebase-Projekt (APNs-Schlüssel, Dienstkonto); ohne dieses pollen die Clients
- Original im Browser lädt die Datei komplett in den Speicher; sehr grosse Videos können auf dem iPhone abbrechen
- Android-Build und Windows-Build sind noch nicht erstellt; TestFlight-Verteilung offen
- Kein Import aus FamilyAlbum, kein Export-Zip, kein Monats-Rückblick
