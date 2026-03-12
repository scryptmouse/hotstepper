# frozen_string_literal: true

class Widget < ApplicationRecord
  with_timestamp_scopes!

  has_many :whatsits, inverse_of: :widget, dependent: :restrict_with_error

  has_many_readonly :widget_tags, inverse_of: :widget

  has_one_readonly :widget_top_whatsit, inverse_of: :widget

  has_one :top_whatsit, through: :widget_top_whatsit, source: :whatsit

  scope :by_name_order, ->(dir = :asc) { lazily_order(:name, dir) }

  delegate_scope! :by_tag_name, :widget_tags

  define_simple_lookups! :name

  monadic_operation! def test_monadic_operation(value)
    value == "match" ? Dry::Monads.Success(value) : Dry::Monads.Failure(value)
  end

  monadic_matcher! def test_monadic_matcher(value)
    test_monadic_operation(value)
  end

  # @return [Dry::Monads::Success(nil)]
  # @return [Dry::Monads::Failure(Dry::Monads::List<String>)]
  monadic_validator! def test_monadic_validator(value)
    test_monadic_matcher(value).then do |monad|
      list = [monad.to_validated, monad.to_validated]

      Dry::Monads::List::Validated.coerce(list).traverse.to_result
    end
  end

  class << self
    # @note Just a dummy to test custom column names for lazy ordering.
    # @return [Arel::Attributes::Attribute]
    def name_order_column = arel_table[:name]
  end
end
