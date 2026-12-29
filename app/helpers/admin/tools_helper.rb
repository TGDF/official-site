# frozen_string_literal: true

module Admin
  # What the admin MCP tools write about a record, for the templates under admin_tools.
  module ToolsHelper
    # A session's speakers with the slugs the speakers tool finds them by, or that there are none yet.
    def session_speakers(session)
      return t("admin.shared.empty", model: Speaker.model_name.human) if session.speakers.empty?

      session.speakers.map { |speaker| "#{speaker.name}（slug: #{speaker.slug}）" }.join(", ")
    end

    # The day and hours a session has, or that it has no slot yet.
    def session_time(session)
      session.slot ? "#{session.slot.day.name} #{session.slot.period}" : t("admin.shared.unscheduled")
    end

    # The fields a record gives in Chinese only, which its English pages fill with the Chinese text.
    def untranslated_fields(record)
      record.class.mobility_attributes.select { |field|
        record.public_send(field, locale: I18n.default_locale).present? && record.public_send(field, locale: :en).blank?
      }.map { |field| record.class.human_attribute_name(field) }.join(", ")
    end
  end
end
