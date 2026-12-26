# frozen_string_literal: true

require "test_helper"

# The parts keep converging: atoms into molecules, molecules into organisms and templates, up to a page
# (docs/design-system.md#composition-checks).
class DesignSystem::CompositionTest < ActiveSupport::TestCase
  # The ground and the hidden title a template lays its own sections on.
  TEMPLATE_ATOMS = %w[Ui::Surface Ui::Heading].freeze

  setup do
    @composition = DesignSystem::Composition.new(Rails.root)
  end

  test "every component reaches a page" do
    assert_empty @composition.unreachable
  end

  test "no component renders a part of a level above its own" do
    assert_empty @composition.inverted
  end

  test "a template is filled with organisms, not atoms" do
    assert_empty @composition.skipping(allowed: TEMPLATE_ATOMS)
  end

  test "parts laid on one ground are put together in one component" do
    assert_empty @composition.repeated
  end

  test "finds the breaks it is for" do
    Dir.mktmpdir do |root|
      card = %(render(Ui::SurfaceComponent.new(variant: :muted)) { render(Ui::RibbonComponent.new) })
      { "ui/surface" => "atoms", "ui/ribbon" => "atoms", "news" => "molecules", "session" => "molecules", "templates/page" => "templates" }.each do |name, level|
        write(root, "app/components/#{name}_component.rb", { "molecules" => card, "templates" => "Ui::RibbonComponent" }.fetch(level, ""))
        write(root, "test/components/previews/#{name}_component_preview.rb", "# @logical_path #{level}")
      end
      write(root, "app/components/ui/surface_component.rb", "# NewsComponent\nSessionComponent")
      write(root, "app/views/index.html.erb", "<%# Templates::PageComponent %><%= render NewsComponent.new %>")
      composition = DesignSystem::Composition.new(root)

      assert_equal %w[Templates::Page], composition.unreachable
      assert_equal({ "Ui::Surface" => %w[Session] }, composition.inverted)
      assert_equal({ "Templates::Page" => %w[Ui::Ribbon] }, composition.skipping(allowed: TEMPLATE_ATOMS))
      assert_equal [ %w[News Session] ], composition.repeated.values.map(&:sort)
    end
  end

  private

  def write(root, path, source)
    file = Pathname(root).join(path)
    file.dirname.mkpath
    file.write(source)
  end
end
