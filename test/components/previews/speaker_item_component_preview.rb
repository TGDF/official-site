# frozen_string_literal: true

# @display theme front
# A speaker card on the speakers page: the avatar filling the card's width, then the name linking to
# the speaker and the speaker's title. Shown in the page's grid, which sets each card's width:
# one column below lg, five from lg.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/speakers/index.html.erb
class SpeakerItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A row of speakers, with a long title that wraps and a name in two scripts.
  def default
    render_with_template(template: "speaker_item_component_preview/default", locals: { speakers: })
  end

  # The same row in the admin theme, where the primary colour and the type differ.
  # @display theme admin
  def admin
    render_with_template(template: "speaker_item_component_preview/default", locals: { speakers: })
  end

  private

  def speakers
    [
      [ "Aaron Yeh", "NVIDIA 亞太產品經理" ], [ "David Cordero Iglesias", "CD PROJEKT RED 首席電影動畫師" ],
      [ "陳族維", "Freelance Concept Artist" ], [ "李季弦／器根G刃", "Riot games Art Direction Manager" ],
      [ "Los-Muteki", "Los-muteki 像素美術實驗室 像素藝術創作者／自由接案者／YouTube 創作者" ]
    ].map { |name, title| with_image(Speaker.new(name:, title:), :avatar) }
  end
end
