class FixEventStoreEventsIdDefault < ActiveRecord::Migration[8.0]
  def up
    change_column_default :event_store_events, :id, -> { 'gen_random_uuid()' }
  end

  def down
    change_column_default :event_store_events, :id, nil
  end
end
