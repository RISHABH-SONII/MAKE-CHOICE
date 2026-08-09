class DiagnosisModel {
  String problem;
  String id;

  DiagnosisModel(this.problem, this.id);
}

class DiagnosisModel2 {
  String problem;
  String? id;

  DiagnosisModel2(this.problem, {this.id});
}

class PollData {
  String image;
  String title;

  PollData(this.image, this.title);
}
