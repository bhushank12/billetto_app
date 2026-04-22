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

  module Handler
    def self.async(queue:)
      Module.new do
        def self.included(base)
          base.include Sidekiq::Worker
          base.sidekiq_options queue: queue
          base.extend(ClassMethods)
        end

        module ClassMethods
          def subscriptions
            { self => :call }
          end
        end
      end
    end
  end
end
