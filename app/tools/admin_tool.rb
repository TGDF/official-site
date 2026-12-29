# frozen_string_literal: true

# Makes a public tool answer an administrator under the same name: whatever the status of its section, which
# each answer states first, as its content may not be public yet.
module AdminTool
  extend ActiveSupport::Concern

  class_methods do
    def tool_name = superclass.tool_name
  end

  private

  def refuse(_action) = nil

  def text(markdown) = super("#{section_status}\n\n#{markdown}")

  def section_status
    status = @site.section_status(section)
    "> #{I18n.t('admin.section_statuses.edit.title')}: #{Site.human_attribute_name("#{section}_status.#{status}")} (#{status})"
  end
end
