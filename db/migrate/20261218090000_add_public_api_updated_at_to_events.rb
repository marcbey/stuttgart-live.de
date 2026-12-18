class AddPublicApiUpdatedAtToEvents < ActiveRecord::Migration[8.1]
  def up
    add_column :events, :public_api_updated_at, :datetime
    # Historical data has no field-level timestamps. Preserve the latest known
    # source update as the baseline; future writes track API dependencies.
    execute <<~SQL
      UPDATE events SET public_api_updated_at = GREATEST(
        events.updated_at,
        (SELECT MAX(updated_at) FROM event_offers WHERE event_id = events.id),
        (SELECT MAX(updated_at) FROM provider_priorities)
      )
    SQL
  end

  def down
    remove_column :events, :public_api_updated_at
  end
end
