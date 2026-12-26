#!/bin/bash
apt-get install -y -qq python3-yaml >/dev/null 2>&1
python3 -c "import sys,yaml; yaml.safe_load(open(sys.argv[1])); print('YAML_OK')" "$1"
