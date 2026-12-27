#!/bin/sh
# A certificate chain like a real one: root -> intermediate -> shop.test
set -e
cd /work/certs
openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj "/CN=Lab Root CA" -keyout root.key -out root.crt \
  -addext basicConstraints=critical,CA:TRUE -addext keyUsage=critical,keyCertSign
openssl req -newkey rsa:2048 -nodes -subj "/CN=Lab Intermediate CA" -keyout intermediate.key -out intermediate.csr
printf 'basicConstraints=critical,CA:TRUE\nkeyUsage=critical,keyCertSign\n' >ca.ext
openssl x509 -req -in intermediate.csr -CA root.crt -CAkey root.key -days 30 -extfile ca.ext -out intermediate.crt
openssl req -newkey rsa:2048 -nodes -subj "/CN=shop.test" -keyout server.key -out server.csr
printf 'subjectAltName=DNS:shop.test\n' >server.ext
openssl x509 -req -in server.csr -CA intermediate.crt -CAkey intermediate.key -days 30 -extfile server.ext -out server.crt
rm -f ./*.csr ./*.ext root.key intermediate.key
