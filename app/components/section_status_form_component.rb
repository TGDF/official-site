# frozen_string_literal: true

# SectionStatusForm: what the public sees of each section of a year's site, one SectionStatusItem a section.
# A preset fills every row and saves nothing; the bar counts the changes the form has not saved.
class SectionStatusFormComponent < ViewComponent::Base
  include LooksHelper

  # The status a preset gives a section that never closes, as the home page, and any other.
  PRESETS = {
    closed: %i[open closed],
    call_for_submissions: %i[call_for_submissions closed],
    open: %i[open open]
  }.freeze

  renders_many :sections, ->(section, **options) { SectionStatusItemComponent.new(form: @form, section:, **options) }

  def initialize(form:)
    super()
    @form = form
  end

  private

  # Every section's status by preset, keyed by the name its radios submit under.
  def presets
    PRESETS.transform_values do |never_closed, closable|
      sections.to_h { |section| [ section.field_name, section.closable? ? closable : never_closed ] }
    end
  end
end
