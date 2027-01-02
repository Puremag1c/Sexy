alias Sexy.TDL.{Method, Object}
{:ok, _} = Application.ensure_all_started(:sexy)
IO.inspect(Sexy.TDL.Binary.find())
{:ok, _} = Sexy.TDL.start_link()
config = %{Sexy.TDL.default_config() | api_id: "1", api_hash: "x", database_directory: "/tmp/sexy_account"}
{:ok, _} = Sexy.TDL.open("x", config, app_pid: self())
wait = fn wait, what ->
  receive do
    {:recv, %{__struct__: ^what} = it} -> it
    {:recv, %Object.UpdateAuthorizationState{authorization_state: %{__struct__: ^what} = it}} -> it
    _ -> wait.(wait, what)
  after
    20_000 -> raise "TDLib says nothing"
  end
end
IO.inspect(wait.(wait, Object.AuthorizationStateWaitPhoneNumber))
:ok = Sexy.TDL.transmit("x", %Method.TestCallString{x: "Привет"})
IO.inspect(wait.(wait, Object.TestString))
for name <- ["version", "commit_hash"] do
  :ok = Sexy.TDL.transmit("x", %Method.GetOption{name: name})
  IO.inspect({name, wait.(wait, Object.OptionValueString).value})
end
:ok = Sexy.TDL.close("x")
IO.puts("closed")
