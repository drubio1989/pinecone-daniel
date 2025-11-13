# frozen_string_literal: true

module Pinecone
  class DataPlane
    attr_reader :vector, :namespace, :base_uri

    def initialize(index_name = nil, host: nil)
      if host
        # Direct host targeting (preferred)
        @base_uri = if host.start_with?("http://", "https://")
          host
        elsif host.start_with?("localhost")
          "http://#{host}" # Use HTTP for localhost
        else
          "https://#{host}" # Use HTTPS for production hosts
        end
      elsif index_name
        # Legacy path: call describe_index
        @base_uri = set_fallback_base_uri(index_name)
      else
        raise ArgumentError, "Must provide either index_name or host: parameter"
      end
      
      @vector = Pinecone::Vector.new(@base_uri)
      @namespace = Pinecone::Namespace.new(@base_uri)
    end

    # === PASS-THROUGH SHORTCUTS ===
    # Vector methods
    def fetch(**args) = vector.fetch(**args)
    def delete(**args) = vector.delete(**args)
    def update(**args) = vector.update(**args)
    def query(q) = vector.query(q)
    def upsert(body) = vector.upsert(body)
    def list_vectors(**args, &blk) = vector.list(**args, &blk)
    def describe_index_stats(**args) = vector.describe_index_stats(**args)

    # Namespace methods
    def list_namespaces = namespace.list
    def describe_namespace(name) = namespace.describe(name)
    def create_namespace(body) = namespace.create(body)
    def delete_namespace(name) = namespace.delete(name)
      
    private
    
    # https://index_name-project_id.svc.environment.pinecone.io
    def set_fallback_base_uri(index_name)
      index_description = Pinecone::Index.new.describe(index_name)
      raise Pinecone::IndexNotFoundError, "Index #{index_name} does not exist" if index_description.code != 200

      uri = index_description.parsed_response["host"]
      "https://#{uri}"
    end
  end
end