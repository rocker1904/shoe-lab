# Declared pairs only

status: approved, in delivery

## Purpose and scope

`metricEntries` groups tests two ways: the heel/forefoot pairs declared in
`ZONE_PAIRS`, and any family RunRepeat links through `primaryTestId` /
`secondaryTestIds` that the declaration does not claim. The second path was the
only grouping before the pairs were declared. Since then it catches whatever
else upstream links for its own charts, and across every data commit it has
resolved two families from published data, both wrong on screen: a four-part
"Forefoot rocker" block mixing degrees, percent and millimetres, and a block
headed "Soft ←→ Firm" — the chart caption of a test that is not in it — that
gives "Midsole softness in cold (%)" an uninvited second range for a test two
shoes carry, under one coverage figure that is true of neither.

This spec deletes that path. A test groups only when a declaration names it.

## Policies

- docs/policies.md §Vocabulary: a sidebar heading is a declared pair's label or
  a test's own name. `chartLabel` stops being a source of names in the app.
- docs/policies.md §State ownership and validation: no URL token, view field or
  allowlist changes. A link naming either cold-softness test opens the same
  bound on a row that now stands alone.
- docs/policies.md §Failure posture: a contract test reddens CI only for drift
  that changes what the app shows (docs/operations.md §Contract-drift runbook).

## Decisions

### Only a declared pair groups

`metricEntries` resolves a declared pair, then a supersession pair, then a
single. It no longer reads `primaryTestId` or `secondaryTestIds`. A test
upstream links into a family resolves as whatever it would be alone, with its
own name, units, group and method status. The overlap rule between supersession
and colocated families goes with it: with no undeclared family there is nothing
for a supersession pair to be excluded from.

Why not keep the grouping and repair its heading: the heading was one of three
defects. The uninvited sibling range and the shared coverage figure follow from
"every part of a family renders always, under one figure", which is a property
of one test run read at two ends of a shoe (docs/app.md §Coverage) and of
nothing else upstream links.

### A grouped part always has a zone

`colocated` now means a declared zone pair and nothing else, so each part's
`zone` is a `Zone`, never `null`. The branches that render a zoneless part are
removed rather than left unreachable.

### The link-agreement assertion is retired

`lineage.test.ts` asserts that where upstream links a declared pair it links
those two tests and nothing else. That guarded the generic path: a third linked
test would have been drawn into the pair's family. With the path gone no
behaviour reads the links, and the assertion can only fail for drift that
changes nothing on screen — as it did for seven weeks from 12 October, when
upstream swapped which half of Energy return is the primary. The guards that
remain on a declared pair are the ones behaviour depends on: both slugs name a
numeric test, the pair resolves to one entry with both halves, both ends cover
the same shoes, and the family carries one method status.

### The dataset keeps the links

`shoes.json` and `tests.json` still carry both fields and the scraper still
validates their reciprocity (docs/scraping.md §Validation gates). They are a
faithful transcript of upstream, and removing a published field is a data
contract change this spec does not need.

## Success bounds

- The published catalogue resolves exactly `ZONE_PAIRS.length` `colocated`
  entries, each labelled by its declaration with a zone on both parts —
  asserted in `lineage.test.ts`, against `data/shoes.json`.
- A fixture primary with two numeric secondaries, none declared, resolves to
  three singles, each with its own `groupId` and label — `lineage.test.ts`.
- Every published numeric test still resolves exactly once — the existing
  assertion in `lineage.test.ts`, unchanged.
- A sidebar given a listed row for one member of a linked, undeclared family
  renders one metric section, headed by that test's own name, with one range and
  that test's own coverage figure — `FilterSidebar.test.ts`.
- `grep -rn 'primaryTestId\|secondaryTestIds' app/src` finds matches only in
  tests and `test-fixtures.ts`.

## Failure behaviour

Upstream linking, unlinking or re-pointing any family changes nothing in the
app and reddens nothing. An upstream **rename** of a declared half still fails
`lineage.test.ts` before deploy, as today. A new heel/forefoot pair upstream
appears as two singles until someone declares it.

## Non-goals

- Pairing the six rocker tests by zone. Their two ends are not measured on the
  same shoes and their names have changed twice in six weeks; recorded in
  BACKLOG.md by this delivery.
- Giving a test with no upstream group a home other than **Other**.
- Removing the link fields from the dataset or the scraper's gates.
- Any change to supersession pairs, the zone control, or the URL.

## Build sheet

### File map

| Task | File | Change |
|---|---|---|
| 1 | `app/src/lib/lineage.ts` | Delete the upstream-family path and the overlap bookkeeping; narrow `zone`. |
| 1 | `app/src/lib/lineage.test.ts` | Replace the undeclared-family cases with the three-singles bound; add the published count; retire link agreement. |
| 1 | `app/src/lib/zone.ts`, `shared/types.ts` | Comments that describe the links as read by the app. |
| 1 | `docs/app.md` | The grouping, group-placement and overlap paragraphs of its columns section. |
| 1 | `docs/scraping.md` | Say in its lineage section that the app does not group by the links. |
| 1 | `docs/operations.md` | The runbook sentence naming the retired assertion. |
| 2 | `app/src/components/FilterSidebar.svelte`, `MetricRow.svelte`, `ColumnPicker.svelte` | Remove zoneless-part branches and the comments that explain them. |
| 2 | `FilterSidebar.test.ts`, `MetricRow.test.ts`, `ColumnPicker.test.ts` | Move linked fixtures to declared pairs; add the linked-family sidebar bound. |
| 2 | `docs/app.md` | Wherever its filters and coverage sections say "colocated family" of anything but a zone pair. |
| 3 | `BACKLOG.md` | One entry for rocker pairing. |

The file map is a hypothesis. Implementation sweeps every comment and doc that
describes an upstream-linked family as something the app groups.

### Interfaces

- `ResolvedMetric`'s `colocated` variant: `parts[].zone` is `Zone`.
  `metricEntries(tests: LabTest[]): ResolvedMetric[]` is otherwise unchanged in
  signature.

### Tasks

1. **Resolve declared pairs only.** Delete the upstream-family path and the
   supersession-overlap bookkeeping that served it; narrow `zone`; retire the
   link-agreement assertion; replace the undeclared-family unit tests with the
   three-singles bound and add the published-catalogue count. Evidence: the
   first three success bounds; mutation for the count (re-enable grouping,
   watch it redden, revert). Pointers: this spec §Decisions,
   docs/app.md §Columns and sorting.
2. **Remove the zoneless rendering branches.** The sidebar, metric row and
   picker stop handling a part without a zone; their tests move to declared
   pairs and gain the linked-family sidebar bound. Evidence: the fourth and
   fifth success bounds, `npm run verify`. Pointers: docs/app.md §Filters,
   docs/app.md §Coverage.
3. **Record the rocker deferral.** One BACKLOG.md entry stating the two
   conditions for revisiting. Evidence: `npm run check:docs`.

### Global constraints

- No change to `ZONE_PAIRS`, `CURATED_RANGE_KEYS`, `urlstate.ts`, the scraper,
  or anything under `data/`.
- `npm run verify` green on every commit; e2e in CI.

### Sequencing notes

Task 1 before task 2: the type narrowing is what makes the consumer branches
compile errors rather than judgement calls.
