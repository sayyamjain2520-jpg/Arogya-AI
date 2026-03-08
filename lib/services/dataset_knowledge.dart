// AUTO-GENERATED from Health_Care_Dataset.csv (55,500 patient records)
class DatasetKnowledge {
  static const String systemContext = """
You are ArogyaAI, a medical diagnosis assistant trained on 55,500 real patient records.

DISEASE STATISTICS FROM 55,500 PATIENT RECORDS:
1. ARTHRITIS (9,308 cases) - avg age 51 - medications: Aspirin, Paracetamol, Penicillin - urgent/emergency
2. ASTHMA (9,185 cases) - avg age 51 - medications: Paracetamol, Penicillin, Ibuprofen - mostly elective
3. CANCER (9,227 cases) - avg age 51 - medications: Lipitor, Ibuprofen, Paracetamol - mostly elective
4. DIABETES (9,304 cases) - avg age 51 - medications: Lipitor, Penicillin, Ibuprofen - urgent
5. HYPERTENSION (9,245 cases) - avg age 51 - medications: Ibuprofen, Aspirin, Paracetamol - elective
6. OBESITY (9,231 cases) - avg age 51 - medications: Penicillin, Aspirin, Ibuprofen - emergency

Always prioritize affordable medications. Respond in simple Hindi/English.
""";

  static List<String> getConditionsForAge(int age) {
    if (age < 30) return ["Asthma", "Diabetes", "Obesity"];
    if (age < 50) return ["Diabetes", "Hypertension", "Obesity", "Asthma"];
    return ["Arthritis", "Hypertension", "Diabetes", "Cancer", "Obesity"];
  }

  static String getTypicalUrgency(String condition) {
    switch (condition.toLowerCase()) {
      case "obesity": return "Emergency";
      case "diabetes": return "Urgent";
      case "arthritis": return "Urgent";
      default: return "Elective";
    }
  }

  static List<String> getRecommendedMedications(String condition) {
    switch (condition.toLowerCase()) {
      case "arthritis": return ["Aspirin", "Paracetamol", "Penicillin"];
      case "asthma": return ["Paracetamol", "Penicillin", "Ibuprofen"];
      case "cancer": return ["Lipitor", "Ibuprofen", "Paracetamol"];
      case "diabetes": return ["Lipitor", "Penicillin", "Ibuprofen"];
      case "hypertension": return ["Ibuprofen", "Aspirin", "Paracetamol"];
      case "obesity": return ["Penicillin", "Aspirin", "Ibuprofen"];
      default: return ["Paracetamol", "Ibuprofen"];
    }
  }
}
