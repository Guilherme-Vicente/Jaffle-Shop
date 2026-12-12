#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

if [ ! -d ".venv" ]; then
  python3 -m venv .venv
fi
# shellcheck disable=SC1091
source .venv/bin/activate
pip install -r requirements.txt

export DBT_PROFILES_DIR=.
if [ ! -f "profiles.yml" ]; then
  cp profiles.yml.example profiles.yml
fi

dbt seed
dbt run
dbt test
echo "OK — projeto 1 rodou. Veja jaffle_shop.duckdb e rode 'dbt docs serve' para a documentação."
