#!/bin/bash
# 매뉴얼 전체 재생성: 캡처 → WebP → HTML → PDF → 검증   usage: bash build.sh <repoDir> <rawDir>
# 환경: MM_PW(playwright 경로) · MM_VENDOR(CDN 로컬 사본 폴더)
set -e; cd "$(dirname "$0")"; REPO="$1"; RAW="$2"; M="$REPO/manual"; rm -rf "$RAW"; mkdir -p "$RAW" "$M/images"
node capture_sup.js "$REPO" "$RAW" > "$RAW/_log.json"
node mm_save_capture.js "$REPO" "$RAW/sv" > "$RAW/_log_sv.json"   # MM-MANUAL v1.1 공통 절 그림(72 원본)
python3 - "$RAW" "$M" <<'PY'
import sys,glob,os,shutil
from PIL import Image
raw,M=sys.argv[1],sys.argv[2]
for f in sorted(glob.glob(raw+'/s*.png')): Image.open(f).convert('RGB').save(M+'/images/'+os.path.basename(f)[:-4]+'.webp',quality=82,method=6)
shutil.copy(raw+'/_marks.json',M+'/images/_marks.json'); shutil.copy(raw+'/_example.json',M+'/_tools/_example.json')
PY
python3 mm_save_section.py merge "$RAW/sv" "$M"   # 공통 절 그림 webp · _marks.json 합치기(위에서 _marks.json 을 통째로 덮으므로 그 뒤에)
MANUAL_DIR="$M" python3 gen_manual_sup.py
node pdf_sup.js "$M" SUPER_사용자매뉴얼_Ver-6.1.pdf "건축공사 상주감리 대가 산출기 사용자 매뉴얼 Ver-6.1"
node verify_sup_calc.js "$REPO"
python3 verify_manual.py "$REPO"
