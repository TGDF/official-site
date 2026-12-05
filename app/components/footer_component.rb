# frozen_string_literal: true

# Footer: the copyright line at the foot of every front page, in subtle text, set off from the page
# above it by the shell's footer margin.
class FooterComponent < ViewComponent::Base
  include LooksHelper

  def initialize(**html)
    super()
    @html = html
  end

  def call
    render(Ui::TextComponent.new(tone: :subtle, align: :center, tag: :footer, **@html, class: look(:shell, :footer, class: @html[:class]))) do
      "Copyright © #{Date.current.year} All Rights Reserved. Powered by #{t('site_name')}."
    end
  end
end
