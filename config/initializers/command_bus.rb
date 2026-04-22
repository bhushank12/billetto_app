Rails.configuration.command_bus = ->(command) do
  command.validate!
  command.call
end
