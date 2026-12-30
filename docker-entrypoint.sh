#!/bin/sh
# Apply database migrations, then hand over to the container command
# (gunicorn by default). Fine for local/compose use; in Kubernetes this
# becomes a separate Job/init step instead of running in every replica.
set -e
python manage.py migrate --noinput
exec "$@"
