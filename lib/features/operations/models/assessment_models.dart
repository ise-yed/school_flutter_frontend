double? _parseNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

String formatNumericScore(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  final s = value.toStringAsFixed(2);
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

class AssessmentType {
  AssessmentType._();

  static const String written = 'WRITTEN';
  static const String oral = 'ORAL';
  static const String quiz = 'QUIZ';
  static const String midterm = 'MIDTERM';
  static const String finalExam = 'FINAL';
  static const String homework = 'HOMEWORK';
  static const String practical = 'PRACTICAL';

  static const Map<String, String> labelsFa = {
    written: 'امتحان کتبی',
    oral: 'ارزشیابی شفاهی',
    quiz: 'کوییز / آزمون کلاسی',
    midterm: 'میان‌ترم',
    finalExam: 'پایان‌ترم',
    homework: 'تکلیف / پروژه',
    practical: 'عملی / آزمایشگاهی',
  };
}

class GradingType {
  GradingType._();

  static const String numeric = 'NUMERIC';
  static const String descriptive = 'DESCRIPTIVE';

  static const Map<String, String> labelsFa = {
    numeric: 'عددی',
    descriptive: 'توصیفی',
  };
}

class DescriptiveGrade {
  DescriptiveGrade._();

  static const String excellent = 'EXCELLENT';
  static const String good = 'GOOD';
  static const String acceptable = 'ACCEPTABLE';
  static const String needsEffort = 'NEEDS_EFFORT';

  static const Map<String, String> labelsFa = {
    excellent: 'خیلی خوب',
    good: 'خوب',
    acceptable: 'قابل قبول',
    needsEffort: 'نیاز به تلاش بیشتر',
  };
}

class AssessmentModel {
  final int id;
  final int classroom;
  final String classroomName;
  final String gradeTitle;
  final String subjectName;
  final String title;
  final String assessmentType;
  final String assessmentTypeDisplay;
  final String date;
  final String gradingType;
  final String gradingTypeDisplay;
  final double maxScore;
  final String description;
  final bool isPublishedToParents;
  final DateTime? publishedAt;
  final int gradedCount;
  final int absentCount;
  final int totalStudentsCount;
  final double? averageScore;
  final int? createdBy;
  final String? createdByName;
  final String? updatedByName;

  const AssessmentModel({
    required this.id,
    required this.classroom,
    required this.classroomName,
    required this.gradeTitle,
    required this.subjectName,
    required this.title,
    required this.assessmentType,
    required this.assessmentTypeDisplay,
    required this.date,
    required this.gradingType,
    required this.gradingTypeDisplay,
    required this.maxScore,
    required this.description,
    required this.isPublishedToParents,
    this.publishedAt,
    required this.gradedCount,
    required this.absentCount,
    required this.totalStudentsCount,
    this.averageScore,
    this.createdBy,
    this.createdByName,
    this.updatedByName,
  });

  bool get isNumeric => gradingType == GradingType.numeric;

  factory AssessmentModel.fromJson(Map<String, dynamic> json) {
    final type = (json['assessment_type'] ?? AssessmentType.written).toString();
    final gType = (json['grading_type'] ?? GradingType.numeric).toString();

    return AssessmentModel(
      id: (json['id'] as num).toInt(),
      classroom: (json['classroom'] as num).toInt(),
      classroomName: (json['classroom_name'] ?? '').toString(),
      gradeTitle: (json['grade_title'] ?? '').toString(),
      subjectName: (json['subject_name'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      assessmentType: type,
      assessmentTypeDisplay:
          json['assessment_type_display']?.toString() ??
          AssessmentType.labelsFa[type] ??
          type,
      date: (json['date'] ?? '').toString(),
      gradingType: gType,
      gradingTypeDisplay:
          json['grading_type_display']?.toString() ??
          GradingType.labelsFa[gType] ??
          gType,
      maxScore: _parseNullableDouble(json['max_score']) ?? 20.0,
      description: (json['description'] ?? '').toString(),
      isPublishedToParents: json['is_published_to_parents'] as bool? ?? false,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'].toString())
          : null,
      gradedCount: (json['graded_count'] as num?)?.toInt() ?? 0,
      absentCount: (json['absent_count'] as num?)?.toInt() ?? 0,
      totalStudentsCount: (json['total_students_count'] as num?)?.toInt() ?? 0,
      averageScore: _parseNullableDouble(json['average_score']),
      createdBy: (json['created_by'] as num?)?.toInt(),
      createdByName: json['created_by_name']?.toString(),
      updatedByName: json['updated_by_name']?.toString(),
    );
  }
}

class AssessmentSheetStudentItem {
  final int studentId;
  final String firstName;
  final String lastName;
  final String fullName;
  final String fatherName;
  final String nationalCode;
  final int? scoreId;
  double? score;
  String descriptiveGrade;
  bool isAbsent;
  String note;

  AssessmentSheetStudentItem({
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.fatherName,
    required this.nationalCode,
    this.scoreId,
    this.score,
    this.descriptiveGrade = '',
    this.isAbsent = false,
    this.note = '',
  });

  String get displayName =>
      fullName.trim().isNotEmpty ? fullName : '$firstName $lastName'.trim();

  factory AssessmentSheetStudentItem.fromJson(Map<String, dynamic> json) {
    final fName = (json['first_name'] ?? '').toString();
    final lName = (json['last_name'] ?? '').toString();
    final full = (json['full_name'] ?? '').toString().trim();

    return AssessmentSheetStudentItem(
      studentId: (json['student_id'] as num).toInt(),
      firstName: fName,
      lastName: lName,
      fullName: full.isNotEmpty ? full : '$fName $lName'.trim(),
      fatherName: (json['father_name'] ?? '').toString(),
      nationalCode: (json['national_code'] ?? '').toString(),
      scoreId: (json['score_id'] as num?)?.toInt(),
      score: _parseNullableDouble(json['score']),
      descriptiveGrade: (json['descriptive_grade'] ?? '').toString(),
      isAbsent: json['is_absent'] as bool? ?? false,
      note: (json['note'] ?? '').toString(),
    );
  }
}

class AssessmentSheetModel {
  final AssessmentModel assessment;
  final List<AssessmentSheetStudentItem> students;

  const AssessmentSheetModel({
    required this.assessment,
    required this.students,
  });

  factory AssessmentSheetModel.fromJson(Map<String, dynamic> json) {
    final rawStudents = json['students'] as List? ?? [];
    return AssessmentSheetModel(
      assessment: AssessmentModel.fromJson(
        Map<String, dynamic>.from(json['assessment'] as Map),
      ),
      students: rawStudents
          .whereType()
          .map(
            (e) => AssessmentSheetStudentItem.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
    );
  }
}

class AssessmentScoreModel {
  final int id;
  final int assessment;
  final String assessmentTitle;
  final String subjectName;
  final String assessmentType;
  final String assessmentTypeDisplay;
  final String assessmentDate;
  final String gradingType;
  final double maxScore;
  final int classroom;
  final String classroomName;
  final bool isPublishedToParents;
  final int student;
  final String studentFullName;
  final String fatherName;
  final String nationalCode;
  final double? score;
  final String descriptiveGrade;
  final String descriptiveGradeDisplay;
  final String displayResult;
  final bool isAbsent;
  final String note;
  final String? recordedByName;

  const AssessmentScoreModel({
    required this.id,
    required this.assessment,
    required this.assessmentTitle,
    required this.subjectName,
    required this.assessmentType,
    required this.assessmentTypeDisplay,
    required this.assessmentDate,
    required this.gradingType,
    required this.maxScore,
    required this.classroom,
    required this.classroomName,
    required this.isPublishedToParents,
    required this.student,
    required this.studentFullName,
    required this.fatherName,
    required this.nationalCode,
    this.score,
    required this.descriptiveGrade,
    required this.descriptiveGradeDisplay,
    required this.displayResult,
    required this.isAbsent,
    required this.note,
    this.recordedByName,
  });

  bool get isNumeric => gradingType == GradingType.numeric;

  factory AssessmentScoreModel.fromJson(Map<String, dynamic> json) {
    final type = (json['assessment_type'] ?? AssessmentType.written).toString();
    final desc = (json['descriptive_grade'] ?? '').toString();
    final parsedScore = _parseNullableDouble(json['score']);
    final parsedMax = _parseNullableDouble(json['max_score']) ?? 20.0;
    final absent = json['is_absent'] as bool? ?? false;

    String fallbackResult = 'ثبت‌نشده';
    if (absent) {
      fallbackResult = 'غایب در امتحان';
    } else if (json['grading_type'] == GradingType.descriptive) {
      fallbackResult =
          json['descriptive_grade_display']?.toString() ??
          DescriptiveGrade.labelsFa[desc] ??
          desc;
    } else if (parsedScore != null) {
      fallbackResult =
          '${formatNumericScore(parsedScore)} از ${formatNumericScore(parsedMax)}';
    }

    return AssessmentScoreModel(
      id: (json['id'] as num).toInt(),
      assessment: (json['assessment'] as num).toInt(),
      assessmentTitle: (json['assessment_title'] ?? '').toString(),
      subjectName: (json['subject_name'] ?? '').toString(),
      assessmentType: type,
      assessmentTypeDisplay:
          json['assessment_type_display']?.toString() ??
          AssessmentType.labelsFa[type] ??
          type,
      assessmentDate: (json['assessment_date'] ?? '').toString(),
      gradingType: (json['grading_type'] ?? GradingType.numeric).toString(),
      maxScore: parsedMax,
      classroom: (json['classroom'] as num?)?.toInt() ?? 0,
      classroomName: (json['classroom_name'] ?? '').toString(),
      isPublishedToParents: json['is_published_to_parents'] as bool? ?? false,
      student: (json['student'] as num).toInt(),
      studentFullName: (json['student_full_name'] ?? '').toString(),
      fatherName: (json['father_name'] ?? '').toString(),
      nationalCode: (json['national_code'] ?? '').toString(),
      score: parsedScore,
      descriptiveGrade: desc,
      descriptiveGradeDisplay:
          json['descriptive_grade_display']?.toString() ??
          DescriptiveGrade.labelsFa[desc] ??
          '',
      displayResult:
          (json['display_result']?.toString().trim().isNotEmpty ?? false)
          ? json['display_result'].toString()
          : fallbackResult,
      isAbsent: absent,
      note: (json['note'] ?? '').toString(),
      recordedByName: json['recorded_by_name']?.toString(),
    );
  }
}
