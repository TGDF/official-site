# frozen_string_literal: true

require "test_helper"

module Admin
  # The year's options are set by page, each saving its own and leaving the rest.
  class OptionPagesTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "saves each page's options and returns to it" do
      { options: { google_analytics_id: "G-1" }, ticket_options: { ticket_buy_link: "https://ticket.example" },
        proposal_options: { cfp_form_url: "https://form.example" }, indie_space: { indie_space_form_url: "https://indie.example" },
        section_statuses: { agenda_status: "to_be_announced" } }.each do |name, values|
        get "/admin/#{name}/edit"
        assert_response :success, name

        patch "/admin/#{name}", params: { site: values }
        assert_redirected_to "/admin/#{name}/edit"
        assert_equal values.values, values.keys.map { |key| sites(:main).reload.public_send(key) }, name
      end
    end

    test "leaves an option of another page alone" do
      patch admin_ticket_options_path, params: { site: { ticket_buy_link: "https://ticket.example", news_status: "closed" } }

      assert_equal "open", sites(:main).reload.news_status
    end

    test "refuses a status the section cannot take" do
      patch admin_section_statuses_path, params: { site: { news_status: "to_be_announced" } }

      assert_response :unprocessable_content
      assert_equal "open", sites(:main).reload.news_status
    end

    test "says what each section holds beside its status, and shows them on the dashboard" do
      get edit_admin_section_statuses_path
      assert_select "tr", text: /講者.*1 位/m
      assert_select "tr", text: /票券.*還沒有方案/m

      sites(:main).update!(speakers_status: "to_be_announced")
      get admin_root_path
      assert_select "dl div", text: /講者\s*尚未公布/
    end
  end
end
