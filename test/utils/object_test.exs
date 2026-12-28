defmodule Sexy.Utils.ObjectTest do
  use ExUnit.Case, async: true

  doctest Sexy.Utils.Object

  alias Sexy.Utils.Object

  describe "struct defaults" do
    test "has expected default values" do
      obj = %Object{}
      assert obj.chat_id == nil
      assert obj.text == ""
      assert obj.media == nil
      assert obj.kb == %{inline_keyboard: []}
      assert obj.entity == []
      assert obj.update_data == %{}
      assert obj.file == nil
      assert obj.filename == nil
      assert obj.upload_type == nil
      assert obj.params == %{}
    end
  end

  describe "build/1" do
    test "single map returns Object struct with given fields" do
      result = Object.build(%{chat_id: 123, text: "Hello"})
      assert %Object{chat_id: 123, text: "Hello"} = result
    end

    test "fills default values for missing fields" do
      result = Object.build(%{chat_id: 1})
      assert result.text == ""
      assert result.kb == %{inline_keyboard: []}
    end

    test "list of maps returns list of Object structs" do
      result = Object.build([%{chat_id: 1, text: "A"}, %{chat_id: 2, text: "B"}])
      assert [%Object{chat_id: 1}, %Object{chat_id: 2, text: "B"}] = result
    end

    test "empty list returns empty list" do
      assert Object.build([]) == []
    end

    # 0.12.0: unknown keys used to be dropped silently by struct/2
    test "unknown key raises instead of being dropped" do
      assert_raise KeyError, fn ->
        Object.build(%{chat_id: 1, link_preview_options: %{is_disabled: true}})
      end
    end

    test "params is accepted" do
      assert %Object{params: %{protect_content: true}} =
               Object.build(%{chat_id: 1, params: %{protect_content: true}})
    end
  end

  describe "detect_object_type/1" do
    test "nil media → txt" do
      assert Object.detect_object_type(%Object{media: nil}) == "txt"
    end

    test "\"file\" media → file" do
      assert Object.detect_object_type(%Object{media: "file"}) == "file"
    end

    test "media starting with A → photo" do
      assert Object.detect_object_type(%Object{media: "AgACAgIAA"}) == "photo"
    end

    test "media starting with B → video" do
      assert Object.detect_object_type(%Object{media: "BAACAgIAA"}) == "video"
    end

    test "media starting with C → animation" do
      assert Object.detect_object_type(%Object{media: "CgACAgIAA"}) == "animation"
    end

    test "media with unknown prefix → unknown" do
      assert Object.detect_object_type(%Object{media: "ZZZ"}) == "unknown"
    end

    test "upload_type :photo → photo_upload" do
      assert Object.detect_object_type(%Object{upload_type: :photo}) == "photo_upload"
    end

    test "upload_type :video → video_upload" do
      assert Object.detect_object_type(%Object{upload_type: :video}) == "video_upload"
    end

    test "upload_type :animation → animation_upload" do
      assert Object.detect_object_type(%Object{upload_type: :animation}) == "animation_upload"
    end

    test "upload_type :document → file" do
      assert Object.detect_object_type(%Object{upload_type: :document}) == "file"
    end

    test "an upload_type that isn't one raises and names those that are" do
      assert_raise ArgumentError, ~r/:voice.*:photo, :video, :animation or :document/s, fn ->
        Object.detect_object_type(%Object{upload_type: :voice})
      end
    end

    test "upload_type wins over media file_id prefix" do
      assert Object.detect_object_type(%Object{upload_type: :photo, media: "AgACAgIAA"}) ==
               "photo_upload"
    end

    for {id, type} <- [
          {"AwACAgIAA", "voice"},
          {"BQACAgIAA", "document"},
          {"CAACAgIAA", "sticker"},
          {"CQACAgIAA", "audio"},
          {"DQACAgIAA", "video_note"}
        ] do
      test "media #{id} → #{type}" do
        assert Object.detect_object_type(%Object{media: unquote(id)}) == unquote(type)
      end
    end

    test "{type, file_id or link} is what it says" do
      for type <- ~w(photo video animation document audio voice video_note sticker)a do
        assert Object.detect_object_type(%Object{media: {type, "https://example.com/x"}}) ==
                 to_string(type)
      end
    end

    test "other media does not crash → unknown" do
      for media <- ["https://example.com/x.jpg", {:poll, "AgAC"}, {:photo, nil}, 42] do
        assert Object.detect_object_type(%Object{media: media}) == "unknown"
      end
    end
  end

  describe "build/1 idempotence" do
    test "an already-built Object passes through unchanged" do
      object = Object.build(%{chat_id: 1, text: "hi"})
      assert Object.build(object) == object
    end

    test "a foreign struct raises FunctionClauseError, not a protocol error" do
      assert_raise FunctionClauseError, fn -> Object.build(~D[2026-01-01]) end
    end
  end
end
