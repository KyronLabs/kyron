import 'package:intl/message_lookup_by_library.dart';

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ko';

  Map<String, dynamic> get messages => _notInlinedMessages(_notInlinedMessages);
}

Map<String, dynamic> _notInlinedMessages(_) => <String, dynamic>{
      "about": MessageLookupByLibrary.simpleMessage("정보"),
      "addAnAnswer": MessageLookupByLibrary.simpleMessage("답변 추가"),
      "agreeAndContinue": MessageLookupByLibrary.simpleMessage("동의하고 계속"),
      "answerNumber": (Object a0) => "답변 ${a0}",
      "arLens": MessageLookupByLibrary.simpleMessage("AR 렌즈"),
      "attachSystemLog": MessageLookupByLibrary.simpleMessage("시스템 로그 첨부"),
      "aWordPhraseOrTag":
          MessageLookupByLibrary.simpleMessage("단어, 문구 또는 #tag"),
      "block": MessageLookupByLibrary.simpleMessage("차단"),
      "blockAuthor": (Object a0) => "${a0} 차단하시겠어요?",
      "buildDetailsCopied":
          MessageLookupByLibrary.simpleMessage("빌드 정보가 복사되었습니다"),
      "bullet": MessageLookupByLibrary.simpleMessage("•"),
      "cancel": MessageLookupByLibrary.simpleMessage("취소"),
      "change": MessageLookupByLibrary.simpleMessage("변경"),
      "changeEmail": MessageLookupByLibrary.simpleMessage("이메일 변경"),
      "checkKyronReachable": MessageLookupByLibrary.simpleMessage(
        "Kyron에 연결 가능한지 확인",
      ),
      "checkEmailConfirm": MessageLookupByLibrary.simpleMessage(
        "계정을 확인하려면 이메일을 확인하세요.",
      ),
      "closeCommunity": (Object a0) => "${a0}을(를) 닫으시겠어요?",
      "closeIt": MessageLookupByLibrary.simpleMessage("닫기"),
      "closeThisCommunity": MessageLookupByLibrary.simpleMessage("이 커뮤니티 닫기"),
      "confirmPassword": MessageLookupByLibrary.simpleMessage("비밀번호 확인"),
      "contactSupport": MessageLookupByLibrary.simpleMessage("지원팀에 문의"),
      "continueWithEmail": MessageLookupByLibrary.simpleMessage("이메일로 계속하기"),
      "copy": MessageLookupByLibrary.simpleMessage("복사"),
      "copyReportInstead": MessageLookupByLibrary.simpleMessage("대신 보고서 복사"),
      "couldNotOpenGoogleSignIn": (Object a0) =>
          "Google 로그인 창을 열 수 없습니다. ${a0}",
      "couldNotSignOut": (Object a0) => "로그아웃할 수 없습니다: ${a0}",
      "couldNotTakePicture":
          MessageLookupByLibrary.simpleMessage("사진을 찍을 수 없습니다."),
      "country_helper":
          MessageLookupByLibrary.simpleMessage("프로필과 게시물 아래에 표시됩니다."),
      "country_no_match":
          MessageLookupByLibrary.simpleMessage("“{query}”와(과) 일치하는 국가가 없습니다."),
      "country_none": MessageLookupByLibrary.simpleMessage("국가 표시 안 함"),
      "country_search": MessageLookupByLibrary.simpleMessage("국가 검색"),
      "country_shown": MessageLookupByLibrary.simpleMessage(
          "프로필과 게시물 아래에 표시됩니다. 다른 사람의 게시물을 보면 회원님의 국가가 그 사람의 인사이트에 집계되며, 5명 이상의 그룹으로만 집계되고 이름은 절대 표시되지 않습니다."),
      "country_suggested": MessageLookupByLibrary.simpleMessage("휴대폰 설정 기준"),
      "create": MessageLookupByLibrary.simpleMessage("만들기"),
      "createAccount": MessageLookupByLibrary.simpleMessage("계정 생성"),
      "createYourAccount": MessageLookupByLibrary.simpleMessage("계정을 생성하세요"),
      "createYourProfile": MessageLookupByLibrary.simpleMessage("프로필을 만드세요"),
      "delete": MessageLookupByLibrary.simpleMessage("삭제"),
      "deleteThisComment":
          MessageLookupByLibrary.simpleMessage("이 댓글을 삭제하시겠어요?"),
      "deleteThisPost": MessageLookupByLibrary.simpleMessage("이 게시물을 삭제하시겠어요?"),
      "describeAttachment":
          MessageLookupByLibrary.simpleMessage("이 첨부파일을 설명하세요"),
      "description": MessageLookupByLibrary.simpleMessage("설명"),
      "didCopied": MessageLookupByLibrary.simpleMessage("DID가 클립보드에 복사되었습니다"),
      "done": MessageLookupByLibrary.simpleMessage("완료"),
      "drafts": MessageLookupByLibrary.simpleMessage("초안"),
      "editProfile": MessageLookupByLibrary.simpleMessage("프로필 편집"),
      "emailNotifications": MessageLookupByLibrary.simpleMessage("이메일 알림"),
      "faceTrackingUnavailable": MessageLookupByLibrary.simpleMessage(
        "이 기기에서는 얼굴 추적을 사용할 수 없습니다.",
      ),
      "follow_author": MessageLookupByLibrary.simpleMessage("{name}님 팔로우"),
      "followers": MessageLookupByLibrary.simpleMessage("팔로워"),
      "following": MessageLookupByLibrary.simpleMessage("팔로잉"),
      "forgotPassword": MessageLookupByLibrary.simpleMessage("비밀번호를 잊으셨나요?"),
      "guidesAndAnswers": MessageLookupByLibrary.simpleMessage(
        "자주 묻는 질문에 대한 가이드와 답변",
      ),
      "handle": MessageLookupByLibrary.simpleMessage("핸들"),
      "helpCentre": MessageLookupByLibrary.simpleMessage("도움말 센터"),
      "helpAndSupport": MessageLookupByLibrary.simpleMessage("도움말 및 지원"),
      "inOneLine": MessageLookupByLibrary.simpleMessage("한 줄로"),
      "ins_account": MessageLookupByLibrary.simpleMessage("내 계정"),
      "ins_act_community": MessageLookupByLibrary.simpleMessage("커뮤니티 열기"),
      "ins_act_post": MessageLookupByLibrary.simpleMessage("게시물 쓰기"),
      "ins_act_post_open": MessageLookupByLibrary.simpleMessage("게시물 보기"),
      "ins_act_profile": MessageLookupByLibrary.simpleMessage("프로필 수정"),
      "ins_active": MessageLookupByLibrary.simpleMessage("활동하는 시간"),
      "ins_active_note": MessageLookupByLibrary.simpleMessage("내 시간대 기준입니다."),
      "ins_ages": MessageLookupByLibrary.simpleMessage("나이"),
      "ins_ages_note":
          MessageLookupByLibrary.simpleMessage("생일을 입력한, 도달한 {known}명 기준입니다."),
      "ins_chart": MessageLookupByLibrary.simpleMessage("일별 도달한 사람"),
      "ins_communities": MessageLookupByLibrary.simpleMessage("속한 커뮤니티"),
      "ins_countries": MessageLookupByLibrary.simpleMessage("국가"),
      "ins_countries_note": MessageLookupByLibrary.simpleMessage(
          "프로필에 국가를 설정한, 도달한 {known}명 기준입니다."),
      "ins_days": MessageLookupByLibrary.simpleMessage("최근 {days}일"),
      "ins_failed": MessageLookupByLibrary.simpleMessage("인사이트를 불러오지 못했습니다"),
      "ins_followers": MessageLookupByLibrary.simpleMessage("팔로워"),
      "ins_group_small":
          MessageLookupByLibrary.simpleMessage("보여 줄 만큼 큰 그룹이 아직 없습니다."),
      "ins_grow": MessageLookupByLibrary.simpleMessage("성장하는 방법"),
      "ins_interests": MessageLookupByLibrary.simpleMessage("팔로우하는 주제"),
      "ins_likes": MessageLookupByLibrary.simpleMessage("좋아요"),
      "ins_new": MessageLookupByLibrary.simpleMessage("새로움"),
      "ins_new_followers": MessageLookupByLibrary.simpleMessage("새 팔로워"),
      "ins_no_posts_reached": MessageLookupByLibrary.simpleMessage(
          "이 기간에 내 게시물은 아무에게도 도달하지 않았습니다."),
      "ins_non_followers":
          MessageLookupByLibrary.simpleMessage("나를 팔로우하지 않는 사람"),
      "ins_not_collected_city": MessageLookupByLibrary.simpleMessage(
          "국가는 사람들이 프로필에서 직접 선택한 것입니다. Kyron은 누구의 도시나 성별도 수집하지 않으므로 이에 대해 보여 줄 내용이 없습니다."),
      "ins_opens": MessageLookupByLibrary.simpleMessage("열람"),
      "ins_post_line": MessageLookupByLibrary.simpleMessage(
          "{reach}명 도달 · 좋아요 {likes} · 답글 {replies}"),
      "ins_reach": MessageLookupByLibrary.simpleMessage("도달한 사람"),
      "ins_reach_note": MessageLookupByLibrary.simpleMessage(
          "한 사람은 한 번만 셉니다. 내 게시물이 처음으로 보였거나 처음 열어 본 사람입니다. 새 팔로워는 지금도 팔로우 중인 사람이며, 팔로우 취소는 세지 않습니다."),
      "ins_replies": MessageLookupByLibrary.simpleMessage("답글"),
      "ins_reposts": MessageLookupByLibrary.simpleMessage("리포스트"),
      "ins_saves": MessageLookupByLibrary.simpleMessage("저장"),
      "ins_small": MessageLookupByLibrary.simpleMessage(
          "이 기간에 {floor}명이 내 게시물을 보면 오디언스가 어떤 사람인지 보여 드립니다. 그보다 적으면 특정한 사람을 가리킬 수 있습니다."),
      "ins_small_title":
          MessageLookupByLibrary.simpleMessage("아직 사람이 충분하지 않아요"),
      "ins_sum_mostly_followers": MessageLookupByLibrary.simpleMessage(
          "그중 {pct}%는 이미 나를 팔로우합니다. 내 게시물은 주로 나를 아는 사람에게 도달합니다."),
      "ins_sum_mostly_strangers": MessageLookupByLibrary.simpleMessage(
          "그중 {pct}%는 아직 나를 팔로우하지 않습니다. 내 게시물이 발견되고 있어요."),
      "ins_sum_reach_down_pct": MessageLookupByLibrary.simpleMessage(
          "{reach}명에게 도달했습니다. 이전 기간보다 {pct}% 적습니다."),
      "ins_sum_reach_first": MessageLookupByLibrary.simpleMessage(
          "최근 {days}일 동안 {reach}명에게 도달했습니다."),
      "ins_sum_reach_flat": MessageLookupByLibrary.simpleMessage(
          "{reach}명에게 도달했습니다. 이전 기간과 비슷합니다."),
      "ins_sum_reach_none": MessageLookupByLibrary.simpleMessage(
          "최근 {days}일 동안 새로 내 게시물을 본 사람이 없습니다."),
      "ins_sum_reach_up_pct": MessageLookupByLibrary.simpleMessage(
          "{reach}명에게 도달했습니다. 이전 기간보다 {pct}% 많습니다."),
      "ins_sum_reach_up_times": MessageLookupByLibrary.simpleMessage(
          "{reach}명에게 도달했습니다. 이전 기간의 {times}×입니다."),
      "ins_sum_top_interest": MessageLookupByLibrary.simpleMessage(
          "다른 어떤 주제보다 {name}을(를) 팔로우하는 사람이 많습니다."),
      "ins_tab_audience": MessageLookupByLibrary.simpleMessage("오디언스"),
      "ins_tab_overview": MessageLookupByLibrary.simpleMessage("개요"),
      "ins_tip_add_avatar": MessageLookupByLibrary.simpleMessage(
          "내 게시물을 발견한 사람은 팔로우하기 전에 프로필을 봅니다. 얼굴이나 로고가 있으면 그곳에 누군가 있다는 걸 알 수 있어요."),
      "ins_tip_add_avatar_t": MessageLookupByLibrary.simpleMessage("프로필 사진 추가"),
      "ins_tip_add_bio": MessageLookupByLibrary.simpleMessage(
          "무엇에 대해 게시하는지 한 줄로 알려 주세요. 처음 보는 사람이 팔로우하면 무엇을 얻는지 알 수 있습니다."),
      "ins_tip_add_bio_t": MessageLookupByLibrary.simpleMessage("소개 작성"),
      "ins_tip_add_topics": MessageLookupByLibrary.simpleMessage(
          "{total}개 게시물 중 {without}개에 주제가 없었습니다. 주제를 붙이면 그 주제 피드와 주제를 팔로우하는 사람들 앞에 게시물이 나갑니다."),
      "ins_tip_add_topics_t":
          MessageLookupByLibrary.simpleMessage("게시물에 주제 추가"),
      "ins_tip_answer_comments": MessageLookupByLibrary.simpleMessage(
          "{received}명이 내 게시물에 답글을 달았고, 나는 {answered}개에 답했습니다. 글을 남길 만큼 관심이 있는 사람들이에요. 답하면 독자가 단골이 됩니다."),
      "ins_tip_answer_comments_t":
          MessageLookupByLibrary.simpleMessage("답글에 답하기"),
      "ins_tip_best_time": MessageLookupByLibrary.simpleMessage(
          "내 오디언스는 {when}에 가장 활발합니다. 그 직전에 올린 게시물은 맞아 줄 사람이 있습니다."),
      "ins_tip_best_time_t":
          MessageLookupByLibrary.simpleMessage("사람들이 있을 때 게시하기"),
      "ins_tip_convert_strangers": MessageLookupByLibrary.simpleMessage(
          "나를 팔로우하지 않는 {reached}명이 내 게시물을 봤고, {gained}명이 팔로우했습니다. 소개와 최신 게시물에서 나에게 무엇을 기대할 수 있는지 알려 주세요."),
      "ins_tip_convert_strangers_t":
          MessageLookupByLibrary.simpleMessage("독자를 팔로워로"),
      "ins_tip_more_like_top": MessageLookupByLibrary.simpleMessage(
          "한 게시물이 평소 다른 게시물보다 {times}× 많은 사람에게 도달했습니다. 무엇이 달랐는지 살펴보고 그걸 더 해 보세요."),
      "ins_tip_more_like_top_t":
          MessageLookupByLibrary.simpleMessage("잘된 것을 더 하기"),
      "ins_tip_post_in_community": MessageLookupByLibrary.simpleMessage(
          "내 게시물을 보는 사람 중 다수가 {name}에 있습니다. 그곳에 게시하면 나머지 멤버에게도 보입니다."),
      "ins_tip_post_in_community_t":
          MessageLookupByLibrary.simpleMessage("{name}에 게시하기"),
      "ins_tip_post_more": MessageLookupByLibrary.simpleMessage(
          "{days}일 동안 {posts}번 게시했습니다. 게시물마다 발견될 기회가 하나 더 생기고, 꾸준한 리듬은 팔로워의 피드에 나를 남겨 둡니다."),
      "ins_tip_post_more_t": MessageLookupByLibrary.simpleMessage("더 자주 게시하기"),
      "ins_tip_post_something": MessageLookupByLibrary.simpleMessage(
          "최근 {days}일 동안 게시하지 않았습니다. 게시물이 없으면 아무에게도 도달하지 않습니다."),
      "ins_tip_post_something_t":
          MessageLookupByLibrary.simpleMessage("무언가 게시하세요"),
      "ins_title": MessageLookupByLibrary.simpleMessage("인사이트"),
      "ins_top_posts": MessageLookupByLibrary.simpleMessage("인기 게시물"),
      "ins_vs_before": MessageLookupByLibrary.simpleMessage("이전 {days}일과 비교"),
      "itDisappearsForBoth":
          MessageLookupByLibrary.simpleMessage("둘 모두에게서 사라집니다."),
      "itWillBeRemoved": MessageLookupByLibrary.simpleMessage("스레드에서 삭제됩니다."),
      "keepEditing": MessageLookupByLibrary.simpleMessage("계속 편집"),
      "kyron": MessageLookupByLibrary.simpleMessage("Kyron"),
      "lagosDesign": MessageLookupByLibrary.simpleMessage("Lagos Design"),
      "leave": MessageLookupByLibrary.simpleMessage("나가기"),
      "leaveCommunity": (Object a0) => "${a0}에서 나가시겠어요?",
      "letBackIn": MessageLookupByLibrary.simpleMessage("다시 들어오게 허용"),
      "loadMore": MessageLookupByLibrary.simpleMessage("더 불러오기"),
      "logCleared": MessageLookupByLibrary.simpleMessage("로그가 지워졌습니다"),
      "logCopied": MessageLookupByLibrary.simpleMessage("로그가 복사되었습니다"),
      "logIn": MessageLookupByLibrary.simpleMessage("로그인"),
      "logOut": MessageLookupByLibrary.simpleMessage("로그아웃"),
      "logOutQuestion": MessageLookupByLibrary.simpleMessage("로그아웃하시겠어요?"),
      "message": MessageLookupByLibrary.simpleMessage("메시지"),
      "mute": MessageLookupByLibrary.simpleMessage("음소거"),
      "mutedAndBlocked": MessageLookupByLibrary.simpleMessage("음소거 및 차단됨"),
      "mutedWordsAndTags": MessageLookupByLibrary.simpleMessage("음소거된 단어 및 태그"),
      "name": MessageLookupByLibrary.simpleMessage("이름"),
      "nameScreen": MessageLookupByLibrary.simpleMessage("<name> 화면"),
      "newEmailAddress": MessageLookupByLibrary.simpleMessage("새 이메일 주소"),
      "newPassword": MessageLookupByLibrary.simpleMessage("새 비밀번호"),
      "ui_note_read_more": MessageLookupByLibrary.simpleMessage("더 읽기"),
      "ui_post_note": MessageLookupByLibrary.simpleMessage("노트"),
      "ui_post_note_title": MessageLookupByLibrary.simpleMessage("제목(선택 사항)"),
      "ui_post_note_body": MessageLookupByLibrary.simpleMessage("글을 작성하세요…"),
      "newPost": MessageLookupByLibrary.simpleMessage("새 게시물"),
      "nothingToCopy": MessageLookupByLibrary.simpleMessage("복사할 내용이 없습니다"),
      "notifications": MessageLookupByLibrary.simpleMessage("알림"),
      "notNow": MessageLookupByLibrary.simpleMessage("나중에"),
      "notSentTapRetry": MessageLookupByLibrary.simpleMessage(
        "전송되지 않았습니다. 다시 시도하려면 탭하세요.",
      ),
      "openInBrowser": MessageLookupByLibrary.simpleMessage("브라우저에서 열기"),
      "pageNotFound": MessageLookupByLibrary.simpleMessage("페이지를 찾을 수 없습니다"),
      "pickYourInterests": MessageLookupByLibrary.simpleMessage("관심사를 선택하세요"),
      "post": MessageLookupByLibrary.simpleMessage("게시"),
      "postAnalytics": MessageLookupByLibrary.simpleMessage("게시물 통계"),
      "postInCommunity": (Object a0) => "${a0}에 게시",
      "postTextCopied":
          MessageLookupByLibrary.simpleMessage("게시물 텍스트가 복사되었습니다"),
      "profileUpdated": MessageLookupByLibrary.simpleMessage("프로필이 업데이트되었습니다"),
      "profile_country": MessageLookupByLibrary.simpleMessage("국가"),
      "pushNotifications": MessageLookupByLibrary.simpleMessage("푸시 알림"),
      "quote": MessageLookupByLibrary.simpleMessage("인용"),
      "quotePost": MessageLookupByLibrary.simpleMessage("게시물 인용"),
      "reachAPerson": MessageLookupByLibrary.simpleMessage("사람에게 연락하기"),
      "remove": MessageLookupByLibrary.simpleMessage("제거"),
      "removeMember": (Object a0) => "${a0}을(를) 제거하시겠어요?",
      "removeConversation":
          MessageLookupByLibrary.simpleMessage("이 대화를 삭제하시겠어요?"),
      "removeMessage": MessageLookupByLibrary.simpleMessage("이 메시지를 삭제하시겠어요?"),
      "repliesFollowsMentions": MessageLookupByLibrary.simpleMessage(
        "답글, 팔로우 및 멘션",
      ),
      "reply": MessageLookupByLibrary.simpleMessage("답글"),
      "report": MessageLookupByLibrary.simpleMessage("신고"),
      "reportCopied": MessageLookupByLibrary.simpleMessage(
        "신고가 복사되었습니다. 지원팀에 보낼 이메일에 붙여넣으세요.",
      ),
      "reportSent": MessageLookupByLibrary.simpleMessage("신고가 전송되었습니다"),
      "repost": MessageLookupByLibrary.simpleMessage("다시 게시"),
      "reset": MessageLookupByLibrary.simpleMessage("재설정"),
      "resetPassword": MessageLookupByLibrary.simpleMessage("비밀번호 재설정"),
      "retry": MessageLookupByLibrary.simpleMessage("다시 시도"),
      "save": MessageLookupByLibrary.simpleMessage("저장"),
      "saveDraft": MessageLookupByLibrary.simpleMessage("초안 저장"),
      "saySomething": (Object a0) => "${a0}에 메시지를 남겨보세요",
      "searchByNameOrHandle": MessageLookupByLibrary.simpleMessage(
        "이름 또는 사용자명으로 검색",
      ),
      "searchCommunities": MessageLookupByLibrary.simpleMessage("커뮤니티 검색"),
      "searchGIFs": MessageLookupByLibrary.simpleMessage("GIF 검색"),
      "searchLanguages": MessageLookupByLibrary.simpleMessage("언어 검색"),
      "searchTrendingTags": MessageLookupByLibrary.simpleMessage("인기 태그 검색"),
      "securityAlerts": MessageLookupByLibrary.simpleMessage("보안 경고 및 계정 변경사항"),
      "sendConfirmation": MessageLookupByLibrary.simpleMessage("확인 전송"),
      "sendErrorReport": MessageLookupByLibrary.simpleMessage("오류 보고서 전송"),
      "sendFeedback": MessageLookupByLibrary.simpleMessage("피드백 보내기"),
      "sendReport": MessageLookupByLibrary.simpleMessage("보고서 전송"),
      "sendToSupport": MessageLookupByLibrary.simpleMessage("지원팀에 보내기"),
      "serviceStatus": MessageLookupByLibrary.simpleMessage("서비스 상태"),
      "shareAppLog": MessageLookupByLibrary.simpleMessage("앱 로그를 지원팀과 공유"),
      "signedInAs": MessageLookupByLibrary.simpleMessage("로그인된 사용자:"),
      "signInToKyron": MessageLookupByLibrary.simpleMessage("Kyron에 로그인"),
      "signupFailed": (Object a0) => "가입 실패: ${a0}",
      "stay": MessageLookupByLibrary.simpleMessage("머물기"),
      "systemLog": MessageLookupByLibrary.simpleMessage("시스템 로그"),
      "tellMissingBroken": MessageLookupByLibrary.simpleMessage(
        "빠졌거나 고장난 부분을 알려주세요",
      ),
      "theComposerNoPostButton": MessageLookupByLibrary.simpleMessage(
        "작성기에는 '게시' 버튼이 없습니다",
      ),
      "translate": MessageLookupByLibrary.simpleMessage("번역"),
      "tryAgain": MessageLookupByLibrary.simpleMessage("다시 시도"),
      "ui_appeal_hint":
          MessageLookupByLibrary.simpleMessage("사람들에게 경고하려고 사기 내용을 인용한 것입니다."),
      "ui_appeal_intro": MessageLookupByLibrary.simpleMessage(
          "결정이 잘못되었다고 생각하는 이유를 적어 주세요. 게시물의 의도, 팀이 놓쳤을 수 있는 부분, 규칙이 맞지 않는 이유 등. 결정한 사람이 아닌 다른 사람이 읽습니다."),
      "ui_appeal_label": MessageLookupByLibrary.simpleMessage("이의 제기 내용"),
      "ui_appeal_rules": MessageLookupByLibrary.simpleMessage(
          "\$count자 이상 작성하세요. 각 결정에는 한 번만 이의를 제기할 수 있습니다."),
      "ui_appeal_send": MessageLookupByLibrary.simpleMessage("이의 제기 보내기"),
      "ui_appeal_sent": MessageLookupByLibrary.simpleMessage(
          "이의 제기를 보냈습니다. 결정되면 알림을 보내 드립니다."),
      "ui_appeal_title":
          MessageLookupByLibrary.simpleMessage("사건 \$number 이의 제기"),
      "ui_cchat_about": MessageLookupByLibrary.simpleMessage("용도 (선택 사항)"),
      "ui_cchat_announcements":
          MessageLookupByLibrary.simpleMessage("운영자만 쓸 수 있음"),
      "ui_cchat_announcements_detail": MessageLookupByLibrary.simpleMessage(
          "공지용입니다. 커뮤니티의 모든 사람은 계속 읽고 반응할 수 있습니다."),
      "ui_cchat_attach": MessageLookupByLibrary.simpleMessage("사진 또는 투표 추가"),
      "ui_cchat_attach_gallery":
          MessageLookupByLibrary.simpleMessage("사진 및 동영상"),
      "ui_cchat_close": MessageLookupByLibrary.simpleMessage("채팅 닫기"),
      "ui_cchat_close_detail": MessageLookupByLibrary.simpleMessage(
          "아무도 이 채팅을 읽거나 쓸 수 없게 됩니다. 되돌릴 수 없습니다."),
      "ui_cchat_close_title":
          MessageLookupByLibrary.simpleMessage("이 채팅을 닫을까요?"),
      "ui_cchat_copied": MessageLookupByLibrary.simpleMessage("복사됨"),
      "ui_cchat_delete_other": MessageLookupByLibrary.simpleMessage(
          "메시지가 모두에게서 삭제됩니다. Kyron은 검토를 위해 사본을 보관합니다."),
      "ui_cchat_delete_own":
          MessageLookupByLibrary.simpleMessage("메시지가 채팅의 모두에게서 삭제됩니다."),
      "ui_cchat_edit": MessageLookupByLibrary.simpleMessage("채팅 편집"),
      "ui_cchat_edit_message": MessageLookupByLibrary.simpleMessage("수정"),
      "ui_cchat_edited": MessageLookupByLibrary.simpleMessage("수정됨"),
      "ui_cchat_editing": MessageLookupByLibrary.simpleMessage("메시지 수정 중"),
      "ui_cchat_failed":
          MessageLookupByLibrary.simpleMessage("이 채팅을 열 수 없습니다."),
      "ui_cchat_heading": MessageLookupByLibrary.simpleMessage("채팅"),
      "ui_cchat_join": MessageLookupByLibrary.simpleMessage("채팅 참여"),
      "ui_cchat_join_community":
          MessageLookupByLibrary.simpleMessage("커뮤니티에 가입하면 채팅을 보고 참여할 수 있습니다."),
      "ui_cchat_joined": MessageLookupByLibrary.simpleMessage("\$count명 참여"),
      "ui_cchat_leave": MessageLookupByLibrary.simpleMessage("채팅 나가기"),
      "ui_cchat_leave_detail":
          MessageLookupByLibrary.simpleMessage("커뮤니티에 있는 동안에는 계속 읽을 수 있습니다."),
      "ui_cchat_moderators_only":
          MessageLookupByLibrary.simpleMessage("여기에는 소유자와 운영자만 쓸 수 있습니다."),
      "ui_cchat_mute": MessageLookupByLibrary.simpleMessage("알림 끄기"),
      "ui_cchat_mute_detail": MessageLookupByLibrary.simpleMessage(
          "이 채팅의 알림을 받지 않으며 메시지 수에도 포함되지 않습니다."),
      "ui_cchat_name": MessageLookupByLibrary.simpleMessage("채팅 이름"),
      "ui_cchat_new": MessageLookupByLibrary.simpleMessage("새 채팅"),
      "ui_cchat_none": MessageLookupByLibrary.simpleMessage("아직 채팅이 없습니다."),
      "ui_cchat_none_mod": MessageLookupByLibrary.simpleMessage(
          "아직 채팅이 없습니다. 커뮤니티를 위해 하나 열어 보세요."),
      "ui_cchat_not_encrypted": MessageLookupByLibrary.simpleMessage(
          "커뮤니티 채팅은 종단간 암호화되지 않습니다. 커뮤니티 운영자와 Kyron이 읽을 수 있습니다."),
      "ui_cchat_pin": MessageLookupByLibrary.simpleMessage("맨 위에 고정"),
      "ui_cchat_poll_add": MessageLookupByLibrary.simpleMessage("답변 추가"),
      "ui_cchat_poll_close": MessageLookupByLibrary.simpleMessage("투표 종료"),
      "ui_cchat_poll_closed": MessageLookupByLibrary.simpleMessage("종료됨"),
      "ui_cchat_poll_detail": MessageLookupByLibrary.simpleMessage(
          "모두가 각 답변을 몇 명이 골랐는지 볼 수 있지만, 누가 골랐는지는 볼 수 없습니다."),
      "ui_cchat_poll_multiple":
          MessageLookupByLibrary.simpleMessage("여러 개 선택 허용"),
      "ui_cchat_poll_new": MessageLookupByLibrary.simpleMessage("새 투표"),
      "ui_cchat_poll_one": MessageLookupByLibrary.simpleMessage("하나를 선택하세요"),
      "ui_cchat_poll_option": MessageLookupByLibrary.simpleMessage("답변 \$n"),
      "ui_cchat_poll_preview":
          MessageLookupByLibrary.simpleMessage("투표: \$question"),
      "ui_cchat_poll_question": MessageLookupByLibrary.simpleMessage("질문"),
      "ui_cchat_poll_repeated":
          MessageLookupByLibrary.simpleMessage("한 투표에 같은 답변은 한 번만 넣을 수 있습니다."),
      "ui_cchat_poll_several":
          MessageLookupByLibrary.simpleMessage("하나 이상 선택하세요"),
      "ui_cchat_poll_voters":
          MessageLookupByLibrary.simpleMessage("\$count명 응답"),
      "ui_cchat_search": MessageLookupByLibrary.simpleMessage("이 채팅에서 검색"),
      "ui_cchat_search_hint": MessageLookupByLibrary.simpleMessage("이 채팅에서 검색"),
      "ui_cchat_search_none":
          MessageLookupByLibrary.simpleMessage("찾은 항목이 없습니다."),
      "ui_cchat_shut":
          MessageLookupByLibrary.simpleMessage("이 채팅을 더 이상 볼 수 없습니다."),
      "ui_cchat_slow": MessageLookupByLibrary.simpleMessage("슬로 모드"),
      "ui_cchat_slow_detail": MessageLookupByLibrary.simpleMessage(
          "메시지 사이에 기다려야 하는 시간입니다. 운영자에게는 적용되지 않습니다."),
      "ui_cchat_slow_hour": MessageLookupByLibrary.simpleMessage("1시간"),
      "ui_cchat_slow_minutes": MessageLookupByLibrary.simpleMessage("\$n분"),
      "ui_cchat_slow_mode":
          MessageLookupByLibrary.simpleMessage("슬로 모드: \$seconds초마다 메시지 1개"),
      "ui_cchat_slow_off": MessageLookupByLibrary.simpleMessage("끄기"),
      "ui_cchat_slow_seconds": MessageLookupByLibrary.simpleMessage("\$n초"),
      "ui_cchat_spectator": MessageLookupByLibrary.simpleMessage(
          "관전자로서 읽고 반응할 수 있습니다. 쓰려면 참여하세요."),
      "ui_cchat_too_far":
          MessageLookupByLibrary.simpleMessage("너무 오래된 메시지라 표시할 수 없습니다."),
      "ui_cchat_too_large": MessageLookupByLibrary.simpleMessage(
          "선택한 항목 중 너무 커서 보낼 수 없는 것이 있어 제외했습니다."),
      "ui_cchat_unmute": MessageLookupByLibrary.simpleMessage("알림 켜기"),
      "ui_cchat_unpin": MessageLookupByLibrary.simpleMessage("고정 해제"),
      "ui_cchat_voice": MessageLookupByLibrary.simpleMessage("음성 메시지 녹음"),
      "ui_cchat_you": MessageLookupByLibrary.simpleMessage("나"),
      "ui_community_posts": MessageLookupByLibrary.simpleMessage("게시물:"),
      "ui_dm_groups": MessageLookupByLibrary.simpleMessage("그룹"),
      "ui_dm_groups_none": MessageLookupByLibrary.simpleMessage("그룹이 없습니다"),
      "ui_dm_groups_none_detail": MessageLookupByLibrary.simpleMessage(
          "참여 중인 그룹과 가입한 커뮤니티 채팅이 여기에 표시됩니다."),
      "ui_dm_pin_limit": MessageLookupByLibrary.simpleMessage(
          "채팅은 최대 \$count개까지 고정할 수 있습니다. 먼저 하나를 고정 해제하세요."),
      "ui_dm_pinned": MessageLookupByLibrary.simpleMessage("고정됨"),
      "ui_drawer_liked": MessageLookupByLibrary.simpleMessage("좋아요"),
      "ui_drawer_saved": MessageLookupByLibrary.simpleMessage("저장됨"),
      "ui_feed_signal_fading": MessageLookupByLibrary.simpleMessage("약해지는 중"),
      "ui_feed_signal_less": MessageLookupByLibrary.simpleMessage("관심 없음"),
      "ui_feed_signal_more":
          MessageLookupByLibrary.simpleMessage("이런 게시물 더 보기"),
      "ui_feed_signal_removed": MessageLookupByLibrary.simpleMessage("삭제됨"),
      "ui_feed_signals": MessageLookupByLibrary.simpleMessage("내 피드 신호"),
      "ui_feed_signals_empty": MessageLookupByLibrary.simpleMessage(
          "게시물에서 이런 게시물 더 보기나 관심 없음을 누르면 여기에 표시됩니다."),
      "ui_feed_signals_empty_title":
          MessageLookupByLibrary.simpleMessage("아직 아무것도 없어요"),
      "ui_feed_signals_help":
          MessageLookupByLibrary.simpleMessage("더 보기와 관심 없음이 피드에 알려 주는 내용"),
      "ui_feed_signals_intro": MessageLookupByLibrary.simpleMessage(
          "홈과 탐색을, 주로 각 게시물의 주제에 따라 만들어 갑니다. 각 신호는 매달 절반으로 약해지고 6개월이 지나면 더 이상 반영되지 않습니다. 지금 멈추려면 삭제하세요."),
      "ui_group_add": MessageLookupByLibrary.simpleMessage("사람 추가"),
      "ui_group_add_action": MessageLookupByLibrary.simpleMessage("추가"),
      "ui_group_add_name": MessageLookupByLibrary.simpleMessage("그룹 이름 추가"),
      "ui_group_dismiss": MessageLookupByLibrary.simpleMessage("거절"),
      "ui_group_e2ee": MessageLookupByLibrary.simpleMessage(
          "이 그룹의 메시지는 다른 모든 대화처럼 종단간 암호화됩니다."),
      "ui_group_event_added":
          MessageLookupByLibrary.simpleMessage("\$actor 님이 \$users 님을 추가했습니다"),
      "ui_group_event_admin": MessageLookupByLibrary.simpleMessage(
          "\$actor 님이 \$users 님을 관리자로 지정했습니다"),
      "ui_group_event_created":
          MessageLookupByLibrary.simpleMessage("\$actor 님이 그룹을 만들었습니다"),
      "ui_group_event_join_member": MessageLookupByLibrary.simpleMessage(
          "\$actor 님이 새 사람이 멤버로 참여하도록 설정했습니다"),
      "ui_group_event_join_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor 님이 새 사람이 관전자로 참여하도록 설정했습니다"),
      "ui_group_event_left":
          MessageLookupByLibrary.simpleMessage("\$actor 님이 나갔습니다"),
      "ui_group_event_member": MessageLookupByLibrary.simpleMessage(
          "\$actor 님이 \$users 님을 멤버로 지정했습니다"),
      "ui_group_event_owner": MessageLookupByLibrary.simpleMessage(
          "\$actor 님이 \$users 님을 소유자로 지정했습니다"),
      "ui_group_event_removed":
          MessageLookupByLibrary.simpleMessage("\$actor 님이 \$users 님을 내보냈습니다"),
      "ui_group_event_renamed": MessageLookupByLibrary.simpleMessage(
          "\$actor 님이 그룹 이름을 \$title(으)로 변경했습니다"),
      "ui_group_event_spectator": MessageLookupByLibrary.simpleMessage(
          "\$actor 님이 \$users 님을 관전자로 지정했습니다"),
      "ui_group_full":
          MessageLookupByLibrary.simpleMessage("그룹 인원은 최대 \$count명입니다."),
      "ui_group_hand_raised":
          MessageLookupByLibrary.simpleMessage("손을 들었습니다. 관리자에게 알렸습니다."),
      "ui_group_hands":
          MessageLookupByLibrary.simpleMessage("\$count명이 글쓰기 요청 중"),
      "ui_group_hands_heading":
          MessageLookupByLibrary.simpleMessage("글쓰기 요청 중"),
      "ui_group_join_spectators":
          MessageLookupByLibrary.simpleMessage("나중에 추가된 사람은 관전자로 참여합니다"),
      "ui_group_leave": MessageLookupByLibrary.simpleMessage("그룹 나가기"),
      "ui_group_leave_detail": MessageLookupByLibrary.simpleMessage(
          "목록에서 사라지고 이후의 대화는 볼 수 없습니다. 누군가 다시 추가해야 합니다."),
      "ui_group_leave_title":
          MessageLookupByLibrary.simpleMessage("이 그룹에서 나갈까요?"),
      "ui_group_let_write": MessageLookupByLibrary.simpleMessage("글쓰기 허용"),
      "ui_group_lower_hand": MessageLookupByLibrary.simpleMessage("손 내리기"),
      "ui_group_make_admin": MessageLookupByLibrary.simpleMessage("관리자로 지정"),
      "ui_group_make_owner": MessageLookupByLibrary.simpleMessage("소유자로 지정"),
      "ui_group_make_spectator":
          MessageLookupByLibrary.simpleMessage("관전자로 지정"),
      "ui_group_member_count":
          MessageLookupByLibrary.simpleMessage("멤버 \$count명"),
      "ui_group_members": MessageLookupByLibrary.simpleMessage("멤버"),
      "ui_group_name": MessageLookupByLibrary.simpleMessage("그룹 이름"),
      "ui_group_name_first":
          MessageLookupByLibrary.simpleMessage("먼저 그룹 이름을 정하세요."),
      "ui_group_new": MessageLookupByLibrary.simpleMessage("그룹 채팅 만들기"),
      "ui_group_owner_detail":
          MessageLookupByLibrary.simpleMessage("소유자는 한 명입니다. 회원님은 관리자로 남습니다."),
      "ui_group_owner_title":
          MessageLookupByLibrary.simpleMessage("\$name 님을 소유자로 지정할까요?"),
      "ui_group_raise_hand": MessageLookupByLibrary.simpleMessage("손 들기"),
      "ui_group_remove": MessageLookupByLibrary.simpleMessage("그룹에서 내보내기"),
      "ui_group_remove_admin": MessageLookupByLibrary.simpleMessage("관리자에서 해제"),
      "ui_group_removed":
          MessageLookupByLibrary.simpleMessage("더 이상 이 그룹의 멤버가 아닙니다."),
      "ui_group_rename": MessageLookupByLibrary.simpleMessage("이름 변경"),
      "ui_group_role_admin": MessageLookupByLibrary.simpleMessage("관리자"),
      "ui_group_role_member": MessageLookupByLibrary.simpleMessage("멤버"),
      "ui_group_role_spectator": MessageLookupByLibrary.simpleMessage("관전자"),
      "ui_group_spectator_note":
          MessageLookupByLibrary.simpleMessage("관전자로서 여기에서 읽고 반응할 수 있습니다."),
      "ui_group_spectators_detail": MessageLookupByLibrary.simpleMessage(
          "관전자는 읽고 반응할 수 있으며, 손을 들어 글쓰기를 요청할 수 있습니다."),
      "ui_group_suggested": MessageLookupByLibrary.simpleMessage("추천"),
      "ui_group_view_profile": MessageLookupByLibrary.simpleMessage("프로필 보기"),
      "ui_group_you": MessageLookupByLibrary.simpleMessage("나"),
      "ui_group_you_spectate": MessageLookupByLibrary.simpleMessage("관전자입니다"),
      "ui_language_detail": MessageLookupByLibrary.simpleMessage("언어 선택"),
      "ui_notif_account_update":
          MessageLookupByLibrary.simpleMessage("계정이 업데이트되었습니다"),
      "ui_notif_appeal_accepted": MessageLookupByLibrary.simpleMessage(
          "사건 \$number에 대한 이의 제기가 받아들여졌습니다"),
      "ui_notif_appeal_upheld": MessageLookupByLibrary.simpleMessage(
          "사건 \$number에 대한 이의 제기를 다시 검토했으며, 결정은 유지됩니다"),
      "ui_notif_banned": MessageLookupByLibrary.simpleMessage("계정이 영구 정지되었습니다"),
      "ui_notif_case":
          MessageLookupByLibrary.simpleMessage("사건 \$number · \$rule"),
      "ui_notif_followed":
          MessageLookupByLibrary.simpleMessage("님이 회원님을 팔로우했습니다"),
      "ui_notif_liked":
          MessageLookupByLibrary.simpleMessage("님이 회원님의 게시물을 좋아합니다"),
      "ui_notif_mentioned":
          MessageLookupByLibrary.simpleMessage("님이 회원님을 언급했습니다"),
      "ui_notif_no_mentions":
          MessageLookupByLibrary.simpleMessage("아직 언급이 없습니다"),
      "ui_notif_no_mentions_detail": MessageLookupByLibrary.simpleMessage(
          "누군가 게시물이나 답글에 회원님의 @사용자 이름을 쓰면 여기에 표시됩니다."),
      "ui_notif_older": MessageLookupByLibrary.simpleMessage("이전"),
      "ui_notif_removed_message":
          MessageLookupByLibrary.simpleMessage("커뮤니티 채팅의 메시지가 삭제되었습니다"),
      "ui_notif_removed_other":
          MessageLookupByLibrary.simpleMessage("게시한 콘텐츠가 삭제되었습니다"),
      "ui_notif_removed_post":
          MessageLookupByLibrary.simpleMessage("게시물이 삭제되었습니다"),
      "ui_notif_removed_reply":
          MessageLookupByLibrary.simpleMessage("답글이 삭제되었습니다"),
      "ui_notif_replied":
          MessageLookupByLibrary.simpleMessage("님이 회원님의 게시물에 답글을 남겼습니다"),
      "ui_notif_report_actioned": MessageLookupByLibrary.simpleMessage(
          "신고하신 내용에 대해 조치를 취했습니다. 알려 주셔서 감사합니다."),
      "ui_notif_report_dismissed": MessageLookupByLibrary.simpleMessage(
          "신고하신 내용을 검토했지만 규칙 위반을 발견하지 못했습니다."),
      "ui_notif_reported_for":
          MessageLookupByLibrary.simpleMessage("신고 사유: \$reason"),
      "ui_notif_reposted":
          MessageLookupByLibrary.simpleMessage("님이 회원님의 게시물을 리포스트했습니다"),
      "ui_notif_reversed":
          MessageLookupByLibrary.simpleMessage("사건 \$number의 결정을 취소했습니다"),
      "ui_notif_suspended":
          MessageLookupByLibrary.simpleMessage("계정이 일시 정지되었습니다"),
      "ui_notif_suspended_until":
          MessageLookupByLibrary.simpleMessage("계정이 \$date까지 일시 정지되었습니다"),
      "ui_notif_tab_all": MessageLookupByLibrary.simpleMessage("전체"),
      "ui_notif_tab_follows": MessageLookupByLibrary.simpleMessage("팔로우"),
      "ui_notif_tab_likes": MessageLookupByLibrary.simpleMessage("좋아요"),
      "ui_notif_tab_mentions": MessageLookupByLibrary.simpleMessage("언급"),
      "ui_notif_tab_replies": MessageLookupByLibrary.simpleMessage("답글"),
      "ui_notif_this_week": MessageLookupByLibrary.simpleMessage("이번 주"),
      "ui_notif_today": MessageLookupByLibrary.simpleMessage("오늘"),
      "ui_notif_warned": MessageLookupByLibrary.simpleMessage("계정에 경고가 있습니다"),
      "ui_notif_yesterday": MessageLookupByLibrary.simpleMessage("어제"),
      "ui_once_already": MessageLookupByLibrary.simpleMessage("이미 열어 본 항목입니다."),
      "ui_once_expired": MessageLookupByLibrary.simpleMessage("만료됨"),
      "ui_once_failed": MessageLookupByLibrary.simpleMessage("열 수 없습니다."),
      "ui_once_hint":
          MessageLookupByLibrary.simpleMessage("한 번 열리고 나면 Kyron에서 삭제됩니다."),
      "ui_once_label": MessageLookupByLibrary.simpleMessage("한 번 보기"),
      "ui_once_opened": MessageLookupByLibrary.simpleMessage("열람함"),
      "ui_once_opened_by":
          MessageLookupByLibrary.simpleMessage("\$total명 중 \$count명 열람"),
      "ui_once_own":
          MessageLookupByLibrary.simpleMessage("보낸 상대만 한 번 열 수 있습니다."),
      "ui_once_send": MessageLookupByLibrary.simpleMessage("한 번 보기로 보내기"),
      "ui_once_tap": MessageLookupByLibrary.simpleMessage("탭하여 보기"),
      "ui_report_add":
          MessageLookupByLibrary.simpleMessage("덧붙일 내용이 있나요? (선택)"),
      "ui_report_follow_up": MessageLookupByLibrary.simpleMessage(
          "팀이 결정하면 알림을 받게 되며, 내 신고에서 진행 상황을 확인할 수 있습니다."),
      "ui_report_mute_block": MessageLookupByLibrary.simpleMessage(
          "이 사람을 더 이상 보고 싶지 않다면 같은 메뉴에서 뮤트하거나 차단할 수 있습니다."),
      "ui_report_once": MessageLookupByLibrary.simpleMessage(
          "같은 내용을 두 번 신고해도 비중이 커지지 않습니다. 신고는 한 사람당 하나만 보관합니다."),
      "ui_report_private": MessageLookupByLibrary.simpleMessage(
          "신고 내용은 상대방에게 공유되지 않습니다. 신고한 내용의 사본을 보관하므로 삭제되더라도 검토할 수 있습니다."),
      "ui_report_received": MessageLookupByLibrary.simpleMessage(
          "신고가 접수되어 검토를 기다리고 있습니다. 누가 신고했는지는 상대방에게 알리지 않습니다."),
      "ui_report_see_reports": MessageLookupByLibrary.simpleMessage("내 신고 보기"),
      "ui_report_tell_us":
          MessageLookupByLibrary.simpleMessage("무엇이 문제인지 알려 주세요"),
      "ui_report_thanks": MessageLookupByLibrary.simpleMessage("알려 주셔서 감사합니다"),
      "ui_report_what_account":
          MessageLookupByLibrary.simpleMessage("\$name의 문제는 무엇인가요?"),
      "ui_report_what_message":
          MessageLookupByLibrary.simpleMessage("이 메시지의 문제는 무엇인가요?"),
      "ui_report_what_post":
          MessageLookupByLibrary.simpleMessage("이 게시물의 문제는 무엇인가요?"),
      "ui_report_what_reply":
          MessageLookupByLibrary.simpleMessage("이 답글의 문제는 무엇인가요?"),
      "ui_reports_a_message":
          MessageLookupByLibrary.simpleMessage("커뮤니티 채팅 메시지"),
      "ui_reports_a_post": MessageLookupByLibrary.simpleMessage("게시물"),
      "ui_reports_a_reply": MessageLookupByLibrary.simpleMessage("답글"),
      "ui_reports_actioned": MessageLookupByLibrary.simpleMessage("조치됨"),
      "ui_reports_an_account": MessageLookupByLibrary.simpleMessage("계정"),
      "ui_reports_decided_on":
          MessageLookupByLibrary.simpleMessage("\$date 결정"),
      "ui_reports_dismissed": MessageLookupByLibrary.simpleMessage("규칙 위반 없음"),
      "ui_reports_failed":
          MessageLookupByLibrary.simpleMessage("신고 내역을 불러올 수 없습니다"),
      "ui_reports_intro": MessageLookupByLibrary.simpleMessage(
          "지난 90일 동안 신고한 내용과 그 결과입니다. 팀이 결정하면 알림을 받습니다. 신고 대상자에게는 누가 신고했는지 절대 알리지 않습니다."),
      "ui_reports_none": MessageLookupByLibrary.simpleMessage("신고 내역 없음"),
      "ui_reports_none_detail": MessageLookupByLibrary.simpleMessage(
          "게시물, 답글, 메시지 또는 계정을 신고하면 그 결과와 함께 여기에 표시됩니다."),
      "ui_reports_pending": MessageLookupByLibrary.simpleMessage("검토 중"),
      "ui_reports_sent_on": MessageLookupByLibrary.simpleMessage("\$date 신고"),
      "ui_reports_settings_help":
          MessageLookupByLibrary.simpleMessage("신고한 내용과 그 결과"),
      "ui_reports_title": MessageLookupByLibrary.simpleMessage("내 신고"),
      "ui_rule_child_safety": MessageLookupByLibrary.simpleMessage("아동 안전"),
      "ui_rule_detail_child_safety": MessageLookupByLibrary.simpleMessage(
          "미성년자를 위험에 빠뜨리거나 성적으로 대상화하는 모든 것."),
      "ui_rule_detail_harassment":
          MessageLookupByLibrary.simpleMessage("특정인을 겨냥한 괴롭힘, 위협 또는 원치 않는 연락."),
      "ui_rule_detail_hate":
          MessageLookupByLibrary.simpleMessage("사람의 정체성을 이유로 한 공격."),
      "ui_rule_detail_illegal_goods":
          MessageLookupByLibrary.simpleMessage("불법적인 것의 판매나 홍보."),
      "ui_rule_detail_impersonation":
          MessageLookupByLibrary.simpleMessage("다른 사람을 사칭하는 행위."),
      "ui_rule_detail_intellectual_property":
          MessageLookupByLibrary.simpleMessage("내 작품이나 상표를 허락 없이 사용함."),
      "ui_rule_detail_misinformation":
          MessageLookupByLibrary.simpleMessage("건강, 선거, 사건에 관한 오해의 소지가 있는 주장."),
      "ui_rule_detail_self_harm":
          MessageLookupByLibrary.simpleMessage("자해를 조장하거나 묘사하는 행위."),
      "ui_rule_detail_sexual_content":
          MessageLookupByLibrary.simpleMessage("경고 없이 표시되는 성적인 콘텐츠."),
      "ui_rule_detail_something_else":
          MessageLookupByLibrary.simpleMessage("해당 사항 없음. 무엇이 문제인지 알려 주세요."),
      "ui_rule_detail_spam":
          MessageLookupByLibrary.simpleMessage("반복적이거나 오해의 소지가 있거나 원치 않는 홍보."),
      "ui_rule_detail_violence":
          MessageLookupByLibrary.simpleMessage("폭력을 위협하거나 미화하거나 선동하는 행위."),
      "ui_rule_harassment": MessageLookupByLibrary.simpleMessage("괴롭힘 또는 따돌림"),
      "ui_rule_hate": MessageLookupByLibrary.simpleMessage("혐오 발언"),
      "ui_rule_illegal_goods":
          MessageLookupByLibrary.simpleMessage("불법 상품 또는 서비스"),
      "ui_rule_impersonation": MessageLookupByLibrary.simpleMessage("사칭"),
      "ui_rule_intellectual_property":
          MessageLookupByLibrary.simpleMessage("지식 재산권"),
      "ui_rule_misinformation": MessageLookupByLibrary.simpleMessage("허위 정보"),
      "ui_rule_self_harm": MessageLookupByLibrary.simpleMessage("자살 또는 자해"),
      "ui_rule_sexual_content": MessageLookupByLibrary.simpleMessage("성인 콘텐츠"),
      "ui_rule_something_else": MessageLookupByLibrary.simpleMessage("기타"),
      "ui_rule_spam": MessageLookupByLibrary.simpleMessage("스팸"),
      "ui_rule_violence": MessageLookupByLibrary.simpleMessage("폭력 또는 위협"),
      "ui_share_quote": MessageLookupByLibrary.simpleMessage("인용"),
      "ui_share_send_message": MessageLookupByLibrary.simpleMessage("메시지로 보내기"),
      "ui_share_send_message_detail":
          MessageLookupByLibrary.simpleMessage("Kyron 사용자에게"),
      "ui_standing_about": MessageLookupByLibrary.simpleMessage("관련 내용"),
      "ui_standing_account_banned":
          MessageLookupByLibrary.simpleMessage("계정이 영구 정지되었습니다"),
      "ui_standing_answer":
          MessageLookupByLibrary.simpleMessage("답변 (\$date):"),
      "ui_standing_appeal": MessageLookupByLibrary.simpleMessage("이의 제기"),
      "ui_standing_appeal_button":
          MessageLookupByLibrary.simpleMessage("이 결정에 이의 제기"),
      "ui_standing_appeal_closed": MessageLookupByLibrary.simpleMessage(
          "이 결정에는 더 이상 이의를 제기할 수 없습니다. 문제가 있다면 지원팀에 문의하세요."),
      "ui_standing_appeal_open":
          MessageLookupByLibrary.simpleMessage("이의 제기 검토 중"),
      "ui_standing_appeal_overturned":
          MessageLookupByLibrary.simpleMessage("이의 제기가 받아들여짐"),
      "ui_standing_appeal_pending": MessageLookupByLibrary.simpleMessage(
          "팀의 다른 사람이 다시 검토하고 있습니다. 결정되면 알림을 보내 드립니다."),
      "ui_standing_appeal_until": MessageLookupByLibrary.simpleMessage(
          "실수라고 생각되면 \$date까지 다시 검토를 요청할 수 있습니다. 팀의 다른 사람이 결정합니다."),
      "ui_standing_appeal_upheld":
          MessageLookupByLibrary.simpleMessage("이의 제기 결과: 결정 유지"),
      "ui_standing_ban_case": MessageLookupByLibrary.simpleMessage(
          "사건 \$number. 규칙: \$rule. 팀의 설명:"),
      "ui_standing_ban_note": MessageLookupByLibrary.simpleMessage(
          "계정을 삭제해도 정지는 풀리지 않습니다. 같은 이메일 주소로 만든 새 계정도 정지된 상태로 시작합니다."),
      "ui_standing_banned": MessageLookupByLibrary.simpleMessage("영구 정지"),
      "ui_standing_banned_detail": MessageLookupByLibrary.simpleMessage(
          "이 페이지, 이의 제기, 지원, 계정 삭제만 사용할 수 있습니다."),
      "ui_standing_can_appeal":
          MessageLookupByLibrary.simpleMessage("이의 제기 가능"),
      "ui_standing_case": MessageLookupByLibrary.simpleMessage("사건 \$number"),
      "ui_standing_decided":
          MessageLookupByLibrary.simpleMessage("결정일: \$date"),
      "ui_standing_decisions":
          MessageLookupByLibrary.simpleMessage("내 계정에 대한 결정"),
      "ui_standing_delete_account":
          MessageLookupByLibrary.simpleMessage("계정 삭제"),
      "ui_standing_details": MessageLookupByLibrary.simpleMessage("자세히 보기"),
      "ui_standing_details_appeal":
          MessageLookupByLibrary.simpleMessage("자세히 보고 이의 제기"),
      "ui_standing_ends": MessageLookupByLibrary.simpleMessage("종료일: \$date"),
      "ui_standing_good": MessageLookupByLibrary.simpleMessage("계정 상태가 양호합니다"),
      "ui_standing_good_detail":
          MessageLookupByLibrary.simpleMessage("제한 사항이 없습니다."),
      "ui_standing_load_failed":
          MessageLookupByLibrary.simpleMessage("계정 상태를 불러오지 못했습니다"),
      "ui_standing_message_removed":
          MessageLookupByLibrary.simpleMessage("메시지 삭제됨"),
      "ui_standing_nothing_decided": MessageLookupByLibrary.simpleMessage(
          "내 계정에 대해 결정된 사항이 없습니다. 팀이 내 콘텐츠를 삭제하거나 계정을 제한하면 사유와 함께 여기에 표시되며, 이의를 제기할 수 있습니다."),
      "ui_standing_nothing_to_appeal": MessageLookupByLibrary.simpleMessage(
          "이의를 제기할 내용이 없습니다: 결정이 취소되었습니다."),
      "ui_standing_post_removed":
          MessageLookupByLibrary.simpleMessage("게시물 삭제됨"),
      "ui_standing_pull_to_check":
          MessageLookupByLibrary.simpleMessage("아래로 당겨 다시 확인하세요."),
      "ui_standing_read_rules":
          MessageLookupByLibrary.simpleMessage("Kyron 규칙 읽기"),
      "ui_standing_reply_removed":
          MessageLookupByLibrary.simpleMessage("답글 삭제됨"),
      "ui_standing_reversed": MessageLookupByLibrary.simpleMessage("취소됨"),
      "ui_standing_reversed_on": MessageLookupByLibrary.simpleMessage(
          "\$date에 취소되었습니다. 삭제된 것은 모두 복원되었고 더 이상 적용되는 제한이 없습니다."),
      "ui_standing_rule": MessageLookupByLibrary.simpleMessage("규칙: \$rule"),
      "ui_standing_sign_out": MessageLookupByLibrary.simpleMessage("로그아웃"),
      "ui_standing_suspended": MessageLookupByLibrary.simpleMessage("일시 정지"),
      "ui_standing_suspended_detail": MessageLookupByLibrary.simpleMessage(
          "읽을 수는 있지만 게시, 답글, 팔로우, 메시지 보내기는 할 수 없습니다. 신고, 차단, 뮤트는 계속 사용할 수 있습니다."),
      "ui_standing_suspended_toast": MessageLookupByLibrary.simpleMessage(
          "계정이 일시 정지되었습니다: 읽을 수는 있지만 게시할 수 없습니다."),
      "ui_standing_suspended_until":
          MessageLookupByLibrary.simpleMessage("\$date까지 일시 정지"),
      "ui_standing_suspended_until_toast": MessageLookupByLibrary.simpleMessage(
          "계정이 \$date까지 일시 정지되었습니다: 읽을 수는 있지만 게시할 수 없습니다."),
      "ui_standing_team_said": MessageLookupByLibrary.simpleMessage("팀의 설명"),
      "ui_standing_title": MessageLookupByLibrary.simpleMessage("계정 상태"),
      "ui_standing_warning": MessageLookupByLibrary.simpleMessage("경고"),
      "ui_standing_why": MessageLookupByLibrary.simpleMessage("이유 보기"),
      "ui_standing_you_wrote":
          MessageLookupByLibrary.simpleMessage("내가 쓴 내용 (\$date):"),
      "ui_standing_your_message": MessageLookupByLibrary.simpleMessage("내 메시지"),
      "ui_standing_your_post": MessageLookupByLibrary.simpleMessage("내 게시물"),
      "ui_standing_your_reply": MessageLookupByLibrary.simpleMessage("내 답글"),
      "ui_try_again": MessageLookupByLibrary.simpleMessage("다시 시도"),
      "ui_undo": MessageLookupByLibrary.simpleMessage("실행 취소"),
      "undoRepost": MessageLookupByLibrary.simpleMessage("리포스트 취소"),
      "updatePassword": MessageLookupByLibrary.simpleMessage("비밀번호 업데이트"),
      "useDifferentAddress": MessageLookupByLibrary.simpleMessage("다른 주소 사용"),
      "whatHappened": MessageLookupByLibrary.simpleMessage("무슨 일이 있었나요?"),
      "whatHappenedAndLookAt": MessageLookupByLibrary.simpleMessage(
        "무슨 일이 있었는지, 무엇을 확인하길 원하시는지 알려주세요",
      ),
      "whatInPicture": MessageLookupByLibrary.simpleMessage("이 사진에 무엇이 있나요?"),
      "whatIsItFor":
          MessageLookupByLibrary.simpleMessage("무엇을 위한 것인가요? (선택 사항)"),
      "whatYouDid": MessageLookupByLibrary.simpleMessage(
        "당신이 한 일, 기대한 것, 실제로 일어난 일",
      ),
      "whatYouWereDoing": MessageLookupByLibrary.simpleMessage(
        "문제가 발생했을 때 어떤 작업을 하고 있었는지.",
      ),
      "normalised": (Object a0) => "#\\${a0}",
      "postItSayItShowIt": MessageLookupByLibrary.simpleMessage(
        "게시하고, 말하고, 보여주세요.",
      ),
      "textVoiceVideoPeopleRooms": MessageLookupByLibrary.simpleMessage(
        "텍스트·음성·비디오, 이를 만드는 사람들, 그리고 그들이 대화하는 방들.",
      ),
      "alreadyOnKyron": MessageLookupByLibrary.simpleMessage("이미 Kyron에 계신가요?"),
      "byContinuingAgreeTermsPrivacy": MessageLookupByLibrary.simpleMessage(
        "계속하면 약관 및 개인정보 처리방침에 동의하게 됩니다",
      ),
      "googleSignInNeedsPhoneApp": MessageLookupByLibrary.simpleMessage(
        "Google 로그인을 위해서는 휴대폰 앱이 필요합니다",
      ),
      "googleSignInDesktopExplanation": (Object a0) =>
          "Google가 완료된 로그인 정보를 Kyron에 전달할 때 Android와 iOS만 응답하는 링크를 사용합니다. 따라서 ${a0}에서는 브라우저가 반환할 곳이 없습니다.\\n\\n이미 동일한 Google 계정으로 Kyron 계정이 있다면, 동일한 주소로 이메일로 계속하기를 사용한 뒤 '비밀번호 재설정'을 탭하세요 — 비밀번호 설정 링크를 이메일로 보내드립니다.",
      "loginFailed": MessageLookupByLibrary.simpleMessage(
        "로그인에 실패했습니다. 자격 증명을 확인하세요.",
      ),
      "email": MessageLookupByLibrary.simpleMessage("이메일"),
      "password": MessageLookupByLibrary.simpleMessage("비밀번호"),
      "login": MessageLookupByLibrary.simpleMessage("로그인"),
      "or": MessageLookupByLibrary.simpleMessage("또는"),
      "username": MessageLookupByLibrary.simpleMessage("사용자 이름"),
      "usernameRule": MessageLookupByLibrary.simpleMessage(
        "사용자 이름은 소문자(a-z), 숫자(0-9), 밑줄(_)만 사용할 수 있습니다",
      ),
      "passwordTooShort": MessageLookupByLibrary.simpleMessage("비밀번호가 너무 짧습니다"),
      "continueAction": MessageLookupByLibrary.simpleMessage("계속"),
      "bySigningUpAgreeTerms": MessageLookupByLibrary.simpleMessage("가입하면 당사의"),
      "terms": MessageLookupByLibrary.simpleMessage("약관"),
      "and": MessageLookupByLibrary.simpleMessage("및"),
      "privacyPolicy": MessageLookupByLibrary.simpleMessage("개인정보 처리방침"),
      "googleSignIn": MessageLookupByLibrary.simpleMessage("Google로 로그인"),
      "googleSignUp": MessageLookupByLibrary.simpleMessage("Google로 가입"),
      "googleContinue": MessageLookupByLibrary.simpleMessage("Google로 계속하기"),
      "byContinuingAgreeTerms":
          MessageLookupByLibrary.simpleMessage("계속하면 당사의"),
      "literalwhetherKyronIsReachableRightNow":
          MessageLookupByLibrary.simpleMessage("Kyron에 지금 접속 가능한지 여부"),
      "literalwhatThisAppHasBeenDoing": MessageLookupByLibrary.simpleMessage(
        "이 앱이 수행한 작업",
      ),
      "literalshareTheLogWithSupport": MessageLookupByLibrary.simpleMessage(
        "로그를 지원팀과 공유",
      ),
      "literalclearCache": MessageLookupByLibrary.simpleMessage("캐시 지우기"),
      "literalappVersion": MessageLookupByLibrary.simpleMessage("앱 버전"),
      "literalreading": MessageLookupByLibrary.simpleMessage("읽는 중…"),
      "literalcheckAgain": MessageLookupByLibrary.simpleMessage("다시 확인"),
      "literalkyronDidNotAnswer": MessageLookupByLibrary.simpleMessage(
        "Kyron이 응답하지 않았습니다",
      ),
      "literalnothingLoggedYet": MessageLookupByLibrary.simpleMessage(
        "아직 기록이 없습니다",
      ),
      "literalswitchCamera": MessageLookupByLibrary.simpleMessage("카메라 전환"),
      "literaltheCameraIsClosed": MessageLookupByLibrary.simpleMessage(
        "카메라가 꺼져 있습니다",
      ),
      "literaltakeAPicture": MessageLookupByLibrary.simpleMessage("사진 찍기"),
      "literallensNameFaceLens": (Object a0) => "${a0}, 페이스 렌즈",
      "literalcouldNotPostThatReply": MessageLookupByLibrary.simpleMessage(
        "답글을 게시할 수 없습니다.",
      ),
      "literalcouldNotLoadThisReply": MessageLookupByLibrary.simpleMessage(
        "이 답글을 불러올 수 없습니다",
      ),
      "literalthisReplyIsGone": MessageLookupByLibrary.simpleMessage(
        "이 답글이 사라졌습니다",
      ),
      "literaladdAPhoto": MessageLookupByLibrary.simpleMessage("사진 추가"),
      "literaladdAClip": MessageLookupByLibrary.simpleMessage("클립 추가"),
      "literalstartACommunity":
          MessageLookupByLibrary.simpleMessage("커뮤니티 만들기"),
      "literalcouldNotLoadYourCommunities":
          MessageLookupByLibrary.simpleMessage(
        "내 커뮤니티를 불러올 수 없습니다",
      ),
      "literalyouAreNotInAnyCommunities": MessageLookupByLibrary.simpleMessage(
        "참여 중인 커뮤니티가 없습니다",
      ),
      "literalcouldNotLoadCommunities": MessageLookupByLibrary.simpleMessage(
        "커뮤니티를 불러올 수 없습니다",
      ),
      "literalpostInWidgetCommunityName": (Object a0) => "${a0}에 게시",
      "literalsaySomethingToWidgetCommunityName": (Object a0) => "${a0}에 말하기",
      "literaltagSomeone": MessageLookupByLibrary.simpleMessage("사람 태그"),
      "literalcloseWidgetCommunityName": (Object a0) => "${a0}을(를) 닫으시겠어요?",
      "literalonlyTheOwnerCanChangeThis": MessageLookupByLibrary.simpleMessage(
        "이 항목은 소유자만 변경할 수 있습니다",
      ),
      "literaltapTheBannerOrThePictureToChangeIt":
          MessageLookupByLibrary.simpleMessage("배너나 사진을 탭하여 변경하세요"),
      "literalremoveMemberDisplayname": (Object a0) => "${a0}을(를) 제거하시겠어요?",
      "literalcouldNotLoadTheMembers": MessageLookupByLibrary.simpleMessage(
        "멤버를 불러올 수 없습니다",
      ),
      "literalnobodyHereYet":
          MessageLookupByLibrary.simpleMessage("아직 아무도 없습니다"),
      "literalmakeAModerator": MessageLookupByLibrary.simpleMessage("관리자로 지정"),
      "literalremoveAsModerator":
          MessageLookupByLibrary.simpleMessage("모더레이터 해제"),
      "literalremoveFromCommunity": MessageLookupByLibrary.simpleMessage(
        "커뮤니티에서 제거",
      ),
      "literalcouldNotLoadThisList": MessageLookupByLibrary.simpleMessage(
        "이 목록을 불러올 수 없습니다",
      ),
      "literalnobodyHasBeenRemoved": MessageLookupByLibrary.simpleMessage(
        "제거된 사람이 없습니다",
      ),
      "literalpostInCommunityName": (Object a0) => "${a0}에 게시",
      "literalcouldNotOpenThisCommunity": MessageLookupByLibrary.simpleMessage(
        "이 커뮤니티를 열 수 없습니다",
      ),
      "literalthisCommunity": MessageLookupByLibrary.simpleMessage("이 커뮤니티"),
      "literalshareThisCommunity": MessageLookupByLibrary.simpleMessage(
        "이 커뮤니티를 공유하기",
      ),
      "literalcopyLink": MessageLookupByLibrary.simpleMessage("링크 복사"),
      "literallinkCopied": MessageLookupByLibrary.simpleMessage("링크가 복사되었습니다"),
      "literalleaveCommunityName": (Object a0) => "${a0}에서 나가시겠어요?",
      "literalyouHaveLeftCommunityName": (Object a0) => "${a0}에서 나가셨습니다",
      "literaladdAVideo": MessageLookupByLibrary.simpleMessage("동영상 추가"),
      "literaladdAGif": MessageLookupByLibrary.simpleMessage("GIF 추가"),
      "literalrecordAVoicePost":
          MessageLookupByLibrary.simpleMessage("음성 게시물 녹음"),
      "literalremoveThePoll": MessageLookupByLibrary.simpleMessage("설문 제거"),
      "literaladdAPoll": MessageLookupByLibrary.simpleMessage("설문 추가"),
      "literaladdAHashtag": MessageLookupByLibrary.simpleMessage("해시태그 추가"),
      "literaldraftSaved": MessageLookupByLibrary.simpleMessage("임시 저장됨"),
      "literalnoDrafts": MessageLookupByLibrary.simpleMessage("저장된 초안이 없습니다"),
      "literalnothingIsTrendingYet": MessageLookupByLibrary.simpleMessage(
        "아직 인기 있는 항목이 없습니다",
      ),
      "literalyouExampleCom": MessageLookupByLibrary.simpleMessage(
        "you@example.com",
      ),
      "literalsendTheLink": MessageLookupByLibrary.simpleMessage("링크 보내기"),
      "literalopenTheMailFromKyron": MessageLookupByLibrary.simpleMessage(
        "Kyron에서 온 메일 열기",
      ),
      "literaltapTheLinkInsideIt": MessageLookupByLibrary.simpleMessage(
        "메일 내 링크를 탭하세요",
      ),
      "literalsetAPasswordAndCarryOn": MessageLookupByLibrary.simpleMessage(
        "비밀번호를 설정하고 계속하기",
      ),
      "literalsendAgainInCooldownS": (Object a0) => "다시 보내기 ${a0}초 후",
      "literalsendAgain": MessageLookupByLibrary.simpleMessage("다시 보내기"),
      "literalnormalised": (Object a0) => "#${a0}",
      "literalcouldNotLoadYourMessages": MessageLookupByLibrary.simpleMessage(
        "메시지를 불러올 수 없습니다",
      ),
      "literalnothingUnread": MessageLookupByLibrary.simpleMessage(
        "읽지 않은 항목이 없습니다",
      ),
      "literalnoMessagesYet":
          MessageLookupByLibrary.simpleMessage("아직 메시지가 없습니다"),
      "literalnothingMuted":
          MessageLookupByLibrary.simpleMessage("뮤트된 항목이 없습니다"),
      "literalnoLikesYet": MessageLookupByLibrary.simpleMessage("아직 좋아요가 없습니다"),
      "literalnoRepliesYet":
          MessageLookupByLibrary.simpleMessage("아직 답글이 없습니다"),
      "literalnoNewFollowers": MessageLookupByLibrary.simpleMessage(
        "새로운 팔로워가 없습니다",
      ),
      "literalnoRepostsYet":
          MessageLookupByLibrary.simpleMessage("아직 리포스트가 없습니다"),
      "literalyouAreAllCaughtUp": MessageLookupByLibrary.simpleMessage(
        "모든 항목을 확인했습니다",
      ),
      "literalcouldNotLoadNotifications": MessageLookupByLibrary.simpleMessage(
        "알림을 불러올 수 없습니다",
      ),
      "literalcoverPhoto": MessageLookupByLibrary.simpleMessage("커버 사진"),
      "literalchooseFromGallery":
          MessageLookupByLibrary.simpleMessage("갤러리에서 선택"),
      "literaluseOneOfOurs": MessageLookupByLibrary.simpleMessage("제공된 사진 사용"),
      "literaltapToAddAPhotoAndACover": MessageLookupByLibrary.simpleMessage(
        "사진과 커버를 추가하려면 탭하세요",
      ),
      "literalnoInterestsYet":
          MessageLookupByLibrary.simpleMessage("아직 관심사가 없습니다"),
      "literaldiscoverPeople": MessageLookupByLibrary.simpleMessage("사람 찾아보기"),
      "literalcancelReply": MessageLookupByLibrary.simpleMessage("답글 취소"),
      "literalcouldNotLoadThisPost": MessageLookupByLibrary.simpleMessage(
        "게시물을 불러올 수 없습니다",
      ),
      "literalshareThisProfile":
          MessageLookupByLibrary.simpleMessage("이 프로필 공유"),
      "literalcouldNotLoadThesePosts": MessageLookupByLibrary.simpleMessage(
        "게시물을 불러올 수 없습니다",
      ),
      "literalyouHaveNotPostedYet": MessageLookupByLibrary.simpleMessage(
        "아직 게시물을 올리지 않았습니다",
      ),
      "literalnoPostsYet": MessageLookupByLibrary.simpleMessage("아직 게시물이 없습니다"),
      "literalnothingToLookAtYet": MessageLookupByLibrary.simpleMessage(
        "아직 볼 항목이 없습니다",
      ),
      "literalkeepTyping": MessageLookupByLibrary.simpleMessage("계속 입력하세요"),
      "literalsearchFailed": MessageLookupByLibrary.simpleMessage("검색에 실패했습니다"),
      "literalnothingMatched": MessageLookupByLibrary.simpleMessage(
        "일치하는 항목이 없습니다",
      ),
      "literalcouldNotSignOutDescribeapierrorE": (Object a0) =>
          "로그아웃할 수 없습니다: ${a0}",
      "literalnoDidYet": MessageLookupByLibrary.simpleMessage("아직 DID가 없습니다"),
      "literalpasswordLogin":
          MessageLookupByLibrary.simpleMessage("비밀번호 및 로그인"),
      "literalmutedAndBlockedAccounts": MessageLookupByLibrary.simpleMessage(
        "뮤트 및 차단된 계정",
      ),
      "literalfontSize": MessageLookupByLibrary.simpleMessage("글꼴 크기"),
      "literalpushNotifications": MessageLookupByLibrary.simpleMessage("푸시 알림"),
      "literaldataSaver": MessageLookupByLibrary.simpleMessage("데이터 절약 모드"),
      "literalcontactSupport": MessageLookupByLibrary.simpleMessage("지원팀에 문의"),
      "literalsendFeedback": MessageLookupByLibrary.simpleMessage("피드백 보내기"),
      "literalappLanguage": MessageLookupByLibrary.simpleMessage("앱 언어"),
      "literalprimaryLanguage": MessageLookupByLibrary.simpleMessage("기본 언어"),
      "literalcontentLanguages": MessageLookupByLibrary.simpleMessage("콘텐츠 언어"),
      "literalremoveLanguageEnglishname": (Object a0) => "언어 제거: ${a0}",
      "literalsentItIsReportFiledNumber": (Object a0) =>
          "전송되었습니다. 신고 번호 #${a0}입니다.",
      "literalfeedbackCannotBeSentRightNow":
          MessageLookupByLibrary.simpleMessage(
        "지금은 피드백을 보낼 수 없습니다",
      ),
      "literalwhatYouDidWhatYouExpectedWhatHappened":
          MessageLookupByLibrary.simpleMessage("한 일, 기대한 결과, 실제로 일어난 일"),
      "literalverificationFailedDescribeapierrorE": (Object a0) =>
          "인증 실패: ${a0}",
      "literalverificationCodeResent": MessageLookupByLibrary.simpleMessage(
        "인증 코드 재전송됨.",
      ),
      "literalverifyEmail": MessageLookupByLibrary.simpleMessage("이메일 인증"),
      "literalresendCode": MessageLookupByLibrary.simpleMessage("코드 재전송"),
      "literalremoveThisConversation": MessageLookupByLibrary.simpleMessage(
        "이 대화 삭제",
      ),
      "literalmutedYouWillNotBeNotified": MessageLookupByLibrary.simpleMessage(
        "뮤트됨. 알림을 받지 않습니다.",
      ),
      "literalblockThisAccount": MessageLookupByLibrary.simpleMessage(
        "이 계정을 차단하시겠습니까?",
      ),
      "literalyouAreSignedOut":
          MessageLookupByLibrary.simpleMessage("로그아웃되었습니다."),
      "literalcouldNotLoadThisConversation":
          MessageLookupByLibrary.simpleMessage(
        "이 대화를 불러올 수 없습니다",
      ),
      "literalsaySomething":
          MessageLookupByLibrary.simpleMessage("무엇이라도 말해 보세요"),
      "literalcopyText": MessageLookupByLibrary.simpleMessage("텍스트 복사"),
      "literaldoNotReply": MessageLookupByLibrary.simpleMessage("답장하지 않음"),
      "literalremoveFromSaved":
          MessageLookupByLibrary.simpleMessage("저장된 항목에서 제거"),
      "literalturnSoundOn": MessageLookupByLibrary.simpleMessage("소리 켜기"),
      "literalturnSoundOff": MessageLookupByLibrary.simpleMessage("소리 끄기"),
      "literalthatLinkIsNotOneThisCanOpen":
          MessageLookupByLibrary.simpleMessage(
        "그 링크는 여기서 열 수 없습니다.",
      ),
      "literalnoBrowserOnThisDeviceTookThatLink":
          MessageLookupByLibrary.simpleMessage("이 기기에는 해당 링크를 처리할 브라우저가 없습니다."),
      "literalopenReply": MessageLookupByLibrary.simpleMessage("답글 열기"),
      "literallabelCount": (Object a0, Object a1) => "${a0}, ${a1}",
      "literalindex1": (Object a0) => "${a0}",
      "literalfirstyearIndex": (Object a0) => "${a0}",
      "literalgifsAreNotSetUp": MessageLookupByLibrary.simpleMessage(
        "GIF가 설정되어 있지 않습니다",
      ),
      "literalcouldNotLoadGifs": MessageLookupByLibrary.simpleMessage(
        "GIF를 불러올 수 없습니다",
      ),
      "literalnothingFound": MessageLookupByLibrary.simpleMessage("찾을 수 없습니다"),
      "literalthatGifCouldNotBeDownloaded":
          MessageLookupByLibrary.simpleMessage(
        "해당 GIF를 다운로드할 수 없습니다.",
      ),
      "literaladdAnInterest": MessageLookupByLibrary.simpleMessage("관심사 추가"),
      "literalcouldNotLoadTrendingTags": MessageLookupByLibrary.simpleMessage(
        "트렌딩 태그를 불러올 수 없습니다",
      ),
      "literalnoTrendingTagMatchesThat": MessageLookupByLibrary.simpleMessage(
        "해당하는 트렌딩 태그가 없습니다",
      ),
      "literalyouAlreadyFollowEveryTrendingTag":
          MessageLookupByLibrary.simpleMessage("이미 모든 트렌딩 태그를 팔로우하고 있습니다"),
      "literalremoveLabel": (Object a0) => "${a0} 제거",
      "literaladdLabelAsATab": (Object a0) => "${a0}을 탭으로 추가",
      "literalcouldNotSearch":
          MessageLookupByLibrary.simpleMessage("검색할 수 없습니다"),
      "literalwhoDoYouWantToTag": MessageLookupByLibrary.simpleMessage(
        "누구를 태그하시겠습니까?",
      ),
      "literalnobodyFound":
          MessageLookupByLibrary.simpleMessage("아무도 찾지 못했습니다"),
      "literalshowPassword": MessageLookupByLibrary.simpleMessage("비밀번호 표시"),
      "literalhidePassword": MessageLookupByLibrary.simpleMessage("비밀번호 숨기기"),
      "literaltranslatePost": MessageLookupByLibrary.simpleMessage("게시물 번역"),
      "literalcopyPostText": MessageLookupByLibrary.simpleMessage("게시물 텍스트 복사"),
      "literalcopyLinkToPost":
          MessageLookupByLibrary.simpleMessage("게시물 링크 복사"),
      "literalshowMorePostsLikeThis": MessageLookupByLibrary.simpleMessage(
        "이와 비슷한 게시물 더 보기",
      ),
      "literalnotInterestedInThis":
          MessageLookupByLibrary.simpleMessage("관심 없음"),
      "literalhidesItAndTellsUsToShowFewerLikeIt":
          MessageLookupByLibrary.simpleMessage(
              "이 게시물을 숨기고 비슷한 게시물을 덜 보여 달라고 알립니다"),
      "literalhideThisPost": MessageLookupByLibrary.simpleMessage("이 게시물 숨기기"),
      "literalmuteThisThread":
          MessageLookupByLibrary.simpleMessage("이 스레드 음소거"),
      "literalstopSeeingThisPostAndRepliesToIt":
          MessageLookupByLibrary.simpleMessage("이 게시물과 그에 대한 답글 보기 중단"),
      "literalmuteWordsOrTags": MessageLookupByLibrary.simpleMessage(
        "단어 또는 태그 음소거",
      ),
      "literalviewersLikesSavesAndComments":
          MessageLookupByLibrary.simpleMessage(
        "조회자, 좋아요, 저장 및 댓글",
      ),
      "literalwhoCanReply":
          MessageLookupByLibrary.simpleMessage("누가 답글을 달 수 있나요?"),
      "literaldeletePost": MessageLookupByLibrary.simpleMessage("게시물 삭제"),
      "literalmuteAuthor": (Object a0) => "${a0} 음소거",
      "literalblockAuthor": (Object a0) => "${a0} 차단",
      "literalreportPost": MessageLookupByLibrary.simpleMessage("게시물 신고"),
      "literalreportAuthor": (Object a0) => "${a0} 신고",
      "literalthatDidNotGoThroughTryAgain":
          MessageLookupByLibrary.simpleMessage(
        "전송되지 않았습니다. 다시 시도하세요.",
      ),
      "literalblockAuthor2": (Object a0) => "${a0} 차단하시겠습니까?",
      "literalshowResults": MessageLookupByLibrary.simpleMessage("결과 보기"),
      "literallabelDate": (Object a0) => "\\${a0} 날짜",
      "literalshareVia": MessageLookupByLibrary.simpleMessage("공유하기…"),
      "literalhandItToAnotherApp": MessageLookupByLibrary.simpleMessage(
        "다른 앱으로 전달",
      ),
      "literalshareWithAQuote":
          MessageLookupByLibrary.simpleMessage("인용과 함께 공유"),
      "literalpostItWithYourOwnWordsAboveIt":
          MessageLookupByLibrary.simpleMessage(
        "위에 직접 작성한 문구를 덧붙여 게시하기",
      ),
      "literalsavedPosts": MessageLookupByLibrary.simpleMessage("저장된 게시물"),
      "literallikedPosts": MessageLookupByLibrary.simpleMessage("좋아요한 게시물"),
      "literalstoriesRibbonStoriesLengthItems": (Object a0) =>
          "스토리 리본, ${a0}개 항목",
      "literalwhatYouPostIsYours": MessageLookupByLibrary.simpleMessage(
        "당신이 올린 게시물은 당신의 것입니다",
      ),
      "literalwhatKyronKeeps": MessageLookupByLibrary.simpleMessage(
        "Kyron이 보관하는 것",
      ),
      "literalhowToBehave": MessageLookupByLibrary.simpleMessage("행동 지침"),
      "literalcloseTabLabel": (Object a0) => "${a0} 닫기",
      "literal1PageOpen": MessageLookupByLibrary.simpleMessage("페이지 1개 열림"),
      "literalcountPagesOpen": (Object a0) => "${a0}개 페이지 열림",
      "literalstopLoading": MessageLookupByLibrary.simpleMessage("로딩 중지"),
      "literalshareThisPage": MessageLookupByLibrary.simpleMessage("이 페이지 공유"),
      "literalnoAppOnThisDeviceOpensUriSchemeLinks": (Object a0) =>
          "${a0} 링크를 열 수 있는 앱이 이 기기에 없습니다.",
      "literalcloseTheBrowser": MessageLookupByLibrary.simpleMessage("브라우저 닫기"),
      "literalcloseAllPages": MessageLookupByLibrary.simpleMessage("모든 페이지 닫기"),
      "literalremoveThisPoll": MessageLookupByLibrary.simpleMessage("이 설문 삭제"),
      "literalremoveThisAnswer":
          MessageLookupByLibrary.simpleMessage("이 응답 삭제"),
      "literalstartRecording": MessageLookupByLibrary.simpleMessage("녹음 시작"),
      "literalrecordAgain": MessageLookupByLibrary.simpleMessage("다시 녹음"),
      "home": MessageLookupByLibrary.simpleMessage("홈"),
      "explore": MessageLookupByLibrary.simpleMessage("둘러보기"),
      "communities": MessageLookupByLibrary.simpleMessage("커뮤니티"),
      "messages": MessageLookupByLibrary.simpleMessage("메시지"),
      "languages": MessageLookupByLibrary.simpleMessage("언어"),
      "selectAppLanguage": MessageLookupByLibrary.simpleMessage(
        "앱 사용자 인터페이스에 사용할 언어를 선택하세요.",
      ),
      "selectPrimaryLanguage": MessageLookupByLibrary.simpleMessage(
        "피드 번역에 사용할 선호 언어를 선택하세요.",
      ),
      "selectContentLanguages": MessageLookupByLibrary.simpleMessage(
        "구독한 피드에 포함되길 원하는 언어를 선택하세요. 선택된 항목이 없으면 모든 언어가 표시됩니다.",
      ),
      "kyronWordsStillBeingTranslated": MessageLookupByLibrary.simpleMessage(
          "Kyron 화면이 사용자의 언어로 표시됩니다. 어색한 단어가 있으면 피드백 보내기로 알려 주세요."),
      "communitiesEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "둘러보기에서 찾거나 직접 커뮤니티를 시작하세요.",
      ),
      "messagesCaughtUp":
          MessageLookupByLibrary.simpleMessage("모든 대화가 최신 상태입니다."),
      "messagesNoMessages": MessageLookupByLibrary.simpleMessage(
        "누군가의 프로필을 열고 '메시지'를 눌러 대화를 시작하세요.",
      ),
      "notificationLikesDetail": MessageLookupByLibrary.simpleMessage(
        "다른 사람이 당신의 게시물을 좋아하면 여기 표시됩니다.",
      ),
      "notificationRepliesDetail": MessageLookupByLibrary.simpleMessage(
        "게시물에 대한 답글이 여기로 옵니다.",
      ),
      "notificationFollowersDetail": MessageLookupByLibrary.simpleMessage(
        "당신을 팔로우한 사람들은 여기 표시됩니다.",
      ),
      "notificationRepostsDetail": MessageLookupByLibrary.simpleMessage(
        "다른 사람이 당신의 게시물을 리포스트하면 여기 표시됩니다.",
      ),
      "notificationEmptyDetail": MessageLookupByLibrary.simpleMessage(
        "좋아요, 답글 및 새로운 팔로워가 도착하면 여기에 표시됩니다.",
      ),
      "gettingHelp": MessageLookupByLibrary.simpleMessage("도움 받기"),
      "send": MessageLookupByLibrary.simpleMessage("보내기"),
      "close": MessageLookupByLibrary.simpleMessage("닫기"),
      "search": MessageLookupByLibrary.simpleMessage("검색"),
      "settings": MessageLookupByLibrary.simpleMessage("설정"),
      "menu": MessageLookupByLibrary.simpleMessage("메뉴"),
      "clear": MessageLookupByLibrary.simpleMessage("지우기"),
      "manage": MessageLookupByLibrary.simpleMessage("관리"),
      "join": MessageLookupByLibrary.simpleMessage("가입"),
      "video": MessageLookupByLibrary.simpleMessage("동영상"),
      "contentLanguagesNotFilteringYet": MessageLookupByLibrary.simpleMessage(
        "게시물에 아직 언어 정보가 없어 오늘은 피드를 필터링하지 않습니다. 언어 선택은 추후 게시물에 언어가 표시될 때까지 저장됩니다.",
      ),
      "addMoreLanguages": MessageLookupByLibrary.simpleMessage("언어 추가…"),
      "translationNotBuiltYet": MessageLookupByLibrary.simpleMessage(
        "번역 기능이 아직 구축되지 않았습니다. 오늘은 피드에 번역된 항목이 없으며, 번역이 가능해지면 이 설정이 적용됩니다.",
      ),
      "supportEarlyExplanation": MessageLookupByLibrary.simpleMessage(
        "Kyron은 초기 단계여서 문제를 실제로 해결할 수 있는 사람에게 가장 빨리 도달하는 방법은 이슈를 여는 것입니다. 어떤 작업을 했고 대신 어떤 일이 발생했는지 포함하세요.",
      ),
      "supportInboxNotYet": MessageLookupByLibrary.simpleMessage(
        "앱 내 지원 인박스는 아직 없으므로, 이 화면은 효과 없는 양식 대신 실제로 모니터링되는 곳을 안내합니다.",
      ),
      "ui_communities_screen_what_is_it_for_optional_39b687":
          MessageLookupByLibrary.simpleMessage("용도는 무엇인가요? (선택 사항)"),
      "ui_settings_screen_you_will_need_to_sign_in_again_to_get_back_to_yo_3dc001":
          MessageLookupByLibrary.simpleMessage("계정으로 돌아가려면 다시 로그인해야 합니다."),
      "ui_settings_subscreens_new_email_address_dab96e":
          MessageLookupByLibrary.simpleMessage("새 이메일 주소"),
      "ui_settings_subscreens_new_password_88c1bf":
          MessageLookupByLibrary.simpleMessage("새 비밀번호"),
      "ui_settings_subscreens_confirm_password_41d040":
          MessageLookupByLibrary.simpleMessage("비밀번호 확인"),
      "ui_settings_subscreens_in_one_line_06bdaf":
          MessageLookupByLibrary.simpleMessage("한 줄로"),
      "ui_settings_subscreens_what_happened_977dd8":
          MessageLookupByLibrary.simpleMessage("무슨 일이 있었나요?"),
      "ui_onboard_step3_screen_skip_7b13d8":
          MessageLookupByLibrary.simpleMessage(
        "건너뛰기",
      ),
      "ui_onboard_step3_screen_finish_5c0ad8":
          MessageLookupByLibrary.simpleMessage(
        "완료",
      ),
      "audit_about_screen_12_mb_e39721d6": MessageLookupByLibrary.simpleMessage(
        "12 MB",
      ),
      "audit_about_subscreens_round_trip_64776b4c":
          MessageLookupByLibrary.simpleMessage("왕복"),
      "audit_about_subscreens_token_verification_7934e1f2":
          MessageLookupByLibrary.simpleMessage("토큰 검증"),
      "audit_about_subscreens_support_kyron_so_a3a84d0f":
          MessageLookupByLibrary.simpleMessage("support@kyron.so"),
      "audit_ar_lens_screen_try_again_cdec8872":
          MessageLookupByLibrary.simpleMessage("다시 시도"),
      "audit_browser_engine_window_stop_39c04883":
          MessageLookupByLibrary.simpleMessage("window.stop();"),
      "audit_browser_sheet_try_again_44bc94ba":
          MessageLookupByLibrary.simpleMessage("다시 시도"),
      "audit_coming_soon_screen_starting_a_broadcast_now_would_put_you_in_ca771e8b":
          MessageLookupByLibrary.simpleMessage(
        "지금 방송을 시작하면 아무도 참여할 수 없는 방에 있게 됩니다",
      ),
      "audit_communities_screen_start_a_community_06c8ec4f":
          MessageLookupByLibrary.simpleMessage("커뮤니티 만들기"),
      "audit_communities_screen_what_is_it_for_optional_e7e82092":
          MessageLookupByLibrary.simpleMessage("무엇을 위한 것인가요? (선택사항)"),
      "audit_community_manage_screen_closing_it_f490fb09":
          MessageLookupByLibrary.simpleMessage("종료 중"),
      "audit_community_manage_screen_back_in_e495a750":
          MessageLookupByLibrary.simpleMessage("다시."),
      "audit_community_manage_screen_back_in_from_this_list_9496a4fd":
          MessageLookupByLibrary.simpleMessage("이 목록에서 다시."),
      "audit_community_screen_join_first_7798cafc":
          MessageLookupByLibrary.simpleMessage("먼저 가입"),
      "audit_composer_screen_coming_soon_431fd23d":
          MessageLookupByLibrary.simpleMessage("곧 제공됩니다"),
      "audit_composer_screen_posting_as_you_45d69932":
          MessageLookupByLibrary.simpleMessage("당신으로 게시 중"),
      "audit_drafts_screen_just_now_17a8d48a":
          MessageLookupByLibrary.simpleMessage(
        "방금",
      ),
      "audit_explore_screen_topic_1_83830b41":
          MessageLookupByLibrary.simpleMessage(
        "주제 1",
      ),
      "audit_forgot_password_screen_its_way_to_it_now_271a6cea":
          MessageLookupByLibrary.simpleMessage("지금 전송 중입니다."),
      "audit_forgot_password_screen_has_anything_65044193":
          MessageLookupByLibrary.simpleMessage("무언가 있나요."),
      "audit_post_analytics_screen_viewers_per_day_5d881f10":
          MessageLookupByLibrary.simpleMessage("일일 시청자 수"),
      "audit_post_detail_screen_sublist_1_join_b0a5d508":
          MessageLookupByLibrary.simpleMessage(").sublist(1).join(\", \")"),
      "audit_report_screen_this_post_820d9740":
          MessageLookupByLibrary.simpleMessage("이 게시물"),
      "audit_report_screen_anything_to_add_optional_f0051fa4":
          MessageLookupByLibrary.simpleMessage("추가할 내용이 있나요? (선택사항)"),
      "audit_settings_screen_log_out_0b39bfb2":
          MessageLookupByLibrary.simpleMessage("로그아웃"),
      "audit_settings_screen_your_account_bcdf27af":
          MessageLookupByLibrary.simpleMessage("계정"),
      "audit_settings_screen_did_plc_abc_825b4f49":
          MessageLookupByLibrary.simpleMessage("did:plc:abc…"),
      "audit_settings_subscreens_confirm_password_f0e1f449":
          MessageLookupByLibrary.simpleMessage("비밀번호 확인"),
      "audit_settings_subscreens_not_now_e1657fa9":
          MessageLookupByLibrary.simpleMessage("나중에"),
      "audit_create_fab_post_in_this_community_0a42daf2":
          MessageLookupByLibrary.simpleMessage("이 커뮤니티에 게시"),
      "audit_url_preview_its_own_8b362f95":
          MessageLookupByLibrary.simpleMessage(
        "자체입니다.",
      ),
      "audit_empty_state_try_again_80ef48cd":
          MessageLookupByLibrary.simpleMessage(
        "다시 시도",
      ),
      "audit_feed_canvas_for_you_aa3c510d":
          MessageLookupByLibrary.simpleMessage(
        "맞춤",
      ),
      "audit_google_button_not_bbd76526": MessageLookupByLibrary.simpleMessage(
        ", 아니고",
      ),
      "audit_inline_video_am_i_moving_4618f78c":
          MessageLookupByLibrary.simpleMessage("내가 움직이고 있나요?"),
      "audit_inline_video_turn_sound_on_83671c54":
          MessageLookupByLibrary.simpleMessage("소리 켜기"),
      "audit_inline_video_turn_sound_off_97714bbc":
          MessageLookupByLibrary.simpleMessage("소리 끄기"),
      "audit_interest_tabs_for_you_7ef9e823":
          MessageLookupByLibrary.simpleMessage(
        "맞춤",
      ),
      "audit_interest_tabs_your_tabs_c3ba148f":
          MessageLookupByLibrary.simpleMessage("내 탭"),
      "audit_media_tray_alt_784030d4":
          MessageLookupByLibrary.simpleMessage("+ 대체 텍스트"),
      "audit_mention_picker_sheet_try_again_fd5d5dd7":
          MessageLookupByLibrary.simpleMessage("다시 시도"),
      "audit_password_requirements_symbol_322aed1e":
          MessageLookupByLibrary.simpleMessage("기호 (!@#…)"),
      "audit_post_list_view_could_not_load_4dd86c79":
          MessageLookupByLibrary.simpleMessage("불러올 수 없음"),
      "audit_post_options_sheet_this_post_99bfa981":
          MessageLookupByLibrary.simpleMessage("이 게시물"),
      "audit_post_text_a_b_780da9a1":
          MessageLookupByLibrary.simpleMessage("a#b"),
      "audit_search_filter_sheet_from_an_account_f6a22687":
          MessageLookupByLibrary.simpleMessage("계정에서"),
      "audit_skeleton_loading_18e82bcc": MessageLookupByLibrary.simpleMessage(
        "로딩 중…",
      ),
      "audit_sliding_drawer_content_kyron_v1_0_0_d696e73a":
          MessageLookupByLibrary.simpleMessage("Kyron v1.0.0"),
      "audit_story_pill_posting_bb613f87": MessageLookupByLibrary.simpleMessage(
        "게시 중…",
      ),
      "audit_story_viewer_your_story_b706ecb4":
          MessageLookupByLibrary.simpleMessage("내 스토리"),
      "audit_story_viewer_copy_story_link_2bd1546c":
          MessageLookupByLibrary.simpleMessage("스토리 링크 복사"),
      "audit_story_viewer_3h_ago_174dc80d":
          MessageLookupByLibrary.simpleMessage(
        "3시간 전",
      ),
      "audit_terms_gate_your_account_your_posts_and_what_you_tap_o_b0ad78ef":
          MessageLookupByLibrary.simpleMessage("귀하의 계정, 게시물, 그리고 탭하는 항목"),
      "audit_topic_picker_add_a_topic_25baaf8a":
          MessageLookupByLibrary.simpleMessage("주제 추가"),
      "ui_communities": MessageLookupByLibrary.simpleMessage("커뮤니티"),
      "ui_settings": MessageLookupByLibrary.simpleMessage("설정"),
      "ui_appearance": MessageLookupByLibrary.simpleMessage("모양"),
      "ui_language": MessageLookupByLibrary.simpleMessage("언어"),
      "ui_account": MessageLookupByLibrary.simpleMessage("계정"),
      "ui_content_display": MessageLookupByLibrary.simpleMessage("콘텐츠 및 표시"),
      "ui_app_device": MessageLookupByLibrary.simpleMessage("앱 및 기기"),
      "ui_terms": MessageLookupByLibrary.simpleMessage("약관"),
      "ui_privacy": MessageLookupByLibrary.simpleMessage("개인정보"),
      "ui_help": MessageLookupByLibrary.simpleMessage("도움말"),
      "ui_feedback": MessageLookupByLibrary.simpleMessage("피드백"),
      "ui_decentralized_id": MessageLookupByLibrary.simpleMessage("탈중앙화 ID"),
      "ui_find_people_on_kyron": MessageLookupByLibrary.simpleMessage(
        "Kyron에서 사람 찾기",
      ),
      "ui_search_everything_posted": MessageLookupByLibrary.simpleMessage(
        "게시된 모든 항목 검색",
      ),
      "ui_search_by_handle_or_display_name":
          MessageLookupByLibrary.simpleMessage(
        "핸들이나 표시 이름으로 검색하세요.",
      ),
      "ui_words_or_filter": MessageLookupByLibrary.simpleMessage(
        "단어나 필터 — 계정, 날짜 범위, 또는 게시물이 담고 있는 것.",
      ),
      "ui_two_characters_or_more":
          MessageLookupByLibrary.simpleMessage("두 글자 이상."),
      "ui_no_posts_match_filters": MessageLookupByLibrary.simpleMessage(
        "해당 필터에 일치하는 게시물이 없습니다.",
      ),
      "ui_search_clear": MessageLookupByLibrary.simpleMessage("지우기"),
      "ui_search_filters": MessageLookupByLibrary.simpleMessage("필터"),
      "ui_post_text_copied": MessageLookupByLibrary.simpleMessage(
        "게시물 텍스트가 복사되었습니다.",
      ),
      "ui_link_copied": MessageLookupByLibrary.simpleMessage("링크가 복사되었습니다."),
      "ui_interest_noted": MessageLookupByLibrary.simpleMessage(
        "확인했습니다. 이는 보여지는 콘텐츠에 반영됩니다.",
      ),
      "ui_posts_hidden": MessageLookupByLibrary.simpleMessage(
        "숨김 처리되었습니다. 이와 비슷한 게시물을 덜 보여드립니다.",
      ),
      "ui_post_hidden": MessageLookupByLibrary.simpleMessage("게시물 숨김"),
      "ui_thread_muted": MessageLookupByLibrary.simpleMessage("스레드 음소거"),
      "ui_post_deleted": MessageLookupByLibrary.simpleMessage("게시물 삭제됨"),
      "ui_post_delete_detail": MessageLookupByLibrary.simpleMessage(
        "해당 게시물은 귀하의 프로필과 다른 모든 사용자의 피드에서 제거됩니다. 그에 대한 답글도 함께 삭제됩니다.",
      ),
      "ui_block_detail": MessageLookupByLibrary.simpleMessage(
        "둘 다 Kyron에서 서로를 볼 수 없게 되며, 두 사람 간의 팔로우도 제거됩니다. 상대방에게는 통보되지 않습니다.",
      ),
      "ui_mute_detail": MessageLookupByLibrary.simpleMessage(
        "해당 사용자의 게시물이 보이지 않게 됩니다. 상대방에게는 알리지 않습니다.",
      ),
      "ui_about_terms_of_service": MessageLookupByLibrary.simpleMessage("이용약관"),
      "ui_about_privacy_policy":
          MessageLookupByLibrary.simpleMessage("개인정보처리방침"),
      "ui_settings_profile_contact": MessageLookupByLibrary.simpleMessage(
        "프로필 및 연락처 정보",
      ),
      "ui_settings_security": MessageLookupByLibrary.simpleMessage("보안 설정"),
      "ui_settings_muted_blocked": MessageLookupByLibrary.simpleMessage(
        "음소거하거나 차단한 사용자",
      ),
      "ui_settings_content_display": MessageLookupByLibrary.simpleMessage(
        "콘텐츠 및 표시",
      ),
      "ui_settings_app_device": MessageLookupByLibrary.simpleMessage("앱 및 기기"),
      "ui_settings_data_saver": MessageLookupByLibrary.simpleMessage("데이터 절약"),
      "ui_settings_language_detail":
          MessageLookupByLibrary.simpleMessage("언어 선택"),
      "ui_settings_notifications_detail": MessageLookupByLibrary.simpleMessage(
        "알림 환경설정",
      ),
      "ui_settings_help_articles": MessageLookupByLibrary.simpleMessage(
        "도움말 문서 찾아보기",
      ),
      "ui_settings_team_help": MessageLookupByLibrary.simpleMessage("팀에 도움 요청"),
      "ui_settings_feedback_detail": MessageLookupByLibrary.simpleMessage(
        "의견을 들려주세요",
      ),
      "ui_could_not_load_profile": MessageLookupByLibrary.simpleMessage(
        "프로필을 불러올 수 없습니다",
      ),
      "ui_search_people": MessageLookupByLibrary.simpleMessage("사용자 검색"),
      "ui_search_posts": MessageLookupByLibrary.simpleMessage("게시물 검색"),
      "ui_this_post": MessageLookupByLibrary.simpleMessage("이 게시물"),
      "authorPostsHidden": (Object a0) => "이제 ${a0}의 게시물을 보지 않습니다.",
      "authorBlocked": (Object a0) => "${a0} 차단됨",
      "nothingMatchesQuery": (Object a0) =>
          "Kyron에서 \"${a0}\"와(과) 일치하는 항목이 없습니다.",
      "repliesPolicy": (Object a0) => "답글: ${a0}",
      "ui_preferences": MessageLookupByLibrary.simpleMessage("환경설정"),
      "ui_appearance_detail": MessageLookupByLibrary.simpleMessage(
        "밝음, 어둠, 또는 휴대폰 설정에 따름",
      ),
      "ui_legal": MessageLookupByLibrary.simpleMessage("법적 고지"),
      "ui_diagnostics": MessageLookupByLibrary.simpleMessage("진단"),
      "ui_saved_posts": MessageLookupByLibrary.simpleMessage("저장한 게시물"),
      "ui_liked_posts": MessageLookupByLibrary.simpleMessage("좋아요한 게시물"),
      "ui_nothing_saved_yet": MessageLookupByLibrary.simpleMessage(
        "아직 저장된 항목이 없습니다",
      ),
      "ui_no_likes_yet": MessageLookupByLibrary.simpleMessage("아직 좋아요가 없습니다"),
      "ui_saved_posts_detail": MessageLookupByLibrary.simpleMessage(
        "게시물의 보관 아이콘을 탭하면 여기에 보관됩니다. 저장한 항목은 본인만 볼 수 있습니다.",
      ),
      "ui_liked_posts_detail": MessageLookupByLibrary.simpleMessage(
        "좋아요한 게시물이 여기에 표시됩니다. 가장 최근 항목이 먼저 표시됩니다.",
      ),
      "ui_could_not_load_saved_posts": MessageLookupByLibrary.simpleMessage(
        "저장한 게시물을 불러올 수 없습니다",
      ),
      "ui_could_not_load_liked_posts": MessageLookupByLibrary.simpleMessage(
        "좋아요한 게시물을 불러올 수 없습니다",
      ),
      "feedTagDetail": (Object a0) => "#${a0}에 아직 게시물이 없습니다.",
      "ui_feed_following_empty": MessageLookupByLibrary.simpleMessage(
        "팔로우한 사람들의 게시물이 없습니다",
      ),
      "ui_feed_videos_empty":
          MessageLookupByLibrary.simpleMessage("아직 동영상이 없습니다"),
      "ui_feed_empty": MessageLookupByLibrary.simpleMessage("아직 여기에 게시물이 없습니다"),
      "ui_feed_following_detail": MessageLookupByLibrary.simpleMessage(
        "몇몇 계정을 팔로우하면 그들의 게시물이 여기에 표시됩니다.",
      ),
      "ui_feed_videos_detail": MessageLookupByLibrary.simpleMessage(
        "클립이 포함된 게시물이 여기에 표시됩니다.",
      ),
      "ui_feed_for_you_detail": MessageLookupByLibrary.simpleMessage(
        "사람들이 게시물을 작성하면 여기에 표시됩니다.",
      ),
      "ui_could_not_load_feed": MessageLookupByLibrary.simpleMessage(
        "피드를 불러올 수 없습니다",
      ),
      "ui_share_this_post": MessageLookupByLibrary.simpleMessage("이 게시물 공유하기"),
      "analytics_distinct_people_not_opens":
          MessageLookupByLibrary.simpleMessage(
        "중복되지 않은 사용자 수(오픈 수 아님)",
      ),
      "analytics_engagement": MessageLookupByLibrary.simpleMessage("참여"),
      "analytics_posted": MessageLookupByLibrary.simpleMessage("게시됨"),
      "analytics_viewers": MessageLookupByLibrary.simpleMessage("조회자"),
      "analytics_likes": MessageLookupByLibrary.simpleMessage("좋아요"),
      "analytics_comments": MessageLookupByLibrary.simpleMessage("댓글"),
      "analytics_saves": MessageLookupByLibrary.simpleMessage("저장"),
      "analytics_no_viewers_yet": MessageLookupByLibrary.simpleMessage(
        "아직 조회자가 없습니다.",
      ),
      "analytics_viewers_per_day":
          MessageLookupByLibrary.simpleMessage("일별 조회자"),
      "analytics_nobody_opened_post": MessageLookupByLibrary.simpleMessage(
        "아직 이 게시물을 연 사람이 없습니다.",
      ),
      "reply_who_can_reply": MessageLookupByLibrary.simpleMessage(
        "누가 답글을 달 수 있나요?",
      ),
      "reply_anyone_can_see": MessageLookupByLibrary.simpleMessage(
        "누구나 이 게시물을 보고 리포스트하고 인용할 수 있습니다.",
      ),
      "reply_anyone": MessageLookupByLibrary.simpleMessage("누구나 상호작용 가능"),
      "reply_anyone_detail": MessageLookupByLibrary.simpleMessage(
        "Kyron의 누구든 이 게시물에 답글을 달 수 있습니다.",
      ),
      "reply_followers": MessageLookupByLibrary.simpleMessage("당신을 팔로우하는 사람들"),
      "reply_followers_detail": MessageLookupByLibrary.simpleMessage(
        "오직 당신을 팔로우하는 사람들만 이 게시물에 답글을 달 수 있습니다.",
      ),
      "reply_mentioned": MessageLookupByLibrary.simpleMessage("당신이 언급한 사람들"),
      "reply_mentioned_detail": MessageLookupByLibrary.simpleMessage(
        "이 게시물에서 당신이 @mention한 사람들만 답글을 달 수 있습니다.",
      ),
      "reply_nobody": MessageLookupByLibrary.simpleMessage("아무도 답글을 달 수 없음"),
      "reply_nobody_detail": MessageLookupByLibrary.simpleMessage(
        "답글이 꺼져 있습니다. 본인은 계속 답글을 달 수 있습니다.",
      ),
      "interest_for_you": MessageLookupByLibrary.simpleMessage("추천"),
      "interest_following": MessageLookupByLibrary.simpleMessage("팔로잉"),
      "interest_videos": MessageLookupByLibrary.simpleMessage("동영상"),
      "interest_your_tabs": MessageLookupByLibrary.simpleMessage("내 탭"),
      "interest_drag_to_reorder": MessageLookupByLibrary.simpleMessage(
        "드래그하여 순서 변경",
      ),
      "interest_add": MessageLookupByLibrary.simpleMessage("관심사 추가"),
      "interest_trending_now": MessageLookupByLibrary.simpleMessage("지금 인기"),
      "interest_five_tabs_limit": MessageLookupByLibrary.simpleMessage(
        "스트립에는 최대 다섯 개의 탭만 표시됩니다. 추가하려면 하나를 제거하세요.",
      ),
      "interest_hashtags_detail": MessageLookupByLibrary.simpleMessage(
        "사람들이 해시태그를 사용하기 시작하면 여기에 나타납니다.",
      ),
      "composer_placeholder_rattling": MessageLookupByLibrary.simpleMessage(
        "머릿속을 맴도는 생각이 뭐예요?",
      ),
      "composer_placeholder_say": MessageLookupByLibrary.simpleMessage(
        "당신만이 할 수 있는 말을 해보세요…",
      ),
      "composer_placeholder_hot_take": MessageLookupByLibrary.simpleMessage(
        "핫테이크를 남겨보세요(또는 온건한 의견도 괜찮아요)",
      ),
      "composer_placeholder_signal": MessageLookupByLibrary.simpleMessage(
        "이건 당신의 신호입니다 — 보내보세요.",
      ),
      "composer_placeholder_think": MessageLookupByLibrary.simpleMessage(
        "입력, 말하거나 소리 내어 생각하기",
      ),
      "profile_tap_to_change": MessageLookupByLibrary.simpleMessage("탭하여 변경"),
      "profile_display_name": MessageLookupByLibrary.simpleMessage("표시 이름"),
      "profile_bio": MessageLookupByLibrary.simpleMessage("소개"),
      "profile_location": MessageLookupByLibrary.simpleMessage("위치"),
      "profile_website": MessageLookupByLibrary.simpleMessage("웹사이트"),
      "translation_description": MessageLookupByLibrary.simpleMessage(
          "Kyron 자체의 문구, Flutter가 직접 그리는 인터페이스 부분, 날짜와 숫자, 그리고 오른쪽에서 왼쪽으로 쓰는 언어에서 앱이 배치되는 방향이 바뀝니다."),
      "theme_system_detail": MessageLookupByLibrary.simpleMessage(
        "휴대폰의 라이트 또는 다크 설정을 따름",
      ),
      "theme_light_detail": MessageLookupByLibrary.simpleMessage("항상 밝게"),
      "theme_dark_detail": MessageLookupByLibrary.simpleMessage("항상 어둡게"),
      "theme_dim_detail": MessageLookupByLibrary.simpleMessage(
        "검정 대신 블루그레이 색상의 더 부드러운 다크",
      ),
      "theme_system": MessageLookupByLibrary.simpleMessage("시스템"),
      "theme_light": MessageLookupByLibrary.simpleMessage("라이트"),
      "theme_dark": MessageLookupByLibrary.simpleMessage("다크"),
      "theme_dim": MessageLookupByLibrary.simpleMessage("은은한"),
      "ui_like": MessageLookupByLibrary.simpleMessage("좋아요"),
      "ui_share": MessageLookupByLibrary.simpleMessage("공유"),
      "ui_joined": MessageLookupByLibrary.simpleMessage("가입함"),
      "ui_join": MessageLookupByLibrary.simpleMessage("가입"),
      "ui_turn_sound_on": MessageLookupByLibrary.simpleMessage("소리 켜기"),
      "ui_turn_sound_off": MessageLookupByLibrary.simpleMessage("소리 끄기"),
      "ui_pause": MessageLookupByLibrary.simpleMessage("일시정지"),
      "ui_play": MessageLookupByLibrary.simpleMessage("재생"),
      "ui_from_account": MessageLookupByLibrary.simpleMessage("계정에서"),
      "ui_posted_between":
          MessageLookupByLibrary.simpleMessage("다음 기간 사이에 게시됨"),
      "ui_after": MessageLookupByLibrary.simpleMessage("이후"),
      "ui_before": MessageLookupByLibrary.simpleMessage("이전"),
      "ui_carrying": MessageLookupByLibrary.simpleMessage("휴대 중"),
      "create_text_post": MessageLookupByLibrary.simpleMessage("텍스트 게시글"),
      "create_voice_post": MessageLookupByLibrary.simpleMessage("음성 게시글"),
      "create_ar_lens": MessageLookupByLibrary.simpleMessage("AR 렌즈"),
      "create_go_live": MessageLookupByLibrary.simpleMessage("라이브 시작"),
      "voice_record_post": MessageLookupByLibrary.simpleMessage("음성 게시글 녹음"),
      "voice_recording": MessageLookupByLibrary.simpleMessage("녹음 중…"),
      "voice_ready_attach": MessageLookupByLibrary.simpleMessage("첨부 준비 완료"),
      "voice_stop": MessageLookupByLibrary.simpleMessage("중지"),
      "voice_attach": MessageLookupByLibrary.simpleMessage("첨부"),
      "draft_close_composer_detail": MessageLookupByLibrary.simpleMessage(
        "작성 중인 상태로 작성기를 닫으면 초안을 제안받게 됩니다.",
      ),
      "draft_poll_empty": MessageLookupByLibrary.simpleMessage("질문이 없는 설문"),
      "draft_quote_empty": MessageLookupByLibrary.simpleMessage("아직 내용이 없는 인용"),
      "draft_nothing_empty":
          MessageLookupByLibrary.simpleMessage("아직 작성된 내용이 없음"),
      "draft_just_now": MessageLookupByLibrary.simpleMessage("방금"),
      "draft_minutes_ago": MessageLookupByLibrary.simpleMessage("{minutes}분 전"),
      "draft_hours_ago": MessageLookupByLibrary.simpleMessage("{hours}시간 전"),
      "draft_days_ago": MessageLookupByLibrary.simpleMessage("{days}일 전"),
      "ui_dm_you_replied": MessageLookupByLibrary.simpleMessage("답장했습니다"),
      "dmReplied": (Object a0) => "$a0님이 답장했습니다",
      "ui_dm_attach": MessageLookupByLibrary.simpleMessage("메시지에 추가"),
      "ui_dm_new": MessageLookupByLibrary.simpleMessage("새 메시지"),
      "ui_dm_starter":
          MessageLookupByLibrary.simpleMessage("아직 아무 말도 없어요. 손을 흔들며 시작해 보세요."),
      "ui_dm_wave": MessageLookupByLibrary.simpleMessage("👋  손 흔들기"),
      "ui_dm_new_messages": MessageLookupByLibrary.simpleMessage("새 메시지"),
      "dmTyping": (Object a0) => "$a0님이 입력 중",
      "ui_dm_reaction_remove": MessageLookupByLibrary.simpleMessage("내 반응 삭제"),
      "ui_dm_someone": MessageLookupByLibrary.simpleMessage("누군가"),
      "ui_dm_quote_message": MessageLookupByLibrary.simpleMessage("메시지"),
      "ui_dm_quote_attachment": MessageLookupByLibrary.simpleMessage("첨부 파일"),
      "ui_dm_unreadable":
          MessageLookupByLibrary.simpleMessage("이 기기에서는 이 메시지를 읽을 수 없습니다."),
      "ui_dm_waiting": MessageLookupByLibrary.simpleMessage(
          "이 메시지를 기다리는 중입니다. 시간이 다소 걸릴 수 있습니다."),
      "ui_dm_preview_sealed": MessageLookupByLibrary.simpleMessage("암호화된 메시지"),
      "ui_dm_e2ee_notice":
          MessageLookupByLibrary.simpleMessage("메시지는 종단 간 암호화됩니다"),
      "ui_dm_not_encrypted":
          MessageLookupByLibrary.simpleMessage("종단 간 암호화되지 않음"),
      "ui_dm_sent": MessageLookupByLibrary.simpleMessage("전송됨"),
      "ui_dm_seen": MessageLookupByLibrary.simpleMessage("읽음"),
      "ui_dm_sending": MessageLookupByLibrary.simpleMessage("보내는 중…"),
      "ui_dm_take_photo": MessageLookupByLibrary.simpleMessage("사진 찍기"),
      "ui_media_more": MessageLookupByLibrary.simpleMessage("옵션 더보기"),
      "ui_media_save": MessageLookupByLibrary.simpleMessage("기기에 저장"),
      "ui_media_share": MessageLookupByLibrary.simpleMessage("공유"),
      "ui_media_saving": MessageLookupByLibrary.simpleMessage("저장 중…"),
      "ui_media_saved": MessageLookupByLibrary.simpleMessage("사진에 저장됨"),
      "ui_media_save_failed":
          MessageLookupByLibrary.simpleMessage("저장하지 못했습니다. 다시 시도하세요."),
      "ui_media_save_denied":
          MessageLookupByLibrary.simpleMessage("저장하려면 Kyron이 사진에 추가하도록 허용하세요."),
      "ui_status_all_ok": MessageLookupByLibrary.simpleMessage("모든 시스템 정상 작동"),
      "ui_status_uptime": MessageLookupByLibrary.simpleMessage("가동률"),
      "ui_status_last_60": MessageLookupByLibrary.simpleMessage("최근 60일"),
      "ui_status_60_days_ago": MessageLookupByLibrary.simpleMessage("60일 전"),
      "ui_status_today": MessageLookupByLibrary.simpleMessage("오늘"),
      "ui_status_api": MessageLookupByLibrary.simpleMessage("API"),
      "ui_status_database": MessageLookupByLibrary.simpleMessage("데이터베이스"),
      "ui_status_auth": MessageLookupByLibrary.simpleMessage("로그인"),
      "ui_status_incidents": MessageLookupByLibrary.simpleMessage("최근 장애"),
      "ui_status_no_incidents":
          MessageLookupByLibrary.simpleMessage("최근 60일 동안 장애가 없습니다."),
      "ui_status_ongoing": MessageLookupByLibrary.simpleMessage("진행 중"),
      "ui_status_no_data": MessageLookupByLibrary.simpleMessage("데이터 없음"),
      "ui_status_details": MessageLookupByLibrary.simpleMessage("세부 정보"),
      "ui_status_footnote": MessageLookupByLibrary.simpleMessage(
          "Kyron은 실행 중일 때 5분마다 스스로를 점검합니다. 회색으로 표시된 날에는 점검이 없었습니다."),
      "ui_status_unavailable":
          MessageLookupByLibrary.simpleMessage("가동 기록을 아직 사용할 수 없습니다."),
      "ui_status_degraded":
          MessageLookupByLibrary.simpleMessage("일부 시스템에 문제가 있습니다"),
      "ui_dm_voice": MessageLookupByLibrary.simpleMessage("음성 메시지 녹음"),
      "voice_ready_send": MessageLookupByLibrary.simpleMessage("보낼 준비 완료"),
      "ui_dm_quote_gone":
          MessageLookupByLibrary.simpleMessage("해당 메시지는 더 이상 없습니다."),
      "ui_dm_quote_open": MessageLookupByLibrary.simpleMessage("메시지로 이동"),
      "ui_dm_quote_voice": MessageLookupByLibrary.simpleMessage("음성 메시지"),
      "ui_liked_by_author": MessageLookupByLibrary.simpleMessage("작성자가 좋아함"),
      "ui_add_photo_or_clip":
          MessageLookupByLibrary.simpleMessage("사진 또는 클립 추가"),
      "ui_dm_info_media": MessageLookupByLibrary.simpleMessage("미디어"),
      "ui_dm_info_voice_notes": MessageLookupByLibrary.simpleMessage("음성 메시지"),
      "ui_dm_info_chat": MessageLookupByLibrary.simpleMessage("채팅"),
      "ui_dm_info_wallpaper": MessageLookupByLibrary.simpleMessage("배경화면"),
      "ui_dm_info_mute_row": MessageLookupByLibrary.simpleMessage("알림 끄기"),
      "ui_dm_info_mute_detail":
          MessageLookupByLibrary.simpleMessage("이 대화에 대한 알림을 더 이상 받지 않습니다"),
      "ui_dm_info_block_detail":
          MessageLookupByLibrary.simpleMessage("상대방이 더 이상 메시지를 보낼 수 없습니다"),
      "ui_dm_wallpaper_none": MessageLookupByLibrary.simpleMessage("없음"),
      "ui_dm_wallpaper_photo": MessageLookupByLibrary.simpleMessage("사진"),
      "ui_dm_unmuted": MessageLookupByLibrary.simpleMessage("알림을 다시 켰습니다."),
      "ui_dm_remove_failed":
          MessageLookupByLibrary.simpleMessage("삭제하지 못했습니다. 다시 시도하세요."),
      "ui_dm_info_profile": MessageLookupByLibrary.simpleMessage("프로필"),
      "ui_dm_unmute": MessageLookupByLibrary.simpleMessage("알림 켜기"),
      "ui_dm_info_no_media":
          MessageLookupByLibrary.simpleMessage("공유한 사진과 클립이 여기에 표시됩니다."),
      "ui_dm_info_see_all": MessageLookupByLibrary.simpleMessage("모두 보기"),
      "ui_dm_media_tab": MessageLookupByLibrary.simpleMessage("사진 및 클립"),
      "ui_dm_wallpaper_sample_theirs":
          MessageLookupByLibrary.simpleMessage("채팅이 이렇게 보입니다."),
      "ui_dm_wallpaper_sample_mine":
          MessageLookupByLibrary.simpleMessage("좋아 보여요."),
      "ui_wallpaper_mist": MessageLookupByLibrary.simpleMessage("안개"),
      "ui_wallpaper_dusk": MessageLookupByLibrary.simpleMessage("해질녘"),
      "ui_wallpaper_sage": MessageLookupByLibrary.simpleMessage("세이지"),
      "ui_wallpaper_sand": MessageLookupByLibrary.simpleMessage("모래"),
      "ui_wallpaper_dots": MessageLookupByLibrary.simpleMessage("도트"),
      "ui_dm_wallpaper_apply": MessageLookupByLibrary.simpleMessage("적용"),
      "ui_dm_wallpaper_current": MessageLookupByLibrary.simpleMessage("현재"),
      "ui_dm_link_card_remove":
          MessageLookupByLibrary.simpleMessage("미리보기 없이 보내기"),
      "ui_share_search": MessageLookupByLibrary.simpleMessage("검색"),
      "ui_share_post": MessageLookupByLibrary.simpleMessage("게시"),
      "ui_share_note": MessageLookupByLibrary.simpleMessage("메시지 작성…"),
      "ui_share_send": MessageLookupByLibrary.simpleMessage("보내기"),
      "ui_share_sent": MessageLookupByLibrary.simpleMessage("전송됨"),
      "ui_share_some_failed":
          MessageLookupByLibrary.simpleMessage("전송했지만 일부에게는 보내지 못했어요."),
      "ui_share_failed":
          MessageLookupByLibrary.simpleMessage("보내지 못했어요. 다시 시도해 주세요."),
      "ui_follower_one": MessageLookupByLibrary.simpleMessage("팔로워"),
      "ui_dm_filter": MessageLookupByLibrary.simpleMessage("필터"),
      "ui_dm_filter_all": MessageLookupByLibrary.simpleMessage("전체"),
      "ui_dm_filter_unread": MessageLookupByLibrary.simpleMessage("읽지 않음"),
      "ui_dm_filter_unanswered": MessageLookupByLibrary.simpleMessage("답장 안 함"),
      "ui_dm_hidden": MessageLookupByLibrary.simpleMessage("숨김"),
      "ui_dm_hidden_none": MessageLookupByLibrary.simpleMessage("숨긴 대화가 없어요"),
      "ui_dm_hidden_none_detail": MessageLookupByLibrary.simpleMessage(
          "목록에서 지운 대화는 다시 꺼내고 싶을 때를 위해 여기에 있어요."),
      "ui_dm_hide_detail": MessageLookupByLibrary.simpleMessage(
          "숨김으로 옮겨져요. 상대방의 대화는 그대로 남고, 둘 중 한 명이 다시 메시지를 보내면 돌아와요."),
      "ui_dm_restore": MessageLookupByLibrary.simpleMessage("되돌리기"),
      "ui_dm_restored": MessageLookupByLibrary.simpleMessage("목록으로 돌아왔어요."),
      "ui_dm_search_none":
          MessageLookupByLibrary.simpleMessage("일치하는 대화가 없어요."),
      "ui_dm_unanswered_none":
          MessageLookupByLibrary.simpleMessage("답장을 기다리는 대화가 없어요"),
      "ui_dm_unanswered_none_detail":
          MessageLookupByLibrary.simpleMessage("모든 대화가 내 메시지로 끝나 있어요."),
      "ui_dm_preview_photo": MessageLookupByLibrary.simpleMessage("사진"),
      "ui_dm_preview_photos": MessageLookupByLibrary.simpleMessage("사진"),
      "ui_dm_preview_video": MessageLookupByLibrary.simpleMessage("동영상"),
      "ui_dm_preview_gif": MessageLookupByLibrary.simpleMessage("GIF"),
      "ui_dm_preview_none": MessageLookupByLibrary.simpleMessage("아직 메시지가 없어요"),
      "ui_dm_you_prefix": MessageLookupByLibrary.simpleMessage("나:"),
      "ui_dm_yesterday": MessageLookupByLibrary.simpleMessage("어제"),
      "ui_dm_settings": MessageLookupByLibrary.simpleMessage("메시지"),
      "ui_dm_settings_open": MessageLookupByLibrary.simpleMessage("메시지 설정"),
      "ui_dm_settings_privacy": MessageLookupByLibrary.simpleMessage("개인정보 보호"),
      "ui_dm_read_receipts": MessageLookupByLibrary.simpleMessage("읽음 확인"),
      "ui_dm_read_receipts_detail": MessageLookupByLibrary.simpleMessage(
          "끄면 상대방은 내가 메시지를 읽었는지 알 수 없고, 나도 상대방이 읽었는지 알 수 없어요."),
      "ui_dm_typing_setting": MessageLookupByLibrary.simpleMessage("입력 중 표시"),
      "ui_dm_typing_setting_detail":
          MessageLookupByLibrary.simpleMessage("내가 입력 중이라는 것이 상대방에게 보여요."),
      "ui_dm_link_previews": MessageLookupByLibrary.simpleMessage("링크 미리보기"),
      "ui_dm_link_previews_detail": MessageLookupByLibrary.simpleMessage(
          "미리보기를 만들기 위해 보내는 링크를 내 휴대폰이 열어요. 그래서 사이트는 내 휴대폰의 요청을 보게 돼요. Kyron 서버는 링크를 절대 보지 않아요."),
      "ui_dm_settings_notifications":
          MessageLookupByLibrary.simpleMessage("메시지 알림"),
      "ui_dm_settings_e2ee": MessageLookupByLibrary.simpleMessage(
          "메시지는 종단 간 암호화되어 있어요. Kyron은 읽을 수 없고, 여기서 바꾸는 어떤 설정도 그걸 바꾸지 않아요."),
      "ui_dm_new_to": MessageLookupByLibrary.simpleMessage("받는 사람:"),
      "ui_dm_new_recent": MessageLookupByLibrary.simpleMessage("최근"),
      "ui_dm_new_people": MessageLookupByLibrary.simpleMessage("사람"),
      "ui_dm_new_nobody":
          MessageLookupByLibrary.simpleMessage("그 이름의 사용자가 없어요."),
      "ui_push_test": MessageLookupByLibrary.simpleMessage("테스트 알림 보내기"),
      "ui_push_test_off": MessageLookupByLibrary.simpleMessage(
          "Kyron 서버가 아직 알림을 보내도록 설정되지 않아 알림이 도착할 수 없어요. 문제는 저희 쪽에 있고 휴대폰 문제가 아니에요."),
      "ui_push_test_no_device": MessageLookupByLibrary.simpleMessage(
          "이 휴대폰은 알림에 등록되어 있지 않아요. 휴대폰 설정에서 Kyron 알림이 허용되어 있는지 확인한 뒤 다시 시도해 주세요."),
      "ui_push_test_rejected": MessageLookupByLibrary.simpleMessage(
          "이 휴대폰으로 알림을 보내지 못했어요. 1분 뒤에 다시 시도해 주세요."),
      "ui_push_test_sent":
          MessageLookupByLibrary.simpleMessage("보냈어요. 몇 초 안에 도착할 거예요."),
      "ui_push_working":
          MessageLookupByLibrary.simpleMessage("알림이 정상적으로 작동해요."),
      "ui_community_no_posts":
          MessageLookupByLibrary.simpleMessage("아직 게시물이 없어요"),
      "ui_community_new": MessageLookupByLibrary.simpleMessage("새 커뮤니티"),
      "ui_community_name": MessageLookupByLibrary.simpleMessage("이름"),
      "ui_community_address_hint":
          MessageLookupByLibrary.simpleMessage("주소는 이름으로 만들어져요."),
      "ui_community_address": MessageLookupByLibrary.simpleMessage("주소:"),
      "ui_community_new_detail": MessageLookupByLibrary.simpleMessage(
          "내가 소유자가 돼요. 사진, 배너, 운영자는 만든 뒤 커뮤니티 페이지에서 추가할 수 있어요."),
      "ui_community_settings_home": MessageLookupByLibrary.simpleMessage("홈"),
      "ui_community_in_home":
          MessageLookupByLibrary.simpleMessage("커뮤니티 게시물을 홈에 표시"),
      "ui_community_in_home_detail": MessageLookupByLibrary.simpleMessage(
          "내 커뮤니티의 게시물이 홈에도 표시돼요. 끄면 여기 커뮤니티에만 남고, 각 커뮤니티에 새 소식이 표시돼요."),
      "ui_community_settings_list":
          MessageLookupByLibrary.simpleMessage("내 목록"),
      "ui_community_counts": MessageLookupByLibrary.simpleMessage("새 게시물 수"),
      "ui_community_counts_detail": MessageLookupByLibrary.simpleMessage(
          "마지막으로 연 뒤 각 커뮤니티에 새 게시물이 몇 개인지 표시해요."),
      "ui_community_settings_running":
          MessageLookupByLibrary.simpleMessage("내가 운영하는 커뮤니티"),
      "ui_community_running_none_detail":
          MessageLookupByLibrary.simpleMessage("내가 만들었거나 운영하는 커뮤니티가 여기에 표시돼요."),
      "ui_community_role_owner": MessageLookupByLibrary.simpleMessage("소유자"),
      "ui_community_role_moderator":
          MessageLookupByLibrary.simpleMessage("운영자"),
      "ui_community_filter_new": MessageLookupByLibrary.simpleMessage("새 게시물"),
      "ui_community_filter_running":
          MessageLookupByLibrary.simpleMessage("내가 운영 중"),
      "ui_community_settings_open":
          MessageLookupByLibrary.simpleMessage("커뮤니티 설정"),
      "ui_community_discover": MessageLookupByLibrary.simpleMessage("둘러보기"),
      "ui_community_search_none":
          MessageLookupByLibrary.simpleMessage("일치하는 커뮤니티가 없어요."),
      "ui_community_new_none": MessageLookupByLibrary.simpleMessage("새 소식 없음"),
      "ui_community_new_none_detail":
          MessageLookupByLibrary.simpleMessage("모든 커뮤니티가 마지막으로 본 그대로예요."),
      "ui_community_running_none":
          MessageLookupByLibrary.simpleMessage("아직 운영하는 커뮤니티가 없어요"),
      "ui_community_discover_none":
          MessageLookupByLibrary.simpleMessage("더 가입할 커뮤니티가 없어요"),
      "ui_community_discover_none_detail": MessageLookupByLibrary.simpleMessage(
          "Kyron의 모든 커뮤니티에 가입했어요. 새로 만들어 보세요."),
      "ui_community_discover_search_detail":
          MessageLookupByLibrary.simpleMessage(
              "다른 단어로 찾아보거나, 그 이름으로 커뮤니티를 만들어 보세요."),
      "ui_community_write": MessageLookupByLibrary.simpleMessage("글쓰기"),
      "ui_community_members": MessageLookupByLibrary.simpleMessage("멤버:"),
      "ui_toast_posted": MessageLookupByLibrary.simpleMessage("게시됨"),
      "ui_toast_view": MessageLookupByLibrary.simpleMessage("보기"),
      "ui_toast_open": MessageLookupByLibrary.simpleMessage("열기"),
      "ui_dm_online": MessageLookupByLibrary.simpleMessage("온라인"),
      "ui_dm_show_online": MessageLookupByLibrary.simpleMessage("온라인 상태 표시"),
      "ui_dm_show_online_detail": MessageLookupByLibrary.simpleMessage(
          "메시지를 주고받는 사람들은 내가 Kyron을 열어 두는 동안 초록 점을 봐요. 끄면 나도 상대방의 초록 점을 볼 수 없어요."),
      "ui_explore_search": MessageLookupByLibrary.simpleMessage("사람 및 게시물 검색"),
      "ui_explore_communities":
          MessageLookupByLibrary.simpleMessage("가입할 만한 커뮤니티"),
      "ui_explore_grid_empty":
          MessageLookupByLibrary.simpleMessage("아직 볼 것이 없어요"),
      "ui_explore_grid_empty_detail":
          MessageLookupByLibrary.simpleMessage("사람들이 올린 사진과 클립이 여기에 표시됩니다."),
      "ui_follow": MessageLookupByLibrary.simpleMessage("팔로우"),
      "ui_delete_account": MessageLookupByLibrary.simpleMessage("계정 삭제"),
      "ui_delete_account_intro": MessageLookupByLibrary.simpleMessage(
          "Kyron 계정이 영구적으로 삭제됩니다. 되돌릴 수 없어요."),
      "ui_delete_account_posts":
          MessageLookupByLibrary.simpleMessage("프로필, 게시물, 답글, 좋아요, 리포스트"),
      "ui_delete_account_messages": MessageLookupByLibrary.simpleMessage(
          "다른 사람에게 보낸 메시지를 포함한 모든 메시지와 그 안의 사진 및 음성 메시지"),
      "ui_delete_account_people":
          MessageLookupByLibrary.simpleMessage("팔로워, 내가 팔로우하는 사람, 설정"),
      "ui_delete_account_communities": MessageLookupByLibrary.simpleMessage(
          "내가 만든 커뮤니티는 가장 오래 활동한 운영자나 멤버에게 넘어갑니다. 다른 사람이 없는 커뮤니티는 닫힙니다."),
      "ui_delete_account_confirm_title":
          MessageLookupByLibrary.simpleMessage("계정을 삭제할까요?"),
      "ui_delete_account_confirm_detail":
          MessageLookupByLibrary.simpleMessage("삭제된 내용은 다시 되돌릴 수 없어요."),
      "ui_delete_account_done":
          MessageLookupByLibrary.simpleMessage("계정이 삭제되었습니다."),
      "ui_dm_deleted_account": MessageLookupByLibrary.simpleMessage("삭제된 계정"),
      "ui_dm_deleted_account_detail": MessageLookupByLibrary.simpleMessage(
          "이 계정은 삭제되어 더 이상 메시지를 보낼 수 없습니다."),
      "ui_login_google_hint": MessageLookupByLibrary.simpleMessage(
          "Google로 가입하셨나요? 대신 ‘Google로 로그인’을 사용하세요."),
      "ar_lens_not_loaded":
          MessageLookupByLibrary.simpleMessage("렌즈를 불러올 수 없습니다."),
      "ar_could_not_record":
          MessageLookupByLibrary.simpleMessage("동영상을 녹화할 수 없습니다."),
      "ar_lens_left_out": MessageLookupByLibrary.simpleMessage(
          "이 동영상에 렌즈를 추가할 수 없어 촬영한 그대로 게시됩니다."),
      "ar_composer_full":
          MessageLookupByLibrary.simpleMessage("게시물에 첨부할 수 있는 파일 수가 이미 최대입니다."),
      "ar_applying_lens": MessageLookupByLibrary.simpleMessage("렌즈를 추가하는 중…"),
      "ar_flash": MessageLookupByLibrary.simpleMessage("플래시"),
      "ar_record_video": MessageLookupByLibrary.simpleMessage("동영상 녹화"),
      "ar_mode_photo": MessageLookupByLibrary.simpleMessage("사진"),
      "ar_mode_video": MessageLookupByLibrary.simpleMessage("동영상"),
      "googleSignInCancelled":
          MessageLookupByLibrary.simpleMessage("Google 로그인이 취소되었습니다."),
      "analytics_gifts": MessageLookupByLibrary.simpleMessage("선물"),
      "analytics_no_gifts_yet":
          MessageLookupByLibrary.simpleMessage("아직 이 게시물에 선물을 보낸 사람이 없습니다."),
      "analytics_gift": MessageLookupByLibrary.simpleMessage("선물"),
      "analytics_gifts_label": MessageLookupByLibrary.simpleMessage("선물"),
      "analytics_coins": MessageLookupByLibrary.simpleMessage("코인"),
      "analytics_sender": MessageLookupByLibrary.simpleMessage("보낸 사람"),
      "analytics_senders": MessageLookupByLibrary.simpleMessage("보낸 사람"),
      "analytics_test_coins":
          MessageLookupByLibrary.simpleMessage("테스트 코인: 아직 출금할 수 없습니다."),
      "ui_saved": MessageLookupByLibrary.simpleMessage("저장됨"),
      "ui_saved_tab_posts": MessageLookupByLibrary.simpleMessage("게시물"),
      "ui_saved_tab_comments": MessageLookupByLibrary.simpleMessage("댓글"),
      "ui_view_more_replies": MessageLookupByLibrary.simpleMessage("답글 더 보기"),
      "ui_edited": MessageLookupByLibrary.simpleMessage("수정됨"),
      "ui_more": MessageLookupByLibrary.simpleMessage("더보기"),
      "ui_following": MessageLookupByLibrary.simpleMessage("팔로잉"),
      "ui_sort_top": MessageLookupByLibrary.simpleMessage("인기"),
      "ui_sort_recent": MessageLookupByLibrary.simpleMessage("최신"),
      "ui_sort_comments":
          MessageLookupByLibrary.simpleMessage("댓글 정렬: \$order"),
      "ui_notif_gift":
          MessageLookupByLibrary.simpleMessage("님이 내 게시물에 선물을 보냈습니다"),
      "ui_notif_gift_comment":
          MessageLookupByLibrary.simpleMessage("님이 내 댓글에 \$gift을(를) 보냈습니다"),
      "ui_notif_gift_named":
          MessageLookupByLibrary.simpleMessage("님이 내 게시물에 \$gift을(를) 보냈습니다"),
      "ui_gift_title": MessageLookupByLibrary.simpleMessage("선물 보내기"),
      "ui_edit_post": MessageLookupByLibrary.simpleMessage("게시물 수정"),
      "ui_edit_post_left":
          MessageLookupByLibrary.simpleMessage("앞으로 \$n분 동안 수정할 수 있습니다"),
      "ui_save": MessageLookupByLibrary.simpleMessage("저장"),
      "ui_feed_tag_detail":
          MessageLookupByLibrary.simpleMessage("#\$tab에 아직 게시된 글이 없습니다."),
      "ui_gift_pick": MessageLookupByLibrary.simpleMessage("선물을 고르세요"),
      "ui_gift_not_enough": MessageLookupByLibrary.simpleMessage("코인이 부족합니다"),
      "ui_gift_test_notice": MessageLookupByLibrary.simpleMessage(
          "테스트 코인: 구매할 수 없으며 현금 가치가 없습니다."),
      "ui_gift_refills_on":
          MessageLookupByLibrary.simpleMessage("\$date에 충전됩니다."),
      "ui_gift_one_coin": MessageLookupByLibrary.simpleMessage("1코인"),
      "ui_gift_coins": MessageLookupByLibrary.simpleMessage("\$count코인"),
      "ui_gift_balance": MessageLookupByLibrary.simpleMessage("\$coins 보유 중"),
      "ui_gift_send_named": MessageLookupByLibrary.simpleMessage("\$gift 보내기"),
      "ui_gift_sent_named": MessageLookupByLibrary.simpleMessage("\$gift 보냄"),
      "ui_retry": MessageLookupByLibrary.simpleMessage("다시 시도"),
      "ui_edit_post_detail":
          MessageLookupByLibrary.simpleMessage("게시 후 15분 동안"),
      "ui_post_edited": MessageLookupByLibrary.simpleMessage("수정됨"),
      "ui_could_not_load_saved_comments":
          MessageLookupByLibrary.simpleMessage("저장한 댓글을 불러올 수 없습니다"),
      "ui_no_saved_comments":
          MessageLookupByLibrary.simpleMessage("저장한 댓글이 없습니다"),
      "ui_no_saved_comments_detail": MessageLookupByLibrary.simpleMessage(
          "댓글 아래의 보관 아이콘을 탭하면 여기에 저장됩니다. 저장한 내용은 나만 볼 수 있습니다."),
      "ui_replying_to": MessageLookupByLibrary.simpleMessage("\$name님에게 답글"),
      "ui_copy": MessageLookupByLibrary.simpleMessage("복사"),
      "ui_search": MessageLookupByLibrary.simpleMessage("검색"),
      "ui_select_all": MessageLookupByLibrary.simpleMessage("모두 선택"),
      "ui_gifts_count": MessageLookupByLibrary.simpleMessage("선물 \$count개"),
      "ui_gifts_count_one": MessageLookupByLibrary.simpleMessage("선물 1개"),
      "ui_feed_more_failed":
          MessageLookupByLibrary.simpleMessage("게시물을 더 불러올 수 없습니다."),
      "ui_reminders": MessageLookupByLibrary.simpleMessage("알림"),
      "ui_reminders_detail": MessageLookupByLibrary.simpleMessage(
          "자리를 비운 사이의 새 소식과 코인이 다시 채워졌을 때 알려 드려요. 하루에 한 번까지."),
      "ui_gifts_title": MessageLookupByLibrary.simpleMessage("선물"),
      "ui_gifts_from_one": MessageLookupByLibrary.simpleMessage("1명에게서"),
      "ui_gifts_from_people":
          MessageLookupByLibrary.simpleMessage("\$count명에게서"),
      "ui_top_gifter": MessageLookupByLibrary.simpleMessage("최고 선물러"),
      "ui_gifts_load_failed":
          MessageLookupByLibrary.simpleMessage("선물을 보낸 사람을 불러올 수 없습니다."),
      "ui_whats_new": MessageLookupByLibrary.simpleMessage("새로운 기능"),
      "ui_whats_new_version":
          MessageLookupByLibrary.simpleMessage("Kyron \$version"),
      "ui_got_it": MessageLookupByLibrary.simpleMessage("확인"),
      "ui_check_in_thanks":
          MessageLookupByLibrary.simpleMessage("감사합니다. 모든 답변을 읽고 있어요."),
      "ui_check_in_title":
          MessageLookupByLibrary.simpleMessage("지금까지 Kyron 어떠세요?"),
      "ui_check_in_detail":
          MessageLookupByLibrary.simpleMessage("테스트 \$day일째예요. 한 번만 탭하면 돼요."),
      "ui_check_in_hint":
          MessageLookupByLibrary.simpleMessage("고치거나 추가했으면 하는 게 있나요? (선택)"),
      "ui_send": MessageLookupByLibrary.simpleMessage("보내기"),
      "ui_not_now": MessageLookupByLibrary.simpleMessage("나중에"),
      "ui_back_again_to_leave":
          MessageLookupByLibrary.simpleMessage("뒤로를 한 번 더 누르면 Kyron이 종료됩니다"),
      "ui_confirm_its_you_title": MessageLookupByLibrary.simpleMessage("본인 확인"),
      "ui_confirm_its_you_password":
          MessageLookupByLibrary.simpleMessage("계정을 삭제하려면 비밀번호를 입력하세요."),
      "ui_confirm_its_you_google":
          MessageLookupByLibrary.simpleMessage("계정을 삭제하려면 Google로 다시 로그인하세요."),
      "ui_confirm_its_you_failed":
          MessageLookupByLibrary.simpleMessage("잘 되지 않았어요. 확인하고 다시 시도하세요."),
      "ui_browser_leave_title":
          MessageLookupByLibrary.simpleMessage("이 페이지가 다른 앱을 열려고 합니다"),
      "ui_browser_leave_detail":
          MessageLookupByLibrary.simpleMessage("{scheme} 링크를 열려고 합니다."),
      "ui_about_build": MessageLookupByLibrary.simpleMessage("빌드"),
      "ui_about_cache_size":
          MessageLookupByLibrary.simpleMessage("캐시된 이미지와 파일 {size}"),
      "ui_about_freed": MessageLookupByLibrary.simpleMessage("{size} 확보됨"),
      "ui_about_measuring": MessageLookupByLibrary.simpleMessage("측정 중…"),
      "ui_about_nothing_to_clear":
          MessageLookupByLibrary.simpleMessage("지울 것이 없습니다"),
      "ui_about_storage": MessageLookupByLibrary.simpleMessage("저장 공간"),
      "ui_about_version": MessageLookupByLibrary.simpleMessage("버전 {version}"),
      "ui_blocked_tab": MessageLookupByLibrary.simpleMessage("차단됨"),
      "ui_composer_posting_as_you":
          MessageLookupByLibrary.simpleMessage("내 이름으로 게시"),
      "ui_composer_uploads_failed": MessageLookupByLibrary.simpleMessage(
          "첨부 파일이 업로드되지 않았어요. 하나를 탭해 다시 시도하거나 삭제하세요."),
      "ui_email_change_failed":
          MessageLookupByLibrary.simpleMessage("이메일을 변경하지 못했어요. 다시 시도하세요."),
      "ui_email_changes_after_link":
          MessageLookupByLibrary.simpleMessage("보내 드린 링크를 열면 주소가 변경됩니다."),
      "ui_email_check_link":
          MessageLookupByLibrary.simpleMessage("{email}에서 확인 링크를 확인하세요."),
      "ui_email_enter": MessageLookupByLibrary.simpleMessage("이메일 주소를 입력하세요."),
      "ui_email_invalid":
          MessageLookupByLibrary.simpleMessage("이메일 주소 형식이 아닌 것 같아요."),
      "ui_email_same": MessageLookupByLibrary.simpleMessage("이미 내 이메일 주소예요."),
      "ui_feedback_bug_hint": MessageLookupByLibrary.simpleMessage(
          "무엇을 했고, 무엇을 기대했으며, 대신 무슨 일이 일어났는지."),
      "ui_feedback_idea_example":
          MessageLookupByLibrary.simpleMessage("프로필에 게시물을 고정하고 싶어요"),
      "ui_feedback_idea_hint":
          MessageLookupByLibrary.simpleMessage("원하는 것과 그걸로 할 수 있게 될 일."),
      "ui_feedback_idea_label":
          MessageLookupByLibrary.simpleMessage("도움이 될 만한 것"),
      "ui_feedback_kind_bug": MessageLookupByLibrary.simpleMessage("문제"),
      "ui_feedback_kind_idea": MessageLookupByLibrary.simpleMessage("아이디어"),
      "ui_feedback_kind_question": MessageLookupByLibrary.simpleMessage("질문"),
      "ui_feedback_privacy": MessageLookupByLibrary.simpleMessage(
          "이 내용은 Kyron 팀만 읽어요. 이메일로 답할 수 있도록 계정과 함께, 그리고 사용 중인 앱 버전과 함께 전송돼요. 계정을 삭제하면 이것도 삭제됩니다."),
      "ui_feedback_question_example":
          MessageLookupByLibrary.simpleMessage("단어를 뮤트하려면?"),
      "ui_feedback_question_hint":
          MessageLookupByLibrary.simpleMessage("하려는 일과 막힌 부분."),
      "ui_feedback_question_label":
          MessageLookupByLibrary.simpleMessage("내 질문"),
      "ui_feedback_unreachable": MessageLookupByLibrary.simpleMessage(
          "Kyron에 연결할 수 없어요. 연결을 확인하고 다시 시도하세요. 아직 아무것도 작성되지 않아서 잃어버린 건 없어요."),
      "ui_log_clear": MessageLookupByLibrary.simpleMessage("지우기"),
      "ui_log_empty_detail": MessageLookupByLibrary.simpleMessage(
          "실패한 요청과 기타 주목할 만한 이벤트가 여기에 표시돼요."),
      "ui_muted_tab": MessageLookupByLibrary.simpleMessage("뮤트됨"),
      "ui_muted_words_empty": MessageLookupByLibrary.simpleMessage(
          "위에 단어나 태그를 추가하세요. 그걸 포함한 게시물은 피드에 나타나지 않아요."),
      "ui_muted_words_intro": MessageLookupByLibrary.simpleMessage(
          "이 중 하나라도 포함한 게시물은 피드에 나타나지 않아요. 대소문자는 구분하지 않으며, 단어는 더 긴 단어 안에서도 일치하므로 “spoiler”는 “spoilers”도 걸러요."),
      "ui_nobody_blocked": MessageLookupByLibrary.simpleMessage("차단한 사람이 없어요"),
      "ui_nobody_blocked_detail": MessageLookupByLibrary.simpleMessage(
          "차단하면 서로에게 보이지 않아요. 상대 프로필의 메뉴에서 차단할 수 있어요."),
      "ui_nobody_muted": MessageLookupByLibrary.simpleMessage("뮤트한 사람이 없어요"),
      "ui_nobody_muted_detail": MessageLookupByLibrary.simpleMessage(
          "계정을 뮤트하면 알리지 않고 그 게시물을 숨겨요. 상대 프로필이나 게시물의 메뉴에서 뮤트할 수 있어요."),
      "ui_password": MessageLookupByLibrary.simpleMessage("비밀번호"),
      "ui_password_mismatch": MessageLookupByLibrary.simpleMessage("일치하지 않아요."),
      "ui_password_other_devices": MessageLookupByLibrary.simpleMessage(
          "이 기기에서는 로그인 상태가 유지돼요. 다른 기기에서는 로그아웃됩니다."),
      "ui_password_too_short":
          MessageLookupByLibrary.simpleMessage("8자 이상 입력하세요."),
      "ui_password_update_failed":
          MessageLookupByLibrary.simpleMessage("비밀번호를 업데이트하지 못했어요. 다시 시도하세요."),
      "ui_password_updated":
          MessageLookupByLibrary.simpleMessage("비밀번호가 업데이트되었어요."),
      "ui_profile_did_copied": MessageLookupByLibrary.simpleMessage("DID 복사됨"),
      "ui_profile_empty_likes": MessageLookupByLibrary.simpleMessage(
          "좋아요한 게시물은 나만 볼 수 있도록 여기에 보관돼요."),
      "ui_profile_empty_media_mine":
          MessageLookupByLibrary.simpleMessage("아직 사진이나 클립을 게시하지 않았어요."),
      "ui_profile_empty_media_other": MessageLookupByLibrary.simpleMessage(
          "{name} 님은 아직 사진이나 클립을 게시하지 않았어요."),
      "ui_profile_empty_posts_mine":
          MessageLookupByLibrary.simpleMessage("게시하는 모든 것이 여기에 표시돼요."),
      "ui_profile_empty_posts_other":
          MessageLookupByLibrary.simpleMessage("{name} 님은 아직 아무것도 게시하지 않았어요."),
      "ui_profile_load_failed_mine":
          MessageLookupByLibrary.simpleMessage("내 프로필을 불러올 수 없어요"),
      "ui_profile_load_failed_other":
          MessageLookupByLibrary.simpleMessage("@{handle}을(를) 불러올 수 없어요"),
      "ui_pw_rule_length": MessageLookupByLibrary.simpleMessage("최소 8자"),
      "ui_pw_rule_lower": MessageLookupByLibrary.simpleMessage("소문자 (a–z)"),
      "ui_pw_rule_number": MessageLookupByLibrary.simpleMessage("숫자 하나 이상"),
      "ui_pw_rule_symbol": MessageLookupByLibrary.simpleMessage("기호 (!@#…)"),
      "ui_pw_rule_upper": MessageLookupByLibrary.simpleMessage("대문자 (A–Z)"),
      "ui_report_entries": MessageLookupByLibrary.simpleMessage(
          "최근 기록 {count}개. 보내기 전에 정보 › 시스템 로그에서 확인하세요."),
      "ui_report_privacy": MessageLookupByLibrary.simpleMessage(
          "이 내용은 Kyron 팀만 읽어요. 후속 조치를 할 수 있도록 계정과 함께 전송돼요. 함께 전송되는 내용을 정확히 보려면 먼저 정보 › 시스템 로그에서 로그를 읽어 보세요."),
      "ui_report_sent": MessageLookupByLibrary.simpleMessage("보냈어요. 감사합니다."),
      "ui_report_sent_number": MessageLookupByLibrary.simpleMessage(
          "보냈어요. 감사합니다. 신고 번호는 #{number}예요."),
      "ui_report_what_went_wrong":
          MessageLookupByLibrary.simpleMessage("무엇이 잘못되었나요?"),
      "ui_settings_about_help":
          MessageLookupByLibrary.simpleMessage("버전, 정책, 상태 및 시스템 로그"),
      "ui_settings_autoplay_help":
          MessageLookupByLibrary.simpleMessage("스크롤할 때 동영상이 자동으로 재생되지 않게 하기"),
      "ui_settings_did_help":
          MessageLookupByLibrary.simpleMessage("나의 탈중앙화 식별자"),
      "ui_settings_moderation": MessageLookupByLibrary.simpleMessage("운영 관리"),
      "ui_settings_moderation_help":
          MessageLookupByLibrary.simpleMessage("검토를 기다리는 신고와 이의 제기"),
      "ui_settings_muted_words_help":
          MessageLookupByLibrary.simpleMessage("이것이 포함된 게시물을 피드에서 제외"),
      "ui_settings_not_signed_in":
          MessageLookupByLibrary.simpleMessage("로그인하지 않음"),
      "ui_settings_notifications_help":
          MessageLookupByLibrary.simpleMessage("알림 설정"),
      "ui_settings_privacy_safety":
          MessageLookupByLibrary.simpleMessage("개인정보 보호 및 안전"),
      "ui_settings_standing_help":
          MessageLookupByLibrary.simpleMessage("내 계정에 대한 결정과 이의 제기"),
      "ui_settings_text_size_help":
          MessageLookupByLibrary.simpleMessage("글자 크기 조정"),
      "ui_settings_your_account": MessageLookupByLibrary.simpleMessage("내 계정"),
      "ui_soon_lens_detail": MessageLookupByLibrary.simpleMessage(
          "AR 렌즈 촬영과 게시는 아직 개발 중이에요. 촬영한 내용이 아직 저장되지 않으므로 카메라는 닫혀 있어요."),
      "ui_soon_lens_heading":
          MessageLookupByLibrary.simpleMessage("렌즈는 아직 준비되지 않았어요"),
      "ui_soon_lens_title": MessageLookupByLibrary.simpleMessage("AR 렌즈"),
      "ui_soon_live_detail": MessageLookupByLibrary.simpleMessage(
          "라이브 방송에는 Kyron이 아직 운영하지 않는 미디어 서버가 필요해요. 지금 방송을 시작하면 아무도 들어올 수 없는 방에 있게 돼요. 음성 게시물 녹음은 지금도 가능해요."),
      "ui_soon_live_heading":
          MessageLookupByLibrary.simpleMessage("라이브는 아직 준비되지 않았어요"),
      "ui_soon_live_title": MessageLookupByLibrary.simpleMessage("라이브 방송"),
      "ui_soon_poll_detail": MessageLookupByLibrary.simpleMessage(
          "투표에는 선택지를 저장하고 표를 셀 곳이 필요해요. 아직 마련되지 않아서 오늘 게시한 투표는 모든 응답을 잃게 돼요."),
      "ui_soon_poll_heading":
          MessageLookupByLibrary.simpleMessage("투표는 아직 준비되지 않았어요"),
      "ui_soon_poll_title": MessageLookupByLibrary.simpleMessage("투표"),
      "ui_soon_write_instead":
          MessageLookupByLibrary.simpleMessage("대신 텍스트 게시물 쓰기"),
      "ui_status_check_again": MessageLookupByLibrary.simpleMessage("다시 확인"),
      "ui_status_detail": MessageLookupByLibrary.simpleMessage("세부 정보"),
      "ui_status_mirror": MessageLookupByLibrary.simpleMessage("미러 테이블"),
      "ui_status_not_right":
          MessageLookupByLibrary.simpleMessage("Kyron이 응답했지만 무언가 이상해요."),
      "ui_status_round_trip": MessageLookupByLibrary.simpleMessage("왕복 시간"),
      "ui_support_ask": MessageLookupByLibrary.simpleMessage("질문하기"),
      "ui_support_ask_detail":
          MessageLookupByLibrary.simpleMessage("내 계정이나 기능 사용법에 대해"),
      "ui_support_by_email": MessageLookupByLibrary.simpleMessage("이메일로"),
      "ui_support_crash_detail":
          MessageLookupByLibrary.simpleMessage("Kyron이 중단된 경우: 앱 로그를 함께 보내요"),
      "ui_support_in_app": MessageLookupByLibrary.simpleMessage("앱에서"),
      "ui_support_intro": MessageLookupByLibrary.simpleMessage(
          "여기에서 Kyron 팀에 연락하세요. 계정과 함께 비공개로 전달되며, 계정의 이메일 주소로 답장해 드려요."),
      "ui_support_no_mail": MessageLookupByLibrary.simpleMessage(
          "메일 앱이 열리지 않았어요. {address}이(가) 복사되었어요."),
      "ui_support_privacy": MessageLookupByLibrary.simpleMessage("개인정보와 내 데이터"),
      "ui_support_report": MessageLookupByLibrary.simpleMessage("문제 신고"),
      "ui_support_report_detail":
          MessageLookupByLibrary.simpleMessage("무언가 고장 났거나 제대로 작동하지 않아요"),
      "ui_support_report_hint": MessageLookupByLibrary.simpleMessage(
          "게시물이나 계정을 신고하려면 해당 메뉴를 사용하세요. 그래야 어느 것인지 정확히 알 수 있어요."),
      "ui_support_safety": MessageLookupByLibrary.simpleMessage("안전 및 악용"),
      "ui_support_status_detail":
          MessageLookupByLibrary.simpleMessage("Kyron이 모두에게 안 되는지, 나에게만 안 되는지"),
      "ui_text_size_large": MessageLookupByLibrary.simpleMessage("크게"),
      "ui_text_size_larger": MessageLookupByLibrary.simpleMessage("더 크게"),
      "ui_text_size_medium": MessageLookupByLibrary.simpleMessage("보통"),
      "ui_text_size_preview":
          MessageLookupByLibrary.simpleMessage("Kyron은 읽을 가치가 있는 말을 하는 곳이에요."),
      "ui_text_size_small": MessageLookupByLibrary.simpleMessage("작게"),
      "ui_theme_dark_detail": MessageLookupByLibrary.simpleMessage("항상 어둡게"),
      "ui_theme_dim": MessageLookupByLibrary.simpleMessage("흐리게"),
      "ui_theme_dim_detail":
          MessageLookupByLibrary.simpleMessage("검정 대신 청회색인 더 부드러운 어두운 테마"),
      "ui_theme_light_detail": MessageLookupByLibrary.simpleMessage("항상 밝게"),
      "ui_theme_system_detail":
          MessageLookupByLibrary.simpleMessage("휴대폰의 라이트/다크 설정 따르기"),
      "ui_unblock": MessageLookupByLibrary.simpleMessage("차단 해제"),
      "ui_unmute": MessageLookupByLibrary.simpleMessage("뮤트 해제"),
      "ui_verify_about": MessageLookupByLibrary.simpleMessage("당신은 누구인가요"),
      "ui_verify_about_help":
          MessageLookupByLibrary.simpleMessage("검토자가 알아야 할 내용을 직접 적어 주세요."),
      "ui_verify_about_hint":
          MessageLookupByLibrary.simpleMessage("여기와 제 사이트에서 새에 관한 글을 써요."),
      "ui_verify_add_link": MessageLookupByLibrary.simpleMessage("링크 추가"),
      "ui_verify_again":
          MessageLookupByLibrary.simpleMessage("{date}부터 다시 신청할 수 있어요."),
      "ui_verify_ask": MessageLookupByLibrary.simpleMessage("인증 신청"),
      "ui_verify_before": MessageLookupByLibrary.simpleMessage("신청하기 전에"),
      "ui_verify_cat_creator": MessageLookupByLibrary.simpleMessage("크리에이터"),
      "ui_verify_cat_journalist": MessageLookupByLibrary.simpleMessage("기자"),
      "ui_verify_cat_org": MessageLookupByLibrary.simpleMessage("단체 또는 브랜드"),
      "ui_verify_cat_other": MessageLookupByLibrary.simpleMessage("기타"),
      "ui_verify_cat_public": MessageLookupByLibrary.simpleMessage("공인"),
      "ui_verify_denied":
          MessageLookupByLibrary.simpleMessage("신청 {number}이(가) 승인되지 않았어요"),
      "ui_verify_done": MessageLookupByLibrary.simpleMessage("인증되었어요"),
      "ui_verify_edit_profile": MessageLookupByLibrary.simpleMessage("프로필 수정"),
      "ui_verify_email_enter_code":
          MessageLookupByLibrary.simpleMessage("6자리 코드를 입력하세요"),
      "ui_verify_email_resend_in":
          MessageLookupByLibrary.simpleMessage("{seconds}초 후 코드 다시 보내기"),
      "ui_verify_email_sent_to":
          MessageLookupByLibrary.simpleMessage("{email}(으)로 보냈어요"),
      "ui_verify_email_verify": MessageLookupByLibrary.simpleMessage("인증"),
      "ui_verify_hero": MessageLookupByLibrary.simpleMessage("Kyron에서 인증받으세요"),
      "ui_verify_hero_1": MessageLookupByLibrary.simpleMessage("Kyron에서"),
      "ui_verify_hero_2": MessageLookupByLibrary.simpleMessage("인증을"),
      "ui_verify_hero_3": MessageLookupByLibrary.simpleMessage("받으세요."),
      "ui_verify_intro": MessageLookupByLibrary.simpleMessage(
          "배지는 Kyron 팀의 누군가가 이 계정이 본인임을 확인했다는 뜻이에요. 노출이 늘어나지 않으며 판매하지 않아요."),
      "ui_verify_keeps": MessageLookupByLibrary.simpleMessage(
          "이름이 유지되는 동안 배지도 유지돼요. 이름을 바꾸면 누군가 새 이름을 확인할 때까지 배지가 사라져요."),
      "ui_verify_link_first":
          MessageLookupByLibrary.simpleMessage("확인할 수 있는 곳"),
      "ui_verify_link_more": MessageLookupByLibrary.simpleMessage("다른 링크"),
      "ui_verify_links_help": MessageLookupByLibrary.simpleMessage(
          "이 Kyron 계정이 내 것임을 보여 주는 사이트나 다른 프로필: 거기에 Kyron 이름이나 프로필 링크를 올려 주세요. Kyron은 신분증을 요구하지 않아요."),
      "ui_verify_load_failed":
          MessageLookupByLibrary.simpleMessage("내 상태를 불러올 수 없어요"),
      "ui_verify_need_ticks": MessageLookupByLibrary.simpleMessage(
          "신청하려면 위의 모든 항목에 체크 표시가 있어야 해요."),
      "ui_verify_req_age":
          MessageLookupByLibrary.simpleMessage("가입한 지 {days}일 이상 된 계정"),
      "ui_verify_req_bio": MessageLookupByLibrary.simpleMessage("나를 소개하는 자기소개"),
      "ui_verify_req_name": MessageLookupByLibrary.simpleMessage("프로필에 내 이름"),
      "ui_verify_req_photo": MessageLookupByLibrary.simpleMessage("프로필 사진"),
      "ui_verify_req_standing":
          MessageLookupByLibrary.simpleMessage("최근 {days}일 동안 기록 없음"),
      "ui_verify_sent":
          MessageLookupByLibrary.simpleMessage("보냈어요. 담당자가 살펴볼 거예요."),
      "ui_verify_since": MessageLookupByLibrary.simpleMessage("{date}부터."),
      "ui_verify_step_ask": MessageLookupByLibrary.simpleMessage("신청"),
      "ui_verify_step_ask_detail":
          MessageLookupByLibrary.simpleMessage("나에 대한 소개와\n이를 증명할 링크"),
      "ui_verify_step_badge": MessageLookupByLibrary.simpleMessage("배지"),
      "ui_verify_step_badge_detail":
          MessageLookupByLibrary.simpleMessage("내 이름 옆,\n어디에서나 표시"),
      "ui_verify_step_check": MessageLookupByLibrary.simpleMessage("사람이\n확인"),
      "ui_verify_step_check_detail":
          MessageLookupByLibrary.simpleMessage("팀원이\n링크를 확인"),
      "ui_verify_title": MessageLookupByLibrary.simpleMessage("인증"),
      "ui_verify_waiting":
          MessageLookupByLibrary.simpleMessage("신청 {number}을(를) 담당자가 검토 중이에요"),
      "ui_verify_waiting_detail": MessageLookupByLibrary.simpleMessage(
          "{date}에 {category}(으)로 보냈어요. 결정되면 알림을 받게 돼요."),
      "ui_verify_withdraw": MessageLookupByLibrary.simpleMessage("신청 철회"),
      "ui_verify_withdrawn": MessageLookupByLibrary.simpleMessage("신청을 철회했어요."),
      "ui_voice_finish_failed":
          MessageLookupByLibrary.simpleMessage("녹음을 마치지 못했어요: {error}"),
      "ui_voice_limit": MessageLookupByLibrary.simpleMessage("최대 10분."),
      "ui_voice_listening": MessageLookupByLibrary.simpleMessage("듣는 중…"),
      "ui_voice_no_mic": MessageLookupByLibrary.simpleMessage(
          "녹음하려면 Kyron에 마이크 사용 권한이 필요해요. 기기 설정에서 허용할 수 있어요."),
      "ui_voice_start_failed":
          MessageLookupByLibrary.simpleMessage("녹음을 시작하지 못했어요: {error}"),
      "ui_2fa_title": MessageLookupByLibrary.simpleMessage("2단계 로그인"),
      "ui_2fa_help": MessageLookupByLibrary.simpleMessage("스태프 도구용 인증 코드"),
      "ui_2fa_intro": MessageLookupByLibrary.simpleMessage(
          "스태프 도구는 로그인과 함께 인증 앱의 코드도 요구합니다. 도난당한 비밀번호만으로는 사용할 수 없도록 하기 위해서입니다."),
      "ui_2fa_on": MessageLookupByLibrary.simpleMessage("2단계 로그인이 켜져 있습니다."),
      "ui_2fa_remove": MessageLookupByLibrary.simpleMessage("삭제"),
      "ui_2fa_set_up": MessageLookupByLibrary.simpleMessage("설정"),
      "ui_2fa_scan": MessageLookupByLibrary.simpleMessage(
          "인증 앱으로 이것을 스캔하거나 아래 키를 입력하세요. 가능하면 앱 두 개에 추가하세요. 하나뿐인 앱을 잃어버리면 지원팀에 삭제를 요청해야 합니다."),
      "ui_2fa_key": MessageLookupByLibrary.simpleMessage("설정 키"),
      "ui_2fa_copied": MessageLookupByLibrary.simpleMessage("설정 키를 복사했습니다"),
      "ui_2fa_confirm": MessageLookupByLibrary.simpleMessage("확인"),
      "ui_2fa_failed":
          MessageLookupByLibrary.simpleMessage("설정을 시작할 수 없습니다. 다시 시도하세요."),
      "ui_2fa_wrong": MessageLookupByLibrary.simpleMessage(
          "코드가 맞지 않습니다. 휴대전화의 시간을 확인하고 다시 시도하세요."),
      "ui_2fa_code": MessageLookupByLibrary.simpleMessage("6자리 코드"),
      "ui_2fa_enter": MessageLookupByLibrary.simpleMessage("인증 앱의 코드를 입력하세요"),
      "ui_2fa_verify": MessageLookupByLibrary.simpleMessage("확인"),
      "ui_password_breached": MessageLookupByLibrary.simpleMessage(
          "이 비밀번호는 데이터 유출에서 발견되어 공격자가 가장 먼저 시도하는 비밀번호 중 하나입니다. 다른 비밀번호를 선택하세요."),
      "ui_wallet_title": MessageLookupByLibrary.simpleMessage("지갑"),
      "ui_wallet_spendable": MessageLookupByLibrary.simpleMessage("사용 가능한 코인"),
      "ui_wallet_received": MessageLookupByLibrary.simpleMessage("선물로 얻은 총수익"),
      "ui_wallet_qualifying":
          MessageLookupByLibrary.simpleMessage("요건을 충족한 선물 수익(지급 심사 전)"),
      "ui_wallet_available_earnings":
          MessageLookupByLibrary.simpleMessage("지급 보류 및 예약 후 사용 가능한 금액"),
    };

final messageLookup = MessageLookup();
