# frozen_string_literal: true

##
# The {LLM::Usage LLM::Usage} class represents token usage for
# a given conversation or completion. As a conversation grows,
# so does the number of tokens used. This class helps track
# the number of input, output, reasoning and overall token count,
# plus input tokens read from or written to the provider's prompt cache.
# It can also help track usage of the context window (which may
# vary by model).
class LLM::Usage < Struct.new(:input_tokens, :output_tokens, :reasoning_tokens, :total_tokens, :cached_tokens, :cache_creation_tokens)
  ##
  # Prompt cache tokens default to 0 when not given.
  def initialize(...)
    super
    self.cached_tokens ||= 0
    self.cache_creation_tokens ||= 0
  end

  ##
  # @return [String]
  def to_json(...)
    LLM.json.dump({input_tokens:, output_tokens:, reasoning_tokens:, total_tokens:, cached_tokens:, cache_creation_tokens:})
  end
end
