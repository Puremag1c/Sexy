defmodule Sexy.SpecsTest do
  use ExUnit.Case, async: true

  @public [
    Sexy.Bot,
    Sexy.Bot.Api,
    Sexy.TDL,
    Sexy.TDL.Binary,
    Sexy.TDL.Registry,
    Sexy.Utils,
    Sexy.Utils.Bot,
    Sexy.Utils.Object
  ]

  # Called by a supervisor, not by an app.
  @otp [:child_spec, :init, :start_link]

  for module <- @public do
    test "#{inspect(module)}: every function says what it takes and what it answers" do
      specs = specs(unquote(module))
      bare = for {name, arity} <- documented(unquote(module)), !specs[{name, arity}], do: name
      assert bare -- @otp == []
    end
  end

  test "Sexy.Bot and Sexy.Bot.Api say the same about the same function" do
    {bot, api} = {specs(Sexy.Bot), specs(Sexy.Bot.Api)}
    both = for {function, spec} <- api, bot[function], do: {function, spec}
    assert length(both) > 30
    for {function, spec} <- both, do: assert({function, bot[function]} == {function, spec})
  end

  defp documented(module) do
    {:docs_v1, _, _, _, _, _, docs} = Code.fetch_docs(module)
    for {{:function, name, arity}, _, _, doc, _} <- docs, doc != :hidden, do: {name, arity}
  end

  defp specs(module) do
    {:ok, specs} = Code.Typespec.fetch_specs(module)

    Map.new(specs, fn {{name, arity}, clauses} ->
      {{name, arity},
       Enum.map(clauses, &(name |> Code.Typespec.spec_to_quoted(&1) |> Macro.to_string()))}
    end)
  end
end
