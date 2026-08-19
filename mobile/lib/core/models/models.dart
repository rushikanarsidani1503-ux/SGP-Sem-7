/// Plain Dart model classes for Phase 1 (dummy-data driven UI).
/// These mirror the eventual SQLAlchemy/Pydantic schemas from the backend
/// so wiring up FastAPI in later phases requires minimal changes.

class AppUser {
  final String id;
  final String name;
  final String email;
  AppUser({required this.id, required this.name, required this.email});
}

class Doctor {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final List<String> availableSlots;
  final String bio;
  final bool isDemo;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.availableSlots,
    required this.bio,
    this.isDemo = true,
  });
}

class Appointment {
  final String id;
  final Doctor doctor;
  final DateTime dateTime;
  final String status; // Upcoming, Completed, Cancelled

  Appointment({required this.id, required this.doctor, required this.dateTime, required this.status});
}

class SymptomAssessment {
  final String id;
  final DateTime date;
  final List<String> symptoms;
  final String predictedCondition;
  final double confidence;
  final String riskLevel;

  SymptomAssessment({
    required this.id,
    required this.date,
    required this.symptoms,
    required this.predictedCondition,
    required this.confidence,
    required this.riskLevel,
  });
}

class ImageAnalysis {
  final String id;
  final DateTime date;
  final String imagePath;
  final String prediction;
  final double confidence;
  final String riskLevel;

  ImageAnalysis({
    required this.id,
    required this.date,
    required this.imagePath,
    required this.prediction,
    required this.confidence,
    required this.riskLevel,
  });
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime time;

  ChatMessage({required this.id, required this.text, required this.isUser, required this.time});
}

class HealthReport {
  final String id;
  final String title;
  final DateTime date;
  final String type; // Symptom / Image / Combined

  HealthReport({required this.id, required this.title, required this.date, required this.type});
}

class Medication {
  final String id;
  final String name;
  final String dose;
  final String time;
  final String frequency;

  Medication({required this.id, required this.name, required this.dose, required this.time, required this.frequency});
}

class FamilyProfile {
  final String id;
  final String name;
  final String relation; // Self, Parent, Child, Other

  FamilyProfile({required this.id, required this.name, required this.relation});
}
