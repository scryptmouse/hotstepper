# frozen_string_literal: true

# This is not actually queryable. We just use it for testing the MaterializedView module itself.
class FakeMaterializedView < ApplicationRecord
  include Hotstepper::Models::MaterializedView

  refreshes_concurrently!

  self.abstract_class = true
end
