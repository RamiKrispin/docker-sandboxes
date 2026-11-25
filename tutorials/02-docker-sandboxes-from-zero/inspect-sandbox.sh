#!/usr/bin/env bash

set -euo pipefail

required_commands=(bash git docker)

for required_command in "${required_commands[@]}"; do
  if ! command -v "${required_command}" >/dev/null 2>&1; then
    printf 'error=required command not found: %s\n' "${required_command}" >&2
    exit 1
  fi
done

if ! docker_versions=$(docker version --format '{{.Client.Version}}|{{.Server.Version}}'); then
  printf 'error=could not read Docker client and server versions\n' >&2
  exit 1
fi

IFS='|' read -r docker_client_version docker_server_version <<< "$docker_versions"
if [[ -z "$docker_client_version" || -z "$docker_server_version" ]]; then
  printf 'error=Docker client or server version is missing\n' >&2
  exit 1
fi

printf 'user=%s\n' "$(id -un)"
printf 'uid=%s\n' "$(id -u)"
printf 'working_directory=%s\n' "${PWD}"
printf 'kernel=%s\n' "$(uname -srm)"
printf 'bash=%s\n' "${BASH_VERSION}"
printf 'git=%s\n' "$(git --version)"
printf 'docker_client=%s\n' "$docker_client_version"
printf 'docker_server=%s\n' "$docker_server_version"
printf 'status=ok\n'
