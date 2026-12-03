# frozen_string_literal: true

require "test_helper"

class AgendaTagTest < ActiveSupport::TestCase
  setup do
    @tag = agenda_tags(:game_design)
    @other_tag = AgendaTag.create!(name: "獨立遊戲")
    @agenda = agendas(:keynote)
    @agenda.update!(tags: [ @tag, @other_tag ])
  end

  test "removes its tagging when destroyed" do
    assert_difference -> { AgendasTagging.count }, -1 do
      @tag.destroy
    end
  end

  test "keeps the tagged agenda when destroyed" do
    assert_no_changes -> { Agenda.exists?(@agenda.id) } do
      @tag.destroy
    end
  end

  test "keeps the other tags when destroyed" do
    assert_no_changes -> { AgendaTag.exists?(@other_tag.id) } do
      @tag.destroy
    end
  end
end
