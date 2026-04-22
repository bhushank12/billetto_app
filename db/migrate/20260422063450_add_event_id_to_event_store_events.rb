class AddEventIdToEventStoreEvents < ActiveRecord::Migration[8.0]
  def up
    add_column :event_store_events, :event_id, :string, null: false, default: -> { 'gen_random_uuid()' }
    add_index :event_store_events, :event_id, unique: true
    change_column_null :event_store_events, :valid_at, true
  end

  def down
    remove_column :event_store_events, :event_id
    change_column_null :event_store_events, :valid_at, false
  end
end
