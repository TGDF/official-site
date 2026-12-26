# frozen_string_literal: true

require "test_helper"

class SectionStatusFormComponentTest < ViewComponent::TestCase
  test "offers each section the statuses it can take, with its own checked" do
    render_form(speakers_status: "to_be_announced") { |form| form.with_section(:speakers) { "53 位" } }

    group = page.find("ui-radio-group[name='site[speakers_status]'][default-value=to_be_announced][aria-label=講者]")

    assert_equal %w[關閉 尚未公布 公開], group.all("label").map { |label| label.text.strip }
    assert_equal "尚未公布", group.find("label:has([data-checked])").text.strip
    assert_selector "tr", text: "53 位"
  end

  test "checks a section never set as closed, and the home page as open" do
    render_form do |form|
      form.with_section(:home)
      form.with_section(:news)
    end

    assert_selector "ui-radio-group[aria-label=首頁] label:has([data-checked])", text: "一般首頁"
    assert_selector "ui-radio-group[aria-label=新聞] label:has([data-checked])", text: "關閉"
  end

  test "leads to where the form is set only while there is none" do
    render_form do |form|
      form.with_section(:agenda, settings_path: "/settings")
      form.with_section(:news)
    end

    assert_selector "tr:has([aria-label=議程]) a[href='/settings']", text: "前往設定", visible: :all
    assert_no_selector "tr:has([aria-label=新聞]) a", visible: :all
  end

  test "keeps the home page, which never closes, open in the closed preset" do
    render_form do |form|
      form.with_section(:home)
      form.with_section(:news)
    end

    presets = JSON.parse(page.find("[data-controller=section-status-form]")["data-section-status-form-presets-value"])

    assert_equal({ "site[home_status]" => "open", "site[news_status]" => "closed" }, presets["closed"])
    assert_equal({ "site[home_status]" => "call_for_submissions", "site[news_status]" => "closed" }, presets["call_for_submissions"])
    assert_equal({ "site[home_status]" => "open", "site[news_status]" => "open" }, presets["open"])
  end

  private

  def render_form(**statuses, &)
    form = Ui::FormBuilder.new(:site, Site.new(**statuses), vc_test_controller.view_context, {})
    render_inline(SectionStatusFormComponent.new(form:), &)
  end
end
