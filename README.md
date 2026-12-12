# Lasso Critters!

This is an existing Roblox project, not a blank kit. Start with [START_WITH_GROK.md](START_WITH_GROK.md) or copy [GROK_PROMPT.txt](GROK_PROMPT.txt) into your assistant. For opening/building the place locally, see [START_HERE.md](START_HERE.md).

## What's inside
| Path | What it is |
|---|---|
| src/, assets/ | Existing code and Roblox map |
| build/ | First playable place and recorded offline tests |
| AGENTS.md | Developer rules for this project. |
| docs/GAME_SPEC.md | The whole game design with every number |
| docs/ART_DIRECTION.md | How it must look (colours, lighting values, UI style) |
| docs/ANIMATION_AND_JUICE.md | How it must feel (exact animation timings) |
| docs/PHASES.md | 12 build steps, each with developer acceptance tests |
| docs/PUBLISHING.md | Safe auto-publishing with an Open Cloud API key (no password) |
| prompts/ | Original phase, fix and polish references |
| concept/ | 5 AI concept images showing the look we're going for |
| docs/reference/ | The research report and the original game plan |
| .env.example, .gitignore | Project settings templates (no secrets!) |

## How we work

ChatGPT is the project manager and opens GitHub Issues labeled `assignment`. The dev team comments on the issue as the work progresses, then opens a pull request that references it with `Closes #N` and adds the `needs-review` label. The project manager reviews that pull request.

A pinned `Roadmap` issue tracks overall status.

Keep the game kid-friendly. Never put passwords, API keys, or other secrets in the repository or in Issues.

