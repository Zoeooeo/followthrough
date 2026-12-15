# What the resident said in their own words during a visit. Kept as text only, never as audio.
class AddResidentWordsToVisits < ActiveRecord::Migration[7.2]
  def change
    add_column :visits, :resident_words, :text
  end
end
