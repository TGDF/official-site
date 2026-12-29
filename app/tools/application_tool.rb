# frozen_string_literal: true

# A public MCP tool answers in the Markdown the front's .md pages render, for one year in one language.
# On the apex every call names its year with `event`; a year host answers for its own year only.
class ApplicationTool
  class_attribute :title, :description
  # The section of the year it reads, which answers only while the year opens it (Site#open?).
  class_attribute :section
  class_attribute :actions, default: []
  class_attribute :arguments, default: {}

  class << self
    def argument(name, type, description)
      self.arguments = arguments.merge(name => { type:, description: })
    end

    def tool_name = name.demodulize.delete_suffix("Tool").underscore

    def to_mcp(apex:)
      tool = self
      MCP::Tool.define(name: tool_name, title:, description:, input_schema: input_schema(apex:),
                       annotations: { read_only_hint: true, destructive_hint: false, idempotent_hint: true,
                                      open_world_hint: false }) do |server_context:, **arguments|
        tool.new(server_context[:site]).call(**arguments)
      end
    end

    private

    def input_schema(apex:)
      properties = {}
      properties[:action] = { type: "string", enum: actions, description: "What to read; defaults to #{actions.first}." } if actions.many?
      properties[:event] = { type: "string", description: "The event's domain from the events tool, such as 2026.tgdf.tw." } if apex
      properties.merge!(arguments)
      properties[:locale] = { type: "string", enum: I18n.available_locales.map(&:to_s),
                              description: "Language of the answer; defaults to #{I18n.default_locale}." }
      { type: "object", properties:, required: apex ? [ "event" ] : [] }
    end
  end

  def initialize(site)
    @site = site
  end

  # The input schema limits action and locale to their enums before a call reaches here.
  def call(event: nil, locale: I18n.default_locale.to_s, action: actions.first, **arguments)
    @site ||= Site.find_by(domain: event)
    return error("No event at #{event}. Call the events tool for the event domains.") unless @site

    refusal = refuse(action)
    return error(refusal) if refusal

    Rails.error.set_context(mcp_tool: self.class.tool_name, mcp_action: action, mcp_event: @site.domain)
    @locale = locale
    action ? public_send(action, **arguments) : read(**arguments)
  end

  private

  # Why the year keeps the answer to an action from the public, if it does.
  def refuse(action)
    return "The #{section.to_s.humanize(capitalize: false)} section of #{@site.domain} is not open yet." unless @site.open?(section)

    "The #{section} of #{@site.domain} is still to be announced." if action == "get" && !@site.announced?(section)
  end

  def render(*, **options)
    with_tenant do
      I18n.with_locale(@locale) do
        renderer = ApplicationController.renderer.new(
          http_host: @site.domain, https: true,
          "action_dispatch.request.path_parameters" => { lang: (@locale unless @locale == I18n.default_locale.to_s) }
        )
        text(renderer.render(*, formats: [ :md ], layout: false, **options))
      end
    end
  end

  def with_tenant(&) = ActsAsTenant.with_tenant(@site, &)

  def text(markdown) = MCP::Tool::Response.new([ { type: "text", text: markdown.strip } ])

  def error(message) = MCP::Tool::Response.new([ { type: "text", text: message } ], error: true)
end
