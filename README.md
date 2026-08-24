# Online Onderwijsmateriaal — Contentontwikkeling Planner

De planner online zetten met een gedeelde database (Supabase) en Google-login
(alleen `@maascollege.nl`), gehost op Vercel.

> **Gouden regel:** sleutels en wachtwoorden vul je altijd zélf in. Claude vult
> ze nooit in. De waarden in `config.js` (Supabase-URL + anon-key) zijn veilig om
> te delen — ze worden beschermd door de beveiligingsregels in de database.

## Wat zit er in deze map?

| Bestand | Wat het is |
|---|---|
| `index.html` | De planner (de website zelf). |
| `config.js` | Hier vul je je Supabase-gegevens in. |
| `supabase-schema.sql` | Het databaseschema — plak je één keer in Supabase. |
| `vercel.json` | Instellingen voor Vercel. |
| `README.md` | Deze handleiding. |

Zolang `config.js` nog niet is ingevuld, werkt de planner gewoon lokaal in je
eigen browser (zonder login). Pas na onderstaande stappen wordt het gedeeld.

---

## Stap 1 — Supabase-project aanmaken (de database)

1. Ga naar <https://supabase.com> en log in met je **OOK Google-account**.
2. Klik op **New project**. Kies een naam (bijv. `ook-planner`) en bewaar het
   database-wachtwoord goed.
3. Wacht tot het project klaar is (ongeveer een minuut).

## Stap 2 — Database klaarzetten

1. Open in Supabase links **SQL Editor → New query**.
2. Open het bestand `supabase-schema.sql` uit deze map, kopieer de **hele inhoud**,
   plak die in de query en klik op **Run**.
3. Je krijgt "Success" — de tabellen en de beveiliging staan nu klaar.

> **Al eerder ingesteld?** Het bestand is veilig om **opnieuw** te plakken en te
> runnen — bestaande tabellen blijven gewoon staan. Dit is nodig als er een nieuwe
> tabel is toegevoegd (zoals `library_items` voor de Bibliotheek met flashcards en
> quizzen): plak dan gewoon de nieuwste versie van `supabase-schema.sql` opnieuw in
> de SQL Editor en klik op **Run**.

## Stap 3 — Sleutels in `config.js` zetten

1. Ga in Supabase naar **Project Settings → API**.
2. Open `config.js` uit deze map en vul in:
   - `SUPABASE_URL` ← de **Project URL**
   - `SUPABASE_ANON_KEY` ← de **anon public** key
3. `ALLOWED_DOMAIN` laat je op `@maascollege.nl` staan.

## Stap 4 — Google-login aanzetten

1. In Supabase: **Authentication → Providers → Google** → aanzetten.
2. Supabase toont een **Callback URL** (zoiets als
   `https://<project>.supabase.co/auth/v1/callback`). Kopieer die.
3. Maak in de **Google Cloud Console** (<https://console.cloud.google.com>) een
   **OAuth-client (type: Web application)** aan en plak die Callback URL bij
   *Authorized redirect URIs*. Je krijgt dan een **Client ID** en **Client Secret**.
4. Plak Client ID + Secret terug in Supabase (bij de Google-provider) en sla op.
5. In Supabase: **Authentication → URL Configuration** → zet **Site URL** voorlopig
   op `http://localhost:3000`. (In stap 7 vervang je dit door je Vercel-link.)

> Tip: in Google Cloud kun je de OAuth-toegang beperken tot het Maas
> College-account. De planner controleert daarnaast zelf óók of het e-mailadres op
> `@maascollege.nl` eindigt en weigert anders de toegang.

## Stap 5 — Lokaal testen

Open `index.html` in je browser (of vraag Claude: "Start de app zodat ik hem kan
bekijken."). Je ziet nu het inlogscherm. Log in met je Maas College-account en
controleer dat de planner verschijnt en dat wijzigingen blijven staan na een
refresh.

## Stap 6 — Online zetten via GitHub + Vercel

1. **GitHub:** ga naar <https://github.com>, log in met je Google-account en maak
   een **nieuw, leeg project (repository)** aan. Geef de link aan Claude — die zet
   de code er veilig in. (Je geheime `.env`-bestanden worden automatisch genegeerd.)
2. **Vercel:** ga naar <https://vercel.com>, log in met je Google-account, klik
   **Add New → Project** en kies de GitHub-repository die je net maakte.
3. Klik **Deploy**. Vercel geeft je een echte link, bijv.
   `https://ook-planner.vercel.app`.

## Stap 7 — De link bekend maken bij de login

1. Ga in Supabase terug naar **Authentication → URL Configuration**.
2. Zet **Site URL** op je Vercel-link en voeg die ook toe bij **Redirect URLs**.
3. Klaar! Iedereen met een `@maascollege.nl`-account kan nu via de Vercel-link
   inloggen en samen aan dezelfde planning werken.

---

## Hoe werkt het delen?

De hele planning wordt als één gedeeld document in de database bewaard. Elke
wijziging wordt automatisch opgeslagen (rechtsboven zie je "Opslaan…" →
"Opgeslagen in database"). Wijzigingen van collega's worden opgehaald zodra je
het tabblad weer opent, en automatisch elke 20 seconden.

## Bibliotheek: flashcards & quizzen

Elke week heeft twee vakjes: **Flashcards** en **Quiz**. Klik op "+ Toevoegen" om
een AI-gegenereerde, kant-en-klare HTML-pagina te koppelen: laat je AI-tool een
complete, interactieve HTML-pagina maken (flashcards, quiz, of straks iets anders)
en upload het bestand, of plak de HTML rechtstreeks in het tekstvak. Bij uploaden
wordt meteen opgeslagen; bij plakken/bewerken klik je op "Opslaan". Na opslaan
krijgt het vakje een eigen, **publieke link** (bijv. `.../flashcards?id=...` of
`.../quiz?id=...`) die precies die pagina toont, zonder inloggen — via "Kopieer
link". Alle ooit aangemaakte items zijn terug te vinden via de knop **Bibliotheek**
in de header, over alle opleidingen heen.

> **Let op:** dit werkt alleen met Supabase ingesteld (stap 1 t/m 3 hierboven).
> Zonder database kan de app geen publieke, deelbare link genereren, omdat er dan
> geen plek is waar de browser van een leerling de inhoud vandaan kan halen.

> **Scores/PDF-download:** omdat de pagina zelf volledig door AI gegenereerd wordt,
> bepaalt die pagina ook zelf of en hoe een score of PDF-download werkt. Vraag je
> AI-tool dus om zoiets in de gegenereerde HTML in te bouwen (bijv. met de
> `jsPDF`-library via een CDN-link) als je dat nodig hebt — de planner zelf voegt
> daar niets automatisch aan toe.
