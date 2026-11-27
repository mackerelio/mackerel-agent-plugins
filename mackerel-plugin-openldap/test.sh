#!/bin/sh

prog=$(basename $0)
if ! [ -S /var/run/docker.sock ]
then
	echo "$prog: there are no running docker" >&2
	exit 2
fi

cd $(dirname $0)
PATH=$(pwd):$PATH
plugin=$(basename $(pwd))
if ! which $plugin >/dev/null
then
	echo "$prog: $plugin is not installed" >&2
	exit 2
fi

docker run --name test-$plugin -p 389:3890 -d \
    -e 'OPENLDAP_BOOTSTRAP_MONITOR=true' \
    -e 'OPENLDAP_BOOTSTRAP_MONITOR_READONLY=true' \
	-e 'OPENLDAP_BOOTSTRAP_MONITOR_READONLY_PASSWORD_HASHED={SSHA}pwokdQvwXE4qAnV5TRQ4/UZU8gBLOUF1' \
	osixia/openldap:latest
trap 'docker stop test-$plugin; docker rm test-$plugin; exit' EXIT
sleep 10

base_dn='dc=example,dc=org'
exec $plugin -bind "cn=readonly-monitor,$base_dn" -pw passpass
