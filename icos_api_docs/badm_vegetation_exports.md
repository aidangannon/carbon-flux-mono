# BADM vegetation exports (ETC L2 `ANCILLARY` file)

Example: `sample_data/ICOSETC_FR-Lqu_ANCILLARY_INTERIM_L2.csv` (FR-Lqu, grassland, interim L2 release).

**Where it comes from:** the `ICOSETC_<site>_ANCILLARY_[INTERIM_]L2.csv` file inside the **ETC L2 ARCHIVE** zip
(CP spec `etcArchiveProduct`, `ICOSETC_CC-###_ARCHIVE_L2.zip`). Full L2 archives are released once or twice a year, and the
mid-year one is the `_INTERIM_` version. The ANCILLARY file holds all the non-continuous vegetation and soil measurements the station
submitted through BADM, after ETC QC and aggregation.

**Authoritative docs (in this folder):**
- `l2_products/ICOSETC_BIF_description.pdf`: the BIF format itself.
- `l2_products/bif_variable_descriptions/BIF_Ancillary_Variables.csv`: official name, description and unit for every ANCILLARY variable.
- `l2_products/bif_variable_descriptions/BIF_ControlledVocabulary.csv`: values allowed for every `LIST(...)` unit.
- `badm/instructions/Instructions_ECO_Ancillary_Grassland_20200316.pdf`: how grassland biomass, LAI and height are measured.
- `badm/instructions/Instructions_ECO_FoliarSampling_LMA_20210614.pdf`: how the foliar samples behind VEG_CHEM are taken.
- `badm/instructions/Instructions_ECO_Species_20231128.pdf`: species reporting.
- `badm/templates/ASSICOSBADM_VegCover_20261028.xlsx`: the station-side submission template (sheet "Explanations" has long descriptions).

The sibling BIF files in the same archive are `SITEINFO`, `VARINFO_*` and `INST`. Their variable lists are in the same folder.

---

## 1. File format: BIF (BADM Interchange Format)

This is a long ("entity–attribute–value") format shared by ICOS, the European Fluxes Database and AmeriFlux. There are exactly 5 columns:

| Column | Meaning |
|---|---|
| `SITE_ID` | Station code, e.g. `FR-Lqu` |
| `GROUP_ID` | Integer identifying **one instance** of a variable group. All rows with the same GROUP_ID describe a single measurement (value, statistic, date, method…) |
| `VARIABLE_GROUP` | `GRP_*` name of the group |
| `VARIABLE` | Variable name within the group |
| `DATAVALUE` | Value, **always a string** (numbers, dates `YYYYMMDD[HHMM]`, controlled-vocab terms, free text) |

FR-Lqu file facts: 6 073 data rows, ASCII, CRLF line endings, every field quoted except GROUP_ID. GROUP_IDs are
contiguous and unique across the file (1–695), and each group occupies a contiguous ID block.

**To use it, pivot** on `(VARIABLE_GROUP, GROUP_ID)` to get one record per measurement:

```python
import csv, collections
recs = collections.defaultdict(dict)
for r in csv.DictReader(open("ICOSETC_FR-Lqu_ANCILLARY_INTERIM_L2.csv", encoding="utf-8")):
    recs[(r["VARIABLE_GROUP"], int(r["GROUP_ID"]))][r["VARIABLE"]] = r["DATAVALUE"]
# polars: df.pivot(on="VARIABLE", index=["VARIABLE_GROUP", "GROUP_ID"], values="DATAVALUE")
```

Rules common to all groups:
- **Each statistic is its own instance.** A mean and its SD are two GROUP_IDs with identical metadata except `*_STATISTIC`.
  To pair them, join on group, date, approach and veg type/status.
- `*_STATISTIC` values come from `LIST(STATISTIC)`: Minimum, 1st/5th/10th/25th Percentile, Median - 50th Percentile, 75th/90th/95th/99th
  Percentile, Maximum, Mean, Standard Deviation, Measurement Uncertainty, Single observation.
- `*_STATISTIC_METHOD` comes from `LIST(STATISTIC_METHOD)`: Aggregate of individual observations, Aggregate of sample aggregates, Expert estimate.
- `*_STATISTIC_NUMBER` is the number of plots or samples behind the statistic.
- `*_APPROACH` is free text, but it often carries **meaning that isn't in any other field** (see BIOMASS).
- Dates are `*_DATE` (single day) or `*_DATE_START`/`*_DATE_END` (campaign). Precision is YYYY to YYYYMMDDHHMM. Read both forms.
- Optional variables are simply absent from an instance. There are no empty-string placeholders.

## 2. Groups in the FR-Lqu file

| Group | Instances | Rows | Dates | What it is |
|---|---|---|---|---|
| `GRP_BIOMASS` | 348 | 3 190 | 29 campaigns, 2019-04-17 → 2025-11-18 | Aboveground biomass by functional type and status |
| `GRP_HEIGHTC` | 140 | 840 | 28 campaigns, 2019-05-27 → 2025-11-18 | Canopy height distribution |
| `GRP_LAI` | 48 | 432 | 24 campaigns, 2019-04-17 → 2025-11-18 | Leaf area index (AccuPAR ceptometer) |
| `GRP_SPP` | 127 | 1 035 | 6 surveys, 2020 → 2025 (June) | Species occurrence frequency |
| `GRP_VEG_CHEM` | 32 | 576 | 1 campaign, 2022-06-18 | Foliar nutrient chemistry and LMA for 4 dominant species |

Other stations' ANCILLARY files can also contain soil groups (`GRP_SOIL_*`), tree/forest groups (`GRP_TREE`, DBH,
litter, AGB…) and others. The variable list covers them all.

---

### 2.1 `GRP_BIOMASS`: aboveground biomass

| Variable | Unit / vocab | FR-Lqu values |
|---|---|---|
| `BIOMASS` | per `BIOMASS_UNIT` | 0 → 0.213 (means) |
| `BIOMASS_UNIT` | `LIST(UNIT_BIOMASS)`: `kgDM m-2`, `gC m-2` | always `kgDM m-2` (dry matter) |
| `BIOMASS_ORGAN` | `LIST(BIOM_ORGAN)` | always `total AG` (the vocab spells it `Total AG`, so match case-insensitively) |
| `BIOMASS_VEG_TYPE` | `LIST(VEGTYPE)`, **not in BIF_Ancillary_Variables.csv** | `Grass / Graminoid`, `Herb / Forb`, or absent |
| `BIOMASS_VEG_STATUS` | `LIST(VEG_STATUS)`: Alive / Dead | Alive, Dead, or absent |
| `BIOMASS_STATISTIC` | STATISTIC | Mean, Standard Deviation |
| `BIOMASS_STATISTIC_METHOD` / `_NUMBER` | | Aggregate of individual observations / 10, 50, 20, 60 |
| `BIOMASS_APPROACH` | free text | 6 distinct texts (below) |
| `BIOMASS_DATE` | YYYYMMDD | 3–5 campaigns per year |

Each campaign date has **6 fractions × (Mean, SD) = 12 instances**. The fraction is identified by
`BIOMASS_APPROACH`, **not** by VEG_TYPE/STATUS, because legumes and non-legume forbs are both `Herb / Forb, Alive`:

| Fraction (from APPROACH text) | VEG_TYPE | VEG_STATUS | N | Method |
|---|---|---|---|---|
| Green biomass, **Graminoids** | Grass / Graminoid | Alive | 10 (50 on 2022-06-20) | Destructive clipping |
| Green biomass, **Leguminosae** | Herb / Forb | Alive | 10 (50) | Destructive clipping |
| Green biomass, **Non-leguminous forbs** | Herb / Forb | Alive | 10 (50) | Destructive clipping |
| **Non-green** (dead) biomass, all vegetation | – | Dead | 10 (50) | Destructive clipping |
| Biomass, **all vegetation** (green + non-green) | – | – | 10 (50) | Destructive clipping |
| **Total AGB, double sampling** from bulk sward height | – | – | 60 (20 on 2019-04-17) | Plate-meter height at all points, calibrated against the clipped subset |

- The four clipped fractions add up to the "all vegetation" value. For example, on 2019-04-17: 0.0332 + 0.0001 + 0.0013 + 0.0191 = 0.0537 vs 0.0536.
- Every approach text says *"Not corrected for the biomass in the stubble below sample cutting height"*. Vegetation is clipped to a
  station-specific stubble height a few cm above ground, so these values **underestimate total AGB**.
- Double-sampling design (grassland instruction): bulk height is measured with a plate meter at 60 points, destructive
  sampling happens at a subset of N points, and the ETC derives site means from the height→AGB regression.
- To convert to gC m-2 you need a carbon fraction. VEG_CHEM_CONC_C for this site is about 456–462 gC kg-1 (i.e. ×0.46).

### 2.2 `GRP_HEIGHTC`: canopy height

| Variable | Unit | FR-Lqu values |
|---|---|---|
| `HEIGHTC` | m | means 0.038 → 0.19 m. Extreme values up to 0.635 |
| `HEIGHTC_STATISTIC` | STATISTIC | **5 per date**: Mean, Standard Deviation, 90th Percentile, Minimum, Maximum |
| `HEIGHTC_STATISTIC_NUMBER` | | 10 (50 on 2022-06-20) |
| `HEIGHTC_APPROACH` | free text | Measured with a pasture ruler in N plots |
| `HEIGHTC_DATE` | YYYYMMDD | 28 dates |

Measured at the same N points as the destructive biomass and LAI sampling.

### 2.3 `GRP_LAI`: leaf area index

| Variable | Unit / vocab | FR-Lqu values |
|---|---|---|
| `LAI` | m2 m-2 | means 0.035 → 1.49 |
| `LAI_TYPE` | `LIST(LAI_TYPE)`: LAI, PAI, GAI | `LAI` |
| `LAI_CANOPY_TYPE` | Total / Overstory / Understory | `Total` (non-forest) |
| `LAI_METHOD` | `LIST(LAI_METHOD)`: ACCUPAR, SUNSCAN, Direct, LAI_2000/2200, Hemispherical photo… | `ACCUPAR` (AccuPAR LP-80 ceptometer) |
| `LAI_STATISTIC` / `_NUMBER` | | Mean + SD. N = 60 (58/59 when some points failed, 20 on 2019-04-17) |
| `LAI_APPROACH`, `LAI_DATE` | | 2–5 dates per year |

The series shows the grazing/cutting cycle clearly: for example 2023 goes 0.64 (May) → 1.29 (Jun) → 1.49 (Jul) → 0.39 (Sep).
The grassland instruction allows the ceptometer in place of destructive GAI, provided a direct GAI check is done once per season.

### 2.4 `GRP_SPP`: species composition

| Variable | Unit / vocab | FR-Lqu values |
|---|---|---|
| `SPP_O` | Scientific name (Genus species Author) | 38 distinct taxa, 19–24 per survey |
| `SPP_O_PERC` | % | 1 → 78 |
| `SPP_PERC_UNIT` | `LIST(UNIT_SPP)`: % Number, % Mass, % Area, % Estimated Abundance | `% Number` |
| `SPP_O_PERC_STATISTIC` | STATISTIC | `Single observation` |
| `SPP_O_STATISTIC_METHOD` / `SPP_O_STATISTIC_NUMBER` | **not in BIF_Ancillary_Variables.csv** (the template names them `SPP_O_PERC_STATISTIC_*`) | Aggregate of individual observations / 100 |
| `SPP_APPROACH` | free text | "percentage of plots where the species is observed. N plots were visited" |
| `SPP_DATE`, or `SPP_DATE_START` + `SPP_DATE_END` | | yearly in June. 2021 is a campaign range (20210621–20210630) |

**SPP_O_PERC here is occurrence frequency** (the % of 100 plots containing the species). It is **not cover**, so values don't sum to 100.
Dominant species are *Agrostis capillaris* (39–78%), *Lolium perenne* (43–71%), *Dactylis glomerata* (22–38%),
*Poa pratensis* (38→14%, declining) and *Festuca rubra* (12–37%). *Trifolium repens* rose from 1% (2020) to 14–26% (2022–25).
"Overstory" (`SPP_O`) is used for all grassland species. There is no understory split.

### 2.5 `GRP_VEG_CHEM`: foliar chemistry

These values come from ETC lab analysis of foliar samples collected under the foliar sampling/LMA instruction. That's why the variables don't
appear in the station VegCover template.

| Variable | Official unit | FR-Lqu means (4 species) |
|---|---|---|
| `VEG_CHEM_SPP` | Scientific name | Agrostis capillaris, Dactylis glomerata, Lolium perenne, Trifolium repens |
| `VEG_CHEM_ORGAN` | `LIST(ORGAN)` | Leaves |
| `VEG_CHEM_CONC_C` | gC kg-1 | 456–462 |
| `VEG_CHEM_CONC_N` | gN kg-1 | 21.7–26.2 |
| `VEG_CHEM_CONC_P` | gP kg-1 | 2.5–3.0 |
| `VEG_CHEM_CONC_K` | gK kg-1 | 23.8–26.6 |
| `VEG_CHEM_CONC_CA` | gCa kg-1 | 3.3–3.8 |
| `VEG_CHEM_CONC_MG` | gMg kg-1 | 1.3–1.5 |
| `VEG_CHEM_CONC_FE` | mgFe kg-1 | 140–189 |
| `VEG_CHEM_CONC_MN` | mgMn kg-1 | 280–328 |
| `VEG_CHEM_CONC_CU` | mgCu kg-1 | 3.7–4.5 |
| `VEG_CHEM_CONC_ZN` | mgZn kg-1 | 42.5–46.6 |
| `VEG_CHEM_LMA` | officially `g cm-1` (**probably a typo for g cm-2**) | 0.0028–0.0044 (= 28–44 g m-2, typical for grass leaves) |
| `VEG_CHEM_DRYRATIO` | % (dry mass at 103 °C ÷ dry mass at 65 °C) | 94.4–94.8 |
| `VEG_CHEM_STATISTIC` | STATISTIC | **8 per species**: Mean, SD, Min, 5th, 25th, 75th, 95th Percentile, Max |
| `VEG_CHEM_STATISTIC_NUMBER` | | 7, 10, 11, 2 samples (Agrostis, Dactylis, Lolium, Trifolium) |
| `VEG_CHEM_DATE` | | 20220618 (single campaign) |

All concentrations are on a 65 °C dry-mass basis. In this file one instance carries **all** analytes for one
species × statistic. Statistics are computed per analyte, so a "Minimum" row isn't one physical sample.

---

## 3. Gotchas

1. **Everything is a string.** Cast numbers yourself. Values like `9.89922300786116e-05` use scientific notation, and `0` is real (no legumes).
2. **Biomass fractions are told apart only by `BIOMASS_APPROACH`.** Classify on keywords in the text (Graminoids, Leguminosae,
   Non-Leguminous, non-green, double sampling, otherwise all-vegetation). One text has a double space (`Mean  biomass`).
3. **Means and SDs are separate instances.** Pair them on (date, approach/species, veg type/status), not on GROUP_ID adjacency,
   even though here they happen to sit next to each other.
4. **N changes across dates** (e.g. 2022-06-20 used 50 clipped points, and 2019-04-17 used 20 plate-meter/ceptometer points). Use `*_STATISTIC_NUMBER`
   for standard errors.
5. **Variables missing from the official dictionary:** `BIOMASS_VEG_TYPE`, `SPP_O_STATISTIC_METHOD` and `SPP_O_STATISTIC_NUMBER` appear in the
   export but not in `BIF_Ancillary_Variables.csv`. Treat VEG_TYPE as `LIST(VEGTYPE)`.
6. **Vocabulary case drift:** `total AG` vs vocab `Total AG`.
7. **The encoding is mixed:** the export is ASCII, but `BIF_Ancillary_Variables.csv` is ISO-8859-1 (`°C`). Open it with `encoding="latin-1"`.
8. **Interim vs final:** `_INTERIM_` files are later replaced by the next full release, and values may be revised. Check `latestVersion` on CP.
9. **The ANCILLARY file has no sensor or plot IDs.** Values are site-level aggregates. Plot-level raw data are not published.
