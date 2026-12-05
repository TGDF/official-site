# frozen_string_literal: true

require "javascript_system_test_case"

class SliderWithJavaScriptTest < JavaScriptSystemTestCase
  test "shows each slide for its own interval" do
    [ 1000, 3000, 1000 ].each { |interval| Slider.create!(image: fixture_file_upload("TGDF.png"), language: "zh-TW", page: "home", interval:) }

    visit "/"
    assert_css "ui-carousel#slider[data-playing]"
    execute_script(<<~JS)
      window.pageChanges = []
      document.querySelector("ui-carousel#slider").addEventListener("pagechange", (event) => {
        window.pageChanges.push([event.detail.value, performance.now()])
      })
    JS

    changes = nil
    page.document.synchronize(10) do
      changes = evaluate_script("window.pageChanges")
      raise Capybara::ExpectationNotMet, changes.inspect unless changes.map(&:first).first(3) == [ 2, 3, 1 ]
    end
    second_slide_shown = changes[1][1] - changes[0][1]

    assert_in_delta 3000, second_slide_shown, 500
  end
end
