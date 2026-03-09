# frozen_string_literal: true

module Hotstepper
  module Patterns
    # @return [Regexp]
    EMAIL = URI::MailTo::EMAIL_REGEXP

    # @return [Regexp]
    GlobalID = URI::DEFAULT_PARSER.make_regexp("gid")

    # @return [Regexp]
    HTTP = URI::DEFAULT_PARSER.make_regexp(/https?/)

    # @return [Regexp]
    HTTPS = URI::DEFAULT_PARSER.make_regexp("https")

    # @return [Regexp]
    STEP_NAME = /\A[a-zA-Z_]\w+[a-z0-9]*\z/
  end
end
