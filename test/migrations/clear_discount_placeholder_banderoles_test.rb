require "test_helper"
require Rails.root.join("db/migrate/20261207120000_clear_discount_placeholder_banderoles")

class ClearDiscountPlaceholderBanderolesTest < ActiveSupport::TestCase
  test "removes existing discount placeholders without changing editorial text" do
    placeholder_event = events(:needs_review_one)
    placeholder_event.update_columns(badge_text: "Rabatt-Text", updated_at: 1.day.ago)
    spaced_placeholder_event = events(:needs_review_two)
    spaced_placeholder_event.update_columns(badge_text: " Rabatt-Text ")
    editorial_event = events(:published_one)
    editorial_event.update!(badge_text: "10 % Rabatt für Mitglieder")
    editorial_updated_at = editorial_event.updated_at

    migration = ClearDiscountPlaceholderBanderoles.new
    migration.suppress_messages { migration.up }

    assert_nil placeholder_event.reload.badge_text
    assert_operator placeholder_event.updated_at, :>, 1.hour.ago
    assert_nil spaced_placeholder_event.reload.badge_text
    assert_equal "10 % Rabatt für Mitglieder", editorial_event.reload.badge_text
    assert_equal editorial_updated_at, editorial_event.updated_at

    migration.suppress_messages { migration.up }

    assert_nil placeholder_event.reload.badge_text
    assert_equal "10 % Rabatt für Mitglieder", editorial_event.reload.badge_text
  end
end
