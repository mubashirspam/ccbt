import 'package:material_ui/material_ui.dart';
import '../model/model.dart';
import '../repository/option_template_repository.dart';
import '../utils/api_response.dart';

class OptionTemplateProvider extends ChangeNotifier {
  final _repository = OptionTemplateRepository();

  ApiResponse<List<AnswerOptionTemplateItem>> _allTemplatesResponse =
      ApiResponse.idle();
  ApiResponse<NormalResponse> _currentTemplateResponse = ApiResponse.idle();

  ApiResponse<List<AnswerOptionTemplateItem>> get allTemplatesResponse =>
      _allTemplatesResponse;
  ApiResponse<NormalResponse> get currentTemplateResponse =>
      _currentTemplateResponse;

  // Fetch all templates
  Future<void> fetchAllTemplatesItem() async {
    _allTemplatesResponse = ApiResponse.loading();
    notifyListeners();
    _allTemplatesResponse = await _repository.getAllAnswerOptionTemplatesItem();
    notifyListeners();
  }

  Future<bool> createTemplateItem(AnswerOptionTemplateItem template) async {
    _currentTemplateResponse = ApiResponse.loading();
    notifyListeners();
    _currentTemplateResponse =
        await _repository.createAnswerOptionTemplateItem(template);
    notifyListeners();
    return _currentTemplateResponse.isSuccess;
  }

  Future<bool> updateTemplateItem(AnswerOptionTemplateItem template) async {
    _currentTemplateResponse = ApiResponse.loading();
    notifyListeners();
    _currentTemplateResponse =
        await _repository.updateAnswerOptionTemplateItem(template);
    notifyListeners();
    return _currentTemplateResponse.isSuccess;
  }

  Future<bool> deleteTemplateItem(String id) async {
    _currentTemplateResponse = ApiResponse.loading();
    notifyListeners();
    _currentTemplateResponse =
        await _repository.deleteAnswerOptionTemplateItem(id);
    notifyListeners();
    return _currentTemplateResponse.isSuccess;
  }

  Future<int?> createTemplate(AnswerOptionTemplate template) async {
    _currentTemplateResponse = ApiResponse.loading();
    notifyListeners();
    _currentTemplateResponse =
        await _repository.createAnswerOptionTemplate(template);
    notifyListeners();
    if (_currentTemplateResponse.isSuccess) {
      return _currentTemplateResponse.data?.data['id'];
    }
    return null;
  }

  Future<bool> updateTemplate(AnswerOptionTemplate template) async {
    _currentTemplateResponse = ApiResponse.loading();
    notifyListeners();
    _currentTemplateResponse =
        await _repository.updateAnswerOptionTemplate(template);
    notifyListeners();
    return _currentTemplateResponse.isSuccess;
  }

  Future<bool> deleteTemplate(String id) async {
    _currentTemplateResponse = ApiResponse.loading();
    notifyListeners();
    _currentTemplateResponse = await _repository.deleteAnswerOptionTemplate(id);
    notifyListeners();
    return _currentTemplateResponse.isSuccess;
  }
}
