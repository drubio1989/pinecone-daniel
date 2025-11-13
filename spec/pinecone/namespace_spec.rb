# frozen_string_literal: true

require "spec_helper"

RSpec.describe Pinecone::Namespace do
  before(:all) do
    skip "Local containers not available" unless dense_container_available?
  end
  
  let(:dense_index) { Pinecone::Namespace.new("http://localhost:5080") }
  let(:sparse_index) { Pinecone::Namespace.new("http://localhost:5082") }
  
  context "with local container" do
    let(:namespace) { dense_index }
    
    describe "#create" do
      let(:data) { {
        "name": "example",
        "schema": {
        "fields": { 
              "document_id": {"filterable": true},
              "document_title": {"filterable": true},
              "chunk_number": {"filterable": true},
              "document_url": {"filterable": true},
              "created_at": {"filterable": true}
            }
          }
        }
      }

      describe "successful response" do
        let(:create_response) do
          namespace.create(data)
        end

        it "returns a response" do
          expect(create_response).to be_a(HTTParty::Response)
          expect(create_response.code).to eq(200)
          expect(create_response.parsed_response).to include("name" => "example")
        end
      end
    end
    
    describe "#list" do
      context "successful response" do
        xit "sends GET request to /namespaces and returns HTTParty::Response" do
          expect(described_class).to receive(:list).with("#{base_uri}/namespaces", headers: headers).and_return(double("response", code: 200, parsed_response: ["default"]))
          response = ns_api.list
          expect(response.code).to eq(200)
        end
      end
    end

    describe "#describe" do
      let(:namespace_name) { "example-ns" }

      context "successful response" do
        xit "sends GET request to /namespaces/:name and returns HTTParty::Response" do
          expect(described_class).to receive(:get).with("#{base_uri}/namespaces/#{namespace_name}", headers: headers).and_return(double("response", code: 200, parsed_response: {name: namespace_name}))
          response = ns_api.describe(namespace_name)
          expect(response.code).to eq(200)
        end
      end
    end
    
    describe "#delete" do
      let(:namespace_name) { "delete-ns" }

      context "successful response" do
        xit "sends DELETE request to /namespaces/:name and returns HTTParty::Response" do
          expect(described_class).to receive(:delete).with("#{base_uri}/namespaces/#{namespace_name}", headers: headers).and_return(double("response", code: 200, parsed_response: {}))
          response = ns_api.delete(namespace_name)
          expect(response.code).to eq(200)
        end
      end
    end
  end
end
