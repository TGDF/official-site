# frozen_string_literal: true

require "test_helper"

class AgendaTagTest < ActiveSupport::TestCase
  setup do
    @tag = tags(:game_design)
    @other_tag = Tag.create!(name: "獨立遊戲")
    @session = sessions(:keynote)
    @session.update!(tags: [ @tag, @other_tag ])
  end

  test "removes its tagging when destroyed" do
    assert_difference -> { SessionTagging.count }, -1 do
      @tag.destroy
    end
  end

  test "keeps the tagged session when destroyed" do
    assert_no_changes -> { Session.exists?(@session.id) } do
      @tag.destroy
    end
  end

  test "keeps the other tags when destroyed" do
    assert_no_changes -> { Tag.exists?(@other_tag.id) } do
      @tag.destroy
    end
  end
end
