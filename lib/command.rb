module Command
  module Executable
    def self.included(base)
      base.include ActiveModel::Model
      base.include ActiveModel::Attributes
    end

    def call
      raise NotImplementedError, "#{self.class} must implement #call"
    end
  end
end
