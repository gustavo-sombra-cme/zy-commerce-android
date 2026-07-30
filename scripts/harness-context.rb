#!/usr/bin/env ruby
# frozen_string_literal: true

require "date"
require "json"
require "set"

module HarnessContext
  ROOT = File.expand_path("..", __dir__)
  FEATURE_PATH = File.join(ROOT, "feature_list.json")
  CYCLE_PATH = File.join(ROOT, ".harness/cycle_state.json")
  PROGRESS_PATH = File.join(ROOT, ".harness/docs/PROGRESS.MD")
  HANDOFF_PATH = File.join(ROOT, ".harness/docs/SESSION_HANDOFF.MD")

  FEATURE_AUTHORITIES = {
    "product_scope" => "docs/PRODUCT.MD",
    "business_rules" => "requirements/mvp_requirements_ecommerce.md",
    "story_acceptance" => "requirements/ecommerce-android-plan.md",
    "technical_design" => "docs/ARCHITECTURE.MD"
  }.freeze

  PHASES = %w[
    idle
    planning
    awaiting_plan_approval
    implementing
    awaiting_implementation_approval
    reviewing
    awaiting_review_approval
    evaluating
    awaiting_closure_approval
    blocked
  ].freeze

  module_function

  def read_json(path)
    JSON.parse(File.read(path))
  rescue Errno::ENOENT
    raise ArgumentError, "missing #{relative(path)}"
  rescue JSON::ParserError => error
    raise ArgumentError, "invalid JSON in #{relative(path)}: #{error.message}"
  end

  def relative(path)
    path.delete_prefix("#{ROOT}/")
  end

  def feature_data
    read_json(FEATURE_PATH)
  end

  def cycle_data
    read_json(CYCLE_PATH)
  end

  def ordered_features(data)
    features = data.fetch("features")
    by_id = features.to_h { |feature| [feature.fetch("id"), feature] }
    ordered_ids = data.fetch("sprints").values.flatten
    ordered_ids.map { |id| by_id[id] }.compact +
      features.reject { |feature| ordered_ids.include?(feature.fetch("id")) }
  end

  def next_eligible_feature(data, additional_done_ids: [])
    done_ids = data.fetch("features")
      .select { |feature| feature.fetch("status") == "done" }
      .map { |feature| feature.fetch("id") }
      .to_set
    done_ids.merge(additional_done_ids)

    ordered_features(data).find do |feature|
      feature.fetch("status") == "planned" &&
        feature.fetch("dependencies", []).all? { |dependency| done_ids.include?(dependency) }
    end
  end

  def selected_feature(data)
    active = data.fetch("features").select { |feature| feature.fetch("status") == "in_progress" }
    active.first || next_eligible_feature(data)
  end

  def selected_item(feature_data, cycle_data)
    cycle = cycle_data.fetch("cycle")
    if cycle["kind"] == "harness" && cycle["phase"] != "idle"
      return {
        "id" => cycle.fetch("id"),
        "name" => cycle.fetch("name"),
        "epic" => "Harness",
        "status" => "in_progress"
      }
    end

    selected_feature(feature_data)
  end

  def validate(feature_data:, cycle_data:, compare_views: true)
    errors = []
    features = feature_data.fetch("features")
    ids = features.map { |feature| feature.fetch("id") }
    by_id = features.to_h { |feature| [feature.fetch("id"), feature] }
    statuses = feature_data.fetch("status_values")
    active = features.select { |feature| feature.fetch("status") == "in_progress" }
    cycle = cycle_data.fetch("cycle")

    errors << "feature_list.json version must be 3" unless feature_data["version"] == 3
    errors << "feature authority map is missing or stale" unless feature_data["authorities"] == FEATURE_AUTHORITIES
    FEATURE_AUTHORITIES.each_value do |path|
      errors << "feature authority is missing: #{path}" unless File.file?(File.join(ROOT, path))
    end
    errors << "feature IDs must be unique" unless ids.uniq.length == ids.length
    errors << "only one feature may be in_progress" if active.length > 1
    errors << "unknown cycle phase #{cycle["phase"].inspect}" unless PHASES.include?(cycle["phase"])

    features.each do |feature|
      id = feature.fetch("id")
      status = feature.fetch("status")
      errors << "#{id} has unknown status #{status.inspect}" unless statuses.include?(status)

      feature.fetch("dependencies", []).each do |dependency|
        errors << "#{id} depends on unknown feature #{dependency}" unless by_id.key?(dependency)
        errors << "#{id} cannot depend on itself" if dependency == id
      end

      next unless status == "done"

      completion = feature["completion"]
      errors << "#{id} is done without completion evidence" unless completion.is_a?(Hash)
      next unless completion.is_a?(Hash)

      errors << "#{id} completion summary is missing" if completion["summary"].to_s.strip.empty?
      checks = completion.fetch("checks", [])
      errors << "#{id} has no recorded completion check" if checks.empty?
      checks.each_with_index do |check, index|
        errors << "#{id} check #{index + 1} is missing a command" if check["command"].to_s.strip.empty?
        errors << "#{id} check #{index + 1} has no outcome" if check["outcome"].to_s.strip.empty?
      end

      completion.fetch("skipped_checks", []).each_with_index do |skip, index|
        if skip.is_a?(String)
          errors << "#{id} skipped check #{index + 1} is empty" if skip.strip.empty?
          next
        end

        unless skip.is_a?(Hash)
          errors << "#{id} skipped check #{index + 1} must be an object or string"
          next
        end

        errors << "#{id} skipped check #{index + 1} is missing a check name" if skip["check"].to_s.strip.empty?
        errors << "#{id} skipped check #{index + 1} is missing a reason" if skip["reason"].to_s.strip.empty?
      end
    end

    if cycle["phase"] == "idle"
      errors << "idle cycle must not identify an active item" if cycle["kind"] || cycle["id"] || cycle["name"]
    else
      errors << "active cycle kind must be feature or harness" unless %w[feature harness].include?(cycle["kind"])
      errors << "active cycle ID is missing" if cycle["id"].to_s.strip.empty?
      errors << "active cycle name is missing" if cycle["name"].to_s.strip.empty?
      errors << "active cycle next action is missing" if cycle.fetch("progress").fetch("next_action").to_s.strip.empty?
    end

    if active.empty?
      if cycle["kind"] == "feature"
        errors << "feature cycle #{cycle["id"].inspect} has no in_progress feature"
      elsif cycle["kind"] != "harness" && cycle["phase"] != "idle"
        errors << "non-idle cycle without an in_progress feature must be a harness task"
      end
    elsif active.length == 1
      active_feature = active.first
      errors << "active feature requires cycle kind feature" unless cycle["kind"] == "feature"
      errors << "active cycle ID must match #{active_feature.fetch("id")}" unless cycle["id"] == active_feature.fetch("id")
      errors << "active cycle name must match feature_list.json" unless cycle["name"] == active_feature.fetch("name")
      errors << "active cycle cannot be idle" if cycle["phase"] == "idle"

      unmet = active_feature.fetch("dependencies", []).reject do |dependency|
        by_id.fetch(dependency).fetch("status") == "done"
      end
      errors << "#{active_feature.fetch("id")} has unmet dependencies: #{unmet.join(", ")}" unless unmet.empty?
    end

    if compare_views && errors.empty?
      expected_progress = render_progress(feature_data: feature_data, cycle_data: cycle_data)
      expected_handoff = render_handoff(feature_data: feature_data, cycle_data: cycle_data)
      errors << ".harness/docs/PROGRESS.MD is stale; run `ruby scripts/harness-context.rb render`" unless File.read(PROGRESS_PATH) == expected_progress
      errors << ".harness/docs/SESSION_HANDOFF.MD is stale; run `ruby scripts/harness-context.rb render`" unless File.read(HANDOFF_PATH) == expected_handoff
    end

    errors
  rescue KeyError => error
    ["missing required state field: #{error.message}"]
  rescue Errno::ENOENT => error
    ["missing generated view: #{relative(error.message.delete_prefix("No such file or directory @ rb_sysopen - "))}"]
  end

  def list_lines(items, empty:)
    return ["- #{empty}"] if items.empty?

    items.map { |item| "- #{item}" }
  end

  def format_check(check)
    command = check.fetch("command", "Unspecified check")
    outcome = check.fetch("outcome", "unknown").upcase
    "#{outcome}: `#{command}`"
  end

  def format_skip(skip)
    return skip if skip.is_a?(String)

    check = skip.fetch("check", "Unspecified check")
    reason = skip.fetch("reason", "No reason recorded")
    "#{check} — #{reason}"
  end

  def default_next_action(feature_data)
    next_feature = next_eligible_feature(feature_data)
    return "Review the backlog; no dependency-eligible planned feature remains." unless next_feature

    "Plan `#{next_feature.fetch("id")}` #{next_feature.fetch("name")}."
  end

  def render_progress(feature_data:, cycle_data:)
    cycle = cycle_data.fetch("cycle")
    progress = cycle.fetch("progress")
    verification = cycle.fetch("verification")

    <<~MARKDOWN
      # PROGRESS.MD

      > Generated by `ruby scripts/harness-context.rb render` from `.harness/cycle_state.json` and `feature_list.json`. Do not edit directly.

      ## Active Item

      - Feature or task ID:#{cycle["id"] ? " #{cycle["id"]}" : ""}
      - Feature or task name:#{cycle["name"] ? " #{cycle["name"]}" : ""}
      - Status:#{cycle["id"] ? " in_progress" : ""}
      - Phase: #{cycle.fetch("phase")}
      - Iteration: #{cycle.fetch("iteration")}
      - Started on:#{cycle["started_on"] ? " #{cycle["started_on"]}" : ""}
      - Last updated on: #{cycle.fetch("last_updated_on")}

      ## Progress Delta

      #{list_lines(progress.fetch("completed"), empty: "No active work.").join("\n")}

      ## Remaining Work

      #{list_lines(progress.fetch("remaining"), empty: "None recorded.").join("\n")}

      ## Blockers / Risks

      #{list_lines(progress.fetch("blockers"), empty: "None.").join("\n")}

      ## Verification

      #{list_lines(verification.fetch("checks").map { |check| format_check(check) }, empty: "No checks recorded for an active cycle.").join("\n")}
      #{list_lines(verification.fetch("skipped_checks").map { |skip| format_skip(skip) }, empty: "No skipped checks recorded.").join("\n")}

      ## Next Action

      - #{progress["next_action"] || default_next_action(feature_data)}
    MARKDOWN
  end

  def render_handoff(feature_data:, cycle_data:)
    cycle = cycle_data.fetch("cycle")
    progress = cycle.fetch("progress")
    additional_done_ids = cycle["kind"] == "feature" && cycle["id"] ? [cycle["id"]] : []
    next_feature = next_eligible_feature(
      feature_data,
      additional_done_ids: additional_done_ids
    )
    next_label = next_feature ? "#{next_feature.fetch("id")} #{next_feature.fetch("name")}" : "None currently eligible."
    active_label = cycle["id"] ? "#{cycle.fetch("id")} #{cycle.fetch("name")}" : "None."

    <<~MARKDOWN
      # SESSION_HANDOFF.MD

      > Generated by `ruby scripts/harness-context.rb render` from `.harness/cycle_state.json` and `feature_list.json`. Do not edit directly.

      ## Current Cycle

      - Phase: #{cycle.fetch("phase")}
      - Iteration: #{cycle.fetch("iteration")}
      - Last updated: #{cycle.fetch("last_updated_on")}

      ## Active Item

      - #{active_label}

      ## Next Planned Feature

      - #{next_label}

      ## Resume

      - Next action: #{progress["next_action"] || default_next_action(feature_data)}
      - Rebuild views after a state change: `ruby scripts/harness-context.rb render`

      ## Blockers / Risks

      #{list_lines(progress.fetch("blockers"), empty: "None.").join("\n")}
    MARKDOWN
  end

  def render_feature_history(feature_data, feature_id: nil)
    features = feature_data.fetch("features").select { |feature| feature.fetch("status") == "done" }
    features.select! { |feature| feature.fetch("id") == feature_id } if feature_id
    features.sort_by! { |feature| feature.fetch("completion").fetch("completed_on") }
    features.reverse!

    return "No completed feature evidence found.\n" if features.empty?

    features.map do |feature|
      completion = feature.fetch("completion")
      checks = list_lines(completion.fetch("checks", []).map { |check| format_check(check) }, empty: "No checks recorded.")
      skips = list_lines(completion.fetch("skipped_checks", []).map { |skip| format_skip(skip) }, empty: "None recorded.")
      risks = list_lines(completion.fetch("residual_risks", []), empty: "None recorded.")

      <<~MARKDOWN
        ### #{completion.fetch("completed_on")} — #{feature.fetch("id")} #{feature.fetch("name")}

        #{completion.fetch("summary")}

        Checks:

        #{checks.join("\n")}

        Skipped checks:

        #{skips.join("\n")}

        Residual risks / notes:

        #{risks.join("\n")}
      MARKDOWN
    end.join("\n")
  end

  def atomic_write(path, content)
    temporary = "#{path}.tmp.#{Process.pid}"
    File.write(temporary, content)
    File.rename(temporary, path)
  ensure
    File.delete(temporary) if temporary && File.exist?(temporary)
  end

  def render_views(feature_data:, cycle_data:)
    errors = validate(feature_data: feature_data, cycle_data: cycle_data, compare_views: false)
    raise ArgumentError, errors.join("\n") unless errors.empty?

    atomic_write(
      PROGRESS_PATH,
      render_progress(feature_data: feature_data, cycle_data: cycle_data)
    )
    atomic_write(
      HANDOFF_PATH,
      render_handoff(feature_data: feature_data, cycle_data: cycle_data)
    )
  end

  def cleanup_state(feature_data)
    features = feature_data.fetch("features")
    active = features.select { |feature| feature.fetch("status") == "in_progress" }
    next_feature = next_eligible_feature(feature_data)
    done = features.select { |feature| feature.fetch("status") == "done" }
    active_dependencies = active.flat_map { |feature| feature.fetch("dependencies", []) }
    next_dependencies = next_feature&.fetch("dependencies", []) || []

    [
      active.map { |feature| feature.fetch("id") }.join(","),
      active.length,
      next_feature&.fetch("id").to_s,
      next_feature&.fetch("name").to_s,
      done.map { |feature| feature.fetch("id") }.join(","),
      active_dependencies.join(","),
      next_dependencies.join(",")
    ].join("|")
  end

  def feature_context(feature_data, feature_id)
    features = feature_data.fetch("features")
    selected = features.find { |feature| feature.fetch("id") == feature_id }
    raise ArgumentError, "feature not found: #{feature_id}" unless selected

    dependencies = selected.fetch("dependencies", []).map do |dependency_id|
      dependency = features.find { |feature| feature.fetch("id") == dependency_id }
      raise ArgumentError, "#{feature_id} depends on unknown feature #{dependency_id}" unless dependency

      {
        "id" => dependency.fetch("id"),
        "name" => dependency.fetch("name"),
        "status" => dependency.fetch("status")
      }
    end

    {
      "feature" => selected,
      "dependencies" => dependencies
    }
  end
end

if __FILE__ == $PROGRAM_NAME
  command = ARGV.shift || "validate"

  begin
    feature_data = HarnessContext.feature_data
    cycle_data = HarnessContext.cycle_data

    case command
    when "validate"
      errors = HarnessContext.validate(feature_data: feature_data, cycle_data: cycle_data)
      if errors.empty?
        puts "[OK] structured harness state and generated views agree"
      else
        errors.each { |error| warn "[FAIL] #{error}" }
        exit 1
      end
    when "render"
      HarnessContext.render_views(feature_data: feature_data, cycle_data: cycle_data)
      puts "Rendered .harness/docs/PROGRESS.MD and .harness/docs/SESSION_HANDOFF.MD"
    when "history"
      puts HarnessContext.render_feature_history(feature_data, feature_id: ARGV.shift)
    when "feature"
      feature_id = ARGV.shift
      raise ArgumentError, "feature command requires FEATURE_ID" unless feature_id

      puts JSON.pretty_generate(HarnessContext.feature_context(feature_data, feature_id))
    when "select"
      selected = HarnessContext.selected_item(feature_data, cycle_data)
      if selected
        kind = selected.fetch("status") == "in_progress" ? "active" : "next"
        puts [selected.fetch("id"), selected.fetch("name"), selected.fetch("epic"), kind].join("|")
      else
        puts "|||"
      end
    when "cleanup-state"
      puts HarnessContext.cleanup_state(feature_data)
    else
      warn "Usage: ruby scripts/harness-context.rb validate|render|history [FEATURE_ID]|feature FEATURE_ID|select|cleanup-state"
      exit 2
    end
  rescue ArgumentError, KeyError => error
    warn "[FAIL] #{error.message}"
    exit 1
  end
end
