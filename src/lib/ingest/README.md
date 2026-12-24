# Ingestion adapters

Each source is one adapter that produces `RawTransactionRow`s (`../types.ts`). The
pipeline (`pipeline.ts`) then resolves entities, writes transactions and rebuilds rollups —
adapters never touch the graph tables directly, so adding a jurisdiction never means
touching resolution or traversal logic.

Rows are normalized to **filer + counterparty + direction** rather than donor/recipient,
because sources disagree about what a row is. The state feed lists contributions only,
described from the recipient's side. County feeds interleave contributions and
expenditures, described from the filer's side. One shape covers both and keeps
expenditures — money leaving a committee — in the graph.

## Implemented

### `fl-doe` — Florida Division of Elections

State-level races plus every state-registered committee. See the root README for the CGI
contract. Rate-limited and serialized; the upstream is a single SQL Server box behind
Cloudflare.

```bash
pnpm ingest cycle 20261103-GEN   # whole cycle, every committee and candidate
pnpm ingest committee "<name>"   # one neighbourhood, then `expand` outward
```

A special election is swept the same way under its own id, contributions first:

```bash
pnpm ingest cycle 20270406-S01 --from=2022-11-09
pnpm ingest spending-cycle 20270406-S01 --from=2022-11-09
```

Its rows keep the special's id, and every cycle filter counts them toward the general
cycle the election day falls in. The id has to be in `SPECIAL_ELECTIONS`
(`src/lib/cycles.ts`) first, because the state lists some filings twice, once under a
special and once under the general. The election id is part of the row hash, so the ingest
hashes each row under the other elections as well and drops a filing it already holds.

`sweepCycle()` exists because the obvious approach does not work. The row limit is 32767
(Int16 — the `maxlength=5` on the form is misleading), and a larger result set is
**truncated with no error**: you get exactly the cap and nothing says more existed.

Results come back date-ordered, which is what makes recovery possible: a truncated
response still reports how far it reached, so the next request resumes from its last
date. That is a cursor walk, not a binary search over windows — worth the distinction,
because each probe is a multi-megabyte response from a slow origin, and splitting blindly
discards one maximal fetch per level of recursion. The cursor resumes *on* the last date
rather than the day after, since the cut can fall mid-day; the re-fetched day collapses on
its row hash, whereas skipping it would lose whatever sat past the cut.

Some single days exceed the cap by themselves — quarter-end filing dates carry a
disproportionate share of the cycle, and 2025-03-31 has over 32767 contributions of $100
or less alone. Those fall back to bisecting the day on contribution amount, the only other
range filter the form offers. The midpoint is **geometric**: donations are heavy-tailed,
so halving the range would spend twenty requests descending from $100M before reaching the
crowded end.

Whatever still cannot be split is reported by the CLI rather than swallowed — a silently
short window is indistinguishable from real coverage once it is in the graph.

#### Who runs a committee

Three feeds carry registration records, and which one applies depends on whether the
committee is still open.

```bash
pnpm ingest registry            # name, type and status for every committee, A-Z
pnpm ingest committees          # bulk extract: active committees only
pnpm ingest committee-details   # per-committee page: closed committees, and the agent
```

`extractComList.asp` is one request for the whole roster and gives seventeen columns
including the account number, the address and the chair and treasurer. It covers **active
committees only**. Everything the state has closed — over five thousand accounts — is
absent from it, which is why those nodes had no officers at all.

`ComDetail.asp?account=N` serves the same record one committee at a time, whatever its
status, and adds the **registered agent**, which the bulk extract omits for every
committee. That is the field that ties a committee to the corporate filings loaded from
Sunbiz: the agent on a closed PAC is often the agent on the nonprofit funding it.

The account number comes from the registry lookup, which links each name to its detail
page. `sweepCommitteeAccounts()` keys that sweep by account rather than by name, because a
name reused after a committee closed is two accounts with two sets of officers.

Reading it costs one request per committee, so the sweep skips any account that already
has a registration and a recorded agent; an interrupted run resumes rather than starting
over. `--refresh` re-reads every page, `--status=active|all` widens it beyond closed ones,
and `--accounts=70275,83962` fetches named accounts without the A-Z sweep.

The page prints an officer as one written-out string where the extract gives three
columns, and the officer key is built from the split. So the split has to land on the same
surname the extract would have filed, suffix included — its `ChrNameLast` holds "Windes
Jr." and "Welton III". `splitPersonName()` does that. Where the same written-out name is
already on file, its own split and key win over the guess: that is the only way to recover
a surname of more than one word, since nothing in "Maria De Los Angeles Landrua Rivas"
says where the middle name stops.

### `irs-8872-<org>` — national 527s

Not a bulk import. It answers one question the Florida data cannot: where a *national*
committee's money comes from, when that committee funds Florida races without filing in
Florida. The Republican State Leadership Committee sent $3.5M into six Florida committees
across 2025–26 while reporting nothing to the state — it is a 527 filing IRS Form 8872.

```bash
pnpm ingest irs rslc --from=2025-01-01 --min=10000
```

Money loaded here is marked `entities.is_injection_point`, and traces **stop** at it. See
the caveat in `src/lib/graph/trace.ts`: the pool's funders are known, but the share of the
pool that reached Florida is not, so the two must never be multiplied.

Contract details worth knowing:

- The **bulk downloads are broken** (`/app/pod/dataDownload/fullData`, `dataAG`, `dataNR`,
  …): every one 302s to a 404 page, verified with browser headers, a primed session and a
  referer. They are pipe-delimited and structured, so if they return they beat scraping
  PDFs outright — retry before assuming this adapter is the only route.
- Search is Spring Web Flow; the first GET establishes a session and the POST carries
  `execution=e1s1`. The POST answers 302, and following it *as a POST* re-sends with no
  body for a 411 — the redirect must be followed with a GET.
- One EIN can be registered under several names, each with its own detail page.
- Filings are PDFs, ~1,300 pages and ~11,000 contributions per quarter. `getDocumentProxy`
  **detaches** the buffer you hand it, so keep a copy if you need the bytes afterwards.
- Extraction is by **column x-position**, not by splitting text. Merged page text collapses
  the gap between columns to one space, which makes `U.S. CHAMBER OF COMMERCE AND RELATED
  ENTITIES N/A` impossible to separate into name and employer.
- `--min` is not a shortcut. For the RSLC, 92% of rows are under $100 and carry 3.4% of the
  money; 201 rows at $10k or more carry 92.7%.
- Filers roll unitemized money into pseudo-contributors — `AGGREGATE BELOW THRESHOLD`, and
  sometimes an entire half-year as one line. Those are detected and collapsed onto a single
  node named for the EIN. Naming it after the organisation instead makes it resolve back
  onto the organisation as a self-loop, which then appears as its own largest funder.
  Detection is narrow on purpose: Palm Beach Aggregates LLC and Mid Coast Aggregates are
  real donors.

### `org-990` — dark-money nonprofit profiles

The exception to the rule above: this adapter writes no transactions. Some of the
largest injectors into the Stafford Jones network are 501(c)(4) corporations, not
committees — they file Form 990 with the IRS and register with the Division of
Corporations, and file nothing with any election office, so their money enters
the graph only where a committee reports receiving it and their donors never
enter it at all. What is public is their governance and their finances, and that
is what this loads, into `org_profiles` (the Details panel) and `committee_officers`
(the registered agent and the board, as officer hubs the crawler links on).

```bash
pnpm ingest orgs                   # refresh every tracked org
pnpm ingest orgs eif               # just one, by slug
pnpm ingest orgs --sunbiz-refresh  # force a fresh download of the quarterly feed
```

Two records describe each org, and both now have a machine route:

- **IRS Form 990, via ProPublica's Nonprofit Explorer API** (`org-990/client.ts`) —
  keyed by EIN, no key needed. Dependable for the tax status (the subsection code
  says 501(c)(4) from (c)(6)), the legal name and the address. The financials are
  only as complete as the IRS e-file extract: a year filed on paper comes back as
  a PDF link with no numbers, so a missing figure is unknown, not zero. Fetched
  fresh every run.
- **The Florida Division of Corporations (Sunbiz)** — the registered agent, the
  board, the status and the formation date. The *search* site sits behind a
  Cloudflare bot wall, but the same registry ships as a free public SFTP feed with
  no such wall (`sunbiz/client.ts`). The not-for-profit quarterly snapshot is one
  ~42 MB zip that unpacks into ten fixed-width files split by the last digit of the
  document number; the client downloads it once, caches it under `.exports/` for
  the quarter, and inflates only the member files a wanted document number lands
  in. `sunbiz/parse.ts` reads the 1,440-byte record layout
  (`dos.sunbiz.org/data-definitions/cor.html`). Two consequences worth knowing:
  the quarterly snapshot **drops long-dissolved entities** (Foundation for a Safe
  Environment, administratively dissolved in 2022, is not in it), and a name field
  is three fixed sub-columns (last 20, first 14, middle 8), not free text.

The hand-kept overlay in `TRACKED_ORGS` (`org-990/adapter.ts`) is now a **fallback
and a curator**, not the source: it names each org's EIN and document number, the
fields no feed carries (corporate type, mission, the donor-secrecy note), and it
stands in for the whole Sunbiz half when the feed has no record — which is how a
dissolved org keeps its governance. A curated title also wins over the feed's when
it is more specific: the feed files most board members as the bare code `D`
(Director), so the overlay is where a chairman stays a chairman.

`buildProfile` merges all three, letting the IRS win on financials and the feed win
on governance. The command needs no rebuild — these tables feed the panel and the
crawler directly, not the money rollups — and both ship wholesale in the next sync.
The SFTP feed uses the published anonymous credentials from the state's own
data-downloads page; the same feed's full for-profit file (~1.8 GB) would scale
this to every shell sharing a registered agent, which is the obvious next step.

### `voterfocus-<county>` — county Supervisors of Elections

Covers the county tier: county commission, school board, city commission, and special
districts (mosquito control, airport authority, port and waterway, CDDs).

VoterFocus (VR Systems) hosts the portal for a large share of Florida's 67 counties, and
**the county is a single query parameter** — so one adapter serves all of them. Twenty
slugs are verified in `voterfocus/counties.ts`, including Miami-Dade, Broward, Palm Beach,
Hillsborough, Orange and Duval.

```bash
pnpm ingest counties          # list supported counties
pnpm ingest county stjohns    # sweep one
```

Contract details worth knowing:

| Endpoint | Purpose |
| --- | --- |
| `candidate_pr.php?c=<slug>&e=<election>` | Candidate/committee index for a cycle. |
| `export.php?op=CFINANCE&cand_id=<id>&county=<slug>` | Per-entity CSV, contributions **and** expenditures. |

- The `/ws/WScand/` path 302s to `/CampaignFinance/`. POST there directly — following the
  redirect drops the body and the origin answers `411`.
- A PHP session cookie is required, so the form page is fetched once before any export.
- **Use the per-entity export, not the transaction search form.** The search is scoped to
  whatever election the session has selected and returns an empty result set more often
  than not; `export.php` is addressed by id and just works.
- The index page carries `Office:` headings above each group of candidates, so office
  comes free without a request per candidate. Names live in the first `role="gridcell"`
  div — taking the anchor's whole text appends a screen-reader "status" to every name.
- Committees are flagged by `committee=Y` in the link, and are not filed against an office.

This source is **richer than the state feed**: ISO dates, expenditures inline, and a real
`cont. type` code (`I` individual, `B` business, `C` committee, `P` party, `O` other,
`S` self). That code feeds `ResolveInput.kindHint`, so a county committee is identified as
a committee from evidence rather than from a name heuristic.

The export also carries an **`Amend. code`** column, and it is not optional bookkeeping.
A filer's export is their whole history at once, amendments included: a correction files a
`D` row restating the line being deleted and an `A` row for its replacement, on top of the
untouched original. Every one of those lines carries a distinct report/line number and so a
distinct `rowHash`, meaning nothing downstream can collapse them — a $521.15 check later
corrected to $500 counts as $1,021.15 unless the amendment is applied at parse time.
`reconcileAmendments` in `voterfocus/parse.ts` does that: a `D` never becomes a transaction,
and it cancels one matching live line by the contribution's natural key (direction, donor,
date, amount) rather than by the ids the amendment changes.

## The remaining gap

| Tier | Offices | Files with | Status |
| --- | --- | --- | --- |
| State | Governor, Cabinet, state House and Senate, statewide judicial, all state PAC/CCE/ECO/IXO | Division of Elections | **covered** |
| County | County commission, school board, sheriff, clerk, special districts | County Supervisor of Elections (67) | **covered where VoterFocus is used** |
| Municipal | Mayor, city council, city referenda | City clerk (400+) | partly — larger cities appear in the county portal, standalone clerks do not |

Counties not on VoterFocus need their own adapter. Survey the vendor before writing one:
several run the same software under a different domain, so the existing parser may only
need a new base URL.

### Re-ingesting after a parser change

Row hashes include names as parsed, so an adapter whose output changes will
insert a *second* copy of every affected row rather than correcting the first —
and a name that parsed wrongly also produced a wrong normalized key, so the
entity itself is bad too. Purge the source first:

```bash
pnpm ingest purge voterfocus-duval && pnpm ingest county duval
```

`purgeSource` only deletes entities nothing else references, so a committee that
also appears in state filings keeps its other transactions.

### Interest and treasury parking are not money here

Two kinds of row are dropped at ingest by `isNonPoliticalMoney` (`pipeline.ts`),
on both ingest paths: interest a bank paid a committee — Florida's `INT`, the
county feeds' truncation `IN`, and a few rows filed under other codes whose
purpose simply reads "interest" — and expenditures described as a transfer to an
interest-bearing account. Neither is political money: nobody contributed it and
it reached no campaign. Left in, the first made banks read as "original sources"
($16.6M of interest across the dataset) and the second made a church loan fund
the Jones committees used as a savings account read as a $1.1M funder, because
its redemptions came back filed as checks. A plain bank deposit is never filed
at all, which is why only the odd treasurer's parking transfer shows up.

What was already loaded was purged by `migrations/manual/drop-interest-and-cfr.sql`,
which also removed every row on CHRISTIAN FINANCIAL RESOURCES. The delta does not
ship deletions, so that file runs on every database, followed by a rebuild.

### Adding an adapter

1. Insert a `jurisdictions` row and a `sources` row — `ensureCountySource` in
   `pipeline.ts` shows the shape.
2. Emit `RawTransactionRow`s. `rowHash` must be stable across re-ingests and must include
   a source-scoped key, so the same filing seen twice dedupes to one transaction.
3. Pass them to `ingestTransactionRows(db, rows, { sourceId, jurisdictionId })`.

Nothing else changes: resolution, rollups and the crawler are source-agnostic.

### Why this spans tiers automatically

Entity resolution matches on **name, deliberately ignoring jurisdiction**. So a committee
that gives at both levels collapses to one node and the graph crosses tiers by itself —
the Republican Party of Florida's $6,000 to the St. Johns County Republican Executive
Committee links a $13M state committee to a county school board race with no special
handling.

## Licensed sources

Transparency USA sells CSV/JSON/API access covering 25 states at state level. If licensed,
it slots in as another adapter. It does **not** solve the local-race gap — their FAQ scopes
coverage to entities active in a state capital.
