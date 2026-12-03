# frozen_string_literal: true

# @display theme front
# @display max_width 237px
class SpeakerListItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    render(SpeakerListItemComponent.new(speaker: with_image(Speaker.new(name: "John", title: "Sr. Game Engineer"), :avatar)))
  end
end
