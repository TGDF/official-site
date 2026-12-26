# frozen_string_literal: true

# One speaker: their picture, their name as the page's h1 on a bar over the picture's corner, and their title
# and description on a quiet panel. Side by side on large screens, the picture above the panel on smaller
# ones. The Profile template places it over the foot of the page's Hero.
class SpeakerProfileComponent < ViewComponent::Base
  include LooksHelper

  def initialize(speaker:, **html)
    super()
    @speaker = speaker
    @html = html
  end
end
