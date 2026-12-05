# frozen_string_literal: true

require "test_helper"
require "rubocop"
require Rails.root.join("lib/rubocop/cop/design_system/foundation_role")

class DesignSystemFoundationRoleTest < ActiveSupport::TestCase
  test "flags sizes, scale values and opacity modifiers that are not foundation roles" do
    messages = offenses(%("text-sm font-bold rounded-md shadow-lg z-50 duration-200 border-l-4 gap-2.5 hover:bg-primary/90 text-link-hover"))

    assert_equal %w[text-sm font-bold rounded-md shadow-lg z-50 duration-200 border-l-4 gap-2.5 hover:bg-primary/90 text-link-hover],
                 messages.map { it[/`(.+?)`/, 1] }
  end

  test "accepts the roles the theme declares and the fixed scales" do
    assert_empty offenses(%("text-caption font-medium rounded-control shadow-floating z-overlay duration-base ease-base " \
                            "opacity-50 border-2 border-dashed md:px-4 -mt-1 m-px hover:bg-primary-hover bg-scrim text-center"))
  end

  private

  def offenses(source)
    processed = RuboCop::ProcessedSource.new(source, RUBY_VERSION.to_f)
    cop = RuboCop::Cop::DesignSystem::FoundationRole.new
    RuboCop::Cop::Commissioner.new([ cop ]).investigate(processed).offenses.map(&:message)
  end
end
