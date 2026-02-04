#!/usr/bin/env bash
set -euo pipefail
: "${PAPER_JAR:=paper.jar}"
: "${PAPER_DOWNLOAD_URL:-}"
: "${MEMORY:=1024M}"
: "${JVM_OPTS:=-XX:+UseG1GC}"

# ensure directory exists and writable
mkdir -p /data /data/plugins
chown -R "$(id -u):$(id -g)" /data || true
cd /data

# optionally download jar if missing and URL provided
if [ ! -f "${PAPER_JAR}" ] && [ -n "${PAPER_DOWNLOAD_URL:-}" ]; then
  echo "Downloading Paper jar from: ${PAPER_DOWNLOAD_URL}"
  curl -fsSL "${PAPER_DOWNLOAD_URL}" -o "${PAPER_JAR}"
fi

# enforce eula explicitly if EULA=TRUE
if [ "${EULA:-FALSE}" = "TRUE" ]; then
  # use append or set, but prefer explicit single-line
  printf '%s\n' "eula=true" > eula.txt
fi

if [ ! -f "${PAPER_JAR}" ]; then
  echo "ERROR: missing ${PAPER_JAR} in /data; set PAPER_DOWNLOAD_URL or add the jar to the volume" >&2
  exit 1
fi

# exec java as PID 1 so signals are forwarded correctly
exec java ${JVM_OPTS} -Xms128M -Xmx${MEMORY} -jar "${PAPER_JAR}" nogui
