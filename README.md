# Latein-Lösungen auf GitHub Pages

## Einmalige Einrichtung

1. Erstelle ein Supabase-Projekt und kopiere die Project URL sowie den öffentlichen `publishable`- oder `anon`-Key.
2. Trage beide Werte in `index.html` bei `SUPABASE_URL` und `SUPABASE_ANON_KEY` ein. Der öffentliche Key darf im Seitenquelltext stehen; verwende dort **niemals** den `service_role`-Key.
3. Öffne im Supabase SQL Editor `supabase-setup.sql` und führe es aus.
4. Lege unter **Authentication → Users** ein Admin-Konto mit deiner E-Mail und deinem Passwort an. Kopiere dessen User UID und führe im SQL Editor aus:

   ```sql
   insert into public.resource_admins (user_id)
   values ('HIER-DIE-USER-UID-EINTRAGEN')
   on conflict do nothing;
   ```

5. Erstelle ein GitHub-Repository, lade die Dateien aus diesem Ordner in den Branch `main` und aktiviere unter **Settings → Pages** die Quelle **GitHub Actions**. Der Workflow `.github/workflows/pages.yml` veröffentlicht die Seite bei jedem Push auf `main`.

Die Datei-Einstellungen liegen danach zentral in Supabase und gelten für alle Besucher. Das Admin Panel meldet sich mit dem zuvor angelegten Supabase-Konto an. Änderungen werden sofort gespeichert; nach dem Schließen des Browsers bleiben sie erhalten.

Die PDF-Adressen selbst sind weiterhin öffentliche Google-Drive-Links. Das Ausblenden auf der Webseite entzieht keinen direkten Zugriff auf die PDFs.
