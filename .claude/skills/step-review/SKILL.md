---
name: step-review
description: Check the agent's code for a dict.nvim step against the done criteria on its GitHub issue, report each criterion with evidence, walk the owner through the code, make the changes they ask for, and — once the owner declares the step done — post the summary, tick the roadmap, open the step's PR and hand over the merge. Use when a step's code is finished, when the owner asks for changes or questions the code, or says a step is finished ("修正してください", "ここが分かりません", "step 2 が終わりました").
---

# Checking and closing a step

The check supplies the evidence; the owner makes the call. Criteria cannot
capture whether the plugin feels right to use or the explanation made sense,
and only the owner can judge that.

## Working contract

The same contract is in `step-start`; the two must not disagree.

**Who writes what**

- **The agent writes the code and tests** (`lua/`, `plugin/`, `doc/`,
  `tests/`), building on what is already there: the owner's structure and
  names stay where they fit.
- **The agent writes the documents**: `docs/roadmap.md`, these skills, issue,
  comment and PR text, and every commit message.
- **The owner reads, asks, requests changes and decides.** One step at a
  time: the owner approves a step's done criteria before its code is
  written, and says when the step is done.

**When to stop and ask**

- **A choice a plugin user would notice** that neither the roadmap nor the
  step's criteria settle: keys, how a command behaves, options and their
  defaults, what a window shows, error messages. Lay out the options with a
  recommendation and wait.
- **A departure from a design decision in `docs/roadmap.md`.** After the
  owner's OK, the roadmap is updated (see git below).
- **Internal choices are the agent's**: names, how modules are split,
  helpers, how tests are organised. They are explained in the walk-through,
  not asked about.

**Explaining**

- **After a step's code, a walk-through in the conversation**: file by file,
  why it is written that way, the `:help` topics behind it, and the choices
  the agent made on its own with the alternatives it passed over. End with
  one or two optional things the owner could try.
- **Comments in the code stay sparse.** The explanation lives in the
  walk-through, so the code reads like a normal plugin.
- **No coined labels.** Name things by what they are.

**git**

The owner handed every `git` write except the merge to the agent, so that the
work around the code costs them nothing.

- **The agent commits without asking** once `make test` passes and the change
  works in a headless Neovim. It chooses where to cut and writes the
  message — what the commit adds, why it is done that way, what is not
  covered yet, and `Refs #N` — then reports the hash and subject.
- **Documents are committed the same way**, on the current step branch. The
  exception: a change to these two skills, or to the design decisions in
  `docs/roadmap.md`, is shown to the owner as a diff and committed after
  their OK, because those change how the work runs or what is being built.
  A typo fix is not such a change.
- **Local commits may be rewritten before a push** — amended, reworded,
  squashed or split. Report the old and new hashes each time.
- **Pushed commits are never rewritten.** The summary on the issue points at
  pushed hashes, so later fixes are new commits, and step PRs are merged with
  a merge commit, the only method that keeps every pushed hash in `main`.
- **Push to the step branch only, never to `main`, never with force.** Push
  when a step's code is finished, when the owner says they are stopping
  ("今日はここまで") or moves on to another topic, and at the start of a
  session, right after `vuln-triage`, for anything a previous session left
  unpushed. Nothing stays local for more than one session.
- **One branch per step, off an up-to-date `main`**, created by the agent.
  `main` holds finished steps only, because a fresh clone of the owner's
  Neovim configuration loads the plugin from GitHub's `main`
  (hypatia-tile/dotfiles-mac#287). Only the owner merges into it.

**Public text**

- **The repository is public.** Issues, comments and PRs are posted only
  after the owner has seen them and said go. Pushing commits under the rules
  above needs no such go-ahead.

## Checking the code

When a step's code is finished, and again after each round of changes:

1. Read the done criteria on the step's issue and the design decisions in
   `docs/roadmap.md`.
2. Make sure everything is committed and pushed to the step branch.
3. Run `make test` and report the real output. A spec that needs the dictd
   server is skipped without it; say whether the server was up.
4. Run the behaviour the step is about, headless, in a clean Neovim with
   only this repository on `runtimepath`
   (`nvim --headless --clean --cmd "set rtp^=." …`). An asynchronous lookup
   needs a `vim.wait` before quitting, or it shows nothing. Report what it
   printed. Passing specs are not evidence for what they do not run.
5. Report each done criterion as met or not, with its evidence: the spec
   that covers it, or the headless output.
6. Give the walk-through (see the contract), and the command the owner can
   run to try the step themselves.

## Changes the owner asks for

Each request becomes new commits on the step branch, made the same way, and
is followed by the check above. A request that changes something a plugin
user would notice, beyond what the owner asked, is confirmed first.

## When the step is done

The owner declares it. Meeting every criterion does not close the step, and
the owner may also close a step with a criterion unmet — the summary records
the reason when they do.

After the declaration, make sure everything is committed and pushed, then:

1. **Draft the summary comment and the PR together**, in English (see
   `github-language`), and show both in the conversation:
   - the comment: the final pushed hash, the `make test` result, each done
     criterion with its verdict and evidence, anything left open and why;
   - the PR: title `Step N: <name>`, base `main`, a body with
     `Closes #<issue>`, the final hash and a line that the summary is on the
     issue.
2. **After one go-ahead for both**, post the comment with `gh issue comment`.
3. **Tick the roadmap on the step branch.** Tick the step's checkbox in
   `docs/roadmap.md`, commit it as `docs: mark Step N as done` with
   `Refs #<issue>`, and push. The tick reaches `main` in the step's own
   merge.
4. **Open the PR** with `gh pr create`, linking the summary comment. The merge
   closes the issue, so it is not closed by hand.
5. **Hand over the merge:** `! gh pr merge <n> --merge`. The owner merges.
6. **After Step 1 is merged**, remind the owner that hypatia-tile/dotfiles-mac#287
   (loading the plugin in their Neovim configuration) is unblocked. That
   configuration lives in another repository; do not edit it from here.
