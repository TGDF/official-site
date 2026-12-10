# frozen_string_literal: true

# Only the apex lists the years: a year host serves its own year and has no other to name.
class EventsTool < ApplicationTool
  self.title = "Events"
  self.description = <<~TEXT.squish
    Every year of the Taipei Game Developers Forum, newest first, each with the domain that the
    other tools take as event. Call it first to find the year a question is about; nothing is
    answered across years, so ask each year in turn when comparing them.
  TEXT

  def self.to_mcp(apex:) = super.tap { |tool| tool.input_schema(input_schema(apex: false)) }

  def call(locale: I18n.default_locale.to_s, **)
    I18n.with_locale(locale) do
      years = Tgdf::Container["events_query"].all.map { |site| "- #{site.domain}: #{site.name}" }
      text("# Taipei Game Developers Forum\n\n#{years.join("\n")}")
    end
  end
end
