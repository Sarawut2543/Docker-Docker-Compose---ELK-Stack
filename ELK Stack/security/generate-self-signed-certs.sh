#!/usr/bin/env bash
# generate-self-signed-certs.sh
# Creates a small CA and certificates for Elasticsearch, Logstash (beats), and Kibana for local/dev use.
# Requirements: openssl (Linux/macOS/WSL)
# Output: ./security/certs/

set -euo pipefail
OUT_DIR="$(pwd)/security/certs"
mkdir -p "$OUT_DIR"
cd "$OUT_DIR"

echo "Generating CA key and cert..."
openssl genrsa -out ca.key 4096
openssl req -x509 -new -nodes -key ca.key -sha256 -days 3650 -subj "/CN=ELK-Local-CA" -out ca.crt

# Helper function to generate server certs
generate_cert() {
  NAME=$1
  echo "Generating certificate for $NAME"
  openssl genrsa -out ${NAME}.key 4096
  openssl req -new -key ${NAME}.key -subj "/CN=${NAME}" -out ${NAME}.csr
  cat > ${NAME}_v3.ext <<EOF
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment
extendedKeyUsage = serverAuth, clientAuth
subjectAltName = @alt_names
[alt_names]
DNS.1 = ${NAME}
DNS.2 = localhost
IP.1 = 127.0.0.1
EOF
  openssl x509 -req -in ${NAME}.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out ${NAME}.crt -days 3650 -sha256 -extfile ${NAME}_v3.ext
  rm ${NAME}.csr ${NAME}_v3.ext
}

generate_cert elasticsearch
generate_cert logstash
generate_cert kibana

echo "Certificates generated in: $OUT_DIR"
ls -la "$OUT_DIR"

echo "Note: These are self-signed certs for local/dev only. Do NOT use in production."
