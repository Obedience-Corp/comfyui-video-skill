# comfyui-video-skill

An agent skill that renders a video with a ComfyUI workflow you supply, then
collects the files in short waits so no single command runs longer than an
agent's command time limit.

It works with any agent that reads `SKILL.md` folders and can run shell
commands.

## What is in it

- `comfyui-video/SKILL.md`: when an agent should use the skill and the exact
  steps it follows.
- `comfyui-video/comfyui_video.py`: one Python 3 script, standard library
  only, with two commands:
  - `submit` fills the workflow's placeholders and queues it.
  - `wait` checks on a render for up to `--max-seconds` (default 25), and once
    it is done downloads its outputs.

  Both print one JSON object.

## How a render goes

1. `submit --workflow FILE --prompt TEXT` prints `{"id": ..., "server": ..., "seed": ...}`.
2. `wait --id ID` prints one of:
   - `running`: run `wait` again.
   - `done`: lists the downloaded files.
   - `failed`: carries ComfyUI's own error.
   - `gone`: ComfyUI no longer knows the id.

   A finished id can be waited on again. It returns the same files and
   downloads nothing twice.

The script never calls ComfyUI's interrupt, free-memory or queue-clearing
endpoints, never changes its settings, and never installs models or nodes.
The server may be shared with other work.

## Workflows

Export your workflow from ComfyUI in API format. Mark its inputs with
placeholders:
- `{{prompt}}`: required. It is replaced inside any text.
- `{{seed}}`, `{{width}}`, `{{height}}`: optional. A text value equal to one
  of these becomes that number.

`--set NODE.INPUT=VALUE` overrides one input on one node, such as a frame
count. No workflow ships here, because which video models to use is your
choice.

The server address comes from `--server URL`, then `$COMFYUI_URL`, then
`http://127.0.0.1:8188`.

## Install

Copy or link the `comfyui-video/` folder into the skills directory your agent
reads, for example `<workspace>/.agents/skills/comfyui-video/` or
`<workspace>/.claude/skills/comfyui-video/`. In a camp workspace, copy it to
`.campaign/skills/comfyui-video/` and run `camp skills link`.

## Tests

```bash
just test
```

The tests run the script against a fake ComfyUI on a local ephemeral port.
They never contact a real server.

## License

Apache-2.0
