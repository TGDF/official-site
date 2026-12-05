# frozen_string_literal: true

# The way to a look: name it, and the registry (config/design_system.json) gives its classes. A
# caller adds layout only through `class:`; anything else raises in development and test.
module LooksHelper
  def look(name, slot = :root, class: nil, **axes)
    DesignSystem.registry.look(name, slot, extra: binding.local_variable_get(:class), **axes)
  end

  # A hook for tests to find an element by, rendered only in the test environment.
  def test_id(name) = Rails.env.test? ? { data: { testid: name } } : {}
end
