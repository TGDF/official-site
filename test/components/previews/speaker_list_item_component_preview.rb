# frozen_string_literal: true

# @display theme front
# @display max_width 237px
# A speaker card on the speakers page: the avatar and name linking to the speaker, then the speaker's title.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/speakers/index.html.erb
class SpeakerListItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A speaker with an avatar and a title.
  def default
    render(SpeakerListItemComponent.new(speaker: with_image(Speaker.new(name: "John", title: "Sr. Game Engineer"), :avatar)))
  end
end
