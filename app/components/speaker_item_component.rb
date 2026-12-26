# frozen_string_literal: true

# A speaker card on the speakers page: the avatar under a bar with the name linking to the speaker,
# then the speaker's title. The avatar repeats the name's link for pointer
# users only, so keyboard and screen reader users meet one link per speaker.
class SpeakerItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :speaker

  def initialize(speaker:)
    super()
    @speaker = speaker
  end
end
