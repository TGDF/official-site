# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# @display max_width 420px
# A news entry offered beside an article: a small square thumbnail, the title and its date.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/news/show.html.erb
class NewsTeaserComponentPreview < ViewComponent::Preview
  include PreviewImages

  # An entry whose title wraps beside its thumbnail.
  # @param title text
  def default(title: "議程公布：三天七十場講座與工作坊，涵蓋遊戲設計、程式、美術與聲音")
    render(NewsTeaserComponent.new(news: news(title)))
  end

  # A long unbroken word breaks inside the entry.
  def long_word
    render(NewsTeaserComponent.new(news: news("https://2025.tgdf.tw/agenda/sessions/game-audio-workshop-and-more")))
  end

  private

  def news(title) = with_image(News.new(title:, slug: "news", created_at: 3.days.ago), :thumbnail)
end
