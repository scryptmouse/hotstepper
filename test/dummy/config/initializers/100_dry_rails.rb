# frozen_string_literal: true

Dry::Rails.container do
  config.features = %i[application_contract safe_params controller_helpers]

  config.component_dirs.add "app/operations" do |dir|
    dir.memoize = true
  end

  namespace :system do
    register :time_zone, memoize: true do
      Time.find_zone! Rails.application.config.time_zone
    rescue ArgumentError
      # :nocov:
      Time.find_zone! "UTC"
      # :nocov:
    end
  end

  # :nocov
  if Rails.env.test?
    require "dry/system/stubs"

    enable_stubs!
  end
  # :nocov:
end
