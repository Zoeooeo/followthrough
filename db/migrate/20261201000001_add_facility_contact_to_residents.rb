# Who the family talks to at the facility, so whoever records "staff said it's fixed" knows whom to ask.
class AddFacilityContactToResidents < ActiveRecord::Migration[7.2]
  def change
    add_column :residents, :contact_name, :string
    add_column :residents, :contact_phone, :string
  end
end
