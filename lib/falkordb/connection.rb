class FalkorDB
  private

  def check_module_version
    begin
      modules = @connection.call("MODULE", "LIST")
    rescue Redis::CommandError
      # Ignore check if the connected server does not support the "MODULE LIST" command
      return
    end

    graph = modules.map { |fields| Hash[*fields] }.find { |mod| mod['name'] == 'graph' }
    raise ServerError, "FalkorDB module not loaded." unless graph
    raise ServerError, "FalkorDB 4.0 or later required." if graph.fetch('ver') < 40000
  end
end
