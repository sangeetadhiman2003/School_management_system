class CreateSchools < ActiveRecord::Migration[7.0]
  def change
    create_table :schools do |t|
      t.string :name, null: false
      t.string :address
      t.string :principal_name
      t.integer :established_year
      t.string :phone_number
      t.string :email
      t.references :school_admin, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
