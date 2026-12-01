# frozen_string_literal: true

require_relative "setup"

RSpec.describe LLM::Usage do
  context "when built without prompt cache tokens" do
    subject(:usage) { described_class.new(1, 2, 3, 4) }

    it "defaults them to 0" do
      expect(usage).to have_attributes(cached_tokens: 0, cache_creation_tokens: 0)
    end

    it "serializes them as 0" do
      expect(LLM.json.load(usage.to_json)).to include("cached_tokens" => 0, "cache_creation_tokens" => 0)
    end
  end

  context "when built with keywords" do
    it "keeps the given prompt cache tokens" do
      expect(described_class.new(input_tokens: 1, cached_tokens: 5)).to have_attributes(cached_tokens: 5, cache_creation_tokens: 0)
    end
  end
end
