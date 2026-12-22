-- The default profile is for small local models such as Inkling 2 Mini.
-- Set MAKI_PROFILE=frontier to get all tools and default output limits.
local profile = maki.uv.os_getenv("MAKI_PROFILE") or "local"

-- The rules for each mode are in rules.md, so that one file has all the
-- rules. Here we only tell the agent which mode is active. MAKI_MODE=auto is
-- for long tasks that run without a person. MAKI_MODE=ask is for sessions
-- where you answer.
local MODES = { auto = true, ask = true }
local mode = maki.uv.os_getenv("MAKI_MODE") or "auto"
if not MODES[mode] then
  error(("MAKI_MODE=%s is not known: use auto or ask"):format(mode))
end

-- Maki always loads a global AGENTS.md and has no setting to load a
-- different file. Thus the rules are in rules.md, which maki does not load,
-- and init.lua puts them in the prompt. Then MAKI_RULES can replace them.
local rules_path = maki.uv.os_getenv("MAKI_RULES")
  or maki.fs.joinpath(maki.env.config_dir(), "rules.md")
local rules, read_err = maki.fs.read(rules_path)
if not rules then
  error(("cannot read the rules file %s: %s"):format(rules_path, tostring(read_err)))
end

local agent = {
  -- Inkling 2 Mini can spend a full turn in one reasoning loop. A lower
  -- cap ends such a turn sooner. Maki raises it when the effort level
  -- needs more room, so providers.toml also caps the model itself.
  max_turn_output = 8192,
  -- Works around a maki bug (0.7.4). maki prompts the model again after a
  -- turn that the output limit cut only while the run has had at most
  -- max_continuation_turns turns in total, 3 by default. Thus a cut turn
  -- after turn 3, often a reasoning loop, ends the run: `maki -p` exits, and
  -- the TUI waits for "continue". The setting reads as a limit on cut turns
  -- in a row, so set the total high. Then no count stops a model that loops
  -- in each turn, and the time limit of a run, or you, must stop it.
  max_continuation_turns = 100000,
}

local plugins = {}
local setup = {}

if profile == "local" then
  -- init.lua runs before maki starts its log, so a log call here is lost.
  -- Log at the first model response of each session instead. TurnStart
  -- does not fire in `maki -p`, but TurnComplete does.
  local logged_sessions = {}
  maki.api.create_autocmd("TurnComplete", {
    callback = function(ev)
      local id = ev.data.session_id
      if not logged_sessions[id] then
        logged_sessions[id] = true
        maki.log.info("MAKI_PROFILE=local is active: the small model settings apply")
      end
    end,
  })
  maki.api.create_autocmd("SessionEnd", {
    callback = function(ev)
      logged_sessions[ev.data.session_id] = nil
    end,
  })
  -- Maki starts new sessions with thinking off, and Inkling 2 Mini then
  -- reasons very little. Inkling can repeat one line in its reasoning until
  -- the output limit cuts the turn, and less reasoning gives it less room to
  -- do that. On the bench squashfs_v2 task, "low" passed in 6 and 18
  -- minutes, and "high" in 72. Use /thinking to change it for one session.
  setup.always_thinking = "low"
  -- Each tool definition is sent on every turn, and a small model picks
  -- the wrong tool more often when it has more of them. These tools have
  -- a simpler tool that does the same work, or the model seldom needs them.
  plugins = {
    code_execution = { enabled = false },
    batch = { enabled = false },
    memory = { enabled = false },
    edit = { multiedit = false, edit_lines = false },
    -- A shared GPU server runs parallel requests slower, and long contexts
    -- compete for its KV cache memory.
    task = { max_concurrent = 2 },
  }
  -- A shared server can queue a request before the first byte. At the
  -- 120 s default, maki gives up and sends it again, to the back of the
  -- queue. The stream timeout resets on each chunk, so it can stay.
  setup.provider = { low_speed_timeout_secs = 300 }
  -- Long tool output pushes earlier attempts out of a small context.
  agent.max_output_lines = 300
  agent.max_output_bytes = 16384
end

-- The research subagent prompt has no section that takes added text, so it
-- gets no rules and no mode line. It only searches and reads.
-- maki 0.8.0 puts this section directly after the Environment block. When
-- the project has no instruction file, the rules then start on the line of
-- the model name, so the blank line here keeps them apart.
maki.api.set_prompt({ slot = "after_instructions", content = "\n\n" .. rules .. "\nMode: " .. mode })
maki.api.register_prompt_hint({
  slot = "conventions",
  prompt = "general",
  content = rules .. "\n- Mode: " .. mode .. " (subagent)",
})

setup.agent = agent
setup.plugins = plugins
maki.setup(setup)

maki.packadd("maki-local-models")
maki.packadd("maki-difft")
maki.packadd("maki-checkpoint")
-- maki-checkpoint writes the compaction summaries. To go back to maki's own
-- summaries, remove the line above and put these lines in `agent`:
--   compaction_instructions = "Keep a list of each fix that you tried and why it failed.",
--   post_compaction_instructions = "Before your next attempt, read the list of "
--     .. "failed fixes in the summary. Do not try a fix from that list again.",
