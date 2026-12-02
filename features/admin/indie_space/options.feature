Feature: Manage Indie Space Options

  Background:
    Given an user logged as admin

  @javascript
  Scenario: Admin can update indie space description
    When I visit "/admin"
    And I click admin sidebar "設定" in "獨立遊戲空間"
    And I fill the "site" form
      | field                   | value                       |
      | indie_space_description | The Indie Space Description |
    And I click "更新Site" button
    And I visit "/indie_spaces"
    Then I can see "The Indie Space Description"
