class CreateBillettoEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :billetto_events do |t|
      t.string :billetto_id
      t.string :title
      t.text :description
      t.datetime :starts_at
      t.string :image_url

      t.timestamps
    end
    add_index :billetto_events, :billetto_id, unique: true
  end
end
