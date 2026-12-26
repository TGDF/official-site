# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# One speaker: the picture beside the name as the h1, the title and the description on a quiet panel.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/speakers/show.html.erb
class SpeakerProfileComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A speaker with a title and a description.
  def default
    render(SpeakerProfileComponent.new(speaker: with_image(Speaker.new(name: "範例講者", title: "Riot games Art Direction Manager",
                                                                       description: "<p>來自業界的美術總監。</p>"), :avatar)))
  end
end
