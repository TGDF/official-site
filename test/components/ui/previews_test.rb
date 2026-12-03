# frozen_string_literal: true

require "test_helper"

module Ui
  # Every design system preview renders, so Lookbook never shows a broken page.
  class PreviewsTest < ViewComponent::TestCase
    Rails.root.glob("test/components/previews/ui/*_preview.rb").each do |file|
      preview = "Ui::#{file.basename('.rb').to_s.camelize}".constantize
      preview.public_instance_methods(false).each do |scenario|
        test "renders #{preview.name}##{scenario}" do
          render_preview(scenario, from: preview)

          assert_predicate page.native.to_html.strip, :present?
        end
      end
    end
  end
end
