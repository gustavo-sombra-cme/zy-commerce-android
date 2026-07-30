#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

usage() {
  cat <<'USAGE'
Usage:
  scripts/close-cycle.sh --approved --feature ST-06 --summary "..." \
    --verification "./gradlew :feature:catalog:test" \
    --skipped-check "Manual emulator smoke — backend unavailable" \
    --note "Residual risk accepted by the evaluator."

Required:
  --approved             Confirms explicit human approval of Evaluator closure.
  --feature ID           Feature ID to mark done.
  --summary TEXT         Durable completion summary.
  --verification TEXT    Passed command or evidence. Repeatable.

Optional:
  --skipped-check TEXT   Skipped check and reason. Repeatable.
  --note TEXT            Residual risk or durable completion note. Repeatable.
  --next-step TEXT       Override the generated idle-cycle next action.
USAGE
}

ruby -rjson -rdate -e '
require File.expand_path("scripts/harness-context.rb")

args = ARGV.dup
approved = false
feature_id = nil
summary = nil
verification = []
skipped_checks = []
notes = []
next_step_override = nil

until args.empty?
  arg = args.shift
  case arg
  when "--approved"
    approved = true
  when "--feature"
    feature_id = args.shift
  when "--summary"
    summary = args.shift
  when "--verification"
    verification << args.shift
  when "--skipped-check"
    skipped_checks << args.shift
  when "--note"
    notes << args.shift
  when "--next-step"
    next_step_override = args.shift
  when "--help", "-h"
    exit 2
  else
    warn "Unknown argument: #{arg}"
    exit 2
  end
end

unless approved && feature_id && summary && !verification.empty?
  warn "Missing required --approved, --feature, --summary, or --verification."
  exit 2
end

today = Date.today.iso8601
feature_data = HarnessContext.feature_data
cycle_data = HarnessContext.cycle_data
features = feature_data.fetch("features")
feature = features.find { |item| item.fetch("id") == feature_id }
cycle = cycle_data.fetch("cycle")

unless feature
  warn "Feature not found in feature_list.json: #{feature_id}"
  exit 1
end

unless feature.fetch("status") == "in_progress"
  warn "Feature #{feature_id} must be in_progress before closure. Current status: #{feature.fetch("status")}"
  exit 1
end

unless cycle["id"] == feature_id
  warn "Active cycle #{cycle["id"].inspect} does not match #{feature_id}."
  exit 1
end

unless cycle["phase"] == "awaiting_closure_approval"
  warn "Cycle must be awaiting_closure_approval before closure. Current phase: #{cycle["phase"]}"
  exit 1
end

feature["status"] = "done"
feature["completion"] = {
  "completed_on" => today,
  "summary" => summary,
  "checks" => verification.map do |command|
    { "command" => command, "outcome" => "passed" }
  end,
  "skipped_checks" => skipped_checks.map do |item|
    check, reason = item.split(/\s+[—-]\s+/, 2)
    {
      "check" => check,
      "reason" => reason || "Reason included in closure note."
    }
  end,
  "residual_risks" => notes
}
feature_data["last_updated"] = today

cycle_data["updated_on"] = today
cycle.replace(
  "kind" => nil,
  "id" => nil,
  "name" => nil,
  "phase" => "idle",
  "iteration" => 0,
  "started_on" => nil,
  "last_updated_on" => today,
  "contract_path" => nil,
  "approvals" => {
    "planner" => nil,
    "implementer" => nil,
    "reviewer" => nil,
    "evaluator" => nil,
    "closure" => nil
  },
  "progress" => {
    "completed" => [],
    "remaining" => [],
    "blockers" => [],
    "next_action" => next_step_override
  },
  "verification" => {
    "checks" => [],
    "skipped_checks" => []
  }
)

errors = HarnessContext.validate(
  feature_data: feature_data,
  cycle_data: cycle_data,
  compare_views: false
)
unless errors.empty?
  errors.each { |error| warn "Closure validation failed: #{error}" }
  exit 1
end

progress = HarnessContext.render_progress(
  feature_data: feature_data,
  cycle_data: cycle_data
)
handoff = HarnessContext.render_handoff(
  feature_data: feature_data,
  cycle_data: cycle_data
)

HarnessContext.atomic_write(
  HarnessContext::FEATURE_PATH,
  JSON.pretty_generate(feature_data) + "\n"
)
HarnessContext.atomic_write(
  HarnessContext::CYCLE_PATH,
  JSON.pretty_generate(cycle_data) + "\n"
)
HarnessContext.atomic_write(HarnessContext::PROGRESS_PATH, progress)
HarnessContext.atomic_write(HarnessContext::HANDOFF_PATH, handoff)

manifest = JSON.parse(File.read(".harness/harness_manifest.json"))
manifest.fetch("runtime_agent_outputs").each do |path|
  File.write(path, "") if File.exist?(path)
end

next_feature = HarnessContext.next_eligible_feature(feature_data)
next_label = next_feature ? "#{next_feature.fetch("id")} #{next_feature.fetch("name")}" : "None currently eligible"

puts "Closed #{feature_id}: #{feature.fetch("name")}"
puts "Next eligible feature: #{next_label}"
puts "Updated structured feature/cycle state, regenerated Progress and Handoff, and cleared runtime agent outputs."
' -- "$@" || {
  status=$?
  if [[ "$status" -eq 2 ]]; then
    usage >&2
  fi
  exit "$status"
}
