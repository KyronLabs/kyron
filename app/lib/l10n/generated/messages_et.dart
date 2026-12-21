import 'package:intl/message_lookup_by_library.dart';

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'et';

  Map<String, dynamic> get messages => _notInlinedMessages(_notInlinedMessages);
}

Map<String, dynamic> _notInlinedMessages(_) => <String, dynamic>{
      "aWordPhraseOrTag": MessageLookupByLibrary.simpleMessage(
        "Sõna, fraas või #silt",
      ),
      "about": MessageLookupByLibrary.simpleMessage("Teave"),
      "addAnAnswer": MessageLookupByLibrary.simpleMessage("Lisa vastus"),
      "addMoreLanguages":
          MessageLookupByLibrary.simpleMessage("Lisa veel keeli…"),
      "agreeAndContinue":
          MessageLookupByLibrary.simpleMessage("Nõustu ja jätka"),
      "alreadyOnKyron":
          MessageLookupByLibrary.simpleMessage("Oled juba Kyronis?"),
      "analytics_comments":
          MessageLookupByLibrary.simpleMessage("Kommentaarid"),
      "analytics_distinct_people_not_opens":
          MessageLookupByLibrary.simpleMessage(
        "Eraldiseisvad inimesed, mitte avamised",
      ),
      "analytics_engagement": MessageLookupByLibrary.simpleMessage("Kaasatus"),
      "analytics_likes": MessageLookupByLibrary.simpleMessage("Meeldimised"),
      "analytics_no_viewers_yet": MessageLookupByLibrary.simpleMessage(
        "Vaatajaid veel pole",
      ),
      "analytics_nobody_opened_post": MessageLookupByLibrary.simpleMessage(
        "Keegi ei ole seda postitust veel avanud.",
      ),
      "analytics_posted": MessageLookupByLibrary.simpleMessage("Postitatud"),
      "analytics_saves": MessageLookupByLibrary.simpleMessage("Salvestused"),
      "analytics_viewers": MessageLookupByLibrary.simpleMessage("Vaatajad"),
      "analytics_viewers_per_day": MessageLookupByLibrary.simpleMessage(
        "VAATAJAD PÄEVAS",
      ),
      "and": MessageLookupByLibrary.simpleMessage("ja"),
      "answerNumber": (Object a0) => "Vastus ${a0}",
      "arLens": MessageLookupByLibrary.simpleMessage("AR-lääts"),
      "attachSystemLog":
          MessageLookupByLibrary.simpleMessage("Lisa süsteemilog"),
      "audit_about_screen_12_mb_e39721d6": MessageLookupByLibrary.simpleMessage(
        "12 MB",
      ),
      "audit_about_subscreens_round_trip_64776b4c":
          MessageLookupByLibrary.simpleMessage("Edasi-tagasi"),
      "audit_about_subscreens_support_kyron_so_a3a84d0f":
          MessageLookupByLibrary.simpleMessage("support@kyron.so"),
      "audit_about_subscreens_token_verification_7934e1f2":
          MessageLookupByLibrary.simpleMessage("TOKENI KINNITUS"),
      "audit_ar_lens_screen_try_again_cdec8872":
          MessageLookupByLibrary.simpleMessage("Proovi uuesti"),
      "audit_browser_engine_window_stop_39c04883":
          MessageLookupByLibrary.simpleMessage("window.stop();"),
      "audit_browser_sheet_try_again_44bc94ba":
          MessageLookupByLibrary.simpleMessage("Proovi uuesti"),
      "audit_coming_soon_screen_starting_a_broadcast_now_would_put_you_in_ca771e8b":
          MessageLookupByLibrary.simpleMessage(
        "Levituse alustamine nüüd viiks sind ruumi, kuhu keegi ei saaks",
      ),
      "audit_communities_screen_start_a_community_06c8ec4f":
          MessageLookupByLibrary.simpleMessage("Alusta kogukonda"),
      "audit_communities_screen_what_is_it_for_optional_e7e82092":
          MessageLookupByLibrary.simpleMessage("Milleks see on? (valikuline)"),
      "audit_community_manage_screen_back_in_e495a750":
          MessageLookupByLibrary.simpleMessage("tagasi."),
      "audit_community_manage_screen_back_in_from_this_list_9496a4fd":
          MessageLookupByLibrary.simpleMessage("tagasi sellest nimekirjast."),
      "audit_community_manage_screen_closing_it_f490fb09":
          MessageLookupByLibrary.simpleMessage("Sulgemine"),
      "audit_community_screen_join_first_7798cafc":
          MessageLookupByLibrary.simpleMessage("Esmalt liitu"),
      "audit_composer_screen_coming_soon_431fd23d":
          MessageLookupByLibrary.simpleMessage("Peagi"),
      "audit_composer_screen_posting_as_you_45d69932":
          MessageLookupByLibrary.simpleMessage("Postitatakse sinu nime alt"),
      "audit_create_fab_post_in_this_community_0a42daf2":
          MessageLookupByLibrary.simpleMessage("postita selles kogukonnas"),
      "audit_drafts_screen_just_now_17a8d48a":
          MessageLookupByLibrary.simpleMessage(
        "Äsja",
      ),
      "audit_empty_state_try_again_80ef48cd":
          MessageLookupByLibrary.simpleMessage(
        "Proovi uuesti",
      ),
      "audit_explore_screen_topic_1_83830b41":
          MessageLookupByLibrary.simpleMessage(
        "Teema 1",
      ),
      "audit_feed_canvas_for_you_aa3c510d":
          MessageLookupByLibrary.simpleMessage(
        "Sulle",
      ),
      "audit_forgot_password_screen_has_anything_65044193":
          MessageLookupByLibrary.simpleMessage("kas seal on midagi."),
      "audit_forgot_password_screen_its_way_to_it_now_271a6cea":
          MessageLookupByLibrary.simpleMessage("see on selle teel nüüd."),
      "audit_google_button_not_bbd76526": MessageLookupByLibrary.simpleMessage(
        ", mitte",
      ),
      "audit_inline_video_am_i_moving_4618f78c":
          MessageLookupByLibrary.simpleMessage("kas ma liigun"),
      "audit_inline_video_turn_sound_off_97714bbc":
          MessageLookupByLibrary.simpleMessage("Lülita heli välja"),
      "audit_inline_video_turn_sound_on_83671c54":
          MessageLookupByLibrary.simpleMessage("Lülita heli sisse"),
      "audit_interest_tabs_for_you_7ef9e823":
          MessageLookupByLibrary.simpleMessage(
        "Sulle",
      ),
      "audit_interest_tabs_your_tabs_c3ba148f":
          MessageLookupByLibrary.simpleMessage("Sinu vahekaardid"),
      "audit_media_tray_alt_784030d4":
          MessageLookupByLibrary.simpleMessage("+ ALT"),
      "audit_mention_picker_sheet_try_again_fd5d5dd7":
          MessageLookupByLibrary.simpleMessage("Proovi uuesti"),
      "audit_password_requirements_symbol_322aed1e":
          MessageLookupByLibrary.simpleMessage("Sümbol (!@#…)"),
      "audit_post_analytics_screen_viewers_per_day_5d881f10":
          MessageLookupByLibrary.simpleMessage("VAATAJAD PÄEVAS"),
      "audit_post_detail_screen_sublist_1_join_b0a5d508":
          MessageLookupByLibrary.simpleMessage(").sublist(1).join("),
      "audit_post_list_view_could_not_load_4dd86c79":
          MessageLookupByLibrary.simpleMessage("ei saanud laadida"),
      "audit_post_options_sheet_this_post_99bfa981":
          MessageLookupByLibrary.simpleMessage("see postitus"),
      "audit_post_text_a_b_780da9a1":
          MessageLookupByLibrary.simpleMessage("a#b"),
      "audit_report_screen_anything_to_add_optional_f0051fa4":
          MessageLookupByLibrary.simpleMessage(
              "Kas midagi lisada? (valikuline)"),
      "audit_report_screen_this_post_820d9740":
          MessageLookupByLibrary.simpleMessage("see postitus"),
      "audit_search_filter_sheet_from_an_account_f6a22687":
          MessageLookupByLibrary.simpleMessage("Kasutajakontolt"),
      "audit_settings_screen_did_plc_abc_825b4f49":
          MessageLookupByLibrary.simpleMessage("did:plc:abc…"),
      "audit_settings_screen_log_out_0b39bfb2":
          MessageLookupByLibrary.simpleMessage("Logi välja"),
      "audit_settings_screen_your_account_bcdf27af":
          MessageLookupByLibrary.simpleMessage("Sinu konto"),
      "audit_settings_subscreens_confirm_password_f0e1f449":
          MessageLookupByLibrary.simpleMessage("Kinnita parool"),
      "audit_settings_subscreens_not_now_e1657fa9":
          MessageLookupByLibrary.simpleMessage("mitte praegu"),
      "audit_skeleton_loading_18e82bcc": MessageLookupByLibrary.simpleMessage(
        "Laadimine…",
      ),
      "audit_sliding_drawer_content_kyron_v1_0_0_d696e73a":
          MessageLookupByLibrary.simpleMessage("Kyron v1.0.0"),
      "audit_story_pill_posting_bb613f87": MessageLookupByLibrary.simpleMessage(
        "Postitatakse…",
      ),
      "audit_story_viewer_3h_ago_174dc80d":
          MessageLookupByLibrary.simpleMessage(
        "3h tagasi",
      ),
      "audit_story_viewer_copy_story_link_2bd1546c":
          MessageLookupByLibrary.simpleMessage("Kopeeri loo link"),
      "audit_story_viewer_your_story_b706ecb4":
          MessageLookupByLibrary.simpleMessage("Sinu lugu"),
      "audit_terms_gate_your_account_your_posts_and_what_you_tap_o_b0ad78ef":
          MessageLookupByLibrary.simpleMessage(
        "Sinu konto, sinu postitused ja see, mida sa puudutad, nii et",
      ),
      "audit_topic_picker_add_a_topic_25baaf8a":
          MessageLookupByLibrary.simpleMessage("Lisa teema"),
      "audit_url_preview_its_own_8b362f95":
          MessageLookupByLibrary.simpleMessage(
        "oma.",
      ),
      "authorBlocked": (Object a0) => "${a0} blokeeritud",
      "authorPostsHidden": (Object a0) =>
          "Sa ei näe postitusi kasutajalt ${a0}",
      "block": MessageLookupByLibrary.simpleMessage("Blokeeri"),
      "blockAuthor": (Object a0) => "Blokeeri ${a0}?",
      "buildDetailsCopied": MessageLookupByLibrary.simpleMessage(
        "Koosteteave kopeeritud",
      ),
      "bullet": MessageLookupByLibrary.simpleMessage("•"),
      "byContinuingAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "Jätkates nõustute meie",
      ),
      "byContinuingAgreeTermsPrivacy": MessageLookupByLibrary.simpleMessage(
        "Jätkates nõustute meie kasutustingimuste ja privaatsuspoliitikaga",
      ),
      "bySigningUpAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "Registreerudes nõustute meie",
      ),
      "cancel": MessageLookupByLibrary.simpleMessage("Tühista"),
      "change": MessageLookupByLibrary.simpleMessage("Muuda"),
      "changeEmail":
          MessageLookupByLibrary.simpleMessage("Muuda e-posti aadressi"),
      "checkEmailConfirm": MessageLookupByLibrary.simpleMessage(
        "Kontrolli oma e-posti, et konto kinnitada.",
      ),
      "checkKyronReachable": MessageLookupByLibrary.simpleMessage(
        "Kontrolli, kas Kyron on kättesaadav",
      ),
      "clear": MessageLookupByLibrary.simpleMessage("Tühjenda"),
      "close": MessageLookupByLibrary.simpleMessage("Sulge"),
      "closeCommunity": (Object a0) => "Sulge ${a0}?",
      "closeIt": MessageLookupByLibrary.simpleMessage("Sulge see"),
      "closeThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Sulge see kogukond",
      ),
      "communities": MessageLookupByLibrary.simpleMessage("Kogukonnad"),
      "communitiesEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "Leia üks 'Avasta' alt või alusta enda oma.",
      ),
      "composer_placeholder_hot_take": MessageLookupByLibrary.simpleMessage(
        "Esita tuline arvamus (või leebe)",
      ),
      "composer_placeholder_rattling": MessageLookupByLibrary.simpleMessage(
        "Mis sul peas mõlgub?",
      ),
      "composer_placeholder_say": MessageLookupByLibrary.simpleMessage(
        "Ütle midagi, mida ainult sina oskad öelda…",
      ),
      "composer_placeholder_signal": MessageLookupByLibrary.simpleMessage(
        "See on sinu signaal — saada see",
      ),
      "composer_placeholder_think": MessageLookupByLibrary.simpleMessage(
        "Tippige, rääkige või mõtle valjult",
      ),
      "confirmPassword": MessageLookupByLibrary.simpleMessage("Kinnita parool"),
      "contactSupport":
          MessageLookupByLibrary.simpleMessage("Võta ühendust toega"),
      "contentLanguagesNotFilteringYet": MessageLookupByLibrary.simpleMessage(
        "Postitustel ei ole veel märgitud keelt, seega see praegu sinu voogu ei filtreeri. Sinu valik salvestatakse tulevikuks, kui need keeltekanded olemas on.",
      ),
      "continueAction": MessageLookupByLibrary.simpleMessage("Jätka"),
      "continueWithEmail":
          MessageLookupByLibrary.simpleMessage("Jätka e-postiga"),
      "copy": MessageLookupByLibrary.simpleMessage("Kopeeri"),
      "copyReportInstead": MessageLookupByLibrary.simpleMessage(
        "Kopeeri selle asemel raport",
      ),
      "couldNotOpenGoogleSignIn": (Object a0) =>
          "Google'i sisselogimist ei saanud avada. ${a0}",
      "couldNotSignOut": (Object a0) => "Ei saanud välja logida: ${a0}",
      "couldNotTakePicture": MessageLookupByLibrary.simpleMessage(
        "Seda pilti ei saanud teha.",
      ),
      "country_helper": MessageLookupByLibrary.simpleMessage(
          "Näidatakse sinu profiilil ja sinu postituste all."),
      "country_no_match": MessageLookupByLibrary.simpleMessage(
          "Ükski riik ei vasta päringule „{query}“."),
      "country_none": MessageLookupByLibrary.simpleMessage("Ära näita riiki"),
      "country_search": MessageLookupByLibrary.simpleMessage("Otsi riike"),
      "country_shown": MessageLookupByLibrary.simpleMessage(
          "Näidatakse sinu profiilil ja sinu postituste all. Kui näed kellegi postitusi, loetakse sinu riik tema Ülevaates kokku, ainult vähemalt viieliikmelistes rühmades ja mitte kunagi nimepidi."),
      "country_suggested":
          MessageLookupByLibrary.simpleMessage("Sinu telefoni seadetest"),
      "create": MessageLookupByLibrary.simpleMessage("Loo"),
      "createAccount": MessageLookupByLibrary.simpleMessage("Loo konto"),
      "createYourAccount":
          MessageLookupByLibrary.simpleMessage("Loo oma konto"),
      "createYourProfile":
          MessageLookupByLibrary.simpleMessage("Loo oma profiil"),
      "create_ar_lens": MessageLookupByLibrary.simpleMessage("AR-lääts"),
      "create_go_live": MessageLookupByLibrary.simpleMessage(
        "Alusta otseülekannet",
      ),
      "create_text_post":
          MessageLookupByLibrary.simpleMessage("Tekstipostitus"),
      "create_voice_post": MessageLookupByLibrary.simpleMessage("Helipostitus"),
      "delete": MessageLookupByLibrary.simpleMessage("Kustuta"),
      "deleteThisComment": MessageLookupByLibrary.simpleMessage(
        "Kustuta see kommentaar?",
      ),
      "deleteThisPost": MessageLookupByLibrary.simpleMessage(
        "Kustuta see postitus?",
      ),
      "describeAttachment": MessageLookupByLibrary.simpleMessage(
        "Kirjelda seda manust",
      ),
      "description": MessageLookupByLibrary.simpleMessage("Kirjeldus"),
      "didCopied": MessageLookupByLibrary.simpleMessage(
        "DID kopeeritud lõikelauale",
      ),
      "done": MessageLookupByLibrary.simpleMessage("Valmis"),
      "draft_close_composer_detail": MessageLookupByLibrary.simpleMessage(
        "Sulge kirjutaja, kui midagi on kirjutatud, ja sulle pakutakse mustandit.",
      ),
      "draft_days_ago":
          MessageLookupByLibrary.simpleMessage("{days} päeva tagasi"),
      "draft_hours_ago": MessageLookupByLibrary.simpleMessage(
        "{hours} tundi tagasi",
      ),
      "draft_just_now": MessageLookupByLibrary.simpleMessage("Äsja"),
      "draft_minutes_ago": MessageLookupByLibrary.simpleMessage(
        "{minutes} minutit tagasi",
      ),
      "draft_nothing_empty": MessageLookupByLibrary.simpleMessage(
        "Midagi pole veel kirjutatud",
      ),
      "draft_poll_empty": MessageLookupByLibrary.simpleMessage(
        "Küsitlus, küsimus puudub veel",
      ),
      "draft_quote_empty": MessageLookupByLibrary.simpleMessage(
        "Tsitaat, midagi pole veel kirjutatud",
      ),
      "drafts": MessageLookupByLibrary.simpleMessage("Mustandid"),
      "editProfile": MessageLookupByLibrary.simpleMessage("Muuda profiili"),
      "email": MessageLookupByLibrary.simpleMessage("E-post"),
      "emailNotifications": MessageLookupByLibrary.simpleMessage(
        "E-posti teavitused",
      ),
      "explore": MessageLookupByLibrary.simpleMessage("Avasta"),
      "faceTrackingUnavailable": MessageLookupByLibrary.simpleMessage(
        "Näojälgimine ei ole sellel seadmel saadaval.",
      ),
      "feedTagDetail": (Object a0) => "Veel ei ole postitusi #${a0} all.",
      "follow_author":
          MessageLookupByLibrary.simpleMessage("Jälgi kasutajat {name}"),
      "followers": MessageLookupByLibrary.simpleMessage("Jälgijad"),
      "following": MessageLookupByLibrary.simpleMessage("Järgitud"),
      "forgotPassword":
          MessageLookupByLibrary.simpleMessage("Unustasid parooli?"),
      "gettingHelp": MessageLookupByLibrary.simpleMessage("Abi saamine"),
      "googleContinue":
          MessageLookupByLibrary.simpleMessage("Jätka Google'iga"),
      "googleSignIn":
          MessageLookupByLibrary.simpleMessage("Logi sisse Google'iga"),
      "googleSignInDesktopExplanation": (Object a0) =>
          "Google edastab lõpetatud sisselogimise Kyronile lingi kaudu, millele vastavad ainult Android ja iOS, nii et ${a0} brauseril ei oleks kohta, kuhu see tagasi saata.\\n\\nKui sul on juba Kyroni konto Google'i kaudu, kasuta Jätka e-postiga sama aadressi ja puuduta Unustasid parooli — see saadab sulle e-kirja lingiga, mille kaudu saad parooli määrata.",
      "googleSignInNeedsPhoneApp": MessageLookupByLibrary.simpleMessage(
        "Google'i sisselogimiseks on vaja telefonirakendust.",
      ),
      "googleSignUp": MessageLookupByLibrary.simpleMessage(
        "Registreeru Google'iga",
      ),
      "guidesAndAnswers": MessageLookupByLibrary.simpleMessage(
        "Juhendid ja vastused sagedastele küsimustele",
      ),
      "handle": MessageLookupByLibrary.simpleMessage("käepide"),
      "helpAndSupport": MessageLookupByLibrary.simpleMessage("Abi ja tugi"),
      "helpCentre": MessageLookupByLibrary.simpleMessage("Abikeskus"),
      "home": MessageLookupByLibrary.simpleMessage("Avaleht"),
      "inOneLine": MessageLookupByLibrary.simpleMessage("Ühes reas"),
      "ins_account": MessageLookupByLibrary.simpleMessage("Sinu konto"),
      "ins_act_community": MessageLookupByLibrary.simpleMessage("Ava kogukond"),
      "ins_act_post": MessageLookupByLibrary.simpleMessage("Kirjuta postitus"),
      "ins_act_post_open":
          MessageLookupByLibrary.simpleMessage("Vaata postitust"),
      "ins_act_profile":
          MessageLookupByLibrary.simpleMessage("Muuda oma profiili"),
      "ins_active": MessageLookupByLibrary.simpleMessage("Millal nad kohal on"),
      "ins_active_note":
          MessageLookupByLibrary.simpleMessage("Sinu ajavööndis."),
      "ins_ages": MessageLookupByLibrary.simpleMessage("Vanused"),
      "ins_ages_note": MessageLookupByLibrary.simpleMessage(
          "{known} inimeselt, kelleni jõudsid ja kes on sünnipäeva märkinud."),
      "ins_chart": MessageLookupByLibrary.simpleMessage(
          "Inimesed, kelleni jõudsid, päevade kaupa"),
      "ins_communities":
          MessageLookupByLibrary.simpleMessage("Kogukonnad, kus nad on"),
      "ins_countries": MessageLookupByLibrary.simpleMessage("Riigid"),
      "ins_countries_note": MessageLookupByLibrary.simpleMessage(
          "{known} inimeselt, kelleni jõudsid ja kelle profiilil on riik."),
      "ins_days": MessageLookupByLibrary.simpleMessage("Viimased {days} päeva"),
      "ins_failed": MessageLookupByLibrary.simpleMessage(
          "Ülevaateid ei õnnestunud laadida"),
      "ins_followers": MessageLookupByLibrary.simpleMessage("Jälgijad"),
      "ins_group_small": MessageLookupByLibrary.simpleMessage(
          "Ükski grupp pole veel näitamiseks piisavalt suur."),
      "ins_grow": MessageLookupByLibrary.simpleMessage("Kuidas kasvada"),
      "ins_interests":
          MessageLookupByLibrary.simpleMessage("Teemad, mida nad jälgivad"),
      "ins_likes": MessageLookupByLibrary.simpleMessage("Meeldimised"),
      "ins_new": MessageLookupByLibrary.simpleMessage("Uus"),
      "ins_new_followers":
          MessageLookupByLibrary.simpleMessage("Uued jälgijad"),
      "ins_no_posts_reached": MessageLookupByLibrary.simpleMessage(
          "Ükski sinu postitus ei jõudnud sel perioodil kellegini."),
      "ins_non_followers":
          MessageLookupByLibrary.simpleMessage("Ei jälgi sind"),
      "ins_not_collected_city": MessageLookupByLibrary.simpleMessage(
          "Riigid on need, mille inimesed oma profiilil valisid. Kyron ei kogu kellegi linna ega sugu, seega pole nende kohta midagi näidata."),
      "ins_opens": MessageLookupByLibrary.simpleMessage("Avamised"),
      "ins_post_line": MessageLookupByLibrary.simpleMessage(
          "jõudis {reach} inimeseni · {likes} meeldimist · {replies} vastust"),
      "ins_reach":
          MessageLookupByLibrary.simpleMessage("Inimesed, kelleni jõudsid"),
      "ins_reach_note": MessageLookupByLibrary.simpleMessage(
          "Iga inimene loetakse üks kord: talle näidati või ta avas mõne sinu postituse esimest korda. Uued jälgijad jälgivad sind endiselt; jälgimise lõpetamisi ei loeta."),
      "ins_replies": MessageLookupByLibrary.simpleMessage("Vastused"),
      "ins_reposts": MessageLookupByLibrary.simpleMessage("Jagamised"),
      "ins_saves": MessageLookupByLibrary.simpleMessage("Salvestused"),
      "ins_small": MessageLookupByLibrary.simpleMessage(
          "Kes on sinu publik, näidatakse, kui {floor} inimest on sel perioodil sinu postitusi näinud. Vähemaga võiks see kellelegi osutada."),
      "ins_small_title":
          MessageLookupByLibrary.simpleMessage("Inimesi pole veel piisavalt"),
      "ins_sum_mostly_followers": MessageLookupByLibrary.simpleMessage(
          "{pct}% neist jälgib sind juba: sinu postitused jõuavad peamiselt tuttavateni."),
      "ins_sum_mostly_strangers": MessageLookupByLibrary.simpleMessage(
          "{pct}% neist ei jälgi sind veel: sinu postitusi leitakse."),
      "ins_sum_reach_down_pct": MessageLookupByLibrary.simpleMessage(
          "Jõudsid {reach} inimeseni, {pct}% vähem kui eelmisel perioodil."),
      "ins_sum_reach_first": MessageLookupByLibrary.simpleMessage(
          "Jõudsid viimase {days} päeva jooksul {reach} inimeseni."),
      "ins_sum_reach_flat": MessageLookupByLibrary.simpleMessage(
          "Jõudsid {reach} inimeseni, umbes sama palju kui eelmisel perioodil."),
      "ins_sum_reach_none": MessageLookupByLibrary.simpleMessage(
          "Viimase {days} päeva jooksul ei näinud keegi uus sinu postitusi."),
      "ins_sum_reach_up_pct": MessageLookupByLibrary.simpleMessage(
          "Jõudsid {reach} inimeseni, {pct}% rohkem kui eelmisel perioodil."),
      "ins_sum_reach_up_times": MessageLookupByLibrary.simpleMessage(
          "Jõudsid {reach} inimeseni, {times}× rohkem kui eelmisel perioodil."),
      "ins_sum_top_interest": MessageLookupByLibrary.simpleMessage(
          "Rohkem neist jälgib teemat {name} kui ühtegi teist teemat."),
      "ins_tab_audience": MessageLookupByLibrary.simpleMessage("Publik"),
      "ins_tab_overview": MessageLookupByLibrary.simpleMessage("Ülevaade"),
      "ins_tip_add_avatar": MessageLookupByLibrary.simpleMessage(
          "Inimesed, kes leiavad sinu postituse, vaatavad enne jälgimist su profiili. Nägu või logo ütleb neile, et seal on keegi."),
      "ins_tip_add_avatar_t":
          MessageLookupByLibrary.simpleMessage("Lisa profiilipilt"),
      "ins_tip_add_bio": MessageLookupByLibrary.simpleMessage(
          "Ütle ühe reaga, millest sa postitad, et võõras teaks, mida sinu jälgimine talle annab."),
      "ins_tip_add_bio_t":
          MessageLookupByLibrary.simpleMessage("Kirjuta tutvustus"),
      "ins_tip_add_topics": MessageLookupByLibrary.simpleMessage(
          "{without} sinu {total} postitusest polnud teemat. Teema paneb postituse selle teema voogu ja selle jälgijate ette."),
      "ins_tip_add_topics_t":
          MessageLookupByLibrary.simpleMessage("Lisa postitustele teemad"),
      "ins_tip_answer_comments": MessageLookupByLibrary.simpleMessage(
          "{received} inimest vastas sinu postitustele ja sina vastasid {answered}. Nad hoolisid piisavalt, et kirjutada: vastus teeb lugejast püsikülastaja."),
      "ins_tip_answer_comments_t":
          MessageLookupByLibrary.simpleMessage("Vasta oma vastustele"),
      "ins_tip_best_time": MessageLookupByLibrary.simpleMessage(
          "Sinu publik on kõige aktiivsem {when}. Veidi enne seda tehtud postitusel on inimesi, kes selle vastu võtavad."),
      "ins_tip_best_time_t":
          MessageLookupByLibrary.simpleMessage("Postita, kui nad on kohal"),
      "ins_tip_convert_strangers": MessageLookupByLibrary.simpleMessage(
          "{reached} inimest, kes sind ei jälgi, nägid sinu postitusi ja {gained} hakkas jälgima. Las su tutvustus ja uusimad postitused ütlevad, mida sinult oodata."),
      "ins_tip_convert_strangers_t":
          MessageLookupByLibrary.simpleMessage("Muuda lugejad jälgijateks"),
      "ins_tip_more_like_top": MessageLookupByLibrary.simpleMessage(
          "Üks postitus jõudis {times}× rohkemate inimesteni kui su teised tavaliselt. Vaata, mida see teisiti tegi, ja tee seda rohkem."),
      "ins_tip_more_like_top_t":
          MessageLookupByLibrary.simpleMessage("Tee rohkem seda, mis töötas"),
      "ins_tip_post_in_community": MessageLookupByLibrary.simpleMessage(
          "Paljud, kes sinu postitusi näevad, on kogukonnas {name}. Seal postitamine viib sind ka ülejäänute ette."),
      "ins_tip_post_in_community_t":
          MessageLookupByLibrary.simpleMessage("Postita kogukonda {name}"),
      "ins_tip_post_more": MessageLookupByLibrary.simpleMessage(
          "Postitasid {days} päeva jooksul {posts} korda. Iga postitus on uus võimalus leitud saada ning ühtlane rütm hoiab sind jälgijate voogudes."),
      "ins_tip_post_more_t":
          MessageLookupByLibrary.simpleMessage("Postita sagedamini"),
      "ins_tip_post_something": MessageLookupByLibrary.simpleMessage(
          "Sa pole viimase {days} päeva jooksul postitanud. Ilma postituseta ei jõua miski kellegini."),
      "ins_tip_post_something_t":
          MessageLookupByLibrary.simpleMessage("Postita midagi"),
      "ins_title": MessageLookupByLibrary.simpleMessage("Ülevaated"),
      "ins_top_posts":
          MessageLookupByLibrary.simpleMessage("Parimad postitused"),
      "ins_vs_before": MessageLookupByLibrary.simpleMessage(
          "Võrreldes eelneva {days} päevaga"),
      "interest_add": MessageLookupByLibrary.simpleMessage("Lisa huvi"),
      "interest_drag_to_reorder": MessageLookupByLibrary.simpleMessage(
        "Lohista ümberjärjestamiseks",
      ),
      "interest_five_tabs_limit": MessageLookupByLibrary.simpleMessage(
        "Ribal mahub maksimaalselt viis vahekaarti. Eemalda üks, et lisada teine.",
      ),
      "interest_following": MessageLookupByLibrary.simpleMessage("Järgitud"),
      "interest_for_you": MessageLookupByLibrary.simpleMessage("Sulle"),
      "interest_hashtags_detail": MessageLookupByLibrary.simpleMessage(
        "Hashtagid ilmuvad siia, kui inimesed hakkavad neid kasutama.",
      ),
      "interest_trending_now": MessageLookupByLibrary.simpleMessage(
        "Hetkel trendis",
      ),
      "interest_videos": MessageLookupByLibrary.simpleMessage("Videod"),
      "interest_your_tabs": MessageLookupByLibrary.simpleMessage(
        "Sinu vahekaardid",
      ),
      "itDisappearsForBoth": MessageLookupByLibrary.simpleMessage(
        "See kaob mõlemalt.",
      ),
      "itWillBeRemoved": MessageLookupByLibrary.simpleMessage(
        "See eemaldatakse vestlusest.",
      ),
      "join": MessageLookupByLibrary.simpleMessage("Liitu"),
      "keepEditing":
          MessageLookupByLibrary.simpleMessage("Jätka redigeerimist"),
      "kyron": MessageLookupByLibrary.simpleMessage("Kyron"),
      "kyronWordsStillBeingTranslated": MessageLookupByLibrary.simpleMessage(
          "Kyroni ekraanid on sinu keeles. Kui mõni sõna kõlab valesti, anna meile teada valikus Saada tagasisidet."),
      "lagosDesign": MessageLookupByLibrary.simpleMessage("Lagos Design"),
      "languages": MessageLookupByLibrary.simpleMessage("Keeled"),
      "leave": MessageLookupByLibrary.simpleMessage("Lahku"),
      "leaveCommunity": (Object a0) => "Lahku ${a0}?",
      "letBackIn": MessageLookupByLibrary.simpleMessage("Lase uuesti sisse"),
      "literal1PageOpen": MessageLookupByLibrary.simpleMessage("1 leht avatud"),
      "literaladdAClip": MessageLookupByLibrary.simpleMessage("Lisa klipp"),
      "literaladdAGif": MessageLookupByLibrary.simpleMessage("Lisa GIF"),
      "literaladdAHashtag":
          MessageLookupByLibrary.simpleMessage("Lisa hashtagi"),
      "literaladdAPhoto": MessageLookupByLibrary.simpleMessage("Lisa foto"),
      "literaladdAPoll": MessageLookupByLibrary.simpleMessage("Lisa küsitlus"),
      "literaladdAVideo": MessageLookupByLibrary.simpleMessage("Lisa video"),
      "literaladdAnInterest": MessageLookupByLibrary.simpleMessage("Lisa huvi"),
      "literaladdLabelAsATab": (Object a0) => "Lisa ${a0} vahekaardina",
      "literalappLanguage":
          MessageLookupByLibrary.simpleMessage("Rakenduse keel"),
      "literalappVersion": MessageLookupByLibrary.simpleMessage(
        "Rakenduse versioon",
      ),
      "literalblockAuthor": (Object a0) => "Blokeeri ${a0}",
      "literalblockAuthor2": (Object a0) => "Blokeeri ${a0}?",
      "literalblockThisAccount": MessageLookupByLibrary.simpleMessage(
        "Blokeeri see konto?",
      ),
      "literalcancelReply":
          MessageLookupByLibrary.simpleMessage("Tühista vastus"),
      "literalcheckAgain":
          MessageLookupByLibrary.simpleMessage("Kontrolli uuesti"),
      "literalchooseFromGallery": MessageLookupByLibrary.simpleMessage(
        "Vali galeriist",
      ),
      "literalclearCache": MessageLookupByLibrary.simpleMessage(
        "Tühjenda vahemälu",
      ),
      "literalcloseAllPages": MessageLookupByLibrary.simpleMessage(
        "Sulge kõik lehed",
      ),
      "literalcloseTabLabel": (Object a0) => "Sulge ${a0}",
      "literalcloseTheBrowser": MessageLookupByLibrary.simpleMessage(
        "Sulge brauser",
      ),
      "literalcloseWidgetCommunityName": (Object a0) => "Sulge ${a0}?",
      "literalcontactSupport": MessageLookupByLibrary.simpleMessage(
        "Võta ühendust toega",
      ),
      "literalcontentLanguages": MessageLookupByLibrary.simpleMessage(
        "Sisu keeled",
      ),
      "literalcopyLink": MessageLookupByLibrary.simpleMessage("Kopeeri link"),
      "literalcopyLinkToPost": MessageLookupByLibrary.simpleMessage(
        "Kopeeri link postitusele",
      ),
      "literalcopyPostText": MessageLookupByLibrary.simpleMessage(
        "Kopeeri postituse tekst",
      ),
      "literalcopyText": MessageLookupByLibrary.simpleMessage("Kopeeri tekst"),
      "literalcouldNotLoadCommunities": MessageLookupByLibrary.simpleMessage(
        "Kogukondi ei saanud laadida",
      ),
      "literalcouldNotLoadGifs": MessageLookupByLibrary.simpleMessage(
        "GIF-e ei saanud laadida",
      ),
      "literalcouldNotLoadNotifications": MessageLookupByLibrary.simpleMessage(
        "Teavitusi ei saanud laadida",
      ),
      "literalcouldNotLoadTheMembers": MessageLookupByLibrary.simpleMessage(
        "Liikmeid ei saanud laadida",
      ),
      "literalcouldNotLoadThesePosts": MessageLookupByLibrary.simpleMessage(
        "Neid postitusi ei saanud laadida",
      ),
      "literalcouldNotLoadThisConversation":
          MessageLookupByLibrary.simpleMessage(
        "Seda vestlust ei saanud laadida",
      ),
      "literalcouldNotLoadThisList": MessageLookupByLibrary.simpleMessage(
        "Seda loendit ei saanud laadida",
      ),
      "literalcouldNotLoadThisPost": MessageLookupByLibrary.simpleMessage(
        "Seda postitust ei saanud laadida",
      ),
      "literalcouldNotLoadThisReply": MessageLookupByLibrary.simpleMessage(
        "Vastust ei saanud laadida",
      ),
      "literalcouldNotLoadTrendingTags": MessageLookupByLibrary.simpleMessage(
        "Trendikaid silte ei saanud laadida",
      ),
      "literalcouldNotLoadYourCommunities":
          MessageLookupByLibrary.simpleMessage(
        "Sinu kogukondi ei saanud laadida",
      ),
      "literalcouldNotLoadYourMessages": MessageLookupByLibrary.simpleMessage(
        "Sinu sõnumeid ei saanud laadida",
      ),
      "literalcouldNotOpenThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Seda kogukonda ei saanud avada",
      ),
      "literalcouldNotPostThatReply": MessageLookupByLibrary.simpleMessage(
        "Vastuse postitamine ebaõnnestus.",
      ),
      "literalcouldNotSearch": MessageLookupByLibrary.simpleMessage(
        "Ei saanud otsida",
      ),
      "literalcouldNotSignOutDescribeapierrorE": (Object a0) =>
          "Väljalogimine ebaõnnestus: ${a0}",
      "literalcountPagesOpen": (Object a0) => "${a0} lehte avatud",
      "literalcoverPhoto": MessageLookupByLibrary.simpleMessage("Kaanefoto"),
      "literaldataSaver": MessageLookupByLibrary.simpleMessage("Andmesäästja"),
      "literaldeletePost":
          MessageLookupByLibrary.simpleMessage("Kustuta postitus"),
      "literaldiscoverPeople":
          MessageLookupByLibrary.simpleMessage("Leia inimesi"),
      "literaldoNotReply": MessageLookupByLibrary.simpleMessage("Ära vasta"),
      "literaldraftSaved": MessageLookupByLibrary.simpleMessage(
        "Mustand salvestatud",
      ),
      "literalfeedbackCannotBeSentRightNow":
          MessageLookupByLibrary.simpleMessage(
        "Tagasisidet ei saa praegu saata",
      ),
      "literalfirstyearIndex": (Object a0) => "${a0}",
      "literalfontSize": MessageLookupByLibrary.simpleMessage("Fondi suurus"),
      "literalgifsAreNotSetUp": MessageLookupByLibrary.simpleMessage(
        "GIF-e pole seadistatud",
      ),
      "literalhandItToAnotherApp": MessageLookupByLibrary.simpleMessage(
        "Anna see üle teisele rakendusele",
      ),
      "literalhidePassword":
          MessageLookupByLibrary.simpleMessage("Peida parool"),
      "literalhideThisPost": MessageLookupByLibrary.simpleMessage(
        "Peida see postitus",
      ),
      "literalhidesItAndTellsUsToShowFewerLikeIt":
          MessageLookupByLibrary.simpleMessage(
        "Peidab selle ja ütleb, et näitaksime vähem sarnaseid postitusi",
      ),
      "literalhowToBehave":
          MessageLookupByLibrary.simpleMessage("Kuidas käituda"),
      "literalindex1": (Object a0) => "${a0}",
      "literalkeepTyping":
          MessageLookupByLibrary.simpleMessage("Jätka tippimist"),
      "literalkyronDidNotAnswer": MessageLookupByLibrary.simpleMessage(
        "Kyron ei vastanud",
      ),
      "literallabelCount": (Object a0, Object a1) => "${a0}, ${a1}",
      "literallabelDate": (Object a0) => "\\${a0} kuupäev",
      "literalleaveCommunityName": (Object a0) => "Lahku ${a0}?",
      "literallensNameFaceLens": (Object a0) => "${a0}, näolääts",
      "literallikedPosts": MessageLookupByLibrary.simpleMessage(
        "Meeldinud postitused",
      ),
      "literallinkCopied":
          MessageLookupByLibrary.simpleMessage("Link kopeeritud"),
      "literalmakeAModerator": MessageLookupByLibrary.simpleMessage(
        "Määra moderaatoriks",
      ),
      "literalmuteAuthor": (Object a0) => "Vaigista ${a0}",
      "literalmuteThisThread": MessageLookupByLibrary.simpleMessage(
        "Vaigista see lõim",
      ),
      "literalmuteWordsOrTags": MessageLookupByLibrary.simpleMessage(
        "Vaigista sõnad või sildid",
      ),
      "literalmutedAndBlockedAccounts": MessageLookupByLibrary.simpleMessage(
        "Vaigistatud ja blokeeritud kontod",
      ),
      "literalmutedYouWillNotBeNotified": MessageLookupByLibrary.simpleMessage(
        "Vaigistatud. Sind ei teavitata.",
      ),
      "literalnoAppOnThisDeviceOpensUriSchemeLinks": (Object a0) =>
          "Sellel seadmel ei ava ükski rakendus ${a0}-linke.",
      "literalnoBrowserOnThisDeviceTookThatLink":
          MessageLookupByLibrary.simpleMessage(
        "Sellel seadmel puudub brauser, mis selle lingi avaks.",
      ),
      "literalnoDidYet": MessageLookupByLibrary.simpleMessage("DID puudub"),
      "literalnoDrafts":
          MessageLookupByLibrary.simpleMessage("Ei ole mustandeid"),
      "literalnoInterestsYet": MessageLookupByLibrary.simpleMessage(
        "Huvisid veel pole",
      ),
      "literalnoLikesYet": MessageLookupByLibrary.simpleMessage(
        "Veel pole meeldimisi",
      ),
      "literalnoMessagesYet": MessageLookupByLibrary.simpleMessage(
        "Sõnumeid veel pole",
      ),
      "literalnoNewFollowers": MessageLookupByLibrary.simpleMessage(
        "Uusi jälgijaid pole",
      ),
      "literalnoPostsYet": MessageLookupByLibrary.simpleMessage(
        "Postitusi veel pole",
      ),
      "literalnoRepliesYet": MessageLookupByLibrary.simpleMessage(
        "Vastuseid veel pole",
      ),
      "literalnoRepostsYet": MessageLookupByLibrary.simpleMessage(
        "Uuestijagamisi veel pole",
      ),
      "literalnoTrendingTagMatchesThat": MessageLookupByLibrary.simpleMessage(
        "Ükski trendikas silt ei vasta sellele",
      ),
      "literalnobodyFound":
          MessageLookupByLibrary.simpleMessage("Keegi ei leitud"),
      "literalnobodyHasBeenRemoved": MessageLookupByLibrary.simpleMessage(
        "Kedagi ei ole eemaldatud",
      ),
      "literalnobodyHereYet": MessageLookupByLibrary.simpleMessage(
        "Siin pole veel kedagi",
      ),
      "literalnormalised": (Object a0) => "#${a0}",
      "literalnotInterestedInThis": MessageLookupByLibrary.simpleMessage(
        "Ei huvita",
      ),
      "literalnothingFound": MessageLookupByLibrary.simpleMessage(
        "Midagi ei leitud",
      ),
      "literalnothingIsTrendingYet": MessageLookupByLibrary.simpleMessage(
        "Veel midagi ei ole trendikas",
      ),
      "literalnothingLoggedYet": MessageLookupByLibrary.simpleMessage(
        "Midagi pole veel logitud",
      ),
      "literalnothingMatched": MessageLookupByLibrary.simpleMessage(
        "Midagi ei vastanud",
      ),
      "literalnothingMuted": MessageLookupByLibrary.simpleMessage(
        "Midagi ei ole vaigistatud",
      ),
      "literalnothingToLookAtYet": MessageLookupByLibrary.simpleMessage(
        "Veel pole midagi vaatamiseks",
      ),
      "literalnothingUnread": MessageLookupByLibrary.simpleMessage(
        "Lugemata pole midagi",
      ),
      "literalonlyTheOwnerCanChangeThis": MessageLookupByLibrary.simpleMessage(
        "Ainult omanik saab seda muuta",
      ),
      "literalopenReply": MessageLookupByLibrary.simpleMessage("Ava vastus"),
      "literalopenTheMailFromKyron": MessageLookupByLibrary.simpleMessage(
        "Ava Kyronilt saadetud e-kiri",
      ),
      "literalpasswordLogin": MessageLookupByLibrary.simpleMessage(
        "Parool ja sisselogimine",
      ),
      "literalpostInCommunityName": (Object a0) => "Postita ${a0}",
      "literalpostInWidgetCommunityName": (Object a0) => "Postita ${a0}",
      "literalpostItWithYourOwnWordsAboveIt":
          MessageLookupByLibrary.simpleMessage(
        "Postita see, lisades enda sõnad eespool",
      ),
      "literalprimaryLanguage":
          MessageLookupByLibrary.simpleMessage("Põhikeel"),
      "literalpushNotifications": MessageLookupByLibrary.simpleMessage(
        "Push-teavitused",
      ),
      "literalreading": MessageLookupByLibrary.simpleMessage("Lugemine…"),
      "literalrecordAVoicePost": MessageLookupByLibrary.simpleMessage(
        "Salvesta helipostitus",
      ),
      "literalrecordAgain":
          MessageLookupByLibrary.simpleMessage("Salvesta uuesti"),
      "literalremoveAsModerator": MessageLookupByLibrary.simpleMessage(
        "Eemalda moderaatorilt",
      ),
      "literalremoveFromCommunity": MessageLookupByLibrary.simpleMessage(
        "Eemalda kogukonnast",
      ),
      "literalremoveFromSaved": MessageLookupByLibrary.simpleMessage(
        "Eemalda salvestatutest",
      ),
      "literalremoveLabel": (Object a0) => "Eemalda ${a0}",
      "literalremoveLanguageEnglishname": (Object a0) => "Eemalda ${a0}",
      "literalremoveMemberDisplayname": (Object a0) => "Eemalda ${a0}?",
      "literalremoveThePoll": MessageLookupByLibrary.simpleMessage(
        "Eemalda küsitlus",
      ),
      "literalremoveThisAnswer": MessageLookupByLibrary.simpleMessage(
        "Eemalda see vastus",
      ),
      "literalremoveThisConversation": MessageLookupByLibrary.simpleMessage(
        "Eemalda see vestlus",
      ),
      "literalremoveThisPoll": MessageLookupByLibrary.simpleMessage(
        "Eemalda see küsitlus",
      ),
      "literalreportAuthor": (Object a0) => "Teata ${a0}",
      "literalreportPost": MessageLookupByLibrary.simpleMessage(
        "Teata postitusest",
      ),
      "literalresendCode": MessageLookupByLibrary.simpleMessage(
        "Saada kood uuesti",
      ),
      "literalsavedPosts": MessageLookupByLibrary.simpleMessage(
        "Salvestatud postitused",
      ),
      "literalsaySomething":
          MessageLookupByLibrary.simpleMessage("Ütle midagi"),
      "literalsaySomethingToWidgetCommunityName": (Object a0) =>
          "Ütle midagi ${a0}-le",
      "literalsearchFailed": MessageLookupByLibrary.simpleMessage(
        "Otsing ebaõnnestus",
      ),
      "literalsendAgain": MessageLookupByLibrary.simpleMessage("Saada uuesti"),
      "literalsendAgainInCooldownS": (Object a0) => "Saada uuesti ${a0}s",
      "literalsendFeedback": MessageLookupByLibrary.simpleMessage(
        "Saada tagasisidet",
      ),
      "literalsendTheLink": MessageLookupByLibrary.simpleMessage("Saada link"),
      "literalsentItIsReportFiledNumber": (Object a0) =>
          "Saadetud. See on raport #${a0}.",
      "literalsetAPasswordAndCarryOn": MessageLookupByLibrary.simpleMessage(
        "Sea parool ja jätka",
      ),
      "literalshareTheLogWithSupport": MessageLookupByLibrary.simpleMessage(
        "Jaga logi toega",
      ),
      "literalshareThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Jaga seda kogukonda",
      ),
      "literalshareThisPage": MessageLookupByLibrary.simpleMessage(
        "Jaga seda lehte",
      ),
      "literalshareThisProfile": MessageLookupByLibrary.simpleMessage(
        "Jaga seda profiili",
      ),
      "literalshareVia": MessageLookupByLibrary.simpleMessage("Jaga kaudu…"),
      "literalshareWithAQuote": MessageLookupByLibrary.simpleMessage(
        "Jaga koos tsitaadiga",
      ),
      "literalshowMorePostsLikeThis": MessageLookupByLibrary.simpleMessage(
        "Näita rohkem sarnaseid postitusi",
      ),
      "literalshowPassword":
          MessageLookupByLibrary.simpleMessage("Näita parooli"),
      "literalshowResults":
          MessageLookupByLibrary.simpleMessage("Näita tulemusi"),
      "literalstartACommunity": MessageLookupByLibrary.simpleMessage(
        "Alusta kogukonda",
      ),
      "literalstartRecording": MessageLookupByLibrary.simpleMessage(
        "Alusta salvestamist",
      ),
      "literalstopLoading":
          MessageLookupByLibrary.simpleMessage("Peata laadimine"),
      "literalstopSeeingThisPostAndRepliesToIt":
          MessageLookupByLibrary.simpleMessage(
        "Lõpeta selle postituse ja selle vastuste nägemine",
      ),
      "literalstoriesRibbonStoriesLengthItems": (Object a0) =>
          "Lugude riba, ${a0} elementi",
      "literalswitchCamera": MessageLookupByLibrary.simpleMessage(
        "Vaheta kaamerat",
      ),
      "literaltagSomeone": MessageLookupByLibrary.simpleMessage("Märgi keegi"),
      "literaltakeAPicture": MessageLookupByLibrary.simpleMessage("Tee pilt"),
      "literaltapTheBannerOrThePictureToChangeIt":
          MessageLookupByLibrary.simpleMessage(
        "Puuduta bännerit või pilti, et seda muuta",
      ),
      "literaltapTheLinkInsideIt": MessageLookupByLibrary.simpleMessage(
        "Puuduta selles olevat linki",
      ),
      "literaltapToAddAPhotoAndACover": MessageLookupByLibrary.simpleMessage(
        "Puuduta, et lisada foto ja kaanefoto",
      ),
      "literalthatDidNotGoThroughTryAgain":
          MessageLookupByLibrary.simpleMessage(
        "See ei läinud läbi. Proovi uuesti.",
      ),
      "literalthatGifCouldNotBeDownloaded":
          MessageLookupByLibrary.simpleMessage(
        "Seda GIF-i ei saanud alla laadida.",
      ),
      "literalthatLinkIsNotOneThisCanOpen":
          MessageLookupByLibrary.simpleMessage(
        "See link pole selline, mida see rakendus saab avada.",
      ),
      "literaltheCameraIsClosed": MessageLookupByLibrary.simpleMessage(
        "Kaamera on suletud",
      ),
      "literalthisCommunity":
          MessageLookupByLibrary.simpleMessage("See kogukond"),
      "literalthisReplyIsGone": MessageLookupByLibrary.simpleMessage(
        "See vastus on kadunud",
      ),
      "literaltranslatePost": MessageLookupByLibrary.simpleMessage(
        "Tõlgi postitus",
      ),
      "literalturnSoundOff": MessageLookupByLibrary.simpleMessage(
        "Lülita heli välja",
      ),
      "literalturnSoundOn": MessageLookupByLibrary.simpleMessage(
        "Lülita heli sisse",
      ),
      "literaluseOneOfOurs": MessageLookupByLibrary.simpleMessage(
        "Kasuta mõnda meie enda",
      ),
      "literalverificationCodeResent": MessageLookupByLibrary.simpleMessage(
        "Kinnituskood saadeti uuesti.",
      ),
      "literalverificationFailedDescribeapierrorE": (Object a0) =>
          "Kinnitamine ebaõnnestus: ${a0}",
      "literalverifyEmail":
          MessageLookupByLibrary.simpleMessage("Kinnita e-post"),
      "literalviewersLikesSavesAndComments":
          MessageLookupByLibrary.simpleMessage(
        "Vaatajad, meeldimised, salvestused ja kommentaarid",
      ),
      "literalwhatKyronKeeps": MessageLookupByLibrary.simpleMessage(
        "Mida Kyron säilitab",
      ),
      "literalwhatThisAppHasBeenDoing": MessageLookupByLibrary.simpleMessage(
        "Mida see rakendus on teinud",
      ),
      "literalwhatYouDidWhatYouExpectedWhatHappened":
          MessageLookupByLibrary.simpleMessage(
        "Mida tegite, mida ootasite, mis juhtus ",
      ),
      "literalwhatYouPostIsYours": MessageLookupByLibrary.simpleMessage(
        "See, mida sa postitad, on sinu",
      ),
      "literalwhetherKyronIsReachableRightNow":
          MessageLookupByLibrary.simpleMessage(
              "Kas Kyron on praegu kättesaadav"),
      "literalwhoCanReply": MessageLookupByLibrary.simpleMessage(
        "Kes saab vastata",
      ),
      "literalwhoDoYouWantToTag": MessageLookupByLibrary.simpleMessage(
        "Keda soovid märgistada?",
      ),
      "literalyouAlreadyFollowEveryTrendingTag":
          MessageLookupByLibrary.simpleMessage(
        "Sa juba jälgid kõiki trendikaid silte",
      ),
      "literalyouAreAllCaughtUp": MessageLookupByLibrary.simpleMessage(
        "Oled kõigega kursis",
      ),
      "literalyouAreNotInAnyCommunities": MessageLookupByLibrary.simpleMessage(
        "Sa ei kuulu ühegi kogukonna liikmeks",
      ),
      "literalyouAreSignedOut": MessageLookupByLibrary.simpleMessage(
        "Oled välja logitud.",
      ),
      "literalyouExampleCom": MessageLookupByLibrary.simpleMessage(
        "you@example.com",
      ),
      "literalyouHaveLeftCommunityName": (Object a0) => "Sa lahkusid ${a0}",
      "literalyouHaveNotPostedYet": MessageLookupByLibrary.simpleMessage(
        "Sa pole veel postitanud",
      ),
      "loadMore": MessageLookupByLibrary.simpleMessage("Laadi rohkem"),
      "logCleared": MessageLookupByLibrary.simpleMessage("Log tühjendatud"),
      "logCopied": MessageLookupByLibrary.simpleMessage("Log kopeeritud"),
      "logIn": MessageLookupByLibrary.simpleMessage("Logi sisse"),
      "logOut": MessageLookupByLibrary.simpleMessage("Logi välja"),
      "logOutQuestion": MessageLookupByLibrary.simpleMessage("Logi välja?"),
      "login": MessageLookupByLibrary.simpleMessage("Logi sisse"),
      "loginFailed": MessageLookupByLibrary.simpleMessage(
        "Sisselogimine ebaõnnestus. Kontrolli oma kasutajanime ja parooli.",
      ),
      "manage": MessageLookupByLibrary.simpleMessage("Halda"),
      "menu": MessageLookupByLibrary.simpleMessage("Menüü"),
      "message": MessageLookupByLibrary.simpleMessage("Sõnum"),
      "messages": MessageLookupByLibrary.simpleMessage("Sõnumid"),
      "messagesCaughtUp": MessageLookupByLibrary.simpleMessage(
        "Kõik vestlused on ajakohased.",
      ),
      "messagesNoMessages": MessageLookupByLibrary.simpleMessage(
        "Ava kellegi profiil ja puuduta 'Sõnum', et alustada vestlust.",
      ),
      "mute": MessageLookupByLibrary.simpleMessage("Vaigista"),
      "mutedAndBlocked": MessageLookupByLibrary.simpleMessage(
        "Vaigistatud ja blokeeritud",
      ),
      "mutedWordsAndTags": MessageLookupByLibrary.simpleMessage(
        "Vaigistatud sõnad ja sildid",
      ),
      "name": MessageLookupByLibrary.simpleMessage("Nimi"),
      "nameScreen": MessageLookupByLibrary.simpleMessage("<name> ekraan"),
      "newEmailAddress": MessageLookupByLibrary.simpleMessage(
        "Uus e-posti aadress",
      ),
      "newPassword": MessageLookupByLibrary.simpleMessage("Uus parool"),
      "ui_note_read_more": MessageLookupByLibrary.simpleMessage("Loe edasi"),
      "ui_post_note": MessageLookupByLibrary.simpleMessage("Märge"),
      "ui_post_note_title":
          MessageLookupByLibrary.simpleMessage("Pealkiri (valikuline)"),
      "ui_post_note_body":
          MessageLookupByLibrary.simpleMessage("Alusta kirjutamist…"),
      "newPost": MessageLookupByLibrary.simpleMessage("Uus postitus"),
      "normalised": (Object a0) => "#\\${a0}",
      "notNow": MessageLookupByLibrary.simpleMessage("Mitte praegu"),
      "notSentTapRetry": MessageLookupByLibrary.simpleMessage(
        "Ei saadetud. Puuduta, et proovida uuesti",
      ),
      "nothingMatchesQuery": (Object a0) => "Midagi Kyronis ei vasta \"${a0}\"",
      "nothingToCopy": MessageLookupByLibrary.simpleMessage(
        "Midagi ei ole kopeerimiseks",
      ),
      "notificationEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "Meeldimised, vastused ja uued jälgijad ilmuvad siia, kui need saabuvad.",
      ),
      "notificationFollowersDetail": MessageLookupByLibrary.simpleMessage(
        "Inimesed, kes sind jälgivad, ilmuvad siia.",
      ),
      "notificationLikesDetail": MessageLookupByLibrary.simpleMessage(
        "Kui kellelegi meeldib üks sinu postitustest, see ilmub siia.",
      ),
      "notificationRepliesDetail": MessageLookupByLibrary.simpleMessage(
        "Sinu postitustele vastused jõuavad siia.",
      ),
      "notificationRepostsDetail": MessageLookupByLibrary.simpleMessage(
        "Kui keegi jagab sind uuesti, see ilmub siia.",
      ),
      "notifications": MessageLookupByLibrary.simpleMessage("Teavitused"),
      "openInBrowser": MessageLookupByLibrary.simpleMessage("Ava brauseris"),
      "or": MessageLookupByLibrary.simpleMessage("või"),
      "pageNotFound":
          MessageLookupByLibrary.simpleMessage("Lehekülge ei leitud"),
      "password": MessageLookupByLibrary.simpleMessage("Parool"),
      "passwordTooShort": MessageLookupByLibrary.simpleMessage(
        "Parool on liiga lühike",
      ),
      "pickYourInterests":
          MessageLookupByLibrary.simpleMessage("Vali oma huvid"),
      "post": MessageLookupByLibrary.simpleMessage("Postitus"),
      "postAnalytics":
          MessageLookupByLibrary.simpleMessage("Postituse analüütika"),
      "postInCommunity": (Object a0) => "Postita ${a0}",
      "postItSayItShowIt": MessageLookupByLibrary.simpleMessage(
        "Postita, ütle, näita.",
      ),
      "postTextCopied": MessageLookupByLibrary.simpleMessage(
        "Postituse tekst kopeeritud",
      ),
      "privacyPolicy":
          MessageLookupByLibrary.simpleMessage("Privaatsuspoliitika"),
      "profileUpdated":
          MessageLookupByLibrary.simpleMessage("Profiil uuendatud"),
      "profile_bio": MessageLookupByLibrary.simpleMessage("Tutvustus"),
      "profile_country": MessageLookupByLibrary.simpleMessage("Riik"),
      "profile_display_name":
          MessageLookupByLibrary.simpleMessage("Kuvatav nimi"),
      "profile_location": MessageLookupByLibrary.simpleMessage("Asukoht"),
      "profile_tap_to_change": MessageLookupByLibrary.simpleMessage(
        "Puuduta, et muuta",
      ),
      "profile_website": MessageLookupByLibrary.simpleMessage("Veebisait"),
      "pushNotifications":
          MessageLookupByLibrary.simpleMessage("Push-teavitused"),
      "quote": MessageLookupByLibrary.simpleMessage("Tsitaat"),
      "quotePost": MessageLookupByLibrary.simpleMessage("Tsitaadi lisamine"),
      "reachAPerson": MessageLookupByLibrary.simpleMessage(
        "Võta ühendust inimesega",
      ),
      "remove": MessageLookupByLibrary.simpleMessage("Eemalda"),
      "removeConversation": MessageLookupByLibrary.simpleMessage(
        "Eemalda see vestlus?",
      ),
      "removeMember": (Object a0) => "Eemalda ${a0}?",
      "removeMessage":
          MessageLookupByLibrary.simpleMessage("Eemalda see sõnum?"),
      "repliesFollowsMentions": MessageLookupByLibrary.simpleMessage(
        "Vastused, jälgimised ja mainimised",
      ),
      "repliesPolicy": (Object a0) => "Vastused: ${a0}",
      "reply": MessageLookupByLibrary.simpleMessage("Vasta"),
      "reply_anyone":
          MessageLookupByLibrary.simpleMessage("Igaüks saab suhelda"),
      "reply_anyone_can_see": MessageLookupByLibrary.simpleMessage(
        "Keegi võib ikka seda postitust näha, uuesti jagada ja tsiteerida.",
      ),
      "reply_anyone_detail": MessageLookupByLibrary.simpleMessage(
        "Kõik Kyroni kasutajad saavad sellele postitusele vastata.",
      ),
      "reply_followers": MessageLookupByLibrary.simpleMessage(
        "Inimesed, kes sind jälgivad",
      ),
      "reply_followers_detail": MessageLookupByLibrary.simpleMessage(
        "Vaid inimesed, kes sind jälgivad, saavad sellele postitusele vastata.",
      ),
      "reply_mentioned": MessageLookupByLibrary.simpleMessage(
        "Inimesed, keda mainid",
      ),
      "reply_mentioned_detail": MessageLookupByLibrary.simpleMessage(
        "Vaid inimesed, keda sa selles postituses @mainid, saavad vastata.",
      ),
      "reply_nobody":
          MessageLookupByLibrary.simpleMessage("Keegi ei saa vastata"),
      "reply_nobody_detail": MessageLookupByLibrary.simpleMessage(
        "Vastused on välja lülitatud. Sina saad siiski vastata.",
      ),
      "reply_who_can_reply": MessageLookupByLibrary.simpleMessage(
        "Kes saab vastata?",
      ),
      "report": MessageLookupByLibrary.simpleMessage("Teata"),
      "reportCopied": MessageLookupByLibrary.simpleMessage(
        "Raport kopeeritud. Kleebi see e-kirja toele.",
      ),
      "reportSent": MessageLookupByLibrary.simpleMessage("Raport saadetud"),
      "repost": MessageLookupByLibrary.simpleMessage("Jaga uuesti"),
      "reset": MessageLookupByLibrary.simpleMessage("Lähtesta"),
      "resetPassword":
          MessageLookupByLibrary.simpleMessage("Lähtesta oma parool"),
      "retry": MessageLookupByLibrary.simpleMessage("Proovi uuesti"),
      "save": MessageLookupByLibrary.simpleMessage("Salvesta"),
      "saveDraft": MessageLookupByLibrary.simpleMessage("Salvesta mustand"),
      "saySomething": (Object a0) => "Ütle midagi ${a0}-le",
      "search": MessageLookupByLibrary.simpleMessage("Otsi"),
      "searchByNameOrHandle": MessageLookupByLibrary.simpleMessage(
        "Otsi nime või käepideme järgi",
      ),
      "searchCommunities":
          MessageLookupByLibrary.simpleMessage("Otsi kogukondi"),
      "searchGIFs": MessageLookupByLibrary.simpleMessage("Otsi GIF-e"),
      "searchLanguages": MessageLookupByLibrary.simpleMessage("Otsi keeli"),
      "searchTrendingTags": MessageLookupByLibrary.simpleMessage(
        "Otsi trendikaid silte",
      ),
      "securityAlerts": MessageLookupByLibrary.simpleMessage(
        "Turbeteated ja konto muudatused",
      ),
      "selectAppLanguage": MessageLookupByLibrary.simpleMessage(
        "Vali, millist keelt kasutada rakenduse kasutajaliideses.",
      ),
      "selectContentLanguages": MessageLookupByLibrary.simpleMessage(
        "Vali, milliseid keeli soovid oma tellitud voogudes näha. Kui ükski ei ole valitud, kuvatakse kõik keeled.",
      ),
      "selectPrimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "Vali oma eelistatud keel tõlgeteks sinu voos.",
      ),
      "send": MessageLookupByLibrary.simpleMessage("Saada"),
      "sendConfirmation":
          MessageLookupByLibrary.simpleMessage("Saada kinnitus"),
      "sendErrorReport":
          MessageLookupByLibrary.simpleMessage("Saada veaaruanne"),
      "sendFeedback": MessageLookupByLibrary.simpleMessage("Saada tagasisidet"),
      "sendReport": MessageLookupByLibrary.simpleMessage("Saada raport"),
      "sendToSupport": MessageLookupByLibrary.simpleMessage("Saada toele"),
      "serviceStatus": MessageLookupByLibrary.simpleMessage("Teenuse olek"),
      "settings": MessageLookupByLibrary.simpleMessage("Seaded"),
      "shareAppLog": MessageLookupByLibrary.simpleMessage(
        "Jaga rakenduse logi toega",
      ),
      "signInToKyron":
          MessageLookupByLibrary.simpleMessage("Logi sisse Kyroni"),
      "signedInAs": MessageLookupByLibrary.simpleMessage("Sisselogitud kui"),
      "signupFailed": (Object a0) => "Registreerimine ebaõnnestus: ${a0}",
      "stay": MessageLookupByLibrary.simpleMessage("Jää"),
      "supportEarlyExplanation": MessageLookupByLibrary.simpleMessage(
        "Kyron on veel varases staadiumis ja kiireim viis jõuda kellegini, kes saab probleemi parandada, on avada probleem. Lisa, mida sa tegid ja mis juhtus.",
      ),
      "supportInboxNotYet": MessageLookupByLibrary.simpleMessage(
        "Rakendusesiseset tugikasti veel pole, seega see ekraan viitab tegelikult jälgitavale kohale, mitte vormile, mis ei vii kusagile.",
      ),
      "systemLog": MessageLookupByLibrary.simpleMessage("Süsteemilog"),
      "tellMissingBroken": MessageLookupByLibrary.simpleMessage(
        "Ütle meile, mis puudub või ei tööta.",
      ),
      "terms": MessageLookupByLibrary.simpleMessage("Kasutustingimused"),
      "textVoiceVideoPeopleRooms": MessageLookupByLibrary.simpleMessage(
        "Tekst, hääl ja video, inimesed, kes neid loovad, ja ruumid, kus nad räägivad.",
      ),
      "theComposerNoPostButton": MessageLookupByLibrary.simpleMessage(
        "Kirjutusaknal puudub Post-nupp",
      ),
      "theme_dark": MessageLookupByLibrary.simpleMessage("Tume"),
      "theme_dark_detail": MessageLookupByLibrary.simpleMessage("Alati tume"),
      "theme_dim": MessageLookupByLibrary.simpleMessage("Sume"),
      "theme_dim_detail": MessageLookupByLibrary.simpleMessage(
        "Pehmem tume toon, sinakashall, mitte must",
      ),
      "theme_light": MessageLookupByLibrary.simpleMessage("Hele"),
      "theme_light_detail": MessageLookupByLibrary.simpleMessage("Alati hele"),
      "theme_system": MessageLookupByLibrary.simpleMessage("Süsteem"),
      "theme_system_detail": MessageLookupByLibrary.simpleMessage(
        "Kasuta telefoni enda hele/tume seadistust",
      ),
      "translate": MessageLookupByLibrary.simpleMessage("Tõlgi"),
      "translationNotBuiltYet": MessageLookupByLibrary.simpleMessage(
        "Tõlget ei ole veel loodud. Täna ei ole sinu voos midagi tõlgitud; see mäletatakse ja rakendub siis, kui tõlked olemas on.",
      ),
      "translation_description": MessageLookupByLibrary.simpleMessage(
          "See muudab Kyroni enda sõnu, liidese osi, mida Flutter ise joonistab, kuupäevi ja numbreid ning rakenduse paigutuse suunda paremalt vasakule kirjutatavate keelte puhul."),
      "tryAgain": MessageLookupByLibrary.simpleMessage("Proovi uuesti"),
      "ui_about_privacy_policy": MessageLookupByLibrary.simpleMessage(
        "Privaatsuspoliitika",
      ),
      "ui_about_terms_of_service": MessageLookupByLibrary.simpleMessage(
        "Teenuse kasutustingimused",
      ),
      "ui_account": MessageLookupByLibrary.simpleMessage("Konto"),
      "ui_after": MessageLookupByLibrary.simpleMessage("Pärast"),
      "ui_app_device":
          MessageLookupByLibrary.simpleMessage("Rakendus ja seade"),
      "ui_appeal_hint": MessageLookupByLibrary.simpleMessage(
          "Tsiteerisin pettust, et teisi hoiatada."),
      "ui_appeal_intro": MessageLookupByLibrary.simpleMessage(
          "Selgita, miks sinu arvates otsus oli vale: mida postitus tähendas, mis võis meeskonnal märkamata jääda või miks reegel ei sobi. Seda loeb keegi teine kui see, kes otsustas."),
      "ui_appeal_label": MessageLookupByLibrary.simpleMessage("Sinu kaebus"),
      "ui_appeal_rules": MessageLookupByLibrary.simpleMessage(
          "Kirjuta vähemalt \$count tähemärki. Igale otsusele saad kaevata ühe korra."),
      "ui_appeal_send": MessageLookupByLibrary.simpleMessage("Saada kaebus"),
      "ui_appeal_sent": MessageLookupByLibrary.simpleMessage(
          "Kaebus saadetud. Saad teavituse, kui otsus on tehtud."),
      "ui_appeal_title":
          MessageLookupByLibrary.simpleMessage("Kaebus juhtumi \$number kohta"),
      "ui_appearance": MessageLookupByLibrary.simpleMessage("Välimus"),
      "ui_appearance_detail": MessageLookupByLibrary.simpleMessage(
        "Hele, tume või vastavalt telefoni seadetele",
      ),
      "ui_before": MessageLookupByLibrary.simpleMessage("Enne"),
      "ui_block_detail": MessageLookupByLibrary.simpleMessage(
        "Mõlemad te ei näe teineteist Kyronis ning kõik jälgimised teie vahel eemaldatakse. Neid sellest ei teavitata.",
      ),
      "ui_carrying": MessageLookupByLibrary.simpleMessage("Sisaldab"),
      "ui_cchat_about":
          MessageLookupByLibrary.simpleMessage("Milleks see on (valikuline)"),
      "ui_cchat_announcements": MessageLookupByLibrary.simpleMessage(
          "Kirjutada saavad ainult moderaatorid"),
      "ui_cchat_announcements_detail": MessageLookupByLibrary.simpleMessage(
          "Teadaanneteks. Kõik kogukonnas saavad endiselt lugeda ja reageerida."),
      "ui_cchat_attach":
          MessageLookupByLibrary.simpleMessage("Lisa foto või küsitlus"),
      "ui_cchat_attach_gallery":
          MessageLookupByLibrary.simpleMessage("Fotod ja videod"),
      "ui_cchat_close": MessageLookupByLibrary.simpleMessage("Sulge vestlus"),
      "ui_cchat_close_detail": MessageLookupByLibrary.simpleMessage(
          "Keegi ei saa selles enam lugeda ega kirjutada. Seda ei saa tagasi võtta."),
      "ui_cchat_close_title":
          MessageLookupByLibrary.simpleMessage("Kas sulgeda see vestlus?"),
      "ui_cchat_copied": MessageLookupByLibrary.simpleMessage("Kopeeritud"),
      "ui_cchat_delete_other": MessageLookupByLibrary.simpleMessage(
          "Sõnum eemaldatakse kõigi jaoks. Kyron hoiab ülevaatuseks koopiat alles."),
      "ui_cchat_delete_own": MessageLookupByLibrary.simpleMessage(
          "Sõnum eemaldatakse kõigi jaoks vestluses."),
      "ui_cchat_edit": MessageLookupByLibrary.simpleMessage("Muuda vestlust"),
      "ui_cchat_edit_message": MessageLookupByLibrary.simpleMessage("Muuda"),
      "ui_cchat_edited": MessageLookupByLibrary.simpleMessage("muudetud"),
      "ui_cchat_editing":
          MessageLookupByLibrary.simpleMessage("Muudad oma sõnumit"),
      "ui_cchat_failed": MessageLookupByLibrary.simpleMessage(
          "Seda vestlust ei õnnestunud avada."),
      "ui_cchat_heading": MessageLookupByLibrary.simpleMessage("Vestlused"),
      "ui_cchat_join": MessageLookupByLibrary.simpleMessage("Liitu vestlusega"),
      "ui_cchat_join_community": MessageLookupByLibrary.simpleMessage(
          "Liitu kogukonnaga, et näha selle vestlusi ja osaleda."),
      "ui_cchat_joined":
          MessageLookupByLibrary.simpleMessage("Liitunud: \$count"),
      "ui_cchat_leave":
          MessageLookupByLibrary.simpleMessage("Lahku vestlusest"),
      "ui_cchat_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Saad seda endiselt lugeda, kuni oled kogukonnas."),
      "ui_cchat_moderators_only": MessageLookupByLibrary.simpleMessage(
          "Siia saavad kirjutada ainult omanik ja moderaatorid."),
      "ui_cchat_mute": MessageLookupByLibrary.simpleMessage("Vaigista"),
      "ui_cchat_mute_detail": MessageLookupByLibrary.simpleMessage(
          "Sellest ei tule teavitusi ja see ei lähe Sõnumite arvu sisse."),
      "ui_cchat_name": MessageLookupByLibrary.simpleMessage("Vestluse nimi"),
      "ui_cchat_new": MessageLookupByLibrary.simpleMessage("Uus vestlus"),
      "ui_cchat_none":
          MessageLookupByLibrary.simpleMessage("Vestlusi veel pole."),
      "ui_cchat_none_mod": MessageLookupByLibrary.simpleMessage(
          "Vestlusi veel pole. Ava üks kogukonnale."),
      "ui_cchat_not_encrypted": MessageLookupByLibrary.simpleMessage(
          "Kogukonna vestlused ei ole otspunktkrüpteeritud. Kogukonna moderaatorid ja Kyron saavad neid lugeda."),
      "ui_cchat_pin": MessageLookupByLibrary.simpleMessage("Kinnita üles"),
      "ui_cchat_poll_add": MessageLookupByLibrary.simpleMessage("Lisa vastus"),
      "ui_cchat_poll_close":
          MessageLookupByLibrary.simpleMessage("Sulge küsitlus"),
      "ui_cchat_poll_closed": MessageLookupByLibrary.simpleMessage("Suletud"),
      "ui_cchat_poll_detail": MessageLookupByLibrary.simpleMessage(
          "Kõik näevad, mitu inimest iga vastuse valis, aga mitte kunagi, kes."),
      "ui_cchat_poll_multiple":
          MessageLookupByLibrary.simpleMessage("Luba valida mitu"),
      "ui_cchat_poll_new": MessageLookupByLibrary.simpleMessage("Uus küsitlus"),
      "ui_cchat_poll_one": MessageLookupByLibrary.simpleMessage("Vali üks"),
      "ui_cchat_poll_option":
          MessageLookupByLibrary.simpleMessage("Vastus \$n"),
      "ui_cchat_poll_preview":
          MessageLookupByLibrary.simpleMessage("Küsitlus: \$question"),
      "ui_cchat_poll_question": MessageLookupByLibrary.simpleMessage("Küsimus"),
      "ui_cchat_poll_repeated": MessageLookupByLibrary.simpleMessage(
          "Iga vastus saab küsitluses olla ainult korra."),
      "ui_cchat_poll_several":
          MessageLookupByLibrary.simpleMessage("Vali üks või mitu"),
      "ui_cchat_poll_voters":
          MessageLookupByLibrary.simpleMessage("Vastas \$count"),
      "ui_cchat_search":
          MessageLookupByLibrary.simpleMessage("Otsi sellest vestlusest"),
      "ui_cchat_search_hint":
          MessageLookupByLibrary.simpleMessage("Otsi sellest vestlusest"),
      "ui_cchat_search_none":
          MessageLookupByLibrary.simpleMessage("Midagi ei leitud."),
      "ui_cchat_shut":
          MessageLookupByLibrary.simpleMessage("Sa ei näe seda vestlust enam."),
      "ui_cchat_slow": MessageLookupByLibrary.simpleMessage("Aeglane režiim"),
      "ui_cchat_slow_detail": MessageLookupByLibrary.simpleMessage(
          "Kui kaua sõnumite vahel oodatakse. Moderaatoritele ei kehti."),
      "ui_cchat_slow_hour": MessageLookupByLibrary.simpleMessage("1 tund"),
      "ui_cchat_slow_minutes":
          MessageLookupByLibrary.simpleMessage("\$n minutit"),
      "ui_cchat_slow_mode": MessageLookupByLibrary.simpleMessage(
          "Aeglane režiim: üks sõnum iga \$seconds sekundi järel"),
      "ui_cchat_slow_off": MessageLookupByLibrary.simpleMessage("Väljas"),
      "ui_cchat_slow_seconds":
          MessageLookupByLibrary.simpleMessage("\$n sekundit"),
      "ui_cchat_spectator": MessageLookupByLibrary.simpleMessage(
          "Saad vaatajana lugeda ja reageerida. Kirjutamiseks liitu."),
      "ui_cchat_too_far": MessageLookupByLibrary.simpleMessage(
          "See sõnum on liiga kaugel minevikus, et seda näidata."),
      "ui_cchat_too_large": MessageLookupByLibrary.simpleMessage(
          "Midagi, mille valisid, on saatmiseks liiga suur ja jäeti välja."),
      "ui_cchat_unmute":
          MessageLookupByLibrary.simpleMessage("Tühista vaigistus"),
      "ui_cchat_unpin": MessageLookupByLibrary.simpleMessage("Vabasta"),
      "ui_cchat_voice":
          MessageLookupByLibrary.simpleMessage("Salvesta häälsõnum"),
      "ui_cchat_you": MessageLookupByLibrary.simpleMessage("Sina"),
      "ui_communities": MessageLookupByLibrary.simpleMessage("Kogukonnad"),
      "ui_communities_screen_what_is_it_for_optional_39b687":
          MessageLookupByLibrary.simpleMessage("Milleks see on? (valikuline)"),
      "ui_community_posts": MessageLookupByLibrary.simpleMessage("Postitused:"),
      "ui_content_display": MessageLookupByLibrary.simpleMessage(
        "Sisu ja kuvamine",
      ),
      "ui_could_not_load_feed": MessageLookupByLibrary.simpleMessage(
        "Sinu voogu ei õnnestunud laadida",
      ),
      "ui_could_not_load_liked_posts": MessageLookupByLibrary.simpleMessage(
        "Sinu meeldivaks märgitud postitusi ei õnnestunud laadida",
      ),
      "ui_could_not_load_profile": MessageLookupByLibrary.simpleMessage(
        "Sinu profiili ei õnnestunud laadida",
      ),
      "ui_could_not_load_saved_posts": MessageLookupByLibrary.simpleMessage(
        "Sinu salvestatud postitusi ei õnnestunud laadida",
      ),
      "ui_decentralized_id": MessageLookupByLibrary.simpleMessage(
        "Detsentraliseeritud ID",
      ),
      "ui_diagnostics": MessageLookupByLibrary.simpleMessage("Diagnostika"),
      "ui_dm_groups": MessageLookupByLibrary.simpleMessage("Grupid"),
      "ui_dm_groups_none": MessageLookupByLibrary.simpleMessage("Gruppe pole"),
      "ui_dm_groups_none_detail": MessageLookupByLibrary.simpleMessage(
          "Siin on grupid, kuhu sa kuulud, ja kogukondade vestlused, millega liitud."),
      "ui_dm_pin_limit": MessageLookupByLibrary.simpleMessage(
          "Saad kinnitada kuni \$count vestlust. Vabasta enne üks."),
      "ui_dm_pinned": MessageLookupByLibrary.simpleMessage("Kinnitatud"),
      "ui_drawer_liked": MessageLookupByLibrary.simpleMessage("Meeldinud"),
      "ui_drawer_saved": MessageLookupByLibrary.simpleMessage("Salvestatud"),
      "ui_feed_empty": MessageLookupByLibrary.simpleMessage(
        "Siin veel midagi pole",
      ),
      "ui_feed_following_detail": MessageLookupByLibrary.simpleMessage(
        "Jälgi mõnda kontot ja nende postitused ilmuvad siia.",
      ),
      "ui_feed_following_empty": MessageLookupByLibrary.simpleMessage(
        "Pole midagi inimestelt, keda sa jälgid.",
      ),
      "ui_feed_for_you_detail": MessageLookupByLibrary.simpleMessage(
        "Postitused ilmuvad siia, kui inimesed neid kirjutavad.",
      ),
      "ui_feed_signal_fading": MessageLookupByLibrary.simpleMessage("Nõrgeneb"),
      "ui_feed_signal_less": MessageLookupByLibrary.simpleMessage("Ei huvita"),
      "ui_feed_signal_more":
          MessageLookupByLibrary.simpleMessage("Näita rohkem selliseid"),
      "ui_feed_signal_removed":
          MessageLookupByLibrary.simpleMessage("Eemaldatud"),
      "ui_feed_signals":
          MessageLookupByLibrary.simpleMessage("Sinu voo signaalid"),
      "ui_feed_signals_empty": MessageLookupByLibrary.simpleMessage(
          "Puuduta postitusel Näita rohkem selliseid postitusi või See ei huvita mind ja see ilmub siia."),
      "ui_feed_signals_empty_title":
          MessageLookupByLibrary.simpleMessage("Siin pole veel midagi"),
      "ui_feed_signals_help": MessageLookupByLibrary.simpleMessage(
          "Mida Näita rohkem ja Ei huvita sinu voogudele ütlevad"),
      "ui_feed_signals_intro": MessageLookupByLibrary.simpleMessage(
          "Need kujundavad Avalehte ja Avastamist, peamiselt selle järgi, millest postitus rääkis. Iga signaal nõrgeneb igas kuus poole võrra ja kuue järel enam ei loe. Eemalda üks, et see kohe peatada."),
      "ui_feed_videos_detail": MessageLookupByLibrary.simpleMessage(
        "Postitused, mis sisaldavad klippi, ilmuvad siia.",
      ),
      "ui_feed_videos_empty": MessageLookupByLibrary.simpleMessage(
        "Veel pole videoid",
      ),
      "ui_feedback": MessageLookupByLibrary.simpleMessage("Tagasiside"),
      "ui_find_people_on_kyron": MessageLookupByLibrary.simpleMessage(
        "Leia inimesi Kyronis",
      ),
      "ui_from_account":
          MessageLookupByLibrary.simpleMessage("Kasutajakontolt"),
      "ui_group_add": MessageLookupByLibrary.simpleMessage("Lisa inimesi"),
      "ui_group_add_action": MessageLookupByLibrary.simpleMessage("Lisa"),
      "ui_group_add_name":
          MessageLookupByLibrary.simpleMessage("Lisa grupi nimi"),
      "ui_group_dismiss": MessageLookupByLibrary.simpleMessage("Lükka tagasi"),
      "ui_group_e2ee": MessageLookupByLibrary.simpleMessage(
          "Selle grupi sõnumid on otspunktkrüpteeritud nagu iga teine vestlus."),
      "ui_group_event_added":
          MessageLookupByLibrary.simpleMessage("\$actor lisas: \$users"),
      "ui_group_event_admin": MessageLookupByLibrary.simpleMessage(
          "\$actor määras administraatoriks: \$users"),
      "ui_group_event_created":
          MessageLookupByLibrary.simpleMessage("\$actor lõi grupi"),
      "ui_group_event_join_member": MessageLookupByLibrary.simpleMessage(
          "\$actor määras, et uued inimesed liituvad liikmetena"),
      "ui_group_event_join_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor määras, et uued inimesed liituvad vaatajatena"),
      "ui_group_event_left":
          MessageLookupByLibrary.simpleMessage("\$actor lahkus"),
      "ui_group_event_member": MessageLookupByLibrary.simpleMessage(
          "\$actor määras liikmeks: \$users"),
      "ui_group_event_owner": MessageLookupByLibrary.simpleMessage(
          "\$actor andis omandi üle: \$users"),
      "ui_group_event_removed":
          MessageLookupByLibrary.simpleMessage("\$actor eemaldas: \$users"),
      "ui_group_event_renamed": MessageLookupByLibrary.simpleMessage(
          "\$actor nimetas grupi ümber: \$title"),
      "ui_group_event_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor määras vaatajaks: \$users"),
      "ui_group_full": MessageLookupByLibrary.simpleMessage(
          "Grupis saab olla kuni \$count inimest."),
      "ui_group_hand_raised": MessageLookupByLibrary.simpleMessage(
          "Käsi tõstetud. Administraatoritele on teatatud."),
      "ui_group_hands":
          MessageLookupByLibrary.simpleMessage("Soovivad kirjutada: \$count"),
      "ui_group_hands_heading":
          MessageLookupByLibrary.simpleMessage("Soovivad kirjutada"),
      "ui_group_join_spectators": MessageLookupByLibrary.simpleMessage(
          "Hiljem lisatud liituvad vaatajatena"),
      "ui_group_leave": MessageLookupByLibrary.simpleMessage("Lahku grupist"),
      "ui_group_leave_detail": MessageLookupByLibrary.simpleMessage(
          "See kaob sinu loendist ja sa ei näe, mida pärast öeldakse. Keegi peaks sind uuesti lisama."),
      "ui_group_leave_title":
          MessageLookupByLibrary.simpleMessage("Kas lahkuda sellest grupist?"),
      "ui_group_let_write":
          MessageLookupByLibrary.simpleMessage("Luba kirjutada"),
      "ui_group_lower_hand":
          MessageLookupByLibrary.simpleMessage("Langeta käsi"),
      "ui_group_make_admin":
          MessageLookupByLibrary.simpleMessage("Määra administraatoriks"),
      "ui_group_make_owner":
          MessageLookupByLibrary.simpleMessage("Anna omand üle"),
      "ui_group_make_spectator":
          MessageLookupByLibrary.simpleMessage("Määra vaatajaks"),
      "ui_group_member_count":
          MessageLookupByLibrary.simpleMessage("\$count liiget"),
      "ui_group_members": MessageLookupByLibrary.simpleMessage("Liikmed"),
      "ui_group_name": MessageLookupByLibrary.simpleMessage("Grupi nimi"),
      "ui_group_name_first":
          MessageLookupByLibrary.simpleMessage("Anna grupile kõigepealt nimi."),
      "ui_group_new": MessageLookupByLibrary.simpleMessage("Loo grupivestlus"),
      "ui_group_owner_detail": MessageLookupByLibrary.simpleMessage(
          "Omanikke on üks. Sa jääd administraatoriks."),
      "ui_group_owner_title":
          MessageLookupByLibrary.simpleMessage("Kas anda omand üle: \$name?"),
      "ui_group_raise_hand": MessageLookupByLibrary.simpleMessage("Tõsta käsi"),
      "ui_group_remove":
          MessageLookupByLibrary.simpleMessage("Eemalda grupist"),
      "ui_group_remove_admin":
          MessageLookupByLibrary.simpleMessage("Eemalda administraatori õigus"),
      "ui_group_removed":
          MessageLookupByLibrary.simpleMessage("Sa ei ole enam selles grupis."),
      "ui_group_rename": MessageLookupByLibrary.simpleMessage("Nimeta ümber"),
      "ui_group_role_admin":
          MessageLookupByLibrary.simpleMessage("Administraator"),
      "ui_group_role_member": MessageLookupByLibrary.simpleMessage("Liige"),
      "ui_group_role_spectator":
          MessageLookupByLibrary.simpleMessage("Vaataja"),
      "ui_group_spectator_note": MessageLookupByLibrary.simpleMessage(
          "Vaatajana saad siin lugeda ja reageerida."),
      "ui_group_spectators_detail": MessageLookupByLibrary.simpleMessage(
          "Vaatajad saavad lugeda, reageerida ja kätt tõsta, et kirjutamisõigust küsida."),
      "ui_group_suggested": MessageLookupByLibrary.simpleMessage("Soovitused"),
      "ui_group_view_profile":
          MessageLookupByLibrary.simpleMessage("Vaata profiili"),
      "ui_group_you": MessageLookupByLibrary.simpleMessage("sina"),
      "ui_group_you_spectate":
          MessageLookupByLibrary.simpleMessage("Sa oled vaataja"),
      "ui_help": MessageLookupByLibrary.simpleMessage("Abi"),
      "ui_interest_noted": MessageLookupByLibrary.simpleMessage(
        "Võetud arvesse. See aitab kujundada, mida sulle näidatakse.",
      ),
      "ui_join": MessageLookupByLibrary.simpleMessage("Liitu"),
      "ui_joined": MessageLookupByLibrary.simpleMessage("Liitus"),
      "ui_language": MessageLookupByLibrary.simpleMessage("Keel"),
      "ui_language_detail": MessageLookupByLibrary.simpleMessage("Vali keel"),
      "ui_legal": MessageLookupByLibrary.simpleMessage("Õiguslik"),
      "ui_like": MessageLookupByLibrary.simpleMessage("Meeldi"),
      "ui_liked_posts": MessageLookupByLibrary.simpleMessage(
        "Meeldinud postitused",
      ),
      "ui_liked_posts_detail": MessageLookupByLibrary.simpleMessage(
        "Postitused, mis sulle meeldivad, ilmuvad siia, kõige uuemad ees.",
      ),
      "ui_link_copied": MessageLookupByLibrary.simpleMessage("Link kopeeritud"),
      "ui_mute_detail": MessageLookupByLibrary.simpleMessage(
        "Sa lõpetad nende postituste nägemise. Neid ei teavitata.",
      ),
      "ui_no_likes_yet": MessageLookupByLibrary.simpleMessage(
        "Veel pole meeldimisi",
      ),
      "ui_no_posts_match_filters": MessageLookupByLibrary.simpleMessage(
        "Ükski postitus ei vasta neile filtritele.",
      ),
      "ui_nothing_saved_yet": MessageLookupByLibrary.simpleMessage(
        "Veel ei ole midagi salvestatud",
      ),
      "ui_notif_account_update":
          MessageLookupByLibrary.simpleMessage("Sinu kontot uuendati"),
      "ui_notif_appeal_accepted": MessageLookupByLibrary.simpleMessage(
          "Sinu kaebus juhtumi \$number kohta rahuldati"),
      "ui_notif_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "Vaatasime sinu kaebuse juhtumi \$number kohta uuesti üle ja otsus jääb kehtima"),
      "ui_notif_banned": MessageLookupByLibrary.simpleMessage(
          "Sinu konto blokeeriti jäädavalt"),
      "ui_notif_case":
          MessageLookupByLibrary.simpleMessage("Juhtum \$number · \$rule"),
      "ui_notif_followed":
          MessageLookupByLibrary.simpleMessage("jälgib sind nüüd"),
      "ui_notif_liked": MessageLookupByLibrary.simpleMessage(
          "märkis sinu postituse meeldivaks"),
      "ui_notif_mentioned": MessageLookupByLibrary.simpleMessage("mainis sind"),
      "ui_notif_no_mentions":
          MessageLookupByLibrary.simpleMessage("Mainimisi veel pole"),
      "ui_notif_no_mentions_detail": MessageLookupByLibrary.simpleMessage(
          "Kui keegi kirjutab su @kasutajanime postitusse või vastusesse, näed seda siin."),
      "ui_notif_older": MessageLookupByLibrary.simpleMessage("Varasemad"),
      "ui_notif_removed_message": MessageLookupByLibrary.simpleMessage(
          "Sinu sõnum kogukonna vestluses eemaldati"),
      "ui_notif_removed_other": MessageLookupByLibrary.simpleMessage(
          "Midagi, mille avaldasid, eemaldati"),
      "ui_notif_removed_post":
          MessageLookupByLibrary.simpleMessage("Sinu postitus eemaldati"),
      "ui_notif_removed_reply":
          MessageLookupByLibrary.simpleMessage("Sinu vastus eemaldati"),
      "ui_notif_replied":
          MessageLookupByLibrary.simpleMessage("vastas sinu postitusele"),
      "ui_notif_report_actioned": MessageLookupByLibrary.simpleMessage(
          "Võtsime sinu teatise põhjal meetmeid. Aitäh, et andsid teada."),
      "ui_notif_report_dismissed": MessageLookupByLibrary.simpleMessage(
          "Vaatasime sinu teatise üle ega leidnud, et see rikuks meie reegleid."),
      "ui_notif_reported_for":
          MessageLookupByLibrary.simpleMessage("Teatatud põhjusel: \$reason"),
      "ui_notif_reposted":
          MessageLookupByLibrary.simpleMessage("jagas sinu postitust"),
      "ui_notif_reversed":
          MessageLookupByLibrary.simpleMessage("Tühistasime juhtumi \$number"),
      "ui_notif_suspended":
          MessageLookupByLibrary.simpleMessage("Sinu konto on peatatud"),
      "ui_notif_suspended_until": MessageLookupByLibrary.simpleMessage(
          "Sinu konto on peatatud kuni \$date"),
      "ui_notif_tab_all": MessageLookupByLibrary.simpleMessage("Kõik"),
      "ui_notif_tab_follows": MessageLookupByLibrary.simpleMessage("Jälgijad"),
      "ui_notif_tab_likes": MessageLookupByLibrary.simpleMessage("Meeldimised"),
      "ui_notif_tab_mentions":
          MessageLookupByLibrary.simpleMessage("Mainimised"),
      "ui_notif_tab_replies": MessageLookupByLibrary.simpleMessage("Vastused"),
      "ui_notif_this_week": MessageLookupByLibrary.simpleMessage("Sel nädalal"),
      "ui_notif_today": MessageLookupByLibrary.simpleMessage("Täna"),
      "ui_notif_warned":
          MessageLookupByLibrary.simpleMessage("Sinu konto sai hoiatuse"),
      "ui_notif_yesterday": MessageLookupByLibrary.simpleMessage("Eile"),
      "ui_onboard_step3_screen_finish_5c0ad8":
          MessageLookupByLibrary.simpleMessage(
        "Lõpeta",
      ),
      "ui_onboard_step3_screen_skip_7b13d8":
          MessageLookupByLibrary.simpleMessage(
        "Jäta vahele",
      ),
      "ui_once_already":
          MessageLookupByLibrary.simpleMessage("See on juba avatud."),
      "ui_once_expired": MessageLookupByLibrary.simpleMessage("Aegunud"),
      "ui_once_failed":
          MessageLookupByLibrary.simpleMessage("Seda ei õnnestunud avada."),
      "ui_once_hint": MessageLookupByLibrary.simpleMessage(
          "Avaneb üks kord, seejärel kustutatakse Kyronist."),
      "ui_once_label": MessageLookupByLibrary.simpleMessage("Vaata üks kord"),
      "ui_once_opened": MessageLookupByLibrary.simpleMessage("Avatud"),
      "ui_once_opened_by":
          MessageLookupByLibrary.simpleMessage("Avanud \$count / \$total"),
      "ui_once_own": MessageLookupByLibrary.simpleMessage(
          "Seda saavad avada ainult need, kellele selle saatsid, üks kord."),
      "ui_once_send":
          MessageLookupByLibrary.simpleMessage("Saada ühekordseks vaatamiseks"),
      "ui_once_tap":
          MessageLookupByLibrary.simpleMessage("Puuduta vaatamiseks"),
      "ui_pause": MessageLookupByLibrary.simpleMessage("Peata"),
      "ui_play": MessageLookupByLibrary.simpleMessage("Esita"),
      "ui_post_delete_detail": MessageLookupByLibrary.simpleMessage(
        "See eemaldatakse sinu profiilist ja kõigi teiste voost. Ka vastused sellele eemaldatakse.",
      ),
      "ui_post_deleted": MessageLookupByLibrary.simpleMessage(
        "Postitus kustutatud",
      ),
      "ui_post_hidden":
          MessageLookupByLibrary.simpleMessage("Postitus peidetud"),
      "ui_post_text_copied": MessageLookupByLibrary.simpleMessage(
        "Postituse tekst kopeeritud",
      ),
      "ui_posted_between":
          MessageLookupByLibrary.simpleMessage("Postitatud vahel"),
      "ui_posts_hidden": MessageLookupByLibrary.simpleMessage(
        "Peidetud. Näitame sulle vähem sarnaseid postitusi.",
      ),
      "ui_preferences": MessageLookupByLibrary.simpleMessage("Eelistused"),
      "ui_privacy": MessageLookupByLibrary.simpleMessage("Privaatsus"),
      "ui_report_add": MessageLookupByLibrary.simpleMessage(
          "Kas soovid midagi lisada? (valikuline)"),
      "ui_report_follow_up": MessageLookupByLibrary.simpleMessage(
          "Saad teavituse, kui meeskond otsustab, ja saad seda jälgida jaotises Sinu teatised."),
      "ui_report_mute_block": MessageLookupByLibrary.simpleMessage(
          "Kui sa ei soovi teda enam ka näha, saad ta samast menüüst vaigistada või blokeerida."),
      "ui_report_once": MessageLookupByLibrary.simpleMessage(
          "Sama asja kaks korda teatamine ei anna sellele rohkem kaalu: säilitame ühe teatise inimese kohta."),
      "ui_report_private": MessageLookupByLibrary.simpleMessage(
          "Sinu teatist ei jagata selle inimesega. Säilitame koopia sellest, millest teatasid, et seda saaks üle vaadata ka siis, kui see kustutatakse."),
      "ui_report_received": MessageLookupByLibrary.simpleMessage(
          "Sinu teatis on kätte saadud ja ootab ülevaatamist. Me ei ütle sellele inimesele, kes teatas."),
      "ui_report_see_reports":
          MessageLookupByLibrary.simpleMessage("Vaata oma teatisi"),
      "ui_report_tell_us":
          MessageLookupByLibrary.simpleMessage("Ütle meile, mis on valesti"),
      "ui_report_thanks":
          MessageLookupByLibrary.simpleMessage("Aitäh, et andsid teada"),
      "ui_report_what_account": MessageLookupByLibrary.simpleMessage(
          "Mis on valesti kasutajaga \$name?"),
      "ui_report_what_message": MessageLookupByLibrary.simpleMessage(
          "Mis on selle sõnumiga valesti?"),
      "ui_report_what_post": MessageLookupByLibrary.simpleMessage(
          "Mis on selle postitusega valesti?"),
      "ui_report_what_reply": MessageLookupByLibrary.simpleMessage(
          "Mis on selle vastusega valesti?"),
      "ui_reports_a_message":
          MessageLookupByLibrary.simpleMessage("Sõnum kogukonna vestluses"),
      "ui_reports_a_post": MessageLookupByLibrary.simpleMessage("Postitus"),
      "ui_reports_a_reply": MessageLookupByLibrary.simpleMessage("Vastus"),
      "ui_reports_actioned":
          MessageLookupByLibrary.simpleMessage("Meetmed võetud"),
      "ui_reports_an_account": MessageLookupByLibrary.simpleMessage("Konto"),
      "ui_reports_decided_on":
          MessageLookupByLibrary.simpleMessage("Otsustatud \$date"),
      "ui_reports_dismissed":
          MessageLookupByLibrary.simpleMessage("Reegleid ei rikutud"),
      "ui_reports_failed": MessageLookupByLibrary.simpleMessage(
          "Sinu teatisi ei õnnestunud laadida"),
      "ui_reports_intro": MessageLookupByLibrary.simpleMessage(
          "Mille kohta oled viimase 90 päeva jooksul teatanud ja mis sellest sai. Saad teavituse, kui meeskond otsustab. Keegi, kelle kohta teatad, ei saa teada, kes teatas."),
      "ui_reports_none": MessageLookupByLibrary.simpleMessage("Teatisi pole"),
      "ui_reports_none_detail": MessageLookupByLibrary.simpleMessage(
          "Kui teatad postitusest, vastusest, sõnumist või kontost, kuvatakse see siin koos tulemusega."),
      "ui_reports_pending":
          MessageLookupByLibrary.simpleMessage("Ülevaatamisel"),
      "ui_reports_sent_on":
          MessageLookupByLibrary.simpleMessage("Teatatud \$date"),
      "ui_reports_settings_help": MessageLookupByLibrary.simpleMessage(
          "Mille kohta teatasid ja mis sellest sai"),
      "ui_reports_title": MessageLookupByLibrary.simpleMessage("Sinu teatised"),
      "ui_rule_child_safety":
          MessageLookupByLibrary.simpleMessage("Laste turvalisus"),
      "ui_rule_detail_child_safety": MessageLookupByLibrary.simpleMessage(
          "Kõik, mis ohustab või seksualiseerib alaealist."),
      "ui_rule_detail_harassment": MessageLookupByLibrary.simpleMessage(
          "Sihitud kiusamine, ähvardused või soovimatu kontakt."),
      "ui_rule_detail_hate": MessageLookupByLibrary.simpleMessage(
          "Rünnakud inimeste vastu selle pärast, kes nad on."),
      "ui_rule_detail_illegal_goods": MessageLookupByLibrary.simpleMessage(
          "Ebaseadusliku müümine või reklaamimine."),
      "ui_rule_detail_impersonation":
          MessageLookupByLibrary.simpleMessage("Kellenagi teisena esinemine."),
      "ui_rule_detail_intellectual_property":
          MessageLookupByLibrary.simpleMessage(
              "Kasutab sinu teost või kaubamärki loata."),
      "ui_rule_detail_misinformation": MessageLookupByLibrary.simpleMessage(
          "Eksitavad väited tervise, valimiste või sündmuste kohta."),
      "ui_rule_detail_self_harm": MessageLookupByLibrary.simpleMessage(
          "Enesevigastamisele õhutamine või selle näitamine."),
      "ui_rule_detail_sexual_content": MessageLookupByLibrary.simpleMessage(
          "Hoiatuseta näidatav seksuaalne sisu."),
      "ui_rule_detail_something_else": MessageLookupByLibrary.simpleMessage(
          "Mitte ükski neist. Ütle meile, mis on valesti."),
      "ui_rule_detail_spam": MessageLookupByLibrary.simpleMessage(
          "Korduv, eksitav või soovimatu reklaam."),
      "ui_rule_detail_violence": MessageLookupByLibrary.simpleMessage(
          "Vägivallaga ähvardamine, selle ülistamine või sellele õhutamine."),
      "ui_rule_harassment":
          MessageLookupByLibrary.simpleMessage("Ahistamine või kiusamine"),
      "ui_rule_hate": MessageLookupByLibrary.simpleMessage("Vihakõne"),
      "ui_rule_illegal_goods": MessageLookupByLibrary.simpleMessage(
          "Ebaseaduslikud kaubad või teenused"),
      "ui_rule_impersonation":
          MessageLookupByLibrary.simpleMessage("Kellegi teisena esinemine"),
      "ui_rule_intellectual_property":
          MessageLookupByLibrary.simpleMessage("Intellektuaalomand"),
      "ui_rule_misinformation":
          MessageLookupByLibrary.simpleMessage("Väärinfo"),
      "ui_rule_self_harm": MessageLookupByLibrary.simpleMessage(
          "Enesetapp või enesevigastamine"),
      "ui_rule_sexual_content":
          MessageLookupByLibrary.simpleMessage("Täiskasvanutele mõeldud sisu"),
      "ui_rule_something_else":
          MessageLookupByLibrary.simpleMessage("Midagi muud"),
      "ui_rule_spam": MessageLookupByLibrary.simpleMessage("Rämpspost"),
      "ui_rule_violence":
          MessageLookupByLibrary.simpleMessage("Vägivald või ähvardused"),
      "ui_saved_posts": MessageLookupByLibrary.simpleMessage(
        "Salvestatud postitused",
      ),
      "ui_saved_posts_detail": MessageLookupByLibrary.simpleMessage(
        "Puuduta arhiveerimise ikooni mis tahes postitusel, et hoida see siin. Ainult sina näed, mida salvestad.",
      ),
      "ui_search_by_handle_or_display_name":
          MessageLookupByLibrary.simpleMessage(
        "Otsi käepideme või kuvatava nime järgi.",
      ),
      "ui_search_clear": MessageLookupByLibrary.simpleMessage("Tühjenda"),
      "ui_search_everything_posted": MessageLookupByLibrary.simpleMessage(
        "Otsi kõike postitatud",
      ),
      "ui_search_filters": MessageLookupByLibrary.simpleMessage("Filtrid"),
      "ui_search_people": MessageLookupByLibrary.simpleMessage("Otsi inimesi"),
      "ui_search_posts": MessageLookupByLibrary.simpleMessage("Otsi postitusi"),
      "ui_settings": MessageLookupByLibrary.simpleMessage("Seaded"),
      "ui_settings_app_device": MessageLookupByLibrary.simpleMessage(
        "Rakendus ja seade",
      ),
      "ui_settings_content_display": MessageLookupByLibrary.simpleMessage(
        "Sisu ja kuvamine",
      ),
      "ui_settings_data_saver": MessageLookupByLibrary.simpleMessage(
        "Andmesäästja",
      ),
      "ui_settings_feedback_detail": MessageLookupByLibrary.simpleMessage(
        "Räägi, mida arvad",
      ),
      "ui_settings_help_articles": MessageLookupByLibrary.simpleMessage(
        "Sirvi abiartikleid",
      ),
      "ui_settings_language_detail": MessageLookupByLibrary.simpleMessage(
        "Vali oma keel",
      ),
      "ui_settings_muted_blocked": MessageLookupByLibrary.simpleMessage(
        "Keda oled vaigistanud või blokeerinud",
      ),
      "ui_settings_notifications_detail": MessageLookupByLibrary.simpleMessage(
        "Teavituse eelistused",
      ),
      "ui_settings_profile_contact": MessageLookupByLibrary.simpleMessage(
        "Sinu profiil ja kontaktinfo",
      ),
      "ui_settings_screen_you_will_need_to_sign_in_again_to_get_back_to_yo_3dc001":
          MessageLookupByLibrary.simpleMessage(
        "Pead uuesti sisse logima, et pääseda oma kontole.",
      ),
      "ui_settings_security":
          MessageLookupByLibrary.simpleMessage("Turvaseaded"),
      "ui_settings_subscreens_confirm_password_41d040":
          MessageLookupByLibrary.simpleMessage("Kinnita parool"),
      "ui_settings_subscreens_in_one_line_06bdaf":
          MessageLookupByLibrary.simpleMessage("Ühes reas"),
      "ui_settings_subscreens_new_email_address_dab96e":
          MessageLookupByLibrary.simpleMessage("Uus e-posti aadress"),
      "ui_settings_subscreens_new_password_88c1bf":
          MessageLookupByLibrary.simpleMessage("Uus parool"),
      "ui_settings_subscreens_what_happened_977dd8":
          MessageLookupByLibrary.simpleMessage("Mis juhtus"),
      "ui_settings_team_help": MessageLookupByLibrary.simpleMessage(
        "Saate abi meie meeskonnalt.",
      ),
      "ui_share": MessageLookupByLibrary.simpleMessage("Jaga"),
      "ui_share_quote": MessageLookupByLibrary.simpleMessage("Tsiteeri"),
      "ui_share_send_message":
          MessageLookupByLibrary.simpleMessage("Saada sõnumiga"),
      "ui_share_send_message_detail":
          MessageLookupByLibrary.simpleMessage("Inimestele Kyronis"),
      "ui_share_this_post": MessageLookupByLibrary.simpleMessage(
        "Jaga seda postitust",
      ),
      "ui_standing_about":
          MessageLookupByLibrary.simpleMessage("Millega oli tegu"),
      "ui_standing_account_banned": MessageLookupByLibrary.simpleMessage(
          "Sinu konto on jäädavalt blokeeritud"),
      "ui_standing_answer":
          MessageLookupByLibrary.simpleMessage("Vastus, \$date:"),
      "ui_standing_appeal": MessageLookupByLibrary.simpleMessage("Kaebus"),
      "ui_standing_appeal_button":
          MessageLookupByLibrary.simpleMessage("Kaeba see otsus edasi"),
      "ui_standing_appeal_closed": MessageLookupByLibrary.simpleMessage(
          "Seda otsust ei saa enam edasi kaevata. Kui midagi on valesti, võta ühendust toega."),
      "ui_standing_appeal_open":
          MessageLookupByLibrary.simpleMessage("Kaebus on läbivaatamisel"),
      "ui_standing_appeal_overturned":
          MessageLookupByLibrary.simpleMessage("Kaebus rahuldati"),
      "ui_standing_appeal_pending": MessageLookupByLibrary.simpleMessage(
          "Keegi teine meeskonnast vaatab selle uuesti üle. Saad teavituse, kui otsus on tehtud."),
      "ui_standing_appeal_until": MessageLookupByLibrary.simpleMessage(
          "Kui arvad, et see oli viga, saad kuni \$date paluda uut läbivaatamist. Otsustab keegi teine meeskonnast."),
      "ui_standing_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "Edasi kaevatud: otsus jääb jõusse"),
      "ui_standing_ban_case": MessageLookupByLibrary.simpleMessage(
          "Juhtum \$number. Reegel: \$rule. Meeskond kirjutas:"),
      "ui_standing_ban_note": MessageLookupByLibrary.simpleMessage(
          "Konto kustutamine ei tühista blokeeringut: sama e-posti aadressiga uus konto on samuti blokeeritud."),
      "ui_standing_banned":
          MessageLookupByLibrary.simpleMessage("Jäädavalt blokeeritud"),
      "ui_standing_banned_detail": MessageLookupByLibrary.simpleMessage(
          "Töötavad ainult see leht, kaebused, tugi ja konto kustutamine."),
      "ui_standing_can_appeal":
          MessageLookupByLibrary.simpleMessage("Saab edasi kaevata"),
      "ui_standing_case":
          MessageLookupByLibrary.simpleMessage("Juhtum \$number"),
      "ui_standing_decided":
          MessageLookupByLibrary.simpleMessage("Otsustatud \$date"),
      "ui_standing_decisions": MessageLookupByLibrary.simpleMessage(
          "Sinu kontot puudutavad otsused"),
      "ui_standing_delete_account":
          MessageLookupByLibrary.simpleMessage("Kustuta oma konto"),
      "ui_standing_details":
          MessageLookupByLibrary.simpleMessage("Vaata üksikasju"),
      "ui_standing_details_appeal": MessageLookupByLibrary.simpleMessage(
          "Vaata üksikasju ja kaeba edasi"),
      "ui_standing_ends": MessageLookupByLibrary.simpleMessage("Lõpeb \$date"),
      "ui_standing_good":
          MessageLookupByLibrary.simpleMessage("Sinu kontoga on kõik korras"),
      "ui_standing_good_detail":
          MessageLookupByLibrary.simpleMessage("Miski ei piira seda."),
      "ui_standing_load_failed": MessageLookupByLibrary.simpleMessage(
          "Konto olekut ei õnnestunud laadida"),
      "ui_standing_message_removed":
          MessageLookupByLibrary.simpleMessage("Sõnum eemaldatud"),
      "ui_standing_nothing_decided": MessageLookupByLibrary.simpleMessage(
          "Sinu konto kohta pole midagi otsustatud. Kui meeskond kunagi eemaldab midagi sinu omast või piirab sinu kontot, on see siin koos põhjusega ja saad selle edasi kaevata."),
      "ui_standing_nothing_to_appeal": MessageLookupByLibrary.simpleMessage(
          "Pole midagi edasi kaevata: otsus tühistati."),
      "ui_standing_post_removed":
          MessageLookupByLibrary.simpleMessage("Postitus eemaldatud"),
      "ui_standing_pull_to_check": MessageLookupByLibrary.simpleMessage(
          "Uuesti kontrollimiseks tõmba alla."),
      "ui_standing_read_rules":
          MessageLookupByLibrary.simpleMessage("Loe Kyroni reegleid"),
      "ui_standing_reply_removed":
          MessageLookupByLibrary.simpleMessage("Vastus eemaldatud"),
      "ui_standing_reversed":
          MessageLookupByLibrary.simpleMessage("Tühistatud"),
      "ui_standing_reversed_on": MessageLookupByLibrary.simpleMessage(
          "Tühistatud \$date. Kõik eemaldatu on tagasi ja ükski piirang enam ei kehti."),
      "ui_standing_rule":
          MessageLookupByLibrary.simpleMessage("Reegel: \$rule"),
      "ui_standing_sign_out":
          MessageLookupByLibrary.simpleMessage("Logi välja"),
      "ui_standing_suspended": MessageLookupByLibrary.simpleMessage("Peatatud"),
      "ui_standing_suspended_detail": MessageLookupByLibrary.simpleMessage(
          "Saad lugeda, kuid mitte postitada, vastata, jälgida ega sõnumeid saata. Teatamine, blokeerimine ja vaigistamine töötavad endiselt."),
      "ui_standing_suspended_toast": MessageLookupByLibrary.simpleMessage(
          "Sinu konto on peatatud: saad lugeda, kuid mitte postitada."),
      "ui_standing_suspended_until":
          MessageLookupByLibrary.simpleMessage("Peatatud kuni \$date"),
      "ui_standing_suspended_until_toast": MessageLookupByLibrary.simpleMessage(
          "Sinu konto on peatatud kuni \$date: saad lugeda, kuid mitte postitada."),
      "ui_standing_team_said":
          MessageLookupByLibrary.simpleMessage("Mida meeskond kirjutas"),
      "ui_standing_title": MessageLookupByLibrary.simpleMessage("Konto olek"),
      "ui_standing_warning": MessageLookupByLibrary.simpleMessage("Hoiatus"),
      "ui_standing_why": MessageLookupByLibrary.simpleMessage("Miks?"),
      "ui_standing_you_wrote":
          MessageLookupByLibrary.simpleMessage("Kirjutasid \$date:"),
      "ui_standing_your_message":
          MessageLookupByLibrary.simpleMessage("Sinu sõnum"),
      "ui_standing_your_post":
          MessageLookupByLibrary.simpleMessage("Sinu postitus"),
      "ui_standing_your_reply":
          MessageLookupByLibrary.simpleMessage("Sinu vastus"),
      "ui_terms": MessageLookupByLibrary.simpleMessage("Kasutustingimused"),
      "ui_this_post": MessageLookupByLibrary.simpleMessage("see postitus"),
      "ui_thread_muted":
          MessageLookupByLibrary.simpleMessage("Lõim vaigistatud"),
      "ui_try_again": MessageLookupByLibrary.simpleMessage("Proovi uuesti"),
      "ui_turn_sound_off": MessageLookupByLibrary.simpleMessage(
        "Lülita heli välja",
      ),
      "ui_turn_sound_on":
          MessageLookupByLibrary.simpleMessage("Lülita heli sisse"),
      "ui_two_characters_or_more": MessageLookupByLibrary.simpleMessage(
        "Kaks või enam sümbolit.",
      ),
      "ui_undo": MessageLookupByLibrary.simpleMessage("Võta tagasi"),
      "ui_words_or_filter": MessageLookupByLibrary.simpleMessage(
        "Sõnad või filter — konto, ajavahemik või see, mida postitus kannab.",
      ),
      "undoRepost":
          MessageLookupByLibrary.simpleMessage("Tühista uuestijagamine"),
      "updatePassword": MessageLookupByLibrary.simpleMessage("Uuenda parooli"),
      "useDifferentAddress": MessageLookupByLibrary.simpleMessage(
        "Kasuta teist aadressi",
      ),
      "username": MessageLookupByLibrary.simpleMessage("Kasutajanimi"),
      "usernameRule": MessageLookupByLibrary.simpleMessage(
        "Kasutajanimi peab olema väiketähtedega (a-z, 0-9, _)",
      ),
      "video": MessageLookupByLibrary.simpleMessage("Video"),
      "voice_attach": MessageLookupByLibrary.simpleMessage("Lisa"),
      "voice_ready_attach": MessageLookupByLibrary.simpleMessage(
        "Valmis lisamiseks",
      ),
      "voice_record_post": MessageLookupByLibrary.simpleMessage(
        "Salvesta helipostitus",
      ),
      "voice_recording": MessageLookupByLibrary.simpleMessage("Salvestamine…"),
      "voice_stop": MessageLookupByLibrary.simpleMessage("Peata"),
      "whatHappened": MessageLookupByLibrary.simpleMessage("Mis juhtus"),
      "whatHappenedAndLookAt": MessageLookupByLibrary.simpleMessage(
        "Mis juhtus ja mida peaksime vaatama?",
      ),
      "whatInPicture": MessageLookupByLibrary.simpleMessage(
        "Mis on sellel pildil?",
      ),
      "whatIsItFor": MessageLookupByLibrary.simpleMessage(
        "Milleks see on? (valikuline)",
      ),
      "whatYouDid": MessageLookupByLibrary.simpleMessage(
        "Mida tegite, mida ootasite ja mis juhtus",
      ),
      "whatYouWereDoing": MessageLookupByLibrary.simpleMessage(
        "Mida te tegite, kui see juhtus.",
      ),
      "ui_dm_you_replied": MessageLookupByLibrary.simpleMessage("Sa vastasid"),
      "dmReplied": (Object a0) => "$a0 vastas",
      "ui_dm_attach": MessageLookupByLibrary.simpleMessage("Lisa sõnumile"),
      "ui_dm_new": MessageLookupByLibrary.simpleMessage("Uus sõnum"),
      "ui_dm_starter": MessageLookupByLibrary.simpleMessage(
          "Veel pole midagi öeldud. Lehvitus on hea algus."),
      "ui_dm_wave": MessageLookupByLibrary.simpleMessage("👋  Lehvita"),
      "ui_dm_new_messages":
          MessageLookupByLibrary.simpleMessage("Uued sõnumid"),
      "dmTyping": (Object a0) => "$a0 kirjutab",
      "ui_dm_reaction_remove":
          MessageLookupByLibrary.simpleMessage("Eemalda oma reaktsioon"),
      "ui_dm_someone": MessageLookupByLibrary.simpleMessage("Keegi"),
      "ui_dm_quote_message": MessageLookupByLibrary.simpleMessage("Sõnum"),
      "ui_dm_quote_attachment": MessageLookupByLibrary.simpleMessage("Manus"),
      "ui_dm_unreadable": MessageLookupByLibrary.simpleMessage(
          "Seda sõnumit ei saa selles seadmes lugeda."),
      "ui_dm_waiting": MessageLookupByLibrary.simpleMessage(
          "Ootan seda sõnumit. See võib veidi aega võtta."),
      "ui_dm_preview_sealed":
          MessageLookupByLibrary.simpleMessage("Krüpteeritud sõnum"),
      "ui_dm_e2ee_notice": MessageLookupByLibrary.simpleMessage(
          "Sõnumid on otspunktkrüpteeritud"),
      "ui_dm_not_encrypted":
          MessageLookupByLibrary.simpleMessage("Pole otspunktkrüpteeritud"),
      "ui_dm_sent": MessageLookupByLibrary.simpleMessage("Saadetud"),
      "ui_dm_seen": MessageLookupByLibrary.simpleMessage("Nähtud"),
      "ui_dm_sending": MessageLookupByLibrary.simpleMessage("Saatmine…"),
      "ui_dm_take_photo": MessageLookupByLibrary.simpleMessage("Tee foto"),
      "ui_media_more": MessageLookupByLibrary.simpleMessage("Rohkem valikuid"),
      "ui_media_save":
          MessageLookupByLibrary.simpleMessage("Salvesta seadmesse"),
      "ui_media_share": MessageLookupByLibrary.simpleMessage("Jaga"),
      "ui_media_saving": MessageLookupByLibrary.simpleMessage("Salvestamine…"),
      "ui_media_saved":
          MessageLookupByLibrary.simpleMessage("Salvestatud sinu fotodesse"),
      "ui_media_save_failed": MessageLookupByLibrary.simpleMessage(
          "Salvestamine ebaõnnestus. Proovi uuesti."),
      "ui_media_save_denied": MessageLookupByLibrary.simpleMessage(
          "Luba Kyronil sinu fotodele lisada, et seda salvestada."),
      "ui_status_all_ok":
          MessageLookupByLibrary.simpleMessage("Kõik süsteemid töötavad"),
      "ui_status_uptime": MessageLookupByLibrary.simpleMessage("Tööaeg"),
      "ui_status_last_60":
          MessageLookupByLibrary.simpleMessage("Viimased 60 päeva"),
      "ui_status_60_days_ago":
          MessageLookupByLibrary.simpleMessage("60 päeva tagasi"),
      "ui_status_today": MessageLookupByLibrary.simpleMessage("Täna"),
      "ui_status_api": MessageLookupByLibrary.simpleMessage("API"),
      "ui_status_database": MessageLookupByLibrary.simpleMessage("Andmebaas"),
      "ui_status_auth": MessageLookupByLibrary.simpleMessage("Sisselogimine"),
      "ui_status_incidents":
          MessageLookupByLibrary.simpleMessage("Hiljutised intsidendid"),
      "ui_status_no_incidents": MessageLookupByLibrary.simpleMessage(
          "Viimase 60 päeva jooksul intsidente pole."),
      "ui_status_ongoing": MessageLookupByLibrary.simpleMessage("Käimas"),
      "ui_status_no_data":
          MessageLookupByLibrary.simpleMessage("Andmed puuduvad"),
      "ui_status_details": MessageLookupByLibrary.simpleMessage("Üksikasjad"),
      "ui_status_footnote": MessageLookupByLibrary.simpleMessage(
          "Kyron kontrollib end töötamise ajal iga 5 minuti järel. Hallil päeval kontrolle ei tehtud."),
      "ui_status_unavailable": MessageLookupByLibrary.simpleMessage(
          "Tööaja ajalugu pole veel saadaval."),
      "ui_status_degraded":
          MessageLookupByLibrary.simpleMessage("Mõnel süsteemil on probleeme"),
      "ui_dm_voice": MessageLookupByLibrary.simpleMessage("Salvesta häälsõnum"),
      "voice_ready_send":
          MessageLookupByLibrary.simpleMessage("Valmis saatmiseks"),
      "ui_dm_quote_gone":
          MessageLookupByLibrary.simpleMessage("Seda sõnumit pole enam siin."),
      "ui_dm_quote_open":
          MessageLookupByLibrary.simpleMessage("Mine sõnumi juurde"),
      "ui_dm_quote_voice": MessageLookupByLibrary.simpleMessage("Häälsõnum"),
      "ui_liked_by_author":
          MessageLookupByLibrary.simpleMessage("Autorile meeldib"),
      "ui_add_photo_or_clip":
          MessageLookupByLibrary.simpleMessage("Lisa foto või klipp"),
      "ui_dm_info_media": MessageLookupByLibrary.simpleMessage("Meedia"),
      "ui_dm_info_voice_notes":
          MessageLookupByLibrary.simpleMessage("Häälsõnumid"),
      "ui_dm_info_chat": MessageLookupByLibrary.simpleMessage("Vestlus"),
      "ui_dm_info_wallpaper":
          MessageLookupByLibrary.simpleMessage("Taustapilt"),
      "ui_dm_info_mute_row":
          MessageLookupByLibrary.simpleMessage("Vaigista teavitused"),
      "ui_dm_info_mute_detail": MessageLookupByLibrary.simpleMessage(
          "Lõpeta teavituste saamine selle vestluse kohta"),
      "ui_dm_info_block_detail": MessageLookupByLibrary.simpleMessage(
          "Nad ei saa sulle enam sõnumeid saata"),
      "ui_dm_wallpaper_none": MessageLookupByLibrary.simpleMessage("Puudub"),
      "ui_dm_wallpaper_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ui_dm_unmuted":
          MessageLookupByLibrary.simpleMessage("Vaigistus eemaldatud."),
      "ui_dm_remove_failed": MessageLookupByLibrary.simpleMessage(
          "Eemaldamine ebaõnnestus. Proovi uuesti."),
      "ui_dm_info_profile": MessageLookupByLibrary.simpleMessage("Profiil"),
      "ui_dm_unmute": MessageLookupByLibrary.simpleMessage("Lõpeta vaigistus"),
      "ui_dm_info_no_media": MessageLookupByLibrary.simpleMessage(
          "Siin kuvatakse fotod ja klipid, mida jagad."),
      "ui_dm_info_see_all": MessageLookupByLibrary.simpleMessage("Kuva kõik"),
      "ui_dm_media_tab":
          MessageLookupByLibrary.simpleMessage("Fotod ja klipid"),
      "ui_dm_wallpaper_sample_theirs": MessageLookupByLibrary.simpleMessage(
          "Selline näeb sinu vestlus välja."),
      "ui_dm_wallpaper_sample_mine":
          MessageLookupByLibrary.simpleMessage("Näeb hea välja."),
      "ui_wallpaper_mist": MessageLookupByLibrary.simpleMessage("Udu"),
      "ui_wallpaper_dusk": MessageLookupByLibrary.simpleMessage("Hämarik"),
      "ui_wallpaper_sage": MessageLookupByLibrary.simpleMessage("Salvei"),
      "ui_wallpaper_sand": MessageLookupByLibrary.simpleMessage("Liiv"),
      "ui_wallpaper_dots": MessageLookupByLibrary.simpleMessage("Täpid"),
      "ui_dm_wallpaper_apply": MessageLookupByLibrary.simpleMessage("Rakenda"),
      "ui_dm_wallpaper_current":
          MessageLookupByLibrary.simpleMessage("Praegune"),
      "ui_dm_link_card_remove":
          MessageLookupByLibrary.simpleMessage("Saada ilma eelvaateta"),
      "ui_share_search": MessageLookupByLibrary.simpleMessage("Otsi"),
      "ui_share_post": MessageLookupByLibrary.simpleMessage("Postita"),
      "ui_share_note": MessageLookupByLibrary.simpleMessage("Kirjuta sõnum…"),
      "ui_share_send": MessageLookupByLibrary.simpleMessage("Saada"),
      "ui_share_sent": MessageLookupByLibrary.simpleMessage("Saadetud"),
      "ui_share_some_failed":
          MessageLookupByLibrary.simpleMessage("Saadetud, aga mitte kõigile."),
      "ui_share_failed": MessageLookupByLibrary.simpleMessage(
          "Seda ei saanud saata. Proovi uuesti."),
      "ui_follower_one": MessageLookupByLibrary.simpleMessage("Jälgija"),
      "ui_dm_filter": MessageLookupByLibrary.simpleMessage("Filtreeri"),
      "ui_dm_filter_all": MessageLookupByLibrary.simpleMessage("Kõik"),
      "ui_dm_filter_unread": MessageLookupByLibrary.simpleMessage("Lugemata"),
      "ui_dm_filter_unanswered":
          MessageLookupByLibrary.simpleMessage("Vastamata"),
      "ui_dm_hidden": MessageLookupByLibrary.simpleMessage("Peidetud"),
      "ui_dm_hidden_none":
          MessageLookupByLibrary.simpleMessage("Midagi pole peidetud"),
      "ui_dm_hidden_none_detail": MessageLookupByLibrary.simpleMessage(
          "Vestlused, mille loendist eemaldad, ootavad siin juhuks, kui tahad need tagasi."),
      "ui_dm_hide_detail": MessageLookupByLibrary.simpleMessage(
          "See liigub peidetute hulka. Teine pool jätab enda oma alles ja see tuleb tagasi, kui kumbki teist uuesti kirjutab."),
      "ui_dm_restore": MessageLookupByLibrary.simpleMessage("Pane tagasi"),
      "ui_dm_restored":
          MessageLookupByLibrary.simpleMessage("Jälle sinu loendis."),
      "ui_dm_search_none":
          MessageLookupByLibrary.simpleMessage("Sobivaid vestlusi pole."),
      "ui_dm_unanswered_none":
          MessageLookupByLibrary.simpleMessage("Miski ei oota sind"),
      "ui_dm_unanswered_none_detail": MessageLookupByLibrary.simpleMessage(
          "Iga vestlus lõpeb sinu sõnaga."),
      "ui_dm_preview_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ui_dm_preview_photos": MessageLookupByLibrary.simpleMessage("Fotod"),
      "ui_dm_preview_video": MessageLookupByLibrary.simpleMessage("Video"),
      "ui_dm_preview_gif": MessageLookupByLibrary.simpleMessage("GIF"),
      "ui_dm_preview_none":
          MessageLookupByLibrary.simpleMessage("Sõnumeid veel pole"),
      "ui_dm_you_prefix": MessageLookupByLibrary.simpleMessage("Sina:"),
      "ui_dm_yesterday": MessageLookupByLibrary.simpleMessage("Eile"),
      "ui_dm_settings": MessageLookupByLibrary.simpleMessage("Sõnumid"),
      "ui_dm_settings_open":
          MessageLookupByLibrary.simpleMessage("Sõnumite seaded"),
      "ui_dm_settings_privacy":
          MessageLookupByLibrary.simpleMessage("Privaatsus"),
      "ui_dm_read_receipts":
          MessageLookupByLibrary.simpleMessage("Lugemiskinnitused"),
      "ui_dm_read_receipts_detail": MessageLookupByLibrary.simpleMessage(
          "Kui see on väljas, ei näe teised, millal sa nende sõnumeid lugesid, ja sina ei näe, millal nemad sinu omi lugesid."),
      "ui_dm_typing_setting":
          MessageLookupByLibrary.simpleMessage("Näita, kui kirjutad"),
      "ui_dm_typing_setting_detail": MessageLookupByLibrary.simpleMessage(
          "Inimene, kellele kirjutad, näeb, et sa kirjutad."),
      "ui_dm_link_previews":
          MessageLookupByLibrary.simpleMessage("Lingi eelvaated"),
      "ui_dm_link_previews_detail": MessageLookupByLibrary.simpleMessage(
          "Sinu telefon avab saadetava lingi, et eelvaade teha, nii et sait näeb sinu telefoni päringut. Kyroni server ei näe linki kunagi."),
      "ui_dm_settings_notifications":
          MessageLookupByLibrary.simpleMessage("Sõnumite teavitused"),
      "ui_dm_settings_e2ee": MessageLookupByLibrary.simpleMessage(
          "Sõnumid on otsast lõpuni krüpteeritud. Kyron ei saa neid lugeda ja miski siin seda ei muuda."),
      "ui_dm_new_to": MessageLookupByLibrary.simpleMessage("Kellele:"),
      "ui_dm_new_recent": MessageLookupByLibrary.simpleMessage("Hiljutised"),
      "ui_dm_new_people": MessageLookupByLibrary.simpleMessage("Inimesed"),
      "ui_dm_new_nobody":
          MessageLookupByLibrary.simpleMessage("Sellise nimega kedagi pole."),
      "ui_push_test":
          MessageLookupByLibrary.simpleMessage("Saada testteavitus"),
      "ui_push_test_off": MessageLookupByLibrary.simpleMessage(
          "Kyroni server pole veel teavituste saatmiseks seadistatud, nii et ükski ei saa kohale jõuda. Viga on meie poolel, mitte sinu telefonis."),
      "ui_push_test_no_device": MessageLookupByLibrary.simpleMessage(
          "See telefon pole teavitusteks registreeritud. Kontrolli, et Kyroni teavitused oleksid telefoni seadetes lubatud, ja proovi uuesti."),
      "ui_push_test_rejected": MessageLookupByLibrary.simpleMessage(
          "Teavitust ei õnnestunud sellesse telefoni toimetada. Proovi minuti pärast uuesti."),
      "ui_push_test_sent": MessageLookupByLibrary.simpleMessage(
          "Saadetud. See peaks mõne sekundiga kohale jõudma."),
      "ui_push_working":
          MessageLookupByLibrary.simpleMessage("Teavitused töötavad."),
      "ui_community_no_posts":
          MessageLookupByLibrary.simpleMessage("Postitusi veel pole"),
      "ui_community_new": MessageLookupByLibrary.simpleMessage("Uus kogukond"),
      "ui_community_name": MessageLookupByLibrary.simpleMessage("Nimi"),
      "ui_community_address_hint":
          MessageLookupByLibrary.simpleMessage("Aadress tehakse nimest."),
      "ui_community_address": MessageLookupByLibrary.simpleMessage(
          "Inimesed leiavad selle aadressilt"),
      "ui_community_new_detail": MessageLookupByLibrary.simpleMessage(
          "Sinust saab selle omanik. Pildi, bänneri ja moderaatorid saab lisada selle lehelt, kui see on loodud."),
      "ui_community_settings_home":
          MessageLookupByLibrary.simpleMessage("Avaleht"),
      "ui_community_in_home": MessageLookupByLibrary.simpleMessage(
          "Kogukondade postitused avalehel"),
      "ui_community_in_home_detail": MessageLookupByLibrary.simpleMessage(
          "Sinu kogukondade postitused ilmuvad ka avalehel. Välja lülitatuna jäävad need siia Kogukondadesse, kus igaüks näitab, mis on uut."),
      "ui_community_settings_list":
          MessageLookupByLibrary.simpleMessage("Sinu loend"),
      "ui_community_counts":
          MessageLookupByLibrary.simpleMessage("Uute postituste arv"),
      "ui_community_counts_detail": MessageLookupByLibrary.simpleMessage(
          "Näita, mitu postitust on igas kogukonnas uued pärast seda, kui sa selle viimati avasid."),
      "ui_community_settings_running":
          MessageLookupByLibrary.simpleMessage("Kogukonnad, mida sa juhid"),
      "ui_community_running_none_detail": MessageLookupByLibrary.simpleMessage(
          "Siin on kogukonnad, mille sa lood või mida modereerid."),
      "ui_community_role_owner": MessageLookupByLibrary.simpleMessage("Omanik"),
      "ui_community_role_moderator":
          MessageLookupByLibrary.simpleMessage("Moderaator"),
      "ui_community_filter_new":
          MessageLookupByLibrary.simpleMessage("Uued postitused"),
      "ui_community_filter_running":
          MessageLookupByLibrary.simpleMessage("Sinu juhitavad"),
      "ui_community_settings_open":
          MessageLookupByLibrary.simpleMessage("Kogukondade seaded"),
      "ui_community_discover": MessageLookupByLibrary.simpleMessage("Avasta"),
      "ui_community_search_none":
          MessageLookupByLibrary.simpleMessage("Ükski kogukond ei sobi."),
      "ui_community_new_none":
          MessageLookupByLibrary.simpleMessage("Midagi uut pole"),
      "ui_community_new_none_detail": MessageLookupByLibrary.simpleMessage(
          "Iga kogukond on nii, nagu sa selle jätsid."),
      "ui_community_running_none":
          MessageLookupByLibrary.simpleMessage("Sa ei juhi veel ühtegi"),
      "ui_community_discover_none": MessageLookupByLibrary.simpleMessage(
          "Pole enam midagi, millega liituda"),
      "ui_community_discover_none_detail": MessageLookupByLibrary.simpleMessage(
          "Oled Kyronis kõigis kogukondades. Loo veel üks."),
      "ui_community_discover_search_detail":
          MessageLookupByLibrary.simpleMessage(
              "Proovi muud sõna või loo selle nimega kogukond."),
      "ui_community_write":
          MessageLookupByLibrary.simpleMessage("Kirjuta postitus"),
      "ui_community_members": MessageLookupByLibrary.simpleMessage("Liikmed:"),
      "ui_toast_posted": MessageLookupByLibrary.simpleMessage("Postitatud"),
      "ui_toast_view": MessageLookupByLibrary.simpleMessage("Vaata"),
      "ui_toast_open": MessageLookupByLibrary.simpleMessage("Ava"),
      "ui_dm_online": MessageLookupByLibrary.simpleMessage("Võrgus"),
      "ui_dm_show_online":
          MessageLookupByLibrary.simpleMessage("Näita, kui oled võrgus"),
      "ui_dm_show_online_detail": MessageLookupByLibrary.simpleMessage(
          "Inimesed, kellega sa suhtled, näevad rohelist täppi, kui Kyron on sul lahti. Kui see on väljas, ei näe sina ka nende oma."),
      "ui_explore_search":
          MessageLookupByLibrary.simpleMessage("Otsi inimesi ja postitusi"),
      "ui_explore_communities":
          MessageLookupByLibrary.simpleMessage("Kogukonnad, millega liituda"),
      "ui_explore_grid_empty":
          MessageLookupByLibrary.simpleMessage("Veel pole midagi vaadata"),
      "ui_explore_grid_empty_detail": MessageLookupByLibrary.simpleMessage(
          "Siia ilmuvad fotod ja klipid, mida inimesed postitavad."),
      "ui_follow": MessageLookupByLibrary.simpleMessage("Jälgi"),
      "ui_delete_account":
          MessageLookupByLibrary.simpleMessage("Kustuta konto"),
      "ui_delete_account_intro": MessageLookupByLibrary.simpleMessage(
          "See kustutab sinu Kyroni konto jäädavalt. Seda ei saa tagasi võtta."),
      "ui_delete_account_posts": MessageLookupByLibrary.simpleMessage(
          "Sinu profiil, postitused, vastused, meeldimised ja jagamised"),
      "ui_delete_account_messages": MessageLookupByLibrary.simpleMessage(
          "Sinu sõnumid, ka need, mille saatsid teistele, ning neis olevad fotod ja häälsõnumid"),
      "ui_delete_account_people": MessageLookupByLibrary.simpleMessage(
          "Sinu jälgijad, inimesed, keda jälgid, ja sinu seaded"),
      "ui_delete_account_communities": MessageLookupByLibrary.simpleMessage(
          "Sinu loodud kogukonnad lähevad kõige kauem tegutsenud moderaatorile või liikmele. Kogukond, kus pole kedagi teist, suletakse."),
      "ui_delete_account_confirm_title":
          MessageLookupByLibrary.simpleMessage("Kas kustutada sinu konto?"),
      "ui_delete_account_confirm_detail": MessageLookupByLibrary.simpleMessage(
          "Sa ei saa sellest midagi tagasi."),
      "ui_delete_account_done":
          MessageLookupByLibrary.simpleMessage("Sinu konto on kustutatud."),
      "ui_dm_deleted_account":
          MessageLookupByLibrary.simpleMessage("Kustutatud konto"),
      "ui_dm_deleted_account_detail": MessageLookupByLibrary.simpleMessage(
          "See konto on kustutatud, seega siia ei saa enam sõnumeid saata."),
      "ui_login_google_hint": MessageLookupByLibrary.simpleMessage(
          "Liitusid Google'iga? Kasuta selle asemel nuppu „Logi sisse Google'iga“."),
      "ar_lens_not_loaded": MessageLookupByLibrary.simpleMessage(
          "Seda filtrit ei saanud laadida."),
      "ar_could_not_record":
          MessageLookupByLibrary.simpleMessage("Videot ei saanud salvestada."),
      "ar_lens_left_out": MessageLookupByLibrary.simpleMessage(
          "Filtrit ei saanud sellele videole lisada, nii et see postitatakse filmitud kujul."),
      "ar_composer_full": MessageLookupByLibrary.simpleMessage(
          "Sinu postitusel on juba maksimaalne arv manuseid."),
      "ar_applying_lens":
          MessageLookupByLibrary.simpleMessage("Filtri lisamine…"),
      "ar_flash": MessageLookupByLibrary.simpleMessage("Välk"),
      "ar_record_video": MessageLookupByLibrary.simpleMessage("Salvesta video"),
      "ar_mode_photo": MessageLookupByLibrary.simpleMessage("Foto"),
      "ar_mode_video": MessageLookupByLibrary.simpleMessage("Video"),
      "googleSignInCancelled": MessageLookupByLibrary.simpleMessage(
          "Google'iga sisselogimine tühistati."),
      "analytics_gifts": MessageLookupByLibrary.simpleMessage("KINGITUSED"),
      "analytics_no_gifts_yet": MessageLookupByLibrary.simpleMessage(
          "Keegi pole sellele postitusele veel kingitust saatnud."),
      "analytics_gift": MessageLookupByLibrary.simpleMessage("Kingitus"),
      "analytics_gifts_label":
          MessageLookupByLibrary.simpleMessage("Kingitused"),
      "analytics_coins": MessageLookupByLibrary.simpleMessage("Mündid"),
      "analytics_sender": MessageLookupByLibrary.simpleMessage("Saatja"),
      "analytics_senders": MessageLookupByLibrary.simpleMessage("Saatjad"),
      "analytics_test_coins": MessageLookupByLibrary.simpleMessage(
          "Testmündid: neid ei saa veel välja võtta."),
      "ui_saved": MessageLookupByLibrary.simpleMessage("Salvestatud"),
      "ui_saved_tab_posts": MessageLookupByLibrary.simpleMessage("Postitused"),
      "ui_saved_tab_comments":
          MessageLookupByLibrary.simpleMessage("Kommentaarid"),
      "ui_view_more_replies":
          MessageLookupByLibrary.simpleMessage("Vaata rohkem vastuseid"),
      "ui_edited": MessageLookupByLibrary.simpleMessage("Muudetud"),
      "ui_more": MessageLookupByLibrary.simpleMessage("Rohkem"),
      "ui_following": MessageLookupByLibrary.simpleMessage("Jälgin"),
      "ui_sort_top": MessageLookupByLibrary.simpleMessage("Populaarseimad"),
      "ui_sort_recent": MessageLookupByLibrary.simpleMessage("Uusimad"),
      "ui_sort_comments":
          MessageLookupByLibrary.simpleMessage("Sordi kommentaarid: \$order"),
      "ui_notif_gift": MessageLookupByLibrary.simpleMessage(
          "saatis su postitusele kingituse"),
      "ui_notif_gift_comment": MessageLookupByLibrary.simpleMessage(
          "saatis su kommentaarile kingituse \$gift"),
      "ui_notif_gift_named": MessageLookupByLibrary.simpleMessage(
          "saatis su postitusele kingituse \$gift"),
      "ui_gift_title": MessageLookupByLibrary.simpleMessage("Saada kingitus"),
      "ui_edit_post": MessageLookupByLibrary.simpleMessage("Muuda postitust"),
      "ui_edit_post_left":
          MessageLookupByLibrary.simpleMessage("Saad seda muuta veel \$n min"),
      "ui_save": MessageLookupByLibrary.simpleMessage("Salvesta"),
      "ui_feed_tag_detail": MessageLookupByLibrary.simpleMessage(
          "Teemas #\$tab pole veel midagi postitatud."),
      "ui_gift_pick": MessageLookupByLibrary.simpleMessage("Vali kingitus"),
      "ui_gift_not_enough":
          MessageLookupByLibrary.simpleMessage("Pole piisavalt münte"),
      "ui_gift_test_notice": MessageLookupByLibrary.simpleMessage(
          "Testmündid: neid ei saa osta ja neil pole rahalist väärtust."),
      "ui_gift_refills_on":
          MessageLookupByLibrary.simpleMessage("Täieneb \$date."),
      "ui_gift_one_coin": MessageLookupByLibrary.simpleMessage("1 münt"),
      "ui_gift_coins": MessageLookupByLibrary.simpleMessage("\$count münti"),
      "ui_gift_balance": MessageLookupByLibrary.simpleMessage("Sul on \$coins"),
      "ui_gift_send_named":
          MessageLookupByLibrary.simpleMessage("Saada \$gift"),
      "ui_gift_sent_named":
          MessageLookupByLibrary.simpleMessage("\$gift saadetud"),
      "ui_retry": MessageLookupByLibrary.simpleMessage("Proovi uuesti"),
      "ui_edit_post_detail":
          MessageLookupByLibrary.simpleMessage("15 minutit pärast postitamist"),
      "ui_post_edited": MessageLookupByLibrary.simpleMessage("Muudetud"),
      "ui_could_not_load_saved_comments": MessageLookupByLibrary.simpleMessage(
          "Salvestatud kommentaare ei saanud laadida"),
      "ui_no_saved_comments":
          MessageLookupByLibrary.simpleMessage("Salvestatud kommentaare pole"),
      "ui_no_saved_comments_detail": MessageLookupByLibrary.simpleMessage(
          "Puuduta kommentaari all olevat arhiiviikooni, et see siia alles jätta. Ainult sina näed, mida salvestad."),
      "ui_replying_to":
          MessageLookupByLibrary.simpleMessage("Vastus kasutajale \$name"),
      "ui_copy": MessageLookupByLibrary.simpleMessage("Kopeeri"),
      "ui_search": MessageLookupByLibrary.simpleMessage("Otsi"),
      "ui_select_all": MessageLookupByLibrary.simpleMessage("Vali kõik"),
      "ui_gifts_count":
          MessageLookupByLibrary.simpleMessage("\$count kingitust"),
      "ui_gifts_count_one": MessageLookupByLibrary.simpleMessage("1 kingitus"),
      "ui_feed_more_failed": MessageLookupByLibrary.simpleMessage(
          "Rohkem postitusi ei saanud laadida."),
      "ui_reminders": MessageLookupByLibrary.simpleMessage("Meeldetuletused"),
      "ui_reminders_detail": MessageLookupByLibrary.simpleMessage(
          "Mis on uut, kui oled eemal olnud, ja millal su mündid tagasi tulevad. Mitte rohkem kui üks päevas."),
      "ui_gifts_title": MessageLookupByLibrary.simpleMessage("Kingitused"),
      "ui_gifts_from_one": MessageLookupByLibrary.simpleMessage("1 inimeselt"),
      "ui_gifts_from_people":
          MessageLookupByLibrary.simpleMessage("\$count inimeselt"),
      "ui_top_gifter": MessageLookupByLibrary.simpleMessage("Suurim kinkija"),
      "ui_gifts_load_failed": MessageLookupByLibrary.simpleMessage(
          "Ei õnnestunud laadida, kes kingitusi saatis."),
      "ui_whats_new": MessageLookupByLibrary.simpleMessage("Mis on uut"),
      "ui_whats_new_version":
          MessageLookupByLibrary.simpleMessage("Kyron \$version"),
      "ui_got_it": MessageLookupByLibrary.simpleMessage("Selge"),
      "ui_check_in_thanks":
          MessageLookupByLibrary.simpleMessage("Aitäh. Loeme iga vastust."),
      "ui_check_in_title": MessageLookupByLibrary.simpleMessage(
          "Kuidas Kyron sulle seni meeldib?"),
      "ui_check_in_detail": MessageLookupByLibrary.simpleMessage(
          "Sinu testi \$day. päev. Ühest puudutusest piisab."),
      "ui_check_in_hint": MessageLookupByLibrary.simpleMessage(
          "Midagi, mida peaksime parandama või lisama? (valikuline)"),
      "ui_send": MessageLookupByLibrary.simpleMessage("Saada"),
      "ui_not_now": MessageLookupByLibrary.simpleMessage("Mitte praegu"),
      "ui_back_again_to_leave": MessageLookupByLibrary.simpleMessage(
          "Kyronist lahkumiseks vajuta uuesti tagasi"),
      "ui_confirm_its_you_title":
          MessageLookupByLibrary.simpleMessage("Kinnita, et see oled sina"),
      "ui_confirm_its_you_password": MessageLookupByLibrary.simpleMessage(
          "Konto kustutamiseks sisesta oma parool."),
      "ui_confirm_its_you_google": MessageLookupByLibrary.simpleMessage(
          "Konto kustutamiseks logi uuesti Google'iga sisse."),
      "ui_confirm_its_you_failed": MessageLookupByLibrary.simpleMessage(
          "See ei õnnestunud. Kontrolli ja proovi uuesti."),
      "ui_browser_leave_title": MessageLookupByLibrary.simpleMessage(
          "See leht tahab avada teise rakenduse"),
      "ui_browser_leave_detail": MessageLookupByLibrary.simpleMessage(
          "See palub avada {scheme}-lingi."),
      "ui_about_build": MessageLookupByLibrary.simpleMessage("Järk"),
      "ui_about_cache_size": MessageLookupByLibrary.simpleMessage(
          "Vahemälus {size} pilte ja faile"),
      "ui_about_freed":
          MessageLookupByLibrary.simpleMessage("Vabastati {size}"),
      "ui_about_measuring": MessageLookupByLibrary.simpleMessage("Mõõdan…"),
      "ui_about_nothing_to_clear":
          MessageLookupByLibrary.simpleMessage("Pole midagi tühjendada"),
      "ui_about_storage": MessageLookupByLibrary.simpleMessage("Salvestusruum"),
      "ui_about_version":
          MessageLookupByLibrary.simpleMessage("Versioon {version}"),
      "ui_blocked_tab": MessageLookupByLibrary.simpleMessage("Blokeeritud"),
      "ui_composer_posting_as_you":
          MessageLookupByLibrary.simpleMessage("Postitad enda nimel"),
      "ui_composer_uploads_failed": MessageLookupByLibrary.simpleMessage(
          "Neid manuseid ei laaditud üles. Puuduta ühte, et uuesti proovida, või eemalda see."),
      "ui_email_change_failed": MessageLookupByLibrary.simpleMessage(
          "E-posti aadressi ei saanud muuta. Proovi uuesti."),
      "ui_email_changes_after_link": MessageLookupByLibrary.simpleMessage(
          "Aadress muutub, kui avad meie saadetud lingi."),
      "ui_email_check_link": MessageLookupByLibrary.simpleMessage(
          "Otsi kinnituslinki aadressilt {email}."),
      "ui_email_enter":
          MessageLookupByLibrary.simpleMessage("Sisesta e-posti aadress."),
      "ui_email_invalid": MessageLookupByLibrary.simpleMessage(
          "See ei näe välja nagu e-posti aadress."),
      "ui_email_same": MessageLookupByLibrary.simpleMessage(
          "See on juba sinu e-posti aadress."),
      "ui_feedback_bug_hint": MessageLookupByLibrary.simpleMessage(
          "Mida sa tegid, mida ootasid ja mis selle asemel juhtus."),
      "ui_feedback_idea_example": MessageLookupByLibrary.simpleMessage(
          "Luba mul postitus profiilile kinnitada"),
      "ui_feedback_idea_hint": MessageLookupByLibrary.simpleMessage(
          "Mida sa sooviksid ja mida see sul teha võimaldaks."),
      "ui_feedback_idea_label":
          MessageLookupByLibrary.simpleMessage("Mis aitaks"),
      "ui_feedback_kind_bug": MessageLookupByLibrary.simpleMessage("Probleem"),
      "ui_feedback_kind_idea": MessageLookupByLibrary.simpleMessage("Idee"),
      "ui_feedback_kind_question":
          MessageLookupByLibrary.simpleMessage("Küsimus"),
      "ui_feedback_privacy": MessageLookupByLibrary.simpleMessage(
          "Seda loeb ainult Kyroni meeskond. See saadetakse koos sinu kontoga, et saaksime e-postiga vastata, ja koos kasutatava rakenduse versiooniga. Konto kustutamisel kustub ka see."),
      "ui_feedback_question_example":
          MessageLookupByLibrary.simpleMessage("Kuidas sõna vaigistada?"),
      "ui_feedback_question_hint": MessageLookupByLibrary.simpleMessage(
          "Mida sa teha püüad ja kus jäid kinni."),
      "ui_feedback_question_label":
          MessageLookupByLibrary.simpleMessage("Sinu küsimus"),
      "ui_feedback_unreachable": MessageLookupByLibrary.simpleMessage(
          "Kyroniga ei saanud ühendust. Kontrolli ühendust ja proovi uuesti. Midagi pole veel kirjutatud, seega midagi ei läinud kaduma."),
      "ui_log_clear": MessageLookupByLibrary.simpleMessage("Tühjenda"),
      "ui_log_empty_detail": MessageLookupByLibrary.simpleMessage(
          "Siin kuvatakse ebaõnnestunud päringud ja muud olulised sündmused."),
      "ui_muted_tab": MessageLookupByLibrary.simpleMessage("Vaigistatud"),
      "ui_muted_words_empty": MessageLookupByLibrary.simpleMessage(
          "Lisa ülal sõna või silt. Seda sisaldavad postitused jäävad sinu voost välja."),
      "ui_muted_words_intro": MessageLookupByLibrary.simpleMessage(
          "Postitused, mis sisaldavad midagi neist, jäävad sinu voost välja. Suur- ja väiketähtedel pole vahet ning sõna sobib ka pikemate sõnade sees, nii et „spoiler” püüab ka „spoilers”."),
      "ui_nobody_blocked":
          MessageLookupByLibrary.simpleMessage("Keegi pole blokeeritud"),
      "ui_nobody_blocked_detail": MessageLookupByLibrary.simpleMessage(
          "Blokeerimine peidab teid teineteise eest mõlemas suunas. Blokeeri kedagi tema profiili menüüst."),
      "ui_nobody_muted":
          MessageLookupByLibrary.simpleMessage("Keegi pole vaigistatud"),
      "ui_nobody_muted_detail": MessageLookupByLibrary.simpleMessage(
          "Konto vaigistamine peidab selle postitused talle teada andmata. Vaigista kedagi tema profiili või postituse menüüst."),
      "ui_password": MessageLookupByLibrary.simpleMessage("Parool"),
      "ui_password_mismatch":
          MessageLookupByLibrary.simpleMessage("Need ei ühti."),
      "ui_password_other_devices": MessageLookupByLibrary.simpleMessage(
          "Sellel seadmel jääd sisse logituks. Teised seadmed logitakse välja."),
      "ui_password_too_short":
          MessageLookupByLibrary.simpleMessage("Kasuta vähemalt 8 märki."),
      "ui_password_update_failed": MessageLookupByLibrary.simpleMessage(
          "Parooli ei saanud uuendada. Proovi uuesti."),
      "ui_password_updated":
          MessageLookupByLibrary.simpleMessage("Parool on uuendatud."),
      "ui_profile_did_copied":
          MessageLookupByLibrary.simpleMessage("DID kopeeritud"),
      "ui_profile_empty_likes": MessageLookupByLibrary.simpleMessage(
          "Postitused, mis sulle meeldivad, hoitakse siin ainult sinu jaoks."),
      "ui_profile_empty_media_mine": MessageLookupByLibrary.simpleMessage(
          "Sa pole veel fotosid ega klippe postitanud."),
      "ui_profile_empty_media_other": MessageLookupByLibrary.simpleMessage(
          "{name} pole veel fotosid ega klippe postitanud."),
      "ui_profile_empty_posts_mine": MessageLookupByLibrary.simpleMessage(
          "Kõik, mida postitad, kuvatakse siin."),
      "ui_profile_empty_posts_other": MessageLookupByLibrary.simpleMessage(
          "{name} pole veel midagi postitanud."),
      "ui_profile_load_failed_mine": MessageLookupByLibrary.simpleMessage(
          "Sinu profiili ei saanud laadida"),
      "ui_profile_load_failed_other": MessageLookupByLibrary.simpleMessage(
          "Kontot @{handle} ei saanud laadida"),
      "ui_pw_rule_length":
          MessageLookupByLibrary.simpleMessage("Vähemalt 8 märki"),
      "ui_pw_rule_lower":
          MessageLookupByLibrary.simpleMessage("Väiketäht (a–z)"),
      "ui_pw_rule_number":
          MessageLookupByLibrary.simpleMessage("Vähemalt üks number"),
      "ui_pw_rule_symbol":
          MessageLookupByLibrary.simpleMessage("Sümbol (!@#…)"),
      "ui_pw_rule_upper":
          MessageLookupByLibrary.simpleMessage("Suurtäht (A–Z)"),
      "ui_report_entries": MessageLookupByLibrary.simpleMessage(
          "{count} hiljutist kirjet. Vaata need enne saatmist üle jaotises Teave › Süsteemilogi."),
      "ui_report_privacy": MessageLookupByLibrary.simpleMessage(
          "Seda loeb ainult Kyroni meeskond. See saadetakse koos sinu kontoga, et saaksime ühendust võtta. Kui tahad näha, mis täpselt kaasa läheb, loe enne logi jaotises Teave › Süsteemilogi."),
      "ui_report_sent":
          MessageLookupByLibrary.simpleMessage("Saadetud, aitäh."),
      "ui_report_sent_number": MessageLookupByLibrary.simpleMessage(
          "Saadetud, aitäh. See on teade #{number}."),
      "ui_report_what_went_wrong":
          MessageLookupByLibrary.simpleMessage("Mis läks valesti?"),
      "ui_settings_about_help": MessageLookupByLibrary.simpleMessage(
          "Versioon, reeglid, olek ja süsteemilogi"),
      "ui_settings_autoplay_help": MessageLookupByLibrary.simpleMessage(
          "Ära lase videotel kerimise ajal ise mängida"),
      "ui_settings_did_help": MessageLookupByLibrary.simpleMessage(
          "Sinu detsentraliseeritud identifikaator"),
      "ui_settings_moderation":
          MessageLookupByLibrary.simpleMessage("Modereerimine"),
      "ui_settings_moderation_help": MessageLookupByLibrary.simpleMessage(
          "Ülevaatust ootavad teated ja kaebused"),
      "ui_settings_muted_words_help": MessageLookupByLibrary.simpleMessage(
          "Hoia seda sisaldavad postitused voost eemal"),
      "ui_settings_not_signed_in":
          MessageLookupByLibrary.simpleMessage("Pole sisse logitud"),
      "ui_settings_notifications_help":
          MessageLookupByLibrary.simpleMessage("Märguannete eelistused"),
      "ui_settings_privacy_safety":
          MessageLookupByLibrary.simpleMessage("Privaatsus ja turvalisus"),
      "ui_settings_standing_help": MessageLookupByLibrary.simpleMessage(
          "Otsused sinu konto kohta ja kaebused"),
      "ui_settings_text_size_help":
          MessageLookupByLibrary.simpleMessage("Muuda teksti suurust"),
      "ui_settings_your_account":
          MessageLookupByLibrary.simpleMessage("Sinu konto"),
      "ui_soon_lens_detail": MessageLookupByLibrary.simpleMessage(
          "AR-läätsede salvestamine ja avaldamine on alles valmimas. Midagi, mida jäädvustad, ei salvestataks veel, seega jääb kaamera suletuks."),
      "ui_soon_lens_heading":
          MessageLookupByLibrary.simpleMessage("Läätsed pole veel valmis"),
      "ui_soon_lens_title": MessageLookupByLibrary.simpleMessage("AR-lääts"),
      "ui_soon_live_detail": MessageLookupByLibrary.simpleMessage(
          "Otse-eetriks on vaja meediaserverit, mida Kyron veel ei käita. Kui alustaksid ülekannet praegu, oleksid ruumis, kuhu keegi ei pääse. Häälpostituse salvestamine töötab juba täna."),
      "ui_soon_live_heading":
          MessageLookupByLibrary.simpleMessage("Otse-eeter pole veel valmis"),
      "ui_soon_live_title":
          MessageLookupByLibrary.simpleMessage("Mine otse-eetrisse"),
      "ui_soon_poll_detail": MessageLookupByLibrary.simpleMessage(
          "Küsitlused vajavad kohta, kus valikuid hoida ja hääli lugeda. Seda veel pole, seega kaotaks täna postitatud küsitlus kõik vastused."),
      "ui_soon_poll_heading":
          MessageLookupByLibrary.simpleMessage("Küsitlused pole veel valmis"),
      "ui_soon_poll_title": MessageLookupByLibrary.simpleMessage("Küsitlus"),
      "ui_soon_write_instead": MessageLookupByLibrary.simpleMessage(
          "Kirjuta selle asemel tekstipostitus"),
      "ui_status_check_again":
          MessageLookupByLibrary.simpleMessage("Kontrolli uuesti"),
      "ui_status_detail": MessageLookupByLibrary.simpleMessage("Üksikasi"),
      "ui_status_mirror": MessageLookupByLibrary.simpleMessage("Peegeltabelid"),
      "ui_status_not_right": MessageLookupByLibrary.simpleMessage(
          "Kyron vastas, aga midagi on valesti."),
      "ui_status_round_trip":
          MessageLookupByLibrary.simpleMessage("Edasi-tagasi aeg"),
      "ui_support_ask": MessageLookupByLibrary.simpleMessage("Esita küsimus"),
      "ui_support_ask_detail": MessageLookupByLibrary.simpleMessage(
          "Sinu konto kohta või selle kohta, kuidas miski töötab"),
      "ui_support_by_email":
          MessageLookupByLibrary.simpleMessage("E-posti teel"),
      "ui_support_crash_detail": MessageLookupByLibrary.simpleMessage(
          "Kui Kyron jooksis kokku: saadab kaasa rakenduse logi"),
      "ui_support_in_app": MessageLookupByLibrary.simpleMessage("Rakenduses"),
      "ui_support_intro": MessageLookupByLibrary.simpleMessage(
          "Kirjuta siit Kyroni meeskonnale. See jõuab meieni privaatselt koos sinu kontoga ja me vastame selle e-posti aadressile."),
      "ui_support_no_mail": MessageLookupByLibrary.simpleMessage(
          "Ühtki meilirakendust ei avatud. {address} on kopeeritud."),
      "ui_support_privacy":
          MessageLookupByLibrary.simpleMessage("Privaatsus ja sinu andmed"),
      "ui_support_report":
          MessageLookupByLibrary.simpleMessage("Teata probleemist"),
      "ui_support_report_detail": MessageLookupByLibrary.simpleMessage(
          "Midagi on katki või ei tööta nii, nagu peaks"),
      "ui_support_report_hint": MessageLookupByLibrary.simpleMessage(
          "Postitusest või kontost teatamiseks kasuta selle menüüd: nii teame täpselt, millist sa mõtled."),
      "ui_support_safety":
          MessageLookupByLibrary.simpleMessage("Turvalisus ja väärkasutus"),
      "ui_support_status_detail": MessageLookupByLibrary.simpleMessage(
          "Kas Kyron on maas kõigi jaoks või ainult sinu jaoks"),
      "ui_text_size_large": MessageLookupByLibrary.simpleMessage("Suur"),
      "ui_text_size_larger": MessageLookupByLibrary.simpleMessage("Suurem"),
      "ui_text_size_medium": MessageLookupByLibrary.simpleMessage("Keskmine"),
      "ui_text_size_preview": MessageLookupByLibrary.simpleMessage(
          "Kyron on koht, kus öelda midagi lugemist väärt."),
      "ui_text_size_small": MessageLookupByLibrary.simpleMessage("Väike"),
      "ui_theme_dark_detail":
          MessageLookupByLibrary.simpleMessage("Alati tume"),
      "ui_theme_dim": MessageLookupByLibrary.simpleMessage("Hämar"),
      "ui_theme_dim_detail": MessageLookupByLibrary.simpleMessage(
          "Pehmem tume, musta asemel sinakashall"),
      "ui_theme_light_detail":
          MessageLookupByLibrary.simpleMessage("Alati hele"),
      "ui_theme_system_detail": MessageLookupByLibrary.simpleMessage(
          "Järgi telefoni heleda või tumeda režiimi seadet"),
      "ui_unblock": MessageLookupByLibrary.simpleMessage("Tühista blokeering"),
      "ui_unmute": MessageLookupByLibrary.simpleMessage("Tühista vaigistus"),
      "ui_verify_about": MessageLookupByLibrary.simpleMessage("Kes sa oled"),
      "ui_verify_about_help": MessageLookupByLibrary.simpleMessage(
          "Oma sõnadega: mida ülevaataja peaks teadma."),
      "ui_verify_about_hint": MessageLookupByLibrary.simpleMessage(
          "Kirjutan siin ja oma lehel lindudest."),
      "ui_verify_add_link":
          MessageLookupByLibrary.simpleMessage("Lisa veel üks link"),
      "ui_verify_again": MessageLookupByLibrary.simpleMessage(
          "Saad uuesti küsida alates {date}."),
      "ui_verify_ask": MessageLookupByLibrary.simpleMessage("Taotle kinnitust"),
      "ui_verify_before":
          MessageLookupByLibrary.simpleMessage("Enne taotlemist"),
      "ui_verify_cat_creator": MessageLookupByLibrary.simpleMessage("Looja"),
      "ui_verify_cat_journalist":
          MessageLookupByLibrary.simpleMessage("Ajakirjanik"),
      "ui_verify_cat_org":
          MessageLookupByLibrary.simpleMessage("Organisatsioon või bränd"),
      "ui_verify_cat_other":
          MessageLookupByLibrary.simpleMessage("Midagi muud"),
      "ui_verify_cat_public":
          MessageLookupByLibrary.simpleMessage("Avaliku elu tegelane"),
      "ui_verify_denied": MessageLookupByLibrary.simpleMessage(
          "Taotlust {number} ei kinnitatud"),
      "ui_verify_done":
          MessageLookupByLibrary.simpleMessage("Sa oled kinnitatud"),
      "ui_verify_edit_profile":
          MessageLookupByLibrary.simpleMessage("Muuda profiili"),
      "ui_verify_email_enter_code":
          MessageLookupByLibrary.simpleMessage("Sisesta 6-kohaline kood"),
      "ui_verify_email_resend_in": MessageLookupByLibrary.simpleMessage(
          "Saada kood uuesti {seconds} sekundi pärast"),
      "ui_verify_email_sent_to": MessageLookupByLibrary.simpleMessage(
          "Saatsime selle aadressile {email}"),
      "ui_verify_email_verify": MessageLookupByLibrary.simpleMessage("Kinnita"),
      "ui_verify_hero":
          MessageLookupByLibrary.simpleMessage("Saa Kyronis kinnitatud"),
      "ui_verify_hero_1": MessageLookupByLibrary.simpleMessage("Saa"),
      "ui_verify_hero_2": MessageLookupByLibrary.simpleMessage("kinnitatud"),
      "ui_verify_hero_3": MessageLookupByLibrary.simpleMessage("Kyronis."),
      "ui_verify_intro": MessageLookupByLibrary.simpleMessage(
          "Märk näitab, et keegi Kyroni meeskonnast kontrollis, et see konto on see, kes ta väidab end olevat. See ei anna lisanähtavust ega ole müügiks."),
      "ui_verify_keeps": MessageLookupByLibrary.simpleMessage(
          "Märk püsib seni, kuni püsib sinu nimi. Kui muudad nime, kaob märk, kuni keegi uue üle kontrollib."),
      "ui_verify_link_first":
          MessageLookupByLibrary.simpleMessage("Kust saame kontrollida"),
      "ui_verify_link_more":
          MessageLookupByLibrary.simpleMessage("Veel üks link"),
      "ui_verify_links_help": MessageLookupByLibrary.simpleMessage(
          "Leht või muu profiil, mis ütleb, et see Kyroni konto on sinu: pane sinna oma Kyroni nimi või link profiilile. Kyron ei küsi kunagi isikut tõendavaid dokumente."),
      "ui_verify_load_failed":
          MessageLookupByLibrary.simpleMessage("Sinu olekut ei saanud laadida"),
      "ui_verify_need_ticks": MessageLookupByLibrary.simpleMessage(
          "Enne taotlemist peab kõik ülal olema märgitud."),
      "ui_verify_req_age": MessageLookupByLibrary.simpleMessage(
          "Vähemalt {days} päeva vanune konto"),
      "ui_verify_req_bio": MessageLookupByLibrary.simpleMessage(
          "Tutvustus, mis ütleb, kes sa oled"),
      "ui_verify_req_name":
          MessageLookupByLibrary.simpleMessage("Sinu nimi profiilil"),
      "ui_verify_req_photo":
          MessageLookupByLibrary.simpleMessage("Profiilifoto"),
      "ui_verify_req_standing": MessageLookupByLibrary.simpleMessage(
          "Viimase {days} päeva jooksul pole sinu kohta midagi kirjas"),
      "ui_verify_sent": MessageLookupByLibrary.simpleMessage(
          "Saadetud. Inimene vaatab selle üle."),
      "ui_verify_since": MessageLookupByLibrary.simpleMessage("Alates {date}."),
      "ui_verify_step_ask": MessageLookupByLibrary.simpleMessage("Taotle"),
      "ui_verify_step_ask_detail": MessageLookupByLibrary.simpleMessage(
          "Kes sa oled, ja link,\nmis seda tõendab"),
      "ui_verify_step_badge": MessageLookupByLibrary.simpleMessage("Märk"),
      "ui_verify_step_badge_detail": MessageLookupByLibrary.simpleMessage(
          "Sinu nime kõrval,\nkõikjal, kus see näha on"),
      "ui_verify_step_check":
          MessageLookupByLibrary.simpleMessage("Inimene\nkontrollib"),
      "ui_verify_step_check_detail": MessageLookupByLibrary.simpleMessage(
          "Keegi meeskonnast\navab sinu lingid"),
      "ui_verify_title": MessageLookupByLibrary.simpleMessage("Kinnitamine"),
      "ui_verify_waiting": MessageLookupByLibrary.simpleMessage(
          "Taotlus {number} on inimese käes"),
      "ui_verify_waiting_detail": MessageLookupByLibrary.simpleMessage(
          "Saadetud {date} kategoorias {category}. Saad märguande, kui otsus on tehtud."),
      "ui_verify_withdraw":
          MessageLookupByLibrary.simpleMessage("Võta taotlus tagasi"),
      "ui_verify_withdrawn":
          MessageLookupByLibrary.simpleMessage("Taotlus võeti tagasi."),
      "ui_voice_finish_failed": MessageLookupByLibrary.simpleMessage(
          "Salvestist ei saanud lõpetada: {error}"),
      "ui_voice_limit":
          MessageLookupByLibrary.simpleMessage("Kuni kümme minutit."),
      "ui_voice_listening": MessageLookupByLibrary.simpleMessage("Kuulan…"),
      "ui_voice_no_mic": MessageLookupByLibrary.simpleMessage(
          "Kyron vajab salvestamiseks mikrofoni luba. Saad selle anda seadme seadetes."),
      "ui_voice_start_failed": MessageLookupByLibrary.simpleMessage(
          "Salvestamist ei saanud alustada: {error}"),
      "ui_2fa_title":
          MessageLookupByLibrary.simpleMessage("Kaheastmeline sisselogimine"),
      "ui_2fa_help": MessageLookupByLibrary.simpleMessage(
          "Autentimisrakenduse kood meeskonna tööriistade jaoks"),
      "ui_2fa_intro": MessageLookupByLibrary.simpleMessage(
          "Meeskonna tööriistad küsivad lisaks sisselogimisele koodi autentimisrakendusest, et ainult varastatud parooliga neid kasutada ei saaks."),
      "ui_2fa_on": MessageLookupByLibrary.simpleMessage(
          "Kaheastmeline sisselogimine on sees."),
      "ui_2fa_remove": MessageLookupByLibrary.simpleMessage("Eemalda"),
      "ui_2fa_set_up": MessageLookupByLibrary.simpleMessage("Seadista"),
      "ui_2fa_scan": MessageLookupByLibrary.simpleMessage(
          "Skanni see oma autentimisrakendusega või sisesta allolev võti. Lisa see võimaluse korral kahte rakendusse: ainsa kaotamisel tuleb paluda toel see eemaldada."),
      "ui_2fa_key": MessageLookupByLibrary.simpleMessage("Seadistusvõti"),
      "ui_2fa_copied":
          MessageLookupByLibrary.simpleMessage("Seadistusvõti kopeeritud"),
      "ui_2fa_confirm": MessageLookupByLibrary.simpleMessage("Kinnita"),
      "ui_2fa_failed": MessageLookupByLibrary.simpleMessage(
          "Seadistamist ei õnnestunud alustada. Proovi uuesti."),
      "ui_2fa_wrong": MessageLookupByLibrary.simpleMessage(
          "See kood ei toiminud. Kontrolli telefoni kellaaega ja proovi uuesti."),
      "ui_2fa_code": MessageLookupByLibrary.simpleMessage("6-kohaline kood"),
      "ui_2fa_enter": MessageLookupByLibrary.simpleMessage(
          "Sisesta kood oma autentimisrakendusest"),
      "ui_2fa_verify": MessageLookupByLibrary.simpleMessage("Kontrolli"),
      "ui_password_breached": MessageLookupByLibrary.simpleMessage(
          "See parool on ilmunud andmeleketes, seega on see üks esimesi, mida ründajad proovivad. Vali mõni muu."),
      "ui_wallet_title": MessageLookupByLibrary.simpleMessage("Rahakott"),
      "ui_wallet_spendable":
          MessageLookupByLibrary.simpleMessage("Kasutatavad mündid"),
      "ui_wallet_received":
          MessageLookupByLibrary.simpleMessage("Kingitustest teenitud summa"),
      "ui_wallet_qualifying": MessageLookupByLibrary.simpleMessage(
          "Tingimustele vastavatest kingitustest enne väljamakse kontrolli"),
      "ui_wallet_available_earnings": MessageLookupByLibrary.simpleMessage(
          "Saadaval pärast väljamakse kinnipidamisi ja reserveeringuid"),
    };

final messageLookup = MessageLookup();
