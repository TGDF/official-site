# frozen_string_literal: true

require "test_helper"

module Ui
  class HeadingComponentTest < ViewComponent::TestCase
    test "renders the level at the size it is given, with the caller's layout" do
      render_inline(HeadingComponent.new(level: 2, size: :md, class: "w-full")) { "Need Help?" }

      assert_equal look(:heading, size: :md, class: "w-full"), page.find("h2", text: "Need Help?")[:class]
      assert_selector "h2.text-heading-md.w-full"
    end

    test "needs a size" do
      assert_raises(ArgumentError) { HeadingComponent.new(level: 1) }
    end

    test "takes the primary tone, and its alignment from the caller" do
      render_inline(HeadingComponent.new(level: 3, size: :sm, tone: :primary, class: "text-center truncate")) { "Game" }

      assert_selector "h3.text-heading-sm.text-primary.text-center.truncate"
    end

    test "takes the muted tone" do
      render_inline(HeadingComponent.new(level: 3, size: :sm, tone: :muted)) { "Not announced yet" }

      assert_selector "h3.text-heading-sm.text-muted-foreground"
    end

    test "takes only layout from the caller" do
      assert_raises(DesignSystem::Registry::Error) do
        render_inline(HeadingComponent.new(level: 2, size: :md, class: "my-8")) { "Title" }
      end
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
