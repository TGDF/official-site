# frozen_string_literal: true

# Alias for callers not yet moved: a speaker card is SpeakerItemComponent.
class SpeakerListItemComponent < ViewComponent::Base
  with_collection_parameter :speaker

  def initialize(speaker:)
    super()
    @speaker = speaker
  end

  def call
    render SpeakerItemComponent.new(speaker: @speaker)
  end
end
