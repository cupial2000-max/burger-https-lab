set -eu
certificate_public=$(openssl x509 -in "$1" -pubkey -noout)
key_public=$(openssl pkey -in "$2" -pubout)

if [ "$certificate_public" != "$key_public" ]
then
    echo 'BLAD: certyfikat i klucz nie pasuja do siebie'
    exit 1
fi

echo 'Certyfikat i klucz tworza pare'
