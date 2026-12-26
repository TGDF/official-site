# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# @display max_width 280px
# A speaker card: the avatar filling the card's width under a bar with the name linking to the
# speaker, then the speaker's title.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/speakers/index.html.erb
class SpeakerItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A speaker, whose title wraps once it is longer than the card.
  # @param name text
  # @param title text
  def default(name: "李季弦／器根G刃", title: "Los-muteki 像素美術實驗室 像素藝術創作者／自由接案者")
    render(SpeakerItemComponent.new(speaker: with_image(Speaker.new(name:, title:), :avatar)))
  end

  # The speakers not announced yet, in the last place of the list.
  def tba
    render(SpeakerItemComponent.new(speaker: nil))
  end
end
