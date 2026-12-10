class AddTeamTipEnabledToNewsletterIssues < ActiveRecord::Migration[8.1]
  def change
    add_column :newsletter_issues, :team_tip_enabled, :boolean, default: true, null: false
  end
end
