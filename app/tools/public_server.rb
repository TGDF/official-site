# frozen_string_literal: true

# The anonymous MCP server reads front content only. The apex covers every year and lists them with
# events; a year host serves its own year, so its tools take no event.
module PublicServer
  TOOLS = [ TicketsTool, AgendaTool, SpeakersTool, NewsTool, CodeOfConductTool ].freeze
  # Content changes a few times a day at most and is the same for everyone.
  TTL = 5.minutes

  INSTRUCTIONS = <<~TEXT.squish
    Read-only facts about the Taipei Game Developers Forum (TGDF): tickets, agenda, speakers, news
    and the code of conduct. Answers are Markdown text in zh-TW or en, without images; times are
    Taipei time (Asia/Taipei, UTC+08:00). Each answer covers one year only.
  TEXT
  APEX_INSTRUCTIONS = "Call events first and pass the year's domain as event to every other tool."

  def self.build(site:, tools: TOOLS, instructions: INSTRUCTIONS, cache_scope: "public")
    apex = site.nil?
    tools = (apex ? [ EventsTool, *tools ] : tools).map { |tool| tool.to_mcp(apex:) }
    MCP::Server.new(name: "tgdf", title: site&.name || "Taipei Game Developers Forum",
                    instructions: [ instructions, (APEX_INSTRUCTIONS if apex) ].compact.join(" "), tools:, server_context: { site: },
                    ttl_ms: TTL.in_milliseconds.to_i, cache_scope:)
  end
end
