# frozen_string_literal: true

require "test_helper"
require "rubocop"
require Rails.root.join("lib/rubocop/cop/design_system/layout_only")

class DesignSystemLayoutOnlyTest < ActiveSupport::TestCase
  test "flags every class in a class argument that does not arrange" do
    messages = offenses(%(tag.div(class: "flex rounded-surface p-4 lg:hidden text-primary w-[3px]")))

    assert_equal %w[rounded-surface p-4 text-primary w-[3px]], messages.map { it[/`(.+?)`/, 1] }
  end

  test "reads interpolations, arrays and class_names" do
    messages = offenses(<<~RUBY)
      tag.div(class: "flex \#{x} bg-muted")
      tag.div(class: [ "grid", "shadow-raised" ])
      class_names("hidden", "gap-part" => open?)
    RUBY

    assert_equal %w[bg-muted shadow-raised gap-part], messages.map { it[/`(.+?)`/, 1] }
  end

  test "accepts layout and a look named through the registry" do
    assert_empty offenses(%(tag.div(class: "relative flex min-w-0 items-center sr-only h-(--embed-height)")))
    assert_empty offenses(%(tag.div(class: look(:surface, variant: :muted, class: "hidden"))))
  end

  private

  def offenses(source)
    processed = RuboCop::ProcessedSource.new(source, RUBY_VERSION.to_f)
    cop = RuboCop::Cop::DesignSystem::LayoutOnly.new
    RuboCop::Cop::Commissioner.new([ cop ]).investigate(processed).offenses.map { |offense| offense.message.delete_prefix("#{offense.cop_name}: ") }
  end
end
