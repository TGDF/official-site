# frozen_string_literal: true

require "javascript_system_test_case"

# A record's title link covers its whole card, which only a browser lays out.
class RecordLinksWithJavaScriptTest < JavaScriptSystemTestCase
  setup do
    @guest = Speaker.create!(name: "林小明", title: "製作人", slug: "guest", description: "介紹", avatar: fixture_file_upload("Aotoki.jpg"))
  end

  test "opens a speaker from their picture" do
    visit "/speakers"
    within("article", text: "林小明") { press find("img") }

    assert_current_path "/speakers/guest"
  end

  test "opens a session's first speaker from anywhere on its card, and another speaker from their name" do
    talk = sessions(:keynote)
    [ speakers(:speaker), @guest ].each { SessionSpeaker.create!(session: talk, speaker: it) }
    Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ Room.create!(name: "R1", order: 1).id ], session: talk)

    visit "/agenda"
    within("article", text: "開幕演講") { press find("[data-testid=slot-rooms]") }
    assert_current_path "/speakers/sample-speaker"

    visit "/agenda"
    click_link "林小明"
    assert_current_path "/speakers/guest"
  end

  test "covers a game's picture with its name's link, and leaves its text to the links there" do
    IndieSpace::Game.create!(name: "遠古神話", description: "範例遊戲", team: "玄武工作室", website: "https://basaltic.example", video: "https://video.example",
                             thumbnail: fixture_file_upload("TGDF.png"))

    visit "/indie_spaces"
    within("article", text: "遠古神話") do
      assert_equal [ "遠古神話", nil, "觀看影片" ], [ find("img"), find("[data-testid=game-description]"), find_link("觀看影片") ].map { link_at(it) }
    end
  end

  test "answers the pointer as a whole card, and on a link above its title's too" do
    Sponsor.create!(name: "玄武工作室", url: "https://basaltic.example", level: sponsor_levels(:platinum), logo: fixture_file_upload("TGDF.png"),
                    description: "<p>範例夥伴，<a href='https://more.example'>更多</a></p>")

    visit "/sponsors"
    within("article", text: "玄武工作室") do
      link = find_link("更多")
      assert_equal "更多", link_at(link)
      resting = [ style(link, "text-decoration-thickness"), mark ]
      link.hover

      assert_no_resting(resting) { [ style(link, "text-decoration-thickness"), mark ] }
      grown = mark
      find("p", text: "範例夥伴").hover

      assert_equal grown, mark
      assert_equal "玄武工作室", link_at(find("img"))
    end
  end

  private

  def style(part, property) = page.evaluate_script("getComputedStyle(arguments[0]).getPropertyValue(arguments[1])", part, property)

  # The size of the mark on the card's corner, which grows while the card answers.
  def mark = style(find(:xpath, "."), "background-size")

  # Waits until every value has left its resting one and stopped moving.
  def assert_no_resting(resting)
    page.document.synchronize(Capybara.default_max_wait_time, errors: [ Minitest::Assertion ]) do
      before = yield
      sleep 0.05
      after = yield
      assert_equal before, after
      resting.zip(after).each { |old, new| assert_not_equal old, new }
    end
  end

  # The text of the link a pointer meets at the middle of a part.
  def link_at(part)
    scroll_to(part, align: :center)
    page.evaluate_script("((box) => document.elementFromPoint(box.x + box.width / 2, box.y + box.height / 2).closest('a')?.textContent)(arguments[0].getBoundingClientRect())", part)
  end

  # Presses where the part is drawn, as a pointer does; `click` refuses a part the link covers.
  def press(part)
    scroll_to(part, align: :center)
    page.driver.browser.action.move_to(part.native).click.perform
  end
end
