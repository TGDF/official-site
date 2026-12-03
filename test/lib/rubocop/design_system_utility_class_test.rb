# frozen_string_literal: true

require "test_helper"
require "rubocop"
require Rails.root.join("lib/rubocop/cop/design_system/utility_class")

class DesignSystemUtilityClassTest < ActiveSupport::TestCase
  test "flags palette colours and arbitrary values" do
    messages = offenses(%("px-4 bg-blue-600 hover:text-white w-[20px]"))

    assert_equal [ "`bg-blue-600` names a palette colour; use a semantic token.",
                   "`hover:text-white` names a palette colour; use a semantic token.",
                   "`w-[20px]` uses an arbitrary value; use the Tailwind scale or a token." ], messages
  end

  test "accepts semantic tokens and the Tailwind scale" do
    assert_empty offenses(%("px-4 bg-primary text-primary-foreground hover:bg-primary/90 w-5"))
  end

  private

  def offenses(source)
    processed = RuboCop::ProcessedSource.new(source, RUBY_VERSION.to_f)
    cop = RuboCop::Cop::DesignSystem::UtilityClass.new
    RuboCop::Cop::Commissioner.new([ cop ]).investigate(processed).offenses.map { |offense| offense.message.delete_prefix("#{offense.cop_name}: ") }
  end
end
