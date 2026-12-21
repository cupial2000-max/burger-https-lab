set -eu
umask 077
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out /tmp/other.key
sh /tools/check-key.sh /tls/server.crt /tmp/other.key
