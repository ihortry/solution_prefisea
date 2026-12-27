# Instructions for AI agents

Follow these rules for every change in this repository.

## 1. Branches

Create a separate branch for each change. Do not commit to `main`.

Name it `<type>/<area>-<short-description>`, in lowercase with hyphens.

| Type | Use it for | Example |
|---|---|---|
| `feat` | Something new | `feat/frontend-nginx-page` |
| `fix` | A bug fix | `fix/helm-wrong-port` |
| `docs` | Text only | `docs/readme-setup-steps` |
| `chore` | Setup and maintenance | `chore/repo-gitignore` |

Areas: `backend`, `frontend`, `helm`, `terraform`, `pipeline`, `repo`, `readme`.

## 2. Commit messages

Write `<type>(<area>): <what the commit does>`.

- Start the description with a verb, such as "add", "fix" or "remove".
- Put one logical change in each commit.
- If the reason is not obvious, explain it in the commit body.

Good: `feat(backend): add GET /api/hello endpoint`

Bad: `update files`

## 3. Code comments

Comment every line of code you write or change.

- Use simple words and short sentences.
- Say what the line does. Add why when it is not obvious.
- Put the comment above the line. In a Dockerfile, a comment after an instruction can break the build.
- Skip blank lines and lines with only a closing bracket.
- Skip files that do not allow comments, such as JSON, and generated files, such as `Cargo.lock`.

Example:

```rust
// Open port 3000 and accept calls from outside the container
let listener = TcpListener::bind("0.0.0.0:3000").await?;
```

## 4. Pull requests

Write the description in short bullet points that a beginner can follow. Include at least one Mermaid diagram, because GitHub displays it as a picture.

- Architecture diagram: show how the part you changed works, and mark what is new. Choose the topic from the table below.
- Change diagram: show before and after when existing behaviour changes.

| If you changed | Draw |
|---|---|
| Docker or the apps | How the containers talk to each other, with ports |
| Helm | How Helm passes changes to Kubernetes |
| The pipeline | The CI steps, in order, and what happens if one fails |
| Terraform | The AWS parts and how they connect |

If a change touches several areas, draw one small diagram for each. For other changes, draw the flow that best explains them.

Example for Helm:

```mermaid
flowchart LR
    Values["values.yaml (new image tag)"] --> Helm["helm upgrade"]
    Templates["Chart templates"] --> Helm
    Helm -->|filled-in YAML| API["Kubernetes API"]
    API --> Deployment
    Deployment -->|replaces old pods| Pods["New pods"]
```

Example for the pipeline:

```mermaid
flowchart LR
    Push["git push"] --> Build["Build images"]
    Build --> Upload["Push images to ECR"]
    Upload --> Deploy["helm upgrade"]
    Build -->|fails| Stop["Stop: the old version stays online"]
```

Use this template:

````markdown
## What changed
- One short point per change

## Why
- The problem this solves

## Architecture
```mermaid
flowchart LR
    A["Replace with the parts you changed"] --> B["Mark new parts with NEW"]
```

## Before and after
- Before: how it worked
- After: how it works now

## How to test
1. The command to run
2. The result you should see
````

List only tests you ran, and say what you could not test.

## 5. Text for people

Use the `humanize` skill on text that people will read: pull requests, commit messages, the README, code comments and text on the website.

If the skill is not available, use plain words and short sentences. Keep commands, file names, numbers and error messages exact.
