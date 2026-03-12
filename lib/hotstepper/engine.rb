# frozen_string_literal: true

module Hotstepper
  class Engine < ::Rails::Engine
    initializer "hotstepper.i18n" do
      ActiveSupport.on_load(:i18n) do
        I18n.backend.eager_load!

        [Dry::Schema, Dry::Validation::Contract].each do |lib|
          lib.config.messages.backend = :i18n
          lib.config.messages.load_paths << Hotstepper::Engine.root.join("config", "locales", "custom-predicates.en.yml").realpath
          lib.config.messages.load_paths << Rails.root.join("config", "locales", "en.yml").realpath
        end
      end
    end

    initializer "hotstepper.models" do
      ActiveSupport.on_load(:active_record) do
        extend Hotstepper::ArelExt::Helpers

        include Hotstepper::Models::Model
      end

      if defined?(ApplicationRecord)
        Hotstepper.config.db.connection_class = ApplicationRecord
      end
    end

    # Wire up the `Hotstepper::Common` infrastructure.
    initializer "hotstepper.operation_integration" do
      config.to_prepare do
        Hotstepper.configure do |config|
          config.common.container = Dry::Rails::Railtie.container
        end
      end
    end
  end
end
