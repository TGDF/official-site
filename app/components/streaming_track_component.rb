# frozen_string_literal: true

# A stream of the year as a card: what it shows and the button to it, or that its link is to be announced.
class StreamingTrackComponent < ViewComponent::Base
  with_collection_parameter :track

  def initialize(track:, site:)
    super()
    @track = track
    @site = site
  end

  def url = @site.public_send(:"streaming_track_#{@track}_url")
end
