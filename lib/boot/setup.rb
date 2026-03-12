# frozen_string_literal: true

require "active_support/all"
require "active_model"
require "active_model/callbacks"
require "active_model/model"
require "active_model/naming"
require "active_model/validations"
require "active_record"

require "dry/auto_inject"
require "dry/configurable"
require "dry/container"
require "dry/core/class_attributes"
require "dry/core/constants"
require "dry/initializer"
require "dry/matcher/result_matcher"
require "dry/monads/all"
require "dry/schema"
require "dry/struct"
require "dry/types"
require "dry/validation"

require "pathname"

require "rails/engine"

require "uri"

require "zeitwerk"

Dry::Schema.load_extensions :hints
Dry::Schema.load_extensions :info
Dry::Schema.load_extensions :monads
Dry::Types.load_extensions :monads
Dry::Validation.load_extensions :monads
Dry::Validation.load_extensions :predicates_as_macros

Dry::Logic::Predicates.predicate :any_uuid? do |input|
  str?(input) && (
    uuid_v1?(input) ||
      uuid_v2?(input) ||
      uuid_v3?(input) ||
      uuid_v4?(input) ||
      uuid_v5?(input) ||
      uuid_v6?(input) ||
      uuid_v7?(input) ||
      uuid_v8?(input)
  )
end

# A constraint for dry types to be able to match dry types,
# for when you need to type types typingly.
Dry::Logic::Predicates.predicate :dry_type? do |input|
  type?(Dry::Types::Type, input)
end

# `#blank?` in constraints.
Dry::Logic::Predicates.predicate :rails_blank? do |input|
  input.blank?
end

# `#present?` in constraints.
Dry::Logic::Predicates.predicate :rails_present? do |input|
  input.present?
end

# Override the built-in `filled?` predicate to use Rails' definition of presence,
# which is more strict than Dry's default.
Dry::Logic::Predicates.predicate :filled? do |input|
  rails_present?(input)
end

# This is pretty loose, since it allows things like `foo@bar`,
# but it catches most things.
Dry::Logic::Predicates.predicate :email? do |input|
  str?(input) && format?(Hotstepper::Patterns::EMAIL, input)
end

# A matcher for a GlobalID URI string, like `gid://app/User/1`.
Dry::Logic::Predicates.predicate :global_id_uri? do |input|
  str?(input) && format?(Hotstepper::Patterns::GlobalID, input)
end

# A matcher for a GlobalID string or instance.
Dry::Logic::Predicates.predicate :global_id? do |input|
  return false if rails_blank?(input) || !(global_id_uri?(input) || type?(::GlobalID, input))

  gid = GlobalID.parse input

  return false if gid.blank?

  begin
    gid.model_class.present?
  rescue NameError
    false
  end
end

# A matcher for an HTTP (or HTTPS) URI string, like `http://example.com`.
Dry::Logic::Predicates.predicate :http_uri? do |input|
  str?(input) && format?(Hotstepper::Patterns::HTTP, input)
end

# A matcher for an HTTPS URI string, like `https://example.com`.
Dry::Logic::Predicates.predicate :https_uri? do |input|
  str?(input) && format?(Hotstepper::Patterns::HTTPS, input)
end

Dry::Logic::Predicates.predicate :inherits? do |parent, input|
  type?(Class, input) && input < parent
end

Dry::Logic::Predicates.predicate :model? do |input|
  type?(ActiveRecord::Base, input)
end

Dry::Logic::Predicates.predicate :model_list? do |input|
  array?(input) && input.all? { |elm| model? elm }
end

Dry::Logic::Predicates.predicate :model_class? do |input|
  inherits?(ActiveRecord::Base, input)
end

Dry::Logic::Predicates.predicate :model_class_list? do |input|
  array?(input) && input.all? { |elm| model_class?(input) }
end

Dry::Logic::Predicates.predicate :has_model_name? do |input|
  attr?(:model_name, input) && !none?(input.model_name) && type?(ActiveModel::Name, input.model_name)
end

Dry::Logic::Predicates.predicate :relation? do |input|
  type?(ActiveRecord::Relation, input)
end

Dry::Logic::Predicates.predicate :relation_for? do |model_klass, input|
  relation?(input) && (
    (model_class?(model_klass) && input.model <= model_klass) ||
      (dry_type?(model_klass) && model_klass.valid?(input.model))
  )
end

Dry::Logic::Predicates.predicate :instance_named? do |name, input|
  input.class.name == name
end

Dry::Logic::Predicates.predicate :model_named? do |model_name, input|
  has_model_name?(input) && input.model_name == model_name
end
