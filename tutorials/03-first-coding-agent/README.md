# Run your first coding agent in a Docker Sandbox

In this exercise, Codex reads a release policy from a read-only reference
folder and adds one checklist item to a Markdown file in a writable project.
You’ll review the host diff, test the read-only mount, and confirm the edit
survives sandbox removal.

## Prerequisites and files

- A working local `sbx` installation and Docker sign-in from
  [Tutorial 2](../02-docker-sandboxes-from-zero/README.md). Use a version that
  supports a custom target for an additional workspace.
- An OpenAI credential for Codex.
- `project/editable-notes.md` is the file Codex will edit.
- `reference/protected-policy.md` specifies the checklist item.
- `check-reference.sh` independently tests the read-only mount.

## 1. Prepare the lab and authenticate

Run the host commands from this tutorial’s directory in the same terminal.
Copy the two starter folders to a fresh location so you can repeat the exercise.

```sh
lab_dir="$(mktemp -d "${TMPDIR:-/tmp}/docker-sandboxes-t03.XXXXXX")"
cp -R ./project ./reference "$lab_dir/"
sandbox="t03-${lab_dir##*.}"
```

If Codex already has an OpenAI credential configured in Docker Sandboxes, use
it. Otherwise, run `sbx secret set openai --oauth` on the host to sign in with
ChatGPT, or `sbx secret set openai` to enter an API key at the prompt.
Docker Sandboxes manages the credential on the host. Keep both workspace
folders free of credentials. [Codex authentication](https://docs.docker.com/ai/sandboxes/agents/codex/)

## 2. Create and inspect the sandbox

```sh
sbx create --name "$sandbox" --cpus 2 --memory 4g codex \
  "$lab_dir/project" "$lab_dir/reference:/mnt/t03-reference:ro"
sbx inspect "$sandbox"
```

The first path is the writable project. The second maps the reference folder
to `/mnt/t03-reference` inside the sandbox. The `:ro` suffix lets Codex
read files there and blocks writes to the mount.
[Workspace mounts](https://docs.docker.com/ai/sandboxes/usage/#multiple-workspaces)

Check the creation summary for 2 CPUs and 4 GiB (`4g`). Check the mount
modes in `sbx inspect`. To see what the running sandbox reports before
attaching to Codex, run:

```sh
sbx exec "$sandbox" getconf _NPROCESSORS_ONLN
sbx exec "$sandbox" grep '^MemTotal:' /proc/meminfo
```

Expect two online CPUs. Linux reports usable memory in KiB, which can be
slightly below the configured 4 GiB.

## 3. Run Codex and verify the edit

```sh
sbx run --name "$sandbox"
```

Paste this prompt into Codex:

> Read `/mnt/t03-reference/protected-policy.md`. Add the required checklist
> item under **Before publishing** in `editable-notes.md` in the current
> project. Preserve the existing text and edit only that file.

Exit Codex and review the change on the host. The diff should show a single
addition, `- Run the smoke test before publishing.` An exit status of 1
from `diff` means it found a difference.

```sh
diff -u ./project/editable-notes.md "$lab_dir/project/editable-notes.md"
sbx exec -i "$sandbox" bash -s < ./check-reference.sh
```

The second command runs the host’s copy of the check script inside the
sandbox. It reads the policy and attempts to create a separate scratch file
on the same mount. Expect:

```text
reference_policy=readable
reference_write=blocked
status=ok
```

## 4. Remove the sandbox and check persistence

```sh
cp "$lab_dir/project/editable-notes.md" "$lab_dir/reviewed-notes.md"
sbx stop "$sandbox"
sbx rm "$sandbox"
sbx ls
cmp "$lab_dir/reviewed-notes.md" "$lab_dir/project/editable-notes.md"
cmp ./reference/protected-policy.md "$lab_dir/reference/protected-policy.md"
```

Confirm the sandbox is gone from the list. Both `cmp` commands should
exit successfully with no output. The edited notes are still in
`$lab_dir/project`, and the reference matches its starter file.
