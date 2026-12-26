# frozen_string_literal: true

# @logical_path organisms
# @display theme admin
# What the public sees of each section of a year's site now, to read, with the way to change it.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/admin/dashboard/index.html.erb
class SectionStatusListComponentPreview < ViewComponent::Preview
  # A year whose home page takes proposals while the rest is closed or still to be announced.
  def default
    render(SectionStatusListComponent.new(site: Site.new(home_status: "call_for_submissions", speakers_status: "to_be_announced")))
  end
end
