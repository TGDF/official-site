# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# The copyright line at the foot of every front page.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/layouts/application.html.erb
class FooterComponentPreview < ViewComponent::Preview
  # The copyright line for the current year.
  def default
    render(FooterComponent.new)
  end
end
