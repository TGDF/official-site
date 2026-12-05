# frozen_string_literal: true

require "test_helper"

module Ui
  class HeadingComponentTest < ViewComponent::TestCase
    test "renders the level at the role it is given, with the caller's layout" do
      render_inline(HeadingComponent.new(level: 2, role: :display, class: "w-full")) { "Need Help?" }

      assert_equal look(:heading, role: :display, class: "w-full"), page.find("h2", text: "Need Help?")[:class]
      assert_selector "h2.text-display.w-full"
    end

    test "needs a role" do
      assert_raises(ArgumentError) { HeadingComponent.new(level: 1) }
    end

    test "takes the primary tone, an alignment and a flow" do
      render_inline(HeadingComponent.new(level: 3, role: :slot_title, tone: :primary, align: :center, flow: :truncate)) { "Game" }

      assert_selector "h3.text-slot-title.text-primary.text-center.truncate"
    end

    test "keeps a visually hidden heading in the outline" do
      render_inline(HeadingComponent.new(level: 1, role: :headline, visibility: :visually_hidden)) { "Agenda" }

      assert_selector "h1.sr-only", text: "Agenda", visible: :all
    end

    test "takes only layout from the caller" do
      assert_raises(DesignSystem::Registry::Error) do
        render_inline(HeadingComponent.new(level: 2, role: :title, class: "my-8")) { "Title" }
      end
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
