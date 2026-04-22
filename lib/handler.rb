module Handler
  module AsyncMethods
    def subscriptions
      { self => :call }
    end
  end

  def self.async(queue:)
    q = queue
    Module.new do
      define_method(:included) do |base|
        base.include Sidekiq::Worker
        base.sidekiq_options queue: q
        base.extend(Handler::AsyncMethods)
      end
    end
  end
end
