# frozen_string_literal: true

require "test_helper"

module Ui
  # Every preview renders, explains itself in Lookbook's Notes, and lets each variant axis of its
  # component be switched in Lookbook's Params (docs/design-system.md#previews).
  class PreviewsTest < ViewComponent::TestCase
    ROOT = Rails.root.join("test/components/previews")

    # A Hash constant named after an argument, such as SIZES for size:, holds that argument's variants.
    def self.axis_arguments(component)
      arguments = component.instance_method(:initialize).parameters.filter_map { |type, name| name.to_s if %i[key keyreq].include?(type) }
      component.constants(false).filter_map do |constant|
        argument = constant.to_s.downcase.singularize
        argument if arguments.include?(argument) && component.const_get(constant).is_a?(Hash)
      end
    end

    ROOT.glob("**/*_preview.rb").each do |file|
      preview = file.relative_path_from(ROOT).sub_ext("").to_s.camelize.constantize
      source = file.readlines

      preview.public_instance_methods(false).each do |scenario|
        test "renders #{preview.name}##{scenario}" do
          with_request_url("/") { render_preview(scenario, from: preview) }

          assert_predicate page.native.to_html.strip, :present?
        end

        test "notes #{preview.name}##{scenario}" do
          assert_predicate note_above(source, /^\s*def #{scenario}\b/), :present?
        end
      end

      test "notes #{preview.name}" do
        assert_predicate note_above(source, /^\s*class \w+Preview\b/), :present?
      end

      component = preview.name.delete_suffix("Preview").safe_constantize
      next unless component

      axis_arguments(component).each do |argument|
        test "#{preview.name} switches #{argument}" do
          assert source.any?(/@param\s+#{argument}\b/), "no @param #{argument}"
        end
      end
    end

    private

    # The comment lines right above a declaration, without Lookbook's @tags.
    def note_above(source, declaration)
      index = source.index { |line| line.match?(declaration) }
      source[0...index].reverse.take_while { |line| line.match?(/^\s*#/) }
                       .map { |line| line.sub(/^\s*#\s?/, "") }.reject { |line| line.start_with?("@") }.join.strip
    end
  end
end
