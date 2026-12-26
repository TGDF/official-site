# frozen_string_literal: true

# @logical_path organisms
# @display theme admin
# What the public sees of each section of a year's site, in one form: choose a status or a preset and each
# changed row says what it was, and the bar how many are not saved.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/admin/section_statuses/edit.html.erb
class SectionStatusFormComponentPreview < ViewComponent::Preview
  # Every kind of row: one that never closes, all the statuses, and those taking entries before there is a form.
  def default
    site = Site.new(home_status: "call_for_submissions", news_status: "open")
    render_with_template(locals: { site: })
  end
end
