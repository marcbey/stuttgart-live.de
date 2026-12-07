class ClearDiscountPlaceholderBanderoles < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      UPDATE events
      SET badge_text = NULL, updated_at = CURRENT_TIMESTAMP
      WHERE BTRIM(badge_text) = 'Rabatt-Text'
    SQL
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Removed placeholder banderoles must not be restored"
  end
end
