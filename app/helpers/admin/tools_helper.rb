# frozen_string_literal: true

module Admin
  # What the admin MCP tools write about a record, for the templates under admin_tools.
  module ToolsHelper
    # A session's speakers with the slugs the speakers tool finds them by, or that there are none yet.
    def session_speakers(session)
      return t("admin.shared.empty", model: Speaker.model_name.human) if session.speakers.empty?

      session.speakers.map { |speaker| "#{speaker.name}（slug: #{speaker.slug}）" }.join(", ")
    end
  end
end
