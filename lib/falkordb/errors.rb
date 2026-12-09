class FalkorDB
  class Error < RuntimeError; end

  class ServerError < Error; end

  class CallError < Error; end
  class QueryError < Error; end
  class ExplainError < Error; end
  class DeleteError < Error; end
end
