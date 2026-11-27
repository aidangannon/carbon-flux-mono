# ICOS API & data-format docs

Reference material for working with ICOS Ecosystem (ETC) data through the Carbon Portal (CP). The focus is the
**EC raw ASCII daily archives** (e.g. `FR-Lqu_EC_20261111_L10_F01.zip`: Gill HS-50 + LI-7200 via SmartFlux 2, 20 Hz)
plus the L2 / BADM metadata around them. Collected 2026-11-27.

**Start here:**
- [`raw_ec_schema.md`](raw_ec_schema.md): the raw EC file schema (filenames, archive nesting, timestamps, all columns, SA_DIAG decoding, GA_* notes).
- [`badm_vegetation_exports.md`](badm_vegetation_exports.md): the L2 `ANCILLARY` BIF export (BIOMASS, HEIGHTC, LAI, SPP, VEG_CHEM). Covers format, every variable with official units, how to pivot it, and gotchas.
- [`endpoints.md`](endpoints.md): every API and doc endpoint (SPARQL, object JSON, ontology, ETC instruction pages, vendor manuals).
- [`check_updates.sh`](check_updates.sh): re-checks for schema or doc version changes against `snapshots/`.

## Summary

1. **The raw EC format spec is `Instructions_ECO_Fileformat_EC_20180810.pdf`**, and it's still the current version (ETC email
   2026-11-16, and the ETC instructions index still lists 20180810). Tables 1a/1b define the columns. LI-COR firmware updates since then
   haven't changed the ICOS CSV structure.
2. **Raw files aren't edited by the ETC.** The SmartFlux 2 writes the ICOS CSV directly and an MD5 guards the transfer.
   Field semantics come from the vendor manuals, not from the ETC.
3. **SA_DIAG_TYPE 01–10** is documented in Gill 1199-PS-0035 Issue 1 (March 2017) §14.2. Addresses 07–10 are inclinometer
   X/Y MSB/LSB (16-bit two's complement × 0.01°). 00 means error. Older manuals only list 6 addresses.
4. **GA_DIAG_CODE** is the raw LI-COR diagnostic word (8191 = all OK). The ETC decodes it during processing and the result appears in L2 outputs.
5. **GA_CHKSUM can't be verified from the CSV.** It is probably the `.ghg` record checksum, copied by the SmartFlux (this is ETC's assumption).
6. **Timestamps:** the in-file `TIMESTAMP` is always **local standard time** (no DST, UTC+1 for FR-Lqu). CP metadata is always **UTC**,
   which is why daily archives run 23:00Z→23:00Z. Half-hour filenames carry the **end** of the half-hour.
7. **Archive nesting** (daily zip → 48 half-hourly zips → 1 CSV each, the last one stamped 0000 of the next day) isn't formally
   documented anywhere. ETC said they'll work with CP to document it.
8. **The logger/file/column → instrument mapping (ECHEADER files and raw-file BADM) isn't available to users.** The closest
   public data is in the L2 archive: `GRP_INST` (models and firmware), `GRP_INSTPAIR`, `GRP_INSTOM` and `GRP_VARINFO`.
9. **CP has no column schema for level-0 raw specs** (`etcEddyFluxRawSeriesCsv` has `datasetSpec: null` and no documentation
   objects). Column metadata and documentation objects only exist for L1/L2 specs.
10. **Some L2 docs attached to CP specs are superseded.** `Fluxes_Variables.csv` and the Fluxes/Meteo product descriptions
    have 2025 versions, which are stored here. The 2021 ones are kept in `l2_products/superseded/`. Always resolve docs via
    `latestVersion` in the object JSON.

## Folder layout

| Path | Contents |
|---|---|
| `email/` | Plain-text ETC reply (Simone Sabbatini, 2026-11-16) with the original questions |
| `etc_format_docs/` | ETC raw-format instructions: **EC (20180810)**, Meteo (20240119), Storage (20211223), and the EC CO2 flux instruction (20240119) |
| `instrument_manuals/` | Gill HS-50/HS-100 manual 1199-PS-0035 Issue 1 (from the email attachment) |
| `l2_products/` | Latest CP documentation objects for L2/NRT products: product descriptions, `*_Variables.csv` schemas, and the BIF description |
| `l2_products/bif_variable_descriptions/` | Official dictionaries for the BIF files in the L2 archive: ANCILLARY, SITEINFO, VARINFO, INST variables, and the controlled vocabulary |
| `badm/instructions/` | BADM usage instruction, BADM slides, grassland ancillary, species, and site-description instructions |
| `badm/templates/` | All 27 current BADM `.xlsx` templates (variable definitions for GRP_* groups, incl. DataRec/EC/Instruments) |
| `carbon_portal/` | CP spec list, all ETC dataset column schemas (`etc_dataset_columns.csv`), spec JSON, cpmeta ontology (`.ttl`), SPARQL queries, API READMEs and icoscp docs |
| `sample_data/` | `ICOSETC_FR-Lqu_ANCILLARY_INTERIM_L2.csv` (long format: SITE_ID, GROUP_ID, VARIABLE_GROUP, VARIABLE, DATAVALUE; groups BIOMASS, SPP, HEIGHTC, VEG_CHEM, LAI) |
| `text_extracts/` | Plain-text versions of every PDF (layout mode), for grepping |
| `snapshots/` | Baselines used by `check_updates.sh` |
| `sources.tsv` | Where each file came from |

## Checking for updates

```bash
./check_updates.sh             # diffs CP specs/columns/doc versions + ETC instruction and template versions
./check_updates.sh --snapshot  # accept the current state as the new baseline
```

It exits non-zero if anything changed. It doesn't re-download documents. When something changes, get the new file from the
URL in `endpoints.md` or `sources.tsv`.

## Missing: download these manually

The LI-COR manuals are hosted on Box (`public.boxcloud.com`). This network's Cisco Umbrella/OpenDNS proxy intercepts that host
and its certificate isn't trusted, so they couldn't be fetched automatically:

- **LI-7200RS & SmartFlux Core System instruction manual** (984-15810, Oct 2026): https://licor.app.boxenterprise.net/shared/static/k8b90wiwdhietarx04qd
  (listed at https://www.licor.com/support/LI-7200RS/manuals.html). It covers the diagnostic word bits, `.ghg` and the ICOS CSV.
- **Original SmartFlux System manual** (13838): https://licor.app.boxenterprise.net/shared/static/r4tmk88ldjs5jxuccp5c
- LI-7200RS Quick Start Guide 19269: https://licor.app.boxenterprise.net/s/qmvljf1bhbvb5qiiuqd91egmo5hpcstf

Save them into `instrument_manuals/`.

Also not included: the BADM FAQ (a Google Doc, linked in `endpoints.md`) and the BADM training video.
