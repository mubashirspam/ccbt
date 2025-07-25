import 'dart:developer';

import '../model/model.dart';
import '../utils/utlis.dart';

class OptionTemplateRepository {
  static final OptionTemplateRepository _instance =
      OptionTemplateRepository._internal();
  factory OptionTemplateRepository() => _instance;
  OptionTemplateRepository._internal();

  // fetch all answer option templates
  Future<ApiResponse<List<AnswerOptionTemplateItem>>>
      getAllAnswerOptionTemplatesItem() async {
    final response =
        await ApiHelper.get<List<dynamic>>(epAnswerOptionTemplateItem);
    if (response.isSuccess && response.data != null) {
      final templates = response.data!
          .map((json) =>
              AnswerOptionTemplateItem.fromJson(json as Map<String, dynamic>))
          .toList();
      return ApiResponse.success(templates);
    }
    return ApiResponse.error(response.error!);
  }

  Future<ApiResponse<NormalResponse>> createAnswerOptionTemplateItem(
      AnswerOptionTemplateItem template) async {
    final response = await ApiHelper.post<Map<String, dynamic>>(
        epAnswerOptionTemplateItem, template.toJson());
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(NormalResponse(
        isSuccess: response.isSuccess,
        message: "Answer option template created successfully",
      ));
    }
    return ApiResponse.error(response.error!);
  }

  Future<ApiResponse<NormalResponse>> updateAnswerOptionTemplateItem(
      AnswerOptionTemplateItem template) async {
    final response = await ApiHelper.put<Map<String, dynamic>>(
        epAnswerOptionTemplateItem, template.toJson(true));
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(NormalResponse(
        isSuccess: response.isSuccess,
        message: "Answer option template updated successfully",
      ));
    }
    return ApiResponse.error(response.error!);
  }

  Future<ApiResponse<NormalResponse>> deleteAnswerOptionTemplateItem(
      String id) async {
    final response = await ApiHelper.get<Map<String, dynamic>>(
        "$epAnswerOptionTemplateItemDelete/$id");
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(NormalResponse(
        isSuccess: response.isSuccess,
        message: "Answer option template deleted successfully",
      ));
    }
    return ApiResponse.error(response.error!);
  }

  // create answer option template
  Future<ApiResponse<NormalResponse>> createAnswerOptionTemplate(
      AnswerOptionTemplate template) async {
    final response = await ApiHelper.post<Map<String, dynamic>>(
        epAnswerOptionTemplate, template.toJson());
    if (response.isSuccess && response.data != null) {
log(response.data.toString());
      return ApiResponse.success(NormalResponse(
        isSuccess: response.isSuccess,
        message: "Answer option template created successfully",
        data: response.data,
      ));
    }
    return ApiResponse.error(response.error!);
  }

  // update answer option template
  Future<ApiResponse<NormalResponse>> updateAnswerOptionTemplate(
      AnswerOptionTemplate template) async {
    final response = await ApiHelper.put<Map<String, dynamic>>(
        epAnswerOptionTemplate, template.toJson());
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(NormalResponse(
        isSuccess: response.isSuccess,
        message: "Answer option template updated successfully",
      ));
    }
    return ApiResponse.error(response.error!);
  }

  // delete answer option template
  Future<ApiResponse<NormalResponse>> deleteAnswerOptionTemplate(
      String id) async {
    final response = await ApiHelper.get<Map<String, dynamic>>(
        "$epAnswerOptionTemplateDelete/$id");
    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(NormalResponse(
        isSuccess: response.isSuccess,
        message: "Answer option template deleted successfully",
      ));
    }
    return ApiResponse.error(response.error!);
  }
}
