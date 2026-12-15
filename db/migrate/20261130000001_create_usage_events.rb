# One row per thing people do (start a demo, sign up, log a visit, ...), kept even after a demo is deleted,
# so the team can draw usage curves for the demo version.
class CreateUsageEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :usage_events do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :usage_events, [:name, :created_at]
  end
end
