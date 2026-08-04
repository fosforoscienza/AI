# Aggregatore Notizie AI/Tech — Piano (clone stile Perplexity "Scopri")

> Documento di pianificazione. Da usare come riferimento per l'implementazione
> (es. continuando il lavoro con Claude Code su Mac).

## Contesto
Vogliamo un aggregatore di notizie del mondo AI/tech, ispirato alla sezione "Scopri"
dell'app Perplexity: feed a card con tab di categoria, immagine hero, titolo, riassunto
con "Mostra altro", timestamp relativo e icone azione. A questo aggiungiamo tre requisiti
del cliente: **ogni notizia riporta una o più fonti**, **si può mettere una stella**
(preferito/valutazione) e **si può commentare**, con stelle e commenti **condivisi tra
più utenti** (social).

Decisioni confermate:
- **Piattaforme**: iOS + Web con **backend condiviso** (si parte da backend + web; iOS dopo).
- **Raccolta notizie**: automatica. Feed RSS/news → Claude **raggruppa le fonti** sullo
  stesso evento, **scrive un riassunto** e assegna **categorie/tag**.
- **Stelle/commenti**: condivisi multi-utente (richiede auth + backend).
- **Stack backend**: **Supabase** (Postgres + Auth + Storage + Edge Functions).
- **Auth**: email+password, Google, Sign in with Apple.
- **Fonti iniziali**: set curato di feed AI/tech affidabili.

Il repo contiene già un'app iOS (`StoriellaBuonanotte`) **da non toccare**. Il nuovo
progetto vive in `/home/user/AI/news/`. Il DB/API è progettato client-agnostic così
l'app iOS SwiftUI futura riusa tutto senza modifiche backend.

## Stack e scelte tecniche
- **Backend**: Supabase (Postgres + pgvector + pg_cron/pg_net + Auth + Edge Functions).
- **Web**: Next.js (App Router) + React + TypeScript + Tailwind, tema scuro. Deploy su Vercel.
- **AI**: Claude via Edge Function (chiave server-side). Modello **`claude-haiku-4-5`** per
  riassunto+categorizzazione ad alto volume (economico); fallback a `claude-sonnet-4-6`
  solo se la qualità in italiano non basta — il model id è isolato in un solo file.
  Output via **structured outputs** (JSON schema), niente parsing di stringhe.
- **Embeddings** (per il clustering): Anthropic non ha API embeddings → **Voyage
  `voyage-3-lite`** (1536-d, partner Anthropic) o OpenAI `text-embedding-3-small`.

## Modello dati Supabase (schema `public`)
- `profiles` — mirror di `auth.users` (username, display_name, avatar). Trigger `handle_new_user`.
- `sources` — registro feed (name, feed_url unique, kind, lang, is_active, last_fetched_at, last_status).
- `raw_articles` — un record per articolo (source_id, guid, url canonicalizzata, title,
  summary, content, image_url, published_at, `embedding vector(1536)`, `story_id`).
  Unique `(source_id, guid)`; indice ivfflat su embedding.
- `stories` — l'evento clusterizzato mostrato nel feed (slug, headline, summary,
  hero_image_url, primary_category_id, last_updated_at, article_count, **star_count**,
  **comment_count** denormalizzati).
- `story_sources` — join story ⇄ articoli originali (denormalizza source_name + url,
  `is_primary`). **Una notizia mostra una o più fonti.**
- `categories` — le tab (seed IT: "Storie principali", "Tecnologia e Scienza", "Affari",
  "Intelligenza Artificiale", "Startup"). Claude sceglie uno slug da un enum fisso.
- `tags` + `story_tags` — tag liberi da Claude (≤5 per storia).
- `stars` — **unique `(story_id, user_id)`** = una stella per utente per storia. Condiviso.
  Forward-compatible con un futuro `value smallint` (rating 1–5).
- `comments` — **flat in v1** (newest-first), con colonna `parent_id` predisposta per
  threading futuro, soft-delete via `deleted_at`. Condiviso.
- Counters `star_count`/`comment_count` mantenuti da **trigger** (no subquery per card).

**RLS (sicurezza)**: `stories/sources/categories/tags/story_sources/profiles` in
**lettura pubblica** (anon + authenticated), scrittura solo service-role (pipeline).
`stars`/`comments` in lettura pubblica, scrittura solo dell'owner (`auth.uid() = user_id`).
Nessun codice auth custom: RLS + client SDK coprono stelle/commenti.

## Pipeline di ingestion
Una sola Edge Function **`ingest`** (Deno/TS), schedulata da **pg_cron + pg_net** ogni
15–30 min, **idempotente e chunked** (budget wall-clock; backlog drenato su più tick):
1. **Fetch feed** attivi (più stale prima), parse RSS/Atom, try/catch per-feed.
2. **Dedup esatto**: canonicalizza URL, `INSERT ... ON CONFLICT (source_id, guid) DO NOTHING`.
3. **Embed** i nuovi articoli (`title + summary`) → `raw_articles.embedding`.
4. **Cluster (embeddings-first, greedy)**: query pgvector cosine ultime ~72h, soglia ~0.82
   da tarare. Match con storia esistente → attacca fonte; match con nuovi → gruppo; nessun
   match → singleton. O(n·k), niente O(n²).
5. **Claude (Haiku, JSON schema)** una chiamata per *nuovo* gruppo: headline, summary
   (italiano, tono newswire, 2–4 frasi), primary_category (enum slug), tags[]. Prompt caching.
6. **Upsert** in una transazione (service role): `stories` + slug, `story_sources`,
   `tags`/`story_tags`, set `raw_articles.story_id`.
7. **Hero image**: primo `image_url` valido (preferibile fonte primaria), fallback placeholder.

Solo i *nuovi eventi* attivano Claude → costo proporzionale agli eventi distinti. Cap
per-tick sulle chiamate Claude per i giorni "virali".

**Feed iniziali (seed `sources`)**:
| Fonte | Feed |
|---|---|
| TechCrunch | https://techcrunch.com/feed/ |
| TechCrunch AI | https://techcrunch.com/category/artificial-intelligence/feed/ |
| The Verge | https://www.theverge.com/rss/index.xml |
| Ars Technica | https://feeds.arstechnica.com/arstechnica/index |
| MIT Technology Review | https://www.technologyreview.com/feed/ |
| Wired | https://www.wired.com/feed/rss |
| VentureBeat | https://venturebeat.com/feed/ |
| Engadget | https://www.engadget.com/rss.xml |
| The Register | https://www.theregister.com/headlines.atom |
| Hacker News (frontpage) | https://hnrss.org/frontpage |
| Anthropic blog | https://www.anthropic.com/news/rss.xml |
| OpenAI blog | https://openai.com/blog/rss.xml |
| Google DeepMind blog | https://deepmind.google/blog/rss.xml |
| Hugging Face blog | https://huggingface.co/blog/feed.xml |

(URL da verificare in build; feed irraggiungibili segnati in `last_status` e saltati.)

## Web app (Next.js App Router)
- **Lettura = Server Components** con `@supabase/ssr` (anon key): RLS permette lettura
  anonima → feed senza login, veloce, SEO-friendly.
- **Scrittura stelle/commenti = Client Components** (browser client + JWT utente); RLS
  garantisce ownership. Opzionale **Realtime** per commenti/stelle live.
- **Route**: `/` (feed), `/c/[slug]` o `?cat=` (tab categoria), `/story/[slug]` (dettaglio
  con fonti + stella + commenti), `/login`, `/signup`, `/auth/callback` (PKCE), `/profile`.
- **Componenti**: `CategoryTabs`, `StoryCard` (hero, titolo bold, "Mostra altro",
  timestamp relativo con `date-fns` locale `it`, chip fonti, icone azione), `StoryFeed`,
  `StoryDetail`, `SourceList`, `StarButton` (ottimistico), `CommentSection`, `AuthButtons`.
- **Stile**: Tailwind dark di default, card arrotondate, accent per tab attiva e stella.

## Edge Functions necessarie
Solo **`ingest`** (tiene `ANTHROPIC_API_KEY` + chiave embeddings, unico punto dove si
chiama Claude). Auth nativa Supabase. Stelle/commenti via RLS + SDK. Counters via trigger
DB. Moderazione commenti e proxy immagini → v2.

## Struttura cartelle (nuovo progetto)
```
/home/user/AI/
  StoriellaBuonanotte/        # app iOS esistente — NON TOCCARE
  news/
    PIANO.md                  # questo documento
    supabase/
      migrations/             # 0001 init+extensions, 0002 articles/stories,
                              # 0003 social+trigger, 0004 rls, 0005 seed, 0006 cron
      functions/ingest/       # index.ts, feeds.ts, cluster.ts, claude.ts, embeddings.ts
      functions/_shared/      # supabaseAdmin.ts, cors.ts
      config.toml
    web/                      # app/, components/, lib/ (supabase server+client, types, queries)
    README.md, .env.example
```

## Ordine di costruzione (backend + web prima)
- **M0** Bootstrap: cartelle, `supabase init`, progetto Supabase, estensioni
  (pgvector, pg_cron, pg_net).
- **M1** Schema + RLS + seed (migrazioni 0001–0005), `get_advisors` security, genera types TS.
- **M2** Edge Function `ingest` end-to-end, trigger manuale; tara soglia clustering e prompt
  su feed reali. Set secrets, deploy.
- **M3** Schedulazione pg_cron → ingest ogni 15–30 min; verifica log e budget tempo.
- **M4** Web read path (feed + tab + dettaglio + fonti), server components anon, deploy Vercel.
- **M5** Auth: email+password, Google OAuth, Sign in with Apple; `/login`, `/signup`, callback.
- **M6** Social: `StarButton` + `CommentSection` + trigger counters; Realtime opzionale.
- **M7** Rifinitura: paginazione/infinite scroll, "Mostra altro", timestamp it, share,
  placeholder hero, stati vuoti/errore; ri-esegui `get_advisors`.
- **M8 (dopo)** App iOS SwiftUI che riusa lo stesso DB/Auth (Sign in with Apple nativo).

## Verifica end-to-end
- **Ingestion**: invoke manuale → `raw_articles` con embedding, `stories` con
  headline/summary/categoria, ogni storia ≥1 `story_sources`; un evento coperto da ≥2 feed
  collassa in **una** storia con più fonti; doppio run = nessun duplicato; un feed rotto
  non blocca gli altri; cron rispetta il budget; output Claude in italiano, categoria
  nell'enum, tag ≤5.
- **Web**: feed anonimo carica e le tab filtrano; dettaglio mostra tutte le fonti con link
  esterni; signup email/Google/Apple e sessione persistente; stella incrementa/condivisa/
  unique/un-star; commento di A visibile a B, RLS blocca modifica altrui, soft-delete;
  test negativi RLS; Realtime (se fatto) aggiorna live.
- **Tooling**: `supabase db reset` ricostruisce schema pulito; `get_advisors` security
  pulito; preview Vercel verde.

## Rischi / decisioni da tenere d'occhio
1. **Qualità clustering** (la parte difficile): tarare soglia cosine; opzionale conferma
   Claude "stesso evento?" sui borderline. v1 accetta imperfezioni.
2. **Dipendenza embeddings** (secondo vendor Voyage/OpenAI): decidere e budgetare.
3. **Limiti tempo Edge Function**: gestiti dal design chunked/idempotente; verificare in M2.
4. **Drift URL feed / rate limit / immagini morte**: status per-feed + skip; placeholder hero.
5. **Costo nei giorni virali**: cap per-tick sulle chiamate Claude; prompt caching.
6. **Setup OAuth Apple/Google**: config console esterne; email+password per i test iniziali.
7. **Contenuti/IP**: estratti + link alla fonte, mai ripubblicato l'articolo intero.
8. **Moderazione commenti**: assente in v1 → trigger/funzione filtro + report/soft-delete in v2.
