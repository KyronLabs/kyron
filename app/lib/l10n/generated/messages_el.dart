import 'package:intl/message_lookup_by_library.dart';

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'el';

  Map<String, dynamic> get messages => _notInlinedMessages(_notInlinedMessages);
}

Map<String, dynamic> _notInlinedMessages(_) => <String, dynamic>{
      "aWordPhraseOrTag": MessageLookupByLibrary.simpleMessage(
        "Μια λέξη, φράση ή #tag",
      ),
      "about": MessageLookupByLibrary.simpleMessage("Σχετικά"),
      "addAnAnswer":
          MessageLookupByLibrary.simpleMessage("Προσθέστε μια απάντηση"),
      "addMoreLanguages": MessageLookupByLibrary.simpleMessage(
        "Προσθέστε περισσότερες γλώσσες…",
      ),
      "agreeAndContinue": MessageLookupByLibrary.simpleMessage(
        "Συμφωνώ και συνεχίζω",
      ),
      "alreadyOnKyron": MessageLookupByLibrary.simpleMessage(
        "Έχετε ήδη λογαριασμό στο Kyron;",
      ),
      "analytics_comments": MessageLookupByLibrary.simpleMessage("Σχόλια"),
      "analytics_distinct_people_not_opens":
          MessageLookupByLibrary.simpleMessage(
        "Διαφορετικά άτομα, όχι ανοίγματα",
      ),
      "analytics_engagement":
          MessageLookupByLibrary.simpleMessage("Αλληλεπίδραση"),
      "analytics_likes": MessageLookupByLibrary.simpleMessage("Μου αρέσουν"),
      "analytics_no_viewers_yet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν θεατές ακόμη",
      ),
      "analytics_nobody_opened_post": MessageLookupByLibrary.simpleMessage(
        "Κανείς δεν έχει ανοίξει αυτή τη δημοσίευση ακόμα.",
      ),
      "analytics_posted": MessageLookupByLibrary.simpleMessage("Δημοσιεύτηκε"),
      "analytics_saves": MessageLookupByLibrary.simpleMessage("Αποθηκεύσεις"),
      "analytics_viewers": MessageLookupByLibrary.simpleMessage("Θεατές"),
      "analytics_viewers_per_day": MessageLookupByLibrary.simpleMessage(
        "ΘΕΑΤΕΣ ΑΝΑ ΗΜΕΡΑ",
      ),
      "and": MessageLookupByLibrary.simpleMessage("και"),
      "answerNumber": (Object a0) => "Απάντηση ${a0}",
      "arLens": MessageLookupByLibrary.simpleMessage("Φακός AR"),
      "attachSystemLog": MessageLookupByLibrary.simpleMessage(
        "Επισύναψη αρχείου καταγραφής συστήματος",
      ),
      "audit_about_screen_12_mb_e39721d6": MessageLookupByLibrary.simpleMessage(
        "12 MB",
      ),
      "audit_about_subscreens_round_trip_64776b4c":
          MessageLookupByLibrary.simpleMessage("Διαδρομή με επιστροφή"),
      "audit_about_subscreens_support_kyron_so_a3a84d0f":
          MessageLookupByLibrary.simpleMessage("support@kyron.so"),
      "audit_about_subscreens_token_verification_7934e1f2":
          MessageLookupByLibrary.simpleMessage("ΕΠΑΛΗΘΕΥΣΗ TOKEN"),
      "audit_ar_lens_screen_try_again_cdec8872":
          MessageLookupByLibrary.simpleMessage("Δοκιμάστε ξανά"),
      "audit_browser_engine_window_stop_39c04883":
          MessageLookupByLibrary.simpleMessage("window.stop();"),
      "audit_browser_sheet_try_again_44bc94ba":
          MessageLookupByLibrary.simpleMessage("Δοκιμάστε ξανά"),
      "audit_coming_soon_screen_starting_a_broadcast_now_would_put_you_in_ca771e8b":
          MessageLookupByLibrary.simpleMessage(
        "Το να ξεκινήσετε τώρα μια μετάδοση θα σας έβαζε σε ένα δωμάτιο που κανείς δεν θα μπορούσε",
      ),
      "audit_communities_screen_start_a_community_06c8ec4f":
          MessageLookupByLibrary.simpleMessage("Δημιουργήστε μια κοινότητα"),
      "audit_communities_screen_what_is_it_for_optional_e7e82092":
          MessageLookupByLibrary.simpleMessage(
              "Για τι προορίζεται; (προαιρετικό)"),
      "audit_community_manage_screen_back_in_e495a750":
          MessageLookupByLibrary.simpleMessage("πίσω."),
      "audit_community_manage_screen_back_in_from_this_list_9496a4fd":
          MessageLookupByLibrary.simpleMessage("πίσω από αυτή τη λίστα."),
      "audit_community_manage_screen_closing_it_f490fb09":
          MessageLookupByLibrary.simpleMessage("Κλείνοντάς την"),
      "audit_community_screen_join_first_7798cafc":
          MessageLookupByLibrary.simpleMessage("συμμετάσχετε πρώτα"),
      "audit_composer_screen_coming_soon_431fd23d":
          MessageLookupByLibrary.simpleMessage("έρχεται σύντομα"),
      "audit_composer_screen_posting_as_you_45d69932":
          MessageLookupByLibrary.simpleMessage("Δημοσίευση ως εσάς"),
      "audit_create_fab_post_in_this_community_0a42daf2":
          MessageLookupByLibrary.simpleMessage(
              "Δημοσιεύστε σε αυτή την κοινότητα"),
      "audit_drafts_screen_just_now_17a8d48a":
          MessageLookupByLibrary.simpleMessage(
        "Μόλις τώρα",
      ),
      "audit_empty_state_try_again_80ef48cd":
          MessageLookupByLibrary.simpleMessage(
        "Δοκιμάστε ξανά",
      ),
      "audit_explore_screen_topic_1_83830b41":
          MessageLookupByLibrary.simpleMessage(
        "Θέμα 1",
      ),
      "audit_feed_canvas_for_you_aa3c510d":
          MessageLookupByLibrary.simpleMessage(
        "Για εσάς",
      ),
      "audit_forgot_password_screen_has_anything_65044193":
          MessageLookupByLibrary.simpleMessage("έχει οτιδήποτε."),
      "audit_forgot_password_screen_its_way_to_it_now_271a6cea":
          MessageLookupByLibrary.simpleMessage(
              "είναι καθ' οδόν προς αυτό τώρα."),
      "audit_google_button_not_bbd76526": MessageLookupByLibrary.simpleMessage(
        ", όχι",
      ),
      "audit_inline_video_am_i_moving_4618f78c":
          MessageLookupByLibrary.simpleMessage("Κουνιέμαι;"),
      "audit_inline_video_turn_sound_off_97714bbc":
          MessageLookupByLibrary.simpleMessage("Απενεργοποίηση ήχου"),
      "audit_inline_video_turn_sound_on_83671c54":
          MessageLookupByLibrary.simpleMessage("Ενεργοποίηση ήχου"),
      "audit_interest_tabs_for_you_7ef9e823":
          MessageLookupByLibrary.simpleMessage(
        "Για εσάς",
      ),
      "audit_interest_tabs_your_tabs_c3ba148f":
          MessageLookupByLibrary.simpleMessage("Οι καρτέλες σας"),
      "audit_media_tray_alt_784030d4":
          MessageLookupByLibrary.simpleMessage("+ ALT"),
      "audit_mention_picker_sheet_try_again_fd5d5dd7":
          MessageLookupByLibrary.simpleMessage("Δοκιμάστε ξανά"),
      "audit_password_requirements_symbol_322aed1e":
          MessageLookupByLibrary.simpleMessage("Σύμβολο (!@#…)"),
      "audit_post_analytics_screen_viewers_per_day_5d881f10":
          MessageLookupByLibrary.simpleMessage("ΘΕΑΤΕΣ ΑΝΑ ΗΜΕΡΑ"),
      "audit_post_detail_screen_sublist_1_join_b0a5d508":
          MessageLookupByLibrary.simpleMessage(").sublist(1).join(\", "),
      "audit_post_list_view_could_not_load_4dd86c79":
          MessageLookupByLibrary.simpleMessage("δεν ήταν δυνατή η φόρτωση"),
      "audit_post_options_sheet_this_post_99bfa981":
          MessageLookupByLibrary.simpleMessage("αυτή η δημοσίευση"),
      "audit_post_text_a_b_780da9a1":
          MessageLookupByLibrary.simpleMessage("a#b"),
      "audit_report_screen_anything_to_add_optional_f0051fa4":
          MessageLookupByLibrary.simpleMessage(
              "Κάτι να προσθέσετε; (προαιρετικό)"),
      "audit_report_screen_this_post_820d9740":
          MessageLookupByLibrary.simpleMessage("αυτή τη δημοσίευση"),
      "audit_search_filter_sheet_from_an_account_f6a22687":
          MessageLookupByLibrary.simpleMessage("Από έναν λογαριασμό"),
      "audit_settings_screen_did_plc_abc_825b4f49":
          MessageLookupByLibrary.simpleMessage("did:plc:abc…"),
      "audit_settings_screen_log_out_0b39bfb2":
          MessageLookupByLibrary.simpleMessage("Αποσύνδεση"),
      "audit_settings_screen_your_account_bcdf27af":
          MessageLookupByLibrary.simpleMessage("Ο λογαριασμός σας"),
      "audit_settings_subscreens_confirm_password_f0e1f449":
          MessageLookupByLibrary.simpleMessage("Επιβεβαίωση κωδικού"),
      "audit_settings_subscreens_not_now_e1657fa9":
          MessageLookupByLibrary.simpleMessage("όχι τώρα"),
      "audit_skeleton_loading_18e82bcc": MessageLookupByLibrary.simpleMessage(
        "Φόρτωση…",
      ),
      "audit_sliding_drawer_content_kyron_v1_0_0_d696e73a":
          MessageLookupByLibrary.simpleMessage("Kyron v1.0.0"),
      "audit_story_pill_posting_bb613f87": MessageLookupByLibrary.simpleMessage(
        "Δημοσιεύεται…",
      ),
      "audit_story_viewer_3h_ago_174dc80d":
          MessageLookupByLibrary.simpleMessage(
        "πριν 3 ώρες",
      ),
      "audit_story_viewer_copy_story_link_2bd1546c":
          MessageLookupByLibrary.simpleMessage("Αντιγραφή συνδέσμου ιστορίας"),
      "audit_story_viewer_your_story_b706ecb4":
          MessageLookupByLibrary.simpleMessage("Η Ιστορία σας"),
      "audit_terms_gate_your_account_your_posts_and_what_you_tap_o_b0ad78ef":
          MessageLookupByLibrary.simpleMessage(
        "Ο λογαριασμός σας, οι αναρτήσεις σας και ό,τι πατάτε ώστε",
      ),
      "audit_topic_picker_add_a_topic_25baaf8a":
          MessageLookupByLibrary.simpleMessage("Προσθέστε ένα θέμα"),
      "audit_url_preview_its_own_8b362f95":
          MessageLookupByLibrary.simpleMessage(
        "το δικό του.",
      ),
      "authorBlocked": (Object a0) => "${a0} αποκλείστηκε",
      "authorPostsHidden": (Object a0) =>
          "Δεν θα βλέπετε δημοσιεύσεις από ${a0}",
      "block": MessageLookupByLibrary.simpleMessage("Αποκλεισμός"),
      "blockAuthor": (Object a0) => "Να αποκλειστεί ο/η ${a0}?",
      "buildDetailsCopied": MessageLookupByLibrary.simpleMessage(
        "Λεπτομέρειες build αντιγράφηκαν",
      ),
      "bullet": MessageLookupByLibrary.simpleMessage("•"),
      "byContinuingAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "Συνεχίζοντας, συμφωνείτε με τους",
      ),
      "byContinuingAgreeTermsPrivacy": MessageLookupByLibrary.simpleMessage(
        "Συνεχίζοντας, συμφωνείτε με τους Όρους και την Πολιτική Απορρήτου μας",
      ),
      "bySigningUpAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "Με την εγγραφή συμφωνείτε με τους",
      ),
      "cancel": MessageLookupByLibrary.simpleMessage("Ακύρωση"),
      "change": MessageLookupByLibrary.simpleMessage("Αλλαγή"),
      "changeEmail": MessageLookupByLibrary.simpleMessage("Αλλαγή email"),
      "checkEmailConfirm": MessageLookupByLibrary.simpleMessage(
        "Ελέγξτε το email σας για να επιβεβαιώσετε το λογαριασμό σας.",
      ),
      "checkKyronReachable": MessageLookupByLibrary.simpleMessage(
        "Ελέγξτε αν το Kyron είναι προσβάσιμο",
      ),
      "clear": MessageLookupByLibrary.simpleMessage("Καθαρισμός"),
      "close": MessageLookupByLibrary.simpleMessage("Κλείσιμο"),
      "closeCommunity": (Object a0) => "Κλείσιμο της κοινότητας ${a0}?",
      "closeIt": MessageLookupByLibrary.simpleMessage("Κλείστε το"),
      "closeThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Κλείστε αυτήν την κοινότητα",
      ),
      "communities": MessageLookupByLibrary.simpleMessage("Κοινότητες"),
      "communitiesEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "Βρείτε μία στην Ανακάλυψη ή ξεκινήστε τη δική σας.",
      ),
      "composer_placeholder_hot_take": MessageLookupByLibrary.simpleMessage(
        "Γράψτε μια καυτή άποψη (ή μια χλιαρή)",
      ),
      "composer_placeholder_rattling": MessageLookupByLibrary.simpleMessage(
        "Τι στροβιλίζει στο κεφάλι σας;",
      ),
      "composer_placeholder_say": MessageLookupByLibrary.simpleMessage(
        "Πείτε κάτι που μόνο εσείς μπορείτε να πείτε…",
      ),
      "composer_placeholder_signal": MessageLookupByLibrary.simpleMessage(
        "Αυτό είναι το σήμα σας — στείλτε το",
      ),
      "composer_placeholder_think": MessageLookupByLibrary.simpleMessage(
        "Πληκτρολογήστε, μιλήστε ή σκεφτείτε δυνατά",
      ),
      "confirmPassword": MessageLookupByLibrary.simpleMessage(
        "Επιβεβαίωση κωδικού",
      ),
      "contactSupport": MessageLookupByLibrary.simpleMessage(
        "Επικοινωνία με υποστήριξη",
      ),
      "contentLanguagesNotFilteringYet": MessageLookupByLibrary.simpleMessage(
        "Οι αναρτήσεις δεν χαρακτηρίζονται ακόμη με γλώσσα, οπότε αυτό δεν φιλτράρει σήμερα το feed σας. Η επιλογή σας θα διατηρηθεί για όταν συμβεί.",
      ),
      "continueAction": MessageLookupByLibrary.simpleMessage("Συνέχεια"),
      "continueWithEmail": MessageLookupByLibrary.simpleMessage(
        "Συνέχεια με email",
      ),
      "copy": MessageLookupByLibrary.simpleMessage("Αντιγραφή"),
      "copyReportInstead": MessageLookupByLibrary.simpleMessage(
        "Αντ' αυτού, αντιγράψτε την αναφορά",
      ),
      "couldNotOpenGoogleSignIn": (Object a0) =>
          "Δεν ήταν δυνατό το άνοιγμα της σύνδεσης Google. ${a0}",
      "couldNotSignOut": (Object a0) => "Δεν ήταν δυνατή η αποσύνδεση: ${a0}",
      "couldNotTakePicture": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η λήψη αυτής της φωτογραφίας.",
      ),
      "country_helper": MessageLookupByLibrary.simpleMessage(
          "Εμφανίζεται στο προφίλ σου και κάτω από τις αναρτήσεις σου."),
      "country_no_match": MessageLookupByLibrary.simpleMessage(
          "Καμία χώρα δεν ταιριάζει με «{query}»."),
      "country_none":
          MessageLookupByLibrary.simpleMessage("Να μην εμφανίζεται χώρα"),
      "country_search": MessageLookupByLibrary.simpleMessage("Αναζήτηση χωρών"),
      "country_shown": MessageLookupByLibrary.simpleMessage(
          "Εμφανίζεται στο προφίλ σου και κάτω από τις αναρτήσεις σου. Όταν βλέπεις τις αναρτήσεις κάποιου, η χώρα σου μετράει στα Στατιστικά του, μόνο σε ομάδες πέντε ή περισσότερων και ποτέ με όνομα."),
      "country_suggested": MessageLookupByLibrary.simpleMessage(
          "Από τις ρυθμίσεις του τηλεφώνου σου"),
      "create": MessageLookupByLibrary.simpleMessage("Δημιουργία"),
      "createAccount": MessageLookupByLibrary.simpleMessage(
        "Δημιουργία λογαριασμού",
      ),
      "createYourAccount": MessageLookupByLibrary.simpleMessage(
        "Δημιουργήστε το λογαριασμό σας",
      ),
      "createYourProfile": MessageLookupByLibrary.simpleMessage(
        "Δημιουργήστε το προφίλ σας",
      ),
      "create_ar_lens": MessageLookupByLibrary.simpleMessage("Φακός AR"),
      "create_go_live":
          MessageLookupByLibrary.simpleMessage("Μετάδοση ζωντανά"),
      "create_text_post": MessageLookupByLibrary.simpleMessage(
        "Δημοσίευση κειμένου",
      ),
      "create_voice_post": MessageLookupByLibrary.simpleMessage(
        "Φωνητική δημοσίευση",
      ),
      "delete": MessageLookupByLibrary.simpleMessage("Διαγραφή"),
      "deleteThisComment": MessageLookupByLibrary.simpleMessage(
        "Να διαγραφεί αυτό το σχόλιο;",
      ),
      "deleteThisPost": MessageLookupByLibrary.simpleMessage(
        "Να διαγραφεί αυτή η δημοσίευση;",
      ),
      "describeAttachment": MessageLookupByLibrary.simpleMessage(
        "Περιγράψτε αυτό το συνημμένο",
      ),
      "description": MessageLookupByLibrary.simpleMessage("Περιγραφή"),
      "didCopied": MessageLookupByLibrary.simpleMessage(
        "Το DID αντιγράφηκε στο πρόχειρο",
      ),
      "done": MessageLookupByLibrary.simpleMessage("Ολοκληρώθηκε"),
      "draft_close_composer_detail": MessageLookupByLibrary.simpleMessage(
        "Κλείστε τον συντάκτη με κάτι γραμμένο και θα σας προταθεί ένα πρόχειρο.",
      ),
      "draft_days_ago":
          MessageLookupByLibrary.simpleMessage("{days} ημέρες πριν"),
      "draft_hours_ago":
          MessageLookupByLibrary.simpleMessage("{hours} ώρες πριν"),
      "draft_just_now": MessageLookupByLibrary.simpleMessage("Μόλις τώρα"),
      "draft_minutes_ago": MessageLookupByLibrary.simpleMessage(
        "{minutes} λεπτά πριν",
      ),
      "draft_nothing_empty": MessageLookupByLibrary.simpleMessage(
        "Δεν έχει γραφτεί τίποτα ακόμα",
      ),
      "draft_poll_empty": MessageLookupByLibrary.simpleMessage(
        "Δημοσκόπηση χωρίς ακόμα ερώτηση",
      ),
      "draft_quote_empty": MessageLookupByLibrary.simpleMessage(
        "Παράθεση χωρίς τίποτα γραμμένο ακόμα",
      ),
      "drafts": MessageLookupByLibrary.simpleMessage("Πρόχειρα"),
      "editProfile": MessageLookupByLibrary.simpleMessage("Επεξεργασία προφίλ"),
      "email": MessageLookupByLibrary.simpleMessage("Ηλεκτρονική διεύθυνση"),
      "emailNotifications": MessageLookupByLibrary.simpleMessage(
        "Ειδοποιήσεις email",
      ),
      "explore": MessageLookupByLibrary.simpleMessage("Εξερεύνηση"),
      "faceTrackingUnavailable": MessageLookupByLibrary.simpleMessage(
        "Η παρακολούθηση προσώπου δεν είναι διαθέσιμη σε αυτή τη συσκευή.",
      ),
      "feedTagDetail": (Object a0) =>
          "Δεν έχει αναρτηθεί τίποτα με #${a0} ακόμα.",
      "follow_author":
          MessageLookupByLibrary.simpleMessage("Ακολούθησε {name}"),
      "followers": MessageLookupByLibrary.simpleMessage("Ακόλουθοι"),
      "following": MessageLookupByLibrary.simpleMessage("Ακολουθούμενοι"),
      "forgotPassword": MessageLookupByLibrary.simpleMessage(
        "Ξεχάσατε τον κωδικό;",
      ),
      "gettingHelp": MessageLookupByLibrary.simpleMessage("Βοήθεια"),
      "googleContinue":
          MessageLookupByLibrary.simpleMessage("Συνέχεια με Google"),
      "googleSignIn": MessageLookupByLibrary.simpleMessage("Σύνδεση με Google"),
      "googleSignInDesktopExplanation": (Object a0) =>
          "Το Google επιστρέφει τη συμπληρωμένη σύνδεση στο Kyron μέσω ενός συνδέσμου που απαντούν μόνο Android και iOS, οπότε στο ${a0} ο περιηγητής δεν θα είχε πού να τον επιστρέψει.\\n\\nΑν έχετε ήδη λογαριασμό Kyron μέσω Google, χρησιμοποιήστε το Συνέχεια με email με την ίδια διεύθυνση και πατήστε Ξεχάσατε τον κωδικό — θα σας στείλει έναν σύνδεσμο με email για να τον ορίσετε.",
      "googleSignInNeedsPhoneApp": MessageLookupByLibrary.simpleMessage(
        "Η σύνδεση με Google απαιτεί την εφαρμογή στο τηλέφωνο",
      ),
      "googleSignUp": MessageLookupByLibrary.simpleMessage("Εγγραφή με Google"),
      "guidesAndAnswers": MessageLookupByLibrary.simpleMessage(
        "Οδηγοί και απαντήσεις σε συχνές ερωτήσεις",
      ),
      "handle": MessageLookupByLibrary.simpleMessage("Όνομα χρήστη"),
      "helpAndSupport": MessageLookupByLibrary.simpleMessage(
        "Βοήθεια & Υποστήριξη",
      ),
      "helpCentre": MessageLookupByLibrary.simpleMessage("Κέντρο βοήθειας"),
      "home": MessageLookupByLibrary.simpleMessage("Αρχική"),
      "inOneLine": MessageLookupByLibrary.simpleMessage("Σε μία γραμμή"),
      "ins_account": MessageLookupByLibrary.simpleMessage("Ο λογαριασμός σας"),
      "ins_act_community":
          MessageLookupByLibrary.simpleMessage("Ανοίξτε την κοινότητα"),
      "ins_act_post":
          MessageLookupByLibrary.simpleMessage("Γράψτε μια ανάρτηση"),
      "ins_act_post_open":
          MessageLookupByLibrary.simpleMessage("Δείτε την ανάρτηση"),
      "ins_act_profile":
          MessageLookupByLibrary.simpleMessage("Επεξεργαστείτε το προφίλ σας"),
      "ins_active": MessageLookupByLibrary.simpleMessage("Πότε είναι ενεργοί"),
      "ins_active_note":
          MessageLookupByLibrary.simpleMessage("Στη ζώνη ώρας σας."),
      "ins_ages": MessageLookupByLibrary.simpleMessage("Ηλικίες"),
      "ins_ages_note": MessageLookupByLibrary.simpleMessage(
          "Από τα {known} άτομα που προσεγγίσατε και έδωσαν ημερομηνία γέννησης."),
      "ins_chart": MessageLookupByLibrary.simpleMessage(
          "Άτομα που προσεγγίσατε ανά ημέρα"),
      "ins_communities": MessageLookupByLibrary.simpleMessage(
          "Κοινότητες στις οποίες ανήκουν"),
      "ins_countries": MessageLookupByLibrary.simpleMessage("Χώρες"),
      "ins_countries_note": MessageLookupByLibrary.simpleMessage(
          "Από τα {known} άτομα που προσέγγισες και έχουν χώρα στο προφίλ τους."),
      "ins_days":
          MessageLookupByLibrary.simpleMessage("Τελευταίες {days} ημέρες"),
      "ins_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση των στατιστικών"),
      "ins_followers": MessageLookupByLibrary.simpleMessage("Ακόλουθοι"),
      "ins_group_small": MessageLookupByLibrary.simpleMessage(
          "Καμία ομάδα δεν είναι ακόμα αρκετά μεγάλη για να εμφανιστεί."),
      "ins_grow": MessageLookupByLibrary.simpleMessage("Πώς να μεγαλώσετε"),
      "ins_interests":
          MessageLookupByLibrary.simpleMessage("Θέματα που ακολουθούν"),
      "ins_likes": MessageLookupByLibrary.simpleMessage("Μου αρέσει"),
      "ins_new": MessageLookupByLibrary.simpleMessage("Νέο"),
      "ins_new_followers":
          MessageLookupByLibrary.simpleMessage("Νέοι ακόλουθοι"),
      "ins_no_posts_reached": MessageLookupByLibrary.simpleMessage(
          "Καμία ανάρτησή σας δεν προσέγγισε κανέναν σε αυτή την περίοδο."),
      "ins_non_followers":
          MessageLookupByLibrary.simpleMessage("Δεν σας ακολουθούν"),
      "ins_not_collected_city": MessageLookupByLibrary.simpleMessage(
          "Οι χώρες είναι αυτές που επέλεξαν οι άνθρωποι στα προφίλ τους. Το Kyron δεν συλλέγει την πόλη ή το φύλο κανενός, οπότε δεν υπάρχει κάτι να εμφανιστεί γι' αυτά."),
      "ins_opens": MessageLookupByLibrary.simpleMessage("Ανοίγματα"),
      "ins_post_line": MessageLookupByLibrary.simpleMessage(
          "{reach} προσεγγίσεις · {likes} μου αρέσει · {replies} απαντήσεις"),
      "ins_reach":
          MessageLookupByLibrary.simpleMessage("Άτομα που προσεγγίσατε"),
      "ins_reach_note": MessageLookupByLibrary.simpleMessage(
          "Κάθε άτομο μετρά μία φορά: του εμφανίστηκε ή άνοιξε για πρώτη φορά μια ανάρτησή σας. Οι νέοι ακόλουθοι σας ακολουθούν ακόμα· οι κατάργηση ακολούθησης δεν μετρά."),
      "ins_replies": MessageLookupByLibrary.simpleMessage("Απαντήσεις"),
      "ins_reposts": MessageLookupByLibrary.simpleMessage("Αναδημοσιεύσεις"),
      "ins_saves": MessageLookupByLibrary.simpleMessage("Αποθηκεύσεις"),
      "ins_small": MessageLookupByLibrary.simpleMessage(
          "Το ποιο είναι το κοινό σας εμφανίζεται όταν {floor} άτομα δουν τις αναρτήσεις σας σε αυτή την περίοδο. Με λιγότερα, θα μπορούσε να υποδείξει κάποιον."),
      "ins_small_title": MessageLookupByLibrary.simpleMessage(
          "Δεν υπάρχουν ακόμα αρκετά άτομα"),
      "ins_sum_mostly_followers": MessageLookupByLibrary.simpleMessage(
          "Το {pct}% σας ακολουθεί ήδη: οι αναρτήσεις σας φτάνουν κυρίως σε όσους σας ξέρουν."),
      "ins_sum_mostly_strangers": MessageLookupByLibrary.simpleMessage(
          "Το {pct}% δεν σας ακολουθεί ακόμα: οι αναρτήσεις σας ανακαλύπτονται."),
      "ins_sum_reach_down_pct": MessageLookupByLibrary.simpleMessage(
          "Προσεγγίσατε {reach} άτομα, {pct}% λιγότερα από την προηγούμενη περίοδο."),
      "ins_sum_reach_first": MessageLookupByLibrary.simpleMessage(
          "Προσεγγίσατε {reach} άτομα τις τελευταίες {days} ημέρες."),
      "ins_sum_reach_flat": MessageLookupByLibrary.simpleMessage(
          "Προσεγγίσατε {reach} άτομα, περίπου όσα και την προηγούμενη περίοδο."),
      "ins_sum_reach_none": MessageLookupByLibrary.simpleMessage(
          "Κανείς νέος δεν είδε τις αναρτήσεις σας τις τελευταίες {days} ημέρες."),
      "ins_sum_reach_up_pct": MessageLookupByLibrary.simpleMessage(
          "Προσεγγίσατε {reach} άτομα, {pct}% περισσότερα από την προηγούμενη περίοδο."),
      "ins_sum_reach_up_times": MessageLookupByLibrary.simpleMessage(
          "Προσεγγίσατε {reach} άτομα, {times}× περισσότερα από την προηγούμενη περίοδο."),
      "ins_sum_top_interest": MessageLookupByLibrary.simpleMessage(
          "Περισσότεροι από αυτούς ακολουθούν το {name} από οποιοδήποτε άλλο θέμα."),
      "ins_tab_audience": MessageLookupByLibrary.simpleMessage("Κοινό"),
      "ins_tab_overview": MessageLookupByLibrary.simpleMessage("Επισκόπηση"),
      "ins_tip_add_avatar": MessageLookupByLibrary.simpleMessage(
          "Όσοι βρίσκουν μια ανάρτησή σας κοιτάζουν το προφίλ σας πριν ακολουθήσουν. Ένα πρόσωπο ή ένα λογότυπο τους λέει ότι υπάρχει κάποιος."),
      "ins_tip_add_avatar_t":
          MessageLookupByLibrary.simpleMessage("Προσθέστε φωτογραφία προφίλ"),
      "ins_tip_add_bio": MessageLookupByLibrary.simpleMessage(
          "Πείτε σε μία γραμμή για τι δημοσιεύετε, ώστε ένας άγνωστος να ξέρει τι κερδίζει αν σας ακολουθήσει."),
      "ins_tip_add_bio_t":
          MessageLookupByLibrary.simpleMessage("Γράψτε ένα βιογραφικό"),
      "ins_tip_add_topics": MessageLookupByLibrary.simpleMessage(
          "{without} από τις {total} αναρτήσεις σας δεν είχαν θέμα. Ένα θέμα βάζει την ανάρτηση στη ροή του θέματος και μπροστά σε όσους το ακολουθούν."),
      "ins_tip_add_topics_t": MessageLookupByLibrary.simpleMessage(
          "Προσθέστε θέματα στις αναρτήσεις"),
      "ins_tip_answer_comments": MessageLookupByLibrary.simpleMessage(
          "{received} άτομα απάντησαν στις αναρτήσεις σας και εσείς απαντήσατε σε {answered}. Ενδιαφέρθηκαν αρκετά για να γράψουν: μια απάντηση κάνει έναν αναγνώστη τακτικό."),
      "ins_tip_answer_comments_t":
          MessageLookupByLibrary.simpleMessage("Απαντήστε στις απαντήσεις"),
      "ins_tip_best_time": MessageLookupByLibrary.simpleMessage(
          "Το κοινό σας είναι πιο ενεργό {when}. Μια ανάρτηση λίγο πριν βρίσκει ανθρώπους να την υποδεχτούν."),
      "ins_tip_best_time_t": MessageLookupByLibrary.simpleMessage(
          "Δημοσιεύετε όταν είναι ενεργοί"),
      "ins_tip_convert_strangers": MessageLookupByLibrary.simpleMessage(
          "{reached} άτομα που δεν σας ακολουθούν είδαν τις αναρτήσεις σας και {gained} ακολούθησαν. Το βιογραφικό και οι νεότερες αναρτήσεις σας ας λένε τι να περιμένουν από εσάς."),
      "ins_tip_convert_strangers_t": MessageLookupByLibrary.simpleMessage(
          "Κάντε τους αναγνώστες ακολούθους"),
      "ins_tip_more_like_top": MessageLookupByLibrary.simpleMessage(
          "Μια ανάρτηση προσέγγισε {times}× περισσότερα άτομα από όσα συνήθως οι άλλες σας. Δείτε τι έκανε διαφορετικά και κάντε περισσότερο από αυτό."),
      "ins_tip_more_like_top_t": MessageLookupByLibrary.simpleMessage(
          "Κάντε περισσότερο ό,τι λειτούργησε"),
      "ins_tip_post_in_community": MessageLookupByLibrary.simpleMessage(
          "Πολλοί από όσους βλέπουν τις αναρτήσεις σας είναι στο {name}. Αν δημοσιεύσετε εκεί, θα σας δουν και οι υπόλοιποι."),
      "ins_tip_post_in_community_t":
          MessageLookupByLibrary.simpleMessage("Δημοσιεύστε στο {name}"),
      "ins_tip_post_more": MessageLookupByLibrary.simpleMessage(
          "Δημοσιεύσατε {posts} φορές σε {days} ημέρες. Κάθε ανάρτηση είναι μια ακόμα ευκαιρία να σας βρουν, και ένας σταθερός ρυθμός σας κρατά στις ροές των ακολούθων σας."),
      "ins_tip_post_more_t":
          MessageLookupByLibrary.simpleMessage("Δημοσιεύετε πιο συχνά"),
      "ins_tip_post_something": MessageLookupByLibrary.simpleMessage(
          "Δεν έχετε δημοσιεύσει τις τελευταίες {days} ημέρες. Τίποτα δεν φτάνει σε κανέναν χωρίς ανάρτηση."),
      "ins_tip_post_something_t":
          MessageLookupByLibrary.simpleMessage("Δημοσιεύστε κάτι"),
      "ins_title": MessageLookupByLibrary.simpleMessage("Στατιστικά"),
      "ins_top_posts":
          MessageLookupByLibrary.simpleMessage("Κορυφαίες αναρτήσεις"),
      "ins_vs_before": MessageLookupByLibrary.simpleMessage(
          "Σε σύγκριση με τις {days} προηγούμενες ημέρες"),
      "interest_add": MessageLookupByLibrary.simpleMessage(
        "Προσθέστε ένα ενδιαφέρον",
      ),
      "interest_drag_to_reorder": MessageLookupByLibrary.simpleMessage(
        "Σύρετε για αναδιάταξη",
      ),
      "interest_five_tabs_limit": MessageLookupByLibrary.simpleMessage(
        "Πέντε καρτέλες είναι το μέγιστο που χωρά η γραμμή. Αφαιρέστε μία για να προσθέσετε άλλη.",
      ),
      "interest_following":
          MessageLookupByLibrary.simpleMessage("Ακολουθούμενοι"),
      "interest_for_you": MessageLookupByLibrary.simpleMessage("Για εσάς"),
      "interest_hashtags_detail": MessageLookupByLibrary.simpleMessage(
        "Τα hashtags εμφανίζονται εδώ καθώς οι χρήστες αρχίζουν να τα χρησιμοποιούν.",
      ),
      "interest_trending_now": MessageLookupByLibrary.simpleMessage(
        "Δημοφιλή τώρα",
      ),
      "interest_videos": MessageLookupByLibrary.simpleMessage("Βίντεο"),
      "interest_your_tabs":
          MessageLookupByLibrary.simpleMessage("Οι καρτέλες σας"),
      "itDisappearsForBoth": MessageLookupByLibrary.simpleMessage(
        "Θα εξαφανιστεί και για τους δύο.",
      ),
      "itWillBeRemoved": MessageLookupByLibrary.simpleMessage(
        "Θα αφαιρεθεί από τη συζήτηση.",
      ),
      "join": MessageLookupByLibrary.simpleMessage("Συμμετοχή"),
      "keepEditing": MessageLookupByLibrary.simpleMessage(
        "Συνέχισε την επεξεργασία",
      ),
      "kyron": MessageLookupByLibrary.simpleMessage("Kyron"),
      "kyronWordsStillBeingTranslated": MessageLookupByLibrary.simpleMessage(
          "Οι οθόνες του Kyron είναι στη γλώσσα σου. Αν κάποια λέξη δεν ακούγεται σωστά, πες μας μέσω της επιλογής Αποστολή σχολίων."),
      "lagosDesign": MessageLookupByLibrary.simpleMessage("Lagos Design"),
      "languages": MessageLookupByLibrary.simpleMessage("Γλώσσες"),
      "leave": MessageLookupByLibrary.simpleMessage("Αποχώρηση"),
      "leaveCommunity": (Object a0) => "Να φύγετε από την κοινότητα ${a0}?",
      "letBackIn":
          MessageLookupByLibrary.simpleMessage("Επιτρέψτε την επανείσοδο"),
      "literal1PageOpen":
          MessageLookupByLibrary.simpleMessage("1 σελίδα ανοιχτή"),
      "literaladdAClip": MessageLookupByLibrary.simpleMessage("Προσθήκη κλιπ"),
      "literaladdAGif": MessageLookupByLibrary.simpleMessage("Προσθήκη GIF"),
      "literaladdAHashtag": MessageLookupByLibrary.simpleMessage(
        "Προσθήκη hashtag",
      ),
      "literaladdAPhoto": MessageLookupByLibrary.simpleMessage(
        "Προσθήκη φωτογραφίας",
      ),
      "literaladdAPoll": MessageLookupByLibrary.simpleMessage(
        "Προσθήκη ψηφοφορίας",
      ),
      "literaladdAVideo":
          MessageLookupByLibrary.simpleMessage("Προσθήκη βίντεο"),
      "literaladdAnInterest": MessageLookupByLibrary.simpleMessage(
        "Προσθήκη ενδιαφέροντος",
      ),
      "literaladdLabelAsATab": (Object a0) => "Προσθήκη ${a0} ως καρτέλας",
      "literalappLanguage": MessageLookupByLibrary.simpleMessage(
        "Γλώσσα εφαρμογής",
      ),
      "literalappVersion":
          MessageLookupByLibrary.simpleMessage("Έκδοση εφαρμογής"),
      "literalblockAuthor": (Object a0) => "Αποκλεισμός ${a0}",
      "literalblockAuthor2": (Object a0) => "Να αποκλείσετε τον/την ${a0};",
      "literalblockThisAccount": MessageLookupByLibrary.simpleMessage(
        "Να αποκλειστεί αυτός ο λογαριασμός;",
      ),
      "literalcancelReply": MessageLookupByLibrary.simpleMessage(
        "Ακύρωση απάντησης",
      ),
      "literalcheckAgain": MessageLookupByLibrary.simpleMessage("Έλεγχος ξανά"),
      "literalchooseFromGallery": MessageLookupByLibrary.simpleMessage(
        "Επιλογή από τη συλλογή",
      ),
      "literalclearCache":
          MessageLookupByLibrary.simpleMessage("Εκκαθάριση cache"),
      "literalcloseAllPages": MessageLookupByLibrary.simpleMessage(
        "Κλείσιμο όλων των σελίδων",
      ),
      "literalcloseTabLabel": (Object a0) => "Κλείσιμο ${a0}",
      "literalcloseTheBrowser": MessageLookupByLibrary.simpleMessage(
        "Κλείσιμο του προγράμματος περιήγησης",
      ),
      "literalcloseWidgetCommunityName": (Object a0) => "Να κλείσει το ${a0}?",
      "literalcontactSupport": MessageLookupByLibrary.simpleMessage(
        "Επικοινωνία με Υποστήριξη",
      ),
      "literalcontentLanguages": MessageLookupByLibrary.simpleMessage(
        "Γλώσσες περιεχομένου",
      ),
      "literalcopyLink": MessageLookupByLibrary.simpleMessage(
        "Αντιγραφή συνδέσμου",
      ),
      "literalcopyLinkToPost": MessageLookupByLibrary.simpleMessage(
        "Αντιγραφή συνδέσμου δημοσίευσης",
      ),
      "literalcopyPostText": MessageLookupByLibrary.simpleMessage(
        "Αντιγραφή κειμένου δημοσίευσης",
      ),
      "literalcopyText":
          MessageLookupByLibrary.simpleMessage("Αντιγραφή κειμένου"),
      "literalcouldNotLoadCommunities": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των κοινοτήτων",
      ),
      "literalcouldNotLoadGifs": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των GIF",
      ),
      "literalcouldNotLoadNotifications": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των ειδοποιήσεων",
      ),
      "literalcouldNotLoadTheMembers": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των μελών",
      ),
      "literalcouldNotLoadThesePosts": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση αυτών των αναρτήσεων",
      ),
      "literalcouldNotLoadThisConversation":
          MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση αυτής της συνομιλίας",
      ),
      "literalcouldNotLoadThisList": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση αυτής της λίστας",
      ),
      "literalcouldNotLoadThisPost": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση αυτής της ανάρτησης",
      ),
      "literalcouldNotLoadThisReply": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση αυτής της απάντησης",
      ),
      "literalcouldNotLoadTrendingTags": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των δημοφιλών ετικετών",
      ),
      "literalcouldNotLoadYourCommunities":
          MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των κοινοτήτων σας",
      ),
      "literalcouldNotLoadYourMessages": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των μηνυμάτων σας",
      ),
      "literalcouldNotOpenThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η πρόσβαση σε αυτή την κοινότητα",
      ),
      "literalcouldNotPostThatReply": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η δημοσίευση αυτής της απάντησης.",
      ),
      "literalcouldNotSearch": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η αναζήτηση",
      ),
      "literalcouldNotSignOutDescribeapierrorE": (Object a0) =>
          "Δεν ήταν δυνατή η αποσύνδεση: ${a0}",
      "literalcountPagesOpen": (Object a0) => "${a0} σελίδες ανοιχτές",
      "literalcoverPhoto": MessageLookupByLibrary.simpleMessage(
        "Φωτογραφία εξωφύλλου",
      ),
      "literaldataSaver": MessageLookupByLibrary.simpleMessage(
        "Εξοικονόμηση δεδομένων",
      ),
      "literaldeletePost": MessageLookupByLibrary.simpleMessage(
        "Διαγραφή δημοσίευσης",
      ),
      "literaldiscoverPeople": MessageLookupByLibrary.simpleMessage(
        "Ανακαλύψτε άτομα",
      ),
      "literaldoNotReply": MessageLookupByLibrary.simpleMessage("Μην απαντάτε"),
      "literaldraftSaved": MessageLookupByLibrary.simpleMessage(
        "Πρόχειρο αποθηκεύτηκε",
      ),
      "literalfeedbackCannotBeSentRightNow":
          MessageLookupByLibrary.simpleMessage(
        "Η ανατροφοδότηση δεν μπορεί να σταλεί αυτή τη στιγμή",
      ),
      "literalfirstyearIndex": (Object a0) => "${a0}",
      "literalfontSize": MessageLookupByLibrary.simpleMessage(
        "Μέγεθος γραμματοσειράς",
      ),
      "literalgifsAreNotSetUp": MessageLookupByLibrary.simpleMessage(
        "Τα GIF δεν έχουν ρυθμιστεί",
      ),
      "literalhandItToAnotherApp": MessageLookupByLibrary.simpleMessage(
        "Αποστολή σε άλλη εφαρμογή",
      ),
      "literalhidePassword": MessageLookupByLibrary.simpleMessage(
        "Απόκρυψη κωδικού",
      ),
      "literalhideThisPost": MessageLookupByLibrary.simpleMessage(
        "Απόκρυψη αυτής της δημοσίευσης",
      ),
      "literalhidesItAndTellsUsToShowFewerLikeIt":
          MessageLookupByLibrary.simpleMessage(
        "Το αποκρύπτει και μας ζητά να δείχνουμε λιγότερα παρόμοια",
      ),
      "literalhowToBehave": MessageLookupByLibrary.simpleMessage(
        "Πώς να συμπεριφέρεστε",
      ),
      "literalindex1": (Object a0) => "${a0}",
      "literalkeepTyping": MessageLookupByLibrary.simpleMessage(
        "Συνέχισε να πληκτρολογείς",
      ),
      "literalkyronDidNotAnswer": MessageLookupByLibrary.simpleMessage(
        "Το Kyron δεν απάντησε",
      ),
      "literallabelCount": (Object a0, Object a1) => "${a0}, ${a1}",
      "literallabelDate": (Object a0) => "\\${a0} ημερομηνία",
      "literalleaveCommunityName": (Object a0) => "Να φύγετε από το ${a0}?",
      "literallensNameFaceLens": (Object a0) => "${a0}, φακός προσώπου",
      "literallikedPosts": MessageLookupByLibrary.simpleMessage(
        "Δημοσιεύσεις που σας άρεσαν",
      ),
      "literallinkCopied": MessageLookupByLibrary.simpleMessage(
        "Σύνδεσμος αντιγράφηκε",
      ),
      "literalmakeAModerator": MessageLookupByLibrary.simpleMessage(
        "Ορισμός ως συντονιστής",
      ),
      "literalmuteAuthor": (Object a0) => "Σίγαση ${a0}",
      "literalmuteThisThread": MessageLookupByLibrary.simpleMessage(
        "Σίγαση αυτού του νήματος",
      ),
      "literalmuteWordsOrTags": MessageLookupByLibrary.simpleMessage(
        "Σίγαση λέξεων ή ετικετών",
      ),
      "literalmutedAndBlockedAccounts": MessageLookupByLibrary.simpleMessage(
        "Λογαριασμοί σε σίγαση και αποκλεισμένοι",
      ),
      "literalmutedYouWillNotBeNotified": MessageLookupByLibrary.simpleMessage(
        "Σε σίγαση. Δεν θα ειδοποιηθείτε.",
      ),
      "literalnoAppOnThisDeviceOpensUriSchemeLinks": (Object a0) =>
          "Καμία εφαρμογή σε αυτή τη συσκευή δεν ανοίγει τους συνδέσμους ${a0}.",
      "literalnoBrowserOnThisDeviceTookThatLink":
          MessageLookupByLibrary.simpleMessage(
        "Κανένα πρόγραμμα περιήγησης σε αυτή τη συσκευή δεν άνοιξε αυτόν τον σύνδεσμο.",
      ),
      "literalnoDidYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχει DID ακόμα",
      ),
      "literalnoDrafts": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν πρόχειρα",
      ),
      "literalnoInterestsYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν ενδιαφέροντα ακόμα",
      ),
      "literalnoLikesYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν likes ακόμα",
      ),
      "literalnoMessagesYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν μηνύματα ακόμα",
      ),
      "literalnoNewFollowers": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν νέοι ακόλουθοι",
      ),
      "literalnoPostsYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν αναρτήσεις ακόμα",
      ),
      "literalnoRepliesYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν απαντήσεις ακόμα",
      ),
      "literalnoRepostsYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν αναδημοσιεύσεις ακόμα",
      ),
      "literalnoTrendingTagMatchesThat": MessageLookupByLibrary.simpleMessage(
        "Καμία δημοφιλής ετικέτα δεν ταιριάζει με αυτό",
      ),
      "literalnobodyFound": MessageLookupByLibrary.simpleMessage(
        "Κανένας δεν βρέθηκε",
      ),
      "literalnobodyHasBeenRemoved": MessageLookupByLibrary.simpleMessage(
        "Κανείς δεν έχει αφαιρεθεί",
      ),
      "literalnobodyHereYet": MessageLookupByLibrary.simpleMessage(
        "Κανείς εδώ ακόμα",
      ),
      "literalnormalised": (Object a0) => "#${a0}",
      "literalnotInterestedInThis": MessageLookupByLibrary.simpleMessage(
        "Δεν ενδιαφέρομαι για αυτό",
      ),
      "literalnothingFound": MessageLookupByLibrary.simpleMessage(
        "Δεν βρέθηκε τίποτα",
      ),
      "literalnothingIsTrendingYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχει τίποτα δημοφιλές ακόμα",
      ),
      "literalnothingLoggedYet": MessageLookupByLibrary.simpleMessage(
        "Δεν έχει καταγραφεί τίποτα ακόμα",
      ),
      "literalnothingMatched": MessageLookupByLibrary.simpleMessage(
        "Κανένα αποτέλεσμα",
      ),
      "literalnothingMuted": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχει τίποτα σε σίγαση",
      ),
      "literalnothingToLookAtYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχει τίποτα να δείτε ακόμα",
      ),
      "literalnothingUnread": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν μη αναγνωσμένα",
      ),
      "literalonlyTheOwnerCanChangeThis": MessageLookupByLibrary.simpleMessage(
        "Μόνο ο ιδιοκτήτης μπορεί να το αλλάξει",
      ),
      "literalopenReply":
          MessageLookupByLibrary.simpleMessage("Άνοιγμα απάντησης"),
      "literalopenTheMailFromKyron": MessageLookupByLibrary.simpleMessage(
        "Άνοιξε το μήνυμα από τον Kyron",
      ),
      "literalpasswordLogin": MessageLookupByLibrary.simpleMessage(
        "Κωδικός & Σύνδεση",
      ),
      "literalpostInCommunityName": (Object a0) => "Δημοσίευση στο ${a0}",
      "literalpostInWidgetCommunityName": (Object a0) => "Δημοσίευση στο ${a0}",
      "literalpostItWithYourOwnWordsAboveIt":
          MessageLookupByLibrary.simpleMessage(
        "Δημοσιεύστε το με τα δικά σας λόγια από πάνω",
      ),
      "literalprimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "Κύρια γλώσσα",
      ),
      "literalpushNotifications": MessageLookupByLibrary.simpleMessage(
        "Ειδοποιήσεις push",
      ),
      "literalreading": MessageLookupByLibrary.simpleMessage("Ανάγνωση…"),
      "literalrecordAVoicePost": MessageLookupByLibrary.simpleMessage(
        "Καταγραφή φωνητικής δημοσίευσης",
      ),
      "literalrecordAgain":
          MessageLookupByLibrary.simpleMessage("Εγγραφή ξανά"),
      "literalremoveAsModerator": MessageLookupByLibrary.simpleMessage(
        "Αφαίρεση ως συντονιστής",
      ),
      "literalremoveFromCommunity": MessageLookupByLibrary.simpleMessage(
        "Αφαίρεση από την κοινότητα",
      ),
      "literalremoveFromSaved": MessageLookupByLibrary.simpleMessage(
        "Αφαίρεση από τα αποθηκευμένα",
      ),
      "literalremoveLabel": (Object a0) => "Κατάργηση ${a0}",
      "literalremoveLanguageEnglishname": (Object a0) => "Κατάργηση ${a0}",
      "literalremoveMemberDisplayname": (Object a0) =>
          "Να αφαιρεθεί ο/η ${a0}?",
      "literalremoveThePoll": MessageLookupByLibrary.simpleMessage(
        "Αφαίρεση της ψηφοφορίας",
      ),
      "literalremoveThisAnswer": MessageLookupByLibrary.simpleMessage(
        "Κατάργηση αυτής της απάντησης",
      ),
      "literalremoveThisConversation": MessageLookupByLibrary.simpleMessage(
        "Κατάργηση αυτής της συνομιλίας",
      ),
      "literalremoveThisPoll": MessageLookupByLibrary.simpleMessage(
        "Αφαίρεση αυτής της ψηφοφορίας",
      ),
      "literalreportAuthor": (Object a0) => "Αναφορά ${a0}",
      "literalreportPost": MessageLookupByLibrary.simpleMessage(
        "Αναφορά δημοσίευσης",
      ),
      "literalresendCode": MessageLookupByLibrary.simpleMessage(
        "Αποστολή κωδικού ξανά",
      ),
      "literalsavedPosts": MessageLookupByLibrary.simpleMessage(
        "Αποθηκευμένες δημοσιεύσεις",
      ),
      "literalsaySomething": MessageLookupByLibrary.simpleMessage("Πείτε κάτι"),
      "literalsaySomethingToWidgetCommunityName": (Object a0) =>
          "Πείτε κάτι στο ${a0}",
      "literalsearchFailed": MessageLookupByLibrary.simpleMessage(
        "Η αναζήτηση απέτυχε",
      ),
      "literalsendAgain": MessageLookupByLibrary.simpleMessage("Αποστολή ξανά"),
      "literalsendAgainInCooldownS": (Object a0) => "Αποστολή ξανά σε ${a0}s",
      "literalsendFeedback": MessageLookupByLibrary.simpleMessage(
        "Αποστολή ανατροφοδότησης",
      ),
      "literalsendTheLink": MessageLookupByLibrary.simpleMessage(
        "Αποστολή του συνδέσμου",
      ),
      "literalsentItIsReportFiledNumber": (Object a0) =>
          "Απεστάλη. Είναι η αναφορά #${a0}.",
      "literalsetAPasswordAndCarryOn": MessageLookupByLibrary.simpleMessage(
        "Ορίστε έναν κωδικό και συνεχίστε",
      ),
      "literalshareTheLogWithSupport": MessageLookupByLibrary.simpleMessage(
        "Μοιραστείτε το αρχείο καταγραφής με την υποστήριξη",
      ),
      "literalshareThisCommunity": MessageLookupByLibrary.simpleMessage(
        "Μοιραστείτε αυτή την κοινότητα",
      ),
      "literalshareThisPage": MessageLookupByLibrary.simpleMessage(
        "Κοινοποίηση αυτής της σελίδας",
      ),
      "literalshareThisProfile": MessageLookupByLibrary.simpleMessage(
        "Μοιραστείτε αυτό το προφίλ",
      ),
      "literalshareVia":
          MessageLookupByLibrary.simpleMessage("Κοινοποίηση μέσω…"),
      "literalshareWithAQuote": MessageLookupByLibrary.simpleMessage(
        "Κοινοποίηση με παράθεση",
      ),
      "literalshowMorePostsLikeThis": MessageLookupByLibrary.simpleMessage(
        "Εμφάνιση περισσότερων δημοσιεύσεων όπως αυτή",
      ),
      "literalshowPassword": MessageLookupByLibrary.simpleMessage(
        "Εμφάνιση κωδικού",
      ),
      "literalshowResults": MessageLookupByLibrary.simpleMessage(
        "Εμφάνιση αποτελεσμάτων",
      ),
      "literalstartACommunity": MessageLookupByLibrary.simpleMessage(
        "Ξεκινήστε μια κοινότητα",
      ),
      "literalstartRecording": MessageLookupByLibrary.simpleMessage(
        "Έναρξη εγγραφής",
      ),
      "literalstopLoading": MessageLookupByLibrary.simpleMessage(
        "Διακοπή φόρτωσης",
      ),
      "literalstopSeeingThisPostAndRepliesToIt":
          MessageLookupByLibrary.simpleMessage(
        "Σταματήστε να βλέπετε αυτή τη δημοσίευση και τις απαντήσεις της",
      ),
      "literalstoriesRibbonStoriesLengthItems": (Object a0) =>
          "Κορδέλα ιστοριών, ${a0} στοιχεία",
      "literalswitchCamera":
          MessageLookupByLibrary.simpleMessage("Αλλαγή κάμερας"),
      "literaltagSomeone": MessageLookupByLibrary.simpleMessage(
        "Επισήμανση κάποιου",
      ),
      "literaltakeAPicture": MessageLookupByLibrary.simpleMessage(
        "Τραβήξτε φωτογραφία",
      ),
      "literaltapTheBannerOrThePictureToChangeIt":
          MessageLookupByLibrary.simpleMessage(
        "Πατήστε το πανό ή την εικόνα για να το αλλάξετε",
      ),
      "literaltapTheLinkInsideIt": MessageLookupByLibrary.simpleMessage(
        "Πατήστε τον σύνδεσμο μέσα στο μήνυμα",
      ),
      "literaltapToAddAPhotoAndACover": MessageLookupByLibrary.simpleMessage(
        "Πατήστε για να προσθέσετε μια φωτογραφία και εξώφυλλο",
      ),
      "literalthatDidNotGoThroughTryAgain":
          MessageLookupByLibrary.simpleMessage(
        "Αυτό δεν ολοκληρώθηκε. Προσπαθήστε ξανά.",
      ),
      "literalthatGifCouldNotBeDownloaded":
          MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η λήψη αυτού του GIF.",
      ),
      "literalthatLinkIsNotOneThisCanOpen":
          MessageLookupByLibrary.simpleMessage(
        "Αυτός ο σύνδεσμος δεν μπορεί να ανοίξει εδώ.",
      ),
      "literaltheCameraIsClosed": MessageLookupByLibrary.simpleMessage(
        "Η κάμερα είναι κλειστή",
      ),
      "literalthisCommunity": MessageLookupByLibrary.simpleMessage(
        "Αυτή η κοινότητα",
      ),
      "literalthisReplyIsGone": MessageLookupByLibrary.simpleMessage(
        "Αυτή η απάντηση δεν υπάρχει πλέον",
      ),
      "literaltranslatePost": MessageLookupByLibrary.simpleMessage(
        "Μετάφραση δημοσίευσης",
      ),
      "literalturnSoundOff": MessageLookupByLibrary.simpleMessage(
        "Απενεργοποίηση ήχου",
      ),
      "literalturnSoundOn": MessageLookupByLibrary.simpleMessage(
        "Ενεργοποίηση ήχου",
      ),
      "literaluseOneOfOurs": MessageLookupByLibrary.simpleMessage(
        "Χρησιμοποιήστε ένα από τα δικά μας",
      ),
      "literalverificationCodeResent": MessageLookupByLibrary.simpleMessage(
        "Ο κωδικός επαλήθευσης στάλθηκε ξανά.",
      ),
      "literalverificationFailedDescribeapierrorE": (Object a0) =>
          "Η επαλήθευση απέτυχε: ${a0}",
      "literalverifyEmail": MessageLookupByLibrary.simpleMessage(
        "Επαλήθευση ηλεκτρονικού ταχυδρομείου",
      ),
      "literalviewersLikesSavesAndComments":
          MessageLookupByLibrary.simpleMessage(
        "Προβολές, επισημάνσεις «Μου αρέσει», αποθηκεύσεις και σχόλια",
      ),
      "literalwhatKyronKeeps": MessageLookupByLibrary.simpleMessage(
        "Τι διατηρεί ο Kyron",
      ),
      "literalwhatThisAppHasBeenDoing": MessageLookupByLibrary.simpleMessage(
        "Τι έχει κάνει αυτή η εφαρμογή",
      ),
      "literalwhatYouDidWhatYouExpectedWhatHappened":
          MessageLookupByLibrary.simpleMessage(
        "Τι κάνατε, τι περιμένατε, τι συνέβη",
      ),
      "literalwhatYouPostIsYours": MessageLookupByLibrary.simpleMessage(
        "Ό,τι δημοσιεύετε είναι δικό σας",
      ),
      "literalwhetherKyronIsReachableRightNow":
          MessageLookupByLibrary.simpleMessage(
        "Αν το Kyron είναι προσβάσιμο αυτή τη στιγμή",
      ),
      "literalwhoCanReply": MessageLookupByLibrary.simpleMessage(
        "Ποιος μπορεί να απαντήσει",
      ),
      "literalwhoDoYouWantToTag": MessageLookupByLibrary.simpleMessage(
        "Ποιον θέλετε να επισημάνετε;",
      ),
      "literalyouAlreadyFollowEveryTrendingTag":
          MessageLookupByLibrary.simpleMessage(
        "Ακολουθείτε ήδη όλες τις δημοφιλείς ετικέτες",
      ),
      "literalyouAreAllCaughtUp": MessageLookupByLibrary.simpleMessage(
        "Είστε ενημερωμένοι",
      ),
      "literalyouAreNotInAnyCommunities": MessageLookupByLibrary.simpleMessage(
        "Δεν είστε σε καμία κοινότητα",
      ),
      "literalyouAreSignedOut": MessageLookupByLibrary.simpleMessage(
        "Έχετε αποσυνδεθεί.",
      ),
      "literalyouExampleCom": MessageLookupByLibrary.simpleMessage(
        "you@example.com",
      ),
      "literalyouHaveLeftCommunityName": (Object a0) =>
          "Έχετε φύγει από το ${a0}",
      "literalyouHaveNotPostedYet": MessageLookupByLibrary.simpleMessage(
        "Δεν έχετε δημοσιεύσει ακόμα",
      ),
      "loadMore": MessageLookupByLibrary.simpleMessage("Φόρτωση περισσότερων"),
      "logCleared": MessageLookupByLibrary.simpleMessage(
        "Το αρχείο καταγραφής διαγράφηκε",
      ),
      "logCopied": MessageLookupByLibrary.simpleMessage(
        "Το αρχείο καταγραφής αντιγράφηκε",
      ),
      "logIn": MessageLookupByLibrary.simpleMessage("Σύνδεση"),
      "logOut": MessageLookupByLibrary.simpleMessage("Αποσύνδεση"),
      "logOutQuestion": MessageLookupByLibrary.simpleMessage("Αποσύνδεση;"),
      "login": MessageLookupByLibrary.simpleMessage("Σύνδεση"),
      "loginFailed": MessageLookupByLibrary.simpleMessage(
        "Η σύνδεση απέτυχε. Ελέγξτε τα στοιχεία σας.",
      ),
      "manage": MessageLookupByLibrary.simpleMessage("Διαχείριση"),
      "menu": MessageLookupByLibrary.simpleMessage("Μενού"),
      "message": MessageLookupByLibrary.simpleMessage("Μήνυμα"),
      "messages": MessageLookupByLibrary.simpleMessage("Μηνύματα"),
      "messagesCaughtUp": MessageLookupByLibrary.simpleMessage(
        "Όλες οι συνομιλίες είναι ενημερωμένες.",
      ),
      "messagesNoMessages": MessageLookupByLibrary.simpleMessage(
        "Ανοίξτε το προφίλ κάποιου και πατήστε Μήνυμα για να ξεκινήσετε μια συνομιλία.",
      ),
      "mute": MessageLookupByLibrary.simpleMessage("Σίγαση"),
      "mutedAndBlocked": MessageLookupByLibrary.simpleMessage(
        "Σιωπημένο και αποκλεισμένο",
      ),
      "mutedWordsAndTags": MessageLookupByLibrary.simpleMessage(
        "Σιωπημένες λέξεις και ετικέτες",
      ),
      "name": MessageLookupByLibrary.simpleMessage("Όνομα"),
      "nameScreen": MessageLookupByLibrary.simpleMessage("<name> Οθόνη"),
      "newEmailAddress": MessageLookupByLibrary.simpleMessage(
        "Νέα διεύθυνση email",
      ),
      "newPassword":
          MessageLookupByLibrary.simpleMessage("Νέος κωδικός πρόσβασης"),
      "ui_note_read_more":
          MessageLookupByLibrary.simpleMessage("Διαβάστε περισσότερα"),
      "ui_post_note": MessageLookupByLibrary.simpleMessage("Σημείωση"),
      "ui_post_note_title":
          MessageLookupByLibrary.simpleMessage("Τίτλος (προαιρετικός)"),
      "ui_post_note_body":
          MessageLookupByLibrary.simpleMessage("Ξεκινήστε να γράφετε…"),
      "newPost": MessageLookupByLibrary.simpleMessage("Νέα δημοσίευση"),
      "normalised": (Object a0) => "#\\${a0}",
      "notNow": MessageLookupByLibrary.simpleMessage("Όχι τώρα"),
      "notSentTapRetry": MessageLookupByLibrary.simpleMessage(
        "Δεν στάλθηκε. Πατήστε για να δοκιμάσετε ξανά",
      ),
      "nothingMatchesQuery": (Object a0) =>
          "Τίποτα στο Kyron δεν ταιριάζει με \"${a0}\"",
      "nothingToCopy": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχει τίποτα για αντιγραφή",
      ),
      "notificationEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "Τα likes, οι απαντήσεις και οι νέοι ακόλουθοι εμφανίζονται εδώ καθώς έρχονται.",
      ),
      "notificationFollowersDetail": MessageLookupByLibrary.simpleMessage(
        "Οι χρήστες που σας ακολουθούν εμφανίζονται εδώ.",
      ),
      "notificationLikesDetail": MessageLookupByLibrary.simpleMessage(
        "Όταν κάποιος κάνει like σε μία από τις δημοσιεύσεις σας, εμφανίζεται εδώ.",
      ),
      "notificationRepliesDetail": MessageLookupByLibrary.simpleMessage(
        "Οι απαντήσεις στις δημοσιεύσεις σας εμφανίζονται εδώ.",
      ),
      "notificationRepostsDetail": MessageLookupByLibrary.simpleMessage(
        "Όταν κάποιος αναδημοσιεύει κάτι δικό σας, εμφανίζεται εδώ.",
      ),
      "notifications": MessageLookupByLibrary.simpleMessage("Ειδοποιήσεις"),
      "openInBrowser": MessageLookupByLibrary.simpleMessage(
        "Άνοιγμα στο πρόγραμμα περιήγησης",
      ),
      "or": MessageLookupByLibrary.simpleMessage("ή"),
      "pageNotFound":
          MessageLookupByLibrary.simpleMessage("Η σελίδα δεν βρέθηκε"),
      "password": MessageLookupByLibrary.simpleMessage("Κωδικός πρόσβασης"),
      "passwordTooShort": MessageLookupByLibrary.simpleMessage(
        "Ο κωδικός πρόσβασης είναι πολύ σύντομος",
      ),
      "pickYourInterests": MessageLookupByLibrary.simpleMessage(
        "Επιλέξτε τα ενδιαφέροντά σας",
      ),
      "post": MessageLookupByLibrary.simpleMessage("Δημοσίευση"),
      "postAnalytics": MessageLookupByLibrary.simpleMessage(
        "Αναλύσεις δημοσίευσης",
      ),
      "postInCommunity": (Object a0) => "Δημοσίευση στην ${a0}",
      "postItSayItShowIt": MessageLookupByLibrary.simpleMessage(
        "Δημοσίευσέ το, πες το, δείξ' το.",
      ),
      "postTextCopied": MessageLookupByLibrary.simpleMessage(
        "Το κείμενο της δημοσίευσης αντιγράφηκε",
      ),
      "privacyPolicy":
          MessageLookupByLibrary.simpleMessage("Πολιτική Απορρήτου"),
      "profileUpdated": MessageLookupByLibrary.simpleMessage(
        "Το προφίλ ενημερώθηκε",
      ),
      "profile_bio": MessageLookupByLibrary.simpleMessage("Βιογραφικό"),
      "profile_country": MessageLookupByLibrary.simpleMessage("Χώρα"),
      "profile_display_name": MessageLookupByLibrary.simpleMessage(
        "Εμφανιζόμενο όνομα",
      ),
      "profile_location": MessageLookupByLibrary.simpleMessage("Τοποθεσία"),
      "profile_tap_to_change": MessageLookupByLibrary.simpleMessage(
        "Πατήστε για να αλλάξετε",
      ),
      "profile_website": MessageLookupByLibrary.simpleMessage("Ιστοσελίδα"),
      "pushNotifications": MessageLookupByLibrary.simpleMessage(
        "Ειδοποιήσεις push",
      ),
      "quote": MessageLookupByLibrary.simpleMessage("Παράθεση"),
      "quotePost": MessageLookupByLibrary.simpleMessage("Παράθεση δημοσίευσης"),
      "reachAPerson": MessageLookupByLibrary.simpleMessage(
        "Επικοινωνήστε με κάποιον",
      ),
      "remove": MessageLookupByLibrary.simpleMessage("Αφαίρεση"),
      "removeConversation": MessageLookupByLibrary.simpleMessage(
        "Να αφαιρεθεί αυτή η συνομιλία?",
      ),
      "removeMember": (Object a0) => "Να αφαιρεθεί ο/η ${a0}?",
      "removeMessage": MessageLookupByLibrary.simpleMessage(
        "Να διαγραφεί αυτό το μήνυμα?",
      ),
      "repliesFollowsMentions": MessageLookupByLibrary.simpleMessage(
        "Απαντήσεις, ακολουθήσεις και αναφορές",
      ),
      "repliesPolicy": (Object a0) => "Απαντήσεις: ${a0}",
      "reply": MessageLookupByLibrary.simpleMessage("Απάντηση"),
      "reply_anyone": MessageLookupByLibrary.simpleMessage(
        "Οποιοσδήποτε μπορεί να αλληλεπιδράσει",
      ),
      "reply_anyone_can_see": MessageLookupByLibrary.simpleMessage(
        "Ο καθένας μπορεί ακόμα να δει, να αναδημοσιεύσει και να παραθέσει αυτή τη δημοσίευση.",
      ),
      "reply_anyone_detail": MessageLookupByLibrary.simpleMessage(
        "Οποιοσδήποτε στο Kyron μπορεί να απαντήσει σε αυτή τη δημοσίευση.",
      ),
      "reply_followers": MessageLookupByLibrary.simpleMessage(
        "Άτομα που σας ακολουθούν",
      ),
      "reply_followers_detail": MessageLookupByLibrary.simpleMessage(
        "Μόνο τα άτομα που σας ακολουθούν μπορούν να απαντήσουν σε αυτή τη δημοσίευση.",
      ),
      "reply_mentioned": MessageLookupByLibrary.simpleMessage(
        "Άτομα που αναφέρετε",
      ),
      "reply_mentioned_detail": MessageLookupByLibrary.simpleMessage(
        "Μόνο τα άτομα που αναφέρετε με @ σε αυτή τη δημοσίευση μπορούν να απαντήσουν.",
      ),
      "reply_nobody": MessageLookupByLibrary.simpleMessage(
        "Κανείς δεν μπορεί να απαντήσει",
      ),
      "reply_nobody_detail": MessageLookupByLibrary.simpleMessage(
        "Οι απαντήσεις έχουν απενεργοποιηθεί. Εσείς μπορείτε ακόμα να απαντήσετε.",
      ),
      "reply_who_can_reply": MessageLookupByLibrary.simpleMessage(
        "Ποιος μπορεί να απαντήσει;",
      ),
      "report": MessageLookupByLibrary.simpleMessage("Αναφορά"),
      "reportCopied": MessageLookupByLibrary.simpleMessage(
        "Η αναφορά αντιγράφηκε. Επικολλήστε την σε ένα email προς την υποστήριξη.",
      ),
      "reportSent": MessageLookupByLibrary.simpleMessage("Η αναφορά εστάλη"),
      "repost": MessageLookupByLibrary.simpleMessage("Επαναδημοσίευση"),
      "reset": MessageLookupByLibrary.simpleMessage("Επαναφορά"),
      "resetPassword": MessageLookupByLibrary.simpleMessage(
        "Επαναφορά κωδικού πρόσβασης",
      ),
      "retry": MessageLookupByLibrary.simpleMessage("Επανάληψη"),
      "save": MessageLookupByLibrary.simpleMessage("Αποθήκευση"),
      "saveDraft": MessageLookupByLibrary.simpleMessage("Αποθήκευση πρόχειρου"),
      "saySomething": (Object a0) => "Πες κάτι στην ${a0}",
      "search": MessageLookupByLibrary.simpleMessage("Αναζήτηση"),
      "searchByNameOrHandle": MessageLookupByLibrary.simpleMessage(
        "Αναζήτηση με όνομα ή όνομα χρήστη",
      ),
      "searchCommunities": MessageLookupByLibrary.simpleMessage(
        "Αναζήτηση κοινοτήτων",
      ),
      "searchGIFs": MessageLookupByLibrary.simpleMessage("Αναζήτηση GIFs"),
      "searchLanguages":
          MessageLookupByLibrary.simpleMessage("Αναζήτηση γλωσσών"),
      "searchTrendingTags": MessageLookupByLibrary.simpleMessage(
        "Αναζήτηση δημοφιλών ετικετών",
      ),
      "securityAlerts": MessageLookupByLibrary.simpleMessage(
        "Συναγερμοί ασφάλειας και αλλαγές λογαριασμού",
      ),
      "selectAppLanguage": MessageLookupByLibrary.simpleMessage(
        "Επιλέξτε ποια γλώσσα θα χρησιμοποιηθεί για το περιβάλλον χρήστη της εφαρμογής.",
      ),
      "selectContentLanguages": MessageLookupByLibrary.simpleMessage(
        "Επιλέξτε ποιες γλώσσες θέλετε να περιλαμβάνουν τα συνδρομημένα σας feeds. Αν δεν επιλεγεί καμία, θα εμφανιστούν όλες οι γλώσσες.",
      ),
      "selectPrimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "Επιλέξτε την προτιμώμενη γλώσσα για τις μεταφράσεις στο feed σας.",
      ),
      "send": MessageLookupByLibrary.simpleMessage("Αποστολή"),
      "sendConfirmation": MessageLookupByLibrary.simpleMessage(
        "Αποστολή επιβεβαίωσης",
      ),
      "sendErrorReport": MessageLookupByLibrary.simpleMessage(
        "Αποστολή αναφοράς σφάλματος",
      ),
      "sendFeedback": MessageLookupByLibrary.simpleMessage("Αποστολή σχολίων"),
      "sendReport": MessageLookupByLibrary.simpleMessage("Αποστολή αναφοράς"),
      "sendToSupport": MessageLookupByLibrary.simpleMessage(
        "Αποστολή στην υποστήριξη",
      ),
      "serviceStatus":
          MessageLookupByLibrary.simpleMessage("Κατάσταση υπηρεσίας"),
      "settings": MessageLookupByLibrary.simpleMessage("Ρυθμίσεις"),
      "shareAppLog": MessageLookupByLibrary.simpleMessage(
        "Μοιραστείτε το αρχείο καταγραφής της εφαρμογής με την υποστήριξη",
      ),
      "signInToKyron":
          MessageLookupByLibrary.simpleMessage("Σύνδεση στο Kyron"),
      "signedInAs": MessageLookupByLibrary.simpleMessage("Συνδεδεμένος ως"),
      "signupFailed": (Object a0) => "Η εγγραφή απέτυχε: ${a0}",
      "stay": MessageLookupByLibrary.simpleMessage("Παραμείνετε"),
      "supportEarlyExplanation": MessageLookupByLibrary.simpleMessage(
        "Ο Kyron είναι σε πρώιμο στάδιο, και ο ταχύτερος τρόπος να φτάσετε σε κάποιον που μπορεί να διορθώσει το πρόβλημα είναι να ανοίξετε ένα issue. Συμπεριλάβετε τι κάνατε και τι συνέβη αντί γι' αυτό.",
      ),
      "supportInboxNotYet": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχει ακόμη inbox υποστήριξης μέσα στην εφαρμογή, οπότε αυτή η οθόνη δείχνει στο μέρος που παρακολουθείται πραγματικά αντί για μια φόρμα που δεν οδηγεί κάπου.",
      ),
      "systemLog": MessageLookupByLibrary.simpleMessage("Καταγραφή συστήματος"),
      "tellMissingBroken": MessageLookupByLibrary.simpleMessage(
        "Πείτε μας τι λείπει ή τι δεν λειτουργεί",
      ),
      "terms": MessageLookupByLibrary.simpleMessage("Όροι"),
      "textVoiceVideoPeopleRooms": MessageLookupByLibrary.simpleMessage(
        "Κείμενο, φωνή και βίντεο, οι άνθρωποι που τα δημιουργούν, και τα δωμάτια στα οποία μιλούν.",
      ),
      "theComposerNoPostButton": MessageLookupByLibrary.simpleMessage(
        "Ο συντάκτης δεν έχει κουμπί 'Δημοσίευση'",
      ),
      "theme_dark": MessageLookupByLibrary.simpleMessage("Σκούρο"),
      "theme_dark_detail":
          MessageLookupByLibrary.simpleMessage("Πάντα σκοτεινό"),
      "theme_dim": MessageLookupByLibrary.simpleMessage("Αμυδρό"),
      "theme_dim_detail": MessageLookupByLibrary.simpleMessage(
        "Πιο απαλό σκούρο, μπλε-γκρι αντί για μαύρο",
      ),
      "theme_light": MessageLookupByLibrary.simpleMessage("Φωτεινό"),
      "theme_light_detail":
          MessageLookupByLibrary.simpleMessage("Πάντα φωτεινό"),
      "theme_system": MessageLookupByLibrary.simpleMessage("Σύστημα"),
      "theme_system_detail": MessageLookupByLibrary.simpleMessage(
        "Ακολουθεί την ρύθμιση φωτεινού/σκοτεινού του τηλεφώνου",
      ),
      "translate": MessageLookupByLibrary.simpleMessage("Μετάφραση"),
      "translationNotBuiltYet": MessageLookupByLibrary.simpleMessage(
        "Η μετάφραση δεν έχει ακόμα υλοποιηθεί. Τίποτα στο feed σας δεν μεταφράζεται σήμερα· αυτό θα θυμάται όταν λειτουργήσει.",
      ),
      "translation_description": MessageLookupByLibrary.simpleMessage(
          "Αυτό αλλάζει τις λέξεις του ίδιου του Kyron, τα μέρη της διεπαφής που σχεδιάζει το ίδιο το Flutter, τις ημερομηνίες και τους αριθμούς, καθώς και την κατεύθυνση διάταξης της εφαρμογής για γλώσσες που γράφονται από δεξιά προς τα αριστερά."),
      "tryAgain": MessageLookupByLibrary.simpleMessage("Δοκιμάστε ξανά"),
      "ui_about_privacy_policy": MessageLookupByLibrary.simpleMessage(
        "Πολιτική Απορρήτου",
      ),
      "ui_about_terms_of_service": MessageLookupByLibrary.simpleMessage(
        "Όροι Παροχής Υπηρεσιών",
      ),
      "ui_account": MessageLookupByLibrary.simpleMessage("Λογαριασμός"),
      "ui_after": MessageLookupByLibrary.simpleMessage("Μετά"),
      "ui_app_device":
          MessageLookupByLibrary.simpleMessage("Εφαρμογή & Συσκευή"),
      "ui_appeal_hint": MessageLookupByLibrary.simpleMessage(
          "Παρέθεσα την απάτη για να προειδοποιήσω τους άλλους."),
      "ui_appeal_intro": MessageLookupByLibrary.simpleMessage(
          "Εξηγήστε γιατί πιστεύετε ότι η απόφαση ήταν λάθος: τι εννοούσε η ανάρτηση, τι μπορεί να παρέλειψε η ομάδα ή γιατί ο κανόνας δεν ταιριάζει. Τη διαβάζει κάποιος άλλος, όχι αυτός που αποφάσισε."),
      "ui_appeal_label": MessageLookupByLibrary.simpleMessage("Η έφεσή σας"),
      "ui_appeal_rules": MessageLookupByLibrary.simpleMessage(
          "Γράψτε τουλάχιστον \$count χαρακτήρες. Μπορείτε να κάνετε έφεση σε κάθε απόφαση μία φορά."),
      "ui_appeal_send": MessageLookupByLibrary.simpleMessage("Αποστολή έφεσης"),
      "ui_appeal_sent": MessageLookupByLibrary.simpleMessage(
          "Η έφεση στάλθηκε. Θα λάβετε ειδοποίηση όταν ληφθεί απόφαση."),
      "ui_appeal_title": MessageLookupByLibrary.simpleMessage(
          "Έφεση για την υπόθεση \$number"),
      "ui_appearance": MessageLookupByLibrary.simpleMessage("Εμφάνιση"),
      "ui_appearance_detail": MessageLookupByLibrary.simpleMessage(
        "Φωτεινό, σκοτεινό, ή ό,τι έχει ρυθμιστεί στο τηλέφωνο",
      ),
      "ui_before": MessageLookupByLibrary.simpleMessage("Πριν"),
      "ui_block_detail": MessageLookupByLibrary.simpleMessage(
        "Κανείς από τους δύο δεν θα βλέπει τον άλλον στο Kyron, και οποιαδήποτε ακολουθία μεταξύ σας αφαιρείται. Δεν ειδοποιούνται.",
      ),
      "ui_carrying": MessageLookupByLibrary.simpleMessage("Κουβαλώντας"),
      "ui_cchat_about": MessageLookupByLibrary.simpleMessage(
          "Σε τι χρησιμεύει (προαιρετικό)"),
      "ui_cchat_announcements": MessageLookupByLibrary.simpleMessage(
          "Μόνο οι συντονιστές μπορούν να γράφουν"),
      "ui_cchat_announcements_detail": MessageLookupByLibrary.simpleMessage(
          "Για ανακοινώσεις. Όλοι στην κοινότητα μπορούν ακόμα να διαβάζουν και να αντιδρούν."),
      "ui_cchat_attach": MessageLookupByLibrary.simpleMessage(
          "Προσθήκη φωτογραφίας ή δημοσκόπησης"),
      "ui_cchat_attach_gallery":
          MessageLookupByLibrary.simpleMessage("Φωτογραφίες και βίντεο"),
      "ui_cchat_close":
          MessageLookupByLibrary.simpleMessage("Κλείσιμο συνομιλίας"),
      "ui_cchat_close_detail": MessageLookupByLibrary.simpleMessage(
          "Κανείς δεν θα μπορεί να διαβάσει ή να γράψει σε αυτήν. Δεν αναιρείται."),
      "ui_cchat_close_title": MessageLookupByLibrary.simpleMessage(
          "Κλείσιμο αυτής της συνομιλίας;"),
      "ui_cchat_copied": MessageLookupByLibrary.simpleMessage("Αντιγράφηκε"),
      "ui_cchat_delete_other": MessageLookupByLibrary.simpleMessage(
          "Το μήνυμα αφαιρείται για όλους. Το Kyron κρατά ένα αντίγραφο για έλεγχο."),
      "ui_cchat_delete_own": MessageLookupByLibrary.simpleMessage(
          "Το μήνυμα αφαιρείται για όλους στη συνομιλία."),
      "ui_cchat_edit":
          MessageLookupByLibrary.simpleMessage("Επεξεργασία συνομιλίας"),
      "ui_cchat_edit_message":
          MessageLookupByLibrary.simpleMessage("Επεξεργασία"),
      "ui_cchat_edited": MessageLookupByLibrary.simpleMessage("επεξεργασμένο"),
      "ui_cchat_editing":
          MessageLookupByLibrary.simpleMessage("Επεξεργάζεστε το μήνυμά σας"),
      "ui_cchat_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατό να ανοίξει αυτή η συνομιλία."),
      "ui_cchat_heading": MessageLookupByLibrary.simpleMessage("Συνομιλίες"),
      "ui_cchat_join":
          MessageLookupByLibrary.simpleMessage("Συμμετοχή στη συνομιλία"),
      "ui_cchat_join_community": MessageLookupByLibrary.simpleMessage(
          "Γίνετε μέλος της κοινότητας για να βλέπετε τις συνομιλίες της και να συμμετέχετε."),
      "ui_cchat_joined": MessageLookupByLibrary.simpleMessage("Μέλη: \$count"),
      "ui_cchat_leave":
          MessageLookupByLibrary.simpleMessage("Αποχώρηση από τη συνομιλία"),
      "ui_cchat_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Μπορείτε ακόμα να τη διαβάζετε όσο είστε στην κοινότητα."),
      "ui_cchat_moderators_only": MessageLookupByLibrary.simpleMessage(
          "Εδώ μπορούν να γράφουν μόνο ο ιδιοκτήτης και οι συντονιστές."),
      "ui_cchat_mute": MessageLookupByLibrary.simpleMessage("Σίγαση"),
      "ui_cchat_mute_detail": MessageLookupByLibrary.simpleMessage(
          "Χωρίς ειδοποιήσεις από αυτή, και δεν μετράει στα Μηνύματα."),
      "ui_cchat_name": MessageLookupByLibrary.simpleMessage("Όνομα συνομιλίας"),
      "ui_cchat_new": MessageLookupByLibrary.simpleMessage("Νέα συνομιλία"),
      "ui_cchat_none": MessageLookupByLibrary.simpleMessage(
          "Δεν υπάρχουν ακόμα συνομιλίες."),
      "ui_cchat_none_mod": MessageLookupByLibrary.simpleMessage(
          "Δεν υπάρχουν ακόμα συνομιλίες. Ανοίξτε μία για την κοινότητα."),
      "ui_cchat_not_encrypted": MessageLookupByLibrary.simpleMessage(
          "Οι συνομιλίες κοινότητας δεν έχουν κρυπτογράφηση από άκρο σε άκρο. Οι συντονιστές της κοινότητας και το Kyron μπορούν να τις διαβάσουν."),
      "ui_cchat_pin":
          MessageLookupByLibrary.simpleMessage("Καρφίτσωμα στην κορυφή"),
      "ui_cchat_poll_add":
          MessageLookupByLibrary.simpleMessage("Προσθήκη απάντησης"),
      "ui_cchat_poll_close":
          MessageLookupByLibrary.simpleMessage("Κλείσιμο δημοσκόπησης"),
      "ui_cchat_poll_closed": MessageLookupByLibrary.simpleMessage("Έκλεισε"),
      "ui_cchat_poll_detail": MessageLookupByLibrary.simpleMessage(
          "Όλοι βλέπουν πόσοι επέλεξαν κάθε απάντηση, ποτέ ποιοι."),
      "ui_cchat_poll_multiple": MessageLookupByLibrary.simpleMessage(
          "Να επιτρέπονται πολλές επιλογές"),
      "ui_cchat_poll_new":
          MessageLookupByLibrary.simpleMessage("Νέα δημοσκόπηση"),
      "ui_cchat_poll_one": MessageLookupByLibrary.simpleMessage("Επιλέξτε μία"),
      "ui_cchat_poll_option":
          MessageLookupByLibrary.simpleMessage("Απάντηση \$n"),
      "ui_cchat_poll_preview":
          MessageLookupByLibrary.simpleMessage("Δημοσκόπηση: \$question"),
      "ui_cchat_poll_question": MessageLookupByLibrary.simpleMessage("Ερώτηση"),
      "ui_cchat_poll_repeated": MessageLookupByLibrary.simpleMessage(
          "Κάθε απάντηση μπορεί να υπάρχει μία φορά σε μια δημοσκόπηση."),
      "ui_cchat_poll_several":
          MessageLookupByLibrary.simpleMessage("Επιλέξτε μία ή περισσότερες"),
      "ui_cchat_poll_voters":
          MessageLookupByLibrary.simpleMessage("Απάντησαν: \$count"),
      "ui_cchat_search": MessageLookupByLibrary.simpleMessage(
          "Αναζήτηση σε αυτή τη συνομιλία"),
      "ui_cchat_search_hint": MessageLookupByLibrary.simpleMessage(
          "Αναζήτηση σε αυτή τη συνομιλία"),
      "ui_cchat_search_none":
          MessageLookupByLibrary.simpleMessage("Δεν βρέθηκε τίποτα."),
      "ui_cchat_shut": MessageLookupByLibrary.simpleMessage(
          "Δεν μπορείτε πλέον να βλέπετε αυτή τη συνομιλία."),
      "ui_cchat_slow": MessageLookupByLibrary.simpleMessage("Αργή λειτουργία"),
      "ui_cchat_slow_detail": MessageLookupByLibrary.simpleMessage(
          "Πόσο περιμένει κανείς ανάμεσα στα μηνύματα. Δεν ισχύει για συντονιστές."),
      "ui_cchat_slow_hour": MessageLookupByLibrary.simpleMessage("1 ώρα"),
      "ui_cchat_slow_minutes":
          MessageLookupByLibrary.simpleMessage("\$n λεπτά"),
      "ui_cchat_slow_mode": MessageLookupByLibrary.simpleMessage(
          "Αργή λειτουργία: ένα μήνυμα κάθε \$seconds δευτερόλεπτα"),
      "ui_cchat_slow_off": MessageLookupByLibrary.simpleMessage("Ανενεργή"),
      "ui_cchat_slow_seconds":
          MessageLookupByLibrary.simpleMessage("\$n δευτερόλεπτα"),
      "ui_cchat_spectator": MessageLookupByLibrary.simpleMessage(
          "Ως θεατής μπορείτε να διαβάζετε και να αντιδράτε. Γίνετε μέλος για να γράψετε."),
      "ui_cchat_too_far": MessageLookupByLibrary.simpleMessage(
          "Αυτό το μήνυμα είναι πολύ παλιό για να εμφανιστεί."),
      "ui_cchat_too_large": MessageLookupByLibrary.simpleMessage(
          "Κάτι που επιλέξατε είναι πολύ μεγάλο για αποστολή και παραλείφθηκε."),
      "ui_cchat_unmute":
          MessageLookupByLibrary.simpleMessage("Κατάργηση σίγασης"),
      "ui_cchat_unpin": MessageLookupByLibrary.simpleMessage("Ξεκαρφίτσωμα"),
      "ui_cchat_voice": MessageLookupByLibrary.simpleMessage(
          "Ηχογράφηση φωνητικού μηνύματος"),
      "ui_cchat_you": MessageLookupByLibrary.simpleMessage("Εσείς"),
      "ui_communities": MessageLookupByLibrary.simpleMessage("Κοινότητες"),
      "ui_communities_screen_what_is_it_for_optional_39b687":
          MessageLookupByLibrary.simpleMessage(
              "Για τι προορίζεται; (προαιρετικό)"),
      "ui_community_posts": MessageLookupByLibrary.simpleMessage("Αναρτήσεις:"),
      "ui_content_display": MessageLookupByLibrary.simpleMessage(
        "Περιεχόμενο & Εμφάνιση",
      ),
      "ui_could_not_load_feed": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση της ροής σας",
      ),
      "ui_could_not_load_liked_posts": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των δημοσιεύσεων που σας άρεσαν",
      ),
      "ui_could_not_load_profile": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση του προφίλ σας",
      ),
      "ui_could_not_load_saved_posts": MessageLookupByLibrary.simpleMessage(
        "Δεν ήταν δυνατή η φόρτωση των αποθηκευμένων σας δημοσιεύσεων",
      ),
      "ui_decentralized_id":
          MessageLookupByLibrary.simpleMessage("Αποκεντρωμένο αναγνωριστικό"),
      "ui_diagnostics": MessageLookupByLibrary.simpleMessage("Διαγνωστικά"),
      "ui_dm_groups": MessageLookupByLibrary.simpleMessage("Ομάδες"),
      "ui_dm_groups_none": MessageLookupByLibrary.simpleMessage("Καμία ομάδα"),
      "ui_dm_groups_none_detail": MessageLookupByLibrary.simpleMessage(
          "Εδώ εμφανίζονται οι ομάδες στις οποίες είστε μέλος και οι συνομιλίες κοινοτήτων στις οποίες συμμετέχετε."),
      "ui_dm_pin_limit": MessageLookupByLibrary.simpleMessage(
          "Μπορείτε να καρφιτσώσετε έως \$count συνομιλίες. Ξεκαρφιτσώστε πρώτα μία."),
      "ui_dm_pinned": MessageLookupByLibrary.simpleMessage("Καρφιτσωμένη"),
      "ui_drawer_liked": MessageLookupByLibrary.simpleMessage("Μου αρέσουν"),
      "ui_drawer_saved": MessageLookupByLibrary.simpleMessage("Αποθηκευμένα"),
      "ui_feed_empty": MessageLookupByLibrary.simpleMessage("Τίποτα εδώ ακόμα"),
      "ui_feed_following_detail": MessageLookupByLibrary.simpleMessage(
        "Ακολουθήστε μερικούς λογαριασμούς και οι δημοσιεύσεις τους θα εμφανιστούν εδώ.",
      ),
      "ui_feed_following_empty": MessageLookupByLibrary.simpleMessage(
        "Τίποτα από τους ανθρώπους που ακολουθείτε",
      ),
      "ui_feed_for_you_detail": MessageLookupByLibrary.simpleMessage(
        "Οι δημοσιεύσεις θα εμφανίζονται εδώ καθώς οι άνθρωποι τις γράφουν.",
      ),
      "ui_feed_signal_fading":
          MessageLookupByLibrary.simpleMessage("Εξασθενεί"),
      "ui_feed_signal_less":
          MessageLookupByLibrary.simpleMessage("Δεν ενδιαφέρομαι"),
      "ui_feed_signal_more": MessageLookupByLibrary.simpleMessage(
          "Εμφάνιση περισσότερων παρόμοιων"),
      "ui_feed_signal_removed":
          MessageLookupByLibrary.simpleMessage("Αφαιρέθηκε"),
      "ui_feed_signals":
          MessageLookupByLibrary.simpleMessage("Τα σήματα της ροής σας"),
      "ui_feed_signals_empty": MessageLookupByLibrary.simpleMessage(
          "Πατήστε Εμφάνιση περισσότερων παρόμοιων αναρτήσεων ή Δεν με ενδιαφέρει σε μια ανάρτηση και θα εμφανιστεί εδώ."),
      "ui_feed_signals_empty_title":
          MessageLookupByLibrary.simpleMessage("Τίποτα ακόμα"),
      "ui_feed_signals_help": MessageLookupByLibrary.simpleMessage(
          "Τι λένε στις ροές σας το Εμφάνιση περισσότερων και το Δεν ενδιαφέρομαι"),
      "ui_feed_signals_intro": MessageLookupByLibrary.simpleMessage(
          "Διαμορφώνουν την Αρχική και την Εξερεύνηση, κυρίως με βάση το θέμα κάθε ανάρτησης. Το καθένα εξασθενεί στο μισό κάθε μήνα και παύει να μετρά μετά από έξι. Αφαιρέστε ένα για να το σταματήσετε τώρα."),
      "ui_feed_videos_detail": MessageLookupByLibrary.simpleMessage(
        "Οι δημοσιεύσεις που περιέχουν κλιπ θα εμφανιστούν εδώ.",
      ),
      "ui_feed_videos_empty": MessageLookupByLibrary.simpleMessage(
        "Δεν υπάρχουν βίντεο ακόμη",
      ),
      "ui_feedback": MessageLookupByLibrary.simpleMessage("Σχόλια"),
      "ui_find_people_on_kyron": MessageLookupByLibrary.simpleMessage(
        "Βρείτε άτομα στο Kyron",
      ),
      "ui_from_account": MessageLookupByLibrary.simpleMessage(
        "Από έναν λογαριασμό",
      ),
      "ui_group_add": MessageLookupByLibrary.simpleMessage("Προσθήκη ατόμων"),
      "ui_group_add_action": MessageLookupByLibrary.simpleMessage("Προσθήκη"),
      "ui_group_add_name":
          MessageLookupByLibrary.simpleMessage("Προσθήκη ονόματος ομάδας"),
      "ui_group_dismiss": MessageLookupByLibrary.simpleMessage("Απόρριψη"),
      "ui_group_e2ee": MessageLookupByLibrary.simpleMessage(
          "Τα μηνύματα σε αυτή την ομάδα είναι κρυπτογραφημένα από άκρο σε άκρο, όπως κάθε άλλη συνομιλία."),
      "ui_group_event_added":
          MessageLookupByLibrary.simpleMessage("\$actor πρόσθεσε: \$users"),
      "ui_group_event_admin": MessageLookupByLibrary.simpleMessage(
          "\$actor έκανε διαχειριστή: \$users"),
      "ui_group_event_created":
          MessageLookupByLibrary.simpleMessage("\$actor δημιούργησε την ομάδα"),
      "ui_group_event_join_member": MessageLookupByLibrary.simpleMessage(
          "\$actor όρισε τα νέα άτομα να μπαίνουν ως μέλη"),
      "ui_group_event_join_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor όρισε τα νέα άτομα να μπαίνουν ως θεατές"),
      "ui_group_event_left":
          MessageLookupByLibrary.simpleMessage("\$actor αποχώρησε"),
      "ui_group_event_member":
          MessageLookupByLibrary.simpleMessage("\$actor έκανε μέλος: \$users"),
      "ui_group_event_owner": MessageLookupByLibrary.simpleMessage(
          "\$actor παρέδωσε την ιδιοκτησία σε: \$users"),
      "ui_group_event_removed":
          MessageLookupByLibrary.simpleMessage("\$actor αφαίρεσε: \$users"),
      "ui_group_event_renamed": MessageLookupByLibrary.simpleMessage(
          "\$actor μετονόμασε την ομάδα σε \$title"),
      "ui_group_event_spectator":
          MessageLookupByLibrary.simpleMessage("\$actor έκανε θεατή: \$users"),
      "ui_group_full": MessageLookupByLibrary.simpleMessage(
          "Μια ομάδα μπορεί να έχει έως \$count άτομα."),
      "ui_group_hand_raised": MessageLookupByLibrary.simpleMessage(
          "Το χέρι σηκώθηκε. Οι διαχειριστές ενημερώθηκαν."),
      "ui_group_hands":
          MessageLookupByLibrary.simpleMessage("\$count ζητούν να γράψουν"),
      "ui_group_hands_heading":
          MessageLookupByLibrary.simpleMessage("Ζητούν να γράψουν"),
      "ui_group_join_spectators": MessageLookupByLibrary.simpleMessage(
          "Όσοι προστίθενται αργότερα μπαίνουν ως θεατές"),
      "ui_group_leave":
          MessageLookupByLibrary.simpleMessage("Αποχώρηση από την ομάδα"),
      "ui_group_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Φεύγει από τη λίστα σου και δεν θα βλέπεις τι λέγεται μετά. Κάποιος θα έπρεπε να σε προσθέσει ξανά."),
      "ui_group_leave_title":
          MessageLookupByLibrary.simpleMessage("Αποχώρηση από αυτή την ομάδα;"),
      "ui_group_let_write": MessageLookupByLibrary.simpleMessage("Να γράφει"),
      "ui_group_lower_hand":
          MessageLookupByLibrary.simpleMessage("Κατέβασμα χεριού"),
      "ui_group_make_admin":
          MessageLookupByLibrary.simpleMessage("Ορισμός διαχειριστή"),
      "ui_group_make_owner":
          MessageLookupByLibrary.simpleMessage("Ορισμός ιδιοκτήτη"),
      "ui_group_make_spectator":
          MessageLookupByLibrary.simpleMessage("Ορισμός θεατή"),
      "ui_group_member_count":
          MessageLookupByLibrary.simpleMessage("\$count μέλη"),
      "ui_group_members": MessageLookupByLibrary.simpleMessage("Μέλη"),
      "ui_group_name": MessageLookupByLibrary.simpleMessage("Όνομα ομάδας"),
      "ui_group_name_first":
          MessageLookupByLibrary.simpleMessage("Δώστε πρώτα όνομα στην ομάδα."),
      "ui_group_new": MessageLookupByLibrary.simpleMessage(
          "Δημιουργία ομαδικής συνομιλίας"),
      "ui_group_owner_detail": MessageLookupByLibrary.simpleMessage(
          "Υπάρχει ένας ιδιοκτήτης. Θα παραμείνεις διαχειριστής."),
      "ui_group_owner_title":
          MessageLookupByLibrary.simpleMessage("Να γίνει \$name ιδιοκτήτης;"),
      "ui_group_raise_hand":
          MessageLookupByLibrary.simpleMessage("Σήκωσε το χέρι"),
      "ui_group_remove":
          MessageLookupByLibrary.simpleMessage("Αφαίρεση από την ομάδα"),
      "ui_group_remove_admin":
          MessageLookupByLibrary.simpleMessage("Αφαίρεση ως διαχειριστή"),
      "ui_group_removed": MessageLookupByLibrary.simpleMessage(
          "Δεν είσαι πια σε αυτή την ομάδα."),
      "ui_group_rename": MessageLookupByLibrary.simpleMessage("Μετονομασία"),
      "ui_group_role_admin":
          MessageLookupByLibrary.simpleMessage("Διαχειριστής"),
      "ui_group_role_member": MessageLookupByLibrary.simpleMessage("Μέλος"),
      "ui_group_role_spectator": MessageLookupByLibrary.simpleMessage("Θεατής"),
      "ui_group_spectator_note": MessageLookupByLibrary.simpleMessage(
          "Ως θεατής, εδώ μπορείς να διαβάζεις και να αντιδράς."),
      "ui_group_spectators_detail": MessageLookupByLibrary.simpleMessage(
          "Οι θεατές μπορούν να διαβάζουν, να αντιδρούν και να σηκώνουν το χέρι για να ζητήσουν να γράψουν."),
      "ui_group_suggested": MessageLookupByLibrary.simpleMessage("Προτάσεις"),
      "ui_group_view_profile":
          MessageLookupByLibrary.simpleMessage("Προβολή προφίλ"),
      "ui_group_you": MessageLookupByLibrary.simpleMessage("εσύ"),
      "ui_group_you_spectate":
          MessageLookupByLibrary.simpleMessage("Είσαι θεατής"),
      "ui_help": MessageLookupByLibrary.simpleMessage("Βοήθεια"),
      "ui_interest_noted": MessageLookupByLibrary.simpleMessage(
        "Σημειώθηκε. Αυτό βοηθάει στο να καθοριστεί τι σας εμφανίζεται.",
      ),
      "ui_join": MessageLookupByLibrary.simpleMessage("Γίνε μέλος"),
      "ui_joined": MessageLookupByLibrary.simpleMessage("Εγγράφηκε"),
      "ui_language": MessageLookupByLibrary.simpleMessage("Γλώσσα"),
      "ui_language_detail":
          MessageLookupByLibrary.simpleMessage("Επιλέξτε γλώσσα"),
      "ui_legal": MessageLookupByLibrary.simpleMessage("Νομικά"),
      "ui_like": MessageLookupByLibrary.simpleMessage("Μου αρέσει"),
      "ui_liked_posts": MessageLookupByLibrary.simpleMessage(
        "Δημοσιεύσεις που σας άρεσαν",
      ),
      "ui_liked_posts_detail": MessageLookupByLibrary.simpleMessage(
        "Οι δημοσιεύσεις που σας αρέσουν εμφανίζονται εδώ, από τις πιο πρόσφατες πρώτες.",
      ),
      "ui_link_copied": MessageLookupByLibrary.simpleMessage(
        "Ο σύνδεσμος αντιγράφηκε",
      ),
      "ui_mute_detail": MessageLookupByLibrary.simpleMessage(
        "Θα σταματήσετε να βλέπετε τις δημοσιεύσεις τους. Δεν ειδοποιούνται.",
      ),
      "ui_no_likes_yet": MessageLookupByLibrary.simpleMessage(
        "Κανένα 'μου αρέσει' ακόμη",
      ),
      "ui_no_posts_match_filters": MessageLookupByLibrary.simpleMessage(
        "Καμία ανάρτηση δεν ταιριάζει με αυτά τα φίλτρα.",
      ),
      "ui_nothing_saved_yet": MessageLookupByLibrary.simpleMessage(
        "Δεν έχετε αποθηκεύσει τίποτα ακόμη",
      ),
      "ui_notif_account_update":
          MessageLookupByLibrary.simpleMessage("Ο λογαριασμός σας ενημερώθηκε"),
      "ui_notif_appeal_accepted": MessageLookupByLibrary.simpleMessage(
          "Η έφεσή σας για την υπόθεση \$number έγινε δεκτή"),
      "ui_notif_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "Εξετάσαμε ξανά την έφεσή σας για την υπόθεση \$number και η απόφαση ισχύει"),
      "ui_notif_banned": MessageLookupByLibrary.simpleMessage(
          "Ο λογαριασμός σας αποκλείστηκε οριστικά"),
      "ui_notif_case":
          MessageLookupByLibrary.simpleMessage("Υπόθεση \$number · \$rule"),
      "ui_notif_followed":
          MessageLookupByLibrary.simpleMessage("σας ακολουθεί"),
      "ui_notif_liked": MessageLookupByLibrary.simpleMessage(
          "έκανε «μου αρέσει» στην ανάρτησή σας"),
      "ui_notif_mentioned": MessageLookupByLibrary.simpleMessage("σας ανέφερε"),
      "ui_notif_no_mentions":
          MessageLookupByLibrary.simpleMessage("Δεν υπάρχουν ακόμα αναφορές"),
      "ui_notif_no_mentions_detail": MessageLookupByLibrary.simpleMessage(
          "Όταν κάποιος γράψει το @όνομά σας σε μια ανάρτηση ή απάντηση, θα εμφανιστεί εδώ."),
      "ui_notif_older": MessageLookupByLibrary.simpleMessage("Παλαιότερα"),
      "ui_notif_removed_message": MessageLookupByLibrary.simpleMessage(
          "Το μήνυμά σας σε συνομιλία κοινότητας αφαιρέθηκε"),
      "ui_notif_removed_other": MessageLookupByLibrary.simpleMessage(
          "Κάτι που δημοσιεύσατε αφαιρέθηκε"),
      "ui_notif_removed_post":
          MessageLookupByLibrary.simpleMessage("Η ανάρτησή σας αφαιρέθηκε"),
      "ui_notif_removed_reply":
          MessageLookupByLibrary.simpleMessage("Η απάντησή σας αφαιρέθηκε"),
      "ui_notif_replied":
          MessageLookupByLibrary.simpleMessage("απάντησε στην ανάρτησή σας"),
      "ui_notif_report_actioned": MessageLookupByLibrary.simpleMessage(
          "Λάβαμε μέτρα για κάτι που αναφέρατε. Ευχαριστούμε που μας ενημερώσατε."),
      "ui_notif_report_dismissed": MessageLookupByLibrary.simpleMessage(
          "Εξετάσαμε κάτι που αναφέρατε και δεν διαπιστώσαμε παραβίαση των κανόνων μας."),
      "ui_notif_reported_for":
          MessageLookupByLibrary.simpleMessage("Αναφέρθηκε για: \$reason"),
      "ui_notif_reposted":
          MessageLookupByLibrary.simpleMessage("κοινοποίησε την ανάρτησή σας"),
      "ui_notif_reversed": MessageLookupByLibrary.simpleMessage(
          "Ανακαλέσαμε την υπόθεση \$number"),
      "ui_notif_suspended": MessageLookupByLibrary.simpleMessage(
          "Ο λογαριασμός σας είναι σε αναστολή"),
      "ui_notif_suspended_until": MessageLookupByLibrary.simpleMessage(
          "Ο λογαριασμός σας είναι σε αναστολή έως \$date"),
      "ui_notif_tab_all": MessageLookupByLibrary.simpleMessage("Όλες"),
      "ui_notif_tab_follows": MessageLookupByLibrary.simpleMessage("Ακόλουθοι"),
      "ui_notif_tab_likes":
          MessageLookupByLibrary.simpleMessage("«Μου αρέσει»"),
      "ui_notif_tab_mentions": MessageLookupByLibrary.simpleMessage("Αναφορές"),
      "ui_notif_tab_replies":
          MessageLookupByLibrary.simpleMessage("Απαντήσεις"),
      "ui_notif_this_week":
          MessageLookupByLibrary.simpleMessage("Αυτή την εβδομάδα"),
      "ui_notif_today": MessageLookupByLibrary.simpleMessage("Σήμερα"),
      "ui_notif_warned": MessageLookupByLibrary.simpleMessage(
          "Ο λογαριασμός σας έλαβε προειδοποίηση"),
      "ui_notif_yesterday": MessageLookupByLibrary.simpleMessage("Χθες"),
      "ui_onboard_step3_screen_finish_5c0ad8":
          MessageLookupByLibrary.simpleMessage(
        "Ολοκλήρωση",
      ),
      "ui_onboard_step3_screen_skip_7b13d8":
          MessageLookupByLibrary.simpleMessage(
        "Παράλειψη",
      ),
      "ui_once_already":
          MessageLookupByLibrary.simpleMessage("Έχει ήδη ανοιχτεί."),
      "ui_once_expired": MessageLookupByLibrary.simpleMessage("Έληξε"),
      "ui_once_failed":
          MessageLookupByLibrary.simpleMessage("Δεν ήταν δυνατό να ανοίξει."),
      "ui_once_hint": MessageLookupByLibrary.simpleMessage(
          "Ανοίγει μία φορά και μετά διαγράφεται από το Kyron."),
      "ui_once_label": MessageLookupByLibrary.simpleMessage("Προβολή μία φορά"),
      "ui_once_opened": MessageLookupByLibrary.simpleMessage("Ανοίχτηκε"),
      "ui_once_opened_by": MessageLookupByLibrary.simpleMessage(
          "Το άνοιξαν \$count από \$total"),
      "ui_once_own": MessageLookupByLibrary.simpleMessage(
          "Μόνο όσοι το έλαβαν από σένα μπορούν να το ανοίξουν, μία φορά."),
      "ui_once_send":
          MessageLookupByLibrary.simpleMessage("Αποστολή για προβολή μία φορά"),
      "ui_once_tap": MessageLookupByLibrary.simpleMessage("Πάτησε για προβολή"),
      "ui_pause": MessageLookupByLibrary.simpleMessage("Παύση"),
      "ui_play": MessageLookupByLibrary.simpleMessage("Αναπαραγωγή"),
      "ui_post_delete_detail": MessageLookupByLibrary.simpleMessage(
        "Αφαιρείται από το προφίλ σας και από τη ροή όλων των άλλων. Οι απαντήσεις σε αυτήν αφαιρούνται μαζί της.",
      ),
      "ui_post_deleted": MessageLookupByLibrary.simpleMessage(
        "Δημοσίευση διαγράφηκε",
      ),
      "ui_post_hidden": MessageLookupByLibrary.simpleMessage(
        "Δημοσίευση αποκρύφθηκε",
      ),
      "ui_post_text_copied": MessageLookupByLibrary.simpleMessage(
        "Το κείμενο της δημοσίευσης αντιγράφηκε",
      ),
      "ui_posted_between": MessageLookupByLibrary.simpleMessage(
        "Δημοσιεύτηκε μεταξύ",
      ),
      "ui_posts_hidden": MessageLookupByLibrary.simpleMessage(
        "Αποκρύφθηκε. Θα σας δείχνουμε λιγότερα παρόμοια.",
      ),
      "ui_preferences": MessageLookupByLibrary.simpleMessage("Προτιμήσεις"),
      "ui_privacy": MessageLookupByLibrary.simpleMessage("Απόρρητο"),
      "ui_report_add": MessageLookupByLibrary.simpleMessage(
          "Θέλετε να προσθέσετε κάτι; (προαιρετικό)"),
      "ui_report_follow_up": MessageLookupByLibrary.simpleMessage(
          "Θα λάβετε ειδοποίηση όταν αποφασίσει η ομάδα και μπορείτε να το παρακολουθείτε στις Αναφορές σας."),
      "ui_report_mute_block": MessageLookupByLibrary.simpleMessage(
          "Αν θέλετε επίσης να μη βλέπετε πια αυτό το άτομο, κάντε σίγαση ή αποκλεισμό από το ίδιο μενού."),
      "ui_report_once": MessageLookupByLibrary.simpleMessage(
          "Αν αναφέρετε το ίδιο πράγμα δύο φορές, δεν αποκτά μεγαλύτερο βάρος: κρατάμε μία αναφορά ανά άτομο."),
      "ui_report_private": MessageLookupByLibrary.simpleMessage(
          "Η αναφορά σας δεν κοινοποιείται στο άτομο. Κρατάμε αντίγραφο αυτού που αναφέρατε, ώστε να μπορεί να ελεγχθεί ακόμη κι αν διαγραφεί."),
      "ui_report_received": MessageLookupByLibrary.simpleMessage(
          "Η αναφορά σας ελήφθη και περιμένει έλεγχο. Δεν λέμε στο άτομο ποιος το ανέφερε."),
      "ui_report_see_reports":
          MessageLookupByLibrary.simpleMessage("Δείτε τις αναφορές σας"),
      "ui_report_tell_us":
          MessageLookupByLibrary.simpleMessage("Πείτε μας τι δεν πάει καλά"),
      "ui_report_thanks": MessageLookupByLibrary.simpleMessage(
          "Ευχαριστούμε που μας ενημερώσατε"),
      "ui_report_what_account": MessageLookupByLibrary.simpleMessage(
          "Τι δεν πάει καλά με τον λογαριασμό \$name;"),
      "ui_report_what_message": MessageLookupByLibrary.simpleMessage(
          "Τι δεν πάει καλά με αυτό το μήνυμα;"),
      "ui_report_what_post": MessageLookupByLibrary.simpleMessage(
          "Τι δεν πάει καλά με αυτή την ανάρτηση;"),
      "ui_report_what_reply": MessageLookupByLibrary.simpleMessage(
          "Τι δεν πάει καλά με αυτή την απάντηση;"),
      "ui_reports_a_message": MessageLookupByLibrary.simpleMessage(
          "Ένα μήνυμα σε συνομιλία κοινότητας"),
      "ui_reports_a_post": MessageLookupByLibrary.simpleMessage("Μια ανάρτηση"),
      "ui_reports_a_reply":
          MessageLookupByLibrary.simpleMessage("Μια απάντηση"),
      "ui_reports_actioned":
          MessageLookupByLibrary.simpleMessage("Λήφθηκαν μέτρα"),
      "ui_reports_an_account":
          MessageLookupByLibrary.simpleMessage("Ένας λογαριασμός"),
      "ui_reports_decided_on":
          MessageLookupByLibrary.simpleMessage("Αποφασίστηκε \$date"),
      "ui_reports_dismissed":
          MessageLookupByLibrary.simpleMessage("Καμία παραβίαση κανόνων"),
      "ui_reports_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση των αναφορών σας"),
      "ui_reports_intro": MessageLookupByLibrary.simpleMessage(
          "Τι αναφέρατε τις τελευταίες 90 ημέρες και τι προέκυψε. Λαμβάνετε ειδοποίηση όταν αποφασίζει η ομάδα. Κανείς από όσους αναφέρετε δεν μαθαίνει ποιος τον ανέφερε."),
      "ui_reports_none": MessageLookupByLibrary.simpleMessage("Καμία αναφορά"),
      "ui_reports_none_detail": MessageLookupByLibrary.simpleMessage(
          "Όταν αναφέρετε μια ανάρτηση, μια απάντηση, ένα μήνυμα ή έναν λογαριασμό, εμφανίζεται εδώ μαζί με το τι προέκυψε."),
      "ui_reports_pending": MessageLookupByLibrary.simpleMessage("Υπό εξέταση"),
      "ui_reports_sent_on":
          MessageLookupByLibrary.simpleMessage("Αναφέρθηκε \$date"),
      "ui_reports_settings_help":
          MessageLookupByLibrary.simpleMessage("Τι αναφέρατε και τι προέκυψε"),
      "ui_reports_title":
          MessageLookupByLibrary.simpleMessage("Οι αναφορές σας"),
      "ui_rule_child_safety":
          MessageLookupByLibrary.simpleMessage("Ασφάλεια παιδιών"),
      "ui_rule_detail_child_safety": MessageLookupByLibrary.simpleMessage(
          "Οτιδήποτε θέτει σε κίνδυνο ή σεξουαλικοποιεί ανήλικους."),
      "ui_rule_detail_harassment": MessageLookupByLibrary.simpleMessage(
          "Στοχευμένη κακοποίηση, απειλές ή ανεπιθύμητη επαφή."),
      "ui_rule_detail_hate": MessageLookupByLibrary.simpleMessage(
          "Επιθέσεις σε ανθρώπους για το ποιοι είναι."),
      "ui_rule_detail_illegal_goods": MessageLookupByLibrary.simpleMessage(
          "Πώληση ή προώθηση κάτι παράνομου."),
      "ui_rule_detail_impersonation": MessageLookupByLibrary.simpleMessage(
          "Ανάληψη της ταυτότητας κάποιου άλλου."),
      "ui_rule_detail_intellectual_property":
          MessageLookupByLibrary.simpleMessage(
              "Χρησιμοποιεί το έργο ή το εμπορικό σας σήμα χωρίς άδεια."),
      "ui_rule_detail_misinformation": MessageLookupByLibrary.simpleMessage(
          "Παραπλανητικοί ισχυρισμοί για την υγεία, τις εκλογές ή γεγονότα."),
      "ui_rule_detail_self_harm": MessageLookupByLibrary.simpleMessage(
          "Ενθάρρυνση ή απεικόνιση αυτοτραυματισμού."),
      "ui_rule_detail_sexual_content": MessageLookupByLibrary.simpleMessage(
          "Σεξουαλικό περιεχόμενο χωρίς προειδοποίηση."),
      "ui_rule_detail_something_else": MessageLookupByLibrary.simpleMessage(
          "Τίποτα από τα παραπάνω. Πείτε μας τι δεν πάει καλά."),
      "ui_rule_detail_spam": MessageLookupByLibrary.simpleMessage(
          "Επαναλαμβανόμενη, παραπλανητική ή ανεπιθύμητη προώθηση."),
      "ui_rule_detail_violence": MessageLookupByLibrary.simpleMessage(
          "Απειλές βίας, εξύμνησή της ή υποκίνησή της."),
      "ui_rule_harassment":
          MessageLookupByLibrary.simpleMessage("Παρενόχληση ή εκφοβισμός"),
      "ui_rule_hate": MessageLookupByLibrary.simpleMessage("Ρητορική μίσους"),
      "ui_rule_illegal_goods":
          MessageLookupByLibrary.simpleMessage("Παράνομα προϊόντα ή υπηρεσίες"),
      "ui_rule_impersonation":
          MessageLookupByLibrary.simpleMessage("Πλαστοπροσωπία"),
      "ui_rule_intellectual_property":
          MessageLookupByLibrary.simpleMessage("Πνευματική ιδιοκτησία"),
      "ui_rule_misinformation":
          MessageLookupByLibrary.simpleMessage("Ψευδείς πληροφορίες"),
      "ui_rule_self_harm":
          MessageLookupByLibrary.simpleMessage("Αυτοκτονία ή αυτοτραυματισμός"),
      "ui_rule_sexual_content":
          MessageLookupByLibrary.simpleMessage("Περιεχόμενο για ενηλίκους"),
      "ui_rule_something_else":
          MessageLookupByLibrary.simpleMessage("Κάτι άλλο"),
      "ui_rule_spam":
          MessageLookupByLibrary.simpleMessage("Ανεπιθύμητο περιεχόμενο"),
      "ui_rule_violence": MessageLookupByLibrary.simpleMessage("Βία ή απειλές"),
      "ui_saved_posts": MessageLookupByLibrary.simpleMessage(
        "Αποθηκευμένες δημοσιεύσεις",
      ),
      "ui_saved_posts_detail": MessageLookupByLibrary.simpleMessage(
        "Πατήστε το εικονίδιο αρχειοθέτησης σε οποιαδήποτε δημοσίευση για να την κρατήσετε εδώ. Μόνο εσείς μπορείτε να δείτε ό,τι αποθηκεύετε.",
      ),
      "ui_search_by_handle_or_display_name":
          MessageLookupByLibrary.simpleMessage(
        "Αναζήτηση με όνομα χρήστη ή εμφανιζόμενο όνομα.",
      ),
      "ui_search_clear": MessageLookupByLibrary.simpleMessage("Εκκαθάριση"),
      "ui_search_everything_posted": MessageLookupByLibrary.simpleMessage(
        "Αναζήτηση σε όλες τις δημοσιεύσεις",
      ),
      "ui_search_filters": MessageLookupByLibrary.simpleMessage("Φίλτρα"),
      "ui_search_people":
          MessageLookupByLibrary.simpleMessage("Αναζήτηση ατόμων"),
      "ui_search_posts": MessageLookupByLibrary.simpleMessage(
        "Αναζήτηση δημοσιεύσεων",
      ),
      "ui_settings": MessageLookupByLibrary.simpleMessage("Ρυθμίσεις"),
      "ui_settings_app_device": MessageLookupByLibrary.simpleMessage(
        "Εφαρμογή & Συσκευή",
      ),
      "ui_settings_content_display": MessageLookupByLibrary.simpleMessage(
        "Περιεχόμενο & Εμφάνιση",
      ),
      "ui_settings_data_saver": MessageLookupByLibrary.simpleMessage(
        "Εξοικονόμηση Δεδομένων",
      ),
      "ui_settings_feedback_detail": MessageLookupByLibrary.simpleMessage(
        "Πείτε μας τη γνώμη σας",
      ),
      "ui_settings_help_articles": MessageLookupByLibrary.simpleMessage(
        "Περιηγηθείτε σε άρθρα βοήθειας",
      ),
      "ui_settings_language_detail": MessageLookupByLibrary.simpleMessage(
        "Επιλέξτε τη γλώσσα σας",
      ),
      "ui_settings_muted_blocked": MessageLookupByLibrary.simpleMessage(
        "Άτομα που έχετε θέσει σε σίγαση ή έχετε αποκλείσει",
      ),
      "ui_settings_notifications_detail": MessageLookupByLibrary.simpleMessage(
        "Προτιμήσεις ειδοποιήσεων",
      ),
      "ui_settings_profile_contact": MessageLookupByLibrary.simpleMessage(
        "Το προφίλ και τα στοιχεία επικοινωνίας σας",
      ),
      "ui_settings_screen_you_will_need_to_sign_in_again_to_get_back_to_yo_3dc001":
          MessageLookupByLibrary.simpleMessage(
        "Θα χρειαστεί να συνδεθείτε ξανά για να επανέλθετε στο λογαριασμό σας.",
      ),
      "ui_settings_security": MessageLookupByLibrary.simpleMessage(
        "Ρυθμίσεις ασφαλείας",
      ),
      "ui_settings_subscreens_confirm_password_41d040":
          MessageLookupByLibrary.simpleMessage("Επιβεβαίωση κωδικού"),
      "ui_settings_subscreens_in_one_line_06bdaf":
          MessageLookupByLibrary.simpleMessage("Σε μία γραμμή"),
      "ui_settings_subscreens_new_email_address_dab96e":
          MessageLookupByLibrary.simpleMessage("Νέα διεύθυνση email"),
      "ui_settings_subscreens_new_password_88c1bf":
          MessageLookupByLibrary.simpleMessage("Νέος κωδικός"),
      "ui_settings_subscreens_what_happened_977dd8":
          MessageLookupByLibrary.simpleMessage("Τι συνέβη"),
      "ui_settings_team_help": MessageLookupByLibrary.simpleMessage(
        "Λάβετε βοήθεια από την ομάδα μας",
      ),
      "ui_share": MessageLookupByLibrary.simpleMessage("Κοινοποίηση"),
      "ui_share_quote": MessageLookupByLibrary.simpleMessage("Παράθεση"),
      "ui_share_send_message":
          MessageLookupByLibrary.simpleMessage("Αποστολή σε μήνυμα"),
      "ui_share_send_message_detail":
          MessageLookupByLibrary.simpleMessage("Σε άτομα στο Kyron"),
      "ui_share_this_post": MessageLookupByLibrary.simpleMessage(
        "Μοιραστείτε αυτή τη δημοσίευση",
      ),
      "ui_standing_about": MessageLookupByLibrary.simpleMessage("Τι αφορούσε"),
      "ui_standing_account_banned": MessageLookupByLibrary.simpleMessage(
          "Ο λογαριασμός σας αποκλείστηκε οριστικά"),
      "ui_standing_answer":
          MessageLookupByLibrary.simpleMessage("Η απάντηση, στις \$date:"),
      "ui_standing_appeal": MessageLookupByLibrary.simpleMessage("Έφεση"),
      "ui_standing_appeal_button":
          MessageLookupByLibrary.simpleMessage("Έφεση κατά αυτής της απόφασης"),
      "ui_standing_appeal_closed": MessageLookupByLibrary.simpleMessage(
          "Δεν είναι πλέον δυνατή η έφεση κατά αυτής της απόφασης. Αν κάτι δεν πάει καλά, επικοινωνήστε με την υποστήριξη."),
      "ui_standing_appeal_open":
          MessageLookupByLibrary.simpleMessage("Η έφεση εξετάζεται"),
      "ui_standing_appeal_overturned":
          MessageLookupByLibrary.simpleMessage("Η έφεση έγινε δεκτή"),
      "ui_standing_appeal_pending": MessageLookupByLibrary.simpleMessage(
          "Κάποιος άλλος από την ομάδα το εξετάζει ξανά. Θα λάβετε ειδοποίηση όταν ληφθεί απόφαση."),
      "ui_standing_appeal_until": MessageLookupByLibrary.simpleMessage(
          "Αν πιστεύετε ότι ήταν λάθος, μπορείτε να ζητήσετε επανεξέταση έως τις \$date. Αποφασίζει κάποιος άλλος από την ομάδα."),
      "ui_standing_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "Μετά την έφεση: η απόφαση ισχύει"),
      "ui_standing_ban_case": MessageLookupByLibrary.simpleMessage(
          "Υπόθεση \$number. Κανόνας: \$rule. Η ομάδα έγραψε:"),
      "ui_standing_ban_note": MessageLookupByLibrary.simpleMessage(
          "Η διαγραφή του λογαριασμού σας δεν αίρει τον αποκλεισμό: ένας νέος λογαριασμός με την ίδια διεύθυνση email ξεκινά επίσης αποκλεισμένος."),
      "ui_standing_banned":
          MessageLookupByLibrary.simpleMessage("Αποκλεισμένος οριστικά"),
      "ui_standing_banned_detail": MessageLookupByLibrary.simpleMessage(
          "Λειτουργούν μόνο αυτή η σελίδα, οι εφέσεις, η υποστήριξη και η διαγραφή του λογαριασμού σας."),
      "ui_standing_can_appeal":
          MessageLookupByLibrary.simpleMessage("Επιδέχεται έφεση"),
      "ui_standing_case":
          MessageLookupByLibrary.simpleMessage("Υπόθεση \$number"),
      "ui_standing_decided":
          MessageLookupByLibrary.simpleMessage("Αποφασίστηκε στις \$date"),
      "ui_standing_decisions": MessageLookupByLibrary.simpleMessage(
          "Αποφάσεις για τον λογαριασμό σας"),
      "ui_standing_delete_account":
          MessageLookupByLibrary.simpleMessage("Διαγραφή λογαριασμού"),
      "ui_standing_details":
          MessageLookupByLibrary.simpleMessage("Προβολή λεπτομερειών"),
      "ui_standing_details_appeal":
          MessageLookupByLibrary.simpleMessage("Λεπτομέρειες και έφεση"),
      "ui_standing_ends":
          MessageLookupByLibrary.simpleMessage("Λήγει στις \$date"),
      "ui_standing_good": MessageLookupByLibrary.simpleMessage(
          "Ο λογαριασμός σας είναι σε καλή κατάσταση"),
      "ui_standing_good_detail":
          MessageLookupByLibrary.simpleMessage("Τίποτα δεν τον περιορίζει."),
      "ui_standing_load_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση της κατάστασης του λογαριασμού"),
      "ui_standing_message_removed":
          MessageLookupByLibrary.simpleMessage("Το μήνυμα αφαιρέθηκε"),
      "ui_standing_nothing_decided": MessageLookupByLibrary.simpleMessage(
          "Δεν έχει ληφθεί καμία απόφαση για τον λογαριασμό σας. Αν η ομάδα αφαιρέσει ποτέ κάτι δικό σας ή περιορίσει τον λογαριασμό σας, θα εμφανιστεί εδώ με τον λόγο και θα μπορείτε να κάνετε έφεση."),
      "ui_standing_nothing_to_appeal": MessageLookupByLibrary.simpleMessage(
          "Τίποτα για έφεση: η απόφαση ανακλήθηκε."),
      "ui_standing_post_removed":
          MessageLookupByLibrary.simpleMessage("Η ανάρτηση αφαιρέθηκε"),
      "ui_standing_pull_to_check": MessageLookupByLibrary.simpleMessage(
          "Σύρετε προς τα κάτω για νέο έλεγχο."),
      "ui_standing_read_rules": MessageLookupByLibrary.simpleMessage(
          "Διαβάστε τους κανόνες του Kyron"),
      "ui_standing_reply_removed":
          MessageLookupByLibrary.simpleMessage("Η απάντηση αφαιρέθηκε"),
      "ui_standing_reversed":
          MessageLookupByLibrary.simpleMessage("Ανακλήθηκε"),
      "ui_standing_reversed_on": MessageLookupByLibrary.simpleMessage(
          "Ανακλήθηκε στις \$date. Ό,τι αφαιρέθηκε επέστρεψε και κανένας περιορισμός δεν ισχύει πια."),
      "ui_standing_rule":
          MessageLookupByLibrary.simpleMessage("Κανόνας: \$rule"),
      "ui_standing_sign_out":
          MessageLookupByLibrary.simpleMessage("Αποσύνδεση"),
      "ui_standing_suspended":
          MessageLookupByLibrary.simpleMessage("Σε αναστολή"),
      "ui_standing_suspended_detail": MessageLookupByLibrary.simpleMessage(
          "Μπορείτε να διαβάζετε, αλλά όχι να δημοσιεύετε, να απαντάτε, να ακολουθείτε ή να στέλνετε μηνύματα. Οι αναφορές, ο αποκλεισμός και η σίγαση εξακολουθούν να λειτουργούν."),
      "ui_standing_suspended_toast": MessageLookupByLibrary.simpleMessage(
          "Ο λογαριασμός σας είναι σε αναστολή: μπορείτε να διαβάζετε, αλλά όχι να δημοσιεύετε."),
      "ui_standing_suspended_until":
          MessageLookupByLibrary.simpleMessage("Σε αναστολή έως τις \$date"),
      "ui_standing_suspended_until_toast": MessageLookupByLibrary.simpleMessage(
          "Ο λογαριασμός σας είναι σε αναστολή έως τις \$date: μπορείτε να διαβάζετε, αλλά όχι να δημοσιεύετε."),
      "ui_standing_team_said":
          MessageLookupByLibrary.simpleMessage("Τι είπε η ομάδα"),
      "ui_standing_title":
          MessageLookupByLibrary.simpleMessage("Κατάσταση λογαριασμού"),
      "ui_standing_warning":
          MessageLookupByLibrary.simpleMessage("Προειδοποίηση"),
      "ui_standing_why": MessageLookupByLibrary.simpleMessage("Γιατί;"),
      "ui_standing_you_wrote":
          MessageLookupByLibrary.simpleMessage("Γράψατε, στις \$date:"),
      "ui_standing_your_message":
          MessageLookupByLibrary.simpleMessage("Το μήνυμά σας"),
      "ui_standing_your_post":
          MessageLookupByLibrary.simpleMessage("Η ανάρτησή σας"),
      "ui_standing_your_reply":
          MessageLookupByLibrary.simpleMessage("Η απάντησή σας"),
      "ui_terms": MessageLookupByLibrary.simpleMessage("Όροι"),
      "ui_this_post": MessageLookupByLibrary.simpleMessage("αυτή η δημοσίευση"),
      "ui_thread_muted": MessageLookupByLibrary.simpleMessage("Νήμα σε σίγαση"),
      "ui_try_again": MessageLookupByLibrary.simpleMessage("Δοκιμάστε ξανά"),
      "ui_turn_sound_off": MessageLookupByLibrary.simpleMessage(
        "Απενεργοποίηση ήχου",
      ),
      "ui_turn_sound_on":
          MessageLookupByLibrary.simpleMessage("Ενεργοποίηση ήχου"),
      "ui_two_characters_or_more": MessageLookupByLibrary.simpleMessage(
        "Δύο χαρακτήρες ή περισσότεροι.",
      ),
      "ui_undo": MessageLookupByLibrary.simpleMessage("Αναίρεση"),
      "ui_words_or_filter": MessageLookupByLibrary.simpleMessage(
        "Λέξεις, ή ένα φίλτρο — ένας λογαριασμός, εύρος ημερομηνιών ή τι περιέχει μια δημοσίευση.",
      ),
      "undoRepost": MessageLookupByLibrary.simpleMessage(
        "Αναίρεση επαναδημοσίευσης",
      ),
      "updatePassword": MessageLookupByLibrary.simpleMessage(
        "Ενημέρωση κωδικού πρόσβασης",
      ),
      "useDifferentAddress": MessageLookupByLibrary.simpleMessage(
        "Χρησιμοποιήστε διαφορετική διεύθυνση",
      ),
      "username": MessageLookupByLibrary.simpleMessage("Όνομα χρήστη"),
      "usernameRule": MessageLookupByLibrary.simpleMessage(
        "Το όνομα χρήστη πρέπει να είναι με πεζά (a-z, 0-9, _)",
      ),
      "video": MessageLookupByLibrary.simpleMessage("Βίντεο"),
      "voice_attach": MessageLookupByLibrary.simpleMessage("Επισύναψη"),
      "voice_ready_attach": MessageLookupByLibrary.simpleMessage(
        "Έτοιμο για επισύναψη",
      ),
      "voice_record_post": MessageLookupByLibrary.simpleMessage(
        "Καταγράψτε μια φωνητική δημοσίευση",
      ),
      "voice_recording": MessageLookupByLibrary.simpleMessage("Ηχογράφηση…"),
      "voice_stop": MessageLookupByLibrary.simpleMessage("Διακοπή"),
      "whatHappened": MessageLookupByLibrary.simpleMessage("Τι συνέβη"),
      "whatHappenedAndLookAt": MessageLookupByLibrary.simpleMessage(
        "Τι συνέβη, και τι να ελέγξουμε?",
      ),
      "whatInPicture": MessageLookupByLibrary.simpleMessage(
        "Τι υπάρχει σε αυτή την εικόνα?",
      ),
      "whatIsItFor": MessageLookupByLibrary.simpleMessage(
        "Για τι είναι; (προαιρετικό)",
      ),
      "whatYouDid": MessageLookupByLibrary.simpleMessage(
        "Τι κάνατε, τι περιμένατε, τι συνέβη",
      ),
      "whatYouWereDoing": MessageLookupByLibrary.simpleMessage(
        "Τι κάνατε όταν συνέβη.",
      ),
      "ui_dm_you_replied": MessageLookupByLibrary.simpleMessage("Απαντήσατε"),
      "dmReplied": (Object a0) => "$a0 απάντησε",
      "ui_dm_attach":
          MessageLookupByLibrary.simpleMessage("Προσθήκη στο μήνυμα"),
      "ui_dm_new": MessageLookupByLibrary.simpleMessage("Νέο μήνυμα"),
      "ui_dm_starter": MessageLookupByLibrary.simpleMessage(
          "Τίποτα ακόμη. Ένας χαιρετισμός είναι καλή αρχή."),
      "ui_dm_wave": MessageLookupByLibrary.simpleMessage("👋  Χαιρετισμός"),
      "ui_dm_new_messages":
          MessageLookupByLibrary.simpleMessage("Νέα μηνύματα"),
      "dmTyping": (Object a0) => "$a0 πληκτρολογεί",
      "ui_dm_reaction_remove":
          MessageLookupByLibrary.simpleMessage("Αφαίρεση της αντίδρασής σας"),
      "ui_dm_someone": MessageLookupByLibrary.simpleMessage("Κάποιος"),
      "ui_dm_quote_message": MessageLookupByLibrary.simpleMessage("Μήνυμα"),
      "ui_dm_quote_attachment":
          MessageLookupByLibrary.simpleMessage("Συνημμένο"),
      "ui_dm_unreadable": MessageLookupByLibrary.simpleMessage(
          "Αυτό το μήνυμα δεν μπορεί να διαβαστεί σε αυτήν τη συσκευή."),
      "ui_dm_waiting": MessageLookupByLibrary.simpleMessage(
          "Αναμονή για αυτό το μήνυμα. Αυτό μπορεί να διαρκέσει λίγο."),
      "ui_dm_preview_sealed":
          MessageLookupByLibrary.simpleMessage("Κρυπτογραφημένο μήνυμα"),
      "ui_dm_e2ee_notice": MessageLookupByLibrary.simpleMessage(
          "Τα μηνύματα είναι κρυπτογραφημένα από άκρο σε άκρο"),
      "ui_dm_not_encrypted": MessageLookupByLibrary.simpleMessage(
          "Χωρίς κρυπτογράφηση από άκρο σε άκρο"),
      "ui_dm_sent": MessageLookupByLibrary.simpleMessage("Στάλθηκε"),
      "ui_dm_seen": MessageLookupByLibrary.simpleMessage("Προβλήθηκε"),
      "ui_dm_sending": MessageLookupByLibrary.simpleMessage("Αποστολή…"),
      "ui_dm_take_photo":
          MessageLookupByLibrary.simpleMessage("Λήψη φωτογραφίας"),
      "ui_media_more":
          MessageLookupByLibrary.simpleMessage("Περισσότερες επιλογές"),
      "ui_media_save":
          MessageLookupByLibrary.simpleMessage("Αποθήκευση στη συσκευή"),
      "ui_media_share": MessageLookupByLibrary.simpleMessage("Κοινοποίηση"),
      "ui_media_saving": MessageLookupByLibrary.simpleMessage("Αποθήκευση…"),
      "ui_media_saved": MessageLookupByLibrary.simpleMessage(
          "Αποθηκεύτηκε στις φωτογραφίες σας"),
      "ui_media_save_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η αποθήκευση. Δοκιμάστε ξανά."),
      "ui_media_save_denied": MessageLookupByLibrary.simpleMessage(
          "Επιτρέψτε στο Kyron να προσθέτει στις φωτογραφίες σας για να το αποθηκεύσετε."),
      "ui_status_all_ok":
          MessageLookupByLibrary.simpleMessage("Όλα τα συστήματα λειτουργούν"),
      "ui_status_uptime":
          MessageLookupByLibrary.simpleMessage("Χρόνος λειτουργίας"),
      "ui_status_last_60":
          MessageLookupByLibrary.simpleMessage("Τελευταίες 60 ημέρες"),
      "ui_status_60_days_ago":
          MessageLookupByLibrary.simpleMessage("Πριν από 60 ημέρες"),
      "ui_status_today": MessageLookupByLibrary.simpleMessage("Σήμερα"),
      "ui_status_api": MessageLookupByLibrary.simpleMessage("API"),
      "ui_status_database":
          MessageLookupByLibrary.simpleMessage("Βάση δεδομένων"),
      "ui_status_auth": MessageLookupByLibrary.simpleMessage("Σύνδεση"),
      "ui_status_incidents":
          MessageLookupByLibrary.simpleMessage("Πρόσφατα περιστατικά"),
      "ui_status_no_incidents": MessageLookupByLibrary.simpleMessage(
          "Κανένα περιστατικό τις τελευταίες 60 ημέρες."),
      "ui_status_ongoing": MessageLookupByLibrary.simpleMessage("Σε εξέλιξη"),
      "ui_status_no_data":
          MessageLookupByLibrary.simpleMessage("Χωρίς δεδομένα"),
      "ui_status_details": MessageLookupByLibrary.simpleMessage("Λεπτομέρειες"),
      "ui_status_footnote": MessageLookupByLibrary.simpleMessage(
          "Το Kyron ελέγχει τον εαυτό του κάθε 5 λεπτά όσο λειτουργεί. Μια γκρι ημέρα δεν είχε ελέγχους."),
      "ui_status_unavailable": MessageLookupByLibrary.simpleMessage(
          "Το ιστορικό λειτουργίας δεν είναι ακόμη διαθέσιμο."),
      "ui_status_degraded": MessageLookupByLibrary.simpleMessage(
          "Ορισμένα συστήματα έχουν προβλήματα"),
      "ui_dm_voice": MessageLookupByLibrary.simpleMessage(
          "Ηχογράφηση φωνητικού μηνύματος"),
      "voice_ready_send":
          MessageLookupByLibrary.simpleMessage("Έτοιμο για αποστολή"),
      "ui_dm_quote_gone": MessageLookupByLibrary.simpleMessage(
          "Αυτό το μήνυμα δεν υπάρχει πια."),
      "ui_dm_quote_open":
          MessageLookupByLibrary.simpleMessage("Μετάβαση στο μήνυμα"),
      "ui_dm_quote_voice":
          MessageLookupByLibrary.simpleMessage("Φωνητικό μήνυμα"),
      "ui_liked_by_author":
          MessageLookupByLibrary.simpleMessage("Αρέσει στον συντάκτη"),
      "ui_add_photo_or_clip":
          MessageLookupByLibrary.simpleMessage("Προσθήκη φωτογραφίας ή κλιπ"),
      "ui_dm_info_media": MessageLookupByLibrary.simpleMessage("Πολυμέσα"),
      "ui_dm_info_voice_notes":
          MessageLookupByLibrary.simpleMessage("Φωνητικά μηνύματα"),
      "ui_dm_info_chat": MessageLookupByLibrary.simpleMessage("Συνομιλία"),
      "ui_dm_info_wallpaper":
          MessageLookupByLibrary.simpleMessage("Ταπετσαρία"),
      "ui_dm_info_mute_row":
          MessageLookupByLibrary.simpleMessage("Σίγαση ειδοποιήσεων"),
      "ui_dm_info_mute_detail": MessageLookupByLibrary.simpleMessage(
          "Διακοπή ειδοποιήσεων για αυτή τη συνομιλία"),
      "ui_dm_info_block_detail": MessageLookupByLibrary.simpleMessage(
          "Δεν μπορούν πλέον να σας στείλουν μήνυμα"),
      "ui_dm_wallpaper_none": MessageLookupByLibrary.simpleMessage("Καμία"),
      "ui_dm_wallpaper_photo":
          MessageLookupByLibrary.simpleMessage("Φωτογραφία"),
      "ui_dm_unmuted":
          MessageLookupByLibrary.simpleMessage("Η σίγαση καταργήθηκε."),
      "ui_dm_remove_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η κατάργηση. Δοκιμάστε ξανά."),
      "ui_dm_info_profile": MessageLookupByLibrary.simpleMessage("Προφίλ"),
      "ui_dm_unmute": MessageLookupByLibrary.simpleMessage("Κατάργηση σίγασης"),
      "ui_dm_info_no_media": MessageLookupByLibrary.simpleMessage(
          "Οι φωτογραφίες και τα κλιπ που μοιράζεστε εμφανίζονται εδώ."),
      "ui_dm_info_see_all":
          MessageLookupByLibrary.simpleMessage("Προβολή όλων"),
      "ui_dm_media_tab":
          MessageLookupByLibrary.simpleMessage("Φωτογραφίες και κλιπ"),
      "ui_dm_wallpaper_sample_theirs": MessageLookupByLibrary.simpleMessage(
          "Έτσι θα φαίνεται η συνομιλία σας."),
      "ui_dm_wallpaper_sample_mine":
          MessageLookupByLibrary.simpleMessage("Φαίνεται ωραίο."),
      "ui_wallpaper_mist": MessageLookupByLibrary.simpleMessage("Ομίχλη"),
      "ui_wallpaper_dusk": MessageLookupByLibrary.simpleMessage("Σούρουπο"),
      "ui_wallpaper_sage": MessageLookupByLibrary.simpleMessage("Φασκόμηλο"),
      "ui_wallpaper_sand": MessageLookupByLibrary.simpleMessage("Άμμος"),
      "ui_wallpaper_dots": MessageLookupByLibrary.simpleMessage("Κουκκίδες"),
      "ui_dm_wallpaper_apply": MessageLookupByLibrary.simpleMessage("Εφαρμογή"),
      "ui_dm_wallpaper_current":
          MessageLookupByLibrary.simpleMessage("Τρέχουσα"),
      "ui_dm_link_card_remove": MessageLookupByLibrary.simpleMessage(
          "Αποστολή χωρίς την προεπισκόπηση"),
      "ui_share_search": MessageLookupByLibrary.simpleMessage("Αναζήτηση"),
      "ui_share_post": MessageLookupByLibrary.simpleMessage("Δημοσίευση"),
      "ui_share_note":
          MessageLookupByLibrary.simpleMessage("Γράψτε ένα μήνυμα…"),
      "ui_share_send": MessageLookupByLibrary.simpleMessage("Αποστολή"),
      "ui_share_sent": MessageLookupByLibrary.simpleMessage("Στάλθηκε"),
      "ui_share_some_failed":
          MessageLookupByLibrary.simpleMessage("Στάλθηκε, αλλά όχι σε όλους."),
      "ui_share_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η αποστολή. Δοκιμάστε ξανά."),
      "ui_follower_one": MessageLookupByLibrary.simpleMessage("Ακόλουθος"),
      "ui_dm_filter": MessageLookupByLibrary.simpleMessage("Φίλτρο"),
      "ui_dm_filter_all": MessageLookupByLibrary.simpleMessage("Όλες"),
      "ui_dm_filter_unread":
          MessageLookupByLibrary.simpleMessage("Μη αναγνωσμένες"),
      "ui_dm_filter_unanswered":
          MessageLookupByLibrary.simpleMessage("Χωρίς απάντηση"),
      "ui_dm_hidden": MessageLookupByLibrary.simpleMessage("Κρυφές"),
      "ui_dm_hidden_none": MessageLookupByLibrary.simpleMessage("Τίποτα κρυφό"),
      "ui_dm_hidden_none_detail": MessageLookupByLibrary.simpleMessage(
          "Οι συνομιλίες που αφαιρείτε από τη λίστα σας περιμένουν εδώ, σε περίπτωση που τις θέλετε πίσω."),
      "ui_dm_hide_detail": MessageLookupByLibrary.simpleMessage(
          "Μετακινείται στις Κρυφές. Ο άλλος κρατά τη δική του, και επιστρέφει αν κάποιος από εσάς γράψει ξανά."),
      "ui_dm_restore": MessageLookupByLibrary.simpleMessage("Επαναφορά"),
      "ui_dm_restored":
          MessageLookupByLibrary.simpleMessage("Ξανά στη λίστα σας."),
      "ui_dm_search_none": MessageLookupByLibrary.simpleMessage(
          "Καμία συνομιλία δεν ταιριάζει."),
      "ui_dm_unanswered_none":
          MessageLookupByLibrary.simpleMessage("Τίποτα δεν σας περιμένει"),
      "ui_dm_unanswered_none_detail": MessageLookupByLibrary.simpleMessage(
          "Κάθε συνομιλία τελειώνει με τη δική σας λέξη."),
      "ui_dm_preview_photo": MessageLookupByLibrary.simpleMessage("Φωτογραφία"),
      "ui_dm_preview_photos":
          MessageLookupByLibrary.simpleMessage("Φωτογραφίες"),
      "ui_dm_preview_video": MessageLookupByLibrary.simpleMessage("Βίντεο"),
      "ui_dm_preview_gif": MessageLookupByLibrary.simpleMessage("GIF"),
      "ui_dm_preview_none":
          MessageLookupByLibrary.simpleMessage("Δεν υπάρχουν ακόμα μηνύματα"),
      "ui_dm_you_prefix": MessageLookupByLibrary.simpleMessage("Εσείς:"),
      "ui_dm_yesterday": MessageLookupByLibrary.simpleMessage("Χθες"),
      "ui_dm_settings": MessageLookupByLibrary.simpleMessage("Μηνύματα"),
      "ui_dm_settings_open":
          MessageLookupByLibrary.simpleMessage("Ρυθμίσεις μηνυμάτων"),
      "ui_dm_settings_privacy":
          MessageLookupByLibrary.simpleMessage("Απόρρητο"),
      "ui_dm_read_receipts":
          MessageLookupByLibrary.simpleMessage("Επιβεβαιώσεις ανάγνωσης"),
      "ui_dm_read_receipts_detail": MessageLookupByLibrary.simpleMessage(
          "Όταν είναι απενεργοποιημένο, οι άλλοι δεν θα βλέπουν πότε διαβάσατε τα μηνύματά τους, και εσείς δεν θα βλέπετε πότε διάβασαν τα δικά σας."),
      "ui_dm_typing_setting":
          MessageLookupByLibrary.simpleMessage("Εμφάνιση όταν πληκτρολογείτε"),
      "ui_dm_typing_setting_detail": MessageLookupByLibrary.simpleMessage(
          "Το άτομο στο οποίο γράφετε βλέπει ότι γράφετε."),
      "ui_dm_link_previews":
          MessageLookupByLibrary.simpleMessage("Προεπισκοπήσεις συνδέσμων"),
      "ui_dm_link_previews_detail": MessageLookupByLibrary.simpleMessage(
          "Το τηλέφωνό σας ανοίγει τον σύνδεσμο που στέλνετε για να φτιάξει την προεπισκόπηση, οπότε ο ιστότοπος βλέπει το αίτημα του τηλεφώνου σας. Ο διακομιστής του Kyron δεν βλέπει ποτέ τον σύνδεσμο."),
      "ui_dm_settings_notifications":
          MessageLookupByLibrary.simpleMessage("Ειδοποιήσεις μηνυμάτων"),
      "ui_dm_settings_e2ee": MessageLookupByLibrary.simpleMessage(
          "Τα μηνύματα είναι κρυπτογραφημένα από άκρο σε άκρο. Το Kyron δεν μπορεί να τα διαβάσει, και τίποτα εδώ δεν το αλλάζει αυτό."),
      "ui_dm_new_to": MessageLookupByLibrary.simpleMessage("Προς:"),
      "ui_dm_new_recent": MessageLookupByLibrary.simpleMessage("Πρόσφατα"),
      "ui_dm_new_people": MessageLookupByLibrary.simpleMessage("Άτομα"),
      "ui_dm_new_nobody":
          MessageLookupByLibrary.simpleMessage("Κανείς με αυτό το όνομα."),
      "ui_push_test": MessageLookupByLibrary.simpleMessage(
          "Αποστολή δοκιμαστικής ειδοποίησης"),
      "ui_push_test_off": MessageLookupByLibrary.simpleMessage(
          "Ο διακομιστής του Kyron δεν έχει ρυθμιστεί ακόμα για αποστολή ειδοποιήσεων, οπότε καμία δεν μπορεί να φτάσει. Το πρόβλημα είναι σε εμάς, όχι στο τηλέφωνό σας."),
      "ui_push_test_no_device": MessageLookupByLibrary.simpleMessage(
          "Αυτό το τηλέφωνο δεν είναι καταχωρισμένο για ειδοποιήσεις. Ελέγξτε ότι επιτρέπονται οι ειδοποιήσεις για το Kyron στις ρυθμίσεις του τηλεφώνου και δοκιμάστε ξανά."),
      "ui_push_test_rejected": MessageLookupByLibrary.simpleMessage(
          "Η ειδοποίηση δεν μπόρεσε να παραδοθεί σε αυτό το τηλέφωνο. Δοκιμάστε ξανά σε ένα λεπτό."),
      "ui_push_test_sent": MessageLookupByLibrary.simpleMessage(
          "Στάλθηκε. Θα πρέπει να φτάσει σε λίγα δευτερόλεπτα."),
      "ui_push_working":
          MessageLookupByLibrary.simpleMessage("Οι ειδοποιήσεις λειτουργούν."),
      "ui_community_no_posts":
          MessageLookupByLibrary.simpleMessage("Δεν υπάρχουν αναρτήσεις ακόμα"),
      "ui_community_new": MessageLookupByLibrary.simpleMessage("Νέα κοινότητα"),
      "ui_community_name": MessageLookupByLibrary.simpleMessage("Όνομα"),
      "ui_community_address_hint": MessageLookupByLibrary.simpleMessage(
          "Η διεύθυνσή της φτιάχνεται από το όνομα."),
      "ui_community_address":
          MessageLookupByLibrary.simpleMessage("Θα τη βρίσκουν στο"),
      "ui_community_new_detail": MessageLookupByLibrary.simpleMessage(
          "Θα είστε ο ιδιοκτήτης. Εικόνα, banner και συντονιστές προστίθενται από τη σελίδα της μόλις δημιουργηθεί."),
      "ui_community_settings_home":
          MessageLookupByLibrary.simpleMessage("Αρχική"),
      "ui_community_in_home": MessageLookupByLibrary.simpleMessage(
          "Αναρτήσεις κοινοτήτων στην Αρχική"),
      "ui_community_in_home_detail": MessageLookupByLibrary.simpleMessage(
          "Οι αναρτήσεις από τις κοινότητές σας εμφανίζονται και στην Αρχική. Όταν είναι απενεργοποιημένο, μένουν εδώ στις Κοινότητες, όπου η καθεμία δείχνει τι νέο υπάρχει."),
      "ui_community_settings_list":
          MessageLookupByLibrary.simpleMessage("Η λίστα σας"),
      "ui_community_counts":
          MessageLookupByLibrary.simpleMessage("Πλήθος νέων αναρτήσεων"),
      "ui_community_counts_detail": MessageLookupByLibrary.simpleMessage(
          "Εμφάνιση του πόσες αναρτήσεις είναι νέες σε κάθε κοινότητα από την τελευταία φορά που την ανοίξατε."),
      "ui_community_settings_running":
          MessageLookupByLibrary.simpleMessage("Κοινότητες που διαχειρίζεστε"),
      "ui_community_running_none_detail": MessageLookupByLibrary.simpleMessage(
          "Εδώ εμφανίζονται οι κοινότητες που ξεκινάτε ή συντονίζετε."),
      "ui_community_role_owner":
          MessageLookupByLibrary.simpleMessage("Ιδιοκτήτης"),
      "ui_community_role_moderator":
          MessageLookupByLibrary.simpleMessage("Συντονιστής"),
      "ui_community_filter_new":
          MessageLookupByLibrary.simpleMessage("Νέες αναρτήσεις"),
      "ui_community_filter_running":
          MessageLookupByLibrary.simpleMessage("Που διαχειρίζεστε"),
      "ui_community_settings_open":
          MessageLookupByLibrary.simpleMessage("Ρυθμίσεις κοινοτήτων"),
      "ui_community_discover":
          MessageLookupByLibrary.simpleMessage("Ανακάλυψη"),
      "ui_community_search_none": MessageLookupByLibrary.simpleMessage(
          "Δεν ταιριάζει καμία κοινότητα."),
      "ui_community_new_none":
          MessageLookupByLibrary.simpleMessage("Τίποτα νέο"),
      "ui_community_new_none_detail": MessageLookupByLibrary.simpleMessage(
          "Κάθε κοινότητα είναι όπως την αφήσατε."),
      "ui_community_running_none":
          MessageLookupByLibrary.simpleMessage("Δεν διαχειρίζεστε καμία ακόμα"),
      "ui_community_discover_none": MessageLookupByLibrary.simpleMessage(
          "Δεν έμεινε τίποτα για να μπείτε"),
      "ui_community_discover_none_detail": MessageLookupByLibrary.simpleMessage(
          "Είστε σε κάθε κοινότητα του Kyron. Ξεκινήστε μια ακόμα."),
      "ui_community_discover_search_detail":
          MessageLookupByLibrary.simpleMessage(
              "Δοκιμάστε άλλη λέξη ή ξεκινήστε μια κοινότητα με αυτό το όνομα."),
      "ui_community_write":
          MessageLookupByLibrary.simpleMessage("Γράψε ανάρτηση"),
      "ui_community_members": MessageLookupByLibrary.simpleMessage("Μέλη:"),
      "ui_toast_posted": MessageLookupByLibrary.simpleMessage("Δημοσιεύτηκε"),
      "ui_toast_view": MessageLookupByLibrary.simpleMessage("Προβολή"),
      "ui_toast_open": MessageLookupByLibrary.simpleMessage("Άνοιγμα"),
      "ui_dm_online": MessageLookupByLibrary.simpleMessage("Σε σύνδεση"),
      "ui_dm_show_online": MessageLookupByLibrary.simpleMessage(
          "Εμφάνιση όταν είστε σε σύνδεση"),
      "ui_dm_show_online_detail": MessageLookupByLibrary.simpleMessage(
          "Τα άτομα με τα οποία συνομιλείτε βλέπουν μια πράσινη κουκκίδα όσο έχετε το Kyron ανοιχτό. Όταν είναι απενεργοποιημένο, δεν θα βλέπετε ούτε τη δική τους."),
      "ui_explore_search": MessageLookupByLibrary.simpleMessage(
          "Αναζήτηση ατόμων και αναρτήσεων"),
      "ui_explore_communities": MessageLookupByLibrary.simpleMessage(
          "Κοινότητες για να γίνετε μέλος"),
      "ui_explore_grid_empty":
          MessageLookupByLibrary.simpleMessage("Τίποτα για να δείτε ακόμα"),
      "ui_explore_grid_empty_detail": MessageLookupByLibrary.simpleMessage(
          "Οι φωτογραφίες και τα κλιπ που δημοσιεύουν οι άλλοι θα εμφανίζονται εδώ."),
      "ui_follow": MessageLookupByLibrary.simpleMessage("Ακολούθηση"),
      "ui_delete_account":
          MessageLookupByLibrary.simpleMessage("Διαγραφή λογαριασμού"),
      "ui_delete_account_intro": MessageLookupByLibrary.simpleMessage(
          "Με αυτό διαγράφεται οριστικά ο λογαριασμός σας στο Kyron. Δεν μπορεί να αναιρεθεί."),
      "ui_delete_account_posts": MessageLookupByLibrary.simpleMessage(
          "Το προφίλ, οι αναρτήσεις, οι απαντήσεις, τα «μου αρέσει» και οι κοινοποιήσεις σας"),
      "ui_delete_account_messages": MessageLookupByLibrary.simpleMessage(
          "Τα μηνύματά σας, μαζί με όσα στείλατε σε άλλους, και οι φωτογραφίες και τα φωνητικά μηνύματα που περιέχουν"),
      "ui_delete_account_people": MessageLookupByLibrary.simpleMessage(
          "Οι ακόλουθοί σας, τα άτομα που ακολουθείτε και οι ρυθμίσεις σας"),
      "ui_delete_account_communities": MessageLookupByLibrary.simpleMessage(
          "Οι κοινότητες που δημιουργήσατε περνούν στον συντονιστή ή στο μέλος με τη μεγαλύτερη παρουσία. Μια κοινότητα χωρίς άλλα μέλη κλείνει."),
      "ui_delete_account_confirm_title":
          MessageLookupByLibrary.simpleMessage("Διαγραφή του λογαριασμού σας;"),
      "ui_delete_account_confirm_detail": MessageLookupByLibrary.simpleMessage(
          "Δεν θα μπορείτε να ανακτήσετε τίποτα από αυτά."),
      "ui_delete_account_done":
          MessageLookupByLibrary.simpleMessage("Ο λογαριασμός σας διαγράφηκε."),
      "ui_dm_deleted_account":
          MessageLookupByLibrary.simpleMessage("Διαγραμμένος λογαριασμός"),
      "ui_dm_deleted_account_detail": MessageLookupByLibrary.simpleMessage(
          "Αυτός ο λογαριασμός έχει διαγραφεί, οπότε δεν μπορούν πλέον να σταλούν μηνύματα εδώ."),
      "ui_login_google_hint": MessageLookupByLibrary.simpleMessage(
          "Εγγραφήκατε με Google; Χρησιμοποιήστε τη «Σύνδεση με Google»."),
      "ar_lens_not_loaded": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση αυτού του φίλτρου."),
      "ar_could_not_record": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η εγγραφή του βίντεο."),
      "ar_lens_left_out": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η προσθήκη του φίλτρου σε αυτό το βίντεο, οπότε δημοσιεύεται όπως τραβήχτηκε."),
      "ar_composer_full": MessageLookupByLibrary.simpleMessage(
          "Η ανάρτησή σας έχει ήδη τον μέγιστο αριθμό συνημμένων."),
      "ar_applying_lens":
          MessageLookupByLibrary.simpleMessage("Προσθήκη του φίλτρου σας…"),
      "ar_flash": MessageLookupByLibrary.simpleMessage("Φλας"),
      "ar_record_video": MessageLookupByLibrary.simpleMessage("Εγγραφή βίντεο"),
      "ar_mode_photo": MessageLookupByLibrary.simpleMessage("Φωτογραφία"),
      "ar_mode_video": MessageLookupByLibrary.simpleMessage("Βίντεο"),
      "googleSignInCancelled": MessageLookupByLibrary.simpleMessage(
          "Η σύνδεση με Google ακυρώθηκε."),
      "analytics_gifts": MessageLookupByLibrary.simpleMessage("ΔΩΡΑ"),
      "analytics_no_gifts_yet": MessageLookupByLibrary.simpleMessage(
          "Κανείς δεν έχει στείλει ακόμη δώρο σε αυτή την ανάρτηση."),
      "analytics_gift": MessageLookupByLibrary.simpleMessage("Δώρο"),
      "analytics_gifts_label": MessageLookupByLibrary.simpleMessage("Δώρα"),
      "analytics_coins": MessageLookupByLibrary.simpleMessage("Νομίσματα"),
      "analytics_sender": MessageLookupByLibrary.simpleMessage("Αποστολέας"),
      "analytics_senders": MessageLookupByLibrary.simpleMessage("Αποστολείς"),
      "analytics_test_coins": MessageLookupByLibrary.simpleMessage(
          "Δοκιμαστικά νομίσματα: δεν μπορούν ακόμη να αναληφθούν."),
      "ui_saved": MessageLookupByLibrary.simpleMessage("Αποθηκευμένα"),
      "ui_saved_tab_posts": MessageLookupByLibrary.simpleMessage("Αναρτήσεις"),
      "ui_saved_tab_comments": MessageLookupByLibrary.simpleMessage("Σχόλια"),
      "ui_view_more_replies":
          MessageLookupByLibrary.simpleMessage("Δείτε περισσότερες απαντήσεις"),
      "ui_edited": MessageLookupByLibrary.simpleMessage("Επεξεργασμένο"),
      "ui_more": MessageLookupByLibrary.simpleMessage("Περισσότερα"),
      "ui_following": MessageLookupByLibrary.simpleMessage("Ακολουθείτε"),
      "ui_sort_top": MessageLookupByLibrary.simpleMessage("Κορυφαία"),
      "ui_sort_recent": MessageLookupByLibrary.simpleMessage("Πρόσφατα"),
      "ui_sort_comments":
          MessageLookupByLibrary.simpleMessage("Ταξινόμηση σχολίων: \$order"),
      "ui_notif_gift": MessageLookupByLibrary.simpleMessage(
          "έστειλε ένα δώρο στην ανάρτησή σας"),
      "ui_notif_gift_comment":
          MessageLookupByLibrary.simpleMessage("έστειλε \$gift στο σχόλιό σας"),
      "ui_notif_gift_named": MessageLookupByLibrary.simpleMessage(
          "έστειλε \$gift στην ανάρτησή σας"),
      "ui_gift_title": MessageLookupByLibrary.simpleMessage("Αποστολή δώρου"),
      "ui_edit_post":
          MessageLookupByLibrary.simpleMessage("Επεξεργασία ανάρτησης"),
      "ui_edit_post_left": MessageLookupByLibrary.simpleMessage(
          "Μπορείτε να την επεξεργαστείτε για \$n λεπτά ακόμη"),
      "ui_save": MessageLookupByLibrary.simpleMessage("Αποθήκευση"),
      "ui_feed_tag_detail": MessageLookupByLibrary.simpleMessage(
          "Δεν έχει δημοσιευτεί ακόμη τίποτα στο #\$tab."),
      "ui_gift_pick": MessageLookupByLibrary.simpleMessage("Επιλέξτε ένα δώρο"),
      "ui_gift_not_enough":
          MessageLookupByLibrary.simpleMessage("Δεν έχετε αρκετά νομίσματα"),
      "ui_gift_test_notice": MessageLookupByLibrary.simpleMessage(
          "Δοκιμαστικά νομίσματα: δεν αγοράζονται και δεν έχουν χρηματική αξία."),
      "ui_gift_refills_on":
          MessageLookupByLibrary.simpleMessage("Ανανεώνονται στις \$date."),
      "ui_gift_one_coin": MessageLookupByLibrary.simpleMessage("1 νόμισμα"),
      "ui_gift_coins":
          MessageLookupByLibrary.simpleMessage("\$count νομίσματα"),
      "ui_gift_balance": MessageLookupByLibrary.simpleMessage("Έχετε \$coins"),
      "ui_gift_send_named":
          MessageLookupByLibrary.simpleMessage("Αποστολή \$gift"),
      "ui_gift_sent_named":
          MessageLookupByLibrary.simpleMessage("Στάλθηκε: \$gift"),
      "ui_retry": MessageLookupByLibrary.simpleMessage("Δοκιμάστε ξανά"),
      "ui_edit_post_detail": MessageLookupByLibrary.simpleMessage(
          "Για 15 λεπτά μετά τη δημοσίευση"),
      "ui_post_edited": MessageLookupByLibrary.simpleMessage("Επεξεργάστηκε"),
      "ui_could_not_load_saved_comments": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση των αποθηκευμένων σχολίων σας"),
      "ui_no_saved_comments": MessageLookupByLibrary.simpleMessage(
          "Δεν υπάρχουν αποθηκευμένα σχόλια"),
      "ui_no_saved_comments_detail": MessageLookupByLibrary.simpleMessage(
          "Πατήστε το εικονίδιο αρχειοθέτησης κάτω από ένα σχόλιο για να το κρατήσετε εδώ. Μόνο εσείς βλέπετε τι αποθηκεύετε."),
      "ui_replying_to":
          MessageLookupByLibrary.simpleMessage("Απάντηση σε \$name"),
      "ui_copy": MessageLookupByLibrary.simpleMessage("Αντιγραφή"),
      "ui_search": MessageLookupByLibrary.simpleMessage("Αναζήτηση"),
      "ui_select_all": MessageLookupByLibrary.simpleMessage("Επιλογή όλων"),
      "ui_gifts_count": MessageLookupByLibrary.simpleMessage("\$count δώρα"),
      "ui_gifts_count_one": MessageLookupByLibrary.simpleMessage("1 δώρο"),
      "ui_feed_more_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση περισσότερων αναρτήσεων."),
      "ui_reminders": MessageLookupByLibrary.simpleMessage("Υπενθυμίσεις"),
      "ui_reminders_detail": MessageLookupByLibrary.simpleMessage(
          "Τι νέο υπάρχει όταν λείπατε και πότε επιστρέφουν τα νομίσματά σας. Ποτέ πάνω από μία την ημέρα."),
      "ui_gifts_title": MessageLookupByLibrary.simpleMessage("Δώρα"),
      "ui_gifts_from_one": MessageLookupByLibrary.simpleMessage("από 1 άτομο"),
      "ui_gifts_from_people":
          MessageLookupByLibrary.simpleMessage("από \$count άτομα"),
      "ui_top_gifter":
          MessageLookupByLibrary.simpleMessage("Κορυφαίος δωρητής"),
      "ui_gifts_load_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση του ποιος έστειλε δώρα."),
      "ui_whats_new": MessageLookupByLibrary.simpleMessage("Τι νέο υπάρχει"),
      "ui_whats_new_version":
          MessageLookupByLibrary.simpleMessage("Kyron \$version"),
      "ui_got_it": MessageLookupByLibrary.simpleMessage("Εντάξει"),
      "ui_check_in_thanks": MessageLookupByLibrary.simpleMessage(
          "Ευχαριστούμε. Διαβάζουμε κάθε απάντηση."),
      "ui_check_in_title": MessageLookupByLibrary.simpleMessage(
          "Πώς σας φαίνεται το Kyron μέχρι τώρα;"),
      "ui_check_in_detail": MessageLookupByLibrary.simpleMessage(
          "Ημέρα \$day της δοκιμής σας. Ένα πάτημα αρκεί."),
      "ui_check_in_hint": MessageLookupByLibrary.simpleMessage(
          "Κάτι να διορθώσουμε ή να προσθέσουμε; (προαιρετικό)"),
      "ui_send": MessageLookupByLibrary.simpleMessage("Αποστολή"),
      "ui_not_now": MessageLookupByLibrary.simpleMessage("Όχι τώρα"),
      "ui_back_again_to_leave": MessageLookupByLibrary.simpleMessage(
          "Πατήστε ξανά Πίσω για έξοδο από το Kyron"),
      "ui_confirm_its_you_title":
          MessageLookupByLibrary.simpleMessage("Επιβεβαιώστε ότι είστε εσείς"),
      "ui_confirm_its_you_password": MessageLookupByLibrary.simpleMessage(
          "Εισαγάγετε τον κωδικό σας για να διαγράψετε τον λογαριασμό σας."),
      "ui_confirm_its_you_google": MessageLookupByLibrary.simpleMessage(
          "Συνδεθείτε ξανά με το Google για να διαγράψετε τον λογαριασμό σας."),
      "ui_confirm_its_you_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν λειτούργησε. Ελέγξτε το και δοκιμάστε ξανά."),
      "ui_browser_leave_title": MessageLookupByLibrary.simpleMessage(
          "Αυτή η σελίδα θέλει να ανοίξει άλλη εφαρμογή"),
      "ui_browser_leave_detail": MessageLookupByLibrary.simpleMessage(
          "Ζητά να ανοίξει έναν σύνδεσμο {scheme}."),
      "ui_about_build": MessageLookupByLibrary.simpleMessage("Έκδοση build"),
      "ui_about_cache_size": MessageLookupByLibrary.simpleMessage(
          "{size} εικόνες και αρχεία στην προσωρινή μνήμη"),
      "ui_about_freed":
          MessageLookupByLibrary.simpleMessage("Ελευθερώθηκαν {size}"),
      "ui_about_measuring": MessageLookupByLibrary.simpleMessage("Μέτρηση…"),
      "ui_about_nothing_to_clear": MessageLookupByLibrary.simpleMessage(
          "Δεν υπάρχει κάτι για εκκαθάριση"),
      "ui_about_storage":
          MessageLookupByLibrary.simpleMessage("Αποθηκευτικός χώρος"),
      "ui_about_version":
          MessageLookupByLibrary.simpleMessage("Έκδοση {version}"),
      "ui_blocked_tab": MessageLookupByLibrary.simpleMessage("Αποκλεισμένοι"),
      "ui_composer_posting_as_you":
          MessageLookupByLibrary.simpleMessage("Δημοσιεύεις ως εσύ"),
      "ui_composer_uploads_failed": MessageLookupByLibrary.simpleMessage(
          "Αυτά τα συνημμένα δεν ανέβηκαν. Πάτησε ένα για να ξαναδοκιμάσεις, ή αφαίρεσέ το."),
      "ui_email_change_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η αλλαγή του email σου. Δοκίμασε ξανά."),
      "ui_email_changes_after_link": MessageLookupByLibrary.simpleMessage(
          "Η διεύθυνσή σου αλλάζει όταν ανοίξεις τον σύνδεσμο που στέλνουμε."),
      "ui_email_check_link": MessageLookupByLibrary.simpleMessage(
          "Δες τον σύνδεσμο επιβεβαίωσης στο {email}."),
      "ui_email_enter":
          MessageLookupByLibrary.simpleMessage("Γράψε μια διεύθυνση email."),
      "ui_email_invalid": MessageLookupByLibrary.simpleMessage(
          "Δεν μοιάζει με διεύθυνση email."),
      "ui_email_same": MessageLookupByLibrary.simpleMessage(
          "Αυτή είναι ήδη η διεύθυνση email σου."),
      "ui_feedback_bug_hint": MessageLookupByLibrary.simpleMessage(
          "Τι έκανες, τι περίμενες και τι συνέβη αντί γι' αυτό."),
      "ui_feedback_idea_example": MessageLookupByLibrary.simpleMessage(
          "Να μπορώ να καρφιτσώσω μια δημοσίευση στο προφίλ μου"),
      "ui_feedback_idea_hint": MessageLookupByLibrary.simpleMessage(
          "Τι θα ήθελες και τι θα σου επέτρεπε να κάνεις."),
      "ui_feedback_idea_label":
          MessageLookupByLibrary.simpleMessage("Τι θα βοηθούσε"),
      "ui_feedback_kind_bug":
          MessageLookupByLibrary.simpleMessage("Ένα πρόβλημα"),
      "ui_feedback_kind_idea": MessageLookupByLibrary.simpleMessage("Μια ιδέα"),
      "ui_feedback_kind_question":
          MessageLookupByLibrary.simpleMessage("Μια ερώτηση"),
      "ui_feedback_privacy": MessageLookupByLibrary.simpleMessage(
          "Αυτό το διαβάζει μόνο η ομάδα του Kyron. Στέλνεται μαζί με τον λογαριασμό σου, για να απαντήσουμε με email, και με την έκδοση της εφαρμογής που χρησιμοποιείς. Αν διαγράψεις τον λογαριασμό σου, διαγράφεται κι αυτό."),
      "ui_feedback_question_example":
          MessageLookupByLibrary.simpleMessage("Πώς κάνω σίγαση σε μια λέξη;"),
      "ui_feedback_question_hint": MessageLookupByLibrary.simpleMessage(
          "Τι προσπαθείς να κάνεις και πού κόλλησες."),
      "ui_feedback_question_label":
          MessageLookupByLibrary.simpleMessage("Η ερώτησή σου"),
      "ui_feedback_unreachable": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η σύνδεση με το Kyron. Έλεγξε τη σύνδεσή σου και δοκίμασε ξανά. Δεν έχει γραφτεί τίποτα ακόμα, άρα δεν χάθηκε τίποτα."),
      "ui_log_clear": MessageLookupByLibrary.simpleMessage("Εκκαθάριση"),
      "ui_log_empty_detail": MessageLookupByLibrary.simpleMessage(
          "Τα αποτυχημένα αιτήματα και άλλα σημαντικά συμβάντα εμφανίζονται εδώ."),
      "ui_muted_tab": MessageLookupByLibrary.simpleMessage("Σε σίγαση"),
      "ui_muted_words_empty": MessageLookupByLibrary.simpleMessage(
          "Πρόσθεσε μια λέξη ή ετικέτα παραπάνω. Οι δημοσιεύσεις που την περιέχουν μένουν έξω από τη ροή σου."),
      "ui_muted_words_intro": MessageLookupByLibrary.simpleMessage(
          "Οι δημοσιεύσεις που περιέχουν οτιδήποτε από αυτά μένουν έξω από τη ροή σου. Κεφαλαία και πεζά δεν μετρούν, και μια λέξη ταιριάζει και μέσα σε μεγαλύτερες, έτσι το «spoiler» πιάνει και το «spoilers»."),
      "ui_nobody_blocked":
          MessageLookupByLibrary.simpleMessage("Κανείς αποκλεισμένος"),
      "ui_nobody_blocked_detail": MessageLookupByLibrary.simpleMessage(
          "Ο αποκλεισμός σάς κρύβει τον έναν από τον άλλον, και προς τις δύο κατευθύνσεις. Απόκλεισε κάποιον από το μενού στο προφίλ του."),
      "ui_nobody_muted":
          MessageLookupByLibrary.simpleMessage("Κανείς σε σίγαση"),
      "ui_nobody_muted_detail": MessageLookupByLibrary.simpleMessage(
          "Η σίγαση ενός λογαριασμού κρύβει τις δημοσιεύσεις του χωρίς να τον ενημερώνει. Βάλε κάποιον σε σίγαση από το μενού στο προφίλ του ή σε μια δημοσίευση."),
      "ui_password": MessageLookupByLibrary.simpleMessage("Κωδικός πρόσβασης"),
      "ui_password_mismatch":
          MessageLookupByLibrary.simpleMessage("Δεν ταιριάζουν."),
      "ui_password_other_devices": MessageLookupByLibrary.simpleMessage(
          "Μένεις συνδεδεμένος σε αυτή τη συσκευή. Οι άλλες συσκευές αποσυνδέονται."),
      "ui_password_too_short": MessageLookupByLibrary.simpleMessage(
          "Χρησιμοποίησε τουλάχιστον 8 χαρακτήρες."),
      "ui_password_update_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η ενημέρωση του κωδικού. Δοκίμασε ξανά."),
      "ui_password_updated":
          MessageLookupByLibrary.simpleMessage("Ο κωδικός ενημερώθηκε."),
      "ui_profile_did_copied":
          MessageLookupByLibrary.simpleMessage("Το DID αντιγράφηκε"),
      "ui_profile_empty_likes": MessageLookupByLibrary.simpleMessage(
          "Οι δημοσιεύσεις που σου αρέσουν φυλάσσονται εδώ, μόνο για σένα."),
      "ui_profile_empty_media_mine": MessageLookupByLibrary.simpleMessage(
          "Δεν έχεις δημοσιεύσει φωτογραφίες ή κλιπ."),
      "ui_profile_empty_media_other": MessageLookupByLibrary.simpleMessage(
          "Ο/Η {name} δεν έχει δημοσιεύσει φωτογραφίες ή κλιπ."),
      "ui_profile_empty_posts_mine": MessageLookupByLibrary.simpleMessage(
          "Ό,τι δημοσιεύεις εμφανίζεται εδώ."),
      "ui_profile_empty_posts_other": MessageLookupByLibrary.simpleMessage(
          "Ο/Η {name} δεν έχει δημοσιεύσει τίποτα ακόμα."),
      "ui_profile_load_failed_mine": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση του προφίλ σου"),
      "ui_profile_load_failed_other": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση του @{handle}"),
      "ui_pw_rule_length":
          MessageLookupByLibrary.simpleMessage("Τουλάχιστον 8 χαρακτήρες"),
      "ui_pw_rule_lower":
          MessageLookupByLibrary.simpleMessage("Πεζό γράμμα (a–z)"),
      "ui_pw_rule_number":
          MessageLookupByLibrary.simpleMessage("Τουλάχιστον ένας αριθμός"),
      "ui_pw_rule_symbol":
          MessageLookupByLibrary.simpleMessage("Σύμβολο (!@#…)"),
      "ui_pw_rule_upper":
          MessageLookupByLibrary.simpleMessage("Κεφαλαίο γράμμα (A–Z)"),
      "ui_report_entries": MessageLookupByLibrary.simpleMessage(
          "{count} πρόσφατες εγγραφές. Δες τες στο Σχετικά › Αρχείο καταγραφής πριν τις στείλεις."),
      "ui_report_privacy": MessageLookupByLibrary.simpleMessage(
          "Αυτό το διαβάζει μόνο η ομάδα του Kyron. Στέλνεται μαζί με τον λογαριασμό σου για να επικοινωνήσουμε μαζί σου. Διάβασε πρώτα το αρχείο στο Σχετικά › Αρχείο καταγραφής αν θέλεις να δεις τι ακριβώς στέλνεται μαζί."),
      "ui_report_sent":
          MessageLookupByLibrary.simpleMessage("Στάλθηκε, ευχαριστούμε."),
      "ui_report_sent_number": MessageLookupByLibrary.simpleMessage(
          "Στάλθηκε, ευχαριστούμε. Είναι η αναφορά #{number}."),
      "ui_report_what_went_wrong":
          MessageLookupByLibrary.simpleMessage("Τι πήγε στραβά;"),
      "ui_settings_about_help": MessageLookupByLibrary.simpleMessage(
          "Έκδοση, πολιτικές, κατάσταση και αρχείο καταγραφής"),
      "ui_settings_autoplay_help": MessageLookupByLibrary.simpleMessage(
          "Τα βίντεο να μην παίζουν μόνα τους καθώς κάνεις κύλιση"),
      "ui_settings_did_help": MessageLookupByLibrary.simpleMessage(
          "Το αποκεντρωμένο αναγνωριστικό σου"),
      "ui_settings_moderation":
          MessageLookupByLibrary.simpleMessage("Εποπτεία"),
      "ui_settings_moderation_help": MessageLookupByLibrary.simpleMessage(
          "Αναφορές και ενστάσεις που περιμένουν έλεγχο"),
      "ui_settings_muted_words_help": MessageLookupByLibrary.simpleMessage(
          "Κράτα έξω από τη ροή δημοσιεύσεις που τα περιέχουν"),
      "ui_settings_not_signed_in":
          MessageLookupByLibrary.simpleMessage("Δεν έχεις συνδεθεί"),
      "ui_settings_notifications_help":
          MessageLookupByLibrary.simpleMessage("Προτιμήσεις ειδοποιήσεων"),
      "ui_settings_privacy_safety":
          MessageLookupByLibrary.simpleMessage("Απόρρητο και ασφάλεια"),
      "ui_settings_standing_help": MessageLookupByLibrary.simpleMessage(
          "Αποφάσεις για τον λογαριασμό σου, και ενστάσεις"),
      "ui_settings_text_size_help":
          MessageLookupByLibrary.simpleMessage("Προσαρμογή μεγέθους κειμένου"),
      "ui_settings_your_account":
          MessageLookupByLibrary.simpleMessage("Ο λογαριασμός σου"),
      "ui_soon_lens_detail": MessageLookupByLibrary.simpleMessage(
          "Η εγγραφή και δημοσίευση φακών AR είναι ακόμα υπό κατασκευή. Τίποτα από όσα καταγράφεις δεν θα αποθηκευόταν ακόμα, γι' αυτό η κάμερα μένει κλειστή."),
      "ui_soon_lens_heading": MessageLookupByLibrary.simpleMessage(
          "Οι φακοί δεν είναι έτοιμοι ακόμα"),
      "ui_soon_lens_title": MessageLookupByLibrary.simpleMessage("Φακός AR"),
      "ui_soon_live_detail": MessageLookupByLibrary.simpleMessage(
          "Η ζωντανή μετάδοση χρειάζεται διακομιστή πολυμέσων που το Kyron δεν τρέχει ακόμα. Αν ξεκινούσες μετάδοση τώρα, θα βρισκόσουν σε ένα δωμάτιο όπου δεν μπορεί να μπει κανείς. Η εγγραφή φωνητικής δημοσίευσης λειτουργεί ήδη."),
      "ui_soon_live_heading": MessageLookupByLibrary.simpleMessage(
          "Η ζωντανή μετάδοση δεν είναι έτοιμη ακόμα"),
      "ui_soon_live_title":
          MessageLookupByLibrary.simpleMessage("Ζωντανή μετάδοση"),
      "ui_soon_poll_detail": MessageLookupByLibrary.simpleMessage(
          "Οι δημοσκοπήσεις χρειάζονται ένα μέρος για να κρατούν τις επιλογές και να μετρούν τις ψήφους. Αυτό δεν υπάρχει ακόμα, οπότε μια δημοσκόπηση που δημοσιεύεται σήμερα θα έχανε κάθε απάντηση."),
      "ui_soon_poll_heading": MessageLookupByLibrary.simpleMessage(
          "Οι δημοσκοπήσεις δεν είναι έτοιμες ακόμα"),
      "ui_soon_poll_title": MessageLookupByLibrary.simpleMessage("Δημοσκόπηση"),
      "ui_soon_write_instead": MessageLookupByLibrary.simpleMessage(
          "Γράψε μια δημοσίευση κειμένου αντί γι' αυτό"),
      "ui_status_check_again":
          MessageLookupByLibrary.simpleMessage("Έλεγχος ξανά"),
      "ui_status_detail": MessageLookupByLibrary.simpleMessage("Λεπτομέρεια"),
      "ui_status_mirror":
          MessageLookupByLibrary.simpleMessage("Πίνακες καθρέφτες"),
      "ui_status_not_right": MessageLookupByLibrary.simpleMessage(
          "Το Kyron απάντησε, αλλά κάτι δεν πάει καλά."),
      "ui_status_round_trip":
          MessageLookupByLibrary.simpleMessage("Χρόνος απόκρισης"),
      "ui_support_ask":
          MessageLookupByLibrary.simpleMessage("Κάνε μια ερώτηση"),
      "ui_support_ask_detail": MessageLookupByLibrary.simpleMessage(
          "Για τον λογαριασμό σου ή για το πώς λειτουργεί κάτι"),
      "ui_support_by_email": MessageLookupByLibrary.simpleMessage("Με email"),
      "ui_support_crash_detail": MessageLookupByLibrary.simpleMessage(
          "Αν το Kyron κατέρρευσε: στέλνει και το αρχείο καταγραφής της εφαρμογής"),
      "ui_support_in_app":
          MessageLookupByLibrary.simpleMessage("Στην εφαρμογή"),
      "ui_support_intro": MessageLookupByLibrary.simpleMessage(
          "Γράψε στην ομάδα του Kyron από εδώ. Φτάνει σε εμάς ιδιωτικά, μαζί με τον λογαριασμό σου, και απαντάμε στη διεύθυνση email του."),
      "ui_support_no_mail": MessageLookupByLibrary.simpleMessage(
          "Δεν άνοιξε καμία εφαρμογή email. Το {address} αντιγράφηκε."),
      "ui_support_privacy":
          MessageLookupByLibrary.simpleMessage("Απόρρητο και τα δεδομένα σου"),
      "ui_support_report":
          MessageLookupByLibrary.simpleMessage("Αναφορά προβλήματος"),
      "ui_support_report_detail": MessageLookupByLibrary.simpleMessage(
          "Κάτι είναι χαλασμένο ή δεν κάνει αυτό που πρέπει"),
      "ui_support_report_hint": MessageLookupByLibrary.simpleMessage(
          "Για να αναφέρεις μια δημοσίευση ή έναν λογαριασμό, χρησιμοποίησε το μενού του: έτσι ξέρουμε ακριβώς ποιο εννοείς."),
      "ui_support_safety":
          MessageLookupByLibrary.simpleMessage("Ασφάλεια και κατάχρηση"),
      "ui_support_status_detail": MessageLookupByLibrary.simpleMessage(
          "Αν το Kyron έχει πέσει για όλους ή μόνο για σένα"),
      "ui_text_size_large": MessageLookupByLibrary.simpleMessage("Μεγάλο"),
      "ui_text_size_larger": MessageLookupByLibrary.simpleMessage("Μεγαλύτερο"),
      "ui_text_size_medium": MessageLookupByLibrary.simpleMessage("Μεσαίο"),
      "ui_text_size_preview": MessageLookupByLibrary.simpleMessage(
          "Το Kyron είναι ένα μέρος για να πεις κάτι που αξίζει να διαβαστεί."),
      "ui_text_size_small": MessageLookupByLibrary.simpleMessage("Μικρό"),
      "ui_theme_dark_detail":
          MessageLookupByLibrary.simpleMessage("Πάντα σκούρο"),
      "ui_theme_dim": MessageLookupByLibrary.simpleMessage("Αχνό"),
      "ui_theme_dim_detail": MessageLookupByLibrary.simpleMessage(
          "Ένα πιο απαλό σκούρο, γκριζομπλέ αντί για μαύρο"),
      "ui_theme_light_detail":
          MessageLookupByLibrary.simpleMessage("Πάντα φωτεινό"),
      "ui_theme_system_detail": MessageLookupByLibrary.simpleMessage(
          "Ακολουθεί τη ρύθμιση φωτεινού ή σκούρου του τηλεφώνου"),
      "ui_unblock": MessageLookupByLibrary.simpleMessage("Άρση αποκλεισμού"),
      "ui_unmute": MessageLookupByLibrary.simpleMessage("Άρση σίγασης"),
      "ui_verify_about": MessageLookupByLibrary.simpleMessage("Ποιος είσαι"),
      "ui_verify_about_help": MessageLookupByLibrary.simpleMessage(
          "Με δικά σου λόγια, τι πρέπει να ξέρει αυτός που ελέγχει."),
      "ui_verify_about_hint": MessageLookupByLibrary.simpleMessage(
          "Γράφω για πουλιά εδώ και στον δικό μου ιστότοπο."),
      "ui_verify_add_link":
          MessageLookupByLibrary.simpleMessage("Προσθήκη άλλου συνδέσμου"),
      "ui_verify_again": MessageLookupByLibrary.simpleMessage(
          "Μπορείς να ζητήσεις ξανά από {date}."),
      "ui_verify_ask":
          MessageLookupByLibrary.simpleMessage("Αίτηση επαλήθευσης"),
      "ui_verify_before": MessageLookupByLibrary.simpleMessage("Πριν ζητήσεις"),
      "ui_verify_cat_creator":
          MessageLookupByLibrary.simpleMessage("Δημιουργός"),
      "ui_verify_cat_journalist":
          MessageLookupByLibrary.simpleMessage("Δημοσιογράφος"),
      "ui_verify_cat_org":
          MessageLookupByLibrary.simpleMessage("Οργανισμός ή επωνυμία"),
      "ui_verify_cat_other": MessageLookupByLibrary.simpleMessage("Κάτι άλλο"),
      "ui_verify_cat_public":
          MessageLookupByLibrary.simpleMessage("Δημόσιο πρόσωπο"),
      "ui_verify_denied": MessageLookupByLibrary.simpleMessage(
          "Το αίτημα {number} δεν εγκρίθηκε"),
      "ui_verify_done":
          MessageLookupByLibrary.simpleMessage("Έχεις επαληθευτεί"),
      "ui_verify_edit_profile":
          MessageLookupByLibrary.simpleMessage("Επεξεργασία προφίλ"),
      "ui_verify_email_enter_code":
          MessageLookupByLibrary.simpleMessage("Γράψε τον 6ψήφιο κωδικό"),
      "ui_verify_email_resend_in": MessageLookupByLibrary.simpleMessage(
          "Επαναποστολή κωδικού σε {seconds} δευτερόλεπτα"),
      "ui_verify_email_sent_to":
          MessageLookupByLibrary.simpleMessage("Τον στείλαμε στο {email}"),
      "ui_verify_email_verify":
          MessageLookupByLibrary.simpleMessage("Επαλήθευση"),
      "ui_verify_hero":
          MessageLookupByLibrary.simpleMessage("Επαληθεύσου στο Kyron"),
      "ui_verify_hero_1": MessageLookupByLibrary.simpleMessage("Πάρε"),
      "ui_verify_hero_2": MessageLookupByLibrary.simpleMessage("επαλήθευση"),
      "ui_verify_hero_3": MessageLookupByLibrary.simpleMessage("στο Kyron."),
      "ui_verify_intro": MessageLookupByLibrary.simpleMessage(
          "Το σήμα δείχνει ότι κάποιος από την ομάδα του Kyron έλεγξε ότι αυτός ο λογαριασμός είναι αυτός που λέει. Δεν δίνει επιπλέον προβολή και δεν πωλείται."),
      "ui_verify_keeps": MessageLookupByLibrary.simpleMessage(
          "Το σήμα μένει όσο μένει το όνομά σου. Αν αλλάξεις όνομα, φεύγει μέχρι κάποιος να ελέγξει το νέο."),
      "ui_verify_link_first":
          MessageLookupByLibrary.simpleMessage("Πού μπορούμε να ελέγξουμε"),
      "ui_verify_link_more":
          MessageLookupByLibrary.simpleMessage("Άλλος σύνδεσμος"),
      "ui_verify_links_help": MessageLookupByLibrary.simpleMessage(
          "Ένας ιστότοπος ή άλλο προφίλ που λέει ότι αυτός ο λογαριασμός Kyron είναι δικός σου: βάλε εκεί το όνομά σου στο Kyron ή έναν σύνδεσμο στο προφίλ σου. Το Kyron δεν ζητά ποτέ έγγραφα ταυτότητας."),
      "ui_verify_load_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η φόρτωση της κατάστασής σου"),
      "ui_verify_need_ticks": MessageLookupByLibrary.simpleMessage(
          "Όλα τα παραπάνω χρειάζονται τικ πριν μπορέσεις να ζητήσεις."),
      "ui_verify_req_age": MessageLookupByLibrary.simpleMessage(
          "Λογαριασμός τουλάχιστον {days} ημερών"),
      "ui_verify_req_bio": MessageLookupByLibrary.simpleMessage(
          "Ένα βιογραφικό που λέει ποιος είσαι"),
      "ui_verify_req_name":
          MessageLookupByLibrary.simpleMessage("Το όνομά σου στο προφίλ"),
      "ui_verify_req_photo":
          MessageLookupByLibrary.simpleMessage("Μια φωτογραφία προφίλ"),
      "ui_verify_req_standing": MessageLookupByLibrary.simpleMessage(
          "Τίποτα στο ιστορικό σου τις τελευταίες {days} ημέρες"),
      "ui_verify_sent": MessageLookupByLibrary.simpleMessage(
          "Στάλθηκε. Θα το δει ένας άνθρωπος."),
      "ui_verify_since": MessageLookupByLibrary.simpleMessage("Από {date}."),
      "ui_verify_step_ask": MessageLookupByLibrary.simpleMessage("Αίτηση"),
      "ui_verify_step_ask_detail": MessageLookupByLibrary.simpleMessage(
          "Ποιος είσαι, και ένας σύνδεσμος\nπου το αποδεικνύει"),
      "ui_verify_step_badge": MessageLookupByLibrary.simpleMessage("Το σήμα"),
      "ui_verify_step_badge_detail": MessageLookupByLibrary.simpleMessage(
          "Δίπλα στο όνομά σου,\nόπου εμφανίζεται"),
      "ui_verify_step_check":
          MessageLookupByLibrary.simpleMessage("Ένας άνθρωπος\nελέγχει"),
      "ui_verify_step_check_detail": MessageLookupByLibrary.simpleMessage(
          "Κάποιος από την ομάδα\nανοίγει τους συνδέσμους σου"),
      "ui_verify_title": MessageLookupByLibrary.simpleMessage("Επαλήθευση"),
      "ui_verify_waiting": MessageLookupByLibrary.simpleMessage(
          "Το αίτημα {number} το εξετάζει ένας άνθρωπος"),
      "ui_verify_waiting_detail": MessageLookupByLibrary.simpleMessage(
          "Στάλθηκε {date}, ως {category}. Θα λάβεις ειδοποίηση όταν αποφασιστεί."),
      "ui_verify_withdraw":
          MessageLookupByLibrary.simpleMessage("Απόσυρση αιτήματος"),
      "ui_verify_withdrawn":
          MessageLookupByLibrary.simpleMessage("Το αίτημα αποσύρθηκε."),
      "ui_voice_finish_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η ολοκλήρωση της εγγραφής: {error}"),
      "ui_voice_limit": MessageLookupByLibrary.simpleMessage("Έως δέκα λεπτά."),
      "ui_voice_listening": MessageLookupByLibrary.simpleMessage("Ακούω…"),
      "ui_voice_no_mic": MessageLookupByLibrary.simpleMessage(
          "Το Kyron χρειάζεται άδεια για το μικρόφωνο για να ηχογραφήσει. Μπορείς να τη δώσεις στις ρυθμίσεις της συσκευής."),
      "ui_voice_start_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η έναρξη της εγγραφής: {error}"),
      "ui_2fa_title":
          MessageLookupByLibrary.simpleMessage("Σύνδεση δύο βημάτων"),
      "ui_2fa_help": MessageLookupByLibrary.simpleMessage(
          "Κωδικός εφαρμογής ελέγχου ταυτότητας για τα εργαλεία της ομάδας"),
      "ui_2fa_intro": MessageLookupByLibrary.simpleMessage(
          "Τα εργαλεία της ομάδας ζητούν κωδικό από εφαρμογή ελέγχου ταυτότητας εκτός από τη σύνδεσή σου, ώστε ένας κλεμμένος κωδικός πρόσβασης μόνος του να μην αρκεί."),
      "ui_2fa_on": MessageLookupByLibrary.simpleMessage(
          "Η σύνδεση δύο βημάτων είναι ενεργή."),
      "ui_2fa_remove": MessageLookupByLibrary.simpleMessage("Αφαίρεση"),
      "ui_2fa_set_up": MessageLookupByLibrary.simpleMessage("Ρύθμιση"),
      "ui_2fa_scan": MessageLookupByLibrary.simpleMessage(
          "Σάρωσε αυτό με την εφαρμογή ελέγχου ταυτότητας ή εισήγαγε το κλειδί παρακάτω. Πρόσθεσέ το σε δύο εφαρμογές αν μπορείς: αν χάσεις τη μοναδική, θα πρέπει να ζητήσεις από την υποστήριξη να το αφαιρέσει."),
      "ui_2fa_key": MessageLookupByLibrary.simpleMessage("Κλειδί ρύθμισης"),
      "ui_2fa_copied": MessageLookupByLibrary.simpleMessage(
          "Το κλειδί ρύθμισης αντιγράφηκε"),
      "ui_2fa_confirm": MessageLookupByLibrary.simpleMessage("Επιβεβαίωση"),
      "ui_2fa_failed": MessageLookupByLibrary.simpleMessage(
          "Δεν ήταν δυνατή η έναρξη της ρύθμισης. Δοκίμασε ξανά."),
      "ui_2fa_wrong": MessageLookupByLibrary.simpleMessage(
          "Αυτός ο κωδικός δεν λειτούργησε. Έλεγξε την ώρα στο τηλέφωνό σου και δοκίμασε ξανά."),
      "ui_2fa_code": MessageLookupByLibrary.simpleMessage("Κωδικός 6 ψηφίων"),
      "ui_2fa_enter": MessageLookupByLibrary.simpleMessage(
          "Εισήγαγε τον κωδικό από την εφαρμογή ελέγχου ταυτότητας"),
      "ui_2fa_verify": MessageLookupByLibrary.simpleMessage("Επαλήθευση"),
      "ui_password_breached": MessageLookupByLibrary.simpleMessage(
          "Αυτός ο κωδικός πρόσβασης έχει εμφανιστεί σε διαρροή δεδομένων, άρα είναι από τους πρώτους που δοκιμάζουν οι επιτιθέμενοι. Διάλεξε άλλον."),
      "ui_wallet_title": MessageLookupByLibrary.simpleMessage("Πορτοφόλι"),
      "ui_wallet_spendable":
          MessageLookupByLibrary.simpleMessage("Νομίσματα για χρήση"),
      "ui_wallet_received":
          MessageLookupByLibrary.simpleMessage("Συνολικά έσοδα από δώρα"),
      "ui_wallet_qualifying": MessageLookupByLibrary.simpleMessage(
          "Από επιλέξιμα δώρα, πριν από τους ελέγχους πληρωμής"),
      "ui_wallet_available_earnings": MessageLookupByLibrary.simpleMessage(
          "Διαθέσιμο μετά από κρατήσεις πληρωμών και δεσμεύσεις"),
    };

final messageLookup = MessageLookup();
