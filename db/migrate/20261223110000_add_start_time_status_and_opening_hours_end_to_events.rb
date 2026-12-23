class AddStartTimeStatusAndOpeningHoursEndToEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :events, :start_time_status, :string, null: false, default: "provided"
    add_column :events, :opening_hours_end_at, :datetime
  end
end
