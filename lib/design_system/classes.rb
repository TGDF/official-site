# frozen_string_literal: true

module DesignSystem
  # Classes the registry built. A caller may pass them on as `class:` to another look unchanged: a
  # placement drawn from the registry (`look(:sidebar, :toggle)`) is not a look written by hand.
  class Classes < String
  end
end
