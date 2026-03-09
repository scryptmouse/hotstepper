# frozen_string_literal: true

require_relative "lib/hotstepper/version"

Gem::Specification.new do |spec|
  spec.name        = "hotstepper"
  spec.version     = Hotstepper::VERSION
  spec.authors     = [ "Alexa Grey" ]
  spec.email       = [ "devel@mouse.vc" ]
  spec.homepage    = "https://github.com/scryptmouse/hotstepper"
  spec.summary     = "A simple™ service object framework built atop dry.rb & Rails"
  spec.description = "Hotstepper is a somewhat opinionated service object framework that connects dry-initializer with dry-system operations for use in Rails."
  spec.license     = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/scryptmouse/hotstepper"
  spec.metadata["changelog_uri"] = "https://github.com/scryptmouse/hotstepper/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "dry-auto_inject"
  spec.add_dependency "dry-configurable"
  spec.add_dependency "dry-container", ">= 0.8", "< 2"
  spec.add_dependency "dry-core", ">= 1.2", "< 2"
  spec.add_dependency "dry-initializer", ">= 3.2", "< 4"
  spec.add_dependency "dry-logic", ">= 1.6", "< 2"
  spec.add_dependency "dry-matcher", ">= 1.0", "< 2"
  spec.add_dependency "dry-monads", ">= 1.9", "< 2"
  spec.add_dependency "dry-struct", ">= 1.8", "< 2"
  spec.add_dependency "dry-types", ">= 1.8", "< 2"
  spec.add_dependency "dry-validation"
  spec.add_dependency "pathname"
  spec.add_dependency "rails", ">= 7.2"
  spec.add_dependency "uri"
  spec.add_dependency "zeitwerk", ">= 2.0"
end
