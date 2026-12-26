# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # The title of a part of a front page on a ribbon, with a hatched rule filling the line after it.
  #
  # - Level: Molecule
  # - Kind: Frames
  # - Used in: app/components/ui/section_component.rb, app/components/agenda/day_component.html.erb,
  #   app/components/partner_group_component.html.erb, and the Article and Profile templates
  class SectionHeaderComponentPreview < ViewComponent::Preview
    # A title alone. A `narrow` rule goes from lg, where the title stands beside its content.
    # @param title text
    # @param rule select {{ DesignSystem.registry.values(:section_header, :rule) }}
    def default(title: "最新消息", rule: :always)
      render(Ui::SectionHeaderComponent.new(title:, level: 2, rule: rule.to_sym))
    end

    # A day of the agenda, with its date beside it.
    def with_note
      render(Ui::SectionHeaderComponent.new(title: "In-Person Day 1", note: "2026-07-15", level: 2))
    end

    # A title longer than a phone wraps inside its ribbon.
    # @display max_width 320px
    def long_title
      render(Ui::SectionHeaderComponent.new(title: "Sessions by the Independent Game Developers Collective", level: 2))
    end
  end
end
