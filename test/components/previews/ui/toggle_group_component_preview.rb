# frozen_string_literal: true

module Ui
  # @logical_path molecules
  #
  # Options of one kind under their label, of which any number may be pressed, on ui-sdk Toggle Group. The
  # agenda has one for rooms, languages and tags. One option of a few is a SegmentedControl.
  #
  # - Level: Molecule
  # - Kind: Forms
  # - Used in: app/components/agenda/panel_component.html.erb
  class ToggleGroupComponentPreview < ViewComponent::Preview
    # The tags of an agenda, the most common first.
    # @param label text
    def default(label: "類型")
      render(ToggleGroupComponent.new(label:)) do |group|
        { "遊戲設計" => 18, "程式" => 10, "視覺" => 6 }.each { |name, count| group.with_toggle(value: name, count:) { name } }
      end
    end
  end
end
