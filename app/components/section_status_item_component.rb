# frozen_string_literal: true

# SectionStatusItem: one section of a year's site in a SectionStatusForm, a radio for each status it
# can take beside what it holds, its content. Changed, it says what it was. Taking entries without a form, it
# says so and leads to where the form is set: `settings_path:`, given while there is none.
class SectionStatusItemComponent < ViewComponent::Base
  include LooksHelper

  # The statuses from hidden to public, each with the column it keeps in every row from md.
  STATUSES = {
    closed: "md:col-start-1",
    call_for_submissions: "md:col-start-2",
    to_be_announced: "md:col-start-3",
    open: "md:col-start-4"
  }.freeze

  def initialize(form:, section:, settings_path: nil)
    super()
    @form = form
    @section = section
    @status = form.object.section_status(section)
    @statuses = Site::SECTION_STATUSES.fetch(section)
    @settings_path = settings_path
  end

  def field_name = @form.field_name(attribute)

  def closable? = @statuses.include?(:closed)

  private

  def attribute = :"#{@section}_status"

  def label = Site.human_attribute_name(attribute)

  def options = @statuses.map { |status| [ status, status_name(status) ] }

  def status_name(status) = Site.human_attribute_name("#{attribute}.#{status}")
end
