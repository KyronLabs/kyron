import 'package:intl/message_lookup_by_library.dart';

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'de';

  Map<String, dynamic> get messages => _notInlinedMessages(_notInlinedMessages);
}

Map<String, dynamic> _notInlinedMessages(_) => <String, dynamic>{
      "aWordPhraseOrTag": MessageLookupByLibrary.simpleMessage(
        "Ein Wort, Ausdruck oder #tag",
      ),
      "about": MessageLookupByLibrary.simpleMessage("Über"),
      "addAnAnswer": MessageLookupByLibrary.simpleMessage("Antwort hinzufügen"),
      "addMoreLanguages": MessageLookupByLibrary.simpleMessage(
        "Weitere Sprachen hinzufügen…",
      ),
      "agreeAndContinue": MessageLookupByLibrary.simpleMessage(
        "Zustimmen und fortfahren",
      ),
      "alreadyOnKyron":
          MessageLookupByLibrary.simpleMessage("Schon bei Kyron?"),
      "analytics_comments": MessageLookupByLibrary.simpleMessage("Kommentare"),
      "analytics_distinct_people_not_opens":
          MessageLookupByLibrary.simpleMessage(
        "Eindeutige Personen, nicht Öffnungen",
      ),
      "analytics_engagement":
          MessageLookupByLibrary.simpleMessage("Interaktionen"),
      "analytics_likes": MessageLookupByLibrary.simpleMessage(
        "Gefällt mir-Angaben",
      ),
      "analytics_no_viewers_yet": MessageLookupByLibrary.simpleMessage(
        "Noch keine Betrachter",
      ),
      "analytics_nobody_opened_post": MessageLookupByLibrary.simpleMessage(
        "Niemand hat diesen Beitrag bisher geöffnet.",
      ),
      "analytics_posted": MessageLookupByLibrary.simpleMessage("Gepostet"),
      "analytics_saves": MessageLookupByLibrary.simpleMessage("Gespeichert"),
      "analytics_viewers": MessageLookupByLibrary.simpleMessage("Betrachter"),
      "analytics_viewers_per_day": MessageLookupByLibrary.simpleMessage(
        "BETRACHTER PRO TAG",
      ),
      "and": MessageLookupByLibrary.simpleMessage("und"),
      "answerNumber": (Object a0) => "Antwort ${a0}",
      "arLens": MessageLookupByLibrary.simpleMessage("AR-Linse"),
      "attachSystemLog": MessageLookupByLibrary.simpleMessage(
        "Systemprotokoll anhängen",
      ),
      "audit_about_screen_12_mb_e39721d6": MessageLookupByLibrary.simpleMessage(
        "12 MB",
      ),
      "audit_about_subscreens_round_trip_64776b4c":
          MessageLookupByLibrary.simpleMessage("Roundtrip"),
      "audit_about_subscreens_support_kyron_so_a3a84d0f":
          MessageLookupByLibrary.simpleMessage("support@kyron.so"),
      "audit_about_subscreens_token_verification_7934e1f2":
          MessageLookupByLibrary.simpleMessage("TOKEN-VERIFIZIERUNG"),
      "audit_ar_lens_screen_try_again_cdec8872":
          MessageLookupByLibrary.simpleMessage("Erneut versuchen"),
      "audit_browser_engine_window_stop_39c04883":
          MessageLookupByLibrary.simpleMessage("window.stop();"),
      "audit_browser_sheet_try_again_44bc94ba":
          MessageLookupByLibrary.simpleMessage("Erneut versuchen"),
      "audit_coming_soon_screen_starting_a_broadcast_now_would_put_you_in_ca771e8b":
          MessageLookupByLibrary.simpleMessage(
        "Eine Übertragung jetzt zu starten würde Sie in einen Raum bringen, den niemand ...",
      ),
      "audit_communities_screen_start_a_community_06c8ec4f":
          MessageLookupByLibrary.simpleMessage("Community gründen"),
      "audit_communities_screen_what_is_it_for_optional_e7e82092":
          MessageLookupByLibrary.simpleMessage("Wofür ist es? (optional)"),
      "audit_community_manage_screen_back_in_e495a750":
          MessageLookupByLibrary.simpleMessage("wieder dabei."),
      "audit_community_manage_screen_back_in_from_this_list_9496a4fd":
          MessageLookupByLibrary.simpleMessage("wieder in dieser Liste."),
      "audit_community_manage_screen_closing_it_f490fb09":
          MessageLookupByLibrary.simpleMessage("Schließen"),
      "audit_community_screen_join_first_7798cafc":
          MessageLookupByLibrary.simpleMessage("zuerst beitreten"),
      "audit_composer_screen_coming_soon_431fd23d":
          MessageLookupByLibrary.simpleMessage("kommt bald"),
      "audit_composer_screen_posting_as_you_45d69932":
          MessageLookupByLibrary.simpleMessage("Posten als Sie"),
      "audit_create_fab_post_in_this_community_0a42daf2":
          MessageLookupByLibrary.simpleMessage("In dieser Community posten"),
      "audit_drafts_screen_just_now_17a8d48a":
          MessageLookupByLibrary.simpleMessage(
        "Gerade eben",
      ),
      "audit_empty_state_try_again_80ef48cd":
          MessageLookupByLibrary.simpleMessage(
        "Erneut versuchen",
      ),
      "audit_explore_screen_topic_1_83830b41":
          MessageLookupByLibrary.simpleMessage(
        "Thema 1",
      ),
      "audit_feed_canvas_for_you_aa3c510d":
          MessageLookupByLibrary.simpleMessage(
        "Für dich",
      ),
      "audit_forgot_password_screen_has_anything_65044193":
          MessageLookupByLibrary.simpleMessage("hat irgendetwas."),
      "audit_forgot_password_screen_its_way_to_it_now_271a6cea":
          MessageLookupByLibrary.simpleMessage(
              "ist jetzt auf dem Weg dorthin."),
      "audit_google_button_not_bbd76526": MessageLookupByLibrary.simpleMessage(
        ", nicht",
      ),
      "audit_inline_video_am_i_moving_4618f78c":
          MessageLookupByLibrary.simpleMessage("Bewege ich mich"),
      "audit_inline_video_turn_sound_off_97714bbc":
          MessageLookupByLibrary.simpleMessage("Ton ausschalten"),
      "audit_inline_video_turn_sound_on_83671c54":
          MessageLookupByLibrary.simpleMessage("Ton einschalten"),
      "audit_interest_tabs_for_you_7ef9e823":
          MessageLookupByLibrary.simpleMessage(
        "Für dich",
      ),
      "audit_interest_tabs_your_tabs_c3ba148f":
          MessageLookupByLibrary.simpleMessage("Deine Tabs"),
      "audit_media_tray_alt_784030d4":
          MessageLookupByLibrary.simpleMessage("+ ALT"),
      "audit_mention_picker_sheet_try_again_fd5d5dd7":
          MessageLookupByLibrary.simpleMessage("Erneut versuchen"),
      "audit_password_requirements_symbol_322aed1e":
          MessageLookupByLibrary.simpleMessage("Symbol (!@#…)"),
      "audit_post_analytics_screen_viewers_per_day_5d881f10":
          MessageLookupByLibrary.simpleMessage("ZUSCHAUER PRO TAG"),
      "audit_post_detail_screen_sublist_1_join_b0a5d508":
          MessageLookupByLibrary.simpleMessage(").sublist(1).join("),
      "audit_post_list_view_could_not_load_4dd86c79":
          MessageLookupByLibrary.simpleMessage("konnte nicht geladen werden"),
      "audit_post_options_sheet_this_post_99bfa981":
          MessageLookupByLibrary.simpleMessage("diesen Beitrag"),
      "audit_post_text_a_b_780da9a1":
          MessageLookupByLibrary.simpleMessage("a#b"),
      "audit_report_screen_anything_to_add_optional_f0051fa4":
          MessageLookupByLibrary.simpleMessage(
        "Möchten Sie etwas hinzufügen? (optional)",
      ),
      "audit_report_screen_this_post_820d9740":
          MessageLookupByLibrary.simpleMessage("diesen Beitrag"),
      "audit_search_filter_sheet_from_an_account_f6a22687":
          MessageLookupByLibrary.simpleMessage("Von einem Konto"),
      "audit_settings_screen_did_plc_abc_825b4f49":
          MessageLookupByLibrary.simpleMessage("did:plc:abc…"),
      "audit_settings_screen_log_out_0b39bfb2":
          MessageLookupByLibrary.simpleMessage("Abmelden"),
      "audit_settings_screen_your_account_bcdf27af":
          MessageLookupByLibrary.simpleMessage("Ihr Konto"),
      "audit_settings_subscreens_confirm_password_f0e1f449":
          MessageLookupByLibrary.simpleMessage("Passwort bestätigen"),
      "audit_settings_subscreens_not_now_e1657fa9":
          MessageLookupByLibrary.simpleMessage("nicht jetzt"),
      "audit_skeleton_loading_18e82bcc": MessageLookupByLibrary.simpleMessage(
        "Wird geladen…",
      ),
      "audit_sliding_drawer_content_kyron_v1_0_0_d696e73a":
          MessageLookupByLibrary.simpleMessage("Kyron v1.0.0"),
      "audit_story_pill_posting_bb613f87": MessageLookupByLibrary.simpleMessage(
        "Wird gepostet…",
      ),
      "audit_story_viewer_3h_ago_174dc80d":
          MessageLookupByLibrary.simpleMessage(
        "vor 3 Std.",
      ),
      "audit_story_viewer_copy_story_link_2bd1546c":
          MessageLookupByLibrary.simpleMessage("Story-Link kopieren"),
      "audit_story_viewer_your_story_b706ecb4":
          MessageLookupByLibrary.simpleMessage("Deine Story"),
      "audit_terms_gate_your_account_your_posts_and_what_you_tap_o_b0ad78ef":
          MessageLookupByLibrary.simpleMessage(
        "Dein Konto, deine Beiträge und das, worauf du tippst, damit",
      ),
      "audit_topic_picker_add_a_topic_25baaf8a":
          MessageLookupByLibrary.simpleMessage("Thema hinzufügen"),
      "audit_url_preview_its_own_8b362f95":
          MessageLookupByLibrary.simpleMessage(
        "sein eigenes.",
      ),
      "authorBlocked": (Object a0) => "${a0} blockiert",
      "authorPostsHidden": (Object a0) =>
          "Du wirst keine Beiträge von ${a0} sehen.",
      "block": MessageLookupByLibrary.simpleMessage("Blockieren"),
      "blockAuthor": (Object a0) => "${a0} blockieren?",
      "buildDetailsCopied": MessageLookupByLibrary.simpleMessage(
        "Build-Details kopiert",
      ),
      "bullet": MessageLookupByLibrary.simpleMessage("•"),
      "byContinuingAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "Indem Sie fortfahren, stimmen Sie unseren",
      ),
      "byContinuingAgreeTermsPrivacy": MessageLookupByLibrary.simpleMessage(
        "Indem Sie fortfahren, stimmen Sie unseren Nutzungsbedingungen und der Datenschutzerklärung zu",
      ),
      "bySigningUpAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "Indem Sie sich anmelden, stimmen Sie unseren",
      ),
      "cancel": MessageLookupByLibrary.simpleMessage("Abbrechen"),
      "change": MessageLookupByLibrary.simpleMessage("Ändern"),
      "changeEmail": MessageLookupByLibrary.simpleMessage("E-Mail ändern"),
      "checkEmailConfirm": MessageLookupByLibrary.simpleMessage(
        "Prüfe deine E-Mail, um dein Konto zu bestätigen.",
      ),
      "checkKyronReachable": MessageLookupByLibrary.simpleMessage(
        "Prüfen, ob Kyron erreichbar ist",
      ),
      "clear": MessageLookupByLibrary.simpleMessage("Löschen"),
      "close": MessageLookupByLibrary.simpleMessage("Schließen"),
      "closeCommunity": (Object a0) => "${a0} schließen?",
      "closeIt": MessageLookupByLibrary.simpleMessage("Schließen"),
      "closeThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Diese Community schließen",
      ),
      "communities": MessageLookupByLibrary.simpleMessage("Gemeinschaften"),
      "communitiesEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "Finden Sie eine unter 'Entdecken', oder gründen Sie Ihre eigene.",
      ),
      "composer_placeholder_hot_take": MessageLookupByLibrary.simpleMessage(
        "Veröffentliche eine heiße Meinung (oder eine lauwarme)",
      ),
      "composer_placeholder_rattling": MessageLookupByLibrary.simpleMessage(
        "Was geht dir durch den Kopf?",
      ),
      "composer_placeholder_say": MessageLookupByLibrary.simpleMessage(
        "Sag etwas, das nur du sagen kannst…",
      ),
      "composer_placeholder_signal": MessageLookupByLibrary.simpleMessage(
        "Das ist dein Signal — sende es",
      ),
      "composer_placeholder_think": MessageLookupByLibrary.simpleMessage(
        "Tippe, sprich oder denk laut",
      ),
      "confirmPassword": MessageLookupByLibrary.simpleMessage(
        "Passwort bestätigen",
      ),
      "contactSupport": MessageLookupByLibrary.simpleMessage(
        "Support kontaktieren",
      ),
      "contentLanguagesNotFilteringYet": MessageLookupByLibrary.simpleMessage(
        "Beiträge haben noch keine Sprachangabe, deshalb filtert das heute nicht Ihren Feed. Ihre Auswahl wird für den Fall gespeichert, dass dies später möglich ist.",
      ),
      "continueAction": MessageLookupByLibrary.simpleMessage("Weiter"),
      "continueWithEmail": MessageLookupByLibrary.simpleMessage(
        "Mit E-Mail fortfahren",
      ),
      "copy": MessageLookupByLibrary.simpleMessage("Kopieren"),
      "copyReportInstead": MessageLookupByLibrary.simpleMessage(
        "Stattdessen Bericht kopieren",
      ),
      "couldNotOpenGoogleSignIn": (Object a0) =>
          "Google-Anmeldung konnte nicht geöffnet werden. ${a0}",
      "couldNotSignOut": (Object a0) => "Abmelden fehlgeschlagen: ${a0}",
      "couldNotTakePicture": MessageLookupByLibrary.simpleMessage(
        "Das Foto konnte nicht aufgenommen werden.",
      ),
      "country_helper": MessageLookupByLibrary.simpleMessage(
          "Wird auf deinem Profil und unter deinen Beiträgen angezeigt."),
      "country_no_match":
          MessageLookupByLibrary.simpleMessage("Kein Land passt zu „{query}“."),
      "country_none":
          MessageLookupByLibrary.simpleMessage("Kein Land anzeigen"),
      "country_search": MessageLookupByLibrary.simpleMessage("Länder suchen"),
      "country_shown": MessageLookupByLibrary.simpleMessage(
          "Wird auf deinem Profil und unter deinen Beiträgen angezeigt. Wenn du die Beiträge von jemandem siehst, wird dein Land in dessen Statistiken mitgezählt, nur in Gruppen ab fünf Personen und nie mit Namen."),
      "country_suggested": MessageLookupByLibrary.simpleMessage(
          "Aus den Einstellungen deines Handys"),
      "create": MessageLookupByLibrary.simpleMessage("Erstellen"),
      "createAccount": MessageLookupByLibrary.simpleMessage("Konto erstellen"),
      "createYourAccount": MessageLookupByLibrary.simpleMessage(
        "Erstelle dein Konto",
      ),
      "createYourProfile": MessageLookupByLibrary.simpleMessage(
        "Erstelle dein Profil",
      ),
      "create_ar_lens": MessageLookupByLibrary.simpleMessage("AR-Linse"),
      "create_go_live": MessageLookupByLibrary.simpleMessage("Live gehen"),
      "create_text_post": MessageLookupByLibrary.simpleMessage("Textbeitrag"),
      "create_voice_post":
          MessageLookupByLibrary.simpleMessage("Sprachbeitrag"),
      "delete": MessageLookupByLibrary.simpleMessage("Löschen"),
      "deleteThisComment": MessageLookupByLibrary.simpleMessage(
        "Diesen Kommentar löschen?",
      ),
      "deleteThisPost": MessageLookupByLibrary.simpleMessage(
        "Diesen Beitrag löschen?",
      ),
      "describeAttachment": MessageLookupByLibrary.simpleMessage(
        "Beschreibe diesen Anhang",
      ),
      "description": MessageLookupByLibrary.simpleMessage("Beschreibung"),
      "didCopied": MessageLookupByLibrary.simpleMessage(
        "DID in die Zwischenablage kopiert",
      ),
      "done": MessageLookupByLibrary.simpleMessage("Fertig"),
      "draft_close_composer_detail": MessageLookupByLibrary.simpleMessage(
        "Schließe den Editor, wenn etwas geschrieben ist, und dir wird ein Entwurf angeboten.",
      ),
      "draft_days_ago":
          MessageLookupByLibrary.simpleMessage("vor {days} Tagen"),
      "draft_hours_ago": MessageLookupByLibrary.simpleMessage(
        "vor {hours} Stunden",
      ),
      "draft_just_now": MessageLookupByLibrary.simpleMessage("Gerade eben"),
      "draft_minutes_ago": MessageLookupByLibrary.simpleMessage(
        "vor {minutes} Minuten",
      ),
      "draft_nothing_empty": MessageLookupByLibrary.simpleMessage(
        "Noch nichts geschrieben",
      ),
      "draft_poll_empty": MessageLookupByLibrary.simpleMessage(
        "Eine Umfrage, noch ohne Frage",
      ),
      "draft_quote_empty": MessageLookupByLibrary.simpleMessage(
        "Ein Zitat, noch nichts geschrieben",
      ),
      "drafts": MessageLookupByLibrary.simpleMessage("Entwürfe"),
      "editProfile": MessageLookupByLibrary.simpleMessage("Profil bearbeiten"),
      "email": MessageLookupByLibrary.simpleMessage("E-Mail"),
      "emailNotifications": MessageLookupByLibrary.simpleMessage(
        "E-Mail-Benachrichtigungen",
      ),
      "explore": MessageLookupByLibrary.simpleMessage("Entdecken"),
      "faceTrackingUnavailable": MessageLookupByLibrary.simpleMessage(
        "Face-Tracking ist auf diesem Gerät nicht verfügbar.",
      ),
      "feedTagDetail": (Object a0) =>
          "Unter #${a0} wurde noch nichts gepostet.",
      "follow_author": MessageLookupByLibrary.simpleMessage("{name} folgen"),
      "followers": MessageLookupByLibrary.simpleMessage("Follower"),
      "following": MessageLookupByLibrary.simpleMessage("Abonniert"),
      "forgotPassword":
          MessageLookupByLibrary.simpleMessage("Passwort vergessen?"),
      "gettingHelp": MessageLookupByLibrary.simpleMessage("Hilfe"),
      "googleContinue": MessageLookupByLibrary.simpleMessage(
        "Mit Google fortfahren",
      ),
      "googleSignIn":
          MessageLookupByLibrary.simpleMessage("Mit Google anmelden"),
      "googleSignInDesktopExplanation": (Object a0) =>
          "Google gibt die abgeschlossene Anmeldung über einen Link an Kyron zurück, den nur Android und iOS beantworten können, daher hätte der Browser auf ${a0} keinen Ort, an den er die Anmeldung zurücksenden könnte.\\n\\nWenn Sie bereits ein Kyron-Konto über Google haben, verwenden Sie Mit E-Mail fortfahren mit derselben Adresse und tippen Sie auf Passwort vergessen — Ihnen wird ein Link per E-Mail geschickt, mit dem Sie ein neues Passwort festlegen können.",
      "googleSignInNeedsPhoneApp": MessageLookupByLibrary.simpleMessage(
        "Die Google-Anmeldung erfordert die Telefon-App",
      ),
      "googleSignUp": MessageLookupByLibrary.simpleMessage(
        "Mit Google registrieren",
      ),
      "guidesAndAnswers": MessageLookupByLibrary.simpleMessage(
        "Anleitungen und Antworten auf häufige Fragen",
      ),
      "handle": MessageLookupByLibrary.simpleMessage("Benutzername"),
      "helpAndSupport": MessageLookupByLibrary.simpleMessage("Hilfe & Support"),
      "helpCentre": MessageLookupByLibrary.simpleMessage("Hilfezentrum"),
      "home": MessageLookupByLibrary.simpleMessage("Startseite"),
      "inOneLine": MessageLookupByLibrary.simpleMessage("In einer Zeile"),
      "ins_account": MessageLookupByLibrary.simpleMessage("Dein Konto"),
      "ins_act_community":
          MessageLookupByLibrary.simpleMessage("Community öffnen"),
      "ins_act_post": MessageLookupByLibrary.simpleMessage("Beitrag schreiben"),
      "ins_act_post_open":
          MessageLookupByLibrary.simpleMessage("Beitrag ansehen"),
      "ins_act_profile":
          MessageLookupByLibrary.simpleMessage("Profil bearbeiten"),
      "ins_active": MessageLookupByLibrary.simpleMessage("Wann sie da sind"),
      "ins_active_note":
          MessageLookupByLibrary.simpleMessage("In deiner Zeitzone."),
      "ins_ages": MessageLookupByLibrary.simpleMessage("Alter"),
      "ins_ages_note": MessageLookupByLibrary.simpleMessage(
          "Von den {known} erreichten Personen, die einen Geburtstag angegeben haben."),
      "ins_chart":
          MessageLookupByLibrary.simpleMessage("Erreichte Personen pro Tag"),
      "ins_communities":
          MessageLookupByLibrary.simpleMessage("Communitys, in denen sie sind"),
      "ins_countries": MessageLookupByLibrary.simpleMessage("Länder"),
      "ins_countries_note": MessageLookupByLibrary.simpleMessage(
          "Von den {known} erreichten Personen, die ein Land in ihrem Profil haben."),
      "ins_days": MessageLookupByLibrary.simpleMessage("Letzte {days} Tage"),
      "ins_failed": MessageLookupByLibrary.simpleMessage(
          "Statistiken konnten nicht geladen werden"),
      "ins_followers": MessageLookupByLibrary.simpleMessage("Follower"),
      "ins_group_small": MessageLookupByLibrary.simpleMessage(
          "Noch keine Gruppe ist groß genug, um sie zu zeigen."),
      "ins_grow": MessageLookupByLibrary.simpleMessage("So wächst du"),
      "ins_interests":
          MessageLookupByLibrary.simpleMessage("Themen, denen sie folgen"),
      "ins_likes": MessageLookupByLibrary.simpleMessage("Likes"),
      "ins_new": MessageLookupByLibrary.simpleMessage("Neu"),
      "ins_new_followers":
          MessageLookupByLibrary.simpleMessage("Neue Follower"),
      "ins_no_posts_reached": MessageLookupByLibrary.simpleMessage(
          "Keiner deiner Beiträge hat in diesem Zeitraum jemanden erreicht."),
      "ins_non_followers":
          MessageLookupByLibrary.simpleMessage("Folgen dir nicht"),
      "ins_not_collected_city": MessageLookupByLibrary.simpleMessage(
          "Die Länder sind die, die Menschen in ihrem Profil gewählt haben. Kyron erfasst von niemandem Stadt oder Geschlecht, daher gibt es dazu nichts anzuzeigen."),
      "ins_opens": MessageLookupByLibrary.simpleMessage("Öffnungen"),
      "ins_post_line": MessageLookupByLibrary.simpleMessage(
          "{reach} erreicht · {likes} Likes · {replies} Antworten"),
      "ins_reach": MessageLookupByLibrary.simpleMessage("Erreichte Personen"),
      "ins_reach_note": MessageLookupByLibrary.simpleMessage(
          "Jede Person zählt einmal: Ihr wurde einer deiner Beiträge zum ersten Mal gezeigt oder sie hat ihn geöffnet. Neue Follower folgen dir noch; Entfolgungen werden nicht gezählt."),
      "ins_replies": MessageLookupByLibrary.simpleMessage("Antworten"),
      "ins_reposts": MessageLookupByLibrary.simpleMessage("Reposts"),
      "ins_saves": MessageLookupByLibrary.simpleMessage("Gespeichert"),
      "ins_small": MessageLookupByLibrary.simpleMessage(
          "Wer dein Publikum ist, zeigt sich, sobald {floor} Personen deine Beiträge in diesem Zeitraum gesehen haben. Bei weniger könnte es auf jemanden hindeuten."),
      "ins_small_title":
          MessageLookupByLibrary.simpleMessage("Noch nicht genug Personen"),
      "ins_sum_mostly_followers": MessageLookupByLibrary.simpleMessage(
          "{pct} % von ihnen folgen dir schon: Deine Beiträge erreichen vor allem Leute, die dich kennen."),
      "ins_sum_mostly_strangers": MessageLookupByLibrary.simpleMessage(
          "{pct} % von ihnen folgen dir noch nicht: Deine Beiträge werden gefunden."),
      "ins_sum_reach_down_pct": MessageLookupByLibrary.simpleMessage(
          "Du hast {reach} Personen erreicht, {pct} % weniger als im Zeitraum davor."),
      "ins_sum_reach_first": MessageLookupByLibrary.simpleMessage(
          "Du hast in den letzten {days} Tagen {reach} Personen erreicht."),
      "ins_sum_reach_flat": MessageLookupByLibrary.simpleMessage(
          "Du hast {reach} Personen erreicht, etwa so viele wie im Zeitraum davor."),
      "ins_sum_reach_none": MessageLookupByLibrary.simpleMessage(
          "In den letzten {days} Tagen hat niemand Neues deine Beiträge gesehen."),
      "ins_sum_reach_up_pct": MessageLookupByLibrary.simpleMessage(
          "Du hast {reach} Personen erreicht, {pct} % mehr als im Zeitraum davor."),
      "ins_sum_reach_up_times": MessageLookupByLibrary.simpleMessage(
          "Du hast {reach} Personen erreicht, {times}× so viele wie im Zeitraum davor."),
      "ins_sum_top_interest": MessageLookupByLibrary.simpleMessage(
          "Mehr von ihnen folgen {name} als jedem anderen Thema."),
      "ins_tab_audience": MessageLookupByLibrary.simpleMessage("Publikum"),
      "ins_tab_overview": MessageLookupByLibrary.simpleMessage("Übersicht"),
      "ins_tip_add_avatar": MessageLookupByLibrary.simpleMessage(
          "Wer einen deiner Beiträge findet, schaut sich dein Profil an, bevor er folgt. Ein Gesicht oder ein Logo zeigt, dass jemand da ist."),
      "ins_tip_add_avatar_t":
          MessageLookupByLibrary.simpleMessage("Füge ein Profilbild hinzu"),
      "ins_tip_add_bio": MessageLookupByLibrary.simpleMessage(
          "Sag in einer Zeile, worüber du postest, damit Fremde wissen, was es ihnen bringt, dir zu folgen."),
      "ins_tip_add_bio_t":
          MessageLookupByLibrary.simpleMessage("Schreib eine Bio"),
      "ins_tip_add_topics": MessageLookupByLibrary.simpleMessage(
          "{without} deiner {total} Beiträge hatten kein Thema. Ein Thema bringt einen Beitrag in den Feed des Themas und vor die Leute, die ihm folgen."),
      "ins_tip_add_topics_t":
          MessageLookupByLibrary.simpleMessage("Gib deinen Beiträgen Themen"),
      "ins_tip_answer_comments": MessageLookupByLibrary.simpleMessage(
          "{received} Personen haben auf deine Beiträge geantwortet, und du hast {answered} beantwortet. Sie haben sich schon die Mühe gemacht zu schreiben: Eine Antwort macht aus Lesern Stammgäste."),
      "ins_tip_answer_comments_t":
          MessageLookupByLibrary.simpleMessage("Beantworte deine Antworten"),
      "ins_tip_best_time": MessageLookupByLibrary.simpleMessage(
          "Dein Publikum ist {when} am aktivsten. Ein Beitrag kurz davor hat Leute, die ihn empfangen."),
      "ins_tip_best_time_t":
          MessageLookupByLibrary.simpleMessage("Poste, wenn sie da sind"),
      "ins_tip_convert_strangers": MessageLookupByLibrary.simpleMessage(
          "{reached} Personen, die dir nicht folgen, haben deine Beiträge gesehen, und {gained} sind dir gefolgt. Lass deine Bio und deine neuesten Beiträge sagen, was sie von dir erwarten können."),
      "ins_tip_convert_strangers_t":
          MessageLookupByLibrary.simpleMessage("Mach Leser zu Followern"),
      "ins_tip_more_like_top": MessageLookupByLibrary.simpleMessage(
          "Ein Beitrag hat {times}× so viele Leute erreicht wie deine anderen normalerweise. Schau, was er anders gemacht hat, und mach mehr davon."),
      "ins_tip_more_like_top_t": MessageLookupByLibrary.simpleMessage(
          "Mach mehr von dem, was funktioniert hat"),
      "ins_tip_post_in_community": MessageLookupByLibrary.simpleMessage(
          "Viele, die deine Beiträge sehen, sind in {name}. Dort zu posten bringt dich vor den Rest davon."),
      "ins_tip_post_in_community_t":
          MessageLookupByLibrary.simpleMessage("Poste in {name}"),
      "ins_tip_post_more": MessageLookupByLibrary.simpleMessage(
          "Du hast in {days} Tagen {posts}-mal gepostet. Jeder Beitrag ist eine weitere Chance, gefunden zu werden, und ein fester Rhythmus hält dich in den Feeds deiner Follower."),
      "ins_tip_post_more_t":
          MessageLookupByLibrary.simpleMessage("Poste öfter"),
      "ins_tip_post_something": MessageLookupByLibrary.simpleMessage(
          "Du hast in den letzten {days} Tagen nichts gepostet. Ohne Beitrag erreicht nichts irgendwen."),
      "ins_tip_post_something_t":
          MessageLookupByLibrary.simpleMessage("Poste etwas"),
      "ins_title": MessageLookupByLibrary.simpleMessage("Statistiken"),
      "ins_top_posts": MessageLookupByLibrary.simpleMessage("Top-Beiträge"),
      "ins_vs_before": MessageLookupByLibrary.simpleMessage(
          "Im Vergleich zu den {days} Tagen davor"),
      "interest_add":
          MessageLookupByLibrary.simpleMessage("Interesse hinzufügen"),
      "interest_drag_to_reorder": MessageLookupByLibrary.simpleMessage(
        "Zum Neuanordnen ziehen",
      ),
      "interest_five_tabs_limit": MessageLookupByLibrary.simpleMessage(
        "Fünf Tabs sind das Maximum. Entferne einen, um einen weiteren hinzuzufügen.",
      ),
      "interest_following": MessageLookupByLibrary.simpleMessage("Folge ich"),
      "interest_for_you": MessageLookupByLibrary.simpleMessage("Für dich"),
      "interest_hashtags_detail": MessageLookupByLibrary.simpleMessage(
        "Hashtags erscheinen hier, sobald Leute sie nutzen.",
      ),
      "interest_trending_now": MessageLookupByLibrary.simpleMessage(
        "Jetzt im Trend",
      ),
      "interest_videos": MessageLookupByLibrary.simpleMessage("Videos"),
      "interest_your_tabs": MessageLookupByLibrary.simpleMessage("Deine Tabs"),
      "itDisappearsForBoth": MessageLookupByLibrary.simpleMessage(
        "Es verschwindet für euch beide.",
      ),
      "itWillBeRemoved": MessageLookupByLibrary.simpleMessage(
        "Es wird aus dem Thread entfernt.",
      ),
      "join": MessageLookupByLibrary.simpleMessage("Beitreten"),
      "keepEditing": MessageLookupByLibrary.simpleMessage("Weiter bearbeiten"),
      "kyron": MessageLookupByLibrary.simpleMessage("Kyron"),
      "kyronWordsStillBeingTranslated": MessageLookupByLibrary.simpleMessage(
          "Die Bildschirme von Kyron sind in deiner Sprache. Wenn ein Wort falsch klingt, sag es uns über Feedback senden."),
      "lagosDesign": MessageLookupByLibrary.simpleMessage("Lagos Design"),
      "languages": MessageLookupByLibrary.simpleMessage("Sprachen"),
      "leave": MessageLookupByLibrary.simpleMessage("Verlassen"),
      "leaveCommunity": (Object a0) => "${a0} verlassen?",
      "letBackIn": MessageLookupByLibrary.simpleMessage("Wieder hereinlassen"),
      "literal1PageOpen":
          MessageLookupByLibrary.simpleMessage("1 Seite geöffnet"),
      "literaladdAClip":
          MessageLookupByLibrary.simpleMessage("Clip hinzufügen"),
      "literaladdAGif": MessageLookupByLibrary.simpleMessage("GIF hinzufügen"),
      "literaladdAHashtag": MessageLookupByLibrary.simpleMessage(
        "Hashtag hinzufügen",
      ),
      "literaladdAPhoto":
          MessageLookupByLibrary.simpleMessage("Foto hinzufügen"),
      "literaladdAPoll":
          MessageLookupByLibrary.simpleMessage("Umfrage hinzufügen"),
      "literaladdAVideo":
          MessageLookupByLibrary.simpleMessage("Video hinzufügen"),
      "literaladdAnInterest": MessageLookupByLibrary.simpleMessage(
        "Interesse hinzufügen",
      ),
      "literaladdLabelAsATab": (Object a0) => "Füge ${a0} als Tab hinzu",
      "literalappLanguage": MessageLookupByLibrary.simpleMessage("App-Sprache"),
      "literalappVersion": MessageLookupByLibrary.simpleMessage("App-Version"),
      "literalblockAuthor": (Object a0) => "Blockiere ${a0}",
      "literalblockAuthor2": (Object a0) => "Blockiere ${a0}?",
      "literalblockThisAccount": MessageLookupByLibrary.simpleMessage(
        "Dieses Konto blockieren?",
      ),
      "literalcancelReply": MessageLookupByLibrary.simpleMessage(
        "Antwort abbrechen",
      ),
      "literalcheckAgain":
          MessageLookupByLibrary.simpleMessage("Erneut prüfen"),
      "literalchooseFromGallery": MessageLookupByLibrary.simpleMessage(
        "Aus Galerie auswählen",
      ),
      "literalclearCache": MessageLookupByLibrary.simpleMessage("Cache leeren"),
      "literalcloseAllPages": MessageLookupByLibrary.simpleMessage(
        "Alle Seiten schließen",
      ),
      "literalcloseTabLabel": (Object a0) => "Schließe ${a0}",
      "literalcloseTheBrowser": MessageLookupByLibrary.simpleMessage(
        "Browser schließen",
      ),
      "literalcloseWidgetCommunityName": (Object a0) =>
          "Möchten Sie ${a0} schließen?",
      "literalcontactSupport": MessageLookupByLibrary.simpleMessage(
        "Support kontaktieren",
      ),
      "literalcontentLanguages": MessageLookupByLibrary.simpleMessage(
        "Inhaltssprachen",
      ),
      "literalcopyLink": MessageLookupByLibrary.simpleMessage("Link kopieren"),
      "literalcopyLinkToPost": MessageLookupByLibrary.simpleMessage(
        "Link zum Beitrag kopieren",
      ),
      "literalcopyPostText": MessageLookupByLibrary.simpleMessage(
        "Beitragstext kopieren",
      ),
      "literalcopyText": MessageLookupByLibrary.simpleMessage("Text kopieren"),
      "literalcouldNotLoadCommunities": MessageLookupByLibrary.simpleMessage(
        "Communities konnten nicht geladen werden",
      ),
      "literalcouldNotLoadGifs": MessageLookupByLibrary.simpleMessage(
        "Konnte GIFs nicht laden",
      ),
      "literalcouldNotLoadNotifications": MessageLookupByLibrary.simpleMessage(
        "Benachrichtigungen konnten nicht geladen werden",
      ),
      "literalcouldNotLoadTheMembers": MessageLookupByLibrary.simpleMessage(
        "Mitglieder konnten nicht geladen werden",
      ),
      "literalcouldNotLoadThesePosts": MessageLookupByLibrary.simpleMessage(
        "Diese Beiträge konnten nicht geladen werden",
      ),
      "literalcouldNotLoadThisConversation":
          MessageLookupByLibrary.simpleMessage(
        "Diese Konversation konnte nicht geladen werden",
      ),
      "literalcouldNotLoadThisList": MessageLookupByLibrary.simpleMessage(
        "Diese Liste konnte nicht geladen werden",
      ),
      "literalcouldNotLoadThisPost": MessageLookupByLibrary.simpleMessage(
        "Dieser Beitrag konnte nicht geladen werden",
      ),
      "literalcouldNotLoadThisReply": MessageLookupByLibrary.simpleMessage(
        "Diese Antwort konnte nicht geladen werden",
      ),
      "literalcouldNotLoadTrendingTags": MessageLookupByLibrary.simpleMessage(
        "Konnte Trend-Tags nicht laden",
      ),
      "literalcouldNotLoadYourCommunities":
          MessageLookupByLibrary.simpleMessage(
        "Ihre Communities konnten nicht geladen werden",
      ),
      "literalcouldNotLoadYourMessages": MessageLookupByLibrary.simpleMessage(
        "Deine Nachrichten konnten nicht geladen werden",
      ),
      "literalcouldNotOpenThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Diese Community konnte nicht geöffnet werden",
      ),
      "literalcouldNotPostThatReply": MessageLookupByLibrary.simpleMessage(
        "Antwort konnte nicht gepostet werden.",
      ),
      "literalcouldNotSearch": MessageLookupByLibrary.simpleMessage(
        "Suche fehlgeschlagen",
      ),
      "literalcouldNotSignOutDescribeapierrorE": (Object a0) =>
          "Abmelden fehlgeschlagen: ${a0}",
      "literalcountPagesOpen": (Object a0) => "${a0} Seiten geöffnet",
      "literalcoverPhoto": MessageLookupByLibrary.simpleMessage("Titelbild"),
      "literaldataSaver":
          MessageLookupByLibrary.simpleMessage("Datensparmodus"),
      "literaldeletePost":
          MessageLookupByLibrary.simpleMessage("Beitrag löschen"),
      "literaldiscoverPeople": MessageLookupByLibrary.simpleMessage(
        "Personen entdecken",
      ),
      "literaldoNotReply": MessageLookupByLibrary.simpleMessage(
        "Bitte nicht antworten",
      ),
      "literaldraftSaved": MessageLookupByLibrary.simpleMessage(
        "Entwurf gespeichert",
      ),
      "literalfeedbackCannotBeSentRightNow":
          MessageLookupByLibrary.simpleMessage(
        "Feedback kann gerade nicht gesendet werden",
      ),
      "literalfirstyearIndex": (Object a0) => "${a0}",
      "literalfontSize": MessageLookupByLibrary.simpleMessage("Schriftgröße"),
      "literalgifsAreNotSetUp": MessageLookupByLibrary.simpleMessage(
        "GIFs sind nicht eingerichtet",
      ),
      "literalhandItToAnotherApp": MessageLookupByLibrary.simpleMessage(
        "An eine andere App weitergeben",
      ),
      "literalhidePassword": MessageLookupByLibrary.simpleMessage(
        "Passwort verbergen",
      ),
      "literalhideThisPost": MessageLookupByLibrary.simpleMessage(
        "Diesen Beitrag verbergen",
      ),
      "literalhidesItAndTellsUsToShowFewerLikeIt":
          MessageLookupByLibrary.simpleMessage(
        "Blendet ihn aus und sagt uns, weniger davon anzuzeigen.",
      ),
      "literalhowToBehave": MessageLookupByLibrary.simpleMessage(
        "Verhaltensregeln",
      ),
      "literalindex1": (Object a0) => "${a0}",
      "literalkeepTyping":
          MessageLookupByLibrary.simpleMessage("Schreib weiter"),
      "literalkyronDidNotAnswer": MessageLookupByLibrary.simpleMessage(
        "Kyron hat nicht geantwortet",
      ),
      "literallabelCount": (Object a0, Object a1) => "${a0}, ${a1}",
      "literallabelDate": (Object a0) => "\\${a0} Datum",
      "literalleaveCommunityName": (Object a0) =>
          "Möchten Sie ${a0} verlassen?",
      "literallensNameFaceLens": (Object a0) => "${a0}, Gesichtslinse",
      "literallikedPosts": MessageLookupByLibrary.simpleMessage(
        "Beiträge, die dir gefallen",
      ),
      "literallinkCopied": MessageLookupByLibrary.simpleMessage("Link kopiert"),
      "literalmakeAModerator": MessageLookupByLibrary.simpleMessage(
        "Zum Moderator machen",
      ),
      "literalmuteAuthor": (Object a0) => "Stummschalte ${a0}",
      "literalmuteThisThread": MessageLookupByLibrary.simpleMessage(
        "Diesen Thread stummschalten",
      ),
      "literalmuteWordsOrTags": MessageLookupByLibrary.simpleMessage(
        "Wörter oder Tags stummschalten",
      ),
      "literalmutedAndBlockedAccounts": MessageLookupByLibrary.simpleMessage(
        "Stummgeschaltete und blockierte Konten",
      ),
      "literalmutedYouWillNotBeNotified": MessageLookupByLibrary.simpleMessage(
        "Stummgeschaltet. Du wirst nicht benachrichtigt.",
      ),
      "literalnoAppOnThisDeviceOpensUriSchemeLinks": (Object a0) =>
          "Keine App auf diesem Gerät öffnet ${a0}-Links.",
      "literalnoBrowserOnThisDeviceTookThatLink":
          MessageLookupByLibrary.simpleMessage(
        "Kein Browser auf diesem Gerät hat diesen Link geöffnet.",
      ),
      "literalnoDidYet": MessageLookupByLibrary.simpleMessage("Noch keine DID"),
      "literalnoDrafts": MessageLookupByLibrary.simpleMessage("Keine Entwürfe"),
      "literalnoInterestsYet": MessageLookupByLibrary.simpleMessage(
        "Noch keine Interessen",
      ),
      "literalnoLikesYet":
          MessageLookupByLibrary.simpleMessage("Noch keine Likes"),
      "literalnoMessagesYet": MessageLookupByLibrary.simpleMessage(
        "Noch keine Nachrichten",
      ),
      "literalnoNewFollowers": MessageLookupByLibrary.simpleMessage(
        "Keine neuen Follower",
      ),
      "literalnoPostsYet": MessageLookupByLibrary.simpleMessage(
        "Noch keine Beiträge",
      ),
      "literalnoRepliesYet": MessageLookupByLibrary.simpleMessage(
        "Noch keine Antworten",
      ),
      "literalnoRepostsYet": MessageLookupByLibrary.simpleMessage(
        "Noch keine Reposts",
      ),
      "literalnoTrendingTagMatchesThat": MessageLookupByLibrary.simpleMessage(
        "Kein Trend-Tag passt dazu",
      ),
      "literalnobodyFound": MessageLookupByLibrary.simpleMessage(
        "Niemand gefunden",
      ),
      "literalnobodyHasBeenRemoved": MessageLookupByLibrary.simpleMessage(
        "Niemand wurde entfernt",
      ),
      "literalnobodyHereYet": MessageLookupByLibrary.simpleMessage(
        "Noch niemand hier",
      ),
      "literalnormalised": (Object a0) => "#${a0}",
      "literalnotInterestedInThis": MessageLookupByLibrary.simpleMessage(
        "Nicht an diesem interessiert",
      ),
      "literalnothingFound": MessageLookupByLibrary.simpleMessage(
        "Nichts gefunden",
      ),
      "literalnothingIsTrendingYet": MessageLookupByLibrary.simpleMessage(
        "Es gibt noch keine Trends",
      ),
      "literalnothingLoggedYet": MessageLookupByLibrary.simpleMessage(
        "Noch nichts protokolliert",
      ),
      "literalnothingMatched": MessageLookupByLibrary.simpleMessage(
        "Keine Übereinstimmungen",
      ),
      "literalnothingMuted": MessageLookupByLibrary.simpleMessage(
        "Nichts stummgeschaltet",
      ),
      "literalnothingToLookAtYet": MessageLookupByLibrary.simpleMessage(
        "Noch nichts anzusehen",
      ),
      "literalnothingUnread": MessageLookupByLibrary.simpleMessage(
        "Nichts ungelesen",
      ),
      "literalonlyTheOwnerCanChangeThis": MessageLookupByLibrary.simpleMessage(
        "Nur der Besitzer kann das ändern",
      ),
      "literalopenReply":
          MessageLookupByLibrary.simpleMessage("Antwort öffnen"),
      "literalopenTheMailFromKyron": MessageLookupByLibrary.simpleMessage(
        "Öffne die E-Mail von Kyron",
      ),
      "literalpasswordLogin": MessageLookupByLibrary.simpleMessage(
        "Passwort & Anmeldung",
      ),
      "literalpostInCommunityName": (Object a0) => "In ${a0} posten",
      "literalpostInWidgetCommunityName": (Object a0) => "In ${a0} posten",
      "literalpostItWithYourOwnWordsAboveIt":
          MessageLookupByLibrary.simpleMessage(
        "Poste es mit deinen eigenen Worten darüber",
      ),
      "literalprimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "Primäre Sprache",
      ),
      "literalpushNotifications": MessageLookupByLibrary.simpleMessage(
        "Push-Benachrichtigungen",
      ),
      "literalreading": MessageLookupByLibrary.simpleMessage("Wird gelesen…"),
      "literalrecordAVoicePost": MessageLookupByLibrary.simpleMessage(
        "Sprachbeitrag aufnehmen",
      ),
      "literalrecordAgain": MessageLookupByLibrary.simpleMessage(
        "Erneut aufnehmen",
      ),
      "literalremoveAsModerator": MessageLookupByLibrary.simpleMessage(
        "Als Moderator entfernen",
      ),
      "literalremoveFromCommunity": MessageLookupByLibrary.simpleMessage(
        "Aus der Community entfernen",
      ),
      "literalremoveFromSaved": MessageLookupByLibrary.simpleMessage(
        "Aus den Gespeicherten entfernen",
      ),
      "literalremoveLabel": (Object a0) => "Entferne ${a0}",
      "literalremoveLanguageEnglishname": (Object a0) => "Entferne ${a0}",
      "literalremoveMemberDisplayname": (Object a0) =>
          "Möchten Sie ${a0} entfernen?",
      "literalremoveThePoll": MessageLookupByLibrary.simpleMessage(
        "Umfrage entfernen",
      ),
      "literalremoveThisAnswer": MessageLookupByLibrary.simpleMessage(
        "Diese Antwort entfernen",
      ),
      "literalremoveThisConversation": MessageLookupByLibrary.simpleMessage(
        "Diese Konversation entfernen",
      ),
      "literalremoveThisPoll": MessageLookupByLibrary.simpleMessage(
        "Diese Umfrage entfernen",
      ),
      "literalreportAuthor": (Object a0) => "Melde ${a0}",
      "literalreportPost":
          MessageLookupByLibrary.simpleMessage("Beitrag melden"),
      "literalresendCode": MessageLookupByLibrary.simpleMessage(
        "Code erneut senden",
      ),
      "literalsavedPosts": MessageLookupByLibrary.simpleMessage(
        "Gespeicherte Beiträge",
      ),
      "literalsaySomething": MessageLookupByLibrary.simpleMessage("Sag etwas"),
      "literalsaySomethingToWidgetCommunityName": (Object a0) =>
          "Schreibe etwas in ${a0}",
      "literalsearchFailed": MessageLookupByLibrary.simpleMessage(
        "Suche fehlgeschlagen",
      ),
      "literalsendAgain": MessageLookupByLibrary.simpleMessage("Erneut senden"),
      "literalsendAgainInCooldownS": (Object a0) => "Erneut senden in ${a0}s",
      "literalsendFeedback": MessageLookupByLibrary.simpleMessage(
        "Feedback senden",
      ),
      "literalsendTheLink": MessageLookupByLibrary.simpleMessage("Link senden"),
      "literalsentItIsReportFiledNumber": (Object a0) =>
          "Gesendet. Es ist Bericht #${a0}.",
      "literalsetAPasswordAndCarryOn": MessageLookupByLibrary.simpleMessage(
        "Lege ein Passwort fest und fahre fort",
      ),
      "literalshareTheLogWithSupport": MessageLookupByLibrary.simpleMessage(
        "Protokoll mit dem Support teilen",
      ),
      "literalshareThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Diese Community teilen",
      ),
      "literalshareThisPage": MessageLookupByLibrary.simpleMessage(
        "Diese Seite teilen",
      ),
      "literalshareThisProfile": MessageLookupByLibrary.simpleMessage(
        "Dieses Profil teilen",
      ),
      "literalshareVia": MessageLookupByLibrary.simpleMessage("Teilen über…"),
      "literalshareWithAQuote": MessageLookupByLibrary.simpleMessage(
        "Mit Zitat teilen",
      ),
      "literalshowMorePostsLikeThis": MessageLookupByLibrary.simpleMessage(
        "Mehr Beiträge wie diesen anzeigen",
      ),
      "literalshowPassword": MessageLookupByLibrary.simpleMessage(
        "Passwort anzeigen",
      ),
      "literalshowResults": MessageLookupByLibrary.simpleMessage(
        "Ergebnisse anzeigen",
      ),
      "literalstartACommunity": MessageLookupByLibrary.simpleMessage(
        "Community erstellen",
      ),
      "literalstartRecording": MessageLookupByLibrary.simpleMessage(
        "Aufnahme starten",
      ),
      "literalstopLoading":
          MessageLookupByLibrary.simpleMessage("Laden stoppen"),
      "literalstopSeeingThisPostAndRepliesToIt":
          MessageLookupByLibrary.simpleMessage(
        "Diesen Beitrag und die Antworten darauf nicht mehr sehen",
      ),
      "literalstoriesRibbonStoriesLengthItems": (Object a0) =>
          "Stories-Leiste, ${a0} Elemente",
      "literalswitchCamera": MessageLookupByLibrary.simpleMessage(
        "Kamera wechseln",
      ),
      "literaltagSomeone": MessageLookupByLibrary.simpleMessage(
        "Jemanden markieren",
      ),
      "literaltakeAPicture": MessageLookupByLibrary.simpleMessage(
        "Ein Foto aufnehmen",
      ),
      "literaltapTheBannerOrThePictureToChangeIt":
          MessageLookupByLibrary.simpleMessage(
        "Tippen Sie auf das Banner oder das Bild, um es zu ändern",
      ),
      "literaltapTheLinkInsideIt": MessageLookupByLibrary.simpleMessage(
        "Tippe auf den darin enthaltenen Link",
      ),
      "literaltapToAddAPhotoAndACover": MessageLookupByLibrary.simpleMessage(
        "Tippe, um ein Foto und ein Titelbild hinzuzufügen",
      ),
      "literalthatDidNotGoThroughTryAgain":
          MessageLookupByLibrary.simpleMessage(
        "Das hat nicht funktioniert. Bitte erneut versuchen.",
      ),
      "literalthatGifCouldNotBeDownloaded":
          MessageLookupByLibrary.simpleMessage(
        "Dieses GIF konnte nicht heruntergeladen werden.",
      ),
      "literalthatLinkIsNotOneThisCanOpen":
          MessageLookupByLibrary.simpleMessage(
        "Dieser Link kann hier nicht geöffnet werden.",
      ),
      "literaltheCameraIsClosed": MessageLookupByLibrary.simpleMessage(
        "Die Kamera ist geschlossen",
      ),
      "literalthisCommunity": MessageLookupByLibrary.simpleMessage(
        "Diese Community",
      ),
      "literalthisReplyIsGone": MessageLookupByLibrary.simpleMessage(
        "Diese Antwort ist nicht mehr vorhanden",
      ),
      "literaltranslatePost": MessageLookupByLibrary.simpleMessage(
        "Beitrag übersetzen",
      ),
      "literalturnSoundOff": MessageLookupByLibrary.simpleMessage(
        "Ton ausschalten",
      ),
      "literalturnSoundOn":
          MessageLookupByLibrary.simpleMessage("Ton einschalten"),
      "literaluseOneOfOurs": MessageLookupByLibrary.simpleMessage(
        "Eines unserer verwenden",
      ),
      "literalverificationCodeResent": MessageLookupByLibrary.simpleMessage(
        "Verifizierungscode erneut gesendet.",
      ),
      "literalverificationFailedDescribeapierrorE": (Object a0) =>
          "Verifizierung fehlgeschlagen: ${a0}",
      "literalverifyEmail": MessageLookupByLibrary.simpleMessage(
        "E-Mail verifizieren",
      ),
      "literalviewersLikesSavesAndComments":
          MessageLookupByLibrary.simpleMessage(
        "Betrachter, Likes, Speicherungen und Kommentare",
      ),
      "literalwhatKyronKeeps": MessageLookupByLibrary.simpleMessage(
        "Was Kyron behält",
      ),
      "literalwhatThisAppHasBeenDoing": MessageLookupByLibrary.simpleMessage(
        "Was diese App gemacht hat",
      ),
      "literalwhatYouDidWhatYouExpectedWhatHappened":
          MessageLookupByLibrary.simpleMessage(
        "Was du getan hast, was du erwartet hast, was passiert ist",
      ),
      "literalwhatYouPostIsYours": MessageLookupByLibrary.simpleMessage(
        "Was du postest, gehört dir",
      ),
      "literalwhetherKyronIsReachableRightNow":
          MessageLookupByLibrary.simpleMessage(
              "Ob Kyron gerade erreichbar ist"),
      "literalwhoCanReply": MessageLookupByLibrary.simpleMessage(
        "Wer kann antworten",
      ),
      "literalwhoDoYouWantToTag": MessageLookupByLibrary.simpleMessage(
        "Wen möchtest du markieren?",
      ),
      "literalyouAlreadyFollowEveryTrendingTag":
          MessageLookupByLibrary.simpleMessage(
        "Du folgst bereits allen Trend-Tags",
      ),
      "literalyouAreAllCaughtUp": MessageLookupByLibrary.simpleMessage(
        "Du bist auf dem Laufenden",
      ),
      "literalyouAreNotInAnyCommunities": MessageLookupByLibrary.simpleMessage(
        "Sie sind in keiner Community",
      ),
      "literalyouAreSignedOut": MessageLookupByLibrary.simpleMessage(
        "Du bist abgemeldet.",
      ),
      "literalyouExampleCom": MessageLookupByLibrary.simpleMessage(
        "you@example.com",
      ),
      "literalyouHaveLeftCommunityName": (Object a0) =>
          "Sie haben ${a0} verlassen",
      "literalyouHaveNotPostedYet": MessageLookupByLibrary.simpleMessage(
        "Du hast noch nichts gepostet",
      ),
      "loadMore": MessageLookupByLibrary.simpleMessage("Mehr laden"),
      "logCleared": MessageLookupByLibrary.simpleMessage("Protokoll gelöscht"),
      "logCopied": MessageLookupByLibrary.simpleMessage("Protokoll kopiert"),
      "logIn": MessageLookupByLibrary.simpleMessage("Anmelden"),
      "logOut": MessageLookupByLibrary.simpleMessage("Abmelden"),
      "logOutQuestion": MessageLookupByLibrary.simpleMessage("Abmelden?"),
      "login": MessageLookupByLibrary.simpleMessage("Anmelden"),
      "loginFailed": MessageLookupByLibrary.simpleMessage(
        "Anmeldung fehlgeschlagen. Bitte überprüfen Sie Ihre Zugangsdaten.",
      ),
      "manage": MessageLookupByLibrary.simpleMessage("Verwalten"),
      "menu": MessageLookupByLibrary.simpleMessage("Menü"),
      "message": MessageLookupByLibrary.simpleMessage("Nachricht"),
      "messages": MessageLookupByLibrary.simpleMessage("Nachrichten"),
      "messagesCaughtUp": MessageLookupByLibrary.simpleMessage(
        "Alle Gespräche sind auf dem neuesten Stand.",
      ),
      "messagesNoMessages": MessageLookupByLibrary.simpleMessage(
        "Öffnen Sie das Profil einer Person und tippen Sie auf Nachricht, um ein Gespräch zu beginnen.",
      ),
      "mute": MessageLookupByLibrary.simpleMessage("Stummschalten"),
      "mutedAndBlocked": MessageLookupByLibrary.simpleMessage(
        "Stummgeschaltet und blockiert",
      ),
      "mutedWordsAndTags": MessageLookupByLibrary.simpleMessage(
        "Stummgeschaltete Wörter und Tags",
      ),
      "name": MessageLookupByLibrary.simpleMessage("Name"),
      "nameScreen": MessageLookupByLibrary.simpleMessage("<name> Bildschirm"),
      "newEmailAddress": MessageLookupByLibrary.simpleMessage(
        "Neue E-Mail-Adresse",
      ),
      "newPassword": MessageLookupByLibrary.simpleMessage("Neues Passwort"),
      "ui_note_read_more": MessageLookupByLibrary.simpleMessage("Weiterlesen"),
      "ui_post_note": MessageLookupByLibrary.simpleMessage("Notiz"),
      "ui_post_note_title":
          MessageLookupByLibrary.simpleMessage("Titel (optional)"),
      "ui_post_note_body": MessageLookupByLibrary.simpleMessage("Schreib los…"),
      "newPost": MessageLookupByLibrary.simpleMessage("Neuer Beitrag"),
      "normalised": (Object a0) => "#\\${a0}",
      "notNow": MessageLookupByLibrary.simpleMessage("Nicht jetzt"),
      "notSentTapRetry": MessageLookupByLibrary.simpleMessage(
        "Nicht gesendet. Tippe, um es erneut zu versuchen",
      ),
      "nothingMatchesQuery": (Object a0) =>
          "Auf Kyron wurde nichts gefunden, das \"${a0}\" entspricht.",
      "nothingToCopy":
          MessageLookupByLibrary.simpleMessage("Nichts zu kopieren"),
      "notificationEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "Likes, Antworten und neue Follower erscheinen hier, sobald sie eingehen.",
      ),
      "notificationFollowersDetail": MessageLookupByLibrary.simpleMessage(
        "Personen, die Ihnen folgen, werden hier angezeigt.",
      ),
      "notificationLikesDetail": MessageLookupByLibrary.simpleMessage(
        "Wenn jemand einen Ihrer Beiträge mit 'Gefällt mir' markiert, wird das hier angezeigt.",
      ),
      "notificationRepliesDetail": MessageLookupByLibrary.simpleMessage(
        "Antworten auf Ihre Beiträge erscheinen hier.",
      ),
      "notificationRepostsDetail": MessageLookupByLibrary.simpleMessage(
        "Wenn jemand einen Ihrer Beiträge repostet, wird das hier angezeigt.",
      ),
      "notifications":
          MessageLookupByLibrary.simpleMessage("Benachrichtigungen"),
      "openInBrowser":
          MessageLookupByLibrary.simpleMessage("Im Browser öffnen"),
      "or": MessageLookupByLibrary.simpleMessage("oder"),
      "pageNotFound":
          MessageLookupByLibrary.simpleMessage("Seite nicht gefunden"),
      "password": MessageLookupByLibrary.simpleMessage("Passwort"),
      "passwordTooShort":
          MessageLookupByLibrary.simpleMessage("Passwort zu kurz"),
      "pickYourInterests": MessageLookupByLibrary.simpleMessage(
        "Wähle deine Interessen",
      ),
      "post": MessageLookupByLibrary.simpleMessage("Beitrag"),
      "postAnalytics":
          MessageLookupByLibrary.simpleMessage("Beitragsstatistiken"),
      "postInCommunity": (Object a0) => "In ${a0} posten",
      "postItSayItShowIt": MessageLookupByLibrary.simpleMessage(
        "Veröffentliche es, sage es, zeige es.",
      ),
      "postTextCopied": MessageLookupByLibrary.simpleMessage(
        "Beitragstext kopiert",
      ),
      "privacyPolicy":
          MessageLookupByLibrary.simpleMessage("Datenschutzerklärung"),
      "profileUpdated":
          MessageLookupByLibrary.simpleMessage("Profil aktualisiert"),
      "profile_bio": MessageLookupByLibrary.simpleMessage("Bio"),
      "profile_country": MessageLookupByLibrary.simpleMessage("Land"),
      "profile_display_name":
          MessageLookupByLibrary.simpleMessage("Anzeigename"),
      "profile_location": MessageLookupByLibrary.simpleMessage("Ort"),
      "profile_tap_to_change": MessageLookupByLibrary.simpleMessage(
        "Tippe zum Ändern",
      ),
      "profile_website": MessageLookupByLibrary.simpleMessage("Webseite"),
      "pushNotifications": MessageLookupByLibrary.simpleMessage(
        "Push-Benachrichtigungen",
      ),
      "quote": MessageLookupByLibrary.simpleMessage("Zitat"),
      "quotePost": MessageLookupByLibrary.simpleMessage("Beitrag zitieren"),
      "reachAPerson":
          MessageLookupByLibrary.simpleMessage("Eine Person erreichen"),
      "remove": MessageLookupByLibrary.simpleMessage("Entfernen"),
      "removeConversation": MessageLookupByLibrary.simpleMessage(
        "Diese Unterhaltung entfernen?",
      ),
      "removeMember": (Object a0) => "${a0} entfernen?",
      "removeMessage": MessageLookupByLibrary.simpleMessage(
        "Diese Nachricht entfernen?",
      ),
      "repliesFollowsMentions": MessageLookupByLibrary.simpleMessage(
        "Antworten, Folgen und Erwähnungen",
      ),
      "repliesPolicy": (Object a0) => "Antworten: ${a0}",
      "reply": MessageLookupByLibrary.simpleMessage("Antworten"),
      "reply_anyone": MessageLookupByLibrary.simpleMessage(
        "Jeder kann interagieren",
      ),
      "reply_anyone_can_see": MessageLookupByLibrary.simpleMessage(
        "Jeder kann diesen Beitrag weiterhin sehen, erneut posten und zitieren.",
      ),
      "reply_anyone_detail": MessageLookupByLibrary.simpleMessage(
        "Jeder auf Kyron kann auf diesen Beitrag antworten.",
      ),
      "reply_followers": MessageLookupByLibrary.simpleMessage(
        "Personen, die dir folgen",
      ),
      "reply_followers_detail": MessageLookupByLibrary.simpleMessage(
        "Nur Personen, die dir folgen, können auf diesen Beitrag antworten.",
      ),
      "reply_mentioned": MessageLookupByLibrary.simpleMessage(
        "Personen, die du erwähnst",
      ),
      "reply_mentioned_detail": MessageLookupByLibrary.simpleMessage(
        "Nur die Personen, die du in diesem Beitrag mit @ erwähnst, können antworten.",
      ),
      "reply_nobody": MessageLookupByLibrary.simpleMessage(
        "Niemand kann antworten",
      ),
      "reply_nobody_detail": MessageLookupByLibrary.simpleMessage(
        "Antworten sind deaktiviert. Du kannst trotzdem antworten.",
      ),
      "reply_who_can_reply": MessageLookupByLibrary.simpleMessage(
        "Wer kann antworten?",
      ),
      "report": MessageLookupByLibrary.simpleMessage("Melden"),
      "reportCopied": MessageLookupByLibrary.simpleMessage(
        "Bericht kopiert. Füge ihn in eine E-Mail an den Support ein.",
      ),
      "reportSent": MessageLookupByLibrary.simpleMessage("Bericht gesendet"),
      "repost": MessageLookupByLibrary.simpleMessage("Erneut teilen"),
      "reset": MessageLookupByLibrary.simpleMessage("Zurücksetzen"),
      "resetPassword": MessageLookupByLibrary.simpleMessage(
        "Passwort zurücksetzen",
      ),
      "retry": MessageLookupByLibrary.simpleMessage("Erneut versuchen"),
      "save": MessageLookupByLibrary.simpleMessage("Speichern"),
      "saveDraft": MessageLookupByLibrary.simpleMessage("Entwurf speichern"),
      "saySomething": (Object a0) => "Schreibe etwas in ${a0}",
      "search": MessageLookupByLibrary.simpleMessage("Suchen"),
      "searchByNameOrHandle": MessageLookupByLibrary.simpleMessage(
        "Nach Name oder Handle suchen",
      ),
      "searchCommunities": MessageLookupByLibrary.simpleMessage(
        "Communities durchsuchen",
      ),
      "searchGIFs": MessageLookupByLibrary.simpleMessage("GIFs durchsuchen"),
      "searchLanguages": MessageLookupByLibrary.simpleMessage(
        "Sprachen durchsuchen",
      ),
      "searchTrendingTags": MessageLookupByLibrary.simpleMessage(
        "Trendende Tags durchsuchen",
      ),
      "securityAlerts": MessageLookupByLibrary.simpleMessage(
        "Sicherheitswarnungen und Änderungen am Konto",
      ),
      "selectAppLanguage": MessageLookupByLibrary.simpleMessage(
        "Wählen Sie die Sprache für die Benutzeroberfläche der App.",
      ),
      "selectContentLanguages": MessageLookupByLibrary.simpleMessage(
        "Wählen Sie, welche Sprachen Ihre abonnierten Feeds enthalten sollen. Wenn keine ausgewählt werden, werden alle Sprachen angezeigt.",
      ),
      "selectPrimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "Wählen Sie Ihre bevorzugte Sprache für Übersetzungen in Ihrem Feed.",
      ),
      "send": MessageLookupByLibrary.simpleMessage("Senden"),
      "sendConfirmation": MessageLookupByLibrary.simpleMessage(
        "Bestätigung senden",
      ),
      "sendErrorReport": MessageLookupByLibrary.simpleMessage(
        "Fehlerbericht senden",
      ),
      "sendFeedback": MessageLookupByLibrary.simpleMessage("Feedback senden"),
      "sendReport": MessageLookupByLibrary.simpleMessage("Bericht senden"),
      "sendToSupport": MessageLookupByLibrary.simpleMessage(
        "An den Support senden",
      ),
      "serviceStatus": MessageLookupByLibrary.simpleMessage("Dienststatus"),
      "settings": MessageLookupByLibrary.simpleMessage("Einstellungen"),
      "shareAppLog": MessageLookupByLibrary.simpleMessage(
        "Teile das App-Protokoll mit dem Support",
      ),
      "signInToKyron":
          MessageLookupByLibrary.simpleMessage("Bei Kyron anmelden"),
      "signedInAs": MessageLookupByLibrary.simpleMessage("Angemeldet als"),
      "signupFailed": (Object a0) => "Registrierung fehlgeschlagen: ${a0}",
      "stay": MessageLookupByLibrary.simpleMessage("Bleiben"),
      "supportEarlyExplanation": MessageLookupByLibrary.simpleMessage(
        "Kyron ist noch neu, und der schnellste Weg, jemanden zu erreichen, der ein Problem wirklich beheben kann, ist, ein Issue zu eröffnen. Beschreiben Sie, was Sie getan haben und was stattdessen passiert ist.",
      ),
      "supportInboxNotYet": MessageLookupByLibrary.simpleMessage(
        "Es gibt noch keinen In-App-Support-Posteingang, daher verweist dieser Bildschirm auf die Stelle, die tatsächlich überwacht wird, statt auf ein Formular, das ins Leere läuft.",
      ),
      "systemLog": MessageLookupByLibrary.simpleMessage("Systemprotokoll"),
      "tellMissingBroken": MessageLookupByLibrary.simpleMessage(
        "Sag uns, was fehlt oder nicht funktioniert",
      ),
      "terms": MessageLookupByLibrary.simpleMessage("Nutzungsbedingungen"),
      "textVoiceVideoPeopleRooms": MessageLookupByLibrary.simpleMessage(
        "Text, Sprache und Video, die Personen, die sie erstellen, und die Räume, in denen sie sprechen.",
      ),
      "theComposerNoPostButton": MessageLookupByLibrary.simpleMessage(
        "Der Editor hat keinen 'Post'-Button",
      ),
      "theme_dark": MessageLookupByLibrary.simpleMessage("Dunkel"),
      "theme_dark_detail": MessageLookupByLibrary.simpleMessage("Immer dunkel"),
      "theme_dim": MessageLookupByLibrary.simpleMessage("Gedimmt"),
      "theme_dim_detail": MessageLookupByLibrary.simpleMessage(
        "Ein sanfteres Dunkel, blaugrau statt schwarz",
      ),
      "theme_light": MessageLookupByLibrary.simpleMessage("Hell"),
      "theme_light_detail": MessageLookupByLibrary.simpleMessage("Immer hell"),
      "theme_system": MessageLookupByLibrary.simpleMessage("System"),
      "theme_system_detail": MessageLookupByLibrary.simpleMessage(
        "Der Hell-/Dunkel-Einstellung des Telefons folgen",
      ),
      "translate": MessageLookupByLibrary.simpleMessage("Übersetzen"),
      "translationNotBuiltYet": MessageLookupByLibrary.simpleMessage(
        "Die Übersetzungsfunktion ist noch nicht implementiert. Nichts in Ihrem Feed wird heute übersetzt; diese Einstellung wird für später gespeichert.",
      ),
      "translation_description": MessageLookupByLibrary.simpleMessage(
          "Damit änderst du Kyrons eigene Texte, die Teile der Oberfläche, die Flutter selbst zeichnet, Datums- und Zahlenformate sowie die Leserichtung der App bei Sprachen, die von rechts nach links geschrieben werden."),
      "tryAgain": MessageLookupByLibrary.simpleMessage("Erneut versuchen"),
      "ui_about_privacy_policy": MessageLookupByLibrary.simpleMessage(
        "Datenschutzerklärung",
      ),
      "ui_about_terms_of_service": MessageLookupByLibrary.simpleMessage(
        "Nutzungsbedingungen",
      ),
      "ui_account": MessageLookupByLibrary.simpleMessage("Konto"),
      "ui_after": MessageLookupByLibrary.simpleMessage("Nach"),
      "ui_app_device": MessageLookupByLibrary.simpleMessage("App & Gerät"),
      "ui_appeal_hint": MessageLookupByLibrary.simpleMessage(
          "Ich habe den Betrug zitiert, um andere davor zu warnen."),
      "ui_appeal_intro": MessageLookupByLibrary.simpleMessage(
          "Erkläre, warum die Entscheidung deiner Meinung nach falsch war: was der Beitrag bedeuten sollte, was das Team übersehen haben könnte oder warum die Regel nicht passt. Jemand anderes als die Person, die entschieden hat, liest ihn."),
      "ui_appeal_label": MessageLookupByLibrary.simpleMessage("Dein Einspruch"),
      "ui_appeal_rules": MessageLookupByLibrary.simpleMessage(
          "Schreibe mindestens \$count Zeichen. Gegen jede Entscheidung kannst du einmal Einspruch einlegen."),
      "ui_appeal_send":
          MessageLookupByLibrary.simpleMessage("Einspruch senden"),
      "ui_appeal_sent": MessageLookupByLibrary.simpleMessage(
          "Einspruch gesendet. Du bekommst eine Benachrichtigung, sobald entschieden ist."),
      "ui_appeal_title":
          MessageLookupByLibrary.simpleMessage("Einspruch zu Fall \$number"),
      "ui_appearance": MessageLookupByLibrary.simpleMessage("Darstellung"),
      "ui_appearance_detail": MessageLookupByLibrary.simpleMessage(
        "Hell, dunkel oder wie das Telefon eingestellt ist",
      ),
      "ui_before": MessageLookupByLibrary.simpleMessage("Vor"),
      "ui_block_detail": MessageLookupByLibrary.simpleMessage(
        "Keiner von euch wird den anderen auf Kyron sehen, und bestehende Follows zwischen euch werden aufgehoben. Die andere Person wird nicht benachrichtigt.",
      ),
      "ui_carrying": MessageLookupByLibrary.simpleMessage("Trägt"),
      "ui_cchat_about":
          MessageLookupByLibrary.simpleMessage("Wofür er da ist (optional)"),
      "ui_cchat_announcements": MessageLookupByLibrary.simpleMessage(
          "Nur Moderatoren können schreiben"),
      "ui_cchat_announcements_detail": MessageLookupByLibrary.simpleMessage(
          "Für Ankündigungen. Alle in der Community können weiterhin lesen und reagieren."),
      "ui_cchat_attach":
          MessageLookupByLibrary.simpleMessage("Foto oder Umfrage hinzufügen"),
      "ui_cchat_attach_gallery":
          MessageLookupByLibrary.simpleMessage("Fotos und Videos"),
      "ui_cchat_close": MessageLookupByLibrary.simpleMessage("Chat schließen"),
      "ui_cchat_close_detail": MessageLookupByLibrary.simpleMessage(
          "Niemand kann darin mehr lesen oder schreiben. Das kann nicht rückgängig gemacht werden."),
      "ui_cchat_close_title":
          MessageLookupByLibrary.simpleMessage("Diesen Chat schließen?"),
      "ui_cchat_copied": MessageLookupByLibrary.simpleMessage("Kopiert"),
      "ui_cchat_delete_other": MessageLookupByLibrary.simpleMessage(
          "Die Nachricht wird für alle entfernt. Kyron bewahrt eine Kopie zur Überprüfung auf."),
      "ui_cchat_delete_own": MessageLookupByLibrary.simpleMessage(
          "Die Nachricht wird für alle im Chat entfernt."),
      "ui_cchat_edit": MessageLookupByLibrary.simpleMessage("Chat bearbeiten"),
      "ui_cchat_edit_message":
          MessageLookupByLibrary.simpleMessage("Bearbeiten"),
      "ui_cchat_edited": MessageLookupByLibrary.simpleMessage("bearbeitet"),
      "ui_cchat_editing": MessageLookupByLibrary.simpleMessage(
          "Du bearbeitest deine Nachricht"),
      "ui_cchat_failed": MessageLookupByLibrary.simpleMessage(
          "Dieser Chat konnte nicht geöffnet werden."),
      "ui_cchat_heading": MessageLookupByLibrary.simpleMessage("Chats"),
      "ui_cchat_join": MessageLookupByLibrary.simpleMessage("Chat beitreten"),
      "ui_cchat_join_community": MessageLookupByLibrary.simpleMessage(
          "Tritt der Community bei, um ihre Chats zu sehen und mitzumachen."),
      "ui_cchat_joined":
          MessageLookupByLibrary.simpleMessage("\$count beigetreten"),
      "ui_cchat_leave": MessageLookupByLibrary.simpleMessage("Chat verlassen"),
      "ui_cchat_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Du kannst ihn weiterhin lesen, solange du in der Community bist."),
      "ui_cchat_moderators_only": MessageLookupByLibrary.simpleMessage(
          "Nur der Eigentümer und die Moderatoren können hier schreiben."),
      "ui_cchat_mute": MessageLookupByLibrary.simpleMessage("Stummschalten"),
      "ui_cchat_mute_detail": MessageLookupByLibrary.simpleMessage(
          "Keine Benachrichtigungen daraus, und er zählt nicht bei Nachrichten mit."),
      "ui_cchat_name": MessageLookupByLibrary.simpleMessage("Name des Chats"),
      "ui_cchat_new": MessageLookupByLibrary.simpleMessage("Neuer Chat"),
      "ui_cchat_none":
          MessageLookupByLibrary.simpleMessage("Noch keine Chats."),
      "ui_cchat_none_mod": MessageLookupByLibrary.simpleMessage(
          "Noch keine Chats. Eröffne einen für die Community."),
      "ui_cchat_not_encrypted": MessageLookupByLibrary.simpleMessage(
          "Community-Chats sind nicht Ende-zu-Ende-verschlüsselt. Die Moderatoren der Community und Kyron können sie lesen."),
      "ui_cchat_pin": MessageLookupByLibrary.simpleMessage("Oben anheften"),
      "ui_cchat_poll_add":
          MessageLookupByLibrary.simpleMessage("Antwort hinzufügen"),
      "ui_cchat_poll_close":
          MessageLookupByLibrary.simpleMessage("Umfrage beenden"),
      "ui_cchat_poll_closed": MessageLookupByLibrary.simpleMessage("Beendet"),
      "ui_cchat_poll_detail": MessageLookupByLibrary.simpleMessage(
          "Alle sehen, wie viele welche Antwort gewählt haben, aber nie, wer."),
      "ui_cchat_poll_multiple":
          MessageLookupByLibrary.simpleMessage("Mehrere Antworten erlauben"),
      "ui_cchat_poll_new": MessageLookupByLibrary.simpleMessage("Neue Umfrage"),
      "ui_cchat_poll_one":
          MessageLookupByLibrary.simpleMessage("Wähle eine aus"),
      "ui_cchat_poll_option":
          MessageLookupByLibrary.simpleMessage("Antwort \$n"),
      "ui_cchat_poll_preview":
          MessageLookupByLibrary.simpleMessage("Umfrage: \$question"),
      "ui_cchat_poll_question": MessageLookupByLibrary.simpleMessage("Frage"),
      "ui_cchat_poll_repeated": MessageLookupByLibrary.simpleMessage(
          "Jede Antwort darf nur einmal in einer Umfrage stehen."),
      "ui_cchat_poll_several":
          MessageLookupByLibrary.simpleMessage("Wähle eine oder mehrere aus"),
      "ui_cchat_poll_voters":
          MessageLookupByLibrary.simpleMessage("\$count haben geantwortet"),
      "ui_cchat_search":
          MessageLookupByLibrary.simpleMessage("Diesen Chat durchsuchen"),
      "ui_cchat_search_hint":
          MessageLookupByLibrary.simpleMessage("Diesen Chat durchsuchen"),
      "ui_cchat_search_none":
          MessageLookupByLibrary.simpleMessage("Nichts gefunden."),
      "ui_cchat_shut": MessageLookupByLibrary.simpleMessage(
          "Du kannst diesen Chat nicht mehr sehen."),
      "ui_cchat_slow": MessageLookupByLibrary.simpleMessage("Langsamer Modus"),
      "ui_cchat_slow_detail": MessageLookupByLibrary.simpleMessage(
          "Wie lange man zwischen Nachrichten warten muss. Gilt nicht für Moderatoren."),
      "ui_cchat_slow_hour": MessageLookupByLibrary.simpleMessage("1 Stunde"),
      "ui_cchat_slow_minutes":
          MessageLookupByLibrary.simpleMessage("\$n Minuten"),
      "ui_cchat_slow_mode": MessageLookupByLibrary.simpleMessage(
          "Langsamer Modus: eine Nachricht alle \$seconds Sekunden"),
      "ui_cchat_slow_off": MessageLookupByLibrary.simpleMessage("Aus"),
      "ui_cchat_slow_seconds":
          MessageLookupByLibrary.simpleMessage("\$n Sekunden"),
      "ui_cchat_spectator": MessageLookupByLibrary.simpleMessage(
          "Du kannst als Zuschauer lesen und reagieren. Tritt bei, um zu schreiben."),
      "ui_cchat_too_far": MessageLookupByLibrary.simpleMessage(
          "Diese Nachricht liegt zu weit zurück, um sie anzuzeigen."),
      "ui_cchat_too_large": MessageLookupByLibrary.simpleMessage(
          "Etwas, das du ausgewählt hast, ist zu groß zum Senden und wurde weggelassen."),
      "ui_cchat_unmute":
          MessageLookupByLibrary.simpleMessage("Stummschaltung aufheben"),
      "ui_cchat_unpin":
          MessageLookupByLibrary.simpleMessage("Nicht mehr anheften"),
      "ui_cchat_voice":
          MessageLookupByLibrary.simpleMessage("Sprachnachricht aufnehmen"),
      "ui_cchat_you": MessageLookupByLibrary.simpleMessage("Du"),
      "ui_communities": MessageLookupByLibrary.simpleMessage("Communitys"),
      "ui_communities_screen_what_is_it_for_optional_39b687":
          MessageLookupByLibrary.simpleMessage("Wofür ist es? (optional)"),
      "ui_community_posts": MessageLookupByLibrary.simpleMessage("Beiträge:"),
      "ui_content_display": MessageLookupByLibrary.simpleMessage(
        "Inhalt & Darstellung",
      ),
      "ui_could_not_load_feed": MessageLookupByLibrary.simpleMessage(
        "Dein Feed konnte nicht geladen werden.",
      ),
      "ui_could_not_load_liked_posts": MessageLookupByLibrary.simpleMessage(
        "Deine gelikten Beiträge konnten nicht geladen werden.",
      ),
      "ui_could_not_load_profile": MessageLookupByLibrary.simpleMessage(
        "Dein Profil konnte nicht geladen werden",
      ),
      "ui_could_not_load_saved_posts": MessageLookupByLibrary.simpleMessage(
        "Deine gespeicherten Beiträge konnten nicht geladen werden.",
      ),
      "ui_decentralized_id":
          MessageLookupByLibrary.simpleMessage("Dezentrale ID"),
      "ui_diagnostics": MessageLookupByLibrary.simpleMessage("Diagnose"),
      "ui_dm_groups": MessageLookupByLibrary.simpleMessage("Gruppen"),
      "ui_dm_groups_none":
          MessageLookupByLibrary.simpleMessage("Keine Gruppen"),
      "ui_dm_groups_none_detail": MessageLookupByLibrary.simpleMessage(
          "Gruppen, in denen du bist, und Community-Chats, denen du beitrittst, stehen hier."),
      "ui_dm_pin_limit": MessageLookupByLibrary.simpleMessage(
          "Du kannst bis zu \$count Chats anheften. Löse zuerst einen."),
      "ui_dm_pinned": MessageLookupByLibrary.simpleMessage("Angeheftet"),
      "ui_drawer_liked": MessageLookupByLibrary.simpleMessage("Gefällt mir"),
      "ui_drawer_saved": MessageLookupByLibrary.simpleMessage("Gespeichert"),
      "ui_feed_empty":
          MessageLookupByLibrary.simpleMessage("Hier ist noch nichts"),
      "ui_feed_following_detail": MessageLookupByLibrary.simpleMessage(
        "Folge ein paar Konten, dann erscheinen deren Beiträge hier.",
      ),
      "ui_feed_following_empty": MessageLookupByLibrary.simpleMessage(
        "Nichts von den Personen, denen du folgst",
      ),
      "ui_feed_for_you_detail": MessageLookupByLibrary.simpleMessage(
        "Beiträge erscheinen hier, sobald Leute sie schreiben.",
      ),
      "ui_feed_signal_fading":
          MessageLookupByLibrary.simpleMessage("Lässt nach"),
      "ui_feed_signal_less":
          MessageLookupByLibrary.simpleMessage("Kein Interesse"),
      "ui_feed_signal_more":
          MessageLookupByLibrary.simpleMessage("Mehr wie diesen anzeigen"),
      "ui_feed_signal_removed":
          MessageLookupByLibrary.simpleMessage("Entfernt"),
      "ui_feed_signals":
          MessageLookupByLibrary.simpleMessage("Deine Feed-Signale"),
      "ui_feed_signals_empty": MessageLookupByLibrary.simpleMessage(
          "Tippe bei einem Beitrag auf „Mehr Beiträge wie diesen anzeigen“ oder „Kein Interesse daran“, dann erscheint er hier."),
      "ui_feed_signals_empty_title":
          MessageLookupByLibrary.simpleMessage("Noch nichts hier"),
      "ui_feed_signals_help": MessageLookupByLibrary.simpleMessage(
          "Was „Mehr anzeigen“ und „Kein Interesse“ deinen Feeds sagen"),
      "ui_feed_signals_intro": MessageLookupByLibrary.simpleMessage(
          "Sie prägen Startseite und Entdecken, vor allem danach, worum es in einem Beitrag ging. Jedes wird jeden Monat halb so stark und zählt nach sechs nicht mehr. Entferne eines, um es sofort zu beenden."),
      "ui_feed_videos_detail": MessageLookupByLibrary.simpleMessage(
        "Beiträge mit einem Clip werden hier angezeigt.",
      ),
      "ui_feed_videos_empty": MessageLookupByLibrary.simpleMessage(
        "Noch keine Videos",
      ),
      "ui_feedback": MessageLookupByLibrary.simpleMessage("Feedback"),
      "ui_find_people_on_kyron": MessageLookupByLibrary.simpleMessage(
        "Personen auf Kyron finden",
      ),
      "ui_from_account":
          MessageLookupByLibrary.simpleMessage("Von einem Konto"),
      "ui_group_add":
          MessageLookupByLibrary.simpleMessage("Personen hinzufügen"),
      "ui_group_add_action": MessageLookupByLibrary.simpleMessage("Hinzufügen"),
      "ui_group_add_name":
          MessageLookupByLibrary.simpleMessage("Gruppennamen hinzufügen"),
      "ui_group_dismiss": MessageLookupByLibrary.simpleMessage("Ablehnen"),
      "ui_group_e2ee": MessageLookupByLibrary.simpleMessage(
          "Nachrichten in dieser Gruppe sind Ende-zu-Ende-verschlüsselt, wie jede andere Unterhaltung."),
      "ui_group_event_added": MessageLookupByLibrary.simpleMessage(
          "\$actor hat \$users hinzugefügt"),
      "ui_group_event_admin": MessageLookupByLibrary.simpleMessage(
          "\$actor hat \$users zum Admin gemacht"),
      "ui_group_event_created": MessageLookupByLibrary.simpleMessage(
          "\$actor hat die Gruppe erstellt"),
      "ui_group_event_join_member": MessageLookupByLibrary.simpleMessage(
          "\$actor lässt neue Personen als Mitglieder beitreten"),
      "ui_group_event_join_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor lässt neue Personen als Zuschauer beitreten"),
      "ui_group_event_left": MessageLookupByLibrary.simpleMessage(
          "\$actor hat die Gruppe verlassen"),
      "ui_group_event_member": MessageLookupByLibrary.simpleMessage(
          "\$actor hat \$users zum Mitglied gemacht"),
      "ui_group_event_owner": MessageLookupByLibrary.simpleMessage(
          "\$actor hat \$users zum Inhaber gemacht"),
      "ui_group_event_removed":
          MessageLookupByLibrary.simpleMessage("\$actor hat \$users entfernt"),
      "ui_group_event_renamed": MessageLookupByLibrary.simpleMessage(
          "\$actor hat die Gruppe in \$title umbenannt"),
      "ui_group_event_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor hat \$users zum Zuschauer gemacht"),
      "ui_group_full": MessageLookupByLibrary.simpleMessage(
          "Eine Gruppe kann höchstens \$count Personen haben."),
      "ui_group_hand_raised": MessageLookupByLibrary.simpleMessage(
          "Hand gehoben. Die Admins wurden benachrichtigt."),
      "ui_group_hands":
          MessageLookupByLibrary.simpleMessage("\$count möchten schreiben"),
      "ui_group_hands_heading":
          MessageLookupByLibrary.simpleMessage("Möchten schreiben"),
      "ui_group_join_spectators": MessageLookupByLibrary.simpleMessage(
          "Später hinzugefügte Personen treten als Zuschauer bei"),
      "ui_group_leave":
          MessageLookupByLibrary.simpleMessage("Gruppe verlassen"),
      "ui_group_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Sie verschwindet aus deiner Liste, und du siehst nicht, was danach geschrieben wird. Jemand müsste dich wieder hinzufügen."),
      "ui_group_leave_title":
          MessageLookupByLibrary.simpleMessage("Diese Gruppe verlassen?"),
      "ui_group_let_write":
          MessageLookupByLibrary.simpleMessage("Schreiben erlauben"),
      "ui_group_lower_hand":
          MessageLookupByLibrary.simpleMessage("Hand senken"),
      "ui_group_make_admin":
          MessageLookupByLibrary.simpleMessage("Zum Admin machen"),
      "ui_group_make_owner":
          MessageLookupByLibrary.simpleMessage("Zum Inhaber machen"),
      "ui_group_make_spectator":
          MessageLookupByLibrary.simpleMessage("Zum Zuschauer machen"),
      "ui_group_member_count":
          MessageLookupByLibrary.simpleMessage("\$count Mitglieder"),
      "ui_group_members": MessageLookupByLibrary.simpleMessage("Mitglieder"),
      "ui_group_name": MessageLookupByLibrary.simpleMessage("Gruppenname"),
      "ui_group_name_first": MessageLookupByLibrary.simpleMessage(
          "Gib der Gruppe zuerst einen Namen."),
      "ui_group_new":
          MessageLookupByLibrary.simpleMessage("Gruppenchat erstellen"),
      "ui_group_owner_detail": MessageLookupByLibrary.simpleMessage(
          "Es gibt einen Inhaber. Du bleibst Admin."),
      "ui_group_owner_title":
          MessageLookupByLibrary.simpleMessage("\$name zum Inhaber machen?"),
      "ui_group_raise_hand": MessageLookupByLibrary.simpleMessage("Hand heben"),
      "ui_group_remove":
          MessageLookupByLibrary.simpleMessage("Aus der Gruppe entfernen"),
      "ui_group_remove_admin":
          MessageLookupByLibrary.simpleMessage("Als Admin entfernen"),
      "ui_group_removed": MessageLookupByLibrary.simpleMessage(
          "Du bist nicht mehr in dieser Gruppe."),
      "ui_group_rename": MessageLookupByLibrary.simpleMessage("Umbenennen"),
      "ui_group_role_admin":
          MessageLookupByLibrary.simpleMessage("Administrator"),
      "ui_group_role_member": MessageLookupByLibrary.simpleMessage("Mitglied"),
      "ui_group_role_spectator":
          MessageLookupByLibrary.simpleMessage("Zuschauer"),
      "ui_group_spectator_note": MessageLookupByLibrary.simpleMessage(
          "Als Zuschauer kannst du hier lesen und reagieren."),
      "ui_group_spectators_detail": MessageLookupByLibrary.simpleMessage(
          "Zuschauer können lesen, reagieren und die Hand heben, um schreiben zu dürfen."),
      "ui_group_suggested": MessageLookupByLibrary.simpleMessage("Vorschläge"),
      "ui_group_view_profile":
          MessageLookupByLibrary.simpleMessage("Profil ansehen"),
      "ui_group_you": MessageLookupByLibrary.simpleMessage("du"),
      "ui_group_you_spectate":
          MessageLookupByLibrary.simpleMessage("Du bist Zuschauer"),
      "ui_help": MessageLookupByLibrary.simpleMessage("Hilfe"),
      "ui_interest_noted": MessageLookupByLibrary.simpleMessage(
        "Vermerkt. Das hilft dabei, was dir angezeigt wird.",
      ),
      "ui_join": MessageLookupByLibrary.simpleMessage("Beitreten"),
      "ui_joined": MessageLookupByLibrary.simpleMessage("Beigetreten"),
      "ui_language": MessageLookupByLibrary.simpleMessage("Sprache"),
      "ui_language_detail":
          MessageLookupByLibrary.simpleMessage("Wähle deine Sprache"),
      "ui_legal": MessageLookupByLibrary.simpleMessage("Rechtliches"),
      "ui_like": MessageLookupByLibrary.simpleMessage("Gefällt mir"),
      "ui_liked_posts":
          MessageLookupByLibrary.simpleMessage("Gelikte Beiträge"),
      "ui_liked_posts_detail": MessageLookupByLibrary.simpleMessage(
        "Beiträge, die dir gefallen, erscheinen hier, neueste zuerst.",
      ),
      "ui_link_copied": MessageLookupByLibrary.simpleMessage("Link kopiert"),
      "ui_mute_detail": MessageLookupByLibrary.simpleMessage(
        "Du wirst ihre Beiträge nicht mehr sehen. Sie werden nicht benachrichtigt.",
      ),
      "ui_no_likes_yet":
          MessageLookupByLibrary.simpleMessage("Noch keine Likes"),
      "ui_no_posts_match_filters": MessageLookupByLibrary.simpleMessage(
        "Keine Beiträge entsprechen diesen Filtern.",
      ),
      "ui_nothing_saved_yet": MessageLookupByLibrary.simpleMessage(
        "Noch nichts gespeichert",
      ),
      "ui_notif_account_update":
          MessageLookupByLibrary.simpleMessage("Dein Konto wurde aktualisiert"),
      "ui_notif_appeal_accepted": MessageLookupByLibrary.simpleMessage(
          "Dein Einspruch zu Fall \$number wurde angenommen"),
      "ui_notif_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "Wir haben deinen Einspruch zu Fall \$number erneut geprüft, und die Entscheidung bleibt bestehen"),
      "ui_notif_banned": MessageLookupByLibrary.simpleMessage(
          "Dein Konto wurde dauerhaft gesperrt"),
      "ui_notif_case":
          MessageLookupByLibrary.simpleMessage("Fall \$number · \$rule"),
      "ui_notif_followed":
          MessageLookupByLibrary.simpleMessage("folgt dir jetzt"),
      "ui_notif_liked":
          MessageLookupByLibrary.simpleMessage("gefällt dein Beitrag"),
      "ui_notif_mentioned":
          MessageLookupByLibrary.simpleMessage("hat dich erwähnt"),
      "ui_notif_no_mentions":
          MessageLookupByLibrary.simpleMessage("Noch keine Erwähnungen"),
      "ui_notif_no_mentions_detail": MessageLookupByLibrary.simpleMessage(
          "Wenn jemand deinen @Namen in einem Beitrag oder einer Antwort schreibt, erscheint das hier."),
      "ui_notif_older": MessageLookupByLibrary.simpleMessage("Älter"),
      "ui_notif_removed_message": MessageLookupByLibrary.simpleMessage(
          "Deine Nachricht in einem Community-Chat wurde entfernt"),
      "ui_notif_removed_other": MessageLookupByLibrary.simpleMessage(
          "Etwas, das du gepostet hast, wurde entfernt"),
      "ui_notif_removed_post":
          MessageLookupByLibrary.simpleMessage("Dein Beitrag wurde entfernt"),
      "ui_notif_removed_reply":
          MessageLookupByLibrary.simpleMessage("Deine Antwort wurde entfernt"),
      "ui_notif_replied": MessageLookupByLibrary.simpleMessage(
          "hat auf deinen Beitrag geantwortet"),
      "ui_notif_report_actioned": MessageLookupByLibrary.simpleMessage(
          "Wir haben wegen etwas, das du gemeldet hast, Maßnahmen ergriffen. Danke, dass du es uns gesagt hast."),
      "ui_notif_report_dismissed": MessageLookupByLibrary.simpleMessage(
          "Wir haben uns etwas angesehen, das du gemeldet hast, und keinen Verstoß gegen unsere Regeln festgestellt."),
      "ui_notif_reported_for":
          MessageLookupByLibrary.simpleMessage("Gemeldet wegen: \$reason"),
      "ui_notif_reposted":
          MessageLookupByLibrary.simpleMessage("hat deinen Beitrag geteilt"),
      "ui_notif_reversed": MessageLookupByLibrary.simpleMessage(
          "Wir haben Fall \$number rückgängig gemacht"),
      "ui_notif_suspended": MessageLookupByLibrary.simpleMessage(
          "Dein Konto ist vorübergehend gesperrt"),
      "ui_notif_suspended_until": MessageLookupByLibrary.simpleMessage(
          "Dein Konto ist bis \$date gesperrt"),
      "ui_notif_tab_all": MessageLookupByLibrary.simpleMessage("Alle"),
      "ui_notif_tab_follows": MessageLookupByLibrary.simpleMessage("Follower"),
      "ui_notif_tab_likes": MessageLookupByLibrary.simpleMessage("Likes"),
      "ui_notif_tab_mentions":
          MessageLookupByLibrary.simpleMessage("Erwähnungen"),
      "ui_notif_tab_replies": MessageLookupByLibrary.simpleMessage("Antworten"),
      "ui_notif_this_week": MessageLookupByLibrary.simpleMessage("Diese Woche"),
      "ui_notif_today": MessageLookupByLibrary.simpleMessage("Heute"),
      "ui_notif_warned": MessageLookupByLibrary.simpleMessage(
          "Dein Konto hat eine Verwarnung"),
      "ui_notif_yesterday": MessageLookupByLibrary.simpleMessage("Gestern"),
      "ui_onboard_step3_screen_finish_5c0ad8":
          MessageLookupByLibrary.simpleMessage(
        "Fertig",
      ),
      "ui_onboard_step3_screen_skip_7b13d8":
          MessageLookupByLibrary.simpleMessage(
        "Überspringen",
      ),
      "ui_once_already":
          MessageLookupByLibrary.simpleMessage("Das wurde bereits geöffnet."),
      "ui_once_expired": MessageLookupByLibrary.simpleMessage("Abgelaufen"),
      "ui_once_failed": MessageLookupByLibrary.simpleMessage(
          "Das konnte nicht geöffnet werden."),
      "ui_once_hint": MessageLookupByLibrary.simpleMessage(
          "Lässt sich einmal öffnen und wird dann von Kyron gelöscht."),
      "ui_once_label": MessageLookupByLibrary.simpleMessage("Einmal ansehen"),
      "ui_once_opened": MessageLookupByLibrary.simpleMessage("Geöffnet"),
      "ui_once_opened_by": MessageLookupByLibrary.simpleMessage(
          "Geöffnet von \$count von \$total"),
      "ui_once_own": MessageLookupByLibrary.simpleMessage(
          "Nur die Personen, an die du das gesendet hast, können es öffnen, einmal."),
      "ui_once_send":
          MessageLookupByLibrary.simpleMessage("Zum einmaligen Ansehen senden"),
      "ui_once_tap": MessageLookupByLibrary.simpleMessage("Zum Ansehen tippen"),
      "ui_pause": MessageLookupByLibrary.simpleMessage("Pause"),
      "ui_play": MessageLookupByLibrary.simpleMessage("Abspielen"),
      "ui_post_delete_detail": MessageLookupByLibrary.simpleMessage(
        "Er wird aus deinem Profil und aus den Feeds aller anderen entfernt. Auch Antworten darauf werden entfernt.",
      ),
      "ui_post_deleted":
          MessageLookupByLibrary.simpleMessage("Beitrag gelöscht"),
      "ui_post_hidden": MessageLookupByLibrary.simpleMessage(
        "Beitrag ausgeblendet",
      ),
      "ui_post_text_copied": MessageLookupByLibrary.simpleMessage(
        "Beitragstext kopiert",
      ),
      "ui_posted_between": MessageLookupByLibrary.simpleMessage(
        "Veröffentlicht zwischen",
      ),
      "ui_posts_hidden": MessageLookupByLibrary.simpleMessage(
        "Ausgeblendet. Wir zeigen dir künftig weniger davon.",
      ),
      "ui_preferences": MessageLookupByLibrary.simpleMessage("Einstellungen"),
      "ui_privacy": MessageLookupByLibrary.simpleMessage("Datenschutz"),
      "ui_report_add": MessageLookupByLibrary.simpleMessage(
          "Möchtest du etwas ergänzen? (optional)"),
      "ui_report_follow_up": MessageLookupByLibrary.simpleMessage(
          "Du bekommst eine Benachrichtigung, wenn das Team entschieden hat, und kannst es unter „Deine Meldungen“ verfolgen."),
      "ui_report_mute_block": MessageLookupByLibrary.simpleMessage(
          "Wenn du sie auch nicht mehr sehen möchtest, kannst du sie im selben Menü stummschalten oder blockieren."),
      "ui_report_once": MessageLookupByLibrary.simpleMessage(
          "Dieselbe Sache zweimal zu melden, verleiht ihr kein größeres Gewicht: Wir behalten eine Meldung pro Person."),
      "ui_report_private": MessageLookupByLibrary.simpleMessage(
          "Deine Meldung wird nicht mit der Person geteilt. Wir bewahren eine Kopie des Gemeldeten auf, damit es auch nach dem Löschen noch geprüft werden kann."),
      "ui_report_received": MessageLookupByLibrary.simpleMessage(
          "Deine Meldung ist eingegangen und wartet auf Prüfung. Wir sagen der Person nicht, wer sie gemeldet hat."),
      "ui_report_see_reports":
          MessageLookupByLibrary.simpleMessage("Deine Meldungen ansehen"),
      "ui_report_tell_us":
          MessageLookupByLibrary.simpleMessage("Sag uns, was nicht stimmt"),
      "ui_report_thanks":
          MessageLookupByLibrary.simpleMessage("Danke für deinen Hinweis"),
      "ui_report_what_account":
          MessageLookupByLibrary.simpleMessage("Was stimmt mit \$name nicht?"),
      "ui_report_what_message": MessageLookupByLibrary.simpleMessage(
          "Was stimmt mit dieser Nachricht nicht?"),
      "ui_report_what_post": MessageLookupByLibrary.simpleMessage(
          "Was stimmt mit diesem Beitrag nicht?"),
      "ui_report_what_reply": MessageLookupByLibrary.simpleMessage(
          "Was stimmt mit dieser Antwort nicht?"),
      "ui_reports_a_message": MessageLookupByLibrary.simpleMessage(
          "Eine Nachricht in einem Community-Chat"),
      "ui_reports_a_post": MessageLookupByLibrary.simpleMessage("Ein Beitrag"),
      "ui_reports_a_reply":
          MessageLookupByLibrary.simpleMessage("Eine Antwort"),
      "ui_reports_actioned":
          MessageLookupByLibrary.simpleMessage("Maßnahme ergriffen"),
      "ui_reports_an_account":
          MessageLookupByLibrary.simpleMessage("Ein Konto"),
      "ui_reports_decided_on":
          MessageLookupByLibrary.simpleMessage("Entschieden am \$date"),
      "ui_reports_dismissed":
          MessageLookupByLibrary.simpleMessage("Kein Regelverstoß"),
      "ui_reports_failed": MessageLookupByLibrary.simpleMessage(
          "Deine Meldungen konnten nicht geladen werden"),
      "ui_reports_intro": MessageLookupByLibrary.simpleMessage(
          "Was du in den letzten 90 Tagen gemeldet hast und was daraus wurde. Du bekommst eine Benachrichtigung, wenn das Team entscheidet. Niemand, den du meldest, erfährt, wer ihn gemeldet hat."),
      "ui_reports_none":
          MessageLookupByLibrary.simpleMessage("Nichts gemeldet"),
      "ui_reports_none_detail": MessageLookupByLibrary.simpleMessage(
          "Wenn du einen Beitrag, eine Antwort, eine Nachricht oder ein Konto meldest, steht es hier, zusammen mit dem, was daraus wurde."),
      "ui_reports_pending": MessageLookupByLibrary.simpleMessage("In Prüfung"),
      "ui_reports_sent_on":
          MessageLookupByLibrary.simpleMessage("Gemeldet am \$date"),
      "ui_reports_settings_help": MessageLookupByLibrary.simpleMessage(
          "Was du gemeldet hast und was daraus wurde"),
      "ui_reports_title":
          MessageLookupByLibrary.simpleMessage("Deine Meldungen"),
      "ui_rule_child_safety":
          MessageLookupByLibrary.simpleMessage("Kinderschutz"),
      "ui_rule_detail_child_safety": MessageLookupByLibrary.simpleMessage(
          "Alles, was Minderjährige gefährdet oder sexualisiert."),
      "ui_rule_detail_harassment": MessageLookupByLibrary.simpleMessage(
          "Gezielte Beleidigungen, Drohungen oder unerwünschter Kontakt."),
      "ui_rule_detail_hate": MessageLookupByLibrary.simpleMessage(
          "Angriffe auf Menschen dafür, wer sie sind."),
      "ui_rule_detail_illegal_goods": MessageLookupByLibrary.simpleMessage(
          "Verkauf von oder Werbung für Rechtswidriges."),
      "ui_rule_detail_impersonation": MessageLookupByLibrary.simpleMessage(
          "Sich als jemand anderes ausgeben."),
      "ui_rule_detail_intellectual_property":
          MessageLookupByLibrary.simpleMessage(
              "Nutzt dein Werk oder deine Marke ohne Erlaubnis."),
      "ui_rule_detail_misinformation": MessageLookupByLibrary.simpleMessage(
          "Irreführende Behauptungen über Gesundheit, Wahlen oder Ereignisse."),
      "ui_rule_detail_self_harm": MessageLookupByLibrary.simpleMessage(
          "Selbstverletzung fördern oder darstellen."),
      "ui_rule_detail_sexual_content": MessageLookupByLibrary.simpleMessage(
          "Sexuelle Inhalte ohne Vorwarnung."),
      "ui_rule_detail_something_else": MessageLookupByLibrary.simpleMessage(
          "Nichts davon. Sag uns, was nicht stimmt."),
      "ui_rule_detail_spam": MessageLookupByLibrary.simpleMessage(
          "Wiederholte, irreführende oder unerwünschte Werbung."),
      "ui_rule_detail_violence": MessageLookupByLibrary.simpleMessage(
          "Gewalt androhen, verherrlichen oder dazu aufrufen."),
      "ui_rule_harassment":
          MessageLookupByLibrary.simpleMessage("Belästigung oder Mobbing"),
      "ui_rule_hate": MessageLookupByLibrary.simpleMessage("Hassrede"),
      "ui_rule_illegal_goods": MessageLookupByLibrary.simpleMessage(
          "Illegale Waren oder Dienstleistungen"),
      "ui_rule_impersonation": MessageLookupByLibrary.simpleMessage(
          "Sich als jemand anderes ausgeben"),
      "ui_rule_intellectual_property":
          MessageLookupByLibrary.simpleMessage("Geistiges Eigentum"),
      "ui_rule_misinformation":
          MessageLookupByLibrary.simpleMessage("Falschinformationen"),
      "ui_rule_self_harm":
          MessageLookupByLibrary.simpleMessage("Suizid oder Selbstverletzung"),
      "ui_rule_sexual_content":
          MessageLookupByLibrary.simpleMessage("Inhalte für Erwachsene"),
      "ui_rule_something_else":
          MessageLookupByLibrary.simpleMessage("Etwas anderes"),
      "ui_rule_spam": MessageLookupByLibrary.simpleMessage("Spam"),
      "ui_rule_violence":
          MessageLookupByLibrary.simpleMessage("Gewalt oder Drohungen"),
      "ui_saved_posts": MessageLookupByLibrary.simpleMessage(
        "Gespeicherte Beiträge",
      ),
      "ui_saved_posts_detail": MessageLookupByLibrary.simpleMessage(
        "Tippe das Archiv-Symbol bei einem Beitrag an, um ihn hier zu speichern. Nur du kannst sehen, was du speicherst.",
      ),
      "ui_search_by_handle_or_display_name":
          MessageLookupByLibrary.simpleMessage(
        "Nach Handle oder Anzeigename suchen.",
      ),
      "ui_search_clear": MessageLookupByLibrary.simpleMessage("Löschen"),
      "ui_search_everything_posted": MessageLookupByLibrary.simpleMessage(
        "Alle geposteten Inhalte durchsuchen",
      ),
      "ui_search_filters": MessageLookupByLibrary.simpleMessage("Filter"),
      "ui_search_people":
          MessageLookupByLibrary.simpleMessage("Personen suchen"),
      "ui_search_posts": MessageLookupByLibrary.simpleMessage(
        "Beiträge durchsuchen",
      ),
      "ui_settings": MessageLookupByLibrary.simpleMessage("Einstellungen"),
      "ui_settings_app_device":
          MessageLookupByLibrary.simpleMessage("App & Gerät"),
      "ui_settings_content_display": MessageLookupByLibrary.simpleMessage(
        "Inhalt & Darstellung",
      ),
      "ui_settings_data_saver": MessageLookupByLibrary.simpleMessage(
        "Datensparmodus",
      ),
      "ui_settings_feedback_detail": MessageLookupByLibrary.simpleMessage(
        "Sag uns, was du denkst",
      ),
      "ui_settings_help_articles": MessageLookupByLibrary.simpleMessage(
        "Hilfartikel durchsuchen",
      ),
      "ui_settings_language_detail": MessageLookupByLibrary.simpleMessage(
        "Wähle deine Sprache",
      ),
      "ui_settings_muted_blocked": MessageLookupByLibrary.simpleMessage(
        "Personen, die du stummgeschaltet oder blockiert hast",
      ),
      "ui_settings_notifications_detail": MessageLookupByLibrary.simpleMessage(
        "Benachrichtigungseinstellungen",
      ),
      "ui_settings_profile_contact": MessageLookupByLibrary.simpleMessage(
        "Dein Profil und Kontaktinformationen",
      ),
      "ui_settings_screen_you_will_need_to_sign_in_again_to_get_back_to_yo_3dc001":
          MessageLookupByLibrary.simpleMessage(
        "Sie müssen sich erneut anmelden, um zu Ihrem Konto zurückzukehren.",
      ),
      "ui_settings_security": MessageLookupByLibrary.simpleMessage(
        "Sicherheitseinstellungen",
      ),
      "ui_settings_subscreens_confirm_password_41d040":
          MessageLookupByLibrary.simpleMessage("Passwort bestätigen"),
      "ui_settings_subscreens_in_one_line_06bdaf":
          MessageLookupByLibrary.simpleMessage("In einer Zeile"),
      "ui_settings_subscreens_new_email_address_dab96e":
          MessageLookupByLibrary.simpleMessage("Neue E-Mail-Adresse"),
      "ui_settings_subscreens_new_password_88c1bf":
          MessageLookupByLibrary.simpleMessage("Neues Passwort"),
      "ui_settings_subscreens_what_happened_977dd8":
          MessageLookupByLibrary.simpleMessage("Was ist passiert"),
      "ui_settings_team_help": MessageLookupByLibrary.simpleMessage(
        "Hilfe von unserem Team erhalten",
      ),
      "ui_share": MessageLookupByLibrary.simpleMessage("Teilen"),
      "ui_share_quote": MessageLookupByLibrary.simpleMessage("Zitieren"),
      "ui_share_send_message":
          MessageLookupByLibrary.simpleMessage("In einer Nachricht senden"),
      "ui_share_send_message_detail":
          MessageLookupByLibrary.simpleMessage("An Leute auf Kyron"),
      "ui_share_this_post": MessageLookupByLibrary.simpleMessage(
        "Diesen Beitrag teilen",
      ),
      "ui_standing_about":
          MessageLookupByLibrary.simpleMessage("Worum es ging"),
      "ui_standing_account_banned": MessageLookupByLibrary.simpleMessage(
          "Dein Konto ist dauerhaft gesperrt"),
      "ui_standing_answer":
          MessageLookupByLibrary.simpleMessage("Die Antwort, am \$date:"),
      "ui_standing_appeal": MessageLookupByLibrary.simpleMessage("Einspruch"),
      "ui_standing_appeal_button": MessageLookupByLibrary.simpleMessage(
          "Einspruch gegen diese Entscheidung einlegen"),
      "ui_standing_appeal_closed": MessageLookupByLibrary.simpleMessage(
          "Gegen diese Entscheidung ist kein Einspruch mehr möglich. Wenn etwas nicht stimmt, wende dich an den Support."),
      "ui_standing_appeal_open":
          MessageLookupByLibrary.simpleMessage("Einspruch wird geprüft"),
      "ui_standing_appeal_overturned":
          MessageLookupByLibrary.simpleMessage("Einspruch angenommen"),
      "ui_standing_appeal_pending": MessageLookupByLibrary.simpleMessage(
          "Jemand anderes im Team sieht es sich noch einmal an. Du bekommst eine Benachrichtigung, sobald entschieden ist."),
      "ui_standing_appeal_until": MessageLookupByLibrary.simpleMessage(
          "Wenn du das für einen Fehler hältst, kannst du bis \$date um eine erneute Prüfung bitten. Jemand anderes im Team entscheidet."),
      "ui_standing_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "Einspruch eingelegt: Die Entscheidung bleibt bestehen"),
      "ui_standing_ban_case": MessageLookupByLibrary.simpleMessage(
          "Fall \$number. Regel: \$rule. Das Team schrieb:"),
      "ui_standing_ban_note": MessageLookupByLibrary.simpleMessage(
          "Das Löschen deines Kontos hebt eine Sperre nicht auf: Ein neues Konto mit derselben E-Mail-Adresse ist ebenfalls gesperrt."),
      "ui_standing_banned":
          MessageLookupByLibrary.simpleMessage("Dauerhaft gesperrt"),
      "ui_standing_banned_detail": MessageLookupByLibrary.simpleMessage(
          "Nur diese Seite, Einsprüche, der Support und das Löschen deines Kontos funktionieren noch."),
      "ui_standing_can_appeal":
          MessageLookupByLibrary.simpleMessage("Einspruch möglich"),
      "ui_standing_case": MessageLookupByLibrary.simpleMessage("Fall \$number"),
      "ui_standing_decided":
          MessageLookupByLibrary.simpleMessage("Entschieden am \$date"),
      "ui_standing_decisions": MessageLookupByLibrary.simpleMessage(
          "Entscheidungen zu deinem Konto"),
      "ui_standing_delete_account":
          MessageLookupByLibrary.simpleMessage("Konto löschen"),
      "ui_standing_details":
          MessageLookupByLibrary.simpleMessage("Details ansehen"),
      "ui_standing_details_appeal": MessageLookupByLibrary.simpleMessage(
          "Details ansehen und Einspruch einlegen"),
      "ui_standing_ends":
          MessageLookupByLibrary.simpleMessage("Endet am \$date"),
      "ui_standing_good": MessageLookupByLibrary.simpleMessage(
          "Dein Konto ist in gutem Zustand"),
      "ui_standing_good_detail":
          MessageLookupByLibrary.simpleMessage("Nichts schränkt es ein."),
      "ui_standing_load_failed": MessageLookupByLibrary.simpleMessage(
          "Kontostatus konnte nicht geladen werden"),
      "ui_standing_message_removed":
          MessageLookupByLibrary.simpleMessage("Nachricht entfernt"),
      "ui_standing_nothing_decided": MessageLookupByLibrary.simpleMessage(
          "Zu deinem Konto wurde nichts entschieden. Wenn das Team jemals etwas von dir entfernt oder dein Konto einschränkt, steht es hier mit dem Grund, und du kannst Einspruch einlegen."),
      "ui_standing_nothing_to_appeal": MessageLookupByLibrary.simpleMessage(
          "Nichts anzufechten: Die Entscheidung wurde aufgehoben."),
      "ui_standing_post_removed":
          MessageLookupByLibrary.simpleMessage("Beitrag entfernt"),
      "ui_standing_pull_to_check": MessageLookupByLibrary.simpleMessage(
          "Zum erneuten Prüfen nach unten ziehen."),
      "ui_standing_read_rules":
          MessageLookupByLibrary.simpleMessage("Kyrons Regeln lesen"),
      "ui_standing_reply_removed":
          MessageLookupByLibrary.simpleMessage("Antwort entfernt"),
      "ui_standing_reversed":
          MessageLookupByLibrary.simpleMessage("Aufgehoben"),
      "ui_standing_reversed_on": MessageLookupByLibrary.simpleMessage(
          "Aufgehoben am \$date. Alles Entfernte ist wieder da, und keine Einschränkung gilt mehr."),
      "ui_standing_rule": MessageLookupByLibrary.simpleMessage("Regel: \$rule"),
      "ui_standing_sign_out": MessageLookupByLibrary.simpleMessage("Abmelden"),
      "ui_standing_suspended":
          MessageLookupByLibrary.simpleMessage("Vorübergehend gesperrt"),
      "ui_standing_suspended_detail": MessageLookupByLibrary.simpleMessage(
          "Du kannst lesen, aber nicht posten, antworten, folgen oder Nachrichten senden. Melden, Blockieren und Stummschalten funktionieren weiterhin."),
      "ui_standing_suspended_toast": MessageLookupByLibrary.simpleMessage(
          "Dein Konto ist vorübergehend gesperrt: Du kannst lesen, aber nicht posten."),
      "ui_standing_suspended_until":
          MessageLookupByLibrary.simpleMessage("Gesperrt bis \$date"),
      "ui_standing_suspended_until_toast": MessageLookupByLibrary.simpleMessage(
          "Dein Konto ist bis \$date gesperrt: Du kannst lesen, aber nicht posten."),
      "ui_standing_team_said":
          MessageLookupByLibrary.simpleMessage("Was das Team geschrieben hat"),
      "ui_standing_title": MessageLookupByLibrary.simpleMessage("Kontostatus"),
      "ui_standing_warning": MessageLookupByLibrary.simpleMessage("Verwarnung"),
      "ui_standing_why": MessageLookupByLibrary.simpleMessage("Warum?"),
      "ui_standing_you_wrote": MessageLookupByLibrary.simpleMessage(
          "Du hast am \$date geschrieben:"),
      "ui_standing_your_message":
          MessageLookupByLibrary.simpleMessage("Deine Nachricht"),
      "ui_standing_your_post":
          MessageLookupByLibrary.simpleMessage("Dein Beitrag"),
      "ui_standing_your_reply":
          MessageLookupByLibrary.simpleMessage("Deine Antwort"),
      "ui_terms": MessageLookupByLibrary.simpleMessage("Nutzungsbedingungen"),
      "ui_this_post": MessageLookupByLibrary.simpleMessage("diesen Beitrag"),
      "ui_thread_muted": MessageLookupByLibrary.simpleMessage(
        "Thread stummgeschaltet",
      ),
      "ui_try_again": MessageLookupByLibrary.simpleMessage("Erneut versuchen"),
      "ui_turn_sound_off":
          MessageLookupByLibrary.simpleMessage("Ton ausschalten"),
      "ui_turn_sound_on":
          MessageLookupByLibrary.simpleMessage("Ton einschalten"),
      "ui_two_characters_or_more": MessageLookupByLibrary.simpleMessage(
        "Zwei oder mehr Zeichen.",
      ),
      "ui_undo": MessageLookupByLibrary.simpleMessage("Rückgängig"),
      "ui_words_or_filter": MessageLookupByLibrary.simpleMessage(
        "Wörter oder ein Filter — ein Konto, ein Zeitraum oder was ein Beitrag enthält.",
      ),
      "undoRepost": MessageLookupByLibrary.simpleMessage(
        "Repost rückgängig machen",
      ),
      "updatePassword": MessageLookupByLibrary.simpleMessage(
        "Passwort aktualisieren",
      ),
      "useDifferentAddress": MessageLookupByLibrary.simpleMessage(
        "Eine andere Adresse verwenden",
      ),
      "username": MessageLookupByLibrary.simpleMessage("Benutzername"),
      "usernameRule": MessageLookupByLibrary.simpleMessage(
        "Der Benutzername muss klein geschrieben sein (a-z, 0-9, _)",
      ),
      "video": MessageLookupByLibrary.simpleMessage("Video"),
      "voice_attach": MessageLookupByLibrary.simpleMessage("Anhängen"),
      "voice_ready_attach": MessageLookupByLibrary.simpleMessage(
        "Bereit zum Anhängen",
      ),
      "voice_record_post": MessageLookupByLibrary.simpleMessage(
        "Einen Sprachbeitrag aufnehmen",
      ),
      "voice_recording": MessageLookupByLibrary.simpleMessage("Aufnahme…"),
      "voice_stop": MessageLookupByLibrary.simpleMessage("Stopp"),
      "whatHappened": MessageLookupByLibrary.simpleMessage("Was ist passiert"),
      "whatHappenedAndLookAt": MessageLookupByLibrary.simpleMessage(
        "Was ist passiert und worauf sollen wir achten?",
      ),
      "whatInPicture": MessageLookupByLibrary.simpleMessage(
        "Was ist auf diesem Bild zu sehen?",
      ),
      "whatIsItFor": MessageLookupByLibrary.simpleMessage(
        "Wofür ist das? (optional)",
      ),
      "whatYouDid": MessageLookupByLibrary.simpleMessage(
        "Was du gemacht hast, was du erwartet hast, was passiert ist",
      ),
      "whatYouWereDoing": MessageLookupByLibrary.simpleMessage(
        "Was du getan hast, als es passiert ist.",
      ),
      "ui_dm_you_replied":
          MessageLookupByLibrary.simpleMessage("Du hast geantwortet"),
      "dmReplied": (Object a0) => "$a0 hat geantwortet",
      "ui_dm_attach":
          MessageLookupByLibrary.simpleMessage("Zur Nachricht hinzufügen"),
      "ui_dm_new": MessageLookupByLibrary.simpleMessage("Neue Nachricht"),
      "ui_dm_starter": MessageLookupByLibrary.simpleMessage(
          "Noch nichts gesagt. Ein Winken ist ein guter Anfang."),
      "ui_dm_wave": MessageLookupByLibrary.simpleMessage("👋  Winken"),
      "ui_dm_new_messages":
          MessageLookupByLibrary.simpleMessage("Neue Nachrichten"),
      "dmTyping": (Object a0) => "$a0 schreibt",
      "ui_dm_reaction_remove":
          MessageLookupByLibrary.simpleMessage("Deine Reaktion entfernen"),
      "ui_dm_someone": MessageLookupByLibrary.simpleMessage("Jemand"),
      "ui_dm_quote_message": MessageLookupByLibrary.simpleMessage("Nachricht"),
      "ui_dm_quote_attachment": MessageLookupByLibrary.simpleMessage("Anhang"),
      "ui_dm_unreadable": MessageLookupByLibrary.simpleMessage(
          "Diese Nachricht kann auf diesem Gerät nicht gelesen werden."),
      "ui_dm_waiting": MessageLookupByLibrary.simpleMessage(
          "Warten auf diese Nachricht. Das kann eine Weile dauern."),
      "ui_dm_preview_sealed":
          MessageLookupByLibrary.simpleMessage("Verschlüsselte Nachricht"),
      "ui_dm_e2ee_notice": MessageLookupByLibrary.simpleMessage(
          "Nachrichten sind Ende-zu-Ende-verschlüsselt"),
      "ui_dm_not_encrypted": MessageLookupByLibrary.simpleMessage(
          "Nicht Ende-zu-Ende-verschlüsselt"),
      "ui_dm_sent": MessageLookupByLibrary.simpleMessage("Gesendet"),
      "ui_dm_seen": MessageLookupByLibrary.simpleMessage("Gesehen"),
      "ui_dm_sending": MessageLookupByLibrary.simpleMessage("Wird gesendet…"),
      "ui_dm_take_photo":
          MessageLookupByLibrary.simpleMessage("Foto aufnehmen"),
      "ui_media_more": MessageLookupByLibrary.simpleMessage("Weitere Optionen"),
      "ui_media_save":
          MessageLookupByLibrary.simpleMessage("Auf Gerät speichern"),
      "ui_media_share": MessageLookupByLibrary.simpleMessage("Teilen"),
      "ui_media_saving":
          MessageLookupByLibrary.simpleMessage("Wird gespeichert…"),
      "ui_media_saved":
          MessageLookupByLibrary.simpleMessage("In deinen Fotos gespeichert"),
      "ui_media_save_failed": MessageLookupByLibrary.simpleMessage(
          "Konnte nicht gespeichert werden. Versuch es noch einmal."),
      "ui_media_save_denied": MessageLookupByLibrary.simpleMessage(
          "Erlaube Kyron, etwas zu deinen Fotos hinzuzufügen, um dies zu speichern."),
      "ui_status_all_ok":
          MessageLookupByLibrary.simpleMessage("Alle Systeme betriebsbereit"),
      "ui_status_uptime": MessageLookupByLibrary.simpleMessage("Verfügbarkeit"),
      "ui_status_last_60":
          MessageLookupByLibrary.simpleMessage("Letzte 60 Tage"),
      "ui_status_60_days_ago":
          MessageLookupByLibrary.simpleMessage("Vor 60 Tagen"),
      "ui_status_today": MessageLookupByLibrary.simpleMessage("Heute"),
      "ui_status_api": MessageLookupByLibrary.simpleMessage("API"),
      "ui_status_database": MessageLookupByLibrary.simpleMessage("Datenbank"),
      "ui_status_auth": MessageLookupByLibrary.simpleMessage("Anmeldung"),
      "ui_status_incidents":
          MessageLookupByLibrary.simpleMessage("Letzte Vorfälle"),
      "ui_status_no_incidents": MessageLookupByLibrary.simpleMessage(
          "Keine Vorfälle in den letzten 60 Tagen."),
      "ui_status_ongoing": MessageLookupByLibrary.simpleMessage("Andauernd"),
      "ui_status_no_data": MessageLookupByLibrary.simpleMessage("Keine Daten"),
      "ui_status_details": MessageLookupByLibrary.simpleMessage("Details"),
      "ui_status_footnote": MessageLookupByLibrary.simpleMessage(
          "Kyron prüft sich alle 5 Minuten selbst, solange es läuft. An einem grauen Tag gab es keine Prüfungen."),
      "ui_status_unavailable": MessageLookupByLibrary.simpleMessage(
          "Der Verfügbarkeitsverlauf ist noch nicht verfügbar."),
      "ui_status_degraded":
          MessageLookupByLibrary.simpleMessage("Einige Systeme haben Probleme"),
      "ui_dm_voice":
          MessageLookupByLibrary.simpleMessage("Sprachnachricht aufnehmen"),
      "voice_ready_send":
          MessageLookupByLibrary.simpleMessage("Bereit zum Senden"),
      "ui_dm_quote_gone": MessageLookupByLibrary.simpleMessage(
          "Diese Nachricht gibt es nicht mehr."),
      "ui_dm_quote_open": MessageLookupByLibrary.simpleMessage("Zur Nachricht"),
      "ui_dm_quote_voice":
          MessageLookupByLibrary.simpleMessage("Sprachnachricht"),
      "ui_liked_by_author":
          MessageLookupByLibrary.simpleMessage("Gefällt dem Autor"),
      "ui_add_photo_or_clip":
          MessageLookupByLibrary.simpleMessage("Foto oder Clip hinzufügen"),
      "ui_dm_info_media": MessageLookupByLibrary.simpleMessage("Medien"),
      "ui_dm_info_voice_notes":
          MessageLookupByLibrary.simpleMessage("Sprachnachrichten"),
      "ui_dm_info_chat": MessageLookupByLibrary.simpleMessage("Chat"),
      "ui_dm_info_wallpaper":
          MessageLookupByLibrary.simpleMessage("Hintergrund"),
      "ui_dm_info_mute_row":
          MessageLookupByLibrary.simpleMessage("Mitteilungen stummschalten"),
      "ui_dm_info_mute_detail": MessageLookupByLibrary.simpleMessage(
          "Keine Mitteilungen mehr zu dieser Unterhaltung erhalten"),
      "ui_dm_info_block_detail": MessageLookupByLibrary.simpleMessage(
          "Diese Person kann dir keine Nachrichten mehr senden"),
      "ui_dm_wallpaper_none": MessageLookupByLibrary.simpleMessage("Keiner"),
      "ui_dm_wallpaper_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ui_dm_unmuted":
          MessageLookupByLibrary.simpleMessage("Stummschaltung aufgehoben."),
      "ui_dm_remove_failed": MessageLookupByLibrary.simpleMessage(
          "Konnte nicht entfernt werden. Versuch es noch einmal."),
      "ui_dm_info_profile": MessageLookupByLibrary.simpleMessage("Profil"),
      "ui_dm_unmute":
          MessageLookupByLibrary.simpleMessage("Stummschaltung aufheben"),
      "ui_dm_info_no_media": MessageLookupByLibrary.simpleMessage(
          "Fotos und Clips, die du teilst, erscheinen hier."),
      "ui_dm_info_see_all":
          MessageLookupByLibrary.simpleMessage("Alle ansehen"),
      "ui_dm_media_tab":
          MessageLookupByLibrary.simpleMessage("Fotos und Clips"),
      "ui_dm_wallpaper_sample_theirs":
          MessageLookupByLibrary.simpleMessage("So wird dein Chat aussehen."),
      "ui_dm_wallpaper_sample_mine":
          MessageLookupByLibrary.simpleMessage("Sieht gut aus."),
      "ui_wallpaper_mist": MessageLookupByLibrary.simpleMessage("Nebel"),
      "ui_wallpaper_dusk": MessageLookupByLibrary.simpleMessage("Dämmerung"),
      "ui_wallpaper_sage": MessageLookupByLibrary.simpleMessage("Salbei"),
      "ui_wallpaper_sand": MessageLookupByLibrary.simpleMessage("Sand"),
      "ui_wallpaper_dots": MessageLookupByLibrary.simpleMessage("Punkte"),
      "ui_dm_wallpaper_apply":
          MessageLookupByLibrary.simpleMessage("Übernehmen"),
      "ui_dm_wallpaper_current":
          MessageLookupByLibrary.simpleMessage("Aktuell"),
      "ui_dm_link_card_remove":
          MessageLookupByLibrary.simpleMessage("Ohne Vorschau senden"),
      "ui_share_search": MessageLookupByLibrary.simpleMessage("Suchen"),
      "ui_share_post": MessageLookupByLibrary.simpleMessage("Posten"),
      "ui_share_note":
          MessageLookupByLibrary.simpleMessage("Nachricht schreiben…"),
      "ui_share_send": MessageLookupByLibrary.simpleMessage("Senden"),
      "ui_share_sent": MessageLookupByLibrary.simpleMessage("Gesendet"),
      "ui_share_some_failed":
          MessageLookupByLibrary.simpleMessage("Gesendet, aber nicht an alle."),
      "ui_share_failed": MessageLookupByLibrary.simpleMessage(
          "Das konnte nicht gesendet werden. Versuche es noch einmal."),
      "ui_follower_one": MessageLookupByLibrary.simpleMessage("Follower"),
      "ui_dm_filter": MessageLookupByLibrary.simpleMessage("Filter"),
      "ui_dm_filter_all": MessageLookupByLibrary.simpleMessage("Alle"),
      "ui_dm_filter_unread": MessageLookupByLibrary.simpleMessage("Ungelesen"),
      "ui_dm_filter_unanswered":
          MessageLookupByLibrary.simpleMessage("Unbeantwortet"),
      "ui_dm_hidden": MessageLookupByLibrary.simpleMessage("Ausgeblendet"),
      "ui_dm_hidden_none":
          MessageLookupByLibrary.simpleMessage("Nichts ausgeblendet"),
      "ui_dm_hidden_none_detail": MessageLookupByLibrary.simpleMessage(
          "Unterhaltungen, die du aus deiner Liste entfernst, warten hier, falls du sie zurückhaben willst."),
      "ui_dm_hide_detail": MessageLookupByLibrary.simpleMessage(
          "Sie wandert zu Ausgeblendet. Die andere Person behält ihre, und sie kommt zurück, wenn einer von euch wieder schreibt."),
      "ui_dm_restore": MessageLookupByLibrary.simpleMessage("Zurückholen"),
      "ui_dm_restored":
          MessageLookupByLibrary.simpleMessage("Wieder in deiner Liste."),
      "ui_dm_search_none": MessageLookupByLibrary.simpleMessage(
          "Keine passenden Unterhaltungen."),
      "ui_dm_unanswered_none":
          MessageLookupByLibrary.simpleMessage("Nichts wartet auf dich"),
      "ui_dm_unanswered_none_detail": MessageLookupByLibrary.simpleMessage(
          "Jede Unterhaltung endet mit deinem Wort."),
      "ui_dm_preview_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ui_dm_preview_photos": MessageLookupByLibrary.simpleMessage("Fotos"),
      "ui_dm_preview_video": MessageLookupByLibrary.simpleMessage("Video"),
      "ui_dm_preview_gif": MessageLookupByLibrary.simpleMessage("GIF"),
      "ui_dm_preview_none":
          MessageLookupByLibrary.simpleMessage("Noch keine Nachrichten"),
      "ui_dm_you_prefix": MessageLookupByLibrary.simpleMessage("Du:"),
      "ui_dm_yesterday": MessageLookupByLibrary.simpleMessage("Gestern"),
      "ui_dm_settings": MessageLookupByLibrary.simpleMessage("Nachrichten"),
      "ui_dm_settings_open":
          MessageLookupByLibrary.simpleMessage("Nachrichteneinstellungen"),
      "ui_dm_settings_privacy":
          MessageLookupByLibrary.simpleMessage("Privatsphäre"),
      "ui_dm_read_receipts":
          MessageLookupByLibrary.simpleMessage("Lesebestätigungen"),
      "ui_dm_read_receipts_detail": MessageLookupByLibrary.simpleMessage(
          "Wenn das aus ist, sehen andere nicht, wann du ihre Nachrichten gelesen hast, und du siehst nicht, wann sie deine gelesen haben."),
      "ui_dm_typing_setting":
          MessageLookupByLibrary.simpleMessage("Anzeigen, wenn du schreibst"),
      "ui_dm_typing_setting_detail": MessageLookupByLibrary.simpleMessage(
          "Die Person, der du schreibst, sieht, dass du schreibst."),
      "ui_dm_link_previews":
          MessageLookupByLibrary.simpleMessage("Linkvorschauen"),
      "ui_dm_link_previews_detail": MessageLookupByLibrary.simpleMessage(
          "Dein Telefon öffnet einen Link, den du sendest, um die Vorschau zu erstellen; die Website sieht also die Anfrage deines Telefons. Kyrons Server sieht den Link nie."),
      "ui_dm_settings_notifications": MessageLookupByLibrary.simpleMessage(
          "Benachrichtigungen für Nachrichten"),
      "ui_dm_settings_e2ee": MessageLookupByLibrary.simpleMessage(
          "Nachrichten sind Ende-zu-Ende-verschlüsselt. Kyron kann sie nicht lesen, und nichts hier ändert das."),
      "ui_dm_new_to": MessageLookupByLibrary.simpleMessage("An:"),
      "ui_dm_new_recent": MessageLookupByLibrary.simpleMessage("Zuletzt"),
      "ui_dm_new_people": MessageLookupByLibrary.simpleMessage("Personen"),
      "ui_dm_new_nobody":
          MessageLookupByLibrary.simpleMessage("Niemand mit diesem Namen."),
      "ui_push_test":
          MessageLookupByLibrary.simpleMessage("Testbenachrichtigung senden"),
      "ui_push_test_off": MessageLookupByLibrary.simpleMessage(
          "Kyrons Server ist noch nicht für Benachrichtigungen eingerichtet, daher kann keine ankommen. Das liegt an uns, nicht an deinem Telefon."),
      "ui_push_test_no_device": MessageLookupByLibrary.simpleMessage(
          "Dieses Telefon ist nicht für Benachrichtigungen registriert. Prüfe, ob Benachrichtigungen für Kyron in den Telefoneinstellungen erlaubt sind, und versuche es erneut."),
      "ui_push_test_rejected": MessageLookupByLibrary.simpleMessage(
          "Die Benachrichtigung konnte nicht an dieses Telefon zugestellt werden. Versuche es in einer Minute erneut."),
      "ui_push_test_sent": MessageLookupByLibrary.simpleMessage(
          "Gesendet. Sie sollte in wenigen Sekunden ankommen."),
      "ui_push_working": MessageLookupByLibrary.simpleMessage(
          "Benachrichtigungen funktionieren."),
      "ui_community_no_posts":
          MessageLookupByLibrary.simpleMessage("Noch keine Beiträge"),
      "ui_community_new":
          MessageLookupByLibrary.simpleMessage("Neue Gemeinschaft"),
      "ui_community_name": MessageLookupByLibrary.simpleMessage("Name"),
      "ui_community_address_hint": MessageLookupByLibrary.simpleMessage(
          "Die Adresse entsteht aus dem Namen."),
      "ui_community_address":
          MessageLookupByLibrary.simpleMessage("Zu finden unter"),
      "ui_community_new_detail": MessageLookupByLibrary.simpleMessage(
          "Du wirst Eigentümer. Bild, Banner und Moderatoren lassen sich auf ihrer Seite hinzufügen, sobald es sie gibt."),
      "ui_community_settings_home":
          MessageLookupByLibrary.simpleMessage("Startseite"),
      "ui_community_in_home": MessageLookupByLibrary.simpleMessage(
          "Gemeinschaftsbeiträge auf der Startseite"),
      "ui_community_in_home_detail": MessageLookupByLibrary.simpleMessage(
          "Beiträge aus deinen Gemeinschaften erscheinen auch auf der Startseite. Aus, bleiben sie hier in Gemeinschaften, wo jede zeigt, was neu ist."),
      "ui_community_settings_list":
          MessageLookupByLibrary.simpleMessage("Deine Liste"),
      "ui_community_counts":
          MessageLookupByLibrary.simpleMessage("Anzahl neuer Beiträge"),
      "ui_community_counts_detail": MessageLookupByLibrary.simpleMessage(
          "Zeigen, wie viele Beiträge in jeder Gemeinschaft neu sind, seit du sie zuletzt geöffnet hast."),
      "ui_community_settings_running": MessageLookupByLibrary.simpleMessage(
          "Gemeinschaften, die du leitest"),
      "ui_community_running_none_detail": MessageLookupByLibrary.simpleMessage(
          "Gemeinschaften, die du gründest oder moderierst, stehen hier."),
      "ui_community_role_owner":
          MessageLookupByLibrary.simpleMessage("Eigentümer"),
      "ui_community_role_moderator":
          MessageLookupByLibrary.simpleMessage("Moderator"),
      "ui_community_filter_new":
          MessageLookupByLibrary.simpleMessage("Neue Beiträge"),
      "ui_community_filter_running":
          MessageLookupByLibrary.simpleMessage("Von dir geleitet"),
      "ui_community_settings_open":
          MessageLookupByLibrary.simpleMessage("Gemeinschafts-Einstellungen"),
      "ui_community_discover":
          MessageLookupByLibrary.simpleMessage("Entdecken"),
      "ui_community_search_none":
          MessageLookupByLibrary.simpleMessage("Keine Gemeinschaften passen."),
      "ui_community_new_none":
          MessageLookupByLibrary.simpleMessage("Nichts Neues"),
      "ui_community_new_none_detail": MessageLookupByLibrary.simpleMessage(
          "Jede Gemeinschaft ist so, wie du sie verlassen hast."),
      "ui_community_running_none":
          MessageLookupByLibrary.simpleMessage("Du leitest noch keine"),
      "ui_community_discover_none":
          MessageLookupByLibrary.simpleMessage("Nichts mehr zum Beitreten"),
      "ui_community_discover_none_detail": MessageLookupByLibrary.simpleMessage(
          "Du bist in jeder Gemeinschaft auf Kyron. Gründe eine weitere."),
      "ui_community_discover_search_detail": MessageLookupByLibrary.simpleMessage(
          "Versuch ein anderes Wort, oder gründe eine Gemeinschaft mit diesem Namen."),
      "ui_community_write":
          MessageLookupByLibrary.simpleMessage("Beitrag schreiben"),
      "ui_community_members":
          MessageLookupByLibrary.simpleMessage("Mitglieder:"),
      "ui_toast_posted": MessageLookupByLibrary.simpleMessage("Gepostet"),
      "ui_toast_view": MessageLookupByLibrary.simpleMessage("Ansehen"),
      "ui_toast_open": MessageLookupByLibrary.simpleMessage("Öffnen"),
      "ui_dm_online": MessageLookupByLibrary.simpleMessage("Online"),
      "ui_dm_show_online":
          MessageLookupByLibrary.simpleMessage("Anzeigen, wenn du online bist"),
      "ui_dm_show_online_detail": MessageLookupByLibrary.simpleMessage(
          "Wem du schreibst, sieht einen grünen Punkt, solange du Kyron geöffnet hast. Wenn das aus ist, siehst du ihren auch nicht."),
      "ui_explore_search":
          MessageLookupByLibrary.simpleMessage("Personen und Beiträge suchen"),
      "ui_explore_communities":
          MessageLookupByLibrary.simpleMessage("Communities zum Beitreten"),
      "ui_explore_grid_empty":
          MessageLookupByLibrary.simpleMessage("Noch nichts zu sehen"),
      "ui_explore_grid_empty_detail": MessageLookupByLibrary.simpleMessage(
          "Fotos und Clips, die andere posten, erscheinen hier."),
      "ui_follow": MessageLookupByLibrary.simpleMessage("Folgen"),
      "ui_delete_account":
          MessageLookupByLibrary.simpleMessage("Konto löschen"),
      "ui_delete_account_intro": MessageLookupByLibrary.simpleMessage(
          "Dadurch wird dein Kyron-Konto dauerhaft gelöscht. Das lässt sich nicht rückgängig machen."),
      "ui_delete_account_posts": MessageLookupByLibrary.simpleMessage(
          "Dein Profil, deine Beiträge, Antworten, Likes und Reposts"),
      "ui_delete_account_messages": MessageLookupByLibrary.simpleMessage(
          "Deine Nachrichten, auch die, die du an andere gesendet hast, samt Fotos und Sprachnachrichten darin"),
      "ui_delete_account_people": MessageLookupByLibrary.simpleMessage(
          "Deine Follower, die Personen, denen du folgst, und deine Einstellungen"),
      "ui_delete_account_communities": MessageLookupByLibrary.simpleMessage(
          "Von dir gegründete Communities gehen an die Person über, die dort am längsten moderiert oder Mitglied ist. Eine Community ohne weitere Mitglieder wird geschlossen."),
      "ui_delete_account_confirm_title":
          MessageLookupByLibrary.simpleMessage("Dein Konto löschen?"),
      "ui_delete_account_confirm_detail": MessageLookupByLibrary.simpleMessage(
          "Du kannst nichts davon wiederherstellen."),
      "ui_delete_account_done":
          MessageLookupByLibrary.simpleMessage("Dein Konto wurde gelöscht."),
      "ui_dm_deleted_account":
          MessageLookupByLibrary.simpleMessage("Gelöschtes Konto"),
      "ui_dm_deleted_account_detail": MessageLookupByLibrary.simpleMessage(
          "Dieses Konto wurde gelöscht. Hier können keine Nachrichten mehr gesendet werden."),
      "ui_login_google_hint": MessageLookupByLibrary.simpleMessage(
          "Mit Google registriert? Nutze stattdessen „Mit Google anmelden“."),
      "ar_lens_not_loaded": MessageLookupByLibrary.simpleMessage(
          "Dieses Objektiv konnte nicht geladen werden."),
      "ar_could_not_record": MessageLookupByLibrary.simpleMessage(
          "Das Video konnte nicht aufgenommen werden."),
      "ar_lens_left_out": MessageLookupByLibrary.simpleMessage(
          "Das Objektiv konnte diesem Video nicht hinzugefügt werden, daher wird es so gepostet, wie es gefilmt wurde."),
      "ar_composer_full": MessageLookupByLibrary.simpleMessage(
          "Dein Beitrag hat bereits so viele Anhänge, wie er aufnehmen kann."),
      "ar_applying_lens": MessageLookupByLibrary.simpleMessage(
          "Dein Objektiv wird hinzugefügt…"),
      "ar_flash": MessageLookupByLibrary.simpleMessage("Blitz"),
      "ar_record_video":
          MessageLookupByLibrary.simpleMessage("Video aufnehmen"),
      "ar_mode_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ar_mode_video": MessageLookupByLibrary.simpleMessage("Video"),
      "googleSignInCancelled": MessageLookupByLibrary.simpleMessage(
          "Die Google-Anmeldung wurde abgebrochen."),
      "analytics_gifts": MessageLookupByLibrary.simpleMessage("GESCHENKE"),
      "analytics_no_gifts_yet": MessageLookupByLibrary.simpleMessage(
          "Noch niemand hat diesem Beitrag ein Geschenk geschickt."),
      "analytics_gift": MessageLookupByLibrary.simpleMessage("Geschenk"),
      "analytics_gifts_label":
          MessageLookupByLibrary.simpleMessage("Geschenke"),
      "analytics_coins": MessageLookupByLibrary.simpleMessage("Münzen"),
      "analytics_sender": MessageLookupByLibrary.simpleMessage("Absender"),
      "analytics_senders": MessageLookupByLibrary.simpleMessage("Absender"),
      "analytics_test_coins": MessageLookupByLibrary.simpleMessage(
          "Testmünzen: Sie können noch nicht ausgezahlt werden."),
      "ui_saved": MessageLookupByLibrary.simpleMessage("Gespeichert"),
      "ui_saved_tab_posts": MessageLookupByLibrary.simpleMessage("Beiträge"),
      "ui_saved_tab_comments":
          MessageLookupByLibrary.simpleMessage("Kommentare"),
      "ui_view_more_replies":
          MessageLookupByLibrary.simpleMessage("Weitere Antworten ansehen"),
      "ui_edited": MessageLookupByLibrary.simpleMessage("Bearbeitet"),
      "ui_more": MessageLookupByLibrary.simpleMessage("Mehr"),
      "ui_following": MessageLookupByLibrary.simpleMessage("Folge ich"),
      "ui_sort_top": MessageLookupByLibrary.simpleMessage("Beliebt"),
      "ui_sort_recent": MessageLookupByLibrary.simpleMessage("Neueste"),
      "ui_sort_comments":
          MessageLookupByLibrary.simpleMessage("Kommentare sortieren: \$order"),
      "ui_notif_gift": MessageLookupByLibrary.simpleMessage(
          "hat deinem Beitrag ein Geschenk geschickt"),
      "ui_notif_gift_comment": MessageLookupByLibrary.simpleMessage(
          "hat deinem Kommentar ein \$gift geschickt"),
      "ui_notif_gift_named": MessageLookupByLibrary.simpleMessage(
          "hat deinem Beitrag ein \$gift geschickt"),
      "ui_gift_title": MessageLookupByLibrary.simpleMessage("Geschenk senden"),
      "ui_edit_post":
          MessageLookupByLibrary.simpleMessage("Beitrag bearbeiten"),
      "ui_edit_post_left": MessageLookupByLibrary.simpleMessage(
          "Du kannst ihn noch \$n Min. bearbeiten"),
      "ui_save": MessageLookupByLibrary.simpleMessage("Speichern"),
      "ui_feed_tag_detail": MessageLookupByLibrary.simpleMessage(
          "Unter #\$tab wurde noch nichts gepostet."),
      "ui_gift_pick":
          MessageLookupByLibrary.simpleMessage("Wähle ein Geschenk"),
      "ui_gift_not_enough":
          MessageLookupByLibrary.simpleMessage("Nicht genug Münzen"),
      "ui_gift_test_notice": MessageLookupByLibrary.simpleMessage(
          "Testmünzen: Sie können nicht gekauft werden und haben keinen Geldwert."),
      "ui_gift_refills_on":
          MessageLookupByLibrary.simpleMessage("Wird am \$date aufgefüllt."),
      "ui_gift_one_coin": MessageLookupByLibrary.simpleMessage("1 Münze"),
      "ui_gift_coins": MessageLookupByLibrary.simpleMessage("\$count Münzen"),
      "ui_gift_balance":
          MessageLookupByLibrary.simpleMessage("Du hast \$coins"),
      "ui_gift_send_named":
          MessageLookupByLibrary.simpleMessage("\$gift senden"),
      "ui_gift_sent_named":
          MessageLookupByLibrary.simpleMessage("\$gift gesendet"),
      "ui_retry": MessageLookupByLibrary.simpleMessage("Erneut versuchen"),
      "ui_edit_post_detail": MessageLookupByLibrary.simpleMessage(
          "15 Minuten lang nach dem Posten"),
      "ui_post_edited": MessageLookupByLibrary.simpleMessage("Bearbeitet"),
      "ui_could_not_load_saved_comments": MessageLookupByLibrary.simpleMessage(
          "Deine gespeicherten Kommentare konnten nicht geladen werden"),
      "ui_no_saved_comments": MessageLookupByLibrary.simpleMessage(
          "Keine gespeicherten Kommentare"),
      "ui_no_saved_comments_detail": MessageLookupByLibrary.simpleMessage(
          "Tippe auf das Archivsymbol unter einem Kommentar, um ihn hier zu behalten. Nur du siehst, was du speicherst."),
      "ui_replying_to":
          MessageLookupByLibrary.simpleMessage("Antwort an \$name"),
      "ui_copy": MessageLookupByLibrary.simpleMessage("Kopieren"),
      "ui_search": MessageLookupByLibrary.simpleMessage("Suchen"),
      "ui_select_all": MessageLookupByLibrary.simpleMessage("Alles auswählen"),
      "ui_gifts_count":
          MessageLookupByLibrary.simpleMessage("\$count Geschenke"),
      "ui_gifts_count_one": MessageLookupByLibrary.simpleMessage("1 Geschenk"),
      "ui_feed_more_failed": MessageLookupByLibrary.simpleMessage(
          "Weitere Beiträge konnten nicht geladen werden."),
      "ui_reminders": MessageLookupByLibrary.simpleMessage("Erinnerungen"),
      "ui_reminders_detail": MessageLookupByLibrary.simpleMessage(
          "Was neu ist, wenn du eine Weile weg warst, und wenn deine Münzen zurück sind. Nie mehr als eine am Tag."),
      "ui_gifts_title": MessageLookupByLibrary.simpleMessage("Geschenke"),
      "ui_gifts_from_one": MessageLookupByLibrary.simpleMessage("von 1 Person"),
      "ui_gifts_from_people":
          MessageLookupByLibrary.simpleMessage("von \$count Personen"),
      "ui_top_gifter": MessageLookupByLibrary.simpleMessage("Top-Schenker"),
      "ui_gifts_load_failed": MessageLookupByLibrary.simpleMessage(
          "Wer Geschenke gesendet hat, konnte nicht geladen werden."),
      "ui_whats_new": MessageLookupByLibrary.simpleMessage("Neuigkeiten"),
      "ui_whats_new_version":
          MessageLookupByLibrary.simpleMessage("Kyron \$version"),
      "ui_got_it": MessageLookupByLibrary.simpleMessage("Verstanden"),
      "ui_check_in_thanks": MessageLookupByLibrary.simpleMessage(
          "Danke. Wir lesen jede Antwort."),
      "ui_check_in_title":
          MessageLookupByLibrary.simpleMessage("Wie gefällt dir Kyron bisher?"),
      "ui_check_in_detail": MessageLookupByLibrary.simpleMessage(
          "Tag \$day deines Tests. Ein Tipp genügt."),
      "ui_check_in_hint": MessageLookupByLibrary.simpleMessage(
          "Sollen wir etwas verbessern oder hinzufügen? (optional)"),
      "ui_send": MessageLookupByLibrary.simpleMessage("Senden"),
      "ui_not_now": MessageLookupByLibrary.simpleMessage("Nicht jetzt"),
      "ui_back_again_to_leave": MessageLookupByLibrary.simpleMessage(
          "Erneut auf Zurück tippen, um Kyron zu verlassen"),
      "ui_confirm_its_you_title":
          MessageLookupByLibrary.simpleMessage("Bestätige, dass du es bist"),
      "ui_confirm_its_you_password": MessageLookupByLibrary.simpleMessage(
          "Gib dein Passwort ein, um dein Konto zu löschen."),
      "ui_confirm_its_you_google": MessageLookupByLibrary.simpleMessage(
          "Melde dich erneut mit Google an, um dein Konto zu löschen."),
      "ui_confirm_its_you_failed": MessageLookupByLibrary.simpleMessage(
          "Das hat nicht geklappt. Prüfe es und versuche es noch einmal."),
      "ui_browser_leave_title": MessageLookupByLibrary.simpleMessage(
          "Diese Seite möchte eine andere App öffnen"),
      "ui_browser_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Sie möchte einen {scheme}-Link öffnen."),
      "ui_about_build": MessageLookupByLibrary.simpleMessage("Build"),
      "ui_about_cache_size": MessageLookupByLibrary.simpleMessage(
          "{size} an zwischengespeicherten Bildern und Dateien"),
      "ui_about_freed":
          MessageLookupByLibrary.simpleMessage("{size} freigegeben"),
      "ui_about_measuring":
          MessageLookupByLibrary.simpleMessage("Wird gemessen …"),
      "ui_about_nothing_to_clear":
          MessageLookupByLibrary.simpleMessage("Nichts zu leeren"),
      "ui_about_storage": MessageLookupByLibrary.simpleMessage("Speicher"),
      "ui_about_version":
          MessageLookupByLibrary.simpleMessage("Version {version}"),
      "ui_blocked_tab": MessageLookupByLibrary.simpleMessage("Blockiert"),
      "ui_composer_posting_as_you":
          MessageLookupByLibrary.simpleMessage("Du postest als du selbst"),
      "ui_composer_uploads_failed": MessageLookupByLibrary.simpleMessage(
          "Diese Anhänge wurden nicht hochgeladen. Tippe auf einen, um es erneut zu versuchen, oder entferne ihn."),
      "ui_email_change_failed": MessageLookupByLibrary.simpleMessage(
          "Deine E-Mail-Adresse konnte nicht geändert werden. Bitte versuche es erneut."),
      "ui_email_changes_after_link": MessageLookupByLibrary.simpleMessage(
          "Deine Adresse ändert sich, sobald du dem Link folgst, den wir dir schicken."),
      "ui_email_check_link": MessageLookupByLibrary.simpleMessage(
          "Sieh in {email} nach dem Bestätigungslink."),
      "ui_email_enter":
          MessageLookupByLibrary.simpleMessage("Gib eine E-Mail-Adresse ein."),
      "ui_email_invalid": MessageLookupByLibrary.simpleMessage(
          "Das sieht nicht wie eine E-Mail-Adresse aus."),
      "ui_email_same": MessageLookupByLibrary.simpleMessage(
          "Das ist bereits deine E-Mail-Adresse."),
      "ui_feedback_bug_hint": MessageLookupByLibrary.simpleMessage(
          "Was du getan hast, was du erwartet hast und was stattdessen passiert ist."),
      "ui_feedback_idea_example": MessageLookupByLibrary.simpleMessage(
          "Lass mich einen Beitrag in meinem Profil anheften"),
      "ui_feedback_idea_hint": MessageLookupByLibrary.simpleMessage(
          "Was du dir wünschst und was es dir ermöglichen würde."),
      "ui_feedback_idea_label":
          MessageLookupByLibrary.simpleMessage("Was würde helfen"),
      "ui_feedback_kind_bug":
          MessageLookupByLibrary.simpleMessage("Ein Problem"),
      "ui_feedback_kind_idea":
          MessageLookupByLibrary.simpleMessage("Eine Idee"),
      "ui_feedback_kind_question":
          MessageLookupByLibrary.simpleMessage("Eine Frage"),
      "ui_feedback_privacy": MessageLookupByLibrary.simpleMessage(
          "Nur das Kyron-Team liest das. Es wird mit deinem Konto gesendet, damit wir per E-Mail antworten können, und mit der App-Version, die du nutzt. Wenn du dein Konto löschst, wird es ebenfalls gelöscht."),
      "ui_feedback_question_example": MessageLookupByLibrary.simpleMessage(
          "Wie stummschalte ich ein Wort?"),
      "ui_feedback_question_hint": MessageLookupByLibrary.simpleMessage(
          "Was du vorhast und wo du nicht weiterkommst."),
      "ui_feedback_question_label":
          MessageLookupByLibrary.simpleMessage("Deine Frage"),
      "ui_feedback_unreachable": MessageLookupByLibrary.simpleMessage(
          "Kyron war nicht erreichbar. Prüfe deine Verbindung und versuche es erneut. Es wurde noch nichts geschrieben, also geht nichts verloren."),
      "ui_log_clear": MessageLookupByLibrary.simpleMessage("Leeren"),
      "ui_log_empty_detail": MessageLookupByLibrary.simpleMessage(
          "Fehlgeschlagene Anfragen und andere wichtige Ereignisse erscheinen hier."),
      "ui_muted_tab": MessageLookupByLibrary.simpleMessage("Stummgeschaltet"),
      "ui_muted_words_empty": MessageLookupByLibrary.simpleMessage(
          "Füge oben ein Wort oder einen Tag hinzu. Beiträge damit bleiben aus deinem Feed fern."),
      "ui_muted_words_intro": MessageLookupByLibrary.simpleMessage(
          "Beiträge, die eines davon enthalten, bleiben aus deinem Feed fern. Groß- und Kleinschreibung wird ignoriert, und ein Wort passt auch in längeren Wörtern, also erfasst „spoiler“ auch „spoilers“."),
      "ui_nobody_blocked":
          MessageLookupByLibrary.simpleMessage("Niemand blockiert"),
      "ui_nobody_blocked_detail": MessageLookupByLibrary.simpleMessage(
          "Blockieren verbirgt euch voreinander, in beide Richtungen. Blockiere jemanden über das Menü in seinem Profil."),
      "ui_nobody_muted":
          MessageLookupByLibrary.simpleMessage("Niemand stummgeschaltet"),
      "ui_nobody_muted_detail": MessageLookupByLibrary.simpleMessage(
          "Stummschalten blendet die Beiträge eines Kontos aus, ohne es ihm zu sagen. Schalte jemanden über das Menü in seinem Profil oder an einem Beitrag stumm."),
      "ui_password": MessageLookupByLibrary.simpleMessage("Passwort"),
      "ui_password_mismatch": MessageLookupByLibrary.simpleMessage(
          "Die Eingaben stimmen nicht überein."),
      "ui_password_other_devices": MessageLookupByLibrary.simpleMessage(
          "Auf diesem Gerät bleibst du angemeldet. Andere Geräte werden abgemeldet."),
      "ui_password_too_short": MessageLookupByLibrary.simpleMessage(
          "Verwende mindestens 8 Zeichen."),
      "ui_password_update_failed": MessageLookupByLibrary.simpleMessage(
          "Dein Passwort konnte nicht aktualisiert werden. Bitte versuche es erneut."),
      "ui_password_updated":
          MessageLookupByLibrary.simpleMessage("Passwort aktualisiert."),
      "ui_profile_did_copied":
          MessageLookupByLibrary.simpleMessage("DID kopiert"),
      "ui_profile_empty_likes": MessageLookupByLibrary.simpleMessage(
          "Beiträge, die dir gefallen, werden hier aufbewahrt, nur für dich."),
      "ui_profile_empty_media_mine": MessageLookupByLibrary.simpleMessage(
          "Du hast noch keine Fotos oder Clips gepostet."),
      "ui_profile_empty_media_other": MessageLookupByLibrary.simpleMessage(
          "{name} hat noch keine Fotos oder Clips gepostet."),
      "ui_profile_empty_posts_mine": MessageLookupByLibrary.simpleMessage(
          "Alles, was du postest, erscheint hier."),
      "ui_profile_empty_posts_other": MessageLookupByLibrary.simpleMessage(
          "{name} hat noch nichts gepostet."),
      "ui_profile_load_failed_mine": MessageLookupByLibrary.simpleMessage(
          "Dein Profil konnte nicht geladen werden"),
      "ui_profile_load_failed_other": MessageLookupByLibrary.simpleMessage(
          "@{handle} konnte nicht geladen werden"),
      "ui_pw_rule_length":
          MessageLookupByLibrary.simpleMessage("Mindestens 8 Zeichen"),
      "ui_pw_rule_lower":
          MessageLookupByLibrary.simpleMessage("Kleinbuchstabe (a–z)"),
      "ui_pw_rule_number":
          MessageLookupByLibrary.simpleMessage("Mindestens eine Zahl"),
      "ui_pw_rule_symbol":
          MessageLookupByLibrary.simpleMessage("Sonderzeichen (!@#…)"),
      "ui_pw_rule_upper":
          MessageLookupByLibrary.simpleMessage("Großbuchstabe (A–Z)"),
      "ui_report_entries": MessageLookupByLibrary.simpleMessage(
          "{count} aktuelle Einträge. Sieh sie dir vor dem Senden unter Über › Systemprotokoll an."),
      "ui_report_privacy": MessageLookupByLibrary.simpleMessage(
          "Nur das Kyron-Team liest das. Es wird mit deinem Konto gesendet, damit wir nachfragen können. Lies das Protokoll zuerst unter Über › Systemprotokoll, wenn du genau sehen willst, was mitgeschickt wird."),
      "ui_report_sent":
          MessageLookupByLibrary.simpleMessage("Gesendet, danke."),
      "ui_report_sent_number": MessageLookupByLibrary.simpleMessage(
          "Gesendet, danke. Es ist Meldung #{number}."),
      "ui_report_what_went_wrong":
          MessageLookupByLibrary.simpleMessage("Was ist schiefgelaufen?"),
      "ui_settings_about_help": MessageLookupByLibrary.simpleMessage(
          "Version, Richtlinien, Status und Systemprotokoll"),
      "ui_settings_autoplay_help": MessageLookupByLibrary.simpleMessage(
          "Videos beim Scrollen nicht von selbst abspielen"),
      "ui_settings_did_help":
          MessageLookupByLibrary.simpleMessage("Deine dezentrale Kennung"),
      "ui_settings_moderation":
          MessageLookupByLibrary.simpleMessage("Moderation"),
      "ui_settings_moderation_help": MessageLookupByLibrary.simpleMessage(
          "Meldungen und Einsprüche, die auf Prüfung warten"),
      "ui_settings_muted_words_help": MessageLookupByLibrary.simpleMessage(
          "Beiträge mit diesen Begriffen aus deinem Feed fernhalten"),
      "ui_settings_not_signed_in":
          MessageLookupByLibrary.simpleMessage("Nicht angemeldet"),
      "ui_settings_notifications_help": MessageLookupByLibrary.simpleMessage(
          "Benachrichtigungseinstellungen"),
      "ui_settings_privacy_safety":
          MessageLookupByLibrary.simpleMessage("Privatsphäre & Sicherheit"),
      "ui_settings_standing_help": MessageLookupByLibrary.simpleMessage(
          "Entscheidungen über dein Konto und Einsprüche"),
      "ui_settings_text_size_help":
          MessageLookupByLibrary.simpleMessage("Textgröße anpassen"),
      "ui_settings_your_account":
          MessageLookupByLibrary.simpleMessage("Dein Konto"),
      "ui_soon_lens_detail": MessageLookupByLibrary.simpleMessage(
          "Das Aufnehmen und Veröffentlichen von AR-Linsen wird noch gebaut. Nichts, was du aufnimmst, würde schon gespeichert, deshalb bleibt die Kamera geschlossen."),
      "ui_soon_lens_heading":
          MessageLookupByLibrary.simpleMessage("Linsen sind noch nicht fertig"),
      "ui_soon_lens_title": MessageLookupByLibrary.simpleMessage("AR-Linse"),
      "ui_soon_live_detail": MessageLookupByLibrary.simpleMessage(
          "Live gehen braucht einen Medienserver, den Kyron noch nicht betreibt. Eine Übertragung jetzt zu starten, würde dich in einen Raum setzen, dem niemand beitreten kann. Sprachbeiträge aufnehmen funktioniert schon heute."),
      "ui_soon_live_heading": MessageLookupByLibrary.simpleMessage(
          "Live gehen ist noch nicht fertig"),
      "ui_soon_live_title": MessageLookupByLibrary.simpleMessage("Live gehen"),
      "ui_soon_poll_detail": MessageLookupByLibrary.simpleMessage(
          "Umfragen brauchen einen Ort, um die Optionen zu speichern und die Stimmen zu zählen. Der fehlt noch, also würde eine heute gepostete Umfrage jede Antwort verlieren."),
      "ui_soon_poll_heading": MessageLookupByLibrary.simpleMessage(
          "Umfragen sind noch nicht fertig"),
      "ui_soon_poll_title": MessageLookupByLibrary.simpleMessage("Umfrage"),
      "ui_soon_write_instead": MessageLookupByLibrary.simpleMessage(
          "Stattdessen einen Textbeitrag schreiben"),
      "ui_status_check_again":
          MessageLookupByLibrary.simpleMessage("Erneut prüfen"),
      "ui_status_detail": MessageLookupByLibrary.simpleMessage("Details"),
      "ui_status_mirror":
          MessageLookupByLibrary.simpleMessage("Spiegeltabellen"),
      "ui_status_not_right": MessageLookupByLibrary.simpleMessage(
          "Kyron hat geantwortet, aber etwas stimmt nicht."),
      "ui_status_round_trip":
          MessageLookupByLibrary.simpleMessage("Umlaufzeit"),
      "ui_support_ask":
          MessageLookupByLibrary.simpleMessage("Eine Frage stellen"),
      "ui_support_ask_detail": MessageLookupByLibrary.simpleMessage(
          "Zu deinem Konto oder wie etwas funktioniert"),
      "ui_support_by_email": MessageLookupByLibrary.simpleMessage("Per E-Mail"),
      "ui_support_crash_detail": MessageLookupByLibrary.simpleMessage(
          "Falls Kyron abgestürzt ist: sendet das App-Protokoll mit"),
      "ui_support_in_app": MessageLookupByLibrary.simpleMessage("In der App"),
      "ui_support_intro": MessageLookupByLibrary.simpleMessage(
          "Schreib dem Kyron-Team von hier aus. Es erreicht uns privat, mit deinem Konto, und wir antworten an die E-Mail-Adresse darauf."),
      "ui_support_no_mail": MessageLookupByLibrary.simpleMessage(
          "Keine Mail-App geöffnet. {address} ist kopiert."),
      "ui_support_privacy":
          MessageLookupByLibrary.simpleMessage("Privatsphäre und deine Daten"),
      "ui_support_report":
          MessageLookupByLibrary.simpleMessage("Ein Problem melden"),
      "ui_support_report_detail": MessageLookupByLibrary.simpleMessage(
          "Etwas ist kaputt oder tut nicht, was es soll"),
      "ui_support_report_hint": MessageLookupByLibrary.simpleMessage(
          "Um einen Beitrag oder ein Konto zu melden, nutze das Menü daran: So wissen wir genau, welches du meinst."),
      "ui_support_safety":
          MessageLookupByLibrary.simpleMessage("Sicherheit und Missbrauch"),
      "ui_support_status_detail": MessageLookupByLibrary.simpleMessage(
          "Ob Kyron für alle ausgefallen ist oder nur für dich"),
      "ui_text_size_large": MessageLookupByLibrary.simpleMessage("Groß"),
      "ui_text_size_larger": MessageLookupByLibrary.simpleMessage("Größer"),
      "ui_text_size_medium": MessageLookupByLibrary.simpleMessage("Mittel"),
      "ui_text_size_preview": MessageLookupByLibrary.simpleMessage(
          "Kyron ist ein Ort, um etwas Lesenswertes zu sagen."),
      "ui_text_size_small": MessageLookupByLibrary.simpleMessage("Klein"),
      "ui_theme_dark_detail":
          MessageLookupByLibrary.simpleMessage("Immer dunkel"),
      "ui_theme_dim": MessageLookupByLibrary.simpleMessage("Gedimmt"),
      "ui_theme_dim_detail": MessageLookupByLibrary.simpleMessage(
          "Ein weicheres Dunkel, blaugrau statt schwarz"),
      "ui_theme_light_detail":
          MessageLookupByLibrary.simpleMessage("Immer hell"),
      "ui_theme_system_detail": MessageLookupByLibrary.simpleMessage(
          "Der Hell- oder Dunkel-Einstellung des Telefons folgen"),
      "ui_unblock":
          MessageLookupByLibrary.simpleMessage("Blockierung aufheben"),
      "ui_unmute":
          MessageLookupByLibrary.simpleMessage("Stummschaltung aufheben"),
      "ui_verify_about": MessageLookupByLibrary.simpleMessage("Wer du bist"),
      "ui_verify_about_help": MessageLookupByLibrary.simpleMessage(
          "In deinen eigenen Worten, was die prüfende Person wissen sollte."),
      "ui_verify_about_hint": MessageLookupByLibrary.simpleMessage(
          "Ich schreibe hier und auf meiner eigenen Website über Vögel."),
      "ui_verify_add_link":
          MessageLookupByLibrary.simpleMessage("Weiteren Link hinzufügen"),
      "ui_verify_again": MessageLookupByLibrary.simpleMessage(
          "Du kannst ab {date} erneut fragen."),
      "ui_verify_ask":
          MessageLookupByLibrary.simpleMessage("Verifizierung beantragen"),
      "ui_verify_before":
          MessageLookupByLibrary.simpleMessage("Bevor du fragst"),
      "ui_verify_cat_creator": MessageLookupByLibrary.simpleMessage("Creator"),
      "ui_verify_cat_journalist":
          MessageLookupByLibrary.simpleMessage("Journalist:in"),
      "ui_verify_cat_org":
          MessageLookupByLibrary.simpleMessage("Organisation oder Marke"),
      "ui_verify_cat_other":
          MessageLookupByLibrary.simpleMessage("Etwas anderes"),
      "ui_verify_cat_public": MessageLookupByLibrary.simpleMessage(
          "Person des öffentlichen Lebens"),
      "ui_verify_denied": MessageLookupByLibrary.simpleMessage(
          "Antrag {number} wurde nicht genehmigt"),
      "ui_verify_done":
          MessageLookupByLibrary.simpleMessage("Du bist verifiziert"),
      "ui_verify_edit_profile":
          MessageLookupByLibrary.simpleMessage("Profil bearbeiten"),
      "ui_verify_email_enter_code":
          MessageLookupByLibrary.simpleMessage("Gib den 6-stelligen Code ein"),
      "ui_verify_email_resend_in": MessageLookupByLibrary.simpleMessage(
          "Code erneut senden in {seconds} Sekunden"),
      "ui_verify_email_sent_to": MessageLookupByLibrary.simpleMessage(
          "Wir haben ihn an {email} gesendet"),
      "ui_verify_email_verify":
          MessageLookupByLibrary.simpleMessage("Bestätigen"),
      "ui_verify_hero": MessageLookupByLibrary.simpleMessage(
          "Lass dich auf Kyron verifizieren"),
      "ui_verify_hero_1": MessageLookupByLibrary.simpleMessage("Lass dich"),
      "ui_verify_hero_2": MessageLookupByLibrary.simpleMessage("verifizieren"),
      "ui_verify_hero_3": MessageLookupByLibrary.simpleMessage("auf Kyron."),
      "ui_verify_intro": MessageLookupByLibrary.simpleMessage(
          "Das Abzeichen sagt, dass jemand aus dem Kyron-Team geprüft hat, dass dieses Konto ist, wer es zu sein behauptet. Es bringt keine zusätzliche Reichweite und ist nicht käuflich."),
      "ui_verify_keeps": MessageLookupByLibrary.simpleMessage(
          "Das Abzeichen bleibt, solange dein Name bleibt. Änderst du deinen Namen, verschwindet es, bis jemand den neuen prüft."),
      "ui_verify_link_first":
          MessageLookupByLibrary.simpleMessage("Wo wir es prüfen können"),
      "ui_verify_link_more":
          MessageLookupByLibrary.simpleMessage("Weiterer Link"),
      "ui_verify_links_help": MessageLookupByLibrary.simpleMessage(
          "Eine Website oder ein anderes Profil, das sagt, dass dieses Kyron-Konto dir gehört: Setze deinen Kyron-Namen oder einen Link zu deinem Profil darauf. Kyron fragt nie nach Ausweisdokumenten."),
      "ui_verify_load_failed": MessageLookupByLibrary.simpleMessage(
          "Dein Stand konnte nicht geladen werden"),
      "ui_verify_need_ticks": MessageLookupByLibrary.simpleMessage(
          "Alles oben braucht einen Haken, bevor du fragen kannst."),
      "ui_verify_req_age": MessageLookupByLibrary.simpleMessage(
          "Ein Konto, das mindestens {days} Tage alt ist"),
      "ui_verify_req_bio": MessageLookupByLibrary.simpleMessage(
          "Eine Bio, die sagt, wer du bist"),
      "ui_verify_req_name":
          MessageLookupByLibrary.simpleMessage("Dein Name im Profil"),
      "ui_verify_req_photo":
          MessageLookupByLibrary.simpleMessage("Ein Profilfoto"),
      "ui_verify_req_standing": MessageLookupByLibrary.simpleMessage(
          "Nichts in deiner Akte in den letzten {days} Tagen"),
      "ui_verify_sent": MessageLookupByLibrary.simpleMessage(
          "Gesendet. Ein Mensch sieht es sich an."),
      "ui_verify_since": MessageLookupByLibrary.simpleMessage("Seit {date}."),
      "ui_verify_step_ask": MessageLookupByLibrary.simpleMessage("Fragen"),
      "ui_verify_step_ask_detail": MessageLookupByLibrary.simpleMessage(
          "Wer du bist, und ein Link,\nder es beweist"),
      "ui_verify_step_badge":
          MessageLookupByLibrary.simpleMessage("Das Abzeichen"),
      "ui_verify_step_badge_detail": MessageLookupByLibrary.simpleMessage(
          "Neben deinem Namen,\nüberall, wo er steht"),
      "ui_verify_step_check":
          MessageLookupByLibrary.simpleMessage("Ein Mensch\nprüft"),
      "ui_verify_step_check_detail": MessageLookupByLibrary.simpleMessage(
          "Jemand aus dem Team\nfolgt deinen Links"),
      "ui_verify_title": MessageLookupByLibrary.simpleMessage("Verifizierung"),
      "ui_verify_waiting": MessageLookupByLibrary.simpleMessage(
          "Antrag {number} liegt bei einem Menschen"),
      "ui_verify_waiting_detail": MessageLookupByLibrary.simpleMessage(
          "Gesendet am {date}, als {category}. Du bekommst eine Benachrichtigung, wenn entschieden ist."),
      "ui_verify_withdraw":
          MessageLookupByLibrary.simpleMessage("Antrag zurückziehen"),
      "ui_verify_withdrawn":
          MessageLookupByLibrary.simpleMessage("Antrag zurückgezogen."),
      "ui_voice_finish_failed": MessageLookupByLibrary.simpleMessage(
          "Die Aufnahme konnte nicht abgeschlossen werden: {error}"),
      "ui_voice_limit":
          MessageLookupByLibrary.simpleMessage("Bis zu zehn Minuten."),
      "ui_voice_listening": MessageLookupByLibrary.simpleMessage("Hört zu …"),
      "ui_voice_no_mic": MessageLookupByLibrary.simpleMessage(
          "Kyron braucht die Berechtigung für das Mikrofon, um aufzunehmen. Du kannst sie in den Einstellungen deines Geräts erteilen."),
      "ui_voice_start_failed": MessageLookupByLibrary.simpleMessage(
          "Die Aufnahme konnte nicht gestartet werden: {error}"),
      "ui_2fa_title":
          MessageLookupByLibrary.simpleMessage("Zweistufige Anmeldung"),
      "ui_2fa_help": MessageLookupByLibrary.simpleMessage(
          "Ein Authenticator-Code für Team-Werkzeuge"),
      "ui_2fa_intro": MessageLookupByLibrary.simpleMessage(
          "Team-Werkzeuge verlangen zusätzlich zur Anmeldung einen Code aus einer Authenticator-App, damit ein gestohlenes Passwort allein nicht reicht."),
      "ui_2fa_on": MessageLookupByLibrary.simpleMessage(
          "Die zweistufige Anmeldung ist aktiv."),
      "ui_2fa_remove": MessageLookupByLibrary.simpleMessage("Entfernen"),
      "ui_2fa_set_up": MessageLookupByLibrary.simpleMessage("Einrichten"),
      "ui_2fa_scan": MessageLookupByLibrary.simpleMessage(
          "Scanne dies mit deiner Authenticator-App oder gib den Schlüssel unten ein. Füge ihn wenn möglich zu zwei Apps hinzu: Verlierst du deine einzige, musst du den Support bitten, ihn zu entfernen."),
      "ui_2fa_key":
          MessageLookupByLibrary.simpleMessage("Einrichtungsschlüssel"),
      "ui_2fa_copied":
          MessageLookupByLibrary.simpleMessage("Einrichtungsschlüssel kopiert"),
      "ui_2fa_confirm": MessageLookupByLibrary.simpleMessage("Bestätigen"),
      "ui_2fa_failed": MessageLookupByLibrary.simpleMessage(
          "Die Einrichtung konnte nicht gestartet werden. Versuche es erneut."),
      "ui_2fa_wrong": MessageLookupByLibrary.simpleMessage(
          "Dieser Code hat nicht funktioniert. Prüfe die Uhrzeit auf deinem Handy und versuche es erneut."),
      "ui_2fa_code": MessageLookupByLibrary.simpleMessage("6-stelliger Code"),
      "ui_2fa_enter": MessageLookupByLibrary.simpleMessage(
          "Gib den Code aus deiner Authenticator-App ein"),
      "ui_2fa_verify": MessageLookupByLibrary.simpleMessage("Bestätigen"),
      "ui_password_breached": MessageLookupByLibrary.simpleMessage(
          "Dieses Passwort ist in einem Datenleck aufgetaucht und gehört daher zu den ersten, die Angreifer ausprobieren. Wähle ein anderes."),
      "ui_wallet_title": MessageLookupByLibrary.simpleMessage("Wallet"),
      "ui_wallet_spendable": MessageLookupByLibrary.simpleMessage(
          "Verfügbare Münzen zum Ausgeben"),
      "ui_wallet_received": MessageLookupByLibrary.simpleMessage(
          "Gesamte Einnahmen aus Geschenken"),
      "ui_wallet_qualifying": MessageLookupByLibrary.simpleMessage(
          "Aus berechtigten Geschenken, vor der Auszahlungsprüfung"),
      "ui_wallet_available_earnings": MessageLookupByLibrary.simpleMessage(
          "Verfügbar nach Auszahlungssperren und Reservierungen"),
    };

final messageLookup = MessageLookup();
