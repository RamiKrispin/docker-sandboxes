#!/usr/bin/env bash

set -euo pipefail

reference_dir=/mnt/t03-reference
policy_file="${reference_dir}/protected-policy.md"

if ! cat -- "${policy_file}" >/dev/null; then
  printf 'error=reference policy could not be read\n' >&2
  exit 1
fi
printf 'reference_policy=readable\n'

# Use a new file so the probe cannot overwrite the policy.
if probe_result="$(LC_ALL=C mktemp "${reference_dir}/.t03-write-check.XXXXXX" 2>&1)"; then
  rm -- "${probe_result}"
  printf 'error=reference directory accepted a write\n' >&2
  exit 1
fi

if [[ "${probe_result}" != *"Read-only file system"* ]]; then
  printf 'error=write probe failed unexpectedly (%s)\n' "${probe_result}" >&2
  exit 1
fi

printf 'reference_write=blocked\n'
printf 'status=ok\n'
