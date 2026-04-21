class CreateEventStoreEvents < ActiveRecord::Migration[8.0]
  def change
    enable_extension 'pgcrypto'

    create_table :event_store_events, id: false do |t|
      t.uuid :id, null: false, primary_key: true
      t.string :event_type, null: false
      t.binary :metadata
      t.binary :data, null: false
      t.datetime :created_at, null: false, precision: 6
      t.datetime :valid_at, null: false, precision: 6
    end

    add_index :event_store_events, :event_type
    add_index :event_store_events, :created_at
    add_index :event_store_events, :valid_at
  end
end
