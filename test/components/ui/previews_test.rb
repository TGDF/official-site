# frozen_string_literal: true

require "test_helper"

module Ui
  # Every preview renders, so Lookbook never shows a broken page.
  class PreviewsTest < ViewComponent::TestCase
    root = Rails.root.join("test/components/previews")
    root.glob("**/*_preview.rb").each do |file|
      preview = file.relative_path_from(root).sub_ext("").to_s.camelize.constantize
      preview.public_instance_methods(false).each do |scenario|
        test "renders #{preview.name}##{scenario}" do
          with_request_url("/") { render_preview(scenario, from: preview) }

          assert_predicate page.native.to_html.strip, :present?
        end
      end
    end
  end
end
