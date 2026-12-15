import 'package:intl/message_lookup_by_library.dart';

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'da';

  Map<String, dynamic> get messages => _notInlinedMessages(_notInlinedMessages);
}

Map<String, dynamic> _notInlinedMessages(_) => <String, dynamic>{
      "aWordPhraseOrTag": MessageLookupByLibrary.simpleMessage(
        "Et ord, en sætning eller #tag",
      ),
      "about": MessageLookupByLibrary.simpleMessage("Om"),
      "addAnAnswer": MessageLookupByLibrary.simpleMessage("Tilføj et svar"),
      "addMoreLanguages": MessageLookupByLibrary.simpleMessage(
        "Tilføj flere sprog…",
      ),
      "agreeAndContinue": MessageLookupByLibrary.simpleMessage(
        "Accepter og fortsæt",
      ),
      "alreadyOnKyron":
          MessageLookupByLibrary.simpleMessage("Allerede på Kyron?"),
      "analytics_comments": MessageLookupByLibrary.simpleMessage("Kommentarer"),
      "analytics_distinct_people_not_opens":
          MessageLookupByLibrary.simpleMessage(
        "Unikke personer, ikke åbninger",
      ),
      "analytics_engagement":
          MessageLookupByLibrary.simpleMessage("Engagement"),
      "analytics_likes": MessageLookupByLibrary.simpleMessage("Likes"),
      "analytics_no_viewers_yet": MessageLookupByLibrary.simpleMessage(
        "Ingen seere endnu",
      ),
      "analytics_nobody_opened_post": MessageLookupByLibrary.simpleMessage(
        "Ingen har åbnet dette opslag endnu.",
      ),
      "analytics_posted": MessageLookupByLibrary.simpleMessage("Opslået"),
      "analytics_saves": MessageLookupByLibrary.simpleMessage("Gemte"),
      "analytics_viewers": MessageLookupByLibrary.simpleMessage("Seere"),
      "analytics_viewers_per_day": MessageLookupByLibrary.simpleMessage(
        "SEERE PR. DAG",
      ),
      "and": MessageLookupByLibrary.simpleMessage("og"),
      "answerNumber": (Object a0) => "Svar ${a0}",
      "arLens": MessageLookupByLibrary.simpleMessage("AR-linse"),
      "attachSystemLog": MessageLookupByLibrary.simpleMessage(
        "Vedhæft systemloggen",
      ),
      "audit_about_screen_12_mb_e39721d6": MessageLookupByLibrary.simpleMessage(
        "12 MB",
      ),
      "audit_about_subscreens_round_trip_64776b4c":
          MessageLookupByLibrary.simpleMessage("Tur-retur"),
      "audit_about_subscreens_support_kyron_so_a3a84d0f":
          MessageLookupByLibrary.simpleMessage("support@kyron.so"),
      "audit_about_subscreens_token_verification_7934e1f2":
          MessageLookupByLibrary.simpleMessage("TOKENVERIFIKATION"),
      "audit_ar_lens_screen_try_again_cdec8872":
          MessageLookupByLibrary.simpleMessage("Prøv igen"),
      "audit_browser_engine_window_stop_39c04883":
          MessageLookupByLibrary.simpleMessage("window.stop();"),
      "audit_browser_sheet_try_again_44bc94ba":
          MessageLookupByLibrary.simpleMessage("Prøv igen"),
      "audit_coming_soon_screen_starting_a_broadcast_now_would_put_you_in_ca771e8b":
          MessageLookupByLibrary.simpleMessage(
        "At starte en udsendelse nu ville placere dig i et rum, som ingen kunne",
      ),
      "audit_communities_screen_start_a_community_06c8ec4f":
          MessageLookupByLibrary.simpleMessage("Start et fællesskab"),
      "audit_communities_screen_what_is_it_for_optional_e7e82092":
          MessageLookupByLibrary.simpleMessage("Hvad er det til? (valgfrit)"),
      "audit_community_manage_screen_back_in_e495a750":
          MessageLookupByLibrary.simpleMessage("tilbage igen."),
      "audit_community_manage_screen_back_in_from_this_list_9496a4fd":
          MessageLookupByLibrary.simpleMessage("tilbage fra denne liste."),
      "audit_community_manage_screen_closing_it_f490fb09":
          MessageLookupByLibrary.simpleMessage("Lukker det"),
      "audit_community_screen_join_first_7798cafc":
          MessageLookupByLibrary.simpleMessage("bliv medlem først"),
      "audit_composer_screen_coming_soon_431fd23d":
          MessageLookupByLibrary.simpleMessage("kommer snart"),
      "audit_composer_screen_posting_as_you_45d69932":
          MessageLookupByLibrary.simpleMessage("Poster som dig"),
      "audit_create_fab_post_in_this_community_0a42daf2":
          MessageLookupByLibrary.simpleMessage("opslag i dette fællesskab"),
      "audit_drafts_screen_just_now_17a8d48a":
          MessageLookupByLibrary.simpleMessage(
        "Lige nu",
      ),
      "audit_empty_state_try_again_80ef48cd":
          MessageLookupByLibrary.simpleMessage(
        "Prøv igen",
      ),
      "audit_explore_screen_topic_1_83830b41":
          MessageLookupByLibrary.simpleMessage(
        "Emne 1",
      ),
      "audit_feed_canvas_for_you_aa3c510d":
          MessageLookupByLibrary.simpleMessage(
        "Til dig",
      ),
      "audit_forgot_password_screen_has_anything_65044193":
          MessageLookupByLibrary.simpleMessage("har noget."),
      "audit_forgot_password_screen_its_way_to_it_now_271a6cea":
          MessageLookupByLibrary.simpleMessage("er på vej nu."),
      "audit_google_button_not_bbd76526": MessageLookupByLibrary.simpleMessage(
        ", ikke",
      ),
      "audit_inline_video_am_i_moving_4618f78c":
          MessageLookupByLibrary.simpleMessage("bevægede jeg mig"),
      "audit_inline_video_turn_sound_off_97714bbc":
          MessageLookupByLibrary.simpleMessage("Slå lyden fra"),
      "audit_inline_video_turn_sound_on_83671c54":
          MessageLookupByLibrary.simpleMessage("Tænd for lyden"),
      "audit_interest_tabs_for_you_7ef9e823":
          MessageLookupByLibrary.simpleMessage(
        "Til dig",
      ),
      "audit_interest_tabs_your_tabs_c3ba148f":
          MessageLookupByLibrary.simpleMessage("Dine faner"),
      "audit_media_tray_alt_784030d4":
          MessageLookupByLibrary.simpleMessage("+ ALT"),
      "audit_mention_picker_sheet_try_again_fd5d5dd7":
          MessageLookupByLibrary.simpleMessage("Prøv igen"),
      "audit_password_requirements_symbol_322aed1e":
          MessageLookupByLibrary.simpleMessage("Symbol (!@#…)"),
      "audit_post_analytics_screen_viewers_per_day_5d881f10":
          MessageLookupByLibrary.simpleMessage("SEERE PR. DAG"),
      "audit_post_detail_screen_sublist_1_join_b0a5d508":
          MessageLookupByLibrary.simpleMessage(").sublist(1).join(\", "),
      "audit_post_list_view_could_not_load_4dd86c79":
          MessageLookupByLibrary.simpleMessage("kunne ikke indlæse"),
      "audit_post_options_sheet_this_post_99bfa981":
          MessageLookupByLibrary.simpleMessage("dette opslag"),
      "audit_post_text_a_b_780da9a1":
          MessageLookupByLibrary.simpleMessage("a#b"),
      "audit_report_screen_anything_to_add_optional_f0051fa4":
          MessageLookupByLibrary.simpleMessage("Noget at tilføje? (valgfrit)"),
      "audit_report_screen_this_post_820d9740":
          MessageLookupByLibrary.simpleMessage("dette opslag"),
      "audit_search_filter_sheet_from_an_account_f6a22687":
          MessageLookupByLibrary.simpleMessage("Fra en konto"),
      "audit_settings_screen_did_plc_abc_825b4f49":
          MessageLookupByLibrary.simpleMessage("did:plc:abc…"),
      "audit_settings_screen_log_out_0b39bfb2":
          MessageLookupByLibrary.simpleMessage("Log ud"),
      "audit_settings_screen_your_account_bcdf27af":
          MessageLookupByLibrary.simpleMessage("Din konto"),
      "audit_settings_subscreens_confirm_password_f0e1f449":
          MessageLookupByLibrary.simpleMessage("Bekræft adgangskode"),
      "audit_settings_subscreens_not_now_e1657fa9":
          MessageLookupByLibrary.simpleMessage("ikke nu"),
      "audit_skeleton_loading_18e82bcc": MessageLookupByLibrary.simpleMessage(
        "Indlæser…",
      ),
      "audit_sliding_drawer_content_kyron_v1_0_0_d696e73a":
          MessageLookupByLibrary.simpleMessage("Kyron v1.0.0"),
      "audit_story_pill_posting_bb613f87": MessageLookupByLibrary.simpleMessage(
        "Poster…",
      ),
      "audit_story_viewer_3h_ago_174dc80d":
          MessageLookupByLibrary.simpleMessage(
        "3 t. siden",
      ),
      "audit_story_viewer_copy_story_link_2bd1546c":
          MessageLookupByLibrary.simpleMessage("Kopiér historielink"),
      "audit_story_viewer_your_story_b706ecb4":
          MessageLookupByLibrary.simpleMessage("Din historie"),
      "audit_terms_gate_your_account_your_posts_and_what_you_tap_o_b0ad78ef":
          MessageLookupByLibrary.simpleMessage(
        "Din konto, dine opslag og hvad du trykker på, så",
      ),
      "audit_topic_picker_add_a_topic_25baaf8a":
          MessageLookupByLibrary.simpleMessage("Tilføj et emne"),
      "audit_url_preview_its_own_8b362f95":
          MessageLookupByLibrary.simpleMessage(
        "sin egen.",
      ),
      "authorBlocked": (Object a0) => "${a0} blokeret",
      "authorPostsHidden": (Object a0) => "Du vil ikke se opslag fra ${a0}",
      "block": MessageLookupByLibrary.simpleMessage("Bloker"),
      "blockAuthor": (Object a0) => "Bloker ${a0}?",
      "buildDetailsCopied": MessageLookupByLibrary.simpleMessage(
        "Byggeoplysninger kopieret",
      ),
      "bullet": MessageLookupByLibrary.simpleMessage("•"),
      "byContinuingAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "Ved at fortsætte accepterer du vores",
      ),
      "byContinuingAgreeTermsPrivacy": MessageLookupByLibrary.simpleMessage(
        "Ved at fortsætte accepterer du vores vilkår og privatlivspolitik",
      ),
      "bySigningUpAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "Ved at tilmelde dig accepterer du vores",
      ),
      "cancel": MessageLookupByLibrary.simpleMessage("Annuller"),
      "change": MessageLookupByLibrary.simpleMessage("Skift"),
      "changeEmail": MessageLookupByLibrary.simpleMessage("Ændr e-mail"),
      "checkEmailConfirm": MessageLookupByLibrary.simpleMessage(
        "Tjek din e-mail for at bekræfte din konto.",
      ),
      "checkKyronReachable": MessageLookupByLibrary.simpleMessage(
        "Kontroller, om Kyron er tilgængelig",
      ),
      "clear": MessageLookupByLibrary.simpleMessage("Ryd"),
      "close": MessageLookupByLibrary.simpleMessage("Luk"),
      "closeCommunity": (Object a0) => "Luk ${a0}?",
      "closeIt": MessageLookupByLibrary.simpleMessage("Luk den"),
      "closeThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Luk dette fællesskab",
      ),
      "communities": MessageLookupByLibrary.simpleMessage("Fællesskaber"),
      "communitiesEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "Find et på Opdag, eller start dit eget.",
      ),
      "composer_placeholder_hot_take": MessageLookupByLibrary.simpleMessage(
        "Kom med en skarp holdning (eller en lun)",
      ),
      "composer_placeholder_rattling": MessageLookupByLibrary.simpleMessage(
        "Hvad rumler rundt i dit hoved?",
      ),
      "composer_placeholder_say": MessageLookupByLibrary.simpleMessage(
        "Sig noget kun du kan sige…",
      ),
      "composer_placeholder_signal": MessageLookupByLibrary.simpleMessage(
        "Det her er dit signal — send det",
      ),
      "composer_placeholder_think": MessageLookupByLibrary.simpleMessage(
        "Skriv, tal eller tænk højt",
      ),
      "confirmPassword": MessageLookupByLibrary.simpleMessage(
        "Bekræft adgangskode",
      ),
      "contactSupport": MessageLookupByLibrary.simpleMessage("Kontakt support"),
      "contentLanguagesNotFilteringYet": MessageLookupByLibrary.simpleMessage(
        "Opslag bærer endnu ikke et sprog, så dette filtrerer ikke dit feed i dag. Dit valg gemmes til, når de gør.",
      ),
      "continueAction": MessageLookupByLibrary.simpleMessage("Fortsæt"),
      "continueWithEmail": MessageLookupByLibrary.simpleMessage(
        "Fortsæt med e-mail",
      ),
      "copy": MessageLookupByLibrary.simpleMessage("Kopier"),
      "copyReportInstead": MessageLookupByLibrary.simpleMessage(
        "Kopier rapporten i stedet",
      ),
      "couldNotOpenGoogleSignIn": (Object a0) =>
          "Kunne ikke åbne Google-login. ${a0}",
      "couldNotSignOut": (Object a0) => "Kunne ikke logge ud: ${a0}",
      "couldNotTakePicture": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke tage billedet.",
      ),
      "country_helper": MessageLookupByLibrary.simpleMessage(
          "Vises på din profil og under dine opslag."),
      "country_no_match":
          MessageLookupByLibrary.simpleMessage("Intet land matcher “{query}”."),
      "country_none": MessageLookupByLibrary.simpleMessage("Vis intet land"),
      "country_search": MessageLookupByLibrary.simpleMessage("Søg efter lande"),
      "country_shown": MessageLookupByLibrary.simpleMessage(
          "Vises på din profil og under dine opslag. Når du ser nogens opslag, tælles dit land med i deres Indsigt, kun i grupper på fem eller flere og aldrig med navn."),
      "country_suggested": MessageLookupByLibrary.simpleMessage(
          "Fra din telefons indstillinger"),
      "create": MessageLookupByLibrary.simpleMessage("Opret"),
      "createAccount": MessageLookupByLibrary.simpleMessage("Opret konto"),
      "createYourAccount":
          MessageLookupByLibrary.simpleMessage("Opret din konto"),
      "createYourProfile":
          MessageLookupByLibrary.simpleMessage("Opret din profil"),
      "create_ar_lens": MessageLookupByLibrary.simpleMessage("AR-linse"),
      "create_go_live": MessageLookupByLibrary.simpleMessage("Gå live"),
      "create_text_post": MessageLookupByLibrary.simpleMessage("Tekstopslag"),
      "create_voice_post": MessageLookupByLibrary.simpleMessage("Stemmeopslag"),
      "delete": MessageLookupByLibrary.simpleMessage("Slet"),
      "deleteThisComment": MessageLookupByLibrary.simpleMessage(
        "Slet denne kommentar?",
      ),
      "deleteThisPost":
          MessageLookupByLibrary.simpleMessage("Slet dette opslag?"),
      "describeAttachment": MessageLookupByLibrary.simpleMessage(
        "Beskriv denne vedhæftning",
      ),
      "description": MessageLookupByLibrary.simpleMessage("Beskrivelse"),
      "didCopied": MessageLookupByLibrary.simpleMessage(
        "DID kopieret til udklipsholder",
      ),
      "done": MessageLookupByLibrary.simpleMessage("Færdig"),
      "draft_close_composer_detail": MessageLookupByLibrary.simpleMessage(
        "Luk skrivefeltet med noget skrevet, og du vil få tilbudt et udkast.",
      ),
      "draft_days_ago":
          MessageLookupByLibrary.simpleMessage("{days} dage siden"),
      "draft_hours_ago": MessageLookupByLibrary.simpleMessage(
        "{hours} timer siden",
      ),
      "draft_just_now": MessageLookupByLibrary.simpleMessage("Lige nu"),
      "draft_minutes_ago": MessageLookupByLibrary.simpleMessage(
        "{minutes} minutter siden",
      ),
      "draft_nothing_empty": MessageLookupByLibrary.simpleMessage(
        "Intet skrevet endnu",
      ),
      "draft_poll_empty": MessageLookupByLibrary.simpleMessage(
        "En afstemning uden spørgsmål endnu",
      ),
      "draft_quote_empty": MessageLookupByLibrary.simpleMessage(
        "Et citat uden tekst endnu",
      ),
      "drafts": MessageLookupByLibrary.simpleMessage("Udkast"),
      "editProfile": MessageLookupByLibrary.simpleMessage("Rediger profil"),
      "email": MessageLookupByLibrary.simpleMessage("E-mail"),
      "emailNotifications": MessageLookupByLibrary.simpleMessage(
        "E-mail-notifikationer",
      ),
      "explore": MessageLookupByLibrary.simpleMessage("Udforsk"),
      "faceTrackingUnavailable": MessageLookupByLibrary.simpleMessage(
        "Ansigtssporing er ikke tilgængelig på denne enhed.",
      ),
      "feedTagDetail": (Object a0) =>
          "Der er endnu ikke blevet postet under #${a0}.",
      "follow_author": MessageLookupByLibrary.simpleMessage("Følg {name}"),
      "followers": MessageLookupByLibrary.simpleMessage("Følgere"),
      "following": MessageLookupByLibrary.simpleMessage("Følger"),
      "forgotPassword":
          MessageLookupByLibrary.simpleMessage("Glemt adgangskode?"),
      "gettingHelp": MessageLookupByLibrary.simpleMessage("Får hjælp"),
      "googleContinue":
          MessageLookupByLibrary.simpleMessage("Fortsæt med Google"),
      "googleSignIn":
          MessageLookupByLibrary.simpleMessage("Log ind med Google"),
      "googleSignInDesktopExplanation": (Object a0) =>
          "Google afleverer det færdige login til Kyron via et link, som kun Android og iOS kan svare på, så på ${a0} ville browseren ikke have noget sted at returnere det til.\\n\\nHvis du allerede har en Kyron-konto via Google, brug Fortsæt med e-mail med den samme adresse og tryk på Glemt adgangskode — det vil sende dig et link til at oprette en adgangskode.",
      "googleSignInNeedsPhoneApp": MessageLookupByLibrary.simpleMessage(
        "Google-login kræver telefonappen",
      ),
      "googleSignUp": MessageLookupByLibrary.simpleMessage(
        "Tilmeld dig med Google",
      ),
      "guidesAndAnswers": MessageLookupByLibrary.simpleMessage(
        "Vejledninger og svar på almindelige spørgsmål",
      ),
      "handle": MessageLookupByLibrary.simpleMessage("brugernavn"),
      "helpAndSupport": MessageLookupByLibrary.simpleMessage("Hjælp & support"),
      "helpCentre": MessageLookupByLibrary.simpleMessage("Hjælpecenter"),
      "home": MessageLookupByLibrary.simpleMessage("Hjem"),
      "inOneLine": MessageLookupByLibrary.simpleMessage("På én linje"),
      "ins_account": MessageLookupByLibrary.simpleMessage("Din konto"),
      "ins_act_community":
          MessageLookupByLibrary.simpleMessage("Åbn fællesskabet"),
      "ins_act_post": MessageLookupByLibrary.simpleMessage("Skriv et opslag"),
      "ins_act_post_open": MessageLookupByLibrary.simpleMessage("Se opslaget"),
      "ins_act_profile":
          MessageLookupByLibrary.simpleMessage("Rediger din profil"),
      "ins_active": MessageLookupByLibrary.simpleMessage("Hvornår de er der"),
      "ins_active_note":
          MessageLookupByLibrary.simpleMessage("I din tidszone."),
      "ins_ages": MessageLookupByLibrary.simpleMessage("Aldre"),
      "ins_ages_note": MessageLookupByLibrary.simpleMessage(
          "Ud af de {known} nåede personer, der har angivet en fødselsdag."),
      "ins_chart":
          MessageLookupByLibrary.simpleMessage("Personer nået pr. dag"),
      "ins_communities":
          MessageLookupByLibrary.simpleMessage("Fællesskaber de er i"),
      "ins_countries": MessageLookupByLibrary.simpleMessage("Lande"),
      "ins_countries_note": MessageLookupByLibrary.simpleMessage(
          "Fra de {known} nåede personer, der har et land på deres profil."),
      "ins_days": MessageLookupByLibrary.simpleMessage("Seneste {days} dage"),
      "ins_failed":
          MessageLookupByLibrary.simpleMessage("Indsigt kunne ikke indlæses"),
      "ins_followers": MessageLookupByLibrary.simpleMessage("Følgere"),
      "ins_group_small": MessageLookupByLibrary.simpleMessage(
          "Ingen gruppe er stor nok til at blive vist endnu."),
      "ins_grow": MessageLookupByLibrary.simpleMessage("Sådan vokser du"),
      "ins_interests": MessageLookupByLibrary.simpleMessage("Emner de følger"),
      "ins_likes": MessageLookupByLibrary.simpleMessage("Synes godt om"),
      "ins_new": MessageLookupByLibrary.simpleMessage("Ny"),
      "ins_new_followers": MessageLookupByLibrary.simpleMessage("Nye følgere"),
      "ins_no_posts_reached": MessageLookupByLibrary.simpleMessage(
          "Ingen af dine opslag nåede nogen i denne periode."),
      "ins_non_followers":
          MessageLookupByLibrary.simpleMessage("Følger dig ikke"),
      "ins_not_collected_city": MessageLookupByLibrary.simpleMessage(
          "Landene er dem, folk har valgt på deres profiler. Kyron indsamler ingens by eller køn, så der er intet at vise for dem."),
      "ins_opens": MessageLookupByLibrary.simpleMessage("Åbninger"),
      "ins_post_line": MessageLookupByLibrary.simpleMessage(
          "{reach} nået · {likes} synes godt om · {replies} svar"),
      "ins_reach": MessageLookupByLibrary.simpleMessage("Personer nået"),
      "ins_reach_note": MessageLookupByLibrary.simpleMessage(
          "Hver person tælles én gang: vist eller åbnede et af dine opslag for første gang. Nye følgere følger dig stadig; stoppede følgere tælles ikke."),
      "ins_replies": MessageLookupByLibrary.simpleMessage("Svar"),
      "ins_reposts": MessageLookupByLibrary.simpleMessage("Reposts"),
      "ins_saves": MessageLookupByLibrary.simpleMessage("Gemte"),
      "ins_small": MessageLookupByLibrary.simpleMessage(
          "Hvem dit publikum er, vises, når {floor} personer har set dine opslag i perioden. Færre end det, og det kunne pege på en bestemt person."),
      "ins_small_title":
          MessageLookupByLibrary.simpleMessage("Ikke nok personer endnu"),
      "ins_sum_mostly_followers": MessageLookupByLibrary.simpleMessage(
          "{pct} % af dem følger dig allerede: dine opslag når mest folk, der kender dig."),
      "ins_sum_mostly_strangers": MessageLookupByLibrary.simpleMessage(
          "{pct} % af dem følger dig ikke endnu: dine opslag bliver fundet."),
      "ins_sum_reach_down_pct": MessageLookupByLibrary.simpleMessage(
          "Du nåede {reach} personer, {pct} % færre end perioden før."),
      "ins_sum_reach_first": MessageLookupByLibrary.simpleMessage(
          "Du nåede {reach} personer de seneste {days} dage."),
      "ins_sum_reach_flat": MessageLookupByLibrary.simpleMessage(
          "Du nåede {reach} personer, omtrent lige så mange som perioden før."),
      "ins_sum_reach_none": MessageLookupByLibrary.simpleMessage(
          "Ingen nye har set dine opslag de seneste {days} dage."),
      "ins_sum_reach_up_pct": MessageLookupByLibrary.simpleMessage(
          "Du nåede {reach} personer, {pct} % flere end perioden før."),
      "ins_sum_reach_up_times": MessageLookupByLibrary.simpleMessage(
          "Du nåede {reach} personer, {times}× så mange som perioden før."),
      "ins_sum_top_interest": MessageLookupByLibrary.simpleMessage(
          "Flere af dem følger {name} end noget andet emne."),
      "ins_tab_audience": MessageLookupByLibrary.simpleMessage("Publikum"),
      "ins_tab_overview": MessageLookupByLibrary.simpleMessage("Overblik"),
      "ins_tip_add_avatar": MessageLookupByLibrary.simpleMessage(
          "Folk, der finder et af dine opslag, ser på din profil, før de følger. Et ansigt eller et logo fortæller dem, at der er nogen."),
      "ins_tip_add_avatar_t":
          MessageLookupByLibrary.simpleMessage("Tilføj et profilbillede"),
      "ins_tip_add_bio": MessageLookupByLibrary.simpleMessage(
          "Sig på én linje, hvad du slår op om, så en fremmed ved, hvad det giver at følge dig."),
      "ins_tip_add_bio_t": MessageLookupByLibrary.simpleMessage("Skriv en bio"),
      "ins_tip_add_topics": MessageLookupByLibrary.simpleMessage(
          "{without} af dine {total} opslag havde intet emne. Et emne sætter et opslag i emnets feed og foran dem, der følger det."),
      "ins_tip_add_topics_t":
          MessageLookupByLibrary.simpleMessage("Tilføj emner til dine opslag"),
      "ins_tip_answer_comments": MessageLookupByLibrary.simpleMessage(
          "{received} personer svarede på dine opslag, og du besvarede {answered}. De gad allerede skrive: et svar gør en læser til en stamgæst."),
      "ins_tip_answer_comments_t":
          MessageLookupByLibrary.simpleMessage("Besvar dine svar"),
      "ins_tip_best_time": MessageLookupByLibrary.simpleMessage(
          "Dit publikum er mest aktivt {when}. Et opslag lige før har folk, der tager imod det."),
      "ins_tip_best_time_t":
          MessageLookupByLibrary.simpleMessage("Slå op, når de er der"),
      "ins_tip_convert_strangers": MessageLookupByLibrary.simpleMessage(
          "{reached} personer, der ikke følger dig, så dine opslag, og {gained} fulgte. Lad din bio og dine nyeste opslag sige, hvad de kan forvente af dig."),
      "ins_tip_convert_strangers_t":
          MessageLookupByLibrary.simpleMessage("Gør læsere til følgere"),
      "ins_tip_more_like_top": MessageLookupByLibrary.simpleMessage(
          "Ét opslag nåede {times}× så mange som dine andre plejer. Se, hvad det gjorde anderledes, og gør mere af det."),
      "ins_tip_more_like_top_t":
          MessageLookupByLibrary.simpleMessage("Gør mere af det, der virkede"),
      "ins_tip_post_in_community": MessageLookupByLibrary.simpleMessage(
          "Mange af dem, der ser dine opslag, er i {name}. At slå op der sætter dig foran resten af det."),
      "ins_tip_post_in_community_t":
          MessageLookupByLibrary.simpleMessage("Slå op i {name}"),
      "ins_tip_post_more": MessageLookupByLibrary.simpleMessage(
          "Du slog op {posts} gange på {days} dage. Hvert opslag er en ny chance for at blive fundet, og en fast rytme holder dig i dine følgeres feeds."),
      "ins_tip_post_more_t":
          MessageLookupByLibrary.simpleMessage("Slå oftere op"),
      "ins_tip_post_something": MessageLookupByLibrary.simpleMessage(
          "Du har ikke slået noget op de seneste {days} dage. Intet når nogen uden et opslag."),
      "ins_tip_post_something_t":
          MessageLookupByLibrary.simpleMessage("Slå noget op"),
      "ins_title": MessageLookupByLibrary.simpleMessage("Indsigt"),
      "ins_top_posts": MessageLookupByLibrary.simpleMessage("Top-opslag"),
      "ins_vs_before": MessageLookupByLibrary.simpleMessage(
          "I forhold til de {days} dage før"),
      "interest_add":
          MessageLookupByLibrary.simpleMessage("Tilføj en interesse"),
      "interest_drag_to_reorder": MessageLookupByLibrary.simpleMessage(
        "Træk for at ændre rækkefølge",
      ),
      "interest_five_tabs_limit": MessageLookupByLibrary.simpleMessage(
        "Fem faner er det meste, striben kan indeholde. Fjern en for at tilføje en anden.",
      ),
      "interest_following": MessageLookupByLibrary.simpleMessage("Følger"),
      "interest_for_you": MessageLookupByLibrary.simpleMessage("Til dig"),
      "interest_hashtags_detail": MessageLookupByLibrary.simpleMessage(
        "Hashtags dukker op her, når folk begynder at bruge dem.",
      ),
      "interest_trending_now": MessageLookupByLibrary.simpleMessage(
        "Populært lige nu",
      ),
      "interest_videos": MessageLookupByLibrary.simpleMessage("Videoer"),
      "interest_your_tabs": MessageLookupByLibrary.simpleMessage("Dine faner"),
      "itDisappearsForBoth": MessageLookupByLibrary.simpleMessage(
        "Det forsvinder for jer begge.",
      ),
      "itWillBeRemoved": MessageLookupByLibrary.simpleMessage(
        "Det fjernes fra tråden.",
      ),
      "join": MessageLookupByLibrary.simpleMessage("Deltag"),
      "keepEditing": MessageLookupByLibrary.simpleMessage("Fortsæt redigering"),
      "kyron": MessageLookupByLibrary.simpleMessage("Kyron"),
      "kyronWordsStillBeingTranslated": MessageLookupByLibrary.simpleMessage(
          "Kyrons skærme er på dit sprog. Hvis et ord lyder forkert, så fortæl os det via Send feedback."),
      "lagosDesign": MessageLookupByLibrary.simpleMessage("Lagos Design"),
      "languages": MessageLookupByLibrary.simpleMessage("Sprog"),
      "leave": MessageLookupByLibrary.simpleMessage("Forlad"),
      "leaveCommunity": (Object a0) => "Forlad ${a0}?",
      "letBackIn": MessageLookupByLibrary.simpleMessage("Lad ind igen"),
      "literal1PageOpen": MessageLookupByLibrary.simpleMessage("1 side åben"),
      "literaladdAClip": MessageLookupByLibrary.simpleMessage("Tilføj et klip"),
      "literaladdAGif": MessageLookupByLibrary.simpleMessage("Tilføj en GIF"),
      "literaladdAHashtag": MessageLookupByLibrary.simpleMessage(
        "Tilføj et hashtag",
      ),
      "literaladdAPhoto":
          MessageLookupByLibrary.simpleMessage("Tilføj et foto"),
      "literaladdAPoll": MessageLookupByLibrary.simpleMessage(
        "Tilføj en afstemning",
      ),
      "literaladdAVideo":
          MessageLookupByLibrary.simpleMessage("Tilføj en video"),
      "literaladdAnInterest": MessageLookupByLibrary.simpleMessage(
        "Tilføj en interesse",
      ),
      "literaladdLabelAsATab": (Object a0) => "Tilføj ${a0} som en fane",
      "literalappLanguage": MessageLookupByLibrary.simpleMessage("App-sprog"),
      "literalappVersion": MessageLookupByLibrary.simpleMessage("App-version"),
      "literalblockAuthor": (Object a0) => "Bloker ${a0}",
      "literalblockAuthor2": (Object a0) => "Bloker ${a0}?",
      "literalblockThisAccount": MessageLookupByLibrary.simpleMessage(
        "Bloker denne konto?",
      ),
      "literalcancelReply":
          MessageLookupByLibrary.simpleMessage("Annuller svar"),
      "literalcheckAgain": MessageLookupByLibrary.simpleMessage("Tjek igen"),
      "literalchooseFromGallery": MessageLookupByLibrary.simpleMessage(
        "Vælg fra galleri",
      ),
      "literalclearCache": MessageLookupByLibrary.simpleMessage("Ryd cache"),
      "literalcloseAllPages": MessageLookupByLibrary.simpleMessage(
        "Luk alle sider",
      ),
      "literalcloseTabLabel": (Object a0) => "Luk ${a0}",
      "literalcloseTheBrowser": MessageLookupByLibrary.simpleMessage(
        "Luk browseren",
      ),
      "literalcloseWidgetCommunityName": (Object a0) => "Luk ${a0}?",
      "literalcontactSupport": MessageLookupByLibrary.simpleMessage(
        "Kontakt support",
      ),
      "literalcontentLanguages": MessageLookupByLibrary.simpleMessage(
        "Indholdssprog",
      ),
      "literalcopyLink": MessageLookupByLibrary.simpleMessage("Kopier link"),
      "literalcopyLinkToPost": MessageLookupByLibrary.simpleMessage(
        "Kopiér link til opslag",
      ),
      "literalcopyPostText": MessageLookupByLibrary.simpleMessage(
        "Kopiér opslagstekst",
      ),
      "literalcopyText": MessageLookupByLibrary.simpleMessage("Kopiér tekst"),
      "literalcouldNotLoadCommunities": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse fællesskaber",
      ),
      "literalcouldNotLoadGifs": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse GIF'er",
      ),
      "literalcouldNotLoadNotifications": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse notifikationer",
      ),
      "literalcouldNotLoadTheMembers": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse medlemmerne",
      ),
      "literalcouldNotLoadThesePosts": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse disse opslag",
      ),
      "literalcouldNotLoadThisConversation":
          MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse denne samtale",
      ),
      "literalcouldNotLoadThisList": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse denne liste",
      ),
      "literalcouldNotLoadThisPost": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse dette opslag",
      ),
      "literalcouldNotLoadThisReply": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse dette svar",
      ),
      "literalcouldNotLoadTrendingTags": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse populære tags",
      ),
      "literalcouldNotLoadYourCommunities":
          MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse dine fællesskaber",
      ),
      "literalcouldNotLoadYourMessages": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse dine beskeder",
      ),
      "literalcouldNotOpenThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke åbne dette fællesskab",
      ),
      "literalcouldNotPostThatReply": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke poste det svar.",
      ),
      "literalcouldNotSearch": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke søge",
      ),
      "literalcouldNotSignOutDescribeapierrorE": (Object a0) =>
          "Kunne ikke logge ud: ${a0}",
      "literalcountPagesOpen": (Object a0) => "${a0} sider åbne",
      "literalcoverPhoto":
          MessageLookupByLibrary.simpleMessage("Forsidebillede"),
      "literaldataSaver":
          MessageLookupByLibrary.simpleMessage("Databesparelse"),
      "literaldeletePost": MessageLookupByLibrary.simpleMessage("Slet opslag"),
      "literaldiscoverPeople":
          MessageLookupByLibrary.simpleMessage("Opdag folk"),
      "literaldoNotReply": MessageLookupByLibrary.simpleMessage("Svar ikke"),
      "literaldraftSaved": MessageLookupByLibrary.simpleMessage("Udkast gemt"),
      "literalfeedbackCannotBeSentRightNow":
          MessageLookupByLibrary.simpleMessage(
        "Feedback kan ikke sendes lige nu",
      ),
      "literalfirstyearIndex": (Object a0) => "${a0}",
      "literalfontSize":
          MessageLookupByLibrary.simpleMessage("Skriftstørrelse"),
      "literalgifsAreNotSetUp": MessageLookupByLibrary.simpleMessage(
        "GIF'er er ikke sat op",
      ),
      "literalhandItToAnotherApp": MessageLookupByLibrary.simpleMessage(
        "Overgiv det til en anden app",
      ),
      "literalhidePassword": MessageLookupByLibrary.simpleMessage(
        "Skjul adgangskode",
      ),
      "literalhideThisPost": MessageLookupByLibrary.simpleMessage(
        "Skjul dette opslag",
      ),
      "literalhidesItAndTellsUsToShowFewerLikeIt":
          MessageLookupByLibrary.simpleMessage(
        "Skjuler det og fortæller os at vise færre lignende",
      ),
      "literalhowToBehave": MessageLookupByLibrary.simpleMessage(
        "Hvordan man opfører sig",
      ),
      "literalindex1": (Object a0) => "${a0}",
      "literalkeepTyping": MessageLookupByLibrary.simpleMessage(
        "Bliv ved med at skrive",
      ),
      "literalkyronDidNotAnswer": MessageLookupByLibrary.simpleMessage(
        "Kyron svarede ikke",
      ),
      "literallabelCount": (Object a0, Object a1) => "${a0}, ${a1}",
      "literallabelDate": (Object a0) => "\\${a0} dato",
      "literalleaveCommunityName": (Object a0) => "Forlad ${a0}?",
      "literallensNameFaceLens": (Object a0) => "${a0}, ansigtslinse",
      "literallikedPosts": MessageLookupByLibrary.simpleMessage(
        "Opslag du synes godt om",
      ),
      "literallinkCopied":
          MessageLookupByLibrary.simpleMessage("Link kopieret"),
      "literalmakeAModerator": MessageLookupByLibrary.simpleMessage(
        "Gør til moderator",
      ),
      "literalmuteAuthor": (Object a0) => "Dæmp ${a0}",
      "literalmuteThisThread": MessageLookupByLibrary.simpleMessage(
        "Dæmp denne tråd",
      ),
      "literalmuteWordsOrTags": MessageLookupByLibrary.simpleMessage(
        "Dæmp ord eller tags",
      ),
      "literalmutedAndBlockedAccounts": MessageLookupByLibrary.simpleMessage(
        "Dæmpede og blokerede konti",
      ),
      "literalmutedYouWillNotBeNotified": MessageLookupByLibrary.simpleMessage(
        "Dæmpet. Du vil ikke blive underrettet.",
      ),
      "literalnoAppOnThisDeviceOpensUriSchemeLinks": (Object a0) =>
          "Ingen app på denne enhed åbner ${a0}-links.",
      "literalnoBrowserOnThisDeviceTookThatLink":
          MessageLookupByLibrary.simpleMessage(
        "Ingen browser på denne enhed tog det link.",
      ),
      "literalnoDidYet":
          MessageLookupByLibrary.simpleMessage("Ingen DID endnu"),
      "literalnoDrafts": MessageLookupByLibrary.simpleMessage("Ingen udkast"),
      "literalnoInterestsYet": MessageLookupByLibrary.simpleMessage(
        "Ingen interesser endnu",
      ),
      "literalnoLikesYet": MessageLookupByLibrary.simpleMessage(
        "Ingen likes endnu",
      ),
      "literalnoMessagesYet": MessageLookupByLibrary.simpleMessage(
        "Ingen beskeder endnu",
      ),
      "literalnoNewFollowers": MessageLookupByLibrary.simpleMessage(
        "Ingen nye følgere",
      ),
      "literalnoPostsYet": MessageLookupByLibrary.simpleMessage(
        "Ingen opslag endnu",
      ),
      "literalnoRepliesYet": MessageLookupByLibrary.simpleMessage(
        "Ingen svar endnu",
      ),
      "literalnoRepostsYet": MessageLookupByLibrary.simpleMessage(
        "Ingen delinger endnu",
      ),
      "literalnoTrendingTagMatchesThat": MessageLookupByLibrary.simpleMessage(
        "Ingen populære tags matcher det",
      ),
      "literalnobodyFound":
          MessageLookupByLibrary.simpleMessage("Ingen fundet"),
      "literalnobodyHasBeenRemoved": MessageLookupByLibrary.simpleMessage(
        "Ingen er blevet fjernet",
      ),
      "literalnobodyHereYet": MessageLookupByLibrary.simpleMessage(
        "Ingen her endnu",
      ),
      "literalnormalised": (Object a0) => "#${a0}",
      "literalnotInterestedInThis": MessageLookupByLibrary.simpleMessage(
        "Ikke interesseret i dette",
      ),
      "literalnothingFound":
          MessageLookupByLibrary.simpleMessage("Intet fundet"),
      "literalnothingIsTrendingYet": MessageLookupByLibrary.simpleMessage(
        "Intet er populært endnu",
      ),
      "literalnothingLoggedYet": MessageLookupByLibrary.simpleMessage(
        "Intet logget endnu",
      ),
      "literalnothingMatched": MessageLookupByLibrary.simpleMessage(
        "Intet matchede",
      ),
      "literalnothingMuted":
          MessageLookupByLibrary.simpleMessage("Intet dæmpet"),
      "literalnothingToLookAtYet": MessageLookupByLibrary.simpleMessage(
        "Intet at kigge på endnu",
      ),
      "literalnothingUnread":
          MessageLookupByLibrary.simpleMessage("Intet ulæst"),
      "literalonlyTheOwnerCanChangeThis": MessageLookupByLibrary.simpleMessage(
        "Kun ejeren kan ændre dette",
      ),
      "literalopenReply": MessageLookupByLibrary.simpleMessage("Åbn svar"),
      "literalopenTheMailFromKyron": MessageLookupByLibrary.simpleMessage(
        "Åbn mailen fra Kyron",
      ),
      "literalpasswordLogin": MessageLookupByLibrary.simpleMessage(
        "Adgangskode & login",
      ),
      "literalpostInCommunityName": (Object a0) => "Opslå i ${a0}",
      "literalpostInWidgetCommunityName": (Object a0) => "Opslå i ${a0}",
      "literalpostItWithYourOwnWordsAboveIt":
          MessageLookupByLibrary.simpleMessage(
        "Opslå det med dine egne ord over det",
      ),
      "literalprimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "Primært sprog",
      ),
      "literalpushNotifications": MessageLookupByLibrary.simpleMessage(
        "Push-notifikationer",
      ),
      "literalreading": MessageLookupByLibrary.simpleMessage("Læser…"),
      "literalrecordAVoicePost": MessageLookupByLibrary.simpleMessage(
        "Optag et stemmeopslag",
      ),
      "literalrecordAgain": MessageLookupByLibrary.simpleMessage("Optag igen"),
      "literalremoveAsModerator": MessageLookupByLibrary.simpleMessage(
        "Fjern som moderator",
      ),
      "literalremoveFromCommunity": MessageLookupByLibrary.simpleMessage(
        "Fjern fra fællesskabet",
      ),
      "literalremoveFromSaved": MessageLookupByLibrary.simpleMessage(
        "Fjern fra gemte",
      ),
      "literalremoveLabel": (Object a0) => "Fjern ${a0}",
      "literalremoveLanguageEnglishname": (Object a0) => "Fjern ${a0}",
      "literalremoveMemberDisplayname": (Object a0) => "Fjern ${a0}?",
      "literalremoveThePoll": MessageLookupByLibrary.simpleMessage(
        "Fjern afstemningen",
      ),
      "literalremoveThisAnswer": MessageLookupByLibrary.simpleMessage(
        "Fjern dette svar",
      ),
      "literalremoveThisConversation": MessageLookupByLibrary.simpleMessage(
        "Fjern denne samtale",
      ),
      "literalremoveThisPoll": MessageLookupByLibrary.simpleMessage(
        "Fjern denne afstemning",
      ),
      "literalreportAuthor": (Object a0) => "Indberet ${a0}",
      "literalreportPost":
          MessageLookupByLibrary.simpleMessage("Indberet opslag"),
      "literalresendCode":
          MessageLookupByLibrary.simpleMessage("Send koden igen"),
      "literalsavedPosts": MessageLookupByLibrary.simpleMessage("Gemte opslag"),
      "literalsaySomething": MessageLookupByLibrary.simpleMessage("Sig noget"),
      "literalsaySomethingToWidgetCommunityName": (Object a0) =>
          "Sig noget til ${a0}",
      "literalsearchFailed": MessageLookupByLibrary.simpleMessage(
        "Søgning mislykkedes",
      ),
      "literalsendAgain": MessageLookupByLibrary.simpleMessage("Send igen"),
      "literalsendAgainInCooldownS": (Object a0) => "Send igen om ${a0}s",
      "literalsendFeedback":
          MessageLookupByLibrary.simpleMessage("Giv feedback"),
      "literalsendTheLink": MessageLookupByLibrary.simpleMessage("Send linket"),
      "literalsentItIsReportFiledNumber": (Object a0) =>
          "Sendt. Det er rapport #${a0}.",
      "literalsetAPasswordAndCarryOn": MessageLookupByLibrary.simpleMessage(
        "Vælg en adgangskode og fortsæt",
      ),
      "literalshareTheLogWithSupport": MessageLookupByLibrary.simpleMessage(
        "Del loggen med support",
      ),
      "literalshareThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Del dette fællesskab",
      ),
      "literalshareThisPage": MessageLookupByLibrary.simpleMessage(
        "Del denne side",
      ),
      "literalshareThisProfile": MessageLookupByLibrary.simpleMessage(
        "Del denne profil",
      ),
      "literalshareVia": MessageLookupByLibrary.simpleMessage("Del via…"),
      "literalshareWithAQuote": MessageLookupByLibrary.simpleMessage(
        "Del med et citat",
      ),
      "literalshowMorePostsLikeThis": MessageLookupByLibrary.simpleMessage(
        "Vis flere opslag som dette",
      ),
      "literalshowPassword": MessageLookupByLibrary.simpleMessage(
        "Vis adgangskode",
      ),
      "literalshowResults":
          MessageLookupByLibrary.simpleMessage("Vis resultater"),
      "literalstartACommunity": MessageLookupByLibrary.simpleMessage(
        "Start et fællesskab",
      ),
      "literalstartRecording": MessageLookupByLibrary.simpleMessage(
        "Start optagelse",
      ),
      "literalstopLoading":
          MessageLookupByLibrary.simpleMessage("Stop indlæsning"),
      "literalstopSeeingThisPostAndRepliesToIt":
          MessageLookupByLibrary.simpleMessage(
        "Stop med at se dette opslag og svarene på det",
      ),
      "literalstoriesRibbonStoriesLengthItems": (Object a0) =>
          "Stories-bånd, ${a0} elementer",
      "literalswitchCamera":
          MessageLookupByLibrary.simpleMessage("Skift kamera"),
      "literaltagSomeone": MessageLookupByLibrary.simpleMessage("Tag nogen"),
      "literaltakeAPicture":
          MessageLookupByLibrary.simpleMessage("Tag et billede"),
      "literaltapTheBannerOrThePictureToChangeIt":
          MessageLookupByLibrary.simpleMessage(
        "Tryk på banneret eller billedet for at ændre det",
      ),
      "literaltapTheLinkInsideIt": MessageLookupByLibrary.simpleMessage(
        "Tryk på linket indeni",
      ),
      "literaltapToAddAPhotoAndACover": MessageLookupByLibrary.simpleMessage(
        "Tryk for at tilføje et foto og et cover",
      ),
      "literalthatDidNotGoThroughTryAgain":
          MessageLookupByLibrary.simpleMessage(
        "Det gik ikke igennem. Prøv igen.",
      ),
      "literalthatGifCouldNotBeDownloaded":
          MessageLookupByLibrary.simpleMessage(
        "Den GIF kunne ikke downloades.",
      ),
      "literalthatLinkIsNotOneThisCanOpen":
          MessageLookupByLibrary.simpleMessage(
        "Det link er ikke et, som denne kan åbne.",
      ),
      "literaltheCameraIsClosed": MessageLookupByLibrary.simpleMessage(
        "Kameraet er lukket",
      ),
      "literalthisCommunity": MessageLookupByLibrary.simpleMessage(
        "Dette fællesskab",
      ),
      "literalthisReplyIsGone": MessageLookupByLibrary.simpleMessage(
        "Dette svar er væk",
      ),
      "literaltranslatePost": MessageLookupByLibrary.simpleMessage(
        "Oversæt opslag",
      ),
      "literalturnSoundOff":
          MessageLookupByLibrary.simpleMessage("Slå lyden fra"),
      "literalturnSoundOn":
          MessageLookupByLibrary.simpleMessage("Tænd for lyden"),
      "literaluseOneOfOurs": MessageLookupByLibrary.simpleMessage(
        "Brug et af vores",
      ),
      "literalverificationCodeResent": MessageLookupByLibrary.simpleMessage(
        "Bekræftelseskode sendt igen.",
      ),
      "literalverificationFailedDescribeapierrorE": (Object a0) =>
          "Verificering mislykkedes: ${a0}",
      "literalverifyEmail":
          MessageLookupByLibrary.simpleMessage("Bekræft e-mail"),
      "literalviewersLikesSavesAndComments":
          MessageLookupByLibrary.simpleMessage(
        "Seere, likes, gemte og kommentarer",
      ),
      "literalwhatKyronKeeps": MessageLookupByLibrary.simpleMessage(
        "Hvad Kyron beholder",
      ),
      "literalwhatThisAppHasBeenDoing": MessageLookupByLibrary.simpleMessage(
        "Hvad denne app har lavet",
      ),
      "literalwhatYouDidWhatYouExpectedWhatHappened":
          MessageLookupByLibrary.simpleMessage(
        "Hvad du gjorde, hvad du forventede, hvad der skete ",
      ),
      "literalwhatYouPostIsYours": MessageLookupByLibrary.simpleMessage(
        "Det, du poster, er dit",
      ),
      "literalwhetherKyronIsReachableRightNow":
          MessageLookupByLibrary.simpleMessage(
              "Om Kyron er tilgængelig lige nu"),
      "literalwhoCanReply":
          MessageLookupByLibrary.simpleMessage("Hvem kan svare"),
      "literalwhoDoYouWantToTag": MessageLookupByLibrary.simpleMessage(
        "Hvem vil du tagge?",
      ),
      "literalyouAlreadyFollowEveryTrendingTag":
          MessageLookupByLibrary.simpleMessage(
        "Du følger allerede alle populære tags",
      ),
      "literalyouAreAllCaughtUp": MessageLookupByLibrary.simpleMessage(
        "Du er helt ajour",
      ),
      "literalyouAreNotInAnyCommunities": MessageLookupByLibrary.simpleMessage(
        "Du er ikke medlem af nogen fællesskaber",
      ),
      "literalyouAreSignedOut": MessageLookupByLibrary.simpleMessage(
        "Du er logget ud.",
      ),
      "literalyouExampleCom": MessageLookupByLibrary.simpleMessage(
        "you@example.com",
      ),
      "literalyouHaveLeftCommunityName": (Object a0) => "Du har forladt ${a0}",
      "literalyouHaveNotPostedYet": MessageLookupByLibrary.simpleMessage(
        "Du har ikke postet endnu",
      ),
      "loadMore": MessageLookupByLibrary.simpleMessage("Indlæs mere"),
      "logCleared": MessageLookupByLibrary.simpleMessage("Log ryddet"),
      "logCopied": MessageLookupByLibrary.simpleMessage("Log kopieret"),
      "logIn": MessageLookupByLibrary.simpleMessage("Log ind"),
      "logOut": MessageLookupByLibrary.simpleMessage("Log ud"),
      "logOutQuestion": MessageLookupByLibrary.simpleMessage("Log ud?"),
      "login": MessageLookupByLibrary.simpleMessage("Log ind"),
      "loginFailed": MessageLookupByLibrary.simpleMessage(
        "Login mislykkedes. Tjek dine oplysninger.",
      ),
      "manage": MessageLookupByLibrary.simpleMessage("Administrer"),
      "menu": MessageLookupByLibrary.simpleMessage("Menu"),
      "message": MessageLookupByLibrary.simpleMessage("Besked"),
      "messages": MessageLookupByLibrary.simpleMessage("Beskeder"),
      "messagesCaughtUp": MessageLookupByLibrary.simpleMessage(
        "Hver samtale er opdateret.",
      ),
      "messagesNoMessages": MessageLookupByLibrary.simpleMessage(
        "Åbn nogens profil og tryk 'Besked' for at starte en samtale.",
      ),
      "mute": MessageLookupByLibrary.simpleMessage("Dæmp"),
      "mutedAndBlocked":
          MessageLookupByLibrary.simpleMessage("Dæmpet og blokeret"),
      "mutedWordsAndTags": MessageLookupByLibrary.simpleMessage(
        "Dæmpede ord og tags",
      ),
      "name": MessageLookupByLibrary.simpleMessage("Navn"),
      "nameScreen": MessageLookupByLibrary.simpleMessage("<name> Skærm"),
      "newEmailAddress":
          MessageLookupByLibrary.simpleMessage("Ny e-mailadresse"),
      "newPassword": MessageLookupByLibrary.simpleMessage("Ny adgangskode"),
      "ui_note_read_more": MessageLookupByLibrary.simpleMessage("Læs mere"),
      "ui_post_note": MessageLookupByLibrary.simpleMessage("Note"),
      "ui_post_note_title":
          MessageLookupByLibrary.simpleMessage("Titel (valgfri)"),
      "ui_post_note_body":
          MessageLookupByLibrary.simpleMessage("Begynd at skrive…"),
      "newPost": MessageLookupByLibrary.simpleMessage("Nyt opslag"),
      "normalised": (Object a0) => "#\\${a0}",
      "notNow": MessageLookupByLibrary.simpleMessage("Ikke nu"),
      "notSentTapRetry": MessageLookupByLibrary.simpleMessage(
        "Ikke sendt. Tryk for at prøve igen",
      ),
      "nothingMatchesQuery": (Object a0) => "Intet på Kyron matcher \"${a0}\"",
      "nothingToCopy": MessageLookupByLibrary.simpleMessage("Intet at kopiere"),
      "notificationEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "Likes, svar og nye følgere lander her, efterhånden som de kommer.",
      ),
      "notificationFollowersDetail": MessageLookupByLibrary.simpleMessage(
        "Folk der følger dig vises her.",
      ),
      "notificationLikesDetail": MessageLookupByLibrary.simpleMessage(
        "Når nogen synes om et af dine opslag, vises det her.",
      ),
      "notificationRepliesDetail": MessageLookupByLibrary.simpleMessage(
        "Svar på dine opslag lander her.",
      ),
      "notificationRepostsDetail": MessageLookupByLibrary.simpleMessage(
        "Når nogen deler dit opslag, vises det her.",
      ),
      "notifications": MessageLookupByLibrary.simpleMessage("Notifikationer"),
      "openInBrowser": MessageLookupByLibrary.simpleMessage("Åbn i browser"),
      "or": MessageLookupByLibrary.simpleMessage("eller"),
      "pageNotFound": MessageLookupByLibrary.simpleMessage(
        "Siden blev ikke fundet",
      ),
      "password": MessageLookupByLibrary.simpleMessage("Adgangskode"),
      "passwordTooShort": MessageLookupByLibrary.simpleMessage(
        "Adgangskode for kort",
      ),
      "pickYourInterests": MessageLookupByLibrary.simpleMessage(
        "Vælg dine interesser",
      ),
      "post": MessageLookupByLibrary.simpleMessage("Opslag"),
      "postAnalytics": MessageLookupByLibrary.simpleMessage("Opslagsanalyse"),
      "postInCommunity": (Object a0) => "Opslå i ${a0}",
      "postItSayItShowIt": MessageLookupByLibrary.simpleMessage(
        "Opslå det, sig det, vis det.",
      ),
      "postTextCopied": MessageLookupByLibrary.simpleMessage(
        "Opslagstekst kopieret",
      ),
      "privacyPolicy":
          MessageLookupByLibrary.simpleMessage("Privatlivspolitik"),
      "profileUpdated":
          MessageLookupByLibrary.simpleMessage("Profil opdateret"),
      "profile_bio": MessageLookupByLibrary.simpleMessage("Bio"),
      "profile_country": MessageLookupByLibrary.simpleMessage("Land"),
      "profile_display_name":
          MessageLookupByLibrary.simpleMessage("Visningsnavn"),
      "profile_location": MessageLookupByLibrary.simpleMessage("Beliggenhed"),
      "profile_tap_to_change": MessageLookupByLibrary.simpleMessage(
        "Tryk for at ændre",
      ),
      "profile_website": MessageLookupByLibrary.simpleMessage("Hjemmeside"),
      "pushNotifications": MessageLookupByLibrary.simpleMessage(
        "Push-notifikationer",
      ),
      "quote": MessageLookupByLibrary.simpleMessage("Citer"),
      "quotePost": MessageLookupByLibrary.simpleMessage("Citer opslag"),
      "reachAPerson": MessageLookupByLibrary.simpleMessage("Kontakt en person"),
      "remove": MessageLookupByLibrary.simpleMessage("Fjern"),
      "removeConversation": MessageLookupByLibrary.simpleMessage(
        "Fjern denne samtale?",
      ),
      "removeMember": (Object a0) => "Fjern ${a0}?",
      "removeMessage":
          MessageLookupByLibrary.simpleMessage("Fjern denne besked?"),
      "repliesFollowsMentions": MessageLookupByLibrary.simpleMessage(
        "Svar, følgere og omtaler",
      ),
      "repliesPolicy": (Object a0) => "Svar: ${a0}",
      "reply": MessageLookupByLibrary.simpleMessage("Svar"),
      "reply_anyone":
          MessageLookupByLibrary.simpleMessage("Alle kan interagere"),
      "reply_anyone_can_see": MessageLookupByLibrary.simpleMessage(
        "Alle kan stadig se, dele og citere dette opslag.",
      ),
      "reply_anyone_detail": MessageLookupByLibrary.simpleMessage(
        "Alle på Kyron kan svare på dette opslag.",
      ),
      "reply_followers": MessageLookupByLibrary.simpleMessage(
        "Folk, der følger dig",
      ),
      "reply_followers_detail": MessageLookupByLibrary.simpleMessage(
        "Kun folk, der følger dig, kan svare på dette opslag.",
      ),
      "reply_mentioned":
          MessageLookupByLibrary.simpleMessage("Personer du nævner"),
      "reply_mentioned_detail": MessageLookupByLibrary.simpleMessage(
        "Kun de personer, du nævner med @ i dette opslag, kan svare.",
      ),
      "reply_nobody": MessageLookupByLibrary.simpleMessage("Ingen kan svare"),
      "reply_nobody_detail": MessageLookupByLibrary.simpleMessage(
        "Svar er slået fra. Du kan stadig svare.",
      ),
      "reply_who_can_reply": MessageLookupByLibrary.simpleMessage(
        "Hvem kan svare?",
      ),
      "report": MessageLookupByLibrary.simpleMessage("Indberet"),
      "reportCopied": MessageLookupByLibrary.simpleMessage(
        "Rapport kopieret. Indsæt den i en e-mail til support.",
      ),
      "reportSent": MessageLookupByLibrary.simpleMessage("Rapport sendt"),
      "repost": MessageLookupByLibrary.simpleMessage("Del igen"),
      "reset": MessageLookupByLibrary.simpleMessage("Nulstil"),
      "resetPassword": MessageLookupByLibrary.simpleMessage(
        "Nulstil din adgangskode",
      ),
      "retry": MessageLookupByLibrary.simpleMessage("Prøv igen"),
      "save": MessageLookupByLibrary.simpleMessage("Gem"),
      "saveDraft": MessageLookupByLibrary.simpleMessage("Gem udkast"),
      "saySomething": (Object a0) => "Sig noget til ${a0}",
      "search": MessageLookupByLibrary.simpleMessage("Søg"),
      "searchByNameOrHandle": MessageLookupByLibrary.simpleMessage(
        "Søg efter navn eller handle",
      ),
      "searchCommunities": MessageLookupByLibrary.simpleMessage(
        "Søg i fællesskaber",
      ),
      "searchGIFs": MessageLookupByLibrary.simpleMessage("Søg GIF'er"),
      "searchLanguages": MessageLookupByLibrary.simpleMessage("Søg sprog"),
      "searchTrendingTags": MessageLookupByLibrary.simpleMessage(
        "Søg populære tags",
      ),
      "securityAlerts": MessageLookupByLibrary.simpleMessage(
        "Sikkerhedsadvarsler og kontoforandringer",
      ),
      "selectAppLanguage": MessageLookupByLibrary.simpleMessage(
        "Vælg hvilket sprog der skal bruges til appens brugergrænseflade.",
      ),
      "selectContentLanguages": MessageLookupByLibrary.simpleMessage(
        "Vælg hvilke sprog du ønsker, at dine abonnerede feeds skal indeholde. Hvis ingen vælges, vises alle sprog.",
      ),
      "selectPrimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "Vælg dit foretrukne sprog til oversættelser i dit feed.",
      ),
      "send": MessageLookupByLibrary.simpleMessage("Send"),
      "sendConfirmation":
          MessageLookupByLibrary.simpleMessage("Send bekræftelse"),
      "sendErrorReport":
          MessageLookupByLibrary.simpleMessage("Send fejlrapport"),
      "sendFeedback": MessageLookupByLibrary.simpleMessage("Giv feedback"),
      "sendReport": MessageLookupByLibrary.simpleMessage("Send rapport"),
      "sendToSupport": MessageLookupByLibrary.simpleMessage("Send til support"),
      "serviceStatus":
          MessageLookupByLibrary.simpleMessage("Tjenestens status"),
      "settings": MessageLookupByLibrary.simpleMessage("Indstillinger"),
      "shareAppLog": MessageLookupByLibrary.simpleMessage(
        "Del app-loggen med support",
      ),
      "signInToKyron": MessageLookupByLibrary.simpleMessage("Log ind på Kyron"),
      "signedInAs": MessageLookupByLibrary.simpleMessage("Logget ind som"),
      "signupFailed": (Object a0) => "Tilmelding mislykkedes: ${a0}",
      "stay": MessageLookupByLibrary.simpleMessage("Bliv"),
      "supportEarlyExplanation": MessageLookupByLibrary.simpleMessage(
        "Kyron er tidligt i udviklingen, og den hurtigste måde at komme i kontakt med nogen, der faktisk kan løse et problem, er at oprette en issue. Angiv, hvad du lavede, og hvad der skete i stedet.",
      ),
      "supportInboxNotYet": MessageLookupByLibrary.simpleMessage(
        "Der er endnu ingen supportindbakke i appen, så denne skærm peger på det sted, der faktisk overvåges, i stedet for en formular, der fører ingen vegne.",
      ),
      "systemLog": MessageLookupByLibrary.simpleMessage("Systemlog"),
      "tellMissingBroken": MessageLookupByLibrary.simpleMessage(
        "Fortæl os, hvad der mangler eller er ødelagt",
      ),
      "terms": MessageLookupByLibrary.simpleMessage("Vilkår"),
      "textVoiceVideoPeopleRooms": MessageLookupByLibrary.simpleMessage(
        "Tekst, tale og video, menneskene der laver dem, og de rum, hvor de taler.",
      ),
      "theComposerNoPostButton": MessageLookupByLibrary.simpleMessage(
        "Skrivefeltet har ingen 'Post'-knap",
      ),
      "theme_dark": MessageLookupByLibrary.simpleMessage("Mørkt"),
      "theme_dark_detail": MessageLookupByLibrary.simpleMessage("Altid mørkt"),
      "theme_dim": MessageLookupByLibrary.simpleMessage("Dæmpet"),
      "theme_dim_detail": MessageLookupByLibrary.simpleMessage(
        "Et blødere mørkt tema, blågrå i stedet for sort",
      ),
      "theme_light": MessageLookupByLibrary.simpleMessage("Lyst"),
      "theme_light_detail": MessageLookupByLibrary.simpleMessage("Altid lyst"),
      "theme_system": MessageLookupByLibrary.simpleMessage("System"),
      "theme_system_detail": MessageLookupByLibrary.simpleMessage(
        "Følg telefonens eget lys- eller mørkeindstilling",
      ),
      "translate": MessageLookupByLibrary.simpleMessage("Oversæt"),
      "translationNotBuiltYet": MessageLookupByLibrary.simpleMessage(
        "Oversættelse er ikke opbygget endnu. Intet i dit feed er oversat i dag; dette huskes til, når det er.",
      ),
      "translation_description": MessageLookupByLibrary.simpleMessage(
          "Dette ændrer Kyrons egne ord, de dele af brugerfladen som Flutter selv tegner, datoer og tal samt den retning appen lægges ud i for sprog, der skrives fra højre mod venstre."),
      "tryAgain": MessageLookupByLibrary.simpleMessage("Prøv igen"),
      "ui_about_privacy_policy": MessageLookupByLibrary.simpleMessage(
        "Privatlivspolitik",
      ),
      "ui_about_terms_of_service": MessageLookupByLibrary.simpleMessage(
        "Brugsbetingelser",
      ),
      "ui_account": MessageLookupByLibrary.simpleMessage("Konto"),
      "ui_after": MessageLookupByLibrary.simpleMessage("Efter"),
      "ui_app_device": MessageLookupByLibrary.simpleMessage("App & enhed"),
      "ui_appeal_hint": MessageLookupByLibrary.simpleMessage(
          "Jeg citerede svindlen for at advare folk."),
      "ui_appeal_intro": MessageLookupByLibrary.simpleMessage(
          "Forklar, hvorfor du mener, at afgørelsen var forkert: hvad opslaget betød, hvad teamet kan have overset, eller hvorfor reglen ikke passer. En anden end den, der traf afgørelsen, læser det."),
      "ui_appeal_label": MessageLookupByLibrary.simpleMessage("Din klage"),
      "ui_appeal_rules": MessageLookupByLibrary.simpleMessage(
          "Skriv mindst \$count tegn. Du kan klage over hver afgørelse én gang."),
      "ui_appeal_send": MessageLookupByLibrary.simpleMessage("Send klage"),
      "ui_appeal_sent": MessageLookupByLibrary.simpleMessage(
          "Klagen er sendt. Du får en notifikation, når der er truffet en afgørelse."),
      "ui_appeal_title":
          MessageLookupByLibrary.simpleMessage("Klage over sag \$number"),
      "ui_appearance": MessageLookupByLibrary.simpleMessage("Udseende"),
      "ui_appearance_detail": MessageLookupByLibrary.simpleMessage(
        "Lys, mørk eller hvad end telefonen er sat til",
      ),
      "ui_before": MessageLookupByLibrary.simpleMessage("Før"),
      "ui_block_detail": MessageLookupByLibrary.simpleMessage(
        "Ingen af jer vil se den anden på Kyron, og ethvert follow mellem jer fjernes. De får ikke besked.",
      ),
      "ui_carrying": MessageLookupByLibrary.simpleMessage("Bærer"),
      "ui_cchat_about":
          MessageLookupByLibrary.simpleMessage("Hvad den er til (valgfrit)"),
      "ui_cchat_announcements":
          MessageLookupByLibrary.simpleMessage("Kun moderatorer kan skrive"),
      "ui_cchat_announcements_detail": MessageLookupByLibrary.simpleMessage(
          "Til meddelelser. Alle i fællesskabet kan stadig læse og reagere."),
      "ui_cchat_attach": MessageLookupByLibrary.simpleMessage(
          "Tilføj et foto eller en afstemning"),
      "ui_cchat_attach_gallery":
          MessageLookupByLibrary.simpleMessage("Fotos og videoer"),
      "ui_cchat_close": MessageLookupByLibrary.simpleMessage("Luk chat"),
      "ui_cchat_close_detail": MessageLookupByLibrary.simpleMessage(
          "Ingen vil kunne læse eller skrive i den. Det kan ikke fortrydes."),
      "ui_cchat_close_title":
          MessageLookupByLibrary.simpleMessage("Luk denne chat?"),
      "ui_cchat_copied": MessageLookupByLibrary.simpleMessage("Kopieret"),
      "ui_cchat_delete_other": MessageLookupByLibrary.simpleMessage(
          "Beskeden fjernes for alle. Kyron gemmer en kopi til gennemgang."),
      "ui_cchat_delete_own": MessageLookupByLibrary.simpleMessage(
          "Beskeden fjernes for alle i chatten."),
      "ui_cchat_edit": MessageLookupByLibrary.simpleMessage("Rediger chat"),
      "ui_cchat_edit_message": MessageLookupByLibrary.simpleMessage("Rediger"),
      "ui_cchat_edited": MessageLookupByLibrary.simpleMessage("redigeret"),
      "ui_cchat_editing":
          MessageLookupByLibrary.simpleMessage("Du redigerer din besked"),
      "ui_cchat_failed":
          MessageLookupByLibrary.simpleMessage("Kunne ikke åbne denne chat."),
      "ui_cchat_heading": MessageLookupByLibrary.simpleMessage("Chats"),
      "ui_cchat_join": MessageLookupByLibrary.simpleMessage("Deltag i chat"),
      "ui_cchat_join_community": MessageLookupByLibrary.simpleMessage(
          "Bliv medlem af fællesskabet for at se og deltage i dets chats."),
      "ui_cchat_joined":
          MessageLookupByLibrary.simpleMessage("\$count har tilmeldt sig"),
      "ui_cchat_leave": MessageLookupByLibrary.simpleMessage("Forlad chat"),
      "ui_cchat_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Du kan stadig læse den, så længe du er i fællesskabet."),
      "ui_cchat_moderators_only": MessageLookupByLibrary.simpleMessage(
          "Kun ejeren og moderatorerne kan skrive her."),
      "ui_cchat_mute": MessageLookupByLibrary.simpleMessage("Slå lyd fra"),
      "ui_cchat_mute_detail": MessageLookupByLibrary.simpleMessage(
          "Ingen notifikationer fra den, og den tælles ikke med i Beskeder."),
      "ui_cchat_name": MessageLookupByLibrary.simpleMessage("Chattens navn"),
      "ui_cchat_new": MessageLookupByLibrary.simpleMessage("Ny chat"),
      "ui_cchat_none":
          MessageLookupByLibrary.simpleMessage("Ingen chats endnu."),
      "ui_cchat_none_mod": MessageLookupByLibrary.simpleMessage(
          "Ingen chats endnu. Åbn en for fællesskabet."),
      "ui_cchat_not_encrypted": MessageLookupByLibrary.simpleMessage(
          "Fællesskabschats er ikke end-to-end-krypterede. Fællesskabets moderatorer og Kyron kan læse dem."),
      "ui_cchat_pin": MessageLookupByLibrary.simpleMessage("Fastgør øverst"),
      "ui_cchat_poll_add":
          MessageLookupByLibrary.simpleMessage("Tilføj et svar"),
      "ui_cchat_poll_close":
          MessageLookupByLibrary.simpleMessage("Luk afstemning"),
      "ui_cchat_poll_closed": MessageLookupByLibrary.simpleMessage("Lukket"),
      "ui_cchat_poll_detail": MessageLookupByLibrary.simpleMessage(
          "Alle kan se, hvor mange der valgte hvert svar, aldrig hvem."),
      "ui_cchat_poll_multiple":
          MessageLookupByLibrary.simpleMessage("Lad folk vælge flere"),
      "ui_cchat_poll_new":
          MessageLookupByLibrary.simpleMessage("Ny afstemning"),
      "ui_cchat_poll_one": MessageLookupByLibrary.simpleMessage("Vælg ét"),
      "ui_cchat_poll_option": MessageLookupByLibrary.simpleMessage("Svar \$n"),
      "ui_cchat_poll_preview":
          MessageLookupByLibrary.simpleMessage("Afstemning: \$question"),
      "ui_cchat_poll_question":
          MessageLookupByLibrary.simpleMessage("Spørgsmål"),
      "ui_cchat_poll_repeated": MessageLookupByLibrary.simpleMessage(
          "Hvert svar må kun være med én gang i en afstemning."),
      "ui_cchat_poll_several":
          MessageLookupByLibrary.simpleMessage("Vælg ét eller flere"),
      "ui_cchat_poll_voters":
          MessageLookupByLibrary.simpleMessage("\$count har svaret"),
      "ui_cchat_search":
          MessageLookupByLibrary.simpleMessage("Søg i denne chat"),
      "ui_cchat_search_hint":
          MessageLookupByLibrary.simpleMessage("Søg i denne chat"),
      "ui_cchat_search_none":
          MessageLookupByLibrary.simpleMessage("Intet fundet."),
      "ui_cchat_shut": MessageLookupByLibrary.simpleMessage(
          "Du kan ikke længere se denne chat."),
      "ui_cchat_slow": MessageLookupByLibrary.simpleMessage("Langsom tilstand"),
      "ui_cchat_slow_detail": MessageLookupByLibrary.simpleMessage(
          "Hvor længe man venter mellem beskeder. Gælder ikke moderatorer."),
      "ui_cchat_slow_hour": MessageLookupByLibrary.simpleMessage("1 time"),
      "ui_cchat_slow_minutes":
          MessageLookupByLibrary.simpleMessage("\$n minutter"),
      "ui_cchat_slow_mode": MessageLookupByLibrary.simpleMessage(
          "Langsom tilstand: én besked hvert \$seconds. sekund"),
      "ui_cchat_slow_off": MessageLookupByLibrary.simpleMessage("Fra"),
      "ui_cchat_slow_seconds":
          MessageLookupByLibrary.simpleMessage("\$n sekunder"),
      "ui_cchat_spectator": MessageLookupByLibrary.simpleMessage(
          "Du kan læse og reagere som tilskuer. Deltag for at skrive."),
      "ui_cchat_too_far": MessageLookupByLibrary.simpleMessage(
          "Den besked ligger for langt tilbage til at blive vist."),
      "ui_cchat_too_large": MessageLookupByLibrary.simpleMessage(
          "Noget, du valgte, er for stort til at sende og blev udeladt."),
      "ui_cchat_unmute": MessageLookupByLibrary.simpleMessage("Slå lyd til"),
      "ui_cchat_unpin": MessageLookupByLibrary.simpleMessage("Frigør"),
      "ui_cchat_voice":
          MessageLookupByLibrary.simpleMessage("Optag en talebesked"),
      "ui_cchat_you": MessageLookupByLibrary.simpleMessage("Dig"),
      "ui_communities": MessageLookupByLibrary.simpleMessage("Fællesskaber"),
      "ui_communities_screen_what_is_it_for_optional_39b687":
          MessageLookupByLibrary.simpleMessage("Hvad er det til? (valgfrit)"),
      "ui_community_posts": MessageLookupByLibrary.simpleMessage("Opslag:"),
      "ui_content_display": MessageLookupByLibrary.simpleMessage(
        "Indhold & visning",
      ),
      "ui_could_not_load_feed": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse dit feed",
      ),
      "ui_could_not_load_liked_posts": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse dine likede opslag",
      ),
      "ui_could_not_load_profile": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse din profil",
      ),
      "ui_could_not_load_saved_posts": MessageLookupByLibrary.simpleMessage(
        "Kunne ikke indlæse dine gemte opslag",
      ),
      "ui_decentralized_id": MessageLookupByLibrary.simpleMessage(
        "Decentraliseret ID",
      ),
      "ui_diagnostics": MessageLookupByLibrary.simpleMessage("Diagnostik"),
      "ui_dm_groups": MessageLookupByLibrary.simpleMessage("Grupper"),
      "ui_dm_groups_none":
          MessageLookupByLibrary.simpleMessage("Ingen grupper"),
      "ui_dm_groups_none_detail": MessageLookupByLibrary.simpleMessage(
          "Grupper, du er med i, og communitychats, du deltager i, vises her."),
      "ui_dm_pin_limit": MessageLookupByLibrary.simpleMessage(
          "Du kan fastgøre op til \$count chats. Frigør en først."),
      "ui_dm_pinned": MessageLookupByLibrary.simpleMessage("Fastgjort"),
      "ui_drawer_liked": MessageLookupByLibrary.simpleMessage("Synes godt om"),
      "ui_drawer_saved": MessageLookupByLibrary.simpleMessage("Gemte"),
      "ui_feed_empty": MessageLookupByLibrary.simpleMessage("Intet her endnu"),
      "ui_feed_following_detail": MessageLookupByLibrary.simpleMessage(
        "Følg nogle få konti, så vises deres opslag her.",
      ),
      "ui_feed_following_empty": MessageLookupByLibrary.simpleMessage(
        "Intet fra de personer, du følger",
      ),
      "ui_feed_for_you_detail": MessageLookupByLibrary.simpleMessage(
        "Opslag vises her, efterhånden som folk skriver dem.",
      ),
      "ui_feed_signal_fading": MessageLookupByLibrary.simpleMessage("Svækkes"),
      "ui_feed_signal_less":
          MessageLookupByLibrary.simpleMessage("Ikke interesseret"),
      "ui_feed_signal_more":
          MessageLookupByLibrary.simpleMessage("Vis flere som dette"),
      "ui_feed_signal_removed": MessageLookupByLibrary.simpleMessage("Fjernet"),
      "ui_feed_signals":
          MessageLookupByLibrary.simpleMessage("Dine feedsignaler"),
      "ui_feed_signals_empty": MessageLookupByLibrary.simpleMessage(
          "Tryk på Vis flere opslag som dette eller Ikke interesseret i dette på et opslag, så vises det her."),
      "ui_feed_signals_empty_title":
          MessageLookupByLibrary.simpleMessage("Intet her endnu"),
      "ui_feed_signals_help": MessageLookupByLibrary.simpleMessage(
          "Hvad Vis mere og Ikke interesseret fortæller dine feeds"),
      "ui_feed_signals_intro": MessageLookupByLibrary.simpleMessage(
          "De former Hjem og Udforsk, mest efter hvad hvert opslag handlede om. Hvert signal svækkes til det halve hver måned og tæller ikke efter seks. Fjern et for at stoppe det nu."),
      "ui_feed_videos_detail": MessageLookupByLibrary.simpleMessage(
        "Opslag med et klip vises her.",
      ),
      "ui_feed_videos_empty": MessageLookupByLibrary.simpleMessage(
        "Ingen videoer endnu",
      ),
      "ui_feedback": MessageLookupByLibrary.simpleMessage("Feedback"),
      "ui_find_people_on_kyron": MessageLookupByLibrary.simpleMessage(
        "Find folk på Kyron",
      ),
      "ui_from_account": MessageLookupByLibrary.simpleMessage("Fra en konto"),
      "ui_group_add": MessageLookupByLibrary.simpleMessage("Tilføj personer"),
      "ui_group_add_action": MessageLookupByLibrary.simpleMessage("Tilføj"),
      "ui_group_add_name":
          MessageLookupByLibrary.simpleMessage("Tilføj gruppenavn"),
      "ui_group_dismiss": MessageLookupByLibrary.simpleMessage("Afvis"),
      "ui_group_e2ee": MessageLookupByLibrary.simpleMessage(
          "Beskeder i denne gruppe er end-to-end-krypterede, ligesom alle andre samtaler."),
      "ui_group_event_added":
          MessageLookupByLibrary.simpleMessage("\$actor tilføjede \$users"),
      "ui_group_event_admin": MessageLookupByLibrary.simpleMessage(
          "\$actor gjorde \$users til admin"),
      "ui_group_event_created":
          MessageLookupByLibrary.simpleMessage("\$actor oprettede gruppen"),
      "ui_group_event_join_member": MessageLookupByLibrary.simpleMessage(
          "\$actor lod nye personer deltage som medlemmer"),
      "ui_group_event_join_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor lod nye personer deltage som tilskuere"),
      "ui_group_event_left":
          MessageLookupByLibrary.simpleMessage("\$actor forlod gruppen"),
      "ui_group_event_member": MessageLookupByLibrary.simpleMessage(
          "\$actor gjorde \$users til medlem"),
      "ui_group_event_owner": MessageLookupByLibrary.simpleMessage(
          "\$actor gjorde \$users til ejer"),
      "ui_group_event_removed":
          MessageLookupByLibrary.simpleMessage("\$actor fjernede \$users"),
      "ui_group_event_renamed": MessageLookupByLibrary.simpleMessage(
          "\$actor omdøbte gruppen til \$title"),
      "ui_group_event_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor gjorde \$users til tilskuer"),
      "ui_group_full": MessageLookupByLibrary.simpleMessage(
          "En gruppe kan højst have \$count personer."),
      "ui_group_hand_raised": MessageLookupByLibrary.simpleMessage(
          "Hånden er rakt op. Administratorerne har fået besked."),
      "ui_group_hands":
          MessageLookupByLibrary.simpleMessage("\$count vil gerne skrive"),
      "ui_group_hands_heading":
          MessageLookupByLibrary.simpleMessage("Vil gerne skrive"),
      "ui_group_join_spectators": MessageLookupByLibrary.simpleMessage(
          "Personer, der tilføjes senere, deltager som tilskuere"),
      "ui_group_leave": MessageLookupByLibrary.simpleMessage("Forlad gruppen"),
      "ui_group_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Den forsvinder fra din liste, og du ser ikke, hvad der bliver sagt bagefter. Nogen skal tilføje dig igen."),
      "ui_group_leave_title":
          MessageLookupByLibrary.simpleMessage("Forlad denne gruppe?"),
      "ui_group_let_write":
          MessageLookupByLibrary.simpleMessage("Lad dem skrive"),
      "ui_group_lower_hand":
          MessageLookupByLibrary.simpleMessage("Tag hånden ned"),
      "ui_group_make_admin":
          MessageLookupByLibrary.simpleMessage("Gør til admin"),
      "ui_group_make_owner":
          MessageLookupByLibrary.simpleMessage("Gør til ejer"),
      "ui_group_make_spectator":
          MessageLookupByLibrary.simpleMessage("Gør til tilskuer"),
      "ui_group_member_count":
          MessageLookupByLibrary.simpleMessage("\$count medlemmer"),
      "ui_group_members": MessageLookupByLibrary.simpleMessage("Medlemmer"),
      "ui_group_name": MessageLookupByLibrary.simpleMessage("Gruppenavn"),
      "ui_group_name_first":
          MessageLookupByLibrary.simpleMessage("Giv gruppen et navn først."),
      "ui_group_new": MessageLookupByLibrary.simpleMessage("Opret gruppechat"),
      "ui_group_owner_detail": MessageLookupByLibrary.simpleMessage(
          "Der er én ejer. Du forbliver admin."),
      "ui_group_owner_title":
          MessageLookupByLibrary.simpleMessage("Gøre \$name til ejer?"),
      "ui_group_raise_hand":
          MessageLookupByLibrary.simpleMessage("Ræk hånden op"),
      "ui_group_remove":
          MessageLookupByLibrary.simpleMessage("Fjern fra gruppen"),
      "ui_group_remove_admin":
          MessageLookupByLibrary.simpleMessage("Fjern som admin"),
      "ui_group_removed": MessageLookupByLibrary.simpleMessage(
          "Du er ikke længere med i denne gruppe."),
      "ui_group_rename": MessageLookupByLibrary.simpleMessage("Omdøb"),
      "ui_group_role_admin":
          MessageLookupByLibrary.simpleMessage("Administrator"),
      "ui_group_role_member": MessageLookupByLibrary.simpleMessage("Medlem"),
      "ui_group_role_spectator":
          MessageLookupByLibrary.simpleMessage("Tilskuer"),
      "ui_group_spectator_note": MessageLookupByLibrary.simpleMessage(
          "Som tilskuer kan du læse og reagere her."),
      "ui_group_spectators_detail": MessageLookupByLibrary.simpleMessage(
          "Tilskuere kan læse, reagere og række hånden op for at bede om at skrive."),
      "ui_group_suggested": MessageLookupByLibrary.simpleMessage("Forslag"),
      "ui_group_view_profile":
          MessageLookupByLibrary.simpleMessage("Se profil"),
      "ui_group_you": MessageLookupByLibrary.simpleMessage("dig"),
      "ui_group_you_spectate":
          MessageLookupByLibrary.simpleMessage("Du er tilskuer"),
      "ui_help": MessageLookupByLibrary.simpleMessage("Hjælp"),
      "ui_interest_noted": MessageLookupByLibrary.simpleMessage(
        "Noteret. Dette hjælper med at forme, hvad du bliver vist.",
      ),
      "ui_join": MessageLookupByLibrary.simpleMessage("Deltag"),
      "ui_joined": MessageLookupByLibrary.simpleMessage("Deltog"),
      "ui_language": MessageLookupByLibrary.simpleMessage("Sprog"),
      "ui_language_detail":
          MessageLookupByLibrary.simpleMessage("Vælg dit sprog"),
      "ui_legal": MessageLookupByLibrary.simpleMessage("Juridisk"),
      "ui_like": MessageLookupByLibrary.simpleMessage("Synes godt om"),
      "ui_liked_posts": MessageLookupByLibrary.simpleMessage(
        "Opslag du synes godt om",
      ),
      "ui_liked_posts_detail": MessageLookupByLibrary.simpleMessage(
        "Opslag, du synes godt om, vises her, nyeste først.",
      ),
      "ui_link_copied": MessageLookupByLibrary.simpleMessage("Link kopieret"),
      "ui_mute_detail": MessageLookupByLibrary.simpleMessage(
        "Du vil stoppe med at se deres opslag. De får ikke besked.",
      ),
      "ui_no_likes_yet":
          MessageLookupByLibrary.simpleMessage("Ingen likes endnu"),
      "ui_no_posts_match_filters": MessageLookupByLibrary.simpleMessage(
        "Ingen opslag matcher disse filtre.",
      ),
      "ui_nothing_saved_yet": MessageLookupByLibrary.simpleMessage(
        "Intet gemt endnu",
      ),
      "ui_notif_account_update":
          MessageLookupByLibrary.simpleMessage("Din konto er blevet opdateret"),
      "ui_notif_appeal_accepted": MessageLookupByLibrary.simpleMessage(
          "Din klage over sag \$number er blevet godkendt"),
      "ui_notif_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "Vi har set på din klage over sag \$number igen, og afgørelsen står ved magt"),
      "ui_notif_banned":
          MessageLookupByLibrary.simpleMessage("Din konto er blevet udelukket"),
      "ui_notif_case":
          MessageLookupByLibrary.simpleMessage("Sag \$number · \$rule"),
      "ui_notif_followed":
          MessageLookupByLibrary.simpleMessage("følger dig nu"),
      "ui_notif_liked":
          MessageLookupByLibrary.simpleMessage("synes godt om dit opslag"),
      "ui_notif_mentioned": MessageLookupByLibrary.simpleMessage("nævnte dig"),
      "ui_notif_no_mentions":
          MessageLookupByLibrary.simpleMessage("Ingen omtaler endnu"),
      "ui_notif_no_mentions_detail": MessageLookupByLibrary.simpleMessage(
          "Når nogen skriver dit @brugernavn i et opslag eller et svar, vises det her."),
      "ui_notif_older": MessageLookupByLibrary.simpleMessage("Ældre"),
      "ui_notif_removed_message": MessageLookupByLibrary.simpleMessage(
          "Din besked i en communitychat er blevet fjernet"),
      "ui_notif_removed_other": MessageLookupByLibrary.simpleMessage(
          "Noget, du har slået op, er blevet fjernet"),
      "ui_notif_removed_post":
          MessageLookupByLibrary.simpleMessage("Dit opslag er blevet fjernet"),
      "ui_notif_removed_reply":
          MessageLookupByLibrary.simpleMessage("Dit svar er blevet fjernet"),
      "ui_notif_replied":
          MessageLookupByLibrary.simpleMessage("svarede på dit opslag"),
      "ui_notif_report_actioned": MessageLookupByLibrary.simpleMessage(
          "Vi har grebet ind over for noget, du har indberettet. Tak, fordi du sagde til."),
      "ui_notif_report_dismissed": MessageLookupByLibrary.simpleMessage(
          "Vi har set på noget, du har indberettet, og fandt ikke, at det brød vores regler."),
      "ui_notif_reported_for":
          MessageLookupByLibrary.simpleMessage("Indberettet for: \$reason"),
      "ui_notif_reposted":
          MessageLookupByLibrary.simpleMessage("delte dit opslag"),
      "ui_notif_reversed":
          MessageLookupByLibrary.simpleMessage("Vi har omstødt sag \$number"),
      "ui_notif_suspended":
          MessageLookupByLibrary.simpleMessage("Din konto er suspenderet"),
      "ui_notif_suspended_until": MessageLookupByLibrary.simpleMessage(
          "Din konto er suspenderet indtil \$date"),
      "ui_notif_tab_all": MessageLookupByLibrary.simpleMessage("Alle"),
      "ui_notif_tab_follows": MessageLookupByLibrary.simpleMessage("Følgere"),
      "ui_notif_tab_likes":
          MessageLookupByLibrary.simpleMessage("Synes godt om"),
      "ui_notif_tab_mentions": MessageLookupByLibrary.simpleMessage("Omtaler"),
      "ui_notif_tab_replies": MessageLookupByLibrary.simpleMessage("Svar"),
      "ui_notif_this_week": MessageLookupByLibrary.simpleMessage("Denne uge"),
      "ui_notif_today": MessageLookupByLibrary.simpleMessage("I dag"),
      "ui_notif_warned": MessageLookupByLibrary.simpleMessage(
          "Din konto har fået en advarsel"),
      "ui_notif_yesterday": MessageLookupByLibrary.simpleMessage("I går"),
      "ui_onboard_step3_screen_finish_5c0ad8":
          MessageLookupByLibrary.simpleMessage(
        "Afslut",
      ),
      "ui_onboard_step3_screen_skip_7b13d8":
          MessageLookupByLibrary.simpleMessage(
        "Spring over",
      ),
      "ui_once_already":
          MessageLookupByLibrary.simpleMessage("Den er allerede blevet åbnet."),
      "ui_once_expired": MessageLookupByLibrary.simpleMessage("Udløbet"),
      "ui_once_failed":
          MessageLookupByLibrary.simpleMessage("Den kunne ikke åbnes."),
      "ui_once_hint": MessageLookupByLibrary.simpleMessage(
          "Åbnes én gang og slettes derefter fra Kyron."),
      "ui_once_label": MessageLookupByLibrary.simpleMessage("Vis én gang"),
      "ui_once_opened": MessageLookupByLibrary.simpleMessage("Åbnet"),
      "ui_once_opened_by":
          MessageLookupByLibrary.simpleMessage("Åbnet af \$count af \$total"),
      "ui_once_own": MessageLookupByLibrary.simpleMessage(
          "Kun dem, du sendte den til, kan åbne den, én gang."),
      "ui_once_send":
          MessageLookupByLibrary.simpleMessage("Send til visning én gang"),
      "ui_once_tap": MessageLookupByLibrary.simpleMessage("Tryk for at se"),
      "ui_pause": MessageLookupByLibrary.simpleMessage("Pause"),
      "ui_play": MessageLookupByLibrary.simpleMessage("Afspil"),
      "ui_post_delete_detail": MessageLookupByLibrary.simpleMessage(
        "Det fjernes fra din profil og fra alle andres feed. Svar på det fjernes også.",
      ),
      "ui_post_deleted": MessageLookupByLibrary.simpleMessage("Opslag slettet"),
      "ui_post_hidden": MessageLookupByLibrary.simpleMessage("Opslag skjult"),
      "ui_post_text_copied": MessageLookupByLibrary.simpleMessage(
        "Opslagstekst kopieret",
      ),
      "ui_posted_between":
          MessageLookupByLibrary.simpleMessage("Opslået mellem"),
      "ui_posts_hidden": MessageLookupByLibrary.simpleMessage(
        "Skjult. Vi viser dig færre lignende.",
      ),
      "ui_preferences": MessageLookupByLibrary.simpleMessage("Præferencer"),
      "ui_privacy": MessageLookupByLibrary.simpleMessage("Privatliv"),
      "ui_report_add":
          MessageLookupByLibrary.simpleMessage("Noget at tilføje? (valgfrit)"),
      "ui_report_follow_up": MessageLookupByLibrary.simpleMessage(
          "Du får en notifikation, når teamet har besluttet sig, og du kan følge det under Dine indberetninger."),
      "ui_report_mute_block": MessageLookupByLibrary.simpleMessage(
          "Hvis du heller ikke vil se personen, kan du skjule eller blokere vedkommende fra samme menu."),
      "ui_report_once": MessageLookupByLibrary.simpleMessage(
          "At indberette det samme to gange giver det ikke mere vægt: vi gemmer én indberetning pr. person."),
      "ui_report_private": MessageLookupByLibrary.simpleMessage(
          "Din indberetning deles ikke med personen. Vi gemmer en kopi af det, du indberettede, så det stadig kan gennemgås, hvis det slettes."),
      "ui_report_received": MessageLookupByLibrary.simpleMessage(
          "Din indberetning er modtaget og venter på at blive gennemgået. Vi fortæller ikke personen, hvem der indberettede det."),
      "ui_report_see_reports":
          MessageLookupByLibrary.simpleMessage("Se dine indberetninger"),
      "ui_report_tell_us":
          MessageLookupByLibrary.simpleMessage("Fortæl os, hvad der er galt"),
      "ui_report_thanks":
          MessageLookupByLibrary.simpleMessage("Tak, fordi du sagde det"),
      "ui_report_what_account":
          MessageLookupByLibrary.simpleMessage("Hvad er der galt med \$name?"),
      "ui_report_what_message": MessageLookupByLibrary.simpleMessage(
          "Hvad er der galt med denne besked?"),
      "ui_report_what_post": MessageLookupByLibrary.simpleMessage(
          "Hvad er der galt med dette opslag?"),
      "ui_report_what_reply": MessageLookupByLibrary.simpleMessage(
          "Hvad er der galt med dette svar?"),
      "ui_reports_a_message":
          MessageLookupByLibrary.simpleMessage("En besked i en communitychat"),
      "ui_reports_a_post": MessageLookupByLibrary.simpleMessage("Et opslag"),
      "ui_reports_a_reply": MessageLookupByLibrary.simpleMessage("Et svar"),
      "ui_reports_actioned":
          MessageLookupByLibrary.simpleMessage("Der er grebet ind"),
      "ui_reports_an_account": MessageLookupByLibrary.simpleMessage("En konto"),
      "ui_reports_decided_on":
          MessageLookupByLibrary.simpleMessage("Besluttet \$date"),
      "ui_reports_dismissed":
          MessageLookupByLibrary.simpleMessage("Ingen regler brudt"),
      "ui_reports_failed": MessageLookupByLibrary.simpleMessage(
          "Dine indberetninger kunne ikke indlæses"),
      "ui_reports_intro": MessageLookupByLibrary.simpleMessage(
          "Det, du har indberettet de seneste 90 dage, og hvad der skete. Du får en notifikation, når teamet beslutter. Den, du indberetter, får aldrig at vide, hvem der indberettede."),
      "ui_reports_none":
          MessageLookupByLibrary.simpleMessage("Intet indberettet"),
      "ui_reports_none_detail": MessageLookupByLibrary.simpleMessage(
          "Når du indberetter et opslag, et svar, en besked eller en konto, vises det her med, hvad der skete."),
      "ui_reports_pending":
          MessageLookupByLibrary.simpleMessage("Under behandling"),
      "ui_reports_sent_on":
          MessageLookupByLibrary.simpleMessage("Indberettet \$date"),
      "ui_reports_settings_help": MessageLookupByLibrary.simpleMessage(
          "Det, du har indberettet, og hvad der skete"),
      "ui_reports_title":
          MessageLookupByLibrary.simpleMessage("Dine indberetninger"),
      "ui_rule_child_safety":
          MessageLookupByLibrary.simpleMessage("Børns sikkerhed"),
      "ui_rule_detail_child_safety": MessageLookupByLibrary.simpleMessage(
          "Alt, der bringer mindreårige i fare eller seksualiserer dem."),
      "ui_rule_detail_harassment": MessageLookupByLibrary.simpleMessage(
          "Målrettet chikane, trusler eller uønsket kontakt."),
      "ui_rule_detail_hate": MessageLookupByLibrary.simpleMessage(
          "Angreb på mennesker for den, de er."),
      "ui_rule_detail_illegal_goods": MessageLookupByLibrary.simpleMessage(
          "Salg eller promovering af noget ulovligt."),
      "ui_rule_detail_impersonation": MessageLookupByLibrary.simpleMessage(
          "At udgive sig for at være en anden."),
      "ui_rule_detail_intellectual_property":
          MessageLookupByLibrary.simpleMessage(
              "Bruger dit værk eller varemærke uden tilladelse."),
      "ui_rule_detail_misinformation": MessageLookupByLibrary.simpleMessage(
          "Vildledende påstande om sundhed, valg eller begivenheder."),
      "ui_rule_detail_self_harm": MessageLookupByLibrary.simpleMessage(
          "At opfordre til eller vise selvskade."),
      "ui_rule_detail_sexual_content": MessageLookupByLibrary.simpleMessage(
          "Seksuelt indhold vist uden advarsel."),
      "ui_rule_detail_something_else": MessageLookupByLibrary.simpleMessage(
          "Ingen af ovenstående. Fortæl os, hvad der er galt."),
      "ui_rule_detail_spam": MessageLookupByLibrary.simpleMessage(
          "Gentagen, vildledende eller uønsket promovering."),
      "ui_rule_detail_violence": MessageLookupByLibrary.simpleMessage(
          "At true med, forherlige eller opfordre til vold."),
      "ui_rule_harassment":
          MessageLookupByLibrary.simpleMessage("Chikane eller mobning"),
      "ui_rule_hate": MessageLookupByLibrary.simpleMessage("Hadefuld tale"),
      "ui_rule_illegal_goods": MessageLookupByLibrary.simpleMessage(
          "Ulovlige varer eller tjenester"),
      "ui_rule_impersonation": MessageLookupByLibrary.simpleMessage(
          "Udgiver sig for at være en anden"),
      "ui_rule_intellectual_property":
          MessageLookupByLibrary.simpleMessage("Immaterielle rettigheder"),
      "ui_rule_misinformation":
          MessageLookupByLibrary.simpleMessage("Falske oplysninger"),
      "ui_rule_self_harm":
          MessageLookupByLibrary.simpleMessage("Selvmord eller selvskade"),
      "ui_rule_sexual_content":
          MessageLookupByLibrary.simpleMessage("Indhold for voksne"),
      "ui_rule_something_else":
          MessageLookupByLibrary.simpleMessage("Noget andet"),
      "ui_rule_spam": MessageLookupByLibrary.simpleMessage("Spam"),
      "ui_rule_violence":
          MessageLookupByLibrary.simpleMessage("Vold eller trusler"),
      "ui_saved_posts": MessageLookupByLibrary.simpleMessage("Gemte opslag"),
      "ui_saved_posts_detail": MessageLookupByLibrary.simpleMessage(
        "Tryk på arkivikonet på et opslag for at gemme det her. Kun du kan se, hvad du gemmer.",
      ),
      "ui_search_by_handle_or_display_name":
          MessageLookupByLibrary.simpleMessage(
        "Søg efter handle eller visningsnavn.",
      ),
      "ui_search_clear": MessageLookupByLibrary.simpleMessage("Ryd"),
      "ui_search_everything_posted": MessageLookupByLibrary.simpleMessage(
        "Søg alt, der er postet",
      ),
      "ui_search_filters": MessageLookupByLibrary.simpleMessage("Filtre"),
      "ui_search_people": MessageLookupByLibrary.simpleMessage("Søg personer"),
      "ui_search_posts": MessageLookupByLibrary.simpleMessage("Søg opslag"),
      "ui_settings": MessageLookupByLibrary.simpleMessage("Indstillinger"),
      "ui_settings_app_device":
          MessageLookupByLibrary.simpleMessage("App & enhed"),
      "ui_settings_content_display": MessageLookupByLibrary.simpleMessage(
        "Indhold & visning",
      ),
      "ui_settings_data_saver": MessageLookupByLibrary.simpleMessage(
        "Databesparelse",
      ),
      "ui_settings_feedback_detail": MessageLookupByLibrary.simpleMessage(
        "Fortæl os, hvad du synes",
      ),
      "ui_settings_help_articles": MessageLookupByLibrary.simpleMessage(
        "Gennemse hjælpeartikler",
      ),
      "ui_settings_language_detail": MessageLookupByLibrary.simpleMessage(
        "Vælg dit sprog",
      ),
      "ui_settings_muted_blocked": MessageLookupByLibrary.simpleMessage(
        "Hvem du har dæmpet eller blokeret",
      ),
      "ui_settings_notifications_detail": MessageLookupByLibrary.simpleMessage(
        "Notifikationsindstillinger",
      ),
      "ui_settings_profile_contact": MessageLookupByLibrary.simpleMessage(
        "Din profil og kontaktoplysninger",
      ),
      "ui_settings_screen_you_will_need_to_sign_in_again_to_get_back_to_yo_3dc001":
          MessageLookupByLibrary.simpleMessage(
        "Du bliver nødt til at logge ind igen for at få adgang til din konto.",
      ),
      "ui_settings_security": MessageLookupByLibrary.simpleMessage(
        "Sikkerhedsindstillinger",
      ),
      "ui_settings_subscreens_confirm_password_41d040":
          MessageLookupByLibrary.simpleMessage("Bekræft adgangskode"),
      "ui_settings_subscreens_in_one_line_06bdaf":
          MessageLookupByLibrary.simpleMessage("På én linje"),
      "ui_settings_subscreens_new_email_address_dab96e":
          MessageLookupByLibrary.simpleMessage("Ny e-mailadresse"),
      "ui_settings_subscreens_new_password_88c1bf":
          MessageLookupByLibrary.simpleMessage("Ny adgangskode"),
      "ui_settings_subscreens_what_happened_977dd8":
          MessageLookupByLibrary.simpleMessage("Hvad skete der"),
      "ui_settings_team_help": MessageLookupByLibrary.simpleMessage(
        "Få hjælp fra vores team",
      ),
      "ui_share": MessageLookupByLibrary.simpleMessage("Del"),
      "ui_share_quote": MessageLookupByLibrary.simpleMessage("Citér"),
      "ui_share_send_message":
          MessageLookupByLibrary.simpleMessage("Send i en besked"),
      "ui_share_send_message_detail":
          MessageLookupByLibrary.simpleMessage("Til folk på Kyron"),
      "ui_share_this_post": MessageLookupByLibrary.simpleMessage(
        "Del dette opslag",
      ),
      "ui_standing_about":
          MessageLookupByLibrary.simpleMessage("Hvad det handlede om"),
      "ui_standing_account_banned":
          MessageLookupByLibrary.simpleMessage("Din konto er udelukket"),
      "ui_standing_answer":
          MessageLookupByLibrary.simpleMessage("Svaret, den \$date:"),
      "ui_standing_appeal": MessageLookupByLibrary.simpleMessage("Klage"),
      "ui_standing_appeal_button":
          MessageLookupByLibrary.simpleMessage("Klag over denne afgørelse"),
      "ui_standing_appeal_closed": MessageLookupByLibrary.simpleMessage(
          "Der kan ikke længere klages over denne afgørelse. Kontakt support, hvis noget er galt."),
      "ui_standing_appeal_open":
          MessageLookupByLibrary.simpleMessage("Klagen behandles"),
      "ui_standing_appeal_overturned":
          MessageLookupByLibrary.simpleMessage("Klagen er godkendt"),
      "ui_standing_appeal_pending": MessageLookupByLibrary.simpleMessage(
          "En anden i teamet ser på det igen. Du får en notifikation, når der er truffet en afgørelse."),
      "ui_standing_appeal_until": MessageLookupByLibrary.simpleMessage(
          "Hvis du mener, det var en fejl, kan du bede om at få det set på igen indtil \$date. En anden i teamet træffer afgørelsen."),
      "ui_standing_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "Påklaget: afgørelsen står ved magt"),
      "ui_standing_ban_case": MessageLookupByLibrary.simpleMessage(
          "Sag \$number. Regel: \$rule. Teamet skrev:"),
      "ui_standing_ban_note": MessageLookupByLibrary.simpleMessage(
          "Sletning af din konto ophæver ikke en udelukkelse: en ny konto med samme e-mailadresse bliver også udelukket."),
      "ui_standing_banned": MessageLookupByLibrary.simpleMessage("Udelukket"),
      "ui_standing_banned_detail": MessageLookupByLibrary.simpleMessage(
          "Kun denne side, klager, support og sletning af din konto virker stadig."),
      "ui_standing_can_appeal":
          MessageLookupByLibrary.simpleMessage("Kan påklages"),
      "ui_standing_case": MessageLookupByLibrary.simpleMessage("Sag \$number"),
      "ui_standing_decided":
          MessageLookupByLibrary.simpleMessage("Afgjort \$date"),
      "ui_standing_decisions":
          MessageLookupByLibrary.simpleMessage("Afgørelser om din konto"),
      "ui_standing_delete_account":
          MessageLookupByLibrary.simpleMessage("Slet din konto"),
      "ui_standing_details":
          MessageLookupByLibrary.simpleMessage("Se detaljer"),
      "ui_standing_details_appeal":
          MessageLookupByLibrary.simpleMessage("Se detaljer og klag"),
      "ui_standing_ends":
          MessageLookupByLibrary.simpleMessage("Slutter \$date"),
      "ui_standing_good":
          MessageLookupByLibrary.simpleMessage("Din konto er i god stand"),
      "ui_standing_good_detail":
          MessageLookupByLibrary.simpleMessage("Intet begrænser den."),
      "ui_standing_load_failed": MessageLookupByLibrary.simpleMessage(
          "Kontostatus kunne ikke indlæses"),
      "ui_standing_message_removed":
          MessageLookupByLibrary.simpleMessage("Beskeden er fjernet"),
      "ui_standing_nothing_decided": MessageLookupByLibrary.simpleMessage(
          "Der er ikke truffet nogen afgørelse om din konto. Hvis teamet nogensinde fjerner noget af dit eller begrænser din konto, står det her med begrundelsen, og du kan klage."),
      "ui_standing_nothing_to_appeal": MessageLookupByLibrary.simpleMessage(
          "Intet at klage over: afgørelsen er omgjort."),
      "ui_standing_post_removed":
          MessageLookupByLibrary.simpleMessage("Opslaget er fjernet"),
      "ui_standing_pull_to_check":
          MessageLookupByLibrary.simpleMessage("Træk ned for at tjekke igen."),
      "ui_standing_read_rules":
          MessageLookupByLibrary.simpleMessage("Læs Kyrons regler"),
      "ui_standing_reply_removed":
          MessageLookupByLibrary.simpleMessage("Svaret er fjernet"),
      "ui_standing_reversed": MessageLookupByLibrary.simpleMessage("Omgjort"),
      "ui_standing_reversed_on": MessageLookupByLibrary.simpleMessage(
          "Omgjort den \$date. Alt, hvad der blev fjernet, er tilbage, og ingen begrænsninger gælder længere."),
      "ui_standing_rule": MessageLookupByLibrary.simpleMessage("Regel: \$rule"),
      "ui_standing_sign_out": MessageLookupByLibrary.simpleMessage("Log ud"),
      "ui_standing_suspended":
          MessageLookupByLibrary.simpleMessage("Suspenderet"),
      "ui_standing_suspended_detail": MessageLookupByLibrary.simpleMessage(
          "Du kan læse, men ikke slå op, svare, følge eller sende beskeder. Indberetning, blokering og skjulning virker stadig."),
      "ui_standing_suspended_toast": MessageLookupByLibrary.simpleMessage(
          "Din konto er suspenderet: du kan læse, men ikke slå op."),
      "ui_standing_suspended_until":
          MessageLookupByLibrary.simpleMessage("Suspenderet indtil \$date"),
      "ui_standing_suspended_until_toast": MessageLookupByLibrary.simpleMessage(
          "Din konto er suspenderet indtil \$date: du kan læse, men ikke slå op."),
      "ui_standing_team_said":
          MessageLookupByLibrary.simpleMessage("Hvad teamet skrev"),
      "ui_standing_title": MessageLookupByLibrary.simpleMessage("Kontostatus"),
      "ui_standing_warning": MessageLookupByLibrary.simpleMessage("Advarsel"),
      "ui_standing_why": MessageLookupByLibrary.simpleMessage("Hvorfor?"),
      "ui_standing_you_wrote":
          MessageLookupByLibrary.simpleMessage("Du skrev, den \$date:"),
      "ui_standing_your_message":
          MessageLookupByLibrary.simpleMessage("Din besked"),
      "ui_standing_your_post":
          MessageLookupByLibrary.simpleMessage("Dit opslag"),
      "ui_standing_your_reply":
          MessageLookupByLibrary.simpleMessage("Dit svar"),
      "ui_terms": MessageLookupByLibrary.simpleMessage("Vilkår"),
      "ui_this_post": MessageLookupByLibrary.simpleMessage("dette opslag"),
      "ui_thread_muted": MessageLookupByLibrary.simpleMessage("Tråd dæmpet"),
      "ui_try_again": MessageLookupByLibrary.simpleMessage("Prøv igen"),
      "ui_turn_sound_off":
          MessageLookupByLibrary.simpleMessage("Slå lyden fra"),
      "ui_turn_sound_on":
          MessageLookupByLibrary.simpleMessage("Tænd for lyden"),
      "ui_two_characters_or_more": MessageLookupByLibrary.simpleMessage(
        "To tegn eller flere.",
      ),
      "ui_undo": MessageLookupByLibrary.simpleMessage("Fortryd"),
      "ui_words_or_filter": MessageLookupByLibrary.simpleMessage(
        "Ord, eller et filter — en konto, et datointerval eller hvad et opslag bærer.",
      ),
      "undoRepost": MessageLookupByLibrary.simpleMessage("Fortryd deling"),
      "updatePassword":
          MessageLookupByLibrary.simpleMessage("Opdater adgangskode"),
      "useDifferentAddress": MessageLookupByLibrary.simpleMessage(
        "Brug en anden adresse",
      ),
      "username": MessageLookupByLibrary.simpleMessage("Brugernavn"),
      "usernameRule": MessageLookupByLibrary.simpleMessage(
        "Brugernavn skal være små bogstaver (a-z, 0-9, _)",
      ),
      "video": MessageLookupByLibrary.simpleMessage("Video"),
      "voice_attach": MessageLookupByLibrary.simpleMessage("Vedhæft"),
      "voice_ready_attach": MessageLookupByLibrary.simpleMessage(
        "Klar til at vedhæfte",
      ),
      "voice_record_post": MessageLookupByLibrary.simpleMessage(
        "Optag et stemmeopslag",
      ),
      "voice_recording": MessageLookupByLibrary.simpleMessage("Optager…"),
      "voice_stop": MessageLookupByLibrary.simpleMessage("Stop"),
      "whatHappened": MessageLookupByLibrary.simpleMessage("Hvad skete der"),
      "whatHappenedAndLookAt": MessageLookupByLibrary.simpleMessage(
        "Hvad skete der, og hvad skal vi kigge på?",
      ),
      "whatInPicture": MessageLookupByLibrary.simpleMessage(
        "Hvad er på dette billede?",
      ),
      "whatIsItFor": MessageLookupByLibrary.simpleMessage(
        "Hvad er det til? (valgfrit)",
      ),
      "whatYouDid": MessageLookupByLibrary.simpleMessage(
        "Hvad du gjorde, hvad du forventede, hvad der skete",
      ),
      "whatYouWereDoing": MessageLookupByLibrary.simpleMessage(
        "Hvad du lavede, da det skete.",
      ),
      "ui_dm_you_replied": MessageLookupByLibrary.simpleMessage("Du svarede"),
      "dmReplied": (Object a0) => "$a0 svarede",
      "ui_dm_attach": MessageLookupByLibrary.simpleMessage("Føj til besked"),
      "ui_dm_new": MessageLookupByLibrary.simpleMessage("Ny besked"),
      "ui_dm_starter": MessageLookupByLibrary.simpleMessage(
          "Intet sagt endnu. Et vink er en god start."),
      "ui_dm_wave": MessageLookupByLibrary.simpleMessage("👋  Vink"),
      "ui_dm_new_messages":
          MessageLookupByLibrary.simpleMessage("Nye beskeder"),
      "dmTyping": (Object a0) => "$a0 skriver",
      "ui_dm_reaction_remove":
          MessageLookupByLibrary.simpleMessage("Fjern din reaktion"),
      "ui_dm_someone": MessageLookupByLibrary.simpleMessage("Nogen"),
      "ui_dm_quote_message": MessageLookupByLibrary.simpleMessage("Besked"),
      "ui_dm_quote_attachment":
          MessageLookupByLibrary.simpleMessage("Vedhæftet fil"),
      "ui_dm_unreadable": MessageLookupByLibrary.simpleMessage(
          "Denne besked kan ikke læses på denne enhed."),
      "ui_dm_waiting": MessageLookupByLibrary.simpleMessage(
          "Venter på denne besked. Det kan tage et stykke tid."),
      "ui_dm_preview_sealed":
          MessageLookupByLibrary.simpleMessage("Krypteret besked"),
      "ui_dm_e2ee_notice": MessageLookupByLibrary.simpleMessage(
          "Beskeder er end-to-end-krypterede"),
      "ui_dm_not_encrypted":
          MessageLookupByLibrary.simpleMessage("Ikke end-to-end-krypteret"),
      "ui_dm_sent": MessageLookupByLibrary.simpleMessage("Sendt"),
      "ui_dm_seen": MessageLookupByLibrary.simpleMessage("Set"),
      "ui_dm_sending": MessageLookupByLibrary.simpleMessage("Sender…"),
      "ui_dm_take_photo":
          MessageLookupByLibrary.simpleMessage("Tag et billede"),
      "ui_media_more": MessageLookupByLibrary.simpleMessage("Flere muligheder"),
      "ui_media_save": MessageLookupByLibrary.simpleMessage("Gem på enheden"),
      "ui_media_share": MessageLookupByLibrary.simpleMessage("Del"),
      "ui_media_saving": MessageLookupByLibrary.simpleMessage("Gemmer…"),
      "ui_media_saved":
          MessageLookupByLibrary.simpleMessage("Gemt i dine billeder"),
      "ui_media_save_failed": MessageLookupByLibrary.simpleMessage(
          "Kunne ikke gemme det. Prøv igen."),
      "ui_media_save_denied": MessageLookupByLibrary.simpleMessage(
          "Giv Kyron lov til at tilføje til dine billeder for at gemme dette."),
      "ui_status_all_ok":
          MessageLookupByLibrary.simpleMessage("Alle systemer kører"),
      "ui_status_uptime": MessageLookupByLibrary.simpleMessage("Oppetid"),
      "ui_status_last_60":
          MessageLookupByLibrary.simpleMessage("Seneste 60 dage"),
      "ui_status_60_days_ago":
          MessageLookupByLibrary.simpleMessage("For 60 dage siden"),
      "ui_status_today": MessageLookupByLibrary.simpleMessage("I dag"),
      "ui_status_api": MessageLookupByLibrary.simpleMessage("API"),
      "ui_status_database": MessageLookupByLibrary.simpleMessage("Database"),
      "ui_status_auth": MessageLookupByLibrary.simpleMessage("Log ind"),
      "ui_status_incidents":
          MessageLookupByLibrary.simpleMessage("Seneste hændelser"),
      "ui_status_no_incidents": MessageLookupByLibrary.simpleMessage(
          "Ingen hændelser de seneste 60 dage."),
      "ui_status_ongoing": MessageLookupByLibrary.simpleMessage("I gang"),
      "ui_status_no_data": MessageLookupByLibrary.simpleMessage("Ingen data"),
      "ui_status_details": MessageLookupByLibrary.simpleMessage("Detaljer"),
      "ui_status_footnote": MessageLookupByLibrary.simpleMessage(
          "Kyron tjekker sig selv hvert 5. minut, mens den kører. En grå dag havde ingen tjek."),
      "ui_status_unavailable": MessageLookupByLibrary.simpleMessage(
          "Oppetidshistorik er ikke tilgængelig endnu."),
      "ui_status_degraded":
          MessageLookupByLibrary.simpleMessage("Nogle systemer har problemer"),
      "ui_dm_voice":
          MessageLookupByLibrary.simpleMessage("Optag en stemmebesked"),
      "voice_ready_send":
          MessageLookupByLibrary.simpleMessage("Klar til at sende"),
      "ui_dm_quote_gone": MessageLookupByLibrary.simpleMessage(
          "Den besked er her ikke længere."),
      "ui_dm_quote_open":
          MessageLookupByLibrary.simpleMessage("Gå til beskeden"),
      "ui_dm_quote_voice": MessageLookupByLibrary.simpleMessage("Stemmebesked"),
      "ui_liked_by_author":
          MessageLookupByLibrary.simpleMessage("Synes godt om af forfatteren"),
      "ui_add_photo_or_clip":
          MessageLookupByLibrary.simpleMessage("Tilføj et foto eller klip"),
      "ui_dm_info_media": MessageLookupByLibrary.simpleMessage("Medier"),
      "ui_dm_info_voice_notes":
          MessageLookupByLibrary.simpleMessage("Stemmebeskeder"),
      "ui_dm_info_chat": MessageLookupByLibrary.simpleMessage("Chat"),
      "ui_dm_info_wallpaper": MessageLookupByLibrary.simpleMessage("Baggrund"),
      "ui_dm_info_mute_row":
          MessageLookupByLibrary.simpleMessage("Slå notifikationer fra"),
      "ui_dm_info_mute_detail": MessageLookupByLibrary.simpleMessage(
          "Stop med at få notifikationer om denne samtale"),
      "ui_dm_info_block_detail": MessageLookupByLibrary.simpleMessage(
          "De kan ikke længere skrive til dig"),
      "ui_dm_wallpaper_none": MessageLookupByLibrary.simpleMessage("Ingen"),
      "ui_dm_wallpaper_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ui_dm_unmuted": MessageLookupByLibrary.simpleMessage("Lyd slået til."),
      "ui_dm_remove_failed": MessageLookupByLibrary.simpleMessage(
          "Kunne ikke fjerne den. Prøv igen."),
      "ui_dm_info_profile": MessageLookupByLibrary.simpleMessage("Profil"),
      "ui_dm_unmute": MessageLookupByLibrary.simpleMessage("Slå lyd til"),
      "ui_dm_info_no_media": MessageLookupByLibrary.simpleMessage(
          "Fotos og klip, du deler, vises her."),
      "ui_dm_info_see_all": MessageLookupByLibrary.simpleMessage("Se alle"),
      "ui_dm_media_tab": MessageLookupByLibrary.simpleMessage("Fotos og klip"),
      "ui_dm_wallpaper_sample_theirs": MessageLookupByLibrary.simpleMessage(
          "Sådan kommer din chat til at se ud."),
      "ui_dm_wallpaper_sample_mine":
          MessageLookupByLibrary.simpleMessage("Ser godt ud."),
      "ui_wallpaper_mist": MessageLookupByLibrary.simpleMessage("Tåge"),
      "ui_wallpaper_dusk": MessageLookupByLibrary.simpleMessage("Skumring"),
      "ui_wallpaper_sage": MessageLookupByLibrary.simpleMessage("Salvie"),
      "ui_wallpaper_sand": MessageLookupByLibrary.simpleMessage("Sand"),
      "ui_wallpaper_dots": MessageLookupByLibrary.simpleMessage("Prikker"),
      "ui_dm_wallpaper_apply": MessageLookupByLibrary.simpleMessage("Anvend"),
      "ui_dm_wallpaper_current":
          MessageLookupByLibrary.simpleMessage("Nuværende"),
      "ui_dm_link_card_remove":
          MessageLookupByLibrary.simpleMessage("Send uden forhåndsvisningen"),
      "ui_share_search": MessageLookupByLibrary.simpleMessage("Søg"),
      "ui_share_post": MessageLookupByLibrary.simpleMessage("Del opslag"),
      "ui_share_note": MessageLookupByLibrary.simpleMessage("Skriv en besked…"),
      "ui_share_send": MessageLookupByLibrary.simpleMessage("Send"),
      "ui_share_sent": MessageLookupByLibrary.simpleMessage("Sendt"),
      "ui_share_some_failed":
          MessageLookupByLibrary.simpleMessage("Sendt, men ikke til alle."),
      "ui_share_failed": MessageLookupByLibrary.simpleMessage(
          "Det kunne ikke sendes. Prøv igen."),
      "ui_follower_one": MessageLookupByLibrary.simpleMessage("Følger"),
      "ui_dm_filter": MessageLookupByLibrary.simpleMessage("Filter"),
      "ui_dm_filter_all": MessageLookupByLibrary.simpleMessage("Alle"),
      "ui_dm_filter_unread": MessageLookupByLibrary.simpleMessage("Ulæste"),
      "ui_dm_filter_unanswered":
          MessageLookupByLibrary.simpleMessage("Ubesvarede"),
      "ui_dm_hidden": MessageLookupByLibrary.simpleMessage("Skjulte"),
      "ui_dm_hidden_none": MessageLookupByLibrary.simpleMessage("Intet skjult"),
      "ui_dm_hidden_none_detail": MessageLookupByLibrary.simpleMessage(
          "Samtaler, du fjerner fra din liste, venter her, hvis du vil have dem tilbage."),
      "ui_dm_hide_detail": MessageLookupByLibrary.simpleMessage(
          "Den flyttes til Skjulte. Den anden beholder sin, og den kommer tilbage, hvis en af jer skriver igen."),
      "ui_dm_restore": MessageLookupByLibrary.simpleMessage("Læg tilbage"),
      "ui_dm_restored":
          MessageLookupByLibrary.simpleMessage("Tilbage på din liste."),
      "ui_dm_search_none":
          MessageLookupByLibrary.simpleMessage("Ingen samtaler passer."),
      "ui_dm_unanswered_none":
          MessageLookupByLibrary.simpleMessage("Intet venter på dig"),
      "ui_dm_unanswered_none_detail": MessageLookupByLibrary.simpleMessage(
          "Alle samtaler slutter med dit ord."),
      "ui_dm_preview_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ui_dm_preview_photos": MessageLookupByLibrary.simpleMessage("Fotos"),
      "ui_dm_preview_video": MessageLookupByLibrary.simpleMessage("Video"),
      "ui_dm_preview_gif": MessageLookupByLibrary.simpleMessage("GIF"),
      "ui_dm_preview_none":
          MessageLookupByLibrary.simpleMessage("Ingen beskeder endnu"),
      "ui_dm_you_prefix": MessageLookupByLibrary.simpleMessage("Dig:"),
      "ui_dm_yesterday": MessageLookupByLibrary.simpleMessage("I går"),
      "ui_dm_settings": MessageLookupByLibrary.simpleMessage("Beskeder"),
      "ui_dm_settings_open":
          MessageLookupByLibrary.simpleMessage("Indstillinger for beskeder"),
      "ui_dm_settings_privacy":
          MessageLookupByLibrary.simpleMessage("Privatliv"),
      "ui_dm_read_receipts":
          MessageLookupByLibrary.simpleMessage("Læsekvitteringer"),
      "ui_dm_read_receipts_detail": MessageLookupByLibrary.simpleMessage(
          "Når dette er slået fra, kan andre ikke se, hvornår du har læst deres beskeder, og du kan ikke se, hvornår de har læst dine."),
      "ui_dm_typing_setting":
          MessageLookupByLibrary.simpleMessage("Vis, når du skriver"),
      "ui_dm_typing_setting_detail": MessageLookupByLibrary.simpleMessage(
          "Den, du skriver til, kan se, at du skriver."),
      "ui_dm_link_previews":
          MessageLookupByLibrary.simpleMessage("Linkeksempler"),
      "ui_dm_link_previews_detail": MessageLookupByLibrary.simpleMessage(
          "Din telefon åbner et link, du sender, for at lave eksemplet, så siden ser din telefon spørge. Kyrons server ser aldrig linket."),
      "ui_dm_settings_notifications":
          MessageLookupByLibrary.simpleMessage("Notifikationer om beskeder"),
      "ui_dm_settings_e2ee": MessageLookupByLibrary.simpleMessage(
          "Beskeder er end-to-end-krypterede. Kyron kan ikke læse dem, og intet her ændrer det."),
      "ui_dm_new_to": MessageLookupByLibrary.simpleMessage("Til:"),
      "ui_dm_new_recent": MessageLookupByLibrary.simpleMessage("Seneste"),
      "ui_dm_new_people": MessageLookupByLibrary.simpleMessage("Personer"),
      "ui_dm_new_nobody":
          MessageLookupByLibrary.simpleMessage("Ingen med det navn."),
      "ui_push_test":
          MessageLookupByLibrary.simpleMessage("Send en testnotifikation"),
      "ui_push_test_off": MessageLookupByLibrary.simpleMessage(
          "Kyrons server er endnu ikke sat op til at sende notifikationer, så ingen kan nå frem. Fejlen er hos os, ikke i din telefon."),
      "ui_push_test_no_device": MessageLookupByLibrary.simpleMessage(
          "Denne telefon er ikke registreret til notifikationer. Tjek, at notifikationer er tilladt for Kyron i telefonens indstillinger, og prøv igen."),
      "ui_push_test_rejected": MessageLookupByLibrary.simpleMessage(
          "Notifikationen kunne ikke leveres til denne telefon. Prøv igen om et minut."),
      "ui_push_test_sent": MessageLookupByLibrary.simpleMessage(
          "Sendt. Den burde nå frem om få sekunder."),
      "ui_push_working":
          MessageLookupByLibrary.simpleMessage("Notifikationer virker."),
      "ui_community_no_posts":
          MessageLookupByLibrary.simpleMessage("Ingen opslag endnu"),
      "ui_community_new":
          MessageLookupByLibrary.simpleMessage("Nyt fællesskab"),
      "ui_community_name": MessageLookupByLibrary.simpleMessage("Navn"),
      "ui_community_address_hint":
          MessageLookupByLibrary.simpleMessage("Adressen laves ud fra navnet."),
      "ui_community_address":
          MessageLookupByLibrary.simpleMessage("Folk finder det på"),
      "ui_community_new_detail": MessageLookupByLibrary.simpleMessage(
          "Du ejer det. Et billede, et banner og moderatorer kan tilføjes fra siden, når det findes."),
      "ui_community_settings_home":
          MessageLookupByLibrary.simpleMessage("Hjem"),
      "ui_community_in_home":
          MessageLookupByLibrary.simpleMessage("Fællesskabsopslag i Hjem"),
      "ui_community_in_home_detail": MessageLookupByLibrary.simpleMessage(
          "Opslag fra dine fællesskaber vises også i Hjem. Slået fra bliver de her i Fællesskaber, hvor hvert enkelt viser, hvad der er nyt."),
      "ui_community_settings_list":
          MessageLookupByLibrary.simpleMessage("Din liste"),
      "ui_community_counts":
          MessageLookupByLibrary.simpleMessage("Antal nye opslag"),
      "ui_community_counts_detail": MessageLookupByLibrary.simpleMessage(
          "Vis hvor mange opslag der er nye i hvert fællesskab, siden du sidst åbnede det."),
      "ui_community_settings_running":
          MessageLookupByLibrary.simpleMessage("Fællesskaber du styrer"),
      "ui_community_running_none_detail": MessageLookupByLibrary.simpleMessage(
          "Fællesskaber du starter eller modererer, står her."),
      "ui_community_role_owner": MessageLookupByLibrary.simpleMessage("Ejer"),
      "ui_community_role_moderator":
          MessageLookupByLibrary.simpleMessage("Moderator"),
      "ui_community_filter_new":
          MessageLookupByLibrary.simpleMessage("Nye opslag"),
      "ui_community_filter_running":
          MessageLookupByLibrary.simpleMessage("Dem du styrer"),
      "ui_community_settings_open": MessageLookupByLibrary.simpleMessage(
          "Indstillinger for fællesskaber"),
      "ui_community_discover": MessageLookupByLibrary.simpleMessage("Opdag"),
      "ui_community_search_none":
          MessageLookupByLibrary.simpleMessage("Ingen fællesskaber passer."),
      "ui_community_new_none":
          MessageLookupByLibrary.simpleMessage("Intet nyt"),
      "ui_community_new_none_detail": MessageLookupByLibrary.simpleMessage(
          "Alle fællesskaber er, som du forlod dem."),
      "ui_community_running_none":
          MessageLookupByLibrary.simpleMessage("Du styrer ingen endnu"),
      "ui_community_discover_none": MessageLookupByLibrary.simpleMessage(
          "Intet tilbage at blive medlem af"),
      "ui_community_discover_none_detail": MessageLookupByLibrary.simpleMessage(
          "Du er med i alle fællesskaber på Kyron. Start et nyt."),
      "ui_community_discover_search_detail":
          MessageLookupByLibrary.simpleMessage(
              "Prøv et andet ord, eller start et fællesskab med det navn."),
      "ui_community_write":
          MessageLookupByLibrary.simpleMessage("Skriv et opslag"),
      "ui_community_members":
          MessageLookupByLibrary.simpleMessage("Medlemmer:"),
      "ui_toast_posted": MessageLookupByLibrary.simpleMessage("Slået op"),
      "ui_toast_view": MessageLookupByLibrary.simpleMessage("Se"),
      "ui_toast_open": MessageLookupByLibrary.simpleMessage("Åbn"),
      "ui_dm_online": MessageLookupByLibrary.simpleMessage("Online"),
      "ui_dm_show_online":
          MessageLookupByLibrary.simpleMessage("Vis, når du er online"),
      "ui_dm_show_online_detail": MessageLookupByLibrary.simpleMessage(
          "Folk, du skriver med, ser en grøn prik, mens du har Kyron åben. Når dette er slået fra, kan du heller ikke se deres."),
      "ui_explore_search":
          MessageLookupByLibrary.simpleMessage("Søg efter folk og opslag"),
      "ui_explore_communities":
          MessageLookupByLibrary.simpleMessage("Fællesskaber at deltage i"),
      "ui_explore_grid_empty":
          MessageLookupByLibrary.simpleMessage("Intet at se endnu"),
      "ui_explore_grid_empty_detail": MessageLookupByLibrary.simpleMessage(
          "Fotos og klip, som folk slår op, vises her."),
      "ui_follow": MessageLookupByLibrary.simpleMessage("Følg"),
      "ui_delete_account": MessageLookupByLibrary.simpleMessage("Slet konto"),
      "ui_delete_account_intro": MessageLookupByLibrary.simpleMessage(
          "Dette sletter din Kyron-konto permanent. Det kan ikke fortrydes."),
      "ui_delete_account_posts": MessageLookupByLibrary.simpleMessage(
          "Din profil, dine opslag, svar, likes og delinger"),
      "ui_delete_account_messages": MessageLookupByLibrary.simpleMessage(
          "Dine beskeder, også dem du har sendt til andre, og billeder og talebeskeder i dem"),
      "ui_delete_account_people": MessageLookupByLibrary.simpleMessage(
          "Dine følgere, de personer du følger, og dine indstillinger"),
      "ui_delete_account_communities": MessageLookupByLibrary.simpleMessage(
          "Fællesskaber, du har startet, overgår til den moderator eller det medlem, der har været med længst. Et fællesskab uden andre medlemmer lukkes."),
      "ui_delete_account_confirm_title":
          MessageLookupByLibrary.simpleMessage("Vil du slette din konto?"),
      "ui_delete_account_confirm_detail": MessageLookupByLibrary.simpleMessage(
          "Du kan ikke få noget af det tilbage."),
      "ui_delete_account_done":
          MessageLookupByLibrary.simpleMessage("Din konto er slettet."),
      "ui_dm_deleted_account":
          MessageLookupByLibrary.simpleMessage("Slettet konto"),
      "ui_dm_deleted_account_detail": MessageLookupByLibrary.simpleMessage(
          "Denne konto er slettet, så der kan ikke længere sendes beskeder her."),
      "ui_login_google_hint": MessageLookupByLibrary.simpleMessage(
          "Oprettet med Google? Brug “Log ind med Google” i stedet."),
      "ar_lens_not_loaded": MessageLookupByLibrary.simpleMessage(
          "Den linse kunne ikke indlæses."),
      "ar_could_not_record":
          MessageLookupByLibrary.simpleMessage("Videoen kunne ikke optages."),
      "ar_lens_left_out": MessageLookupByLibrary.simpleMessage(
          "Linsen kunne ikke tilføjes til videoen, så den slås op, som den blev filmet."),
      "ar_composer_full": MessageLookupByLibrary.simpleMessage(
          "Dit opslag har allerede så mange vedhæftninger, som det kan rumme."),
      "ar_applying_lens":
          MessageLookupByLibrary.simpleMessage("Tilføjer din linse…"),
      "ar_flash": MessageLookupByLibrary.simpleMessage("Blitz"),
      "ar_record_video": MessageLookupByLibrary.simpleMessage("Optag en video"),
      "ar_mode_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ar_mode_video": MessageLookupByLibrary.simpleMessage("Video"),
      "googleSignInCancelled": MessageLookupByLibrary.simpleMessage(
          "Login med Google blev annulleret."),
      "analytics_gifts": MessageLookupByLibrary.simpleMessage("GAVER"),
      "analytics_no_gifts_yet": MessageLookupByLibrary.simpleMessage(
          "Ingen har sendt dette opslag en gave endnu."),
      "analytics_gift": MessageLookupByLibrary.simpleMessage("Gave"),
      "analytics_gifts_label": MessageLookupByLibrary.simpleMessage("Gaver"),
      "analytics_coins": MessageLookupByLibrary.simpleMessage("Mønter"),
      "analytics_sender": MessageLookupByLibrary.simpleMessage("Afsender"),
      "analytics_senders": MessageLookupByLibrary.simpleMessage("Afsendere"),
      "analytics_test_coins": MessageLookupByLibrary.simpleMessage(
          "Testmønter: de kan ikke hæves endnu."),
      "ui_saved": MessageLookupByLibrary.simpleMessage("Gemt"),
      "ui_saved_tab_posts": MessageLookupByLibrary.simpleMessage("Opslag"),
      "ui_saved_tab_comments":
          MessageLookupByLibrary.simpleMessage("Kommentarer"),
      "ui_view_more_replies":
          MessageLookupByLibrary.simpleMessage("Se flere svar"),
      "ui_edited": MessageLookupByLibrary.simpleMessage("Redigeret"),
      "ui_more": MessageLookupByLibrary.simpleMessage("Mere"),
      "ui_following": MessageLookupByLibrary.simpleMessage("Følger"),
      "ui_sort_top": MessageLookupByLibrary.simpleMessage("Mest populære"),
      "ui_sort_recent": MessageLookupByLibrary.simpleMessage("Nyeste"),
      "ui_sort_comments":
          MessageLookupByLibrary.simpleMessage("Sortér kommentarer: \$order"),
      "ui_notif_gift":
          MessageLookupByLibrary.simpleMessage("sendte en gave til dit opslag"),
      "ui_notif_gift_comment": MessageLookupByLibrary.simpleMessage(
          "sendte en \$gift til din kommentar"),
      "ui_notif_gift_named": MessageLookupByLibrary.simpleMessage(
          "sendte en \$gift til dit opslag"),
      "ui_gift_title": MessageLookupByLibrary.simpleMessage("Send en gave"),
      "ui_edit_post": MessageLookupByLibrary.simpleMessage("Rediger opslag"),
      "ui_edit_post_left": MessageLookupByLibrary.simpleMessage(
          "Du kan redigere det i \$n min mere"),
      "ui_save": MessageLookupByLibrary.simpleMessage("Gem"),
      "ui_feed_tag_detail": MessageLookupByLibrary.simpleMessage(
          "Der er ikke slået noget op under #\$tab endnu."),
      "ui_gift_pick": MessageLookupByLibrary.simpleMessage("Vælg en gave"),
      "ui_gift_not_enough":
          MessageLookupByLibrary.simpleMessage("Ikke nok mønter"),
      "ui_gift_test_notice": MessageLookupByLibrary.simpleMessage(
          "Testmønter: de kan ikke købes og har ingen kontantværdi."),
      "ui_gift_refills_on":
          MessageLookupByLibrary.simpleMessage("Fyldes op \$date."),
      "ui_gift_one_coin": MessageLookupByLibrary.simpleMessage("1 mønt"),
      "ui_gift_coins": MessageLookupByLibrary.simpleMessage("\$count mønter"),
      "ui_gift_balance": MessageLookupByLibrary.simpleMessage("Du har \$coins"),
      "ui_gift_send_named": MessageLookupByLibrary.simpleMessage("Send \$gift"),
      "ui_gift_sent_named":
          MessageLookupByLibrary.simpleMessage("\$gift sendt"),
      "ui_retry": MessageLookupByLibrary.simpleMessage("Prøv igen"),
      "ui_edit_post_detail":
          MessageLookupByLibrary.simpleMessage("I 15 minutter efter opslaget"),
      "ui_post_edited": MessageLookupByLibrary.simpleMessage("Redigeret"),
      "ui_could_not_load_saved_comments": MessageLookupByLibrary.simpleMessage(
          "Dine gemte kommentarer kunne ikke indlæses"),
      "ui_no_saved_comments":
          MessageLookupByLibrary.simpleMessage("Ingen gemte kommentarer"),
      "ui_no_saved_comments_detail": MessageLookupByLibrary.simpleMessage(
          "Tryk på arkivikonet under en kommentar for at gemme den her. Kun du kan se, hvad du gemmer."),
      "ui_replying_to": MessageLookupByLibrary.simpleMessage("Svarer \$name"),
      "ui_copy": MessageLookupByLibrary.simpleMessage("Kopiér"),
      "ui_search": MessageLookupByLibrary.simpleMessage("Søg"),
      "ui_select_all": MessageLookupByLibrary.simpleMessage("Vælg alt"),
      "ui_gifts_count": MessageLookupByLibrary.simpleMessage("\$count gaver"),
      "ui_gifts_count_one": MessageLookupByLibrary.simpleMessage("1 gave"),
      "ui_feed_more_failed": MessageLookupByLibrary.simpleMessage(
          "Kunne ikke indlæse flere opslag."),
      "ui_reminders": MessageLookupByLibrary.simpleMessage("Påmindelser"),
      "ui_reminders_detail": MessageLookupByLibrary.simpleMessage(
          "Hvad der er nyt, når du har været væk, og når dine mønter er tilbage. Aldrig mere end én om dagen."),
      "ui_gifts_title": MessageLookupByLibrary.simpleMessage("Gaver"),
      "ui_gifts_from_one": MessageLookupByLibrary.simpleMessage("fra 1 person"),
      "ui_gifts_from_people":
          MessageLookupByLibrary.simpleMessage("fra \$count personer"),
      "ui_top_gifter": MessageLookupByLibrary.simpleMessage("Største giver"),
      "ui_gifts_load_failed": MessageLookupByLibrary.simpleMessage(
          "Kunne ikke indlæse, hvem der sendte gaver."),
      "ui_whats_new": MessageLookupByLibrary.simpleMessage("Nyheder"),
      "ui_whats_new_version":
          MessageLookupByLibrary.simpleMessage("Kyron \$version"),
      "ui_got_it": MessageLookupByLibrary.simpleMessage("Forstået"),
      "ui_check_in_thanks":
          MessageLookupByLibrary.simpleMessage("Tak. Vi læser hvert svar."),
      "ui_check_in_title": MessageLookupByLibrary.simpleMessage(
          "Hvad synes du om Kyron indtil videre?"),
      "ui_check_in_detail": MessageLookupByLibrary.simpleMessage(
          "Dag \$day af din test. Ét tryk er nok."),
      "ui_check_in_hint": MessageLookupByLibrary.simpleMessage(
          "Noget vi bør rette eller tilføje? (valgfrit)"),
      "ui_send": MessageLookupByLibrary.simpleMessage("Send"),
      "ui_not_now": MessageLookupByLibrary.simpleMessage("Ikke nu"),
      "ui_back_again_to_leave": MessageLookupByLibrary.simpleMessage(
          "Tryk på tilbage igen for at forlade Kyron"),
      "ui_confirm_its_you_title":
          MessageLookupByLibrary.simpleMessage("Bekræft, at det er dig"),
      "ui_confirm_its_you_password": MessageLookupByLibrary.simpleMessage(
          "Indtast din adgangskode for at slette din konto."),
      "ui_confirm_its_you_google": MessageLookupByLibrary.simpleMessage(
          "Log ind med Google igen for at slette din konto."),
      "ui_confirm_its_you_failed": MessageLookupByLibrary.simpleMessage(
          "Det virkede ikke. Tjek det, og prøv igen."),
      "ui_browser_leave_title": MessageLookupByLibrary.simpleMessage(
          "Denne side vil åbne en anden app"),
      "ui_browser_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Den beder om at åbne et {scheme}-link."),
      "ui_about_build": MessageLookupByLibrary.simpleMessage("Build"),
      "ui_about_cache_size": MessageLookupByLibrary.simpleMessage(
          "{size} cachelagrede billeder og filer"),
      "ui_about_freed": MessageLookupByLibrary.simpleMessage("{size} frigjort"),
      "ui_about_measuring": MessageLookupByLibrary.simpleMessage("Måler…"),
      "ui_about_nothing_to_clear":
          MessageLookupByLibrary.simpleMessage("Intet at rydde"),
      "ui_about_storage": MessageLookupByLibrary.simpleMessage("Lagerplads"),
      "ui_about_version":
          MessageLookupByLibrary.simpleMessage("Version {version}"),
      "ui_blocked_tab": MessageLookupByLibrary.simpleMessage("Blokerede"),
      "ui_composer_posting_as_you":
          MessageLookupByLibrary.simpleMessage("Du slår op som dig selv"),
      "ui_composer_uploads_failed": MessageLookupByLibrary.simpleMessage(
          "De vedhæftede filer blev ikke uploadet. Tryk på en for at prøve igen, eller fjern den."),
      "ui_email_change_failed": MessageLookupByLibrary.simpleMessage(
          "Din e-mail kunne ikke ændres. Prøv igen."),
      "ui_email_changes_after_link": MessageLookupByLibrary.simpleMessage(
          "Din adresse ændres, når du følger det link, vi sender."),
      "ui_email_check_link": MessageLookupByLibrary.simpleMessage(
          "Se efter et bekræftelseslink i {email}."),
      "ui_email_enter":
          MessageLookupByLibrary.simpleMessage("Indtast en e-mailadresse."),
      "ui_email_invalid": MessageLookupByLibrary.simpleMessage(
          "Det ligner ikke en e-mailadresse."),
      "ui_email_same": MessageLookupByLibrary.simpleMessage(
          "Det er allerede din e-mailadresse."),
      "ui_feedback_bug_hint": MessageLookupByLibrary.simpleMessage(
          "Hvad du gjorde, hvad du forventede, og hvad der skete i stedet."),
      "ui_feedback_idea_example": MessageLookupByLibrary.simpleMessage(
          "Lad mig fastgøre et opslag på min profil"),
      "ui_feedback_idea_hint": MessageLookupByLibrary.simpleMessage(
          "Hvad du gerne vil have, og hvad det ville lade dig gøre."),
      "ui_feedback_idea_label":
          MessageLookupByLibrary.simpleMessage("Hvad ville hjælpe"),
      "ui_feedback_kind_bug":
          MessageLookupByLibrary.simpleMessage("Et problem"),
      "ui_feedback_kind_idea": MessageLookupByLibrary.simpleMessage("En idé"),
      "ui_feedback_kind_question":
          MessageLookupByLibrary.simpleMessage("Et spørgsmål"),
      "ui_feedback_privacy": MessageLookupByLibrary.simpleMessage(
          "Kun Kyron-teamet læser dette. Det sendes med din konto, så vi kan svare via e-mail, og med den version af appen, du bruger. Sletter du din konto, slettes det også."),
      "ui_feedback_question_example":
          MessageLookupByLibrary.simpleMessage("Hvordan slår jeg et ord fra?"),
      "ui_feedback_question_hint": MessageLookupByLibrary.simpleMessage(
          "Hvad du prøver at gøre, og hvor du sidder fast."),
      "ui_feedback_question_label":
          MessageLookupByLibrary.simpleMessage("Dit spørgsmål"),
      "ui_feedback_unreachable": MessageLookupByLibrary.simpleMessage(
          "Kyron kunne ikke nås. Tjek din forbindelse, og prøv igen. Intet er skrevet endnu, så intet er tabt."),
      "ui_log_clear": MessageLookupByLibrary.simpleMessage("Ryd"),
      "ui_log_empty_detail": MessageLookupByLibrary.simpleMessage(
          "Mislykkede forespørgsler og andre vigtige hændelser vises her."),
      "ui_muted_tab": MessageLookupByLibrary.simpleMessage("Slået fra"),
      "ui_muted_words_empty": MessageLookupByLibrary.simpleMessage(
          "Tilføj et ord eller et tag ovenfor. Opslag med det holdes ude af dit feed."),
      "ui_muted_words_intro": MessageLookupByLibrary.simpleMessage(
          "Opslag, der indeholder et af disse, holdes ude af dit feed. Store og små bogstaver ignoreres, og et ord matcher også inde i længere ord, så „spoiler“ også fanger „spoilers“."),
      "ui_nobody_blocked":
          MessageLookupByLibrary.simpleMessage("Ingen blokeret"),
      "ui_nobody_blocked_detail": MessageLookupByLibrary.simpleMessage(
          "Blokering skjuler jer for hinanden, begge veje. Bloker nogen fra menuen på deres profil."),
      "ui_nobody_muted":
          MessageLookupByLibrary.simpleMessage("Ingen slået fra"),
      "ui_nobody_muted_detail": MessageLookupByLibrary.simpleMessage(
          "At slå en konto fra skjuler deres opslag uden at fortælle dem det. Slå nogen fra fra menuen på deres profil eller et opslag."),
      "ui_password": MessageLookupByLibrary.simpleMessage("Adgangskode"),
      "ui_password_mismatch":
          MessageLookupByLibrary.simpleMessage("De matcher ikke."),
      "ui_password_other_devices": MessageLookupByLibrary.simpleMessage(
          "Du forbliver logget ind på denne enhed. Andre enheder logges ud."),
      "ui_password_too_short":
          MessageLookupByLibrary.simpleMessage("Brug mindst 8 tegn."),
      "ui_password_update_failed": MessageLookupByLibrary.simpleMessage(
          "Din adgangskode kunne ikke opdateres. Prøv igen."),
      "ui_password_updated":
          MessageLookupByLibrary.simpleMessage("Adgangskoden er opdateret."),
      "ui_profile_did_copied":
          MessageLookupByLibrary.simpleMessage("DID kopieret"),
      "ui_profile_empty_likes": MessageLookupByLibrary.simpleMessage(
          "Opslag, du synes om, gemmes her, kun for dig."),
      "ui_profile_empty_media_mine": MessageLookupByLibrary.simpleMessage(
          "Du har ikke slået nogen billeder eller klip op."),
      "ui_profile_empty_media_other": MessageLookupByLibrary.simpleMessage(
          "{name} har ikke slået nogen billeder eller klip op."),
      "ui_profile_empty_posts_mine": MessageLookupByLibrary.simpleMessage(
          "Alt, hvad du slår op, vises her."),
      "ui_profile_empty_posts_other": MessageLookupByLibrary.simpleMessage(
          "{name} har ikke slået noget op endnu."),
      "ui_profile_load_failed_mine": MessageLookupByLibrary.simpleMessage(
          "Din profil kunne ikke indlæses"),
      "ui_profile_load_failed_other":
          MessageLookupByLibrary.simpleMessage("@{handle} kunne ikke indlæses"),
      "ui_pw_rule_length":
          MessageLookupByLibrary.simpleMessage("Mindst 8 tegn"),
      "ui_pw_rule_lower":
          MessageLookupByLibrary.simpleMessage("Lille bogstav (a–z)"),
      "ui_pw_rule_number":
          MessageLookupByLibrary.simpleMessage("Mindst ét tal"),
      "ui_pw_rule_symbol":
          MessageLookupByLibrary.simpleMessage("Symbol (!@#…)"),
      "ui_pw_rule_upper":
          MessageLookupByLibrary.simpleMessage("Stort bogstav (A–Z)"),
      "ui_report_entries": MessageLookupByLibrary.simpleMessage(
          "{count} seneste poster. Gennemse dem under Om › Systemlog, før du sender."),
      "ui_report_privacy": MessageLookupByLibrary.simpleMessage(
          "Kun Kyron-teamet læser dette. Det sendes med din konto, så vi kan følge op. Læs loggen først under Om › Systemlog, hvis du vil se præcis, hvad der sendes med."),
      "ui_report_sent": MessageLookupByLibrary.simpleMessage("Sendt, tak."),
      "ui_report_sent_number": MessageLookupByLibrary.simpleMessage(
          "Sendt, tak. Det er rapport #{number}."),
      "ui_report_what_went_wrong":
          MessageLookupByLibrary.simpleMessage("Hvad gik galt?"),
      "ui_settings_about_help": MessageLookupByLibrary.simpleMessage(
          "Version, politikker, status og systemloggen"),
      "ui_settings_autoplay_help": MessageLookupByLibrary.simpleMessage(
          "Stop videoer i at afspille af sig selv, når du scroller"),
      "ui_settings_did_help": MessageLookupByLibrary.simpleMessage(
          "Din decentraliserede identifikator"),
      "ui_settings_moderation":
          MessageLookupByLibrary.simpleMessage("Moderation"),
      "ui_settings_moderation_help": MessageLookupByLibrary.simpleMessage(
          "Rapporter og klager, der venter på gennemgang"),
      "ui_settings_muted_words_help": MessageLookupByLibrary.simpleMessage(
          "Hold opslag med disse ude af dit feed"),
      "ui_settings_not_signed_in":
          MessageLookupByLibrary.simpleMessage("Ikke logget ind"),
      "ui_settings_notifications_help":
          MessageLookupByLibrary.simpleMessage("Notifikationsindstillinger"),
      "ui_settings_privacy_safety":
          MessageLookupByLibrary.simpleMessage("Privatliv og sikkerhed"),
      "ui_settings_standing_help": MessageLookupByLibrary.simpleMessage(
          "Beslutninger om din konto, og klager"),
      "ui_settings_text_size_help":
          MessageLookupByLibrary.simpleMessage("Juster tekststørrelse"),
      "ui_settings_your_account":
          MessageLookupByLibrary.simpleMessage("Din konto"),
      "ui_soon_lens_detail": MessageLookupByLibrary.simpleMessage(
          "Optagelse og udgivelse af AR-linser er stadig under udvikling. Intet, du optager, ville blive gemt endnu, så kameraet forbliver lukket."),
      "ui_soon_lens_heading":
          MessageLookupByLibrary.simpleMessage("Linser er ikke klar endnu"),
      "ui_soon_lens_title": MessageLookupByLibrary.simpleMessage("AR-linse"),
      "ui_soon_live_detail": MessageLookupByLibrary.simpleMessage(
          "At gå live kræver en medieserver, som Kyron ikke kører endnu. At starte en udsendelse nu ville sætte dig i et rum, ingen kan komme ind i. At optage et stemmeopslag virker allerede i dag."),
      "ui_soon_live_heading":
          MessageLookupByLibrary.simpleMessage("At gå live er ikke klar endnu"),
      "ui_soon_live_title": MessageLookupByLibrary.simpleMessage("Gå live"),
      "ui_soon_poll_detail": MessageLookupByLibrary.simpleMessage(
          "Afstemninger kræver et sted at gemme valgmulighederne og tælle stemmerne. Det er ikke på plads endnu, så en afstemning slået op i dag ville miste alle svar."),
      "ui_soon_poll_heading": MessageLookupByLibrary.simpleMessage(
          "Afstemninger er ikke klar endnu"),
      "ui_soon_poll_title": MessageLookupByLibrary.simpleMessage("Afstemning"),
      "ui_soon_write_instead":
          MessageLookupByLibrary.simpleMessage("Skriv et tekstopslag i stedet"),
      "ui_status_check_again":
          MessageLookupByLibrary.simpleMessage("Tjek igen"),
      "ui_status_detail": MessageLookupByLibrary.simpleMessage("Detalje"),
      "ui_status_mirror": MessageLookupByLibrary.simpleMessage("Spejltabeller"),
      "ui_status_not_right": MessageLookupByLibrary.simpleMessage(
          "Kyron svarede, men noget er ikke i orden."),
      "ui_status_round_trip": MessageLookupByLibrary.simpleMessage("Rundtur"),
      "ui_support_ask":
          MessageLookupByLibrary.simpleMessage("Stil et spørgsmål"),
      "ui_support_ask_detail": MessageLookupByLibrary.simpleMessage(
          "Om din konto, eller hvordan noget virker"),
      "ui_support_by_email": MessageLookupByLibrary.simpleMessage("Via e-mail"),
      "ui_support_crash_detail": MessageLookupByLibrary.simpleMessage(
          "Hvis Kyron gik ned: sender appens log med"),
      "ui_support_in_app": MessageLookupByLibrary.simpleMessage("I appen"),
      "ui_support_intro": MessageLookupByLibrary.simpleMessage(
          "Skriv til Kyron-teamet herfra. Det når os privat, med din konto, og vi svarer på e-mailadressen på den."),
      "ui_support_no_mail": MessageLookupByLibrary.simpleMessage(
          "Ingen mailapp åbnede. {address} er kopieret."),
      "ui_support_privacy":
          MessageLookupByLibrary.simpleMessage("Privatliv og dine data"),
      "ui_support_report":
          MessageLookupByLibrary.simpleMessage("Rapportér et problem"),
      "ui_support_report_detail": MessageLookupByLibrary.simpleMessage(
          "Noget er i stykker eller gør ikke, hvad det skal"),
      "ui_support_report_hint": MessageLookupByLibrary.simpleMessage(
          "Brug menuen på et opslag eller en konto for at rapportere det: så ved vi præcis, hvilken du mener."),
      "ui_support_safety":
          MessageLookupByLibrary.simpleMessage("Sikkerhed og misbrug"),
      "ui_support_status_detail": MessageLookupByLibrary.simpleMessage(
          "Om Kyron er nede for alle, eller kun for dig"),
      "ui_text_size_large": MessageLookupByLibrary.simpleMessage("Stor"),
      "ui_text_size_larger": MessageLookupByLibrary.simpleMessage("Større"),
      "ui_text_size_medium": MessageLookupByLibrary.simpleMessage("Mellem"),
      "ui_text_size_preview": MessageLookupByLibrary.simpleMessage(
          "Kyron er et sted at sige noget, der er værd at læse."),
      "ui_text_size_small": MessageLookupByLibrary.simpleMessage("Lille"),
      "ui_theme_dark_detail":
          MessageLookupByLibrary.simpleMessage("Altid mørk"),
      "ui_theme_dim": MessageLookupByLibrary.simpleMessage("Dæmpet"),
      "ui_theme_dim_detail": MessageLookupByLibrary.simpleMessage(
          "En blødere mørk, blågrå i stedet for sort"),
      "ui_theme_light_detail":
          MessageLookupByLibrary.simpleMessage("Altid lys"),
      "ui_theme_system_detail": MessageLookupByLibrary.simpleMessage(
          "Følg telefonens egen lyse eller mørke indstilling"),
      "ui_unblock": MessageLookupByLibrary.simpleMessage("Fjern blokering"),
      "ui_unmute": MessageLookupByLibrary.simpleMessage("Slå til igen"),
      "ui_verify_about": MessageLookupByLibrary.simpleMessage("Hvem du er"),
      "ui_verify_about_help": MessageLookupByLibrary.simpleMessage(
          "Med dine egne ord: hvad den, der gennemgår, bør vide."),
      "ui_verify_about_hint": MessageLookupByLibrary.simpleMessage(
          "Jeg skriver om fugle her og på min egen side."),
      "ui_verify_add_link":
          MessageLookupByLibrary.simpleMessage("Tilføj endnu et link"),
      "ui_verify_again": MessageLookupByLibrary.simpleMessage(
          "Du kan spørge igen fra {date}."),
      "ui_verify_ask":
          MessageLookupByLibrary.simpleMessage("Bed om verificering"),
      "ui_verify_before":
          MessageLookupByLibrary.simpleMessage("Før du spørger"),
      "ui_verify_cat_creator": MessageLookupByLibrary.simpleMessage("Skaber"),
      "ui_verify_cat_journalist":
          MessageLookupByLibrary.simpleMessage("Journalist"),
      "ui_verify_cat_org":
          MessageLookupByLibrary.simpleMessage("Organisation eller brand"),
      "ui_verify_cat_other":
          MessageLookupByLibrary.simpleMessage("Noget andet"),
      "ui_verify_cat_public":
          MessageLookupByLibrary.simpleMessage("Offentlig person"),
      "ui_verify_denied": MessageLookupByLibrary.simpleMessage(
          "Anmodning {number} blev ikke godkendt"),
      "ui_verify_done":
          MessageLookupByLibrary.simpleMessage("Du er verificeret"),
      "ui_verify_edit_profile":
          MessageLookupByLibrary.simpleMessage("Rediger din profil"),
      "ui_verify_email_enter_code":
          MessageLookupByLibrary.simpleMessage("Indtast den 6-cifrede kode"),
      "ui_verify_email_resend_in": MessageLookupByLibrary.simpleMessage(
          "Send koden igen om {seconds} sekunder"),
      "ui_verify_email_sent_to":
          MessageLookupByLibrary.simpleMessage("Vi sendte den til {email}"),
      "ui_verify_email_verify": MessageLookupByLibrary.simpleMessage("Bekræft"),
      "ui_verify_hero":
          MessageLookupByLibrary.simpleMessage("Bliv verificeret på Kyron"),
      "ui_verify_hero_1": MessageLookupByLibrary.simpleMessage("Bliv"),
      "ui_verify_hero_2": MessageLookupByLibrary.simpleMessage("verificeret"),
      "ui_verify_hero_3": MessageLookupByLibrary.simpleMessage("på Kyron."),
      "ui_verify_intro": MessageLookupByLibrary.simpleMessage(
          "Mærket viser, at nogen fra Kyron-teamet har tjekket, at kontoen er den, den siger, den er. Det giver ingen ekstra rækkevidde, og det er ikke til salg."),
      "ui_verify_keeps": MessageLookupByLibrary.simpleMessage(
          "Mærket bliver, så længe dit navn gør. Skifter du navn, forsvinder det, indtil nogen har tjekket det nye."),
      "ui_verify_link_first":
          MessageLookupByLibrary.simpleMessage("Hvor vi kan tjekke"),
      "ui_verify_link_more":
          MessageLookupByLibrary.simpleMessage("Endnu et link"),
      "ui_verify_links_help": MessageLookupByLibrary.simpleMessage(
          "En side eller en anden profil, der siger, at denne Kyron-konto er din: sæt dit Kyron-navn, eller et link til din profil, på den. Kyron beder aldrig om id-dokumenter."),
      "ui_verify_load_failed": MessageLookupByLibrary.simpleMessage(
          "Din status kunne ikke indlæses"),
      "ui_verify_need_ticks": MessageLookupByLibrary.simpleMessage(
          "Alt ovenfor skal have et flueben, før du kan spørge."),
      "ui_verify_req_age": MessageLookupByLibrary.simpleMessage(
          "En konto, der er mindst {days} dage gammel"),
      "ui_verify_req_bio":
          MessageLookupByLibrary.simpleMessage("En bio, der siger, hvem du er"),
      "ui_verify_req_name":
          MessageLookupByLibrary.simpleMessage("Dit navn på profilen"),
      "ui_verify_req_photo":
          MessageLookupByLibrary.simpleMessage("Et profilbillede"),
      "ui_verify_req_standing": MessageLookupByLibrary.simpleMessage(
          "Intet på din konto de seneste {days} dage"),
      "ui_verify_sent": MessageLookupByLibrary.simpleMessage(
          "Sendt. Et menneske kigger på det."),
      "ui_verify_since": MessageLookupByLibrary.simpleMessage("Siden {date}."),
      "ui_verify_step_ask": MessageLookupByLibrary.simpleMessage("Spørg"),
      "ui_verify_step_ask_detail": MessageLookupByLibrary.simpleMessage(
          "Hvem du er, og et link,\nder beviser det"),
      "ui_verify_step_badge": MessageLookupByLibrary.simpleMessage("Mærket"),
      "ui_verify_step_badge_detail": MessageLookupByLibrary.simpleMessage(
          "Ved siden af dit navn,\noveralt hvor det vises"),
      "ui_verify_step_check":
          MessageLookupByLibrary.simpleMessage("Et menneske\ntjekker"),
      "ui_verify_step_check_detail": MessageLookupByLibrary.simpleMessage(
          "En fra teamet\nfølger dine links"),
      "ui_verify_title": MessageLookupByLibrary.simpleMessage("Verificering"),
      "ui_verify_waiting": MessageLookupByLibrary.simpleMessage(
          "Anmodning {number} ligger hos et menneske"),
      "ui_verify_waiting_detail": MessageLookupByLibrary.simpleMessage(
          "Sendt {date}, som {category}. Du får en notifikation, når det er afgjort."),
      "ui_verify_withdraw":
          MessageLookupByLibrary.simpleMessage("Træk anmodningen tilbage"),
      "ui_verify_withdrawn": MessageLookupByLibrary.simpleMessage(
          "Anmodningen er trukket tilbage."),
      "ui_voice_finish_failed": MessageLookupByLibrary.simpleMessage(
          "Optagelsen kunne ikke afsluttes: {error}"),
      "ui_voice_limit":
          MessageLookupByLibrary.simpleMessage("Op til ti minutter."),
      "ui_voice_listening": MessageLookupByLibrary.simpleMessage("Lytter…"),
      "ui_voice_no_mic": MessageLookupByLibrary.simpleMessage(
          "Kyron skal have tilladelse til at bruge mikrofonen for at optage. Du kan give den i enhedens indstillinger."),
      "ui_voice_start_failed": MessageLookupByLibrary.simpleMessage(
          "Optagelsen kunne ikke startes: {error}"),
      "ui_2fa_title": MessageLookupByLibrary.simpleMessage("Totrinslogin"),
      "ui_2fa_help": MessageLookupByLibrary.simpleMessage(
          "En godkendelseskode til personaleværktøjer"),
      "ui_2fa_intro": MessageLookupByLibrary.simpleMessage(
          "Personaleværktøjer beder om en kode fra en godkendelsesapp ud over dit login, så en stjålet adgangskode alene ikke kan bruge dem."),
      "ui_2fa_on":
          MessageLookupByLibrary.simpleMessage("Totrinslogin er slået til."),
      "ui_2fa_remove": MessageLookupByLibrary.simpleMessage("Fjern"),
      "ui_2fa_set_up": MessageLookupByLibrary.simpleMessage("Konfigurer"),
      "ui_2fa_scan": MessageLookupByLibrary.simpleMessage(
          "Scan dette med din godkendelsesapp, eller indtast nøglen nedenfor. Føj den til to apps, hvis du kan: mister du din eneste, skal du bede support om at fjerne den."),
      "ui_2fa_key": MessageLookupByLibrary.simpleMessage("Opsætningsnøgle"),
      "ui_2fa_copied":
          MessageLookupByLibrary.simpleMessage("Opsætningsnøgle kopieret"),
      "ui_2fa_confirm": MessageLookupByLibrary.simpleMessage("Bekræft"),
      "ui_2fa_failed": MessageLookupByLibrary.simpleMessage(
          "Kunne ikke starte opsætningen. Prøv igen."),
      "ui_2fa_wrong": MessageLookupByLibrary.simpleMessage(
          "Den kode virkede ikke. Tjek klokkeslættet på din telefon, og prøv igen."),
      "ui_2fa_code": MessageLookupByLibrary.simpleMessage("6-cifret kode"),
      "ui_2fa_enter": MessageLookupByLibrary.simpleMessage(
          "Indtast koden fra din godkendelsesapp"),
      "ui_2fa_verify": MessageLookupByLibrary.simpleMessage("Bekræft"),
      "ui_password_breached": MessageLookupByLibrary.simpleMessage(
          "Denne adgangskode er dukket op i et datalæk, så den er blandt de første, angribere prøver. Vælg en anden."),
      "ui_wallet_title": MessageLookupByLibrary.simpleMessage("Tegnebog"),
      "ui_wallet_spendable":
          MessageLookupByLibrary.simpleMessage("Mønter til rådighed"),
      "ui_wallet_received":
          MessageLookupByLibrary.simpleMessage("Samlet indtjening fra gaver"),
      "ui_wallet_qualifying": MessageLookupByLibrary.simpleMessage(
          "Fra kvalificerede gaver før kontrol af udbetaling"),
      "ui_wallet_available_earnings": MessageLookupByLibrary.simpleMessage(
          "Tilgængelig efter tilbageholdelse af udbetalinger og reservationer"),
    };

final messageLookup = MessageLookup();
