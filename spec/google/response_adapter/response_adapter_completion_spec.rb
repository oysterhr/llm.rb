# frozen_string_literal: true

require "setup"

RSpec.describe "LLM::Google::ResponseAdapter::Completion" do
  let!(:provider) { LLM.google(key: "test") }
  let(:body) { LLM::Object.from(candidates: [], usageMetadata:, modelVersion: "gemini-2.5-flash", responseId:) }
  let(:http_response) { Struct.new(:body).new(body) }
  let(:response) { LLM::Response.new(http_response) }
  let(:completion) { LLM::Google::ResponseAdapter.adapt(response, type: :completion) }

  context "when responseId is present" do
    let(:usageMetadata) { nil }
    let(:responseId) { "google-response-123" }

    it "returns the response id" do
      expect(completion.id).to eq("google-response-123")
    end
  end

  context "when responseId is missing" do
    let(:usageMetadata) { nil }
    let(:responseId) { nil }

    it "returns nil" do
      expect(completion.id).to be_nil
    end
  end

  context "when the response reports cached content tokens" do
    let(:usageMetadata) { {promptTokenCount: 10_000, candidatesTokenCount: 20, totalTokenCount: 10_020, cachedContentTokenCount: 8000} }
    let(:responseId) { nil }

    it "returns them as cached tokens" do
      expect(completion.usage).to have_attributes(cached_tokens: 8000, cache_creation_tokens: 0)
    end
  end

  context "when the response does not report cached content tokens" do
    let(:usageMetadata) { {promptTokenCount: 10, candidatesTokenCount: 2, totalTokenCount: 12} }
    let(:responseId) { nil }

    it "returns 0" do
      expect(completion.usage).to have_attributes(cached_tokens: 0)
    end
  end
end
