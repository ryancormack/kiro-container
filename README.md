# kiro-container

Run [Kiro CLI](https://kiro.dev/cli/) in an isolated Linux container using [Apple Containers](https://github.com/apple/container) and Amazon Linux 2023.

## Why run Kiro in a container?

**Isolation** — Kiro runs in a sandboxed environment with no access to your host filesystem, credentials, or system tools beyond what you explicitly provide. This is useful when:

- You want to limit what Kiro can read, write, and execute
- You're running Kiro against untrusted codebases
- You need a reproducible, clean environment for each run

**Lightweight** — Apple Containers runs Linux containers as lightweight virtual machines natively on Apple silicon. No Docker Desktop required — it's free, fast, and built into macOS.

## Prerequisites

- A Mac with Apple silicon running macOS 26+
- [Apple Containers](https://github.com/apple/container/releases) installed (`container system start`)
- A [Kiro API key](https://kiro.dev/docs/cli/authentication/#generate-an-api-key) (requires Kiro Pro, Pro+, or Power subscription)

## Quick start

### Build the image

```bash
container build --tag kiro .
```

### Run a one-off prompt

```bash
container run --rm \
  -e KIRO_API_KEY=ksk_your_key_here \
  -v $(pwd)/my-project:/workspace \
  kiro chat --no-interactive "explain this codebase"
```

### Run with your Kiro configuration

Mount your `~/.kiro` folder to bring in your steering files, hooks, and agent configs:

```bash
container run --rm \
  -e KIRO_API_KEY=ksk_your_key_here \
  -v ~/.kiro:/root/.kiro \
  -v $(pwd)/my-project:/workspace \
  kiro chat --no-interactive "review this code"
```

### Interactive session

```bash
container run -it --rm \
  -e KIRO_API_KEY=ksk_your_key_here \
  -v ~/.kiro:/root/.kiro \
  -v $(pwd)/my-project:/workspace \
  kiro chat
```

## Configuration

### API key

Kiro authenticates via the `KIRO_API_KEY` environment variable. Generate one at [app.kiro.dev](https://app.kiro.dev) under **API Keys**.

You can also pass it from a file or secret manager:

```bash
container run --rm \
  -e KIRO_API_KEY=$(cat ~/.kiro-api-key) \
  -v $(pwd)/my-project:/workspace \
  kiro chat --no-interactive "your prompt"
```

### Kiro config (`~/.kiro`)

The `~/.kiro` folder contains your personalisation:

```
~/.kiro/
├── steering/       # Steering files that guide Kiro's behaviour
├── hooks/          # Pre/post action hooks
├── skills/         # Custom skills
└── agents/         # Agent configurations
```

Mount it into the container:

```bash
-v ~/.kiro:/root/.kiro
```

Or mount specific parts if you only need steering:

```bash
container run --rm \
  -e KIRO_API_KEY=ksk_your_key_here \
  -v ~/.kiro/steering:/root/.kiro/steering \
  -v $(pwd)/my-project:/workspace \
  kiro chat --no-interactive "your prompt"
```

### Workspace

Your code is mounted at `/workspace` inside the container. Kiro can read and write files there:

```bash
-v $(pwd)/my-project:/workspace
```

## Examples

### Code review

```bash
container run --rm \
  -e KIRO_API_KEY=$KIRO_API_KEY \
  -v $(pwd):/workspace \
  kiro chat --no-interactive "review the code in this workspace for bugs and security issues"
```

### Generate documentation

```bash
container run --rm \
  -e KIRO_API_KEY=$KIRO_API_KEY \
  -v $(pwd):/workspace \
  kiro chat --no-interactive "generate README documentation for this project"
```

### Run with custom steering

```bash
container run --rm \
  -e KIRO_API_KEY=$KIRO_API_KEY \
  -v ./my-steering:/root/.kiro/steering \
  -v $(pwd):/workspace \
  kiro chat --no-interactive "refactor the main module"
```

## Reference

| Environment variable | Description |
|---|---|
| `KIRO_API_KEY` | API key for authentication (required) |
| `KIRO_CHAT_LOG_FILE` | Override log file path |

| Volume mount | Purpose |
|---|---|
| `/workspace` | Your code directory |
| `/root/.kiro` | Kiro configuration (steering, hooks, agents) |

## Also works with Docker

The same `Dockerfile` works with Docker if you prefer:

```bash
docker build -t kiro .
docker run --rm -e KIRO_API_KEY=ksk_your_key_here -v $(pwd):/workspace kiro chat --no-interactive "your prompt"
```
