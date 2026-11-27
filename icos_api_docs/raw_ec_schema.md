# ICOS ETC Eddy Flux Raw ASCII — schema reference

Data type (CP object spec): `http://meta.icos-cp.eu/resources/cpmeta/etcEddyFluxRawSeriesCsv`
("ICOS ETC Eddy Flux Raw ASCII daily archive", data level 0, format `etcRawTimeSerMultiZip`).

**Authoritative source:** *ICOS Ecosystem Instructions for Eddy Covariance Turbulent Flux Raw Data
Format*, v20180810 → `etc_format_docs/Instructions_ECO_Fileformat_EC_20180810.pdf`
(text: `text_extracts/Instructions_ECO_Fileformat_EC_20180810.txt`). ETC said on 2026-11-16 that this is still the
current version and that later LI-COR manual updates haven't changed the ICOS file structure
(`email/etc_reply_2026-11-16.txt`).

Instruments covered: Gill **HS-50 / HS-100** sonic anemometer and LI-COR **LI-7200 / LI-7200RS** IRGA.
The **SmartFlux 2** writes the ICOS CSV, and the ETC does **not** edit raw files. The SmartFlux sends an MD5, and
the ETC recomputes it on receipt and drops the file if the two don't match.

---

## 1. Archive and file layout

| Level | Name pattern | Notes |
|---|---|---|
| Daily archive (CP object) | `CC-###_EC_YYYYMMDD_LLN_FFN.zip` e.g. `FR-Lqu_EC_20261111_L10_F01.zip` | ~130 MB. CP acquisition interval runs **23:00Z → 23:00Z** (UTC). |
| Inside | 48 × half-hourly `.zip`, one CSV each | Not formally documented. ETC said they'll work with CP on documenting it. |
| Half-hour file | `CC-###_EC_YYYYMMDDHHMM_LLN_FFN.csv` | `HHMM` = **end** of the half-hour. The last file of a day is `0000` of the next day. |
| External header | `CC-###_ECHEADER_YYYYMMDDHHMM_LLN_FFN.csv` | One line of quoted column names. Timestamp is the first file it applies to. Sent to ETC PI area and **not available to users** (as of 2026-11). |
| Sonic heating flag | `CC-###_SAHEAT_YYYYMMDD_LLN_FFN.csv\|txt` | CP spec `etcSaheatFlagFile`. CSV: 1440 rows `YYYYMMDDHHMM,0/1`. TXT: `START,…` / `END,…` lines. No header. |

`CC-###` = station code (case sensitive), `LN` = 2-digit logger number, `FN` = 2-digit file number.
Extensions: `.csv` (ASCII), `.zip` (compressed ASCII), `.bin` (binary), `.dat` (either).
An incomplete file still carries the timestamp of the expected half-hour end. If two files exist for one
half-hour, only the one with the expected timestamp is used.

## 2. ASCII format rules

- Comma-separated, CRLF line endings, `.` decimal mark, header fields in double quotes.
- Rows per file: **18 000** at 10 Hz or **36 000** at 20 Hz. Missing records still appear as rows of missing values with a timestamp.
- `TIMESTAMP` is in the **first column**, `YYYYMMDDHHMMSS.SS`, numeric or quoted string.
  - It starts at `…00.10` (10 Hz) or `…00.05` (20 Hz) and ends at `…3000.00` / `…0000.00`.
  - It is **Local Standard Time, no DST**. For FR-Lqu that's UTC+1. ETC confirmed TIMESTAMP is always LST, while CP metadata is always UTC.
- Missing values: `-9999` (no decimals), `NaN`, or `"NaN"`.
- Column order doesn't matter. Columns outside Tables 1a/1b are stored but ignored in ETC processing.
- Number of digits must match the sensor resolution.

## 3. Binary format rules (`etcEddyFluxRawSeriesBin`)

- Data types: `U_LONG` (timestamp) and `IEEE_4` (float32). No other types are allowed.
- Timestamp is split into `TIMESTAMP_DLSS` (seconds since epoch) and `TIMESTAMP_DLNS` (nanoseconds). The epoch and time zone are recorded in BADM.
- Missing values: IEEE-754 NaN/Inf.
- The external header has 2 lines: names, then types. Campbell TOB1 files are compliant.

## 4. Table 1a — MANDATORY variables

LI-7200 names are from the manual (2nd printing, Oct 2016). The first is the GUI label and the second is the
configuration-grammar `Outputs` label.

| ICOS label | Sensor-manual name | Units | Description |
|---|---|---|---|
| TIMESTAMP | – | date | `YYYYMMDDHHMMSS.ss` (ASCII only) |
| TIMESTAMP_DLSS | – | s | Seconds since epoch (binary only) |
| TIMESTAMP_DLNS | – | ns | Nanoseconds within second (binary only) |
| U | Wc1 (UVW) | m s-1 | First horizontal wind component (x) |
| V | Wc2 (UVW) | m s-1 | Second horizontal wind component (y) |
| W | Wc3 | m s-1 | Vertical wind component (z) |
| T_SONIC | C | K | Sonic temperature |
| SA_DIAG_TYPE | StaA | – | Status address (see §6) |
| SA_DIAG_VALUE | StaD | hex | Status data for that address (see §6) |
| CO2_CONC | CO2 (mmol/m3) / CO2D | mmolCO2 m-3 | CO2 concentration density |
| H2O_CONC | H2O (mmol/m3) / H2OD | mmolH2O m-3 | H2O concentration density |
| CO2_POW_SAM | CO2 Sample / CO2AW | – | CO2 raw power, sample wavelength |
| H2O_POW_SAM | H2O Sample / H2OAW | – | H2O raw power, sample wavelength |
| CO2_POW_REF | CO2 Reference / CO2AWO | – | CO2 raw power, reference wavelength |
| H2O_POW_REF | H2O Reference / H2OAWO | – | H2O raw power, reference wavelength |
| CO2 | CO2 (umol/mol) / CO2MF | umolCO2 mol-1 | CO2 mole fraction (humid air) |
| H2O | H2O (mmol/mol) / H2OMF | mmolH2O mol-1 | H2O mole fraction (humid air) |
| CO2_DRY | CO2 dry / CO2MFd | umolCO2 mol-1 | CO2 dry mole fraction |
| H2O_DRY | H2O dry / H2OMFd | mmolH2O mol-1 | H2O dry mole fraction |
| T_CELL | Cell Temperature / AvgTemp | °C | Measurement cell temperature |
| T_CELL_IN | Temperature In / TempIn | °C | Cell inlet temperature |
| T_CELL_OUT | Temperature Out / TempOut | °C | Cell outlet temperature |
| PRESS_CELL | Total Pressure / Pres | kPa | Cell pressure |
| PRESS_DELTA | Head Pressure / Dpres | kPa | Cell minus box pressure |
| FLOW_PRESS | Flow Pressure / FlowPressure | kPa | Sampling-line flow pressure |
| FLOW_VOLRATE | Flow Rate (lpm) / VolFlowRate | L min-1 | Sampling-line volume flow rate |
| GA_DIAG_CODE | Diagnostic value / DiagVal | – | LI-COR diagnostic word, raw (see §7) |
| GA_TUBE_HEAT | (not in manual) | W | Intake tube heating power |
| GA_TUBE_HEAT_V | (not in manual) | V | Intake tube heating voltage |

With an external pump instead of the LI-COR flow module, the FLOW_* variables may be logged at 1–20 s in a
separate file, if agreed with ETC.

## 5. Table 1b — OPTIONAL variables

| ICOS label | Sensor-manual name | Units | Description |
|---|---|---|---|
| WS | Wc2 (Polar) | m s-1 | Wind speed |
| WD | Wc1 (Polar, POLARWRAP 360) | deg | Wind direction 0–360 |
| WD_H | Wc1 (Polar, POLARWRAP 540) | deg | Wind direction with hysteresis 0–540 |
| W_AX1 / W_AX2 / W_AX3 | Wc1/2/3 (Axis speeds) | m s-1 | Wind along sonic axes 1/2/3 |
| SA_CHKSUM | Cc | – | Sonic transmission checksum |
| T_ABS | T | K | PRT absolute temperature |
| CO2_MASS | CO2 (mg/m3) / CO2MG | mgCO2 m-3 | CO2 mass density |
| H2O_MASS | H2O (g/m3) / H2OG | gH2O m-3 | H2O mass density |
| CO2_ABS | CO2 Absorptance / CO2Raw | – | CO2 absorptance |
| H2O_ABS | H2O Absorptance / H2ORaw | – | H2O absorptance |
| FLOW_STDRATE | Flow Rate (slpm) / MeasFlowRate | L min-1 | Standardised flow rate |
| T_DEW | Dew Point / DewPt | °C | Dew point |
| T_GA | Block Temperature / Temp | °C | Analyser block temperature |
| PRESS_BOX | Box Pressure / Apres | kPa | Electronics box pressure |
| FLOW_PUMPDRIVE | Flow Drive / FlowDrive | % | Pump drive |
| CO2_STR / H2O_STR | CO2SS / H2OSS | – | Signal strength |
| DELTA_STR | DeltaSS | – | Difference of the two signal strengths |
| GA_CHKSUM | checksum | – | Data-integrity checksum (see §7) |

## 6. SA_DIAG_TYPE / SA_DIAG_VALUE (Gill HS-50/HS-100)

Source: Gill doc **1199-PS-0035 Issue 1, March 2017**, §14.2, pp. 36–40
(`instrument_manuals/1199-PS-0035_HS50_and_HS100_Manual_Issue_1_11042017.pdf`). The ETC attached this
manual to its reply. In normal operation the address cycles through **01 → 10**, one per record. **00** replaces the next
address when there is an error. Values are 2 hex characters.

| Addr | Function | Decoding of SA_DIAG_VALUE bits |
|---|---|---|
| 00 | Error codes | b0/b1/b2 transducer pair 1/2/3 failed, b4 NVM error, b5 PRT failed |
| 01 | Anemometer config | b1 PRT fitted. b4: 0 = UVW (U on transducer axis 1), 1 = U'V'W' (U' along spar) |
| 02 | Output config 1 | b1-0 wind mode (00 UVW, 01 axis, 10 polar360, 11 polar540). b3-2 FSD ±10/20/30/60. b5-4 SOS report (off/SOS/K/°C). b7-6 PRT (off/K/°C) |
| 03 | Output config 2 | b2-0 number of analogue inputs enabled (0–6) |
| 04 | Error code history | b4 NVM error, b5 PRT failed (cleared on interactive mode) |
| 05 | Transducer gain | 2 bits per pair (b1-0, b3-2, b5-4): nominal / 50% / 90% / 100% |
| 06 | Anemometer type | b2-0: 000 single axis, 001 omni/asym, 010 three-axis horizontal |
| 07 | Inclinometer X MSB | Combine `07`+`08` into a 16-bit two's-complement value × 0.01 = X tilt in degrees |
| 08 | Inclinometer X LSB | |
| 09 | Inclinometer Y MSB | Combine `09`+`10` the same way = Y tilt in degrees |
| 10 | Inclinometer Y LSB | |

Example: X = `0301` → 769 × 0.01 = +7.69°. `F188` → −3704 × 0.01 = −37.04°. If no inclinometer is fitted,
07–10 aren't output. In the FR-Lqu sample file, 08 and 10 vary (LSBs) and 07 and 09 are constant (MSBs), which is consistent with this.

## 7. LI-COR fields: what the ETC says

- **GA_DIAG_CODE**: the raw LI-COR diagnostic word, passed through unchanged. "Will be converted by ETC" means
  the ETC interprets it during processing, and the result shows up in the L2 output files. 8191 = all flags OK (LI-7200 diagnostic word).
- **GA_CHKSUM**: little documentation in the LI-COR manual. ETC *assumes* it is the checksum of the
  record in the original `.ghg` file, copied as-is by the SmartFlux. **It can't be verified from the ICOS CSV.**
- For the definitions, see the LI-7200RS manual. It isn't stored here; see the README's "missing" section.

## 8. Mapping columns to instruments (BADM)

The ETC holds the mapping from logger/file/column to instrument in BADM (`GRP_FILE`, `GRP_LOGGER` and the EC/INST templates, see
`badm/templates/ICOSBADM_DataRec_20190620.xlsx`, `ICOSBADM_EC_20220805.xlsx`, `ICOSBADM_Instruments_20240119.xlsx`).
**This mapping is not exported to users yet** (ETC, 2026-11-16). The closest user-visible metadata is in the L2 archive:
`GRP_INST` (models and firmware), `GRP_INSTPAIR`, `GRP_INSTOM` and `GRP_VARINFO` (output variable → sensor).
