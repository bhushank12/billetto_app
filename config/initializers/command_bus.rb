Rails.configuration.command_bus = ->(command) do
  raise ActiveModel::ValidationError, command unless command.valid?
  command.call
end
