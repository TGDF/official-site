# frozen_string_literal: true

require "test_helper"

class SignInThrottleTest < ActionDispatch::IntegrationTest
  LOAD_BALANCER = "10.0.0.1"
  EDGE = "192.0.2.10"

  setup do
    @store = Rack::Attack.cache.store
    Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
  end

  teardown do
    Rack::Attack.cache.store = @store
  end

  test "counts sign-in attempts per visitor behind the edge proxy" do
    20.times { assert_not_equal 429, sign_in_from("203.0.113.1") }

    assert_equal 429, sign_in_from("203.0.113.1")
    assert_not_equal 429, sign_in_from("203.0.113.2")
  end

  private

  def sign_in_from(visitor)
    host! Settings.site.default_domain
    post admin_user_session_path, env: {
      "REMOTE_ADDR" => LOAD_BALANCER,
      "HTTP_X_FORWARDED_FOR" => "#{visitor}, #{EDGE}"
    }
    response.status
  end
end
