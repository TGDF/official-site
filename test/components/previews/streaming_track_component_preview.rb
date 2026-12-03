# frozen_string_literal: true

# @display theme front
# A streaming track in the streaming section: its title, description and watch now button.
#
# - Level: Part of PlanList
# - Kind: Domain
# - Used in: app/components/plan_list_component.rb
class StreamingTrackComponentPreview < ViewComponent::Preview
  # One track, with its own title and description.
  # @param track select {{ [1, 2, 3] }}
  def default(track: 1)
    site = Site.new(streaming_track_1_url: "#", streaming_track_2_url: "#", streaming_track_3_url: "#")
    render_with_template(template: "streaming_track_component_preview/plan_list", locals: { track: track.to_i, site: })
  end
end
