# frozen_string_literal: true

class SpeakersTool < ApplicationTool
  self.title = "Speakers"
  self.description = <<~TEXT.squish
    The speakers of a year: list gives each speaker's name, title and link; get gives one speaker's
    biography with their sessions, times and descriptions. Take the slug that get needs from the
    last part of a speaker's link in list.
  TEXT
  self.actions = %w[list get]
  argument :slug, "string", "The speaker's slug, the last part of their link in list; get needs it."

  def list(**) = render(template: "speakers/index", assigns: { speakers: with_tenant { query.all.to_a } })

  def get(slug: nil)
    return error("get needs slug. Call speakers with action list for the speaker links.") unless slug

    speaker = with_tenant { query.find(slug) }
    return error("No speaker #{slug} in #{@site.domain}. Call speakers with action list for the speaker links.") unless speaker

    render(template: "speakers/show", assigns: { speaker: })
  end

  private

  def query = Tgdf::Container["speakers_query"]
end
