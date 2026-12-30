defmodule Sexy.Bot.Webhook.Fields do
  @moduledoc false
  # Atoms for the keys of an update that has come in a request, as one that was polled has them.
  #
  # An atom stays until the VM ends, and the VM ends with a million of them, so no request
  # makes one, whoever it is from. A name that is no atom yet stays a string.
  #
  # The names below are there whatever modules are loaded. Any other one is an atom only if a
  # module that is loaded has it: in a release that is all code, in development that of the app
  # whose session it is (Sexy.Bot.start_link/1), and what has been called before.
  #
  # All fields that an Update leads to, by the tables of https://core.telegram.org/bots/api, Bot
  # API 10.5 (2026-12-30). What a later version has more: mix run scripts/webhook_fields.exs
  @page ~w(
    actor_chat add_date added_by_chat added_by_user added_to_attachment_menu addition_date
    additional_chat_count address align allow_bot_chats allow_channel_chats allow_group_chats
    allow_user_chats allows_multiple_answers allows_revoting alternative_text amount anchor_name
    animation are_direct_messages_enabled attributes audio author_signature backdrop background
    background_nft_address bank_card_number base_name bio blocks boost boost_added boost_count
    boost_id bot bot_command bot_username bottom_color business_connection
    business_connection_id business_message button button_text buttons callback_data
    callback_game callback_query can_add_web_page_previews can_be_edited can_be_upgraded
    can_change_gift_settings can_change_info can_convert_gifts_to_stars can_delete_all_messages
    can_delete_messages can_delete_sent_messages can_delete_stories can_edit_bio
    can_edit_messages can_edit_name can_edit_profile_photo can_edit_stories can_edit_tag
    can_edit_username can_invite_users can_manage_chat can_manage_direct_messages
    can_manage_stories can_manage_tags can_manage_topics can_manage_video_chats can_pin_messages
    can_post_messages can_post_stories can_promote_members can_react_to_messages
    can_read_messages can_reply can_restrict_members can_send_audios can_send_documents
    can_send_messages can_send_other_messages can_send_photos can_send_polls
    can_send_video_notes can_send_videos can_send_voice_notes can_send_welcome_messages
    can_transfer_and_upgrade_gifts can_transfer_stars can_view_gifts_and_stars caption
    caption_entities cashtag cells center_color channel_chat_created channel_post chat
    chat_background_set chat_boost chat_data chat_id chat_instance chat_join_request chat_member
    chat_owner_changed chat_owner_left chat_shared chat_type chats checklist checklist_message
    checklist_tasks_added checklist_tasks_done chosen_inline_result city close_date codec
    collection_address color colors colspan comment community community_chat_added
    community_chat_joined community_chat_removed completed_by_chat completed_by_user
    completion_date connected_website contact convert_star_count copy_text
    corner_radius_percentage correct_option_ids country_code country_codes cover
    creates_join_request creator credentials credit currency custom_emoji_id custom_title
    dark_theme_dimming dark_theme_main_color dark_theme_other_colors data date date_time_format
    delete_chat_photo deleted_business_messages description description_entities dice
    direct_message_price_changed direct_message_star_count direct_messages_topic disabled
    distance document draft_id duration edge_color edit_date edited_business_message
    edited_channel_post edited_message effect_id email email_address emoji entities
    ephemeral_message_id expiration_date expire_date explanation explanation_entities
    explanation_media expression external_reply file_date file_id file_name file_path file_size
    file_unique_id files fill first_name force_reply forum_topic_closed forum_topic_created
    forum_topic_edited forum_topic_reopened forward_origin forward_text foursquare_id
    foursquare_type from from_attachment_menu from_request front_side game game_short_name
    general_forum_topic_hidden general_forum_topic_unhidden gift gift_id gift_upgrade_sent
    giveaway giveaway_completed giveaway_created giveaway_message giveaway_message_id
    giveaway_winners google_place_id google_place_type group_chat_created guest_bot_caller_chat
    guest_bot_caller_user guest_message guest_query_id has_checkbox has_colors has_media_spoiler
    has_protected_content has_public_winners has_spoiler hash hashtag heading height
    height_percentage horizontal_accuracy html icon_color icon_custom_emoji_id id index
    inline_keyboard inline_message_id inline_query intensity invite_link inviter invoice
    invoice_payload is_animated is_anonymous is_automatic_forward is_blurred is_bordered is_bot
    is_burned is_checked is_closed is_compact is_direct_messages is_disabled is_enabled
    is_first_recurring is_forum is_from_blockchain is_from_offline is_header is_inverted
    is_manual is_member is_moving is_name_implicit is_open is_paid_post is_premium is_primary
    is_private is_recurring is_revoked is_rtl is_star_giveaway is_striped is_topic_message
    is_unclaimed is_upgrade_separate is_video items label language language_code last_name
    last_resale_amount last_resale_currency latitude left_chat_member length
    light_theme_main_color light_theme_other_colors link link_preview_options live_period
    live_photo location login_url longitude managed_bot managed_bot_created
    marked_as_done_task_ids marked_as_not_done_task_ids mask_position media media_group_id
    member_limit members_only message message_auto_delete_time message_auto_delete_timer_changed
    message_id message_ids message_reaction message_reaction_count message_thread_id
    migrate_from_chat_id migrate_to_chat_id mime_type model model_custom_emoji_id msg_hash
    my_chat_member name nanostar_amount needs_repainting new_chat_member new_chat_members
    new_chat_photo new_chat_title new_owner new_reaction next_transfer_date nft number offset
    old_chat_member old_reaction only_new_members open_period option_ids option_persistent_id
    option_persistent_ids option_text option_text_entities options order_info origin
    others_can_add_tasks others_can_mark_tasks_as_done owned_gift_id paid_media
    paid_media_payload paid_message_price_changed paid_message_star_count paid_messages_waived
    paid_star_count passport_data pay peer_address pending_join_request_count performer
    persistent_id personal_remaining_count personal_total_count phone_number photo
    pinned_message point poll poll_answer poll_id poll_message poll_option_added
    poll_option_deleted position post_code pre_checkout_query prefer_large_media
    prefer_small_media premium_animation premium_subscription_month_count
    prepaid_upgrade_star_count price prize_description prize_star_count
    provider_payment_charge_id proximity_alert_radius proximity_alert_triggered public_data
    public_key publisher_chat purchased_paid_media qualities query query_id question
    question_entities quote rarity rarity_per_mille reactions reason receiver_user
    reference_name refunded_payment remaining_count remove_date removed_chat_boost reply_markup
    reply_to_checklist_task_id reply_to_message reply_to_poll_option_id reply_to_story
    request_id request_write_access result_id reverse_side rich_message rich_texts rights
    rotation_angle rowspan scale secret selfie send_date sender_boost_count sender_business_bot
    sender_chat sender_tag sender_user sender_user_name set_name shared_widget_query
    shipping_address shipping_option_id shipping_query show_above_text show_caption_above_media
    sign_data size source star_amount star_count start_date start_parameter start_timestamp
    state state_init status sticker stickers stopped_message_generation story street_line1
    street_line2 style subscription subscription_expiration_date subscription_period
    subscription_price successful_payment suggested_post_approval_failed suggested_post_approved
    suggested_post_declined suggested_post_info suggested_post_message suggested_post_paid
    suggested_post_refunded summary supergroup_chat_created switch_inline_query
    switch_inline_query_chosen_chat switch_inline_query_current_chat symbol symbol_color
    symbol_custom_emoji_id tag tasks telegram_payment_charge_id text text_color text_entities
    theme_name thumbnail title title_entities ton_wallet_transfer top_color topic_id
    total_amount total_count total_voter_count trait_type transaction_id transfer_star_count
    translation traveler type unclaimed_prize_count unique_gift unique_gift_number
    unique_gift_variant_count unix_time until_date update_id upgrade_star_count url user
    user_chat_id user_id username users users_shared valign value vcard venue via_bot
    via_chat_folder_invite_link via_join_request video video_chat_ended
    video_chat_participants_invited video_chat_scheduled video_chat_started video_note voice
    voice_note voter_chat voter_count wallet wallet_card was_refunded watcher web_app
    web_app_data web_app_name widget widget_id widget_query width width_percentage winner_count
    winners winners_selection_date write_access_allowed x_percentage x_shift y_percentage
    y_shift zoom
  )a

  # What Telegram's server goes on writing though the page has it no longer (Client.cpp of
  # tdlib/telegram-bot-api).
  @server ~w(
    all_members_are_administrators can_manage_voice_chats can_send_media_messages
    correct_option_id custom_event custom_query forward_date forward_from forward_from_chat
    forward_from_message_id forward_sender_name forward_signature is_copy is_looped
    last_resale_star_count left_chat_participant need_autoplay new_chat_participant
    option_entities receiver_chat thumb user_ids user_shared voice_chat_ended
    voice_chat_participants_invited voice_chat_scheduled voice_chat_started
  )a

  @names Map.new(@page ++ @server, &{Atom.to_string(&1), &1})

  def names, do: Map.keys(@names)

  # Not a struct: a parser of the app's may have made a Decimal of a number.
  def to_atoms(map) when is_non_struct_map(map),
    do: Map.new(map, fn {k, v} -> {key(k), to_atoms(v)} end)

  def to_atoms(list) when is_list(list), do: Enum.map(list, &to_atoms/1)
  def to_atoms(value), do: value

  defp key(name) do
    Map.get(@names, name) || String.to_existing_atom(name)
  rescue
    # The second is what some versions of OTP say to a name of more than 255 characters.
    _ in [ArgumentError, SystemLimitError] -> name
  end
end
