#frozen_string_literal: true

module Pinecone
  class Namespace
    include HTTParty
    parser Pinecone::ResponseParser
            
    def initialize(base_uri)
      @base_uri = base_uri
      @headers = default_headers
    end
    
    def list
      self.class.get("#{@base_uri}/namespaces", options)
    end
       
    def describe(namespace_name)
      self.class.get("#{@base_uri}/namespaces/#{namespace_name}", options)
    end
    
    def create(body)
      payload = options.merge(body: body.to_json)
      self.class.post("#{@base_uri}/namespaces", payload)
    end
    
    def delete(namespace_name)
      self.class.delete("#{@base_uri}/namespaces/#{namespace_name}", options)
    end
    
    def options
      {
        headers: @headers
      }
    end
    
    private
    
    def default_headers
      {
        "Content-Type" => "application/json",
        "Accept" => "application/json",
        "Api-Key" => Pinecone.configuration.api_key,
        'X-Pinecone-Api-Version' => '2025-10'
      }
    end
  end
end