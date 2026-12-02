Feature: Manage Rooms

  Background:
    Given an user logged as admin

  Scenario: Admin can see the rooms
    Given there are some rooms
      | name | order |
      | R101 | 1     |
      | R102 | 2     |
    When I visit "/admin"
    And I click admin sidebar "場地" in "議程"
    Then I can see these items in table
      | text |
      | R101 |
      | R102 |

  Scenario: Admin can add a room
    Given there are some rooms
      | name | order |
      | R101 | 1     |
      | R102 | 2     |
    When I visit "/admin"
    And I click admin sidebar "新增場地" in "議程"
    And I fill the "room" form
      | field | value |
      | name  | R103  |
      | order | 3     |
    And I click "新增場地" button
    Then I can see these items in table
      | text |
      | R101 |
      | R102 |
      | R103 |

  Scenario: Admin can edit a room
    Given there are some rooms
      | name | order |
      | R101 | 1     |
      | R102 | 2     |
    When I visit "/admin"
    And I click admin sidebar "場地" in "議程"
    And I click "編輯" on row "R101"
    And I fill the "room" form
      | field | value |
      | name  | R103  |
      | order | 1     |
    And I click "更新場地" button
    Then I can see these items in table
      | text |
      | R103 |
      | R102 |

  Scenario: Admin can delete a room
    Given there are some rooms
      | name | order |
      | R101 | 1     |
      | R102 | 2     |
    When I visit "/admin"
    And I click admin sidebar "場地" in "議程"
    And I click "刪除" on row "R101"
    Then I can see these items in table
      | text |
      | R102 |
