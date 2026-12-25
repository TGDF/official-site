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
  def default
    site = Site.new(streaming_track_1_url: "#")
    render_with_template(template: "streaming_track_component_preview/on_strip", locals: { track: 1, site: })
  end
end
