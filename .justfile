#!/usr/bin/env -S just --justfile

set quiet
set shell := ['bash', '-euo', 'pipefail', '-c']

# Top-level device configs: any root YAML that declares substitutions
device_files := `find . -maxdepth 1 -type f -name "*.yaml" ! -name "secrets.yaml" -exec grep -l "^substitutions:" {} \; | sort`

[private]
default:
    just -l

[doc('Lint all YAML files')]
lint:
    yamllint --strict .

[doc('Validate all ESPHome device configs')]
validate-all:
    for file in {{ replace(device_files, "\n", " ") }}; do just validate "${file}"; done

[doc('Validate an ESPHome device config')]
validate file: (_exists file)
    just log info "Validating {{ file }}"
    esphome config "{{ file }}" > /dev/null

[doc('Compile all ESPHome device configs')]
compile-all:
    for file in {{ replace(device_files, "\n", " ") }}; do just compile "${file}"; done

[doc('Compile an ESPHome device config')]
compile file: (_exists file)
    esphome compile "{{ file }}"

[doc('Compile and upload an ESPHome device config over the air')]
upload file: (_exists file)
    esphome run --device OTA --no-logs "{{ file }}"

[doc('Stream logs from a device')]
logs file: (_exists file)
    esphome logs --device OTA "{{ file }}"

[private]
_exists file:
    [[ -f "{{ file }}" ]] || { just log error "File not found: {{ file }}"; exit 1; }

[private]
log lvl msg *args:
    gum log -t rfc3339 -s -l "{{ lvl }}" "{{ msg }}" {{ args }}
