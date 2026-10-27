#!/bin/zsh
# Grok full-rep clip + bake + contact sheet for every id in reps.json (or the ids given)
# that has no build/ai-anim/<id>/full.grok.mp4 yet. Sheets go to build/grok-sheets/.
cd "${0:A:h}/../../.."
PY=~/.venvs/gymart/bin/python
G=tools/art/grok
ids=("$@"); (( $#ids )) || ids=(${(f)"$($PY -c "import json;print('\n'.join(json.load(open('$G/reps.json'))))")"})
mkdir -p build/grok-sheets
for ex in $ids; do
  [[ -f build/ai-anim/$ex/full.grok.mp4 ]] && continue
  mkdir -p build/ai-anim/$ex
  echo "=== $ex $(date +%T)"
  $PY $G/full_clip.py $ex || { echo "FAIL $ex"; continue; }
  $PY $G/bake_full.py $ex build/ai-anim/$ex/full.grok.mp4
  $PY $G/clip_sheet.py $ex 1 build/ai-anim/$ex/full.grok.mp4 build/grok-sheets/$ex.jpg
done
echo ALLDONE
