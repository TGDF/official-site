# frozen_string_literal: true

# SectionStatusList: what the public sees of each section of a year's site now, to read: the section's name over
# its status, marked while it is open. The SectionStatusForm changes them.
class SectionStatusListComponent < ViewComponent::Base
  include LooksHelper

  def initialize(site:)
    super()
    @site = site
  end

  private

  def name(section) = Site.human_attribute_name("#{section}_status")

  def status(section) = Site.human_attribute_name("#{section}_status.#{@site.section_status(section)}")

  def tone(section) = @site.open?(section) ? :success : :muted
end
