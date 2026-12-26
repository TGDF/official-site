# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# Where the year takes entries: a form embedded from JotForm, with an optional description above it.
# JotForm sets the form's height through its messages, so the placeholder keeps the initial one.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb (with the site's description), app/views/agendas/show.html.erb (without),
#   app/views/indie_spaces/index.html.erb (the indie games)
class SubmissionFormComponentPreview < ViewComponent::Preview
  # Stands in for the JotForm page so the embedded form's area is visible without a network call.
  FORM_PLACEHOLDER = "data:text/html,#{ERB::Util.url_encode('<body style="margin:0;height:100vh;background:#d1d5db"></body>')}".freeze

  # The form with the site's rich text description above it, as the home page shows it.
  # @param description textarea
  def default(description: "<p>Send us your talk.</p>")
    render(SubmissionFormComponent.new(kind: :proposal, src: FORM_PLACEHOLDER, description: Site.new(cfp_description: description).cfp_description))
  end

  # The form alone, as the agenda page shows it.
  def without_description
    render(SubmissionFormComponent.new(kind: :proposal, src: FORM_PLACEHOLDER))
  end

  # The indie games' form, as their space shows it.
  def indie_game
    render(SubmissionFormComponent.new(kind: :indie_game, src: FORM_PLACEHOLDER))
  end

  # Before there is a form, the panel says the entries are not open yet.
  def empty
    render(SubmissionFormComponent.new(kind: :proposal, src: nil))
  end
end
