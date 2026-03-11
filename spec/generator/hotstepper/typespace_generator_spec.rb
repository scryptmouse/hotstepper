# frozen_string_literal: true

require "generators/hotstepper/typespace/typespace_generator"

RSpec.describe Hotstepper::TypespaceGenerator, type: :generator do
  destination File.expand_path("../../tmp", __dir__)

  before { prepare_destination }

  after { FileUtils.rm_rf(destination_root) }

  it "generates a type module in a deeply nested namespace" do
    run_generator %w[Foo::Bar::Baz::Quux]

    expect(destination_root).to have_structure {
      directory "app" do
        directory "services" do
          directory "foo" do
            directory "bar" do
              directory "baz" do
                directory "quux" do
                  file "types.rb" do
                    contains "module Foo\n"
                    contains "  module Bar\n"
                    contains "    module Baz\n"
                    contains "      module Quux\n"
                    contains "        module Types\n"
                    contains "          extend Hotstepper::Typespace\n"
                  end
                end
              end
            end
          end
        end
      end
    }
  end
end
