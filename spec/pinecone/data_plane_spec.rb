# frozen_string_literal: true

require "spec_helper"

RSpec.describe Pinecone::DataPlane do
  before(:all) do
    skip "Local containers not available" unless dense_container_available?
  end

  let(:dense_index) { Pinecone::DataPlane.new(host: "localhost:5081") }
  let(:sparse_index) { Pinecone::DataPlane.new(host: "localhost:5082") }
  describe "#initialize" do
    context "with host parameter" do
      it "sets base_uri from host" do
        vector = Pinecone::DataPlane.new(host: "example.com")
        expect(vector.base_uri).to eq("https://example.com")
      end

      it "handles host with https prefix" do
        vector = Pinecone::DataPlane.new(host: "https://example.com")
        expect(vector.base_uri).to eq("https://example.com")
      end

      it "uses http for localhost" do
        vector = Pinecone::DataPlane.new(host: "localhost:5081")
        expect(vector.base_uri).to eq("http://localhost:5081")
      end
    end

    context "with index_name parameter (legacy)" do
      it "calls set_base_uri for legacy support" do
        # Mock the legacy path for testing
        allow_any_instance_of(Pinecone::Index).to receive(:describe).and_return(
          double("response", code: 200, parsed_response: {"host" => "test-host.pinecone.io"})
        )

        vector = Pinecone::DataPlane.new("test-index")
        expect(vector.base_uri).to eq("https://test-host.pinecone.io")
      end

      it "raises error when index not found" do
        allow_any_instance_of(Pinecone::Index).to receive(:describe).and_return(
          double("response", code: 404)
        )

        expect { Pinecone::DataPlane.new("missing-index") }.to raise_error(Pinecone::IndexNotFoundError)
      end
    end

    context "without parameters" do
      it "raises argument error" do
        expect { Pinecone::DataPlane.new }.to raise_error(ArgumentError, /Must provide either/)
      end
    end
  end
  
  describe "pass-through delegation methods" do
    let(:dp) { Pinecone::DataPlane.new(host: "localhost:5081") }
     
    context "Pinecone::Vector" do 
      it "delegates #fetch to vector" do
        allow(dp.vector).to receive(:fetch).and_return("ok")

        result = dp.fetch(ids: ["1"])

        expect(dp.vector).to have_received(:fetch).with(ids: ["1"])
        expect(result).to eq("ok")
      end
      
      it "delegates #delete to vector" do
        allow(dp.vector).to receive(:delete).and_return("ok")

        result = dp.delete(ids: ["1"])

        expect(dp.vector).to have_received(:delete).with(ids: ["1"])
        expect(result).to eq("ok")
      end
      
      it "delegates #update to vector" do
        allow(dp.vector).to receive(:update).and_return("ok")

        data = { id: "123", values: [0.1, 0.2] }
        result = dp.update(**data)

        expect(dp.vector).to have_received(:update).with(**data)
        expect(result).to eq("ok")
      end
      
      it "delegates #query to vector" do
        allow(dp.vector).to receive(:query).and_return("ok")

        query_obj = Pinecone::Vector::Query.new(vector: [0.2, 0.3], top_k: 3)
        result = dp.query(query_obj)

        expect(dp.vector).to have_received(:query).with(query_obj)
        expect(result).to eq("ok")
      end
      
      it "delegates #upsert to vector" do
        allow(dp.vector).to receive(:upsert).and_return("ok")

        data = {vectors: [{values: [0.1, 0.2], id: "test1"}]}
        result = dp.upsert(data)

        expect(dp.vector).to have_received(:upsert).with(data)
        expect(result).to eq("ok")
      end
    end
    
    context "Pinecone::Namespace" do 
      xit "delegates #create_namespace to namespace" do
        allow(dp.namespace).to receive(:create).and_return("created")

        result = dp.create_namespace({name: "test"})

        expect(dp.namespace).to have_received(:create).with({name: "test"})
        expect(result).to eq("created")
      end
      
      xit "delegates #delete_namespace to namespace" do
        allow(dp.namespace).to receive(:delete).and_return("deleted")

        result = dp.create_namespace({name: "test"})

        expect(dp.namespace).to have_received(:delete).with({name: "test"})
        expect(result).to eq("created")
      end
      
      xit "delegates #list_namespace to namespace" do
        allow(dp.namespace).to receive(:list_namespaces).and_return("created")

        result = dp.create_namespace({name: "test"})

        expect(dp.namespace).to have_received(:create).with({name: "test"})
        expect(result).to eq("created")
      end
      
      xit "delegates #create_namespace to namespace" do
        allow(dp.namespace).to receive(:create).and_return("created")

        result = dp.create_namespace({name: "test"})

        expect(dp.namespace).to have_received(:create).with({name: "test"})
        expect(result).to eq("created")
      end
    end
  end
end
