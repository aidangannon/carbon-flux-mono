# ICOS endpoints — schema, metadata, docs, data

Everything in the "metadata" sections is public, CC0, and needs no auth. Data downloads need a `cpauthToken` cookie
and the data licence accepted. Verified working on 2026-11-27.

## Carbon Portal metadata (meta.icos-cp.eu)

| What | Endpoint |
|---|---|
| SPARQL endpoint (POST `query=`, `Accept: text/csv` or `application/json`) | `https://meta.icos-cp.eu/sparql` |
| SPARQL web client (has built-in example queries) | https://meta.icos-cp.eu/sparqlclient/ |
| **cpmeta OWL ontology** (the metadata schema itself; `Accept: text/turtle`) | https://meta.icos-cp.eu/ontologies/cpmeta/ → saved `carbon_portal/cpmeta_ontology.ttl` |
| Data object metadata (`Accept: application/json`, or `text/turtle`, `application/rdf+xml`) | `https://meta.icos-cp.eu/objects/<hash_id>` |
| Data object spec (data type) | `https://meta.icos-cp.eu/resources/cpmeta/<specId>`, e.g. `etcEddyFluxRawSeriesCsv` |
| Dataset/column spec | `https://meta.icos-cp.eu/resources/cpmeta/etcFluxesDataset` (etc.) |
| Station | `https://meta.icos-cp.eu/resources/stations/ES_FR-Lqu` |
| Upload-metadata package of an object | `https://meta.icos-cp.eu/dtodownload?uri=<object url>` |
| PID resolution | `https://hdl.handle.net/11676/<hash_id>` |

Object JSON includes `latestVersion`, `nextVersion` and `previousVersion`. **Use `latestVersion` to tell if a doc or schema has been superseded.**

### ETC object specs (data types)

The full list is in `carbon_portal/etc_data_object_specs.csv`, with JSON for each in `carbon_portal/object_specs/`. Key ones:

| Spec | Level | Meaning |
|---|---|---|
| `etcEddyFluxRawSeriesCsv` | 0 | **EC raw ASCII daily archive** (what FR-Lqu `_EC_…_L10_F01.zip` is) |
| `etcEddyFluxRawSeriesBin` | 0 | EC raw binary daily archive |
| `etcSaheatFlagFile` | 0 | Sonic heating flags |
| `etcBioMeteoRawSeriesCsv` / `…Bin` | 0 | Meteo raw |
| `etcStorageFluxRawSeriesCsv` / `…Bin` | 0 | Storage-profile raw |
| `etcAncillaryRawBif` | 1 | BADM interchange file (BIF) |
| `etcNrtFluxes`, `etcNrtMeteo`, `etcNrtMeteosens`, `etcNrtFluxnet`, `etcNrtAuxData` | 1 | Near-real-time products |
| `etcL2Fluxes`, `etcL2Meteo`, `etcL2Meteosens`, `etcL2Fluxnet`, `etcL2AuxData` | 2 | L2 products |
| `etcArchiveProduct` | 2 | ETC L2 ARCHIVE zip (contains ANCILLARY, INST and other BADM tables) |

Level-0 raw specs have **no** column metadata on CP (`datasetSpec: null`, no documentation objects). Their schema
exists only in the ETC instruction PDF. Level 1/2 specs have column metadata (`carbon_portal/etc_dataset_columns.csv`)
plus documentation objects (`l2_products/`).

### BIF (BADM Interchange Format) dictionaries for the L2 archive

These are referenced from `ICOSETC_BIF_description.pdf`. They aren't attached to any spec, so `check_updates.sh` tracks them by `latestVersion`.

| File | Object |
|---|---|
| ICOSETC_BIF_description.pdf | https://meta.icos-cp.eu/objects/GbvksWIH5zCFUkZhJiKqmeRB |
| BIF_Ancillary_Variables.csv | https://meta.icos-cp.eu/objects/ORTfUb0CRBGRUtFzlyv0GH1u |
| BIF_ControlledVocabulary.csv | https://meta.icos-cp.eu/objects/6yjgj5X0hkj_wYr7l3fyn5LP |
| BIF_SiteInfo_Variables.csv | https://meta.icos-cp.eu/objects/6Pl6oDDXJtHQESQcaN2PXSRJ |
| BIF_VarInfo_Variables.csv | https://meta.icos-cp.eu/objects/F4niR0vSsBMA1Yld_fv1a4d7 |
| BIF_Instruments_Variables.csv | https://meta.icos-cp.eu/objects/Cb5Ru541EZlbXZN2nMqZWreT |
| INST_COMMENT model-code list (Google Sheet) | https://docs.google.com/spreadsheets/d/1-QZ_i--hLO7QfEkCxzxj9I8GHS9FykpqJKs8UPPtRPI |

## Carbon Portal data (data.icos-cp.eu)

| What | Endpoint |
|---|---|
| Search portal | https://data.icos-cp.eu/portal/ |
| Download original (cookie `cpauthToken`) | `https://data.icos-cp.eu/objects/<hash_id>` (`curl -JO … --cookie "cpauthToken=…"`) |
| Column-selected CSV (L1/L2 tabular only) | `https://data.icos-cp.eu/csv/<hash_id>?col=TIMESTAMP&col=FC&offset=0&limit=100` |
| Licence | https://data.icos-cp.eu/licence |
| Validate a file against a spec without uploading | `PUT https://data.icos-cp.eu/tryingest?specUri=<spec>&nRows=…` |
| Auth token (form `mail`, `password`) | `POST https://cpauth.icos-cp.eu/password/login`. The token lasts about 27.8 h. |
| Python library `icoscp` | https://icos-carbon-portal.github.io/pylib/ (docs mirrored in `carbon_portal/api_readmes/icoscp_pylib_docs/`) |

## ETC (icos-etc.eu) — instruction documents and BADM templates

| What | URL |
|---|---|
| Instruction index (current version of every instruction) | https://www.icos-etc.eu/icos/documents/instructions |
| **Raw EC format** (current = 20180810) | https://www.icos-etc.eu/icos/documents/instructions/ecform |
| EC CO2 / energy / momentum fluxes (current = 20240119) | https://www.icos-etc.eu/icos/documents/instructions/eddyco2 |
| Raw meteo format (20240119) | https://www.icos-etc.eu/icos/documents/instructions/bmform |
| Raw storage format (20211223) | https://www.icos-etc.eu/icos/documents/instructions/stform |
| BADM use (20171013) | https://www.icos-etc.eu/icos/documents/instructions/badm |
| Ancillary vegetation, grassland (20200316), relevant to FR-Lqu ANCILLARY | https://www.icos-etc.eu/icos/documents/instructions/ancgra |
| BADM templates (all `.xlsx`, versioned by date in the filename) | https://www.icos-etc.eu/icos/documents/templates |
| BADM FAQ (Google Doc) | https://docs.google.com/document/d/1f9EK_i9piUQqRFpLRjhtmvYrFRn_4-Rd8S9szS2-M2g/edit |
| Files are served from | `https://fileshare.icos-cp.eu/s/<token>/download`. The tokens are in `sources.tsv`. |

Each instruction page has a version table ("Version / Changes respect to the previous") with links to every
previous version. **The "Current version" column on the index page is the quickest way to spot updates.**

## Instrument vendors

| What | URL |
|---|---|
| LI-7200RS manuals (current: "Using the LI-7200RS and SmartFlux Core System", 984-15810, 2026-10) | https://www.licor.com/support/LI-7200RS/manuals.html |
| LI-7200RS all docs / tech tips | https://www.licor.com/support/LI-7200RS/docs.html |
| LI-7200RS data-file topic (incl. ICOS CSV, .ghg) | https://www.licor.com/support/LI-7200RS/topics/data-files.html |
| SmartFlux manuals | https://www.licor.com/support/SmartFlux/home.html |
| Gill HS-50/HS-100 manual 1199-PS-0035 | Attached to the ETC email, saved in `instrument_manuals/` |

## Re-checking for updates

Run `./check_updates.sh`. It re-runs the SPARQL queries in `carbon_portal/sparql_queries/`, re-scrapes the ETC
"current version" table, and diffs everything against the saved snapshots.
