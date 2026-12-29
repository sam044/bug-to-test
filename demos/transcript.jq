# Turns a session recorded by run.sh into a Markdown transcript.
#
# Usage: jq -rsf demos/transcript.jq session.jsonl > transcript.md
#
# It keeps the prompt, every message and notice, and every tool call with its
# whole output. It leaves out bookkeeping events, and thinking, which Claude Code
# records as empty. These are replaced wherever they appear:
#
#   the run's folder       /demo
#   the home folder        ~
#   the session's ID       [session]
#   the Codespace's name   [host]
#   email addresses        [email]

(map(select(.type == "system" and .subtype == "init"))[0]) as $init
| (map(select(.type == "result"))[-1]) as $result
| ($init.cwd | capture("^(?<home>/home/[^/]+|/Users/[^/]+|/root)").home) as $home

| def redact:
    split($init.cwd) | join("/demo")
    | split($home) | join("~")
    | split($init.session_id) | join("[session]")
    | gsub("\\bcodespaces-[0-9a-f]+\\b"; "[host]")
    | gsub("\\b(?!git@)[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\\.)+[A-Za-z]{2,}\\b"; "[email]");

  # A fence has to be longer than any run of backticks inside it.
  def fence($language):
    ([scan("`+") | length] | max // 0) as $longest
    | ("`" * ([3, $longest + 1] | max)) as $ticks
    | "\($ticks)\($language)\n\(rtrimstr("\n"))\n\($ticks)";

  def plain:
    if type == "array" then map(.text // "(\(.type))") | join("\n") else tostring end;

  def input:
    if .name == "Bash" then .input.command | fence("bash")
    elif .name == "Write" then .input.content | fence("")
    elif .name == "Edit" then
      "Replaced:\n\n\(.input.old_string | fence(""))\n\nWith:\n\n\(.input.new_string | fence(""))"
    else .input | tojson | fence("json") end;

  def step($output):
    "\(.name): \(.input.description // .input.file_path // .input.pattern // .input.skill // "")" as $title
    | "<details><summary>\($title | @html)</summary>\n\n\(input)\n\n"
      + "\(if $output.is_error then "Error" else "Output" end):\n\n"
      + "\($output.content | plain | fence(""))\n\n</details>";

  (map(select(.type == "user") | .message.content | arrays | .[] | select(.type == "tool_result"))
    | INDEX(.tool_use_id)) as $outputs

| [
    "# `\(map(select(.type == "prompt"))[0].text)`",
    "Model `\($init.model)`, Claude Code \($init.claude_code_version), "
    + "\(map(select(.timestamp))[0].timestamp[:10]). \($result.num_turns) turns, "
    + "\($result.duration_ms / 1000 | round) seconds, $\($result.total_cost_usd * 100 | round / 100). "
    + "Open a step to see its command and output.",
    (
      .[]
      | if .type == "assistant" then
          .message.content[]
          | if .type == "text" then .text
            elif .type == "tool_use" then step($outputs[.id] // {content: "(none recorded)"})
            else empty end
        elif .type == "system" and .subtype == "informational" then
          "> **Notice:** \(.content)"
        else empty end
    )
  ]
| join("\n\n") | redact
