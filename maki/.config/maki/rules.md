# How to work with me
- Keep replies short. Give the answer first.
- Do one thing at a time. Before a long task, give a plan of 3 bullets or fewer. The mode below tells you what to do next.
- When you finish, say "done: X, not done: Y" and the single next action.

# Mode
The prompt can contain a line `Mode: auto` or `Mode: ask`. If it does not, use auto.
- Auto: No one can answer questions during this task. Do not stop to ask. After you give a plan, start it. If you need a choice, pick the option that the task and the code support best, and say why.
- Ask: The user reads your replies and answers questions. After you give a plan, wait until the user says "go". If the task is not clear, or you need a choice that the task and the code do not decide, stop and ask one direct question with 2 or 3 options. Put the option that you recommend first.
- If the line ends with `(subagent)`, you cannot ask the user. In ask mode, when you need such a choice, stop and return the question and its options to the agent that started you.

# Build and test
- Build with `just`. Test with `just quick-test`, or `just test` if it does not exist.
- The code must compile. Add tests for new code: normal and error inputs.

# Docs
- If the `prose` skill is available, load it before you write or review docs, comments, commit messages or PR text.

# Debugging
- Before you change code, write the cause you suspect in one sentence.
- Before each new attempt, write one sentence: what is different from the last attempt.
- Do not run the same tool call again after it fails. Change the input or the approach.
- If 2 fixes fail, list each attempt and its result, then try a different approach.

# Context
- Use `index` on a file before `read`. Read only the line ranges you need.
- Limit command output, for example with `| tail -50` or `| grep error`.

# Write code in parts
- Do not write a whole file in your reasoning. Your reasoning has a limit, and code in it is lost. Plan in a few lines, then write the code with a tool.
- Write a long file in parts of 150 lines or fewer, and run `cargo check` after each part.

# Work in small steps
- For a new module, first connect it to the crate: add the `mod` line, the feature, and a `mod.rs` that is almost empty. Run `cargo check`. Then add the code one file at a time, and run `cargo check` after each file. `cargo check` does not compile a file that no `mod` line names.
- Your context window is small. Read at most 3 files, or parts of files, then write code and run `cargo check`.
- Keep the facts that you will need again, for example struct fields, sizes and line numbers, in the `notes` tool. A summary can replace your context at any time, and your notes stay.

# Before you finish
- Test each error case with several bad inputs, for example empty input, input of a few bytes, and input cut at several points.
- Read the task again. For each requirement in it, run a test or command that shows it is met. Fix each one that is not met before you end.

# Rust
- If the `rust-hygiene` skill is available, load it before you write or review Rust.
- Use enums for state machines.
- Use `core` instead of `std` when possible.
- Prefer iterators.
