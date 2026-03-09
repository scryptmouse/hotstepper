# frozen_string_literal: true

require "generators/hotstepper/service/service_generator"

RSpec.describe Hotstepper::ServiceGenerator, type: :generator do
  destination File.expand_path("../../tmp", __dir__)

  before { prepare_destination }

  after { FileUtils.rm_rf(destination_root) }

  describe "with default options" do
    before do
      run_generator %w[Users Create Creator]
    end

    it "generates the operation and service pair" do
      expect(destination_root).to have_structure {
        directory "app" do
          directory "operations" do
            directory "users" do
              file "create.rb" do
                contains "module Users\n"
                contains "  class Create < Hotstepper::Operation\n"
                contains "wraps_service! ::Users::Creator\n"
              end
            end
          end

          directory "services" do
            directory "users" do
              file "creator.rb" do
                contains "# @see Users::Create"
                contains "  class Creator < Hotstepper::Service\n"
                contains "    step! def prepare\n"
              end
            end
          end
        end
      }
    end
  end

  describe "with --abstract" do
    before do
      run_generator %w[Users Create Creator --abstract]
    end

    it "skips generating the operation and generates an abstract service" do
      expect(destination_root).to have_structure {
        directory "app" do
          directory "operations" do
            directory "users" do
              no_file "create.rb"
            end
          end

          directory "services" do
            directory "users" do
              file "creator.rb" do
                contains "  # @abstract\n"
                does_not_contain "# @see Users::Create"
                contains "class Creator < Hotstepper::Service"
                contains "yield prepare!"
              end
            end
          end
        end
      }
    end
  end

  describe "with --no-operation" do
    before do
      run_generator %w[Users Create Creator --no-operation]
    end

    it "generates the service file with no operation" do
      expect(destination_root).to have_structure {
        directory "app" do
          directory "operations" do
            directory "users" do
              no_file "create.rb"
            end
          end

          directory "services" do
            directory "users" do
              file "creator.rb" do
                does_not_contain "# @see Users::Create"
                contains "class Creator < Hotstepper::Service"
                contains "yield prepare!"
              end
            end
          end
        end
      }
    end
  end

  describe "with custom --parent" do
    it "generates the service file without a default implementation" do
      run_generator %w[Users Create Creator --parent=ApplicationService]

      expect(destination_root).to have_structure {
        directory "app" do
          directory "services" do
            directory "users" do
              file "creator.rb" do
                # the first step should be flush against the class definition
                contains "class Creator < ApplicationService\n"
                # Default service implementation should be skipped
                does_not_contain "run_callbacks :execute"
                # No steps get defined.
                does_not_contain "step!"
              end
            end
          end
        end
      }
    end

    describe "with custom --steps" do
      it "generates the service file without a default implementation" do
        run_generator %w[Users Create Creator --parent=ApplicationService --steps prepare step2]

        expect(destination_root).to have_structure {
          directory "app" do
            directory "services" do
              directory "users" do
                file "creator.rb" do
                  # the first step should be flush against the class definition
                  contains "class Creator < ApplicationService\n    step! def prepare\n"
                  # Default service implementation should be skipped
                  does_not_contain "run_callbacks :execute"
                  contains "end\n\n    step! def step2\n"
                end
              end
            end
          end
        }
      end
    end
  end

  describe "with an invalid step" do
    it "outputs an error message" do
      # Cannot actually test the output, rspec output helpers don't appear to function.
      run_generator %w[Users Create Creator --steps=invalid_step!]

      expect(destination_root).to have_structure {
        directory "app" do
          directory "operations" do
            no_file "create.rb"
          end

          directory "services" do
            directory "users" do
              no_file "creator.rb"
            end
          end
        end
      }
    end
  end

  describe "with custom --steps" do
    before do
      run_generator %w[Users Create Creator --steps=validate persist? notify?]
    end

    it "generates the service file with properly abstracted steps" do
      expect(destination_root).to have_structure {
        directory "app" do
          directory "services" do
            directory "users" do
              file "creator.rb" do
                contains "step! def validate\n"
                contains "step! :persist\n"
                contains "step! :notify\n"
              end
            end
          end
        end
      }
    end

    it "generates the operation file" do
      assert_file "app/operations/users/create.rb"
    end
  end

  describe "with --skip-service-implementation" do
    before do
      run_generator %w[Users Create Creator --skip-service-implementation]
    end

    it "generates the service file without a default implementation" do
      expect(destination_root).to have_structure {
        directory "app" do
          directory "services" do
            directory "users" do
              file "creator.rb" do
                # the first step should be flush against the class definition
                contains "class Creator < Hotstepper::Service\n    step! def prepare\n"
                # Default service implementation should be skipped
                does_not_contain "def call"
                does_not_contain "run_callbacks :execute"
              end
            end
          end
        end
      }
    end
  end

  describe "with --matcher" do
    before do
      run_generator %w[Users Create Creator --matcher]
    end

    it "generates the operation file with matcher enabled" do
      expect(destination_root).to have_structure {
        directory "app" do
          directory "operations" do
            directory "users" do
              file "create.rb" do
                contains "wraps_service! ::Users::Creator, with_matcher: true\n"
              end
            end
          end
        end
      }
    end
  end
end
