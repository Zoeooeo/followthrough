# Remembers when someone finished or hid the five-step guide, so the home page stops offering it.
class AddTourFinishedAtToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :tour_finished_at, :datetime
  end
end
