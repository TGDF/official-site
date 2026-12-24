# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# @display max_width 460px
# A streaming track in the streaming section: its title, description and watch now button.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/plan_list_component.rb
class StreamingTrackComponentPreview < ViewComponent::Preview
  # One track, with its own title and description.
  # @param track select {{ [1, 2, 3] }}
  def default(track: 1)
    render_on_strip(track.to_i)
  end

  private

  def render_on_strip(track)
    site = Site.new(streaming_track_1_url: "#", streaming_track_2_url: "#", streaming_track_3_url: "#")
    render_with_template(template: "streaming_track_component_preview/on_strip", locals: { track:, site: })
  end
end
