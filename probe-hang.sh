#!/bin/bash
# Repeat the standalone format tests; when a run hangs, record what each process does.
export NODE_ENV=production TEST_STANDALONE=1 NODE_OPTIONS="--report-on-signal --report-directory=$PWD/rep"
mkdir -p rep; ls dist/prettier | head -5
for i in $(seq 1 18); do
  s=$(date +%s); node node_modules/jest/bin/jest.js > out.txt 2>&1 < /dev/null & p=$!
  while kill -0 $p 2>/dev/null; do sleep 3
    if [ $(( $(date +%s)-s )) -gt 400 ]; then
      echo "HUNG run $i"; ps -axo pid,ppid,etime,time,stat,%cpu,rss,command | grep node | grep -v grep | cut -c1-200
      for q in $(pgrep -P $p) $p; do echo "=== sample $q"; sample $q 2 -file s.txt >/dev/null 2>&1; sed -n '/Call graph/,/Binary Images/p' s.txt | cut -c1-260 | head -260; done
      for q in $(pgrep -P $p) $p; do kill -USR2 $q; done; sleep 8
      for f in rep/*.json; do echo "=== report $f"; node -e 'const r=JSON.parse(require("fs").readFileSync(process.argv[1]));console.log(r.header.processId,r.javascriptStack,r.javascriptHeap.usedMemory>>20,JSON.stringify(r.libuv.filter(u=>u.is_active&&u.type!=="loop")))' $f; done
      echo "last:"; tail -5 out.txt; vm_stat | head -8; exit 1
    fi
  done
  wait $p; echo "run $i exit $? $(( $(date +%s)-s ))s"
done
