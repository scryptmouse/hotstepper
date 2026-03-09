# frozen_string_literal: true

class WidgetTopWhatsit < ApplicationRecord
  include Hotstepper::Models::View

  self.primary_key = :widget_id

  belongs_to_readonly :widget, inverse_of: :widget_top_whatsit
  belongs_to_readonly :whatsit, inverse_of: :whatsit_top_whatsit
end
