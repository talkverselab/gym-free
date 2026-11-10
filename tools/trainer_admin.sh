#!/bin/bash
# 트레이너 관리(승인·숨김·자격증 확인) — 앱에는 관리자 화면이 없어서 D1 에 직접 쓴다.
#   tools/trainer_admin.sh list                 등록된 트레이너 전부(상태·후기 수)
#   tools/trainer_admin.sh approve <user_id>    검토 중 → 활동(목록에 나타남)
#   tools/trainer_admin.sh hide <user_id>       목록에서 내림
#   tools/trainer_admin.sh pending <user_id>    다시 검토 중으로
#   tools/trainer_admin.sh requests             연결 요청·계약 전부
set -euo pipefail
cd "$(dirname "$0")/../cloudflare"
q() { npx wrangler d1 execute gymfree-db --remote --json --command "$1" \
        | python3 -c "import sys,json
for r in json.load(sys.stdin)[0]['results']: print(r)"; }
id="${2:-}"
[[ -z "$id" || "$id" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "user_id 형식이 이상합니다"; exit 1; }
set_status() { [[ -n "$id" ]] || { echo "user_id 가 필요합니다"; exit 1; }
  q "update trainers set status='$1', updated_at=strftime('%Y-%m-%dT%H:%M:%fZ','now') where user_id='$id' returning user_id, display_name, status"; }
case "${1:-list}" in
  list) q "select t.user_id, t.display_name, t.status, t.tier,
             (select count(*) from reviews r where r.trainer_id=t.user_id) reviews,
             (select count(*) from reviews r where r.trainer_id=t.user_id and r.thumb=-2) two_down,
             (select count(*) from trainer_photos p where p.trainer_id=t.user_id) photos,
             (select count(*) from trainer_plans p where p.trainer_id=t.user_id) plans, t.created_at
           from trainers t order by t.created_at desc" ;;
  approve) set_status active ;;
  hide)    set_status hidden ;;
  pending) set_status pending ;;
  requests) q "select id, trainer_id, customer_id, plan_title, price_krw, status, created_at from contracts order by id desc limit 100" ;;
  *) sed -n 2,8p "$0" ;;
esac
