# frozen_string_literal: true

# A speaker card on the speakers page: the avatar under a bar with the speaker's name,
# then the speaker's title. The name's link covers the card, so all of it opens the speaker and
# turns the bar bright under the pointer. Without a speaker it stands for those not announced yet.
class SpeakerItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :speaker

  def initialize(speaker:)
    super()
    @speaker = speaker
  end

  def name = @speaker ? @speaker.name : t(".tba")

  def title = @speaker ? @speaker.title : t(".more")

  def href = (url_for(@speaker) if @speaker)
end
