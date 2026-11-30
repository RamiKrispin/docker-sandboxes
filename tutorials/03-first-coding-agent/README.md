# Run your first coding agent in a Docker Sandbox

In this exercise, Codex reads a release policy from a read-only reference
folder and adds one checklist item to a Markdown file in a writable project.
You’ll review the edit on the host, test the read-only mount, and confirm it
survives sandbox removal.

## Prerequisites and files

- A working local `sbx` installation and Docker sign-in from
  [Tutorial 2](../02-docker-sandboxes-from-zero/README.md).
- An OpenAI credential for Codex.

## 1. Prepare the workspace

From the root of your `docker-sandboxes` checkout, change to the tutorial directory.

```sh
cd tutorials/03-first-coding-agent
ls project/editable-notes.md reference/protected-policy.md
sbx ls
```

We’ll mount `project/` read-write so Codex can edit the notes, and
`reference/` read-only so Codex can read the policy. If `codex-agent` already
appears in `sbx ls`, use an unused name throughout the exercise.

If you haven’t configured an OpenAI credential in Docker Sandboxes, run
`sbx secret set openai --oauth` on the host to sign in with ChatGPT, or
`sbx secret set openai` to enter an API key. Docker Sandboxes manages the
credential on the host. [Codex authentication](https://docs.docker.com/ai/sandboxes/agents/codex/)

## 2. Start and inspect the sandbox

From the tutorial directory, start Codex’s sandbox in the background.

```sh
sbx run --detach \
  --name codex-agent --cpus 2 --memory 4g \
  codex ./project ./reference:ro
```

The launch summary shows the two mounts and the requested 2 CPUs and 4 GiB
of memory. Check the sandbox’s working directory and resources before
attaching to Codex.

```sh
sbx exec codex-agent pwd

sbx exec -i codex-agent sh <<'SH'
printf 'CPUs:   %s\n' "$(nproc)"
awk '/^MemTotal:/ { printf "Memory: %.2f GiB usable\n", $2 / (1024 * 1024) }' /proc/meminfo
SH
```

The working directory should end in `project`. Usable memory can be slightly
below the configured 4 GiB.

```text
CPUs:   2
Memory: 3.90 GiB usable
```

## 3. Attach to Codex and check access

```sh
sbx run --name codex-agent
```

Give Codex this task.

> Read `../reference/protected-policy.md`. Add the required checklist
> item under **Before publishing** in `editable-notes.md` in the current
> project. Preserve the existing text and edit only that file.

Exit Codex and read the notes from your checkout. Look for the new line
`- Run the smoke test before publishing.`

```sh
cat project/editable-notes.md
```

Then use `sbx exec` to check the reference mount independently of Codex.

```sh
sbx exec codex-agent cat ../reference/protected-policy.md
sbx exec codex-agent touch ../reference/write-test.txt
```

The first command displays the policy. The second should report
`Read-only file system` when it tries to create a file in the same folder.
If creation succeeds, check that you launched the sandbox with `./reference:ro`
and remove `reference/write-test.txt` from the host.

## 4. Remove the sandbox and check persistence

```sh
sbx stop codex-agent
sbx rm codex-agent
sbx ls
cat project/editable-notes.md
```

Confirm the sandbox is gone from the list and the notes still contain the new
line. Before repeating the exercise, run `./reset-notes.sh` from this
directory to restore `project/editable-notes.md` from the current commit.
