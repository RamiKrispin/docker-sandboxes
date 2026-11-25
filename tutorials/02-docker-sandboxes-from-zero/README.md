# Docker Sandboxes from zero — supporting files

This folder contains the runnable example for the second tutorial in the
Docker Sandboxes series. It uses the `shell` environment, so the lifecycle can
be explored without installing an AI agent or configuring a model-provider
credential.

## Prerequisites

- A host supported by local Docker Sandboxes with virtualization enabled.
- The `sbx` CLI installed and available on `PATH`.
- A Docker account for `sbx login`.
- Git on the host to clone the tutorial repository.

Use Docker's [installation guide](https://docs.docker.com/ai/sandboxes/install/)
for current operating-system requirements and installation commands. Docker
Desktop or Docker Engine is not required on the host to install and use `sbx`.

## Install `sbx`

Choose the instructions for the host operating system. These commands install
the `sbx` CLI; the local sandbox runtime still requires the virtualization
support listed below.

### macOS

Local sandboxes require macOS Sonoma 14 or later on Apple silicon. Install
`sbx` with Homebrew:

```console
brew trust docker/tap
brew install docker/tap/sbx
```

### Windows

Local sandboxes require Windows 11 on a 64-bit Intel or AMD processor. Open an
elevated PowerShell prompt and enable Windows Hypervisor Platform:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -All
```

Complete any restart Windows requests. Then open a regular PowerShell session
and install `sbx` for the current user with Windows Package Manager:

```powershell
winget install -h Docker.sbx
```

Open a fresh, regular PowerShell session after installation so it picks up the
updated `PATH` before you run `sbx version`.

### Ubuntu

Local sandboxes require Ubuntu 24.04 or later, a supported 64-bit Intel, AMD,
or Arm processor, and KVM virtualization. Verify that a KVM module is loaded:

```console
lsmod | grep kvm
```

A working host reports `kvm_intel`, `kvm_amd`, `kvm_arm64`, or `kvm`. Add the
current user to the `kvm` group if needed:

```console
sudo usermod -aG kvm "$USER"
```

Sign out and back in after changing group membership, or run `newgrp kvm`.

To install only `sbx`, add Docker's `apt` repository and install the package:

```console
curl -fsSL https://get.docker.com | sudo REPO_ONLY=1 sh
sudo apt install docker-sbx
```

Alternatively, install Docker Engine and `sbx` together:

```console
curl -fsSL https://get.docker.com | sudo SBX=1 sh
```

Docker does not test or support Docker Sandboxes on Ubuntu derivatives such as
Linux Mint or Pop!_OS. Consult the manual release installation instructions
instead of using the convenience script on an unsupported distribution.

### Sign in and verify the installation

After installing the CLI, open a new terminal and run:

```console
sbx version
sbx login
sbx daemon start --detach
sbx diagnose
```

`sbx login` opens a browser for Docker authentication. Starting the daemon with
`--detach` keeps it running in the background and returns control to the
terminal. Continue only after `sbx diagnose` reports a usable local runtime;
warnings may vary by host.

## Files

- `inspect-sandbox.sh` prints details about the shell sandbox. It reports
  `status=ok` after it reads both Docker version values.

## Run the lifecycle

Start at the `docker-sandboxes` repository root in your first host terminal
(terminal A). The exercise uses a second host terminal (terminal B) to check
and stop the sandbox while terminal A is attached to its shell.

### 1. Recheck the CLI

```console
sbx version
sbx diagnose
sbx ls
```

`sbx diagnose` should complete without a failed local-runtime check. Warnings
may vary by host configuration. If `sbx ls` already shows `sandbox-zero`, pick
an unused name and use it throughout the exercise.

### 2. Create the shell sandbox

In terminal A, create the sandbox from the repository root:

```console
sbx create --name sandbox-zero shell .
sbx ls
```

The `.` mounts the repository root as the sandbox's primary workspace.
The first creation may download the shell image. The new sandbox can briefly
show as running before it stops automatically.

### 3. Run the inspection script

Check the sandbox's starting directory:

```console
sbx exec sandbox-zero pwd
```

The output should show the repository root. If it shows a different
directory, create a sandbox with an unused name from the repository root
and use that name for the remaining commands. Run the inspection using the
script's path from the repository root:

```console
sbx exec sandbox-zero bash ./tutorials/02-docker-sandboxes-from-zero/inspect-sandbox.sh
```

`sbx exec` starts the sandbox if it is stopped. The output contains values that
depend on the installed version and host, followed by:

```text
status=ok
```

### 4. Attach, stop, and restart

In terminal A, attach to the shell:

```console
sbx run --name sandbox-zero
```

Leave that shell open. In terminal B, check that the sandbox is running, then
stop it:

```console
sbx ls
sbx stop sandbox-zero
sbx ls
```

The attached shell closes when the sandbox stops. Terminal A may show a
`sandbox … was stopped` message. Return to its host prompt at the repository
root and reconnect:

```console
sbx run --name sandbox-zero
```

From the repository root inside the sandbox, run the inspection once more
and leave the shell:

```console
bash ./tutorials/02-docker-sandboxes-from-zero/inspect-sandbox.sh
exit
```

### 5. Remove the sandbox

After `exit`, stay in terminal A at the host prompt and remove the sandbox:

```console
sbx rm sandbox-zero
```

`sbx rm` asks for confirmation before deleting the sandbox. Confirm the prompt,
then check the sandbox list:

```console
sbx ls
```

`sandbox-zero` should be absent. If it was your only sandbox, Docker prints
`No sandboxes found`.

Open a host terminal anywhere inside your `docker-sandboxes` checkout. Use
Git to find the checkout root and list the tutorial files from there:

```console
ls "$(git rev-parse --show-toplevel)/tutorials/02-docker-sandboxes-from-zero"
```

`README.md` and `inspect-sandbox.sh` should still appear in the host tutorial
directory.

## Expected checks

The lifecycle is complete when:

- `sbx diagnose` reports a usable local runtime.
- `inspect-sandbox.sh` finishes with `status=ok`.
- `sbx ls` shows `sandbox-zero` while it exists and no longer shows it after
  removal.
- This tutorial directory and its files remain after `sbx rm`.

## Troubleshooting

- If `sbx` is not found, complete the installation guide and open a new shell
  so the updated `PATH` is loaded.
- If sign-in fails, retry `sbx login` and complete the browser-based Docker
  authentication flow.
- If `sbx diagnose` reports a virtualization failure, check the platform
  prerequisites before creating the sandbox.
- If `sbx diagnose` reports `Daemon — not reachable` and the daemon socket is
  absent, run `sbx daemon start --detach`, then run `sbx diagnose` again.
- If an existing daemon stops responding, run `sbx daemon restart`, then retry
  the failed command.
- If Bash reports a syntax error containing `\r` or `pipefail\r`, use a fresh
  clone of the repository. The tutorial's Git attributes keep the script's
  line endings in the format Bash expects.
