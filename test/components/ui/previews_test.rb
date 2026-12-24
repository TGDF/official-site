# frozen_string_literal: true

require "test_helper"

module Ui
  # Every preview renders, explains itself in Lookbook's Notes, and lets each variant axis of its
  # component be switched in Lookbook's Params (docs/design-system.md#previews).
  class PreviewsTest < ViewComponent::TestCase
    ROOT = Rails.root.join("test/components/previews")

    LOOKS = JSON.parse(Rails.root.join(DesignSystem::Registry::CONFIG).read).fetch("looks")

    # The registry entry a component draws, when it is not named after the component.
    ENTRIES = { "Templates::FormComponent" => :form_page }.freeze

    # The axes of the component's entry that a caller may pick, each with its values.
    def self.axes(component)
      entry = ENTRIES.fetch(component.name) { component.name.demodulize.delete_suffix("Component").underscore.to_sym }
      arguments = component.instance_method(:initialize).parameters.filter_map { |type, name| name if %i[key keyreq].include?(type) }
      arguments.intersection(LOOKS.dig(entry.to_s, "variants").to_h.keys.map(&:to_sym)).index_with { |axis| DesignSystem.registry.values(entry, axis) }
    end

    # The choices each `@param … select {{ … }}` or toggle above a scenario offers.
    def self.choices(preview, source, scenario)
      index = source.index { |line| line.match?(/^\s*def #{scenario}\b/) }
      source[0...index].reverse.take_while { |line| line.match?(/^\s*#/) }
                       .filter_map { |line| line.match(/@param\s+(\w+)\s+(?:toggle|select\s+\{\{(.+)\}\})/)&.captures }
                       .to_h { |name, code| [ name, -> { code ? preview.class_eval(code) : [ true, false ] } ] }
    end

    ROOT.glob("**/*_preview.rb").each do |file|
      preview = file.relative_path_from(ROOT).sub_ext("").to_s.camelize.constantize
      source = file.readlines

      preview.public_instance_methods(false).each do |scenario|
        test "renders #{preview.name}##{scenario}" do
          with_request_url("/") { render_preview(scenario, from: preview) }

          assert_predicate page.native.to_html.strip, :present?
        end

        choices(preview, source, scenario).each do |param, values|
          test "opens every #{param} of #{preview.name}##{scenario}" do
            values.call.each do |value|
              with_request_url("/") { render_preview(scenario, from: preview, params: { param => value.to_s }) }

              assert_predicate page.native.to_html.strip, :present?, "#{param}: #{value}"
            end
          end
        end

        test "notes #{preview.name}##{scenario}" do
          assert_predicate note_above(source, /^\s*def #{scenario}\b/), :present?
        end
      end

      test "notes #{preview.name}" do
        assert_predicate note_above(source, /^\s*class \w+Preview\b/), :present?
      end

      # Both sites draw a shared part in their own palette, so its preview leaves the palette to the toolbar.
      if preview.name.start_with?("Ui::")
        test "#{preview.name} belongs to no site" do
          assert_empty source.grep(/@display theme/)
          assert_empty preview.public_instance_methods(false).grep(/front|admin/)
        end
      end

      component = preview.name.delete_suffix("Preview").safe_constantize
      next unless component

      axes(component).each do |axis, values|
        # A value has a choice in a scenario's select, a scenario of its own name, or a use listed in USES.
        test "#{preview.name} shows every #{axis}" do
          scenarios = preview.public_instance_methods(false)
          offered = scenarios.flat_map { |scenario| self.class.choices(preview, source, scenario)[axis.to_s]&.call.to_a }

          used = preview.const_defined?(:USES) ? preview::USES.values.pluck(axis) : []

          assert_empty values.map(&:to_s) - (offered + scenarios + used).map(&:to_s)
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
