set -eu
umask 077

if [ ! -f /ca/ca.crt ]
then
    openssl req -x509 -newkey rsa:2048 -noenc -sha256 -days 365 -keyout /ca/ca.key -out /ca/ca.crt -subj /CN=Burger-Lab-CA -addext basicConstraints=critical,CA:TRUE -addext keyUsage=critical,keyCertSign,cRLSign
fi

if [ "${RENEW_CERT:-false}" = true ] || [ ! -f /tls/server.crt ]
then
    openssl req -new -newkey rsa:2048 -noenc -keyout /tls/server.key -out /tls/server.csr -subj /CN=burger-https
    openssl x509 -req -in /tls/server.csr -CA /ca/ca.crt -CAkey /ca/ca.key -CAcreateserial -out /tls/server.crt -days 30 -sha256 -extfile /tools/server.ext
fi

cp /ca/ca.crt /tls/ca.crt
chmod 644 /tls/server.crt /tls/ca.crt
openssl x509 -in /ca/ca.crt -noout -fingerprint -sha256
openssl x509 -in /tls/server.crt -noout -serial -issuer -dates
