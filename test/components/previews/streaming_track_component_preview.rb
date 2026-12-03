# frozen_string_literal: true

# @display theme front
class StreamingTrackComponentPreview < ViewComponent::Preview
  def default
    render_with_template(locals: { site: Site.new(streaming_track_1_url: "#") })
  end
end
