import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/admin_flow/admin_flow_binding.dart';
import 'package:make_choice/screen/admin_flow/admin_request_screen.dart';
import 'package:make_choice/screen/afterCreatePollScreen/aft_create_poll_binding.dart';
import 'package:make_choice/screen/afterCreatePollScreen/after_create_poll.dart';
import 'package:make_choice/screen/allsymptoms/allsymptoms_bindings.dart';
import 'package:make_choice/screen/allsymptoms/allsymptoms_screen.dart';
import 'package:make_choice/screen/answer_module/answer_binding.dart';
import 'package:make_choice/screen/answer_module/answer_screen.dart';
import 'package:make_choice/screen/career_module/career_binding.dart';
import 'package:make_choice/screen/career_module/career_screen.dart';
import 'package:make_choice/screen/chnge_pass_sc/chnge_pass_binding.dart';
import 'package:make_choice/screen/chnge_pass_sc/chnge_pass_screen.dart';
import 'package:make_choice/screen/choice_screen/choice_binding.dart';
import 'package:make_choice/screen/choice_screen/choice_screen.dart';
import 'package:make_choice/screen/choose_concern_module/choose-concern-binding.dart';
import 'package:make_choice/screen/choose_concern_module/choose_concern_screen.dart';
import 'package:make_choice/screen/compatibility_graph_screen/compatibility_graph_binding.dart';
import 'package:make_choice/screen/compatibility_graph_screen/compatibility_graph_screen.dart';
import 'package:make_choice/screen/compatibility_module/compatibility_binding.dart';
import 'package:make_choice/screen/compatibility_module/compatibility_screen.dart';
import 'package:make_choice/screen/create_poll_module/create_poll_binding.dart';
import 'package:make_choice/screen/create_poll_module/create_poll_screen.dart';
import 'package:make_choice/screen/dashboard%20screen/dashboard_binding.dart';
import 'package:make_choice/screen/dashboard%20screen/dashboard_screen.dart';
import 'package:make_choice/screen/diagnois_module/diagnose_chse_symptoms_binding.dart';
import 'package:make_choice/screen/diagnois_module/diagnose_flow_symptom_screen.dart';
import 'package:make_choice/screen/dialog%20screen/dialog_binding.dart';
import 'package:make_choice/screen/dialog%20screen/dialog_screen.dart';
import 'package:make_choice/screen/drug_withdrawal/drug_withdrawal_binding.dart';
import 'package:make_choice/screen/drug_withdrawal/drug_withdrawal_screen.dart';
import 'package:make_choice/screen/events_module/events_binding.dart';
import 'package:make_choice/screen/events_module/events_screen.dart';
import 'package:make_choice/screen/forgot_password_module/forgot_password_binding.dart';
import 'package:make_choice/screen/forgot_password_module/forgot_password_screen.dart';
import 'package:make_choice/screen/friends_family_module/friends_family_binding.dart';
import 'package:make_choice/screen/friends_family_module/friends_family_screen.dart';
import 'package:make_choice/screen/good_videos/good_video.dart';
import 'package:make_choice/screen/good_videos/good_video_binding.dart';
import 'package:make_choice/screen/google_calender/calender_binding.dart';
import 'package:make_choice/screen/google_calender/google_calender.dart';
import 'package:make_choice/screen/join_team_screen/join_team_binding.dart';
import 'package:make_choice/screen/join_team_screen/join_team_screen.dart';
import 'package:make_choice/screen/latest_personality_result/latest_personalities_binding.dart';
import 'package:make_choice/screen/latest_personality_result/latest_personalities_screen.dart';
import 'package:make_choice/screen/lets_begin_sc/lets_begin.dart';
import 'package:make_choice/screen/lets_begin_sc/lets_begin_binding.dart';
import 'package:make_choice/screen/login_module/login_binding.dart';
import 'package:make_choice/screen/login_module/login_screen.dart';
import 'package:make_choice/screen/making_choice/making_choice.dart';
import 'package:make_choice/screen/making_choice/making_choice_binding.dart';
import 'package:make_choice/screen/me_with_others/me_with_others.dart';
import 'package:make_choice/screen/me_with_others/me_with_others_binding.dart';
import 'package:make_choice/screen/persnality_des_screen/per_description_binding.dart';
import 'package:make_choice/screen/persnality_des_screen/per_description_screen.dart';
import 'package:make_choice/screen/poll_module/poll_binding.dart';
import 'package:make_choice/screen/poll_module/poll_screen.dart';
import 'package:make_choice/screen/post_answer_allques/post_allque_ans_binding.dart';
import 'package:make_choice/screen/post_answer_allques/post_allques_ans.dart';
import 'package:make_choice/screen/post_question/post_question_binding.dart';
import 'package:make_choice/screen/post_question/post_question_screen.dart';
import 'package:make_choice/screen/profile_screen/profile_bindings.dart';
import 'package:make_choice/screen/profile_screen/profile_screen.dart';
import 'package:make_choice/screen/prsnlityResultScreen/result_binding.dart';
import 'package:make_choice/screen/prsnlityResultScreen/result_screen.dart';
import 'package:make_choice/screen/question_screen/question_binding.dart';
import 'package:make_choice/screen/question_screen/question_screen.dart';
import 'package:make_choice/screen/signup%20screen/signup_binding.dart';
import 'package:make_choice/screen/signup%20screen/signup_screen.dart';
import 'package:make_choice/screen/solved_unsolved_issue_module/solve_unsolved_binding.dart';
import 'package:make_choice/screen/solved_unsolved_issue_module/solved_unsolved_screen.dart';
import 'package:make_choice/screen/splash%20screen/splash_binding.dart';
import 'package:make_choice/screen/splash%20screen/splash_screen.dart';
import 'package:make_choice/screen/treatment_screen/treatment_binding.dart';
import 'package:make_choice/screen/treatment_screen/treatment_screen.dart';
import 'package:make_choice/screen/who_am_i/who_am_i.dart';
import 'package:make_choice/screen/who_am_i/who_am_i_binding.dart';
import 'package:make_choice/screen/wht_r_your_symptoms/symptoms_sel_binding.dart';
import 'package:make_choice/screen/wht_r_your_symptoms/symptoms_selection_screen.dart';

import '../about me/about_me.dart';
import '../about me/about_me_binding.dart';

class AppPages {
  static const initialRoute = Routes.splashScreen;
  static final routes = [
    GetPage(name: Routes.splashScreen, page: () => SplashScreen(), binding: SplashBinding()),
    GetPage(name: Routes.signup, page: () => SignUpScreen(), binding: SignUpBinding()),
    GetPage(name: Routes.login, page: () => LoginScreen(), binding: LoginBinding()),
    GetPage(name: Routes.dashboard, page: () => DashboardScreen(), binding: DashboardBinding()),
    GetPage(name: Routes.dialogSc, page: () => DialogScreen(), binding: DialogBinding()),
    GetPage(name: Routes.diagnoseChooseSymptoms, page: () => ChooseSymptomsScreen(), binding: ChooseSymptomsBinding()),
    GetPage(name: Routes.allSymptoms, page: () => const AllSymptomsScreen(), binding: AllSymptomsbinding()),
    GetPage(name: Routes.chooseConcern, page: () => const ChooseConcernScreen(), binding: ChooseConcernBinding()),
    GetPage(name: Routes.choiceSc, page: () => ChoiceScreen(), binding: ChoiceBinding()),
    GetPage(name: Routes.drugWithdrawal, page: () => const DrugWithdrawalScreen(), binding: DrugWithdrawalBinding()),
    GetPage(name: Routes.postQuestion, page: () => const PostQuestionScreen(), binding: PostQuestionBinding()),
    GetPage(name: Routes.answerQues, page: () => AnswerScreen(), binding: AnswerBinding()),
    GetPage(name: Routes.whoAmIScreen, page: () => WhoAmIScreen(), binding: WhoAmIBinding()),
    GetPage(name: Routes.meWothers, page: () => MeWithOtherScreen(), binding: MeWithOtherBinding()),
    GetPage(name: Routes.events, page: () => const EventsScreen(), binding: EventsBinding()),
    GetPage(name: Routes.compatibility, page: () => CompatibilityScreen(), binding: CompatibilityBinding()),
    GetPage(name: Routes.frndsFmily, page: () =>  FriendsFamilyScreen(), binding: FriendsFamilyBinding()),
    GetPage(name: Routes.makingChoice, page: () => MakingChoiceScreen(), binding: MakingChoiceBinding()),
    GetPage(name: Routes.poll, page: () => PollScreen(), binding: PollBinding()),
    GetPage(name: Routes.createPoll, page: () => CreatePollScreen(), binding: CreatePollBinding()),
    GetPage(name: Routes.aftCreatePoll, page: () => AfterCreatePoll(), binding: AftCreatePollBinding()),
    GetPage(name: Routes.career, page: () => CareerScreen(), binding: CareerBinding()),
    GetPage(name: Routes.goodVideo, page: () => const GoodVideoScreen(), binding: GoodVideoBinding()),
    GetPage(name: Routes.profile, page: () => ProfileScreen(), binding: ProfileBindings()),
    GetPage(name: Routes.forget, page: () => ForgotPasswordScreen(), binding: ForgotPasswordBinding()),
    GetPage(name: Routes.question, page: () => QuestionScreen(), binding: QuestionScBinding()),
    GetPage(name: Routes.result, page: () => ResultScreen(), binding: ResultBinding()),
    GetPage(name: Routes.chngePass, page: () => ChngePassScreen(), binding: ChngePassBinding()),
    GetPage(name: Routes.begin, page: () => BeginScreen(), binding: LetsBeginBinding()),
    GetPage(name: Routes.symptomSelction, page: () => SymptomSelectionScreen(), binding: YourSymptomsBinding()),
    GetPage(name: Routes.treatmentSc, page: () => TreatmentScreen(), binding: TreatmentBinding()),
    GetPage(name: Routes.solvUnslve, page: () => const SolvedUnsolvedConcernScreen(), binding: SolveUnsolvedBinding()),
    GetPage(name: Routes.latestPrsnlty, page: () => LatestPersonalityResultScreen(), binding: LatestPersonalityResultBinding()),
    GetPage(name: Routes.compatibilityGraph, page: () => CompatibilityGraphScreen(), binding: CompatibilityGraphBinding()),
    GetPage(name: Routes.joinTeam, page: () => SelectTeamScreen(), binding: JoinTeamBinding()),
    GetPage(name: Routes.adminFlow, page: () => AdminRequestScreen(), binding: AdminFlowBinding()),
    GetPage(name: Routes.calnderSc, page: () => CalendarScreen(), binding: GoogleCalenderBinding()),
    GetPage(name: Routes.prsnltyDescriptionSc, page: () => PerDescriptionScreen(), binding: PerDescriptionBinding()),
    GetPage(name: Routes.allQueAnsSc, page: () => PostAllQuesAns(), binding: PostAllqueAnsBinding()),
    GetPage(name: Routes.aboutMe, page: () => Aboutme(), binding: AboutMeBinding()),
    // GetPage(name: Routes.BestCareerForMeGraphScreen, page: () => BestCareerForMeGraphScreen(), binding: null),
  ];
}
