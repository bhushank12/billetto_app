class CreateEventStoreEventsInStreams < ActiveRecord::Migration[8.0]
  def change
    create_table :event_store_events_in_streams, force: false do |t|
      t.string   :stream, null: false
      t.integer  :position
      t.string   :event_id, null: false
      t.datetime :created_at, null: false, precision: 6
    end

    add_index :event_store_events_in_streams, [:stream, :position], unique: true
    add_index :event_store_events_in_streams, :event_id
    add_index :event_store_events_in_streams, [:stream, :event_id], unique: true
  end
end
