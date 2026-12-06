# frozen_string_literal: true

require "test_helper"

class ThemeBackfillTest < ActiveSupport::TestCase
  setup { @site = sites(:main) }

  test "pins the default colours into every site without its own" do
    assert_equal Site.count, ThemeBackfill.pin!

    assert_equal ThemePreset.find(ThemePreset::DEFAULT).options, Site::THEME_COLORS.index_with { @site.reload.public_send(it) }
  end

  test "keeps a colour the site set and fills the rest" do
    @site.update!(theme_brand: "#123456")

    ThemeBackfill.pin!

    assert_equal "#123456", @site.reload.theme_brand
    assert_equal "#ffffff", @site.theme_on_brand
  end

  test "leaves a site that set every colour alone" do
    ThemeBackfill.pin!

    assert_equal 0, ThemeBackfill.pin!
  end

  test "changes nothing on a dry run" do
    assert_equal Site.count, ThemeBackfill.pin!(dry_run: true)

    assert_nil @site.reload.theme_brand
  end
end
