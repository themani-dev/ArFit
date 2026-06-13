import Foundation

struct UserProfileData: Decodable {
    let uid:                 String
    let email:               String
    let display_name:        String
    let onboarding_complete: Bool
    let primary_goal:        String?
    let activity_level:      String?
    let food_preferences:    [String]?
    let avatar_url:          String?
    let body:                BodyMetricsData

    struct BodyMetricsData: Decodable {
        let weight_kg: Double?
        let height_cm: Double?
        let age:       Int?
        let gender:    String?
    }

    var calorieGoal: Int {
        guard let w = body.weight_kg,
              let h = body.height_cm,
              let a = body.age else { return 2000 }

        let bmrMale   = 88.362  + (13.397 * w) + (4.799 * h) - (5.677 * Double(a))
        let bmrFemale = 447.593 + (9.247  * w) + (3.098 * h) - (4.330 * Double(a))
        let bmr: Double
        switch body.gender {
        case "male":   bmr = bmrMale
        case "female": bmr = bmrFemale
        default:       bmr = (bmrMale + bmrFemale) / 2
        }

        let multiplier: Double
        switch activity_level {
        case "sedentary":         multiplier = 1.2
        case "lightly_active":    multiplier = 1.375
        case "moderately_active": multiplier = 1.55
        case "very_active":       multiplier = 1.725
        case "extremely_active":  multiplier = 1.9
        default:                  multiplier = 1.55
        }

        let tdee = bmr * multiplier
        switch primary_goal {
        case "lose_weight":  return max(1200, Int(tdee - 500))
        case "build_muscle": return Int(tdee + 300)
        default:             return Int(tdee)
        }
    }

    var proteinGoal: Int {
        guard let w = body.weight_kg else { return 150 }
        switch primary_goal {
        case "lose_weight", "build_muscle": return Int(w * 2.2)
        default:                            return Int(w * 1.6)
        }
    }
}
