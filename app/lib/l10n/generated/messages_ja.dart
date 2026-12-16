import 'package:intl/message_lookup_by_library.dart';

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ja';

  Map<String, dynamic> get messages => _notInlinedMessages(_notInlinedMessages);
}

Map<String, dynamic> _notInlinedMessages(_) => <String, dynamic>{
      "about": MessageLookupByLibrary.simpleMessage("概要"),
      "addAnAnswer": MessageLookupByLibrary.simpleMessage("回答を追加"),
      "agreeAndContinue": MessageLookupByLibrary.simpleMessage("同意して続行"),
      "answerNumber": (Object a0) => "回答 ${a0}",
      "arLens": MessageLookupByLibrary.simpleMessage("ARレンズ"),
      "attachSystemLog": MessageLookupByLibrary.simpleMessage("システムログを添付"),
      "aWordPhraseOrTag":
          MessageLookupByLibrary.simpleMessage("単語、フレーズ、または #tag"),
      "block": MessageLookupByLibrary.simpleMessage("ブロック"),
      "blockAuthor": (Object a0) => "${a0}をブロックしますか？",
      "buildDetailsCopied":
          MessageLookupByLibrary.simpleMessage("ビルドの詳細をコピーしました"),
      "bullet": MessageLookupByLibrary.simpleMessage("•"),
      "cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
      "change": MessageLookupByLibrary.simpleMessage("変更"),
      "changeEmail": MessageLookupByLibrary.simpleMessage("メールアドレスを変更"),
      "checkKyronReachable": MessageLookupByLibrary.simpleMessage(
        "Kyronに接続できるか確認する",
      ),
      "checkEmailConfirm": MessageLookupByLibrary.simpleMessage(
        "アカウントの確認のためにメールを確認してください。",
      ),
      "closeCommunity": (Object a0) => "${a0}を閉じますか？",
      "closeIt": MessageLookupByLibrary.simpleMessage("閉じる"),
      "closeThisCommunity":
          MessageLookupByLibrary.simpleMessage("このコミュニティを閉じる"),
      "confirmPassword": MessageLookupByLibrary.simpleMessage("パスワードの確認"),
      "contactSupport": MessageLookupByLibrary.simpleMessage("サポートに連絡"),
      "continueWithEmail": MessageLookupByLibrary.simpleMessage("メールで続行"),
      "copy": MessageLookupByLibrary.simpleMessage("コピー"),
      "copyReportInstead": MessageLookupByLibrary.simpleMessage("代わりにレポートをコピー"),
      "couldNotOpenGoogleSignIn": (Object a0) => "Googleのサインインを開けませんでした。${a0}",
      "couldNotSignOut": (Object a0) => "サインアウトできませんでした: ${a0}",
      "couldNotTakePicture":
          MessageLookupByLibrary.simpleMessage("写真を撮影できませんでした。"),
      "country_helper":
          MessageLookupByLibrary.simpleMessage("プロフィールと投稿の下に表示されます。"),
      "country_no_match":
          MessageLookupByLibrary.simpleMessage("「{query}」に一致する国はありません。"),
      "country_none": MessageLookupByLibrary.simpleMessage("国を表示しない"),
      "country_search": MessageLookupByLibrary.simpleMessage("国を検索"),
      "country_shown": MessageLookupByLibrary.simpleMessage(
          "プロフィールと投稿の下に表示されます。誰かの投稿を見ると、あなたの国はその人のインサイトで集計されます。5人以上のグループでのみ集計され、名前が出ることはありません。"),
      "country_suggested": MessageLookupByLibrary.simpleMessage("スマートフォンの設定から"),
      "create": MessageLookupByLibrary.simpleMessage("作成"),
      "createAccount": MessageLookupByLibrary.simpleMessage("アカウントを作成"),
      "createYourAccount":
          MessageLookupByLibrary.simpleMessage("アカウントを作成してください"),
      "createYourProfile":
          MessageLookupByLibrary.simpleMessage("プロフィールを作成してください"),
      "delete": MessageLookupByLibrary.simpleMessage("削除"),
      "deleteThisComment":
          MessageLookupByLibrary.simpleMessage("このコメントを削除しますか？"),
      "deleteThisPost": MessageLookupByLibrary.simpleMessage("この投稿を削除しますか？"),
      "describeAttachment": MessageLookupByLibrary.simpleMessage(
        "この添付ファイルを説明してください",
      ),
      "description": MessageLookupByLibrary.simpleMessage("説明"),
      "didCopied": MessageLookupByLibrary.simpleMessage("DIDをクリップボードにコピーしました"),
      "done": MessageLookupByLibrary.simpleMessage("完了"),
      "drafts": MessageLookupByLibrary.simpleMessage("下書き"),
      "editProfile": MessageLookupByLibrary.simpleMessage("プロフィールを編集"),
      "emailNotifications": MessageLookupByLibrary.simpleMessage("メール通知"),
      "faceTrackingUnavailable": MessageLookupByLibrary.simpleMessage(
        "このデバイスでは顔追跡機能は利用できません。",
      ),
      "follow_author": MessageLookupByLibrary.simpleMessage("{name}さんをフォロー"),
      "followers": MessageLookupByLibrary.simpleMessage("フォロワー"),
      "following": MessageLookupByLibrary.simpleMessage("フォロー中"),
      "forgotPassword": MessageLookupByLibrary.simpleMessage("パスワードをお忘れですか？"),
      "guidesAndAnswers":
          MessageLookupByLibrary.simpleMessage("よくある質問へのガイドと回答"),
      "handle": MessageLookupByLibrary.simpleMessage("ハンドル名"),
      "helpCentre": MessageLookupByLibrary.simpleMessage("ヘルプセンター"),
      "helpAndSupport": MessageLookupByLibrary.simpleMessage("ヘルプ＆サポート"),
      "inOneLine": MessageLookupByLibrary.simpleMessage("一行で"),
      "ins_account": MessageLookupByLibrary.simpleMessage("あなたのアカウント"),
      "ins_act_community": MessageLookupByLibrary.simpleMessage("コミュニティを開く"),
      "ins_act_post": MessageLookupByLibrary.simpleMessage("投稿する"),
      "ins_act_post_open": MessageLookupByLibrary.simpleMessage("投稿を見る"),
      "ins_act_profile": MessageLookupByLibrary.simpleMessage("プロフィールを編集"),
      "ins_active": MessageLookupByLibrary.simpleMessage("アクティブな時間"),
      "ins_active_note": MessageLookupByLibrary.simpleMessage("あなたのタイムゾーンで表示。"),
      "ins_ages": MessageLookupByLibrary.simpleMessage("年齢"),
      "ins_ages_note":
          MessageLookupByLibrary.simpleMessage("誕生日を登録している、リーチした{known}人から。"),
      "ins_chart": MessageLookupByLibrary.simpleMessage("日ごとのリーチした人"),
      "ins_communities": MessageLookupByLibrary.simpleMessage("参加しているコミュニティ"),
      "ins_countries": MessageLookupByLibrary.simpleMessage("国"),
      "ins_countries_note": MessageLookupByLibrary.simpleMessage(
          "プロフィールに国を設定している、リーチした{known}人のデータです。"),
      "ins_days": MessageLookupByLibrary.simpleMessage("過去{days}日間"),
      "ins_failed": MessageLookupByLibrary.simpleMessage("インサイトを読み込めませんでした"),
      "ins_followers": MessageLookupByLibrary.simpleMessage("フォロワー"),
      "ins_group_small":
          MessageLookupByLibrary.simpleMessage("表示できるほど大きなグループはまだありません。"),
      "ins_grow": MessageLookupByLibrary.simpleMessage("伸ばすには"),
      "ins_interests": MessageLookupByLibrary.simpleMessage("フォローしているトピック"),
      "ins_likes": MessageLookupByLibrary.simpleMessage("いいね"),
      "ins_new": MessageLookupByLibrary.simpleMessage("新規"),
      "ins_new_followers": MessageLookupByLibrary.simpleMessage("新しいフォロワー"),
      "ins_no_posts_reached":
          MessageLookupByLibrary.simpleMessage("この期間、あなたの投稿は誰にも届きませんでした。"),
      "ins_non_followers": MessageLookupByLibrary.simpleMessage("フォローしていない人"),
      "ins_not_collected_city": MessageLookupByLibrary.simpleMessage(
          "国は各自がプロフィールで選んだものです。Kyronは誰の市区町村や性別も収集しないため、それらについて表示できるものはありません。"),
      "ins_opens": MessageLookupByLibrary.simpleMessage("開いた回数"),
      "ins_post_line": MessageLookupByLibrary.simpleMessage(
          "{reach}人にリーチ · いいね{likes} · 返信{replies}"),
      "ins_reach": MessageLookupByLibrary.simpleMessage("リーチした人"),
      "ins_reach_note": MessageLookupByLibrary.simpleMessage(
          "一人につき一度だけ数えます。あなたの投稿が初めて表示された、または初めて開いた人です。新しいフォロワーは今もフォロー中の人で、フォロー解除は数えていません。"),
      "ins_replies": MessageLookupByLibrary.simpleMessage("返信"),
      "ins_reposts": MessageLookupByLibrary.simpleMessage("リポスト"),
      "ins_saves": MessageLookupByLibrary.simpleMessage("保存"),
      "ins_small": MessageLookupByLibrary.simpleMessage(
          "この期間に{floor}人があなたの投稿を見ると、オーディエンスがどんな人か表示されます。それより少ないと、特定の誰かを指してしまうおそれがあります。"),
      "ins_small_title": MessageLookupByLibrary.simpleMessage("まだ人数が足りません"),
      "ins_sum_mostly_followers": MessageLookupByLibrary.simpleMessage(
          "そのうち{pct}%はすでにフォロワーです。投稿は主にあなたを知っている人に届いています。"),
      "ins_sum_mostly_strangers": MessageLookupByLibrary.simpleMessage(
          "そのうち{pct}%はまだあなたをフォローしていません。投稿が見つけられています。"),
      "ins_sum_reach_down_pct": MessageLookupByLibrary.simpleMessage(
          "{reach}人にリーチしました。前の期間より{pct}%少ない数です。"),
      "ins_sum_reach_first":
          MessageLookupByLibrary.simpleMessage("過去{days}日間で{reach}人にリーチしました。"),
      "ins_sum_reach_flat":
          MessageLookupByLibrary.simpleMessage("{reach}人にリーチしました。前の期間とほぼ同じです。"),
      "ins_sum_reach_none":
          MessageLookupByLibrary.simpleMessage("過去{days}日間、新しく投稿を見た人はいません。"),
      "ins_sum_reach_up_pct": MessageLookupByLibrary.simpleMessage(
          "{reach}人にリーチしました。前の期間より{pct}%多い数です。"),
      "ins_sum_reach_up_times": MessageLookupByLibrary.simpleMessage(
          "{reach}人にリーチしました。前の期間の{times}×です。"),
      "ins_sum_top_interest": MessageLookupByLibrary.simpleMessage(
          "ほかのどのトピックよりも多くの人が{name}をフォローしています。"),
      "ins_tab_audience": MessageLookupByLibrary.simpleMessage("オーディエンス"),
      "ins_tab_overview": MessageLookupByLibrary.simpleMessage("概要"),
      "ins_tip_add_avatar": MessageLookupByLibrary.simpleMessage(
          "投稿を見つけた人は、フォローする前にプロフィールを見ます。顔やロゴがあれば、そこに誰かいるとわかります。"),
      "ins_tip_add_avatar_t":
          MessageLookupByLibrary.simpleMessage("プロフィール写真を追加"),
      "ins_tip_add_bio": MessageLookupByLibrary.simpleMessage(
          "何について投稿しているかを一行で書きましょう。初めての人が、フォローすると何が得られるかわかります。"),
      "ins_tip_add_bio_t": MessageLookupByLibrary.simpleMessage("自己紹介を書く"),
      "ins_tip_add_topics": MessageLookupByLibrary.simpleMessage(
          "{total}件の投稿のうち{without}件にトピックがありませんでした。トピックを付けると、そのトピックのフィードやフォローしている人の前に投稿が出ます。"),
      "ins_tip_add_topics_t":
          MessageLookupByLibrary.simpleMessage("投稿にトピックを付ける"),
      "ins_tip_answer_comments": MessageLookupByLibrary.simpleMessage(
          "{received}人があなたの投稿に返信し、あなたは{answered}件に応えました。書いてくれるほど関心がある人たちです。応えれば常連になってくれます。"),
      "ins_tip_answer_comments_t":
          MessageLookupByLibrary.simpleMessage("返信に応えましょう"),
      "ins_tip_best_time": MessageLookupByLibrary.simpleMessage(
          "あなたのオーディエンスが最もアクティブなのは{when}です。その少し前に投稿すれば、見てくれる人がいます。"),
      "ins_tip_best_time_t":
          MessageLookupByLibrary.simpleMessage("みんながいる時間に投稿"),
      "ins_tip_convert_strangers": MessageLookupByLibrary.simpleMessage(
          "フォローしていない{reached}人があなたの投稿を見て、{gained}人がフォローしました。自己紹介と最新の投稿で、あなたに何を期待できるか伝えましょう。"),
      "ins_tip_convert_strangers_t":
          MessageLookupByLibrary.simpleMessage("読者をフォロワーに"),
      "ins_tip_more_like_top": MessageLookupByLibrary.simpleMessage(
          "ある投稿は、いつもの投稿の{times}×の人に届きました。何が違ったのかを見て、それをもっと続けましょう。"),
      "ins_tip_more_like_top_t":
          MessageLookupByLibrary.simpleMessage("うまくいったことをもっと"),
      "ins_tip_post_in_community": MessageLookupByLibrary.simpleMessage(
          "あなたの投稿を見る人の多くが{name}にいます。そこに投稿すれば、ほかのメンバーにも届きます。"),
      "ins_tip_post_in_community_t":
          MessageLookupByLibrary.simpleMessage("{name}に投稿"),
      "ins_tip_post_more": MessageLookupByLibrary.simpleMessage(
          "{days}日間で{posts}回投稿しました。投稿のたびに見つけてもらえるチャンスが増え、一定のペースがフォロワーのフィードにあなたを残します。"),
      "ins_tip_post_more_t": MessageLookupByLibrary.simpleMessage("もっと頻繁に投稿"),
      "ins_tip_post_something": MessageLookupByLibrary.simpleMessage(
          "過去{days}日間、投稿していません。投稿がなければ誰にも届きません。"),
      "ins_tip_post_something_t":
          MessageLookupByLibrary.simpleMessage("何か投稿しましょう"),
      "ins_title": MessageLookupByLibrary.simpleMessage("インサイト"),
      "ins_top_posts": MessageLookupByLibrary.simpleMessage("人気の投稿"),
      "ins_vs_before": MessageLookupByLibrary.simpleMessage("前の{days}日間と比べて"),
      "itDisappearsForBoth":
          MessageLookupByLibrary.simpleMessage("両者の画面から消えます。"),
      "itWillBeRemoved": MessageLookupByLibrary.simpleMessage("スレッドから削除されます。"),
      "keepEditing": MessageLookupByLibrary.simpleMessage("編集を続ける"),
      "kyron": MessageLookupByLibrary.simpleMessage("Kyron"),
      "lagosDesign": MessageLookupByLibrary.simpleMessage("Lagos Design"),
      "leave": MessageLookupByLibrary.simpleMessage("退会"),
      "leaveCommunity": (Object a0) => "「${a0}」を退会しますか？",
      "letBackIn": MessageLookupByLibrary.simpleMessage("再入室を許可"),
      "loadMore": MessageLookupByLibrary.simpleMessage("さらに読み込む"),
      "logCleared": MessageLookupByLibrary.simpleMessage("ログがクリアされました"),
      "logCopied": MessageLookupByLibrary.simpleMessage("ログをコピーしました"),
      "logIn": MessageLookupByLibrary.simpleMessage("ログイン"),
      "logOut": MessageLookupByLibrary.simpleMessage("ログアウト"),
      "logOutQuestion": MessageLookupByLibrary.simpleMessage("ログアウトしますか？"),
      "message": MessageLookupByLibrary.simpleMessage("メッセージ"),
      "mute": MessageLookupByLibrary.simpleMessage("ミュート"),
      "mutedAndBlocked": MessageLookupByLibrary.simpleMessage("ミュートおよびブロック済み"),
      "mutedWordsAndTags": MessageLookupByLibrary.simpleMessage("ミュートした単語とタグ"),
      "name": MessageLookupByLibrary.simpleMessage("名前"),
      "nameScreen": MessageLookupByLibrary.simpleMessage("<name>画面"),
      "newEmailAddress": MessageLookupByLibrary.simpleMessage("新しいメールアドレス"),
      "newPassword": MessageLookupByLibrary.simpleMessage("新しいパスワード"),
      "ui_note_read_more": MessageLookupByLibrary.simpleMessage("続きを読む"),
      "ui_post_note": MessageLookupByLibrary.simpleMessage("ノート"),
      "ui_post_note_title": MessageLookupByLibrary.simpleMessage("タイトル（任意）"),
      "ui_post_note_body": MessageLookupByLibrary.simpleMessage("書き始めましょう…"),
      "newPost": MessageLookupByLibrary.simpleMessage("新しい投稿"),
      "nothingToCopy": MessageLookupByLibrary.simpleMessage("コピーするものがありません"),
      "notifications": MessageLookupByLibrary.simpleMessage("通知"),
      "notNow": MessageLookupByLibrary.simpleMessage("今はしない"),
      "notSentTapRetry": MessageLookupByLibrary.simpleMessage(
        "送信されませんでした。タップして再試行してください",
      ),
      "openInBrowser": MessageLookupByLibrary.simpleMessage("ブラウザで開く"),
      "pageNotFound": MessageLookupByLibrary.simpleMessage("ページが見つかりません"),
      "pickYourInterests": MessageLookupByLibrary.simpleMessage("興味のある分野を選択"),
      "post": MessageLookupByLibrary.simpleMessage("投稿"),
      "postAnalytics": MessageLookupByLibrary.simpleMessage("投稿分析"),
      "postInCommunity": (Object a0) => "「${a0}」に投稿する",
      "postTextCopied": MessageLookupByLibrary.simpleMessage("投稿文をコピーしました"),
      "profileUpdated": MessageLookupByLibrary.simpleMessage("プロフィールが更新されました"),
      "profile_country": MessageLookupByLibrary.simpleMessage("国"),
      "pushNotifications": MessageLookupByLibrary.simpleMessage("プッシュ通知"),
      "quote": MessageLookupByLibrary.simpleMessage("引用"),
      "quotePost": MessageLookupByLibrary.simpleMessage("投稿を引用"),
      "reachAPerson": MessageLookupByLibrary.simpleMessage("個人に連絡する"),
      "remove": MessageLookupByLibrary.simpleMessage("削除"),
      "removeMember": (Object a0) => "「${a0}」を削除しますか？",
      "removeConversation":
          MessageLookupByLibrary.simpleMessage("この会話を削除しますか？"),
      "removeMessage": MessageLookupByLibrary.simpleMessage("このメッセージを削除しますか？"),
      "repliesFollowsMentions": MessageLookupByLibrary.simpleMessage(
        "返信、フォロー、メンション",
      ),
      "reply": MessageLookupByLibrary.simpleMessage("返信"),
      "report": MessageLookupByLibrary.simpleMessage("通報"),
      "reportCopied": MessageLookupByLibrary.simpleMessage(
        "通報内容がコピーされました。サポート宛てのメールに貼り付けてください。",
      ),
      "reportSent": MessageLookupByLibrary.simpleMessage("通報を送信しました"),
      "repost": MessageLookupByLibrary.simpleMessage("再投稿"),
      "reset": MessageLookupByLibrary.simpleMessage("リセット"),
      "resetPassword": MessageLookupByLibrary.simpleMessage("パスワードをリセットする"),
      "retry": MessageLookupByLibrary.simpleMessage("再試行"),
      "save": MessageLookupByLibrary.simpleMessage("保存"),
      "saveDraft": MessageLookupByLibrary.simpleMessage("下書きを保存"),
      "saySomething": (Object a0) => "「${a0}」に何か書き込んでください",
      "searchByNameOrHandle":
          MessageLookupByLibrary.simpleMessage("名前またはハンドルで検索"),
      "searchCommunities": MessageLookupByLibrary.simpleMessage("コミュニティを検索"),
      "searchGIFs": MessageLookupByLibrary.simpleMessage("GIFを検索"),
      "searchLanguages": MessageLookupByLibrary.simpleMessage("言語を検索"),
      "searchTrendingTags": MessageLookupByLibrary.simpleMessage("注目のタグを検索"),
      "securityAlerts":
          MessageLookupByLibrary.simpleMessage("セキュリティアラートとアカウントの変更"),
      "sendConfirmation": MessageLookupByLibrary.simpleMessage("確認を送信"),
      "sendErrorReport": MessageLookupByLibrary.simpleMessage("エラー報告を送信"),
      "sendFeedback": MessageLookupByLibrary.simpleMessage("フィードバックを送信"),
      "sendReport": MessageLookupByLibrary.simpleMessage("報告を送信"),
      "sendToSupport": MessageLookupByLibrary.simpleMessage("サポートに送信"),
      "serviceStatus": MessageLookupByLibrary.simpleMessage("サービスの状態"),
      "shareAppLog": MessageLookupByLibrary.simpleMessage("アプリのログをサポートと共有する"),
      "signedInAs": MessageLookupByLibrary.simpleMessage("としてサインイン中"),
      "signInToKyron": MessageLookupByLibrary.simpleMessage("Kyronにサインイン"),
      "signupFailed": (Object a0) => "登録に失敗しました: ${a0}",
      "stay": MessageLookupByLibrary.simpleMessage("そのままにする"),
      "systemLog": MessageLookupByLibrary.simpleMessage("システムログ"),
      "tellMissingBroken": MessageLookupByLibrary.simpleMessage(
        "不足している点や不具合を教えてください",
      ),
      "theComposerNoPostButton": MessageLookupByLibrary.simpleMessage(
        "作成画面に投稿ボタンがありません",
      ),
      "translate": MessageLookupByLibrary.simpleMessage("翻訳"),
      "tryAgain": MessageLookupByLibrary.simpleMessage("再試行"),
      "ui_appeal_hint":
          MessageLookupByLibrary.simpleMessage("詐欺を注意喚起するために引用していました。"),
      "ui_appeal_intro": MessageLookupByLibrary.simpleMessage(
          "決定が間違っていると思う理由を書いてください。投稿の意図、チームが見落とした可能性のある点、ルールが当てはまらない理由など。決定した人とは別の人が読みます。"),
      "ui_appeal_label": MessageLookupByLibrary.simpleMessage("異議申し立ての内容"),
      "ui_appeal_rules": MessageLookupByLibrary.simpleMessage(
          "\$count 文字以上で書いてください。各決定に対する異議申し立ては1回までです。"),
      "ui_appeal_send": MessageLookupByLibrary.simpleMessage("異議申し立てを送信"),
      "ui_appeal_sent": MessageLookupByLibrary.simpleMessage(
          "異議申し立てを送信しました。結果が出たら通知でお知らせします。"),
      "ui_appeal_title":
          MessageLookupByLibrary.simpleMessage("ケース \$number への異議申し立て"),
      "ui_cchat_about": MessageLookupByLibrary.simpleMessage("用途（任意）"),
      "ui_cchat_announcements":
          MessageLookupByLibrary.simpleMessage("モデレーターのみ投稿できます"),
      "ui_cchat_announcements_detail": MessageLookupByLibrary.simpleMessage(
          "お知らせ用です。コミュニティの全員が引き続き閲覧とリアクションができます。"),
      "ui_cchat_attach": MessageLookupByLibrary.simpleMessage("写真やアンケートを追加"),
      "ui_cchat_attach_gallery": MessageLookupByLibrary.simpleMessage("写真と動画"),
      "ui_cchat_close": MessageLookupByLibrary.simpleMessage("チャットを閉じる"),
      "ui_cchat_close_detail": MessageLookupByLibrary.simpleMessage(
          "誰もこのチャットを閲覧・投稿できなくなります。この操作は元に戻せません。"),
      "ui_cchat_close_title":
          MessageLookupByLibrary.simpleMessage("このチャットを閉じますか？"),
      "ui_cchat_copied": MessageLookupByLibrary.simpleMessage("コピーしました"),
      "ui_cchat_delete_other": MessageLookupByLibrary.simpleMessage(
          "メッセージは全員の画面から削除されます。Kyron は確認のためにコピーを保持します。"),
      "ui_cchat_delete_own":
          MessageLookupByLibrary.simpleMessage("メッセージはチャットの全員の画面から削除されます。"),
      "ui_cchat_edit": MessageLookupByLibrary.simpleMessage("チャットを編集"),
      "ui_cchat_edit_message": MessageLookupByLibrary.simpleMessage("編集"),
      "ui_cchat_edited": MessageLookupByLibrary.simpleMessage("編集済み"),
      "ui_cchat_editing": MessageLookupByLibrary.simpleMessage("メッセージを編集中"),
      "ui_cchat_failed":
          MessageLookupByLibrary.simpleMessage("このチャットを開けませんでした。"),
      "ui_cchat_heading": MessageLookupByLibrary.simpleMessage("チャット"),
      "ui_cchat_join": MessageLookupByLibrary.simpleMessage("チャットに参加"),
      "ui_cchat_join_community":
          MessageLookupByLibrary.simpleMessage("コミュニティに参加すると、チャットの閲覧と参加ができます。"),
      "ui_cchat_joined": MessageLookupByLibrary.simpleMessage("\$count 人が参加中"),
      "ui_cchat_leave": MessageLookupByLibrary.simpleMessage("チャットから退出"),
      "ui_cchat_leave_detail":
          MessageLookupByLibrary.simpleMessage("コミュニティにいる間は引き続き閲覧できます。"),
      "ui_cchat_moderators_only":
          MessageLookupByLibrary.simpleMessage("ここではオーナーとモデレーターのみ投稿できます。"),
      "ui_cchat_mute": MessageLookupByLibrary.simpleMessage("ミュート"),
      "ui_cchat_mute_detail":
          MessageLookupByLibrary.simpleMessage("通知が届かなくなり、メッセージの件数にも含まれません。"),
      "ui_cchat_name": MessageLookupByLibrary.simpleMessage("チャット名"),
      "ui_cchat_new": MessageLookupByLibrary.simpleMessage("新しいチャット"),
      "ui_cchat_none": MessageLookupByLibrary.simpleMessage("まだチャットはありません。"),
      "ui_cchat_none_mod": MessageLookupByLibrary.simpleMessage(
          "まだチャットはありません。コミュニティのために作成しましょう。"),
      "ui_cchat_not_encrypted": MessageLookupByLibrary.simpleMessage(
          "コミュニティチャットはエンドツーエンドで暗号化されていません。コミュニティのモデレーターと Kyron が閲覧できます。"),
      "ui_cchat_pin": MessageLookupByLibrary.simpleMessage("上部に固定"),
      "ui_cchat_poll_add": MessageLookupByLibrary.simpleMessage("選択肢を追加"),
      "ui_cchat_poll_close": MessageLookupByLibrary.simpleMessage("アンケートを締め切る"),
      "ui_cchat_poll_closed": MessageLookupByLibrary.simpleMessage("締め切り済み"),
      "ui_cchat_poll_detail": MessageLookupByLibrary.simpleMessage(
          "各選択肢を何人が選んだかは全員に見えますが、誰が選んだかは見えません。"),
      "ui_cchat_poll_multiple": MessageLookupByLibrary.simpleMessage("複数選択を許可"),
      "ui_cchat_poll_new": MessageLookupByLibrary.simpleMessage("新しいアンケート"),
      "ui_cchat_poll_one": MessageLookupByLibrary.simpleMessage("1つ選んでください"),
      "ui_cchat_poll_option": MessageLookupByLibrary.simpleMessage("選択肢 \$n"),
      "ui_cchat_poll_preview":
          MessageLookupByLibrary.simpleMessage("アンケート: \$question"),
      "ui_cchat_poll_question": MessageLookupByLibrary.simpleMessage("質問"),
      "ui_cchat_poll_repeated":
          MessageLookupByLibrary.simpleMessage("同じ選択肢は1つのアンケートに1回しか入れられません。"),
      "ui_cchat_poll_several":
          MessageLookupByLibrary.simpleMessage("1つ以上選んでください"),
      "ui_cchat_poll_voters":
          MessageLookupByLibrary.simpleMessage("\$count人が回答"),
      "ui_cchat_search": MessageLookupByLibrary.simpleMessage("このチャット内を検索"),
      "ui_cchat_search_hint":
          MessageLookupByLibrary.simpleMessage("このチャット内を検索"),
      "ui_cchat_search_none":
          MessageLookupByLibrary.simpleMessage("見つかりませんでした。"),
      "ui_cchat_shut":
          MessageLookupByLibrary.simpleMessage("このチャットはもう表示できません。"),
      "ui_cchat_slow": MessageLookupByLibrary.simpleMessage("低速モード"),
      "ui_cchat_slow_detail": MessageLookupByLibrary.simpleMessage(
          "メッセージ間の待ち時間です。モデレーターには適用されません。"),
      "ui_cchat_slow_hour": MessageLookupByLibrary.simpleMessage("1 時間"),
      "ui_cchat_slow_minutes": MessageLookupByLibrary.simpleMessage("\$n 分"),
      "ui_cchat_slow_mode":
          MessageLookupByLibrary.simpleMessage("低速モード：\$seconds 秒ごとに 1 件"),
      "ui_cchat_slow_off": MessageLookupByLibrary.simpleMessage("オフ"),
      "ui_cchat_slow_seconds": MessageLookupByLibrary.simpleMessage("\$n 秒"),
      "ui_cchat_spectator": MessageLookupByLibrary.simpleMessage(
          "観覧者として閲覧とリアクションができます。投稿するには参加してください。"),
      "ui_cchat_too_far":
          MessageLookupByLibrary.simpleMessage("そのメッセージは古すぎて表示できません。"),
      "ui_cchat_too_large": MessageLookupByLibrary.simpleMessage(
          "選んだものの中に大きすぎて送れないものがあったため、除外しました。"),
      "ui_cchat_unmute": MessageLookupByLibrary.simpleMessage("ミュート解除"),
      "ui_cchat_unpin": MessageLookupByLibrary.simpleMessage("固定を解除"),
      "ui_cchat_voice": MessageLookupByLibrary.simpleMessage("ボイスメッセージを録音"),
      "ui_cchat_you": MessageLookupByLibrary.simpleMessage("あなた"),
      "ui_community_posts": MessageLookupByLibrary.simpleMessage("投稿:"),
      "ui_dm_groups": MessageLookupByLibrary.simpleMessage("グループ"),
      "ui_dm_groups_none": MessageLookupByLibrary.simpleMessage("グループはありません"),
      "ui_dm_groups_none_detail": MessageLookupByLibrary.simpleMessage(
          "参加しているグループと、参加したコミュニティチャットがここに表示されます。"),
      "ui_dm_pin_limit": MessageLookupByLibrary.simpleMessage(
          "固定できるチャットは \$count 件までです。先にどれかの固定を外してください。"),
      "ui_dm_pinned": MessageLookupByLibrary.simpleMessage("固定済み"),
      "ui_drawer_liked": MessageLookupByLibrary.simpleMessage("いいね"),
      "ui_drawer_saved": MessageLookupByLibrary.simpleMessage("保存済み"),
      "ui_feed_signal_fading": MessageLookupByLibrary.simpleMessage("弱まっています"),
      "ui_feed_signal_less": MessageLookupByLibrary.simpleMessage("興味なし"),
      "ui_feed_signal_more":
          MessageLookupByLibrary.simpleMessage("このような投稿をもっと"),
      "ui_feed_signal_removed": MessageLookupByLibrary.simpleMessage("削除しました"),
      "ui_feed_signals": MessageLookupByLibrary.simpleMessage("フィードのシグナル"),
      "ui_feed_signals_empty": MessageLookupByLibrary.simpleMessage(
          "投稿で「このような投稿をもっと表示」か「興味なし」をタップすると、ここに表示されます。"),
      "ui_feed_signals_empty_title":
          MessageLookupByLibrary.simpleMessage("まだ何もありません"),
      "ui_feed_signals_help":
          MessageLookupByLibrary.simpleMessage("「もっと見る」と「興味なし」がフィードに伝えていること"),
      "ui_feed_signals_intro": MessageLookupByLibrary.simpleMessage(
          "これらはホームと発見を、主に各投稿の内容にもとづいて形づくります。それぞれ毎月半分に弱まり、6か月で数えられなくなります。今すぐ止めるには削除してください。"),
      "ui_group_add": MessageLookupByLibrary.simpleMessage("メンバーを追加"),
      "ui_group_add_action": MessageLookupByLibrary.simpleMessage("追加"),
      "ui_group_add_name": MessageLookupByLibrary.simpleMessage("グループ名を追加"),
      "ui_group_dismiss": MessageLookupByLibrary.simpleMessage("却下"),
      "ui_group_e2ee": MessageLookupByLibrary.simpleMessage(
          "このグループのメッセージは、他の会話と同じくエンドツーエンドで暗号化されています。"),
      "ui_group_event_added":
          MessageLookupByLibrary.simpleMessage("\$actor が \$users を追加しました"),
      "ui_group_event_admin":
          MessageLookupByLibrary.simpleMessage("\$actor が \$users を管理者にしました"),
      "ui_group_event_created":
          MessageLookupByLibrary.simpleMessage("\$actor がグループを作成しました"),
      "ui_group_event_join_member": MessageLookupByLibrary.simpleMessage(
          "\$actor が新しい人をメンバーとして参加させる設定にしました"),
      "ui_group_event_join_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor が新しい人を観覧者として参加させる設定にしました"),
      "ui_group_event_left":
          MessageLookupByLibrary.simpleMessage("\$actor が退出しました"),
      "ui_group_event_member":
          MessageLookupByLibrary.simpleMessage("\$actor が \$users をメンバーにしました"),
      "ui_group_event_owner":
          MessageLookupByLibrary.simpleMessage("\$actor が \$users をオーナーにしました"),
      "ui_group_event_removed":
          MessageLookupByLibrary.simpleMessage("\$actor が \$users を削除しました"),
      "ui_group_event_renamed": MessageLookupByLibrary.simpleMessage(
          "\$actor がグループ名を \$title に変更しました"),
      "ui_group_event_spectator":
          MessageLookupByLibrary.simpleMessage("\$actor が \$users を観覧者にしました"),
      "ui_group_full":
          MessageLookupByLibrary.simpleMessage("グループの人数は最大 \$count 人です。"),
      "ui_group_hand_raised":
          MessageLookupByLibrary.simpleMessage("手を挙げました。管理者に通知しました。"),
      "ui_group_hands": MessageLookupByLibrary.simpleMessage("\$count 人が発言を希望"),
      "ui_group_hands_heading": MessageLookupByLibrary.simpleMessage("発言を希望"),
      "ui_group_join_spectators":
          MessageLookupByLibrary.simpleMessage("後から追加された人は観覧者として参加します"),
      "ui_group_leave": MessageLookupByLibrary.simpleMessage("グループを退出"),
      "ui_group_leave_detail": MessageLookupByLibrary.simpleMessage(
          "リストから消え、その後の会話は見られなくなります。もう一度追加してもらう必要があります。"),
      "ui_group_leave_title":
          MessageLookupByLibrary.simpleMessage("このグループを退出しますか？"),
      "ui_group_let_write": MessageLookupByLibrary.simpleMessage("発言を許可"),
      "ui_group_lower_hand": MessageLookupByLibrary.simpleMessage("手を下ろす"),
      "ui_group_make_admin": MessageLookupByLibrary.simpleMessage("管理者にする"),
      "ui_group_make_owner": MessageLookupByLibrary.simpleMessage("オーナーにする"),
      "ui_group_make_spectator": MessageLookupByLibrary.simpleMessage("観覧者にする"),
      "ui_group_member_count":
          MessageLookupByLibrary.simpleMessage("メンバー \$count 人"),
      "ui_group_members": MessageLookupByLibrary.simpleMessage("メンバー"),
      "ui_group_name": MessageLookupByLibrary.simpleMessage("グループ名"),
      "ui_group_name_first":
          MessageLookupByLibrary.simpleMessage("先にグループに名前を付けてください。"),
      "ui_group_new": MessageLookupByLibrary.simpleMessage("グループチャットを作成"),
      "ui_group_owner_detail":
          MessageLookupByLibrary.simpleMessage("オーナーは1人です。あなたは管理者として残ります。"),
      "ui_group_owner_title":
          MessageLookupByLibrary.simpleMessage("\$name をオーナーにしますか？"),
      "ui_group_raise_hand": MessageLookupByLibrary.simpleMessage("手を挙げる"),
      "ui_group_remove": MessageLookupByLibrary.simpleMessage("グループから削除"),
      "ui_group_remove_admin": MessageLookupByLibrary.simpleMessage("管理者から外す"),
      "ui_group_removed":
          MessageLookupByLibrary.simpleMessage("このグループのメンバーではなくなりました。"),
      "ui_group_rename": MessageLookupByLibrary.simpleMessage("名前を変更"),
      "ui_group_role_admin": MessageLookupByLibrary.simpleMessage("管理者"),
      "ui_group_role_member": MessageLookupByLibrary.simpleMessage("メンバー"),
      "ui_group_role_spectator": MessageLookupByLibrary.simpleMessage("観覧者"),
      "ui_group_spectator_note":
          MessageLookupByLibrary.simpleMessage("観覧者として、ここで閲覧とリアクションができます。"),
      "ui_group_spectators_detail": MessageLookupByLibrary.simpleMessage(
          "観覧者は閲覧やリアクションができ、手を挙げて発言を希望できます。"),
      "ui_group_suggested": MessageLookupByLibrary.simpleMessage("おすすめ"),
      "ui_group_view_profile":
          MessageLookupByLibrary.simpleMessage("プロフィールを見る"),
      "ui_group_you": MessageLookupByLibrary.simpleMessage("あなた"),
      "ui_group_you_spectate":
          MessageLookupByLibrary.simpleMessage("あなたは観覧者です"),
      "ui_language_detail": MessageLookupByLibrary.simpleMessage("言語を選択"),
      "ui_notif_account_update":
          MessageLookupByLibrary.simpleMessage("アカウントが更新されました"),
      "ui_notif_appeal_accepted": MessageLookupByLibrary.simpleMessage(
          "ケース \$number に対する異議申し立てが認められました"),
      "ui_notif_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "ケース \$number に対する異議申し立てを再確認しましたが、判断は変わりません"),
      "ui_notif_banned":
          MessageLookupByLibrary.simpleMessage("アカウントが永久に停止されました"),
      "ui_notif_case":
          MessageLookupByLibrary.simpleMessage("ケース \$number · \$rule"),
      "ui_notif_followed":
          MessageLookupByLibrary.simpleMessage("があなたをフォローしました"),
      "ui_notif_liked": MessageLookupByLibrary.simpleMessage("があなたの投稿にいいねしました"),
      "ui_notif_mentioned":
          MessageLookupByLibrary.simpleMessage("があなたをメンションしました"),
      "ui_notif_no_mentions":
          MessageLookupByLibrary.simpleMessage("まだメンションはありません"),
      "ui_notif_no_mentions_detail": MessageLookupByLibrary.simpleMessage(
          "誰かが投稿や返信であなたの@ユーザー名を書くと、ここに表示されます。"),
      "ui_notif_older": MessageLookupByLibrary.simpleMessage("それ以前"),
      "ui_notif_removed_message":
          MessageLookupByLibrary.simpleMessage("コミュニティチャットのメッセージが削除されました"),
      "ui_notif_removed_other":
          MessageLookupByLibrary.simpleMessage("あなたが投稿したものが削除されました"),
      "ui_notif_removed_post":
          MessageLookupByLibrary.simpleMessage("あなたの投稿が削除されました"),
      "ui_notif_removed_reply":
          MessageLookupByLibrary.simpleMessage("あなたの返信が削除されました"),
      "ui_notif_replied":
          MessageLookupByLibrary.simpleMessage("があなたの投稿に返信しました"),
      "ui_notif_report_actioned": MessageLookupByLibrary.simpleMessage(
          "あなたが報告した内容に対して措置を取りました。お知らせいただきありがとうございます。"),
      "ui_notif_report_dismissed": MessageLookupByLibrary.simpleMessage(
          "あなたが報告した内容を確認しましたが、ルール違反は見つかりませんでした。"),
      "ui_notif_reported_for":
          MessageLookupByLibrary.simpleMessage("報告理由：\$reason"),
      "ui_notif_reposted":
          MessageLookupByLibrary.simpleMessage("があなたの投稿を再投稿しました"),
      "ui_notif_reversed":
          MessageLookupByLibrary.simpleMessage("ケース \$number の判断を取り消しました"),
      "ui_notif_suspended":
          MessageLookupByLibrary.simpleMessage("アカウントは一時停止中です"),
      "ui_notif_suspended_until":
          MessageLookupByLibrary.simpleMessage("アカウントは \$date まで一時停止中です"),
      "ui_notif_tab_all": MessageLookupByLibrary.simpleMessage("すべて"),
      "ui_notif_tab_follows": MessageLookupByLibrary.simpleMessage("フォロー"),
      "ui_notif_tab_likes": MessageLookupByLibrary.simpleMessage("いいね"),
      "ui_notif_tab_mentions": MessageLookupByLibrary.simpleMessage("メンション"),
      "ui_notif_tab_replies": MessageLookupByLibrary.simpleMessage("返信"),
      "ui_notif_this_week": MessageLookupByLibrary.simpleMessage("今週"),
      "ui_notif_today": MessageLookupByLibrary.simpleMessage("今日"),
      "ui_notif_warned": MessageLookupByLibrary.simpleMessage("アカウントに警告があります"),
      "ui_notif_yesterday": MessageLookupByLibrary.simpleMessage("昨日"),
      "ui_once_already": MessageLookupByLibrary.simpleMessage("すでに開封されています。"),
      "ui_once_expired": MessageLookupByLibrary.simpleMessage("期限切れ"),
      "ui_once_failed": MessageLookupByLibrary.simpleMessage("開けませんでした。"),
      "ui_once_hint":
          MessageLookupByLibrary.simpleMessage("一度だけ開けて、その後 Kyron から削除されます。"),
      "ui_once_label": MessageLookupByLibrary.simpleMessage("1回表示"),
      "ui_once_opened": MessageLookupByLibrary.simpleMessage("開封済み"),
      "ui_once_opened_by":
          MessageLookupByLibrary.simpleMessage("\$total 人中 \$count 人が開封"),
      "ui_once_own": MessageLookupByLibrary.simpleMessage("送信した相手だけが一度だけ開けます。"),
      "ui_once_send": MessageLookupByLibrary.simpleMessage("1回表示で送信"),
      "ui_once_tap": MessageLookupByLibrary.simpleMessage("タップして表示"),
      "ui_report_add": MessageLookupByLibrary.simpleMessage("補足はありますか？（任意）"),
      "ui_report_follow_up": MessageLookupByLibrary.simpleMessage(
          "チームが判断すると通知が届きます。経過は「あなたの報告」で確認できます。"),
      "ui_report_mute_block": MessageLookupByLibrary.simpleMessage(
          "この相手を今後表示したくない場合は、同じメニューからミュートまたはブロックできます。"),
      "ui_report_once": MessageLookupByLibrary.simpleMessage(
          "同じものを2回通報しても重みは増えません。通報は1人につき1件として扱います。"),
      "ui_report_private": MessageLookupByLibrary.simpleMessage(
          "あなたの通報は相手には知らされません。通報された内容のコピーを保存するため、削除されても確認できます。"),
      "ui_report_received": MessageLookupByLibrary.simpleMessage(
          "通報を受け付けました。確認待ちです。誰が通報したかは相手に伝えません。"),
      "ui_report_see_reports":
          MessageLookupByLibrary.simpleMessage("あなたの報告を見る"),
      "ui_report_tell_us":
          MessageLookupByLibrary.simpleMessage("問題の内容を教えてください"),
      "ui_report_thanks":
          MessageLookupByLibrary.simpleMessage("お知らせいただきありがとうございます"),
      "ui_report_what_account":
          MessageLookupByLibrary.simpleMessage("\$name の問題は何ですか？"),
      "ui_report_what_message":
          MessageLookupByLibrary.simpleMessage("このメッセージの問題は何ですか？"),
      "ui_report_what_post":
          MessageLookupByLibrary.simpleMessage("この投稿の問題は何ですか？"),
      "ui_report_what_reply":
          MessageLookupByLibrary.simpleMessage("この返信の問題は何ですか？"),
      "ui_reports_a_message":
          MessageLookupByLibrary.simpleMessage("コミュニティチャットのメッセージ"),
      "ui_reports_a_post": MessageLookupByLibrary.simpleMessage("投稿"),
      "ui_reports_a_reply": MessageLookupByLibrary.simpleMessage("返信"),
      "ui_reports_actioned": MessageLookupByLibrary.simpleMessage("措置済み"),
      "ui_reports_an_account": MessageLookupByLibrary.simpleMessage("アカウント"),
      "ui_reports_decided_on":
          MessageLookupByLibrary.simpleMessage("\$date に判断"),
      "ui_reports_dismissed": MessageLookupByLibrary.simpleMessage("ルール違反なし"),
      "ui_reports_failed":
          MessageLookupByLibrary.simpleMessage("報告を読み込めませんでした"),
      "ui_reports_intro": MessageLookupByLibrary.simpleMessage(
          "過去 90 日間に報告した内容とその結果です。チームが判断すると通知が届きます。報告された人に、誰が報告したかが伝わることはありません。"),
      "ui_reports_none": MessageLookupByLibrary.simpleMessage("報告はありません"),
      "ui_reports_none_detail": MessageLookupByLibrary.simpleMessage(
          "投稿、返信、メッセージ、アカウントを報告すると、その結果とともにここに表示されます。"),
      "ui_reports_pending": MessageLookupByLibrary.simpleMessage("確認中"),
      "ui_reports_sent_on": MessageLookupByLibrary.simpleMessage("\$date に報告"),
      "ui_reports_settings_help":
          MessageLookupByLibrary.simpleMessage("報告した内容とその結果"),
      "ui_reports_title": MessageLookupByLibrary.simpleMessage("あなたの報告"),
      "ui_rule_child_safety": MessageLookupByLibrary.simpleMessage("子どもの安全"),
      "ui_rule_detail_child_safety":
          MessageLookupByLibrary.simpleMessage("未成年者を危険にさらす、または性的に扱うもの。"),
      "ui_rule_detail_harassment":
          MessageLookupByLibrary.simpleMessage("特定の人への嫌がらせ、脅迫、望まない接触。"),
      "ui_rule_detail_hate":
          MessageLookupByLibrary.simpleMessage("その人の属性を理由にした攻撃。"),
      "ui_rule_detail_illegal_goods":
          MessageLookupByLibrary.simpleMessage("違法なものの販売や宣伝。"),
      "ui_rule_detail_impersonation":
          MessageLookupByLibrary.simpleMessage("他人へのなりすまし。"),
      "ui_rule_detail_intellectual_property":
          MessageLookupByLibrary.simpleMessage("あなたの作品や商標を無断で使用している。"),
      "ui_rule_detail_misinformation":
          MessageLookupByLibrary.simpleMessage("健康、選挙、出来事に関する誤解を招く主張。"),
      "ui_rule_detail_self_harm":
          MessageLookupByLibrary.simpleMessage("自傷行為の助長や描写。"),
      "ui_rule_detail_sexual_content":
          MessageLookupByLibrary.simpleMessage("警告なしに表示される性的なコンテンツ。"),
      "ui_rule_detail_something_else":
          MessageLookupByLibrary.simpleMessage("上記のいずれでもない。問題の内容を教えてください。"),
      "ui_rule_detail_spam":
          MessageLookupByLibrary.simpleMessage("繰り返しの、誤解を招く、または望まない宣伝。"),
      "ui_rule_detail_violence":
          MessageLookupByLibrary.simpleMessage("暴力の脅迫、賛美、扇動。"),
      "ui_rule_harassment": MessageLookupByLibrary.simpleMessage("嫌がらせやいじめ"),
      "ui_rule_hate": MessageLookupByLibrary.simpleMessage("ヘイトスピーチ"),
      "ui_rule_illegal_goods":
          MessageLookupByLibrary.simpleMessage("違法な商品やサービス"),
      "ui_rule_impersonation": MessageLookupByLibrary.simpleMessage("なりすまし"),
      "ui_rule_intellectual_property":
          MessageLookupByLibrary.simpleMessage("知的財産"),
      "ui_rule_misinformation": MessageLookupByLibrary.simpleMessage("虚偽の情報"),
      "ui_rule_self_harm": MessageLookupByLibrary.simpleMessage("自殺や自傷行為"),
      "ui_rule_sexual_content":
          MessageLookupByLibrary.simpleMessage("成人向けコンテンツ"),
      "ui_rule_something_else": MessageLookupByLibrary.simpleMessage("その他"),
      "ui_rule_spam": MessageLookupByLibrary.simpleMessage("スパム"),
      "ui_rule_violence": MessageLookupByLibrary.simpleMessage("暴力や脅迫"),
      "ui_share_quote": MessageLookupByLibrary.simpleMessage("引用"),
      "ui_share_send_message": MessageLookupByLibrary.simpleMessage("メッセージで送る"),
      "ui_share_send_message_detail":
          MessageLookupByLibrary.simpleMessage("Kyronのユーザーへ"),
      "ui_standing_about": MessageLookupByLibrary.simpleMessage("対象の内容"),
      "ui_standing_account_banned":
          MessageLookupByLibrary.simpleMessage("アカウントが永久に停止されています"),
      "ui_standing_answer": MessageLookupByLibrary.simpleMessage("回答（\$date）："),
      "ui_standing_appeal": MessageLookupByLibrary.simpleMessage("異議申し立て"),
      "ui_standing_appeal_button":
          MessageLookupByLibrary.simpleMessage("この決定に異議を申し立てる"),
      "ui_standing_appeal_closed": MessageLookupByLibrary.simpleMessage(
          "この決定にはもう異議を申し立てられません。問題がある場合はサポートにお問い合わせください。"),
      "ui_standing_appeal_open":
          MessageLookupByLibrary.simpleMessage("異議申し立てを審査中"),
      "ui_standing_appeal_overturned":
          MessageLookupByLibrary.simpleMessage("異議申し立てが認められました"),
      "ui_standing_appeal_pending": MessageLookupByLibrary.simpleMessage(
          "チームの別のメンバーが改めて確認しています。結果が出たら通知でお知らせします。"),
      "ui_standing_appeal_until": MessageLookupByLibrary.simpleMessage(
          "間違いだと思う場合は、\$date まで再審査を依頼できます。判断するのはチームの別のメンバーです。"),
      "ui_standing_appeal_upheld":
          MessageLookupByLibrary.simpleMessage("異議申し立て済み：決定は維持されました"),
      "ui_standing_ban_case": MessageLookupByLibrary.simpleMessage(
          "ケース \$number。ルール：\$rule。チームのコメント："),
      "ui_standing_ban_note": MessageLookupByLibrary.simpleMessage(
          "アカウントを削除しても停止は解除されません。同じメールアドレスの新しいアカウントも停止された状態で始まります。"),
      "ui_standing_banned": MessageLookupByLibrary.simpleMessage("永久停止"),
      "ui_standing_banned_detail": MessageLookupByLibrary.simpleMessage(
          "使えるのはこのページ、異議申し立て、サポート、アカウントの削除だけです。"),
      "ui_standing_can_appeal":
          MessageLookupByLibrary.simpleMessage("異議申し立て可能"),
      "ui_standing_case": MessageLookupByLibrary.simpleMessage("ケース \$number"),
      "ui_standing_decided": MessageLookupByLibrary.simpleMessage("決定日：\$date"),
      "ui_standing_decisions":
          MessageLookupByLibrary.simpleMessage("あなたのアカウントに関する決定"),
      "ui_standing_delete_account":
          MessageLookupByLibrary.simpleMessage("アカウントを削除"),
      "ui_standing_details": MessageLookupByLibrary.simpleMessage("詳細を見る"),
      "ui_standing_details_appeal":
          MessageLookupByLibrary.simpleMessage("詳細を見て異議を申し立てる"),
      "ui_standing_ends": MessageLookupByLibrary.simpleMessage("終了日：\$date"),
      "ui_standing_good": MessageLookupByLibrary.simpleMessage("アカウントは良好な状態です"),
      "ui_standing_good_detail":
          MessageLookupByLibrary.simpleMessage("制限はありません。"),
      "ui_standing_load_failed":
          MessageLookupByLibrary.simpleMessage("アカウントの状態を読み込めませんでした"),
      "ui_standing_message_removed":
          MessageLookupByLibrary.simpleMessage("メッセージが削除されました"),
      "ui_standing_nothing_decided": MessageLookupByLibrary.simpleMessage(
          "あなたのアカウントについての決定はありません。チームがあなたのコンテンツを削除したりアカウントを制限したりした場合は、理由とともにここに表示され、異議を申し立てることができます。"),
      "ui_standing_nothing_to_appeal":
          MessageLookupByLibrary.simpleMessage("異議申し立ての対象はありません：決定は取り消されました。"),
      "ui_standing_post_removed":
          MessageLookupByLibrary.simpleMessage("投稿が削除されました"),
      "ui_standing_pull_to_check":
          MessageLookupByLibrary.simpleMessage("下に引いてもう一度確認します。"),
      "ui_standing_read_rules":
          MessageLookupByLibrary.simpleMessage("Kyronのルールを読む"),
      "ui_standing_reply_removed":
          MessageLookupByLibrary.simpleMessage("返信が削除されました"),
      "ui_standing_reversed": MessageLookupByLibrary.simpleMessage("取り消し済み"),
      "ui_standing_reversed_on": MessageLookupByLibrary.simpleMessage(
          "\$date に取り消されました。削除されたものは元に戻り、制限もすべて解除されています。"),
      "ui_standing_rule": MessageLookupByLibrary.simpleMessage("ルール：\$rule"),
      "ui_standing_sign_out": MessageLookupByLibrary.simpleMessage("ログアウト"),
      "ui_standing_suspended": MessageLookupByLibrary.simpleMessage("一時停止中"),
      "ui_standing_suspended_detail": MessageLookupByLibrary.simpleMessage(
          "閲覧はできますが、投稿、返信、フォロー、メッセージの送信はできません。通報、ブロック、ミュートは引き続き使えます。"),
      "ui_standing_suspended_toast": MessageLookupByLibrary.simpleMessage(
          "アカウントは一時停止中です：閲覧はできますが、投稿はできません。"),
      "ui_standing_suspended_until":
          MessageLookupByLibrary.simpleMessage("\$date まで一時停止"),
      "ui_standing_suspended_until_toast": MessageLookupByLibrary.simpleMessage(
          "アカウントは \$date まで一時停止中です：閲覧はできますが、投稿はできません。"),
      "ui_standing_team_said": MessageLookupByLibrary.simpleMessage("チームのコメント"),
      "ui_standing_title": MessageLookupByLibrary.simpleMessage("アカウントの状態"),
      "ui_standing_warning": MessageLookupByLibrary.simpleMessage("警告"),
      "ui_standing_why": MessageLookupByLibrary.simpleMessage("理由を見る"),
      "ui_standing_you_wrote":
          MessageLookupByLibrary.simpleMessage("あなたのコメント（\$date）："),
      "ui_standing_your_message":
          MessageLookupByLibrary.simpleMessage("あなたのメッセージ"),
      "ui_standing_your_post": MessageLookupByLibrary.simpleMessage("あなたの投稿"),
      "ui_standing_your_reply": MessageLookupByLibrary.simpleMessage("あなたの返信"),
      "ui_try_again": MessageLookupByLibrary.simpleMessage("もう一度試す"),
      "ui_undo": MessageLookupByLibrary.simpleMessage("元に戻す"),
      "undoRepost": MessageLookupByLibrary.simpleMessage("リポストを取り消す"),
      "updatePassword": MessageLookupByLibrary.simpleMessage("パスワードを更新"),
      "useDifferentAddress":
          MessageLookupByLibrary.simpleMessage("別のアドレスを使用する"),
      "whatHappened": MessageLookupByLibrary.simpleMessage("何が起きましたか"),
      "whatHappenedAndLookAt": MessageLookupByLibrary.simpleMessage(
        "何が起きたのか、どこを確認すればよいか教えてください",
      ),
      "whatInPicture": MessageLookupByLibrary.simpleMessage("この画像には何が写っていますか？"),
      "whatIsItFor": MessageLookupByLibrary.simpleMessage("何のためのものですか？（任意）"),
      "whatYouDid":
          MessageLookupByLibrary.simpleMessage("あなたが行ったこと、期待したこと、起きたこと"),
      "whatYouWereDoing":
          MessageLookupByLibrary.simpleMessage("問題が発生したときに何をしていたか"),
      "normalised": (Object a0) => "#\\${a0}",
      "postItSayItShowIt":
          MessageLookupByLibrary.simpleMessage("投稿しよう、話そう、見せよう。"),
      "textVoiceVideoPeopleRooms": MessageLookupByLibrary.simpleMessage(
        "テキスト、音声、動画、それらを作る人々、そして彼らが話すルーム。",
      ),
      "alreadyOnKyron":
          MessageLookupByLibrary.simpleMessage("既にKyronを利用していますか？"),
      "byContinuingAgreeTermsPrivacy": MessageLookupByLibrary.simpleMessage(
        "続行することで、利用規約およびプライバシーポリシーに同意したことになります",
      ),
      "googleSignInNeedsPhoneApp": MessageLookupByLibrary.simpleMessage(
        "Googleでのサインインには電話アプリが必要です",
      ),
      "googleSignInDesktopExplanation": (Object a0) =>
          "Googleは完了したサインイン情報を、AndroidとiOSだけが応答するリンク経由でKyronに返します。したがって${a0}上のブラウザでは戻す先がありません。\\n\\n既にGoogle経由でKyronアカウントをお持ちの場合は、同じアドレスで「メールで続行」を使い、「パスワードをお忘れですか」をタップしてください — パスワード設定用のリンクがメールで送信されます。",
      "loginFailed": MessageLookupByLibrary.simpleMessage(
        "ログインに失敗しました。認証情報を確認してください。",
      ),
      "email": MessageLookupByLibrary.simpleMessage("メールアドレス"),
      "password": MessageLookupByLibrary.simpleMessage("パスワード"),
      "login": MessageLookupByLibrary.simpleMessage("ログイン"),
      "or": MessageLookupByLibrary.simpleMessage("または"),
      "username": MessageLookupByLibrary.simpleMessage("ユーザー名"),
      "usernameRule": MessageLookupByLibrary.simpleMessage(
        "ユーザー名は小文字（a-z）、数字（0-9）、アンダースコア（_）のみ使用できます",
      ),
      "passwordTooShort": MessageLookupByLibrary.simpleMessage("パスワードが短すぎます"),
      "continueAction": MessageLookupByLibrary.simpleMessage("続行"),
      "bySigningUpAgreeTerms": MessageLookupByLibrary.simpleMessage(
        "サインアップを行うことで、当社の",
      ),
      "terms": MessageLookupByLibrary.simpleMessage("利用規約"),
      "and": MessageLookupByLibrary.simpleMessage("と"),
      "privacyPolicy": MessageLookupByLibrary.simpleMessage("プライバシーポリシー"),
      "googleSignIn": MessageLookupByLibrary.simpleMessage("Googleでサインイン"),
      "googleSignUp": MessageLookupByLibrary.simpleMessage("Googleでサインアップ"),
      "googleContinue": MessageLookupByLibrary.simpleMessage("Googleで続行"),
      "byContinuingAgreeTerms":
          MessageLookupByLibrary.simpleMessage("続行することで、当社の"),
      "literalwhetherKyronIsReachableRightNow":
          MessageLookupByLibrary.simpleMessage("Kyronに現在接続できるかどうか"),
      "literalwhatThisAppHasBeenDoing": MessageLookupByLibrary.simpleMessage(
        "このアプリが行ってきたこと",
      ),
      "literalshareTheLogWithSupport": MessageLookupByLibrary.simpleMessage(
        "ログをサポートと共有する",
      ),
      "literalclearCache": MessageLookupByLibrary.simpleMessage("キャッシュをクリア"),
      "literalappVersion": MessageLookupByLibrary.simpleMessage("アプリのバージョン"),
      "literalreading": MessageLookupByLibrary.simpleMessage("読み込み中…"),
      "literalcheckAgain": MessageLookupByLibrary.simpleMessage("もう一度確認"),
      "literalkyronDidNotAnswer": MessageLookupByLibrary.simpleMessage(
        "Kyronが応答しませんでした",
      ),
      "literalnothingLoggedYet": MessageLookupByLibrary.simpleMessage(
        "まだ何も記録されていません",
      ),
      "literalswitchCamera": MessageLookupByLibrary.simpleMessage("カメラを切り替える"),
      "literaltheCameraIsClosed":
          MessageLookupByLibrary.simpleMessage("カメラはオフです"),
      "literaltakeAPicture": MessageLookupByLibrary.simpleMessage("写真を撮る"),
      "literallensNameFaceLens": (Object a0) => "${a0}、フェイスレンズ",
      "literalcouldNotPostThatReply": MessageLookupByLibrary.simpleMessage(
        "その返信を投稿できませんでした。",
      ),
      "literalcouldNotLoadThisReply": MessageLookupByLibrary.simpleMessage(
        "この返信を読み込めませんでした",
      ),
      "literalthisReplyIsGone": MessageLookupByLibrary.simpleMessage(
        "この返信は削除されました",
      ),
      "literaladdAPhoto": MessageLookupByLibrary.simpleMessage("写真を追加"),
      "literaladdAClip": MessageLookupByLibrary.simpleMessage("クリップを追加"),
      "literalstartACommunity":
          MessageLookupByLibrary.simpleMessage("コミュニティを作成"),
      "literalcouldNotLoadYourCommunities":
          MessageLookupByLibrary.simpleMessage(
        "あなたのコミュニティを読み込めませんでした",
      ),
      "literalyouAreNotInAnyCommunities": MessageLookupByLibrary.simpleMessage(
        "どのコミュニティにも参加していません",
      ),
      "literalcouldNotLoadCommunities": MessageLookupByLibrary.simpleMessage(
        "コミュニティを読み込めませんでした",
      ),
      "literalpostInWidgetCommunityName": (Object a0) => "${a0}に投稿する",
      "literalsaySomethingToWidgetCommunityName": (Object a0) => "${a0}に何か投稿する",
      "literaltagSomeone": MessageLookupByLibrary.simpleMessage("誰かをタグ付け"),
      "literalcloseWidgetCommunityName": (Object a0) => "${a0}を閉じますか？",
      "literalonlyTheOwnerCanChangeThis": MessageLookupByLibrary.simpleMessage(
        "これを変更できるのはオーナーのみです",
      ),
      "literaltapTheBannerOrThePictureToChangeIt":
          MessageLookupByLibrary.simpleMessage("変更するにはバナーまたは画像をタップしてください"),
      "literalremoveMemberDisplayname": (Object a0) => "${a0}を削除しますか？",
      "literalcouldNotLoadTheMembers": MessageLookupByLibrary.simpleMessage(
        "メンバーを読み込めませんでした",
      ),
      "literalnobodyHereYet": MessageLookupByLibrary.simpleMessage("まだ誰もいません"),
      "literalmakeAModerator":
          MessageLookupByLibrary.simpleMessage("モデレーターにする"),
      "literalremoveAsModerator": MessageLookupByLibrary.simpleMessage(
        "モデレーターから外す",
      ),
      "literalremoveFromCommunity": MessageLookupByLibrary.simpleMessage(
        "コミュニティから削除",
      ),
      "literalcouldNotLoadThisList": MessageLookupByLibrary.simpleMessage(
        "このリストを読み込めませんでした",
      ),
      "literalnobodyHasBeenRemoved": MessageLookupByLibrary.simpleMessage(
        "誰も削除されていません",
      ),
      "literalpostInCommunityName": (Object a0) => "${a0}に投稿する",
      "literalcouldNotOpenThisCommunity": MessageLookupByLibrary.simpleMessage(
        "このコミュニティを開けませんでした",
      ),
      "literalthisCommunity": MessageLookupByLibrary.simpleMessage("このコミュニティ"),
      "literalshareThisCommunity": MessageLookupByLibrary.simpleMessage(
        "このコミュニティを共有",
      ),
      "literalcopyLink": MessageLookupByLibrary.simpleMessage("リンクをコピー"),
      "literallinkCopied": MessageLookupByLibrary.simpleMessage("リンクをコピーしました"),
      "literalleaveCommunityName": (Object a0) => "${a0}を退会しますか？",
      "literalyouHaveLeftCommunityName": (Object a0) => "${a0}を退会しました",
      "literaladdAVideo": MessageLookupByLibrary.simpleMessage("動画を追加"),
      "literaladdAGif": MessageLookupByLibrary.simpleMessage("GIFを追加"),
      "literalrecordAVoicePost":
          MessageLookupByLibrary.simpleMessage("音声投稿を録音する"),
      "literalremoveThePoll": MessageLookupByLibrary.simpleMessage("投票を削除"),
      "literaladdAPoll": MessageLookupByLibrary.simpleMessage("投票を追加"),
      "literaladdAHashtag": MessageLookupByLibrary.simpleMessage("ハッシュタグを追加"),
      "literaldraftSaved": MessageLookupByLibrary.simpleMessage("下書きを保存しました"),
      "literalnoDrafts": MessageLookupByLibrary.simpleMessage("下書きはありません"),
      "literalnothingIsTrendingYet": MessageLookupByLibrary.simpleMessage(
        "まだトレンドがありません",
      ),
      "literalyouExampleCom": MessageLookupByLibrary.simpleMessage(
        "you@example.com",
      ),
      "literalsendTheLink": MessageLookupByLibrary.simpleMessage("リンクを送信"),
      "literalopenTheMailFromKyron": MessageLookupByLibrary.simpleMessage(
        "Kyronからのメールを開く",
      ),
      "literaltapTheLinkInsideIt": MessageLookupByLibrary.simpleMessage(
        "その中のリンクをタップする",
      ),
      "literalsetAPasswordAndCarryOn": MessageLookupByLibrary.simpleMessage(
        "パスワードを設定して続行する",
      ),
      "literalsendAgainInCooldownS": (Object a0) => "あと${a0}sで再送信",
      "literalsendAgain": MessageLookupByLibrary.simpleMessage("再送信"),
      "literalnormalised": (Object a0) => "#${a0}",
      "literalcouldNotLoadYourMessages": MessageLookupByLibrary.simpleMessage(
        "メッセージを読み込めませんでした",
      ),
      "literalnothingUnread": MessageLookupByLibrary.simpleMessage("未読はありません"),
      "literalnoMessagesYet":
          MessageLookupByLibrary.simpleMessage("メッセージはまだありません"),
      "literalnothingMuted": MessageLookupByLibrary.simpleMessage("ミュートはありません"),
      "literalnoLikesYet": MessageLookupByLibrary.simpleMessage("いいねはまだありません"),
      "literalnoRepliesYet": MessageLookupByLibrary.simpleMessage("返信はまだありません"),
      "literalnoNewFollowers": MessageLookupByLibrary.simpleMessage(
        "新しいフォロワーはありません",
      ),
      "literalnoRepostsYet":
          MessageLookupByLibrary.simpleMessage("リポストはまだありません"),
      "literalyouAreAllCaughtUp":
          MessageLookupByLibrary.simpleMessage("すべて確認済みです"),
      "literalcouldNotLoadNotifications": MessageLookupByLibrary.simpleMessage(
        "通知を読み込めませんでした",
      ),
      "literalcoverPhoto": MessageLookupByLibrary.simpleMessage("カバー写真"),
      "literalchooseFromGallery":
          MessageLookupByLibrary.simpleMessage("ギャラリーから選ぶ"),
      "literaluseOneOfOurs":
          MessageLookupByLibrary.simpleMessage("こちらの画像を使用する"),
      "literaltapToAddAPhotoAndACover": MessageLookupByLibrary.simpleMessage(
        "写真とカバーを追加するにはタップしてください",
      ),
      "literalnoInterestsYet":
          MessageLookupByLibrary.simpleMessage("興味はまだありません"),
      "literaldiscoverPeople":
          MessageLookupByLibrary.simpleMessage("ユーザーを見つける"),
      "literalcancelReply": MessageLookupByLibrary.simpleMessage("返信をキャンセル"),
      "literalcouldNotLoadThisPost": MessageLookupByLibrary.simpleMessage(
        "この投稿を読み込めませんでした",
      ),
      "literalshareThisProfile": MessageLookupByLibrary.simpleMessage(
        "このプロフィールを共有",
      ),
      "literalcouldNotLoadThesePosts": MessageLookupByLibrary.simpleMessage(
        "これらの投稿を読み込めませんでした",
      ),
      "literalyouHaveNotPostedYet": MessageLookupByLibrary.simpleMessage(
        "まだ投稿していません",
      ),
      "literalnoPostsYet": MessageLookupByLibrary.simpleMessage("投稿はまだありません"),
      "literalnothingToLookAtYet": MessageLookupByLibrary.simpleMessage(
        "まだ見るものがありません",
      ),
      "literalkeepTyping": MessageLookupByLibrary.simpleMessage("入力を続けてください"),
      "literalsearchFailed": MessageLookupByLibrary.simpleMessage("検索に失敗しました"),
      "literalnothingMatched": MessageLookupByLibrary.simpleMessage(
        "一致するものはありませんでした",
      ),
      "literalcouldNotSignOutDescribeapierrorE": (Object a0) =>
          "サインアウトできませんでした: ${a0}",
      "literalnoDidYet": MessageLookupByLibrary.simpleMessage("DIDはまだありません"),
      "literalpasswordLogin":
          MessageLookupByLibrary.simpleMessage("パスワードとログイン"),
      "literalmutedAndBlockedAccounts": MessageLookupByLibrary.simpleMessage(
        "ミュートおよびブロックされたアカウント",
      ),
      "literalfontSize": MessageLookupByLibrary.simpleMessage("フォントサイズ"),
      "literalpushNotifications":
          MessageLookupByLibrary.simpleMessage("プッシュ通知"),
      "literaldataSaver": MessageLookupByLibrary.simpleMessage("データセーバー"),
      "literalcontactSupport": MessageLookupByLibrary.simpleMessage("サポートに連絡"),
      "literalsendFeedback":
          MessageLookupByLibrary.simpleMessage("フィードバックを送信する"),
      "literalappLanguage": MessageLookupByLibrary.simpleMessage("アプリの言語"),
      "literalprimaryLanguage": MessageLookupByLibrary.simpleMessage("主要言語"),
      "literalcontentLanguages":
          MessageLookupByLibrary.simpleMessage("コンテンツの言語"),
      "literalremoveLanguageEnglishname": (Object a0) => "「${a0}」を削除",
      "literalsentItIsReportFiledNumber": (Object a0) =>
          "送信しました。報告は #${a0} です。",
      "literalfeedbackCannotBeSentRightNow":
          MessageLookupByLibrary.simpleMessage(
        "フィードバックは現在送信できません",
      ),
      "literalwhatYouDidWhatYouExpectedWhatHappened":
          MessageLookupByLibrary.simpleMessage("行ったこと、期待したこと、実際に起きたこと "),
      "literalverificationFailedDescribeapierrorE": (Object a0) =>
          "認証に失敗しました: ${a0}",
      "literalverificationCodeResent": MessageLookupByLibrary.simpleMessage(
        "確認コードを再送しました。",
      ),
      "literalverifyEmail": MessageLookupByLibrary.simpleMessage("メールを確認する"),
      "literalresendCode": MessageLookupByLibrary.simpleMessage("コードを再送信する"),
      "literalremoveThisConversation": MessageLookupByLibrary.simpleMessage(
        "この会話を削除する",
      ),
      "literalmutedYouWillNotBeNotified": MessageLookupByLibrary.simpleMessage(
        "ミュート中。通知は届きません。",
      ),
      "literalblockThisAccount": MessageLookupByLibrary.simpleMessage(
        "このアカウントをブロックしますか？",
      ),
      "literalyouAreSignedOut":
          MessageLookupByLibrary.simpleMessage("サインアウトしました。"),
      "literalcouldNotLoadThisConversation":
          MessageLookupByLibrary.simpleMessage(
        "この会話を読み込めませんでした",
      ),
      "literalsaySomething": MessageLookupByLibrary.simpleMessage("何か入力してください"),
      "literalcopyText": MessageLookupByLibrary.simpleMessage("テキストをコピー"),
      "literaldoNotReply": MessageLookupByLibrary.simpleMessage("返信しない"),
      "literalremoveFromSaved": MessageLookupByLibrary.simpleMessage("保存から削除"),
      "literalturnSoundOn": MessageLookupByLibrary.simpleMessage("サウンドをオンにする"),
      "literalturnSoundOff": MessageLookupByLibrary.simpleMessage("サウンドをオフにする"),
      "literalthatLinkIsNotOneThisCanOpen":
          MessageLookupByLibrary.simpleMessage(
        "そのリンクはこのアプリで開けません。",
      ),
      "literalnoBrowserOnThisDeviceTookThatLink":
          MessageLookupByLibrary.simpleMessage("このデバイスにはそのリンクを処理するブラウザがありません。"),
      "literalopenReply": MessageLookupByLibrary.simpleMessage("返信を開く"),
      "literallabelCount": (Object a0, Object a1) => "${a0}, ${a1}",
      "literalindex1": (Object a0) => "${a0}",
      "literalfirstyearIndex": (Object a0) => "${a0}",
      "literalgifsAreNotSetUp": MessageLookupByLibrary.simpleMessage(
        "GIFは設定されていません",
      ),
      "literalcouldNotLoadGifs": MessageLookupByLibrary.simpleMessage(
        "GIFを読み込めませんでした",
      ),
      "literalnothingFound": MessageLookupByLibrary.simpleMessage("何も見つかりません"),
      "literalthatGifCouldNotBeDownloaded":
          MessageLookupByLibrary.simpleMessage(
        "そのGIFをダウンロードできませんでした。",
      ),
      "literaladdAnInterest": MessageLookupByLibrary.simpleMessage("興味を追加"),
      "literalcouldNotLoadTrendingTags": MessageLookupByLibrary.simpleMessage(
        "トレンドタグを読み込めませんでした",
      ),
      "literalnoTrendingTagMatchesThat": MessageLookupByLibrary.simpleMessage(
        "該当するトレンドタグがありません",
      ),
      "literalyouAlreadyFollowEveryTrendingTag":
          MessageLookupByLibrary.simpleMessage("すでにすべてのトレンドタグをフォローしています"),
      "literalremoveLabel": (Object a0) => "${a0}を削除",
      "literaladdLabelAsATab": (Object a0) => "${a0}をタブに追加",
      "literalcouldNotSearch":
          MessageLookupByLibrary.simpleMessage("検索できませんでした"),
      "literalwhoDoYouWantToTag": MessageLookupByLibrary.simpleMessage(
        "誰をタグ付けしますか？",
      ),
      "literalnobodyFound":
          MessageLookupByLibrary.simpleMessage("誰も見つかりませんでした"),
      "literalshowPassword": MessageLookupByLibrary.simpleMessage("パスワードを表示"),
      "literalhidePassword": MessageLookupByLibrary.simpleMessage("パスワードを非表示"),
      "literaltranslatePost": MessageLookupByLibrary.simpleMessage("投稿を翻訳"),
      "literalcopyPostText": MessageLookupByLibrary.simpleMessage("投稿テキストをコピー"),
      "literalcopyLinkToPost":
          MessageLookupByLibrary.simpleMessage("投稿へのリンクをコピー"),
      "literalshowMorePostsLikeThis": MessageLookupByLibrary.simpleMessage(
        "これに似た投稿をさらに表示",
      ),
      "literalnotInterestedInThis": MessageLookupByLibrary.simpleMessage(
        "興味がありません",
      ),
      "literalhidesItAndTellsUsToShowFewerLikeIt":
          MessageLookupByLibrary.simpleMessage("それを非表示にし、類似の投稿を減らすよう伝えます"),
      "literalhideThisPost": MessageLookupByLibrary.simpleMessage("この投稿を非表示"),
      "literalmuteThisThread":
          MessageLookupByLibrary.simpleMessage("このスレッドをミュート"),
      "literalstopSeeingThisPostAndRepliesToIt":
          MessageLookupByLibrary.simpleMessage("この投稿とその返信を表示しないようにする"),
      "literalmuteWordsOrTags": MessageLookupByLibrary.simpleMessage(
        "単語またはタグをミュート",
      ),
      "literalviewersLikesSavesAndComments":
          MessageLookupByLibrary.simpleMessage(
        "閲覧、いいね、保存、コメント",
      ),
      "literalwhoCanReply": MessageLookupByLibrary.simpleMessage("返信できる相手"),
      "literaldeletePost": MessageLookupByLibrary.simpleMessage("投稿を削除"),
      "literalmuteAuthor": (Object a0) => "${a0}をミュート",
      "literalblockAuthor": (Object a0) => "${a0}をブロック",
      "literalreportPost": MessageLookupByLibrary.simpleMessage("投稿を報告"),
      "literalreportAuthor": (Object a0) => "${a0}を報告",
      "literalthatDidNotGoThroughTryAgain":
          MessageLookupByLibrary.simpleMessage(
        "送信されませんでした。もう一度お試しください。",
      ),
      "literalblockAuthor2": (Object a0) => "${a0}をブロックしますか？",
      "literalshowResults": MessageLookupByLibrary.simpleMessage("結果を表示"),
      "literallabelDate": (Object a0) => "\\${a0} 日付",
      "literalshareVia": MessageLookupByLibrary.simpleMessage("共有…"),
      "literalhandItToAnotherApp":
          MessageLookupByLibrary.simpleMessage("他のアプリに渡す"),
      "literalshareWithAQuote": MessageLookupByLibrary.simpleMessage("引用付きで共有"),
      "literalpostItWithYourOwnWordsAboveIt":
          MessageLookupByLibrary.simpleMessage(
        "上に自分の言葉を添えて投稿する",
      ),
      "literalsavedPosts": MessageLookupByLibrary.simpleMessage("保存した投稿"),
      "literallikedPosts": MessageLookupByLibrary.simpleMessage("いいねした投稿"),
      "literalstoriesRibbonStoriesLengthItems": (Object a0) =>
          "ストーリーリボン、${a0}件",
      "literalwhatYouPostIsYours": MessageLookupByLibrary.simpleMessage(
        "あなたが投稿したものはあなたのものです。",
      ),
      "literalwhatKyronKeeps":
          MessageLookupByLibrary.simpleMessage("Kyronが保持するもの"),
      "literalhowToBehave": MessageLookupByLibrary.simpleMessage("行動規範"),
      "literalcloseTabLabel": (Object a0) => "「${a0}」を閉じる",
      "literal1PageOpen": MessageLookupByLibrary.simpleMessage("1ページが開いています"),
      "literalcountPagesOpen": (Object a0) => "${a0} ページが開いています",
      "literalstopLoading": MessageLookupByLibrary.simpleMessage("読み込みを停止"),
      "literalshareThisPage": MessageLookupByLibrary.simpleMessage("このページを共有"),
      "literalnoAppOnThisDeviceOpensUriSchemeLinks": (Object a0) =>
          "このデバイスのアプリで${a0}リンクを開くものがありません。",
      "literalcloseTheBrowser":
          MessageLookupByLibrary.simpleMessage("ブラウザを閉じる"),
      "literalcloseAllPages":
          MessageLookupByLibrary.simpleMessage("すべてのページを閉じる"),
      "literalremoveThisPoll": MessageLookupByLibrary.simpleMessage("この投票を削除"),
      "literalremoveThisAnswer":
          MessageLookupByLibrary.simpleMessage("この回答を削除"),
      "literalstartRecording": MessageLookupByLibrary.simpleMessage("録音を開始"),
      "literalrecordAgain": MessageLookupByLibrary.simpleMessage("再録音"),
      "home": MessageLookupByLibrary.simpleMessage("ホーム"),
      "explore": MessageLookupByLibrary.simpleMessage("探索"),
      "communities": MessageLookupByLibrary.simpleMessage("コミュニティ"),
      "messages": MessageLookupByLibrary.simpleMessage("メッセージ"),
      "languages": MessageLookupByLibrary.simpleMessage("言語"),
      "selectAppLanguage": MessageLookupByLibrary.simpleMessage(
        "アプリのユーザーインターフェースに使用する言語を選択してください。",
      ),
      "selectPrimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "フィード内の翻訳に使用する優先言語を選択してください。",
      ),
      "selectContentLanguages": MessageLookupByLibrary.simpleMessage(
        "購読しているフィードに含めたい言語を選択してください。何も選択しない場合は、すべての言語が表示されます。",
      ),
      "kyronWordsStillBeingTranslated": MessageLookupByLibrary.simpleMessage(
          "Kyronの画面はあなたの言語で表示されています。おかしな言葉があれば、「フィードバックを送信」からお知らせください。"),
      "communitiesEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "「Discover」で見つけるか、自分で作成してください。",
      ),
      "messagesCaughtUp": MessageLookupByLibrary.simpleMessage("すべての会話は最新です。"),
      "messagesNoMessages": MessageLookupByLibrary.simpleMessage(
        "誰かのプロフィールを開き、メッセージをタップして会話を始めてください。",
      ),
      "notificationLikesDetail": MessageLookupByLibrary.simpleMessage(
        "誰かがあなたの投稿に「いいね」すると、ここに表示されます。",
      ),
      "notificationRepliesDetail": MessageLookupByLibrary.simpleMessage(
        "あなたの投稿への返信はここに届きます。",
      ),
      "notificationFollowersDetail": MessageLookupByLibrary.simpleMessage(
        "あなたをフォローした人はここに表示されます。",
      ),
      "notificationRepostsDetail": MessageLookupByLibrary.simpleMessage(
        "誰かがあなたの投稿をリポストすると、ここに表示されます。",
      ),
      "notificationEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "いいね、返信、新しいフォロワーは到着次第ここに表示されます。",
      ),
      "gettingHelp": MessageLookupByLibrary.simpleMessage("ヘルプ"),
      "send": MessageLookupByLibrary.simpleMessage("送信"),
      "close": MessageLookupByLibrary.simpleMessage("閉じる"),
      "search": MessageLookupByLibrary.simpleMessage("検索"),
      "settings": MessageLookupByLibrary.simpleMessage("設定"),
      "menu": MessageLookupByLibrary.simpleMessage("メニュー"),
      "clear": MessageLookupByLibrary.simpleMessage("クリア"),
      "manage": MessageLookupByLibrary.simpleMessage("管理"),
      "join": MessageLookupByLibrary.simpleMessage("参加"),
      "video": MessageLookupByLibrary.simpleMessage("ビデオ"),
      "contentLanguagesNotFilteringYet": MessageLookupByLibrary.simpleMessage(
        "投稿にはまだ言語情報が付いていないため、現時点ではフィードのフィルタにはなりません。言語選択は、付与されたときに有効になるよう保存されます。",
      ),
      "addMoreLanguages": MessageLookupByLibrary.simpleMessage("他の言語を追加…"),
      "translationNotBuiltYet": MessageLookupByLibrary.simpleMessage(
        "翻訳機能はまだ構築されていません。現時点ではフィード内に翻訳されたものはありませんが、将来翻訳が可能になったときのために設定は保存されます。",
      ),
      "supportEarlyExplanation": MessageLookupByLibrary.simpleMessage(
        "Kyronはまだ初期段階です。問題を実際に修正できる人に最速で連絡する方法は、issueを作成することです。何をしていて何が起きたのかを含めてください。",
      ),
      "supportInboxNotYet": MessageLookupByLibrary.simpleMessage(
        "アプリ内のサポート受信箱はまだないため、この画面は実際に監視されている場所を示しており、どこにも届かないフォームを指してはいません。",
      ),
      "ui_communities_screen_what_is_it_for_optional_39b687":
          MessageLookupByLibrary.simpleMessage("何のためのものですか？（任意）"),
      "ui_settings_screen_you_will_need_to_sign_in_again_to_get_back_to_yo_3dc001":
          MessageLookupByLibrary.simpleMessage("アカウントに戻るには再度サインインする必要があります。"),
      "ui_settings_subscreens_new_email_address_dab96e":
          MessageLookupByLibrary.simpleMessage("新しいメールアドレス"),
      "ui_settings_subscreens_new_password_88c1bf":
          MessageLookupByLibrary.simpleMessage("新しいパスワード"),
      "ui_settings_subscreens_confirm_password_41d040":
          MessageLookupByLibrary.simpleMessage("パスワードを確認"),
      "ui_settings_subscreens_in_one_line_06bdaf":
          MessageLookupByLibrary.simpleMessage("1行で"),
      "ui_settings_subscreens_what_happened_977dd8":
          MessageLookupByLibrary.simpleMessage("どうしましたか"),
      "ui_onboard_step3_screen_skip_7b13d8":
          MessageLookupByLibrary.simpleMessage(
        "スキップ",
      ),
      "ui_onboard_step3_screen_finish_5c0ad8":
          MessageLookupByLibrary.simpleMessage(
        "完了",
      ),
      "audit_about_screen_12_mb_e39721d6": MessageLookupByLibrary.simpleMessage(
        "12 MB",
      ),
      "audit_about_subscreens_round_trip_64776b4c":
          MessageLookupByLibrary.simpleMessage("往復"),
      "audit_about_subscreens_token_verification_7934e1f2":
          MessageLookupByLibrary.simpleMessage("トークン検証"),
      "audit_about_subscreens_support_kyron_so_a3a84d0f":
          MessageLookupByLibrary.simpleMessage("support@kyron.so"),
      "audit_ar_lens_screen_try_again_cdec8872":
          MessageLookupByLibrary.simpleMessage("もう一度試す"),
      "audit_browser_engine_window_stop_39c04883":
          MessageLookupByLibrary.simpleMessage("window.stop();"),
      "audit_browser_sheet_try_again_44bc94ba":
          MessageLookupByLibrary.simpleMessage("もう一度試す"),
      "audit_coming_soon_screen_starting_a_broadcast_now_would_put_you_in_ca771e8b":
          MessageLookupByLibrary.simpleMessage(
        "今ブロードキャストを開始すると、誰も参加できないルームに入ることになります",
      ),
      "audit_communities_screen_start_a_community_06c8ec4f":
          MessageLookupByLibrary.simpleMessage("コミュニティを作成する"),
      "audit_communities_screen_what_is_it_for_optional_e7e82092":
          MessageLookupByLibrary.simpleMessage("何のためですか？ (任意)"),
      "audit_community_manage_screen_closing_it_f490fb09":
          MessageLookupByLibrary.simpleMessage("閉鎖する"),
      "audit_community_manage_screen_back_in_e495a750":
          MessageLookupByLibrary.simpleMessage("戻ります。"),
      "audit_community_manage_screen_back_in_from_this_list_9496a4fd":
          MessageLookupByLibrary.simpleMessage("このリストから戻る。"),
      "audit_community_screen_join_first_7798cafc":
          MessageLookupByLibrary.simpleMessage("先に参加する"),
      "audit_composer_screen_coming_soon_431fd23d":
          MessageLookupByLibrary.simpleMessage("近日公開"),
      "audit_composer_screen_posting_as_you_45d69932":
          MessageLookupByLibrary.simpleMessage("あなたとして投稿"),
      "audit_drafts_screen_just_now_17a8d48a":
          MessageLookupByLibrary.simpleMessage(
        "たった今",
      ),
      "audit_explore_screen_topic_1_83830b41":
          MessageLookupByLibrary.simpleMessage(
        "トピック1",
      ),
      "audit_forgot_password_screen_its_way_to_it_now_271a6cea":
          MessageLookupByLibrary.simpleMessage("ただ今送信されています。"),
      "audit_forgot_password_screen_has_anything_65044193":
          MessageLookupByLibrary.simpleMessage("何かありますか。"),
      "audit_post_analytics_screen_viewers_per_day_5d881f10":
          MessageLookupByLibrary.simpleMessage("1日あたりの視聴者"),
      "audit_post_detail_screen_sublist_1_join_b0a5d508":
          MessageLookupByLibrary.simpleMessage("\").sublist(1).join(\", \""),
      "audit_report_screen_this_post_820d9740":
          MessageLookupByLibrary.simpleMessage("この投稿"),
      "audit_report_screen_anything_to_add_optional_f0051fa4":
          MessageLookupByLibrary.simpleMessage("何か追加しますか？ (任意)"),
      "audit_settings_screen_log_out_0b39bfb2":
          MessageLookupByLibrary.simpleMessage("ログアウト"),
      "audit_settings_screen_your_account_bcdf27af":
          MessageLookupByLibrary.simpleMessage("あなたのアカウント"),
      "audit_settings_screen_did_plc_abc_825b4f49":
          MessageLookupByLibrary.simpleMessage("did:plc:abc…"),
      "audit_settings_subscreens_confirm_password_f0e1f449":
          MessageLookupByLibrary.simpleMessage("パスワードを確認"),
      "audit_settings_subscreens_not_now_e1657fa9":
          MessageLookupByLibrary.simpleMessage("今はしない"),
      "audit_create_fab_post_in_this_community_0a42daf2":
          MessageLookupByLibrary.simpleMessage("このコミュニティに投稿する"),
      "audit_url_preview_its_own_8b362f95":
          MessageLookupByLibrary.simpleMessage(
        "独自のもの。",
      ),
      "audit_empty_state_try_again_80ef48cd":
          MessageLookupByLibrary.simpleMessage(
        "もう一度試す",
      ),
      "audit_feed_canvas_for_you_aa3c510d":
          MessageLookupByLibrary.simpleMessage(
        "おすすめ",
      ),
      "audit_google_button_not_bbd76526": MessageLookupByLibrary.simpleMessage(
        "、ではない",
      ),
      "audit_inline_video_am_i_moving_4618f78c":
          MessageLookupByLibrary.simpleMessage("動いている？"),
      "audit_inline_video_turn_sound_on_83671c54":
          MessageLookupByLibrary.simpleMessage("音をオンにする"),
      "audit_inline_video_turn_sound_off_97714bbc":
          MessageLookupByLibrary.simpleMessage("音をオフにする"),
      "audit_interest_tabs_for_you_7ef9e823":
          MessageLookupByLibrary.simpleMessage(
        "おすすめ",
      ),
      "audit_interest_tabs_your_tabs_c3ba148f":
          MessageLookupByLibrary.simpleMessage("あなたのタブ"),
      "audit_media_tray_alt_784030d4":
          MessageLookupByLibrary.simpleMessage("+ 代替テキスト"),
      "audit_mention_picker_sheet_try_again_fd5d5dd7":
          MessageLookupByLibrary.simpleMessage("もう一度試す"),
      "audit_password_requirements_symbol_322aed1e":
          MessageLookupByLibrary.simpleMessage("記号 (!@#…)"),
      "audit_post_list_view_could_not_load_4dd86c79":
          MessageLookupByLibrary.simpleMessage("読み込めませんでした"),
      "audit_post_options_sheet_this_post_99bfa981":
          MessageLookupByLibrary.simpleMessage("この投稿"),
      "audit_post_text_a_b_780da9a1":
          MessageLookupByLibrary.simpleMessage("a#b"),
      "audit_search_filter_sheet_from_an_account_f6a22687":
          MessageLookupByLibrary.simpleMessage("アカウントから"),
      "audit_skeleton_loading_18e82bcc": MessageLookupByLibrary.simpleMessage(
        "読み込み中…",
      ),
      "audit_sliding_drawer_content_kyron_v1_0_0_d696e73a":
          MessageLookupByLibrary.simpleMessage("Kyron v1.0.0"),
      "audit_story_pill_posting_bb613f87": MessageLookupByLibrary.simpleMessage(
        "投稿中…",
      ),
      "audit_story_viewer_your_story_b706ecb4":
          MessageLookupByLibrary.simpleMessage("あなたのストーリー"),
      "audit_story_viewer_copy_story_link_2bd1546c":
          MessageLookupByLibrary.simpleMessage("ストーリーのリンクをコピー"),
      "audit_story_viewer_3h_ago_174dc80d":
          MessageLookupByLibrary.simpleMessage(
        "3時間前",
      ),
      "audit_terms_gate_your_account_your_posts_and_what_you_tap_o_b0ad78ef":
          MessageLookupByLibrary.simpleMessage("あなたのアカウント、投稿、そしてあなたがタップしたものなど"),
      "audit_topic_picker_add_a_topic_25baaf8a":
          MessageLookupByLibrary.simpleMessage("トピックを追加"),
      "ui_communities": MessageLookupByLibrary.simpleMessage("コミュニティ"),
      "ui_settings": MessageLookupByLibrary.simpleMessage("設定"),
      "ui_appearance": MessageLookupByLibrary.simpleMessage("外観"),
      "ui_language": MessageLookupByLibrary.simpleMessage("言語"),
      "ui_account": MessageLookupByLibrary.simpleMessage("アカウント"),
      "ui_content_display": MessageLookupByLibrary.simpleMessage("コンテンツと表示"),
      "ui_app_device": MessageLookupByLibrary.simpleMessage("アプリとデバイス"),
      "ui_terms": MessageLookupByLibrary.simpleMessage("規約"),
      "ui_privacy": MessageLookupByLibrary.simpleMessage("プライバシー"),
      "ui_help": MessageLookupByLibrary.simpleMessage("ヘルプ"),
      "ui_feedback": MessageLookupByLibrary.simpleMessage("フィードバック"),
      "ui_decentralized_id": MessageLookupByLibrary.simpleMessage("分散型ID"),
      "ui_find_people_on_kyron":
          MessageLookupByLibrary.simpleMessage("Kyronで人を探す"),
      "ui_search_everything_posted": MessageLookupByLibrary.simpleMessage(
        "投稿をすべて検索",
      ),
      "ui_search_by_handle_or_display_name":
          MessageLookupByLibrary.simpleMessage(
        "ハンドルまたは表示名で検索する。",
      ),
      "ui_words_or_filter": MessageLookupByLibrary.simpleMessage(
        "単語、またはフィルター — アカウント、日付範囲、投稿に含まれるものなど。",
      ),
      "ui_two_characters_or_more":
          MessageLookupByLibrary.simpleMessage("2文字以上"),
      "ui_no_posts_match_filters": MessageLookupByLibrary.simpleMessage(
        "その条件に一致する投稿はありません。",
      ),
      "ui_search_clear": MessageLookupByLibrary.simpleMessage("クリア"),
      "ui_search_filters": MessageLookupByLibrary.simpleMessage("フィルター"),
      "ui_post_text_copied": MessageLookupByLibrary.simpleMessage(
        "投稿のテキストをコピーしました",
      ),
      "ui_link_copied": MessageLookupByLibrary.simpleMessage("リンクをコピーしました"),
      "ui_interest_noted": MessageLookupByLibrary.simpleMessage(
        "承知しました。これは表示内容のカスタマイズに役立ちます。",
      ),
      "ui_posts_hidden": MessageLookupByLibrary.simpleMessage(
        "非表示にしました。類似の投稿は少なく表示されます。",
      ),
      "ui_post_hidden": MessageLookupByLibrary.simpleMessage("投稿を非表示にしました"),
      "ui_thread_muted": MessageLookupByLibrary.simpleMessage("スレッドをミュートしました"),
      "ui_post_deleted": MessageLookupByLibrary.simpleMessage("投稿を削除しました"),
      "ui_post_delete_detail": MessageLookupByLibrary.simpleMessage(
        "あなたのプロフィールと他の全員のフィードから削除されます。返信も一緒に削除されます。",
      ),
      "ui_block_detail": MessageLookupByLibrary.simpleMessage(
        "お互いにKyron上で相手を見ることはできなくなり、相互のフォローは解除されます。相手に通知はされません。",
      ),
      "ui_mute_detail": MessageLookupByLibrary.simpleMessage(
        "相手の投稿が表示されなくなります。相手に通知はされません。",
      ),
      "ui_about_terms_of_service": MessageLookupByLibrary.simpleMessage("利用規約"),
      "ui_about_privacy_policy":
          MessageLookupByLibrary.simpleMessage("プライバシーポリシー"),
      "ui_settings_profile_contact": MessageLookupByLibrary.simpleMessage(
        "あなたのプロフィールと連絡先情報",
      ),
      "ui_settings_security": MessageLookupByLibrary.simpleMessage("セキュリティ設定"),
      "ui_settings_muted_blocked": MessageLookupByLibrary.simpleMessage(
        "あなたがミュートまたはブロックした相手",
      ),
      "ui_settings_content_display": MessageLookupByLibrary.simpleMessage(
        "コンテンツと表示",
      ),
      "ui_settings_app_device":
          MessageLookupByLibrary.simpleMessage("アプリとデバイス"),
      "ui_settings_data_saver": MessageLookupByLibrary.simpleMessage("データセーバー"),
      "ui_settings_language_detail":
          MessageLookupByLibrary.simpleMessage("言語を選択"),
      "ui_settings_notifications_detail": MessageLookupByLibrary.simpleMessage(
        "通知の設定",
      ),
      "ui_settings_help_articles": MessageLookupByLibrary.simpleMessage(
        "ヘルプ記事を閲覧する",
      ),
      "ui_settings_team_help": MessageLookupByLibrary.simpleMessage(
        "チームからサポートを受ける",
      ),
      "ui_settings_feedback_detail": MessageLookupByLibrary.simpleMessage(
        "ご意見をお聞かせください",
      ),
      "ui_could_not_load_profile": MessageLookupByLibrary.simpleMessage(
        "プロフィールを読み込めませんでした",
      ),
      "ui_search_people": MessageLookupByLibrary.simpleMessage("人を検索"),
      "ui_search_posts": MessageLookupByLibrary.simpleMessage("投稿を検索"),
      "ui_this_post": MessageLookupByLibrary.simpleMessage("この投稿"),
      "authorPostsHidden": (Object a0) => "${a0}の投稿は表示されません",
      "authorBlocked": (Object a0) => "${a0}をブロックしました",
      "nothingMatchesQuery": (Object a0) => "Kyron上で \"${a0}\" に一致するものはありません。",
      "repliesPolicy": (Object a0) => "返信: ${a0}",
      "ui_preferences": MessageLookupByLibrary.simpleMessage("設定"),
      "ui_appearance_detail": MessageLookupByLibrary.simpleMessage(
        "ライト、ダーク、または端末の設定に合わせる",
      ),
      "ui_legal": MessageLookupByLibrary.simpleMessage("法的情報"),
      "ui_diagnostics": MessageLookupByLibrary.simpleMessage("診断"),
      "ui_saved_posts": MessageLookupByLibrary.simpleMessage("保存した投稿"),
      "ui_liked_posts": MessageLookupByLibrary.simpleMessage("いいねした投稿"),
      "ui_nothing_saved_yet": MessageLookupByLibrary.simpleMessage(
        "まだ保存された投稿はありません",
      ),
      "ui_no_likes_yet": MessageLookupByLibrary.simpleMessage("まだいいねはありません"),
      "ui_saved_posts_detail": MessageLookupByLibrary.simpleMessage(
        "投稿のアーカイブアイコンをタップするとここに保存されます。保存した内容はあなただけが見られます。",
      ),
      "ui_liked_posts_detail": MessageLookupByLibrary.simpleMessage(
        "いいねした投稿はここに表示されます。新しい順に表示されます。",
      ),
      "ui_could_not_load_saved_posts": MessageLookupByLibrary.simpleMessage(
        "保存した投稿を読み込めませんでした",
      ),
      "ui_could_not_load_liked_posts": MessageLookupByLibrary.simpleMessage(
        "いいねした投稿を読み込めませんでした",
      ),
      "feedTagDetail": (Object a0) => "#${a0} の投稿はまだありません。",
      "ui_feed_following_empty": MessageLookupByLibrary.simpleMessage(
        "フォローしている人の投稿はありません",
      ),
      "ui_feed_videos_empty":
          MessageLookupByLibrary.simpleMessage("まだ動画はありません"),
      "ui_feed_empty": MessageLookupByLibrary.simpleMessage("ここにはまだ何もありません"),
      "ui_feed_following_detail": MessageLookupByLibrary.simpleMessage(
        "いくつかのアカウントをフォローすると、その投稿がここに表示されます。",
      ),
      "ui_feed_videos_detail": MessageLookupByLibrary.simpleMessage(
        "クリップ付きの投稿がここに表示されます。",
      ),
      "ui_feed_for_you_detail": MessageLookupByLibrary.simpleMessage(
        "投稿があるとここに表示されます。",
      ),
      "ui_could_not_load_feed": MessageLookupByLibrary.simpleMessage(
        "フィードを読み込めませんでした",
      ),
      "ui_share_this_post": MessageLookupByLibrary.simpleMessage("この投稿を共有"),
      "analytics_distinct_people_not_opens":
          MessageLookupByLibrary.simpleMessage(
        "開いた回数ではなく、個別の人数",
      ),
      "analytics_engagement": MessageLookupByLibrary.simpleMessage("エンゲージメント"),
      "analytics_posted": MessageLookupByLibrary.simpleMessage("投稿"),
      "analytics_viewers": MessageLookupByLibrary.simpleMessage("閲覧者"),
      "analytics_likes": MessageLookupByLibrary.simpleMessage("いいね数"),
      "analytics_comments": MessageLookupByLibrary.simpleMessage("コメント"),
      "analytics_saves": MessageLookupByLibrary.simpleMessage("保存数"),
      "analytics_no_viewers_yet": MessageLookupByLibrary.simpleMessage(
        "まだ閲覧者はいません",
      ),
      "analytics_viewers_per_day": MessageLookupByLibrary.simpleMessage(
        "1日あたりの閲覧者数",
      ),
      "analytics_nobody_opened_post": MessageLookupByLibrary.simpleMessage(
        "まだ誰もこの投稿を開いていません。",
      ),
      "reply_who_can_reply": MessageLookupByLibrary.simpleMessage("誰が返信できますか？"),
      "reply_anyone_can_see": MessageLookupByLibrary.simpleMessage(
        "誰でもこの投稿を見たり、リポストしたり、引用したりできます。",
      ),
      "reply_anyone": MessageLookupByLibrary.simpleMessage("誰でもやり取りできます"),
      "reply_anyone_detail": MessageLookupByLibrary.simpleMessage(
        "Kyron上の誰でもこの投稿に返信できます。",
      ),
      "reply_followers": MessageLookupByLibrary.simpleMessage("あなたをフォローしている人"),
      "reply_followers_detail": MessageLookupByLibrary.simpleMessage(
        "あなたをフォローしている人だけがこの投稿に返信できます。",
      ),
      "reply_mentioned": MessageLookupByLibrary.simpleMessage("あなたがメンションした人"),
      "reply_mentioned_detail": MessageLookupByLibrary.simpleMessage(
        "この投稿であなたが@mentionした人だけが返信できます。",
      ),
      "reply_nobody": MessageLookupByLibrary.simpleMessage("誰も返信できません"),
      "reply_nobody_detail": MessageLookupByLibrary.simpleMessage(
        "返信はオフになっていますが、あなたは返信できます。",
      ),
      "interest_for_you": MessageLookupByLibrary.simpleMessage("あなた向け"),
      "interest_following": MessageLookupByLibrary.simpleMessage("フォロー中"),
      "interest_videos": MessageLookupByLibrary.simpleMessage("動画"),
      "interest_your_tabs": MessageLookupByLibrary.simpleMessage("あなたのタブ"),
      "interest_drag_to_reorder": MessageLookupByLibrary.simpleMessage(
        "ドラッグして並べ替え",
      ),
      "interest_add": MessageLookupByLibrary.simpleMessage("興味を追加"),
      "interest_trending_now": MessageLookupByLibrary.simpleMessage("現在のトレンド"),
      "interest_five_tabs_limit": MessageLookupByLibrary.simpleMessage(
        "タブは最大5つまでです。追加するには1つ削除してください。",
      ),
      "interest_hashtags_detail": MessageLookupByLibrary.simpleMessage(
        "人々が使い始めるとハッシュタグがここに表示されます。",
      ),
      "composer_placeholder_rattling": MessageLookupByLibrary.simpleMessage(
        "頭の中で何が渦巻いていますか？",
      ),
      "composer_placeholder_say": MessageLookupByLibrary.simpleMessage(
        "あなただけが言えることを言って…",
      ),
      "composer_placeholder_hot_take": MessageLookupByLibrary.simpleMessage(
        "辛口の意見をどうぞ（ぬるめでも可）",
      ),
      "composer_placeholder_signal": MessageLookupByLibrary.simpleMessage(
        "これがあなたのシグナルです — 発信しよう",
      ),
      "composer_placeholder_think": MessageLookupByLibrary.simpleMessage(
        "入力、話す、または声に出して考える",
      ),
      "profile_tap_to_change": MessageLookupByLibrary.simpleMessage("タップして変更"),
      "profile_display_name": MessageLookupByLibrary.simpleMessage("表示名"),
      "profile_bio": MessageLookupByLibrary.simpleMessage("自己紹介"),
      "profile_location": MessageLookupByLibrary.simpleMessage("場所"),
      "profile_website": MessageLookupByLibrary.simpleMessage("ウェブサイト"),
      "translation_description": MessageLookupByLibrary.simpleMessage(
          "Kyron自体の文言、Flutterが自ら描画するインターフェースの部分、日付と数字、そして右から左に書く言語でのアプリのレイアウト方向が変わります。"),
      "theme_system_detail": MessageLookupByLibrary.simpleMessage(
        "端末のライト/ダーク設定に従う",
      ),
      "theme_light_detail": MessageLookupByLibrary.simpleMessage("常にライトモード"),
      "theme_dark_detail": MessageLookupByLibrary.simpleMessage("常にダークモード"),
      "theme_dim_detail": MessageLookupByLibrary.simpleMessage(
        "黒ではなく青灰色の、より柔らかいダーク",
      ),
      "theme_system": MessageLookupByLibrary.simpleMessage("システム"),
      "theme_light": MessageLookupByLibrary.simpleMessage("ライト"),
      "theme_dark": MessageLookupByLibrary.simpleMessage("ダーク"),
      "theme_dim": MessageLookupByLibrary.simpleMessage("やわらかいダーク"),
      "ui_like": MessageLookupByLibrary.simpleMessage("いいね"),
      "ui_share": MessageLookupByLibrary.simpleMessage("共有"),
      "ui_joined": MessageLookupByLibrary.simpleMessage("参加済み"),
      "ui_join": MessageLookupByLibrary.simpleMessage("参加"),
      "ui_turn_sound_on": MessageLookupByLibrary.simpleMessage("音をオンにする"),
      "ui_turn_sound_off": MessageLookupByLibrary.simpleMessage("音をオフにする"),
      "ui_pause": MessageLookupByLibrary.simpleMessage("一時停止"),
      "ui_play": MessageLookupByLibrary.simpleMessage("再生"),
      "ui_from_account": MessageLookupByLibrary.simpleMessage("アカウントから"),
      "ui_posted_between": MessageLookupByLibrary.simpleMessage("投稿日時の範囲"),
      "ui_after": MessageLookupByLibrary.simpleMessage("以降"),
      "ui_before": MessageLookupByLibrary.simpleMessage("以前"),
      "ui_carrying": MessageLookupByLibrary.simpleMessage("所持中"),
      "create_text_post": MessageLookupByLibrary.simpleMessage("テキスト投稿"),
      "create_voice_post": MessageLookupByLibrary.simpleMessage("音声投稿"),
      "create_ar_lens": MessageLookupByLibrary.simpleMessage("ARレンズ"),
      "create_go_live": MessageLookupByLibrary.simpleMessage("ライブ配信を開始"),
      "voice_record_post": MessageLookupByLibrary.simpleMessage("音声投稿を録音する"),
      "voice_recording": MessageLookupByLibrary.simpleMessage("録音中…"),
      "voice_ready_attach": MessageLookupByLibrary.simpleMessage("添付準備完了"),
      "voice_stop": MessageLookupByLibrary.simpleMessage("停止"),
      "voice_attach": MessageLookupByLibrary.simpleMessage("添付"),
      "draft_close_composer_detail": MessageLookupByLibrary.simpleMessage(
        "作成画面を何か書いた状態で閉じると、下書きとして保存するか提案されます。",
      ),
      "draft_poll_empty": MessageLookupByLibrary.simpleMessage("質問未設定の投票"),
      "draft_quote_empty": MessageLookupByLibrary.simpleMessage("本文未入力の引用"),
      "draft_nothing_empty":
          MessageLookupByLibrary.simpleMessage("まだ何も書かれていません"),
      "draft_just_now": MessageLookupByLibrary.simpleMessage("たった今"),
      "draft_minutes_ago": MessageLookupByLibrary.simpleMessage("{minutes}分前"),
      "draft_hours_ago": MessageLookupByLibrary.simpleMessage("{hours}時間前"),
      "draft_days_ago": MessageLookupByLibrary.simpleMessage("{days}日前"),
      "ui_dm_you_replied": MessageLookupByLibrary.simpleMessage("あなたが返信しました"),
      "dmReplied": (Object a0) => "$a0さんが返信しました",
      "ui_dm_attach": MessageLookupByLibrary.simpleMessage("メッセージに追加"),
      "ui_dm_new": MessageLookupByLibrary.simpleMessage("新しいメッセージ"),
      "ui_dm_starter":
          MessageLookupByLibrary.simpleMessage("まだ何も話していません。まずは手を振ってみましょう。"),
      "ui_dm_wave": MessageLookupByLibrary.simpleMessage("👋  手を振る"),
      "ui_dm_new_messages": MessageLookupByLibrary.simpleMessage("新着メッセージ"),
      "dmTyping": (Object a0) => "$a0さんが入力中",
      "ui_dm_reaction_remove":
          MessageLookupByLibrary.simpleMessage("リアクションを取り消す"),
      "ui_dm_someone": MessageLookupByLibrary.simpleMessage("誰か"),
      "ui_dm_quote_message": MessageLookupByLibrary.simpleMessage("メッセージ"),
      "ui_dm_quote_attachment": MessageLookupByLibrary.simpleMessage("添付ファイル"),
      "ui_dm_unreadable":
          MessageLookupByLibrary.simpleMessage("このメッセージはこの端末では読めません。"),
      "ui_dm_waiting": MessageLookupByLibrary.simpleMessage(
          "このメッセージを待っています。しばらく時間がかかる場合があります。"),
      "ui_dm_preview_sealed":
          MessageLookupByLibrary.simpleMessage("暗号化されたメッセージ"),
      "ui_dm_e2ee_notice":
          MessageLookupByLibrary.simpleMessage("メッセージはエンドツーエンドで暗号化されています"),
      "ui_dm_not_encrypted":
          MessageLookupByLibrary.simpleMessage("エンドツーエンドで暗号化されていません"),
      "ui_dm_sent": MessageLookupByLibrary.simpleMessage("送信済み"),
      "ui_dm_seen": MessageLookupByLibrary.simpleMessage("既読"),
      "ui_dm_sending": MessageLookupByLibrary.simpleMessage("送信中…"),
      "ui_dm_take_photo": MessageLookupByLibrary.simpleMessage("写真を撮る"),
      "ui_media_more": MessageLookupByLibrary.simpleMessage("その他のオプション"),
      "ui_media_save": MessageLookupByLibrary.simpleMessage("端末に保存"),
      "ui_media_share": MessageLookupByLibrary.simpleMessage("共有"),
      "ui_media_saving": MessageLookupByLibrary.simpleMessage("保存中…"),
      "ui_media_saved": MessageLookupByLibrary.simpleMessage("写真に保存しました"),
      "ui_media_save_failed":
          MessageLookupByLibrary.simpleMessage("保存できませんでした。もう一度お試しください。"),
      "ui_media_save_denied": MessageLookupByLibrary.simpleMessage(
          "保存するには、Kyron に写真への追加を許可してください。"),
      "ui_status_all_ok": MessageLookupByLibrary.simpleMessage("すべてのシステムが稼働中"),
      "ui_status_uptime": MessageLookupByLibrary.simpleMessage("稼働率"),
      "ui_status_last_60": MessageLookupByLibrary.simpleMessage("過去60日間"),
      "ui_status_60_days_ago": MessageLookupByLibrary.simpleMessage("60日前"),
      "ui_status_today": MessageLookupByLibrary.simpleMessage("今日"),
      "ui_status_api": MessageLookupByLibrary.simpleMessage("API"),
      "ui_status_database": MessageLookupByLibrary.simpleMessage("データベース"),
      "ui_status_auth": MessageLookupByLibrary.simpleMessage("サインイン"),
      "ui_status_incidents": MessageLookupByLibrary.simpleMessage("最近のインシデント"),
      "ui_status_no_incidents":
          MessageLookupByLibrary.simpleMessage("過去60日間にインシデントはありません。"),
      "ui_status_ongoing": MessageLookupByLibrary.simpleMessage("継続中"),
      "ui_status_no_data": MessageLookupByLibrary.simpleMessage("データなし"),
      "ui_status_details": MessageLookupByLibrary.simpleMessage("詳細"),
      "ui_status_footnote": MessageLookupByLibrary.simpleMessage(
          "Kyronは稼働中、5分ごとに自己チェックを行います。灰色の日はチェックがありませんでした。"),
      "ui_status_unavailable":
          MessageLookupByLibrary.simpleMessage("稼働履歴はまだありません。"),
      "ui_status_degraded":
          MessageLookupByLibrary.simpleMessage("一部のシステムで問題が発生しています"),
      "ui_dm_voice": MessageLookupByLibrary.simpleMessage("ボイスメッセージを録音"),
      "voice_ready_send": MessageLookupByLibrary.simpleMessage("送信の準備ができました"),
      "ui_dm_quote_gone":
          MessageLookupByLibrary.simpleMessage("そのメッセージはもうありません。"),
      "ui_dm_quote_open": MessageLookupByLibrary.simpleMessage("メッセージへ移動"),
      "ui_dm_quote_voice": MessageLookupByLibrary.simpleMessage("ボイスメッセージ"),
      "ui_liked_by_author": MessageLookupByLibrary.simpleMessage("投稿者がいいねしました"),
      "ui_add_photo_or_clip":
          MessageLookupByLibrary.simpleMessage("写真またはクリップを追加"),
      "ui_dm_info_media": MessageLookupByLibrary.simpleMessage("メディア"),
      "ui_dm_info_voice_notes":
          MessageLookupByLibrary.simpleMessage("ボイスメッセージ"),
      "ui_dm_info_chat": MessageLookupByLibrary.simpleMessage("チャット"),
      "ui_dm_info_wallpaper": MessageLookupByLibrary.simpleMessage("壁紙"),
      "ui_dm_info_mute_row": MessageLookupByLibrary.simpleMessage("通知をミュート"),
      "ui_dm_info_mute_detail":
          MessageLookupByLibrary.simpleMessage("この会話の通知を停止します"),
      "ui_dm_info_block_detail":
          MessageLookupByLibrary.simpleMessage("相手はあなたにメッセージを送れなくなります"),
      "ui_dm_wallpaper_none": MessageLookupByLibrary.simpleMessage("なし"),
      "ui_dm_wallpaper_photo": MessageLookupByLibrary.simpleMessage("写真"),
      "ui_dm_unmuted": MessageLookupByLibrary.simpleMessage("ミュートを解除しました。"),
      "ui_dm_remove_failed":
          MessageLookupByLibrary.simpleMessage("削除できませんでした。もう一度お試しください。"),
      "ui_dm_info_profile": MessageLookupByLibrary.simpleMessage("プロフィール"),
      "ui_dm_unmute": MessageLookupByLibrary.simpleMessage("ミュート解除"),
      "ui_dm_info_no_media":
          MessageLookupByLibrary.simpleMessage("共有した写真やクリップがここに表示されます。"),
      "ui_dm_info_see_all": MessageLookupByLibrary.simpleMessage("すべて表示"),
      "ui_dm_media_tab": MessageLookupByLibrary.simpleMessage("写真とクリップ"),
      "ui_dm_wallpaper_sample_theirs":
          MessageLookupByLibrary.simpleMessage("チャットはこのように表示されます。"),
      "ui_dm_wallpaper_sample_mine":
          MessageLookupByLibrary.simpleMessage("いい感じです。"),
      "ui_wallpaper_mist": MessageLookupByLibrary.simpleMessage("ミスト"),
      "ui_wallpaper_dusk": MessageLookupByLibrary.simpleMessage("夕暮れ"),
      "ui_wallpaper_sage": MessageLookupByLibrary.simpleMessage("セージ"),
      "ui_wallpaper_sand": MessageLookupByLibrary.simpleMessage("サンド"),
      "ui_wallpaper_dots": MessageLookupByLibrary.simpleMessage("ドット"),
      "ui_dm_wallpaper_apply": MessageLookupByLibrary.simpleMessage("適用"),
      "ui_dm_wallpaper_current": MessageLookupByLibrary.simpleMessage("現在"),
      "ui_dm_link_card_remove":
          MessageLookupByLibrary.simpleMessage("プレビューなしで送信"),
      "ui_share_search": MessageLookupByLibrary.simpleMessage("検索"),
      "ui_share_post": MessageLookupByLibrary.simpleMessage("投稿"),
      "ui_share_note": MessageLookupByLibrary.simpleMessage("メッセージを入力…"),
      "ui_share_send": MessageLookupByLibrary.simpleMessage("送信"),
      "ui_share_sent": MessageLookupByLibrary.simpleMessage("送信済み"),
      "ui_share_some_failed":
          MessageLookupByLibrary.simpleMessage("送信しましたが、届かなかった人がいます。"),
      "ui_share_failed":
          MessageLookupByLibrary.simpleMessage("送信できませんでした。もう一度お試しください。"),
      "ui_follower_one": MessageLookupByLibrary.simpleMessage("フォロワー"),
      "ui_dm_filter": MessageLookupByLibrary.simpleMessage("フィルター"),
      "ui_dm_filter_all": MessageLookupByLibrary.simpleMessage("すべて"),
      "ui_dm_filter_unread": MessageLookupByLibrary.simpleMessage("未読"),
      "ui_dm_filter_unanswered": MessageLookupByLibrary.simpleMessage("未返信"),
      "ui_dm_hidden": MessageLookupByLibrary.simpleMessage("非表示"),
      "ui_dm_hidden_none": MessageLookupByLibrary.simpleMessage("非表示のものはありません"),
      "ui_dm_hidden_none_detail": MessageLookupByLibrary.simpleMessage(
          "リストから外した会話はここで待っています。元に戻したいときのために。"),
      "ui_dm_hide_detail": MessageLookupByLibrary.simpleMessage(
          "非表示に移ります。相手の会話は残り、どちらかがまたメッセージを送ると戻ってきます。"),
      "ui_dm_restore": MessageLookupByLibrary.simpleMessage("元に戻す"),
      "ui_dm_restored": MessageLookupByLibrary.simpleMessage("リストに戻りました。"),
      "ui_dm_search_none":
          MessageLookupByLibrary.simpleMessage("一致する会話はありません。"),
      "ui_dm_unanswered_none":
          MessageLookupByLibrary.simpleMessage("返信待ちはありません"),
      "ui_dm_unanswered_none_detail":
          MessageLookupByLibrary.simpleMessage("どの会話もあなたの言葉で終わっています。"),
      "ui_dm_preview_photo": MessageLookupByLibrary.simpleMessage("写真"),
      "ui_dm_preview_photos": MessageLookupByLibrary.simpleMessage("写真"),
      "ui_dm_preview_video": MessageLookupByLibrary.simpleMessage("動画"),
      "ui_dm_preview_gif": MessageLookupByLibrary.simpleMessage("GIF"),
      "ui_dm_preview_none":
          MessageLookupByLibrary.simpleMessage("まだメッセージはありません"),
      "ui_dm_you_prefix": MessageLookupByLibrary.simpleMessage("あなた:"),
      "ui_dm_yesterday": MessageLookupByLibrary.simpleMessage("昨日"),
      "ui_dm_settings": MessageLookupByLibrary.simpleMessage("メッセージ"),
      "ui_dm_settings_open": MessageLookupByLibrary.simpleMessage("メッセージ設定"),
      "ui_dm_settings_privacy": MessageLookupByLibrary.simpleMessage("プライバシー"),
      "ui_dm_read_receipts": MessageLookupByLibrary.simpleMessage("既読表示"),
      "ui_dm_read_receipts_detail": MessageLookupByLibrary.simpleMessage(
          "オフにすると、相手はあなたがメッセージを読んだことがわからなくなり、あなたも相手が読んだことがわからなくなります。"),
      "ui_dm_typing_setting": MessageLookupByLibrary.simpleMessage("入力中を表示"),
      "ui_dm_typing_setting_detail":
          MessageLookupByLibrary.simpleMessage("相手に、あなたが入力中であることが表示されます。"),
      "ui_dm_link_previews": MessageLookupByLibrary.simpleMessage("リンクのプレビュー"),
      "ui_dm_link_previews_detail": MessageLookupByLibrary.simpleMessage(
          "プレビューを作るため、送信するリンクをあなたのスマホが開きます。そのためサイトにはスマホからのアクセスが見えます。Kyronのサーバーがリンクを見ることはありません。"),
      "ui_dm_settings_notifications":
          MessageLookupByLibrary.simpleMessage("メッセージの通知"),
      "ui_dm_settings_e2ee": MessageLookupByLibrary.simpleMessage(
          "メッセージはエンドツーエンドで暗号化されています。Kyronは読めず、ここでの設定はそれを変えません。"),
      "ui_dm_new_to": MessageLookupByLibrary.simpleMessage("宛先:"),
      "ui_dm_new_recent": MessageLookupByLibrary.simpleMessage("最近"),
      "ui_dm_new_people": MessageLookupByLibrary.simpleMessage("ユーザー"),
      "ui_dm_new_nobody": MessageLookupByLibrary.simpleMessage("その名前の人はいません。"),
      "ui_push_test": MessageLookupByLibrary.simpleMessage("テスト通知を送る"),
      "ui_push_test_off": MessageLookupByLibrary.simpleMessage(
          "Kyronのサーバーはまだ通知を送る設定になっていないため、通知は届きません。原因はこちら側で、お使いのスマホではありません。"),
      "ui_push_test_no_device": MessageLookupByLibrary.simpleMessage(
          "このスマホは通知用に登録されていません。スマホの設定でKyronの通知が許可されているか確認してから、もう一度お試しください。"),
      "ui_push_test_rejected": MessageLookupByLibrary.simpleMessage(
          "このスマホに通知を届けられませんでした。1分後にもう一度お試しください。"),
      "ui_push_test_sent":
          MessageLookupByLibrary.simpleMessage("送信しました。数秒で届くはずです。"),
      "ui_push_working": MessageLookupByLibrary.simpleMessage("通知は正常に動作しています。"),
      "ui_community_no_posts":
          MessageLookupByLibrary.simpleMessage("まだ投稿はありません"),
      "ui_community_new": MessageLookupByLibrary.simpleMessage("新しいコミュニティ"),
      "ui_community_name": MessageLookupByLibrary.simpleMessage("名前"),
      "ui_community_address_hint":
          MessageLookupByLibrary.simpleMessage("アドレスは名前から作られます。"),
      "ui_community_address": MessageLookupByLibrary.simpleMessage("アドレス:"),
      "ui_community_new_detail": MessageLookupByLibrary.simpleMessage(
          "あなたがオーナーになります。画像、バナー、モデレーターは作成後にそのページから追加できます。"),
      "ui_community_settings_home": MessageLookupByLibrary.simpleMessage("ホーム"),
      "ui_community_in_home":
          MessageLookupByLibrary.simpleMessage("コミュニティの投稿をホームに表示"),
      "ui_community_in_home_detail": MessageLookupByLibrary.simpleMessage(
          "参加しているコミュニティの投稿はホームにも表示されます。オフにすると、ここコミュニティに残り、それぞれ新着がわかります。"),
      "ui_community_settings_list": MessageLookupByLibrary.simpleMessage("リスト"),
      "ui_community_counts": MessageLookupByLibrary.simpleMessage("新着投稿の件数"),
      "ui_community_counts_detail": MessageLookupByLibrary.simpleMessage(
          "最後に開いてから各コミュニティに何件の新着投稿があるかを表示します。"),
      "ui_community_settings_running":
          MessageLookupByLibrary.simpleMessage("運営しているコミュニティ"),
      "ui_community_running_none_detail": MessageLookupByLibrary.simpleMessage(
          "作成したコミュニティやモデレーターを務めるコミュニティがここに表示されます。"),
      "ui_community_role_owner": MessageLookupByLibrary.simpleMessage("オーナー"),
      "ui_community_role_moderator":
          MessageLookupByLibrary.simpleMessage("モデレーター"),
      "ui_community_filter_new": MessageLookupByLibrary.simpleMessage("新着投稿"),
      "ui_community_filter_running":
          MessageLookupByLibrary.simpleMessage("運営中"),
      "ui_community_settings_open":
          MessageLookupByLibrary.simpleMessage("コミュニティの設定"),
      "ui_community_discover": MessageLookupByLibrary.simpleMessage("見つける"),
      "ui_community_search_none":
          MessageLookupByLibrary.simpleMessage("一致するコミュニティはありません。"),
      "ui_community_new_none": MessageLookupByLibrary.simpleMessage("新着はありません"),
      "ui_community_new_none_detail":
          MessageLookupByLibrary.simpleMessage("どのコミュニティも前に見たときのままです。"),
      "ui_community_running_none":
          MessageLookupByLibrary.simpleMessage("運営しているコミュニティはまだありません"),
      "ui_community_discover_none":
          MessageLookupByLibrary.simpleMessage("参加できるコミュニティは残っていません"),
      "ui_community_discover_none_detail": MessageLookupByLibrary.simpleMessage(
          "Kyronのすべてのコミュニティに参加しています。新しく作りましょう。"),
      "ui_community_discover_search_detail":
          MessageLookupByLibrary.simpleMessage("別の言葉で試すか、その名前でコミュニティを作りましょう。"),
      "ui_community_write": MessageLookupByLibrary.simpleMessage("投稿する"),
      "ui_community_members": MessageLookupByLibrary.simpleMessage("メンバー:"),
      "ui_toast_posted": MessageLookupByLibrary.simpleMessage("投稿しました"),
      "ui_toast_view": MessageLookupByLibrary.simpleMessage("表示"),
      "ui_toast_open": MessageLookupByLibrary.simpleMessage("開く"),
      "ui_dm_online": MessageLookupByLibrary.simpleMessage("オンライン"),
      "ui_dm_show_online": MessageLookupByLibrary.simpleMessage("オンライン状態を表示"),
      "ui_dm_show_online_detail": MessageLookupByLibrary.simpleMessage(
          "メッセージ相手には、あなたがKyronを開いている間、緑の点が表示されます。オフにすると、あなたにも相手の緑の点が表示されなくなります。"),
      "ui_explore_search": MessageLookupByLibrary.simpleMessage("ユーザーと投稿を検索"),
      "ui_explore_communities":
          MessageLookupByLibrary.simpleMessage("参加できるコミュニティ"),
      "ui_explore_grid_empty":
          MessageLookupByLibrary.simpleMessage("まだ表示するものがありません"),
      "ui_explore_grid_empty_detail":
          MessageLookupByLibrary.simpleMessage("みんなが投稿した写真とクリップがここに表示されます。"),
      "ui_follow": MessageLookupByLibrary.simpleMessage("フォロー"),
      "ui_delete_account": MessageLookupByLibrary.simpleMessage("アカウントを削除"),
      "ui_delete_account_intro": MessageLookupByLibrary.simpleMessage(
          "Kyronアカウントが完全に削除されます。元に戻すことはできません。"),
      "ui_delete_account_posts":
          MessageLookupByLibrary.simpleMessage("プロフィール、投稿、返信、いいね、リポスト"),
      "ui_delete_account_messages": MessageLookupByLibrary.simpleMessage(
          "メッセージ（他の人に送ったものを含む）と、その中の写真やボイスメモ"),
      "ui_delete_account_people":
          MessageLookupByLibrary.simpleMessage("フォロワー、フォロー中のユーザー、設定"),
      "ui_delete_account_communities": MessageLookupByLibrary.simpleMessage(
          "あなたが作成したコミュニティは、最も長く在籍しているモデレーターまたはメンバーに引き継がれます。他に誰もいないコミュニティは閉鎖されます。"),
      "ui_delete_account_confirm_title":
          MessageLookupByLibrary.simpleMessage("アカウントを削除しますか？"),
      "ui_delete_account_confirm_detail":
          MessageLookupByLibrary.simpleMessage("削除したものは一切元に戻せません。"),
      "ui_delete_account_done":
          MessageLookupByLibrary.simpleMessage("アカウントを削除しました。"),
      "ui_dm_deleted_account":
          MessageLookupByLibrary.simpleMessage("削除されたアカウント"),
      "ui_dm_deleted_account_detail": MessageLookupByLibrary.simpleMessage(
          "このアカウントは削除されたため、ここにはメッセージを送信できなくなりました。"),
      "ui_login_google_hint": MessageLookupByLibrary.simpleMessage(
          "Googleで登録しましたか？代わりに「Googleでサインイン」を使ってください。"),
      "ar_lens_not_loaded":
          MessageLookupByLibrary.simpleMessage("そのレンズを読み込めませんでした。"),
      "ar_could_not_record":
          MessageLookupByLibrary.simpleMessage("動画を録画できませんでした。"),
      "ar_lens_left_out": MessageLookupByLibrary.simpleMessage(
          "この動画にレンズを追加できなかったため、撮影したままの状態で投稿されます。"),
      "ar_composer_full":
          MessageLookupByLibrary.simpleMessage("投稿に追加できる添付ファイルの上限に達しています。"),
      "ar_applying_lens": MessageLookupByLibrary.simpleMessage("レンズを追加しています…"),
      "ar_flash": MessageLookupByLibrary.simpleMessage("フラッシュ"),
      "ar_record_video": MessageLookupByLibrary.simpleMessage("動画を録画"),
      "ar_mode_photo": MessageLookupByLibrary.simpleMessage("写真"),
      "ar_mode_video": MessageLookupByLibrary.simpleMessage("動画"),
      "googleSignInCancelled":
          MessageLookupByLibrary.simpleMessage("Google でのログインがキャンセルされました。"),
      "analytics_gifts": MessageLookupByLibrary.simpleMessage("ギフト"),
      "analytics_no_gifts_yet":
          MessageLookupByLibrary.simpleMessage("この投稿にはまだ誰もギフトを贈っていません。"),
      "analytics_gift": MessageLookupByLibrary.simpleMessage("ギフト"),
      "analytics_gifts_label": MessageLookupByLibrary.simpleMessage("ギフト"),
      "analytics_coins": MessageLookupByLibrary.simpleMessage("コイン"),
      "analytics_sender": MessageLookupByLibrary.simpleMessage("送り主"),
      "analytics_senders": MessageLookupByLibrary.simpleMessage("送り主"),
      "analytics_test_coins":
          MessageLookupByLibrary.simpleMessage("テストコイン：まだ引き出せません。"),
      "ui_saved": MessageLookupByLibrary.simpleMessage("保存済み"),
      "ui_saved_tab_posts": MessageLookupByLibrary.simpleMessage("投稿"),
      "ui_saved_tab_comments": MessageLookupByLibrary.simpleMessage("コメント"),
      "ui_view_more_replies": MessageLookupByLibrary.simpleMessage("さらに返信を表示"),
      "ui_edited": MessageLookupByLibrary.simpleMessage("編集済み"),
      "ui_more": MessageLookupByLibrary.simpleMessage("その他"),
      "ui_following": MessageLookupByLibrary.simpleMessage("フォロー中"),
      "ui_sort_top": MessageLookupByLibrary.simpleMessage("トップ"),
      "ui_sort_recent": MessageLookupByLibrary.simpleMessage("新着"),
      "ui_sort_comments":
          MessageLookupByLibrary.simpleMessage("コメントの並べ替え：\$order"),
      "ui_notif_gift":
          MessageLookupByLibrary.simpleMessage("があなたの投稿にギフトを贈りました"),
      "ui_notif_gift_comment":
          MessageLookupByLibrary.simpleMessage("があなたのコメントに \$gift を贈りました"),
      "ui_notif_gift_named":
          MessageLookupByLibrary.simpleMessage("があなたの投稿に \$gift を贈りました"),
      "ui_gift_title": MessageLookupByLibrary.simpleMessage("ギフトを贈る"),
      "ui_edit_post": MessageLookupByLibrary.simpleMessage("投稿を編集"),
      "ui_edit_post_left":
          MessageLookupByLibrary.simpleMessage("あと \$n 分間編集できます"),
      "ui_save": MessageLookupByLibrary.simpleMessage("保存"),
      "ui_feed_tag_detail":
          MessageLookupByLibrary.simpleMessage("#\$tab にはまだ投稿がありません。"),
      "ui_gift_pick": MessageLookupByLibrary.simpleMessage("ギフトを選んでください"),
      "ui_gift_not_enough": MessageLookupByLibrary.simpleMessage("コインが足りません"),
      "ui_gift_test_notice":
          MessageLookupByLibrary.simpleMessage("テストコイン：購入できず、換金価値もありません。"),
      "ui_gift_refills_on":
          MessageLookupByLibrary.simpleMessage("\$date に補充されます。"),
      "ui_gift_one_coin": MessageLookupByLibrary.simpleMessage("1 コイン"),
      "ui_gift_coins": MessageLookupByLibrary.simpleMessage("\$count コイン"),
      "ui_gift_balance": MessageLookupByLibrary.simpleMessage("\$coins 持っています"),
      "ui_gift_send_named": MessageLookupByLibrary.simpleMessage("\$gift を贈る"),
      "ui_gift_sent_named":
          MessageLookupByLibrary.simpleMessage("\$gift を贈りました"),
      "ui_retry": MessageLookupByLibrary.simpleMessage("再試行"),
      "ui_edit_post_detail": MessageLookupByLibrary.simpleMessage("投稿後 15 分間"),
      "ui_post_edited": MessageLookupByLibrary.simpleMessage("編集しました"),
      "ui_could_not_load_saved_comments":
          MessageLookupByLibrary.simpleMessage("保存したコメントを読み込めませんでした"),
      "ui_no_saved_comments":
          MessageLookupByLibrary.simpleMessage("保存したコメントはありません"),
      "ui_no_saved_comments_detail": MessageLookupByLibrary.simpleMessage(
          "コメントの下にあるアーカイブアイコンをタップすると、ここに保存できます。保存した内容はあなたにしか見えません。"),
      "ui_replying_to": MessageLookupByLibrary.simpleMessage("\$name さんへの返信"),
      "ui_copy": MessageLookupByLibrary.simpleMessage("コピー"),
      "ui_search": MessageLookupByLibrary.simpleMessage("検索"),
      "ui_select_all": MessageLookupByLibrary.simpleMessage("すべて選択"),
      "ui_gifts_count": MessageLookupByLibrary.simpleMessage("ギフト \$count 件"),
      "ui_gifts_count_one": MessageLookupByLibrary.simpleMessage("ギフト 1 件"),
      "ui_feed_more_failed":
          MessageLookupByLibrary.simpleMessage("これ以上の投稿を読み込めませんでした。"),
      "ui_reminders": MessageLookupByLibrary.simpleMessage("リマインダー"),
      "ui_reminders_detail": MessageLookupByLibrary.simpleMessage(
          "しばらく離れていた間の新着と、コインが戻ったときにお知らせします。1日1回まで。"),
      "ui_gifts_title": MessageLookupByLibrary.simpleMessage("ギフト"),
      "ui_gifts_from_one": MessageLookupByLibrary.simpleMessage("1人から"),
      "ui_gifts_from_people":
          MessageLookupByLibrary.simpleMessage("\$count人から"),
      "ui_top_gifter": MessageLookupByLibrary.simpleMessage("トップギフター"),
      "ui_gifts_load_failed":
          MessageLookupByLibrary.simpleMessage("ギフトを贈った人を読み込めませんでした。"),
      "ui_whats_new": MessageLookupByLibrary.simpleMessage("新機能"),
      "ui_whats_new_version":
          MessageLookupByLibrary.simpleMessage("Kyron \$version"),
      "ui_got_it": MessageLookupByLibrary.simpleMessage("OK"),
      "ui_check_in_thanks":
          MessageLookupByLibrary.simpleMessage("ありがとうございます。すべて読んでいます。"),
      "ui_check_in_title":
          MessageLookupByLibrary.simpleMessage("Kyronの使い心地はいかがですか？"),
      "ui_check_in_detail":
          MessageLookupByLibrary.simpleMessage("テスト\$day日目です。タップひとつで十分です。"),
      "ui_check_in_hint":
          MessageLookupByLibrary.simpleMessage("直してほしいこと、追加してほしいことは？（任意）"),
      "ui_send": MessageLookupByLibrary.simpleMessage("送信"),
      "ui_not_now": MessageLookupByLibrary.simpleMessage("後で"),
      "ui_back_again_to_leave":
          MessageLookupByLibrary.simpleMessage("もう一度戻るを押すとKyronを終了します"),
      "ui_confirm_its_you_title": MessageLookupByLibrary.simpleMessage("ご本人確認"),
      "ui_confirm_its_you_password":
          MessageLookupByLibrary.simpleMessage("アカウントを削除するにはパスワードを入力してください。"),
      "ui_confirm_its_you_google": MessageLookupByLibrary.simpleMessage(
          "アカウントを削除するには Google でもう一度ログインしてください。"),
      "ui_confirm_its_you_failed":
          MessageLookupByLibrary.simpleMessage("うまくいきませんでした。確認してもう一度お試しください。"),
      "ui_browser_leave_title":
          MessageLookupByLibrary.simpleMessage("このページが別のアプリを開こうとしています"),
      "ui_browser_leave_detail":
          MessageLookupByLibrary.simpleMessage("{scheme} のリンクを開こうとしています。"),
      "ui_about_build": MessageLookupByLibrary.simpleMessage("ビルド"),
      "ui_about_cache_size":
          MessageLookupByLibrary.simpleMessage("キャッシュされた画像とファイル {size}"),
      "ui_about_freed": MessageLookupByLibrary.simpleMessage("{size} を解放しました"),
      "ui_about_measuring": MessageLookupByLibrary.simpleMessage("計測中…"),
      "ui_about_nothing_to_clear":
          MessageLookupByLibrary.simpleMessage("消去するものはありません"),
      "ui_about_storage": MessageLookupByLibrary.simpleMessage("ストレージ"),
      "ui_about_version":
          MessageLookupByLibrary.simpleMessage("バージョン {version}"),
      "ui_blocked_tab": MessageLookupByLibrary.simpleMessage("ブロック中"),
      "ui_composer_posting_as_you":
          MessageLookupByLibrary.simpleMessage("あなたとして投稿"),
      "ui_composer_uploads_failed": MessageLookupByLibrary.simpleMessage(
          "添付ファイルをアップロードできませんでした。タップして再試行するか、削除してください。"),
      "ui_email_change_failed": MessageLookupByLibrary.simpleMessage(
          "メールアドレスを変更できませんでした。もう一度お試しください。"),
      "ui_email_changes_after_link":
          MessageLookupByLibrary.simpleMessage("お送りするリンクを開くと、アドレスが変更されます。"),
      "ui_email_check_link":
          MessageLookupByLibrary.simpleMessage("{email} に届いた確認リンクを確認してください。"),
      "ui_email_enter":
          MessageLookupByLibrary.simpleMessage("メールアドレスを入力してください。"),
      "ui_email_invalid":
          MessageLookupByLibrary.simpleMessage("メールアドレスの形式ではないようです。"),
      "ui_email_same":
          MessageLookupByLibrary.simpleMessage("すでにあなたのメールアドレスです。"),
      "ui_feedback_bug_hint":
          MessageLookupByLibrary.simpleMessage("何をしたか、何を期待していたか、そして実際に何が起きたか。"),
      "ui_feedback_idea_example":
          MessageLookupByLibrary.simpleMessage("プロフィールに投稿を固定したい"),
      "ui_feedback_idea_hint":
          MessageLookupByLibrary.simpleMessage("どうしたいか、そしてそれで何ができるようになるか。"),
      "ui_feedback_idea_label":
          MessageLookupByLibrary.simpleMessage("あると助かること"),
      "ui_feedback_kind_bug": MessageLookupByLibrary.simpleMessage("問題"),
      "ui_feedback_kind_idea": MessageLookupByLibrary.simpleMessage("アイデア"),
      "ui_feedback_kind_question": MessageLookupByLibrary.simpleMessage("質問"),
      "ui_feedback_privacy": MessageLookupByLibrary.simpleMessage(
          "これを読むのは Kyron チームだけです。メールで返信できるようにアカウントと一緒に、また使用中のアプリのバージョンと一緒に送信されます。アカウントを削除すると、これも削除されます。"),
      "ui_feedback_question_example":
          MessageLookupByLibrary.simpleMessage("単語をミュートするには？"),
      "ui_feedback_question_hint":
          MessageLookupByLibrary.simpleMessage("何をしようとしていて、どこで困っているか。"),
      "ui_feedback_question_label":
          MessageLookupByLibrary.simpleMessage("あなたの質問"),
      "ui_feedback_unreachable": MessageLookupByLibrary.simpleMessage(
          "Kyron に接続できませんでした。接続を確認して、もう一度お試しください。まだ何も書かれていないので、失われるものはありません。"),
      "ui_log_clear": MessageLookupByLibrary.simpleMessage("消去"),
      "ui_log_empty_detail": MessageLookupByLibrary.simpleMessage(
          "失敗したリクエストやその他の注目すべき出来事がここに表示されます。"),
      "ui_muted_tab": MessageLookupByLibrary.simpleMessage("ミュート中"),
      "ui_muted_words_empty": MessageLookupByLibrary.simpleMessage(
          "上に単語かタグを追加してください。それを含む投稿はフィードに表示されなくなります。"),
      "ui_muted_words_intro": MessageLookupByLibrary.simpleMessage(
          "これらのいずれかを含む投稿はフィードに表示されません。大文字と小文字は区別されず、単語は長い単語の中でも一致するため、「spoiler」は「spoilers」にも一致します。"),
      "ui_nobody_blocked":
          MessageLookupByLibrary.simpleMessage("ブロックしている人はいません"),
      "ui_nobody_blocked_detail": MessageLookupByLibrary.simpleMessage(
          "ブロックすると、お互いが相手から見えなくなります。相手のプロフィールのメニューからブロックできます。"),
      "ui_nobody_muted": MessageLookupByLibrary.simpleMessage("ミュートしている人はいません"),
      "ui_nobody_muted_detail": MessageLookupByLibrary.simpleMessage(
          "アカウントをミュートすると、相手に知らせずにその投稿を非表示にします。プロフィールや投稿のメニューからミュートできます。"),
      "ui_password": MessageLookupByLibrary.simpleMessage("パスワード"),
      "ui_password_mismatch": MessageLookupByLibrary.simpleMessage("一致しません。"),
      "ui_password_other_devices": MessageLookupByLibrary.simpleMessage(
          "この端末ではログインしたままです。ほかの端末からはログアウトされます。"),
      "ui_password_too_short":
          MessageLookupByLibrary.simpleMessage("8 文字以上にしてください。"),
      "ui_password_update_failed":
          MessageLookupByLibrary.simpleMessage("パスワードを更新できませんでした。もう一度お試しください。"),
      "ui_password_updated":
          MessageLookupByLibrary.simpleMessage("パスワードを更新しました。"),
      "ui_profile_did_copied":
          MessageLookupByLibrary.simpleMessage("DID をコピーしました"),
      "ui_profile_empty_likes":
          MessageLookupByLibrary.simpleMessage("いいねした投稿は、あなただけのためにここに保存されます。"),
      "ui_profile_empty_media_mine":
          MessageLookupByLibrary.simpleMessage("まだ写真や動画を投稿していません。"),
      "ui_profile_empty_media_other":
          MessageLookupByLibrary.simpleMessage("{name} さんはまだ写真や動画を投稿していません。"),
      "ui_profile_empty_posts_mine":
          MessageLookupByLibrary.simpleMessage("投稿したものはすべてここに表示されます。"),
      "ui_profile_empty_posts_other":
          MessageLookupByLibrary.simpleMessage("{name} さんはまだ何も投稿していません。"),
      "ui_profile_load_failed_mine":
          MessageLookupByLibrary.simpleMessage("プロフィールを読み込めませんでした"),
      "ui_profile_load_failed_other":
          MessageLookupByLibrary.simpleMessage("@{handle} を読み込めませんでした"),
      "ui_pw_rule_length": MessageLookupByLibrary.simpleMessage("8 文字以上"),
      "ui_pw_rule_lower": MessageLookupByLibrary.simpleMessage("小文字 (a–z)"),
      "ui_pw_rule_number": MessageLookupByLibrary.simpleMessage("数字を 1 つ以上"),
      "ui_pw_rule_symbol": MessageLookupByLibrary.simpleMessage("記号 (!@#…)"),
      "ui_pw_rule_upper": MessageLookupByLibrary.simpleMessage("大文字 (A–Z)"),
      "ui_report_entries": MessageLookupByLibrary.simpleMessage(
          "最近の記録 {count} 件。送信する前に「概要 › システムログ」で確認してください。"),
      "ui_report_privacy": MessageLookupByLibrary.simpleMessage(
          "これを読むのは Kyron チームだけです。こちらから連絡できるよう、アカウントと一緒に送信されます。一緒に送られる内容を正確に確認したい場合は、先に「概要 › システムログ」でログを見てください。"),
      "ui_report_sent":
          MessageLookupByLibrary.simpleMessage("送信しました。ありがとうございます。"),
      "ui_report_sent_number": MessageLookupByLibrary.simpleMessage(
          "送信しました。ありがとうございます。報告番号は #{number} です。"),
      "ui_report_what_went_wrong":
          MessageLookupByLibrary.simpleMessage("何が起きましたか？"),
      "ui_settings_about_help":
          MessageLookupByLibrary.simpleMessage("バージョン、ポリシー、ステータス、システムログ"),
      "ui_settings_autoplay_help":
          MessageLookupByLibrary.simpleMessage("スクロール中に動画が自動再生されないようにする"),
      "ui_settings_did_help":
          MessageLookupByLibrary.simpleMessage("あなたの分散型識別子"),
      "ui_settings_moderation": MessageLookupByLibrary.simpleMessage("モデレーション"),
      "ui_settings_moderation_help":
          MessageLookupByLibrary.simpleMessage("審査待ちの報告と異議申し立て"),
      "ui_settings_muted_words_help":
          MessageLookupByLibrary.simpleMessage("これらを含む投稿をフィードに表示しない"),
      "ui_settings_not_signed_in":
          MessageLookupByLibrary.simpleMessage("ログインしていません"),
      "ui_settings_notifications_help":
          MessageLookupByLibrary.simpleMessage("通知の設定"),
      "ui_settings_privacy_safety":
          MessageLookupByLibrary.simpleMessage("プライバシーと安全"),
      "ui_settings_standing_help":
          MessageLookupByLibrary.simpleMessage("アカウントに関する決定と異議申し立て"),
      "ui_settings_text_size_help":
          MessageLookupByLibrary.simpleMessage("文字サイズを調整"),
      "ui_settings_your_account":
          MessageLookupByLibrary.simpleMessage("あなたのアカウント"),
      "ui_soon_lens_detail": MessageLookupByLibrary.simpleMessage(
          "AR レンズの撮影と公開はまだ開発中です。撮影したものはまだ保存されないため、カメラは閉じたままです。"),
      "ui_soon_lens_heading":
          MessageLookupByLibrary.simpleMessage("レンズはまだ準備中です"),
      "ui_soon_lens_title": MessageLookupByLibrary.simpleMessage("AR レンズ"),
      "ui_soon_live_detail": MessageLookupByLibrary.simpleMessage(
          "ライブ配信には、Kyron がまだ運用していないメディアサーバーが必要です。今配信を始めても、誰も参加できない部屋に入ることになります。音声投稿の録音はすでに使えます。"),
      "ui_soon_live_heading":
          MessageLookupByLibrary.simpleMessage("ライブ配信はまだ準備中です"),
      "ui_soon_live_title": MessageLookupByLibrary.simpleMessage("ライブ配信"),
      "ui_soon_poll_detail": MessageLookupByLibrary.simpleMessage(
          "投票には、選択肢を保存して票を数える場所が必要です。それがまだないため、今日投稿した投票はすべての回答を失ってしまいます。"),
      "ui_soon_poll_heading":
          MessageLookupByLibrary.simpleMessage("投票はまだ準備中です"),
      "ui_soon_poll_title": MessageLookupByLibrary.simpleMessage("投票"),
      "ui_soon_write_instead":
          MessageLookupByLibrary.simpleMessage("代わりにテキストを投稿"),
      "ui_status_check_again": MessageLookupByLibrary.simpleMessage("もう一度確認"),
      "ui_status_detail": MessageLookupByLibrary.simpleMessage("詳細"),
      "ui_status_mirror": MessageLookupByLibrary.simpleMessage("ミラーテーブル"),
      "ui_status_not_right":
          MessageLookupByLibrary.simpleMessage("Kyron は応答しましたが、何かがおかしいようです。"),
      "ui_status_round_trip": MessageLookupByLibrary.simpleMessage("往復時間"),
      "ui_support_ask": MessageLookupByLibrary.simpleMessage("質問する"),
      "ui_support_ask_detail":
          MessageLookupByLibrary.simpleMessage("アカウントについて、または機能の使い方"),
      "ui_support_by_email": MessageLookupByLibrary.simpleMessage("メールで"),
      "ui_support_crash_detail":
          MessageLookupByLibrary.simpleMessage("Kyron がクラッシュした場合：アプリのログも送信します"),
      "ui_support_in_app": MessageLookupByLibrary.simpleMessage("アプリ内"),
      "ui_support_intro": MessageLookupByLibrary.simpleMessage(
          "ここから Kyron チームに連絡できます。アカウントと一緒に非公開で届き、アカウントのメールアドレス宛てに返信します。"),
      "ui_support_no_mail": MessageLookupByLibrary.simpleMessage(
          "メールアプリが開きませんでした。{address} をコピーしました。"),
      "ui_support_privacy":
          MessageLookupByLibrary.simpleMessage("プライバシーとあなたのデータ"),
      "ui_support_report": MessageLookupByLibrary.simpleMessage("問題を報告"),
      "ui_support_report_detail":
          MessageLookupByLibrary.simpleMessage("何かが壊れている、または正しく動かない"),
      "ui_support_report_hint": MessageLookupByLibrary.simpleMessage(
          "投稿やアカウントを報告するには、そのメニューを使ってください。どれのことか正確にわかります。"),
      "ui_support_safety": MessageLookupByLibrary.simpleMessage("安全と不正行為"),
      "ui_support_status_detail":
          MessageLookupByLibrary.simpleMessage("Kyron が全員で使えないのか、あなただけなのか"),
      "ui_text_size_large": MessageLookupByLibrary.simpleMessage("大"),
      "ui_text_size_larger": MessageLookupByLibrary.simpleMessage("特大"),
      "ui_text_size_medium": MessageLookupByLibrary.simpleMessage("中"),
      "ui_text_size_preview":
          MessageLookupByLibrary.simpleMessage("Kyron は、読む価値のあることを言う場所です。"),
      "ui_text_size_small": MessageLookupByLibrary.simpleMessage("小"),
      "ui_theme_dark_detail": MessageLookupByLibrary.simpleMessage("常にダーク"),
      "ui_theme_dim": MessageLookupByLibrary.simpleMessage("ディム"),
      "ui_theme_dim_detail":
          MessageLookupByLibrary.simpleMessage("黒ではなく青みがかったグレーの、やわらかいダーク"),
      "ui_theme_light_detail": MessageLookupByLibrary.simpleMessage("常にライト"),
      "ui_theme_system_detail":
          MessageLookupByLibrary.simpleMessage("スマホのライト／ダーク設定に合わせる"),
      "ui_unblock": MessageLookupByLibrary.simpleMessage("ブロックを解除"),
      "ui_unmute": MessageLookupByLibrary.simpleMessage("ミュートを解除"),
      "ui_verify_about": MessageLookupByLibrary.simpleMessage("あなたについて"),
      "ui_verify_about_help":
          MessageLookupByLibrary.simpleMessage("審査担当者に知ってほしいことを、あなた自身の言葉で。"),
      "ui_verify_about_hint":
          MessageLookupByLibrary.simpleMessage("ここと自分のサイトで鳥について書いています。"),
      "ui_verify_add_link":
          MessageLookupByLibrary.simpleMessage("リンクをもう 1 つ追加"),
      "ui_verify_again":
          MessageLookupByLibrary.simpleMessage("{date} から再申請できます。"),
      "ui_verify_ask": MessageLookupByLibrary.simpleMessage("認証を申請"),
      "ui_verify_before": MessageLookupByLibrary.simpleMessage("申請の前に"),
      "ui_verify_cat_creator": MessageLookupByLibrary.simpleMessage("クリエイター"),
      "ui_verify_cat_journalist":
          MessageLookupByLibrary.simpleMessage("ジャーナリスト"),
      "ui_verify_cat_org": MessageLookupByLibrary.simpleMessage("組織またはブランド"),
      "ui_verify_cat_other": MessageLookupByLibrary.simpleMessage("その他"),
      "ui_verify_cat_public": MessageLookupByLibrary.simpleMessage("著名人"),
      "ui_verify_denied":
          MessageLookupByLibrary.simpleMessage("申請 {number} は承認されませんでした"),
      "ui_verify_done": MessageLookupByLibrary.simpleMessage("認証済みです"),
      "ui_verify_edit_profile":
          MessageLookupByLibrary.simpleMessage("プロフィールを編集"),
      "ui_verify_email_enter_code":
          MessageLookupByLibrary.simpleMessage("6 桁のコードを入力"),
      "ui_verify_email_resend_in":
          MessageLookupByLibrary.simpleMessage("{seconds} 秒後にコードを再送信"),
      "ui_verify_email_sent_to":
          MessageLookupByLibrary.simpleMessage("{email} に送信しました"),
      "ui_verify_email_verify": MessageLookupByLibrary.simpleMessage("確認"),
      "ui_verify_hero": MessageLookupByLibrary.simpleMessage("Kyron で認証を受けよう"),
      "ui_verify_hero_1": MessageLookupByLibrary.simpleMessage("Kyron で"),
      "ui_verify_hero_2": MessageLookupByLibrary.simpleMessage("認証を"),
      "ui_verify_hero_3": MessageLookupByLibrary.simpleMessage("受けよう。"),
      "ui_verify_intro": MessageLookupByLibrary.simpleMessage(
          "このバッジは、Kyron チームの誰かがこのアカウントが本人であることを確認したことを示します。表示回数が増えることはなく、販売もしていません。"),
      "ui_verify_keeps": MessageLookupByLibrary.simpleMessage(
          "名前が変わらない限りバッジは残ります。名前を変えると、新しい名前が確認されるまでバッジは外れます。"),
      "ui_verify_link_first": MessageLookupByLibrary.simpleMessage("確認できる場所"),
      "ui_verify_link_more": MessageLookupByLibrary.simpleMessage("別のリンク"),
      "ui_verify_links_help": MessageLookupByLibrary.simpleMessage(
          "この Kyron アカウントがあなたのものだとわかるサイトや別のプロフィール：そこに Kyron の名前か、プロフィールへのリンクを載せてください。Kyron が身分証明書を求めることはありません。"),
      "ui_verify_load_failed":
          MessageLookupByLibrary.simpleMessage("状況を読み込めませんでした"),
      "ui_verify_need_ticks":
          MessageLookupByLibrary.simpleMessage("申請するには、上のすべてにチェックが必要です。"),
      "ui_verify_req_age":
          MessageLookupByLibrary.simpleMessage("作成から {days} 日以上のアカウント"),
      "ui_verify_req_bio":
          MessageLookupByLibrary.simpleMessage("あなたが誰かがわかる自己紹介"),
      "ui_verify_req_name":
          MessageLookupByLibrary.simpleMessage("プロフィールにあなたの名前"),
      "ui_verify_req_photo": MessageLookupByLibrary.simpleMessage("プロフィール写真"),
      "ui_verify_req_standing":
          MessageLookupByLibrary.simpleMessage("過去 {days} 日間に記録がないこと"),
      "ui_verify_sent":
          MessageLookupByLibrary.simpleMessage("送信しました。担当者が確認します。"),
      "ui_verify_since": MessageLookupByLibrary.simpleMessage("{date} から。"),
      "ui_verify_step_ask": MessageLookupByLibrary.simpleMessage("申請"),
      "ui_verify_step_ask_detail":
          MessageLookupByLibrary.simpleMessage("あなたについてと、\nそれを証明するリンク"),
      "ui_verify_step_badge": MessageLookupByLibrary.simpleMessage("バッジ"),
      "ui_verify_step_badge_detail":
          MessageLookupByLibrary.simpleMessage("あなたの名前の横に、\nどこでも表示"),
      "ui_verify_step_check": MessageLookupByLibrary.simpleMessage("人が\n確認"),
      "ui_verify_step_check_detail":
          MessageLookupByLibrary.simpleMessage("チームの誰かが\nリンクをたどります"),
      "ui_verify_title": MessageLookupByLibrary.simpleMessage("認証"),
      "ui_verify_waiting":
          MessageLookupByLibrary.simpleMessage("申請 {number} は担当者が確認中です"),
      "ui_verify_waiting_detail": MessageLookupByLibrary.simpleMessage(
          "{date} に {category} として送信しました。決定したら通知が届きます。"),
      "ui_verify_withdraw": MessageLookupByLibrary.simpleMessage("申請を取り下げる"),
      "ui_verify_withdrawn":
          MessageLookupByLibrary.simpleMessage("申請を取り下げました。"),
      "ui_voice_finish_failed":
          MessageLookupByLibrary.simpleMessage("録音を完了できませんでした：{error}"),
      "ui_voice_limit": MessageLookupByLibrary.simpleMessage("最長 10 分。"),
      "ui_voice_listening": MessageLookupByLibrary.simpleMessage("聞き取り中…"),
      "ui_voice_no_mic": MessageLookupByLibrary.simpleMessage(
          "録音するには Kyron にマイクの使用を許可する必要があります。端末の設定から許可できます。"),
      "ui_voice_start_failed":
          MessageLookupByLibrary.simpleMessage("録音を開始できませんでした：{error}"),
      "ui_2fa_title": MessageLookupByLibrary.simpleMessage("2段階サインイン"),
      "ui_2fa_help": MessageLookupByLibrary.simpleMessage("スタッフツール用の認証コード"),
      "ui_2fa_intro": MessageLookupByLibrary.simpleMessage(
          "スタッフツールでは、サインインに加えて認証アプリのコードも求められます。盗まれたパスワードだけでは使えないようにするためです。"),
      "ui_2fa_on": MessageLookupByLibrary.simpleMessage("2段階サインインはオンです。"),
      "ui_2fa_remove": MessageLookupByLibrary.simpleMessage("削除"),
      "ui_2fa_set_up": MessageLookupByLibrary.simpleMessage("設定する"),
      "ui_2fa_scan": MessageLookupByLibrary.simpleMessage(
          "認証アプリでこれをスキャンするか、下のキーを入力してください。できれば2つのアプリに追加してください。唯一のアプリを失うと、サポートに削除を依頼する必要があります。"),
      "ui_2fa_key": MessageLookupByLibrary.simpleMessage("セットアップキー"),
      "ui_2fa_copied": MessageLookupByLibrary.simpleMessage("セットアップキーをコピーしました"),
      "ui_2fa_confirm": MessageLookupByLibrary.simpleMessage("確認"),
      "ui_2fa_failed":
          MessageLookupByLibrary.simpleMessage("設定を開始できませんでした。もう一度お試しください。"),
      "ui_2fa_wrong": MessageLookupByLibrary.simpleMessage(
          "そのコードは使えませんでした。スマートフォンの時刻を確認して、もう一度お試しください。"),
      "ui_2fa_code": MessageLookupByLibrary.simpleMessage("6桁のコード"),
      "ui_2fa_enter":
          MessageLookupByLibrary.simpleMessage("認証アプリのコードを入力してください"),
      "ui_2fa_verify": MessageLookupByLibrary.simpleMessage("確認"),
      "ui_password_breached": MessageLookupByLibrary.simpleMessage(
          "このパスワードはデータ漏えいで見つかっているため、攻撃者が最初に試すものの一つです。別のパスワードを選んでください。"),
      "ui_wallet_title": MessageLookupByLibrary.simpleMessage("ウォレット"),
      "ui_wallet_spendable": MessageLookupByLibrary.simpleMessage("使用できるコイン"),
      "ui_wallet_received": MessageLookupByLibrary.simpleMessage("ギフトによる総収益"),
      "ui_wallet_qualifying":
          MessageLookupByLibrary.simpleMessage("対象ギフトによる収益（支払い審査前）"),
      "ui_wallet_available_earnings":
          MessageLookupByLibrary.simpleMessage("支払い保留と予約を差し引いた後の利用可能額"),
    };

final messageLookup = MessageLookup();
