defmodule Mix.Tasks.Sexy.Tdl.GenerateTypesTest do
  use ExUnit.Case, async: false

  # Each struct nested in one module makes the compiler carry all the earlier ones
  # along: 1200 took 2.2 GB and 33 s, side by side they take 0.2 GB and 8 s.
  test "the shipped structs are not nested in one module" do
    for {file, count} <- [{"object", 2370}, {"method", 1010}] do
      source = File.read!("lib/tdl/#{file}.ex")
      refute source =~ ~r/^[ \t]+defmodule /m
      # and the parent itself
      assert length(Regex.scan(~r/^defmodule /m, source)) == count + 1
    end
  end

  @tag :tmp_dir
  test "escapes hostile doc text and writes atomically", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      types = %{
        "evil" => %{
          "type" => "object",
          "url" => "https://example.com",
          "desc" => "Injected \#{System.halt(0)} and \"\"\" and a backslash \\ end",
          "fields" => [
            %{"name" => "f1", "type" => "string", "desc" => "also \#{1 + 1} here"}
          ]
        }
      }

      File.write!("types.json", Jason.encode!(types))
      Mix.Tasks.Sexy.Tdl.GenerateTypes.run([])

      object = File.read!("lib/tdl/object.ex")

      # interpolation in doc text must be escaped — otherwise it executes
      # at the consumer's compile time
      refute object =~ ~r/(?<!\\)#\{System/
      refute object =~ ~r/(?<!\\)#\{1/
      # the file is valid Elixir and the heredoc didn't break
      assert {:ok, _ast} = Code.string_to_quoted(object)
      assert object =~ "\ndefmodule Sexy.TDL.Object.Evil do"

      # a malformed types.json must not destroy previously generated files
      File.write!("types.json", "not json at all")

      assert_raise Jason.DecodeError, fn ->
        Mix.Tasks.Sexy.Tdl.GenerateTypes.run([])
      end

      assert File.read!("lib/tdl/object.ex") == object
    end)
  end

  @tag :tmp_dir
  test "generates modules straight from a td_api.tl schema", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      File.write!("td_api.tl", """
      double ? = Double;
      string ? = String;

      //@class MessageContent @description Contains the content of a message

      //@description A text message @text Text of the message
      //-with a continuation line @is_pinned True, if pinned @ids Identifiers @effect_id Effect
      messageText text:formattedText is_pinned:Bool ids:vector<int53> effect_id:int64 = MessageContent;

      //@description A message that has expired
      messageExpired = MessageContent;

      //@description A user @id Identifier
      user id:int53 = User;

      ---functions---

      //@description Returns the current user
      getMe = User;

      //@description Returns what a message holds
      getContent = MessageContent;
      """)

      Mix.Tasks.Sexy.Tdl.GenerateTypes.run(["td_api.tl"])

      object = File.read!("lib/tdl/object.ex")
      method = File.read!("lib/tdl/method.ex")

      # abstract @class and concrete type land in Object, function in Method
      assert object =~ "\ndefmodule Sexy.TDL.Object.MessageContent do"
      assert object =~ ~s(defstruct "@type": "messageText")
      assert object =~ "text: nil, is_pinned: nil, ids: nil, effect_id: nil"
      assert method =~ "\ndefmodule Sexy.TDL.Method.GetMe do"
      # //- continuation is folded into the description
      assert object =~ "with a continuation line"
      # the types as they stand in TDLib's JSON: only an int64 is a string there
      assert object =~ "| is_pinned | bool |"
      assert object =~ "| ids | number[] |"
      assert object =~ "| effect_id | string |"
      # the struct of a group is empty, so its text names those that belong to it
      assert object =~ "content of a message\n\n  One of: `MessageText`, `MessageExpired`\n"
      refute object =~ "One of: `User`"
      # what comes back
      assert method =~ "current user\n\n  Answer: `Sexy.TDL.Object.User`\n"
      assert method =~ "Answer: one of the group `Sexy.TDL.Object.MessageContent`\n"
      # the doxygen URL mangling
      assert object =~ "classtd_1_1td__api_1_1message_text.html"
      assert {:ok, _} = Code.string_to_quoted(object)
      assert {:ok, _} = Code.string_to_quoted(method)
    end)
  end

  @tag :tmp_dir
  test "an undocumented .tl definition fails loudly instead of being dropped", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      File.write!("td_api.tl", """
      double ? = Double;

      mystery x:int32 = Mystery;
      """)

      assert_raise Mix.Error, ~r/undocumented definition skipped: mystery/, fn ->
        Mix.Tasks.Sexy.Tdl.GenerateTypes.run(["td_api.tl"])
      end
    end)
  end

  @tag :tmp_dir
  test "a non-identifier type/field name is rejected, not injected", %{tmp_dir: tmp} do
    File.cd!(tmp, fn ->
      types = %{
        "evil" => %{
          "type" => "object",
          "url" => "https://example.com",
          "desc" => "ok",
          # non-identifier name carrying an interpolation marker
          "fields" => [%{"name" => "x\#{System.halt(0)}", "type" => "int", "desc" => "d"}]
        }
      }

      File.write!("types.json", Jason.encode!(types))

      assert_raise RuntimeError, ~r/invalid identifier/, fn ->
        Mix.Tasks.Sexy.Tdl.GenerateTypes.run([])
      end
    end)
  end
end
