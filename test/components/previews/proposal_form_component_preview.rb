# frozen_string_literal: true

# @display theme front
# The call-for-proposals form embedded from JotForm, with an optional description above it.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/agendas/show.html.erb, app/views/pages/index.html.erb
class ProposalFormComponentPreview < ViewComponent::Preview
  # Stands in for the JotForm page so the embedded form's area is visible without a network call.
  FORM_PLACEHOLDER = "data:text/html,#{ERB::Util.url_encode('<body style="margin:0;height:100vh;background:#d1d5db"></body>')}".freeze

  # The form with a description above it.
  # @param description text
  def default(description: "Send us your talk.")
    render(ProposalFormComponent.new(src: FORM_PLACEHOLDER, description:))
  end

  # The form alone, as the agenda page shows it.
  def without_description
    render(ProposalFormComponent.new(src: FORM_PLACEHOLDER))
  end
end
