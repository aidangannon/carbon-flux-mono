#!/usr/bin/env bash
# Re-fetches ICOS schema/version metadata and diffs it against the snapshots in this folder.
#   ./check_updates.sh             -> show diffs (exit 1 if anything changed)
#   ./check_updates.sh --snapshot  -> overwrite snapshots with the current state
set -euo pipefail
cd "$(dirname "$0")"

SPARQL=https://meta.icos-cp.eu/sparql
Q=carbon_portal/sparql_queries
SNAP=snapshots
mkdir -p "$SNAP"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

sparql() { curl -sSf -m 120 -H "Accept: text/csv" --data-urlencode "query@$1" "$SPARQL" | sort; }

# Carbon Portal: data types, column schemas, documentation objects
sparql "$Q/list_etc_object_specs.rq"          > "$tmp/etc_data_object_specs.csv"
sparql "$Q/list_etc_dataset_columns.rq"       > "$tmp/etc_dataset_columns.csv"
sparql "$Q/latest_etc_spec_documentation.rq"  > "$tmp/etc_spec_documentation.csv"

# BIF dictionaries (not attached to a spec, so tracked by latestVersion)
for id in GbvksWIH5zCFUkZhJiKqmeRB ORTfUb0CRBGRUtFzlyv0GH1u 6yjgj5X0hkj_wYr7l3fyn5LP 6Pl6oDDXJtHQESQcaN2PXSRJ F4niR0vSsBMA1Yld_fv1a4d7 Cb5Ru541EZlbXZN2nMqZWreT; do
  curl -sSfL -m 60 -H "Accept: application/json" "https://meta.icos-cp.eu/objects/$id" \
    | python3 -I -c 'import json, sys; d = json.load(sys.stdin); print(sys.argv[1], d["fileName"], d.get("latestVersion", ""))' "$id"
done > "$tmp/bif_dictionary_versions.txt"

# ETC: "Current version" of every instruction document, and BADM template filenames
strip_html() { python3 -I -c '
import html, re, sys
t = sys.stdin.read()
t = re.sub(r"(?s)<script.*?</script>|<style.*?</style>", "", t)
print(re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", t))))'; }

curl -sSfL -m 60 -A "Mozilla/5.0" https://www.icos-etc.eu/icos/documents/instructions | python3 -I -c '
import re, sys
t = re.sub(r"<[^>]+>", " ", re.sub(r"<a [^>]*href=\"/icos/documents/instructions/([a-z0-9]+)\"[^>]*>", r" SLUG:\1 ", sys.stdin.read()))
for slug, version in sorted(set(re.findall(r"SLUG:([a-z0-9]+)[^0-9]*?((?:19|20)[0-9]{6})", t))):
    print(f"{slug}\t{version}")' > "$tmp/etc_instruction_versions.txt"
curl -sSfL -m 60 -A "Mozilla/5.0" https://www.icos-etc.eu/icos/documents/templates | strip_html \
  | grep -oE '(ASS)?ICOSBADM_[A-Za-z_]+_[0-9]{8}' | sort -u > "$tmp/etc_badm_templates.txt"

for f in "$tmp"/*; do
  [[ -s "$f" && $(wc -l < "$f") -gt 1 ]] || { echo "ERROR: empty result for $(basename "$f") (fetch failed?) - aborting" >&2; exit 2; }
done

changed=0
for f in "$tmp"/*; do
  name=$(basename "$f")
  if [[ "${1:-}" == "--snapshot" ]]; then
    cp "$f" "$SNAP/$name"; echo "snapshot: $SNAP/$name"
  elif [[ ! -f "$SNAP/$name" ]]; then
    echo "no snapshot for $name (run with --snapshot)"; changed=1
  elif ! diff -u "$SNAP/$name" "$f" > "$tmp/$name.diff"; then
    echo "=== CHANGED: $name"; cat "$tmp/$name.diff"; changed=1
  else
    echo "unchanged: $name"
  fi
done
exit $changed
