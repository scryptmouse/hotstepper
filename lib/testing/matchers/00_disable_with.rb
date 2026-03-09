# frozen_string_literal: true

# ActiveSupport 7.1 introduces an aggrsessively annoying new monkeypatch
# on Object called `with`. This conflicts with methods that we use.

begin
  RSpec::Matchers::MatcherDelegator.undef_method(:with)
rescue StandardError
  nil
end

begin
  RSpec::Matchers::DSL::Matcher.undef_method(:with)
rescue StandardError
  nil
end

begin
  RSpec::Matchers::BuiltIn::BaseMatcher.undef_method(:with)
rescue StandardError
  nil
end
