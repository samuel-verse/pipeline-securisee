#!/usr/bin/env bash
# "start" rend un numéro, "report" rend un statut.
case "$1" in
  start) rm -f /tmp/tours; echo '{"result":{"id":"JOB-001"}}' ;;
  report) n=$(( $(cat /tmp/tours 2>/dev/null || echo 0) + 1 )); echo "$n" > /tmp/tours
          if [ "$n" -lt 3 ]; then s=InProgress
          elif grep -rq "ERREUR" delta; then s=Failed
          else s=Succeeded; fi
          echo "{\"result\":{\"status\":\"$s\"}}" ;;
esac