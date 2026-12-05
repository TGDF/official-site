# frozen_string_literal: true

require "test_helper"
require "rubocop"
require Rails.root.join("lib/rubocop/cop/design_system/element_look")

class DesignSystemElementLookTest < ActiveSupport::TestCase
  test "flags type, colour, border, radius and shadow classes" do
    messages = offenses(%("px-2 rounded-md bg-muted text-xs hover:shadow-md data-active:border-primary"))

    assert_equal %w[rounded-md bg-muted text-xs hover:shadow-md data-active:border-primary],
                 messages.map { _1[/`(.+?)`/, 1] }
  end

  test "accepts layout, spacing and a removed default border" do
    assert_empty offenses(%("absolute top-4 flex gap-2 px-2 py-1 text-center cursor-grab border-0 lg:border-none"))
  end

  test "lets an atom listed in config/design_system.json style its part" do
    assert_empty offenses(%("rounded-control bg-primary"), path: Rails.root.join("app/components/ui/button_component.rb").to_s)
    assert_not_empty offenses(%("rounded-control bg-primary"), path: Rails.root.join("app/components/ui/field_component.rb").to_s)
  end

  private

  def offenses(source, path: nil)
    processed = RuboCop::ProcessedSource.new(source, RUBY_VERSION.to_f, path)
    cop = RuboCop::Cop::DesignSystem::ElementLook.new
    RuboCop::Cop::Commissioner.new([ cop ]).investigate(processed).offenses.map { |offense| offense.message.delete_prefix("#{offense.cop_name}: ") }
  end
end
