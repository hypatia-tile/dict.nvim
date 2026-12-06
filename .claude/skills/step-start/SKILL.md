---
name: step-start
description: Start the next step of dict.nvim. Finds the first unchecked step in docs/roadmap.md, drafts its done criteria with the owner, files the step as a GitHub issue, creates the step branch and then writes the step's code. Use when the owner asks to begin, resume or move on to the next step ("次の step を始めたい", "step 3 に進みます", "続きをやりましょう").
---

# Starting a step

The agent writes this plugin's code and tests, one roadmap step at a time.
The owner is learning Neovim plugin development by reading working code,
asking about it and deciding what the plugin does. Starting a step means
agreeing on a clear target before any code is written.

## Working contract

The same contract is in `step-review`; the two must not disagree.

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

## Before starting

1. Read `docs/roadmap.md`: the design decisions, "What the server sends", and
   the first step whose checkbox is unchecked.
2. Check that the previous step's issue is closed and its PR merged. If not,
   say so and ask whether to finish it first.
3. Check `gh issue list` for an existing issue for this step; do not file a
   duplicate.
4. Read the code on `main` that the step will touch, so the spec describes the
   real starting point.

## Done criteria

The roadmap gives each step as a paragraph, not as criteria: criteria for
later steps written in advance would be guesses about what the earlier ones
teach. So they are written here, at the start of each step.

- Draft them from the step's paragraph and the design decisions, as a
  checklist of behaviour that can be observed and specs that must exist.
- `make test` passing is always one of them.
- Anything a plugin user would notice that the paragraph leaves open is
  asked about now, so it is settled before the code.
- The owner approves them, or changes them, before the issue is posted. The
  issue is where they are recorded; the roadmap is not changed to hold them.

## What to produce

A GitHub issue, in English (see `github-language`), titled `Step N: <name>`,
containing:

- the goal of the step in one or two sentences;
- the approved done criteria as a checklist;
- the design decisions from the roadmap that constrain this step;
- the current state of the code the step starts from;
- `:help` topics worth reading.

It contains no code; the code arrives in commits.

## Order

1. Show the issue body in the conversation, criteria included, and wait for
   the owner's go-ahead.
2. Create the issue with `gh issue create`.
3. Update `main` (`git switch main && git pull --ff-only`) and create
   `step/<N>-<short-name>` from it. It reaches GitHub with its first push.
4. Give the owner the issue number and the branch name.
5. Write the step's code and tests, committing as you go, and stopping to ask
   where the contract says to. When the code meets the criteria, push and
   continue with `step-review`.
