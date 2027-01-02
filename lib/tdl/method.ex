defmodule Sexy.TDL.Method do
  @moduledoc """
  This module was generated using Telegram's TDLib documentation. It contains
  1139 submodules (= structs).
  """
end

defmodule Sexy.TDL.Method.SetStoryAlbumName do
  @moduledoc """
  Changes the name of an album of stories. If the album is owned by a supergroup or a channel chat, then requires can_edit_stories administrator right in the chat. Returns the changed album

  Answer: `Sexy.TDL.Object.StoryAlbum`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that owns the stories |
  | story_album_id | number | Identifier of the story album |
  | name | string | New name of the album; 1-12 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_story_album_name.html).
  """

  defstruct "@type": "setStoryAlbumName",
            "@extra": nil,
            chat_id: nil,
            story_album_id: nil,
            name: nil
end

defmodule Sexy.TDL.Method.ToggleSavedMessagesTopicIsPinned do
  @moduledoc """
  Changes the pinned state of a Saved Messages topic. There can be up to getOption("pinned_saved_messages_topic_count_max") pinned topics. The limit can be increased with Telegram Premium

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | saved_messages_topic_id | number | Identifier of the Saved Messages topic to pin or unpin |
  | is_pinned | bool | Pass true to pin the topic; pass false to unpin it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_saved_messages_topic_is_pinned.html).
  """

  defstruct "@type": "toggleSavedMessagesTopicIsPinned",
            "@extra": nil,
            saved_messages_topic_id: nil,
            is_pinned: nil
end

defmodule Sexy.TDL.Method.ToggleStoryIsPostedToChatPage do
  @moduledoc """
  Toggles whether a story is accessible after expiration. Can be called only if story.can_toggle_is_posted_to_chat_page == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the story |
  | story_id | number | Identifier of the story |
  | is_posted_to_chat_page | bool | Pass true to make the story accessible after expiration; pass false to make it private |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_story_is_posted_to_chat_page.html).
  """

  defstruct "@type": "toggleStoryIsPostedToChatPage",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            is_posted_to_chat_page: nil
end

defmodule Sexy.TDL.Method.GetChatBoostFeatures do
  @moduledoc """
  Returns the list of features available for different chat boost levels. This is an offline method

  Answer: `Sexy.TDL.Object.ChatBoostFeatures`

  | Name | Type | Description |
  |------|------| ------------|
  | is_channel | bool | Pass true to get the list of features for channels; pass false to get the list of features for supergroups |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_boost_features.html).
  """

  defstruct "@type": "getChatBoostFeatures", "@extra": nil, is_channel: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupIsBroadcastGroup do
  @moduledoc """
  Upgrades a supergroup to a broadcast group; requires owner privileges in the supergroup

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_is_broadcast_group.html).
  """

  defstruct "@type": "toggleSupergroupIsBroadcastGroup", "@extra": nil, supergroup_id: nil
end

defmodule Sexy.TDL.Method.TranslateRichMessage do
  @moduledoc """
  Translates a rich message to the given language

  Answer: `Sexy.TDL.Object.RichMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | message | inputRichMessage | Rich message to translate |
  | to_language_code | string | Language code of the language to which the message is translated. See translateText.to_language_code for the list of supported values |
  | tone | string | Tone of the translation; see translateText.tone for the list of supported values |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1translate_rich_message.html).
  """

  defstruct "@type": "translateRichMessage",
            "@extra": nil,
            message: nil,
            to_language_code: nil,
            tone: nil
end

defmodule Sexy.TDL.Method.GetStarWithdrawalUrl do
  @moduledoc """
  Returns a URL for Telegram Star withdrawal

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the owner of the Telegram Stars; can be an identifier of the current user, an owned bot, or an owned supergroup or channel chat |
  | star_count | number | The number of Telegram Stars to withdraw; must be between getOption("star_withdrawal_count_min") and getOption("star_withdrawal_count_max") |
  | password | string | The 2-step verification password of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_star_withdrawal_url.html).
  """

  defstruct "@type": "getStarWithdrawalUrl",
            "@extra": nil,
            owner_id: nil,
            star_count: nil,
            password: nil
end

defmodule Sexy.TDL.Method.SearchInstalledStickerSets do
  @moduledoc """
  Searches for installed sticker sets by looking for the specified query in their title and name

  Answer: `Sexy.TDL.Object.StickerSets`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the sticker sets to search for |
  | query | string | Query to search for |
  | limit | number | The maximum number of sticker sets to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_installed_sticker_sets.html).
  """

  defstruct "@type": "searchInstalledStickerSets",
            "@extra": nil,
            sticker_type: nil,
            query: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupIsAllHistoryAvailable do
  @moduledoc """
  Toggles whether the message history of a supergroup is available to new members; requires can_change_info member right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | The identifier of the supergroup |
  | is_all_history_available | bool | The new value of is_all_history_available |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_is_all_history_available.html).
  """

  defstruct "@type": "toggleSupergroupIsAllHistoryAvailable",
            "@extra": nil,
            supergroup_id: nil,
            is_all_history_available: nil
end

defmodule Sexy.TDL.Method.ReorderChatFolders do
  @moduledoc """
  Changes the order of chat folders

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_ids | number[] | Identifiers of chat folders in the new correct order |
  | main_chat_list_position | number | Position of the main chat list among chat folders; 0-based. Can be non-zero only for Premium users |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_chat_folders.html).
  """

  defstruct "@type": "reorderChatFolders",
            "@extra": nil,
            chat_folder_ids: nil,
            main_chat_list_position: nil
end

defmodule Sexy.TDL.Method.SendBusinessMessage do
  @moduledoc """
  Sends a message on behalf of a business account; for bots only. Returns the message after it was sent

  Answer: `Sexy.TDL.Object.BusinessMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request |
  | chat_id | number | Target chat |
  | reply_to | InputMessageReplyTo | Information about the message to be replied to; pass null if none |
  | disable_notification | bool | Pass true to disable notification for the message |
  | protect_content | bool | Pass true if the content of the message must be protected from forwarding and saving |
  | effect_id | string | Identifier of the effect to apply to the message |
  | reply_markup | ReplyMarkup | Markup for replying to the message; pass null if none |
  | input_message_content | InputMessageContent | The content of the message to be sent |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_business_message.html).
  """

  defstruct "@type": "sendBusinessMessage",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            reply_to: nil,
            disable_notification: nil,
            protect_content: nil,
            effect_id: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.ReplaceStickerInSet do
  @moduledoc """
  Replaces an existing sticker in a set. The function is equivalent to removeStickerFromSet, then addStickerToSet, then setStickerPositionInSet

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Sticker set owner; ignored for regular users |
  | name | string | Sticker set name. The sticker set must be owned by the current user |
  | old_sticker | InputFile | Sticker to remove from the set |
  | new_sticker | newSticker | Sticker to add to the set |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1replace_sticker_in_set.html).
  """

  defstruct "@type": "replaceStickerInSet",
            "@extra": nil,
            user_id: nil,
            name: nil,
            old_sticker: nil,
            new_sticker: nil
end

defmodule Sexy.TDL.Method.AnswerInlineQuery do
  @moduledoc """
  Sets the result of an inline query; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_query_id | string | Identifier of the inline query |
  | is_personal | bool | Pass true if results may be cached and returned only for the user who sent the query. By default, results may be returned to any user who sends the same query |
  | button | inlineQueryResultsButton | Button to be shown above inline query results; pass null if none |
  | results | InputInlineQueryResult[] | The results of the query |
  | cache_time | number | Allowed time to cache the results of the query, in seconds |
  | next_offset | string | Offset for the next inline query; pass an empty string if there are no more results |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_inline_query.html).
  """

  defstruct "@type": "answerInlineQuery",
            "@extra": nil,
            inline_query_id: nil,
            is_personal: nil,
            button: nil,
            results: nil,
            cache_time: nil,
            next_offset: nil
end

defmodule Sexy.TDL.Method.GetChatBoostLevelFeatures do
  @moduledoc """
  Returns the list of features available on the specific chat boost level. This is an offline method

  Answer: `Sexy.TDL.Object.ChatBoostLevelFeatures`

  | Name | Type | Description |
  |------|------| ------------|
  | is_channel | bool | Pass true to get the list of features for channels; pass false to get the list of features for supergroups |
  | level | number | Chat boost level |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_boost_level_features.html).
  """

  defstruct "@type": "getChatBoostLevelFeatures", "@extra": nil, is_channel: nil, level: nil
end

defmodule Sexy.TDL.Method.SearchStickerSets do
  @moduledoc """
  Searches for sticker sets by looking for the specified query in their title and name. Excludes installed sticker sets from the results

  Answer: `Sexy.TDL.Object.StickerSets`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the sticker sets to return |
  | query | string | Query to search for |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_sticker_sets.html).
  """

  defstruct "@type": "searchStickerSets", "@extra": nil, sticker_type: nil, query: nil
end

defmodule Sexy.TDL.Method.ReuseStarSubscription do
  @moduledoc """
  Reuses an active Telegram Star subscription to a channel chat and joins the chat again

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | subscription_id | string | Identifier of the subscription |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reuse_star_subscription.html).
  """

  defstruct "@type": "reuseStarSubscription", "@extra": nil, subscription_id: nil
end

defmodule Sexy.TDL.Method.GetRecentInlineBots do
  @moduledoc """
  Returns up to 20 recently used inline bots in the order of their last usage

  Answer: `Sexy.TDL.Object.Users`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recent_inline_bots.html).
  """

  defstruct "@type": "getRecentInlineBots", "@extra": nil
end

defmodule Sexy.TDL.Method.SendEmailAddressVerificationCode do
  @moduledoc """
  Sends a code to verify an email address to be added to a user's Telegram Passport

  Answer: `Sexy.TDL.Object.EmailAddressAuthenticationCodeInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | email_address | string | Email address |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_email_address_verification_code.html).
  """

  defstruct "@type": "sendEmailAddressVerificationCode", "@extra": nil, email_address: nil
end

defmodule Sexy.TDL.Method.SetCustomLanguagePack do
  @moduledoc """
  Adds or changes a custom local language pack to the current localization target

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | info | languagePackInfo | Information about the language pack. The language pack identifier must start with 'X', consist only of English letters, digits, and hyphens, and must not exceed 64 characters. Can be called before authorization |
  | strings | languagePackString[] | Strings of the new language pack |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_custom_language_pack.html).
  """

  defstruct "@type": "setCustomLanguagePack", "@extra": nil, info: nil, strings: nil
end

defmodule Sexy.TDL.Method.ReplaceVideoChatRtmpUrl do
  @moduledoc """
  Replaces the current RTMP URL for streaming to the video chat of a chat; requires owner privileges in the chat

  Answer: `Sexy.TDL.Object.RtmpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1replace_video_chat_rtmp_url.html).
  """

  defstruct "@type": "replaceVideoChatRtmpUrl", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.RemoveFavoriteSticker do
  @moduledoc """
  Removes a sticker from the list of favorite stickers

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker | InputFile | Sticker file to delete from the list |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_favorite_sticker.html).
  """

  defstruct "@type": "removeFavoriteSticker", "@extra": nil, sticker: nil
end

defmodule Sexy.TDL.Method.GetSuitableCommunityChats do
  @moduledoc """
  Returns a list of supergroup and channel chats owned by the current user that can be added to a community

  Answer: `Sexy.TDL.Object.Chats`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_suitable_community_chats.html).
  """

  defstruct "@type": "getSuitableCommunityChats", "@extra": nil
end

defmodule Sexy.TDL.Method.JoinVideoChat do
  @moduledoc """
  Joins an active video chat. Returns the join response payload for tgcalls

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | participant_id | MessageSender | Identifier of a group call participant that will be used to join the call; pass null to join as self |
  | join_parameters | groupCallJoinParameters | Parameters to join the call |
  | invite_hash | string | Invite hash as received from internalLinkTypeVideoChat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1join_video_chat.html).
  """

  defstruct "@type": "joinVideoChat",
            "@extra": nil,
            group_call_id: nil,
            participant_id: nil,
            join_parameters: nil,
            invite_hash: nil
end

defmodule Sexy.TDL.Method.GetSuitablePersonalChats do
  @moduledoc """
  Returns a list of channel chats that can be used as a personal chat

  Answer: `Sexy.TDL.Object.Chats`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_suitable_personal_chats.html).
  """

  defstruct "@type": "getSuitablePersonalChats", "@extra": nil
end

defmodule Sexy.TDL.Method.GetPasskeyParameters do
  @moduledoc """
  Returns parameters for creating a new passkey as a JSON-serialized string

  Answer: `Sexy.TDL.Object.Text`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_passkey_parameters.html).
  """

  defstruct "@type": "getPasskeyParameters", "@extra": nil
end

defmodule Sexy.TDL.Method.AddTextCompositionStyle do
  @moduledoc """
  Adds a custom text composition style to the list of styles used by the user. May return an error with a message "TONES_SAVED_TOO_MANY" if the maximum number of added custom styles getOption("added_text_composition_style_count_max") has been reached

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name of the style |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_text_composition_style.html).
  """

  defstruct "@type": "addTextCompositionStyle", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.GetPassportAuthorizationFormAvailableElements do
  @moduledoc """
  Returns already available Telegram Passport elements suitable for completing a Telegram Passport authorization form. The result can be received only once for each authorization form

  Answer: `Sexy.TDL.Object.PassportElementsWithErrors`

  | Name | Type | Description |
  |------|------| ------------|
  | authorization_form_id | number | Authorization form identifier |
  | password | string | The 2-step verification password of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_passport_authorization_form_available_elements.html).
  """

  defstruct "@type": "getPassportAuthorizationFormAvailableElements",
            "@extra": nil,
            authorization_form_id: nil,
            password: nil
end

defmodule Sexy.TDL.Method.EditChatFolderInviteLink do
  @moduledoc """
  Edits an invite link for a chat folder

  Answer: `Sexy.TDL.Object.ChatFolderInviteLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |
  | invite_link | string | Invite link to be edited |
  | name | string | New name of the link; 0-32 characters |
  | chat_ids | number[] | New identifiers of chats to be accessible by the invite link. Use getChatsForChatFolderInviteLink to get suitable chats. Basic groups will be automatically converted to supergroups before link editing |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_chat_folder_invite_link.html).
  """

  defstruct "@type": "editChatFolderInviteLink",
            "@extra": nil,
            chat_folder_id: nil,
            invite_link: nil,
            name: nil,
            chat_ids: nil
end

defmodule Sexy.TDL.Method.OptimizeStorage do
  @moduledoc """
  Optimizes storage usage, i.e., deletes some files and returns new storage usage statistics. Secret thumbnails can't be deleted

  Answer: `Sexy.TDL.Object.StorageStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | size | number | Limit on the total size of files after deletion, in bytes. Pass -1 to use the default limit |
  | ttl | number | Limit on the time that has passed since the last time a file was accessed (or creation time for some filesystems). Pass -1 to use the default limit |
  | count | number | Limit on the total number of files after deletion. Pass -1 to use the default limit |
  | immunity_delay | number | The amount of time after the creation of a file during which it can't be deleted, in seconds. Pass -1 to use the default value |
  | file_types | FileType[] | If non-empty, only files with the given types are considered. By default, all types except thumbnails, profile photos, stickers, and wallpapers are deleted |
  | chat_ids | number[] | If non-empty, only files from the given chats are considered. Use 0 as chat identifier to delete files not belonging to any chat (e.g., profile photos) |
  | exclude_chat_ids | number[] | If non-empty, files from the given chats are excluded. Use 0 as chat identifier to exclude all files not belonging to any chat (e.g., profile photos) |
  | return_deleted_file_statistics | bool | Pass true if statistics about the files that were deleted must be returned instead of the whole storage usage statistics. Affects only returned statistics |
  | chat_limit | number | Same as in getStorageStatistics. Affects only returned statistics |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1optimize_storage.html).
  """

  defstruct "@type": "optimizeStorage",
            "@extra": nil,
            size: nil,
            ttl: nil,
            count: nil,
            immunity_delay: nil,
            file_types: nil,
            chat_ids: nil,
            exclude_chat_ids: nil,
            return_deleted_file_statistics: nil,
            chat_limit: nil
end

defmodule Sexy.TDL.Method.SetBotSettings do
  @moduledoc """
  Changes settings of a bot. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | settings | BotSetting[] | The new settings of the bot; settings that aren't specified remain unchanged |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_bot_settings.html).
  """

  defstruct "@type": "setBotSettings", "@extra": nil, bot_user_id: nil, settings: nil
end

defmodule Sexy.TDL.Method.GetInlineGameHighScores do
  @moduledoc """
  Returns game high scores and some part of the high score table in the range of the specified user; for bots only

  Answer: `Sexy.TDL.Object.GameHighScores`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_message_id | string | Inline message identifier |
  | user_id | number | User identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_inline_game_high_scores.html).
  """

  defstruct "@type": "getInlineGameHighScores",
            "@extra": nil,
            inline_message_id: nil,
            user_id: nil
end

defmodule Sexy.TDL.Method.RemoveStoryAlbumStories do
  @moduledoc """
  Removes stories from an album. If the album is owned by a supergroup or a channel chat, then requires can_edit_stories administrator right in the chat. Returns the changed album

  Answer: `Sexy.TDL.Object.StoryAlbum`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that owns the stories |
  | story_album_id | number | Identifier of the story album |
  | story_ids | number[] | Identifiers of the stories to remove from the album |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_story_album_stories.html).
  """

  defstruct "@type": "removeStoryAlbumStories",
            "@extra": nil,
            chat_id: nil,
            story_album_id: nil,
            story_ids: nil
end

defmodule Sexy.TDL.Method.GetSavedNotificationSound do
  @moduledoc """
  Returns a saved notification sound by its identifier. Returns a 404 error if there is no saved notification sound with the specified identifier

  Answer: `Sexy.TDL.Object.NotificationSound`

  | Name | Type | Description |
  |------|------| ------------|
  | notification_sound_id | string | Identifier of the notification sound |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_saved_notification_sound.html).
  """

  defstruct "@type": "getSavedNotificationSound", "@extra": nil, notification_sound_id: nil
end

defmodule Sexy.TDL.Method.CreateNewSecretChat do
  @moduledoc """
  Creates a new secret chat. Returns the newly created chat

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the target user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_new_secret_chat.html).
  """

  defstruct "@type": "createNewSecretChat", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.ClearSearchedForTags do
  @moduledoc """
  Clears the list of recently searched for hashtags or cashtags

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | clear_cashtags | bool | Pass true to clear the list of recently searched for cashtags; otherwise, the list of recently searched for hashtags will be cleared |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clear_searched_for_tags.html).
  """

  defstruct "@type": "clearSearchedForTags", "@extra": nil, clear_cashtags: nil
end

defmodule Sexy.TDL.Method.AddBotSecondaryUsername do
  @moduledoc """
  Adds a secondary username to a bot. Can be called only if userTypeBot.can_be_edited, the bot has no secondary username, and the current user has a Telegram Premium subscription. May return an error with a message "OWNER_USERNAMES_LIMIT_EXCEEDED" if the current user already owns at least getOption("secondary_bot_username_count_max") bots with a secondary username

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | username | string | The new secondary username; must be non-empty. Use checkBotUsername to check username validity |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_bot_secondary_username.html).
  """

  defstruct "@type": "addBotSecondaryUsername", "@extra": nil, bot_user_id: nil, username: nil
end

defmodule Sexy.TDL.Method.SetBirthdate do
  @moduledoc """
  Changes the birthdate of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | birthdate | birthdate | The new value of the current user's birthdate; pass null to remove the birthdate |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_birthdate.html).
  """

  defstruct "@type": "setBirthdate", "@extra": nil, birthdate: nil
end

defmodule Sexy.TDL.Method.GetGiftOnChainPurchaseTransaction do
  @moduledoc """
  Returns a transaction that must be sent from the TON wallet of the current user to buy an upgraded gift for which upgradedGift.uses_on_chain_resale is true; can be used only if getOption("can_use_ton_wallet"). Gifts for which giftResaleParameters.is_fixed_on_chain is true can be bought only if getOption("can_buy_on_chain_fixed_price_gifts") is true, and other gifts can be bought only if getOption("can_buy_on_chain_gifts") is true. The type of the returned transaction depends on the type of the sale. The gift will be received by the new owner after the transaction is executed on the TON blockchain. If the gift is bought for the current user, then it will be received by the TON wallet of the current user, and will be shown on the user's profile page if it is still in the wallet

  Answer: one of the group `Sexy.TDL.Object.GiftOnChainSaleTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_name | string | Name of the upgraded gift |
  | owner_id | MessageSender | Identifier of the user or the channel chat that will receive the gift; must be the current user if giftResaleParameters.is_fixed_on_chain is false |
  | gram_amount | string | The price of the gift, in the smallest units of TON Grams; must be equal to giftResaleParameters.gram_amount. The request fails with the error "STARGIFT_ONCHAIN_PRICE_CHANGED" if the price has changed. The amount that will be paid can be greater than the price because of blockchain fees |
  | text | formattedText | Text to show along with the gift; 0-getOption("gift_text_length_max") characters. Only Bold, Italic, Underline, Strikethrough, Spoiler, CustomEmoji, and DateTime entities are allowed. Must be empty if the receiver enabled paid messages and the price of the gift is less than the price of a paid message to the user |
  | is_private | bool | Pass true to show the gift text and sender only to the gift receiver; otherwise, everyone will be able to see them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_on_chain_purchase_transaction.html).
  """

  defstruct "@type": "getGiftOnChainPurchaseTransaction",
            "@extra": nil,
            gift_name: nil,
            owner_id: nil,
            gram_amount: nil,
            text: nil,
            is_private: nil
end

defmodule Sexy.TDL.Method.GetPassportAuthorizationForm do
  @moduledoc """
  Returns a Telegram Passport authorization form for sharing data with a service

  Answer: `Sexy.TDL.Object.PassportAuthorizationForm`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | User identifier of the service's bot |
  | scope | string | Telegram Passport element types requested by the service |
  | public_key | string | Service's public key |
  | nonce | string | Unique request identifier provided by the service |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_passport_authorization_form.html).
  """

  defstruct "@type": "getPassportAuthorizationForm",
            "@extra": nil,
            bot_user_id: nil,
            scope: nil,
            public_key: nil,
            nonce: nil
end

defmodule Sexy.TDL.Method.RemoveProxy do
  @moduledoc """
  Removes a proxy server. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | proxy_id | number | Proxy identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_proxy.html).
  """

  defstruct "@type": "removeProxy", "@extra": nil, proxy_id: nil
end

defmodule Sexy.TDL.Method.GetMainWebApp do
  @moduledoc """
  Returns information needed to open the main Web App of a bot

  Answer: `Sexy.TDL.Object.MainWebApp`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which the Web App is opened; pass 0 if none |
  | bot_user_id | number | Identifier of the target bot. If the bot is restricted for the current user, then show an error instead of calling the method |
  | start_parameter | string | Start parameter from internalLinkTypeMainWebApp |
  | parameters | webAppOpenParameters | Parameters to use to open the Web App |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_main_web_app.html).
  """

  defstruct "@type": "getMainWebApp",
            "@extra": nil,
            chat_id: nil,
            bot_user_id: nil,
            start_parameter: nil,
            parameters: nil
end

defmodule Sexy.TDL.Method.LoadQuickReplyShortcuts do
  @moduledoc """
  Loads quick reply shortcuts created by the current user. The loaded data will be sent through updateQuickReplyShortcut and updateQuickReplyShortcuts

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_quick_reply_shortcuts.html).
  """

  defstruct "@type": "loadQuickReplyShortcuts", "@extra": nil
end

defmodule Sexy.TDL.Method.CreateRichMessageWithAi do
  @moduledoc """
  Creates a new rich message using an AI model. May return an error with a message "AICOMPOSE_FLOOD_PREMIUM" if Telegram Premium is required to send further requests

  Answer: `Sexy.TDL.Object.RichMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | prompt | string | Prompt that will be used to create the message; 1-getOption("text_composition_style_prompt_length_max") characters |
  | language_code | string | Pass a language code in which the text will be created |
  | add_emojis | bool | Pass true to add emoji to the text |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_rich_message_with_ai.html).
  """

  defstruct "@type": "createRichMessageWithAi",
            "@extra": nil,
            prompt: nil,
            language_code: nil,
            add_emojis: nil
end

defmodule Sexy.TDL.Method.DeleteSavedCredentials do
  @moduledoc """
  Deletes saved credentials for all payment provider bots

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_saved_credentials.html).
  """

  defstruct "@type": "deleteSavedCredentials", "@extra": nil
end

defmodule Sexy.TDL.Method.GetBotMediaPreviewInfo do
  @moduledoc """
  Returns the list of media previews for the given language and the list of languages for which the bot has dedicated previews

  Answer: `Sexy.TDL.Object.BotMediaPreviewInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot. The bot must be owned and must have the main Web App |
  | language_code | string | A two-letter ISO 639-1 language code for which to get previews. If empty, then default previews are returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_media_preview_info.html).
  """

  defstruct "@type": "getBotMediaPreviewInfo", "@extra": nil, bot_user_id: nil, language_code: nil
end

defmodule Sexy.TDL.Method.GetChatsForChatFolderInviteLink do
  @moduledoc """
  Returns identifiers of chats from a chat folder, suitable for adding to a chat folder invite link

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chats_for_chat_folder_invite_link.html).
  """

  defstruct "@type": "getChatsForChatFolderInviteLink", "@extra": nil, chat_folder_id: nil
end

defmodule Sexy.TDL.Method.EditBusinessMessageChecklist do
  @moduledoc """
  Edits the content of a checklist in a message sent on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.BusinessMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which the message was sent |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | checklist | inputChecklist | The new checklist. If some tasks were completed, this information will be kept |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_business_message_checklist.html).
  """

  defstruct "@type": "editBusinessMessageChecklist",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            checklist: nil
end

defmodule Sexy.TDL.Method.SetSupergroupStickerSet do
  @moduledoc """
  Changes the sticker set of a supergroup; requires can_change_info administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup |
  | sticker_set_id | string | New value of the supergroup sticker set identifier. Use 0 to remove the supergroup sticker set |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_supergroup_sticker_set.html).
  """

  defstruct "@type": "setSupergroupStickerSet",
            "@extra": nil,
            supergroup_id: nil,
            sticker_set_id: nil
end

defmodule Sexy.TDL.Method.AddContact do
  @moduledoc """
  Adds a user to the contact list or edits an existing contact by their user identifier

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |
  | contact | importedContact | The contact to add or edit; phone number may be empty and needs to be specified only if known |
  | share_phone_number | bool | Pass true to share the current user's phone number with the new contact. A corresponding rule to userPrivacySettingShowPhoneNumber will be added if needed. Use the field userFullInfo.need_phone_number_privacy_exception to check whether the current user needs to be asked to share their phone number |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_contact.html).
  """

  defstruct "@type": "addContact",
            "@extra": nil,
            user_id: nil,
            contact: nil,
            share_phone_number: nil
end

defmodule Sexy.TDL.Method.CancelGiftOnChainPurchaseOffer do
  @moduledoc """
  Cancels an on-chain gift purchase offer sent by the current user; can be used only if getOption("can_use_ton_wallet"). A fine may be charged if the offer is canceled before it expires. Returns the transaction that must be sent from the TON wallet of the current user to cancel the offer. The offer is canceled only after the transaction is executed on the TON blockchain

  Answer: `Sexy.TDL.Object.GiftOnChainPurchaseOfferTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | message_id | number | Identifier of the message messageUpgradedGiftOnChainPurchaseOffer with the offer in the chat 777000 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1cancel_gift_on_chain_purchase_offer.html).
  """

  defstruct "@type": "cancelGiftOnChainPurchaseOffer", "@extra": nil, message_id: nil
end

defmodule Sexy.TDL.Method.GetOnRampPaymentAvailability do
  @moduledoc """
  Returns the available on-ramp payment methods based on the current user location

  Answer: `Sexy.TDL.Object.OnRampPaymentAvailability`

  | Name | Type | Description |
  |------|------| ------------|
  | provider_id | string | Unique identifier of the on-ramp provider |
  | cryptocurrency | string | The cryptocurrency that will be bought |
  | base_currency | string | ISO 4217 currency code of the currency that will be used for the purchase; pass an empty string if unknown |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_on_ramp_payment_availability.html).
  """

  defstruct "@type": "getOnRampPaymentAvailability",
            "@extra": nil,
            provider_id: nil,
            cryptocurrency: nil,
            base_currency: nil
end

defmodule Sexy.TDL.Method.ToggleCommunityMemberIsBanned do
  @moduledoc """
  Bans or unbans a member of a community; requires can_ban_members administrator right in the community. A banned member is banned in all chats of the community. Administrators of the community can be banned only by the owner of the community and administrators who can edit administrator rights of the member. If an owner of a chat in the community is banned, then the chat is removed from the community; in this case, can_edit_chat_list administrator right is also required

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | member_id | MessageSender | Identifier of the member to ban or unban |
  | is_banned | bool | Pass true to ban the member; pass false to unban the member |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_community_member_is_banned.html).
  """

  defstruct "@type": "toggleCommunityMemberIsBanned",
            "@extra": nil,
            community_id: nil,
            member_id: nil,
            is_banned: nil
end

defmodule Sexy.TDL.Method.GetGrossingWebAppBots do
  @moduledoc """
  Returns the highest-grossing Web App bots

  Answer: `Sexy.TDL.Object.FoundUsers`

  | Name | Type | Description |
  |------|------| ------------|
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of bots to be returned; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_grossing_web_app_bots.html).
  """

  defstruct "@type": "getGrossingWebAppBots", "@extra": nil, offset: nil, limit: nil
end

defmodule Sexy.TDL.Method.JoinLiveStory do
  @moduledoc """
  Joins a group call of an active live story. Returns the join response payload for tgcalls

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | join_parameters | groupCallJoinParameters | Parameters to join the call |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1join_live_story.html).
  """

  defstruct "@type": "joinLiveStory", "@extra": nil, group_call_id: nil, join_parameters: nil
end

defmodule Sexy.TDL.Method.GetStarRevenueStatistics do
  @moduledoc """
  Returns detailed Telegram Star revenue statistics

  Answer: `Sexy.TDL.Object.StarRevenueStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the owner of the Telegram Stars; can be an identifier of the current user, an owned bot, or a supergroup or a channel chat with supergroupFullInfo.can_get_star_revenue_statistics == true |
  | is_dark | bool | Pass true if a dark theme is used by the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_star_revenue_statistics.html).
  """

  defstruct "@type": "getStarRevenueStatistics", "@extra": nil, owner_id: nil, is_dark: nil
end

defmodule Sexy.TDL.Method.SendNewsfeedEvent do
  @moduledoc """
  Informs TDLib about an action with a message or a chat from the newsfeed that can't be observed by the server

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the channel chat |
  | message_id | number | Identifier of the message; pass 0 for newsfeedActionHideChat and newsfeedActionOpenChat if the action isn't related to a message |
  | action | NewsfeedAction | The action |
  | duration_ms | number | Duration of the action, in milliseconds; for example, the time before returning to the app after a link was opened or the duration of media viewing; 0 if unknown |
  | source | MessageSource | Source of the action; pass null if unknown |
  | recommendation | newsfeedRecommendation | The newsfeed recommendation that led to the action; pass null if the action isn't related to a recommendation |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_newsfeed_event.html).
  """

  defstruct "@type": "sendNewsfeedEvent",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            action: nil,
            duration_ms: nil,
            source: nil,
            recommendation: nil
end

defmodule Sexy.TDL.Method.WithdrawGrams do
  @moduledoc """
  Withdraws all available TON Grams of the current user directly to the TON wallet of the current user, which is created automatically if the user has no wallet yet. The user must have a valid temporary password; see createTemporaryPassword. If the wallet is being created, then the request fails with the error "WALLET_CREATING" and must be repeated later. The withdrawal is completed only after the transaction is confirmed on the TON blockchain

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1withdraw_grams.html).
  """

  defstruct "@type": "withdrawGrams", "@extra": nil
end

defmodule Sexy.TDL.Method.TestCallString do
  @moduledoc """
  Returns the received string; for testing only. This is an offline method. Can be called before authorization

  Answer: `Sexy.TDL.Object.TestString`

  | Name | Type | Description |
  |------|------| ------------|
  | x | string | String to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_call_string.html).
  """

  defstruct "@type": "testCallString", "@extra": nil, x: nil
end

defmodule Sexy.TDL.Method.SetGameScore do
  @moduledoc """
  Updates the game score of the specified user in the game; for bots only

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat to which the message with the game belongs |
  | message_id | number | Identifier of the message |
  | edit_message | bool | Pass true to edit the game message to include the current scoreboard |
  | user_id | number | User identifier |
  | score | number | The new score |
  | force | bool | Pass true to update the score even if it decreases. If the score is 0, the user will be deleted from the high score table |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_game_score.html).
  """

  defstruct "@type": "setGameScore",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            edit_message: nil,
            user_id: nil,
            score: nil,
            force: nil
end

defmodule Sexy.TDL.Method.GetChatMessageCounts do
  @moduledoc """
  Returns approximate numbers of messages of the specified types in the chat or its topic

  Answer: `Sexy.TDL.Object.ChatMessageCounts`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which to count messages |
  | topic_id | MessageTopic | Pass a topic identifier to get the numbers of messages only in a specific topic; pass null to get the numbers of messages in all topics; message threads aren't supported |
  | filters | SearchMessagesFilter[] | Filters for message content; searchMessagesFilterEmpty is unsupported in this function |
  | return_local | bool | Pass true to get the numbers of messages without sending network requests; -1 is returned for the numbers of messages, which are unknown locally |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_message_counts.html).
  """

  defstruct "@type": "getChatMessageCounts",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            filters: nil,
            return_local: nil
end

defmodule Sexy.TDL.Method.EditBusinessMessageCaption do
  @moduledoc """
  Edits the caption of a message sent on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.BusinessMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which the message was sent |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | caption | formattedText | New message content caption; pass null to remove the caption; 0-getOption("message_caption_length_max") characters |
  | show_caption_above_media | bool | Pass true to show the caption above the media; otherwise, the caption will be shown below the media. May be true only for animation, photo, and video messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_business_message_caption.html).
  """

  defstruct "@type": "editBusinessMessageCaption",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            caption: nil,
            show_caption_above_media: nil
end

defmodule Sexy.TDL.Method.ToggleHasSponsoredMessagesEnabled do
  @moduledoc """
  Toggles whether the current user has sponsored messages enabled. The setting has no effect for users without Telegram Premium for whom sponsored messages are always enabled

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | has_sponsored_messages_enabled | bool | Pass true to enable sponsored messages for the current user; false to disable them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_has_sponsored_messages_enabled.html).
  """

  defstruct "@type": "toggleHasSponsoredMessagesEnabled",
            "@extra": nil,
            has_sponsored_messages_enabled: nil
end

defmodule Sexy.TDL.Method.GetOnRampPaymentLimits do
  @moduledoc """
  Returns the limits for an on-ramp payment; only for providers that support limits retrieval

  Answer: `Sexy.TDL.Object.OnRampPaymentLimits`

  | Name | Type | Description |
  |------|------| ------------|
  | provider_id | string | Unique identifier of the on-ramp provider |
  | cryptocurrency | string | The cryptocurrency that will be bought |
  | base_currency | string | ISO 4217 currency code of the currency that will be used for the purchase |
  | payment_method_name | string | Name of the chosen payment method; pass an empty string if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_on_ramp_payment_limits.html).
  """

  defstruct "@type": "getOnRampPaymentLimits",
            "@extra": nil,
            provider_id: nil,
            cryptocurrency: nil,
            base_currency: nil,
            payment_method_name: nil
end

defmodule Sexy.TDL.Method.SetUsername do
  @moduledoc """
  Changes the editable username of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | username | string | The new value of the username. Use an empty string to remove the username. The username can't be completely removed if there is another active or disabled username |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_username.html).
  """

  defstruct "@type": "setUsername", "@extra": nil, username: nil
end

defmodule Sexy.TDL.Method.GetWebAppUrl do
  @moduledoc """
  Returns an HTTPS URL of a Web App to open from the side menu, a keyboardButtonTypeWebApp button, or an inlineQueryResultsButtonTypeWebApp button

  Answer: `Sexy.TDL.Object.WebAppUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot. If the bot is restricted for the current user, then show an error instead of calling the method |
  | url | string | The URL from a keyboardButtonTypeWebApp button, inlineQueryResultsButtonTypeWebApp button, or an empty string when the bot is opened from the side menu |
  | parameters | webAppOpenParameters | Parameters to use to open the Web App |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_web_app_url.html).
  """

  defstruct "@type": "getWebAppUrl", "@extra": nil, bot_user_id: nil, url: nil, parameters: nil
end

defmodule Sexy.TDL.Method.GetWebAppPlaceholder do
  @moduledoc """
  Returns a default placeholder for Web Apps of a bot. This is an offline method. Returns a 404 error if the placeholder isn't known

  Answer: `Sexy.TDL.Object.Outline`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_web_app_placeholder.html).
  """

  defstruct "@type": "getWebAppPlaceholder", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.SearchCallMessages do
  @moduledoc """
  Searches for call and group call messages. Returns the results in reverse chronological order (i.e., in order of decreasing message.id). For optimal performance, the number of returned messages is chosen by TDLib

  Answer: `Sexy.TDL.Object.FoundMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of messages to be returned; up to 100. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |
  | only_missed | bool | Pass true to search only for messages with missed/declined calls |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_call_messages.html).
  """

  defstruct "@type": "searchCallMessages",
            "@extra": nil,
            offset: nil,
            limit: nil,
            only_missed: nil
end

defmodule Sexy.TDL.Method.SetProfileShareTheme do
  @moduledoc """
  Changes the theme of the screen for sharing a link to the current user or a chat. The chat must have a username. Requires can_change_info administrator right in supergroups and channels

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the current user, or an identifier of a supergroup or a channel chat |
  | theme | InputProfileShareTheme | The new theme; pass null to use the default theme |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_profile_share_theme.html).
  """

  defstruct "@type": "setProfileShareTheme", "@extra": nil, chat_id: nil, theme: nil
end

defmodule Sexy.TDL.Method.SendCallLog do
  @moduledoc """
  Sends a log file for a call to Telegram servers

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | call_id | InputCall | Call identifier |
  | log_file | InputFile | Call log file. Only inputFileLocal and inputFileGenerated are supported |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_call_log.html).
  """

  defstruct "@type": "sendCallLog", "@extra": nil, call_id: nil, log_file: nil
end

defmodule Sexy.TDL.Method.GetLocalizationTargetInfo do
  @moduledoc """
  Returns information about the current localization target. This is an offline method if only_local is true. Can be called before authorization

  Answer: `Sexy.TDL.Object.LocalizationTargetInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | only_local | bool | Pass true to get only locally available information without sending network requests |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_localization_target_info.html).
  """

  defstruct "@type": "getLocalizationTargetInfo", "@extra": nil, only_local: nil
end

defmodule Sexy.TDL.Method.GetPaymentForm do
  @moduledoc """
  Returns an invoice payment form. This method must be called when the user presses an inline button of the type inlineKeyboardButtonTypeBuy, or wants to buy access to media in a messagePaidMedia message

  Answer: `Sexy.TDL.Object.PaymentForm`

  | Name | Type | Description |
  |------|------| ------------|
  | input_invoice | InputInvoice | The invoice |
  | theme | themeParameters | Preferred payment form theme; pass null to use the default theme |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_payment_form.html).
  """

  defstruct "@type": "getPaymentForm", "@extra": nil, input_invoice: nil, theme: nil
end

defmodule Sexy.TDL.Method.GetStoryInteractions do
  @moduledoc """
  Returns interactions with a story. The method can be called only for stories posted on behalf of the current user

  Answer: `Sexy.TDL.Object.StoryInteractions`

  | Name | Type | Description |
  |------|------| ------------|
  | story_id | number | Story identifier |
  | query | string | Query to search for in names, usernames, and titles; may be empty to get all relevant interactions |
  | only_contacts | bool | Pass true to get only interactions by contacts; pass false to get all relevant interactions |
  | prefer_forwards | bool | Pass true to get forwards and reposts first, then reactions, then other views; pass false to get interactions sorted just by interaction date |
  | prefer_with_reaction | bool | Pass true to get interactions with a reaction first; pass false to get interactions sorted just by interaction date. Ignored if prefer_forwards == true |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of story interactions to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_story_interactions.html).
  """

  defstruct "@type": "getStoryInteractions",
            "@extra": nil,
            story_id: nil,
            query: nil,
            only_contacts: nil,
            prefer_forwards: nil,
            prefer_with_reaction: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.DeleteAllRevokedChatInviteLinks do
  @moduledoc """
  Deletes all revoked chat invite links created by a given chat administrator. Requires administrator privileges and can_invite_users right in the chat for own links and owner privileges for other links

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | creator_user_id | number | User identifier of a chat administrator whose links will be deleted. Must be an identifier of the current user for non-owners |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_all_revoked_chat_invite_links.html).
  """

  defstruct "@type": "deleteAllRevokedChatInviteLinks",
            "@extra": nil,
            chat_id: nil,
            creator_user_id: nil
end

defmodule Sexy.TDL.Method.ReportAuthenticationCodeMissing do
  @moduledoc """
  Reports that the authentication code wasn't delivered via SMS; for official mobile applications only. Works only when the current authorization state is authorizationStateWaitCode

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | mobile_network_code | string | Current mobile network code |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_authentication_code_missing.html).
  """

  defstruct "@type": "reportAuthenticationCodeMissing", "@extra": nil, mobile_network_code: nil
end

defmodule Sexy.TDL.Method.FixRichMessageWithAi do
  @moduledoc """
  Fixes a rich message using an AI model. May return an error with a message "AICOMPOSE_FLOOD_PREMIUM" if Telegram Premium is required to send further requests

  Answer: `Sexy.TDL.Object.RichMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | message | inputRichMessage | The original message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1fix_rich_message_with_ai.html).
  """

  defstruct "@type": "fixRichMessageWithAi", "@extra": nil, message: nil
end

defmodule Sexy.TDL.Method.SearchStickers do
  @moduledoc """
  Searches for stickers from public sticker sets that correspond to any of the given emoji

  Answer: `Sexy.TDL.Object.Stickers`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the stickers to return |
  | emojis | string | Space-separated list of emojis to search for |
  | query | string | Query to search for; may be empty to search for emoji only |
  | input_language_codes | string[] | List of possible IETF language tags of the user's input language; may be empty if unknown |
  | offset | number | The offset from which to return the stickers; must be non-negative |
  | limit | number | The maximum number of stickers to be returned; 0-100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_stickers.html).
  """

  defstruct "@type": "searchStickers",
            "@extra": nil,
            sticker_type: nil,
            emojis: nil,
            query: nil,
            input_language_codes: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetAllStickerEmojis do
  @moduledoc """
  Returns unique emoji that correspond to stickers to be found by getStickers(sticker_type, query, 1000000, chat_id)

  Answer: `Sexy.TDL.Object.Emojis`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the stickers to search for |
  | query | string | Search query |
  | chat_id | number | Chat identifier for which to find stickers |
  | return_only_main_emoji | bool | Pass true if only the main emoji for each found sticker must be included in the result |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_all_sticker_emojis.html).
  """

  defstruct "@type": "getAllStickerEmojis",
            "@extra": nil,
            sticker_type: nil,
            query: nil,
            chat_id: nil,
            return_only_main_emoji: nil
end

defmodule Sexy.TDL.Method.CloseStory do
  @moduledoc """
  Informs TDLib that a story is closed by the user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | The identifier of the poster of the story to close |
  | story_id | number | The identifier of the story |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1close_story.html).
  """

  defstruct "@type": "closeStory", "@extra": nil, story_poster_chat_id: nil, story_id: nil
end

defmodule Sexy.TDL.Method.AddChecklistTasks do
  @moduledoc """
  Adds tasks to a checklist in a message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the message |
  | message_id | number | Identifier of the message containing the checklist. Use messageProperties.can_add_tasks to check whether the tasks can be added |
  | tasks | inputChecklistTask[] | List of added tasks |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_checklist_tasks.html).
  """

  defstruct "@type": "addChecklistTasks", "@extra": nil, chat_id: nil, message_id: nil, tasks: nil
end

defmodule Sexy.TDL.Method.CleanFileName do
  @moduledoc """
  Removes potentially dangerous characters from the name of a file. Returns an empty string on failure. Can be called synchronously

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | file_name | string | File name or path to the file |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clean_file_name.html).
  """

  defstruct "@type": "cleanFileName", "@extra": nil, file_name: nil
end

defmodule Sexy.TDL.Method.SetChatPhoto do
  @moduledoc """
  Changes the photo of a chat. Supported only for basic groups, supergroups, and channels. Requires can_change_info member right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | photo | InputChatPhoto | New chat photo; pass null to delete the chat photo |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_photo.html).
  """

  defstruct "@type": "setChatPhoto", "@extra": nil, chat_id: nil, photo: nil
end

defmodule Sexy.TDL.Method.RemoveSavedAnimation do
  @moduledoc """
  Removes an animation from the list of saved animations

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | animation | InputFile | Animation file to be removed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_saved_animation.html).
  """

  defstruct "@type": "removeSavedAnimation", "@extra": nil, animation: nil
end

defmodule Sexy.TDL.Method.GetApplicationConfig do
  @moduledoc """
  Returns the application config provided by the server. Can be called before authorization

  Answer: one of the group `Sexy.TDL.Object.JsonValue`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_application_config.html).
  """

  defstruct "@type": "getApplicationConfig", "@extra": nil
end

defmodule Sexy.TDL.Method.CloseSecretChat do
  @moduledoc """
  Closes a secret chat, effectively transferring its state to secretChatStateClosed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | secret_chat_id | number | Secret chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1close_secret_chat.html).
  """

  defstruct "@type": "closeSecretChat", "@extra": nil, secret_chat_id: nil
end

defmodule Sexy.TDL.Method.SetPassportElement do
  @moduledoc """
  Adds an element to the user's Telegram Passport. May return an error with a message "PHONE_VERIFICATION_NEEDED" or "EMAIL_VERIFICATION_NEEDED" if the chosen phone number or the chosen email address must be verified first

  Answer: one of the group `Sexy.TDL.Object.PassportElement`

  | Name | Type | Description |
  |------|------| ------------|
  | element | InputPassportElement | Input Telegram Passport element |
  | password | string | The 2-step verification password of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_passport_element.html).
  """

  defstruct "@type": "setPassportElement", "@extra": nil, element: nil, password: nil
end

defmodule Sexy.TDL.Method.DeleteStoryAlbum do
  @moduledoc """
  Deletes a story album. If the album is owned by a supergroup or a channel chat, then requires can_edit_stories administrator right in the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that owns the stories |
  | story_album_id | number | Identifier of the story album |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_story_album.html).
  """

  defstruct "@type": "deleteStoryAlbum", "@extra": nil, chat_id: nil, story_album_id: nil
end

defmodule Sexy.TDL.Method.ToggleGroupCallAreMessagesAllowed do
  @moduledoc """
  Toggles whether participants of a group call can send messages there. Requires groupCall.can_toggle_are_messages_allowed right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | are_messages_allowed | bool | New value of the are_messages_allowed setting |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_group_call_are_messages_allowed.html).
  """

  defstruct "@type": "toggleGroupCallAreMessagesAllowed",
            "@extra": nil,
            group_call_id: nil,
            are_messages_allowed: nil
end

defmodule Sexy.TDL.Method.SetChatMessageAutoDeleteTime do
  @moduledoc """
  Changes the message auto-delete or self-destruct (for secret chats) time in a chat. Requires can_change_info administrator right in basic groups, supergroups, and channels. Message auto-delete time can't be changed in a chat with the current user (Saved Messages) and the chat 777000 (Telegram)

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_auto_delete_time | number | New time value, in seconds; unless the chat is secret, it must be from 0 up to 365 * 86400 and be divisible by 86400. If 0, then messages aren't deleted automatically |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_message_auto_delete_time.html).
  """

  defstruct "@type": "setChatMessageAutoDeleteTime",
            "@extra": nil,
            chat_id: nil,
            message_auto_delete_time: nil
end

defmodule Sexy.TDL.Method.SetAuthenticationPhoneNumber do
  @moduledoc """
  Sets the phone number of the user and sends an authentication code to the user. Works only when the current authorization state is authorizationStateWaitPhoneNumber, or if there is no pending authentication query and the current authorization state is authorizationStateWaitPremiumPurchase, authorizationStateWaitEmailAddress, authorizationStateWaitEmailCode, authorizationStateWaitCode, authorizationStateWaitRegistration, or authorizationStateWaitPassword

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | phone_number | string | The phone number of the user, in international format |
  | settings | phoneNumberAuthenticationSettings | Settings for the authentication of the user's phone number; pass null to use default settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_authentication_phone_number.html).
  """

  defstruct "@type": "setAuthenticationPhoneNumber",
            "@extra": nil,
            phone_number: nil,
            settings: nil
end

defmodule Sexy.TDL.Method.GetPreferredCountryLanguage do
  @moduledoc """
  Returns an IETF language tag of the language preferred in the country, which must be used to fill native fields in Telegram Passport personal details. Returns a 404 error if unknown

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | country_code | string | A two-letter ISO 3166-1 alpha-2 country code |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_preferred_country_language.html).
  """

  defstruct "@type": "getPreferredCountryLanguage", "@extra": nil, country_code: nil
end

defmodule Sexy.TDL.Method.ViewTrendingStickerSets do
  @moduledoc """
  Informs the server that some trending sticker sets have been viewed by the user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_set_ids | string[] | Identifiers of viewed trending sticker sets |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1view_trending_sticker_sets.html).
  """

  defstruct "@type": "viewTrendingStickerSets", "@extra": nil, sticker_set_ids: nil
end

defmodule Sexy.TDL.Method.GetManagedBotToken do
  @moduledoc """
  Returns the token of a managed bot; for bots only

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the managed bot |
  | revoke | bool | Pass true to revoke the current token and create a new one |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_managed_bot_token.html).
  """

  defstruct "@type": "getManagedBotToken", "@extra": nil, bot_user_id: nil, revoke: nil
end

defmodule Sexy.TDL.Method.SetChatMemberStatus do
  @moduledoc """
  Changes the status of a chat member; requires can_invite_users member right to add a chat member, can_promote_members administrator right to change administrator rights of the member, and can_restrict_members administrator right to change restrictions of a user. This function is currently not suitable for transferring chat ownership; use transferChatOwnership instead. Use addChatMember or banChatMember if some additional parameters need to be passed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | member_id | MessageSender | Member identifier. Chats can only be banned and unbanned in supergroups and channels |
  | status | ChatMemberStatus | The new status of the member in the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_member_status.html).
  """

  defstruct "@type": "setChatMemberStatus",
            "@extra": nil,
            chat_id: nil,
            member_id: nil,
            status: nil
end

defmodule Sexy.TDL.Method.GetSupergroup do
  @moduledoc """
  Returns information about a supergroup or a channel by its identifier. This is an offline method if the current user is not a bot

  Answer: `Sexy.TDL.Object.Supergroup`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Supergroup or channel identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_supergroup.html).
  """

  defstruct "@type": "getSupergroup", "@extra": nil, supergroup_id: nil
end

defmodule Sexy.TDL.Method.CreateForumTopic do
  @moduledoc """
  Creates a topic in a forum supergroup chat or a chat with a bot with topics; requires can_manage_topics administrator or can_create_topics member right in the supergroup

  Answer: `Sexy.TDL.Object.ForumTopicInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | name | string | Name of the topic; 1-128 characters |
  | is_name_implicit | bool | Pass true if the name of the topic wasn't entered explicitly; for chats with bots only |
  | icon | forumTopicIcon | Icon of the topic. The icon color must be one of 0x6FB9F0, 0xFFD67E, 0xCB86DB, 0x8EEE98, 0xFF93B2, or 0xFB6F5F. Telegram Premium users can use any custom emoji as topic icon; other users can use only a custom emoji returned by getForumTopicDefaultIcons |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_forum_topic.html).
  """

  defstruct "@type": "createForumTopic",
            "@extra": nil,
            chat_id: nil,
            name: nil,
            is_name_implicit: nil,
            icon: nil
end

defmodule Sexy.TDL.Method.RemoveRecentSticker do
  @moduledoc """
  Removes a sticker from the list of recently used stickers

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | is_attached | bool | Pass true to remove the sticker from the list of stickers recently attached to photo or video files; pass false to remove the sticker from the list of recently sent stickers |
  | sticker | InputFile | Sticker file to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_recent_sticker.html).
  """

  defstruct "@type": "removeRecentSticker", "@extra": nil, is_attached: nil, sticker: nil
end

defmodule Sexy.TDL.Method.SetGroupCallPaidMessageStarCount do
  @moduledoc """
  Changes the minimum number of Telegram Stars that must be paid by a general participant for each sent message to a live story call. Requires groupCall.can_be_managed right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier; must be an identifier of a live story call |
  | paid_message_star_count | number | The new minimum number of Telegram Stars; 0-getOption("paid_group_call_message_star_count_max") |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_group_call_paid_message_star_count.html).
  """

  defstruct "@type": "setGroupCallPaidMessageStarCount",
            "@extra": nil,
            group_call_id: nil,
            paid_message_star_count: nil
end

defmodule Sexy.TDL.Method.DeleteSavedOrderInfo do
  @moduledoc """
  Deletes saved order information

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_saved_order_info.html).
  """

  defstruct "@type": "deleteSavedOrderInfo", "@extra": nil
end

defmodule Sexy.TDL.Method.SetMainProfileTab do
  @moduledoc """
  Changes the main profile tab of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | main_profile_tab | ProfileTab | The new value of the main profile tab |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_main_profile_tab.html).
  """

  defstruct "@type": "setMainProfileTab", "@extra": nil, main_profile_tab: nil
end

defmodule Sexy.TDL.Method.GetMessageAddedReactions do
  @moduledoc """
  Returns reactions added for a message, along with their sender

  Answer: `Sexy.TDL.Object.AddedReactions`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message. Use message.interaction_info.reactions.can_get_added_reactions to check whether added reactions can be received for the message |
  | reaction_type | ReactionType | Type of the reactions to return; pass null to return all added reactions; reactionTypePaid isn't supported |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of reactions to be returned; must be positive and can't be greater than 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_added_reactions.html).
  """

  defstruct "@type": "getMessageAddedReactions",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reaction_type: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.HideContactCloseBirthdays do
  @moduledoc """
  Hides the list of contacts who have close birthdays for 24 hours

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1hide_contact_close_birthdays.html).
  """

  defstruct "@type": "hideContactCloseBirthdays", "@extra": nil
end

defmodule Sexy.TDL.Method.GetUser do
  @moduledoc """
  Returns information about a user by their identifier. This is an offline method if the current user is not a bot

  Answer: `Sexy.TDL.Object.User`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user.html).
  """

  defstruct "@type": "getUser", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.AddSavedNotificationSound do
  @moduledoc """
  Adds a new notification sound to the list of saved notification sounds. The new notification sound is added to the top of the list. If it is already in the list, its position isn't changed

  Answer: `Sexy.TDL.Object.NotificationSound`

  | Name | Type | Description |
  |------|------| ------------|
  | sound | InputFile | Notification sound file to add |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_saved_notification_sound.html).
  """

  defstruct "@type": "addSavedNotificationSound", "@extra": nil, sound: nil
end

defmodule Sexy.TDL.Method.EditMessageLiveLocation do
  @moduledoc """
  Edits the message content of a live location. Messages can be edited for a limited period of time specified in the live location. Returns the edited message after the edit is completed on the server side

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message. Use messageProperties.can_be_edited to check whether the message can be edited |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none; for bots only |
  | location | liveLocation | New live location of the message; pass null to stop sharing the live location. If the new live_period isn't set to 0x7FFFFFFF, then it must not exceed the current live_period by more than a day, and the live location expiration date must remain in the next 90 days |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_message_live_location.html).
  """

  defstruct "@type": "editMessageLiveLocation",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            location: nil
end

defmodule Sexy.TDL.Method.GetStoryPublicForwards do
  @moduledoc """
  Returns forwards of a story as a message to public chats and reposts by public channels. Can be used only if the story is posted on behalf of the current user or story.can_get_statistics == true. For optimal performance, the number of returned messages and stories is chosen by TDLib

  Answer: `Sexy.TDL.Object.PublicForwards`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | The identifier of the poster of the story |
  | story_id | number | The identifier of the story |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of messages and stories to be returned; must be positive and can't be greater than 100. For optimal performance, the number of returned objects is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_story_public_forwards.html).
  """

  defstruct "@type": "getStoryPublicForwards",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetChatInviteLinkCounts do
  @moduledoc """
  Returns the list of chat administrators with the number of their invite links. Requires owner privileges in the chat

  Answer: `Sexy.TDL.Object.ChatInviteLinkCounts`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_invite_link_counts.html).
  """

  defstruct "@type": "getChatInviteLinkCounts", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.OpenBotSimilarBot do
  @moduledoc """
  Informs TDLib that a bot was opened from the list of similar bots

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the original bot for which similar bots were requested |
  | opened_bot_user_id | number | Identifier of the opened bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1open_bot_similar_bot.html).
  """

  defstruct "@type": "openBotSimilarBot", "@extra": nil, bot_user_id: nil, opened_bot_user_id: nil
end

defmodule Sexy.TDL.Method.GetLiveStoryStreamer do
  @moduledoc """
  Returns information about the user or the chat that streams to a live story; for live stories that aren't an RTMP stream only

  Answer: `Sexy.TDL.Object.GroupCallParticipant`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_live_story_streamer.html).
  """

  defstruct "@type": "getLiveStoryStreamer", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.GetRecommendedChats do
  @moduledoc """
  Returns a list of channel chats recommended to the current user

  Answer: `Sexy.TDL.Object.Chats`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recommended_chats.html).
  """

  defstruct "@type": "getRecommendedChats", "@extra": nil
end

defmodule Sexy.TDL.Method.GetKeywordEmojis do
  @moduledoc """
  Returns emojis matching the keyword. Supported only if the file database is enabled. The order of results is unspecified

  Answer: `Sexy.TDL.Object.Emojis`

  | Name | Type | Description |
  |------|------| ------------|
  | text | string | Text to search for |
  | input_language_codes | string[] | List of possible IETF language tags of the user's input language; may be empty if unknown |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_keyword_emojis.html).
  """

  defstruct "@type": "getKeywordEmojis", "@extra": nil, text: nil, input_language_codes: nil
end

defmodule Sexy.TDL.Method.GetUserChatBoosts do
  @moduledoc """
  Returns the list of boosts applied to a chat by a given user; requires administrator rights in the chat; for bots only

  Answer: `Sexy.TDL.Object.FoundChatBoosts`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | user_id | number | Identifier of the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user_chat_boosts.html).
  """

  defstruct "@type": "getUserChatBoosts", "@extra": nil, chat_id: nil, user_id: nil
end

defmodule Sexy.TDL.Method.SetCommands do
  @moduledoc """
  Sets the list of commands supported by the bot for the given user scope and language; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | scope | BotCommandScope | The scope to which the commands are relevant; pass null to change commands in the default bot command scope |
  | language_code | string | A two-letter ISO 639-1 language code. If empty, the commands will be applied to all users from the given scope for whose language there are no dedicated commands |
  | commands | botCommand[] | List of the bot's commands |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_commands.html).
  """

  defstruct "@type": "setCommands", "@extra": nil, scope: nil, language_code: nil, commands: nil
end

defmodule Sexy.TDL.Method.GetThemeParametersJsonString do
  @moduledoc """
  Converts a themeParameters object to the corresponding JSON-serialized string. Can be called synchronously

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | theme | themeParameters | Theme parameters to convert to JSON |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_theme_parameters_json_string.html).
  """

  defstruct "@type": "getThemeParametersJsonString", "@extra": nil, theme: nil
end

defmodule Sexy.TDL.Method.GetLogVerbosityLevel do
  @moduledoc """
  Returns the current verbosity level of the internal logging of TDLib. Can be called synchronously

  Answer: `Sexy.TDL.Object.LogVerbosityLevel`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_log_verbosity_level.html).
  """

  defstruct "@type": "getLogVerbosityLevel", "@extra": nil
end

defmodule Sexy.TDL.Method.GetUserTonWalletAddresses do
  @moduledoc """
  Returns TON wallet addresses of the specified users; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.UserTonWalletAddresses`

  | Name | Type | Description |
  |------|------| ------------|
  | user_ids | number[] | Identifiers of the users whose wallet addresses have to be returned. If a user has no TON wallet, it will be skipped in the result |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user_ton_wallet_addresses.html).
  """

  defstruct "@type": "getUserTonWalletAddresses", "@extra": nil, user_ids: nil
end

defmodule Sexy.TDL.Method.GetLoginUrlInfo do
  @moduledoc """
  Returns information about a button of the type inlineKeyboardButtonTypeLoginUrl. The method needs to be called when the user presses the button

  Answer: one of the group `Sexy.TDL.Object.LoginUrlInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the message with the button |
  | message_id | number | Message identifier of the message with the button. The message must not be scheduled |
  | button_id | number | Button identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_login_url_info.html).
  """

  defstruct "@type": "getLoginUrlInfo",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            button_id: nil
end

defmodule Sexy.TDL.Method.DeleteRevokedChatInviteLink do
  @moduledoc """
  Deletes a revoked chat invite link. Requires administrator privileges and can_invite_users right in the chat for own links and owner privileges for other links

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | invite_link | string | Invite link to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_revoked_chat_invite_link.html).
  """

  defstruct "@type": "deleteRevokedChatInviteLink", "@extra": nil, chat_id: nil, invite_link: nil
end

defmodule Sexy.TDL.Method.GetChatListsToAddChat do
  @moduledoc """
  Returns chat lists to which the chat can be added. This is an offline method

  Answer: `Sexy.TDL.Object.ChatLists`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_lists_to_add_chat.html).
  """

  defstruct "@type": "getChatListsToAddChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetDirectMessagesChatTopicMessageByDate do
  @moduledoc """
  Returns the last message sent in the topic in a channel direct messages chat administered by the current user no later than the specified date

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | topic_id | number | Identifier of the topic whose messages will be fetched |
  | date | number | Point in time (Unix timestamp) relative to which to search for messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_direct_messages_chat_topic_message_by_date.html).
  """

  defstruct "@type": "getDirectMessagesChatTopicMessageByDate",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            date: nil
end

defmodule Sexy.TDL.Method.EncryptGroupCallData do
  @moduledoc """
  Encrypts group call data before sending it over the network using tgcalls

  Answer: `Sexy.TDL.Object.Data`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier. The call must not be a video chat |
  | data_channel | GroupCallDataChannel | Data channel for which data is encrypted |
  | data | bytes | Data to encrypt |
  | unencrypted_prefix_size | number | Size of the data prefix that must be kept unencrypted |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1encrypt_group_call_data.html).
  """

  defstruct "@type": "encryptGroupCallData",
            "@extra": nil,
            group_call_id: nil,
            data_channel: nil,
            data: nil,
            unencrypted_prefix_size: nil
end

defmodule Sexy.TDL.Method.RemoveContacts do
  @moduledoc """
  Removes users from the contact list

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_ids | number[] | Identifiers of users to be deleted |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_contacts.html).
  """

  defstruct "@type": "removeContacts", "@extra": nil, user_ids: nil
end

defmodule Sexy.TDL.Method.ToggleBotCanManageEmojiStatus do
  @moduledoc """
  Toggles whether the bot can manage the emoji status of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | User identifier of the bot |
  | can_manage_emoji_status | bool | Pass true if the bot is allowed to change the emoji status of the user; pass false otherwise |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_bot_can_manage_emoji_status.html).
  """

  defstruct "@type": "toggleBotCanManageEmojiStatus",
            "@extra": nil,
            bot_user_id: nil,
            can_manage_emoji_status: nil
end

defmodule Sexy.TDL.Method.SearchOutgoingDocumentMessages do
  @moduledoc """
  Searches for outgoing messages with content of the type messageDocument in all chats except secret chats. Returns the results in reverse chronological order

  Answer: `Sexy.TDL.Object.FoundMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for in document file name and message caption |
  | limit | number | The maximum number of messages to be returned; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_outgoing_document_messages.html).
  """

  defstruct "@type": "searchOutgoingDocumentMessages", "@extra": nil, query: nil, limit: nil
end

defmodule Sexy.TDL.Method.DisconnectTonConnectSession do
  @moduledoc """
  Closes a TON Connect session

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Unique identifier of the TON Connect session to close |
  | body | bytes | Encrypted body of the disconnect event; may be empty if the session has already been closed. Use getTonConnectSessionNextEventId to get the event identifier for the event |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1disconnect_ton_connect_session.html).
  """

  defstruct "@type": "disconnectTonConnectSession", "@extra": nil, session_id: nil, body: nil
end

defmodule Sexy.TDL.Method.ReadAllForumTopicPollVotes do
  @moduledoc """
  Marks all poll votes in a topic in a forum supergroup chat as read

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_id | number | Identifier of the forum topic in which poll votes are marked as read |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_all_forum_topic_poll_votes.html).
  """

  defstruct "@type": "readAllForumTopicPollVotes",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil
end

defmodule Sexy.TDL.Method.GetGroupCallParticipants do
  @moduledoc """
  Returns information about participants of a non-joined group call that is not bound to a chat

  Answer: `Sexy.TDL.Object.GroupCallParticipants`

  | Name | Type | Description |
  |------|------| ------------|
  | input_group_call | InputGroupCall | The group call whose participants will be returned |
  | limit | number | The maximum number of participants to return; must be positive |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_group_call_participants.html).
  """

  defstruct "@type": "getGroupCallParticipants", "@extra": nil, input_group_call: nil, limit: nil
end

defmodule Sexy.TDL.Method.UnpinAllForumTopicMessages do
  @moduledoc """
  Removes all pinned messages from a topic in a forum supergroup chat or a chat with a bot with topics; requires can_pin_messages member right in the supergroup

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | forum_topic_id | number | Identifier of the forum topic in which messages will be unpinned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1unpin_all_forum_topic_messages.html).
  """

  defstruct "@type": "unpinAllForumTopicMessages",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil
end

defmodule Sexy.TDL.Method.ReplyToCallbackQueryWithEphemeralMessage do
  @moduledoc """
  Replies to a callback query with an ephemeral message; for bots only. Returns the sent message

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | callback_query_id | string | Identifier of the callback query |
  | replace_callback_query_message | bool | Pass true if the ephemeral message must replace the message from which the callback query originated |
  | protect_content | bool | Pass true if the content of the message must be protected from forwarding and saving |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | input_message_content | InputMessageContent | New content of the message. Must be one of the following types: inputMessageText, inputMessageAnimation, inputMessageAudio, inputMessageDocument, inputMessagePhoto, inputMessageRichMessage, inputMessageSticker, inputMessageVideo, inputMessageVideoNote, inputMessageVoiceNote, inputMessageLocation, inputMessageVenue, or inputMessageContact |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reply_to_callback_query_with_ephemeral_message.html).
  """

  defstruct "@type": "replyToCallbackQueryWithEphemeralMessage",
            "@extra": nil,
            callback_query_id: nil,
            replace_callback_query_message: nil,
            protect_content: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.CheckOauthRequestMatchCode do
  @moduledoc """
  Checks a match-code for an OAuth authorization request. If it fails, then the authorization request has failed. Otherwise, an authorization confirmation dialog must be shown and the link must be processed using acceptOauthRequest or declineOauthRequest

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | url | string | URL of the OAuth deep link |
  | match_code | string | The matching code chosen by the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_oauth_request_match_code.html).
  """

  defstruct "@type": "checkOauthRequestMatchCode", "@extra": nil, url: nil, match_code: nil
end

defmodule Sexy.TDL.Method.GetChatActiveStories do
  @moduledoc """
  Returns the list of active stories posted by the given chat

  Answer: `Sexy.TDL.Object.ChatActiveStories`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_active_stories.html).
  """

  defstruct "@type": "getChatActiveStories", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetSupergroupFullInfo do
  @moduledoc """
  Returns full information about a supergroup or a channel by its identifier, cached for up to 1 minute

  Answer: `Sexy.TDL.Object.SupergroupFullInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Supergroup or channel identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_supergroup_full_info.html).
  """

  defstruct "@type": "getSupergroupFullInfo", "@extra": nil, supergroup_id: nil
end

defmodule Sexy.TDL.Method.GetChatInviteLinks do
  @moduledoc """
  Returns invite links for a chat created by the specified administrator. Requires administrator privileges and can_invite_users right in the chat to get own links and owner privileges to get other links

  Answer: `Sexy.TDL.Object.ChatInviteLinks`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | creator_user_id | number | User identifier of a chat administrator. Must be an identifier of the current user for non-owners |
  | is_revoked | bool | Pass true if revoked links need to be returned instead of active or expired |
  | offset_date | number | Creation date of an invite link starting after which to return invite links; use 0 to get results from the beginning |
  | offset_invite_link | string | Invite link starting after which to return invite links; use an empty string to get results from the beginning |
  | limit | number | The maximum number of invite links to return; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_invite_links.html).
  """

  defstruct "@type": "getChatInviteLinks",
            "@extra": nil,
            chat_id: nil,
            creator_user_id: nil,
            is_revoked: nil,
            offset_date: nil,
            offset_invite_link: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetVideoChatRtmpUrl do
  @moduledoc """
  Returns the RTMP URL for streaming to the video chat of a chat; requires can_manage_video_chats administrator right

  Answer: `Sexy.TDL.Object.RtmpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_video_chat_rtmp_url.html).
  """

  defstruct "@type": "getVideoChatRtmpUrl", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.ChangeStickerSet do
  @moduledoc """
  Installs/uninstalls or activates/archives a sticker set

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | set_id | string | Identifier of the sticker set |
  | is_installed | bool | The new value of is_installed |
  | is_archived | bool | The new value of is_archived. A sticker set can't be installed and archived simultaneously |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1change_sticker_set.html).
  """

  defstruct "@type": "changeStickerSet",
            "@extra": nil,
            set_id: nil,
            is_installed: nil,
            is_archived: nil
end

defmodule Sexy.TDL.Method.SearchBackground do
  @moduledoc """
  Searches for a background by its name

  Answer: `Sexy.TDL.Object.Background`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | The name of the background |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_background.html).
  """

  defstruct "@type": "searchBackground", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.GetUpgradedGiftVariants do
  @moduledoc """
  Returns all possible variants of upgraded gifts for a regular gift

  Answer: `Sexy.TDL.Object.GiftUpgradeVariants`

  | Name | Type | Description |
  |------|------| ------------|
  | regular_gift_id | string | Identifier of the regular gift |
  | return_upgrade_models | bool | Pass true to get models that can be obtained by upgrading a regular gift |
  | return_craft_models | bool | Pass true to get models that can be obtained by crafting a gift from upgraded gifts |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_upgraded_gift_variants.html).
  """

  defstruct "@type": "getUpgradedGiftVariants",
            "@extra": nil,
            regular_gift_id: nil,
            return_upgrade_models: nil,
            return_craft_models: nil
end

defmodule Sexy.TDL.Method.GetDeepLinkInfo do
  @moduledoc """
  Returns information about a tg:// deep link. Use "tg://need_update_for_some_feature" or "tg:some_unsupported_feature" for testing. Returns a 404 error for unknown links. Can be called before authorization

  Answer: `Sexy.TDL.Object.DeepLinkInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | link | string | The link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_deep_link_info.html).
  """

  defstruct "@type": "getDeepLinkInfo", "@extra": nil, link: nil
end

defmodule Sexy.TDL.Method.SetAutoDownloadSettings do
  @moduledoc """
  Sets auto-download settings

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | settings | autoDownloadSettings | New user auto-download settings |
  | type | NetworkType | Type of the network for which the new settings are relevant |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_auto_download_settings.html).
  """

  defstruct "@type": "setAutoDownloadSettings", "@extra": nil, settings: nil, type: nil
end

defmodule Sexy.TDL.Method.GetMessageThread do
  @moduledoc """
  Returns information about a message thread. Can be used only if messageProperties.can_get_message_thread == true

  Answer: `Sexy.TDL.Object.MessageThreadInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_thread.html).
  """

  defstruct "@type": "getMessageThread", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.SendWebAppCustomRequest do
  @moduledoc """
  Sends a custom request from a Web App

  Answer: `Sexy.TDL.Object.CustomRequestResult`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the bot |
  | method | string | The method name |
  | parameters | string | JSON-serialized method parameters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_web_app_custom_request.html).
  """

  defstruct "@type": "sendWebAppCustomRequest",
            "@extra": nil,
            bot_user_id: nil,
            method: nil,
            parameters: nil
end

defmodule Sexy.TDL.Method.TranslateText do
  @moduledoc """
  Translates a text to the given language; must not be used in secret chats. If the current user is a Telegram Premium user, then text formatting is preserved

  Answer: `Sexy.TDL.Object.FormattedText`

  | Name | Type | Description |
  |------|------| ------------|
  | text | formattedText | Text to translate |
  | to_language_code | string | Language code of the language to which the message is translated. Must be one of "af", "sq", "am", "ar", "hy", "az", "eu", "be", "bn", "bs", "bg", "ca", "ceb", "zh-CN", "zh", "zh-Hans", "zh-TW", "zh-Hant", "co", "hr", "cs", "da", "nl", "en", "eo", "et", "fi", "fr", "fy", "gl", "ka", "de", "el", "gu", "ht", "ha", "haw", "he", "iw", "hi", "hmn", "hu", "is", "ig", "id", "in", "ga", "it", "ja", "jv", "kn", "kk", "km", "rw", "ko", "ku", "ky", "lo", "la", "lv", "lt", "lb", "mk", "mg", "ms", "ml", "mt", "mi", "mr", "mn", "my", "ne", "no", "ny", "or", "ps", "fa", "pl", "pt", "pt-BR", "pa", "ro", "ru", "sm", "gd", "sr", "st", "sn", "sd", "si", "sk", "sl", "so", "es", "su", "sw", "sv", "tl", "tg", "ta", "tt", "te", "th", "tr", "tk", "uk", "ur", "ug", "uz", "vi", "cy", "xh", "yi", "ji", "yo", "zu" |
  | tone | string | Tone of the translation; must be one of "", "formal", "neutral", or "casual"; defaults to "neutral" |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1translate_text.html).
  """

  defstruct "@type": "translateText", "@extra": nil, text: nil, to_language_code: nil, tone: nil
end

defmodule Sexy.TDL.Method.GetTonCenterStreamingApiUrl do
  @moduledoc """
  Returns a URL for the TON Center Streaming API

  Answer: `Sexy.TDL.Object.TonCenterStreamingApiUrl`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_center_streaming_api_url.html).
  """

  defstruct "@type": "getTonCenterStreamingApiUrl", "@extra": nil
end

defmodule Sexy.TDL.Method.AddPendingPaidMessageReaction do
  @moduledoc """
  Adds the paid message reaction to a message. Use getMessageAvailableReactions to check whether the reaction is available for the message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | star_count | number | Number of Telegram Stars to be used for the reaction. The total number of pending paid reactions must not exceed getOption("paid_reaction_star_count_max") |
  | type | PaidReactionType | Type of the paid reaction; pass null if the user didn't choose the reaction type explicitly, for example, if the reaction is set from the message bubble |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_pending_paid_message_reaction.html).
  """

  defstruct "@type": "addPendingPaidMessageReaction",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            star_count: nil,
            type: nil
end

defmodule Sexy.TDL.Method.GetTemporaryPasswordState do
  @moduledoc """
  Returns information about the current temporary password

  Answer: `Sexy.TDL.Object.TemporaryPasswordState`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_temporary_password_state.html).
  """

  defstruct "@type": "getTemporaryPasswordState", "@extra": nil
end

defmodule Sexy.TDL.Method.GetDefaultMessageAutoDeleteTime do
  @moduledoc """
  Returns the default message auto-delete time setting for new chats

  Answer: `Sexy.TDL.Object.MessageAutoDeleteTime`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_default_message_auto_delete_time.html).
  """

  defstruct "@type": "getDefaultMessageAutoDeleteTime", "@extra": nil
end

defmodule Sexy.TDL.Method.ToggleGroupCallIsMyVideoEnabled do
  @moduledoc """
  Toggles whether the current user's video is enabled

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | is_my_video_enabled | bool | Pass true if the current user's video is enabled |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_group_call_is_my_video_enabled.html).
  """

  defstruct "@type": "toggleGroupCallIsMyVideoEnabled",
            "@extra": nil,
            group_call_id: nil,
            is_my_video_enabled: nil
end

defmodule Sexy.TDL.Method.CanSendGift do
  @moduledoc """
  Checks whether a gift with next_send_date in the future can be sent already

  Answer: one of the group `Sexy.TDL.Object.CanSendGiftResult`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_id | string | Identifier of the gift to send |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1can_send_gift.html).
  """

  defstruct "@type": "canSendGift", "@extra": nil, gift_id: nil
end

defmodule Sexy.TDL.Method.SetBotInfoShortDescription do
  @moduledoc """
  Sets the text shown on a bot's profile page and sent together with the link when users share the bot. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | language_code | string | A two-letter ISO 639-1 language code. If empty, the short description will be shown to all users for whose languages there is no dedicated description |
  | short_description | string | New bot's short description in the specified language |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_bot_info_short_description.html).
  """

  defstruct "@type": "setBotInfoShortDescription",
            "@extra": nil,
            bot_user_id: nil,
            language_code: nil,
            short_description: nil
end

defmodule Sexy.TDL.Method.ReportChatSponsoredMessage do
  @moduledoc """
  Reports a sponsored message to Telegram moderators

  Answer: one of the group `Sexy.TDL.Object.ReportSponsoredResult`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the sponsored message |
  | message_id | number | Identifier of the sponsored message |
  | option_id | bytes | Option identifier chosen by the user; leave empty for the initial request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_chat_sponsored_message.html).
  """

  defstruct "@type": "reportChatSponsoredMessage",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            option_id: nil
end

defmodule Sexy.TDL.Method.GetMessageViewers do
  @moduledoc """
  Returns viewers of a recent outgoing message in a basic group or a supergroup chat. For video notes and voice notes, only users who opened the content of the message are returned. The method can be called if messageProperties.can_get_viewers == true

  Answer: `Sexy.TDL.Object.MessageViewers`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_viewers.html).
  """

  defstruct "@type": "getMessageViewers", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.GetUpgradedGiftsPromotionalAnimation do
  @moduledoc """
  Returns the promotional animation for upgraded gifts

  Answer: `Sexy.TDL.Object.Animation`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_upgraded_gifts_promotional_animation.html).
  """

  defstruct "@type": "getUpgradedGiftsPromotionalAnimation", "@extra": nil
end

defmodule Sexy.TDL.Method.GetSearchSponsoredChats do
  @moduledoc """
  Returns sponsored chats to be shown in the search results

  Answer: `Sexy.TDL.Object.SponsoredChats`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query the user searches for |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_search_sponsored_chats.html).
  """

  defstruct "@type": "getSearchSponsoredChats", "@extra": nil, query: nil
end

defmodule Sexy.TDL.Method.SetBusinessAwayMessageSettings do
  @moduledoc """
  Changes the business away message settings of the current user. Requires a Telegram Business subscription

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | away_message_settings | businessAwayMessageSettings | The new settings for the away message of the business; pass null to disable the away message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_away_message_settings.html).
  """

  defstruct "@type": "setBusinessAwayMessageSettings", "@extra": nil, away_message_settings: nil
end

defmodule Sexy.TDL.Method.SetUserSupportInfo do
  @moduledoc """
  Sets support information for the given user; for Telegram support only

  Answer: `Sexy.TDL.Object.UserSupportInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | message | formattedText | New information message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_user_support_info.html).
  """

  defstruct "@type": "setUserSupportInfo", "@extra": nil, user_id: nil, message: nil
end

defmodule Sexy.TDL.Method.SetLogTagVerbosityLevel do
  @moduledoc """
  Sets the verbosity level for a specified TDLib internal log tag. Can be called synchronously

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | tag | string | Logging tag for which to change the verbosity level |
  | new_verbosity_level | number | New verbosity level; 1-1024 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_log_tag_verbosity_level.html).
  """

  defstruct "@type": "setLogTagVerbosityLevel", "@extra": nil, tag: nil, new_verbosity_level: nil
end

defmodule Sexy.TDL.Method.ToggleChatDefaultDisableNotification do
  @moduledoc """
  Changes the value of the default disable_notification parameter, used when a message is sent to a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | default_disable_notification | bool | New value of default_disable_notification |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_default_disable_notification.html).
  """

  defstruct "@type": "toggleChatDefaultDisableNotification",
            "@extra": nil,
            chat_id: nil,
            default_disable_notification: nil
end

defmodule Sexy.TDL.Method.GetUserFullInfo do
  @moduledoc """
  Returns full information about a user by their identifier

  Answer: `Sexy.TDL.Object.UserFullInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user_full_info.html).
  """

  defstruct "@type": "getUserFullInfo", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.DeleteFile do
  @moduledoc """
  Deletes a file from the TDLib file cache

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_file.html).
  """

  defstruct "@type": "deleteFile", "@extra": nil, file_id: nil
end

defmodule Sexy.TDL.Method.DeleteMessageReactionsFromSender do
  @moduledoc """
  Deletes all reactions added by the specified sender on a message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Identifier of the message containing the reactions. Use messageProperties.can_delete_reactions to check whether the method can be used for a message |
  | sender_id | MessageSender | Identifier of the sender of reactions to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_message_reactions_from_sender.html).
  """

  defstruct "@type": "deleteMessageReactionsFromSender",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            sender_id: nil
end

defmodule Sexy.TDL.Method.GetGroupCall do
  @moduledoc """
  Returns information about a group call

  Answer: `Sexy.TDL.Object.GroupCall`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_group_call.html).
  """

  defstruct "@type": "getGroupCall", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.SetSupergroupMainProfileTab do
  @moduledoc """
  Changes the main profile tab of the channel; requires can_change_info administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the channel |
  | main_profile_tab | ProfileTab | The new value of the main profile tab |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_supergroup_main_profile_tab.html).
  """

  defstruct "@type": "setSupergroupMainProfileTab",
            "@extra": nil,
            supergroup_id: nil,
            main_profile_tab: nil
end

defmodule Sexy.TDL.Method.RevokeGroupCallInviteLink do
  @moduledoc """
  Revokes an invite link for a group call. Requires groupCall.can_be_managed right for video chats or groupCall.is_owned otherwise

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1revoke_group_call_invite_link.html).
  """

  defstruct "@type": "revokeGroupCallInviteLink", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.CheckAuthenticationEmailCode do
  @moduledoc """
  Checks the authentication of an email address. Works only when the current authorization state is authorizationStateWaitEmailCode

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | code | EmailAddressAuthentication | Email address authentication to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_authentication_email_code.html).
  """

  defstruct "@type": "checkAuthenticationEmailCode", "@extra": nil, code: nil
end

defmodule Sexy.TDL.Method.CancelDownloadFile do
  @moduledoc """
  Stops the downloading of a file. If a file has already been downloaded, does nothing

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of a file to stop downloading |
  | only_if_pending | bool | Pass true to stop downloading only if it hasn't been started, i.e., the request hasn't been sent to the server |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1cancel_download_file.html).
  """

  defstruct "@type": "cancelDownloadFile", "@extra": nil, file_id: nil, only_if_pending: nil
end

defmodule Sexy.TDL.Method.DiscardCall do
  @moduledoc """
  Discards a call

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | call_id | number | Call identifier |
  | is_disconnected | bool | Pass true if the user was disconnected |
  | invite_link | string | If the call was upgraded to a group call, pass the invite link to the group call |
  | duration | number | The call duration, in seconds |
  | is_video | bool | Pass true if the call was a video call |
  | connection_id | string | Identifier of the connection used during the call |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1discard_call.html).
  """

  defstruct "@type": "discardCall",
            "@extra": nil,
            call_id: nil,
            is_disconnected: nil,
            invite_link: nil,
            duration: nil,
            is_video: nil,
            connection_id: nil
end

defmodule Sexy.TDL.Method.GetSavedOrderInfo do
  @moduledoc """
  Returns saved order information. Returns a 404 error if there is no saved order information

  Answer: `Sexy.TDL.Object.OrderInfo`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_saved_order_info.html).
  """

  defstruct "@type": "getSavedOrderInfo", "@extra": nil
end

defmodule Sexy.TDL.Method.GetBotInfoDescription do
  @moduledoc """
  Returns the text shown in the chat with a bot if the chat is empty in the given language. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | language_code | string | A two-letter ISO 639-1 language code or an empty string |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_info_description.html).
  """

  defstruct "@type": "getBotInfoDescription", "@extra": nil, bot_user_id: nil, language_code: nil
end

defmodule Sexy.TDL.Method.SendPaymentForm do
  @moduledoc """
  Sends a filled-out payment form to the bot for final verification

  Answer: `Sexy.TDL.Object.PaymentResult`

  | Name | Type | Description |
  |------|------| ------------|
  | input_invoice | InputInvoice | The invoice |
  | payment_form_id | string | Payment form identifier returned by getPaymentForm |
  | order_info_id | string | Identifier returned by validateOrderInfo, or an empty string |
  | shipping_option_id | string | Identifier of a chosen shipping option, if applicable |
  | credentials | InputCredentials | The credentials chosen by the user for payment; pass null for a payment in Telegram Stars |
  | tip_amount | number | Amount of the tip chosen by the user, in the smallest units of the currency |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_payment_form.html).
  """

  defstruct "@type": "sendPaymentForm",
            "@extra": nil,
            input_invoice: nil,
            payment_form_id: nil,
            order_info_id: nil,
            shipping_option_id: nil,
            credentials: nil,
            tip_amount: nil
end

defmodule Sexy.TDL.Method.FixRecognizedRichMessageWithAi do
  @moduledoc """
  Fixes a rich message with text received as a result of speech recognition using an AI model by correcting recognition errors and adding punctuation. May return an error with a message "AICOMPOSE_FLOOD_PREMIUM" if Telegram Premium is required to send further requests

  Answer: `Sexy.TDL.Object.RichMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | message | inputRichMessage | The message with the recognized text |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1fix_recognized_rich_message_with_ai.html).
  """

  defstruct "@type": "fixRecognizedRichMessageWithAi", "@extra": nil, message: nil
end

defmodule Sexy.TDL.Method.ReorderStoryAlbums do
  @moduledoc """
  Changes the order of story albums. If the albums are owned by a supergroup or a channel chat, then requires can_edit_stories administrator right in the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that owns the stories |
  | story_album_ids | number[] | New order of story albums |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_story_albums.html).
  """

  defstruct "@type": "reorderStoryAlbums", "@extra": nil, chat_id: nil, story_album_ids: nil
end

defmodule Sexy.TDL.Method.SearchPublicChats do
  @moduledoc """
  Searches for public chats by looking for the specified query in their username and title. Currently, only private chats, supergroups, and channels can be public. Returns a meaningful number of results. Excludes private chats with contacts and chats from the chat list from the results

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for |
  | type_filter | SearchChatTypeFilter | Additional filter for the type of the chats to be returned; pass null to search for chats of all types |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_public_chats.html).
  """

  defstruct "@type": "searchPublicChats", "@extra": nil, query: nil, type_filter: nil
end

defmodule Sexy.TDL.Method.GetGiftUpgradePreview do
  @moduledoc """
  Returns examples of possible upgraded gifts for a regular gift

  Answer: `Sexy.TDL.Object.GiftUpgradePreview`

  | Name | Type | Description |
  |------|------| ------------|
  | regular_gift_id | string | Identifier of the regular gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_upgrade_preview.html).
  """

  defstruct "@type": "getGiftUpgradePreview", "@extra": nil, regular_gift_id: nil
end

defmodule Sexy.TDL.Method.ToggleGeneralForumTopicIsHidden do
  @moduledoc """
  Toggles whether the General topic is hidden in a forum supergroup chat; requires can_manage_topics administrator right in the supergroup

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | is_hidden | bool | Pass true to hide and close the General topic; pass false to unhide it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_general_forum_topic_is_hidden.html).
  """

  defstruct "@type": "toggleGeneralForumTopicIsHidden",
            "@extra": nil,
            chat_id: nil,
            is_hidden: nil
end

defmodule Sexy.TDL.Method.SearchSavedMessages do
  @moduledoc """
  Searches for messages tagged by the given reaction and with the given words in the Saved Messages chat; for Telegram Premium users only. Returns the results in reverse chronological order, i.e., in order of decreasing message.id. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit

  Answer: `Sexy.TDL.Object.FoundChatMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | saved_messages_topic_id | number | If not 0, only messages in the specified Saved Messages topic will be considered; pass 0 to consider all messages |
  | tag | ReactionType | Tag to search for; pass null to return all suitable messages |
  | query | string | Query to search for |
  | from_message_id | number | Identifier of the message starting from which messages must be fetched; use 0 to get results from the last message |
  | offset | number | Specify 0 to get results from exactly the message from_message_id or a negative number to get the specified message and some newer messages |
  | limit | number | The maximum number of messages to be returned; must be positive and can't be greater than 100. If the offset is negative, then the limit must be greater than -offset. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_saved_messages.html).
  """

  defstruct "@type": "searchSavedMessages",
            "@extra": nil,
            saved_messages_topic_id: nil,
            tag: nil,
            query: nil,
            from_message_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ClickVideoMessageAdvertisement do
  @moduledoc """
  Informs TDLib that the user clicked a video message advertisement

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | advertisement_unique_id | number | Unique identifier of the advertisement |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1click_video_message_advertisement.html).
  """

  defstruct "@type": "clickVideoMessageAdvertisement", "@extra": nil, advertisement_unique_id: nil
end

defmodule Sexy.TDL.Method.GetCallbackQueryMessage do
  @moduledoc """
  Returns information about a message with the callback button that originated a callback query; for bots only

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat the message belongs to |
  | message_id | number | Message identifier |
  | callback_query_id | string | Identifier of the callback query |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_callback_query_message.html).
  """

  defstruct "@type": "getCallbackQueryMessage",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            callback_query_id: nil
end

defmodule Sexy.TDL.Method.SearchPublicPosts do
  @moduledoc """
  Searches for public channel posts using the given query. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit

  Answer: `Sexy.TDL.Object.FoundPublicPosts`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of messages to be returned; up to 100. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |
  | star_count | number | The Telegram Star amount the user agreed to pay for the search; pass 0 for free searches |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_public_posts.html).
  """

  defstruct "@type": "searchPublicPosts",
            "@extra": nil,
            query: nil,
            offset: nil,
            limit: nil,
            star_count: nil
end

defmodule Sexy.TDL.Method.GetBotMediaPreviews do
  @moduledoc """
  Returns the list of media previews of a bot

  Answer: `Sexy.TDL.Object.BotMediaPreviews`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot. The bot must have the main Web App |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_media_previews.html).
  """

  defstruct "@type": "getBotMediaPreviews", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.SendInlineQueryResultMessage do
  @moduledoc """
  Sends the result of an inline query as a message. Returns the sent message. Always clears a chat draft message

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Target chat |
  | topic_id | MessageTopic | Topic in which the message will be sent; pass null if none |
  | reply_to | InputMessageReplyTo | Information about the message or story to be replied to; pass null if none |
  | options | messageSendOptions | Options to be used to send the message; pass null to use default options |
  | query_id | string | Identifier of the inline query |
  | result_id | string | Identifier of the inline query result |
  | hide_via_bot | bool | Pass true to hide the bot via which the message is sent. Can be used only for bots getOption("animation_search_bot_username") and getOption("photo_search_bot_username") |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_inline_query_result_message.html).
  """

  defstruct "@type": "sendInlineQueryResultMessage",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            reply_to: nil,
            options: nil,
            query_id: nil,
            result_id: nil,
            hide_via_bot: nil
end

defmodule Sexy.TDL.Method.GetChatAvailableMessageSenders do
  @moduledoc """
  Returns the list of message sender identifiers that can be used to send messages in a chat

  Answer: `Sexy.TDL.Object.ChatMessageSenders`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_available_message_senders.html).
  """

  defstruct "@type": "getChatAvailableMessageSenders", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.TranslateMessageText do
  @moduledoc """
  Extracts the text or caption of the given message and translates it to the given language; must not be used in secret chats. If the current user is a Telegram Premium user, then text formatting is preserved

  Answer: `Sexy.TDL.Object.FormattedText`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | to_language_code | string | Language code of the language to which the message is translated. See translateText.to_language_code for the list of supported values |
  | tone | string | Tone of the translation; see translateText.tone for the list of supported values |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1translate_message_text.html).
  """

  defstruct "@type": "translateMessageText",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            to_language_code: nil,
            tone: nil
end

defmodule Sexy.TDL.Method.GetLiveStoryAvailableMessageSenders do
  @moduledoc """
  Returns the list of message sender identifiers on whose behalf messages can be sent to a live story

  Answer: `Sexy.TDL.Object.ChatMessageSenders`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_live_story_available_message_senders.html).
  """

  defstruct "@type": "getLiveStoryAvailableMessageSenders", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.Close do
  @moduledoc """
  Closes the TDLib instance. All databases will be flushed to disk and properly closed. After the close completes, updateAuthorizationState with authorizationStateClosed will be sent. Can be called before initialization

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1close.html).
  """

  defstruct "@type": "close", "@extra": nil
end

defmodule Sexy.TDL.Method.CreateOnRampPaymentSession do
  @moduledoc """
  Creates a session for an on-ramp payment

  Answer: `Sexy.TDL.Object.OnRampPaymentSession`

  | Name | Type | Description |
  |------|------| ------------|
  | provider_id | string | Unique identifier of the on-ramp provider |
  | cryptocurrency | string | The cryptocurrency that will be bought |
  | address | string | Address to which the cryptocurrency will be sent |
  | payment_method_name | string | Name of the chosen payment method; pass an empty string if none |
  | base_currency | string | ISO 4217 currency code of the currency that will be used for the purchase; pass an empty string if unknown |
  | cryptocurrency_amount | string | The amount of the cryptocurrency to buy; pass an empty string if the user selected base_currency_amount |
  | base_currency_amount | string | The amount of the base currency to spend; pass an empty string if the user selected cryptocurrency_amount |
  | memo | string | Memo for the query; pass an empty string if none |
  | theme | string | Preferred theme for the WebView; pass "light" for a light theme, "dark" for a dark theme, or leave empty for a default theme |
  | success_return_url | string | The URL opened on successful payment; pass an empty string if none |
  | fail_return_url | string | The URL opened on failed payment; pass an empty string if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_on_ramp_payment_session.html).
  """

  defstruct "@type": "createOnRampPaymentSession",
            "@extra": nil,
            provider_id: nil,
            cryptocurrency: nil,
            address: nil,
            payment_method_name: nil,
            base_currency: nil,
            cryptocurrency_amount: nil,
            base_currency_amount: nil,
            memo: nil,
            theme: nil,
            success_return_url: nil,
            fail_return_url: nil
end

defmodule Sexy.TDL.Method.CreateGroupCall do
  @moduledoc """
  Creates a new group call that isn't bound to a chat

  Answer: `Sexy.TDL.Object.GroupCallInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | join_parameters | groupCallJoinParameters | Parameters to join the call; pass null to only create a call link without joining the call |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_group_call.html).
  """

  defstruct "@type": "createGroupCall", "@extra": nil, join_parameters: nil
end

defmodule Sexy.TDL.Method.EditBusinessMessageMedia do
  @moduledoc """
  Edits the media content of a message with a text, an animation, an audio, a document, a photo, or a video in a message sent on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.BusinessMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which the message was sent |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none; for bots only |
  | input_message_content | InputMessageContent | New content of the message. Must be one of the following types: inputMessageAnimation, inputMessageAudio, inputMessageDocument, inputMessagePhoto, or inputMessageVideo |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_business_message_media.html).
  """

  defstruct "@type": "editBusinessMessageMedia",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetForumTopicHistory do
  @moduledoc """
  Returns messages in a topic in a forum supergroup chat or a chat with a bot with topics. The messages are returned in reverse chronological order (i.e., in order of decreasing message.id). For optimal performance, the number of returned messages is chosen by TDLib

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_id | number | Forum topic identifier |
  | from_message_id | number | Identifier of the message starting from which history must be fetched; use 0 to get results from the last message |
  | offset | number | Specify 0 to get results from exactly the message from_message_id or a negative number from -99 to -1 to get additionally -offset newer messages |
  | limit | number | The maximum number of messages to be returned; must be positive and can't be greater than 100. If the offset is negative, then the limit must be greater than or equal to -offset. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_forum_topic_history.html).
  """

  defstruct "@type": "getForumTopicHistory",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil,
            from_message_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetCountries do
  @moduledoc """
  Returns information about existing countries. Can be called before authorization

  Answer: `Sexy.TDL.Object.Countries`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_countries.html).
  """

  defstruct "@type": "getCountries", "@extra": nil
end

defmodule Sexy.TDL.Method.GetOption do
  @moduledoc """
  Returns the value of an option by its name. (Check the list of available options on https://core.telegram.org/tdlib/options.) Can be called before authorization. Can be called synchronously for options "version" and "commit_hash"

  Answer: one of the group `Sexy.TDL.Object.OptionValue`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | The name of the option |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_option.html).
  """

  defstruct "@type": "getOption", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.SetStickerMaskPosition do
  @moduledoc """
  Changes the mask position of a mask sticker. The sticker must belong to a mask sticker set that is owned by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker | InputFile | Sticker |
  | mask_position | maskPosition | Position where the mask is placed; pass null to remove the mask position |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_sticker_mask_position.html).
  """

  defstruct "@type": "setStickerMaskPosition", "@extra": nil, sticker: nil, mask_position: nil
end

defmodule Sexy.TDL.Method.GetPassportElement do
  @moduledoc """
  Returns one of the available Telegram Passport elements

  Answer: one of the group `Sexy.TDL.Object.PassportElement`

  | Name | Type | Description |
  |------|------| ------------|
  | type | PassportElementType | Telegram Passport element type |
  | password | string | The 2-step verification password of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_passport_element.html).
  """

  defstruct "@type": "getPassportElement", "@extra": nil, type: nil, password: nil
end

defmodule Sexy.TDL.Method.GetUserPrivacySettingRules do
  @moduledoc """
  Returns the current privacy settings

  Answer: `Sexy.TDL.Object.UserPrivacySettingRules`

  | Name | Type | Description |
  |------|------| ------------|
  | setting | UserPrivacySetting | The privacy setting |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user_privacy_setting_rules.html).
  """

  defstruct "@type": "getUserPrivacySettingRules", "@extra": nil, setting: nil
end

defmodule Sexy.TDL.Method.CheckAuthenticationWebToken do
  @moduledoc """
  Checks a web token to log in to the corresponding account; for official Telegram apps only. Works only when the current authorization state is authorizationStateWaitPhoneNumber or authorizationStateWaitOtherDeviceConfirmation

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | token | string | The token to check |
  | dc_id | number | Identifier of the datacenter of the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_authentication_web_token.html).
  """

  defstruct "@type": "checkAuthenticationWebToken", "@extra": nil, token: nil, dc_id: nil
end

defmodule Sexy.TDL.Method.GetAnimatedEmoji do
  @moduledoc """
  Returns an animated emoji corresponding to a given emoji. Returns a 404 error if the emoji has no animated emoji

  Answer: `Sexy.TDL.Object.AnimatedEmoji`

  | Name | Type | Description |
  |------|------| ------------|
  | emoji | string | The emoji |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_animated_emoji.html).
  """

  defstruct "@type": "getAnimatedEmoji", "@extra": nil, emoji: nil
end

defmodule Sexy.TDL.Method.ClearRecentReactions do
  @moduledoc """
  Clears the list of recently used reactions

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clear_recent_reactions.html).
  """

  defstruct "@type": "clearRecentReactions", "@extra": nil
end

defmodule Sexy.TDL.Method.GetReadDatePrivacySettings do
  @moduledoc """
  Returns privacy settings for message read date

  Answer: `Sexy.TDL.Object.ReadDatePrivacySettings`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_read_date_privacy_settings.html).
  """

  defstruct "@type": "getReadDatePrivacySettings", "@extra": nil
end

defmodule Sexy.TDL.Method.AnswerCustomQuery do
  @moduledoc """
  Answers a custom query; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | custom_query_id | string | Identifier of a custom query |
  | data | string | JSON-serialized answer to the query |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_custom_query.html).
  """

  defstruct "@type": "answerCustomQuery", "@extra": nil, custom_query_id: nil, data: nil
end

defmodule Sexy.TDL.Method.StopPoll do
  @moduledoc """
  Stops a poll

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the poll belongs |
  | message_id | number | Identifier of the message containing the poll. Use messageProperties.can_be_edited to check whether the poll can be stopped |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none; for bots only |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1stop_poll.html).
  """

  defstruct "@type": "stopPoll", "@extra": nil, chat_id: nil, message_id: nil, reply_markup: nil
end

defmodule Sexy.TDL.Method.ActivateStoryStealthMode do
  @moduledoc """
  Activates stealth mode for stories, which hides all views of stories from the current user in the last "story_stealth_mode_past_period" seconds and for the next "story_stealth_mode_future_period" seconds; for Telegram Premium users only

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1activate_story_stealth_mode.html).
  """

  defstruct "@type": "activateStoryStealthMode", "@extra": nil
end

defmodule Sexy.TDL.Method.SaveApplicationLogEvent do
  @moduledoc """
  Saves an application log event on the server. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | type | string | Event type |
  | chat_id | number | Optional chat identifier associated with the event |
  | data | JsonValue | The log event data |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1save_application_log_event.html).
  """

  defstruct "@type": "saveApplicationLogEvent", "@extra": nil, type: nil, chat_id: nil, data: nil
end

defmodule Sexy.TDL.Method.GetPollOptionProperties do
  @moduledoc """
  Returns properties of a poll option. This is an offline method

  Answer: `Sexy.TDL.Object.PollOptionProperties`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Identifier of the message |
  | poll_option_id | string | Unique identifier of the answer option whose properties will be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_poll_option_properties.html).
  """

  defstruct "@type": "getPollOptionProperties",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            poll_option_id: nil
end

defmodule Sexy.TDL.Method.DeleteForumTopic do
  @moduledoc """
  Deletes all messages from a topic in a forum supergroup chat or a chat with a bot with topics; requires can_delete_messages administrator right in the supergroup unless the user is the creator of the topic, the topic has no messages from other users and has at most 11 messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | forum_topic_id | number | Forum topic identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_forum_topic.html).
  """

  defstruct "@type": "deleteForumTopic", "@extra": nil, chat_id: nil, forum_topic_id: nil
end

defmodule Sexy.TDL.Method.RemoveInstalledBackground do
  @moduledoc """
  Removes a background from the list of installed backgrounds

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | background_id | string | The background identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_installed_background.html).
  """

  defstruct "@type": "removeInstalledBackground", "@extra": nil, background_id: nil
end

defmodule Sexy.TDL.Method.TestReturnError do
  @moduledoc """
  Returns the specified error and ensures that the Error object is used; for testing only. Can be called synchronously

  Answer: `Sexy.TDL.Object.Error`

  | Name | Type | Description |
  |------|------| ------------|
  | error | error | The error to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_return_error.html).
  """

  defstruct "@type": "testReturnError", "@extra": nil, error: nil
end

defmodule Sexy.TDL.Method.GetAutoDownloadSettingsPresets do
  @moduledoc """
  Returns auto-download settings presets for the current user

  Answer: `Sexy.TDL.Object.AutoDownloadSettingsPresets`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_auto_download_settings_presets.html).
  """

  defstruct "@type": "getAutoDownloadSettingsPresets", "@extra": nil
end

defmodule Sexy.TDL.Method.GetMessageEmbeddingCode do
  @moduledoc """
  Returns HTML code for embedding the message. Available only if messageProperties.can_get_embedding_code

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | for_album | bool | Pass true to return HTML code for embedding the whole media album |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_embedding_code.html).
  """

  defstruct "@type": "getMessageEmbeddingCode",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            for_album: nil
end

defmodule Sexy.TDL.Method.DeleteSavedMessagesTopicHistory do
  @moduledoc """
  Deletes all messages in a Saved Messages topic

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | saved_messages_topic_id | number | Identifier of the Saved Messages topic whose messages will be deleted |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_saved_messages_topic_history.html).
  """

  defstruct "@type": "deleteSavedMessagesTopicHistory",
            "@extra": nil,
            saved_messages_topic_id: nil
end

defmodule Sexy.TDL.Method.GetUpgradedGiftEmojiStatuses do
  @moduledoc """
  Returns available upgraded gift emoji statuses for self status

  Answer: `Sexy.TDL.Object.EmojiStatuses`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_upgraded_gift_emoji_statuses.html).
  """

  defstruct "@type": "getUpgradedGiftEmojiStatuses", "@extra": nil
end

defmodule Sexy.TDL.Method.SearchRecentlyFoundChats do
  @moduledoc """
  Searches for the specified query in the title and username of up to 50 recently found chats. This is an offline method

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for |
  | type_filter | SearchChatTypeFilter | Additional filter for the type of the chats to be returned; pass null to search for chats of all types |
  | limit | number | The maximum number of chats to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_recently_found_chats.html).
  """

  defstruct "@type": "searchRecentlyFoundChats",
            "@extra": nil,
            query: nil,
            type_filter: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ToggleGroupCallParticipantIsMuted do
  @moduledoc """
  Toggles whether a participant of an active group call is muted, unmuted, or allowed to unmute themselves; not supported for live stories

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | participant_id | MessageSender | Participant identifier |
  | is_muted | bool | Pass true to mute the user; pass false to unmute them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_group_call_participant_is_muted.html).
  """

  defstruct "@type": "toggleGroupCallParticipantIsMuted",
            "@extra": nil,
            group_call_id: nil,
            participant_id: nil,
            is_muted: nil
end

defmodule Sexy.TDL.Method.GetStoryAlbumStories do
  @moduledoc """
  Returns the list of stories added to the given story album. For optimal performance, the number of returned stories is chosen by TDLib

  Answer: `Sexy.TDL.Object.Stories`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | story_album_id | number | Story album identifier |
  | offset | number | Offset of the first entry to return; use 0 to get results from the first album story |
  | limit | number | The maximum number of stories to be returned. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_story_album_stories.html).
  """

  defstruct "@type": "getStoryAlbumStories",
            "@extra": nil,
            chat_id: nil,
            story_album_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetTonWalletTransactionByMsgHash do
  @moduledoc """
  Returns a TON wallet transaction by its msg_hash; returns an error if the transaction isn't finalized yet

  Answer: `Sexy.TDL.Object.TonWalletTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | msg_hash | string | Value of msg_hash of the transaction |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_transaction_by_msg_hash.html).
  """

  defstruct "@type": "getTonWalletTransactionByMsgHash", "@extra": nil, msg_hash: nil
end

defmodule Sexy.TDL.Method.SetBotInfoDescription do
  @moduledoc """
  Sets the text shown in the chat with a bot if the chat is empty. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | language_code | string | A two-letter ISO 639-1 language code. If empty, the description will be shown to all users for whose languages there is no dedicated description@param_description New bot's description in the specified language |
  | description | string | Sets the text shown in the chat with a bot if the chat is empty. Can be called only if userTypeBot.can_be_edited == true |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_bot_info_description.html).
  """

  defstruct "@type": "setBotInfoDescription",
            "@extra": nil,
            bot_user_id: nil,
            language_code: nil,
            description: nil
end

defmodule Sexy.TDL.Method.SetBusinessLocation do
  @moduledoc """
  Changes the business location of the current user. Requires a Telegram Business subscription

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | location | businessLocation | The new location of the business; pass null to remove the location |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_location.html).
  """

  defstruct "@type": "setBusinessLocation", "@extra": nil, location: nil
end

defmodule Sexy.TDL.Method.GetChatAvailablePaidMessageReactionSenders do
  @moduledoc """
  Returns the list of message sender identifiers that can be used to send a paid reaction in a chat

  Answer: `Sexy.TDL.Object.MessageSenders`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_available_paid_message_reaction_senders.html).
  """

  defstruct "@type": "getChatAvailablePaidMessageReactionSenders", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetBotProfileWidgetQueryAnswer do
  @moduledoc """
  Sends a profile widget query to a bot and returns an answer. Returns an error with code 502 if the bot fails to answer the query before the query timeout expires

  Answer: `Sexy.TDL.Object.WidgetQueryAnswer`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the bot |
  | query_type | WidgetQueryType | Type of the query |
  | data | bytes | Data of the query |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_profile_widget_query_answer.html).
  """

  defstruct "@type": "getBotProfileWidgetQueryAnswer",
            "@extra": nil,
            bot_user_id: nil,
            query_type: nil,
            data: nil
end

defmodule Sexy.TDL.Method.SetNetworkType do
  @moduledoc """
  Sets the current network type. Can be called before authorization. Calling this method forces all network connections to reopen, mitigating the delay in switching between different networks, so it must be called whenever the network is changed, even if the network type remains the same. The network type is used to check whether the library can use the network at all and also for collecting detailed network data usage statistics

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | type | NetworkType | The new network type; pass null to set the network type to networkTypeOther |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_network_type.html).
  """

  defstruct "@type": "setNetworkType", "@extra": nil, type: nil
end

defmodule Sexy.TDL.Method.DisableProxy do
  @moduledoc """
  Disables the currently enabled proxy. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1disable_proxy.html).
  """

  defstruct "@type": "disableProxy", "@extra": nil
end

defmodule Sexy.TDL.Method.ToggleChatFolderTags do
  @moduledoc """
  Toggles whether chat folder tags are enabled

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | are_tags_enabled | bool | Pass true to enable folder tags; pass false to disable them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_folder_tags.html).
  """

  defstruct "@type": "toggleChatFolderTags", "@extra": nil, are_tags_enabled: nil
end

defmodule Sexy.TDL.Method.EditEphemeralMessage do
  @moduledoc """
  Edits the text, media, or reply markup of an ephemeral message sent by the bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | receiver_user_id | number | Identifier of the user who received the message |
  | ephemeral_message_id | number | Identifier of the ephemeral message |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | input_message_content | InputMessageContent | New content of the message; pass null to edit only reply markup. Must be one of the following types: inputMessageText, inputMessageAnimation, inputMessageAudio, inputMessageDocument, inputMessagePhoto, inputMessageRichMessage, inputMessageSticker, inputMessageVideo, inputMessageVideoNote, or inputMessageVoiceNote |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_ephemeral_message.html).
  """

  defstruct "@type": "editEphemeralMessage",
            "@extra": nil,
            chat_id: nil,
            receiver_user_id: nil,
            ephemeral_message_id: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetOwnedBots do
  @moduledoc """
  Returns the list of bots owned by the current user

  Answer: `Sexy.TDL.Object.Users`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_owned_bots.html).
  """

  defstruct "@type": "getOwnedBots", "@extra": nil
end

defmodule Sexy.TDL.Method.GetDirectMessagesChatTopicHistory do
  @moduledoc """
  Returns messages in the topic in a channel direct messages chat administered by the current user. The messages are returned in reverse chronological order (i.e., in order of decreasing message.id)

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | topic_id | number | Identifier of the topic whose messages will be fetched |
  | from_message_id | number | Identifier of the message starting from which messages must be fetched; use 0 to get results from the last message |
  | offset | number | Specify 0 to get results from exactly the message from_message_id or a negative number from -99 to -1 to get additionally -offset newer messages |
  | limit | number | The maximum number of messages to be returned; must be positive and can't be greater than 100. If the offset is negative, then the limit must be greater than or equal to -offset. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_direct_messages_chat_topic_history.html).
  """

  defstruct "@type": "getDirectMessagesChatTopicHistory",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            from_message_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ProcessChatHasProtectedContentDisableRequest do
  @moduledoc """
  Processes a request to disable has_protected_content in a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | request_message_id | number | Identifier of the message with the request. The message must be incoming and have content of the type messageChatHasProtectedContentDisableRequested |
  | approve | bool | Pass true to approve the request; pass false to reject the request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_chat_has_protected_content_disable_request.html).
  """

  defstruct "@type": "processChatHasProtectedContentDisableRequest",
            "@extra": nil,
            chat_id: nil,
            request_message_id: nil,
            approve: nil
end

defmodule Sexy.TDL.Method.SetGiftResalePrice do
  @moduledoc """
  Changes the resale price of a unique gift owned by the current user; can be used only for gifts for which upgradedGift.uses_on_chain_resale is false

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | received_gift_id | string | Identifier of the unique gift |
  | price | GiftResalePrice | The new price for the unique gift; pass null to disallow gift resale. The current user will receive getOption("gift_resale_star_earnings_per_mille") Telegram Stars for each 1000 Telegram Stars paid for the gift if the gift price is in Telegram Stars or getOption("gift_resale_gram_earnings_per_mille") TON Grams for each 1000 Grams paid for the gift if the gift price is in Grams |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_gift_resale_price.html).
  """

  defstruct "@type": "setGiftResalePrice", "@extra": nil, received_gift_id: nil, price: nil
end

defmodule Sexy.TDL.Method.GetCountryCode do
  @moduledoc """
  Uses the current IP address to find the current country. Returns a two-letter ISO 3166-1 alpha-2 country code. Can be called before authorization

  Answer: `Sexy.TDL.Object.Text`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_country_code.html).
  """

  defstruct "@type": "getCountryCode", "@extra": nil
end

defmodule Sexy.TDL.Method.RemoveNotificationGroup do
  @moduledoc """
  Removes a group of active notifications. Needs to be called only if the notification group is removed by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | notification_group_id | number | Notification group identifier |
  | max_notification_id | number | The maximum identifier of removed notifications |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_notification_group.html).
  """

  defstruct "@type": "removeNotificationGroup",
            "@extra": nil,
            notification_group_id: nil,
            max_notification_id: nil
end

defmodule Sexy.TDL.Method.GetLogTagVerbosityLevel do
  @moduledoc """
  Returns the current verbosity level for a specified TDLib internal log tag. Can be called synchronously

  Answer: `Sexy.TDL.Object.LogVerbosityLevel`

  | Name | Type | Description |
  |------|------| ------------|
  | tag | string | Logging tag for which to change the verbosity level |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_log_tag_verbosity_level.html).
  """

  defstruct "@type": "getLogTagVerbosityLevel", "@extra": nil, tag: nil
end

defmodule Sexy.TDL.Method.AddCustomServerLanguagePack do
  @moduledoc """
  Adds a custom server language pack to the list of installed language packs in the current localization target. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | language_pack_id | string | Identifier of a language pack to be added |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_custom_server_language_pack.html).
  """

  defstruct "@type": "addCustomServerLanguagePack", "@extra": nil, language_pack_id: nil
end

defmodule Sexy.TDL.Method.GetGiftChatThemes do
  @moduledoc """
  Returns gift chat themes available to the current user

  Answer: `Sexy.TDL.Object.GiftChatThemes`

  | Name | Type | Description |
  |------|------| ------------|
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of chat themes to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_chat_themes.html).
  """

  defstruct "@type": "getGiftChatThemes", "@extra": nil, offset: nil, limit: nil
end

defmodule Sexy.TDL.Method.SetPassword do
  @moduledoc """
  Changes the 2-step verification password for the current user. If a new recovery email address is specified, then the change will not be applied until the new recovery email address is confirmed

  Answer: `Sexy.TDL.Object.PasswordState`

  | Name | Type | Description |
  |------|------| ------------|
  | old_password | string | Previous 2-step verification password of the user |
  | new_password | string | New 2-step verification password of the user; may be empty to remove the password |
  | new_hint | string | New password hint; may be empty |
  | set_recovery_email_address | bool | Pass true to also change the recovery email address |
  | new_recovery_email_address | string | New recovery email address; may be empty |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_password.html).
  """

  defstruct "@type": "setPassword",
            "@extra": nil,
            old_password: nil,
            new_password: nil,
            new_hint: nil,
            set_recovery_email_address: nil,
            new_recovery_email_address: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupUsernameIsActive do
  @moduledoc """
  Changes the active state for a username of a supergroup or channel; requires owner privileges in the supergroup or channel. The editable username can't be disabled. May return an error with a message "USERNAMES_ACTIVE_TOO_MUCH" if the maximum number of active usernames has been reached

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup or channel |
  | username | string | The username to change |
  | is_active | bool | Pass true to activate the username; pass false to disable it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_username_is_active.html).
  """

  defstruct "@type": "toggleSupergroupUsernameIsActive",
            "@extra": nil,
            supergroup_id: nil,
            username: nil,
            is_active: nil
end

defmodule Sexy.TDL.Method.GetAuthorizationState do
  @moduledoc """
  Returns the current authorization state. This is an offline method. For informational purposes only. Use updateAuthorizationState instead to maintain the current authorization state. Can be called before initialization

  Answer: one of the group `Sexy.TDL.Object.AuthorizationState`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_authorization_state.html).
  """

  defstruct "@type": "getAuthorizationState", "@extra": nil
end

defmodule Sexy.TDL.Method.RequestQrCodeAuthentication do
  @moduledoc """
  Requests QR code authentication by scanning a QR code on another logged-in device. Works only when the current authorization state is authorizationStateWaitPhoneNumber, or if there is no pending authentication query and the current authorization state is authorizationStateWaitPremiumPurchase, authorizationStateWaitEmailAddress, authorizationStateWaitEmailCode, authorizationStateWaitCode, authorizationStateWaitRegistration, or authorizationStateWaitPassword

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | other_user_ids | number[] | List of user identifiers of other users currently using the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1request_qr_code_authentication.html).
  """

  defstruct "@type": "requestQrCodeAuthentication", "@extra": nil, other_user_ids: nil
end

defmodule Sexy.TDL.Method.SetReadDatePrivacySettings do
  @moduledoc """
  Changes privacy settings for message read date

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | settings | readDatePrivacySettings | New settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_read_date_privacy_settings.html).
  """

  defstruct "@type": "setReadDatePrivacySettings", "@extra": nil, settings: nil
end

defmodule Sexy.TDL.Method.EditInlineMessageLiveLocation do
  @moduledoc """
  Edits the content of a live location in an inline message sent via a bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_message_id | string | Inline message identifier |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | location | liveLocation | New live location of the message; pass null to stop sharing the live location. If the new live_period isn't set to 0x7FFFFFFF, then it must not exceed the current live_period by more than a day, and the live location expiration date must remain in the next 90 days |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_inline_message_live_location.html).
  """

  defstruct "@type": "editInlineMessageLiveLocation",
            "@extra": nil,
            inline_message_id: nil,
            reply_markup: nil,
            location: nil
end

defmodule Sexy.TDL.Method.EditBotProfileWidgetData do
  @moduledoc """
  Edits public data of the profile widget of the bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | public_data | string | New public data of the widget |
  | cache_time | number | Time during which the public data can be cached, in seconds; 5-3600. Pass 0 to keep the current value, which is 30 by default |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_bot_profile_widget_data.html).
  """

  defstruct "@type": "editBotProfileWidgetData", "@extra": nil, public_data: nil, cache_time: nil
end

defmodule Sexy.TDL.Method.GetUpgradedGiftDepositInfo do
  @moduledoc """
  Returns information needed to deposit an upgraded gift from the TON wallet of the current user to a Telegram account. Use sendTonWalletTransaction to complete the transfer of the gift. The gift will be received by the new owner with a message about the gift after the transfer is confirmed on the blockchain

  Answer: `Sexy.TDL.Object.UpgradedGiftDepositInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that will receive the gift |
  | name | string | Unique name of the upgraded gift |
  | hide_sender | bool | Pass true to hide the sender of the gift in the message received by the new owner |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_upgraded_gift_deposit_info.html).
  """

  defstruct "@type": "getUpgradedGiftDepositInfo",
            "@extra": nil,
            owner_id: nil,
            name: nil,
            hide_sender: nil
end

defmodule Sexy.TDL.Method.CreateSupergroupChat do
  @moduledoc """
  Returns an existing chat corresponding to a known supergroup or channel

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Supergroup or channel identifier |
  | force | bool | Pass true to create the chat without a network request. In this case, all information about the chat except its type, title, and photo can be incorrect |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_supergroup_chat.html).
  """

  defstruct "@type": "createSupergroupChat", "@extra": nil, supergroup_id: nil, force: nil
end

defmodule Sexy.TDL.Method.ReadAllDirectMessagesChatTopicReactions do
  @moduledoc """
  Removes all unread reactions in the topic in a channel direct messages chat administered by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | topic_id | number | Topic identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_all_direct_messages_chat_topic_reactions.html).
  """

  defstruct "@type": "readAllDirectMessagesChatTopicReactions",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil
end

defmodule Sexy.TDL.Method.GetGiftOnChainDelistingTransaction do
  @moduledoc """
  Returns a transaction that must be sent from the TON wallet of the current user to cancel the on-chain sale of an upgraded gift for which giftResaleParameters.can_be_managed is true; can be used only if getOption("can_use_ton_wallet"). The sale is canceled only after the transaction is executed on the TON blockchain. Then, the gift will be in the TON wallet of the current user

  Answer: one of the group `Sexy.TDL.Object.GiftOnChainSaleTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_name | string | Name of the upgraded gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_on_chain_delisting_transaction.html).
  """

  defstruct "@type": "getGiftOnChainDelistingTransaction", "@extra": nil, gift_name: nil
end

defmodule Sexy.TDL.Method.GetChatSimilarChatCount do
  @moduledoc """
  Returns the approximate number of chats similar to the given chat

  Answer: `Sexy.TDL.Object.Count`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the target chat; must be an identifier of a channel chat |
  | return_local | bool | Pass true to get the number of chats without sending network requests, or -1 if the number of chats is unknown locally |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_similar_chat_count.html).
  """

  defstruct "@type": "getChatSimilarChatCount", "@extra": nil, chat_id: nil, return_local: nil
end

defmodule Sexy.TDL.Method.ClearRecentStickers do
  @moduledoc """
  Clears the list of recently used stickers

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | is_attached | bool | Pass true to clear the list of stickers recently attached to photo or video files; pass false to clear the list of recently sent stickers |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clear_recent_stickers.html).
  """

  defstruct "@type": "clearRecentStickers", "@extra": nil, is_attached: nil
end

defmodule Sexy.TDL.Method.AddChatMembers do
  @moduledoc """
  Adds multiple new members to a chat; requires can_invite_users member right. Currently, this method is available only in supergroups and channels. This method can't be used to join a chat. Members can't be added to a channel if it has more than 200 members. Returns information about members who weren't added

  Answer: `Sexy.TDL.Object.FailedToAddMembers`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | user_ids | number[] | Identifiers of the users to be added to the chat. The maximum number of added users is 20 for supergroups and 100 for channels |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_chat_members.html).
  """

  defstruct "@type": "addChatMembers", "@extra": nil, chat_id: nil, user_ids: nil
end

defmodule Sexy.TDL.Method.SetBusinessAccountUsername do
  @moduledoc """
  Changes the editable username of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection |
  | username | string | The new value of the username |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_account_username.html).
  """

  defstruct "@type": "setBusinessAccountUsername",
            "@extra": nil,
            business_connection_id: nil,
            username: nil
end

defmodule Sexy.TDL.Method.GetGuardBotWebAppUrl do
  @moduledoc """
  Returns an HTTPS URL of a Web App of a guard bot to open after receiving chatJoinResultGuardBotApprovalRequired

  Answer: `Sexy.TDL.Object.WebAppUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | query_id | string | Unique identifier of the join request as received in chatJoinResultGuardBotApprovalRequired |
  | parameters | webAppOpenParameters | Parameters to use to open the Web App |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_guard_bot_web_app_url.html).
  """

  defstruct "@type": "getGuardBotWebAppUrl", "@extra": nil, query_id: nil, parameters: nil
end

defmodule Sexy.TDL.Method.RemoveStickerFromSet do
  @moduledoc """
  Removes a sticker from the set to which it belongs. The sticker set must be owned by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker | InputFile | Sticker to remove from the set |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_sticker_from_set.html).
  """

  defstruct "@type": "removeStickerFromSet", "@extra": nil, sticker: nil
end

defmodule Sexy.TDL.Method.GetCloseFriends do
  @moduledoc """
  Returns all close friends of the current user

  Answer: `Sexy.TDL.Object.Users`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_close_friends.html).
  """

  defstruct "@type": "getCloseFriends", "@extra": nil
end

defmodule Sexy.TDL.Method.SendWebAppData do
  @moduledoc """
  Sends data received from a keyboardButtonTypeWebApp Web App to a bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | button_text | string | Text of the keyboardButtonTypeWebApp button that opened the Web App |
  | data | string | The data |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_web_app_data.html).
  """

  defstruct "@type": "sendWebAppData",
            "@extra": nil,
            bot_user_id: nil,
            button_text: nil,
            data: nil
end

defmodule Sexy.TDL.Method.SetStickerPositionInSet do
  @moduledoc """
  Changes the position of a sticker in the set to which it belongs. The sticker set must be owned by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker | InputFile | Sticker |
  | position | number | New position of the sticker in the set; 0-based |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_sticker_position_in_set.html).
  """

  defstruct "@type": "setStickerPositionInSet", "@extra": nil, sticker: nil, position: nil
end

defmodule Sexy.TDL.Method.GetImportedContactCount do
  @moduledoc """
  Returns the total number of imported contacts

  Answer: `Sexy.TDL.Object.Count`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_imported_contact_count.html).
  """

  defstruct "@type": "getImportedContactCount", "@extra": nil
end

defmodule Sexy.TDL.Method.CreateTonConnectSession do
  @moduledoc """
  Creates a TON Connect session; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.TonConnectSession`

  | Name | Type | Description |
  |------|------| ------------|
  | dapp_client_id | string | Hex-encoded public X25519 key of the dApp |
  | manifest_url | string | URL of the manifest of the dApp |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_ton_connect_session.html).
  """

  defstruct "@type": "createTonConnectSession",
            "@extra": nil,
            dapp_client_id: nil,
            manifest_url: nil
end

defmodule Sexy.TDL.Method.ValidateOrderInfo do
  @moduledoc """
  Validates the order information provided by a user and returns the available shipping options for a flexible invoice

  Answer: `Sexy.TDL.Object.ValidatedOrderInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | input_invoice | InputInvoice | The invoice |
  | order_info | orderInfo | The order information provided by the user; pass null if empty |
  | allow_save | bool | Pass true to save the order information |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1validate_order_info.html).
  """

  defstruct "@type": "validateOrderInfo",
            "@extra": nil,
            input_invoice: nil,
            order_info: nil,
            allow_save: nil
end

defmodule Sexy.TDL.Method.ChangeImportedContacts do
  @moduledoc """
  Changes imported contacts using the list of contacts saved on the device. Imports newly added contacts and, if at least the file database is enabled, deletes recently deleted contacts. The query result depends on the result of the previous query, so only one query is possible at the same time

  Answer: `Sexy.TDL.Object.ImportedContacts`

  | Name | Type | Description |
  |------|------| ------------|
  | contacts | importedContact[] | The new list of contacts to import |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1change_imported_contacts.html).
  """

  defstruct "@type": "changeImportedContacts", "@extra": nil, contacts: nil
end

defmodule Sexy.TDL.Method.EditBotProfileWidgetChatData do
  @moduledoc """
  Edits data of the profile widget of the bot that is specific to a user; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |
  | chat_data | string | New data of the widget that is specific to the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_bot_profile_widget_chat_data.html).
  """

  defstruct "@type": "editBotProfileWidgetChatData", "@extra": nil, user_id: nil, chat_data: nil
end

defmodule Sexy.TDL.Method.TestCallBytes do
  @moduledoc """
  Returns the received bytes; for testing only. This is an offline method. Can be called before authorization

  Answer: `Sexy.TDL.Object.TestBytes`

  | Name | Type | Description |
  |------|------| ------------|
  | x | bytes | Bytes to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_call_bytes.html).
  """

  defstruct "@type": "testCallBytes", "@extra": nil, x: nil
end

defmodule Sexy.TDL.Method.GetTonConnectSessionNextEventId do
  @moduledoc """
  Returns the next event identifier for the given TON Connect session

  Answer: `Sexy.TDL.Object.TonConnectSessionEventId`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Unique identifier of the TON Connect session |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_connect_session_next_event_id.html).
  """

  defstruct "@type": "getTonConnectSessionNextEventId", "@extra": nil, session_id: nil
end

defmodule Sexy.TDL.Method.ToggleBotIsAddedToAttachmentMenu do
  @moduledoc """
  Adds a bot to or removes it from the attachment and side menus. The bot can be added to the menus only if userTypeBot.can_be_added_to_attachment_menu == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Bot's user identifier |
  | is_added | bool | Pass true to add the bot to the attachment menu; pass false to remove the bot from the attachment menu |
  | allow_write_access | bool | Pass true if the current user allowed the bot to send them messages. Ignored if is_added is false |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_bot_is_added_to_attachment_menu.html).
  """

  defstruct "@type": "toggleBotIsAddedToAttachmentMenu",
            "@extra": nil,
            bot_user_id: nil,
            is_added: nil,
            allow_write_access: nil
end

defmodule Sexy.TDL.Method.ToggleSessionCanAcceptSecretChats do
  @moduledoc """
  Toggles whether a session can accept incoming secret chats

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Session identifier |
  | can_accept_secret_chats | bool | Pass true to allow accepting secret chats by the session; pass false otherwise |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_session_can_accept_secret_chats.html).
  """

  defstruct "@type": "toggleSessionCanAcceptSecretChats",
            "@extra": nil,
            session_id: nil,
            can_accept_secret_chats: nil
end

defmodule Sexy.TDL.Method.SearchStickerSet do
  @moduledoc """
  Searches for a sticker set by its name

  Answer: `Sexy.TDL.Object.StickerSet`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name of the sticker set |
  | ignore_cache | bool | Pass true to ignore the local cache of sticker sets and always send a network request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_sticker_set.html).
  """

  defstruct "@type": "searchStickerSet", "@extra": nil, name: nil, ignore_cache: nil
end

defmodule Sexy.TDL.Method.ViewPremiumFeature do
  @moduledoc """
  Informs TDLib that the user viewed detailed information about a Premium feature on the Premium features screen

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | feature | PremiumFeature | The viewed premium feature |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1view_premium_feature.html).
  """

  defstruct "@type": "viewPremiumFeature", "@extra": nil, feature: nil
end

defmodule Sexy.TDL.Method.GetBotSimilarBots do
  @moduledoc """
  Returns a list of bots similar to the given bot

  Answer: `Sexy.TDL.Object.Users`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | User identifier of the target bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_similar_bots.html).
  """

  defstruct "@type": "getBotSimilarBots", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.MarkChatAsNotSpam do
  @moduledoc """
  Removes the spam mark from a chat that was automatically marked as spam. The chat is moved to the main chat list and its notification settings are reset to the default

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1mark_chat_as_not_spam.html).
  """

  defstruct "@type": "markChatAsNotSpam", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.EditChatInviteLink do
  @moduledoc """
  Edits a non-primary invite link for a chat. Available in basic groups, supergroups, and channels. If the link creates a subscription, then expiration_date, member_limit, and creates_join_request must not be used. Requires administrator privileges and can_invite_users right in the chat for own links and owner privileges for other links

  Answer: `Sexy.TDL.Object.ChatInviteLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | invite_link | string | Invite link to be edited |
  | name | string | Invite link name; 0-32 characters |
  | expiration_date | number | Point in time (Unix timestamp) when the link will expire; pass 0 if never |
  | member_limit | number | The maximum number of chat members who can join the chat via the link simultaneously; 0-99999; pass 0 if not limited |
  | creates_join_request | bool | Pass true if users joining the chat via the link need to be approved by chat administrators. In this case, member_limit must be 0 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_chat_invite_link.html).
  """

  defstruct "@type": "editChatInviteLink",
            "@extra": nil,
            chat_id: nil,
            invite_link: nil,
            name: nil,
            expiration_date: nil,
            member_limit: nil,
            creates_join_request: nil
end

defmodule Sexy.TDL.Method.EditInlineMessageWidgetData do
  @moduledoc """
  Edits data of a widget in an inline message sent via the bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_message_id | string | Inline message identifier |
  | edit_public_data | bool | Pass true to edit public data of the widget |
  | public_data | string | New public data of the widget; ignored if edit_public_data is false |
  | edit_chat_data | bool | Pass true to edit data of the widget that is specific to the chat |
  | chat_data | string | New data of the widget that is specific to the chat; ignored if edit_chat_data is false |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_inline_message_widget_data.html).
  """

  defstruct "@type": "editInlineMessageWidgetData",
            "@extra": nil,
            inline_message_id: nil,
            edit_public_data: nil,
            public_data: nil,
            edit_chat_data: nil,
            chat_data: nil
end

defmodule Sexy.TDL.Method.CheckAuthenticationPasskey do
  @moduledoc """
  Checks a passkey to log in to the corresponding account. Call getAuthenticationPasskeyParameters to get parameters for the passkey. Works only when the current authorization state is authorizationStateWaitPhoneNumber or authorizationStateWaitOtherDeviceConfirmation, or if there is no pending authentication query and the current authorization state is authorizationStateWaitPremiumPurchase, authorizationStateWaitEmailAddress, authorizationStateWaitEmailCode, authorizationStateWaitCode, authorizationStateWaitRegistration, or authorizationStateWaitPassword

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | credential_id | string | Base64url-encoded identifier of the credential |
  | client_data | string | JSON-encoded client data |
  | authenticator_data | bytes | Authenticator data of the application that created the credential |
  | signature | bytes | Cryptographic signature of the credential |
  | user_handle | bytes | User handle of the passkey |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_authentication_passkey.html).
  """

  defstruct "@type": "checkAuthenticationPasskey",
            "@extra": nil,
            credential_id: nil,
            client_data: nil,
            authenticator_data: nil,
            signature: nil,
            user_handle: nil
end

defmodule Sexy.TDL.Method.RemovePendingPaidMessageReactions do
  @moduledoc """
  Removes all pending paid reactions on a message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_pending_paid_message_reactions.html).
  """

  defstruct "@type": "removePendingPaidMessageReactions",
            "@extra": nil,
            chat_id: nil,
            message_id: nil
end

defmodule Sexy.TDL.Method.CreateTextCompositionStyle do
  @moduledoc """
  Creates a custom text composition style. May return an error with a message "TONES_SAVED_TOO_MANY" if the maximum number of added custom styles has been reached

  Answer: `Sexy.TDL.Object.TextCompositionStyle`

  | Name | Type | Description |
  |------|------| ------------|
  | title | string | Title of the style; 1-getOption("text_composition_style_title_length_max") characters |
  | custom_emoji_id | string | Identifier of the custom emoji corresponding to the style |
  | prompt | string | Prompt that will be used for text composition; 1-getOption("text_composition_style_prompt_length_max") characters |
  | show_creator | bool | Pass true if the current user must be shown as the creator of the style |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_text_composition_style.html).
  """

  defstruct "@type": "createTextCompositionStyle",
            "@extra": nil,
            title: nil,
            custom_emoji_id: nil,
            prompt: nil,
            show_creator: nil
end

defmodule Sexy.TDL.Method.UploadStickerFile do
  @moduledoc """
  Uploads a file with a sticker; returns the uploaded file

  Answer: `Sexy.TDL.Object.File`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Sticker file owner; ignored for regular users |
  | sticker_format | StickerFormat | Sticker format |
  | sticker | InputFile | File to upload; must fit in a 512x512 square. For WEBP stickers, the file must be in WEBP or PNG format, which will be converted to WEBP server-side. See https://core.telegram.org/animated_stickers#technical-requirements for technical requirements |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1upload_sticker_file.html).
  """

  defstruct "@type": "uploadStickerFile",
            "@extra": nil,
            user_id: nil,
            sticker_format: nil,
            sticker: nil
end

defmodule Sexy.TDL.Method.GetUserProfilePhotos do
  @moduledoc """
  Returns the profile photos of a user. Personal and public photos aren't returned

  Answer: `Sexy.TDL.Object.ChatPhotos`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | offset | number | The number of photos to skip; must be non-negative |
  | limit | number | The maximum number of photos to be returned; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user_profile_photos.html).
  """

  defstruct "@type": "getUserProfilePhotos", "@extra": nil, user_id: nil, offset: nil, limit: nil
end

defmodule Sexy.TDL.Method.DeleteBusinessStory do
  @moduledoc """
  Deletes a story posted by the bot on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection |
  | story_id | number | Identifier of the story to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_business_story.html).
  """

  defstruct "@type": "deleteBusinessStory",
            "@extra": nil,
            business_connection_id: nil,
            story_id: nil
end

defmodule Sexy.TDL.Method.GetTonWalletUnstakeTransaction do
  @moduledoc """
  Returns a transaction for withdrawal of staked TON Grams to the TON wallet of the current user; can be used only if getOption("can_use_ton_wallet_staking"). The withdrawn TON Grams are either received immediately or added to tonWalletStakingInfo.pending_amount and received automatically after the end of the current staking round

  Answer: `Sexy.TDL.Object.TonWalletStakingTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | amount | string | The amount to withdraw, in the smallest units of TON Grams. Ignored if withdraw_all is true |
  | withdraw_all | bool | Pass true to withdraw all staked TON Grams |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_unstake_transaction.html).
  """

  defstruct "@type": "getTonWalletUnstakeTransaction",
            "@extra": nil,
            amount: nil,
            withdraw_all: nil
end

defmodule Sexy.TDL.Method.GetOauthLinkInfo do
  @moduledoc """
  Returns information about an OAuth deep link. Use checkOauthRequestMatchCode, acceptOauthRequest, or declineOauthRequest to process the link

  Answer: `Sexy.TDL.Object.OauthLinkInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | url | string | URL of the link |
  | in_app_origin | string | Origin of the OAuth request if the request was received from the in-app browser; pass an empty string otherwise |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_oauth_link_info.html).
  """

  defstruct "@type": "getOauthLinkInfo", "@extra": nil, url: nil, in_app_origin: nil
end

defmodule Sexy.TDL.Method.EditBotMediaPreview do
  @moduledoc """
  Replaces a media preview in the list of media previews of a bot. Returns the new preview after the edit is completed server-side

  Answer: `Sexy.TDL.Object.BotMediaPreview`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot. The bot must be owned and must have the main Web App |
  | language_code | string | Language code of the media preview to edit |
  | file_id | number | File identifier of the media to replace |
  | content | InputStoryContent | Content of the new preview |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_bot_media_preview.html).
  """

  defstruct "@type": "editBotMediaPreview",
            "@extra": nil,
            bot_user_id: nil,
            language_code: nil,
            file_id: nil,
            content: nil
end

defmodule Sexy.TDL.Method.DeleteAllRecentMessageReactionsFromSender do
  @moduledoc """
  Deletes all recent reactions added by the specified sender in a chat. Supported only for basic groups and supergroups; requires can_delete_messages administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | sender_id | MessageSender | Identifier of the sender of reactions to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_all_recent_message_reactions_from_sender.html).
  """

  defstruct "@type": "deleteAllRecentMessageReactionsFromSender",
            "@extra": nil,
            chat_id: nil,
            sender_id: nil
end

defmodule Sexy.TDL.Method.GetInactiveSupergroupChats do
  @moduledoc """
  Returns a list of recently inactive supergroups and channels. Can be used when the user reaches the limit on the number of joined supergroups and channels and receives the error "CHANNELS_TOO_MUCH". Also, the limit can be increased with Telegram Premium

  Answer: `Sexy.TDL.Object.Chats`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_inactive_supergroup_chats.html).
  """

  defstruct "@type": "getInactiveSupergroupChats", "@extra": nil
end

defmodule Sexy.TDL.Method.TerminateAllOtherSessions do
  @moduledoc """
  Terminates all other sessions of the current user. Additionally, the application must suggest deleting the connected business bot using deleteBusinessConnectedBot if there is any

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1terminate_all_other_sessions.html).
  """

  defstruct "@type": "terminateAllOtherSessions", "@extra": nil
end

defmodule Sexy.TDL.Method.AnswerChatJoinRequestQuery do
  @moduledoc """
  Sets the result of a chat join query; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | query_id | string | Identifier of the query |
  | result | ChatJoinRequestResult | The result; must be null if a URL is passed |
  | url | string | URL of the Web App to open; must be empty if a result is passed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_chat_join_request_query.html).
  """

  defstruct "@type": "answerChatJoinRequestQuery",
            "@extra": nil,
            query_id: nil,
            result: nil,
            url: nil
end

defmodule Sexy.TDL.Method.ClearAutosaveSettingsExceptions do
  @moduledoc """
  Clears the list of all autosave settings exceptions. The method is guaranteed to work only after at least one call to getAutosaveSettings

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clear_autosave_settings_exceptions.html).
  """

  defstruct "@type": "clearAutosaveSettingsExceptions", "@extra": nil
end

defmodule Sexy.TDL.Method.GetChatsToPostStories do
  @moduledoc """
  Returns supergroup and channel chats in which the current user has the right to post stories. The chats must be rechecked with canPostStory before actually trying to post a story there

  Answer: `Sexy.TDL.Object.Chats`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chats_to_post_stories.html).
  """

  defstruct "@type": "getChatsToPostStories", "@extra": nil
end

defmodule Sexy.TDL.Method.GetStorageStatisticsFast do
  @moduledoc """
  Quickly returns approximate storage usage statistics. Can be called before authorization

  Answer: `Sexy.TDL.Object.StorageStatisticsFast`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_storage_statistics_fast.html).
  """

  defstruct "@type": "getStorageStatisticsFast", "@extra": nil
end

defmodule Sexy.TDL.Method.IsLoginEmailAddressRequired do
  @moduledoc """
  Checks whether the current user is required to set a login email address

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1is_login_email_address_required.html).
  """

  defstruct "@type": "isLoginEmailAddressRequired", "@extra": nil
end

defmodule Sexy.TDL.Method.SetChatClientData do
  @moduledoc """
  Changes application-specific data associated with a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | client_data | string | New value of client_data |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_client_data.html).
  """

  defstruct "@type": "setChatClientData", "@extra": nil, chat_id: nil, client_data: nil
end

defmodule Sexy.TDL.Method.CreateVideoChat do
  @moduledoc """
  Creates a video chat (a group call bound to a chat); for basic groups, supergroups, and channels only; requires can_manage_video_chats administrator right

  Answer: `Sexy.TDL.Object.GroupCallId`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of a chat in which the video chat will be created |
  | title | string | Group call title; if empty, the chat title will be used |
  | start_date | number | Point in time (Unix timestamp) when the group call is expected to be started by an administrator; 0 to start the video chat immediately. The date must be at least 10 seconds and at most 8 days in the future |
  | is_rtmp_stream | bool | Pass true to create an RTMP stream instead of an ordinary video chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_video_chat.html).
  """

  defstruct "@type": "createVideoChat",
            "@extra": nil,
            chat_id: nil,
            title: nil,
            start_date: nil,
            is_rtmp_stream: nil
end

defmodule Sexy.TDL.Method.SendPassportAuthorizationForm do
  @moduledoc """
  Sends a Telegram Passport authorization form, effectively sharing data with the service. This method must be called after getPassportAuthorizationFormAvailableElements if some previously available elements are going to be reused

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | authorization_form_id | number | Authorization form identifier |
  | types | PassportElementType[] | Types of Telegram Passport elements chosen by the user to complete the authorization form |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_passport_authorization_form.html).
  """

  defstruct "@type": "sendPassportAuthorizationForm",
            "@extra": nil,
            authorization_form_id: nil,
            types: nil
end

defmodule Sexy.TDL.Method.GetCurrencyExchangeRates do
  @moduledoc """
  Returns exchange rates of currencies to USD

  Answer: `Sexy.TDL.Object.CurrencyExchangeRates`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_currency_exchange_rates.html).
  """

  defstruct "@type": "getCurrencyExchangeRates", "@extra": nil
end

defmodule Sexy.TDL.Method.GetProxies do
  @moduledoc """
  Returns the list of proxies that are currently set up. Can be called before authorization

  Answer: `Sexy.TDL.Object.AddedProxies`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_proxies.html).
  """

  defstruct "@type": "getProxies", "@extra": nil
end

defmodule Sexy.TDL.Method.SavePreparedKeyboardButton do
  @moduledoc """
  Saves a keyboard button to be shown to the given user; for bots only

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |
  | button | keyboardButton | The button; must be of the type keyboardButtonTypeRequestUsers, keyboardButtonTypeRequestChat, or keyboardButtonTypeRequestManagedBot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1save_prepared_keyboard_button.html).
  """

  defstruct "@type": "savePreparedKeyboardButton", "@extra": nil, user_id: nil, button: nil
end

defmodule Sexy.TDL.Method.OpenWebApp do
  @moduledoc """
  Informs TDLib that a Web App is being opened from the attachment menu, a botMenuButton button, an internalLinkTypeAttachmentMenuBot link, or an inlineKeyboardButtonTypeWebApp button. For each bot, a confirmation alert about data sent to the bot must be shown once

  Answer: `Sexy.TDL.Object.WebAppInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which the Web App is opened. The Web App can't be opened in secret chats |
  | bot_user_id | number | Identifier of the bot providing the Web App. If the bot is restricted for the current user, then show an error instead of calling the method |
  | url | string | The URL from an inlineKeyboardButtonTypeWebApp button, a botMenuButton button, an internalLinkTypeAttachmentMenuBot link, or an empty string otherwise |
  | topic_id | MessageTopic | Topic in which the message will be sent; pass null if none |
  | reply_to | InputMessageReplyTo | Information about the message or story to be replied to in the message sent by the Web App; pass null if none |
  | parameters | webAppOpenParameters | Parameters to use to open the Web App |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1open_web_app.html).
  """

  defstruct "@type": "openWebApp",
            "@extra": nil,
            chat_id: nil,
            bot_user_id: nil,
            url: nil,
            topic_id: nil,
            reply_to: nil,
            parameters: nil
end

defmodule Sexy.TDL.Method.SendTonConnectSessionConnectResult do
  @moduledoc """
  Accepts or rejects a TON Connect session

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Unique identifier of the session |
  | challenge_answer | bytes | Answer to the challenge received from setTonConnectSessionWalletClientId |
  | is_error | bool | Pass true to reject the request; pass false to accept it |
  | body | bytes | Body of the result |
  | trace_id | string | Identifier to trace the connection request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_ton_connect_session_connect_result.html).
  """

  defstruct "@type": "sendTonConnectSessionConnectResult",
            "@extra": nil,
            session_id: nil,
            challenge_answer: nil,
            is_error: nil,
            body: nil,
            trace_id: nil
end

defmodule Sexy.TDL.Method.GetWebAppLinkUrl do
  @moduledoc """
  Returns an HTTPS URL of a Web App to open after a link of the type internalLinkTypeWebApp is clicked

  Answer: `Sexy.TDL.Object.WebAppUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which the link was clicked; pass 0 if none |
  | bot_user_id | number | Identifier of the target bot |
  | web_app_short_name | string | Short name of the Web App |
  | start_parameter | string | Start parameter from internalLinkTypeWebApp |
  | allow_write_access | bool | Pass true if the current user allowed the bot to send them messages |
  | parameters | webAppOpenParameters | Parameters to use to open the Web App |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_web_app_link_url.html).
  """

  defstruct "@type": "getWebAppLinkUrl",
            "@extra": nil,
            chat_id: nil,
            bot_user_id: nil,
            web_app_short_name: nil,
            start_parameter: nil,
            allow_write_access: nil,
            parameters: nil
end

defmodule Sexy.TDL.Method.GetBasicGroupFullInfo do
  @moduledoc """
  Returns full information about a basic group by its identifier

  Answer: `Sexy.TDL.Object.BasicGroupFullInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | basic_group_id | number | Basic group identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_basic_group_full_info.html).
  """

  defstruct "@type": "getBasicGroupFullInfo", "@extra": nil, basic_group_id: nil
end

defmodule Sexy.TDL.Method.DeleteChatHistory do
  @moduledoc """
  Deletes all messages in the chat. Use the chat.can_be_deleted_only_for_self and chat.can_be_deleted_for_all_users fields to find whether and how the method can be applied to the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | remove_from_chat_list | bool | Pass true to remove the chat from all chat lists |
  | revoke | bool | Pass true to delete chat history for all users |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat_history.html).
  """

  defstruct "@type": "deleteChatHistory",
            "@extra": nil,
            chat_id: nil,
            remove_from_chat_list: nil,
            revoke: nil
end

defmodule Sexy.TDL.Method.DeleteProfilePhoto do
  @moduledoc """
  Deletes a profile photo

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | profile_photo_id | string | Identifier of the profile photo to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_profile_photo.html).
  """

  defstruct "@type": "deleteProfilePhoto", "@extra": nil, profile_photo_id: nil
end

defmodule Sexy.TDL.Method.GetPhoneNumberInfo do
  @moduledoc """
  Returns information about a phone number by its prefix. Can be called before authorization

  Answer: `Sexy.TDL.Object.PhoneNumberInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | phone_number_prefix | string | The phone number prefix |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_phone_number_info.html).
  """

  defstruct "@type": "getPhoneNumberInfo", "@extra": nil, phone_number_prefix: nil
end

defmodule Sexy.TDL.Method.SetSupergroupUsername do
  @moduledoc """
  Changes the editable username of a supergroup or channel; requires owner privileges in the supergroup or channel

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup or channel |
  | username | string | New value of the username. Use an empty string to remove the username. The username can't be completely removed if there is another active or disabled username |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_supergroup_username.html).
  """

  defstruct "@type": "setSupergroupUsername", "@extra": nil, supergroup_id: nil, username: nil
end

defmodule Sexy.TDL.Method.GetAvailableChatBoostSlots do
  @moduledoc """
  Returns the list of available chat boost slots for the current user

  Answer: `Sexy.TDL.Object.ChatBoostSlots`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_available_chat_boost_slots.html).
  """

  defstruct "@type": "getAvailableChatBoostSlots", "@extra": nil
end

defmodule Sexy.TDL.Method.DeleteTextCompositionStyle do
  @moduledoc """
  Deletes a custom text composition style that was created by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name of the style |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_text_composition_style.html).
  """

  defstruct "@type": "deleteTextCompositionStyle", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.OpenStory do
  @moduledoc """
  Informs TDLib that a story is opened and is being viewed by the user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | The identifier of the chat that posted the opened story |
  | story_id | number | The identifier of the story |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1open_story.html).
  """

  defstruct "@type": "openStory", "@extra": nil, story_poster_chat_id: nil, story_id: nil
end

defmodule Sexy.TDL.Method.SetChatAffiliateProgram do
  @moduledoc """
  Changes the affiliate program for a bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with an owned bot for which the affiliate program is changed |
  | parameters | affiliateProgramParameters | Parameters of the affiliate program; pass null to close the currently active program. If there is an active program, then commission and program duration can only be increased. If the active program is scheduled to be closed, then it can't be changed anymore |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_affiliate_program.html).
  """

  defstruct "@type": "setChatAffiliateProgram", "@extra": nil, chat_id: nil, parameters: nil
end

defmodule Sexy.TDL.Method.AddGiftCollectionGifts do
  @moduledoc """
  Adds gifts to the beginning of a previously created collection. If the collection is owned by a channel chat, then requires can_post_messages administrator right in the channel chat. Returns the changed collection

  Answer: `Sexy.TDL.Object.GiftCollection`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that owns the collection |
  | collection_id | number | Identifier of the gift collection |
  | received_gift_ids | string[] | Identifiers of the gifts to add to the collection; 1-getOption("gift_collection_size_max") identifiers. If after addition the collection has more than getOption("gift_collection_size_max") gifts, then the last ones are removed from the collection |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_gift_collection_gifts.html).
  """

  defstruct "@type": "addGiftCollectionGifts",
            "@extra": nil,
            owner_id: nil,
            collection_id: nil,
            received_gift_ids: nil
end

defmodule Sexy.TDL.Method.SetPersonalChat do
  @moduledoc """
  Changes the personal chat of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the new personal chat; pass 0 to remove the chat. Use getSuitablePersonalChats to get suitable chats |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_personal_chat.html).
  """

  defstruct "@type": "setPersonalChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.AddNetworkStatistics do
  @moduledoc """
  Adds the specified data to data usage statistics. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | entry | NetworkStatisticsEntry | The network statistics entry with the data to be added to statistics |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_network_statistics.html).
  """

  defstruct "@type": "addNetworkStatistics", "@extra": nil, entry: nil
end

defmodule Sexy.TDL.Method.DeleteAccount do
  @moduledoc """
  Deletes the account of the current user, deleting all information associated with the user from the server. The phone number of the account can be used to create a new account. Can be called before authorization when the current authorization state is authorizationStateWaitPassword

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | reason | string | The reason why the account was deleted; optional |
  | password | string | The 2-step verification password of the current user. If the current user isn't authorized, then an empty string can be passed and account deletion can be canceled within one week |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_account.html).
  """

  defstruct "@type": "deleteAccount", "@extra": nil, reason: nil, password: nil
end

defmodule Sexy.TDL.Method.CanPurchaseFromStore do
  @moduledoc """
  Checks whether an in-store purchase is possible. Must be called before any in-store purchase. For official applications only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | purpose | StorePaymentPurpose | Transaction purpose |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1can_purchase_from_store.html).
  """

  defstruct "@type": "canPurchaseFromStore", "@extra": nil, purpose: nil
end

defmodule Sexy.TDL.Method.GetActiveSessions do
  @moduledoc """
  Returns all active sessions of the current user. Additionally, getBusinessConnectedBot must be used to show the bot on top of active sessions

  Answer: `Sexy.TDL.Object.Sessions`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_active_sessions.html).
  """

  defstruct "@type": "getActiveSessions", "@extra": nil
end

defmodule Sexy.TDL.Method.GetTrendingStickerSets do
  @moduledoc """
  Returns a list of trending sticker sets. For optimal performance, the number of returned sticker sets is chosen by TDLib

  Answer: `Sexy.TDL.Object.TrendingStickerSets`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the sticker sets to return |
  | offset | number | The offset from which to return the sticker sets; must be non-negative |
  | limit | number | The maximum number of sticker sets to be returned; up to 100. For optimal performance, the number of returned sticker sets is chosen by TDLib and can be smaller than the specified limit, even if the end of the list has not been reached |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_trending_sticker_sets.html).
  """

  defstruct "@type": "getTrendingStickerSets",
            "@extra": nil,
            sticker_type: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetMessageLink do
  @moduledoc """
  Returns an HTTPS link to a message in a chat. Available only if messageProperties.can_get_link, or if messageProperties.can_get_media_timestamp_links and a media timestamp link is generated. This is an offline method

  Answer: `Sexy.TDL.Object.MessageLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | media_timestamp | number | If not 0, timestamp from which the video/audio/video note/voice note/story playing must start, in seconds. The media can be in the message content or in its link preview |
  | checklist_task_id | number | If not 0, identifier of the checklist task in the message to be linked |
  | poll_option_id | string | If not empty, identifier of the poll option in the message to be linked |
  | for_album | bool | Pass true to create a link for the whole media album |
  | in_message_thread | bool | Pass true to create a link to the message as a channel post comment, in a message thread, or a forum topic |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_link.html).
  """

  defstruct "@type": "getMessageLink",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            media_timestamp: nil,
            checklist_task_id: nil,
            poll_option_id: nil,
            for_album: nil,
            in_message_thread: nil
end

defmodule Sexy.TDL.Method.AddChatFolderByInviteLink do
  @moduledoc """
  Adds a chat folder by an invite link

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | invite_link | string | Invite link for the chat folder |
  | chat_ids | number[] | Identifiers of the chats added to the chat folder. The chats are automatically joined if they aren't joined yet |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_chat_folder_by_invite_link.html).
  """

  defstruct "@type": "addChatFolderByInviteLink", "@extra": nil, invite_link: nil, chat_ids: nil
end

defmodule Sexy.TDL.Method.RemovePendingLiveStoryReactions do
  @moduledoc """
  Removes all pending paid reactions in a live story group call

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_pending_live_story_reactions.html).
  """

  defstruct "@type": "removePendingLiveStoryReactions", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.GetBlockedMessageSenders do
  @moduledoc """
  Returns users and chats that were blocked by the current user

  Answer: `Sexy.TDL.Object.MessageSenders`

  | Name | Type | Description |
  |------|------| ------------|
  | block_list | BlockList | Block list from which to return users |
  | offset | number | Number of users and chats to skip in the result; must be non-negative |
  | limit | number | The maximum number of users and chats to return; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_blocked_message_senders.html).
  """

  defstruct "@type": "getBlockedMessageSenders",
            "@extra": nil,
            block_list: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.SetAccountTtl do
  @moduledoc """
  Changes the period of inactivity after which the account of the current user will automatically be deleted

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | ttl | accountTtl | New account TTL |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_account_ttl.html).
  """

  defstruct "@type": "setAccountTtl", "@extra": nil, ttl: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupCanHaveSponsoredMessages do
  @moduledoc """
  Toggles whether sponsored messages are shown in the channel chat; requires owner privileges in the channel. The chat must have at least chatBoostFeatures.min_sponsored_message_disable_boost_level boost level to disable sponsored messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | The identifier of the channel |
  | can_have_sponsored_messages | bool | The new value of can_have_sponsored_messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_can_have_sponsored_messages.html).
  """

  defstruct "@type": "toggleSupergroupCanHaveSponsoredMessages",
            "@extra": nil,
            supergroup_id: nil,
            can_have_sponsored_messages: nil
end

defmodule Sexy.TDL.Method.TestGetDifference do
  @moduledoc """
  Forces an updates.getDifference call to the Telegram servers; for testing only

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_get_difference.html).
  """

  defstruct "@type": "testGetDifference", "@extra": nil
end

defmodule Sexy.TDL.Method.SetPassportElementErrors do
  @moduledoc """
  Informs the user that some of the elements in their Telegram Passport contain errors; for bots only. The user will not be able to resend the elements until the errors are fixed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | errors | inputPassportElementError[] | The errors |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_passport_element_errors.html).
  """

  defstruct "@type": "setPassportElementErrors", "@extra": nil, user_id: nil, errors: nil
end

defmodule Sexy.TDL.Method.GetMessageEffect do
  @moduledoc """
  Returns information about a message effect. Returns a 404 error if the effect is not found

  Answer: `Sexy.TDL.Object.MessageEffect`

  | Name | Type | Description |
  |------|------| ------------|
  | effect_id | string | Unique identifier of the effect |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_effect.html).
  """

  defstruct "@type": "getMessageEffect", "@extra": nil, effect_id: nil
end

defmodule Sexy.TDL.Method.GetTonWalletCardBackgroundGiftCollectionNames do
  @moduledoc """
  Returns names of upgraded gift collections whose NFTs can be used as background_nft_address in setTonWalletCardStickers; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.UpgradedGiftCollectionNames`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_card_background_gift_collection_names.html).
  """

  defstruct "@type": "getTonWalletCardBackgroundGiftCollectionNames", "@extra": nil
end

defmodule Sexy.TDL.Method.SetDatabaseEncryptionKey do
  @moduledoc """
  Changes the database encryption key. Usually, the encryption key is never changed and is stored in some OS keychain

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | new_encryption_key | bytes | New encryption key |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_database_encryption_key.html).
  """

  defstruct "@type": "setDatabaseEncryptionKey", "@extra": nil, new_encryption_key: nil
end

defmodule Sexy.TDL.Method.GetCountryFlagEmoji do
  @moduledoc """
  Returns an emoji for the flag of the given country. Returns an empty string on failure. Can be called synchronously

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | country_code | string | A two-letter ISO 3166-1 alpha-2 country code as received from getCountries |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_country_flag_emoji.html).
  """

  defstruct "@type": "getCountryFlagEmoji", "@extra": nil, country_code: nil
end

defmodule Sexy.TDL.Method.AcceptGiftOnChainPurchaseOffer do
  @moduledoc """
  Accepts an on-chain gift purchase offer received by the current user; can be used only if getOption("can_use_ton_wallet"). The gift must not be listed for sale. Other offers for the gift will be canceled after the gift is sold. Returns the transaction that must be sent from the TON wallet of the current user to accept the offer. The offer is accepted only after the transaction is executed on the TON blockchain and the gift is transferred to the buyer

  Answer: `Sexy.TDL.Object.GiftOnChainPurchaseOfferTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | message_id | number | Identifier of the message messageUpgradedGiftOnChainPurchaseOffer with the offer in the chat 777000 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1accept_gift_on_chain_purchase_offer.html).
  """

  defstruct "@type": "acceptGiftOnChainPurchaseOffer", "@extra": nil, message_id: nil
end

defmodule Sexy.TDL.Method.SetVideoChatTitle do
  @moduledoc """
  Sets the title of a video chat; requires groupCall.can_be_managed right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | title | string | New group call title; 1-64 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_video_chat_title.html).
  """

  defstruct "@type": "setVideoChatTitle", "@extra": nil, group_call_id: nil, title: nil
end

defmodule Sexy.TDL.Method.CheckLoginEmailAddressCode do
  @moduledoc """
  Checks the login email address authentication

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | code | EmailAddressAuthentication | Email address authentication to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_login_email_address_code.html).
  """

  defstruct "@type": "checkLoginEmailAddressCode", "@extra": nil, code: nil
end

defmodule Sexy.TDL.Method.FinishFileGeneration do
  @moduledoc """
  Finishes the file generation

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | generation_id | string | The identifier of the generation process |
  | error | error | If passed, the file generation has failed and must be terminated; pass null if the file generation succeeded |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1finish_file_generation.html).
  """

  defstruct "@type": "finishFileGeneration", "@extra": nil, generation_id: nil, error: nil
end

defmodule Sexy.TDL.Method.SetChatPermissions do
  @moduledoc """
  Changes the chat members' permissions. Supported only for basic groups and supergroups. Requires can_restrict_members administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | permissions | chatPermissions | New non-administrator members' permissions in the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_permissions.html).
  """

  defstruct "@type": "setChatPermissions", "@extra": nil, chat_id: nil, permissions: nil
end

defmodule Sexy.TDL.Method.AddFileToDownloads do
  @moduledoc """
  Adds a file from a message to the list of file downloads. Download progress and completion of the download will be notified through updateFile updates. If the message database is used, the list of file downloads is persistent across application restarts. The downloading is independent of download using downloadFile, i.e., it continues if downloadFile is canceled or is used to download a part of the file

  Answer: `Sexy.TDL.Object.File`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file to download |
  | chat_id | number | Chat identifier of the message with the file |
  | message_id | number | Message identifier |
  | priority | number | Priority of the download (1-32). The higher the priority, the earlier the file will be downloaded. If the priorities of two files are equal, then the last one for which downloadFile/addFileToDownloads was called will be downloaded first |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_file_to_downloads.html).
  """

  defstruct "@type": "addFileToDownloads",
            "@extra": nil,
            file_id: nil,
            chat_id: nil,
            message_id: nil,
            priority: nil
end

defmodule Sexy.TDL.Method.ClearAllDraftMessages do
  @moduledoc """
  Clears message drafts in all chats

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | exclude_secret_chats | bool | Pass true to keep local message drafts in secret chats |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clear_all_draft_messages.html).
  """

  defstruct "@type": "clearAllDraftMessages", "@extra": nil, exclude_secret_chats: nil
end

defmodule Sexy.TDL.Method.SendCallSignalingData do
  @moduledoc """
  Sends call signaling data

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | call_id | number | Call identifier |
  | data | bytes | The data |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_call_signaling_data.html).
  """

  defstruct "@type": "sendCallSignalingData", "@extra": nil, call_id: nil, data: nil
end

defmodule Sexy.TDL.Method.ApproveSuggestedPost do
  @moduledoc """
  Approves a suggested post in a channel direct messages chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | message_id | number | Identifier of the message with the suggested post. Use messageProperties.can_be_approved to check whether the suggested post can be approved |
  | send_date | number | Point in time (Unix timestamp) when the post is expected to be published; pass 0 if the date has already been chosen. If specified, then the date must be in the future, but at most getOption("suggested_post_send_delay_max") seconds in the future |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1approve_suggested_post.html).
  """

  defstruct "@type": "approveSuggestedPost",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            send_date: nil
end

defmodule Sexy.TDL.Method.ToggleForumTopicIsClosed do
  @moduledoc """
  Toggles whether a topic is closed in a forum supergroup chat; requires can_manage_topics administrator right in the supergroup unless the user is the creator of the topic

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | forum_topic_id | number | Forum topic identifier |
  | is_closed | bool | Pass true to close the topic; pass false to reopen it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_forum_topic_is_closed.html).
  """

  defstruct "@type": "toggleForumTopicIsClosed",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil,
            is_closed: nil
end

defmodule Sexy.TDL.Method.DeclineSuggestedPost do
  @moduledoc """
  Declines a suggested post in a channel direct messages chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | message_id | number | Identifier of the message with the suggested post. Use messageProperties.can_be_declined to check whether the suggested post can be declined |
  | comment | string | Comment for the creator of the suggested post; 0-128 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1decline_suggested_post.html).
  """

  defstruct "@type": "declineSuggestedPost",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            comment: nil
end

defmodule Sexy.TDL.Method.ToggleChatViewAsTopics do
  @moduledoc """
  Changes the view_as_topics setting of a forum chat or Saved Messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | view_as_topics | bool | New value of view_as_topics |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_view_as_topics.html).
  """

  defstruct "@type": "toggleChatViewAsTopics", "@extra": nil, chat_id: nil, view_as_topics: nil
end

defmodule Sexy.TDL.Method.GetCommunityAdministrators do
  @moduledoc """
  Returns the list of administrators of a community; requires administrator privileges in the community

  Answer: `Sexy.TDL.Object.CommunityAdministrators`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_community_administrators.html).
  """

  defstruct "@type": "getCommunityAdministrators", "@extra": nil, community_id: nil
end

defmodule Sexy.TDL.Method.RegisterDevice do
  @moduledoc """
  Registers the currently used device for receiving push notifications. Returns a globally unique identifier of the push notification subscription

  Answer: `Sexy.TDL.Object.PushReceiverId`

  | Name | Type | Description |
  |------|------| ------------|
  | device_token | DeviceToken | Device token |
  | other_user_ids | number[] | List of user identifiers of other users currently using the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1register_device.html).
  """

  defstruct "@type": "registerDevice", "@extra": nil, device_token: nil, other_user_ids: nil
end

defmodule Sexy.TDL.Method.CheckBotUsername do
  @moduledoc """
  Checks whether a username can be set for a new bot or assigned as a secondary username to an existing bot. Use checkChatUsername to check a username for other chat types

  Answer: one of the group `Sexy.TDL.Object.CheckChatUsernameResult`

  | Name | Type | Description |
  |------|------| ------------|
  | username | string | Username to be checked |
  | is_secondary | bool | Pass true to check whether the username is suitable as a secondary username for an existing bot; pass false to check whether the username is suitable for createBot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_bot_username.html).
  """

  defstruct "@type": "checkBotUsername", "@extra": nil, username: nil, is_secondary: nil
end

defmodule Sexy.TDL.Method.GetGameHighScores do
  @moduledoc """
  Returns the high scores for a game and some part of the high score table in the range of the specified user; for bots only

  Answer: `Sexy.TDL.Object.GameHighScores`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat that contains the message with the game |
  | message_id | number | Identifier of the message |
  | user_id | number | User identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_game_high_scores.html).
  """

  defstruct "@type": "getGameHighScores",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            user_id: nil
end

defmodule Sexy.TDL.Method.GetAvailableGifts do
  @moduledoc """
  Returns gifts that can be sent to other users and channel chats

  Answer: `Sexy.TDL.Object.AvailableGifts`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_available_gifts.html).
  """

  defstruct "@type": "getAvailableGifts", "@extra": nil
end

defmodule Sexy.TDL.Method.GetArchivedStickerSets do
  @moduledoc """
  Returns a list of archived sticker sets

  Answer: `Sexy.TDL.Object.StickerSets`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the sticker sets to return |
  | offset_sticker_set_id | string | Identifier of the sticker set from which to return the result; use 0 to get results from the beginning |
  | limit | number | The maximum number of sticker sets to return; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_archived_sticker_sets.html).
  """

  defstruct "@type": "getArchivedStickerSets",
            "@extra": nil,
            sticker_type: nil,
            offset_sticker_set_id: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.AddCommunityChat do
  @moduledoc """
  Adds a chat to a community. If the current user isn't allowed to change the list of chats in the community, then a request to add the chat is sent to administrators of the community instead and the method fails with the error "COMMUNITY_REQUEST_CREATED"

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | chat_id | number | Identifier of the chat to add; only chats with owned bots and owned basic group, supergroup, and channel chats are allowed; basic group chats will be automatically upgraded to supergroup chats. A community can have up to getOption("community_chat_count_max") supergroup and channel chats and up to getOption("community_bot_count_max") chats with bots; otherwise, the method fails with the error "COMMUNITY_PEERS_TOO_MUCH" |
  | is_hidden | bool | Pass true if the chat will be visible only to administrators of the community |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_community_chat.html).
  """

  defstruct "@type": "addCommunityChat",
            "@extra": nil,
            community_id: nil,
            chat_id: nil,
            is_hidden: nil
end

defmodule Sexy.TDL.Method.SetChatProfileAccentColor do
  @moduledoc """
  Changes the accent color and background custom emoji for the profile of a supergroup or channel chat. Requires can_change_info administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | profile_accent_color_id | number | Identifier of the accent color to use for the profile; pass -1 if none. The chat must have at least profileAccentColor.min_supergroup_chat_boost_level for supergroups or profileAccentColor.min_channel_chat_boost_level for channels boost level to pass the corresponding color |
  | profile_background_custom_emoji_id | string | Identifier of a custom emoji to be shown on the chat's profile photo background; 0 if none. Use chatBoostLevelFeatures.can_set_profile_background_custom_emoji to check whether a custom emoji can be set |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_profile_accent_color.html).
  """

  defstruct "@type": "setChatProfileAccentColor",
            "@extra": nil,
            chat_id: nil,
            profile_accent_color_id: nil,
            profile_background_custom_emoji_id: nil
end

defmodule Sexy.TDL.Method.GetEmojiReaction do
  @moduledoc """
  Returns information about an emoji reaction. Returns a 404 error if the reaction is not found

  Answer: `Sexy.TDL.Object.EmojiReaction`

  | Name | Type | Description |
  |------|------| ------------|
  | emoji | string | Text representation of the reaction |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_emoji_reaction.html).
  """

  defstruct "@type": "getEmojiReaction", "@extra": nil, emoji: nil
end

defmodule Sexy.TDL.Method.EditBusinessMessageReplyMarkup do
  @moduledoc """
  Edits the reply markup of a message sent on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.BusinessMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which the message was sent |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_business_message_reply_markup.html).
  """

  defstruct "@type": "editBusinessMessageReplyMarkup",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil
end

defmodule Sexy.TDL.Method.SearchPublicChat do
  @moduledoc """
  Searches for a public chat by its username. Currently, only private chats, supergroups, and channels can be public. Returns the chat if found; otherwise, an error is returned

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | username | string | Username to be resolved |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_public_chat.html).
  """

  defstruct "@type": "searchPublicChat", "@extra": nil, username: nil
end

defmodule Sexy.TDL.Method.SetOption do
  @moduledoc """
  Sets the value of an option. (Check the list of available options on https://core.telegram.org/tdlib/options.) Only writable options can be set. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | The name of the option |
  | value | OptionValue | The new value of the option; pass null to reset the option value to the default value |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_option.html).
  """

  defstruct "@type": "setOption", "@extra": nil, name: nil, value: nil
end

defmodule Sexy.TDL.Method.SearchPublicStoriesByLocation do
  @moduledoc """
  Searches for public stories by the given address location. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit

  Answer: `Sexy.TDL.Object.FoundStories`

  | Name | Type | Description |
  |------|------| ------------|
  | address | locationAddress | Address of the location |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of stories to be returned; up to 100. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_public_stories_by_location.html).
  """

  defstruct "@type": "searchPublicStoriesByLocation",
            "@extra": nil,
            address: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.SetLogStream do
  @moduledoc """
  Sets a new log stream for internal logging of TDLib. Can be called synchronously

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | log_stream | LogStream | New log stream |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_log_stream.html).
  """

  defstruct "@type": "setLogStream", "@extra": nil, log_stream: nil
end

defmodule Sexy.TDL.Method.ProcessCommunityAddChatRequests do
  @moduledoc """
  Handles all pending requests to add chats to a community; requires can_edit_chat_list administrator right in the community

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | approve | bool | Pass true to approve all requests and add the chats to the community; pass false to decline them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_community_add_chat_requests.html).
  """

  defstruct "@type": "processCommunityAddChatRequests",
            "@extra": nil,
            community_id: nil,
            approve: nil
end

defmodule Sexy.TDL.Method.GetTopChats do
  @moduledoc """
  Returns a list of frequently used chats

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | category | TopChatCategory | Category of chats to be returned |
  | limit | number | The maximum number of chats to be returned; up to 30 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_top_chats.html).
  """

  defstruct "@type": "getTopChats", "@extra": nil, category: nil, limit: nil
end

defmodule Sexy.TDL.Method.ResetNetworkStatistics do
  @moduledoc """
  Resets all network data usage statistics to zero. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reset_network_statistics.html).
  """

  defstruct "@type": "resetNetworkStatistics", "@extra": nil
end

defmodule Sexy.TDL.Method.ReportPhoneNumberCodeMissing do
  @moduledoc """
  Reports that the authentication code wasn't delivered via SMS to the specified phone number; for official mobile applications only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | mobile_network_code | string | Current mobile network code |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_phone_number_code_missing.html).
  """

  defstruct "@type": "reportPhoneNumberCodeMissing", "@extra": nil, mobile_network_code: nil
end

defmodule Sexy.TDL.Method.GetRecentlyVisitedTMeUrls do
  @moduledoc """
  Returns t.me URLs recently visited by a newly registered user

  Answer: `Sexy.TDL.Object.TMeUrls`

  | Name | Type | Description |
  |------|------| ------------|
  | referrer | string | Google Play referrer to identify the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recently_visited_t_me_urls.html).
  """

  defstruct "@type": "getRecentlyVisitedTMeUrls", "@extra": nil, referrer: nil
end

defmodule Sexy.TDL.Method.AnswerCallbackQuery do
  @moduledoc """
  Sets the result of a callback query; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | callback_query_id | string | Identifier of the callback query |
  | text | string | Text of the answer |
  | show_alert | bool | Pass true to show an alert to the user instead of a toast notification |
  | url | string | URL to be opened |
  | cache_time | number | Time during which the result of the query can be cached, in seconds |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_callback_query.html).
  """

  defstruct "@type": "answerCallbackQuery",
            "@extra": nil,
            callback_query_id: nil,
            text: nil,
            show_alert: nil,
            url: nil,
            cache_time: nil
end

defmodule Sexy.TDL.Method.SetAuthenticationPremiumPurchaseTransaction do
  @moduledoc """
  Informs the server about an in-store purchase of Telegram Premium before authorization. Works only when the current authorization state is authorizationStateWaitPremiumPurchase

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | transaction | StoreTransaction | Information about the transaction |
  | is_restore | bool | Pass true if this is a restore of a Telegram Premium purchase; only for the App Store |
  | premium_day_count | number | The number of days for which the Telegram Premium subscription will be granted |
  | currency | string | ISO 4217 currency code of the payment currency |
  | amount | number | Paid amount, in the smallest units of the currency |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_authentication_premium_purchase_transaction.html).
  """

  defstruct "@type": "setAuthenticationPremiumPurchaseTransaction",
            "@extra": nil,
            transaction: nil,
            is_restore: nil,
            premium_day_count: nil,
            currency: nil,
            amount: nil
end

defmodule Sexy.TDL.Method.GetGroupCallStreams do
  @moduledoc """
  Returns information about available streams in a video chat or a live story

  Answer: `Sexy.TDL.Object.GroupCallStreams`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_group_call_streams.html).
  """

  defstruct "@type": "getGroupCallStreams", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.GetSavedNotificationSounds do
  @moduledoc """
  Returns the list of saved notification sounds. If a sound isn't in the list, then the default sound needs to be used

  Answer: `Sexy.TDL.Object.NotificationSounds`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_saved_notification_sounds.html).
  """

  defstruct "@type": "getSavedNotificationSounds", "@extra": nil
end

defmodule Sexy.TDL.Method.CreateNewBasicGroupChat do
  @moduledoc """
  Creates a new basic group and sends a corresponding messageBasicGroupChatCreate. Returns information about the newly created chat

  Answer: `Sexy.TDL.Object.CreatedBasicGroupChat`

  | Name | Type | Description |
  |------|------| ------------|
  | user_ids | number[] | Identifiers of users to be added to the basic group; may be empty to create a basic group without other members |
  | title | string | Title of the new basic group; 1-128 characters |
  | message_auto_delete_time | number | Message auto-delete time value, in seconds; must be from 0 up to 365 * 86400 and be divisible by 86400. If 0, then messages aren't deleted automatically |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_new_basic_group_chat.html).
  """

  defstruct "@type": "createNewBasicGroupChat",
            "@extra": nil,
            user_ids: nil,
            title: nil,
            message_auto_delete_time: nil
end

defmodule Sexy.TDL.Method.CloseChat do
  @moduledoc """
  Informs TDLib that the chat is closed by the user. Many useful activities depend on the chat being opened or closed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1close_chat.html).
  """

  defstruct "@type": "closeChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.DeleteChatBackground do
  @moduledoc """
  Deletes the background in a specific chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | restore_previous | bool | Pass true to restore the previously set background. Can be used only in private and secret chats with non-deleted users if userFullInfo.set_chat_background == true. Supposed to be used from messageChatSetBackground messages with the currently set background that was set for both sides by the other user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat_background.html).
  """

  defstruct "@type": "deleteChatBackground", "@extra": nil, chat_id: nil, restore_previous: nil
end

defmodule Sexy.TDL.Method.EditMessageChecklist do
  @moduledoc """
  Edits the message content of a checklist. Returns the edited message after the edit is completed on the server side

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message. Use messageProperties.can_be_edited to check whether the message can be edited |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none; for bots only |
  | checklist | inputChecklist | The new checklist. If some tasks were completed, this information will be kept |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_message_checklist.html).
  """

  defstruct "@type": "editMessageChecklist",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            checklist: nil
end

defmodule Sexy.TDL.Method.GetSuggestedStickerSetName do
  @moduledoc """
  Returns a suggested name for a new sticker set with a given title

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | title | string | Sticker set title; 1-64 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_suggested_sticker_set_name.html).
  """

  defstruct "@type": "getSuggestedStickerSetName", "@extra": nil, title: nil
end

defmodule Sexy.TDL.Method.AddStoryAlbumStories do
  @moduledoc """
  Adds stories to the beginning of a previously created story album. If the album is owned by a supergroup or a channel chat, then requires can_edit_stories administrator right in the chat. Returns the changed album

  Answer: `Sexy.TDL.Object.StoryAlbum`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that owns the stories |
  | story_album_id | number | Identifier of the story album |
  | story_ids | number[] | Identifiers of the stories to add to the album; 1-getOption("story_album_size_max") identifiers. If after addition the album has more than getOption("story_album_size_max") stories, then the last ones are removed from the album |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_story_album_stories.html).
  """

  defstruct "@type": "addStoryAlbumStories",
            "@extra": nil,
            chat_id: nil,
            story_album_id: nil,
            story_ids: nil
end

defmodule Sexy.TDL.Method.CanSendMessageToUser do
  @moduledoc """
  Checks whether the current user can message another user or try to create a chat with them

  Answer: one of the group `Sexy.TDL.Object.CanSendMessageToUserResult`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the other user |
  | only_local | bool | Pass true to get only locally available information without sending network requests |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1can_send_message_to_user.html).
  """

  defstruct "@type": "canSendMessageToUser", "@extra": nil, user_id: nil, only_local: nil
end

defmodule Sexy.TDL.Method.SetBusinessMessageIsPinned do
  @moduledoc """
  Pins or unpins a message sent on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which the message was sent |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |
  | is_pinned | bool | Pass true to pin the message; pass false to unpin it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_message_is_pinned.html).
  """

  defstruct "@type": "setBusinessMessageIsPinned",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil,
            is_pinned: nil
end

defmodule Sexy.TDL.Method.GetGiftOnChainListingTransaction do
  @moduledoc """
  Returns a transaction that must be sent from the TON wallet of the current user to put an upgraded gift for which upgradedGift.uses_on_chain_resale is true up for sale, or to change the price of a gift for which giftResaleParameters.is_fixed_on_chain and giftResaleParameters.can_be_managed are true; can be used only if getOption("can_use_ton_wallet"). The type of the sale is chosen by the server. The gift is put up for sale only after the transaction is executed on the TON blockchain and the sale smart contract confirms that it has received the gift. The price of the gift minus the fee specified in upgradedGift.fee_basis_points will be received by the TON wallet of the current user when the gift is sold. If giftResaleParameters.is_fixed_on_chain is false, then the current sale must be canceled first using getGiftOnChainDelistingTransaction to change the price of the gift

  Answer: one of the group `Sexy.TDL.Object.GiftOnChainSaleTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_name | string | Name of the upgraded gift |
  | gram_amount | string | The price of the gift that the buyer will pay, in the smallest units of TON Grams. The price in 1/100 of a Gram must be in the range getOption("gift_resale_gram_cent_count_min")-getOption("gift_resale_gram_cent_count_max") |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_on_chain_listing_transaction.html).
  """

  defstruct "@type": "getGiftOnChainListingTransaction",
            "@extra": nil,
            gift_name: nil,
            gram_amount: nil
end

defmodule Sexy.TDL.Method.DisableTonWalletBackupWithProof do
  @moduledoc """
  Disables backup of the TON wallet of the user using proof of wallet ownership instead of the password. Works only if tonWalletState.is_backup_enabled is true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | proof | tonWalletOwnershipProof | Proof of the TON wallet ownership; use getTonWalletOwnershipProofChallenge to get a challenge for the proof |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1disable_ton_wallet_backup_with_proof.html).
  """

  defstruct "@type": "disableTonWalletBackupWithProof", "@extra": nil, proof: nil
end

defmodule Sexy.TDL.Method.ResendRecoveryEmailAddressCode do
  @moduledoc """
  Resends the 2-step verification recovery email address verification code

  Answer: `Sexy.TDL.Object.PasswordState`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1resend_recovery_email_address_code.html).
  """

  defstruct "@type": "resendRecoveryEmailAddressCode", "@extra": nil
end

defmodule Sexy.TDL.Method.GetGreetingStickers do
  @moduledoc """
  Returns greeting stickers from regular sticker sets that can be used for the start page of other users

  Answer: `Sexy.TDL.Object.Stickers`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_greeting_stickers.html).
  """

  defstruct "@type": "getGreetingStickers", "@extra": nil
end

defmodule Sexy.TDL.Method.DisconnectWebsite do
  @moduledoc """
  Disconnects a website from the current user's Telegram account

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | website_id | string | Website identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1disconnect_website.html).
  """

  defstruct "@type": "disconnectWebsite", "@extra": nil, website_id: nil
end

defmodule Sexy.TDL.Method.SetGroupCallParticipantIsSpeaking do
  @moduledoc """
  Informs TDLib that the speaking state of a participant of an active group call has changed. Returns the identifier of the participant if it is found

  Answer: one of the group `Sexy.TDL.Object.MessageSender`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | audio_source | number | Group call participant's synchronization audio source identifier, or 0 for the current user |
  | is_speaking | bool | Pass true if the user is speaking |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_group_call_participant_is_speaking.html).
  """

  defstruct "@type": "setGroupCallParticipantIsSpeaking",
            "@extra": nil,
            group_call_id: nil,
            audio_source: nil,
            is_speaking: nil
end

defmodule Sexy.TDL.Method.GetTonWalletTransaction do
  @moduledoc """
  Returns a TON wallet transaction by its identifier

  Answer: `Sexy.TDL.Object.TonWalletTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | transaction_id | string | Identifier of the transaction |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_transaction.html).
  """

  defstruct "@type": "getTonWalletTransaction", "@extra": nil, transaction_id: nil
end

defmodule Sexy.TDL.Method.ProcessChatFolderNewChats do
  @moduledoc """
  Processes new chats added to a shareable chat folder by its owner

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |
  | added_chat_ids | number[] | Identifiers of the new chats that are added to the chat folder. The chats are automatically joined if they aren't joined yet |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_chat_folder_new_chats.html).
  """

  defstruct "@type": "processChatFolderNewChats",
            "@extra": nil,
            chat_folder_id: nil,
            added_chat_ids: nil
end

defmodule Sexy.TDL.Method.GetMessageReadDate do
  @moduledoc """
  Returns the read date of a recent outgoing message in a private chat. The method can be called if messageProperties.can_get_read_date == true

  Answer: one of the group `Sexy.TDL.Object.MessageReadDate`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_read_date.html).
  """

  defstruct "@type": "getMessageReadDate", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.ReadFilePart do
  @moduledoc """
  Reads a part of a file from the TDLib file cache and returns the read bytes. This method is intended to be used only if the application has no direct access to TDLib's file system, because it is usually slower than a direct read from the file

  Answer: `Sexy.TDL.Object.Data`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file. The file must be located in the TDLib file cache |
  | offset | number | The offset from which to read the file |
  | count | number | Number of bytes to read. An error will be returned if there are not enough bytes available in the file from the specified position. Pass 0 to read all available data from the specified position |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_file_part.html).
  """

  defstruct "@type": "readFilePart", "@extra": nil, file_id: nil, offset: nil, count: nil
end

defmodule Sexy.TDL.Method.StartGroupCallRecording do
  @moduledoc """
  Starts recording of an active group call; for video chats only. Requires groupCall.can_be_managed right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | title | string | Group call recording title; 0-64 characters |
  | record_video | bool | Pass true to record a video file instead of an audio file |
  | use_portrait_orientation | bool | Pass true to use portrait orientation for video instead of the landscape one |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1start_group_call_recording.html).
  """

  defstruct "@type": "startGroupCallRecording",
            "@extra": nil,
            group_call_id: nil,
            title: nil,
            record_video: nil,
            use_portrait_orientation: nil
end

defmodule Sexy.TDL.Method.EditStarSubscription do
  @moduledoc """
  Cancels or re-enables a Telegram Star subscription

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | subscription_id | string | Identifier of the subscription to change |
  | is_canceled | bool | New value of is_canceled |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_star_subscription.html).
  """

  defstruct "@type": "editStarSubscription", "@extra": nil, subscription_id: nil, is_canceled: nil
end

defmodule Sexy.TDL.Method.SendAuthenticationFirebaseSms do
  @moduledoc """
  Sends a Firebase Authentication SMS to the phone number of the user. Works only when the current authorization state is authorizationStateWaitCode and the server returned a code of the type authenticationCodeTypeFirebaseAndroid or authenticationCodeTypeFirebaseIos

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | token | string | Play Integrity API or SafetyNet Attestation API token for the Android application, or secret from a push notification for the iOS application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_authentication_firebase_sms.html).
  """

  defstruct "@type": "sendAuthenticationFirebaseSms", "@extra": nil, token: nil
end

defmodule Sexy.TDL.Method.GetAttachedStickerSets do
  @moduledoc """
  Returns a list of sticker sets attached to a file, including regular, mask, and emoji sticker sets. Currently, only animations, photos, and videos can have attached sticker sets

  Answer: `Sexy.TDL.Object.StickerSets`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | File identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_attached_sticker_sets.html).
  """

  defstruct "@type": "getAttachedStickerSets", "@extra": nil, file_id: nil
end

defmodule Sexy.TDL.Method.AcceptTermsOfService do
  @moduledoc """
  Accepts Telegram terms of service

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | terms_of_service_id | string | Terms of service identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1accept_terms_of_service.html).
  """

  defstruct "@type": "acceptTermsOfService", "@extra": nil, terms_of_service_id: nil
end

defmodule Sexy.TDL.Method.ReportVideoMessageAdvertisement do
  @moduledoc """
  Reports a video message advertisement to Telegram moderators

  Answer: one of the group `Sexy.TDL.Object.ReportSponsoredResult`

  | Name | Type | Description |
  |------|------| ------------|
  | advertisement_unique_id | number | Unique identifier of the advertisement |
  | option_id | bytes | Option identifier chosen by the user; leave empty for the initial request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_video_message_advertisement.html).
  """

  defstruct "@type": "reportVideoMessageAdvertisement",
            "@extra": nil,
            advertisement_unique_id: nil,
            option_id: nil
end

defmodule Sexy.TDL.Method.DeleteStory do
  @moduledoc """
  Deletes a previously posted story. Can be called only if story.can_be_deleted == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the story |
  | story_id | number | Identifier of the story to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_story.html).
  """

  defstruct "@type": "deleteStory", "@extra": nil, story_poster_chat_id: nil, story_id: nil
end

defmodule Sexy.TDL.Method.GetSecretChat do
  @moduledoc """
  Returns information about a secret chat by its identifier. This is an offline method

  Answer: `Sexy.TDL.Object.SecretChat`

  | Name | Type | Description |
  |------|------| ------------|
  | secret_chat_id | number | Secret chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_secret_chat.html).
  """

  defstruct "@type": "getSecretChat", "@extra": nil, secret_chat_id: nil
end

defmodule Sexy.TDL.Method.SetDefaultChannelAdministratorRights do
  @moduledoc """
  Sets default administrator rights for adding the bot to channel chats; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | default_channel_administrator_rights | chatAdministratorRights | Default administrator rights for adding the bot to channels; pass null to remove default rights |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_default_channel_administrator_rights.html).
  """

  defstruct "@type": "setDefaultChannelAdministratorRights",
            "@extra": nil,
            default_channel_administrator_rights: nil
end

defmodule Sexy.TDL.Method.GetMessageLocally do
  @moduledoc """
  Returns information about a message if it is available without sending a network request. Returns a 404 error if the message isn't available locally. This is an offline method

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat the message belongs to |
  | message_id | number | Identifier of the message to get |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_locally.html).
  """

  defstruct "@type": "getMessageLocally", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.ReadBusinessMessage do
  @moduledoc """
  Reads a message on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection through which the message was received |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_business_message.html).
  """

  defstruct "@type": "readBusinessMessage",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil
end

defmodule Sexy.TDL.Method.EnableTonWalletBackup do
  @moduledoc """
  Enables backup of the TON wallet of the user. Works only if tonWalletState.can_enable_backup is true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | secret_phrase | string | The secret phrase of the user's TON wallet as a space-separated list of words |
  | proof | tonWalletOwnershipProof | Proof of the TON wallet ownership; use getTonWalletOwnershipProofChallenge to get a challenge for the proof |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1enable_ton_wallet_backup.html).
  """

  defstruct "@type": "enableTonWalletBackup", "@extra": nil, secret_phrase: nil, proof: nil
end

defmodule Sexy.TDL.Method.GetStory do
  @moduledoc """
  Returns a story

  Answer: `Sexy.TDL.Object.Story`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the story |
  | story_id | number | Story identifier |
  | only_local | bool | Pass true to get only locally available information without sending network requests |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_story.html).
  """

  defstruct "@type": "getStory",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            only_local: nil
end

defmodule Sexy.TDL.Method.DisconnectAffiliateProgram do
  @moduledoc """
  Disconnects an affiliate program from the given affiliate and immediately deactivates its referral link. Returns updated information about the disconnected affiliate program

  Answer: `Sexy.TDL.Object.ConnectedAffiliateProgram`

  | Name | Type | Description |
  |------|------| ------------|
  | affiliate | AffiliateType | The affiliate to which the affiliate program is connected |
  | url | string | The referral link of the affiliate program |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1disconnect_affiliate_program.html).
  """

  defstruct "@type": "disconnectAffiliateProgram", "@extra": nil, affiliate: nil, url: nil
end

defmodule Sexy.TDL.Method.GetDirectMessagesChatTopicRevenue do
  @moduledoc """
  Returns the total number of Telegram Stars received by the channel chat for direct messages from the given topic

  Answer: `Sexy.TDL.Object.StarCount`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat administered by the current user |
  | topic_id | number | Identifier of the topic |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_direct_messages_chat_topic_revenue.html).
  """

  defstruct "@type": "getDirectMessagesChatTopicRevenue",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil
end

defmodule Sexy.TDL.Method.SetNewsfeedMessageInterest do
  @moduledoc """
  Informs the server whether a recommended message from the newsfeed is interesting to the current user. The information is used to improve recommendations

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the channel chat that sent the message |
  | message_id | number | Identifier of the message |
  | is_interesting | bool | Pass true if the message is interesting to the user; pass false if the message isn't interesting to the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_newsfeed_message_interest.html).
  """

  defstruct "@type": "setNewsfeedMessageInterest",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            is_interesting: nil
end

defmodule Sexy.TDL.Method.SetStickerEmojis do
  @moduledoc """
  Changes the list of emojis corresponding to a sticker. The sticker must belong to a regular or custom emoji sticker set that is owned by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker | InputFile | Sticker |
  | emojis | string | New string with 1-20 emoji corresponding to the sticker |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_sticker_emojis.html).
  """

  defstruct "@type": "setStickerEmojis", "@extra": nil, sticker: nil, emojis: nil
end

defmodule Sexy.TDL.Method.GetUserProfileAudios do
  @moduledoc """
  Returns the list of profile audio files of a user

  Answer: `Sexy.TDL.Object.Audios`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | offset | number | The number of audio files to skip; must be non-negative |
  | limit | number | The maximum number of audio files to be returned; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user_profile_audios.html).
  """

  defstruct "@type": "getUserProfileAudios", "@extra": nil, user_id: nil, offset: nil, limit: nil
end

defmodule Sexy.TDL.Method.GetMessageAuthor do
  @moduledoc """
  Returns information about the actual author of a message sent on behalf of a channel. The method can be called if messageProperties.can_get_author == true

  Answer: `Sexy.TDL.Object.User`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_author.html).
  """

  defstruct "@type": "getMessageAuthor", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.CheckCreatedPublicChatsLimit do
  @moduledoc """
  Checks whether the maximum number of owned public chats has been reached. Returns corresponding error if the limit was reached. The limit can be increased with Telegram Premium

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | type | PublicChatType | Type of the public chats for which to check the limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_created_public_chats_limit.html).
  """

  defstruct "@type": "checkCreatedPublicChatsLimit", "@extra": nil, type: nil
end

defmodule Sexy.TDL.Method.GetCountry do
  @moduledoc """
  Returns information about an existing country. Can be called before authorization

  Answer: `Sexy.TDL.Object.CountryInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | country_code | string | A two-letter ISO 3166-1 alpha-2 country code |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_country.html).
  """

  defstruct "@type": "getCountry", "@extra": nil, country_code: nil
end

defmodule Sexy.TDL.Method.CreateBusinessChatLink do
  @moduledoc """
  Creates a business chat link for the current account. Requires a Telegram Business subscription. There can be up to getOption("business_chat_link_count_max") links created. Returns the created link

  Answer: `Sexy.TDL.Object.BusinessChatLink`

  | Name | Type | Description |
  |------|------| ------------|
  | link_info | inputBusinessChatLink | Information about the link to create |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_business_chat_link.html).
  """

  defstruct "@type": "createBusinessChatLink", "@extra": nil, link_info: nil
end

defmodule Sexy.TDL.Method.DeleteMessageEphemeralContent do
  @moduledoc """
  Removes the ephemeral content of a message and reverts the message state to the original

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_message_ephemeral_content.html).
  """

  defstruct "@type": "deleteMessageEphemeralContent", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.GetChatNotificationSettingsExceptions do
  @moduledoc """
  Returns the list of chats with non-default notification settings for new messages

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | scope | NotificationSettingsScope | If specified, only chats from the scope will be returned; pass null to return chats from all scopes |
  | compare_sound | bool | Pass true to include in the response chats with only non-default sound |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_notification_settings_exceptions.html).
  """

  defstruct "@type": "getChatNotificationSettingsExceptions",
            "@extra": nil,
            scope: nil,
            compare_sound: nil
end

defmodule Sexy.TDL.Method.RefundStarPayment do
  @moduledoc """
  Refunds a previously made payment in Telegram Stars; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user who made the payment |
  | telegram_payment_charge_id | string | Telegram payment identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1refund_star_payment.html).
  """

  defstruct "@type": "refundStarPayment",
            "@extra": nil,
            user_id: nil,
            telegram_payment_charge_id: nil
end

defmodule Sexy.TDL.Method.CloseWebApp do
  @moduledoc """
  Informs TDLib that a previously opened Web App was closed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | web_app_launch_id | string | Identifier of the Web App launch, received from openWebApp |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1close_web_app.html).
  """

  defstruct "@type": "closeWebApp", "@extra": nil, web_app_launch_id: nil
end

defmodule Sexy.TDL.Method.BoostChat do
  @moduledoc """
  Boosts a chat and returns the list of available chat boost slots for the current user after the boost

  Answer: `Sexy.TDL.Object.ChatBoostSlots`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | slot_ids | number[] | Identifiers of boost slots of the current user from which to apply boosts to the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1boost_chat.html).
  """

  defstruct "@type": "boostChat", "@extra": nil, chat_id: nil, slot_ids: nil
end

defmodule Sexy.TDL.Method.TestCallVectorString do
  @moduledoc """
  Returns the received vector of strings; for testing only. This is an offline method. Can be called before authorization

  Answer: `Sexy.TDL.Object.TestVectorString`

  | Name | Type | Description |
  |------|------| ------------|
  | x | string[] | Vector of strings to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_call_vector_string.html).
  """

  defstruct "@type": "testCallVectorString", "@extra": nil, x: nil
end

defmodule Sexy.TDL.Method.GetDisallowedChatEmojiStatuses do
  @moduledoc """
  Returns the list of emoji statuses, which can't be used as chat emoji status, even if they are from a sticker set with is_allowed_as_chat_emoji_status == true

  Answer: `Sexy.TDL.Object.EmojiStatusCustomEmojis`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_disallowed_chat_emoji_statuses.html).
  """

  defstruct "@type": "getDisallowedChatEmojiStatuses", "@extra": nil
end

defmodule Sexy.TDL.Method.GetRecommendedChatFolders do
  @moduledoc """
  Returns recommended chat folders for the current user

  Answer: `Sexy.TDL.Object.RecommendedChatFolders`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recommended_chat_folders.html).
  """

  defstruct "@type": "getRecommendedChatFolders", "@extra": nil
end

defmodule Sexy.TDL.Method.GetChatSimilarChats do
  @moduledoc """
  Returns a list of chats similar to the given chat

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the target chat; must be an identifier of a channel chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_similar_chats.html).
  """

  defstruct "@type": "getChatSimilarChats", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.SearchHashtags do
  @moduledoc """
  Searches for recently used hashtags by their prefix

  Answer: `Sexy.TDL.Object.Hashtags`

  | Name | Type | Description |
  |------|------| ------------|
  | prefix | string | Hashtag prefix to search for |
  | limit | number | The maximum number of hashtags to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_hashtags.html).
  """

  defstruct "@type": "searchHashtags", "@extra": nil, prefix: nil, limit: nil
end

defmodule Sexy.TDL.Method.GetSupergroupMembers do
  @moduledoc """
  Returns information about members or banned users in a supergroup or channel. Can be used only if supergroupFullInfo.can_get_members == true; additionally, administrator privileges may be required for some filters

  Answer: `Sexy.TDL.Object.ChatMembers`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup or channel |
  | filter | SupergroupMembersFilter | The type of users to return; pass null to use supergroupMembersFilterRecent |
  | offset | number | Number of users to skip |
  | limit | number | The maximum number of users to be returned; up to 200 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_supergroup_members.html).
  """

  defstruct "@type": "getSupergroupMembers",
            "@extra": nil,
            supergroup_id: nil,
            filter: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetAllPassportElements do
  @moduledoc """
  Returns all available Telegram Passport elements

  Answer: `Sexy.TDL.Object.PassportElements`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | The 2-step verification password of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_all_passport_elements.html).
  """

  defstruct "@type": "getAllPassportElements", "@extra": nil, password: nil
end

defmodule Sexy.TDL.Method.DeleteBusinessConnectedBot do
  @moduledoc """
  Deletes the business bot that is connected to the current user account

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Unique user identifier for the bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_business_connected_bot.html).
  """

  defstruct "@type": "deleteBusinessConnectedBot", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.GetMessageAvailableReactions do
  @moduledoc """
  Returns reactions that can be added to a message. The list can change after updateActiveEmojiReactions, updateChatAvailableReactions for the chat, or updateMessageInteractionInfo for the message

  Answer: `Sexy.TDL.Object.AvailableReactions`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | row_size | number | Number of reactions per row; 5-25 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_available_reactions.html).
  """

  defstruct "@type": "getMessageAvailableReactions",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            row_size: nil
end

defmodule Sexy.TDL.Method.ToggleChatIsMarkedAsUnread do
  @moduledoc """
  Changes the marked as unread state of a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | is_marked_as_unread | bool | New value of is_marked_as_unread |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_is_marked_as_unread.html).
  """

  defstruct "@type": "toggleChatIsMarkedAsUnread",
            "@extra": nil,
            chat_id: nil,
            is_marked_as_unread: nil
end

defmodule Sexy.TDL.Method.SetManagedBotAccessSettings do
  @moduledoc """
  Sets the access settings of a managed bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the managed bot |
  | settings | botAccessSettings | New access settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_managed_bot_access_settings.html).
  """

  defstruct "@type": "setManagedBotAccessSettings", "@extra": nil, bot_user_id: nil, settings: nil
end

defmodule Sexy.TDL.Method.AddOffer do
  @moduledoc """
  Sends a suggested post based on a previously sent message in a channel direct messages chat. Can also be used to suggest a price or time change for an existing suggested post. Returns the sent message

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the channel direct messages chat |
  | message_id | number | Identifier of the message in the chat that will be sent as a suggested post. Use messageProperties.can_add_offer to check whether an offer can be added or messageProperties.can_edit_suggested_post_info to check whether the price or sending time of the post can be changed |
  | options | messageSendOptions | Options to be used to send the message. New information about the suggested post must always be specified |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_offer.html).
  """

  defstruct "@type": "addOffer", "@extra": nil, chat_id: nil, message_id: nil, options: nil
end

defmodule Sexy.TDL.Method.AddLogMessage do
  @moduledoc """
  Adds a message to the TDLib internal log. Can be called synchronously

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | verbosity_level | number | The minimum verbosity level needed for the message to be logged; 0-1023 |
  | text | string | Text of a message to log |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_log_message.html).
  """

  defstruct "@type": "addLogMessage", "@extra": nil, verbosity_level: nil, text: nil
end

defmodule Sexy.TDL.Method.CancelPreliminaryUploadFile do
  @moduledoc """
  Stops the preliminary uploading of a file. Supported only for files uploaded by using preliminaryUploadFile

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file to stop uploading |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1cancel_preliminary_upload_file.html).
  """

  defstruct "@type": "cancelPreliminaryUploadFile", "@extra": nil, file_id: nil
end

defmodule Sexy.TDL.Method.ToggleBusinessConnectedBotChatIsPaused do
  @moduledoc """
  Pauses or resumes the connected business bot in a specific chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | is_paused | bool | Pass true to pause the connected bot in the chat; pass false to resume the bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_business_connected_bot_chat_is_paused.html).
  """

  defstruct "@type": "toggleBusinessConnectedBotChatIsPaused",
            "@extra": nil,
            chat_id: nil,
            is_paused: nil
end

defmodule Sexy.TDL.Method.GetLanguagePackInfo do
  @moduledoc """
  Returns information about a language pack. The returned language pack identifier may be different from the provided one. Can be called before authorization

  Answer: `Sexy.TDL.Object.LanguagePackInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | language_pack_id | string | Language pack identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_language_pack_info.html).
  """

  defstruct "@type": "getLanguagePackInfo", "@extra": nil, language_pack_id: nil
end

defmodule Sexy.TDL.Method.TransferGift do
  @moduledoc """
  Sends an upgraded gift to another user or channel chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request; for bots only |
  | received_gift_id | string | Identifier of the gift |
  | new_owner_id | MessageSender | Identifier of the user or the channel chat that will receive the gift |
  | star_count | number | The Telegram Star amount that must be paid for the transfer |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1transfer_gift.html).
  """

  defstruct "@type": "transferGift",
            "@extra": nil,
            business_connection_id: nil,
            received_gift_id: nil,
            new_owner_id: nil,
            star_count: nil
end

defmodule Sexy.TDL.Method.ApplyPremiumGiftCode do
  @moduledoc """
  Applies a Telegram Premium gift code

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | code | string | The code to apply |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1apply_premium_gift_code.html).
  """

  defstruct "@type": "applyPremiumGiftCode", "@extra": nil, code: nil
end

defmodule Sexy.TDL.Method.DeleteGroupCallMessagesBySender do
  @moduledoc """
  Deletes all messages sent by the specified message sender in a group call; for live story calls only. Requires groupCall.can_delete_messages right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | sender_id | MessageSender | Identifier of the sender of messages to delete |
  | report_spam | bool | Pass true to report the messages as spam |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_group_call_messages_by_sender.html).
  """

  defstruct "@type": "deleteGroupCallMessagesBySender",
            "@extra": nil,
            group_call_id: nil,
            sender_id: nil,
            report_spam: nil
end

defmodule Sexy.TDL.Method.GetStickerOutlineSvgPath do
  @moduledoc """
  Returns the outline of a sticker as an SVG path. This is an offline method. Returns an empty string if the outline isn't known

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_file_id | number | File identifier of the sticker |
  | for_animated_emoji | bool | Pass true to get the outline scaled for animated emoji |
  | for_clicked_animated_emoji_message | bool | Pass true to get the outline scaled for a clicked animated emoji message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_sticker_outline_svg_path.html).
  """

  defstruct "@type": "getStickerOutlineSvgPath",
            "@extra": nil,
            sticker_file_id: nil,
            for_animated_emoji: nil,
            for_clicked_animated_emoji_message: nil
end

defmodule Sexy.TDL.Method.SetChatMemberTag do
  @moduledoc """
  Changes the tag or custom title of a chat member; requires can_manage_tags administrator right to change the tag of other users; for basic groups and supergroups only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | user_id | number | Identifier of the user whose tag is changed. Chats can't have member tags |
  | tag | string | The new tag of the member in the chat; 0-16 characters without emoji |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_member_tag.html).
  """

  defstruct "@type": "setChatMemberTag", "@extra": nil, chat_id: nil, user_id: nil, tag: nil
end

defmodule Sexy.TDL.Method.ReadNewsfeed do
  @moduledoc """
  Marks messages in the newsfeed as read up to the specified position

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Identifier of the chat folder whose newsfeed is read; pass 0 to read the newsfeed of all joined channels |
  | position | newsfeedPosition | Position of the last read message in the newsfeed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_newsfeed.html).
  """

  defstruct "@type": "readNewsfeed", "@extra": nil, chat_folder_id: nil, position: nil
end

defmodule Sexy.TDL.Method.GetStickerSetName do
  @moduledoc """
  Returns the name of a sticker set by its identifier

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | set_id | string | Identifier of the sticker set |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_sticker_set_name.html).
  """

  defstruct "@type": "getStickerSetName", "@extra": nil, set_id: nil
end

defmodule Sexy.TDL.Method.AddRecentlyFoundChat do
  @moduledoc """
  Adds a chat to the list of recently found chats. The chat is added to the beginning of the list. If the chat is already in the list, it will be removed from the list first

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to add |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_recently_found_chat.html).
  """

  defstruct "@type": "addRecentlyFoundChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetUpgradedGiftValueInfo do
  @moduledoc """
  Returns information about the value of an upgraded gift by its name

  Answer: `Sexy.TDL.Object.UpgradedGiftValueInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Unique name of the upgraded gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_upgraded_gift_value_info.html).
  """

  defstruct "@type": "getUpgradedGiftValueInfo", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.SetPaidMessageReactionType do
  @moduledoc """
  Changes the type of the paid message reaction of the current user on a message. The message must have a paid reaction added by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | type | PaidReactionType | New type of the paid reaction |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_paid_message_reaction_type.html).
  """

  defstruct "@type": "setPaidMessageReactionType",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            type: nil
end

defmodule Sexy.TDL.Method.ResendPhoneNumberCode do
  @moduledoc """
  Resends the authentication code sent to a phone number. Works only if the previously received authenticationCodeInfo.next_type was not null and the server-specified timeout has passed

  Answer: `Sexy.TDL.Object.AuthenticationCodeInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | reason | ResendCodeReason | Reason for code resending; pass null if unknown |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1resend_phone_number_code.html).
  """

  defstruct "@type": "resendPhoneNumberCode", "@extra": nil, reason: nil
end

defmodule Sexy.TDL.Method.SearchMessages do
  @moduledoc """
  Searches for messages in all chats except secret chats. Returns the results in reverse chronological order (i.e., in order of decreasing (message.date, message.chat_id, message.id)). For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit

  Answer: `Sexy.TDL.Object.FoundMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_list | ChatList | Chat list in which to search messages; pass null to search in all chats regardless of their chat list. Only Main and Archive chat lists are supported |
  | query | string | Query to search for |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of messages to be returned; up to 100. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |
  | filter | SearchMessagesFilter | Additional filter for messages to search; pass null to search for all messages. Filters searchMessagesFilterMention, searchMessagesFilterUnreadMention, searchMessagesFilterUnreadReaction, searchMessagesFilterUnreadPollVote, searchMessagesFilterFailedToSend, and searchMessagesFilterPinned are unsupported in this function |
  | chat_type_filter | SearchMessagesChatTypeFilter | Additional filter for the type of the chat of the searched messages; pass null to search for messages in all chats |
  | min_date | number | If not 0, the minimum date of the messages to return |
  | max_date | number | If not 0, the maximum date of the messages to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_messages.html).
  """

  defstruct "@type": "searchMessages",
            "@extra": nil,
            chat_list: nil,
            query: nil,
            offset: nil,
            limit: nil,
            filter: nil,
            chat_type_filter: nil,
            min_date: nil,
            max_date: nil
end

defmodule Sexy.TDL.Method.ReportChat do
  @moduledoc """
  Reports a chat to the Telegram moderators. A chat can be reported only from the chat action bar, if chat.can_be_reported, or if messageProperties.can_report_chat

  Answer: one of the group `Sexy.TDL.Object.ReportChatResult`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | option_id | bytes | Option identifier chosen by the user; leave empty for the initial request |
  | message_ids | number[] | Identifiers of reported messages. Use messageProperties.can_report_chat to check whether the message can be reported. Ephemeral messages must be reported separately |
  | text | string | Additional report details if asked by the server; 0-1024 characters; leave empty for the initial request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_chat.html).
  """

  defstruct "@type": "reportChat",
            "@extra": nil,
            chat_id: nil,
            option_id: nil,
            message_ids: nil,
            text: nil
end

defmodule Sexy.TDL.Method.UnpinAllChatMessages do
  @moduledoc """
  Removes all pinned messages from a chat; requires can_pin_messages member right if the chat is a basic group or supergroup, or can_edit_messages administrator right if the chat is a channel

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1unpin_all_chat_messages.html).
  """

  defstruct "@type": "unpinAllChatMessages", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.ToggleChatGiftNotifications do
  @moduledoc """
  Toggles whether notifications for new gifts received by a channel chat are sent to the current user; requires can_post_messages administrator right in the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the channel chat |
  | are_enabled | bool | Pass true to enable notifications about new gifts owned by the channel chat; pass false to disable the notifications |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_gift_notifications.html).
  """

  defstruct "@type": "toggleChatGiftNotifications", "@extra": nil, chat_id: nil, are_enabled: nil
end

defmodule Sexy.TDL.Method.ResetAllNotificationSettings do
  @moduledoc """
  Resets all chat and scope notification settings to their default values. By default, all chats are unmuted and message previews are shown

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reset_all_notification_settings.html).
  """

  defstruct "@type": "resetAllNotificationSettings", "@extra": nil
end

defmodule Sexy.TDL.Method.GetLanguagePackString do
  @moduledoc """
  Returns a string stored in the local database from the specified localization target and language pack by its key. Returns a 404 error if the string is not found. Can be called synchronously

  Answer: one of the group `Sexy.TDL.Object.LanguagePackStringValue`

  | Name | Type | Description |
  |------|------| ------------|
  | language_pack_database_path | string | Path to the language pack database in which strings are stored |
  | localization_target | string | Localization target to which the language pack belongs |
  | language_pack_id | string | Language pack identifier |
  | key | string | Language pack key of the string to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_language_pack_string.html).
  """

  defstruct "@type": "getLanguagePackString",
            "@extra": nil,
            language_pack_database_path: nil,
            localization_target: nil,
            language_pack_id: nil,
            key: nil
end

defmodule Sexy.TDL.Method.EditQuickReplyMessage do
  @moduledoc """
  Asynchronously edits the text, media, or caption of a quick reply message. Use quickReplyMessage.can_be_edited to check whether a message can be edited. A media message can be edited only to a media message. Checklist messages can be edited only to a checklist message. The type of message content in an album can't be changed with the exception of replacing a photo with a video or vice versa

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_id | number | Unique identifier of the quick reply shortcut with the message |
  | message_id | number | Identifier of the message |
  | input_message_content | InputMessageContent | New content of the message. Must be one of the following types: inputMessageAnimation, inputMessageAudio, inputMessageChecklist, inputMessageDocument, inputMessagePhoto, inputMessageRichMessage, inputMessageText, or inputMessageVideo |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_quick_reply_message.html).
  """

  defstruct "@type": "editQuickReplyMessage",
            "@extra": nil,
            shortcut_id: nil,
            message_id: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetTonTransactions do
  @moduledoc """
  Returns the list of TON Gram transactions of the current user

  Answer: `Sexy.TDL.Object.TonTransactions`

  | Name | Type | Description |
  |------|------| ------------|
  | direction | TransactionDirection | Direction of the transactions to receive; pass null to get all transactions |
  | offset | string | Offset of the first transaction to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of transactions to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_transactions.html).
  """

  defstruct "@type": "getTonTransactions", "@extra": nil, direction: nil, offset: nil, limit: nil
end

defmodule Sexy.TDL.Method.SetAutosaveSettings do
  @moduledoc """
  Sets autosave settings for the given scope. The method is guaranteed to work only after at least one call to getAutosaveSettings

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | scope | AutosaveSettingsScope | Autosave settings scope |
  | settings | scopeAutosaveSettings | New autosave settings for the scope; pass null to set autosave settings to default |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_autosave_settings.html).
  """

  defstruct "@type": "setAutosaveSettings", "@extra": nil, scope: nil, settings: nil
end

defmodule Sexy.TDL.Method.ToggleAllDownloadsArePaused do
  @moduledoc """
  Changes the pause state of all files in the file download list

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | are_paused | bool | Pass true to pause all downloads; pass false to unpause them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_all_downloads_are_paused.html).
  """

  defstruct "@type": "toggleAllDownloadsArePaused", "@extra": nil, are_paused: nil
end

defmodule Sexy.TDL.Method.UpgradeGift do
  @moduledoc """
  Upgrades a regular gift

  Answer: `Sexy.TDL.Object.UpgradeGiftResult`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request; for bots only |
  | received_gift_id | string | Identifier of the gift |
  | keep_original_details | bool | Pass true to keep the original gift text, sender, and receiver in the upgraded gift |
  | star_count | number | The Telegram Star amount that must be paid for the upgrade. If the gift has prepaid_upgrade_star_count > 0, then pass 0; otherwise, pass gift.upgrade_star_count |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1upgrade_gift.html).
  """

  defstruct "@type": "upgradeGift",
            "@extra": nil,
            business_connection_id: nil,
            received_gift_id: nil,
            keep_original_details: nil,
            star_count: nil
end

defmodule Sexy.TDL.Method.GetStatisticalGraph do
  @moduledoc """
  Loads an asynchronous or a zoomed-in statistical graph

  Answer: one of the group `Sexy.TDL.Object.StatisticalGraph`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | token | string | The token for graph loading |
  | x | number | X-value for a zoomed-in graph or 0 otherwise |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_statistical_graph.html).
  """

  defstruct "@type": "getStatisticalGraph", "@extra": nil, chat_id: nil, token: nil, x: nil
end

defmodule Sexy.TDL.Method.GetMessageStatistics do
  @moduledoc """
  Returns detailed statistics about a message. Can be used only if messageProperties.can_get_statistics == true

  Answer: `Sexy.TDL.Object.MessageStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Message identifier |
  | is_dark | bool | Pass true if a dark theme is used by the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_statistics.html).
  """

  defstruct "@type": "getMessageStatistics",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            is_dark: nil
end

defmodule Sexy.TDL.Method.GetChatRevenueStatistics do
  @moduledoc """
  Returns detailed revenue statistics about a chat. Currently, this method can be used only for channels if supergroupFullInfo.can_get_revenue_statistics == true or bots if userFullInfo.bot_info.can_get_revenue_statistics == true

  Answer: `Sexy.TDL.Object.ChatRevenueStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | is_dark | bool | Pass true if a dark theme is used by the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_revenue_statistics.html).
  """

  defstruct "@type": "getChatRevenueStatistics", "@extra": nil, chat_id: nil, is_dark: nil
end

defmodule Sexy.TDL.Method.GetFullRichMessage do
  @moduledoc """
  Returns the full version of a rich message

  Answer: `Sexy.TDL.Object.RichMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat the message belongs to |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_full_rich_message.html).
  """

  defstruct "@type": "getFullRichMessage", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.SearchAffiliatePrograms do
  @moduledoc """
  Searches for affiliate programs that can be connected to the given affiliate

  Answer: `Sexy.TDL.Object.FoundAffiliatePrograms`

  | Name | Type | Description |
  |------|------| ------------|
  | affiliate | AffiliateType | The affiliate for which affiliate programs are searched |
  | sort_order | AffiliateProgramSortOrder | Sort order for the results |
  | offset | string | Offset of the first affiliate program to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of affiliate programs to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_affiliate_programs.html).
  """

  defstruct "@type": "searchAffiliatePrograms",
            "@extra": nil,
            affiliate: nil,
            sort_order: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.StopBusinessPoll do
  @moduledoc """
  Stops a poll sent on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.BusinessMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which the message with the poll was sent |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message containing the poll |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1stop_business_poll.html).
  """

  defstruct "@type": "stopBusinessPoll",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil
end

defmodule Sexy.TDL.Method.DeleteCommunity do
  @moduledoc """
  Deletes a community; requires owner privileges

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_community.html).
  """

  defstruct "@type": "deleteCommunity", "@extra": nil, community_id: nil
end

defmodule Sexy.TDL.Method.SearchChats do
  @moduledoc """
  Searches for the specified query in the title and username of already known chats. This is an offline method. Returns chats in the order seen in the main chat list

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for. If the query is empty, returns up to 50 recently found chats |
  | type_filter | SearchChatTypeFilter | Additional filter for the type of the chats to be returned; pass null to search for chats of all types |
  | limit | number | The maximum number of chats to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_chats.html).
  """

  defstruct "@type": "searchChats", "@extra": nil, query: nil, type_filter: nil, limit: nil
end

defmodule Sexy.TDL.Method.ReportSponsoredChat do
  @moduledoc """
  Reports a sponsored chat to Telegram moderators

  Answer: one of the group `Sexy.TDL.Object.ReportSponsoredResult`

  | Name | Type | Description |
  |------|------| ------------|
  | sponsored_chat_unique_id | number | Unique identifier of the sponsored chat |
  | option_id | bytes | Option identifier chosen by the user; leave empty for the initial request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_sponsored_chat.html).
  """

  defstruct "@type": "reportSponsoredChat",
            "@extra": nil,
            sponsored_chat_unique_id: nil,
            option_id: nil
end

defmodule Sexy.TDL.Method.GetGiftCollections do
  @moduledoc """
  Returns collections of gifts owned by the given user or chat

  Answer: `Sexy.TDL.Object.GiftCollections`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that received the gifts |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_collections.html).
  """

  defstruct "@type": "getGiftCollections", "@extra": nil, owner_id: nil
end

defmodule Sexy.TDL.Method.SetBotUpdatesStatus do
  @moduledoc """
  Informs the server about the number of pending bot updates if they haven't been processed for a long time; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | pending_update_count | number | The number of pending updates |
  | error_message | string | The last error message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_bot_updates_status.html).
  """

  defstruct "@type": "setBotUpdatesStatus",
            "@extra": nil,
            pending_update_count: nil,
            error_message: nil
end

defmodule Sexy.TDL.Method.CheckPhoneNumberCode do
  @moduledoc """
  Checks the authentication code and completes the request for which the code was sent if appropriate

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | code | string | Authentication code to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_phone_number_code.html).
  """

  defstruct "@type": "checkPhoneNumberCode", "@extra": nil, code: nil
end

defmodule Sexy.TDL.Method.ResendMessages do
  @moduledoc """
  Resends messages that failed to send. Can be called only for messages for which messageSendingStateFailed.can_retry is true and after the time specified in messageSendingStateFailed.retry_after has passed. If a message is re-sent, the corresponding message that failed to send is deleted. Returns the sent messages in the same order as the message identifiers passed in message_ids. If a message can't be re-sent, null will be returned instead of the message

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which to send messages |
  | message_ids | number[] | Identifiers of the messages to resend. Message identifiers must be in a strictly increasing order |
  | quote | inputTextQuote | New manually chosen quote from the message to be replied to; pass null if none. Ignored if more than one message is re-sent, or if messageSendingStateFailed.need_another_reply_quote == false |
  | paid_message_star_count | number | The number of Telegram Stars the user agreed to pay to send the messages. Ignored if messageSendingStateFailed.required_paid_message_star_count == 0 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1resend_messages.html).
  """

  defstruct "@type": "resendMessages",
            "@extra": nil,
            chat_id: nil,
            message_ids: nil,
            quote: nil,
            paid_message_star_count: nil
end

defmodule Sexy.TDL.Method.AnswerWidgetQuery do
  @moduledoc """
  Sets the result of a widget query; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | widget_query_id | string | Identifier of the widget query |
  | data | string | Data to be returned to the widget |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_widget_query.html).
  """

  defstruct "@type": "answerWidgetQuery", "@extra": nil, widget_query_id: nil, data: nil
end

defmodule Sexy.TDL.Method.AnswerWebAppQuery do
  @moduledoc """
  Sets the result of interaction with a Web App and sends the corresponding message on behalf of the user to the chat from which the query originated; for bots only

  Answer: `Sexy.TDL.Object.InlineMessageId`

  | Name | Type | Description |
  |------|------| ------------|
  | web_app_query_id | string | Identifier of the Web App query |
  | result | InputInlineQueryResult | The result of the query |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_web_app_query.html).
  """

  defstruct "@type": "answerWebAppQuery", "@extra": nil, web_app_query_id: nil, result: nil
end

defmodule Sexy.TDL.Method.ProcessPushNotification do
  @moduledoc """
  Handles a push notification. Returns an error with code 406 if the push notification is not supported and a connection to the server is required to fetch new data. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | payload | string | JSON-encoded push notification payload with all fields sent by the server, and "google.sent_time" and "google.notification.sound" fields added |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_push_notification.html).
  """

  defstruct "@type": "processPushNotification", "@extra": nil, payload: nil
end

defmodule Sexy.TDL.Method.GetMessages do
  @moduledoc """
  Returns information about messages. If a message is not found, returns null at the corresponding position of the result

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat the messages belong to |
  | message_ids | number[] | Identifiers of the messages to get |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_messages.html).
  """

  defstruct "@type": "getMessages", "@extra": nil, chat_id: nil, message_ids: nil
end

defmodule Sexy.TDL.Method.GetFile do
  @moduledoc """
  Returns information about a file. This is an offline method

  Answer: `Sexy.TDL.Object.File`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file to get |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_file.html).
  """

  defstruct "@type": "getFile", "@extra": nil, file_id: nil
end

defmodule Sexy.TDL.Method.IsProfileAudio do
  @moduledoc """
  Checks whether a file is in the profile audio files of the current user. Returns a 404 error if it isn't

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the audio file to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1is_profile_audio.html).
  """

  defstruct "@type": "isProfileAudio", "@extra": nil, file_id: nil
end

defmodule Sexy.TDL.Method.JoinGroupCall do
  @moduledoc """
  Joins a regular group call that is not bound to a chat

  Answer: `Sexy.TDL.Object.GroupCallInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | input_group_call | InputGroupCall | The group call to join |
  | join_parameters | groupCallJoinParameters | Parameters to join the call |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1join_group_call.html).
  """

  defstruct "@type": "joinGroupCall", "@extra": nil, input_group_call: nil, join_parameters: nil
end

defmodule Sexy.TDL.Method.PreliminaryUploadFile do
  @moduledoc """
  Preliminarily uploads a file to the cloud before sending it in a message, which can be useful for uploading voice and video notes that are being recorded. In all other cases, there is no need to upload a file in advance. Updates updateFile will be used to notify about upload progress. The upload will not be completed until the file is sent in a message

  Answer: `Sexy.TDL.Object.File`

  | Name | Type | Description |
  |------|------| ------------|
  | file | InputFile | File to upload |
  | file_type | FileType | File type; pass null if unknown |
  | priority | number | Priority of the upload (1-32). The higher the priority, the earlier the file will be uploaded. If the priorities of two files are equal, then the first one for which preliminaryUploadFile was called will be uploaded first |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1preliminary_upload_file.html).
  """

  defstruct "@type": "preliminaryUploadFile",
            "@extra": nil,
            file: nil,
            file_type: nil,
            priority: nil
end

defmodule Sexy.TDL.Method.GetMessageProperties do
  @moduledoc """
  Returns properties of a message. This is an offline method

  Answer: `Sexy.TDL.Object.MessageProperties`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_properties.html).
  """

  defstruct "@type": "getMessageProperties", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.CanTransferOwnership do
  @moduledoc """
  Checks whether the current session can be used to transfer chat ownership to another user

  Answer: one of the group `Sexy.TDL.Object.CanTransferOwnershipResult`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1can_transfer_ownership.html).
  """

  defstruct "@type": "canTransferOwnership", "@extra": nil
end

defmodule Sexy.TDL.Method.GetCustomEmojiStickers do
  @moduledoc """
  Returns the list of custom emoji stickers by their identifiers. Stickers are returned in arbitrary order. Only found stickers are returned

  Answer: `Sexy.TDL.Object.Stickers`

  | Name | Type | Description |
  |------|------| ------------|
  | custom_emoji_ids | string[] | Identifiers of custom emoji stickers. At most 200 custom emoji stickers can be received simultaneously |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_custom_emoji_stickers.html).
  """

  defstruct "@type": "getCustomEmojiStickers", "@extra": nil, custom_emoji_ids: nil
end

defmodule Sexy.TDL.Method.RateSpeechRecognition do
  @moduledoc """
  Rates recognized speech in a video note or a voice note message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | is_good | bool | Pass true if the speech recognition is good |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1rate_speech_recognition.html).
  """

  defstruct "@type": "rateSpeechRecognition",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            is_good: nil
end

defmodule Sexy.TDL.Method.SetPinnedGifts do
  @moduledoc """
  Changes the list of pinned gifts on the current user's or the channel's profile page; requires can_post_messages administrator right in the channel chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that received the gifts |
  | received_gift_ids | string[] | New list of pinned gifts. All gifts must be upgraded and saved on the profile page first. There can be up to getOption("pinned_gift_count_max") pinned gifts |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_pinned_gifts.html).
  """

  defstruct "@type": "setPinnedGifts", "@extra": nil, owner_id: nil, received_gift_ids: nil
end

defmodule Sexy.TDL.Method.GetAttachmentMenuBot do
  @moduledoc """
  Returns information about a bot that can be added to the attachment or side menu

  Answer: `Sexy.TDL.Object.AttachmentMenuBot`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Bot's user identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_attachment_menu_bot.html).
  """

  defstruct "@type": "getAttachmentMenuBot", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.GetInternalLinkType do
  @moduledoc """
  Returns information about the type of internal link. Returns a 404 error if the link is not internal. Can be called before authorization

  Answer: one of the group `Sexy.TDL.Object.InternalLinkType`

  | Name | Type | Description |
  |------|------| ------------|
  | link | string | The link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_internal_link_type.html).
  """

  defstruct "@type": "getInternalLinkType", "@extra": nil, link: nil
end

defmodule Sexy.TDL.Method.ReadAllChatReactions do
  @moduledoc """
  Marks all reactions in a chat as read

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_all_chat_reactions.html).
  """

  defstruct "@type": "readAllChatReactions", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.EditInlineMessageText do
  @moduledoc """
  Edits the text of an inline text or game message sent via the bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_message_id | string | Inline message identifier |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | input_message_content | InputMessageContent | New text content of the message. Must be of the type inputMessageText or inputMessageRichMessage; file upload isn't supported |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_inline_message_text.html).
  """

  defstruct "@type": "editInlineMessageText",
            "@extra": nil,
            inline_message_id: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetLogStream do
  @moduledoc """
  Returns information about the currently used log stream for internal logging of TDLib. Can be called synchronously

  Answer: one of the group `Sexy.TDL.Object.LogStream`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_log_stream.html).
  """

  defstruct "@type": "getLogStream", "@extra": nil
end

defmodule Sexy.TDL.Method.GetDirectMessagesChatTopic do
  @moduledoc """
  Returns information about the topic in a channel direct messages chat administered by the current user

  Answer: `Sexy.TDL.Object.DirectMessagesChatTopic`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | topic_id | number | Identifier of the topic to get |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_direct_messages_chat_topic.html).
  """

  defstruct "@type": "getDirectMessagesChatTopic", "@extra": nil, chat_id: nil, topic_id: nil
end

defmodule Sexy.TDL.Method.GetDefaultEmojiStatuses do
  @moduledoc """
  Returns default emoji statuses for self status

  Answer: `Sexy.TDL.Object.EmojiStatusCustomEmojis`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_default_emoji_statuses.html).
  """

  defstruct "@type": "getDefaultEmojiStatuses", "@extra": nil
end

defmodule Sexy.TDL.Method.DeleteDirectMessagesChatTopicMessagesByDate do
  @moduledoc """
  Deletes all messages between the specified dates in the topic in a channel direct messages chat administered by the current user. Messages sent in the last 30 seconds will not be deleted

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | topic_id | number | Identifier of the topic whose messages will be deleted |
  | min_date | number | The minimum date of the messages to delete |
  | max_date | number | The maximum date of the messages to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_direct_messages_chat_topic_messages_by_date.html).
  """

  defstruct "@type": "deleteDirectMessagesChatTopicMessagesByDate",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            min_date: nil,
            max_date: nil
end

defmodule Sexy.TDL.Method.SetBusinessAccountGiftSettings do
  @moduledoc """
  Changes settings for gift receiving of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection |
  | settings | giftSettings | The new settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_account_gift_settings.html).
  """

  defstruct "@type": "setBusinessAccountGiftSettings",
            "@extra": nil,
            business_connection_id: nil,
            settings: nil
end

defmodule Sexy.TDL.Method.RemoveAllWebBrowserSettingsExceptions do
  @moduledoc """
  Removes special handling for the opening of all links

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_all_web_browser_settings_exceptions.html).
  """

  defstruct "@type": "removeAllWebBrowserSettingsExceptions", "@extra": nil
end

defmodule Sexy.TDL.Method.RemoveRecentHashtag do
  @moduledoc """
  Removes a hashtag from the list of recently used hashtags

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | hashtag | string | Hashtag to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_recent_hashtag.html).
  """

  defstruct "@type": "removeRecentHashtag", "@extra": nil, hashtag: nil
end

defmodule Sexy.TDL.Method.SetGroupCallParticipantVolumeLevel do
  @moduledoc """
  Changes the volume level of a participant of an active group call; not supported for live stories. If the current user can manage the group call or is the owner of the group call, then the participant's volume level will be changed for all users with the default volume level

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | participant_id | MessageSender | Participant identifier |
  | volume_level | number | New participant's volume level; 1-20000 in hundredths of a percent |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_group_call_participant_volume_level.html).
  """

  defstruct "@type": "setGroupCallParticipantVolumeLevel",
            "@extra": nil,
            group_call_id: nil,
            participant_id: nil,
            volume_level: nil
end

defmodule Sexy.TDL.Method.ReorderGiftCollections do
  @moduledoc """
  Changes the order of gift collections. If the collections are owned by a channel chat, then requires can_post_messages administrator right in the channel chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that owns the collection |
  | collection_ids | number[] | New order of gift collections |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_gift_collections.html).
  """

  defstruct "@type": "reorderGiftCollections", "@extra": nil, owner_id: nil, collection_ids: nil
end

defmodule Sexy.TDL.Method.DismissWebToken do
  @moduledoc """
  Dismisses a received web token without consumption; for official Telegram apps only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | token | string | The token to dismiss |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1dismiss_web_token.html).
  """

  defstruct "@type": "dismissWebToken", "@extra": nil, token: nil
end

defmodule Sexy.TDL.Method.ToggleChatHasProtectedContent do
  @moduledoc """
  Changes the ability of users to save, forward, or copy chat content. Requires owner privileges in basic groups, supergroups, and channels. Requires Telegram Premium to enable protected content in private chats. Not available in Saved Messages and private chats with bots or support accounts

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | has_protected_content | bool | New value of has_protected_content |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_has_protected_content.html).
  """

  defstruct "@type": "toggleChatHasProtectedContent",
            "@extra": nil,
            chat_id: nil,
            has_protected_content: nil
end

defmodule Sexy.TDL.Method.EditStoryCover do
  @moduledoc """
  Changes the cover of a video story. Can be called only if story.can_be_edited == true and the story isn't being edited now

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the story |
  | story_id | number | Identifier of the story to edit |
  | cover_frame_timestamp | double | New timestamp of the frame that will be used as the video thumbnail |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_story_cover.html).
  """

  defstruct "@type": "editStoryCover",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            cover_frame_timestamp: nil
end

defmodule Sexy.TDL.Method.AddBotMediaPreview do
  @moduledoc """
  Adds a new media preview to the beginning of the list of media previews of a bot. Returns the added preview after addition is completed server-side. The total number of previews must not exceed getOption("bot_media_preview_count_max") for the given language

  Answer: `Sexy.TDL.Object.BotMediaPreview`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot. The bot must be owned and must have the main Web App |
  | language_code | string | A two-letter ISO 639-1 language code for which the preview is added. If empty, then the preview will be shown to all users for whose languages there are no dedicated previews. If non-empty, then there must be an official language pack of the same name, which is returned by getLocalizationTargetInfo |
  | content | InputStoryContent | Content of the added preview |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_bot_media_preview.html).
  """

  defstruct "@type": "addBotMediaPreview",
            "@extra": nil,
            bot_user_id: nil,
            language_code: nil,
            content: nil
end

defmodule Sexy.TDL.Method.ChangeWebBrowserSettings do
  @moduledoc """
  Changes web browser settings

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | open_external_browser | bool | Pass true if links must be opened in an external browser by default |
  | display_close_button | bool | Pass true if a close button must be shown in the in-app browser; for the Android app only |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1change_web_browser_settings.html).
  """

  defstruct "@type": "changeWebBrowserSettings",
            "@extra": nil,
            open_external_browser: nil,
            display_close_button: nil
end

defmodule Sexy.TDL.Method.GetBusinessAccountStarAmount do
  @moduledoc """
  Returns the Telegram Star amount owned by a business account; for bots only

  Answer: `Sexy.TDL.Object.StarAmount`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_business_account_star_amount.html).
  """

  defstruct "@type": "getBusinessAccountStarAmount", "@extra": nil, business_connection_id: nil
end

defmodule Sexy.TDL.Method.GetPremiumInfoSticker do
  @moduledoc """
  Returns the sticker to be used as representation of the Telegram Premium subscription

  Answer: `Sexy.TDL.Object.Sticker`

  | Name | Type | Description |
  |------|------| ------------|
  | month_count | number | Number of months the Telegram Premium subscription will be active |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_premium_info_sticker.html).
  """

  defstruct "@type": "getPremiumInfoSticker", "@extra": nil, month_count: nil
end

defmodule Sexy.TDL.Method.GetApplicationDownloadLink do
  @moduledoc """
  Returns the link for downloading the official Telegram application to be used when the current user invites friends to Telegram

  Answer: `Sexy.TDL.Object.HttpUrl`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_application_download_link.html).
  """

  defstruct "@type": "getApplicationDownloadLink", "@extra": nil
end

defmodule Sexy.TDL.Method.ParseTextEntities do
  @moduledoc """
  Parses Bold, Italic, Underline, Strikethrough, Spoiler, CustomEmoji, BlockQuote, ExpandableBlockQuote, Code, Pre, PreCode, TextUrl, MentionName, and DateTime entities from a marked-up text. Can be called synchronously

  Answer: `Sexy.TDL.Object.FormattedText`

  | Name | Type | Description |
  |------|------| ------------|
  | text | string | The text to parse |
  | parse_mode | TextParseMode | Text parse mode |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1parse_text_entities.html).
  """

  defstruct "@type": "parseTextEntities", "@extra": nil, text: nil, parse_mode: nil
end

defmodule Sexy.TDL.Method.SendPhoneNumberCode do
  @moduledoc """
  Sends a code to the specified phone number. Aborts the previous phone number verification if there was one. On success, returns information about the sent code

  Answer: `Sexy.TDL.Object.AuthenticationCodeInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | phone_number | string | The phone number, in international format |
  | settings | phoneNumberAuthenticationSettings | Settings for the authentication of the user's phone number; pass null to use default settings |
  | type | PhoneNumberCodeType | Type of the request for which the code is sent |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_phone_number_code.html).
  """

  defstruct "@type": "sendPhoneNumberCode",
            "@extra": nil,
            phone_number: nil,
            settings: nil,
            type: nil
end

defmodule Sexy.TDL.Method.SetUserPersonalProfilePhoto do
  @moduledoc """
  Changes a personal profile photo of a contact user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | photo | InputChatPhoto | Profile photo to set; pass null to delete the photo; inputChatPhotoPrevious isn't supported in this function |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_user_personal_profile_photo.html).
  """

  defstruct "@type": "setUserPersonalProfilePhoto", "@extra": nil, user_id: nil, photo: nil
end

defmodule Sexy.TDL.Method.GetMapThumbnailFile do
  @moduledoc """
  Returns information about a file with a map thumbnail in PNG format. Only map thumbnail files with a size of less than 1 MB can be downloaded

  Answer: `Sexy.TDL.Object.File`

  | Name | Type | Description |
  |------|------| ------------|
  | location | location | Location of the map center |
  | zoom | number | Map zoom level; 13-20 |
  | width | number | Map width in pixels before applying scale; 16-1024 |
  | height | number | Map height in pixels before applying scale; 16-1024 |
  | scale | number | Map scale; 1-3 |
  | chat_id | number | Identifier of a chat in which the thumbnail will be shown. Use 0 if unknown |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_map_thumbnail_file.html).
  """

  defstruct "@type": "getMapThumbnailFile",
            "@extra": nil,
            location: nil,
            zoom: nil,
            width: nil,
            height: nil,
            scale: nil,
            chat_id: nil
end

defmodule Sexy.TDL.Method.HideSuggestedAction do
  @moduledoc """
  Hides a suggested action

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | action | SuggestedAction | Suggested action to hide |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1hide_suggested_action.html).
  """

  defstruct "@type": "hideSuggestedAction", "@extra": nil, action: nil
end

defmodule Sexy.TDL.Method.EditTextCompositionStyle do
  @moduledoc """
  Edits a custom text composition style that was created by the current user

  Answer: `Sexy.TDL.Object.TextCompositionStyle`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name of the style |
  | title | string | Title of the style; 1-getOption("text_composition_style_title_length_max") characters |
  | custom_emoji_id | string | Identifier of the custom emoji corresponding to the style |
  | prompt | string | Prompt that will be used for text composition; 1-getOption("text_composition_style_prompt_length_max") characters |
  | show_creator | bool | Pass true if the current user must be shown as the creator of the style |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_text_composition_style.html).
  """

  defstruct "@type": "editTextCompositionStyle",
            "@extra": nil,
            name: nil,
            title: nil,
            custom_emoji_id: nil,
            prompt: nil,
            show_creator: nil
end

defmodule Sexy.TDL.Method.CloseGiftAuction do
  @moduledoc """
  Informs TDLib that a gift auction was closed by the user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_id | string | Identifier of the gift whose auction was closed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1close_gift_auction.html).
  """

  defstruct "@type": "closeGiftAuction", "@extra": nil, gift_id: nil
end

defmodule Sexy.TDL.Method.LoadChatWelcomeMessages do
  @moduledoc """
  Loads welcome messages of a chat; requires can_send_welcome_messages administrator right in the chat. The loaded messages will be sent through updateChatWelcomeMessages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The identifier of the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_chat_welcome_messages.html).
  """

  defstruct "@type": "loadChatWelcomeMessages", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.DeletePollOption do
  @moduledoc """
  Deletes an option from a poll

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the poll belongs |
  | message_id | number | Identifier of the message containing the poll |
  | option_id | string | Unique identifier of the option. Use pollOptionProperties.can_be_deleted to check whether the option can be deleted by the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_poll_option.html).
  """

  defstruct "@type": "deletePollOption",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            option_id: nil
end

defmodule Sexy.TDL.Method.GetStakeDiceState do
  @moduledoc """
  Returns the current state of stake dice

  Answer: `Sexy.TDL.Object.StakeDiceState`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_stake_dice_state.html).
  """

  defstruct "@type": "getStakeDiceState", "@extra": nil
end

defmodule Sexy.TDL.Method.RequestAuthenticationPasswordRecovery do
  @moduledoc """
  Requests to send a 2-step verification password recovery code to an email address that was previously set up. Works only when the current authorization state is authorizationStateWaitPassword

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1request_authentication_password_recovery.html).
  """

  defstruct "@type": "requestAuthenticationPasswordRecovery", "@extra": nil
end

defmodule Sexy.TDL.Method.ToggleGroupCallIsMyVideoPaused do
  @moduledoc """
  Toggles whether the current user's video is paused

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | is_my_video_paused | bool | Pass true if the current user's video is paused |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_group_call_is_my_video_paused.html).
  """

  defstruct "@type": "toggleGroupCallIsMyVideoPaused",
            "@extra": nil,
            group_call_id: nil,
            is_my_video_paused: nil
end

defmodule Sexy.TDL.Method.ClearRecentlyFoundChats do
  @moduledoc """
  Clears the list of recently found chats

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clear_recently_found_chats.html).
  """

  defstruct "@type": "clearRecentlyFoundChats", "@extra": nil
end

defmodule Sexy.TDL.Method.EditBusinessChatLink do
  @moduledoc """
  Edits a business chat link of the current account. Requires a Telegram Business subscription. Returns the edited link

  Answer: `Sexy.TDL.Object.BusinessChatLink`

  | Name | Type | Description |
  |------|------| ------------|
  | link | string | The link to edit |
  | link_info | inputBusinessChatLink | New description of the link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_business_chat_link.html).
  """

  defstruct "@type": "editBusinessChatLink", "@extra": nil, link: nil, link_info: nil
end

defmodule Sexy.TDL.Method.GetContacts do
  @moduledoc """
  Returns all contacts of the user

  Answer: `Sexy.TDL.Object.Users`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_contacts.html).
  """

  defstruct "@type": "getContacts", "@extra": nil
end

defmodule Sexy.TDL.Method.GetDefaultBackgroundCustomEmojiStickers do
  @moduledoc """
  Returns the default list of custom emoji stickers for reply background

  Answer: `Sexy.TDL.Object.Stickers`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_default_background_custom_emoji_stickers.html).
  """

  defstruct "@type": "getDefaultBackgroundCustomEmojiStickers", "@extra": nil
end

defmodule Sexy.TDL.Method.CommitPendingLiveStoryReactions do
  @moduledoc """
  Applies all pending paid reactions in a live story group call

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1commit_pending_live_story_reactions.html).
  """

  defstruct "@type": "commitPendingLiveStoryReactions", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.ReportWebProxyCarrierError do
  @moduledoc """
  Reports that a web proxy carrier failed. TDLib closes the carrier and decides whether and when to request a new one. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | carrier_id | number | Identifier of the carrier |
  | error | WebProxyCarrierError | The error |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_web_proxy_carrier_error.html).
  """

  defstruct "@type": "reportWebProxyCarrierError", "@extra": nil, carrier_id: nil, error: nil
end

defmodule Sexy.TDL.Method.GetBusinessConnection do
  @moduledoc """
  Returns information about a business connection by its identifier; for bots only

  Answer: `Sexy.TDL.Object.BusinessConnection`

  | Name | Type | Description |
  |------|------| ------------|
  | connection_id | string | Identifier of the business connection to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_business_connection.html).
  """

  defstruct "@type": "getBusinessConnection", "@extra": nil, connection_id: nil
end

defmodule Sexy.TDL.Method.GetFileMimeType do
  @moduledoc """
  Returns the MIME type of a file, guessed by its extension. Returns an empty string on failure. Can be called synchronously

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | file_name | string | The name of the file or path to the file |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_file_mime_type.html).
  """

  defstruct "@type": "getFileMimeType", "@extra": nil, file_name: nil
end

defmodule Sexy.TDL.Method.EditMessageWidgetData do
  @moduledoc """
  Edits data of a widget sent by the bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the widget message |
  | edit_public_data | bool | Pass true to edit public data of the widget |
  | public_data | string | New public data of the widget; ignored if edit_public_data is false |
  | edit_chat_data | bool | Pass true to edit data of the widget that is specific to the chat |
  | chat_data | string | New data of the widget that is specific to the chat; ignored if edit_chat_data is false |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_message_widget_data.html).
  """

  defstruct "@type": "editMessageWidgetData",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            edit_public_data: nil,
            public_data: nil,
            edit_chat_data: nil,
            chat_data: nil
end

defmodule Sexy.TDL.Method.GetAutosaveSettings do
  @moduledoc """
  Returns autosave settings for the current user

  Answer: `Sexy.TDL.Object.AutosaveSettings`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_autosave_settings.html).
  """

  defstruct "@type": "getAutosaveSettings", "@extra": nil
end

defmodule Sexy.TDL.Method.GetTonConnectSessions do
  @moduledoc """
  Returns active TON Connect sessions; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.TonConnectSessions`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_connect_sessions.html).
  """

  defstruct "@type": "getTonConnectSessions", "@extra": nil
end

defmodule Sexy.TDL.Method.SetMenuButton do
  @moduledoc """
  Sets the menu button for the given user or for all users; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user or 0 to set the menu button for all users |
  | menu_button | botMenuButton | New menu button |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_menu_button.html).
  """

  defstruct "@type": "setMenuButton", "@extra": nil, user_id: nil, menu_button: nil
end

defmodule Sexy.TDL.Method.GetBusinessChatLinks do
  @moduledoc """
  Returns business chat links created for the current account

  Answer: `Sexy.TDL.Object.BusinessChatLinks`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_business_chat_links.html).
  """

  defstruct "@type": "getBusinessChatLinks", "@extra": nil
end

defmodule Sexy.TDL.Method.GetGiftMintingUrl do
  @moduledoc """
  Returns a URL for minting an upgraded gift as an NFT on the TON blockchain; requires owner privileges for gifts owned by a chat. The user must have a valid temporary password; see createTemporaryPassword

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | received_gift_id | string | Identifier of the gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_minting_url.html).
  """

  defstruct "@type": "getGiftMintingUrl", "@extra": nil, received_gift_id: nil
end

defmodule Sexy.TDL.Method.EditStoryMusic do
  @moduledoc """
  Changes the music attached to a story. Can be called only if story.can_be_edited == true and the story isn't being edited now

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the story |
  | story_id | number | Identifier of the story to edit |
  | music | inputAudio | The new music; pass null to remove music from the story. The music can be up to 60 seconds long |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_story_music.html).
  """

  defstruct "@type": "editStoryMusic",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            music: nil
end

defmodule Sexy.TDL.Method.ViewMessages do
  @moduledoc """
  Informs TDLib that messages are being viewed by the user. Sponsored messages must be marked as viewed only when the entire text of the message is shown on the screen (excluding the button). Many useful activities depend on whether the messages are currently being viewed or not (e.g., marking messages as read, incrementing a view counter, updating a view counter, removing deleted messages in supergroups and channels)

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_ids | number[] | The identifiers of the messages being viewed |
  | source | MessageSource | Source of the message view; pass null to guess the source based on the chat open state |
  | force_read | bool | Pass true to mark as read the specified messages even if the chat is closed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1view_messages.html).
  """

  defstruct "@type": "viewMessages",
            "@extra": nil,
            chat_id: nil,
            message_ids: nil,
            source: nil,
            force_read: nil
end

defmodule Sexy.TDL.Method.DeleteQuickReplyShortcut do
  @moduledoc """
  Deletes a quick reply shortcut

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_id | number | Unique identifier of the quick reply shortcut |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_quick_reply_shortcut.html).
  """

  defstruct "@type": "deleteQuickReplyShortcut", "@extra": nil, shortcut_id: nil
end

defmodule Sexy.TDL.Method.GetChatArchivedStories do
  @moduledoc """
  Returns the list of all stories posted by the given chat; requires can_edit_stories administrator right in the chat. The stories are returned in reverse chronological order (i.e., in order of decreasing story.id). For optimal performance, the number of returned stories is chosen by TDLib

  Answer: `Sexy.TDL.Object.Stories`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | from_story_id | number | Identifier of the story starting from which stories must be returned; use 0 to get results from the last story |
  | limit | number | The maximum number of stories to be returned. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_archived_stories.html).
  """

  defstruct "@type": "getChatArchivedStories",
            "@extra": nil,
            chat_id: nil,
            from_story_id: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetMessageImportConfirmationText do
  @moduledoc """
  Returns a confirmation text to be shown to the user before starting message import

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of a chat to which the messages will be imported. It must be an identifier of a private chat with a mutual contact or an identifier of a supergroup chat with can_change_info member right |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_import_confirmation_text.html).
  """

  defstruct "@type": "getMessageImportConfirmationText", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.DeleteLanguagePack do
  @moduledoc """
  Deletes all information about a language pack in the current localization target. The language pack that is currently in use (including the base language pack) or is being synchronized can't be deleted. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | language_pack_id | string | Identifier of the language pack to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_language_pack.html).
  """

  defstruct "@type": "deleteLanguagePack", "@extra": nil, language_pack_id: nil
end

defmodule Sexy.TDL.Method.EditForumTopic do
  @moduledoc """
  Edits the title and icon of a topic in a forum supergroup chat or a chat with a bot with topics; for supergroup chats, requires can_manage_topics administrator right unless the user is the creator of the topic

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | forum_topic_id | number | Forum topic identifier |
  | name | string | New name of the topic; 0-128 characters. If empty, the previous topic name is kept |
  | edit_icon_custom_emoji | bool | Pass true to edit the icon of the topic. The icon of the General topic can't be edited |
  | icon_custom_emoji_id | string | Identifier of the new custom emoji for the topic icon; pass 0 to remove the custom emoji. Ignored if edit_icon_custom_emoji is false. Telegram Premium users can use any custom emoji; other users can use only a custom emoji returned by getForumTopicDefaultIcons |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_forum_topic.html).
  """

  defstruct "@type": "editForumTopic",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil,
            name: nil,
            edit_icon_custom_emoji: nil,
            icon_custom_emoji_id: nil
end

defmodule Sexy.TDL.Method.GetChatMessageByDate do
  @moduledoc """
  Returns the last message sent in a chat no later than the specified date. Returns a 404 error if such a message doesn't exist

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | date | number | Point in time (Unix timestamp) relative to which to search for messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_message_by_date.html).
  """

  defstruct "@type": "getChatMessageByDate", "@extra": nil, chat_id: nil, date: nil
end

defmodule Sexy.TDL.Method.RemoveNotification do
  @moduledoc """
  Removes an active notification from the notification list. Needs to be called only if the notification is removed by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | notification_group_id | number | Identifier of the notification group to which the notification belongs |
  | notification_id | number | Identifier of the removed notification |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_notification.html).
  """

  defstruct "@type": "removeNotification",
            "@extra": nil,
            notification_group_id: nil,
            notification_id: nil
end

defmodule Sexy.TDL.Method.AllowUnpaidMessagesFromUser do
  @moduledoc """
  Allows the specified user to send unpaid private messages to the current user by adding a rule to userPrivacySettingAllowUnpaidMessages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |
  | refund_payments | bool | Pass true to refund the user previously paid messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1allow_unpaid_messages_from_user.html).
  """

  defstruct "@type": "allowUnpaidMessagesFromUser",
            "@extra": nil,
            user_id: nil,
            refund_payments: nil
end

defmodule Sexy.TDL.Method.RemoveCommunityChat do
  @moduledoc """
  Removes a chat from a community. Members of the chat who aren't members of other chats in the community will be removed from the community. Requires owner privileges in the supergroup or channel chat, or ownership of the bot for chats with bots, or can_edit_chat_list administrator right in the community

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | chat_id | number | Identifier of the chat to remove |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_community_chat.html).
  """

  defstruct "@type": "removeCommunityChat", "@extra": nil, community_id: nil, chat_id: nil
end

defmodule Sexy.TDL.Method.OpenChat do
  @moduledoc """
  Informs TDLib that the chat is opened by the user. Many useful activities depend on the chat being opened or closed (e.g., in supergroups and channels, all updates are received only for opened chats)

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1open_chat.html).
  """

  defstruct "@type": "openChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.AddLoginPasskey do
  @moduledoc """
  Adds a passkey allowed to be used for the login by the current user and returns the added passkey. Call getPasskeyParameters to get parameters for creating the passkey

  Answer: `Sexy.TDL.Object.Passkey`

  | Name | Type | Description |
  |------|------| ------------|
  | client_data | string | JSON-encoded client data |
  | attestation_object | bytes | Passkey attestation object |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_login_passkey.html).
  """

  defstruct "@type": "addLoginPasskey", "@extra": nil, client_data: nil, attestation_object: nil
end

defmodule Sexy.TDL.Method.GetChatBoostStatus do
  @moduledoc """
  Returns the current boost status for a supergroup or a channel chat

  Answer: `Sexy.TDL.Object.ChatBoostStatus`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_boost_status.html).
  """

  defstruct "@type": "getChatBoostStatus", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetConnectedAffiliatePrograms do
  @moduledoc """
  Returns affiliate programs that were connected to the given affiliate

  Answer: `Sexy.TDL.Object.ConnectedAffiliatePrograms`

  | Name | Type | Description |
  |------|------| ------------|
  | affiliate | AffiliateType | The affiliate to which the affiliate programs were connected |
  | offset | string | Offset of the first affiliate program to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of affiliate programs to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_connected_affiliate_programs.html).
  """

  defstruct "@type": "getConnectedAffiliatePrograms",
            "@extra": nil,
            affiliate: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.DeleteChatReplyMarkup do
  @moduledoc """
  Deletes the default reply markup from a chat. Must be called after a one-time keyboard or a replyMarkupForceReply reply markup has been used or dismissed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | The message identifier of the used keyboard |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat_reply_markup.html).
  """

  defstruct "@type": "deleteChatReplyMarkup", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.SearchFileDownloads do
  @moduledoc """
  Searches for files in the file download list or recently downloaded files from the list

  Answer: `Sexy.TDL.Object.FoundFileDownloads`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for; may be empty to return all downloaded files |
  | only_active | bool | Pass true to search only for active downloads, including paused |
  | only_completed | bool | Pass true to search only for completed downloads |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of files to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_file_downloads.html).
  """

  defstruct "@type": "searchFileDownloads",
            "@extra": nil,
            query: nil,
            only_active: nil,
            only_completed: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.DeleteAllCallMessages do
  @moduledoc """
  Deletes all call messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | revoke | bool | Pass true to delete the messages for all users |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_all_call_messages.html).
  """

  defstruct "@type": "deleteAllCallMessages", "@extra": nil, revoke: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupHasAutomaticTranslation do
  @moduledoc """
  Toggles whether messages are automatically translated in the channel chat; requires can_change_info administrator right in the channel. The chat must have at least chatBoostFeatures.min_automatic_translation_boost_level boost level to enable automatic translation

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | The identifier of the channel |
  | has_automatic_translation | bool | The new value of has_automatic_translation |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_has_automatic_translation.html).
  """

  defstruct "@type": "toggleSupergroupHasAutomaticTranslation",
            "@extra": nil,
            supergroup_id: nil,
            has_automatic_translation: nil
end

defmodule Sexy.TDL.Method.SendMessage do
  @moduledoc """
  Sends a message. Returns the sent message

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Target chat |
  | topic_id | MessageTopic | Topic in which the message will be sent; pass null if none |
  | reply_to | InputMessageReplyTo | Information about the message or story to be replied to; pass null if none |
  | options | messageSendOptions | Options to be used to send the message; pass null to use default options |
  | reply_markup | ReplyMarkup | Markup for replying to the message; pass null if none; for bots only |
  | input_message_content | InputMessageContent | The content of the message to be sent |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_message.html).
  """

  defstruct "@type": "sendMessage",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            reply_to: nil,
            options: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetGramRevenueStatistics do
  @moduledoc """
  Returns detailed TON Gram revenue statistics of the current user

  Answer: `Sexy.TDL.Object.GramRevenueStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | is_dark | bool | Pass true if a dark theme is used by the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gram_revenue_statistics.html).
  """

  defstruct "@type": "getGramRevenueStatistics", "@extra": nil, is_dark: nil
end

defmodule Sexy.TDL.Method.GetGiftsForCrafting do
  @moduledoc """
  Returns upgraded gifts of the current user that can be used to craft other gifts

  Answer: `Sexy.TDL.Object.GiftsForCrafting`

  | Name | Type | Description |
  |------|------| ------------|
  | regular_gift_id | string | Identifier of the regular gift that will be used for crafting |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of gifts to be returned; must be positive and can't be greater than 100. For optimal performance, the number of returned objects is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gifts_for_crafting.html).
  """

  defstruct "@type": "getGiftsForCrafting",
            "@extra": nil,
            regular_gift_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetCommunityAddChatRequests do
  @moduledoc """
  Returns pending requests to add chats to a community. Administrators of the community with can_edit_chat_list administrator right receive all requests; other users receive only requests sent by them

  Answer: `Sexy.TDL.Object.CommunityAddChatRequests`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of requests to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_community_add_chat_requests.html).
  """

  defstruct "@type": "getCommunityAddChatRequests",
            "@extra": nil,
            community_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ConfirmQrCodeAuthentication do
  @moduledoc """
  Confirms QR code authentication on another device. Returns the created session on success

  Answer: `Sexy.TDL.Object.Session`

  | Name | Type | Description |
  |------|------| ------------|
  | link | string | A link from a QR code. The link must be scanned by the in-app camera |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1confirm_qr_code_authentication.html).
  """

  defstruct "@type": "confirmQrCodeAuthentication", "@extra": nil, link: nil
end

defmodule Sexy.TDL.Method.SetChatPaidMessageStarCount do
  @moduledoc """
  Changes the Telegram Star amount that must be paid to send a message to a supergroup chat; requires can_restrict_members administrator right and supergroupFullInfo.can_enable_paid_messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the supergroup chat |
  | paid_message_star_count | number | The new number of Telegram Stars that must be paid for each message that is sent to the supergroup chat unless the sender is an administrator of the chat; 0-getOption("paid_message_star_count_max"). The supergroup will receive getOption("paid_message_earnings_per_mille") Telegram Stars for each 1000 Telegram Stars paid for message sending |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_paid_message_star_count.html).
  """

  defstruct "@type": "setChatPaidMessageStarCount",
            "@extra": nil,
            chat_id: nil,
            paid_message_star_count: nil
end

defmodule Sexy.TDL.Method.LoadTonWalletGaslessTransfersInfo do
  @moduledoc """
  Loads or reloads the current state of gasless transfers for the current user; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_ton_wallet_gasless_transfers_info.html).
  """

  defstruct "@type": "loadTonWalletGaslessTransfersInfo", "@extra": nil
end

defmodule Sexy.TDL.Method.TestCallVectorIntObject do
  @moduledoc """
  Returns the received vector of objects containing a number; for testing only. This is an offline method. Can be called before authorization

  Answer: `Sexy.TDL.Object.TestVectorIntObject`

  | Name | Type | Description |
  |------|------| ------------|
  | x | testInt[] | Vector of objects to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_call_vector_int_object.html).
  """

  defstruct "@type": "testCallVectorIntObject", "@extra": nil, x: nil
end

defmodule Sexy.TDL.Method.ReportNewsfeedSponsoredMessage do
  @moduledoc """
  Reports a sponsored message from the newsfeed to Telegram moderators

  Answer: one of the group `Sexy.TDL.Object.ReportSponsoredResult`

  | Name | Type | Description |
  |------|------| ------------|
  | message_id | number | Identifier of the sponsored message |
  | option_id | bytes | Option identifier chosen by the user; leave empty for the initial request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_newsfeed_sponsored_message.html).
  """

  defstruct "@type": "reportNewsfeedSponsoredMessage",
            "@extra": nil,
            message_id: nil,
            option_id: nil
end

defmodule Sexy.TDL.Method.ReadAllForumTopicMentions do
  @moduledoc """
  Marks all mentions in a topic in a forum supergroup chat as read

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_id | number | Identifier of the forum topic in which mentions are marked as read |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_all_forum_topic_mentions.html).
  """

  defstruct "@type": "readAllForumTopicMentions", "@extra": nil, chat_id: nil, forum_topic_id: nil
end

defmodule Sexy.TDL.Method.ImportMessages do
  @moduledoc """
  Imports messages exported from another application

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of a chat to which the messages will be imported. It must be an identifier of a private chat with a mutual contact or an identifier of a supergroup chat with can_change_info member right |
  | message_file | InputFile | File with messages to import. Only inputFileLocal and inputFileGenerated are supported. The file must not be previously uploaded |
  | attached_files | InputFile[] | Files used in the imported messages. Only inputFileLocal and inputFileGenerated are supported. The files must not be previously uploaded |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1import_messages.html).
  """

  defstruct "@type": "importMessages",
            "@extra": nil,
            chat_id: nil,
            message_file: nil,
            attached_files: nil
end

defmodule Sexy.TDL.Method.ProcessChatJoinRequests do
  @moduledoc """
  Handles all pending join requests for a given link in a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | invite_link | string | Invite link for which to process join requests. If empty, all join requests will be processed. Requires administrator privileges and can_invite_users right in the chat for own links and owner privileges for other links |
  | approve | bool | Pass true to approve all requests; pass false to decline them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_chat_join_requests.html).
  """

  defstruct "@type": "processChatJoinRequests",
            "@extra": nil,
            chat_id: nil,
            invite_link: nil,
            approve: nil
end

defmodule Sexy.TDL.Method.SetCustomLanguagePackString do
  @moduledoc """
  Adds, edits, or deletes a string in a custom local language pack. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | language_pack_id | string | Identifier of a previously added custom local language pack in the current localization target |
  | new_string | languagePackString | New language pack string |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_custom_language_pack_string.html).
  """

  defstruct "@type": "setCustomLanguagePackString",
            "@extra": nil,
            language_pack_id: nil,
            new_string: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupHasHiddenMembers do
  @moduledoc """
  Toggles whether non-administrators can receive only administrators and bots using getSupergroupMembers or searchChatMembers. Can be called only if supergroupFullInfo.can_hide_members == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup |
  | has_hidden_members | bool | New value of has_hidden_members |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_has_hidden_members.html).
  """

  defstruct "@type": "toggleSupergroupHasHiddenMembers",
            "@extra": nil,
            supergroup_id: nil,
            has_hidden_members: nil
end

defmodule Sexy.TDL.Method.GetChatJoinRequests do
  @moduledoc """
  Returns pending join requests in a chat

  Answer: `Sexy.TDL.Object.ChatJoinRequests`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | invite_link | string | Invite link for which to return join requests. If empty, all join requests will be returned. Requires administrator privileges and can_invite_users right in the chat for own links and owner privileges for other links |
  | query | string | A query to search for in the first names, last names, and usernames of the users to return |
  | offset_request | chatJoinRequest | A chat join request from which to return next requests; pass null to get results from the beginning |
  | limit | number | The maximum number of requests to join the chat to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_join_requests.html).
  """

  defstruct "@type": "getChatJoinRequests",
            "@extra": nil,
            chat_id: nil,
            invite_link: nil,
            query: nil,
            offset_request: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetPaymentReceipt do
  @moduledoc """
  Returns information about a successful payment

  Answer: `Sexy.TDL.Object.PaymentReceipt`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the messagePaymentSuccessful message |
  | message_id | number | Message identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_payment_receipt.html).
  """

  defstruct "@type": "getPaymentReceipt", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.SetCloseFriends do
  @moduledoc """
  Changes the list of close friends of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_ids | number[] | User identifiers of close friends; the users must be contacts of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_close_friends.html).
  """

  defstruct "@type": "setCloseFriends", "@extra": nil, user_ids: nil
end

defmodule Sexy.TDL.Method.DisplayUpgradedGift do
  @moduledoc """
  Shows an upgraded gift from the TON wallet of the current user on a profile page or hides it from all profile pages; the gift remains in the wallet

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the current user or a channel chat owned by the current user on whose profile page the gift will be shown; pass null to hide the gift from all profile pages |
  | name | string | Unique name of the upgraded gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1display_upgraded_gift.html).
  """

  defstruct "@type": "displayUpgradedGift", "@extra": nil, owner_id: nil, name: nil
end

defmodule Sexy.TDL.Method.SendRichMessageDraft do
  @moduledoc """
  Sends a draft for a rich message being generated; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_id | number | The identifier of the forum topic in which the message will be sent; pass 0 if none |
  | draft_id | string | Unique identifier of the draft |
  | can_stop | bool | Pass true to show the user a button to stop further drafts |
  | keep_on_stop | bool | Pass true to keep the current draft when the user stops further generation |
  | message | inputRichMessage | Draft of the message; file upload isn't supported |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_rich_message_draft.html).
  """

  defstruct "@type": "sendRichMessageDraft",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil,
            draft_id: nil,
            can_stop: nil,
            keep_on_stop: nil,
            message: nil
end

defmodule Sexy.TDL.Method.GetPremiumState do
  @moduledoc """
  Returns the state of the Telegram Premium subscription and promotion videos for Premium features

  Answer: `Sexy.TDL.Object.PremiumState`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_premium_state.html).
  """

  defstruct "@type": "getPremiumState", "@extra": nil
end

defmodule Sexy.TDL.Method.DeleteBotSecondaryUsername do
  @moduledoc """
  Removes a secondary username from a bot. Can be called only if userTypeBot.can_be_edited == true and the bot has a secondary username

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_bot_secondary_username.html).
  """

  defstruct "@type": "deleteBotSecondaryUsername", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.GetDefaultProfilePhotoCustomEmojiStickers do
  @moduledoc """
  Returns the default list of custom emoji stickers for placing on a profile photo

  Answer: `Sexy.TDL.Object.Stickers`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_default_profile_photo_custom_emoji_stickers.html).
  """

  defstruct "@type": "getDefaultProfilePhotoCustomEmojiStickers", "@extra": nil
end

defmodule Sexy.TDL.Method.GetNewChatPrivacySettings do
  @moduledoc """
  Returns privacy settings for new chat creation

  Answer: `Sexy.TDL.Object.NewChatPrivacySettings`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_new_chat_privacy_settings.html).
  """

  defstruct "@type": "getNewChatPrivacySettings", "@extra": nil
end

defmodule Sexy.TDL.Method.GetEmojiCategories do
  @moduledoc """
  Returns available emoji categories

  Answer: `Sexy.TDL.Object.EmojiCategories`

  | Name | Type | Description |
  |------|------| ------------|
  | type | EmojiCategoryType | Type of emoji categories to return; pass null to get default emoji categories |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_emoji_categories.html).
  """

  defstruct "@type": "getEmojiCategories", "@extra": nil, type: nil
end

defmodule Sexy.TDL.Method.GetThemedChatEmojiStatuses do
  @moduledoc """
  Returns up to 8 emoji statuses that must be shown in the emoji status list for chats

  Answer: `Sexy.TDL.Object.EmojiStatusCustomEmojis`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_themed_chat_emoji_statuses.html).
  """

  defstruct "@type": "getThemedChatEmojiStatuses", "@extra": nil
end

defmodule Sexy.TDL.Method.SearchRecommendedNewsfeed do
  @moduledoc """
  Returns recommended messages from channels for the newsfeed that are relevant to a query. Can be used only if getOption("is_newsfeed_available"). If getOption("need_premium_for_newsfeed"), then the method can be used only by Telegram Premium users

  Answer: `Sexy.TDL.Object.NewsfeedRecommendations`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for; must be non-empty |
  | limit | number | The maximum number of messages to be returned; 1-200 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_recommended_newsfeed.html).
  """

  defstruct "@type": "searchRecommendedNewsfeed", "@extra": nil, query: nil, limit: nil
end

defmodule Sexy.TDL.Method.EditMessageReplyMarkup do
  @moduledoc """
  Edits the message reply markup; for bots only. Returns the edited message after the edit is completed on the server side

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message. Use messageProperties.can_be_edited to check whether the message can be edited |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_message_reply_markup.html).
  """

  defstruct "@type": "editMessageReplyMarkup",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil
end

defmodule Sexy.TDL.Method.GetBotProfileWidgetPublicData do
  @moduledoc """
  Returns the current public data of the profile widget of a bot. Must be called only if the widget is visible on the screen and asked to poll its public data

  Answer: `Sexy.TDL.Object.WidgetPublicData`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_profile_widget_public_data.html).
  """

  defstruct "@type": "getBotProfileWidgetPublicData", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.EditChatWelcomeMessage do
  @moduledoc """
  Edits a welcome message of a chat; requires can_send_welcome_messages administrator right in the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The identifier of the chat |
  | welcome_message_id | number | The identifier of the welcome message |
  | input_message_content | InputMessageContent | New content of the message. Must be one of the following types: inputMessageText, inputMessageAnimation, inputMessageAudio, inputMessageDocument, inputMessagePhoto, inputMessageRichMessage, inputMessageSticker, inputMessageVideo, inputMessageVideoNote, or inputMessageVoiceNote |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_chat_welcome_message.html).
  """

  defstruct "@type": "editChatWelcomeMessage",
            "@extra": nil,
            chat_id: nil,
            welcome_message_id: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetChatPostedToChatPageStories do
  @moduledoc """
  Returns the list of stories that were posted by the given chat to its chat page. If from_story_id == 0, then pinned stories are returned first. Then, stories are returned in reverse chronological order (i.e., in order of decreasing story.id). For optimal performance, the number of returned stories is chosen by TDLib

  Answer: `Sexy.TDL.Object.Stories`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | from_story_id | number | Identifier of the story starting from which stories must be returned; use 0 to get results from pinned and the newest story |
  | limit | number | The maximum number of stories to be returned. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_posted_to_chat_page_stories.html).
  """

  defstruct "@type": "getChatPostedToChatPageStories",
            "@extra": nil,
            chat_id: nil,
            from_story_id: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ToggleGiftIsSaved do
  @moduledoc """
  Toggles whether a gift is shown on the current user's or the channel's profile page; requires can_post_messages administrator right in the channel chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | received_gift_id | string | Identifier of the gift |
  | is_saved | bool | Pass true to display the gift on the user's or the channel's profile page; pass false to remove it from the profile page |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_gift_is_saved.html).
  """

  defstruct "@type": "toggleGiftIsSaved", "@extra": nil, received_gift_id: nil, is_saved: nil
end

defmodule Sexy.TDL.Method.SetDefaultBackground do
  @moduledoc """
  Sets the default background for chats; adds the background to the list of installed backgrounds

  Answer: `Sexy.TDL.Object.Background`

  | Name | Type | Description |
  |------|------| ------------|
  | background | InputBackground | The input background to use; pass null to create a new filled background |
  | type | BackgroundType | Background type; pass null to use the default type of the remote background; backgroundTypeChatTheme isn't supported |
  | for_dark_theme | bool | Pass true if the background is set for a dark theme |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_default_background.html).
  """

  defstruct "@type": "setDefaultBackground",
            "@extra": nil,
            background: nil,
            type: nil,
            for_dark_theme: nil
end

defmodule Sexy.TDL.Method.SetDefaultMessageAutoDeleteTime do
  @moduledoc """
  Changes the default message auto-delete time for new chats

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | message_auto_delete_time | messageAutoDeleteTime | New default message auto-delete time; must be from 0 up to 365 * 86400 and be divisible by 86400. If 0, then messages aren't deleted automatically |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_default_message_auto_delete_time.html).
  """

  defstruct "@type": "setDefaultMessageAutoDeleteTime",
            "@extra": nil,
            message_auto_delete_time: nil
end

defmodule Sexy.TDL.Method.SendResoldGift do
  @moduledoc """
  Sends an upgraded gift that is available for resale to another user or channel chat; gifts already owned by the current user must be transferred using transferGift and can't be passed to the method. Gifts for which upgradedGift.uses_on_chain_resale is true must be bought using getGiftOnChainPurchaseTransaction

  Answer: one of the group `Sexy.TDL.Object.GiftResaleResult`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_name | string | Name of the upgraded gift to send |
  | owner_id | MessageSender | Identifier of the user or the channel chat that will receive the gift |
  | price | GiftResalePrice | The price that the user agreed to pay for the gift |
  | text | formattedText | Text to show along with the gift; 0-getOption("gift_text_length_max") characters. Only Bold, Italic, Underline, Strikethrough, Spoiler, CustomEmoji, and DateTime entities are allowed. Must be empty if the receiver enabled paid messages and the price of the gift is less than the price of a paid message to the user |
  | is_private | bool | Pass true to show the gift text and sender only to the gift receiver; otherwise, everyone will be able to see them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_resold_gift.html).
  """

  defstruct "@type": "sendResoldGift",
            "@extra": nil,
            gift_name: nil,
            owner_id: nil,
            price: nil,
            text: nil,
            is_private: nil
end

defmodule Sexy.TDL.Method.SearchChatAffiliateProgram do
  @moduledoc """
  Searches for a chat with an affiliate program. Returns the chat if found and the program is active

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | username | string | Username of the chat |
  | referrer | string | The referrer from an internalLinkTypeChatAffiliateProgram link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_chat_affiliate_program.html).
  """

  defstruct "@type": "searchChatAffiliateProgram", "@extra": nil, username: nil, referrer: nil
end

defmodule Sexy.TDL.Method.SendBusinessMessageAlbum do
  @moduledoc """
  Sends 2-10 messages grouped together into an album on behalf of a business account; for bots only. Currently, only audio, document, photo, and video messages can be grouped into an album. Documents and audio files can only be grouped in an album with messages of the same type. Returns the sent messages

  Answer: `Sexy.TDL.Object.BusinessMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request |
  | chat_id | number | Target chat |
  | reply_to | InputMessageReplyTo | Information about the message to be replied to; pass null if none |
  | disable_notification | bool | Pass true to disable notification for the message |
  | protect_content | bool | Pass true if the content of the message must be protected from forwarding and saving |
  | effect_id | string | Identifier of the effect to apply to the message |
  | input_message_contents | InputMessageContent[] | Contents of messages to be sent. At most 10 messages can be added to an album. All messages must have the same value of show_caption_above_media |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_business_message_album.html).
  """

  defstruct "@type": "sendBusinessMessageAlbum",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            reply_to: nil,
            disable_notification: nil,
            protect_content: nil,
            effect_id: nil,
            input_message_contents: nil
end

defmodule Sexy.TDL.Method.GetBusinessChatLinkInfo do
  @moduledoc """
  Returns information about a business chat link

  Answer: `Sexy.TDL.Object.BusinessChatLinkInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | link_name | string | Name of the link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_business_chat_link_info.html).
  """

  defstruct "@type": "getBusinessChatLinkInfo", "@extra": nil, link_name: nil
end

defmodule Sexy.TDL.Method.GetCustomEmojiReactionAnimations do
  @moduledoc """
  Returns TGS stickers with generic animations for custom emoji reactions

  Answer: `Sexy.TDL.Object.Stickers`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_custom_emoji_reaction_animations.html).
  """

  defstruct "@type": "getCustomEmojiReactionAnimations", "@extra": nil
end

defmodule Sexy.TDL.Method.ResetPassword do
  @moduledoc """
  Removes the 2-step verification password without the previous password and access to the recovery email address. The password can't be reset immediately and the request needs to be repeated after the specified time

  Answer: one of the group `Sexy.TDL.Object.ResetPasswordResult`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reset_password.html).
  """

  defstruct "@type": "resetPassword", "@extra": nil
end

defmodule Sexy.TDL.Method.BlockMessageSenderFromReplies do
  @moduledoc """
  Blocks the original sender of a message in the Replies chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | message_id | number | The identifier of an incoming message in the Replies chat |
  | delete_message | bool | Pass true to delete the message |
  | delete_all_messages | bool | Pass true to delete all messages from the same sender |
  | report_spam | bool | Pass true to report the sender to the Telegram moderators |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1block_message_sender_from_replies.html).
  """

  defstruct "@type": "blockMessageSenderFromReplies",
            "@extra": nil,
            message_id: nil,
            delete_message: nil,
            delete_all_messages: nil,
            report_spam: nil
end

defmodule Sexy.TDL.Method.SetCommunityMemberAdministratorRights do
  @moduledoc """
  Changes administrator rights of a user in a community; requires can_promote_members administrator right in the community

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | user_id | number | Identifier of the user |
  | rights | communityAdministratorRights | New administrator rights of the user; pass null or rights with all fields set to false to demote the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_community_member_administrator_rights.html).
  """

  defstruct "@type": "setCommunityMemberAdministratorRights",
            "@extra": nil,
            community_id: nil,
            user_id: nil,
            rights: nil
end

defmodule Sexy.TDL.Method.DropGiftOriginalDetails do
  @moduledoc """
  Drops the original details for an upgraded gift

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | received_gift_id | string | Identifier of the gift |
  | star_count | number | The Telegram Star amount that must be paid for the operation |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1drop_gift_original_details.html).
  """

  defstruct "@type": "dropGiftOriginalDetails",
            "@extra": nil,
            received_gift_id: nil,
            star_count: nil
end

defmodule Sexy.TDL.Method.SetTonConnectSessionWalletClientId do
  @moduledoc """
  Sets wallet_client_id for a pending TON Connect session. Then, sendTonConnectSessionConnectResult must be used to accept or reject the session. If the session was created for an OAuth request, then acceptOauthRequest must be used instead

  Answer: `Sexy.TDL.Object.TonConnectChallenge`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Unique identifier of the session |
  | wallet_client_id | string | Hex-encoded public X25519 key of the current user's application calculated from the TON wallet private key and session parameters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_ton_connect_session_wallet_client_id.html).
  """

  defstruct "@type": "setTonConnectSessionWalletClientId",
            "@extra": nil,
            session_id: nil,
            wallet_client_id: nil
end

defmodule Sexy.TDL.Method.GetNewsfeed do
  @moduledoc """
  Returns messages from the newsfeed in reverse chronological order. The newsfeed contains messages from all channels joined by the current user, including the channels hidden from chat lists, or only from the channels in a chat folder. Can be used only if getOption("is_newsfeed_available"). If getOption("need_premium_for_newsfeed"), then the method can be used only by Telegram Premium users

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Identifier of the chat folder from whose channels messages must be returned; pass 0 to get messages from all joined channels |
  | from_position | newsfeedPosition | Position of the message starting from which messages must be returned; pass null to get results from the newest message. Ignored if from_read_position is true |
  | from_read_position | bool | Pass true to get results starting from the position of the last read message |
  | offset | number | Specify 0 to get results from exactly the specified position or a negative number from -99 to -1 to get additionally -offset newer messages |
  | limit | number | The maximum number of messages to be returned; must be positive and can't be greater than 100. If the offset is negative, then the limit must be greater than or equal to -offset. For optimal performance, the number of returned messages is chosen by the server and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_newsfeed.html).
  """

  defstruct "@type": "getNewsfeed",
            "@extra": nil,
            chat_folder_id: nil,
            from_position: nil,
            from_read_position: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ClearImportedContacts do
  @moduledoc """
  Clears all imported contacts; the contact list remains unchanged

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clear_imported_contacts.html).
  """

  defstruct "@type": "clearImportedContacts", "@extra": nil
end

defmodule Sexy.TDL.Method.GetFileDownloadedPrefixSize do
  @moduledoc """
  Returns the size of the downloaded prefix of a file from a given offset, in bytes

  Answer: `Sexy.TDL.Object.FileDownloadedPrefixSize`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file |
  | offset | number | Offset from which the downloaded prefix size needs to be calculated |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_file_downloaded_prefix_size.html).
  """

  defstruct "@type": "getFileDownloadedPrefixSize", "@extra": nil, file_id: nil, offset: nil
end

defmodule Sexy.TDL.Method.CanBotSendMessages do
  @moduledoc """
  Checks whether the specified bot can send messages to the user. Returns a 404 error if it can't and the access can be granted by a call to allowBotToSendMessages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1can_bot_send_messages.html).
  """

  defstruct "@type": "canBotSendMessages", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.BanGroupCallParticipants do
  @moduledoc """
  Bans users from a group call not bound to a chat; requires groupCall.is_owned. Only the owner of the group call can invite the banned users back

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | user_ids | string[] | Identifiers of group call participants to ban; identifiers of unknown users from the update updateGroupCallParticipants can also be passed to the method |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1ban_group_call_participants.html).
  """

  defstruct "@type": "banGroupCallParticipants", "@extra": nil, group_call_id: nil, user_ids: nil
end

defmodule Sexy.TDL.Method.GetCommunityFullInfo do
  @moduledoc """
  Returns full information about a community

  Answer: `Sexy.TDL.Object.CommunityFullInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Community identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_community_full_info.html).
  """

  defstruct "@type": "getCommunityFullInfo", "@extra": nil, community_id: nil
end

defmodule Sexy.TDL.Method.AssignStoreTransaction do
  @moduledoc """
  Informs the server about an in-store purchase. For official applications only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | transaction | StoreTransaction | Information about the transaction |
  | purpose | StorePaymentPurpose | Transaction purpose |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1assign_store_transaction.html).
  """

  defstruct "@type": "assignStoreTransaction", "@extra": nil, transaction: nil, purpose: nil
end

defmodule Sexy.TDL.Method.CheckAuthenticationPasswordRecoveryCode do
  @moduledoc """
  Checks whether a 2-step verification password recovery code sent to an email address is valid. Works only when the current authorization state is authorizationStateWaitPassword

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | recovery_code | string | Recovery code to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_authentication_password_recovery_code.html).
  """

  defstruct "@type": "checkAuthenticationPasswordRecoveryCode", "@extra": nil, recovery_code: nil
end

defmodule Sexy.TDL.Method.CreateChatFolderInviteLink do
  @moduledoc """
  Creates a new invite link for a chat folder. A link can be created for a chat folder if it has only pinned and included chats

  Answer: `Sexy.TDL.Object.ChatFolderInviteLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |
  | name | string | Name of the link; 0-32 characters |
  | chat_ids | number[] | Identifiers of chats to be accessible by the invite link. Use getChatsForChatFolderInviteLink to get suitable chats. Basic groups will be automatically converted to supergroups before link creation |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_chat_folder_invite_link.html).
  """

  defstruct "@type": "createChatFolderInviteLink",
            "@extra": nil,
            chat_folder_id: nil,
            name: nil,
            chat_ids: nil
end

defmodule Sexy.TDL.Method.SetChatSlowModeDelay do
  @moduledoc """
  Changes the slow mode delay of a chat. Available only in supergroups; requires can_restrict_members administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | slow_mode_delay | number | New slow mode delay for the chat, in seconds; must be one of 0, 5, 10, 30, 60, 300, 900, or 3600 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_slow_mode_delay.html).
  """

  defstruct "@type": "setChatSlowModeDelay", "@extra": nil, chat_id: nil, slow_mode_delay: nil
end

defmodule Sexy.TDL.Method.SetChatEmojiStatus do
  @moduledoc """
  Changes the emoji status of a chat. Use chatBoostLevelFeatures.can_set_emoji_status to check whether an emoji status can be set. Requires can_change_info administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | emoji_status | emojiStatus | New emoji status; pass null to remove the emoji status |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_emoji_status.html).
  """

  defstruct "@type": "setChatEmojiStatus", "@extra": nil, chat_id: nil, emoji_status: nil
end

defmodule Sexy.TDL.Method.ComposeTextWithAi do
  @moduledoc """
  Changes text using an AI model; must not be used in secret chats. May return an error with a message "AICOMPOSE_FLOOD_PREMIUM" if Telegram Premium is required to send further requests

  Answer: `Sexy.TDL.Object.FormattedText`

  | Name | Type | Description |
  |------|------| ------------|
  | text | formattedText | The original text |
  | translate_to_language_code | string | Pass a language code to which the text will be translated; pass an empty string if translation isn't needed. See translateText.to_language_code for the list of supported values |
  | style_name | string | Name of the style of the resulting text; handle updateTextCompositionStyles to get the list of supported styles; pass an empty string to keep the current style of the text |
  | add_emojis | bool | Pass true to add emoji to the text |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1compose_text_with_ai.html).
  """

  defstruct "@type": "composeTextWithAi",
            "@extra": nil,
            text: nil,
            translate_to_language_code: nil,
            style_name: nil,
            add_emojis: nil
end

defmodule Sexy.TDL.Method.GetChatBoostLink do
  @moduledoc """
  Returns an HTTPS link to boost the specified supergroup or channel chat

  Answer: `Sexy.TDL.Object.ChatBoostLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_boost_link.html).
  """

  defstruct "@type": "getChatBoostLink", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.EditBusinessMessageText do
  @moduledoc """
  Edits the text of a text or game message sent on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.BusinessMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which the message was sent |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | input_message_content | InputMessageContent | New text content of the message. Must be of the type inputMessageText or inputMessageRichMessage |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_business_message_text.html).
  """

  defstruct "@type": "editBusinessMessageText",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.ProcessCommunityAddChatRequest do
  @moduledoc """
  Handles a pending request to add a chat to a community; requires can_edit_chat_list administrator right in the community

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | chat_id | number | Identifier of the chat from the request |
  | approve | bool | Pass true to approve the request and add the chat to the community; pass false to decline it. If the community already has the maximum number of chats, then approval fails with the error "COMMUNITY_PEERS_TOO_MUCH" |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_community_add_chat_request.html).
  """

  defstruct "@type": "processCommunityAddChatRequest",
            "@extra": nil,
            community_id: nil,
            chat_id: nil,
            approve: nil
end

defmodule Sexy.TDL.Method.EditMessageMedia do
  @moduledoc """
  Edits the media content of a message, including the message caption. If only the caption needs to be edited, use editMessageCaption instead. The type of message content in an album can't be changed with the exception of replacing a photo with a video or vice versa. Returns the edited message after the edit is completed on the server side

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message. Use messageProperties.can_edit_media to check whether the message can be edited |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none; for bots only |
  | input_message_content | InputMessageContent | New content of the message. Must be one of the following types: inputMessageAnimation, inputMessageAudio, inputMessageDocument, inputMessagePhoto, or inputMessageVideo |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_message_media.html).
  """

  defstruct "@type": "editMessageMedia",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetChatInviteLink do
  @moduledoc """
  Returns information about an invite link. Requires administrator privileges and can_invite_users right in the chat to get own links and owner privileges to get other links

  Answer: `Sexy.TDL.Object.ChatInviteLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | invite_link | string | Invite link to get |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_invite_link.html).
  """

  defstruct "@type": "getChatInviteLink", "@extra": nil, chat_id: nil, invite_link: nil
end

defmodule Sexy.TDL.Method.ToggleForumTopicIsPinned do
  @moduledoc """
  Changes the pinned state of a topic in a forum supergroup chat or a chat with a bot with topics; requires can_manage_topics administrator right in the supergroup. There can be up to getOption("pinned_forum_topic_count_max") pinned forum topics

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_id | number | Forum topic identifier |
  | is_pinned | bool | Pass true to pin the topic; pass false to unpin it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_forum_topic_is_pinned.html).
  """

  defstruct "@type": "toggleForumTopicIsPinned",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil,
            is_pinned: nil
end

defmodule Sexy.TDL.Method.GetForumTopicLink do
  @moduledoc """
  Returns an HTTPS link to a topic in a forum supergroup chat or a chat with a bot. This is an offline method

  Answer: `Sexy.TDL.Object.MessageLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | forum_topic_id | number | Forum topic identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_forum_topic_link.html).
  """

  defstruct "@type": "getForumTopicLink", "@extra": nil, chat_id: nil, forum_topic_id: nil
end

defmodule Sexy.TDL.Method.SetLoginEmailAddress do
  @moduledoc """
  Changes the login email address of the user. The email address can be changed only if the current user already has a login email and passwordState.login_email_address_pattern is non-empty, or the user received suggestedActionSetLoginEmailAddress and isLoginEmailAddressRequired succeeds. The change will not be applied until the new login email address is confirmed with checkLoginEmailAddressCode. To use Apple ID/Google ID instead of an email address, call checkLoginEmailAddressCode directly

  Answer: `Sexy.TDL.Object.EmailAddressAuthenticationCodeInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | new_login_email_address | string | New login email address |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_login_email_address.html).
  """

  defstruct "@type": "setLoginEmailAddress", "@extra": nil, new_login_email_address: nil
end

defmodule Sexy.TDL.Method.GetMessage do
  @moduledoc """
  Returns information about a message. Returns a 404 error if the message doesn't exist

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat the message belongs to |
  | message_id | number | Identifier of the message to get |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message.html).
  """

  defstruct "@type": "getMessage", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.ToggleChatIsHiddenFromChatLists do
  @moduledoc """
  Changes whether a channel chat is hidden from chat lists, so that its messages are shown only in the newsfeed. Can be used to join a channel to show it only in the newsfeed. Can be used only if getOption("is_newsfeed_available"). If getOption("need_premium_for_newsfeed"), then the method can be used only by Telegram Premium users

  Answer: one of the group `Sexy.TDL.Object.ChatJoinResult`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel |
  | is_hidden_from_chat_lists | bool | Pass true to hide the channel from chat lists; pass false to show it in chat lists |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_is_hidden_from_chat_lists.html).
  """

  defstruct "@type": "toggleChatIsHiddenFromChatLists",
            "@extra": nil,
            chat_id: nil,
            is_hidden_from_chat_lists: nil
end

defmodule Sexy.TDL.Method.EditMessageCaption do
  @moduledoc """
  Edits the message content caption. Returns the edited message after the edit is completed on the server side

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message. Use messageProperties.can_be_edited to check whether the message can be edited |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none; for bots only |
  | caption | formattedText | New message content caption; 0-getOption("message_caption_length_max") characters; pass null to remove the caption |
  | show_caption_above_media | bool | Pass true to show the caption above the media; otherwise, the caption will be shown below the media. May be true only for animation, photo, and video messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_message_caption.html).
  """

  defstruct "@type": "editMessageCaption",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            caption: nil,
            show_caption_above_media: nil
end

defmodule Sexy.TDL.Method.DeleteChatFolder do
  @moduledoc """
  Deletes an existing chat folder

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |
  | leave_chat_ids | number[] | Identifiers of the chats to leave. The chats must be pinned or always included in the folder |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat_folder.html).
  """

  defstruct "@type": "deleteChatFolder", "@extra": nil, chat_folder_id: nil, leave_chat_ids: nil
end

defmodule Sexy.TDL.Method.SetBotName do
  @moduledoc """
  Sets the name of a bot. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | language_code | string | A two-letter ISO 639-1 language code. If empty, the name will be shown to all users for whose languages there is no dedicated name |
  | name | string | New bot's name in the specified language; 0-64 characters; must be non-empty if the language code is empty |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_bot_name.html).
  """

  defstruct "@type": "setBotName", "@extra": nil, bot_user_id: nil, language_code: nil, name: nil
end

defmodule Sexy.TDL.Method.TestSquareInt do
  @moduledoc """
  Returns the squared received number; for testing only. This is an offline method. Can be called before authorization

  Answer: `Sexy.TDL.Object.TestInt`

  | Name | Type | Description |
  |------|------| ------------|
  | x | number | Number to square |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_square_int.html).
  """

  defstruct "@type": "testSquareInt", "@extra": nil, x: nil
end

defmodule Sexy.TDL.Method.SetInlineGameScore do
  @moduledoc """
  Updates the game score of the specified user in a game; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_message_id | string | Inline message identifier |
  | edit_message | bool | Pass true to edit the game message to include the current scoreboard |
  | user_id | number | User identifier |
  | score | number | The new score |
  | force | bool | Pass true to update the score even if it decreases. If the score is 0, the user will be deleted from the high score table |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_inline_game_score.html).
  """

  defstruct "@type": "setInlineGameScore",
            "@extra": nil,
            inline_message_id: nil,
            edit_message: nil,
            user_id: nil,
            score: nil,
            force: nil
end

defmodule Sexy.TDL.Method.GetChatRevenueWithdrawalUrl do
  @moduledoc """
  Returns a URL for chat revenue withdrawal; requires owner privileges in the channel chat or the bot. Currently, this method can be used only if getOption("can_withdraw_chat_revenue") for channels with supergroupFullInfo.can_get_revenue_statistics == true or bots with userFullInfo.bot_info.can_get_revenue_statistics == true

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | password | string | The 2-step verification password of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_revenue_withdrawal_url.html).
  """

  defstruct "@type": "getChatRevenueWithdrawalUrl", "@extra": nil, chat_id: nil, password: nil
end

defmodule Sexy.TDL.Method.SetTonWalletCardStickers do
  @moduledoc """
  Changes the list of stickers on the TON wallet card of the current user; can be used only if getOption("can_use_ton_wallet"). The whole list of stickers is replaced. The request can take up to 20 seconds to complete, so it must be called only on an explicit user action. Stickers are removed automatically if the corresponding NFT leaves the wallet or the wallet is replaced. Returns the updated card

  Answer: `Sexy.TDL.Object.TonWalletCard`

  | Name | Type | Description |
  |------|------| ------------|
  | stickers | inputTonWalletCardSticker[] | The new list of stickers; pass an empty list to remove all stickers. Up to 10 stickers can be added. Each NFT can be used only once |
  | background_nft_address | string | Address of the NFT from the new list of stickers, whose colors will be used for the card background; pass an empty string to use the default background. The NFT must correspond to an upgraded gift with can_be_ton_wallet_card_background == true |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_ton_wallet_card_stickers.html).
  """

  defstruct "@type": "setTonWalletCardStickers",
            "@extra": nil,
            stickers: nil,
            background_nft_address: nil
end

defmodule Sexy.TDL.Method.EndGroupCallRecording do
  @moduledoc """
  Ends recording of an active group call; for video chats only. Requires groupCall.can_be_managed right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1end_group_call_recording.html).
  """

  defstruct "@type": "endGroupCallRecording", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.GetPremiumGiftPaymentOptions do
  @moduledoc """
  Returns available options for gifting Telegram Premium to a user

  Answer: `Sexy.TDL.Object.PremiumGiftPaymentOptions`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_premium_gift_payment_options.html).
  """

  defstruct "@type": "getPremiumGiftPaymentOptions", "@extra": nil
end

defmodule Sexy.TDL.Method.GetChatMember do
  @moduledoc """
  Returns information about a single member of a chat

  Answer: `Sexy.TDL.Object.ChatMember`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | member_id | MessageSender | Member identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_member.html).
  """

  defstruct "@type": "getChatMember", "@extra": nil, chat_id: nil, member_id: nil
end

defmodule Sexy.TDL.Method.GetDatabaseStatistics do
  @moduledoc """
  Returns database statistics

  Answer: `Sexy.TDL.Object.DatabaseStatistics`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_database_statistics.html).
  """

  defstruct "@type": "getDatabaseStatistics", "@extra": nil
end

defmodule Sexy.TDL.Method.GetBusinessFeatures do
  @moduledoc """
  Returns information about features available to Business users

  Answer: `Sexy.TDL.Object.BusinessFeatures`

  | Name | Type | Description |
  |------|------| ------------|
  | source | BusinessFeature | Source of the request; pass null if the method is called from settings or some non-standard source |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_business_features.html).
  """

  defstruct "@type": "getBusinessFeatures", "@extra": nil, source: nil
end

defmodule Sexy.TDL.Method.CheckStickerSetName do
  @moduledoc """
  Checks whether a name can be used for a new sticker set

  Answer: one of the group `Sexy.TDL.Object.CheckStickerSetNameResult`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name to be checked |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_sticker_set_name.html).
  """

  defstruct "@type": "checkStickerSetName", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.SetCommunityName do
  @moduledoc """
  Changes the name of the given community; requires can_change_info administrator right in the community

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | name | string | New name of the community |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_community_name.html).
  """

  defstruct "@type": "setCommunityName", "@extra": nil, community_id: nil, name: nil
end

defmodule Sexy.TDL.Method.GetConnectedAffiliateProgram do
  @moduledoc """
  Returns an affiliate program that was connected to the given affiliate by the identifier of the bot that created the program

  Answer: `Sexy.TDL.Object.ConnectedAffiliateProgram`

  | Name | Type | Description |
  |------|------| ------------|
  | affiliate | AffiliateType | The affiliate to which the affiliate program is connected |
  | bot_user_id | number | Identifier of the bot that created the program |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_connected_affiliate_program.html).
  """

  defstruct "@type": "getConnectedAffiliateProgram",
            "@extra": nil,
            affiliate: nil,
            bot_user_id: nil
end

defmodule Sexy.TDL.Method.CreateNewStickerSet do
  @moduledoc """
  Creates a new sticker set. Returns the newly created sticker set

  Answer: `Sexy.TDL.Object.StickerSet`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Sticker set owner; ignored for regular users |
  | title | string | Sticker set title; 1-64 characters |
  | name | string | Sticker set name. Can contain only English letters, digits, and underscores. Must end with *"_by_<bot username>"* (*<bot_username>* is case-insensitive) for bots; 0-64 characters. If empty, then the name returned by getSuggestedStickerSetName will be used automatically |
  | sticker_type | StickerType | Type of the stickers in the set |
  | needs_repainting | bool | Pass true if stickers in the sticker set must be repainted; for custom emoji sticker sets only |
  | stickers | newSticker[] | List of stickers to be added to the set; 1-200 stickers for custom emoji sticker sets, and 1-120 stickers otherwise. For TGS stickers, uploadStickerFile must be used before the sticker is shown |
  | source | string | Source of the sticker set; may be empty if unknown |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_new_sticker_set.html).
  """

  defstruct "@type": "createNewStickerSet",
            "@extra": nil,
            user_id: nil,
            title: nil,
            name: nil,
            sticker_type: nil,
            needs_repainting: nil,
            stickers: nil,
            source: nil
end

defmodule Sexy.TDL.Method.GetTextEntities do
  @moduledoc """
  Returns all entities (mentions, hashtags, cashtags, bot commands, bank card numbers, TON blockchain addresses, URLs, and email addresses) found in the text. Can be called synchronously

  Answer: `Sexy.TDL.Object.TextEntities`

  | Name | Type | Description |
  |------|------| ------------|
  | text | string | The text in which to look for entities |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_text_entities.html).
  """

  defstruct "@type": "getTextEntities", "@extra": nil, text: nil
end

defmodule Sexy.TDL.Method.ClickAnimatedEmojiMessage do
  @moduledoc """
  Informs TDLib that a message with an animated emoji was clicked by the user. Returns a big animated sticker to be played or a 404 error if the usual animation needs to be played

  Answer: `Sexy.TDL.Object.Sticker`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the message |
  | message_id | number | Identifier of the clicked message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1click_animated_emoji_message.html).
  """

  defstruct "@type": "clickAnimatedEmojiMessage", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.DeleteTonWallet do
  @moduledoc """
  Deletes the current TON wallet of the user and creates a new one; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | Password of the current user; pass an empty string unless an error with a message "PASSWORD_MISSING" was received for a passwordless request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_ton_wallet.html).
  """

  defstruct "@type": "deleteTonWallet", "@extra": nil, password: nil
end

defmodule Sexy.TDL.Method.GetPremiumLimit do
  @moduledoc """
  Returns information about a limit increased for Premium users. Returns a 404 error if the limit is unknown

  Answer: `Sexy.TDL.Object.PremiumLimit`

  | Name | Type | Description |
  |------|------| ------------|
  | limit_type | PremiumLimitType | Type of the limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_premium_limit.html).
  """

  defstruct "@type": "getPremiumLimit", "@extra": nil, limit_type: nil
end

defmodule Sexy.TDL.Method.SetChatAvailableReactions do
  @moduledoc """
  Changes reactions available in a chat. Available in basic groups, supergroups, and channels. Requires can_change_info member right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | available_reactions | ChatAvailableReactions | Reactions available in the chat. All explicitly specified emoji reactions must be active. In channel chats, up to the chat's boost level custom emoji reactions can be explicitly specified |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_available_reactions.html).
  """

  defstruct "@type": "setChatAvailableReactions",
            "@extra": nil,
            chat_id: nil,
            available_reactions: nil
end

defmodule Sexy.TDL.Method.GetRecoveryEmailAddress do
  @moduledoc """
  Returns a 2-step verification recovery email address that was previously set up. This method can be used to verify a password provided by the user

  Answer: `Sexy.TDL.Object.RecoveryEmailAddress`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | The 2-step verification password for the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recovery_email_address.html).
  """

  defstruct "@type": "getRecoveryEmailAddress", "@extra": nil, password: nil
end

defmodule Sexy.TDL.Method.CheckAuthenticationBotToken do
  @moduledoc """
  Checks the authentication token of a bot to log in as a bot. Works only when the current authorization state is authorizationStateWaitPhoneNumber. Can be used instead of setAuthenticationPhoneNumber and checkAuthenticationCode to log in

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | token | string | The bot token |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_authentication_bot_token.html).
  """

  defstruct "@type": "checkAuthenticationBotToken", "@extra": nil, token: nil
end

defmodule Sexy.TDL.Method.AddChatWelcomeMessage do
  @moduledoc """
  Adds a message to the list of welcome messages of a chat; requires can_send_welcome_messages administrator right in the chat. There can be up to getOption("welcome_message_count_max") welcome messages in a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The identifier of the chat |
  | input_message_content | InputMessageContent | The content of the message to be sent. Must be one of the following types: inputMessageText, inputMessageAnimation, inputMessageAudio, inputMessageDocument, inputMessagePhoto, inputMessageRichMessage, inputMessageSticker, inputMessageVideo, inputMessageVideoNote, inputMessageVoiceNote, inputMessageLocation, inputMessageVenue, or inputMessageContact |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_chat_welcome_message.html).
  """

  defstruct "@type": "addChatWelcomeMessage",
            "@extra": nil,
            chat_id: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.DeclineGiftOnChainPurchaseOffer do
  @moduledoc """
  Declines an on-chain gift purchase offer received by the current user. The offer is declined and the buyer is refunded only after the offer is canceled on the TON blockchain

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | message_id | number | Identifier of the message messageUpgradedGiftOnChainPurchaseOffer with the offer in the chat 777000 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1decline_gift_on_chain_purchase_offer.html).
  """

  defstruct "@type": "declineGiftOnChainPurchaseOffer", "@extra": nil, message_id: nil
end

defmodule Sexy.TDL.Method.GetWebPageInstantView do
  @moduledoc """
  Returns an instant view version of a web page if available. This is an offline method if only_local is true. Returns a 404 error if the web page has no instant view page

  Answer: `Sexy.TDL.Object.WebPageInstantView`

  | Name | Type | Description |
  |------|------| ------------|
  | url | string | The web page URL |
  | only_local | bool | Pass true to get only locally available information without sending network requests |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_web_page_instant_view.html).
  """

  defstruct "@type": "getWebPageInstantView", "@extra": nil, url: nil, only_local: nil
end

defmodule Sexy.TDL.Method.GetAccountTtl do
  @moduledoc """
  Returns the period of inactivity after which the account of the current user will automatically be deleted

  Answer: `Sexy.TDL.Object.AccountTtl`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_account_ttl.html).
  """

  defstruct "@type": "getAccountTtl", "@extra": nil
end

defmodule Sexy.TDL.Method.OpenChatSimilarChat do
  @moduledoc """
  Informs TDLib that a chat was opened from the list of similar chats. The method is independent of the openChat and closeChat methods

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the original chat for which similar chats were requested |
  | opened_chat_id | number | Identifier of the opened chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1open_chat_similar_chat.html).
  """

  defstruct "@type": "openChatSimilarChat", "@extra": nil, chat_id: nil, opened_chat_id: nil
end

defmodule Sexy.TDL.Method.TransferChatOwnership do
  @moduledoc """
  Changes the owner of a chat; for basic groups, supergroups, and channel chats only; requires owner privileges in the chat. Use the method canTransferOwnership to check whether the ownership can be transferred from the current session

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | user_id | number | Identifier of the user to whom to transfer the ownership. The ownership can't be transferred to a bot or to a deleted user |
  | password | string | The 2-step verification password of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1transfer_chat_ownership.html).
  """

  defstruct "@type": "transferChatOwnership",
            "@extra": nil,
            chat_id: nil,
            user_id: nil,
            password: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupSignMessages do
  @moduledoc """
  Toggles whether the sender signature or a link to the account is added to sent messages in a channel; requires can_change_info member right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the channel |
  | sign_messages | bool | New value of sign_messages |
  | show_message_sender | bool | New value of show_message_sender |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_sign_messages.html).
  """

  defstruct "@type": "toggleSupergroupSignMessages",
            "@extra": nil,
            supergroup_id: nil,
            sign_messages: nil,
            show_message_sender: nil
end

defmodule Sexy.TDL.Method.ResetInstalledBackgrounds do
  @moduledoc """
  Resets the list of installed backgrounds to its default value

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reset_installed_backgrounds.html).
  """

  defstruct "@type": "resetInstalledBackgrounds", "@extra": nil
end

defmodule Sexy.TDL.Method.GetRecentStickers do
  @moduledoc """
  Returns a list of recently used stickers

  Answer: `Sexy.TDL.Object.Stickers`

  | Name | Type | Description |
  |------|------| ------------|
  | is_attached | bool | Pass true to return stickers and masks that were recently attached to photos or video files; pass false to return recently sent stickers |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recent_stickers.html).
  """

  defstruct "@type": "getRecentStickers", "@extra": nil, is_attached: nil
end

defmodule Sexy.TDL.Method.RemoveSavedNotificationSound do
  @moduledoc """
  Removes a notification sound from the list of saved notification sounds

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | notification_sound_id | string | Identifier of the notification sound |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_saved_notification_sound.html).
  """

  defstruct "@type": "removeSavedNotificationSound", "@extra": nil, notification_sound_id: nil
end

defmodule Sexy.TDL.Method.ProcessGiftPurchaseOffer do
  @moduledoc """
  Handles a pending gift purchase offer

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | message_id | number | Identifier of the message with the gift purchase offer |
  | accept | bool | Pass true to accept the request; pass false to reject it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_gift_purchase_offer.html).
  """

  defstruct "@type": "processGiftPurchaseOffer", "@extra": nil, message_id: nil, accept: nil
end

defmodule Sexy.TDL.Method.GetWidgetPublicData do
  @moduledoc """
  Returns the current public data of a widget. Must be called only if the widget is visible on the screen and asked to poll its public data

  Answer: `Sexy.TDL.Object.WidgetPublicData`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the message |
  | message_id | number | Identifier of the widget message. The message must not be scheduled |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_widget_public_data.html).
  """

  defstruct "@type": "getWidgetPublicData", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.GetStarSubscriptions do
  @moduledoc """
  Returns the list of Telegram Star subscriptions for the current user

  Answer: `Sexy.TDL.Object.StarSubscriptions`

  | Name | Type | Description |
  |------|------| ------------|
  | only_expiring | bool | Pass true to receive only expiring subscriptions for which there aren't enough Telegram Stars to extend |
  | offset | string | Offset of the first subscription to return as received from the previous request; use an empty string to get the first chunk of results |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_star_subscriptions.html).
  """

  defstruct "@type": "getStarSubscriptions", "@extra": nil, only_expiring: nil, offset: nil
end

defmodule Sexy.TDL.Method.EditEphemeralMessageCaption do
  @moduledoc """
  Edits the caption and reply markup of an ephemeral message sent by the bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | receiver_user_id | number | Identifier of the user who received the message |
  | ephemeral_message_id | number | Identifier of the ephemeral message |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | caption | formattedText | New message content caption; pass null to remove the caption; 0-getOption("message_caption_length_max") characters |
  | show_caption_above_media | bool | Pass true to show the caption above the media; otherwise, the caption will be shown below the media. May be true only for animation, photo, and video messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_ephemeral_message_caption.html).
  """

  defstruct "@type": "editEphemeralMessageCaption",
            "@extra": nil,
            chat_id: nil,
            receiver_user_id: nil,
            ephemeral_message_id: nil,
            reply_markup: nil,
            caption: nil,
            show_caption_above_media: nil
end

defmodule Sexy.TDL.Method.LoadQuickReplyShortcutMessages do
  @moduledoc """
  Loads quick reply messages that can be sent by a given quick reply shortcut. The loaded messages will be sent through updateQuickReplyShortcutMessages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_id | number | Unique identifier of the quick reply shortcut |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_quick_reply_shortcut_messages.html).
  """

  defstruct "@type": "loadQuickReplyShortcutMessages", "@extra": nil, shortcut_id: nil
end

defmodule Sexy.TDL.Method.GetUserSupportInfo do
  @moduledoc """
  Returns support information for the given user; for Telegram support only

  Answer: `Sexy.TDL.Object.UserSupportInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user_support_info.html).
  """

  defstruct "@type": "getUserSupportInfo", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.ReorderActiveUsernames do
  @moduledoc """
  Changes the order of active usernames of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | usernames | string[] | The new order of active usernames. All currently active usernames must be specified |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_active_usernames.html).
  """

  defstruct "@type": "reorderActiveUsernames", "@extra": nil, usernames: nil
end

defmodule Sexy.TDL.Method.SellGift do
  @moduledoc """
  Sells a gift for Telegram Stars. Use receivedGift.sell_star_count or messageGift.sell_star_count to check whether the gift is sellable. A gift can be sold if it is sellable and not more than getOption("gift_sell_period") seconds have passed since the gift was sent

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request; for bots only |
  | received_gift_id | string | Identifier of the gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1sell_gift.html).
  """

  defstruct "@type": "sellGift", "@extra": nil, business_connection_id: nil, received_gift_id: nil
end

defmodule Sexy.TDL.Method.ReplaceTonWallet do
  @moduledoc """
  Replaces the current TON wallet with another existing v6r2 wallet or changes the private key of the current TON wallet; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | Password of the current user; pass an empty string unless an error with a message "PASSWORD_MISSING" was received for a passwordless request |
  | anchor_public_key | bytes | Original public key of the new TON wallet |
  | proof | tonWalletOwnershipProof | Proof of ownership of the new private key of the TON wallet; use getTonWalletOwnershipProofChallenge to get a challenge for the proof |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1replace_ton_wallet.html).
  """

  defstruct "@type": "replaceTonWallet",
            "@extra": nil,
            password: nil,
            anchor_public_key: nil,
            proof: nil
end

defmodule Sexy.TDL.Method.GetOnRampProviders do
  @moduledoc """
  Returns available on-ramp providers

  Answer: `Sexy.TDL.Object.OnRampProviders`

  | Name | Type | Description |
  |------|------| ------------|
  | cryptocurrency | string | Pass a cryptocurrency to receive only providers that support it; pass an empty string to receive all providers |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_on_ramp_providers.html).
  """

  defstruct "@type": "getOnRampProviders", "@extra": nil, cryptocurrency: nil
end

defmodule Sexy.TDL.Method.SendTonWalletTransfer do
  @moduledoc """
  Sends TON Grams from the user's TON wallet; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.TonWalletTransferResult`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user who will receive the transfer; pass 0 if unknown |
  | address | string | Address on the TON blockchain of the transaction peer |
  | amount | string | The sent amount, in the smallest units of TON Grams |
  | comment | string | Comment added to the transaction |
  | is_comment_encrypted | bool | Pass true if the comment is encrypted and must be decrypted using the receiver's or sender's private key |
  | sending_id | number | Non-persistent identifier, which will be returned in the messageSendingStatePending object and can be used to match sent messages and corresponding updateNewMessage updates |
  | regular_transfer_data | bytes | Serialized data for a regular transfer request. The minimum allowed transfer amount is getOption("ton_wallet_transfer_amount_min") |
  | gasless_transfer_data | bytes | Serialized data for a gasless transfer request; pass an empty string to force a regular request. The minimum allowed transfer amount for a gasless transfer is getOption("ton_wallet_gasless_transfer_amount_min") |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_ton_wallet_transfer.html).
  """

  defstruct "@type": "sendTonWalletTransfer",
            "@extra": nil,
            user_id: nil,
            address: nil,
            amount: nil,
            comment: nil,
            is_comment_encrypted: nil,
            sending_id: nil,
            regular_transfer_data: nil,
            gasless_transfer_data: nil
end

defmodule Sexy.TDL.Method.GetEmojiSuggestionsUrl do
  @moduledoc """
  Returns an HTTP URL that can be used to automatically log in to the translation platform and suggest new emoji replacements. The URL will be valid for 30 seconds after generation

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | language_code | string | Language code for which the emoji replacements will be suggested |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_emoji_suggestions_url.html).
  """

  defstruct "@type": "getEmojiSuggestionsUrl", "@extra": nil, language_code: nil
end

defmodule Sexy.TDL.Method.GetStarTransactions do
  @moduledoc """
  Returns the list of Telegram Star transactions for the specified owner

  Answer: `Sexy.TDL.Object.StarTransactions`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the owner of the Telegram Stars; can be the identifier of the current user, an identifier of an owned bot, or an identifier of a supergroup or a channel chat with supergroupFullInfo.can_get_star_revenue_statistics == true |
  | subscription_id | string | If non-empty, only transactions related to the Star Subscription will be returned |
  | direction | TransactionDirection | Direction of the transactions to receive; pass null to get all transactions |
  | offset | string | Offset of the first transaction to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of transactions to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_star_transactions.html).
  """

  defstruct "@type": "getStarTransactions",
            "@extra": nil,
            owner_id: nil,
            subscription_id: nil,
            direction: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetCurrentState do
  @moduledoc """
  Returns all updates needed to restore the current TDLib state, i.e., all actual updateAuthorizationState/updateUser/updateNewChat and others. This is especially useful if TDLib is run in a separate process. Can be called before initialization

  Answer: `Sexy.TDL.Object.Updates`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_current_state.html).
  """

  defstruct "@type": "getCurrentState", "@extra": nil
end

defmodule Sexy.TDL.Method.SetChatLocation do
  @moduledoc """
  Changes the location of a chat. Use supergroupFullInfo.can_set_location to check whether the method can be used

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | location | chatLocation | New location for the chat; must be valid and not null |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_location.html).
  """

  defstruct "@type": "setChatLocation", "@extra": nil, chat_id: nil, location: nil
end

defmodule Sexy.TDL.Method.GetChatFolderDefaultIconName do
  @moduledoc """
  Returns the default icon name for a folder. Can be called synchronously

  Answer: `Sexy.TDL.Object.ChatFolderIcon`

  | Name | Type | Description |
  |------|------| ------------|
  | folder | chatFolder | Chat folder |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_folder_default_icon_name.html).
  """

  defstruct "@type": "getChatFolderDefaultIconName", "@extra": nil, folder: nil
end

defmodule Sexy.TDL.Method.GetChatInviteLinkMembers do
  @moduledoc """
  Returns chat members who joined a chat via an invite link. Requires administrator privileges and can_invite_users right in the chat for own links and owner privileges for other links

  Answer: `Sexy.TDL.Object.ChatInviteLinkMembers`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | invite_link | string | Invite link for which to return chat members |
  | only_with_expired_subscription | bool | Pass true if the link is a subscription link and only members with an expired subscription must be returned |
  | offset_member | chatInviteLinkMember | A chat member from which to return next chat members; pass null to get results from the beginning |
  | limit | number | The maximum number of chat members to return; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_invite_link_members.html).
  """

  defstruct "@type": "getChatInviteLinkMembers",
            "@extra": nil,
            chat_id: nil,
            invite_link: nil,
            only_with_expired_subscription: nil,
            offset_member: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.EditMessageText do
  @moduledoc """
  Edits the text of a message (or the text of a game message). Returns the edited message after the edit is completed on the server side

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message. Use messageProperties.can_be_edited to check whether the message can be edited |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none; for bots only |
  | input_message_content | InputMessageContent | New text content of the message. Must be of the type inputMessageText or inputMessageRichMessage |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_message_text.html).
  """

  defstruct "@type": "editMessageText",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.SetSupergroupCustomEmojiStickerSet do
  @moduledoc """
  Changes the custom emoji sticker set of a supergroup; requires can_change_info administrator right. The chat must have at least chatBoostFeatures.min_custom_emoji_sticker_set_boost_level boost level to set a custom emoji sticker set

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup |
  | custom_emoji_sticker_set_id | string | New value of the custom emoji sticker set identifier for the supergroup. Use 0 to remove the custom emoji sticker set in the supergroup |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_supergroup_custom_emoji_sticker_set.html).
  """

  defstruct "@type": "setSupergroupCustomEmojiStickerSet",
            "@extra": nil,
            supergroup_id: nil,
            custom_emoji_sticker_set_id: nil
end

defmodule Sexy.TDL.Method.GetStickers do
  @moduledoc """
  Returns stickers from the installed sticker sets that correspond to any of the given emoji or can be found by sticker-specific keywords. If the query is non-empty, then favorite, recently used, or trending stickers may also be returned

  Answer: `Sexy.TDL.Object.Stickers`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the stickers to return |
  | query | string | Search query; a space-separated list of emojis or a keyword prefix. If empty, returns all known installed stickers |
  | limit | number | The maximum number of stickers to be returned |
  | chat_id | number | Chat identifier for which to return stickers. Available custom emoji stickers may be different for different chats |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_stickers.html).
  """

  defstruct "@type": "getStickers",
            "@extra": nil,
            sticker_type: nil,
            query: nil,
            limit: nil,
            chat_id: nil
end

defmodule Sexy.TDL.Method.GetLanguagePackStrings do
  @moduledoc """
  Returns strings from a language pack in the current localization target by their keys. Can be called before authorization

  Answer: `Sexy.TDL.Object.LanguagePackStrings`

  | Name | Type | Description |
  |------|------| ------------|
  | language_pack_id | string | Language pack identifier of the strings to be returned |
  | keys | string[] | Language pack keys of the strings to be returned; leave empty to request all available strings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_language_pack_strings.html).
  """

  defstruct "@type": "getLanguagePackStrings", "@extra": nil, language_pack_id: nil, keys: nil
end

defmodule Sexy.TDL.Method.GetCommunityMemberChats do
  @moduledoc """
  Returns chats in a community that were joined by a member of the community; requires can_ban_members administrator right in the community. Can be used to show chats that will be affected by the member ban

  Answer: `Sexy.TDL.Object.CommunityMemberChats`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | member_id | MessageSender | Identifier of the member |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_community_member_chats.html).
  """

  defstruct "@type": "getCommunityMemberChats", "@extra": nil, community_id: nil, member_id: nil
end

defmodule Sexy.TDL.Method.EditInlineMessageReplyMarkup do
  @moduledoc """
  Edits the reply markup of an inline message sent via a bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_message_id | string | Inline message identifier |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_inline_message_reply_markup.html).
  """

  defstruct "@type": "editInlineMessageReplyMarkup",
            "@extra": nil,
            inline_message_id: nil,
            reply_markup: nil
end

defmodule Sexy.TDL.Method.GetMessageFileType do
  @moduledoc """
  Returns information about a file with messages exported from another application

  Answer: one of the group `Sexy.TDL.Object.MessageFileType`

  | Name | Type | Description |
  |------|------| ------------|
  | message_file_head | string | Beginning of the message file; up to the first 100 lines |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_file_type.html).
  """

  defstruct "@type": "getMessageFileType", "@extra": nil, message_file_head: nil
end

defmodule Sexy.TDL.Method.SetBusinessOpeningHours do
  @moduledoc """
  Changes the business opening hours of the current user. Requires a Telegram Business subscription

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | opening_hours | businessOpeningHours | The new opening hours of the business; pass null to remove the opening hours; up to 28 time intervals can be specified |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_opening_hours.html).
  """

  defstruct "@type": "setBusinessOpeningHours", "@extra": nil, opening_hours: nil
end

defmodule Sexy.TDL.Method.LaunchPrepaidGiveaway do
  @moduledoc """
  Launches a prepaid giveaway

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | giveaway_id | string | Unique identifier of the prepaid giveaway |
  | parameters | giveawayParameters | Giveaway parameters |
  | winner_count | number | The number of users to receive a giveaway prize |
  | star_count | number | The number of Telegram Stars to be distributed through the giveaway; pass 0 for Telegram Premium giveaways |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1launch_prepaid_giveaway.html).
  """

  defstruct "@type": "launchPrepaidGiveaway",
            "@extra": nil,
            giveaway_id: nil,
            parameters: nil,
            winner_count: nil,
            star_count: nil
end

defmodule Sexy.TDL.Method.GetForumTopicDefaultIcons do
  @moduledoc """
  Returns the list of custom emoji that can be used as forum topic icon by all users

  Answer: `Sexy.TDL.Object.Stickers`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_forum_topic_default_icons.html).
  """

  defstruct "@type": "getForumTopicDefaultIcons", "@extra": nil
end

defmodule Sexy.TDL.Method.StartScheduledVideoChat do
  @moduledoc """
  Starts a scheduled video chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier of the video chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1start_scheduled_video_chat.html).
  """

  defstruct "@type": "startScheduledVideoChat", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.CheckChatUsername do
  @moduledoc """
  Checks whether a username can be set for a chat

  Answer: one of the group `Sexy.TDL.Object.CheckChatUsernameResult`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier; must be an identifier of a supergroup chat, or a channel chat, or a private chat with self, or 0 if the chat is being created |
  | username | string | Username to be checked |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_chat_username.html).
  """

  defstruct "@type": "checkChatUsername", "@extra": nil, chat_id: nil, username: nil
end

defmodule Sexy.TDL.Method.SetDefaultReactionType do
  @moduledoc """
  Changes the type of the default reaction for the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | reaction_type | ReactionType | New type of the default reaction. The paid reaction can't be set as default |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_default_reaction_type.html).
  """

  defstruct "@type": "setDefaultReactionType", "@extra": nil, reaction_type: nil
end

defmodule Sexy.TDL.Method.DeletePassportElement do
  @moduledoc """
  Deletes a Telegram Passport element

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | type | PassportElementType | Element type |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_passport_element.html).
  """

  defstruct "@type": "deletePassportElement", "@extra": nil, type: nil
end

defmodule Sexy.TDL.Method.ToggleDownloadIsPaused do
  @moduledoc """
  Changes the pause state of a file in the file download list

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the downloaded file |
  | is_paused | bool | Pass true if the download is paused |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_download_is_paused.html).
  """

  defstruct "@type": "toggleDownloadIsPaused", "@extra": nil, file_id: nil, is_paused: nil
end

defmodule Sexy.TDL.Method.DeleteSavedMessagesTopicMessagesByDate do
  @moduledoc """
  Deletes all messages between the specified dates in a Saved Messages topic. Messages sent in the last 30 seconds will not be deleted

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | saved_messages_topic_id | number | Identifier of the Saved Messages topic whose messages will be deleted |
  | min_date | number | The minimum date of the messages to delete |
  | max_date | number | The maximum date of the messages to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_saved_messages_topic_messages_by_date.html).
  """

  defstruct "@type": "deleteSavedMessagesTopicMessagesByDate",
            "@extra": nil,
            saved_messages_topic_id: nil,
            min_date: nil,
            max_date: nil
end

defmodule Sexy.TDL.Method.CheckEmailAddressVerificationCode do
  @moduledoc """
  Checks the email address verification code for Telegram Passport

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | code | string | Verification code to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_email_address_verification_code.html).
  """

  defstruct "@type": "checkEmailAddressVerificationCode", "@extra": nil, code: nil
end

defmodule Sexy.TDL.Method.SetPollAnswer do
  @moduledoc """
  Changes the user answer to a poll

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the poll belongs |
  | message_id | number | Identifier of the message containing the poll |
  | option_ids | number[] | 0-based identifiers of answer options chosen by the user. The user can choose more than 1 answer option only if the poll allows multiple answers |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_poll_answer.html).
  """

  defstruct "@type": "setPollAnswer",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            option_ids: nil
end

defmodule Sexy.TDL.Method.RemoveAllFilesFromDownloads do
  @moduledoc """
  Removes all files from the file download list

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | only_active | bool | Pass true to remove only active downloads, including paused |
  | only_completed | bool | Pass true to remove only completed downloads |
  | delete_from_cache | bool | Pass true to delete the file from the TDLib file cache |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_all_files_from_downloads.html).
  """

  defstruct "@type": "removeAllFilesFromDownloads",
            "@extra": nil,
            only_active: nil,
            only_completed: nil,
            delete_from_cache: nil
end

defmodule Sexy.TDL.Method.TestProxy do
  @moduledoc """
  Sends a simple network request to the Telegram servers via a proxy; for testing only. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | proxy | proxy | The proxy to test |
  | dc_id | number | Identifier of a datacenter with which to test the connection |
  | timeout | double | The maximum overall timeout for the request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_proxy.html).
  """

  defstruct "@type": "testProxy", "@extra": nil, proxy: nil, dc_id: nil, timeout: nil
end

defmodule Sexy.TDL.Method.SetUserNote do
  @moduledoc """
  Changes a note of a contact user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | note | formattedText | Note to set for the user; 0-getOption("user_note_text_length_max") characters. Only Bold, Italic, Underline, Strikethrough, Spoiler, CustomEmoji, and DateTime entities are allowed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_user_note.html).
  """

  defstruct "@type": "setUserNote", "@extra": nil, user_id: nil, note: nil
end

defmodule Sexy.TDL.Method.ClickPremiumSubscriptionButton do
  @moduledoc """
  Informs TDLib that the user clicked the Premium subscription button on the Premium features screen

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1click_premium_subscription_button.html).
  """

  defstruct "@type": "clickPremiumSubscriptionButton", "@extra": nil
end

defmodule Sexy.TDL.Method.SetUpgradedGiftColors do
  @moduledoc """
  Changes the color scheme for the current user based on an owned or a hosted upgraded gift; for Telegram Premium users only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | upgraded_gift_colors_id | string | Identifier of the upgradedGiftColors scheme to use |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_upgraded_gift_colors.html).
  """

  defstruct "@type": "setUpgradedGiftColors", "@extra": nil, upgraded_gift_colors_id: nil
end

defmodule Sexy.TDL.Method.SetDirectMessagesChatTopicIsMarkedAsUnread do
  @moduledoc """
  Changes the marked as unread state of the topic in a channel direct messages chat administered by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | topic_id | number | Topic identifier |
  | is_marked_as_unread | bool | New value of is_marked_as_unread |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_direct_messages_chat_topic_is_marked_as_unread.html).
  """

  defstruct "@type": "setDirectMessagesChatTopicIsMarkedAsUnread",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            is_marked_as_unread: nil
end

defmodule Sexy.TDL.Method.ViewSponsoredChat do
  @moduledoc """
  Informs TDLib that the user fully viewed a sponsored chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sponsored_chat_unique_id | number | Unique identifier of the sponsored chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1view_sponsored_chat.html).
  """

  defstruct "@type": "viewSponsoredChat", "@extra": nil, sponsored_chat_unique_id: nil
end

defmodule Sexy.TDL.Method.PostStory do
  @moduledoc """
  Posts a new story on behalf of a chat; requires can_post_stories administrator right for supergroup and channel chats. Returns a temporary story

  Answer: `Sexy.TDL.Object.Story`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that will post the story. Pass the Saved Messages chat identifier when posting a story on behalf of the current user |
  | content | InputStoryContent | Content of the story |
  | areas | inputStoryAreas | Clickable rectangular areas to be shown on the story media; pass null if none |
  | caption | formattedText | Story caption; pass null to use an empty caption; 0-getOption("story_caption_length_max") characters; can have entities only if getOption("can_use_text_entities_in_story_caption") |
  | music | inputAudio | Music to be attached to the story; pass null if none. The music can be up to 60 seconds long. The bot getOption("audio_search_bot_username") can be used to find the music files |
  | privacy_settings | StoryPrivacySettings | The privacy settings for the story; ignored for stories posted on behalf of supergroup and channel chats |
  | album_ids | number[] | Identifiers of story albums to which the story will be added upon posting. An album can have up to getOption("story_album_size_max") stories |
  | active_period | number | Period after which the story is moved to the archive, in seconds; must be one of 6 * 3600, 12 * 3600, 86400, or 2 * 86400 for Telegram Premium users, and 86400 otherwise |
  | from_story_full_id | storyFullId | Full identifier of the original story whose content was used to create the story; pass null if the story isn't a repost of another story |
  | is_posted_to_chat_page | bool | Pass true to keep the story accessible after expiration |
  | protect_content | bool | Pass true if the content of the story must be protected from forwarding and screenshotting |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1post_story.html).
  """

  defstruct "@type": "postStory",
            "@extra": nil,
            chat_id: nil,
            content: nil,
            areas: nil,
            caption: nil,
            music: nil,
            privacy_settings: nil,
            album_ids: nil,
            active_period: nil,
            from_story_full_id: nil,
            is_posted_to_chat_page: nil,
            protect_content: nil
end

defmodule Sexy.TDL.Method.AddProxy do
  @moduledoc """
  Adds a proxy server for network requests. Can be called before authorization

  Answer: `Sexy.TDL.Object.AddedProxy`

  | Name | Type | Description |
  |------|------| ------------|
  | proxy | proxy | The proxy to add |
  | enable | bool | Pass true to immediately enable the proxy |
  | comment | string | Comment to set for the proxy |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_proxy.html).
  """

  defstruct "@type": "addProxy", "@extra": nil, proxy: nil, enable: nil, comment: nil
end

defmodule Sexy.TDL.Method.RegisterUser do
  @moduledoc """
  Finishes user registration. Works only when the current authorization state is authorizationStateWaitRegistration

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | first_name | string | The first name of the user; 1-64 characters |
  | last_name | string | The last name of the user; 0-64 characters |
  | disable_notification | bool | Pass true to disable notification about the current user joining Telegram for other users who added them to the contact list |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1register_user.html).
  """

  defstruct "@type": "registerUser",
            "@extra": nil,
            first_name: nil,
            last_name: nil,
            disable_notification: nil
end

defmodule Sexy.TDL.Method.SearchEmojis do
  @moduledoc """
  Searches for emojis by keywords. Supported only if the file database is enabled. The order of results is unspecified

  Answer: `Sexy.TDL.Object.EmojiKeywords`

  | Name | Type | Description |
  |------|------| ------------|
  | text | string | Text to search for |
  | input_language_codes | string[] | List of possible IETF language tags of the user's input language; may be empty if unknown |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_emojis.html).
  """

  defstruct "@type": "searchEmojis", "@extra": nil, text: nil, input_language_codes: nil
end

defmodule Sexy.TDL.Method.GetChatEventLog do
  @moduledoc """
  Returns a list of service actions taken by chat members and administrators in the last 48 hours. Available only in supergroups and channels. Requires administrator rights. Returns results in reverse chronological order (i.e., in order of decreasing chatEvent.id)

  Answer: `Sexy.TDL.Object.ChatEvents`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | query | string | Search query by which to filter events |
  | from_event_id | string | Identifier of an event from which to return results. Use 0 to get results from the latest events |
  | limit | number | The maximum number of events to return; up to 100 |
  | filters | chatEventLogFilters | The types of events to return; pass null to get chat events of all types |
  | user_ids | number[] | User identifiers by which to filter events. By default, events relating to all users will be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_event_log.html).
  """

  defstruct "@type": "getChatEventLog",
            "@extra": nil,
            chat_id: nil,
            query: nil,
            from_event_id: nil,
            limit: nil,
            filters: nil,
            user_ids: nil
end

defmodule Sexy.TDL.Method.SetQuickReplyShortcutName do
  @moduledoc """
  Changes the name of a quick reply shortcut

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_id | number | Unique identifier of the quick reply shortcut |
  | name | string | New name for the shortcut. Use checkQuickReplyShortcutName to check its validity |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_quick_reply_shortcut_name.html).
  """

  defstruct "@type": "setQuickReplyShortcutName", "@extra": nil, shortcut_id: nil, name: nil
end

defmodule Sexy.TDL.Method.ReadChatList do
  @moduledoc """
  Traverses all chats in a chat list and marks all messages in the chats as read

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_list | ChatList | Chat list in which to mark all chats as read |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_chat_list.html).
  """

  defstruct "@type": "readChatList", "@extra": nil, chat_list: nil
end

defmodule Sexy.TDL.Method.SetFileGenerationProgress do
  @moduledoc """
  Informs TDLib about file generation progress

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | generation_id | string | The identifier of the generation process |
  | expected_size | number | Expected size of the generated file, in bytes; 0 if unknown |
  | local_prefix_size | number | The number of bytes already generated |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_file_generation_progress.html).
  """

  defstruct "@type": "setFileGenerationProgress",
            "@extra": nil,
            generation_id: nil,
            expected_size: nil,
            local_prefix_size: nil
end

defmodule Sexy.TDL.Method.GetSavedMessagesTags do
  @moduledoc """
  Returns tags used in Saved Messages or a Saved Messages topic

  Answer: `Sexy.TDL.Object.SavedMessagesTags`

  | Name | Type | Description |
  |------|------| ------------|
  | saved_messages_topic_id | number | Identifier of the Saved Messages topic whose tags will be returned; pass 0 to get all Saved Messages tags |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_saved_messages_tags.html).
  """

  defstruct "@type": "getSavedMessagesTags", "@extra": nil, saved_messages_topic_id: nil
end

defmodule Sexy.TDL.Method.SetMessageSenderBlockList do
  @moduledoc """
  Changes the block list of a message sender. Currently, only users and supergroup chats can be blocked

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sender_id | MessageSender | Identifier of a message sender to block/unblock |
  | block_list | BlockList | New block list for the message sender; pass null to unblock the message sender |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_message_sender_block_list.html).
  """

  defstruct "@type": "setMessageSenderBlockList", "@extra": nil, sender_id: nil, block_list: nil
end

defmodule Sexy.TDL.Method.DisableAllSupergroupUsernames do
  @moduledoc """
  Disables all active non-editable usernames of a supergroup or channel; requires owner privileges in the supergroup or channel

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup or channel |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1disable_all_supergroup_usernames.html).
  """

  defstruct "@type": "disableAllSupergroupUsernames", "@extra": nil, supergroup_id: nil
end

defmodule Sexy.TDL.Method.GetChatBoosts do
  @moduledoc """
  Returns the list of boosts applied to a chat; requires administrator rights in the chat

  Answer: `Sexy.TDL.Object.FoundChatBoosts`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | only_gift_codes | bool | Pass true to receive only boosts received from gift codes and giveaways created by the chat |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of boosts to be returned; up to 100. For optimal performance, the number of returned boosts can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_boosts.html).
  """

  defstruct "@type": "getChatBoosts",
            "@extra": nil,
            chat_id: nil,
            only_gift_codes: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.SetMessageFactCheck do
  @moduledoc """
  Changes the fact-check of a message. Can only be used if messageProperties.can_set_fact_check == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The channel chat the message belongs to |
  | message_id | number | Identifier of the message |
  | text | formattedText | New text of the fact-check; 0-getOption("fact_check_length_max") characters; pass null to remove it. Only Bold, Italic, and TextUrl entities with https://t.me/ links are supported |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_message_fact_check.html).
  """

  defstruct "@type": "setMessageFactCheck",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            text: nil
end

defmodule Sexy.TDL.Method.SetAccentColor do
  @moduledoc """
  Changes the accent color and background custom emoji for the current user; for Telegram Premium users only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | accent_color_id | number | Identifier of the accent color to use |
  | background_custom_emoji_id | string | Identifier of a custom emoji to be shown on the reply header and link preview background; 0 if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_accent_color.html).
  """

  defstruct "@type": "setAccentColor",
            "@extra": nil,
            accent_color_id: nil,
            background_custom_emoji_id: nil
end

defmodule Sexy.TDL.Method.SendGiftOnChainPurchaseOffer do
  @moduledoc """
  Sends an on-chain offer to purchase an upgraded gift for TON Grams; can be used only if getOption("can_use_ton_wallet") and getOption("can_send_on_chain_gift_purchase_offers"). Returns the transaction that must be sent from the TON wallet of the current user to create the offer. The offer is created only after the transaction is executed on the TON blockchain

  Answer: `Sexy.TDL.Object.GiftOnChainPurchaseOfferTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_name | string | Name of the upgraded gift |
  | gram_amount | string | The price offered for the gift, in the smallest units of TON Grams; must be at least upgradedGift.min_on_chain_purchase_offer_gram_amount |
  | duration | number | Duration of the offer, in seconds; must be one of 21600, 43200, 86400, 129600, 172800, or 259200 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_gift_on_chain_purchase_offer.html).
  """

  defstruct "@type": "sendGiftOnChainPurchaseOffer",
            "@extra": nil,
            gift_name: nil,
            gram_amount: nil,
            duration: nil
end

defmodule Sexy.TDL.Method.InviteVideoChatParticipants do
  @moduledoc """
  Invites users to an active video chat. Sends a service message of the type messageInviteVideoChatParticipants to the chat bound to the group call

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | user_ids | number[] | User identifiers. At most 10 users can be invited simultaneously |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1invite_video_chat_participants.html).
  """

  defstruct "@type": "inviteVideoChatParticipants",
            "@extra": nil,
            group_call_id: nil,
            user_ids: nil
end

defmodule Sexy.TDL.Method.ReorderGiftCollectionGifts do
  @moduledoc """
  Changes the order of gifts in a collection. If the collection is owned by a channel chat, then requires can_post_messages administrator right in the channel chat. Returns the changed collection

  Answer: `Sexy.TDL.Object.GiftCollection`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that owns the collection |
  | collection_id | number | Identifier of the gift collection |
  | received_gift_ids | string[] | Identifiers of the gifts to move to the beginning of the collection. All other gifts are placed in the current order after the specified gifts |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_gift_collection_gifts.html).
  """

  defstruct "@type": "reorderGiftCollectionGifts",
            "@extra": nil,
            owner_id: nil,
            collection_id: nil,
            received_gift_ids: nil
end

defmodule Sexy.TDL.Method.CreateCommunity do
  @moduledoc """
  Creates a new community for the given chat. Returns the identifier of the created community

  Answer: `Sexy.TDL.Object.CommunityId`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name of the new community |
  | chat_id | number | Identifier of the chat in the community; only chats with owned bots and owned basic group, supergroup, and channel chats are allowed; basic group chats will be automatically upgraded to supergroup chats |
  | is_chat_hidden | bool | Pass true if the chat will be visible only to administrators of the community |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_community.html).
  """

  defstruct "@type": "createCommunity",
            "@extra": nil,
            name: nil,
            chat_id: nil,
            is_chat_hidden: nil
end

defmodule Sexy.TDL.Method.GetChatMessagePosition do
  @moduledoc """
  Returns the approximate 1-based position of a message among messages that can be found by the specified filter in the chat and topic. Cannot be used in secret chats

  Answer: `Sexy.TDL.Object.Count`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which to find the message position |
  | topic_id | MessageTopic | Pass a topic identifier to get the position among messages only in a specific topic; pass null to get the position among all chat messages; message threads aren't supported |
  | filter | SearchMessagesFilter | Filter for message content; searchMessagesFilterEmpty, searchMessagesFilterUnreadMention, searchMessagesFilterUnreadReaction, searchMessagesFilterUnreadPollVote, and searchMessagesFilterFailedToSend are unsupported in this function |
  | message_id | number | Message identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_message_position.html).
  """

  defstruct "@type": "getChatMessagePosition",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            filter: nil,
            message_id: nil
end

defmodule Sexy.TDL.Method.GetSupportUser do
  @moduledoc """
  Returns a user who can be contacted to get support

  Answer: `Sexy.TDL.Object.User`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_support_user.html).
  """

  defstruct "@type": "getSupportUser", "@extra": nil
end

defmodule Sexy.TDL.Method.GetUserLink do
  @moduledoc """
  Returns an HTTPS link that can be used to get information about the current user

  Answer: `Sexy.TDL.Object.UserLink`

  | Name | Type | Description |
  |------|------| ------------|
  | remove_messages_fee | bool | Pass true to get a link that allows other users to send unpaid messages to the current user. By default, a temporary link is returned in this case |
  | return_permanent_link | bool | Pass true to get a permanent link; ignored if remove_messages_fee is false. Can be used only if can_get_permanent_link is true in a previously received userLink |
  | revoke_previous_links | bool | Pass true to revoke previously created links that allow other users to send unpaid messages to the current user; ignored if remove_messages_fee is false. If return_permanent_link is true, then the permanent link is revoked too; otherwise, only temporary links are revoked |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_user_link.html).
  """

  defstruct "@type": "getUserLink",
            "@extra": nil,
            remove_messages_fee: nil,
            return_permanent_link: nil,
            revoke_previous_links: nil
end

defmodule Sexy.TDL.Method.ReportChatPhoto do
  @moduledoc """
  Reports a chat photo to the Telegram moderators. A chat photo can be reported only if chat.can_be_reported

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | file_id | number | Identifier of the photo to report. Only full photos from chatPhoto can be reported |
  | reason | ReportReason | The reason for reporting the chat photo |
  | text | string | Additional report details; 0-1024 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_chat_photo.html).
  """

  defstruct "@type": "reportChatPhoto",
            "@extra": nil,
            chat_id: nil,
            file_id: nil,
            reason: nil,
            text: nil
end

defmodule Sexy.TDL.Method.GetConnectedWebsites do
  @moduledoc """
  Returns all websites where the current user used Telegram to log in

  Answer: `Sexy.TDL.Object.ConnectedWebsites`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_connected_websites.html).
  """

  defstruct "@type": "getConnectedWebsites", "@extra": nil
end

defmodule Sexy.TDL.Method.CreateSecretChat do
  @moduledoc """
  Returns an existing chat corresponding to a known secret chat

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | secret_chat_id | number | Secret chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_secret_chat.html).
  """

  defstruct "@type": "createSecretChat", "@extra": nil, secret_chat_id: nil
end

defmodule Sexy.TDL.Method.SetBusinessGreetingMessageSettings do
  @moduledoc """
  Changes the business greeting message settings of the current user. Requires a Telegram Business subscription

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | greeting_message_settings | businessGreetingMessageSettings | The new settings for the greeting message of the business; pass null to disable the greeting message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_greeting_message_settings.html).
  """

  defstruct "@type": "setBusinessGreetingMessageSettings",
            "@extra": nil,
            greeting_message_settings: nil
end

defmodule Sexy.TDL.Method.GetNewsfeedSponsoredMessages do
  @moduledoc """
  Returns sponsored messages to be shown in the newsfeed. If all received sponsored messages were shown, then the method must be called again to receive more sponsored messages. If no sponsored messages were received, then the method must not be called again until the newsfeed is reopened. If no sponsored message was shown before the end of the newsfeed, then the first one must be shown after the last message

  Answer: `Sexy.TDL.Object.NewsfeedSponsoredMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | for_recommendations | bool | Pass true to get sponsored messages for the newsfeed returned by getRecommendedNewsfeed; pass false to get them for the newsfeed returned by getNewsfeed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_newsfeed_sponsored_messages.html).
  """

  defstruct "@type": "getNewsfeedSponsoredMessages", "@extra": nil, for_recommendations: nil
end

defmodule Sexy.TDL.Method.SetScopeNotificationSettings do
  @moduledoc """
  Changes notification settings for chats of a given type

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | scope | NotificationSettingsScope | Types of chats for which to change the notification settings |
  | notification_settings | scopeNotificationSettings | The new notification settings for the given scope |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_scope_notification_settings.html).
  """

  defstruct "@type": "setScopeNotificationSettings",
            "@extra": nil,
            scope: nil,
            notification_settings: nil
end

defmodule Sexy.TDL.Method.SuggestUserProfilePhoto do
  @moduledoc """
  Suggests a profile photo to another regular user with common messages and allowing non-paid messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | photo | InputChatPhoto | Profile photo to suggest; inputChatPhotoPrevious isn't supported in this function |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1suggest_user_profile_photo.html).
  """

  defstruct "@type": "suggestUserProfilePhoto", "@extra": nil, user_id: nil, photo: nil
end

defmodule Sexy.TDL.Method.GetMessageThreadHistory do
  @moduledoc """
  Returns messages in a message thread of a message. Can be used only if messageProperties.can_get_message_thread == true. The message thread of a channel message is in the channel's linked supergroup. The messages are returned in reverse chronological order (i.e., in order of decreasing message.id). For optimal performance, the number of returned messages is chosen by TDLib

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Identifier of the message whose thread history needs to be returned |
  | from_message_id | number | Identifier of the message starting from which history must be fetched; use 0 to get results from the last message |
  | offset | number | Specify 0 to get results from exactly the message from_message_id or a negative number from -99 to -1 to get additionally -offset newer messages |
  | limit | number | The maximum number of messages to be returned; must be positive and can't be greater than 100. If the offset is negative, then the limit must be greater than or equal to -offset. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_thread_history.html).
  """

  defstruct "@type": "getMessageThreadHistory",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            from_message_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.SetAuthenticationEmailAddress do
  @moduledoc """
  Sets the email address of the user and sends an authentication code to the email address. Works only when the current authorization state is authorizationStateWaitEmailAddress

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | email_address | string | The email address of the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_authentication_email_address.html).
  """

  defstruct "@type": "setAuthenticationEmailAddress", "@extra": nil, email_address: nil
end

defmodule Sexy.TDL.Method.StartGroupCallScreenSharing do
  @moduledoc """
  Starts screen sharing in a joined group call; not supported in live stories. Returns the join response payload for tgcalls

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | audio_source_id | number | Screen sharing audio channel synchronization source identifier; received from tgcalls |
  | payload | string | Group call join payload; received from tgcalls |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1start_group_call_screen_sharing.html).
  """

  defstruct "@type": "startGroupCallScreenSharing",
            "@extra": nil,
            group_call_id: nil,
            audio_source_id: nil,
            payload: nil
end

defmodule Sexy.TDL.Method.SearchPublicMessagesByTag do
  @moduledoc """
  Searches for public channel posts containing the given hashtag or cashtag. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit

  Answer: `Sexy.TDL.Object.FoundMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | tag | string | Hashtag or cashtag to search for |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of messages to be returned; up to 100. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_public_messages_by_tag.html).
  """

  defstruct "@type": "searchPublicMessagesByTag", "@extra": nil, tag: nil, offset: nil, limit: nil
end

defmodule Sexy.TDL.Method.SuggestUserBirthdate do
  @moduledoc """
  Suggests a birthdate to another regular user with common messages and allowing non-paid messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | birthdate | birthdate | Birthdate to suggest |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1suggest_user_birthdate.html).
  """

  defstruct "@type": "suggestUserBirthdate", "@extra": nil, user_id: nil, birthdate: nil
end

defmodule Sexy.TDL.Method.InviteUsersToBot do
  @moduledoc """
  Invites users to private chats with a bot owned by the current user. Can be called only if userTypeBot.can_be_edited == true. Each invited user will receive a message of the type messageBotInvite, and the bot will be able to send messages to that user. The request succeeds if at least one user was invited

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the bot |
  | user_ids | number[] | Identifiers of the users to invite; 1-10 different users |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1invite_users_to_bot.html).
  """

  defstruct "@type": "inviteUsersToBot", "@extra": nil, bot_user_id: nil, user_ids: nil
end

defmodule Sexy.TDL.Method.GetRecentlyOpenedChats do
  @moduledoc """
  Returns recently opened chats. This is an offline method. Returns chats in the order of last opening

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | limit | number | The maximum number of chats to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recently_opened_chats.html).
  """

  defstruct "@type": "getRecentlyOpenedChats", "@extra": nil, limit: nil
end

defmodule Sexy.TDL.Method.GetLiveStoryRtmpUrl do
  @moduledoc """
  Returns the RTMP URL for streaming to a live story; requires can_post_stories administrator right for channel chats

  Answer: `Sexy.TDL.Object.RtmpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_live_story_rtmp_url.html).
  """

  defstruct "@type": "getLiveStoryRtmpUrl", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetChatStoryAlbums do
  @moduledoc """
  Returns the list of story albums owned by the given chat

  Answer: `Sexy.TDL.Object.StoryAlbums`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_story_albums.html).
  """

  defstruct "@type": "getChatStoryAlbums", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.ImportContacts do
  @moduledoc """
  Adds new contacts or edits existing contacts by their phone numbers; contacts' user identifiers are ignored

  Answer: `Sexy.TDL.Object.ImportedContacts`

  | Name | Type | Description |
  |------|------| ------------|
  | contacts | importedContact[] | The list of contacts to import or edit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1import_contacts.html).
  """

  defstruct "@type": "importContacts", "@extra": nil, contacts: nil
end

defmodule Sexy.TDL.Method.GetMessageLinkInfo do
  @moduledoc """
  Returns information about a public or private message link. Can be called for any internal link of the type internalLinkTypeMessage

  Answer: `Sexy.TDL.Object.MessageLinkInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | url | string | The message link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_link_info.html).
  """

  defstruct "@type": "getMessageLinkInfo", "@extra": nil, url: nil
end

defmodule Sexy.TDL.Method.GetChatPinnedMessage do
  @moduledoc """
  Returns information about the newest pinned message in the chat. Returns a 404 error if the message doesn't exist

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat the message belongs to |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_pinned_message.html).
  """

  defstruct "@type": "getChatPinnedMessage", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.SendBotStartMessage do
  @moduledoc """
  Invites a bot to a chat (if it is not yet a member) and sends it the /start command; requires can_invite_users member right. Bots can't be invited to a private chat other than the chat with the bot. Bots can't be invited to channels (although they can be added as admins) and secret chats. Returns the sent message

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the bot |
  | chat_id | number | Identifier of the target chat |
  | parameter | string | A hidden parameter sent to the bot for deep linking purposes (https://core.telegram.org/bots#deep-linking) |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_bot_start_message.html).
  """

  defstruct "@type": "sendBotStartMessage",
            "@extra": nil,
            bot_user_id: nil,
            chat_id: nil,
            parameter: nil
end

defmodule Sexy.TDL.Method.CheckAuthenticationPassword do
  @moduledoc """
  Checks the 2-step verification password for correctness. Works only when the current authorization state is authorizationStateWaitPassword

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | The 2-step verification password to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_authentication_password.html).
  """

  defstruct "@type": "checkAuthenticationPassword", "@extra": nil, password: nil
end

defmodule Sexy.TDL.Method.ReportMessageReactions do
  @moduledoc """
  Reports reactions set on a message to the Telegram moderators. Reactions on a message can be reported only if messageProperties.can_report_reactions

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | Message identifier |
  | sender_id | MessageSender | Identifier of the sender who added the reaction |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_message_reactions.html).
  """

  defstruct "@type": "reportMessageReactions",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            sender_id: nil
end

defmodule Sexy.TDL.Method.SetCommunityPermissions do
  @moduledoc """
  Changes permissions of regular members in the given community; requires can_ban_members administrator right in the community

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | permissions | communityPermissions | New permissions of the community |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_community_permissions.html).
  """

  defstruct "@type": "setCommunityPermissions", "@extra": nil, community_id: nil, permissions: nil
end

defmodule Sexy.TDL.Method.CheckPasswordRecoveryCode do
  @moduledoc """
  Checks whether a 2-step verification password recovery code sent to an email address is valid

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | recovery_code | string | Recovery code to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_password_recovery_code.html).
  """

  defstruct "@type": "checkPasswordRecoveryCode", "@extra": nil, recovery_code: nil
end

defmodule Sexy.TDL.Method.MarkChecklistTasksAsDone do
  @moduledoc """
  Marks tasks of a checklist in a message as done or not done

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the message |
  | message_id | number | Identifier of the message containing the checklist. Use messageProperties.can_mark_tasks_as_done to check whether the tasks can be marked as done or not done |
  | marked_as_done_task_ids | number[] | Identifiers of tasks that were marked as done |
  | marked_as_not_done_task_ids | number[] | Identifiers of tasks that were marked as not done |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1mark_checklist_tasks_as_done.html).
  """

  defstruct "@type": "markChecklistTasksAsDone",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            marked_as_done_task_ids: nil,
            marked_as_not_done_task_ids: nil
end

defmodule Sexy.TDL.Method.GetProfileShareThemeBackdrops do
  @moduledoc """
  Returns the list of backdrops that can be used as a background of a theme of the screen for sharing a link to a user or a chat

  Answer: `Sexy.TDL.Object.ProfileShareThemeBackdrops`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_profile_share_theme_backdrops.html).
  """

  defstruct "@type": "getProfileShareThemeBackdrops", "@extra": nil
end

defmodule Sexy.TDL.Method.GetPremiumGiveawayPaymentOptions do
  @moduledoc """
  Returns available options for creating a Telegram Premium giveaway or manual distribution of Telegram Premium among chat members

  Answer: `Sexy.TDL.Object.PremiumGiveawayPaymentOptions`

  | Name | Type | Description |
  |------|------| ------------|
  | boosted_chat_id | number | Identifier of the supergroup or channel chat that will be automatically boosted by receivers of the gift codes and that is administered by the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_premium_giveaway_payment_options.html).
  """

  defstruct "@type": "getPremiumGiveawayPaymentOptions", "@extra": nil, boosted_chat_id: nil
end

defmodule Sexy.TDL.Method.DeleteGiftCollection do
  @moduledoc """
  Deletes a gift collection. If the collection is owned by a channel chat, then requires can_post_messages administrator right in the channel chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that owns the collection |
  | collection_id | number | Identifier of the gift collection |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_gift_collection.html).
  """

  defstruct "@type": "deleteGiftCollection", "@extra": nil, owner_id: nil, collection_id: nil
end

defmodule Sexy.TDL.Method.SavePreparedInlineMessage do
  @moduledoc """
  Saves an inline message to be sent by the given user; for bots only

  Answer: `Sexy.TDL.Object.PreparedInlineMessageId`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |
  | result | InputInlineQueryResult | The description of the message |
  | chat_types | targetChatTypes | Types of the chats to which the message can be sent |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1save_prepared_inline_message.html).
  """

  defstruct "@type": "savePreparedInlineMessage",
            "@extra": nil,
            user_id: nil,
            result: nil,
            chat_types: nil
end

defmodule Sexy.TDL.Method.GetJsonValue do
  @moduledoc """
  Converts a JSON-serialized string to the corresponding JsonValue object. Can be called synchronously

  Answer: one of the group `Sexy.TDL.Object.JsonValue`

  | Name | Type | Description |
  |------|------| ------------|
  | json | string | The JSON-serialized string |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_json_value.html).
  """

  defstruct "@type": "getJsonValue", "@extra": nil, json: nil
end

defmodule Sexy.TDL.Method.SetBusinessAccountProfilePhoto do
  @moduledoc """
  Changes a profile photo of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection |
  | photo | InputChatPhoto | Profile photo to set; pass null to remove the photo |
  | is_public | bool | Pass true to set the public photo, which will be visible even if the main photo is hidden by privacy settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_account_profile_photo.html).
  """

  defstruct "@type": "setBusinessAccountProfilePhoto",
            "@extra": nil,
            business_connection_id: nil,
            photo: nil,
            is_public: nil
end

defmodule Sexy.TDL.Method.SetBusinessAccountName do
  @moduledoc """
  Changes the first and last name of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection |
  | first_name | string | The new value of the first name for the business account; 1-64 characters |
  | last_name | string | The new value of the optional last name for the business account; 0-64 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_account_name.html).
  """

  defstruct "@type": "setBusinessAccountName",
            "@extra": nil,
            business_connection_id: nil,
            first_name: nil,
            last_name: nil
end

defmodule Sexy.TDL.Method.GetWidgetQueryAnswer do
  @moduledoc """
  Sends a widget query to a bot and returns an answer. Returns an error with code 502 if the bot fails to answer the query before the query timeout expires

  Answer: `Sexy.TDL.Object.WidgetQueryAnswer`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the message |
  | message_id | number | Identifier of the widget message from which the query originated. The message must not be scheduled |
  | query_type | WidgetQueryType | Type of the query |
  | data | bytes | Data of the query |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_widget_query_answer.html).
  """

  defstruct "@type": "getWidgetQueryAnswer",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            query_type: nil,
            data: nil
end

defmodule Sexy.TDL.Method.SetCustomEmojiStickerSetThumbnail do
  @moduledoc """
  Sets a custom emoji sticker set thumbnail

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Sticker set name. The sticker set must be owned by the current user |
  | custom_emoji_id | string | Identifier of the custom emoji from the sticker set that will be set as sticker set thumbnail; pass 0 to remove the sticker set thumbnail |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_custom_emoji_sticker_set_thumbnail.html).
  """

  defstruct "@type": "setCustomEmojiStickerSetThumbnail",
            "@extra": nil,
            name: nil,
            custom_emoji_id: nil
end

defmodule Sexy.TDL.Method.SendGift do
  @moduledoc """
  Sends a gift to another user or channel chat. May return an error with a message "STARGIFT_USAGE_LIMITED" if the gift was sold out

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_id | string | Identifier of the gift to send |
  | owner_id | MessageSender | Identifier of the user or the channel chat that will receive the gift; limited gifts can't be sent to channel chats |
  | text | formattedText | Text to show along with the gift; 0-getOption("gift_text_length_max") characters. Only Bold, Italic, Underline, Strikethrough, Spoiler, CustomEmoji, and DateTime entities are allowed. Must be empty if the receiver enabled paid messages |
  | is_private | bool | Pass true to show the gift text and sender only to the gift receiver; otherwise, everyone will be able to see them |
  | pay_for_upgrade | bool | Pass true to additionally pay for the gift upgrade and allow the receiver to upgrade it for free |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_gift.html).
  """

  defstruct "@type": "sendGift",
            "@extra": nil,
            gift_id: nil,
            owner_id: nil,
            text: nil,
            is_private: nil,
            pay_for_upgrade: nil
end

defmodule Sexy.TDL.Method.GetSpeechRecognitionModels do
  @moduledoc """
  Returns the newest models for on-device speech recognition supported by the given version of the speech recognition library, including models for speech language and voice activity detection. If the request fails or no models are returned, then built-in models or recognizeSpeech must be used instead. The method is supposed to be called after an application update, before the first on-device speech recognition, and from application settings. On-device speech recognition can be used only if getOption("can_recognize_speech") is true

  Answer: `Sexy.TDL.Object.SpeechRecognitionModels`

  | Name | Type | Description |
  |------|------| ------------|
  | version | number | Version of the speech recognition library built into the application; must be positive |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_speech_recognition_models.html).
  """

  defstruct "@type": "getSpeechRecognitionModels", "@extra": nil, version: nil
end

defmodule Sexy.TDL.Method.AcceptOauthRequest do
  @moduledoc """
  Accepts an OAuth authorization request. Returns an HTTP URL to open after successful authorization. May return an empty link if just a toast about successful login has to be shown

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | url | string | URL of the OAuth deep link |
  | match_code | string | The matching code chosen by the user |
  | allow_write_access | bool | Pass true if the current user allowed the bot that was returned in getOauthLinkInfo to send them messages |
  | allow_phone_number_access | bool | Pass true if the current user allowed the bot that was returned in getOauthLinkInfo to access their phone number |
  | ton_connect_connect_data | tonConnectConnectData | Pass data required to access the user's TON wallet via TON Connect if the current user allowed this; pass null if the access wasn't requested or the user declined access |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1accept_oauth_request.html).
  """

  defstruct "@type": "acceptOauthRequest",
            "@extra": nil,
            url: nil,
            match_code: nil,
            allow_write_access: nil,
            allow_phone_number_access: nil,
            ton_connect_connect_data: nil
end

defmodule Sexy.TDL.Method.GetCreatedPublicChats do
  @moduledoc """
  Returns a list of public chats of the specified type, owned by the user

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | type | PublicChatType | Type of the public chats to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_created_public_chats.html).
  """

  defstruct "@type": "getCreatedPublicChats", "@extra": nil, type: nil
end

defmodule Sexy.TDL.Method.GetBotSimilarBotCount do
  @moduledoc """
  Returns the approximate number of bots similar to the given bot

  Answer: `Sexy.TDL.Object.Count`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | User identifier of the target bot |
  | return_local | bool | Pass true to get the number of bots without sending network requests, or -1 if the number of bots is unknown locally |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_similar_bot_count.html).
  """

  defstruct "@type": "getBotSimilarBotCount", "@extra": nil, bot_user_id: nil, return_local: nil
end

defmodule Sexy.TDL.Method.SetInactiveSessionTtl do
  @moduledoc """
  Changes the period of inactivity after which sessions will automatically be terminated

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inactive_session_ttl_days | number | New number of days of inactivity before sessions will be automatically terminated; 1-366 days |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_inactive_session_ttl.html).
  """

  defstruct "@type": "setInactiveSessionTtl", "@extra": nil, inactive_session_ttl_days: nil
end

defmodule Sexy.TDL.Method.GetSupportName do
  @moduledoc """
  Returns the localized name of the Telegram support user; for Telegram support only

  Answer: `Sexy.TDL.Object.Text`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_support_name.html).
  """

  defstruct "@type": "getSupportName", "@extra": nil
end

defmodule Sexy.TDL.Method.ToggleVideoChatEnabledStartNotification do
  @moduledoc """
  Toggles whether the current user will receive a notification when the video chat starts; for scheduled video chats only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | enabled_start_notification | bool | New value of the enabled_start_notification setting |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_video_chat_enabled_start_notification.html).
  """

  defstruct "@type": "toggleVideoChatEnabledStartNotification",
            "@extra": nil,
            group_call_id: nil,
            enabled_start_notification: nil
end

defmodule Sexy.TDL.Method.GetOnRampProviderBaseCurrencies do
  @moduledoc """
  Returns the list of fiat currencies supported by an on-ramp provider for the given cryptocurrency

  Answer: `Sexy.TDL.Object.Currencies`

  | Name | Type | Description |
  |------|------| ------------|
  | provider_id | string | Unique identifier of the on-ramp provider; only for providers that support base currencies |
  | cryptocurrency | string | The cryptocurrency that will be bought |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_on_ramp_provider_base_currencies.html).
  """

  defstruct "@type": "getOnRampProviderBaseCurrencies",
            "@extra": nil,
            provider_id: nil,
            cryptocurrency: nil
end

defmodule Sexy.TDL.Method.SetForumTopicNotificationSettings do
  @moduledoc """
  Changes the notification settings of a forum topic in a forum supergroup chat or a chat with a bot with topics

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_id | number | Forum topic identifier |
  | notification_settings | chatNotificationSettings | New notification settings for the forum topic. If the topic is muted for more than 366 days, it is considered to be muted forever |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_forum_topic_notification_settings.html).
  """

  defstruct "@type": "setForumTopicNotificationSettings",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil,
            notification_settings: nil
end

defmodule Sexy.TDL.Method.GetInstalledStickerSets do
  @moduledoc """
  Returns a list of installed sticker sets

  Answer: `Sexy.TDL.Object.StickerSets`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the sticker sets to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_installed_sticker_sets.html).
  """

  defstruct "@type": "getInstalledStickerSets", "@extra": nil, sticker_type: nil
end

defmodule Sexy.TDL.Method.GetChatFolder do
  @moduledoc """
  Returns information about a chat folder by its identifier

  Answer: `Sexy.TDL.Object.ChatFolder`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_folder.html).
  """

  defstruct "@type": "getChatFolder", "@extra": nil, chat_folder_id: nil
end

defmodule Sexy.TDL.Method.GetChatSparseMessagePositions do
  @moduledoc """
  Returns sparse positions of messages of the specified type in the chat to be used for Shared Media scroll implementation. Returns the results in reverse chronological order (i.e., in order of decreasing message_id). Cannot be used in secret chats or with the searchMessagesFilterFailedToSend filter without an enabled message database

  Answer: `Sexy.TDL.Object.MessagePositions`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which to return information about message positions |
  | filter | SearchMessagesFilter | Filter for message content. Filters searchMessagesFilterEmpty, searchMessagesFilterMention, searchMessagesFilterUnreadMention, searchMessagesFilterUnreadReaction, and searchMessagesFilterUnreadPollVote are unsupported in this function |
  | from_message_id | number | The message identifier from which to return information about message positions |
  | limit | number | The expected number of message positions to be returned; 50-2000. A smaller number of positions can be returned if there are not enough appropriate messages |
  | saved_messages_topic_id | number | If not 0, only messages in the specified Saved Messages topic will be considered; pass 0 to consider all messages, or for chats other than Saved Messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_sparse_message_positions.html).
  """

  defstruct "@type": "getChatSparseMessagePositions",
            "@extra": nil,
            chat_id: nil,
            filter: nil,
            from_message_id: nil,
            limit: nil,
            saved_messages_topic_id: nil
end

defmodule Sexy.TDL.Method.DeleteQuickReplyShortcutMessages do
  @moduledoc """
  Deletes the specified quick reply messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_id | number | Unique identifier of the quick reply shortcut to which the messages belong |
  | message_ids | number[] | Unique identifiers of the messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_quick_reply_shortcut_messages.html).
  """

  defstruct "@type": "deleteQuickReplyShortcutMessages",
            "@extra": nil,
            shortcut_id: nil,
            message_ids: nil
end

defmodule Sexy.TDL.Method.GetPersonalChatHistory do
  @moduledoc """
  Returns messages in the personal chat of a given user; for bots only

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | limit | number | The maximum number of messages to be returned; 1-20 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_personal_chat_history.html).
  """

  defstruct "@type": "getPersonalChatHistory", "@extra": nil, user_id: nil, limit: nil
end

defmodule Sexy.TDL.Method.CheckAuthenticationPremiumPurchase do
  @moduledoc """
  Checks whether an in-store purchase of Telegram Premium is possible before authorization. Works only when the current authorization state is authorizationStateWaitPremiumPurchase

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | premium_day_count | number | The number of days for which the Telegram Premium subscription will be granted |
  | currency | string | ISO 4217 currency code of the payment currency |
  | amount | number | Paid amount, in the smallest units of the currency |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_authentication_premium_purchase.html).
  """

  defstruct "@type": "checkAuthenticationPremiumPurchase",
            "@extra": nil,
            premium_day_count: nil,
            currency: nil,
            amount: nil
end

defmodule Sexy.TDL.Method.SendMessageAlbum do
  @moduledoc """
  Sends 2-10 messages grouped together into an album. Currently, only audio, document, photo, and video messages can be grouped into an album. Documents and audio files can only be grouped in an album with messages of the same type. Returns the sent messages

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Target chat |
  | topic_id | MessageTopic | Topic in which the messages will be sent; pass null if none |
  | reply_to | InputMessageReplyTo | Information about the message or story to be replied to; pass null if none |
  | options | messageSendOptions | Options to be used to send the messages; pass null to use default options |
  | input_message_contents | InputMessageContent[] | Contents of messages to be sent. At most 10 messages can be added to an album. All messages must have the same value of show_caption_above_media |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_message_album.html).
  """

  defstruct "@type": "sendMessageAlbum",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            reply_to: nil,
            options: nil,
            input_message_contents: nil
end

defmodule Sexy.TDL.Method.DisconnectAllWebsites do
  @moduledoc """
  Disconnects all websites from the current user's Telegram account

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1disconnect_all_websites.html).
  """

  defstruct "@type": "disconnectAllWebsites", "@extra": nil
end

defmodule Sexy.TDL.Method.CreateBasicGroupChat do
  @moduledoc """
  Returns an existing chat corresponding to a known basic group

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | basic_group_id | number | Basic group identifier |
  | force | bool | Pass true to create the chat without a network request. In this case, all information about the chat except its type, title, and photo can be incorrect |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_basic_group_chat.html).
  """

  defstruct "@type": "createBasicGroupChat", "@extra": nil, basic_group_id: nil, force: nil
end

defmodule Sexy.TDL.Method.SetReactionNotificationSettings do
  @moduledoc """
  Changes notification settings for reactions

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | notification_settings | reactionNotificationSettings | The new notification settings for reactions |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_reaction_notification_settings.html).
  """

  defstruct "@type": "setReactionNotificationSettings", "@extra": nil, notification_settings: nil
end

defmodule Sexy.TDL.Method.DeleteChatMessagesByDate do
  @moduledoc """
  Deletes all messages between the specified dates in a chat. Supported only for private chats and basic groups. Messages sent in the last 30 seconds will not be deleted

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | min_date | number | The minimum date of the messages to delete |
  | max_date | number | The maximum date of the messages to delete |
  | revoke | bool | Pass true to delete chat messages for all users; private chats only |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat_messages_by_date.html).
  """

  defstruct "@type": "deleteChatMessagesByDate",
            "@extra": nil,
            chat_id: nil,
            min_date: nil,
            max_date: nil,
            revoke: nil
end

defmodule Sexy.TDL.Method.ToggleGroupCallParticipantIsHandRaised do
  @moduledoc """
  Toggles whether a group call participant's hand is raised; for video chats only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | participant_id | MessageSender | Participant identifier |
  | is_hand_raised | bool | Pass true if the user's hand needs to be raised. Only the user's own hand can be raised. Requires groupCall.can_be_managed right to lower other users' hands |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_group_call_participant_is_hand_raised.html).
  """

  defstruct "@type": "toggleGroupCallParticipantIsHandRaised",
            "@extra": nil,
            group_call_id: nil,
            participant_id: nil,
            is_hand_raised: nil
end

defmodule Sexy.TDL.Method.GetVideoChatInviteLink do
  @moduledoc """
  Returns an invite link to a video chat in a public chat

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | can_self_unmute | bool | Pass true if the invite link needs to contain an invite hash, passing which to joinVideoChat would allow the invited user to unmute themselves. Requires groupCall.can_be_managed right |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_video_chat_invite_link.html).
  """

  defstruct "@type": "getVideoChatInviteLink",
            "@extra": nil,
            group_call_id: nil,
            can_self_unmute: nil
end

defmodule Sexy.TDL.Method.BuyGiftUpgrade do
  @moduledoc """
  Pays for the upgrade of a regular gift that is owned by another user or channel chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that owns the gift |
  | prepaid_upgrade_hash | string | Prepaid upgrade hash as received along with the gift |
  | star_count | number | The Telegram Star amount the user agreed to pay for the upgrade; must be equal to gift.upgrade_star_count |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1buy_gift_upgrade.html).
  """

  defstruct "@type": "buyGiftUpgrade",
            "@extra": nil,
            owner_id: nil,
            prepaid_upgrade_hash: nil,
            star_count: nil
end

defmodule Sexy.TDL.Method.LoadActiveStories do
  @moduledoc """
  Loads more active stories from a story list. The loaded stories will be sent through updates. Active stories are sorted by the pair (active_stories.order, active_stories.chat_id) in descending order. Returns a 404 error if all active stories have been loaded

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_list | StoryList | The story list in which to load active stories |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_active_stories.html).
  """

  defstruct "@type": "loadActiveStories", "@extra": nil, story_list: nil
end

defmodule Sexy.TDL.Method.SendPhoneNumberFirebaseSms do
  @moduledoc """
  Sends a Firebase Authentication SMS to the specified phone number. Works only after receiving a code of the type authenticationCodeTypeFirebaseAndroid or authenticationCodeTypeFirebaseIos

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | token | string | Play Integrity API or SafetyNet Attestation API token for the Android application, or secret from a push notification for the iOS application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_phone_number_firebase_sms.html).
  """

  defstruct "@type": "sendPhoneNumberFirebaseSms", "@extra": nil, token: nil
end

defmodule Sexy.TDL.Method.GetUpgradedGift do
  @moduledoc """
  Returns information about an upgraded gift by its name

  Answer: `Sexy.TDL.Object.UpgradedGift`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Unique name of the upgraded gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_upgraded_gift.html).
  """

  defstruct "@type": "getUpgradedGift", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.GetSavedMessagesTopicMessageByDate do
  @moduledoc """
  Returns the last message sent in a Saved Messages topic no later than the specified date

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | saved_messages_topic_id | number | Identifier of the Saved Messages topic whose message will be returned |
  | date | number | Point in time (Unix timestamp) relative to which to search for messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_saved_messages_topic_message_by_date.html).
  """

  defstruct "@type": "getSavedMessagesTopicMessageByDate",
            "@extra": nil,
            saved_messages_topic_id: nil,
            date: nil
end

defmodule Sexy.TDL.Method.RemoveSearchedForTag do
  @moduledoc """
  Removes a hashtag or a cashtag from the list of recently searched for hashtags or cashtags

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | tag | string | Hashtag or cashtag to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_searched_for_tag.html).
  """

  defstruct "@type": "removeSearchedForTag", "@extra": nil, tag: nil
end

defmodule Sexy.TDL.Method.ToggleUsernameIsActive do
  @moduledoc """
  Changes the active state for a username of the current user. The editable username can't be disabled. May return an error with a message "USERNAMES_ACTIVE_TOO_MUCH" if the maximum number of active usernames has been reached

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | username | string | The username to change |
  | is_active | bool | Pass true to activate the username; pass false to disable it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_username_is_active.html).
  """

  defstruct "@type": "toggleUsernameIsActive", "@extra": nil, username: nil, is_active: nil
end

defmodule Sexy.TDL.Method.GetNewsfeedInterestCategories do
  @moduledoc """
  Returns the list of interest categories, which are used to recommend messages for the newsfeed, and the categories chosen by the current user

  Answer: `Sexy.TDL.Object.NewsfeedInterestCategories`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_newsfeed_interest_categories.html).
  """

  defstruct "@type": "getNewsfeedInterestCategories", "@extra": nil
end

defmodule Sexy.TDL.Method.GetBasicGroup do
  @moduledoc """
  Returns information about a basic group by its identifier. This is an offline method if the current user is not a bot

  Answer: `Sexy.TDL.Object.BasicGroup`

  | Name | Type | Description |
  |------|------| ------------|
  | basic_group_id | number | Basic group identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_basic_group.html).
  """

  defstruct "@type": "getBasicGroup", "@extra": nil, basic_group_id: nil
end

defmodule Sexy.TDL.Method.ProcessWebProxyCarrierMessage do
  @moduledoc """
  Passes a message, which the page of a web proxy carrier passed to postMessage of the bridge object, to TDLib. Must be called in the order in which the messages were passed. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | carrier_id | number | Identifier of the carrier |
  | message | WebProxyCarrierMessage | The received message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_web_proxy_carrier_message.html).
  """

  defstruct "@type": "processWebProxyCarrierMessage", "@extra": nil, carrier_id: nil, message: nil
end

defmodule Sexy.TDL.Method.SetChatBackground do
  @moduledoc """
  Sets the background in a specific chat. Supported only in private and secret chats with non-deleted users, and in chats with a sufficient boost level and can_change_info administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | background | InputBackground | The input background to use; pass null to create a new filled or chat theme background |
  | type | BackgroundType | Background type; pass null to use the default background type for the chosen background; backgroundTypeChatTheme isn't supported for private and secret chats. Use chatBoostLevelFeatures.chat_theme_background_count and chatBoostLevelFeatures.can_set_custom_background to check whether the background type can be set in the boosted chat |
  | dark_theme_dimming | number | Dimming of the background in dark themes, as a percentage; 0-100. Applied only to Wallpaper and Fill types of background |
  | only_for_self | bool | Pass true to set the background only for self; pass false to set the background for all chat users. Always false for backgrounds set in boosted chats. The background can be set for both users only by Telegram Premium users and if the set background isn't of the type inputBackgroundPrevious |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_background.html).
  """

  defstruct "@type": "setChatBackground",
            "@extra": nil,
            chat_id: nil,
            background: nil,
            type: nil,
            dark_theme_dimming: nil,
            only_for_self: nil
end

defmodule Sexy.TDL.Method.SendTonCenterApiRequest do
  @moduledoc """
  Sends a request to the TON Center API and returns its response in JSON format

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | endpoint | string | The path of the requested endpoint. See https://toncenter.com/api/v3/index.html for the list of supported endpoints |
  | type | TonCenterApiRequestType | Type of the request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_ton_center_api_request.html).
  """

  defstruct "@type": "sendTonCenterApiRequest", "@extra": nil, endpoint: nil, type: nil
end

defmodule Sexy.TDL.Method.SearchChatRecentLocationMessages do
  @moduledoc """
  Returns information about the recent live locations of chat members that were sent to the chat. Returns at most one live location message per user

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | limit | number | The maximum number of messages to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_chat_recent_location_messages.html).
  """

  defstruct "@type": "searchChatRecentLocationMessages", "@extra": nil, chat_id: nil, limit: nil
end

defmodule Sexy.TDL.Method.GetPaidMessageRevenue do
  @moduledoc """
  Returns the total number of Telegram Stars received by the current user for paid messages from the given user

  Answer: `Sexy.TDL.Object.StarCount`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_paid_message_revenue.html).
  """

  defstruct "@type": "getPaidMessageRevenue", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.AddFavoriteSticker do
  @moduledoc """
  Adds a new sticker to the list of favorite stickers. The new sticker is added to the top of the list. If the sticker was already in the list, it is removed from the list first. Only stickers belonging to a sticker set or in WEBP or WEBM format can be added to this list. Emoji stickers can't be added to favorite stickers

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker | InputFile | Sticker file to add |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_favorite_sticker.html).
  """

  defstruct "@type": "addFavoriteSticker", "@extra": nil, sticker: nil
end

defmodule Sexy.TDL.Method.GetTonWalletNfts do
  @moduledoc """
  Returns NFTs stored on the TON wallet of the user; can be used only if getOption("can_use_ton_wallet"). The result also includes NFTs of the user that are put up for sale using a fixed-price sale contract

  Answer: `Sexy.TDL.Object.TonNfts`

  | Name | Type | Description |
  |------|------| ------------|
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of NFTs to be returned; must be positive and can't be greater than 20 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_nfts.html).
  """

  defstruct "@type": "getTonWalletNfts", "@extra": nil, offset: nil, limit: nil
end

defmodule Sexy.TDL.Method.StopPendingMessage do
  @moduledoc """
  Stops a pending message generation by a bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the bot |
  | topic_id | MessageTopic | Identifier of the topic in which the action is performed; pass null if none |
  | draft_id | string | Unique identifier of the message draft within the message thread |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1stop_pending_message.html).
  """

  defstruct "@type": "stopPendingMessage",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            draft_id: nil
end

defmodule Sexy.TDL.Method.GetChatRevenueTransactions do
  @moduledoc """
  Returns the list of revenue transactions for a chat. Currently, this method can be used only for channels if supergroupFullInfo.can_get_revenue_statistics == true or bots if userFullInfo.bot_info.can_get_revenue_statistics == true

  Answer: `Sexy.TDL.Object.ChatRevenueTransactions`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | offset | string | Offset of the first transaction to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of transactions to be returned; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_revenue_transactions.html).
  """

  defstruct "@type": "getChatRevenueTransactions",
            "@extra": nil,
            chat_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.DeleteDefaultBackground do
  @moduledoc """
  Deletes the default background for chats

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | for_dark_theme | bool | Pass true if the background is deleted for a dark theme |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_default_background.html).
  """

  defstruct "@type": "deleteDefaultBackground", "@extra": nil, for_dark_theme: nil
end

defmodule Sexy.TDL.Method.UnpinChatMessage do
  @moduledoc """
  Removes a pinned message from a chat; requires can_pin_messages member right if the chat is a basic group or supergroup, or can_edit_messages administrator right if the chat is a channel

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | message_id | number | Identifier of the removed pinned message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1unpin_chat_message.html).
  """

  defstruct "@type": "unpinChatMessage", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.JoinChat do
  @moduledoc """
  Adds the current user as a new member to a chat. Private and secret chats can't be joined using this method

  Answer: one of the group `Sexy.TDL.Object.ChatJoinResult`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1join_chat.html).
  """

  defstruct "@type": "joinChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.LeaveChat do
  @moduledoc """
  Removes the current user from chat members. Private and secret chats can't be left using this method

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1leave_chat.html).
  """

  defstruct "@type": "leaveChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.ClickNewsfeedSponsoredMessage do
  @moduledoc """
  Informs TDLib that the user opened the sponsored chat from a sponsored message in the newsfeed via the button, the name, the chat photo, a mention in the sponsored message text, or the media in the sponsored message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | message_id | number | Identifier of the sponsored message |
  | is_media_click | bool | Pass true if the media was clicked in the sponsored message |
  | from_fullscreen | bool | Pass true if the user expanded the video from the sponsored message fullscreen before the click |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1click_newsfeed_sponsored_message.html).
  """

  defstruct "@type": "clickNewsfeedSponsoredMessage",
            "@extra": nil,
            message_id: nil,
            is_media_click: nil,
            from_fullscreen: nil
end

defmodule Sexy.TDL.Method.SetChatNotificationSettings do
  @moduledoc """
  Changes the notification settings of a chat. Notification settings of a chat with the current user (Saved Messages) can't be changed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | notification_settings | chatNotificationSettings | New notification settings for the chat. If the chat is muted for more than 366 days, it is considered to be muted forever |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_notification_settings.html).
  """

  defstruct "@type": "setChatNotificationSettings",
            "@extra": nil,
            chat_id: nil,
            notification_settings: nil
end

defmodule Sexy.TDL.Method.SearchQuote do
  @moduledoc """
  Searches for a given quote in a text. Returns the start position of the found quote in UTF-16 code units. Returns a 404 error if the quote is not found. Can be called synchronously

  Answer: `Sexy.TDL.Object.FoundPosition`

  | Name | Type | Description |
  |------|------| ------------|
  | text | formattedText | Text in which to search for the quote |
  | quote | formattedText | Quote to search for |
  | quote_position | number | Approximate quote position in UTF-16 code units |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_quote.html).
  """

  defstruct "@type": "searchQuote", "@extra": nil, text: nil, quote: nil, quote_position: nil
end

defmodule Sexy.TDL.Method.GetMarkdownText do
  @moduledoc """
  Replaces text entities with Markdown formatting in a human-friendly format. Entities that can't be represented in Markdown unambiguously are kept as is. Can be called synchronously

  Answer: `Sexy.TDL.Object.FormattedText`

  | Name | Type | Description |
  |------|------| ------------|
  | text | formattedText | The text |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_markdown_text.html).
  """

  defstruct "@type": "getMarkdownText", "@extra": nil, text: nil
end

defmodule Sexy.TDL.Method.GetCommunityBannedMembers do
  @moduledoc """
  Returns members banned in a community; requires can_ban_members administrator right in the community

  Answer: `Sexy.TDL.Object.CommunityBannedMembers`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | query | string | Query to search for |
  | offset | number | Number of members to skip |
  | limit | number | The maximum number of members to be returned; up to 200 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_community_banned_members.html).
  """

  defstruct "@type": "getCommunityBannedMembers",
            "@extra": nil,
            community_id: nil,
            query: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.RevokeChatInviteLink do
  @moduledoc """
  Revokes an invite link for a chat. Available in basic groups, supergroups, and channels. Requires administrator privileges and can_invite_users right in the chat for own links and owner privileges for other links. If a primary link is revoked, then, in addition to the revoked link, the new primary link is returned

  Answer: `Sexy.TDL.Object.ChatInviteLinks`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | invite_link | string | Invite link to be revoked |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1revoke_chat_invite_link.html).
  """

  defstruct "@type": "revokeChatInviteLink", "@extra": nil, chat_id: nil, invite_link: nil
end

defmodule Sexy.TDL.Method.EndGroupCallScreenSharing do
  @moduledoc """
  Ends screen sharing in a joined group call; not supported in live stories

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1end_group_call_screen_sharing.html).
  """

  defstruct "@type": "endGroupCallScreenSharing", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.SetGiftCollectionName do
  @moduledoc """
  Changes the name of a gift collection. If the collection is owned by a channel chat, then requires can_post_messages administrator right in the channel chat. Returns the changed collection

  Answer: `Sexy.TDL.Object.GiftCollection`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that owns the collection |
  | collection_id | number | Identifier of the gift collection |
  | name | string | New name of the collection; 1-12 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_gift_collection_name.html).
  """

  defstruct "@type": "setGiftCollectionName",
            "@extra": nil,
            owner_id: nil,
            collection_id: nil,
            name: nil
end

defmodule Sexy.TDL.Method.SearchUserByPhoneNumber do
  @moduledoc """
  Searches for a user by their phone number. Returns a 404 error if the user can't be found

  Answer: `Sexy.TDL.Object.User`

  | Name | Type | Description |
  |------|------| ------------|
  | phone_number | string | Phone number to search for |
  | only_local | bool | Pass true to get only locally available information without sending network requests |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_user_by_phone_number.html).
  """

  defstruct "@type": "searchUserByPhoneNumber", "@extra": nil, phone_number: nil, only_local: nil
end

defmodule Sexy.TDL.Method.SetArchiveChatListSettings do
  @moduledoc """
  Changes settings for automatic moving of chats to and from the Archive chat list

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | settings | archiveChatListSettings | New settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_archive_chat_list_settings.html).
  """

  defstruct "@type": "setArchiveChatListSettings", "@extra": nil, settings: nil
end

defmodule Sexy.TDL.Method.SetStoryPrivacySettings do
  @moduledoc """
  Changes the privacy settings of a story. The method can be called only for stories posted on behalf of the current user and if story.can_set_privacy_settings == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_id | number | Identifier of the story |
  | privacy_settings | StoryPrivacySettings | The new privacy settings for the story |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_story_privacy_settings.html).
  """

  defstruct "@type": "setStoryPrivacySettings",
            "@extra": nil,
            story_id: nil,
            privacy_settings: nil
end

defmodule Sexy.TDL.Method.GetLogTags do
  @moduledoc """
  Returns the list of available TDLib internal log tags, for example, ["actor", "binlog", "connections", "notifications", "proxy"]. Can be called synchronously

  Answer: `Sexy.TDL.Object.LogTags`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_log_tags.html).
  """

  defstruct "@type": "getLogTags", "@extra": nil
end

defmodule Sexy.TDL.Method.DeleteGift do
  @moduledoc """
  Deletes a gift without receiving Telegram Stars for it. Use receivedGift.can_be_deleted or messageGift.can_be_deleted to check whether the gift can be deleted. The gift may be deleted even if it can still be sold using sellGift

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request; for bots only |
  | received_gift_id | string | Identifier of the gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_gift.html).
  """

  defstruct "@type": "deleteGift",
            "@extra": nil,
            business_connection_id: nil,
            received_gift_id: nil
end

defmodule Sexy.TDL.Method.GetInlineQueryResults do
  @moduledoc """
  Sends an inline query to a bot and returns its results. Returns an error with code 502 if the bot fails to answer the query before the query timeout expires

  Answer: `Sexy.TDL.Object.InlineQueryResults`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | chat_id | number | Identifier of the chat where the query was sent |
  | user_location | location | Location of the user; pass null if unknown or the bot doesn't need the user's location |
  | query | string | Text of the query |
  | offset | string | Offset of the first entry to return; use an empty string to get the first chunk of results |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_inline_query_results.html).
  """

  defstruct "@type": "getInlineQueryResults",
            "@extra": nil,
            bot_user_id: nil,
            chat_id: nil,
            user_location: nil,
            query: nil,
            offset: nil
end

defmodule Sexy.TDL.Method.GetTonWalletStakeTransaction do
  @moduledoc """
  Returns a transaction for staking of TON Grams from the TON wallet of the current user; can be used only if getOption("can_use_ton_wallet_staking"). The staked amount is 1000000000 less than the amount attached to the transaction; the rest will be returned to the wallet

  Answer: `Sexy.TDL.Object.TonWalletStakingTransaction`

  | Name | Type | Description |
  |------|------| ------------|
  | amount | string | The amount to be attached to the transaction, in the smallest units of TON Grams; must be greater than 1000000000. Ignored if stake_all is true |
  | stake_all | bool | Pass true to stake the whole balance of the wallet except the amount reserved for a future withdrawal |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_stake_transaction.html).
  """

  defstruct "@type": "getTonWalletStakeTransaction", "@extra": nil, amount: nil, stake_all: nil
end

defmodule Sexy.TDL.Method.SetVideoChatDefaultParticipant do
  @moduledoc """
  Changes the default participant identifier on whose behalf a video chat in the chat will be joined

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | default_participant_id | MessageSender | Default group call participant identifier to join the video chats in the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_video_chat_default_participant.html).
  """

  defstruct "@type": "setVideoChatDefaultParticipant",
            "@extra": nil,
            chat_id: nil,
            default_participant_id: nil
end

defmodule Sexy.TDL.Method.SetBotProfilePhoto do
  @moduledoc """
  Changes a profile photo for a bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | photo | InputChatPhoto | Profile photo to set; pass null to delete the chat photo |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_bot_profile_photo.html).
  """

  defstruct "@type": "setBotProfilePhoto", "@extra": nil, bot_user_id: nil, photo: nil
end

defmodule Sexy.TDL.Method.ReportStory do
  @moduledoc """
  Reports a story to the Telegram moderators

  Answer: one of the group `Sexy.TDL.Object.ReportStoryResult`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | The identifier of the poster of the story to report |
  | story_id | number | The identifier of the story to report |
  | option_id | bytes | Option identifier chosen by the user; leave empty for the initial request |
  | text | string | Additional report details; 0-1024 characters; leave empty for the initial request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_story.html).
  """

  defstruct "@type": "reportStory",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            option_id: nil,
            text: nil
end

defmodule Sexy.TDL.Method.SearchChatsOnServer do
  @moduledoc """
  Searches for the specified query in the title and username of already known chats via a request to the server. Returns chats in the order seen in the main chat list

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for |
  | type_filter | SearchChatTypeFilter | Additional filter for the type of the chats to be returned; pass null to search for chats of all types |
  | limit | number | The maximum number of chats to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_chats_on_server.html).
  """

  defstruct "@type": "searchChatsOnServer",
            "@extra": nil,
            query: nil,
            type_filter: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetBusinessConnectedBot do
  @moduledoc """
  Returns information about the business bot that is connected to the current user account. Returns a 404 error if there is no connected bot

  Answer: `Sexy.TDL.Object.BusinessConnectedBotInfo`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_business_connected_bot.html).
  """

  defstruct "@type": "getBusinessConnectedBot", "@extra": nil
end

defmodule Sexy.TDL.Method.ToggleGroupCallScreenSharingIsPaused do
  @moduledoc """
  Pauses or unpauses screen sharing in a joined group call; not supported in live stories

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | is_paused | bool | Pass true to pause screen sharing; pass false to unpause it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_group_call_screen_sharing_is_paused.html).
  """

  defstruct "@type": "toggleGroupCallScreenSharingIsPaused",
            "@extra": nil,
            group_call_id: nil,
            is_paused: nil
end

defmodule Sexy.TDL.Method.GetTonWalletSecretPhrase do
  @moduledoc """
  Returns the secret phrase of the user's TON wallet. Works only if tonWalletState.can_export_phrase is true

  Answer: `Sexy.TDL.Object.TonWalletSecretPhrase`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | Password of the current user; pass an empty string unless an error with a message "PASSWORD_MISSING" was received for a passwordless request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_secret_phrase.html).
  """

  defstruct "@type": "getTonWalletSecretPhrase", "@extra": nil, password: nil
end

defmodule Sexy.TDL.Method.GetReceivedGift do
  @moduledoc """
  Returns information about a received gift

  Answer: `Sexy.TDL.Object.ReceivedGift`

  | Name | Type | Description |
  |------|------| ------------|
  | received_gift_id | string | Identifier of the gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_received_gift.html).
  """

  defstruct "@type": "getReceivedGift", "@extra": nil, received_gift_id: nil
end

defmodule Sexy.TDL.Method.DeleteChatMessagesBySender do
  @moduledoc """
  Deletes all messages sent by the specified message sender in a chat. Supported only for supergroups; requires can_delete_messages administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | sender_id | MessageSender | Identifier of the sender of messages to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat_messages_by_sender.html).
  """

  defstruct "@type": "deleteChatMessagesBySender", "@extra": nil, chat_id: nil, sender_id: nil
end

defmodule Sexy.TDL.Method.CancelPasswordReset do
  @moduledoc """
  Cancels the reset of the 2-step verification password. The method can be called if passwordState.pending_reset_date > 0

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1cancel_password_reset.html).
  """

  defstruct "@type": "cancelPasswordReset", "@extra": nil
end

defmodule Sexy.TDL.Method.TestNetwork do
  @moduledoc """
  Sends a simple network request to the Telegram servers; for testing only. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_network.html).
  """

  defstruct "@type": "testNetwork", "@extra": nil
end

defmodule Sexy.TDL.Method.ReorderStoryAlbumStories do
  @moduledoc """
  Changes the order of stories in an album. If the album is owned by a supergroup or a channel chat, then requires can_edit_stories administrator right in the chat. Returns the changed album

  Answer: `Sexy.TDL.Object.StoryAlbum`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that owns the stories |
  | story_album_id | number | Identifier of the story album |
  | story_ids | number[] | Identifiers of the stories to move to the beginning of the album. All other stories are placed in the current order after the specified stories |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_story_album_stories.html).
  """

  defstruct "@type": "reorderStoryAlbumStories",
            "@extra": nil,
            chat_id: nil,
            story_album_id: nil,
            story_ids: nil
end

defmodule Sexy.TDL.Method.OpenMessageContent do
  @moduledoc """
  Informs TDLib that the message content has been opened (e.g., the user has opened a photo, video, document, location, or venue, or has listened to an audio file or voice note message). An updateMessageContentOpened update will be generated if something has changed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the message |
  | message_id | number | Identifier of the message with the opened content |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1open_message_content.html).
  """

  defstruct "@type": "openMessageContent", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.RemoveBusinessConnectedBotFromChat do
  @moduledoc """
  Removes the connected business bot from a specific chat by adding the chat to businessRecipients.excluded_chat_ids

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_business_connected_bot_from_chat.html).
  """

  defstruct "@type": "removeBusinessConnectedBotFromChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.CheckWalletBotBalance do
  @moduledoc """
  Returns information about the balance of the current user in the bot https://t.me/walt; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.WalletBotBalance`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_wallet_bot_balance.html).
  """

  defstruct "@type": "checkWalletBotBalance", "@extra": nil
end

defmodule Sexy.TDL.Method.DeclineOauthRequest do
  @moduledoc """
  Declines an OAuth authorization request

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | url | string | URL of the OAuth deep link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1decline_oauth_request.html).
  """

  defstruct "@type": "declineOauthRequest", "@extra": nil, url: nil
end

defmodule Sexy.TDL.Method.GetPremiumStickers do
  @moduledoc """
  Returns premium stickers from regular sticker sets

  Answer: `Sexy.TDL.Object.Stickers`

  | Name | Type | Description |
  |------|------| ------------|
  | limit | number | The maximum number of stickers to be returned; 0-100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_premium_stickers.html).
  """

  defstruct "@type": "getPremiumStickers", "@extra": nil, limit: nil
end

defmodule Sexy.TDL.Method.AnswerPreCheckoutQuery do
  @moduledoc """
  Sets the result of a pre-checkout query; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | pre_checkout_query_id | string | Identifier of the pre-checkout query |
  | error_message | string | An error message; empty on success |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_pre_checkout_query.html).
  """

  defstruct "@type": "answerPreCheckoutQuery",
            "@extra": nil,
            pre_checkout_query_id: nil,
            error_message: nil
end

defmodule Sexy.TDL.Method.AnswerGuestQuery do
  @moduledoc """
  Sets the result of a guest query; for bots only

  Answer: `Sexy.TDL.Object.InlineMessageId`

  | Name | Type | Description |
  |------|------| ------------|
  | guest_query_id | string | Identifier of the guest query |
  | result | InputInlineQueryResult | The result of the query |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_guest_query.html).
  """

  defstruct "@type": "answerGuestQuery", "@extra": nil, guest_query_id: nil, result: nil
end

defmodule Sexy.TDL.Method.EditChatSubscriptionInviteLink do
  @moduledoc """
  Edits a subscription invite link for a channel chat. Requires can_invite_users right in the chat for own links and owner privileges for other links

  Answer: `Sexy.TDL.Object.ChatInviteLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | invite_link | string | Invite link to be edited |
  | name | string | Invite link name; 0-32 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_chat_subscription_invite_link.html).
  """

  defstruct "@type": "editChatSubscriptionInviteLink",
            "@extra": nil,
            chat_id: nil,
            invite_link: nil,
            name: nil
end

defmodule Sexy.TDL.Method.ToggleBotUsernameIsActive do
  @moduledoc """
  Changes the active state for a username of a bot. The editable username can be disabled only if there are other active usernames. May return an error with a message "USERNAMES_ACTIVE_TOO_MUCH" if the maximum number of active usernames has been reached. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | username | string | The username to change |
  | is_active | bool | Pass true to activate the username; pass false to disable it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_bot_username_is_active.html).
  """

  defstruct "@type": "toggleBotUsernameIsActive",
            "@extra": nil,
            bot_user_id: nil,
            username: nil,
            is_active: nil
end

defmodule Sexy.TDL.Method.AddChatMember do
  @moduledoc """
  Adds a new member to a chat; requires can_invite_users member right. Members can't be added to private or secret chats. Returns information about members who weren't added

  Answer: `Sexy.TDL.Object.FailedToAddMembers`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | user_id | number | Identifier of the user |
  | forward_limit | number | The number of earlier messages from the chat to be forwarded to the new member; up to 100. Ignored for supergroups and channels, or if the added user is a bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_chat_member.html).
  """

  defstruct "@type": "addChatMember",
            "@extra": nil,
            chat_id: nil,
            user_id: nil,
            forward_limit: nil
end

defmodule Sexy.TDL.Method.SetNewsfeedInterestCategories do
  @moduledoc """
  Changes the list of interest categories chosen by the current user, which are used to recommend messages for the newsfeed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | category_ids | number[] | Identifiers of the chosen interest categories; replaces the previously chosen categories |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_newsfeed_interest_categories.html).
  """

  defstruct "@type": "setNewsfeedInterestCategories", "@extra": nil, category_ids: nil
end

defmodule Sexy.TDL.Method.SetChatMessageSender do
  @moduledoc """
  Selects a message sender to send messages in a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_sender_id | MessageSender | New message sender for the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_message_sender.html).
  """

  defstruct "@type": "setChatMessageSender", "@extra": nil, chat_id: nil, message_sender_id: nil
end

defmodule Sexy.TDL.Method.SetStickerKeywords do
  @moduledoc """
  Changes the list of keywords of a sticker. The sticker must belong to a regular or custom emoji sticker set that is owned by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker | InputFile | Sticker |
  | keywords | string[] | List of up to 20 keywords with a total length of up to 64 characters, which can be used to find the sticker |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_sticker_keywords.html).
  """

  defstruct "@type": "setStickerKeywords", "@extra": nil, sticker: nil, keywords: nil
end

defmodule Sexy.TDL.Method.SetChatDraftMessage do
  @moduledoc """
  Changes the draft message in a chat or a topic

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | topic_id | MessageTopic | Topic in which the draft will be changed; pass null to change the draft for the chat itself |
  | draft_message | draftMessage | New draft message; pass null to remove the draft |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_draft_message.html).
  """

  defstruct "@type": "setChatDraftMessage",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            draft_message: nil
end

defmodule Sexy.TDL.Method.SendCustomRequest do
  @moduledoc """
  Sends a custom request; for bots only

  Answer: `Sexy.TDL.Object.CustomRequestResult`

  | Name | Type | Description |
  |------|------| ------------|
  | method | string | The method name |
  | parameters | string | JSON-serialized method parameters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_custom_request.html).
  """

  defstruct "@type": "sendCustomRequest", "@extra": nil, method: nil, parameters: nil
end

defmodule Sexy.TDL.Method.GetBankCardInfo do
  @moduledoc """
  Returns information about a bank card

  Answer: `Sexy.TDL.Object.BankCardInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | bank_card_number | string | The bank card number |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bank_card_info.html).
  """

  defstruct "@type": "getBankCardInfo", "@extra": nil, bank_card_number: nil
end

defmodule Sexy.TDL.Method.OpenGiftAuction do
  @moduledoc """
  Informs TDLib that a gift auction was opened by the user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_id | string | Identifier of the gift whose auction was opened |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1open_gift_auction.html).
  """

  defstruct "@type": "openGiftAuction", "@extra": nil, gift_id: nil
end

defmodule Sexy.TDL.Method.SetLiveStoryMessageSender do
  @moduledoc """
  Selects a message sender to send messages in a live story call

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | message_sender_id | MessageSender | New message sender for the group call |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_live_story_message_sender.html).
  """

  defstruct "@type": "setLiveStoryMessageSender",
            "@extra": nil,
            group_call_id: nil,
            message_sender_id: nil
end

defmodule Sexy.TDL.Method.GetLoginUrl do
  @moduledoc """
  Returns an HTTP URL that can be used to automatically authorize the user on a website after clicking an inline button of the type inlineKeyboardButtonTypeLoginUrl. Use the method getLoginUrlInfo to find whether a prior user confirmation is needed. If an error is returned, then the button must be handled as an ordinary URL button

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the message with the button |
  | message_id | number | Message identifier of the message with the button |
  | button_id | number | Button identifier |
  | allow_write_access | bool | Pass true to allow the bot to send messages to the current user. Phone number access can't be requested using the button |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_login_url.html).
  """

  defstruct "@type": "getLoginUrl",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            button_id: nil,
            allow_write_access: nil
end

defmodule Sexy.TDL.Method.GetGramWithdrawalUrl do
  @moduledoc """
  Returns a URL for TON Gram withdrawal from the current user's account. The user must have at least 10 Grams to withdraw and can withdraw up to 100000 Grams in one transaction

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | The 2-step verification password of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gram_withdrawal_url.html).
  """

  defstruct "@type": "getGramWithdrawalUrl", "@extra": nil, password: nil
end

defmodule Sexy.TDL.Method.AddProfileAudio do
  @moduledoc """
  Adds an audio file to the beginning of the profile audio files of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | audio | inputAudio | The audio to add |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_profile_audio.html).
  """

  defstruct "@type": "addProfileAudio", "@extra": nil, audio: nil
end

defmodule Sexy.TDL.Method.ShareUsersWithBot do
  @moduledoc """
  Shares users after pressing a keyboardButtonTypeRequestUsers or keyboardButtonTypeRequestManagedBot button with the bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | source | KeyboardButtonSource | Source of the button |
  | button_id | number | Identifier of the button |
  | shared_user_ids | number[] | Identifiers of the shared users |
  | only_check | bool | Pass true to check that the users can be shared by the button instead of actually sharing them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1share_users_with_bot.html).
  """

  defstruct "@type": "shareUsersWithBot",
            "@extra": nil,
            source: nil,
            button_id: nil,
            shared_user_ids: nil,
            only_check: nil
end

defmodule Sexy.TDL.Method.GetNetworkStatistics do
  @moduledoc """
  Returns network data usage statistics. Can be called before authorization

  Answer: `Sexy.TDL.Object.NetworkStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | only_current | bool | Pass true to get statistics only for the current library launch |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_network_statistics.html).
  """

  defstruct "@type": "getNetworkStatistics", "@extra": nil, only_current: nil
end

defmodule Sexy.TDL.Method.DeleteGroupCallMessages do
  @moduledoc """
  Deletes messages in a group call; for live story calls only. Requires groupCallMessage.can_be_deleted right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | message_ids | number[] | Identifiers of the messages to be deleted |
  | report_spam | bool | Pass true to report the messages as spam |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_group_call_messages.html).
  """

  defstruct "@type": "deleteGroupCallMessages",
            "@extra": nil,
            group_call_id: nil,
            message_ids: nil,
            report_spam: nil
end

defmodule Sexy.TDL.Method.LogOut do
  @moduledoc """
  Closes the TDLib instance after a proper logout. Requires an available network connection. All local data will be destroyed. After the logout completes, updateAuthorizationState with authorizationStateClosed will be sent

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1log_out.html).
  """

  defstruct "@type": "logOut", "@extra": nil
end

defmodule Sexy.TDL.Method.SearchSecretMessages do
  @moduledoc """
  Searches for messages in secret chats. Returns the results in reverse chronological order. For optimal performance, the number of returned messages is chosen by TDLib

  Answer: `Sexy.TDL.Object.FoundMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which to search. Specify 0 to search in all secret chats |
  | query | string | Query to search for. If empty, searchChatMessages must be used instead |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of messages to be returned; up to 100. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |
  | filter | SearchMessagesFilter | Additional filter for messages to search; pass null to search for all messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_secret_messages.html).
  """

  defstruct "@type": "searchSecretMessages",
            "@extra": nil,
            chat_id: nil,
            query: nil,
            offset: nil,
            limit: nil,
            filter: nil
end

defmodule Sexy.TDL.Method.AnswerTonConnectRequest do
  @moduledoc """
  Sends an answer for a request received through TON Connect

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Unique identifier of the TON Connect session |
  | message_id | number | Identifier of the message with the request |
  | trace_id | string | Identifier to trace the request |
  | body | bytes | Body of the response |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_ton_connect_request.html).
  """

  defstruct "@type": "answerTonConnectRequest",
            "@extra": nil,
            session_id: nil,
            message_id: nil,
            trace_id: nil,
            body: nil
end

defmodule Sexy.TDL.Method.RecoverPassword do
  @moduledoc """
  Recovers the 2-step verification password using a recovery code sent to an email address that was previously set up

  Answer: `Sexy.TDL.Object.PasswordState`

  | Name | Type | Description |
  |------|------| ------------|
  | recovery_code | string | Recovery code to check |
  | new_password | string | New 2-step verification password of the user; may be empty to remove the password |
  | new_hint | string | New password hint; may be empty |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1recover_password.html).
  """

  defstruct "@type": "recoverPassword",
            "@extra": nil,
            recovery_code: nil,
            new_password: nil,
            new_hint: nil
end

defmodule Sexy.TDL.Method.ReadAllChatMentions do
  @moduledoc """
  Marks all mentions in a chat as read

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_all_chat_mentions.html).
  """

  defstruct "@type": "readAllChatMentions", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.AddChatToList do
  @moduledoc """
  Adds a chat to a chat list. A chat can't be simultaneously in the Main and Archive chat lists, so it is automatically removed from the other one if needed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | chat_list | ChatList | The chat list. Use getChatListsToAddChat to get suitable chat lists |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_chat_to_list.html).
  """

  defstruct "@type": "addChatToList", "@extra": nil, chat_id: nil, chat_list: nil
end

defmodule Sexy.TDL.Method.GetChatFolderNewChats do
  @moduledoc """
  Returns new chats added to a shareable chat folder by its owner. The method must be called at most once in getOption("chat_folder_new_chats_update_period") for the given chat folder

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_folder_new_chats.html).
  """

  defstruct "@type": "getChatFolderNewChats", "@extra": nil, chat_folder_id: nil
end

defmodule Sexy.TDL.Method.ComposeRichMessageWithAi do
  @moduledoc """
  Changes a rich message using an AI model. May return an error with a message "AICOMPOSE_FLOOD_PREMIUM" if Telegram Premium is required to send further requests

  Answer: `Sexy.TDL.Object.RichMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | message | inputRichMessage | The original message |
  | translate_to_language_code | string | Pass a language code to which the text will be translated; pass an empty string if translation isn't needed. See translateText.to_language_code for the list of supported values |
  | style_name | string | Name of the style of the resulting text; handle updateTextCompositionStyles to get the list of supported styles; pass an empty string to keep the current style of the text or if a custom prompt is used |
  | custom_prompt | string | Custom prompt that will be used instead of style_name; 0-getOption("text_composition_style_prompt_length_max") characters |
  | add_emojis | bool | Pass true to add emoji to the text |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1compose_rich_message_with_ai.html).
  """

  defstruct "@type": "composeRichMessageWithAi",
            "@extra": nil,
            message: nil,
            translate_to_language_code: nil,
            style_name: nil,
            custom_prompt: nil,
            add_emojis: nil
end

defmodule Sexy.TDL.Method.AcceptCall do
  @moduledoc """
  Accepts an incoming call

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | call_id | number | Call identifier |
  | protocol | callProtocol | The call protocols supported by the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1accept_call.html).
  """

  defstruct "@type": "acceptCall", "@extra": nil, call_id: nil, protocol: nil
end

defmodule Sexy.TDL.Method.SetSupergroupUnrestrictBoostCount do
  @moduledoc """
  Changes the number of times the supergroup must be boosted by a user to ignore slow mode and chat permission restrictions; requires can_restrict_members administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup |
  | unrestrict_boost_count | number | New value of the unrestrict_boost_count supergroup setting; 0-8. Use 0 to remove the setting |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_supergroup_unrestrict_boost_count.html).
  """

  defstruct "@type": "setSupergroupUnrestrictBoostCount",
            "@extra": nil,
            supergroup_id: nil,
            unrestrict_boost_count: nil
end

defmodule Sexy.TDL.Method.CheckRecoveryEmailAddressCode do
  @moduledoc """
  Checks the 2-step verification recovery email address verification code

  Answer: `Sexy.TDL.Object.PasswordState`

  | Name | Type | Description |
  |------|------| ------------|
  | code | string | Verification code to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_recovery_email_address_code.html).
  """

  defstruct "@type": "checkRecoveryEmailAddressCode", "@extra": nil, code: nil
end

defmodule Sexy.TDL.Method.GetForumTopics do
  @moduledoc """
  Returns found forum topics in a forum supergroup chat or a chat with a bot with topics. This is a temporary method for getting information about the topic list from the server

  Answer: `Sexy.TDL.Object.ForumTopics`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | query | string | Query to search for in the forum topic's name |
  | icon_custom_emoji_id | string | If non-zero, then only topics with the icon with the given custom emoji identifier will be returned; must be 0 in chats with bots |
  | exclude_open | bool | Pass true to exclude open topics; must be false in chats with bots |
  | exclude_closed | bool | Pass true to exclude closed topics; must be false in chats with bots |
  | offset_date | number | The date starting from which the results need to be fetched. Use 0 or any date in the future to get results from the last topic |
  | offset_message_id | number | The message identifier of the last message in the last found topic, or 0 for the first request |
  | offset_forum_topic_id | number | The forum topic identifier of the last found topic, or 0 for the first request |
  | limit | number | The maximum number of forum topics to be returned; up to 100. For optimal performance, the number of returned forum topics is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_forum_topics.html).
  """

  defstruct "@type": "getForumTopics",
            "@extra": nil,
            chat_id: nil,
            query: nil,
            icon_custom_emoji_id: nil,
            exclude_open: nil,
            exclude_closed: nil,
            offset_date: nil,
            offset_message_id: nil,
            offset_forum_topic_id: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.SetMessageSenderBotVerification do
  @moduledoc """
  Changes the verification status of a user or a chat by an owned bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the owned bot that will verify the user or the chat |
  | verified_id | MessageSender | Identifier of the user or the supergroup or channel chat that will be verified by the bot |
  | custom_description | formattedText | Custom description of the verification reason; 0-getOption("bot_verification_custom_description_length_max") characters. Only TextUrl entities are supported. If empty, then "was verified by organization "organization_name"" will be used as the description. Can be specified only if the bot is allowed to provide a custom description |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_message_sender_bot_verification.html).
  """

  defstruct "@type": "setMessageSenderBotVerification",
            "@extra": nil,
            bot_user_id: nil,
            verified_id: nil,
            custom_description: nil
end

defmodule Sexy.TDL.Method.RemoveChatActionBar do
  @moduledoc """
  Removes a chat action bar without any other action

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_chat_action_bar.html).
  """

  defstruct "@type": "removeChatActionBar", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetGroupCallStreamSegment do
  @moduledoc """
  Returns a file with a segment of a video chat or live story in a modified OGG format for audio or MPEG-4 format for video

  Answer: `Sexy.TDL.Object.Data`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | time_offset | number | Point in time when the stream segment begins; Unix timestamp in milliseconds |
  | scale | number | Segment duration scale; 0-1. Segment's duration is 1000/(2**scale) milliseconds |
  | channel_id | number | Identifier of an audio/video channel to get as received from tgcalls |
  | video_quality | GroupCallVideoQuality | Video quality as received from tgcalls; pass null to get the worst available quality |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_group_call_stream_segment.html).
  """

  defstruct "@type": "getGroupCallStreamSegment",
            "@extra": nil,
            group_call_id: nil,
            time_offset: nil,
            scale: nil,
            channel_id: nil,
            video_quality: nil
end

defmodule Sexy.TDL.Method.SendCallRating do
  @moduledoc """
  Sends a call rating

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | call_id | InputCall | Call identifier |
  | rating | number | Call rating; 1-5 |
  | comment | string | An optional user comment if the rating is less than 5 |
  | problems | CallProblem[] | List of the exact types of problems with the call, specified by the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_call_rating.html).
  """

  defstruct "@type": "sendCallRating",
            "@extra": nil,
            call_id: nil,
            rating: nil,
            comment: nil,
            problems: nil
end

defmodule Sexy.TDL.Method.SetChatTheme do
  @moduledoc """
  Changes the chat theme. Supported only in private and secret chats

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | theme | InputChatTheme | New chat theme; pass null to return the default theme |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_theme.html).
  """

  defstruct "@type": "setChatTheme", "@extra": nil, chat_id: nil, theme: nil
end

defmodule Sexy.TDL.Method.CreateInvoiceLink do
  @moduledoc """
  Creates a link for the given invoice; for bots only

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request |
  | invoice | InputMessageContent | Information about the invoice of the type inputMessageInvoice |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_invoice_link.html).
  """

  defstruct "@type": "createInvoiceLink", "@extra": nil, business_connection_id: nil, invoice: nil
end

defmodule Sexy.TDL.Method.SendTextMessageDraft do
  @moduledoc """
  Sends a draft for a text message being generated; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_id | number | The identifier of the forum topic in which the message will be sent; pass 0 if none |
  | draft_id | string | Unique identifier of the draft |
  | can_stop | bool | Pass true to show the user a button to stop further drafts |
  | keep_on_stop | bool | Pass true to keep the current draft when the user stops further generation |
  | text | formattedText | Draft text of the message; pass null to show a "Thinking..." placeholder |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_text_message_draft.html).
  """

  defstruct "@type": "sendTextMessageDraft",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil,
            draft_id: nil,
            can_stop: nil,
            keep_on_stop: nil,
            text: nil
end

defmodule Sexy.TDL.Method.GetAuthenticationPasskeyParameters do
  @moduledoc """
  Returns parameters for authentication using a passkey as a JSON-serialized string

  Answer: `Sexy.TDL.Object.Text`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_authentication_passkey_parameters.html).
  """

  defstruct "@type": "getAuthenticationPasskeyParameters", "@extra": nil
end

defmodule Sexy.TDL.Method.GetInstalledBackgrounds do
  @moduledoc """
  Returns backgrounds installed by the user

  Answer: `Sexy.TDL.Object.Backgrounds`

  | Name | Type | Description |
  |------|------| ------------|
  | for_dark_theme | bool | Pass true to order returned backgrounds for a dark theme |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_installed_backgrounds.html).
  """

  defstruct "@type": "getInstalledBackgrounds", "@extra": nil, for_dark_theme: nil
end

defmodule Sexy.TDL.Method.AddStickerToSet do
  @moduledoc """
  Adds a new sticker to a set

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Sticker set owner; ignored for regular users |
  | name | string | Sticker set name. The sticker set must be owned by the current user, and contain fewer than 200 stickers for custom emoji sticker sets and fewer than 120 otherwise |
  | sticker | newSticker | Sticker to add to the set |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_sticker_to_set.html).
  """

  defstruct "@type": "addStickerToSet", "@extra": nil, user_id: nil, name: nil, sticker: nil
end

defmodule Sexy.TDL.Method.SetBusinessStartPage do
  @moduledoc """
  Changes the business start page of the current user. Requires a Telegram Business subscription

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | start_page | inputBusinessStartPage | The new start page of the business; pass null to remove the custom start page |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_start_page.html).
  """

  defstruct "@type": "setBusinessStartPage", "@extra": nil, start_page: nil
end

defmodule Sexy.TDL.Method.SetChatDiscussionGroup do
  @moduledoc """
  Changes the discussion group of a channel chat; requires can_change_info administrator right in the channel if it is specified

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the channel chat. Pass 0 to remove a link from the supergroup passed in the second argument to a linked channel chat (requires can_pin_messages member right in the supergroup) |
  | discussion_chat_id | number | Identifier of a new channel's discussion group. Use 0 to remove the discussion group. Use the method getSuitableDiscussionChats to find all suitable groups. Basic group chats must first be upgraded to supergroup chats. If new chat members don't have access to old messages in the supergroup, then toggleSupergroupIsAllHistoryAvailable must be used first to change that |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_discussion_group.html).
  """

  defstruct "@type": "setChatDiscussionGroup",
            "@extra": nil,
            chat_id: nil,
            discussion_chat_id: nil
end

defmodule Sexy.TDL.Method.IncreaseGiftAuctionBid do
  @moduledoc """
  Increases a bid for an auction gift without changing the gift text and receiver

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_id | string | Identifier of the gift to put the bid on |
  | star_count | number | The number of Telegram Stars to put in the bid |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1increase_gift_auction_bid.html).
  """

  defstruct "@type": "increaseGiftAuctionBid", "@extra": nil, gift_id: nil, star_count: nil
end

defmodule Sexy.TDL.Method.JoinChatByInviteLink do
  @moduledoc """
  Uses an invite link to add the current user to the chat if possible

  Answer: one of the group `Sexy.TDL.Object.ChatJoinResult`

  | Name | Type | Description |
  |------|------| ------------|
  | invite_link | string | Invite link to use |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1join_chat_by_invite_link.html).
  """

  defstruct "@type": "joinChatByInviteLink", "@extra": nil, invite_link: nil
end

defmodule Sexy.TDL.Method.GetStorageStatistics do
  @moduledoc """
  Returns storage usage statistics. Can be called before authorization

  Answer: `Sexy.TDL.Object.StorageStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_limit | number | The maximum number of chats with the largest storage usage for which separate statistics need to be returned. All other chats will be grouped in entries with chat_id == 0. If the chat info database is not used, the chat_limit is ignored and is always set to 0 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_storage_statistics.html).
  """

  defstruct "@type": "getStorageStatistics", "@extra": nil, chat_limit: nil
end

defmodule Sexy.TDL.Method.GetGroupsInCommon do
  @moduledoc """
  Returns a list of common group chats with a given user. Chats are sorted by their type and creation date

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | offset_chat_id | number | Chat identifier starting from which to return chats; use 0 for the first request |
  | limit | number | The maximum number of chats to be returned; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_groups_in_common.html).
  """

  defstruct "@type": "getGroupsInCommon",
            "@extra": nil,
            user_id: nil,
            offset_chat_id: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.EditCustomLanguagePackInfo do
  @moduledoc """
  Edits information about a custom local language pack in the current localization target. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | info | languagePackInfo | New information about the custom local language pack |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_custom_language_pack_info.html).
  """

  defstruct "@type": "editCustomLanguagePackInfo", "@extra": nil, info: nil
end

defmodule Sexy.TDL.Method.GetGiveawayInfo do
  @moduledoc """
  Returns information about a giveaway

  Answer: one of the group `Sexy.TDL.Object.GiveawayInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the channel chat that started the giveaway |
  | message_id | number | Identifier of the giveaway or a giveaway winners message in the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_giveaway_info.html).
  """

  defstruct "@type": "getGiveawayInfo", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.GetChatStatistics do
  @moduledoc """
  Returns detailed statistics about a chat. Currently, this method can be used only for supergroups and channels. Can be used only if supergroupFullInfo.can_get_statistics == true

  Answer: one of the group `Sexy.TDL.Object.ChatStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | is_dark | bool | Pass true if a dark theme is used by the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_statistics.html).
  """

  defstruct "@type": "getChatStatistics", "@extra": nil, chat_id: nil, is_dark: nil
end

defmodule Sexy.TDL.Method.GetStoryNotificationSettingsExceptions do
  @moduledoc """
  Returns the list of chats with non-default notification settings for stories

  Answer: `Sexy.TDL.Object.Chats`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_story_notification_settings_exceptions.html).
  """

  defstruct "@type": "getStoryNotificationSettingsExceptions", "@extra": nil
end

defmodule Sexy.TDL.Method.AddSavedAnimation do
  @moduledoc """
  Manually adds a new animation to the list of saved animations. The new animation is added to the beginning of the list. If the animation was already in the list, it is removed first. Only non-secret video animations with MIME type "video/mp4" can be added to the list

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | animation | InputFile | The animation file to be added. Only animations known to the server (i.e., successfully sent via a message) can be added to the list |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_saved_animation.html).
  """

  defstruct "@type": "addSavedAnimation", "@extra": nil, animation: nil
end

defmodule Sexy.TDL.Method.CreateStoryAlbum do
  @moduledoc """
  Creates an album of stories; requires can_edit_stories administrator right for supergroup and channel chats

  Answer: `Sexy.TDL.Object.StoryAlbum`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the stories |
  | name | string | Name of the album; 1-12 characters |
  | story_ids | number[] | Identifiers of stories to add to the album; 0-getOption("story_album_size_max") identifiers |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_story_album.html).
  """

  defstruct "@type": "createStoryAlbum",
            "@extra": nil,
            story_poster_chat_id: nil,
            name: nil,
            story_ids: nil
end

defmodule Sexy.TDL.Method.GetTextEmojiRanges do
  @moduledoc """
  Returns positions of all emoji found in the text in order of their appearance. Can be called synchronously

  Answer: `Sexy.TDL.Object.TextRanges`

  | Name | Type | Description |
  |------|------| ------------|
  | text | string | The text in which to look for emoji |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_text_emoji_ranges.html).
  """

  defstruct "@type": "getTextEmojiRanges", "@extra": nil, text: nil
end

defmodule Sexy.TDL.Method.GetRecommendedNewsfeed do
  @moduledoc """
  Returns recommended messages from channels for the newsfeed. Can be used only if getOption("is_newsfeed_available"). If getOption("need_premium_for_newsfeed"), then the method can be used only by Telegram Premium users

  Answer: `Sexy.TDL.Object.NewsfeedRecommendations`

  | Name | Type | Description |
  |------|------| ------------|
  | limit | number | The maximum number of messages to be returned; 1-200 |
  | refresh | bool | Pass true if the user explicitly requested to refresh the recommendations |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recommended_newsfeed.html).
  """

  defstruct "@type": "getRecommendedNewsfeed", "@extra": nil, limit: nil, refresh: nil
end

defmodule Sexy.TDL.Method.CheckWebAppFileDownload do
  @moduledoc """
  Checks whether a file can be downloaded and saved locally by a Web App request

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the bot providing the Web App |
  | file_name | string | Name of the file |
  | url | string | URL of the file |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_web_app_file_download.html).
  """

  defstruct "@type": "checkWebAppFileDownload",
            "@extra": nil,
            bot_user_id: nil,
            file_name: nil,
            url: nil
end

defmodule Sexy.TDL.Method.CheckPremiumGiftCode do
  @moduledoc """
  Returns information about a Telegram Premium gift code

  Answer: `Sexy.TDL.Object.PremiumGiftCodeInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | code | string | The code to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_premium_gift_code.html).
  """

  defstruct "@type": "checkPremiumGiftCode", "@extra": nil, code: nil
end

defmodule Sexy.TDL.Method.GetStarGiftPaymentOptions do
  @moduledoc """
  Returns available options for Telegram Stars gifting

  Answer: `Sexy.TDL.Object.StarPaymentOptions`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user who will receive Telegram Stars; pass 0 to get options for an unspecified user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_star_gift_payment_options.html).
  """

  defstruct "@type": "getStarGiftPaymentOptions", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.EditMessageSchedulingState do
  @moduledoc """
  Edits the time when a scheduled message will be sent. The scheduling state of all messages in the same album or forwarded together with the message will also be changed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message. Use messageProperties.can_edit_scheduling_state to check whether the message is suitable |
  | scheduling_state | MessageSchedulingState | The new message scheduling state; pass null to send the message immediately. Must be null for messages in the state messageSchedulingStateSendWhenVideoProcessed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_message_scheduling_state.html).
  """

  defstruct "@type": "editMessageSchedulingState",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            scheduling_state: nil
end

defmodule Sexy.TDL.Method.ToggleSessionCanAcceptCalls do
  @moduledoc """
  Toggles whether a session can accept incoming calls

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Session identifier |
  | can_accept_calls | bool | Pass true to allow accepting incoming calls by the session; pass false otherwise |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_session_can_accept_calls.html).
  """

  defstruct "@type": "toggleSessionCanAcceptCalls",
            "@extra": nil,
            session_id: nil,
            can_accept_calls: nil
end

defmodule Sexy.TDL.Method.RemoveFileFromDownloads do
  @moduledoc """
  Removes a file from the file download list

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the downloaded file |
  | delete_from_cache | bool | Pass true to delete the file from the TDLib file cache |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_file_from_downloads.html).
  """

  defstruct "@type": "removeFileFromDownloads",
            "@extra": nil,
            file_id: nil,
            delete_from_cache: nil
end

defmodule Sexy.TDL.Method.ForwardMessages do
  @moduledoc """
  Forwards previously sent messages. Returns the forwarded messages in the same order as the message identifiers passed in message_ids. If a message can't be forwarded, null will be returned instead of the message

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which to forward messages |
  | topic_id | MessageTopic | Topic in which the messages will be forwarded; message threads aren't supported; pass null if none |
  | from_chat_id | number | Identifier of the chat from which to forward messages |
  | message_ids | number[] | Identifiers of the messages to forward. Message identifiers must be in a strictly increasing order. At most 100 messages can be forwarded simultaneously. A message can be forwarded only if messageProperties.can_be_forwarded |
  | options | messageSendOptions | Options to be used to send the messages; pass null to use default options |
  | send_copy | bool | Pass true to copy the content of the messages without reference to the original sender. Always true if the messages are forwarded to a secret chat or are local. Use messageProperties.can_be_copied and messageProperties.can_be_copied_to_secret_chat to check whether the message is suitable |
  | remove_caption | bool | Pass true to remove media captions of message copies. Ignored if send_copy is false |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1forward_messages.html).
  """

  defstruct "@type": "forwardMessages",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            from_chat_id: nil,
            message_ids: nil,
            options: nil,
            send_copy: nil,
            remove_caption: nil
end

defmodule Sexy.TDL.Method.GetStarPaymentOptions do
  @moduledoc """
  Returns available options for Telegram Stars purchase

  Answer: `Sexy.TDL.Object.StarPaymentOptions`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_star_payment_options.html).
  """

  defstruct "@type": "getStarPaymentOptions", "@extra": nil
end

defmodule Sexy.TDL.Method.CheckQuickReplyShortcutName do
  @moduledoc """
  Checks the validity of a name for a quick reply shortcut. Can be called synchronously

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | The name of the shortcut; 1-32 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_quick_reply_shortcut_name.html).
  """

  defstruct "@type": "checkQuickReplyShortcutName", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.GetFileExtension do
  @moduledoc """
  Returns the extension of a file, guessed by its MIME type. Returns an empty string on failure. Can be called synchronously

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | mime_type | string | The MIME type of the file |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_file_extension.html).
  """

  defstruct "@type": "getFileExtension", "@extra": nil, mime_type: nil
end

defmodule Sexy.TDL.Method.DisableTonWalletBackup do
  @moduledoc """
  Disables backup of the TON wallet of the user. Works only if tonWalletState.is_backup_enabled is true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | Password of the current user; pass an empty string unless an error with a message "PASSWORD_MISSING" was received for a passwordless request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1disable_ton_wallet_backup.html).
  """

  defstruct "@type": "disableTonWalletBackup", "@extra": nil, password: nil
end

defmodule Sexy.TDL.Method.SharePhoneNumber do
  @moduledoc """
  Shares the phone number of the current user with a mutual contact. Supposed to be called when the user clicks on chatActionBarSharePhoneNumber

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user with whom to share the phone number. The user must be a mutual contact |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1share_phone_number.html).
  """

  defstruct "@type": "sharePhoneNumber", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.CreateCall do
  @moduledoc """
  Creates a new call

  Answer: `Sexy.TDL.Object.CallId`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user to be called |
  | protocol | callProtocol | The call protocols supported by the application |
  | is_video | bool | Pass true to create a video call |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_call.html).
  """

  defstruct "@type": "createCall", "@extra": nil, user_id: nil, protocol: nil, is_video: nil
end

defmodule Sexy.TDL.Method.GetOwnedStickerSets do
  @moduledoc """
  Returns sticker sets owned by the current user

  Answer: `Sexy.TDL.Object.StickerSets`

  | Name | Type | Description |
  |------|------| ------------|
  | offset_sticker_set_id | string | Identifier of the sticker set from which to return owned sticker sets; use 0 to get results from the beginning |
  | limit | number | The maximum number of sticker sets to be returned; must be positive and can't be greater than 100. For optimal performance, the number of returned objects is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_owned_sticker_sets.html).
  """

  defstruct "@type": "getOwnedStickerSets", "@extra": nil, offset_sticker_set_id: nil, limit: nil
end

defmodule Sexy.TDL.Method.AddQuickReplyShortcutInlineQueryResultMessage do
  @moduledoc """
  Adds a message to a quick reply shortcut via an inline bot. If the shortcut doesn't exist and there are fewer than getOption("quick_reply_shortcut_count_max") shortcuts, then a new shortcut is created. The shortcut must not contain more than getOption("quick_reply_shortcut_message_count_max") messages after adding the new message. Returns the added message

  Answer: `Sexy.TDL.Object.QuickReplyMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_name | string | Name of the target shortcut |
  | reply_to_message_id | number | Identifier of a quick reply message in the same shortcut to be replied to; pass 0 if none |
  | query_id | string | Identifier of the inline query |
  | result_id | string | Identifier of the inline query result |
  | hide_via_bot | bool | Pass true to hide the bot via which the message is sent. Can be used only for bots getOption("animation_search_bot_username") and getOption("photo_search_bot_username") |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_quick_reply_shortcut_inline_query_result_message.html).
  """

  defstruct "@type": "addQuickReplyShortcutInlineQueryResultMessage",
            "@extra": nil,
            shortcut_name: nil,
            reply_to_message_id: nil,
            query_id: nil,
            result_id: nil,
            hide_via_bot: nil
end

defmodule Sexy.TDL.Method.ToggleCommunityAreChatsCollapsed do
  @moduledoc """
  Changes whether all chats of a community are collapsed into one entry in the chat list. If the chats are expanded, then the community is removed from all chat folders

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | are_chats_collapsed | bool | Pass true to collapse all chats of the community into one entry in the chat list |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_community_are_chats_collapsed.html).
  """

  defstruct "@type": "toggleCommunityAreChatsCollapsed",
            "@extra": nil,
            community_id: nil,
            are_chats_collapsed: nil
end

defmodule Sexy.TDL.Method.RemoveWebBrowserSettingsException do
  @moduledoc """
  Removes special handling for the opening of the specified URL

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | url | string | URL of the website |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_web_browser_settings_exception.html).
  """

  defstruct "@type": "removeWebBrowserSettingsException", "@extra": nil, url: nil
end

defmodule Sexy.TDL.Method.DeleteEphemeralMessage do
  @moduledoc """
  Deletes an ephemeral message; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | receiver_user_id | number | Identifier of the user who received the message |
  | ephemeral_message_id | number | Identifier of the message to be deleted |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_ephemeral_message.html).
  """

  defstruct "@type": "deleteEphemeralMessage",
            "@extra": nil,
            chat_id: nil,
            receiver_user_id: nil,
            ephemeral_message_id: nil
end

defmodule Sexy.TDL.Method.SetBusinessConnectedBot do
  @moduledoc """
  Adds or changes the business bot that is connected to the current user account

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot | businessConnectedBot | Connection settings for the bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_connected_bot.html).
  """

  defstruct "@type": "setBusinessConnectedBot", "@extra": nil, bot: nil
end

defmodule Sexy.TDL.Method.TestUseUpdate do
  @moduledoc """
  Does nothing and ensures that the Update object is used; for testing only. This is an offline method. Can be called before authorization

  Answer: one of the group `Sexy.TDL.Object.Update`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_use_update.html).
  """

  defstruct "@type": "testUseUpdate", "@extra": nil
end

defmodule Sexy.TDL.Method.GetGiftAuctionAcquiredGifts do
  @moduledoc """
  Returns the gifts that were acquired by the current user at a gift auction

  Answer: `Sexy.TDL.Object.GiftAuctionAcquiredGifts`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_id | string | Identifier of the auctioned gift |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_auction_acquired_gifts.html).
  """

  defstruct "@type": "getGiftAuctionAcquiredGifts", "@extra": nil, gift_id: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupJoinToSendMessages do
  @moduledoc """
  Toggles whether joining is mandatory to send messages to a discussion supergroup; requires can_restrict_members administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup that isn't a broadcast group |
  | join_to_send_messages | bool | New value of join_to_send_messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_join_to_send_messages.html).
  """

  defstruct "@type": "toggleSupergroupJoinToSendMessages",
            "@extra": nil,
            supergroup_id: nil,
            join_to_send_messages: nil
end

defmodule Sexy.TDL.Method.AllowBotToSendMessages do
  @moduledoc """
  Allows the specified bot to send messages to the user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1allow_bot_to_send_messages.html).
  """

  defstruct "@type": "allowBotToSendMessages", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.SetBio do
  @moduledoc """
  Changes the bio of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bio | string | The new value of the user bio; 0-getOption("bio_length_max") characters without line feeds |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_bio.html).
  """

  defstruct "@type": "setBio", "@extra": nil, bio: nil
end

defmodule Sexy.TDL.Method.Destroy do
  @moduledoc """
  Closes the TDLib instance, destroying all local data without a proper logout. The current user session will remain in the list of all active sessions. All local data will be destroyed. After the destruction completes, updateAuthorizationState with authorizationStateClosed will be sent. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1destroy.html).
  """

  defstruct "@type": "destroy", "@extra": nil
end

defmodule Sexy.TDL.Method.RecognizeSpeech do
  @moduledoc """
  Recognizes speech in a video note or a voice note message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message. Use messageProperties.can_recognize_speech to check whether the message is suitable |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1recognize_speech.html).
  """

  defstruct "@type": "recognizeSpeech", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.GetSuggestedFileName do
  @moduledoc """
  Returns a suggested name for saving a file in a given directory

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file |
  | directory | string | Directory in which the file is expected to be saved |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_suggested_file_name.html).
  """

  defstruct "@type": "getSuggestedFileName", "@extra": nil, file_id: nil, directory: nil
end

defmodule Sexy.TDL.Method.SetNewChatPrivacySettings do
  @moduledoc """
  Changes privacy settings for new chat creation; can be used only if getOption("can_set_new_chat_privacy_settings")

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | settings | newChatPrivacySettings | New settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_new_chat_privacy_settings.html).
  """

  defstruct "@type": "setNewChatPrivacySettings", "@extra": nil, settings: nil
end

defmodule Sexy.TDL.Method.GetChat do
  @moduledoc """
  Returns information about a chat by its identifier. This is an offline method if the current user is not a bot

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat.html).
  """

  defstruct "@type": "getChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.SendMessageViewMetrics do
  @moduledoc """
  Informs TDLib about details of a message view by the user from a chat, a message thread, or a forum topic history. The method must be called if the message wasn't seen for more than 300 milliseconds, the viewport was destroyed, or the total view duration exceeded 5 minutes

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_id | number | The identifier of the message being viewed |
  | time_in_view_ms | number | The amount of time the message was seen by at least 1 pixel, in milliseconds |
  | active_time_in_view_ms | number | The amount of time the message was seen by at least 1 pixel within 15 seconds after any action from the user, in milliseconds |
  | height_to_viewport_ratio_per_mille | number | The ratio of the full message height to the viewport height in 1/1000 fractions, even for message previews; 0 if the full message height is unknown |
  | seen_range_ratio_per_mille | number | The ratio of the viewed message height to the full message height in 1/1000 fractions; 0-1000; 0 if the full message height is unknown |
  | source | MessageSource | Source of the message view; pass null if unknown |
  | recommendation | newsfeedRecommendation | The newsfeed recommendation that led to the message view; pass null if the view isn't related to a recommendation |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_message_view_metrics.html).
  """

  defstruct "@type": "sendMessageViewMetrics",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            time_in_view_ms: nil,
            active_time_in_view_ms: nil,
            height_to_viewport_ratio_per_mille: nil,
            seen_range_ratio_per_mille: nil,
            source: nil,
            recommendation: nil
end

defmodule Sexy.TDL.Method.GetThemedEmojiStatuses do
  @moduledoc """
  Returns up to 8 emoji statuses that must be shown right after the default Premium badge in the emoji status list for self status

  Answer: `Sexy.TDL.Object.EmojiStatusCustomEmojis`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_themed_emoji_statuses.html).
  """

  defstruct "@type": "getThemedEmojiStatuses", "@extra": nil
end

defmodule Sexy.TDL.Method.EditUserStarSubscription do
  @moduledoc """
  Cancels or re-enables a Telegram Star subscription for a user; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | telegram_payment_charge_id | string | Telegram payment identifier of the subscription |
  | is_canceled | bool | Pass true to cancel the subscription; pass false to allow the user to enable it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_user_star_subscription.html).
  """

  defstruct "@type": "editUserStarSubscription",
            "@extra": nil,
            user_id: nil,
            telegram_payment_charge_id: nil,
            is_canceled: nil
end

defmodule Sexy.TDL.Method.AddPendingLiveStoryReaction do
  @moduledoc """
  Adds a pending paid reaction in a live story group call. Can't be used in live stories posted by the current user. Call commitPendingLiveStoryReactions or removePendingLiveStoryReactions to actually send all pending reactions when the undo timer is over or abort the sending

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | star_count | number | Number of Telegram Stars to be used for the reaction. The total number of pending paid reactions must not exceed getOption("paid_group_call_message_star_count_max") |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_pending_live_story_reaction.html).
  """

  defstruct "@type": "addPendingLiveStoryReaction",
            "@extra": nil,
            group_call_id: nil,
            star_count: nil
end

defmodule Sexy.TDL.Method.SetUserPrivacySettingRules do
  @moduledoc """
  Changes user privacy settings

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | setting | UserPrivacySetting | The privacy setting |
  | rules | userPrivacySettingRules | The new privacy rules |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_user_privacy_setting_rules.html).
  """

  defstruct "@type": "setUserPrivacySettingRules", "@extra": nil, setting: nil, rules: nil
end

defmodule Sexy.TDL.Method.SetCommunityPhoto do
  @moduledoc """
  Changes the photo of a community; requires can_change_info administrator right in the community

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | photo | InputChatPhoto | New community photo; pass null to delete the community photo |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_community_photo.html).
  """

  defstruct "@type": "setCommunityPhoto", "@extra": nil, community_id: nil, photo: nil
end

defmodule Sexy.TDL.Method.TerminateSession do
  @moduledoc """
  Terminates a session of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Session identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1terminate_session.html).
  """

  defstruct "@type": "terminateSession", "@extra": nil, session_id: nil
end

defmodule Sexy.TDL.Method.ReorderSupergroupActiveUsernames do
  @moduledoc """
  Changes the order of active usernames of a supergroup or channel; requires owner privileges in the supergroup or channel

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup or channel |
  | usernames | string[] | The new order of active usernames. All currently active usernames must be specified |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_supergroup_active_usernames.html).
  """

  defstruct "@type": "reorderSupergroupActiveUsernames",
            "@extra": nil,
            supergroup_id: nil,
            usernames: nil
end

defmodule Sexy.TDL.Method.GetLoginPasskeys do
  @moduledoc """
  Returns the list of passkeys allowed to be used for the login by the current user

  Answer: `Sexy.TDL.Object.Passkeys`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_login_passkeys.html).
  """

  defstruct "@type": "getLoginPasskeys", "@extra": nil
end

defmodule Sexy.TDL.Method.SetDefaultGroupAdministratorRights do
  @moduledoc """
  Sets default administrator rights for adding the bot to basic group and supergroup chats; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | default_group_administrator_rights | chatAdministratorRights | Default administrator rights for adding the bot to basic group and supergroup chats; pass null to remove default rights |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_default_group_administrator_rights.html).
  """

  defstruct "@type": "setDefaultGroupAdministratorRights",
            "@extra": nil,
            default_group_administrator_rights: nil
end

defmodule Sexy.TDL.Method.GetMenuButton do
  @moduledoc """
  Returns the menu button set by the bot for the given user; for bots only

  Answer: `Sexy.TDL.Object.BotMenuButton`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user or 0 to get the default menu button |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_menu_button.html).
  """

  defstruct "@type": "getMenuButton", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.SetPinnedSavedMessagesTopics do
  @moduledoc """
  Changes the order of pinned Saved Messages topics

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | saved_messages_topic_ids | number[] | Identifiers of the new pinned Saved Messages topics |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_pinned_saved_messages_topics.html).
  """

  defstruct "@type": "setPinnedSavedMessagesTopics", "@extra": nil, saved_messages_topic_ids: nil
end

defmodule Sexy.TDL.Method.DecryptGroupCallData do
  @moduledoc """
  Decrypts group call data received by tgcalls

  Answer: `Sexy.TDL.Object.Data`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier. The call must not be a video chat |
  | participant_id | MessageSender | Identifier of the group call participant who sent the data |
  | data_channel | GroupCallDataChannel | Data channel for which data was encrypted; pass null if unknown |
  | data | bytes | Data to decrypt |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1decrypt_group_call_data.html).
  """

  defstruct "@type": "decryptGroupCallData",
            "@extra": nil,
            group_call_id: nil,
            participant_id: nil,
            data_channel: nil,
            data: nil
end

defmodule Sexy.TDL.Method.SetGiftSettings do
  @moduledoc """
  Changes settings for gift receiving for the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | settings | giftSettings | The new settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_gift_settings.html).
  """

  defstruct "@type": "setGiftSettings", "@extra": nil, settings: nil
end

defmodule Sexy.TDL.Method.SearchTextCompositionStyle do
  @moduledoc """
  Searches for a custom text composition style by its name

  Answer: `Sexy.TDL.Object.TextCompositionStyle`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name of the style |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_text_composition_style.html).
  """

  defstruct "@type": "searchTextCompositionStyle", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.SetSavedMessagesTagLabel do
  @moduledoc """
  Changes the label of a Saved Messages tag; for Telegram Premium users only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | tag | ReactionType | The tag whose label will be changed |
  | label | string | New label for the tag; 0-12 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_saved_messages_tag_label.html).
  """

  defstruct "@type": "setSavedMessagesTagLabel", "@extra": nil, tag: nil, label: nil
end

defmodule Sexy.TDL.Method.ReorderBotActiveUsernames do
  @moduledoc """
  Changes the order of active usernames of a bot. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | usernames | string[] | The new order of active usernames. All currently active usernames must be specified |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_bot_active_usernames.html).
  """

  defstruct "@type": "reorderBotActiveUsernames", "@extra": nil, bot_user_id: nil, usernames: nil
end

defmodule Sexy.TDL.Method.AddQuickReplyShortcutMessage do
  @moduledoc """
  Adds a message to a quick reply shortcut. If the shortcut doesn't exist and there are fewer than getOption("quick_reply_shortcut_count_max") shortcuts, then a new shortcut is created. The shortcut must not contain more than getOption("quick_reply_shortcut_message_count_max") messages after adding the new message. Returns the added message

  Answer: `Sexy.TDL.Object.QuickReplyMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_name | string | Name of the target shortcut |
  | reply_to_message_id | number | Identifier of a quick reply message in the same shortcut to be replied to; pass 0 if none |
  | input_message_content | InputMessageContent | The content of the message to be added; inputMessagePaidMedia, inputMessageForwarded, and inputMessageLiveLocation aren't supported |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_quick_reply_shortcut_message.html).
  """

  defstruct "@type": "addQuickReplyShortcutMessage",
            "@extra": nil,
            shortcut_name: nil,
            reply_to_message_id: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetGiftAuctionState do
  @moduledoc """
  Returns the auction state for a gift

  Answer: `Sexy.TDL.Object.GiftAuctionState`

  | Name | Type | Description |
  |------|------| ------------|
  | auction_id | string | Unique identifier of the auction |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_gift_auction_state.html).
  """

  defstruct "@type": "getGiftAuctionState", "@extra": nil, auction_id: nil
end

defmodule Sexy.TDL.Method.CheckChatInviteLink do
  @moduledoc """
  Checks the validity of an invite link for a chat and returns information about the corresponding chat

  Answer: `Sexy.TDL.Object.ChatInviteLinkInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | invite_link | string | Invite link to be checked |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_chat_invite_link.html).
  """

  defstruct "@type": "checkChatInviteLink", "@extra": nil, invite_link: nil
end

defmodule Sexy.TDL.Method.GetMessagePublicForwards do
  @moduledoc """
  Returns forwarded copies of a channel message to different public channels and public reposts as a story. Can be used only if messageProperties.can_get_statistics == true. For optimal performance, the number of returned messages and stories is chosen by TDLib

  Answer: `Sexy.TDL.Object.PublicForwards`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the message |
  | message_id | number | Message identifier |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of messages and stories to be returned; must be positive and can't be greater than 100. For optimal performance, the number of returned objects is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_message_public_forwards.html).
  """

  defstruct "@type": "getMessagePublicForwards",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.DeleteBotMediaPreviews do
  @moduledoc """
  Deletes media previews from the list of media previews of a bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot. The bot must be owned and must have the main Web App |
  | language_code | string | Language code of the media previews to delete |
  | file_ids | number[] | File identifiers of the media to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_bot_media_previews.html).
  """

  defstruct "@type": "deleteBotMediaPreviews",
            "@extra": nil,
            bot_user_id: nil,
            language_code: nil,
            file_ids: nil
end

defmodule Sexy.TDL.Method.DeleteCommands do
  @moduledoc """
  Deletes commands supported by the bot for the given user scope and language; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | scope | BotCommandScope | The scope to which the commands are relevant; pass null to delete commands in the default bot command scope |
  | language_code | string | A two-letter ISO 639-1 language code or an empty string |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_commands.html).
  """

  defstruct "@type": "deleteCommands", "@extra": nil, scope: nil, language_code: nil
end

defmodule Sexy.TDL.Method.InviteGroupCallParticipant do
  @moduledoc """
  Invites a user to an active group call; for group calls not bound to a chat only. Sends a service message of the type messageGroupCall. The group call can have at most getOption("group_call_participant_count_max") participants

  Answer: one of the group `Sexy.TDL.Object.InviteGroupCallParticipantResult`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | user_id | number | User identifier |
  | is_video | bool | Pass true if the group call is a video call |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1invite_group_call_participant.html).
  """

  defstruct "@type": "inviteGroupCallParticipant",
            "@extra": nil,
            group_call_id: nil,
            user_id: nil,
            is_video: nil
end

defmodule Sexy.TDL.Method.EditBusinessStory do
  @moduledoc """
  Changes a story posted by the bot on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.Story`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the story |
  | story_id | number | Identifier of the story to edit |
  | content | InputStoryContent | New content of the story |
  | areas | inputStoryAreas | New clickable rectangular areas to be shown on the story media |
  | caption | formattedText | New story caption |
  | privacy_settings | StoryPrivacySettings | The new privacy settings for the story |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_business_story.html).
  """

  defstruct "@type": "editBusinessStory",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            content: nil,
            areas: nil,
            caption: nil,
            privacy_settings: nil
end

defmodule Sexy.TDL.Method.CanPostStory do
  @moduledoc """
  Checks whether the current user can post a story on behalf of a chat; requires can_post_stories administrator right for supergroup and channel chats

  Answer: one of the group `Sexy.TDL.Object.CanPostStoryResult`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier. Pass the Saved Messages chat identifier when posting a story on behalf of the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1can_post_story.html).
  """

  defstruct "@type": "canPostStory", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.SetApplicationVerificationToken do
  @moduledoc """
  Informs TDLib that application or reCAPTCHA verification has been completed. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | verification_id | number | Unique identifier for the verification process as received from updateApplicationVerificationRequired or updateApplicationRecaptchaVerificationRequired |
  | token | string | Play Integrity API token for the Android application, or secret from a push notification for the iOS application for application verification, or reCAPTCHA token for reCAPTCHA verifications; pass an empty string to abort verification and receive the error "VERIFICATION_FAILED" for the request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_application_verification_token.html).
  """

  defstruct "@type": "setApplicationVerificationToken",
            "@extra": nil,
            verification_id: nil,
            token: nil
end

defmodule Sexy.TDL.Method.GetAddressTonWallet do
  @moduledoc """
  Returns information about a TON wallet with the given address; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.UserTonWalletAddress`

  | Name | Type | Description |
  |------|------| ------------|
  | address | string | Address on the TON blockchain |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_address_ton_wallet.html).
  """

  defstruct "@type": "getAddressTonWallet", "@extra": nil, address: nil
end

defmodule Sexy.TDL.Method.GetBotName do
  @moduledoc """
  Returns the name of a bot in the given language. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | language_code | string | A two-letter ISO 639-1 language code or an empty string |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_name.html).
  """

  defstruct "@type": "getBotName", "@extra": nil, bot_user_id: nil, language_code: nil
end

defmodule Sexy.TDL.Method.SetChatTitle do
  @moduledoc """
  Changes the chat title. Supported only for basic groups, supergroups, and channels. Requires can_change_info member right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | title | string | New title of the chat; 1-128 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_title.html).
  """

  defstruct "@type": "setChatTitle", "@extra": nil, chat_id: nil, title: nil
end

defmodule Sexy.TDL.Method.RecognizeSpeechInFile do
  @moduledoc """
  Recognizes speech in an audio file and returns the recognized text; for Telegram Premium users only, unless a speech recognition trial is available; must not be used in secret chats. The file must be in OGG format with the Opus codec and must have a size of up to 1 MB

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | audio_file | InputFile | The audio file |
  | recognition_id | string | Unique identifier of the speech recognition, which will be used in updateSpeechRecognitionInFile to send partially recognized text; pass 0 if partial results aren't needed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1recognize_speech_in_file.html).
  """

  defstruct "@type": "recognizeSpeechInFile", "@extra": nil, audio_file: nil, recognition_id: nil
end

defmodule Sexy.TDL.Method.GetInternalLink do
  @moduledoc """
  Returns an HTTPS or a tg: link with the given type. Can be called before authorization

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | type | InternalLinkType | Expected type of the link |
  | is_http | bool | Pass true to create an HTTPS link (only available for some link types); pass false to create a tg: link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_internal_link.html).
  """

  defstruct "@type": "getInternalLink", "@extra": nil, type: nil, is_http: nil
end

defmodule Sexy.TDL.Method.GetBackgroundUrl do
  @moduledoc """
  Constructs a persistent HTTP URL for a background

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Background name |
  | type | BackgroundType | Background type; backgroundTypeChatTheme isn't supported |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_background_url.html).
  """

  defstruct "@type": "getBackgroundUrl", "@extra": nil, name: nil, type: nil
end

defmodule Sexy.TDL.Method.GetPublicPostSearchLimits do
  @moduledoc """
  Checks public post search limits without actually performing the search

  Answer: `Sexy.TDL.Object.PublicPostSearchLimits`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query that will be searched for |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_public_post_search_limits.html).
  """

  defstruct "@type": "getPublicPostSearchLimits", "@extra": nil, query: nil
end

defmodule Sexy.TDL.Method.SearchUserByToken do
  @moduledoc """
  Searches for a user by a token from the user's link

  Answer: `Sexy.TDL.Object.User`

  | Name | Type | Description |
  |------|------| ------------|
  | token | string | Token to search for |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_user_by_token.html).
  """

  defstruct "@type": "searchUserByToken", "@extra": nil, token: nil
end

defmodule Sexy.TDL.Method.RemoveMessageReaction do
  @moduledoc """
  Removes a reaction from a message. A chosen reaction can always be removed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | reaction_type | ReactionType | Type of the reaction to remove. The paid reaction can't be removed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_message_reaction.html).
  """

  defstruct "@type": "removeMessageReaction",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reaction_type: nil
end

defmodule Sexy.TDL.Method.UpgradeBasicGroupChatToSupergroupChat do
  @moduledoc """
  Creates a new supergroup from an existing basic group and sends a corresponding messageChatUpgradeTo and messageChatUpgradeFrom; requires owner privileges. Deactivates the original basic group

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to upgrade |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1upgrade_basic_group_chat_to_supergroup_chat.html).
  """

  defstruct "@type": "upgradeBasicGroupChatToSupergroupChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.SendCallDebugInformation do
  @moduledoc """
  Sends debug information for a call to Telegram servers

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | call_id | InputCall | Call identifier |
  | debug_information | string | Debug information in application-specific format |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_call_debug_information.html).
  """

  defstruct "@type": "sendCallDebugInformation",
            "@extra": nil,
            call_id: nil,
            debug_information: nil
end

defmodule Sexy.TDL.Method.RecoverAuthenticationPassword do
  @moduledoc """
  Recovers the 2-step verification password with a password recovery code sent to an email address that was previously set up. Works only when the current authorization state is authorizationStateWaitPassword

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | recovery_code | string | Recovery code to check |
  | new_password | string | New 2-step verification password of the user; may be empty to remove the password |
  | new_hint | string | New password hint; may be empty |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1recover_authentication_password.html).
  """

  defstruct "@type": "recoverAuthenticationPassword",
            "@extra": nil,
            recovery_code: nil,
            new_password: nil,
            new_hint: nil
end

defmodule Sexy.TDL.Method.ReportSupergroupSpam do
  @moduledoc """
  Reports messages in a supergroup as spam; requires administrator rights in the supergroup

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Supergroup identifier |
  | message_ids | number[] | Identifiers of messages to report. Use messageProperties.can_report_supergroup_spam to check whether the message can be reported |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_supergroup_spam.html).
  """

  defstruct "@type": "reportSupergroupSpam", "@extra": nil, supergroup_id: nil, message_ids: nil
end

defmodule Sexy.TDL.Method.SearchChatMessages do
  @moduledoc """
  Searches for messages with given words in the chat. Returns the results in reverse chronological order, i.e., in order of decreasing message.id. Cannot be used in secret chats with a non-empty query (searchSecretMessages must be used instead), or without an enabled message database. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit. A combination of query, sender_id, filter, and topic_id search criteria is expected to be supported only if it is required for the official Telegram application implementation

  Answer: `Sexy.TDL.Object.FoundChatMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which to search messages |
  | topic_id | MessageTopic | Pass a topic identifier to search messages only in a specific topic; pass null to search for messages in all topics |
  | query | string | Query to search for |
  | sender_id | MessageSender | Identifier of the sender of messages to search for; pass null to search for messages from any sender. Not supported in secret chats |
  | from_message_id | number | Identifier of the message starting from which history must be fetched; use 0 to get results from the last message |
  | offset | number | Specify 0 to get results from exactly the message from_message_id or a negative number to get the specified message and some newer messages |
  | limit | number | The maximum number of messages to be returned; must be positive and can't be greater than 100. If the offset is negative, then the limit must be greater than -offset. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |
  | filter | SearchMessagesFilter | Additional filter for messages to search; pass null to search for all messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_chat_messages.html).
  """

  defstruct "@type": "searchChatMessages",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            query: nil,
            sender_id: nil,
            from_message_id: nil,
            offset: nil,
            limit: nil,
            filter: nil
end

defmodule Sexy.TDL.Method.GetPremiumStickerExamples do
  @moduledoc """
  Returns examples of premium stickers for demonstration purposes

  Answer: `Sexy.TDL.Object.Stickers`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_premium_sticker_examples.html).
  """

  defstruct "@type": "getPremiumStickerExamples", "@extra": nil
end

defmodule Sexy.TDL.Method.GetTonWalletTransactions do
  @moduledoc """
  Returns the list of TON wallet transactions of the current user; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.TonWalletTransactions`

  | Name | Type | Description |
  |------|------| ------------|
  | direction | TransactionDirection | Direction of the transactions to receive; pass null to get all transactions |
  | offset | string | Offset of the first transaction to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of transactions to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_transactions.html).
  """

  defstruct "@type": "getTonWalletTransactions",
            "@extra": nil,
            direction: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.DeleteMessages do
  @moduledoc """
  Deletes messages

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | message_ids | number[] | Identifiers of the messages to be deleted. Use messageProperties.can_be_deleted_only_for_self and messageProperties.can_be_deleted_for_all_users to get suitable messages |
  | revoke | bool | Pass true to delete messages for all chat members. Always true for supergroups, channels, and secret chats |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_messages.html).
  """

  defstruct "@type": "deleteMessages", "@extra": nil, chat_id: nil, message_ids: nil, revoke: nil
end

defmodule Sexy.TDL.Method.ViewNewsfeedSponsoredMessage do
  @moduledoc """
  Informs TDLib that the user viewed a sponsored message from the newsfeed

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | message_id | number | Identifier of the sponsored message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1view_newsfeed_sponsored_message.html).
  """

  defstruct "@type": "viewNewsfeedSponsoredMessage", "@extra": nil, message_id: nil
end

defmodule Sexy.TDL.Method.ResendEmailAddressVerificationCode do
  @moduledoc """
  Resends the code to verify an email address to be added to a user's Telegram Passport

  Answer: `Sexy.TDL.Object.EmailAddressAuthenticationCodeInfo`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1resend_email_address_verification_code.html).
  """

  defstruct "@type": "resendEmailAddressVerificationCode", "@extra": nil
end

defmodule Sexy.TDL.Method.EditInlineMessageCaption do
  @moduledoc """
  Edits the caption of an inline message sent via a bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_message_id | string | Inline message identifier |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | caption | formattedText | New message content caption; pass null to remove the caption; 0-getOption("message_caption_length_max") characters |
  | show_caption_above_media | bool | Pass true to show the caption above the media; otherwise, the caption will be shown below the media. May be true only for animation, photo, and video messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_inline_message_caption.html).
  """

  defstruct "@type": "editInlineMessageCaption",
            "@extra": nil,
            inline_message_id: nil,
            reply_markup: nil,
            caption: nil,
            show_caption_above_media: nil
end

defmodule Sexy.TDL.Method.AnswerShippingQuery do
  @moduledoc """
  Sets the result of a shipping query; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | shipping_query_id | string | Identifier of the shipping query |
  | shipping_options | shippingOption[] | Available shipping options |
  | error_message | string | An error message; empty on success |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1answer_shipping_query.html).
  """

  defstruct "@type": "answerShippingQuery",
            "@extra": nil,
            shipping_query_id: nil,
            shipping_options: nil,
            error_message: nil
end

defmodule Sexy.TDL.Method.SetProfilePhoto do
  @moduledoc """
  Changes a profile photo for the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | photo | InputChatPhoto | Profile photo to set |
  | is_public | bool | Pass true to set the public photo, which will be visible even if the main photo is hidden by privacy settings |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_profile_photo.html).
  """

  defstruct "@type": "setProfilePhoto", "@extra": nil, photo: nil, is_public: nil
end

defmodule Sexy.TDL.Method.GetCurrentWeather do
  @moduledoc """
  Returns the current weather in the given location

  Answer: `Sexy.TDL.Object.CurrentWeather`

  | Name | Type | Description |
  |------|------| ------------|
  | location | location | The location |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_current_weather.html).
  """

  defstruct "@type": "getCurrentWeather", "@extra": nil, location: nil
end

defmodule Sexy.TDL.Method.GetStickerSet do
  @moduledoc """
  Returns information about a sticker set by its identifier

  Answer: `Sexy.TDL.Object.StickerSet`

  | Name | Type | Description |
  |------|------| ------------|
  | set_id | string | Identifier of the sticker set |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_sticker_set.html).
  """

  defstruct "@type": "getStickerSet", "@extra": nil, set_id: nil
end

defmodule Sexy.TDL.Method.ToggleChatIsTranslatable do
  @moduledoc """
  Changes the translatable state of a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | is_translatable | bool | New value of is_translatable |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_is_translatable.html).
  """

  defstruct "@type": "toggleChatIsTranslatable", "@extra": nil, chat_id: nil, is_translatable: nil
end

defmodule Sexy.TDL.Method.SendEphemeralMessage do
  @moduledoc """
  Sends an ephemeral message that will be received only by one bot in a chat. Currently, only ephemeral bot commands and replies to bot ephemeral messages can be sent using the method. The message is persistent across application restarts only if the message database is used. Returns the sent message

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Target chat |
  | topic_id | MessageTopic | Topic in which the message will be sent; pass null if none |
  | receiver_user_id | number | Identifier of the user who will receive the message |
  | callback_query_id | string | Identifier of the callback query that triggered the message; for bots only |
  | replace_callback_query_message | bool | Pass true if the ephemeral message must replace the message from which the callback query originated; for bots only |
  | reply_to | InputMessageReplyTo | Information about the message to be replied to; pass null if none. The message can be an incoming ephemeral message |
  | protect_content | bool | Pass true if the content of the message must be protected from forwarding and saving; for bots only |
  | sending_id | number | Non-persistent identifier, which will be returned in the messageSendingStatePending object and can be used to match sent messages and corresponding updateNewMessage updates |
  | only_preview | bool | Pass true to get a fake message instead of actually sending it |
  | reply_markup | ReplyMarkup | Markup for replying to the message; pass null if none; for bots only |
  | input_message_content | InputMessageContent | The content of the message to be sent. Must be one of the following types: inputMessageText, inputMessageAnimation, inputMessageAudio, inputMessageDocument, inputMessagePhoto, inputMessageRichMessage, inputMessageSticker, inputMessageVideo, inputMessageVideoNote, inputMessageVoiceNote, inputMessageLocation, inputMessageVenue, or inputMessageContact |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_ephemeral_message.html).
  """

  defstruct "@type": "sendEphemeralMessage",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            receiver_user_id: nil,
            callback_query_id: nil,
            replace_callback_query_message: nil,
            reply_to: nil,
            protect_content: nil,
            sending_id: nil,
            only_preview: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.EditStory do
  @moduledoc """
  Changes the content and caption of a story. Can be called only if story.can_be_edited == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the story |
  | story_id | number | Identifier of the story to edit |
  | content | InputStoryContent | New content of the story; pass null to keep the current content |
  | areas | inputStoryAreas | New clickable rectangular areas to be shown on the story media; pass null to keep the current areas. Areas can't be edited if the story content isn't changed |
  | caption | formattedText | New story caption; pass null to keep the current caption |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_story.html).
  """

  defstruct "@type": "editStory",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            content: nil,
            areas: nil,
            caption: nil
end

defmodule Sexy.TDL.Method.GetSearchedForTags do
  @moduledoc """
  Returns recently searched for hashtags or cashtags by their prefix

  Answer: `Sexy.TDL.Object.Hashtags`

  | Name | Type | Description |
  |------|------| ------------|
  | tag_prefix | string | Prefix of hashtags or cashtags to return |
  | limit | number | The maximum number of items to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_searched_for_tags.html).
  """

  defstruct "@type": "getSearchedForTags", "@extra": nil, tag_prefix: nil, limit: nil
end

defmodule Sexy.TDL.Method.SummarizeMessage do
  @moduledoc """
  Summarizes the content of the message with a non-empty summary_language_code

  Answer: `Sexy.TDL.Object.FormattedText`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | translate_to_language_code | string | Pass a language code to which the summary will be translated; pass an empty string if translation isn't needed. See translateText.to_language_code for the list of supported values |
  | tone | string | Tone of the summarization; see translateText.tone for the list of supported values |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1summarize_message.html).
  """

  defstruct "@type": "summarizeMessage",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            translate_to_language_code: nil,
            tone: nil
end

defmodule Sexy.TDL.Method.PlaceGiftAuctionBid do
  @moduledoc """
  Places a bid on an auction gift

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_id | string | Identifier of the gift to place the bid on |
  | star_count | number | The number of Telegram Stars to place in the bid |
  | user_id | number | Identifier of the user who will receive the gift |
  | text | formattedText | Text to show along with the gift; 0-getOption("gift_text_length_max") characters. Only Bold, Italic, Underline, Strikethrough, Spoiler, CustomEmoji, and DateTime entities are allowed. Must be empty if the receiver enabled paid messages |
  | is_private | bool | Pass true to show the gift text and sender only to the gift receiver; otherwise, everyone will be able to see them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1place_gift_auction_bid.html).
  """

  defstruct "@type": "placeGiftAuctionBid",
            "@extra": nil,
            gift_id: nil,
            star_count: nil,
            user_id: nil,
            text: nil,
            is_private: nil
end

defmodule Sexy.TDL.Method.LoadGroupCallParticipants do
  @moduledoc """
  Loads more participants of a group call; not supported in live stories. The loaded participants will be received through updates. Use the field groupCall.loaded_all_participants to check whether all participants have already been loaded

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier. The group call must be previously received through getGroupCall and must be joined or being joined |
  | limit | number | The maximum number of participants to load; up to 100 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_group_call_participants.html).
  """

  defstruct "@type": "loadGroupCallParticipants", "@extra": nil, group_call_id: nil, limit: nil
end

defmodule Sexy.TDL.Method.ShareChatWithBot do
  @moduledoc """
  Shares a chat after pressing a keyboardButtonTypeRequestChat button with the bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | source | KeyboardButtonSource | Source of the button |
  | button_id | number | Identifier of the button |
  | shared_chat_id | number | Identifier of the shared chat |
  | only_check | bool | Pass true to check that the chat can be shared by the button instead of actually sharing it. Doesn't check bot_is_member and bot_administrator_rights restrictions. If the bot must be a member, then all chats from getGroupsInCommon and all chats where the user can add the bot are suitable. In the latter case, the bot will be automatically added to the chat. If the bot must be an administrator, then all chats where the bot already has the requested rights or can be added to administrators by the user are suitable. In the latter case, the bot will be automatically granted the requested rights |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1share_chat_with_bot.html).
  """

  defstruct "@type": "shareChatWithBot",
            "@extra": nil,
            source: nil,
            button_id: nil,
            shared_chat_id: nil,
            only_check: nil
end

defmodule Sexy.TDL.Method.ToggleChatIsPinned do
  @moduledoc """
  Changes the pinned state of a chat. There can be up to getOption("pinned_chat_count_max")/getOption("pinned_archived_chat_count_max") pinned non-secret chats and the same number of secret chats in the main/archive chat list. The limit can be increased with Telegram Premium

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_list | ChatList | Chat list in which to change the pinned state of the chat |
  | chat_id | number | Chat identifier |
  | is_pinned | bool | Pass true to pin the chat; pass false to unpin it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_chat_is_pinned.html).
  """

  defstruct "@type": "toggleChatIsPinned",
            "@extra": nil,
            chat_list: nil,
            chat_id: nil,
            is_pinned: nil
end

defmodule Sexy.TDL.Method.GetPreparedInlineMessage do
  @moduledoc """
  Returns an inline message prepared by a bot to be sent by the current user

  Answer: `Sexy.TDL.Object.PreparedInlineMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the bot that created the message |
  | prepared_message_id | string | Identifier of the prepared message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_prepared_inline_message.html).
  """

  defstruct "@type": "getPreparedInlineMessage",
            "@extra": nil,
            bot_user_id: nil,
            prepared_message_id: nil
end

defmodule Sexy.TDL.Method.ReaddQuickReplyShortcutMessages do
  @moduledoc """
  Re-adds quick reply messages that failed to add. Can be called only for messages for which messageSendingStateFailed.can_retry is true and after the time specified in messageSendingStateFailed.retry_after has passed. If a message is re-added, the corresponding message that failed to send is deleted. Returns the sent messages in the same order as the message identifiers passed in message_ids. If a message can't be re-added, null will be returned instead of the message

  Answer: `Sexy.TDL.Object.QuickReplyMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_name | string | Name of the target shortcut |
  | message_ids | number[] | Identifiers of the quick reply messages to re-add. Message identifiers must be in a strictly increasing order |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1readd_quick_reply_shortcut_messages.html).
  """

  defstruct "@type": "readdQuickReplyShortcutMessages",
            "@extra": nil,
            shortcut_name: nil,
            message_ids: nil
end

defmodule Sexy.TDL.Method.FixTextWithAi do
  @moduledoc """
  Fixes text using an AI model; must not be used in secret chats. May return an error with a message "AICOMPOSE_FLOOD_PREMIUM" if Telegram Premium is required to send further requests

  Answer: `Sexy.TDL.Object.FixedText`

  | Name | Type | Description |
  |------|------| ------------|
  | text | formattedText | The original text |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1fix_text_with_ai.html).
  """

  defstruct "@type": "fixTextWithAi", "@extra": nil, text: nil
end

defmodule Sexy.TDL.Method.GetTonConnectDAppPendingRequests do
  @moduledoc """
  Returns pending requests with a dApp through TON Connect

  Answer: `Sexy.TDL.Object.TonConnectRequests`

  | Name | Type | Description |
  |------|------| ------------|
  | dapp_client_id | string | Hex-encoded public X25519 key of the dApp |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_connect_d_app_pending_requests.html).
  """

  defstruct "@type": "getTonConnectDAppPendingRequests", "@extra": nil, dapp_client_id: nil
end

defmodule Sexy.TDL.Method.CreateGiftCollection do
  @moduledoc """
  Creates a collection from gifts on the current user's or a channel's profile page; requires can_post_messages administrator right in the channel chat. An owner can have up to getOption("gift_collection_count_max") gift collections. The new collection will be added to the end of the gift collection list of the owner. Returns the created collection

  Answer: `Sexy.TDL.Object.GiftCollection`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that received the gifts |
  | name | string | Name of the collection; 1-12 characters |
  | received_gift_ids | string[] | Identifiers of the gifts to add to the collection; 0-getOption("gift_collection_size_max") identifiers |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_gift_collection.html).
  """

  defstruct "@type": "createGiftCollection",
            "@extra": nil,
            owner_id: nil,
            name: nil,
            received_gift_ids: nil
end

defmodule Sexy.TDL.Method.DeclineGroupCallInvitation do
  @moduledoc """
  Declines an invitation to an active group call via messageGroupCall. Can be called both by the sender and the receiver of the invitation

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the message |
  | message_id | number | Identifier of the message of the type messageGroupCall |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1decline_group_call_invitation.html).
  """

  defstruct "@type": "declineGroupCallInvitation", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.CreateChatSubscriptionInviteLink do
  @moduledoc """
  Creates a new subscription invite link for a channel chat. Requires can_invite_users right in the chat

  Answer: `Sexy.TDL.Object.ChatInviteLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | name | string | Invite link name; 0-32 characters |
  | subscription_pricing | starSubscriptionPricing | Information about the subscription plan that will be applied to the users joining the chat via the link. The subscription period must be 2592000 in the production environment, and 60 or 300 if the Telegram test environment is used |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_chat_subscription_invite_link.html).
  """

  defstruct "@type": "createChatSubscriptionInviteLink",
            "@extra": nil,
            chat_id: nil,
            name: nil,
            subscription_pricing: nil
end

defmodule Sexy.TDL.Method.GetPhoneNumberInfoSync do
  @moduledoc """
  Returns information about a phone number by its prefix synchronously. getCountries must be called at least once after changing localization to the specified language if properly localized country information is expected. Can be called synchronously

  Answer: `Sexy.TDL.Object.PhoneNumberInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | language_code | string | A two-letter ISO 639-1 language code for country information localization |
  | phone_number_prefix | string | The phone number prefix |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_phone_number_info_sync.html).
  """

  defstruct "@type": "getPhoneNumberInfoSync",
            "@extra": nil,
            language_code: nil,
            phone_number_prefix: nil
end

defmodule Sexy.TDL.Method.SendGiftPurchaseOffer do
  @moduledoc """
  Sends an offer to purchase an upgraded gift

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that currently owns the gift and will receive the offer |
  | gift_name | string | Name of the upgraded gift |
  | price | GiftResalePrice | The price that the user agreed to pay for the gift |
  | duration | number | Duration of the offer, in seconds; must be one of 21600, 43200, 86400, 129600, 172800, or 259200. Can also be 120 if the Telegram test environment is used |
  | paid_message_star_count | number | The number of Telegram Stars the user agreed to pay additionally for sending the offer message to the current gift owner; pass userFullInfo.outgoing_paid_message_star_count for users and 0 otherwise |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_gift_purchase_offer.html).
  """

  defstruct "@type": "sendGiftPurchaseOffer",
            "@extra": nil,
            owner_id: nil,
            gift_name: nil,
            price: nil,
            duration: nil,
            paid_message_star_count: nil
end

defmodule Sexy.TDL.Method.CreateChatInviteLink do
  @moduledoc """
  Creates a new invite link for a chat. Available in basic groups, supergroups, and channels. Requires administrator privileges and can_invite_users right in the chat

  Answer: `Sexy.TDL.Object.ChatInviteLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | name | string | Invite link name; 0-32 characters |
  | expiration_date | number | Point in time (Unix timestamp) when the link will expire; pass 0 if never |
  | member_limit | number | The maximum number of chat members who can join the chat via the link simultaneously; 0-99999; pass 0 if not limited |
  | creates_join_request | bool | Pass true if users joining the chat via the link need to be approved by chat administrators. In this case, member_limit must be 0 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_chat_invite_link.html).
  """

  defstruct "@type": "createChatInviteLink",
            "@extra": nil,
            chat_id: nil,
            name: nil,
            expiration_date: nil,
            member_limit: nil,
            creates_join_request: nil
end

defmodule Sexy.TDL.Method.SetMessageReactions do
  @moduledoc """
  Sets reactions on a message; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | reaction_types | ReactionType[] | Types of the reaction to set; pass an empty list to remove the reactions |
  | is_big | bool | Pass true if the reactions are added with a big animation |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_message_reactions.html).
  """

  defstruct "@type": "setMessageReactions",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reaction_types: nil,
            is_big: nil
end

defmodule Sexy.TDL.Method.ListenToAudio do
  @moduledoc """
  Informs TDLib that an audio file was listened to by the user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | audio_file_id | number | Identifier of the file with the audio |
  | duration | number | Duration of listening to the audio, in seconds |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1listen_to_audio.html).
  """

  defstruct "@type": "listenToAudio", "@extra": nil, audio_file_id: nil, duration: nil
end

defmodule Sexy.TDL.Method.SearchGiftsForResale do
  @moduledoc """
  Returns upgraded gifts that can be bought from other owners using sendResoldGift or getGiftOnChainPurchaseTransaction. If more than one gift identifier is specified, then the rarity of the attributes in giftsForResale.models, giftsForResale.symbols, and giftsForResale.backdrops is upgradedGiftAttributeRarityPerMille with per_mille == 0 and must not be shown

  Answer: `Sexy.TDL.Object.GiftsForResale`

  | Name | Type | Description |
  |------|------| ------------|
  | gift_ids | string[] | Identifiers of the regular gifts that were upgraded to unique gifts; 1-getOption("gift_resale_search_gift_count_max") identifiers |
  | query | string | Query to search for in names of models, symbols, and backdrops of the gifts; may be empty to return all gifts |
  | order | GiftForResaleOrder | Order in which the results will be sorted |
  | reverse_order | bool | Pass true to sort the results in the reverse order |
  | for_crafting | bool | Pass true to get only gifts suitable for crafting; must be false if more than one gift identifier is specified, query is non-empty, or reverse_order is true |
  | for_stars | bool | Pass true to get gifts that can be bought using Telegram Stars. If none of for_stars, for_grams, and for_fragment is true, then gifts that can be bought using Telegram Stars or TON Grams are returned, except gifts sold on-chain. The filter must be shown only if getOption("show_gift_resale_star_filter") is true and must be selected by default if getOption("select_gift_resale_star_filter_by_default") is true |
  | for_grams | bool | Pass true to get gifts that can be bought using TON Grams, including gifts sold on-chain using a fixed-price sale contract if getOption("can_buy_on_chain_fixed_price_gifts") is true. The filter must be shown only if getOption("show_gift_resale_gram_filter") is true and must be selected by default if getOption("select_gift_resale_gram_filter_by_default") is true |
  | for_fragment | bool | Pass true to get gifts sold on-chain on Fragment; may be true only if getOption("can_buy_on_chain_gifts") is true. Must be false if for_crafting is true or if the gift will be bought for another user or a channel chat. Must be false if more than one gift identifier is specified, query is non-empty, or reverse_order is true |
  | attributes | UpgradedGiftAttributeId[] | Attributes used to filter gifts. If multiple attributes of the same type are specified, then all of them are allowed. If no attributes of a specific type are specified, then all values for this attribute type are allowed. Model attributes must not be specified if more than one gift identifier is specified |
  | offset | string | Offset of the first entry to return as received from the previous request with the same order and attributes; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of gifts to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_gifts_for_resale.html).
  """

  defstruct "@type": "searchGiftsForResale",
            "@extra": nil,
            gift_ids: nil,
            query: nil,
            order: nil,
            reverse_order: nil,
            for_crafting: nil,
            for_stars: nil,
            for_grams: nil,
            for_fragment: nil,
            attributes: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ConfirmBusinessConnectedBot do
  @moduledoc """
  Confirms an unconfirmed business connection of the current user from another device

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | User identifier of the bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1confirm_business_connected_bot.html).
  """

  defstruct "@type": "confirmBusinessConnectedBot", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.GetChatFolderChatCount do
  @moduledoc """
  Returns the approximate number of chats in a chat folder being created. Main and archive chat lists must be fully preloaded for this function to work correctly

  Answer: `Sexy.TDL.Object.Count`

  | Name | Type | Description |
  |------|------| ------------|
  | folder | chatFolder | The new chat folder |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_folder_chat_count.html).
  """

  defstruct "@type": "getChatFolderChatCount", "@extra": nil, folder: nil
end

defmodule Sexy.TDL.Method.SearchPublicStoriesByTag do
  @moduledoc """
  Searches for public stories containing the given hashtag or cashtag. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit

  Answer: `Sexy.TDL.Object.FoundStories`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | Identifier of the chat that posted the stories to search for; pass 0 to search stories in all chats |
  | tag | string | Hashtag or cashtag to search for |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of stories to be returned; up to 100. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_public_stories_by_tag.html).
  """

  defstruct "@type": "searchPublicStoriesByTag",
            "@extra": nil,
            story_poster_chat_id: nil,
            tag: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.RequestPasswordRecovery do
  @moduledoc """
  Requests to send a 2-step verification password recovery code to an email address that was previously set up

  Answer: `Sexy.TDL.Object.EmailAddressAuthenticationCodeInfo`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1request_password_recovery.html).
  """

  defstruct "@type": "requestPasswordRecovery", "@extra": nil
end

defmodule Sexy.TDL.Method.RemoveLoginPasskey do
  @moduledoc """
  Removes a passkey from the list of passkeys allowed to be used for the login by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | passkey_id | string | Unique identifier of the passkey to remove |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_login_passkey.html).
  """

  defstruct "@type": "removeLoginPasskey", "@extra": nil, passkey_id: nil
end

defmodule Sexy.TDL.Method.DeleteChatFolderInviteLink do
  @moduledoc """
  Deletes an invite link for a chat folder

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |
  | invite_link | string | Invite link to be deleted |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat_folder_invite_link.html).
  """

  defstruct "@type": "deleteChatFolderInviteLink",
            "@extra": nil,
            chat_folder_id: nil,
            invite_link: nil
end

defmodule Sexy.TDL.Method.GetLinkPreview do
  @moduledoc """
  Returns a link preview by the text of a message. Do not call this function too often. Returns a 404 error if the text has no link preview

  Answer: `Sexy.TDL.Object.LinkPreview`

  | Name | Type | Description |
  |------|------| ------------|
  | text | formattedText | Message text with formatting |
  | link_preview_options | linkPreviewOptions | Options to be used for generation of the link preview; pass null to use default link preview options |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_link_preview.html).
  """

  defstruct "@type": "getLinkPreview", "@extra": nil, text: nil, link_preview_options: nil
end

defmodule Sexy.TDL.Method.GetExternalLinkInfo do
  @moduledoc """
  Returns information about an action to be done when the current user clicks an external link. Don't use this method for links from secret chats if link preview is disabled in secret chats, and use getLinkWebBrowserType directly

  Answer: one of the group `Sexy.TDL.Object.LoginUrlInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | link | string | The link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_external_link_info.html).
  """

  defstruct "@type": "getExternalLinkInfo", "@extra": nil, link: nil
end

defmodule Sexy.TDL.Method.GetForumTopicPopularIcons do
  @moduledoc """
  Returns the list of custom emoji that are most often used as icons of recent topics in a forum supergroup chat

  Answer: `Sexy.TDL.Object.Stickers`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_forum_topic_popular_icons.html).
  """

  defstruct "@type": "getForumTopicPopularIcons", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.EditBusinessMessageLiveLocation do
  @moduledoc """
  Edits the content of a live location in a message sent on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.BusinessMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which the message was sent |
  | chat_id | number | The chat the message belongs to |
  | message_id | number | Identifier of the message |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none |
  | location | liveLocation | New live location of the message; pass null to stop sharing the live location. If the new live_period isn't set to 0x7FFFFFFF, then it must not exceed the current live_period by more than a day, and the live location expiration date must remain in the next 90 days |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_business_message_live_location.html).
  """

  defstruct "@type": "editBusinessMessageLiveLocation",
            "@extra": nil,
            business_connection_id: nil,
            chat_id: nil,
            message_id: nil,
            reply_markup: nil,
            location: nil
end

defmodule Sexy.TDL.Method.GetChatFolderChatsToLeave do
  @moduledoc """
  Returns identifiers of pinned or always included chats from a chat folder that are suggested to be left when the chat folder is deleted

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_folder_chats_to_leave.html).
  """

  defstruct "@type": "getChatFolderChatsToLeave", "@extra": nil, chat_folder_id: nil
end

defmodule Sexy.TDL.Method.DeleteDirectMessagesChatTopicHistory do
  @moduledoc """
  Deletes all messages in the topic in a channel direct messages chat administered by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | topic_id | number | Identifier of the topic whose messages will be deleted |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_direct_messages_chat_topic_history.html).
  """

  defstruct "@type": "deleteDirectMessagesChatTopicHistory",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil
end

defmodule Sexy.TDL.Method.AddWebBrowserSettingsException do
  @moduledoc """
  Adds special handling for the opening of the specified URL

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | open_external_browser | bool | Pass true if the specified website must be opened in an external browser; pass false to open it in the in-app browser. There can be at most 100 exceptions in each list of the exceptions |
  | url | string | URL of the website |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_web_browser_settings_exception.html).
  """

  defstruct "@type": "addWebBrowserSettingsException",
            "@extra": nil,
            open_external_browser: nil,
            url: nil
end

defmodule Sexy.TDL.Method.EditChatFolder do
  @moduledoc """
  Edits an existing chat folder. Returns information about the edited chat folder

  Answer: `Sexy.TDL.Object.ChatFolderInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |
  | folder | chatFolder | The edited chat folder |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_chat_folder.html).
  """

  defstruct "@type": "editChatFolder", "@extra": nil, chat_folder_id: nil, folder: nil
end

defmodule Sexy.TDL.Method.SetStoryReaction do
  @moduledoc """
  Changes the chosen reaction on a story that has already been sent; not supported for live stories

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | The identifier of the poster of the story |
  | story_id | number | The identifier of the story |
  | reaction_type | ReactionType | Type of the reaction to set; pass null to remove the reaction. Custom emoji reactions can be used only by Telegram Premium users. Paid reactions can't be set |
  | update_recent_reactions | bool | Pass true if the reaction needs to be added to recent reactions |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_story_reaction.html).
  """

  defstruct "@type": "setStoryReaction",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            reaction_type: nil,
            update_recent_reactions: nil
end

defmodule Sexy.TDL.Method.MintGift do
  @moduledoc """
  Mints an upgraded gift as an NFT on the TON blockchain and sends the NFT directly to the TON wallet of the current user, which is created automatically if the user has no wallet yet; requires owner privileges for gifts owned by a chat. The user must have a valid temporary password; see createTemporaryPassword. Minting is irreversible. The NFT will be received by the wallet in a few seconds after the request succeeds

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | received_gift_id | string | Identifier of the gift |
  | keep_on_profile | bool | Pass true to keep the gift displayed on the user's or the chat's profile page after minting |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1mint_gift.html).
  """

  defstruct "@type": "mintGift", "@extra": nil, received_gift_id: nil, keep_on_profile: nil
end

defmodule Sexy.TDL.Method.GetChatAdministrators do
  @moduledoc """
  Returns a list of administrators of the chat with their custom titles

  Answer: `Sexy.TDL.Object.ChatAdministrators`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_administrators.html).
  """

  defstruct "@type": "getChatAdministrators", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetMe do
  @moduledoc """
  Returns the current user

  Answer: `Sexy.TDL.Object.User`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_me.html).
  """

  defstruct "@type": "getMe", "@extra": nil
end

defmodule Sexy.TDL.Method.GetPremiumFeatures do
  @moduledoc """
  Returns information about features available to Premium users

  Answer: `Sexy.TDL.Object.PremiumFeatures`

  | Name | Type | Description |
  |------|------| ------------|
  | source | PremiumSource | Source of the request; pass null if the method is called from some non-standard source |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_premium_features.html).
  """

  defstruct "@type": "getPremiumFeatures", "@extra": nil, source: nil
end

defmodule Sexy.TDL.Method.AddLocalMessage do
  @moduledoc """
  Adds a local message to a chat. The message is persistent across application restarts only if the message database is used. Returns the added message

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Target chat; channel direct messages chats aren't supported |
  | sender_id | MessageSender | Identifier of the sender of the message |
  | reply_to | InputMessageReplyTo | Information about the message or story to be replied to; pass null if none |
  | disable_notification | bool | Pass true to disable notification for the message |
  | input_message_content | InputMessageContent | The content of the message to be added |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_local_message.html).
  """

  defstruct "@type": "addLocalMessage",
            "@extra": nil,
            chat_id: nil,
            sender_id: nil,
            reply_to: nil,
            disable_notification: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetSavedAnimations do
  @moduledoc """
  Returns saved animations

  Answer: `Sexy.TDL.Object.Animations`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_saved_animations.html).
  """

  defstruct "@type": "getSavedAnimations", "@extra": nil
end

defmodule Sexy.TDL.Method.ApplyUnpaidMessagesToken do
  @moduledoc """
  Allows the current user to send unpaid messages to the given user, who requires payment for incoming messages, using a token from an internal link of the type internalLinkTypePublicChat, internalLinkTypeUserPhoneNumber, or internalLinkTypeUserToken. The first message sent to the user will be preceded by a messageUnpaidMessagesAllowedByLink message. Repeated calls and calls for the current user have no effect

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |
  | token | string | Token from the link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1apply_unpaid_messages_token.html).
  """

  defstruct "@type": "applyUnpaidMessagesToken", "@extra": nil, user_id: nil, token: nil
end

defmodule Sexy.TDL.Method.TestCallEmpty do
  @moduledoc """
  Does nothing; for testing only. This is an offline method. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_call_empty.html).
  """

  defstruct "@type": "testCallEmpty", "@extra": nil
end

defmodule Sexy.TDL.Method.EndGroupCall do
  @moduledoc """
  Ends a group call. Requires groupCall.can_be_managed right for video chats and live stories or groupCall.is_owned otherwise

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1end_group_call.html).
  """

  defstruct "@type": "endGroupCall", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.SetUserEmojiStatus do
  @moduledoc """
  Changes the emoji status of a user; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |
  | emoji_status | emojiStatus | New emoji status; pass null to switch to the default badge |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_user_emoji_status.html).
  """

  defstruct "@type": "setUserEmojiStatus", "@extra": nil, user_id: nil, emoji_status: nil
end

defmodule Sexy.TDL.Method.SearchWebApp do
  @moduledoc """
  Returns information about a Web App by its short name. Returns a 404 error if the Web App is not found

  Answer: `Sexy.TDL.Object.FoundWebApp`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | web_app_short_name | string | Short name of the Web App |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_web_app.html).
  """

  defstruct "@type": "searchWebApp", "@extra": nil, bot_user_id: nil, web_app_short_name: nil
end

defmodule Sexy.TDL.Method.RemoveTopChat do
  @moduledoc """
  Removes a chat from the list of frequently used chats. Supported only if the chat info database is enabled

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | category | TopChatCategory | Category of frequently used chats |
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_top_chat.html).
  """

  defstruct "@type": "removeTopChat", "@extra": nil, category: nil, chat_id: nil
end

defmodule Sexy.TDL.Method.PinChatMessage do
  @moduledoc """
  Pins a message in a chat. A message can be pinned only if messageProperties.can_be_pinned

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | message_id | number | Identifier of the new pinned message |
  | disable_notification | bool | Pass true to disable notification about the pinned message. Notifications are always disabled in channels and private chats |
  | only_for_self | bool | Pass true to pin the message only for self; private chats only |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1pin_chat_message.html).
  """

  defstruct "@type": "pinChatMessage",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            disable_notification: nil,
            only_for_self: nil
end

defmodule Sexy.TDL.Method.GetBotInfoShortDescription do
  @moduledoc """
  Returns the text shown on a bot's profile page and sent together with the link when users share the bot in the given language. Can be called only if userTypeBot.can_be_edited == true

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot |
  | language_code | string | A two-letter ISO 639-1 language code or an empty string |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_bot_info_short_description.html).
  """

  defstruct "@type": "getBotInfoShortDescription",
            "@extra": nil,
            bot_user_id: nil,
            language_code: nil
end

defmodule Sexy.TDL.Method.EditWidgetData do
  @moduledoc """
  Edits public data of a shared widget created by the bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | widget_id | string | Identifier of the shared widget |
  | public_data | string | New public data of the widget |
  | cache_time | number | Time during which the public data can be cached, in seconds; 5-3600. Pass 0 to keep the current value, which is 30 by default |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_widget_data.html).
  """

  defstruct "@type": "editWidgetData",
            "@extra": nil,
            widget_id: nil,
            public_data: nil,
            cache_time: nil
end

defmodule Sexy.TDL.Method.GetStarGiveawayPaymentOptions do
  @moduledoc """
  Returns available options for Telegram Star giveaway creation

  Answer: `Sexy.TDL.Object.StarGiveawayPaymentOptions`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_star_giveaway_payment_options.html).
  """

  defstruct "@type": "getStarGiveawayPaymentOptions", "@extra": nil
end

defmodule Sexy.TDL.Method.DeleteBusinessMessages do
  @moduledoc """
  Deletes messages on behalf of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection through which the messages were received |
  | message_ids | number[] | Identifiers of the messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_business_messages.html).
  """

  defstruct "@type": "deleteBusinessMessages",
            "@extra": nil,
            business_connection_id: nil,
            message_ids: nil
end

defmodule Sexy.TDL.Method.GetStoryAvailableReactions do
  @moduledoc """
  Returns reactions that can be chosen for a story

  Answer: `Sexy.TDL.Object.AvailableReactions`

  | Name | Type | Description |
  |------|------| ------------|
  | row_size | number | Number of reactions per row; 5-25 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_story_available_reactions.html).
  """

  defstruct "@type": "getStoryAvailableReactions", "@extra": nil, row_size: nil
end

defmodule Sexy.TDL.Method.GetTonWalletOwnershipProofChallenge do
  @moduledoc """
  Returns a challenge that may be used to prove ownership of a TON wallet; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.TonWalletOwnershipProofChallenge`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_ownership_proof_challenge.html).
  """

  defstruct "@type": "getTonWalletOwnershipProofChallenge", "@extra": nil
end

defmodule Sexy.TDL.Method.GetChatMessageCalendar do
  @moduledoc """
  Returns information about the next messages of the specified type in the chat split by days. Returns the results in reverse chronological order. Can return a partial result for the last returned day. The behavior of this method depends on the value of the option "utc_time_offset"

  Answer: `Sexy.TDL.Object.MessageCalendar`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which to return information about messages |
  | topic_id | MessageTopic | Pass a topic identifier to get the result only in a specific topic; pass null to get the result in all topics; forum topics and message threads aren't supported |
  | filter | SearchMessagesFilter | Filter for message content. Filters searchMessagesFilterEmpty, searchMessagesFilterMention, searchMessagesFilterUnreadMention, searchMessagesFilterUnreadReaction, and searchMessagesFilterUnreadPollVote are unsupported in this function |
  | from_message_id | number | The message identifier from which to return information about messages; use 0 to get results from the last message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_message_calendar.html).
  """

  defstruct "@type": "getChatMessageCalendar",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            filter: nil,
            from_message_id: nil
end

defmodule Sexy.TDL.Method.CheckChatFolderInviteLink do
  @moduledoc """
  Checks the validity of an invite link for a chat folder and returns information about the corresponding chat folder

  Answer: `Sexy.TDL.Object.ChatFolderInviteLinkInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | invite_link | string | Invite link to be checked |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_chat_folder_invite_link.html).
  """

  defstruct "@type": "checkChatFolderInviteLink", "@extra": nil, invite_link: nil
end

defmodule Sexy.TDL.Method.GetPasswordState do
  @moduledoc """
  Returns the current state of 2-step verification

  Answer: `Sexy.TDL.Object.PasswordState`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_password_state.html).
  """

  defstruct "@type": "getPasswordState", "@extra": nil
end

defmodule Sexy.TDL.Method.AddQuickReplyShortcutMessageAlbum do
  @moduledoc """
  Adds 2-10 messages grouped together into an album to a quick reply shortcut. Currently, only audio, document, photo, and video messages can be grouped into an album. Documents and audio files can only be grouped in an album with messages of the same type. Returns the sent messages

  Answer: `Sexy.TDL.Object.QuickReplyMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_name | string | Name of the target shortcut |
  | reply_to_message_id | number | Identifier of a quick reply message in the same shortcut to be replied to; pass 0 if none |
  | input_message_contents | InputMessageContent[] | Contents of messages to be sent. At most 10 messages can be added to an album. All messages must have the same value of show_caption_above_media |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_quick_reply_shortcut_message_album.html).
  """

  defstruct "@type": "addQuickReplyShortcutMessageAlbum",
            "@extra": nil,
            shortcut_name: nil,
            reply_to_message_id: nil,
            input_message_contents: nil
end

defmodule Sexy.TDL.Method.GetDefaultChatPhotoCustomEmojiStickers do
  @moduledoc """
  Returns the default list of custom emoji stickers for placing on a chat photo

  Answer: `Sexy.TDL.Object.Stickers`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_default_chat_photo_custom_emoji_stickers.html).
  """

  defstruct "@type": "getDefaultChatPhotoCustomEmojiStickers", "@extra": nil
end

defmodule Sexy.TDL.Method.LeaveGroupCall do
  @moduledoc """
  Leaves a group call

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1leave_group_call.html).
  """

  defstruct "@type": "leaveGroupCall", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.SetChatDirectMessagesGroup do
  @moduledoc """
  Changes direct messages group settings for a channel chat; requires owner privileges in the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the channel chat |
  | is_enabled | bool | Pass true if the direct messages group is enabled for the channel chat; pass false otherwise |
  | paid_message_star_count | number | The new number of Telegram Stars that must be paid for each message that is sent to the direct messages chat unless the sender is an administrator of the channel chat; 0-getOption("paid_message_star_count_max"). The channel will receive getOption("paid_message_earnings_per_mille") Telegram Stars for each 1000 Telegram Stars paid for message sending. Requires supergroupFullInfo.can_enable_paid_messages for positive amounts |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_direct_messages_group.html).
  """

  defstruct "@type": "setChatDirectMessagesGroup",
            "@extra": nil,
            chat_id: nil,
            is_enabled: nil,
            paid_message_star_count: nil
end

defmodule Sexy.TDL.Method.LoadTonWalletState do
  @moduledoc """
  Loads the state of the TON wallet of the current user; can be used only if getOption("can_use_ton_wallet")

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_ton_wallet_state.html).
  """

  defstruct "@type": "loadTonWalletState", "@extra": nil
end

defmodule Sexy.TDL.Method.SetChatPinnedStories do
  @moduledoc """
  Changes the list of pinned stories on a chat page; requires can_edit_stories administrator right in the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that posted the stories |
  | story_ids | number[] | New list of pinned stories. All stories must be posted to the chat page first. There can be up to getOption("pinned_story_count_max") pinned stories on a chat page |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_pinned_stories.html).
  """

  defstruct "@type": "setChatPinnedStories", "@extra": nil, chat_id: nil, story_ids: nil
end

defmodule Sexy.TDL.Method.GetSuitableDiscussionChats do
  @moduledoc """
  Returns a list of basic group and supergroup chats that can be used as a discussion group for a channel. Returned basic group chats must first be upgraded to supergroups before they can be set as a discussion group. To set a returned supergroup as a discussion group, access to its old messages must be enabled using toggleSupergroupIsAllHistoryAvailable first

  Answer: `Sexy.TDL.Object.Chats`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_suitable_discussion_chats.html).
  """

  defstruct "@type": "getSuitableDiscussionChats", "@extra": nil
end

defmodule Sexy.TDL.Method.FixRecognizedTextWithAi do
  @moduledoc """
  Fixes text received as a result of speech recognition using an AI model by correcting recognition errors and adding punctuation; must not be used in secret chats. May return an error with a message "AICOMPOSE_FLOOD_PREMIUM" if Telegram Premium is required to send further requests

  Answer: `Sexy.TDL.Object.FormattedText`

  | Name | Type | Description |
  |------|------| ------------|
  | text | formattedText | The recognized text |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1fix_recognized_text_with_ai.html).
  """

  defstruct "@type": "fixRecognizedTextWithAi", "@extra": nil, text: nil
end

defmodule Sexy.TDL.Method.GetChatSponsoredMessages do
  @moduledoc """
  Returns sponsored messages to be shown in a chat; for channel chats and chats with bots only

  Answer: `Sexy.TDL.Object.SponsoredMessages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_sponsored_messages.html).
  """

  defstruct "@type": "getChatSponsoredMessages", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.PingProxy do
  @moduledoc """
  Computes the time needed to receive a response from a Telegram server through a proxy. Can be called before authorization

  Answer: `Sexy.TDL.Object.Seconds`

  | Name | Type | Description |
  |------|------| ------------|
  | proxy | proxy | The proxy to test; pass null to ping a Telegram server without a proxy |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1ping_proxy.html).
  """

  defstruct "@type": "pingProxy", "@extra": nil, proxy: nil
end

defmodule Sexy.TDL.Method.GetVideoMessageAdvertisements do
  @moduledoc """
  Returns advertisements to be shown while a video from a message is watched. Available only if messageProperties.can_get_video_advertisements

  Answer: `Sexy.TDL.Object.VideoMessageAdvertisements`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the message |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_video_message_advertisements.html).
  """

  defstruct "@type": "getVideoMessageAdvertisements", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.DownloadFile do
  @moduledoc """
  Downloads a file from the cloud. Download progress and completion of the download will be notified through updateFile updates

  Answer: `Sexy.TDL.Object.File`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file to download |
  | priority | number | Priority of the download (1-32). The higher the priority, the earlier the file will be downloaded. If the priorities of two files are equal, then the last one for which downloadFile/addFileToDownloads was called will be downloaded first |
  | offset | number | The starting position from which the file needs to be downloaded |
  | limit | number | Number of bytes that need to be downloaded starting from the "offset" position before the download will automatically be canceled; use 0 to download without a limit |
  | synchronous | bool | Pass true to return the response only after the file download has succeeded, has failed, has been canceled, or a new downloadFile request with different offset/limit parameters was sent; pass false to return the file state immediately, just after the download has been started |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1download_file.html).
  """

  defstruct "@type": "downloadFile",
            "@extra": nil,
            file_id: nil,
            priority: nil,
            offset: nil,
            limit: nil,
            synchronous: nil
end

defmodule Sexy.TDL.Method.GetChatHistory do
  @moduledoc """
  Returns messages in a chat. The messages are returned in reverse chronological order (i.e., in order of decreasing message.id). For optimal performance, the number of returned messages is chosen by TDLib. This is an offline method if only_local is true

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | from_message_id | number | Identifier of the message starting from which history must be fetched; use 0 to get results from the last message |
  | offset | number | Specify 0 to get results from exactly the message from_message_id or a negative number from -99 to -1 to get additionally -offset newer messages |
  | limit | number | The maximum number of messages to be returned; must be positive and can't be greater than 100. If the offset is negative, then the limit must be greater than or equal to -offset. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |
  | only_local | bool | Pass true to get only messages that are available without sending network requests |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_history.html).
  """

  defstruct "@type": "getChatHistory",
            "@extra": nil,
            chat_id: nil,
            from_message_id: nil,
            offset: nil,
            limit: nil,
            only_local: nil
end

defmodule Sexy.TDL.Method.SetProfileAccentColor do
  @moduledoc """
  Changes the accent color and background custom emoji for the profile of the current user; for Telegram Premium users only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | profile_accent_color_id | number | Identifier of the accent color to use for the profile; pass -1 if none |
  | profile_background_custom_emoji_id | string | Identifier of a custom emoji to be shown on the user's profile photo background; 0 if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_profile_accent_color.html).
  """

  defstruct "@type": "setProfileAccentColor",
            "@extra": nil,
            profile_accent_color_id: nil,
            profile_background_custom_emoji_id: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupIsForum do
  @moduledoc """
  Toggles whether the supergroup is a forum; requires owner privileges in the supergroup. Discussion supergroups can't be converted to forums

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup |
  | is_forum | bool | New value of is_forum |
  | has_forum_tabs | bool | New value of has_forum_tabs; ignored if is_forum is false |
  | has_forum_sidebar | bool | New value of has_forum_sidebar; ignored if is_forum is false. Must be false if has_forum_tabs is true |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_is_forum.html).
  """

  defstruct "@type": "toggleSupergroupIsForum",
            "@extra": nil,
            supergroup_id: nil,
            is_forum: nil,
            has_forum_tabs: nil,
            has_forum_sidebar: nil
end

defmodule Sexy.TDL.Method.SetLogVerbosityLevel do
  @moduledoc """
  Sets the verbosity level of the internal logging of TDLib. Can be called synchronously

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | new_verbosity_level | number | New value of the verbosity level for logging. Value 0 corresponds to fatal errors, value 1 corresponds to errors, value 2 corresponds to warnings and debug warnings, value 3 corresponds to informational, value 4 corresponds to debug, value 5 corresponds to verbose debug, a value greater than 5 and up to 1023 can be used to enable even more logging |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_log_verbosity_level.html).
  """

  defstruct "@type": "setLogVerbosityLevel", "@extra": nil, new_verbosity_level: nil
end

defmodule Sexy.TDL.Method.GetTonWalletStakingInfo do
  @moduledoc """
  Returns information about staking of TON Grams from the TON wallet of the current user; can be used only if getOption("can_use_ton_wallet_staking"). The information may be up to 2 minutes old. The method must be called again 3-5 seconds after a staking transaction is sent

  Answer: `Sexy.TDL.Object.TonWalletStakingInfo`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_wallet_staking_info.html).
  """

  defstruct "@type": "getTonWalletStakingInfo", "@extra": nil
end

defmodule Sexy.TDL.Method.AddRecentSticker do
  @moduledoc """
  Manually adds a new sticker to the list of recently used stickers. The new sticker is added to the top of the list. If the sticker was already in the list, it is removed from the list first. Only stickers belonging to a sticker set or in WEBP or WEBM format can be added to this list. Emoji stickers can't be added to recent stickers

  Answer: `Sexy.TDL.Object.Stickers`

  | Name | Type | Description |
  |------|------| ------------|
  | is_attached | bool | Pass true to add the sticker to the list of stickers recently attached to photo or video files; pass false to add the sticker to the list of recently sent stickers |
  | sticker | InputFile | Sticker file to add |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_recent_sticker.html).
  """

  defstruct "@type": "addRecentSticker", "@extra": nil, is_attached: nil, sticker: nil
end

defmodule Sexy.TDL.Method.SetTdlibParameters do
  @moduledoc """
  Sets the parameters for TDLib initialization. Works only when the current authorization state is authorizationStateWaitTdlibParameters

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | use_test_dc | bool | Pass true to use the Telegram test environment instead of the production environment |
  | database_directory | string | The path to the directory for the persistent database; if empty, the current working directory will be used |
  | files_directory | string | The path to the directory for storing files; if empty, database_directory will be used |
  | database_encryption_key | bytes | Encryption key for the database. If the encryption key is invalid, then an error with code 401 will be returned |
  | use_file_database | bool | Pass true to keep information about downloaded and uploaded files between application restarts |
  | use_chat_info_database | bool | Pass true to keep cache of users, basic groups, supergroups, channels, and secret chats between restarts. Implies use_file_database |
  | use_message_database | bool | Pass true to keep cache of chats and messages between restarts. Implies use_chat_info_database |
  | use_secret_chats | bool | Pass true to enable support for secret chats |
  | api_id | number | Application identifier for Telegram API access, which can be obtained at https://my.telegram.org |
  | api_hash | string | Application identifier hash for Telegram API access, which can be obtained at https://my.telegram.org |
  | system_language_code | string | IETF language tag of the user's operating system language; must be non-empty |
  | device_model | string | Model of the device the application is being run on; must be non-empty |
  | system_version | string | Version of the operating system the application is being run on. If empty, the version is automatically detected by TDLib |
  | application_version | string | Application version; must be non-empty |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_tdlib_parameters.html).
  """

  defstruct "@type": "setTdlibParameters",
            "@extra": nil,
            use_test_dc: nil,
            database_directory: nil,
            files_directory: nil,
            database_encryption_key: nil,
            use_file_database: nil,
            use_chat_info_database: nil,
            use_message_database: nil,
            use_secret_chats: nil,
            api_id: nil,
            api_hash: nil,
            system_language_code: nil,
            device_model: nil,
            system_version: nil,
            application_version: nil
end

defmodule Sexy.TDL.Method.SearchStringsByPrefix do
  @moduledoc """
  Searches for the specified query by word prefixes in the provided strings. Returns 0-based positions of strings that matched. Can be called synchronously

  Answer: `Sexy.TDL.Object.FoundPositions`

  | Name | Type | Description |
  |------|------| ------------|
  | strings | string[] | The strings to search in for the query |
  | query | string | Query to search for |
  | limit | number | The maximum number of objects to return |
  | return_none_for_empty_query | bool | Pass true to receive no results for an empty query |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_strings_by_prefix.html).
  """

  defstruct "@type": "searchStringsByPrefix",
            "@extra": nil,
            strings: nil,
            query: nil,
            limit: nil,
            return_none_for_empty_query: nil
end

defmodule Sexy.TDL.Method.GetPollVoteStatistics do
  @moduledoc """
  Returns statistics of poll votes in a poll

  Answer: `Sexy.TDL.Object.PollVoteStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the poll belongs |
  | message_id | number | Identifier of the message containing the poll. Use messageProperties.can_get_poll_vote_statistics to check whether the method can be used for a message |
  | is_dark | bool | Pass true if a dark theme is used by the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_poll_vote_statistics.html).
  """

  defstruct "@type": "getPollVoteStatistics",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            is_dark: nil
end

defmodule Sexy.TDL.Method.StartLiveStory do
  @moduledoc """
  Starts a new live story on behalf of a chat; requires can_post_stories administrator right for channel chats

  Answer: one of the group `Sexy.TDL.Object.StartLiveStoryResult`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that will start the live story. Pass the Saved Messages chat identifier when starting a live story on behalf of the current user, or a channel chat identifier |
  | privacy_settings | StoryPrivacySettings | The privacy settings for the story; ignored for stories posted on behalf of channel chats |
  | protect_content | bool | Pass true if the content of the story must be protected from screenshotting |
  | is_rtmp_stream | bool | Pass true to create an RTMP stream instead of an ordinary group call |
  | enable_messages | bool | Pass true to allow viewers of the story to send messages |
  | paid_message_star_count | number | The minimum number of Telegram Stars that must be paid by viewers for each sent message to the call; 0-getOption("paid_group_call_message_star_count_max") |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1start_live_story.html).
  """

  defstruct "@type": "startLiveStory",
            "@extra": nil,
            chat_id: nil,
            privacy_settings: nil,
            protect_content: nil,
            is_rtmp_stream: nil,
            enable_messages: nil,
            paid_message_star_count: nil
end

defmodule Sexy.TDL.Method.TransferBusinessAccountStars do
  @moduledoc """
  Transfers Telegram Stars from the business account to the business bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection |
  | star_count | number | Number of Telegram Stars to transfer |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1transfer_business_account_stars.html).
  """

  defstruct "@type": "transferBusinessAccountStars",
            "@extra": nil,
            business_connection_id: nil,
            star_count: nil
end

defmodule Sexy.TDL.Method.DeleteChatWelcomeMessage do
  @moduledoc """
  Deletes a welcome message of a chat; requires can_send_welcome_messages administrator right in the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The identifier of the chat |
  | welcome_message_id | number | The identifier of the welcome message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat_welcome_message.html).
  """

  defstruct "@type": "deleteChatWelcomeMessage",
            "@extra": nil,
            chat_id: nil,
            welcome_message_id: nil
end

defmodule Sexy.TDL.Method.DeleteBusinessChatLink do
  @moduledoc """
  Deletes a business chat link of the current account

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | link | string | The link to delete |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_business_chat_link.html).
  """

  defstruct "@type": "deleteBusinessChatLink", "@extra": nil, link: nil
end

defmodule Sexy.TDL.Method.SetEmojiStatus do
  @moduledoc """
  Changes the emoji status of the current user; for Telegram Premium users only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | emoji_status | emojiStatus | New emoji status; pass null to switch to the default badge |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_emoji_status.html).
  """

  defstruct "@type": "setEmojiStatus", "@extra": nil, emoji_status: nil
end

defmodule Sexy.TDL.Method.EditInlineMessageMedia do
  @moduledoc """
  Edits the media content of a message with a text, an animation, an audio, a document, a photo, or a video in an inline message sent via a bot; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | inline_message_id | string | Inline message identifier |
  | reply_markup | ReplyMarkup | The new message reply markup; pass null if none; for bots only |
  | input_message_content | InputMessageContent | New content of the message. Must be one of the following types: inputMessageAnimation, inputMessageAudio, inputMessageDocument, inputMessagePhoto, or inputMessageVideo |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_inline_message_media.html).
  """

  defstruct "@type": "editInlineMessageMedia",
            "@extra": nil,
            inline_message_id: nil,
            reply_markup: nil,
            input_message_content: nil
end

defmodule Sexy.TDL.Method.GetTimeZones do
  @moduledoc """
  Returns the list of supported time zones

  Answer: `Sexy.TDL.Object.TimeZones`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_time_zones.html).
  """

  defstruct "@type": "getTimeZones", "@extra": nil
end

defmodule Sexy.TDL.Method.EditProxy do
  @moduledoc """
  Edits an existing proxy server for network requests. Can be called before authorization

  Answer: `Sexy.TDL.Object.AddedProxy`

  | Name | Type | Description |
  |------|------| ------------|
  | proxy_id | number | Proxy identifier |
  | proxy | proxy | The new information about the proxy |
  | enable | bool | Pass true to immediately enable the proxy |
  | comment | string | New comment for the proxy |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1edit_proxy.html).
  """

  defstruct "@type": "editProxy",
            "@extra": nil,
            proxy_id: nil,
            proxy: nil,
            enable: nil,
            comment: nil
end

defmodule Sexy.TDL.Method.CancelRecoveryEmailAddressVerification do
  @moduledoc """
  Cancels verification of the 2-step verification recovery email address

  Answer: `Sexy.TDL.Object.PasswordState`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1cancel_recovery_email_address_verification.html).
  """

  defstruct "@type": "cancelRecoveryEmailAddressVerification", "@extra": nil
end

defmodule Sexy.TDL.Method.CreateNewSupergroupChat do
  @moduledoc """
  Creates a new supergroup or channel and sends a corresponding messageSupergroupChatCreate. Returns the newly created chat

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | title | string | Title of the new chat; 1-128 characters |
  | is_forum | bool | Pass true to create a forum supergroup chat |
  | is_channel | bool | Pass true to create a channel chat; ignored if a forum is created@param_description Chat description; 0-255 characters  |
  | description | string | Creates a new supergroup or channel and sends a corresponding messageSupergroupChatCreate. Returns the newly created chat |
  | location | chatLocation | Chat location if a location-based supergroup is being created; pass null to create an ordinary supergroup chat |
  | message_auto_delete_time | number | Message auto-delete time value, in seconds; must be from 0 up to 365 * 86400 and be divisible by 86400. If 0, then messages aren't deleted automatically |
  | for_import | bool | Pass true to create a supergroup for importing messages using importMessages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_new_supergroup_chat.html).
  """

  defstruct "@type": "createNewSupergroupChat",
            "@extra": nil,
            title: nil,
            is_forum: nil,
            is_channel: nil,
            description: nil,
            location: nil,
            message_auto_delete_time: nil,
            for_import: nil
end

defmodule Sexy.TDL.Method.GetForumTopic do
  @moduledoc """
  Returns information about a topic in a forum supergroup chat or a chat with a bot with topics

  Answer: `Sexy.TDL.Object.ForumTopic`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | forum_topic_id | number | Forum topic identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_forum_topic.html).
  """

  defstruct "@type": "getForumTopic", "@extra": nil, chat_id: nil, forum_topic_id: nil
end

defmodule Sexy.TDL.Method.TranslateMessageRichMessage do
  @moduledoc """
  Extracts the rich message of the given message and translates it to the given language

  Answer: `Sexy.TDL.Object.RichMessage`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | to_language_code | string | Language code of the language to which the message is translated. See translateText.to_language_code for the list of supported values |
  | tone | string | Tone of the translation; see translateText.tone for the list of supported values |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1translate_message_rich_message.html).
  """

  defstruct "@type": "translateMessageRichMessage",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            to_language_code: nil,
            tone: nil
end

defmodule Sexy.TDL.Method.CreateChatFolder do
  @moduledoc """
  Creates a new chat folder. Returns information about the created chat folder. There can be up to getOption("chat_folder_count_max") chat folders, but the limit can be increased with Telegram Premium

  Answer: `Sexy.TDL.Object.ChatFolderInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | folder | chatFolder | The new chat folder |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_chat_folder.html).
  """

  defstruct "@type": "createChatFolder", "@extra": nil, folder: nil
end

defmodule Sexy.TDL.Method.GetTextCompositionStyleExample do
  @moduledoc """
  Returns an example of usage of a custom text composition style

  Answer: `Sexy.TDL.Object.TextCompositionStyleExample`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name of the style |
  | example_number | number | 0-based unique number of the requested example; must be non-negative and less than getOption("text_composition_style_example_count") |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_text_composition_style_example.html).
  """

  defstruct "@type": "getTextCompositionStyleExample",
            "@extra": nil,
            name: nil,
            example_number: nil
end

defmodule Sexy.TDL.Method.EnableProxy do
  @moduledoc """
  Enables a proxy. Only one proxy can be enabled at a time. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | proxy_id | number | Proxy identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1enable_proxy.html).
  """

  defstruct "@type": "enableProxy", "@extra": nil, proxy_id: nil
end

defmodule Sexy.TDL.Method.RemoveRecentlyFoundChat do
  @moduledoc """
  Removes a chat from the list of recently found chats

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to be removed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_recently_found_chat.html).
  """

  defstruct "@type": "removeRecentlyFoundChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.SendQuickReplyShortcutMessages do
  @moduledoc """
  Sends messages from a quick reply shortcut. Requires a Telegram Business subscription. Can't be used to send paid messages

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which to send messages. The chat must be a private chat with a regular user |
  | shortcut_id | number | Unique identifier of the quick reply shortcut |
  | sending_id | number | Non-persistent identifier, which will be returned in the messageSendingStatePending object and can be used to match sent messages and corresponding updateNewMessage updates |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_quick_reply_shortcut_messages.html).
  """

  defstruct "@type": "sendQuickReplyShortcutMessages",
            "@extra": nil,
            chat_id: nil,
            shortcut_id: nil,
            sending_id: nil
end

defmodule Sexy.TDL.Method.LoadDirectMessagesChatTopics do
  @moduledoc """
  Loads more topics in a channel direct messages chat administered by the current user. The loaded topics will be sent through updateDirectMessagesChatTopic. Topics are sorted by their topic.order in descending order. Returns a 404 error if all topics have been loaded

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the channel direct messages chat |
  | limit | number | The maximum number of topics to be loaded. For optimal performance, the number of loaded topics is chosen by TDLib and can be smaller than the specified limit, even if the end of the list is not reached |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_direct_messages_chat_topics.html).
  """

  defstruct "@type": "loadDirectMessagesChatTopics", "@extra": nil, chat_id: nil, limit: nil
end

defmodule Sexy.TDL.Method.ReportSupergroupAntiSpamFalsePositive do
  @moduledoc """
  Reports a false deletion of a message by aggressive anti-spam checks; requires administrator rights in the supergroup. Can be called only for messages from chatEventMessageDeleted with can_report_anti_spam_false_positive == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Supergroup identifier |
  | message_id | number | Identifier of the erroneously deleted message from chatEventMessageDeleted |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1report_supergroup_anti_spam_false_positive.html).
  """

  defstruct "@type": "reportSupergroupAntiSpamFalsePositive",
            "@extra": nil,
            supergroup_id: nil,
            message_id: nil
end

defmodule Sexy.TDL.Method.SetStickerSetTitle do
  @moduledoc """
  Sets a sticker set title

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Sticker set name. The sticker set must be owned by the current user |
  | title | string | New sticker set title |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_sticker_set_title.html).
  """

  defstruct "@type": "setStickerSetTitle", "@extra": nil, name: nil, title: nil
end

defmodule Sexy.TDL.Method.CraftGift do
  @moduledoc """
  Crafts a new gift from other gifts that will be permanently lost

  Answer: one of the group `Sexy.TDL.Object.CraftGiftResult`

  | Name | Type | Description |
  |------|------| ------------|
  | received_gift_ids | string[] | Identifiers of the gifts to use for crafting. In the case of a successful craft, the resulting gift will have the number of the first gift. Consequently, unless getOption("can_craft_with_minted_first_gift") is true, the first gift must not be minted, which means it must have an empty gift_address |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1craft_gift.html).
  """

  defstruct "@type": "craftGift", "@extra": nil, received_gift_ids: nil
end

defmodule Sexy.TDL.Method.RemoveTextCompositionStyle do
  @moduledoc """
  Removes a custom text composition style from the list of styles used by the user. If the style was created by the current user, then it can only be deleted

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Name of the style |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_text_composition_style.html).
  """

  defstruct "@type": "removeTextCompositionStyle", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.TestCallVectorStringObject do
  @moduledoc """
  Returns the received vector of objects containing a string; for testing only. This is an offline method. Can be called before authorization

  Answer: `Sexy.TDL.Object.TestVectorStringObject`

  | Name | Type | Description |
  |------|------| ------------|
  | x | testString[] | Vector of objects to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_call_vector_string_object.html).
  """

  defstruct "@type": "testCallVectorStringObject", "@extra": nil, x: nil
end

defmodule Sexy.TDL.Method.GetStoryStatistics do
  @moduledoc """
  Returns detailed statistics about a story. Can be used only if story.can_get_statistics == true

  Answer: `Sexy.TDL.Object.StoryStatistics`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | story_id | number | Story identifier |
  | is_dark | bool | Pass true if a dark theme is used by the application |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_story_statistics.html).
  """

  defstruct "@type": "getStoryStatistics",
            "@extra": nil,
            chat_id: nil,
            story_id: nil,
            is_dark: nil
end

defmodule Sexy.TDL.Method.DeleteChat do
  @moduledoc """
  Deletes a chat along with all messages in the corresponding chat for all chat members. For group chats, this will release the usernames and remove all members. Use the field chat.can_be_deleted_for_all_users to find whether the method can be applied to the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_chat.html).
  """

  defstruct "@type": "deleteChat", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.RemoveMessageSenderBotVerification do
  @moduledoc """
  Removes the verification status of a user or a chat by an owned bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the owned bot that verified the user or the chat |
  | verified_id | MessageSender | Identifier of the user or the supergroup or channel chat whose verification is removed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_message_sender_bot_verification.html).
  """

  defstruct "@type": "removeMessageSenderBotVerification",
            "@extra": nil,
            bot_user_id: nil,
            verified_id: nil
end

defmodule Sexy.TDL.Method.ParseMarkdown do
  @moduledoc """
  Parses Markdown entities in a human-friendly format, ignoring markup errors. Can be called synchronously

  Answer: `Sexy.TDL.Object.FormattedText`

  | Name | Type | Description |
  |------|------| ------------|
  | text | formattedText | The text to parse. For example, "__italic__ ~~strikethrough~~ ||spoiler|| **bold** `code` ```pre``` __[italic__ text_url](telegram.org) __italic**bold italic__bold**" |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1parse_markdown.html).
  """

  defstruct "@type": "parseMarkdown", "@extra": nil, text: nil
end

defmodule Sexy.TDL.Method.TestCallVectorInt do
  @moduledoc """
  Returns the received vector of numbers; for testing only. This is an offline method. Can be called before authorization

  Answer: `Sexy.TDL.Object.TestVectorInt`

  | Name | Type | Description |
  |------|------| ------------|
  | x | number[] | Vector of numbers to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1test_call_vector_int.html).
  """

  defstruct "@type": "testCallVectorInt", "@extra": nil, x: nil
end

defmodule Sexy.TDL.Method.SearchPublicStoriesByVenue do
  @moduledoc """
  Searches for public stories from the given venue. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit

  Answer: `Sexy.TDL.Object.FoundStories`

  | Name | Type | Description |
  |------|------| ------------|
  | venue_provider | string | Provider of the venue |
  | venue_id | string | Identifier of the venue in the provider database |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of stories to be returned; up to 100. For optimal performance, the number of returned stories is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_public_stories_by_venue.html).
  """

  defstruct "@type": "searchPublicStoriesByVenue",
            "@extra": nil,
            venue_provider: nil,
            venue_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.SearchChatMembers do
  @moduledoc """
  Searches for a specified query in the first name, last name, and usernames of the members of a specified chat. Requires administrator rights if the chat is a channel

  Answer: `Sexy.TDL.Object.ChatMembers`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | query | string | Query to search for |
  | limit | number | The maximum number of users to be returned; up to 200 |
  | filter | ChatMembersFilter | The type of users to search for; pass null to search among all chat members |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_chat_members.html).
  """

  defstruct "@type": "searchChatMembers",
            "@extra": nil,
            chat_id: nil,
            query: nil,
            limit: nil,
            filter: nil
end

defmodule Sexy.TDL.Method.ResetAuthenticationEmailAddress do
  @moduledoc """
  Resets the login email address. May return an error with a message "TASK_ALREADY_EXISTS" if the reset is still pending. Works only when the current authorization state is authorizationStateWaitEmailCode and authorization_state.email_address_reset_state != null

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reset_authentication_email_address.html).
  """

  defstruct "@type": "resetAuthenticationEmailAddress", "@extra": nil
end

defmodule Sexy.TDL.Method.GetRemoteFile do
  @moduledoc """
  Returns information about a file by its remote identifier. This is an offline method. Can be used to register a URL as a file for further uploading or sending as a message. Even if the request succeeds, the file can be used only if it is still accessible to the user. For example, if the file is from a message, then the message must not be deleted and must be accessible to the user. If the file database is disabled, then the corresponding object with the file must be preloaded by the application

  Answer: `Sexy.TDL.Object.File`

  | Name | Type | Description |
  |------|------| ------------|
  | remote_file_id | string | Remote identifier of the file to get |
  | file_type | FileType | File type; pass null if unknown |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_remote_file.html).
  """

  defstruct "@type": "getRemoteFile", "@extra": nil, remote_file_id: nil, file_type: nil
end

defmodule Sexy.TDL.Method.GetChatScheduledMessages do
  @moduledoc """
  Returns all scheduled messages in a chat. The messages are returned in reverse chronological order (i.e., in order of decreasing message.id)

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_scheduled_messages.html).
  """

  defstruct "@type": "getChatScheduledMessages", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.SearchContacts do
  @moduledoc """
  Searches for the specified query in the first names, last names, and usernames of the known user contacts

  Answer: `Sexy.TDL.Object.Users`

  | Name | Type | Description |
  |------|------| ------------|
  | query | string | Query to search for; may be empty to return all contacts |
  | limit | number | The maximum number of users to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1search_contacts.html).
  """

  defstruct "@type": "searchContacts", "@extra": nil, query: nil, limit: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupHasAggressiveAntiSpamEnabled do
  @moduledoc """
  Toggles whether aggressive anti-spam checks are enabled in the supergroup. Can be called only if supergroupFullInfo.can_toggle_aggressive_anti_spam == true

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | The identifier of the supergroup, which isn't a broadcast group |
  | has_aggressive_anti_spam_enabled | bool | The new value of has_aggressive_anti_spam_enabled |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_has_aggressive_anti_spam_enabled.html).
  """

  defstruct "@type": "toggleSupergroupHasAggressiveAntiSpamEnabled",
            "@extra": nil,
            supergroup_id: nil,
            has_aggressive_anti_spam_enabled: nil
end

defmodule Sexy.TDL.Method.GetPollVoters do
  @moduledoc """
  Returns message senders who voted for the specified option in a poll; use poll.can_get_voters to check whether the method can be used. For optimal performance, the number of returned users is chosen by TDLib

  Answer: `Sexy.TDL.Object.PollVoters`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the poll belongs |
  | message_id | number | Identifier of the message containing the poll |
  | option_id | number | 0-based identifier of the answer option |
  | offset | number | Number of voters to skip in the result; must be non-negative |
  | limit | number | The maximum number of voters to be returned; must be positive and can't be greater than 50. For optimal performance, the number of returned voters is chosen by TDLib and can be smaller than the specified limit, even if the end of the voter list has not been reached |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_poll_voters.html).
  """

  defstruct "@type": "getPollVoters",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            option_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.CreateUserTonWallet do
  @moduledoc """
  Creates a TON wallet for the specified regular user; can be used only if getOption("can_use_ton_wallet"). The current user must have a positive TON wallet balance

  Answer: `Sexy.TDL.Object.UserTonWalletAddress`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_user_ton_wallet.html).
  """

  defstruct "@type": "createUserTonWallet", "@extra": nil, user_id: nil
end

defmodule Sexy.TDL.Method.ToggleDirectMessagesChatTopicCanSendUnpaidMessages do
  @moduledoc """
  Allows sending unpaid messages to the given topic of the channel direct messages chat administered by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | topic_id | number | Identifier of the topic |
  | can_send_unpaid_messages | bool | Pass true to allow unpaid messages; pass false to disallow unpaid messages |
  | refund_payments | bool | Pass true to refund the user previously paid messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_direct_messages_chat_topic_can_send_unpaid_messages.html).
  """

  defstruct "@type": "toggleDirectMessagesChatTopicCanSendUnpaidMessages",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            can_send_unpaid_messages: nil,
            refund_payments: nil
end

defmodule Sexy.TDL.Method.GetStarAdAccountUrl do
  @moduledoc """
  Returns a URL for a Telegram Ad platform account that can be used to set up advertisements for the chat paid in the owned Telegram Stars

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the owner of the Telegram Stars; can be an identifier of an owned bot, or an identifier of an owned channel chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_star_ad_account_url.html).
  """

  defstruct "@type": "getStarAdAccountUrl", "@extra": nil, owner_id: nil
end

defmodule Sexy.TDL.Method.OpenSponsoredChat do
  @moduledoc """
  Informs TDLib that the user opened a sponsored chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sponsored_chat_unique_id | number | Unique identifier of the sponsored chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1open_sponsored_chat.html).
  """

  defstruct "@type": "openSponsoredChat", "@extra": nil, sponsored_chat_unique_id: nil
end

defmodule Sexy.TDL.Method.GetJsonString do
  @moduledoc """
  Converts a JsonValue object to the corresponding JSON-serialized string. Can be called synchronously

  Answer: `Sexy.TDL.Object.Text`

  | Name | Type | Description |
  |------|------| ------------|
  | json_value | JsonValue | The JsonValue object |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_json_string.html).
  """

  defstruct "@type": "getJsonString", "@extra": nil, json_value: nil
end

defmodule Sexy.TDL.Method.SendTonWalletTransaction do
  @moduledoc """
  Sends a transaction signed by the application from the TON wallet of the current user without adding a message about it to any chat; can be used only if getOption("can_use_ton_wallet"). Use the method to send transactions described by GiftOnChainSaleTransaction, giftOnChainPurchaseOfferTransaction, tonWalletStakingTransaction, and upgradedGiftDepositInfo objects

  Answer: `Sexy.TDL.Object.TonWalletTransferResult`

  | Name | Type | Description |
  |------|------| ------------|
  | regular_transaction_data | bytes | Serialized signed data for a regular transaction |
  | gasless_transaction_data | bytes | Serialized signed data for a gasless transaction; pass an empty string to force a regular transaction |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_ton_wallet_transaction.html).
  """

  defstruct "@type": "sendTonWalletTransaction",
            "@extra": nil,
            regular_transaction_data: nil,
            gasless_transaction_data: nil
end

defmodule Sexy.TDL.Method.ResendAuthenticationCode do
  @moduledoc """
  Resends an authentication code to the user. Works only when the current authorization state is authorizationStateWaitCode, authorization_state.code_info.next_type is not null, and the server-specified timeout has passed, or when the current authorization state is authorizationStateWaitEmailCode

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | reason | ResendCodeReason | Reason for code resending; pass null if unknown |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1resend_authentication_code.html).
  """

  defstruct "@type": "resendAuthenticationCode", "@extra": nil, reason: nil
end

defmodule Sexy.TDL.Method.ToggleSupergroupJoinByRequest do
  @moduledoc """
  Toggles whether all users directly joining the supergroup need to be approved by supergroup administrators; requires can_restrict_members administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | supergroup_id | number | Identifier of the supergroup that isn't a broadcast group and isn't a channel direct messages group |
  | join_by_request | bool | New value of join_by_request |
  | guard_bot_user_id | number | Identifier of the bot that will be the guard bot in the group; pass 0 if none; ignored if join_by_request == false. The bot must have administrator privileges and can_invite_users right in the supergroup chat, and must have userTypeBot.is_guard == true |
  | apply_to_invite_links | bool | Pass true to apply the change to the existing invite links, including primary links |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_supergroup_join_by_request.html).
  """

  defstruct "@type": "toggleSupergroupJoinByRequest",
            "@extra": nil,
            supergroup_id: nil,
            join_by_request: nil,
            guard_bot_user_id: nil,
            apply_to_invite_links: nil
end

defmodule Sexy.TDL.Method.SetProfileAudioPosition do
  @moduledoc """
  Changes the position of an audio file in the profile audio files of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the file from profile audio files whose position will be changed |
  | after_file_id | number | Identifier of the file from profile audio files after which the file will be positioned; pass 0 to move the file to the beginning of the list |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_profile_audio_position.html).
  """

  defstruct "@type": "setProfileAudioPosition", "@extra": nil, file_id: nil, after_file_id: nil
end

defmodule Sexy.TDL.Method.ReadAllChatPollVotes do
  @moduledoc """
  Marks all poll votes in a chat as read

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_all_chat_poll_votes.html).
  """

  defstruct "@type": "readAllChatPollVotes", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetArchiveChatListSettings do
  @moduledoc """
  Returns settings for automatic moving of chats to and from the Archive chat list

  Answer: `Sexy.TDL.Object.ArchiveChatListSettings`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_archive_chat_list_settings.html).
  """

  defstruct "@type": "getArchiveChatListSettings", "@extra": nil
end

defmodule Sexy.TDL.Method.SetChatAccentColor do
  @moduledoc """
  Changes the accent color and background custom emoji of a channel chat. Requires can_change_info administrator right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | accent_color_id | number | Identifier of the accent color to use. The chat must have at least accentColor.min_channel_chat_boost_level boost level to pass the corresponding color |
  | background_custom_emoji_id | string | Identifier of a custom emoji to be shown on the reply header and link preview background; 0 if none. Use chatBoostLevelFeatures.can_set_background_custom_emoji to check whether a custom emoji can be set |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_accent_color.html).
  """

  defstruct "@type": "setChatAccentColor",
            "@extra": nil,
            chat_id: nil,
            accent_color_id: nil,
            background_custom_emoji_id: nil
end

defmodule Sexy.TDL.Method.ConfirmSession do
  @moduledoc """
  Confirms an unconfirmed session of the current user from another device

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Session identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1confirm_session.html).
  """

  defstruct "@type": "confirmSession", "@extra": nil, session_id: nil
end

defmodule Sexy.TDL.Method.GetScopeNotificationSettings do
  @moduledoc """
  Returns the notification settings for chats of a given type

  Answer: `Sexy.TDL.Object.ScopeNotificationSettings`

  | Name | Type | Description |
  |------|------| ------------|
  | scope | NotificationSettingsScope | Types of chats for which to return the notification settings information |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_scope_notification_settings.html).
  """

  defstruct "@type": "getScopeNotificationSettings", "@extra": nil, scope: nil
end

defmodule Sexy.TDL.Method.SetCommunityNotificationSettings do
  @moduledoc """
  Changes notification settings of a community

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | community_id | number | Identifier of the community |
  | notification_settings | chatNotificationSettings | New notification settings for the community |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_community_notification_settings.html).
  """

  defstruct "@type": "setCommunityNotificationSettings",
            "@extra": nil,
            community_id: nil,
            notification_settings: nil
end

defmodule Sexy.TDL.Method.GetChatOwnerAfterLeaving do
  @moduledoc """
  Returns the user who will become the owner of the chat after 7 days if the current user does not return to the supergroup or channel during that period or immediately for basic groups; requires owner privileges in the chat. Available only in basic groups, supergroups, and channel chats

  Answer: `Sexy.TDL.Object.User`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_owner_after_leaving.html).
  """

  defstruct "@type": "getChatOwnerAfterLeaving", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetDefaultChatEmojiStatuses do
  @moduledoc """
  Returns default emoji statuses for chats

  Answer: `Sexy.TDL.Object.EmojiStatusCustomEmojis`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_default_chat_emoji_statuses.html).
  """

  defstruct "@type": "getDefaultChatEmojiStatuses", "@extra": nil
end

defmodule Sexy.TDL.Method.SetPinnedChats do
  @moduledoc """
  Changes the order of pinned chats

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_list | ChatList | Chat list in which to change the order of pinned chats |
  | chat_ids | number[] | The new list of pinned chats |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_pinned_chats.html).
  """

  defstruct "@type": "setPinnedChats", "@extra": nil, chat_list: nil, chat_ids: nil
end

defmodule Sexy.TDL.Method.GetJoinedCommunities do
  @moduledoc """
  Returns the list of communities joined by the current user

  Answer: `Sexy.TDL.Object.Communities`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_joined_communities.html).
  """

  defstruct "@type": "getJoinedCommunities", "@extra": nil
end

defmodule Sexy.TDL.Method.SetRecoveryEmailAddress do
  @moduledoc """
  Changes the 2-step verification recovery email address of the user. If a new recovery email address is specified, then the change will not be applied until the new recovery email address is confirmed. If new_recovery_email_address is the same as the email address that is currently set up, this call succeeds immediately and aborts all other requests waiting for an email confirmation

  Answer: `Sexy.TDL.Object.PasswordState`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | The 2-step verification password of the current user |
  | new_recovery_email_address | string | New recovery email address |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_recovery_email_address.html).
  """

  defstruct "@type": "setRecoveryEmailAddress",
            "@extra": nil,
            password: nil,
            new_recovery_email_address: nil
end

defmodule Sexy.TDL.Method.LoadSavedMessagesTopics do
  @moduledoc """
  Loads more Saved Messages topics. The loaded topics will be sent through updateSavedMessagesTopic. Topics are sorted by their topic.order in descending order. Returns a 404 error if all topics have been loaded

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | limit | number | The maximum number of topics to be loaded. For optimal performance, the number of loaded topics is chosen by TDLib and can be smaller than the specified limit, even if the end of the list is not reached |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_saved_messages_topics.html).
  """

  defstruct "@type": "loadSavedMessagesTopics", "@extra": nil, limit: nil
end

defmodule Sexy.TDL.Method.SetStickerSetThumbnail do
  @moduledoc """
  Sets a sticker set thumbnail

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Sticker set owner; ignored for regular users |
  | name | string | Sticker set name. The sticker set must be owned by the current user |
  | thumbnail | InputFile | Thumbnail to set; pass null to remove the sticker set thumbnail |
  | format | StickerFormat | Format of the thumbnail; pass null if the thumbnail is removed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_sticker_set_thumbnail.html).
  """

  defstruct "@type": "setStickerSetThumbnail",
            "@extra": nil,
            user_id: nil,
            name: nil,
            thumbnail: nil,
            format: nil
end

defmodule Sexy.TDL.Method.GetChatFolderInviteLinks do
  @moduledoc """
  Returns invite links created by the current user for a shareable chat folder

  Answer: `Sexy.TDL.Object.ChatFolderInviteLinks`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_folder_id | number | Chat folder identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_folder_invite_links.html).
  """

  defstruct "@type": "getChatFolderInviteLinks", "@extra": nil, chat_folder_id: nil
end

defmodule Sexy.TDL.Method.GetPreparedKeyboardButton do
  @moduledoc """
  Returns a keyboard button prepared by the bot for the user. The button will be of the type keyboardButtonTypeRequestUsers, keyboardButtonTypeRequestChat, or keyboardButtonTypeRequestManagedBot

  Answer: `Sexy.TDL.Object.KeyboardButton`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the bot that created the button |
  | prepared_button_id | string | Identifier of the prepared button |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_prepared_keyboard_button.html).
  """

  defstruct "@type": "getPreparedKeyboardButton",
            "@extra": nil,
            bot_user_id: nil,
            prepared_button_id: nil
end

defmodule Sexy.TDL.Method.ReorderBotMediaPreviews do
  @moduledoc """
  Changes the order of media previews in the list of media previews of a bot

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the target bot. The bot must be owned and must have the main Web App |
  | language_code | string | Language code of the media previews to reorder |
  | file_ids | number[] | File identifiers of the media in the new order |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_bot_media_previews.html).
  """

  defstruct "@type": "reorderBotMediaPreviews",
            "@extra": nil,
            bot_user_id: nil,
            language_code: nil,
            file_ids: nil
end

defmodule Sexy.TDL.Method.CreateTemporaryPassword do
  @moduledoc """
  Creates a new temporary password

  Answer: `Sexy.TDL.Object.TemporaryPasswordState`

  | Name | Type | Description |
  |------|------| ------------|
  | password | string | The 2-step verification password of the current user |
  | valid_for | number | Time during which the temporary password will be valid, in seconds; must be between 60 and 86400 |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_temporary_password.html).
  """

  defstruct "@type": "createTemporaryPassword", "@extra": nil, password: nil, valid_for: nil
end

defmodule Sexy.TDL.Method.CommitPendingPaidMessageReactions do
  @moduledoc """
  Applies all pending paid reactions on a message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1commit_pending_paid_message_reactions.html).
  """

  defstruct "@type": "commitPendingPaidMessageReactions",
            "@extra": nil,
            chat_id: nil,
            message_id: nil
end

defmodule Sexy.TDL.Method.ClaimTonConnectRequest do
  @moduledoc """
  Claims a request received through TON Connect for processing on this device

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Unique identifier of the TON Connect session |
  | message_id | number | Identifier of the message with the request |
  | dapp_request_id | string | Identifier of the request assigned by the dApp |
  | is_rejected | bool | Pass true to reject the request |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1claim_ton_connect_request.html).
  """

  defstruct "@type": "claimTonConnectRequest",
            "@extra": nil,
            session_id: nil,
            message_id: nil,
            dapp_request_id: nil,
            is_rejected: nil
end

defmodule Sexy.TDL.Method.DeleteAllChatWelcomeMessages do
  @moduledoc """
  Deletes all welcome messages of a chat; requires can_send_welcome_messages administrator right in the chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | The identifier of the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_all_chat_welcome_messages.html).
  """

  defstruct "@type": "deleteAllChatWelcomeMessages", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetSavedMessagesTopicHistory do
  @moduledoc """
  Returns messages in a Saved Messages topic. The messages are returned in reverse chronological order (i.e., in order of decreasing message.id)

  Answer: `Sexy.TDL.Object.Messages`

  | Name | Type | Description |
  |------|------| ------------|
  | saved_messages_topic_id | number | Identifier of the Saved Messages topic whose messages will be fetched |
  | from_message_id | number | Identifier of the message starting from which messages must be fetched; use 0 to get results from the last message |
  | offset | number | Specify 0 to get results from exactly the message from_message_id or a negative number from -99 to -1 to get additionally -offset newer messages |
  | limit | number | The maximum number of messages to be returned; must be positive and can't be greater than 100. If the offset is negative, then the limit must be greater than or equal to -offset. For optimal performance, the number of returned messages is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_saved_messages_topic_history.html).
  """

  defstruct "@type": "getSavedMessagesTopicHistory",
            "@extra": nil,
            saved_messages_topic_id: nil,
            from_message_id: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.ReadAllForumTopicReactions do
  @moduledoc """
  Marks all reactions in a topic in a forum supergroup chat or a chat with a bot with topics as read

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_id | number | Identifier of the forum topic in which reactions are marked as read |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1read_all_forum_topic_reactions.html).
  """

  defstruct "@type": "readAllForumTopicReactions",
            "@extra": nil,
            chat_id: nil,
            forum_topic_id: nil
end

defmodule Sexy.TDL.Method.GetSpeechRecognitionLanguages do
  @moduledoc """
  Returns the 1-3 most probable languages of speech in voice notes

  Answer: `Sexy.TDL.Object.SpeechRecognitionLanguages`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat; pass 0 if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_speech_recognition_languages.html).
  """

  defstruct "@type": "getSpeechRecognitionLanguages", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.ClickChatSponsoredMessage do
  @moduledoc """
  Informs TDLib that the user opened the sponsored chat via the button, the name, the chat photo, a mention in the sponsored message text, or the media in the sponsored message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier of the sponsored message |
  | message_id | number | Identifier of the sponsored message |
  | is_media_click | bool | Pass true if the media was clicked in the sponsored message |
  | from_fullscreen | bool | Pass true if the user expanded the video from the sponsored message fullscreen before the click |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1click_chat_sponsored_message.html).
  """

  defstruct "@type": "clickChatSponsoredMessage",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            is_media_click: nil,
            from_fullscreen: nil
end

defmodule Sexy.TDL.Method.UnpinAllDirectMessagesChatTopicMessages do
  @moduledoc """
  Removes all pinned messages from the topic in a channel direct messages chat administered by the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat |
  | topic_id | number | Topic identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1unpin_all_direct_messages_chat_topic_messages.html).
  """

  defstruct "@type": "unpinAllDirectMessagesChatTopicMessages",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil
end

defmodule Sexy.TDL.Method.SetBusinessAccountBio do
  @moduledoc """
  Changes the bio of a business account; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection |
  | bio | string | The new value of the bio; 0-getOption("bio_length_max") characters without line feeds |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_business_account_bio.html).
  """

  defstruct "@type": "setBusinessAccountBio", "@extra": nil, business_connection_id: nil, bio: nil
end

defmodule Sexy.TDL.Method.SetName do
  @moduledoc """
  Changes the first and last name of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | first_name | string | The new value of the first name for the current user; 1-64 characters |
  | last_name | string | The new value of the optional last name for the current user; 0-64 characters |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_name.html).
  """

  defstruct "@type": "setName", "@extra": nil, first_name: nil, last_name: nil
end

defmodule Sexy.TDL.Method.ResendLoginEmailAddressCode do
  @moduledoc """
  Resends the login email address verification code

  Answer: `Sexy.TDL.Object.EmailAddressAuthenticationCodeInfo`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1resend_login_email_address_code.html).
  """

  defstruct "@type": "resendLoginEmailAddressCode", "@extra": nil
end

defmodule Sexy.TDL.Method.ProcessChatJoinRequest do
  @moduledoc """
  Handles a pending join request in a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | user_id | number | Identifier of the user who sent the request |
  | approve | bool | Pass true to approve the request; pass false to decline it |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1process_chat_join_request.html).
  """

  defstruct "@type": "processChatJoinRequest",
            "@extra": nil,
            chat_id: nil,
            user_id: nil,
            approve: nil
end

defmodule Sexy.TDL.Method.CreatePrivateChat do
  @moduledoc """
  Returns an existing chat corresponding to a given user

  Answer: `Sexy.TDL.Object.Chat`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | User identifier |
  | force | bool | Pass true to create the chat without a network request. In this case, all information about the chat except its type, title, and photo can be incorrect |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_private_chat.html).
  """

  defstruct "@type": "createPrivateChat", "@extra": nil, user_id: nil, force: nil
end

defmodule Sexy.TDL.Method.GetChatBoostLinkInfo do
  @moduledoc """
  Returns information about a link to boost a chat. Can be called for any internal link of the type internalLinkTypeChatBoost

  Answer: `Sexy.TDL.Object.ChatBoostLinkInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | url | string | The link to boost a chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_boost_link_info.html).
  """

  defstruct "@type": "getChatBoostLinkInfo", "@extra": nil, url: nil
end

defmodule Sexy.TDL.Method.ReorderInstalledStickerSets do
  @moduledoc """
  Changes the order of installed sticker sets

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_type | StickerType | Type of the sticker sets to reorder |
  | sticker_set_ids | string[] | Identifiers of installed sticker sets in the new correct order |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_installed_sticker_sets.html).
  """

  defstruct "@type": "reorderInstalledStickerSets",
            "@extra": nil,
            sticker_type: nil,
            sticker_set_ids: nil
end

defmodule Sexy.TDL.Method.CreateBot do
  @moduledoc """
  Creates a bot that will be managed by another bot. Returns the created bot. May return an error with a message "BOT_CREATE_LIMIT_EXCEEDED" if the user already owns the maximum allowed number of bots as per getOption("owned_bot_count_max"). An internal link "https://t.me/BotFather?start=deletebot" can be processed to handle the error

  Answer: `Sexy.TDL.Object.User`

  | Name | Type | Description |
  |------|------| ------------|
  | manager_bot_user_id | number | Identifier of the bot that will manage the created bot |
  | name | string | Name of the bot; 1-64 characters |
  | username | string | Username of the bot. The username must end with "bot" or a string from updateAllowedBotUsernamePremiumSuffixes, case-insensitive. Use checkBotUsername to find whether the name is suitable. If the username doesn't end with "bot", then the current user must have a Telegram Premium subscription, the chosen username will be assigned as secondary and an additional regular username ending with "bot" will be automatically assigned to the created bot |
  | via_link | bool | Pass true if the bot is created from an internalLinkTypeRequestManagedBot link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1create_bot.html).
  """

  defstruct "@type": "createBot",
            "@extra": nil,
            manager_bot_user_id: nil,
            name: nil,
            username: nil,
            via_link: nil
end

defmodule Sexy.TDL.Method.ViewVideoMessageAdvertisement do
  @moduledoc """
  Informs TDLib that the user viewed a video message advertisement

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | advertisement_unique_id | number | Unique identifier of the advertisement |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1view_video_message_advertisement.html).
  """

  defstruct "@type": "viewVideoMessageAdvertisement", "@extra": nil, advertisement_unique_id: nil
end

defmodule Sexy.TDL.Method.DeleteStickerSet do
  @moduledoc """
  Completely deletes a sticker set

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | name | string | Sticker set name. The sticker set must be owned by the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1delete_sticker_set.html).
  """

  defstruct "@type": "deleteStickerSet", "@extra": nil, name: nil
end

defmodule Sexy.TDL.Method.GetStickerOutline do
  @moduledoc """
  Returns the outline of a sticker. This is an offline method. Returns a 404 error if the outline isn't known

  Answer: `Sexy.TDL.Object.Outline`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker_file_id | number | File identifier of the sticker |
  | for_animated_emoji | bool | Pass true to get the outline scaled for animated emoji |
  | for_clicked_animated_emoji_message | bool | Pass true to get the outline scaled for a clicked animated emoji message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_sticker_outline.html).
  """

  defstruct "@type": "getStickerOutline",
            "@extra": nil,
            sticker_file_id: nil,
            for_animated_emoji: nil,
            for_clicked_animated_emoji_message: nil
end

defmodule Sexy.TDL.Method.SetPinnedForumTopics do
  @moduledoc """
  Changes the order of pinned topics in a forum supergroup chat or a chat with a bot with topics; requires can_manage_topics administrator right in the supergroup

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | forum_topic_ids | number[] | The new list of identifiers of the pinned forum topics |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_pinned_forum_topics.html).
  """

  defstruct "@type": "setPinnedForumTopics", "@extra": nil, chat_id: nil, forum_topic_ids: nil
end

defmodule Sexy.TDL.Method.GetChatMessageCount do
  @moduledoc """
  Returns the approximate number of messages of the specified type in the chat or its topic

  Answer: `Sexy.TDL.Object.Count`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat in which to count messages |
  | topic_id | MessageTopic | Pass a topic identifier to get the number of messages only in a specific topic; pass null to get the number of messages in all topics; message threads aren't supported |
  | filter | SearchMessagesFilter | Filter for message content; searchMessagesFilterEmpty is unsupported in this function |
  | return_local | bool | Pass true to get the number of messages without sending network requests, or -1 if the number of messages is unknown locally |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_message_count.html).
  """

  defstruct "@type": "getChatMessageCount",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            filter: nil,
            return_local: nil
end

defmodule Sexy.TDL.Method.GetFavoriteStickers do
  @moduledoc """
  Returns favorite stickers

  Answer: `Sexy.TDL.Object.Stickers`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_favorite_stickers.html).
  """

  defstruct "@type": "getFavoriteStickers", "@extra": nil
end

defmodule Sexy.TDL.Method.SetAlarm do
  @moduledoc """
  Succeeds after a specified amount of time has passed. Can be called before initialization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | seconds | double | Number of seconds before the function returns |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_alarm.html).
  """

  defstruct "@type": "setAlarm", "@extra": nil, seconds: nil
end

defmodule Sexy.TDL.Method.SendChatAction do
  @moduledoc """
  Sends a notification about user activity in a chat

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | topic_id | MessageTopic | Identifier of the topic in which the action is performed; pass null if none |
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request; for bots only |
  | action | ChatAction | The action description; pass null to cancel the currently active action |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_chat_action.html).
  """

  defstruct "@type": "sendChatAction",
            "@extra": nil,
            chat_id: nil,
            topic_id: nil,
            business_connection_id: nil,
            action: nil
end

defmodule Sexy.TDL.Method.ReplaceLiveStoryRtmpUrl do
  @moduledoc """
  Replaces the current RTMP URL for streaming to a live story; requires owner privileges for channel chats

  Answer: `Sexy.TDL.Object.RtmpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1replace_live_story_rtmp_url.html).
  """

  defstruct "@type": "replaceLiveStoryRtmpUrl", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.AddMessageReaction do
  @moduledoc """
  Adds a reaction or a tag to a message. Use getMessageAvailableReactions to receive the list of available reactions for the message

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the message belongs |
  | message_id | number | Identifier of the message |
  | reaction_type | ReactionType | Type of the reaction to add. Use addPendingPaidMessageReaction instead to add the paid reaction |
  | is_big | bool | Pass true if the reaction is added with a big animation |
  | update_recent_reactions | bool | Pass true if the reaction needs to be added to recent reactions; tags are never added to the list of recent reactions |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_message_reaction.html).
  """

  defstruct "@type": "addMessageReaction",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            reaction_type: nil,
            is_big: nil,
            update_recent_reactions: nil
end

defmodule Sexy.TDL.Method.ToggleVideoChatMuteNewParticipants do
  @moduledoc """
  Toggles whether new participants of a video chat can be unmuted only by administrators of the video chat. Requires groupCall.can_toggle_mute_new_participants right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | mute_new_participants | bool | New value of the mute_new_participants setting |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1toggle_video_chat_mute_new_participants.html).
  """

  defstruct "@type": "toggleVideoChatMuteNewParticipants",
            "@extra": nil,
            group_call_id: nil,
            mute_new_participants: nil
end

defmodule Sexy.TDL.Method.SetChatDescription do
  @moduledoc """
  Changes information about a chat. Available in basic groups, supergroups, and channels. Requires can_change_info member right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat@param_description New chat description; 0-255 characters |
  | description | string | Changes information about a chat. Available in basic groups, supergroups, and channels. Requires can_change_info member right |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_description.html).
  """

  defstruct "@type": "setChatDescription", "@extra": nil, chat_id: nil, description: nil
end

defmodule Sexy.TDL.Method.RemoveGiftCollectionGifts do
  @moduledoc """
  Removes gifts from a collection. If the collection is owned by a channel chat, then requires can_post_messages administrator right in the channel chat. Returns the changed collection

  Answer: `Sexy.TDL.Object.GiftCollection`

  | Name | Type | Description |
  |------|------| ------------|
  | owner_id | MessageSender | Identifier of the user or the channel chat that owns the collection |
  | collection_id | number | Identifier of the gift collection |
  | received_gift_ids | string[] | Identifiers of the gifts to remove from the collection |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_gift_collection_gifts.html).
  """

  defstruct "@type": "removeGiftCollectionGifts",
            "@extra": nil,
            owner_id: nil,
            collection_id: nil,
            received_gift_ids: nil
end

defmodule Sexy.TDL.Method.GetTonConnectSessionPendingRequests do
  @moduledoc """
  Returns pending requests in a TON Connect session

  Answer: `Sexy.TDL.Object.TonConnectRequests`

  | Name | Type | Description |
  |------|------| ------------|
  | session_id | string | Unique identifier of the session |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_ton_connect_session_pending_requests.html).
  """

  defstruct "@type": "getTonConnectSessionPendingRequests", "@extra": nil, session_id: nil
end

defmodule Sexy.TDL.Method.WriteGeneratedFilePart do
  @moduledoc """
  Writes a part of a generated file. This method is intended to be used only if the application has no direct access to TDLib's file system, because it is usually slower than a direct write to the destination file

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | generation_id | string | The identifier of the generation process |
  | offset | number | The offset from which to write the data to the file |
  | data | bytes | The data to write |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1write_generated_file_part.html).
  """

  defstruct "@type": "writeGeneratedFilePart",
            "@extra": nil,
            generation_id: nil,
            offset: nil,
            data: nil
end

defmodule Sexy.TDL.Method.GetExternalLink do
  @moduledoc """
  Returns an HTTP URL that can be used to automatically authorize the current user on a website after clicking an HTTP link. Use the method getExternalLinkInfo to find whether a prior user confirmation is needed. May return an empty link if just a toast about successful login has to be shown

  Answer: `Sexy.TDL.Object.HttpUrl`

  | Name | Type | Description |
  |------|------| ------------|
  | link | string | The HTTP link |
  | allow_write_access | bool | Pass true if the current user allowed the bot that was returned in getExternalLinkInfo to send them messages |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_external_link.html).
  """

  defstruct "@type": "getExternalLink", "@extra": nil, link: nil, allow_write_access: nil
end

defmodule Sexy.TDL.Method.ReorderQuickReplyShortcuts do
  @moduledoc """
  Changes the order of quick reply shortcuts

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | shortcut_ids | number[] | The new order of quick reply shortcuts |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1reorder_quick_reply_shortcuts.html).
  """

  defstruct "@type": "reorderQuickReplyShortcuts", "@extra": nil, shortcut_ids: nil
end

defmodule Sexy.TDL.Method.ReplacePrimaryChatInviteLink do
  @moduledoc """
  Replaces the current primary invite link for a chat with a new primary invite link. Available in basic groups, supergroups, and channels. Requires administrator privileges and can_invite_users right

  Answer: `Sexy.TDL.Object.ChatInviteLink`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1replace_primary_chat_invite_link.html).
  """

  defstruct "@type": "replacePrimaryChatInviteLink", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.SynchronizeLanguagePack do
  @moduledoc """
  Fetches the latest versions of all strings from a language pack in the current localization target from the server. This method doesn't need to be called explicitly for the currently used/base language packs. Can be called before authorization

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | language_pack_id | string | Language pack identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1synchronize_language_pack.html).
  """

  defstruct "@type": "synchronizeLanguagePack", "@extra": nil, language_pack_id: nil
end

defmodule Sexy.TDL.Method.ConnectAffiliateProgram do
  @moduledoc """
  Connects an affiliate program to the given affiliate. Returns information about the connected affiliate program

  Answer: `Sexy.TDL.Object.ConnectedAffiliateProgram`

  | Name | Type | Description |
  |------|------| ------------|
  | affiliate | AffiliateType | The affiliate to which the affiliate program will be connected |
  | bot_user_id | number | Identifier of the bot whose affiliate program is connected |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1connect_affiliate_program.html).
  """

  defstruct "@type": "connectAffiliateProgram", "@extra": nil, affiliate: nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.GetRepliedMessage do
  @moduledoc """
  Returns information about a non-bundled message that is replied to by a given message. Also returns the pinned message for messagePinMessage, the game message for messageGameScore, the invoice message for messagePaymentSuccessful, the message with a previously set same background for messageChatSetBackground, the giveaway message for messageGiveawayCompleted, the checklist message for messageChecklistTasksDone and messageChecklistTasksAdded, the message with suggested post information for messageSuggestedPostApprovalFailed, messageSuggestedPostApproved, messageSuggestedPostDeclined, messageSuggestedPostPaid, and messageSuggestedPostRefunded, the message with the regular gift that was upgraded for messageUpgradedGift with origin of the type upgradedGiftOriginUpgrade, the message with the gift purchase offer for messageUpgradedGiftPurchaseOfferRejected and messageUpgradedGiftOnChainPurchaseOffer, the message with the request to disable content protection for messageChatHasProtectedContentToggled, the message with the poll for messagePollOptionAdded and messagePollOptionDeleted, and the topic creation message for topic messages without a non-bundled replied-to message. Returns a 404 error if the message doesn't exist

  Answer: `Sexy.TDL.Object.Message`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat the message belongs to |
  | message_id | number | Identifier of the reply message |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_replied_message.html).
  """

  defstruct "@type": "getRepliedMessage", "@extra": nil, chat_id: nil, message_id: nil
end

defmodule Sexy.TDL.Method.SetChatActiveStoriesList do
  @moduledoc """
  Changes the story list in which stories from the chat are shown

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat that posted stories |
  | story_list | StoryList | New list for active stories posted by the chat |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_active_stories_list.html).
  """

  defstruct "@type": "setChatActiveStoriesList", "@extra": nil, chat_id: nil, story_list: nil
end

defmodule Sexy.TDL.Method.GiftPremiumWithStars do
  @moduledoc """
  Allows buying a Telegram Premium subscription for another user with payment in Telegram Stars; for bots only

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | user_id | number | Identifier of the user who will receive Telegram Premium |
  | star_count | number | The number of Telegram Stars to pay for a subscription |
  | month_count | number | Number of months the Telegram Premium subscription will be active for the user |
  | text | formattedText | Text to show to the user receiving Telegram Premium; 0-getOption("gift_text_length_max") characters. Only Bold, Italic, Underline, Strikethrough, Spoiler, CustomEmoji, and DateTime entities are allowed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1gift_premium_with_stars.html).
  """

  defstruct "@type": "giftPremiumWithStars",
            "@extra": nil,
            user_id: nil,
            star_count: nil,
            month_count: nil,
            text: nil
end

defmodule Sexy.TDL.Method.SetChatTextCompositionParameters do
  @moduledoc """
  Changes default parameters for text composition with AI in a chat; not supported in secret chats

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | text_composition_parameters | textCompositionParameters | New default parameters; pass null to reset them |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1set_chat_text_composition_parameters.html).
  """

  defstruct "@type": "setChatTextCompositionParameters",
            "@extra": nil,
            chat_id: nil,
            text_composition_parameters: nil
end

defmodule Sexy.TDL.Method.GetCollectibleItemInfo do
  @moduledoc """
  Returns information about a given collectible item that was purchased at https://fragment.com

  Answer: `Sexy.TDL.Object.CollectibleItemInfo`

  | Name | Type | Description |
  |------|------| ------------|
  | type | CollectibleItemType | Type of the collectible item. The item must be used by a user and must be visible to the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_collectible_item_info.html).
  """

  defstruct "@type": "getCollectibleItemInfo", "@extra": nil, type: nil
end

defmodule Sexy.TDL.Method.GetReceivedGifts do
  @moduledoc """
  Returns gifts received by the given user or chat

  Answer: `Sexy.TDL.Object.ReceivedGifts`

  | Name | Type | Description |
  |------|------| ------------|
  | business_connection_id | string | Unique identifier of the business connection on behalf of which to send the request; for bots only |
  | owner_id | MessageSender | Identifier of the gift receiver |
  | collection_id | number | Pass a collection identifier to get gifts only from the specified collection; pass 0 to get gifts regardless of collections |
  | exclude_unsaved | bool | Pass true to exclude gifts that aren't saved to the chat's profile page. Always true for gifts received by other users and channel chats without can_post_messages administrator right |
  | exclude_saved | bool | Pass true to exclude gifts that are saved to the chat's profile page. Always false for gifts received by other users and channel chats without can_post_messages administrator right |
  | exclude_unlimited | bool | Pass true to exclude gifts that can be purchased an unlimited number of times |
  | exclude_upgradable | bool | Pass true to exclude gifts that can be purchased a limited number of times and can be upgraded |
  | exclude_non_upgradable | bool | Pass true to exclude gifts that can be purchased a limited number of times and can't be upgraded |
  | exclude_upgraded | bool | Pass true to exclude upgraded gifts |
  | exclude_without_colors | bool | Pass true to exclude gifts that can't be used in setUpgradedGiftColors |
  | exclude_hosted | bool | Pass true to exclude gifts that are just hosted and are not owned by the owner |
  | sort_by_price | bool | Pass true to sort results by gift price instead of send date |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of gifts to be returned; must be positive and can't be greater than 100. For optimal performance, the number of returned objects is chosen by TDLib and can be smaller than the specified limit |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_received_gifts.html).
  """

  defstruct "@type": "getReceivedGifts",
            "@extra": nil,
            business_connection_id: nil,
            owner_id: nil,
            collection_id: nil,
            exclude_unsaved: nil,
            exclude_saved: nil,
            exclude_unlimited: nil,
            exclude_upgradable: nil,
            exclude_non_upgradable: nil,
            exclude_upgraded: nil,
            exclude_without_colors: nil,
            exclude_hosted: nil,
            sort_by_price: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetChats do
  @moduledoc """
  Returns an ordered list of chats from the beginning of a chat list. For informational purposes only. Use loadChats and updates processing instead to maintain chat lists in a consistent state

  Answer: `Sexy.TDL.Object.Chats`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_list | ChatList | The chat list in which to return chats; pass null to get chats from the main chat list |
  | limit | number | The maximum number of chats to be returned |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chats.html).
  """

  defstruct "@type": "getChats", "@extra": nil, chat_list: nil, limit: nil
end

defmodule Sexy.TDL.Method.GetStickerEmojis do
  @moduledoc """
  Returns emoji corresponding to a sticker. The list is only for informational purposes, because a sticker is always sent with a fixed emoji from the corresponding Sticker object

  Answer: `Sexy.TDL.Object.Emojis`

  | Name | Type | Description |
  |------|------| ------------|
  | sticker | InputFile | Sticker file identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_sticker_emojis.html).
  """

  defstruct "@type": "getStickerEmojis", "@extra": nil, sticker: nil
end

defmodule Sexy.TDL.Method.LoadChats do
  @moduledoc """
  Loads more chats from a chat list. The loaded chats and their positions in the chat list will be sent through updates. Chats are sorted by the pair (chatPosition.order, chat.id) in descending order. Returns a 404 error if all chats have been loaded

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_list | ChatList | The chat list in which to load chats; pass null to load chats from the main chat list |
  | limit | number | The maximum number of chats to be loaded. For optimal performance, the number of loaded chats is chosen by TDLib and can be smaller than the specified limit, even if the end of the list is not reached |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1load_chats.html).
  """

  defstruct "@type": "loadChats", "@extra": nil, chat_list: nil, limit: nil
end

defmodule Sexy.TDL.Method.AddPollOption do
  @moduledoc """
  Adds an option to a poll

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat to which the poll belongs |
  | message_id | number | Identifier of the message containing the poll. Use messagePoll.can_add_option to check whether an option can be added |
  | option | inputPollOption | The new option |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1add_poll_option.html).
  """

  defstruct "@type": "addPollOption", "@extra": nil, chat_id: nil, message_id: nil, option: nil
end

defmodule Sexy.TDL.Method.GetPushReceiverId do
  @moduledoc """
  Returns a globally unique push notification subscription identifier for identification of an account that has received a push notification. Can be called synchronously

  Answer: `Sexy.TDL.Object.PushReceiverId`

  | Name | Type | Description |
  |------|------| ------------|
  | payload | string | JSON-encoded push notification payload |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_push_receiver_id.html).
  """

  defstruct "@type": "getPushReceiverId", "@extra": nil, payload: nil
end

defmodule Sexy.TDL.Method.GetLiveStoryTopDonors do
  @moduledoc """
  Returns the list of top live story donors

  Answer: `Sexy.TDL.Object.LiveStoryDonors`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier of the live story |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_live_story_top_donors.html).
  """

  defstruct "@type": "getLiveStoryTopDonors", "@extra": nil, group_call_id: nil
end

defmodule Sexy.TDL.Method.GetCallbackQueryAnswer do
  @moduledoc """
  Sends a callback query to a bot and returns an answer. Returns an error with code 502 if the bot fails to answer the query before the query timeout expires

  Answer: `Sexy.TDL.Object.CallbackQueryAnswer`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Identifier of the chat with the message |
  | message_id | number | Identifier of the message from which the query originated. The message must not be scheduled |
  | payload | CallbackQueryPayload | Query payload |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_callback_query_answer.html).
  """

  defstruct "@type": "getCallbackQueryAnswer",
            "@extra": nil,
            chat_id: nil,
            message_id: nil,
            payload: nil
end

defmodule Sexy.TDL.Method.GetOnRampPaymentQuote do
  @moduledoc """
  Returns a quote for an on-ramp payment; only for providers that support quote retrieval

  Answer: `Sexy.TDL.Object.OnRampPaymentQuote`

  | Name | Type | Description |
  |------|------| ------------|
  | provider_id | string | Unique identifier of the on-ramp provider |
  | cryptocurrency | string | The cryptocurrency that will be bought |
  | base_currency | string | ISO 4217 currency code of the currency that will be used for the purchase |
  | cryptocurrency_amount | string | The amount of the cryptocurrency to buy; pass an empty string if the user selected base_currency_amount |
  | base_currency_amount | string | The amount of the base currency to spend; pass an empty string if the user selected cryptocurrency_amount |
  | payment_method_name | string | Name of the chosen payment method; pass an empty string if none |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_on_ramp_payment_quote.html).
  """

  defstruct "@type": "getOnRampPaymentQuote",
            "@extra": nil,
            provider_id: nil,
            cryptocurrency: nil,
            base_currency: nil,
            cryptocurrency_amount: nil,
            base_currency_amount: nil,
            payment_method_name: nil
end

defmodule Sexy.TDL.Method.GetLinkWebBrowserType do
  @moduledoc """
  Returns the type of the web browser that must be used to open the link

  Answer: one of the group `Sexy.TDL.Object.WebBrowserType`

  | Name | Type | Description |
  |------|------| ------------|
  | link | string | The HTTP link |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_link_web_browser_type.html).
  """

  defstruct "@type": "getLinkWebBrowserType", "@extra": nil, link: nil
end

defmodule Sexy.TDL.Method.ClearRecentEmojiStatuses do
  @moduledoc """
  Clears the list of recently used emoji statuses for self status

  Answer: `Sexy.TDL.Object.Ok`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1clear_recent_emoji_statuses.html).
  """

  defstruct "@type": "clearRecentEmojiStatuses", "@extra": nil
end

defmodule Sexy.TDL.Method.CheckAuthenticationCode do
  @moduledoc """
  Checks the authentication code. Works only when the current authorization state is authorizationStateWaitCode

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | code | string | Authentication code to check |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1check_authentication_code.html).
  """

  defstruct "@type": "checkAuthenticationCode", "@extra": nil, code: nil
end

defmodule Sexy.TDL.Method.GetCallPacketRecoveryModel do
  @moduledoc """
  Returns a model for recovery of lost packets in calls

  Answer: `Sexy.TDL.Object.CallPacketRecoveryModel`

  | Name | Type | Description |
  |------|------| ------------|
  | version | number | Version of the model supported by the application; currently, 1 can be passed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_call_packet_recovery_model.html).
  """

  defstruct "@type": "getCallPacketRecoveryModel", "@extra": nil, version: nil
end

defmodule Sexy.TDL.Method.RemoveProfileAudio do
  @moduledoc """
  Removes an audio file from the profile audio files of the current user

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | file_id | number | Identifier of the audio file to be removed |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1remove_profile_audio.html).
  """

  defstruct "@type": "removeProfileAudio", "@extra": nil, file_id: nil
end

defmodule Sexy.TDL.Method.BanChatMember do
  @moduledoc """
  Bans a member in a chat; requires can_restrict_members administrator right. Members can't be banned in private or secret chats. In supergroups and channels, the user will not be able to return to the group on their own using invite links, etc., unless unbanned first

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |
  | member_id | MessageSender | Member identifier |
  | banned_until_date | number | Point in time (Unix timestamp) when the user will be unbanned; 0 if never. If the user is banned for more than 366 days or for less than 30 seconds from the current time, the user is considered to be banned forever. Ignored in basic groups and if a chat is banned |
  | revoke_messages | bool | Pass true to delete all messages in the chat for the user who is being removed. Always true for supergroups and channels |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1ban_chat_member.html).
  """

  defstruct "@type": "banChatMember",
            "@extra": nil,
            chat_id: nil,
            member_id: nil,
            banned_until_date: nil,
            revoke_messages: nil
end

defmodule Sexy.TDL.Method.SendGroupCallMessage do
  @moduledoc """
  Sends a message to other participants of a group call. Requires groupCall.can_send_messages right

  Answer: `Sexy.TDL.Object.Ok`

  | Name | Type | Description |
  |------|------| ------------|
  | group_call_id | number | Group call identifier |
  | text | formattedText | Text of the message to send; 1-getOption("group_call_message_text_length_max") characters for non-live-stories; see updateGroupCallMessageLevels for live story restrictions, which depend on paid_message_star_count. Can't contain line feeds for live stories. Can contain only Bold, Italic, Underline, Strikethrough, Spoiler, CustomEmoji, and DateTime entities for live stories |
  | paid_message_star_count | number | The number of Telegram Stars the user agreed to pay to send the message; for live stories only; 0-getOption("paid_group_call_message_star_count_max"). Must be 0 for messages sent to live stories posted by the current user |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1send_group_call_message.html).
  """

  defstruct "@type": "sendGroupCallMessage",
            "@extra": nil,
            group_call_id: nil,
            text: nil,
            paid_message_star_count: nil
end

defmodule Sexy.TDL.Method.GetManagedBotAccessSettings do
  @moduledoc """
  Returns the access settings of a managed bot; for bots only

  Answer: `Sexy.TDL.Object.BotAccessSettings`

  | Name | Type | Description |
  |------|------| ------------|
  | bot_user_id | number | Identifier of the managed bot |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_managed_bot_access_settings.html).
  """

  defstruct "@type": "getManagedBotAccessSettings", "@extra": nil, bot_user_id: nil
end

defmodule Sexy.TDL.Method.GetChatStoryInteractions do
  @moduledoc """
  Returns interactions with a story posted in a chat. Can be used only if the story is posted on behalf of a chat and the user is an administrator in the chat

  Answer: `Sexy.TDL.Object.StoryInteractions`

  | Name | Type | Description |
  |------|------| ------------|
  | story_poster_chat_id | number | The identifier of the poster of the story |
  | story_id | number | Story identifier |
  | reaction_type | ReactionType | Pass the default heart reaction or a suggested reaction type to receive only interactions with the specified reaction type; pass null to receive all interactions; reactionTypePaid isn't supported |
  | prefer_forwards | bool | Pass true to get forwards and reposts first, then reactions, then other views; pass false to get interactions sorted just by interaction date |
  | offset | string | Offset of the first entry to return as received from the previous request; use an empty string to get the first chunk of results |
  | limit | number | The maximum number of story interactions to return |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_chat_story_interactions.html).
  """

  defstruct "@type": "getChatStoryInteractions",
            "@extra": nil,
            story_poster_chat_id: nil,
            story_id: nil,
            reaction_type: nil,
            prefer_forwards: nil,
            offset: nil,
            limit: nil
end

defmodule Sexy.TDL.Method.GetVideoChatAvailableParticipants do
  @moduledoc """
  Returns the list of participant identifiers on whose behalf a video chat in the chat can be joined

  Answer: `Sexy.TDL.Object.MessageSenders`

  | Name | Type | Description |
  |------|------| ------------|
  | chat_id | number | Chat identifier |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_video_chat_available_participants.html).
  """

  defstruct "@type": "getVideoChatAvailableParticipants", "@extra": nil, chat_id: nil
end

defmodule Sexy.TDL.Method.GetRecentEmojiStatuses do
  @moduledoc """
  Returns recent emoji statuses for self status

  Answer: `Sexy.TDL.Object.EmojiStatuses`


  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_recent_emoji_statuses.html).
  """

  defstruct "@type": "getRecentEmojiStatuses", "@extra": nil
end

defmodule Sexy.TDL.Method.GetCommands do
  @moduledoc """
  Returns the list of commands supported by the bot for the given user scope and language; for bots only

  Answer: `Sexy.TDL.Object.BotCommands`

  | Name | Type | Description |
  |------|------| ------------|
  | scope | BotCommandScope | The scope to which the commands are relevant; pass null to get commands in the default bot command scope |
  | language_code | string | A two-letter ISO 639-1 language code or an empty string |

  More details on [telegram's documentation](https://core.telegram.org/tdlib/docs/classtd_1_1td__api_1_1get_commands.html).
  """

  defstruct "@type": "getCommands", "@extra": nil, scope: nil, language_code: nil
end
