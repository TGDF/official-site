# frozen_string_literal: true

require "test_helper"

class DesignSystem::ClassifierTest < ActiveSupport::TestCase
  setup { @classifier = DesignSystem::Registry.load(Rails.root).classifier }

  test "sorts each kind of class by Tailwind's categories" do
    {
      "lg:flex" => :layout, "hidden" => :layout, "min-w-0" => :layout, "grid-cols-3" => :layout, "sr-only" => :layout,
      "group/menu" => :layout, "h-(--embed-height)" => :layout, "cursor-pointer" => :layout, "mx-auto" => :layout, "lg:w-1/3" => :layout,
      "text-primary" => :token, "hover:bg-primary-hover" => :token, "p-4" => :token, "-mb-px" => :token,
      "text-icon-md!" => :token, "shadow-floating" => :token, "z-overlay" => :token, "border-b-thin" => :token,
      "font-semibold" => :token, "duration-base" => :token, "max-w-lg" => :token, "scroll-mt-site-header-height" => :token,
      "hover:cut-fill-primary-hover" => :token, "cut-tl-md" => :token, "ribbon-corner-primary" => :token, "cut-xl" => :raw,
      "truncate" => :layout, "text-center" => :layout, "border-dashed" => :keyword, "underline" => :keyword, "-translate-y-1/2" => :keyword,
      "fa-calendar" => :vendor, "prose" => :vendor,
      "p-5" => :raw, "text-sm" => :raw, "bg-red-500" => :raw, "w-[3px]" => :raw, "rounded-lg" => :raw, "w-1/5" => :raw
    }.each { |name, kind| assert_equal kind, @classifier.kind(name), name }
  end

  test "keeps a typed value's colon inside the class" do
    assert_equal "bg-(image:--area)", DesignSystem::Classifier.bare("hover:bg-(image:--area)")
  end
end
