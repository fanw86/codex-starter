# codex-starter

Reusable Windows `.cmd` launchers for [Codex CLI](https://github.com/openai/codex) pointed at a custom OpenAI-compatible API endpoint (e.g. a self-hosted [CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI)).

No changes to your global `~/.codex/config.toml` are needed — the provider config is passed via `-c` overrides at launch.

## Files

| File | Purpose |
|---|---|
| `codex-start.cmd` | Generic template with placeholder values — copy this for new setups |
| `codex-clip.cmd` | Configured instance for a specific CLIProxyAPI server (gitignored, contains a live API key) |

## Usage

```bat
codex-start.cmd                              launch codex with the defaults from the file
codex-start.cmd list                         list the models the proxy actually serves
codex-start.cmd <base_url> <api_key> [model] one-off override
codex-start.cmd -- <codex args...>           forward extra args, e.g. -- --full-auto
codex-start.cmd --yolo                       a flag as the first arg forwards everything to codex
```

Configuration precedence: positional args > environment variables > file defaults.
The file defaults are at the top of each script:

```bat
set "CLIPROXY_BASE_URL=http://your-server:8317/v1"
set "CLIPROXY_API_KEY=sk-..."
set "CLIPROXY_MODEL=gpt-5.6-sol"
set "CLIPROXY_WIRE_API=responses"
```

Pre-set any of these as environment variables to override without editing the file.

## Notes

- **`wire_api`**: `responses` is what the `gpt-5*` codex models expect. Use `chat` only if your proxy just exposes the chat-completions endpoint for the model you want.
- **Model must exist on the proxy.** If you get `unknown provider for model X`, run `codex-start.cmd list` and pick a model from the output.
- **The `call codex` line is load-bearing.** The npm `codex.cmd` shim ends with an `endlocal / goto` trick that unwinds the *caller's* `setlocal` frame when invoked without `call` — codex then starts without `CLIPROXY_API_KEY` and fails with `Missing environment variable`. Do not remove the `call`.
- **Requirements**: Windows 10+ (for bundled PowerShell, used by the `list` command) and Codex CLI on `PATH` (`npm i -g @openai/codex`).
- If you see repeated `Failed to refresh token: 403 unsupported_country_region_territory` noise, that's codex retrying a stored ChatGPT login in the background — harmless for proxy use; `codex logout` silences it.
