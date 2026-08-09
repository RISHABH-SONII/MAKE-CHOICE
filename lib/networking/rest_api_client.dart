import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:make_choice/networking/response/adminFlow/get_compatibility_by_userID/get_compatibility.dart';
import 'package:make_choice/networking/response/adminFlow/pending_req_response/pending_req_response.dart';
import 'package:make_choice/networking/response/adminFlow/remove_from_team/remove_user_response.dart';
import 'package:make_choice/networking/response/adminFlow/toggle_email_response/update_fromemail_response.dart';
import 'package:make_choice/networking/response/all_answer_of_que_response/all_ans_of_ques_response.dart';
import 'package:make_choice/networking/response/approve_requst_response/approve_request_response.dart';
import 'package:make_choice/networking/response/best_career_graph_responce/best_career_graph_responce.dart';
import 'package:make_choice/networking/response/career_response/career_response.dart';
import 'package:make_choice/networking/response/choiceRx_response/get_post_response.dart';
import 'package:make_choice/networking/response/create_poll_response/create_poll_response.dart';
import 'package:make_choice/networking/response/edit_profile_response/edit_profile_response.dart';
import 'package:make_choice/networking/response/forgetpass_response/forgot_password_response.dart';
import 'package:make_choice/networking/response/friends_family_graph_responce/friends_family_graph_responce.dart';
import 'package:make_choice/networking/response/getProfile_response/get_user_response.dart';
import 'package:make_choice/networking/response/get_poll_response/get_poll_response.dart';
import 'package:make_choice/networking/response/get_solve_unsolve_response/get_solve_unsolve_response.dart';
import 'package:make_choice/networking/response/good_link_response/good_link_response.dart';
import 'package:make_choice/networking/response/latest_personality_result_graph_responce/latest_personality_result_graph_responce.dart';
import 'package:make_choice/networking/response/like_dislike_response/like_dislike_response.dart';
import 'package:make_choice/networking/response/login_response/login_response.dart';
import 'package:make_choice/networking/response/signup_respnse/signup_response.dart';
import 'package:make_choice/networking/response/solve_issue_send_response/solve_issue_post_response.dart';
import 'package:make_choice/networking/response/test_result_response/test_result_response.dart';
import 'package:make_choice/networking/response/unsolve_issue_post_response/unsolve_issue_post_response.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:retrofit/retrofit.dart';

import '../utils/constant.dart';
import 'apis.dart';
import 'app_interceptor.dart';
import 'response/add_image_response/add_image_response.dart';
import 'response/adminFlow/all_user_response/all_user_list_response.dart';
import 'response/chngePass/chngePass_response.dart';
import 'response/choosed_concern_list_response/choose_concern_fromList_response.dart';
import 'response/display_poll_response/display_poll_response.dart';
import 'response/editPoll_response/edit_poll_response.dart';
import 'response/event_response/event_response.dart';
import 'response/finish_test_response/finish_test_response.dart';
import 'response/get_edit_poll_response/get_edit_poll_response.dart';
import 'response/get_post_question_response/get_post_question_response.dart';
import 'response/get_team_list_response/get_team_list_response.dart';
import 'response/leave_team_response/leave_team_response.dart';
import 'response/pending_req_response/pending_req_response.dart';
import 'response/persnality_des_response/persnality_des_response.dart';
import 'response/persnlty_list_response/prsnlty_list_response.dart';
import 'response/poll_list_response/get_poll_list_response.dart';
import 'response/post_answer_response/post_answer_response.dart';
import 'response/post_question_response/post_question_response.dart';
import 'response/sendByMe_req_response/sendByMe_req_response.dart';
import 'response/send_concern_response/send_concern_response.dart';
import 'response/send_jointeam_resq_response/send_requ_response.dart';
import 'response/send_mail_invite_response/send_mail_invite_response.dart';
import 'response/symptom_list_response/symptoms_list_response.dart';
import 'response/treatment_response/treatment_response.dart';
import 'response/what_r_ur_symptoms_response/what_r_ur_symptoms_response.dart';

part 'rest_api_client.g.dart';

@RestApi(baseUrl: AppConstant.BASE_URL)
abstract class RestApiClient {
  factory RestApiClient() {
    Dio dio = Dio(BaseOptions(
      contentType: "application/json",
    ));

    dio.options = BaseOptions(
        headers: {},
        receiveTimeout: const Duration(seconds: 60),
        connectTimeout: const Duration(seconds: 60));
    // dio.options.headers['accept'] = 'application/json';

    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger(
          requestBody: true,
          requestHeader: true,
          responseBody: true,
          responseHeader: true));
      dio.interceptors.add(CurlLoggerInterceptor());
    }
    dio.interceptors.add(InterceptorsWrapper(
      onResponse: (response, handler) {
        final contentType = response.headers.value('content-type') ?? '';
        if (contentType.contains('text/html')) {
          return handler.reject(
            DioException(
              requestOptions: response.requestOptions,
              response: response,
              type: DioExceptionType.badResponse,
              error:
                  'Server returned HTML instead of JSON (status: ${response.statusCode})',
            ),
          );
        }
        handler.next(response);
      },
    ));
    dio.interceptors.addAll({
      AppInterceptors(dio),
    });
    return _RestApiClient(dio);
  }

  @POST(Apis.logIn)
  Future<HttpResponse<LoginResponse>> loginApi(
      @Body() Map<String, dynamic> bodyData);

  @POST(Apis.frgtPswrd)
  Future<ForgotPasswordResponse> frgtPswrdApi(
      @Body() Map<String, dynamic> bodyData);

  @POST(Apis.signUp)
  Future<RegisterResponse> signUpApi(@Body() Map<String, dynamic> bodyData);

  @POST(Apis.resendActivationEmail)
  Future<RegisterResponse> resendActivationEmail(
      @Body() Map<String, dynamic> bodyData);

  @GET('${Apis.getUser}/{userId}')
  Future<HttpResponse<GetUserDetailResponse>> getUserDetail(
      @Header("Authorization") String token, @Path("userId") int userId);

  @POST("${Apis.editUser}/{userId}/edit")
  Future<HttpResponse<UpdateProfileResponse>> editUser(
      @Body() Map<String, dynamic> bodyData,
      @Path("userId") int userId,
      @Header("Authorization") String token);

  @POST('${Apis.chngePass}/{userId}')
  Future<HttpResponse<ChngePassResponse>> chngePass(
      @Body() Map<String, dynamic> bodyData,
      @Header("Authorization") String token,
      @Path("userId") int userId);

  @POST(Apis.takeTst)
  Future<dynamic> takeTestApi(@Body() Map<String, dynamic> bodyData);

  @POST(Apis.submitTest)
  Future<HttpResponse<FinishTestResponse>> submitTest(
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> bodyData,
  );

  @GET('${Apis.testRslt}/{id}')
  Future<TestResultResponse> getTestResult(
      @Header("Authorization") String token, @Path("id") int id);

  @GET(Apis.poll)
  Future<GetPollResponse> getPoll(
    @Header("Authorization") String token,
    @Query("status") String status,
    @Query("page") int page, // Added page as a query parameter
  );

  @GET(Apis.getPollList)
  Future<HttpResponse<GetPollListResponse>> getPollCreateList(
    @Header("Authorization") String token,
  );

  //create poll
  @POST("poll/new_poll")
  Future<HttpResponse<CreatePollResponse>> createPollApi(
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> data,
  );

  @POST('poll/upload')
  @MultiPart()
  Future<HttpResponse<AddImageResponse>> addImageApi(
      @Part(name: "image") File image, @Header("Authorization") String token);

  //get poll by id
  @GET("poll/{Id}")
  Future<HttpResponse<DisplayPollResponse>> getDisplayPollApi(
      @Path("Id") String id, @Header("Authorization") String token);

  //edit poll by id
  @POST("poll/edit/{Id}")
  Future<HttpResponse<EditPollResponse>> editPollApi(
    @Path("Id") int id,
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> data,
  );

  // getEditpoll
  @GET("poll/{Id}")
  Future<HttpResponse<GetEditPollResponse>> getEditPollApi(
      @Path("Id") int id, @Header("Authorization") String token);

  //best career list
  @GET(Apis.bestCareer)
  Future<HttpResponse<CareerResponse>> getCareer(
    @Header("Authorization") String token,
  );

  @GET("test/result/list")
  Future<HttpResponse<PersnalityListResponse>> getPrsnltyList(
      @Header("Authorization") String token);

  @GET("personality/category/{persnality}")
  Future<HttpResponse<PersnalityDescriptionResponse>> getprsnaltyDescription(
      @Path("persnality") String persnality,
      @Header("Authorization") String token);

  @GET(Apis.goodLink)
  Future<HttpResponse<GoodLinkResponse>> getGoodLinkApi();

  // event api

  @GET("home/events")
  Future<HttpResponse<EventsResponse>> getEventList(
      @Header("Authorization") String token);

  // friends and family flow api
  @GET("home/interUserCompatibility/{userId}")
  Future<HttpResponse<List<ApproveDataResponse>>> getApprovedData(
    @Path("userId") int userId,
    @Header("Authorization") String token,
  );

  @GET("home/pendingRequests/{userId}")
  Future<HttpResponse<List<PendingIncomingResponse>>> getPendingRequestApi(
    @Path("userId") int userId,
    @Header("Authorization") String token,
  );

  @GET("${Apis.sendByMeReq}/{userId}")
  Future<HttpResponse<List<SendByMeResponse>>> getSendbyMe(
      @Header("Authorization") String token, @Path("userId") int userId);

  @POST("home/interUserCompatibility/{userId}")
  Future<HttpResponse<SendMailInviteResponse>> sendMailInvite(
    @Path("userId") int userId,
    @Header("Authorization") String token,
    @Body() Map<String, String> bodyData,
  );

  //// concern flow apis----------
  //get syptom list based on the id we selected from and concern we select from the list
  @GET(Apis.symptomList)
  Future<HttpResponse<SymptomsListResponse>> getSymptomsList(
    @Header("Authorization") String token,
  );

  // send concern from concern flow with id
  @POST(Apis.sendCncrn)
  Future<HttpResponse<SendConcernResponse>> sendConcernId(
    @Header("Authorization") String token,
    @Body() Map<String, String> bodyData,
  );

  // fetch symptoms from the concern id which u will submit on concern flow . we selected from the dropdown
  @GET("ist/{issue_id}/symptoms")
  Future<HttpResponse<WhatRYourSymptomsResponse>> whtRYurSymptomsApi(
    @Path("issue_id") String issueID,
    @Header("Authorization") String token,
  );

  // send the concern id in this which we choose from the above upper api to get the treatment of symptoms
  @POST("ist/{issue_id}/symptoms")
  Future<HttpResponse<SendConcernResponse>> sendSelectedSymptoms(
    @Path("issue_id") String issueID,
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> bodyData,
  );

  // choosedConcerned list getting choosed symptom and rest unselected symptoms in this api
  @GET(Apis.choosedConcern)
  Future<HttpResponse<GetChooseSymptomListResponse>> getChoosedConcern(
    @Header("Authorization") String token,
  );

  //treatment api
  @GET("ist/issues/{issue_id}")
  Future<HttpResponse<TreatmentResponse>> getTreatmentApi(
    @Path("issue_id") String issueID,
    @Header("Authorization") String token,
  );

  // post question screen
  @POST("forum/posts/question")
  Future<HttpResponse<PostQuestionResponse>> postQuestion(
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> bodyData,
  );

  @GET("forum/posts/{post_id}")
  Future<HttpResponse<GetPostQuestionResponse>> getPostQuestionApi(
    @Path("post_id") String postID,
    @Header("Authorization") String token,
  );

  @POST("forum/posts/{post_id}/answer")
  Future<HttpResponse<PostAnswerResponse>> postAnswer(
    @Path("post_id") String postID,
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> bodyData,
  );

  @POST("ist/issues/{issue_id}/solve")
  Future<HttpResponse<SolveIssuePostResponse>> solveIssueApi(
    @Path("issue_id") String postID,
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> bodyData,
  );

  @POST("ist/issues/{issue_id}/unsolve")
  Future<HttpResponse<UnSolveIssuePostResponse>> unsolveIssueApi(
    @Path("issue_id") String postID,
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> bodyData,
  );

  @GET("ist/")
  Future<HttpResponse<SolveUnSolveResponse>> getSolveUnsolveIssue(
    @Header("Authorization") String token,
  );

  // choice rx screen get api
  @GET("forum/posts")
  Future<HttpResponse<GetPostResponse>> getPostData(
    @Query("cat") String cat,
    @Header("Authorization") String token,
    @Query("page") int page, // Added page as a query parameter
  );

  @GET("forum/posts/{postID}")
  Future<HttpResponse<AllAnswerOfQueResponse>> getAllAnswers(
    @Path("postID") int postID,
    @Header("Authorization") String token,
  );

  //likediske in choice rx
  @POST("forum/reaction")
  Future<LikeDislikeResponse> reactionApi(@Body() Map<String, dynamic> bodyData,
      @Header("Authorization") String token);

  //team list
  @GET("admin/users/{userId}/editTeam")
  Future<HttpResponse<TeamListResponse>> getTeamList(
      @Path("userId") int userId, @Header("Authorization") String token);

  // send request to join team
  @POST("admin/users/{userId}/editTeam")
  Future<HttpResponse<SendRequestResponse>> sendRequestJoinTeam(
    @Path("userId") int userId,
    @Header("Authorization") String token,
    @Body() Map<String, dynamic> bodyData,
  );

  //get leave team api
  @GET("admin/users/{userId}/leaveTeam")
  Future<HttpResponse<GetLeaveTeamResponse>> getLeaveTeam(
      @Path("userId") int userId, @Header("Authorization") String token);

  /////////////////////////////////////////////////////////
  /////// admin flow apis ///////////

  //get all userlist from this api who added in the team
  @GET("corporate/admin/users")
  Future<HttpResponse<AllUserListResponse>> getAllUserList(
      @Header("Authorization") String token);

  @GET("corporate/admin/pendingUsers")
  Future<HttpResponse<PendingReqResponse>> pendingUserRequest(
      @Header("Authorization") String token);

  @POST("corporate/admin/requestAction/{userId}/{flag}")
  Future<dynamic> acceptEmployeeRequest(@Path("userId") int userId,
      @Path("flag") int flag, @Header("Authorization") String token);

  @GET("admin/users/{userId}/leaveTeam")
  Future<HttpResponse<RemoveUserResponse>> removeTeam(
      @Path("userId") int userId, @Header("Authorization") String token);

  //toggle email update response
  @GET("corporate/admin/receiveMails/{userId}/{flag}")
  Future<UpdateToggle> updateEmailToggle(@Path("userId") int userId,
      @Path("flag") int flag, @Header("Authorization") String token);

  @GET("corporate/admin/compatibility/{userId}")
  Future<HttpResponse<CompatibilityResponse>> getCompatibilityById(
      @Path("userId") int userId, @Header("Authorization") String token);

  @GET('${Apis.bestCareere}/{userId}')
  Future<HttpResponse<BestCareerGraphResponce>> getBestCareerGraph(
      @Header("Authorization") String token, @Path("userId") int userId);

  @GET('${Apis.compatibilityFamilyFriends}/{userId}')
  Future<HttpResponse<FriendsFamilyGraphResponce>>
      getfriendsFamilyGraphScreenGraph(
          @Header("Authorization") String token, @Path("userId") int userId);

  @GET('${Apis.compatibilityResult}/{userId}')
  Future<HttpResponse<LatestPersonalityResultGraphResponse>>
      getLatestPersonalityResultGraphDataApi(
          @Header("Authorization") String token, @Path("userId") int userId);

  @POST(Apis.invitesAction)
  Future<HttpResponse> aproveInvitesActionApi(
    @Header("Authorization") String token,
    @Body() Map<String, String> bodyData,
  );

  @DELETE("profile/{userId}/delete")
  Future<HttpResponse> deleteAccountApi(
    @Path("userId") int userId,
    @Header("Authorization") String token,
  );
}

class CurlLoggerInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    try {
      final curl = _toCurl(options);
      print('┌' + '─' * 80);
      print('│ cURL Request:');
      print('├' + '─' * 80);
      for (final line in curl.split('\n')) {
        print('│ $line');
      }
      print('└' + '─' * 80);
    } catch (e) {
      print('Failed to generate cURL log: $e');
    }
    super.onRequest(options, handler);
  }

  String _toCurl(RequestOptions options) {
    final List<String> components = ['curl -i -X ${options.method}'];

    // Add headers
    options.headers.forEach((key, value) {
      if (key != 'cookie') {
        components.add('-H "$key: $value"');
      }
    });

    // Add request body data
    if (options.data != null) {
      final data = options.data;
      if (data is Map) {
        try {
          final jsonStr = json.encode(data);
          components.add('-d \'$jsonStr\'');
        } catch (_) {
          components.add('-d \'${data.toString()}\'');
        }
      } else if (data is FormData) {
        for (final field in data.fields) {
          components.add('-F "${field.key}=${field.value}"');
        }
        for (final file in data.files) {
          components.add('-F "${file.key}=@${file.value.filename}"');
        }
      } else {
        components.add('-d \'${data.toString()}\'');
      }
    }

    // Resolve URL with query params
    String url = '${options.baseUrl}${options.path}';
    if (options.queryParameters.isNotEmpty) {
      final query = Uri(
        queryParameters: options.queryParameters.map(
          (key, value) => MapEntry(key, value.toString()),
        ),
      ).query;
      url += '?$query';
    }
    components.add('"$url"');

    return components.join(' \\\n  ');
  }
}

