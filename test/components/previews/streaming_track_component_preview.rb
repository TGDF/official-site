# frozen_string_literal: true

# @display theme front
# A streaming track in the streaming section: its title, description and watch now button.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/plan_list_component.rb
class StreamingTrackComponentPreview < ViewComponent::Preview
  # One track, with its own title and description.
  # @param track select {{ [1, 2, 3] }}
  def default(track: 1)
    render_on_band(track.to_i)
  end

  # A track on the admin theme's band, where the primary colour and the type differ.
  # @display theme admin
  def admin
    render_on_band(1)
  end

  private

  def render_on_band(track)
    site = Site.new(streaming_track_1_url: "#", streaming_track_2_url: "#", streaming_track_3_url: "#")
    render_with_template(template: "streaming_track_component_preview/plan_list", locals: { track:, site: })
  end
end
