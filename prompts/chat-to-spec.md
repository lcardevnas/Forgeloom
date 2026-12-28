# Closing prompt: chat → feature spec (case 0.2)

Use it at the end of a definition chat about **one or more features on an existing project**. The stack and architecture are already decided (they live in `AGENTS.md` and the ADRs), so only specs come out of the chat, one per feature. Paste it as-is, answer what it asks (it recommends an option for each open question and proposes the acceptance criteria), then save each result as `specs/<feature-name>.md`.

If a feature needs work in **more than one repo** (for example the app needs an endpoint the backend does not have), save it instead as **one shared spec** in the contracts repo, `specs/<feature-name>.md`. The prompt below covers that case: it groups the acceptance criteria per repo.

Inside Claude Code, `/fl:define` runs this same flow (it detects that `AGENTS.md` already exists) and writes the file for you, in the right repo.

---

Based on everything we have discussed in this conversation, define the feature with me and then write its spec.

1. If what we discussed covers more than one feature (each delivers something useful by itself and can be implemented and checked without the others), first show me the split and wait for my OK: a kebab-case name, one sentence and the dependencies for each, in implementation order, plus anything we discussed that fits in none. Do not split by technical layer or by platform; if in doubt, keep it as one. Then do steps 2 to 4 for one feature at a time.
2. Ask me the open questions, a few at a time, each with the option you recommend, why, and the real alternatives. If you have no basis for a recommendation, just ask. A recommendation is only a decision if I accept it.
3. Propose the acceptance criteria (the main path and the failures that matter) for me to correct or approve.
4. Write the spec.

Write each spec in Markdown for `specs/<feature-name>.md` with this structure: Objective, Scope (what is explicitly out), Constraints, Acceptance criteria (a verifiable checklist), and Relevant prior decisions if there are any. If it needs another spec implemented first, say so under Constraints. If the feature needs work in more than one repo, group the acceptance criteria under one heading per repo (for example `### iOS` and `### Backend`), each holding only what that repo must satisfy and can test on its own. Do not add anything we have not explicitly discussed or I have not accepted — if something was left ambiguous or undecided, mark it as an "open question" instead of assuming it.
