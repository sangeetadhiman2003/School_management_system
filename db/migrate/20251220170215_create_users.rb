class CreateUsers < ActiveRecord::Migration[7.0]
  def change
    create_table :users do |t|
      t.string :name
      t.string :email, null: false
      t.string :password_digest
      t.integer :role, null: false, default: 2
      t.references :school, foreign_key: true, null: true

      t.timestamps
    end
  end
end
