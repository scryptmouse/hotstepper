# frozen_string_literal: true

require_relative "boot/setup"

module Hotstepper
  extend Dry::Configurable

  # @abstract
  class Error < StandardError; end

  class MissingDatabaseConnectionClassError < Error
    def initialize
      super("Database connection class not configured. Please set `Hotstepper.config.db.connection_class` to your application's database connection class, e.g. `ActiveRecord::Base`.")
    end
  end

  # Raised when the common container is not configured.
  class MissingCommonContainerError < Error
    def initialize
      super("Container not configured. Please set `Hotstepper.config.common.container` to your application's container.")
    end
  end

  class << self
    def loader
      @loader ||= Zeitwerk::Loader.for_gem.tap do |loader|
        loader.ignore("#{__dir__}/boot")
        loader.ignore("#{__dir__}/generators")
        loader.ignore("#{__dir__}/tasks")
        loader.ignore("#{__dir__}/testing")
        loader.do_not_eager_load("#{__dir__}/hotstepper/testing")
      end
    end
  end

  loader.setup

  setting :common do
    setting :container
  end

  setting :db do
    setting :connection_class, default: ActiveRecord::Base, constructor: ->(klass) { ::Hotstepper::Support::Types::DatabaseConnectionClass[klass] }
  end
end

require_relative "../app/validators/unique_items_validator"
require "hotstepper/typespace"
require "hotstepper/monadic"
require "hotstepper/support/types"
require "hotstepper/operation"
require "hotstepper/service"
require "hotstepper/struct"
require "hotstepper/typing"
require "hotstepper/version"
require "hotstepper/engine"
