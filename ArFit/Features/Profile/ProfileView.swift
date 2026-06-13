import SwiftUI
import PhotosUI
import HealthKit

// MARK: - Profile enums

enum Gender: String, CaseIterable {
    case male      = "Male";    case female   = "Female"
    case nonBinary = "Non-binary"; case preferNot = "Prefer not to say"

    var apiValue: String {
        switch self {
        case .male: return "male";      case .female:    return "female"
        case .nonBinary: return "other"; case .preferNot: return "prefer_not_to_say"
        }
    }
}

enum WeightUnit: String, CaseIterable { case kg = "kg", lbs = "lbs" }
enum HeightUnit: String, CaseIterable { case cm = "cm", ft = "ft"  }

enum FoodPref: String, CaseIterable, Identifiable {
    var id: Self { self }
    case noPreference = "No Preference"; case vegetarian = "Vegetarian"
    case vegan = "Vegan";  case keto = "Keto";  case paleo = "Paleo"
    case glutenFree = "Gluten-Free"; case dairyFree = "Dairy-Free"; case halal = "Halal"
}

enum Lifestyle: String, CaseIterable, Identifiable {
    var id: Self { self }
    case sedentary = "Sedentary";            case lightlyActive    = "Lightly Active"
    case moderatelyActive = "Moderately Active"; case veryActive  = "Very Active"
    case extremelyActive = "Extremely Active"

    var detail: String {
        switch self {
        case .sedentary:        return "Little or no exercise"
        case .lightlyActive:    return "Light exercise 1–3 days/week"
        case .moderatelyActive: return "Moderate exercise 3–5 days/week"
        case .veryActive:       return "Hard exercise 6–7 days/week"
        case .extremelyActive:  return "Very hard exercise or physical job"
        }
    }

    var apiValue: String {
        switch self {
        case .sedentary:        return "sedentary"
        case .lightlyActive:    return "lightly_active"
        case .moderatelyActive: return "moderately_active"
        case .veryActive:       return "very_active"
        case .extremelyActive:  return "extremely_active"
        }
    }
}

enum EditField: String, Identifiable {
    case name, age, gender, weight, height, foodPrefs, activityLevel
    var id: String { rawValue }
}

// MARK: - Integration types

enum IntegrationService: String, CaseIterable, Identifiable, Hashable {
    case healthKit = "healthkit"
    case abbott    = "abbott"
    case whoop     = "whoop"
    case fitbit    = "fitbit"
    case garmin    = "garmin"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .healthKit: return "Apple HealthKit"
        case .abbott:    return "Abbott LibreLink"
        case .whoop:     return "Whoop"
        case .fitbit:    return "Fitbit"
        case .garmin:    return "Garmin Connect"
        }
    }

    var icon: String {
        switch self {
        case .healthKit: return "heart.fill"
        case .abbott:    return "drop.fill"
        case .whoop:     return "waveform.path.ecg"
        case .fitbit:    return "figure.walk"
        case .garmin:    return "map.fill"
        }
    }

    var iconColor: Color {
        switch self {
        case .healthKit: return .arPink
        case .abbott:    return Color(hex: "00AEEF")
        case .whoop:     return Color(hex: "CCFF00")
        case .fitbit:    return Color(hex: "00B0FE")
        case .garmin:    return Color(hex: "009CDE")
        }
    }

    var tagline: String {
        switch self {
        case .healthKit: return "Read workouts, steps, heart rate, and body metrics."
        case .abbott:    return "Import continuous glucose monitoring data from LibreLink."
        case .whoop:     return "Sync recovery scores, HRV, sleep stages, and daily strain."
        case .fitbit:    return "Pull activity rings, sleep tracking, and resting heart rate."
        case .garmin:    return "Import GPS routes, VO2 max estimates, and training load."
        }
    }

    var dataPoints: [String] {
        switch self {
        case .healthKit: return ["Steps & distance","Active calories","Heart rate","Workouts","Body weight & height"]
        case .abbott:    return ["Blood glucose","Glucose trends","Time in range"]
        case .whoop:     return ["Recovery score","Strain score","HRV","Sleep stages & quality"]
        case .fitbit:    return ["Steps & active minutes","Sleep analysis","Resting heart rate","Calorie burn"]
        case .garmin:    return ["GPS activities","VO2 max","Training load","Body battery"]
        }
    }

    var category: Category {
        switch self {
        case .healthKit: return .apple
        case .abbott:    return .medical
        case .whoop, .fitbit, .garmin: return .wearables
        }
    }

    var usesSystemPermission: Bool { self == .healthKit }

    enum Category: String, CaseIterable {
        case apple    = "Apple"
        case wearables = "Wearables"
        case medical  = "Medical Devices"
    }
}

struct ConnectedIntegration: Identifiable, Codable, Equatable {
    var id: String      // IntegrationService.rawValue
    var connectedAt: Date
}

// MARK: - Sheet routing

enum ProfileSheet: Identifiable {
    case editField(EditField)
    case integrationPicker
    case integrationDetail(String)

    var id: String {
        switch self {
        case .editField(let f):          return "edit_\(f.rawValue)"
        case .integrationPicker:         return "picker"
        case .integrationDetail(let s):  return "detail_\(s)"
        }
    }
}

// MARK: - Profile View

struct ProfileView: View {
    @EnvironmentObject private var auth: AuthManager

    // ── Editable values (from auth.profile) ──
    @State private var name       = ""
    @State private var age        = ""
    @State private var gender     = Gender.preferNot
    @State private var weight     = ""
    @State private var weightUnit = WeightUnit.kg
    @State private var height     = ""
    @State private var heightUnit = HeightUnit.cm
    @State private var foodPrefs  = Set<FoodPref>([.noPreference])
    @State private var lifestyle  = Lifestyle.moderatelyActive

    // ── Snapshot for dirty detection ──
    @State private var snapName = ""; @State private var snapAge = ""
    @State private var snapGender     = Gender.preferNot
    @State private var snapWeight = ""; @State private var snapWeightUnit = WeightUnit.kg
    @State private var snapHeight = ""; @State private var snapHeightUnit = HeightUnit.cm
    @State private var snapFoodPrefs  = Set<FoodPref>([.noPreference])
    @State private var snapLifestyle  = Lifestyle.moderatelyActive

    // ── Draft values for edit sheets ──
    @State private var draftName = ""; @State private var draftAge = ""
    @State private var draftGender     = Gender.preferNot
    @State private var draftWeight = ""; @State private var draftWeightUnit = WeightUnit.kg
    @State private var draftHeight = ""; @State private var draftHeightUnit = HeightUnit.cm
    @State private var draftFoodPrefs  = Set<FoodPref>([.noPreference])
    @State private var draftLifestyle  = Lifestyle.moderatelyActive

    // ── Photo ──
    @State private var photoItem:      PhotosPickerItem? = nil
    @State private var localPhoto:     UIImage?          = nil
    @State private var isUploadingPhoto                  = false

    // ── Connected integrations (persisted to UserDefaults) ──
    @State private var connectedIntegrations: [ConnectedIntegration] = []

    // ── UI state ──
    @State private var activeSheet:  ProfileSheet? = nil
    @State private var isSaving                    = false
    @State private var saveSuccess                 = false
    @State private var saveError:    String?       = nil
    @State private var showLogout                  = false
    @State private var showDelete                  = false

    // MARK: Computed

    private var isDirty: Bool {
        name != snapName || age != snapAge || gender != snapGender ||
        weight != snapWeight || weightUnit != snapWeightUnit ||
        height != snapHeight || heightUnit != snapHeightUnit ||
        foodPrefs != snapFoodPrefs || lifestyle != snapLifestyle
    }

    private var memberSince: String {
        guard let d = auth.user?.metadata.creationDate else { return "" }
        return "Member since \(Calendar.current.component(.year, from: d))"
    }

    private var initials: String {
        let p = name.split(separator: " ").map(String.init)
        if p.count >= 2 { return String(p[0].prefix(1)) + String(p[1].prefix(1)) }
        return String(name.prefix(2)).uppercased()
    }

    private var foodPrefsLabel: String {
        let i = foodPrefs.filter { $0 != .noPreference }
        return i.isEmpty ? "No Preference" : i.map(\.rawValue).joined(separator: ", ")
    }

    // MARK: Body

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                headerSection.padding(.top, 8)

                if isDirty || saveSuccess {
                    saveBar.transition(.move(edge: .top).combined(with: .opacity))
                }
                if let err = saveError {
                    InlineBanner(message: err, color: .arDestructive)
                        .transition(.opacity)
                }

                sectionPersonal
                sectionDietLifestyle
                sectionIntegrations
                sectionAccount.padding(.bottom, 24)
            }
            .padding(.horizontal, 16)
            .animation(.easeInOut(duration: 0.22), value: isDirty)
            .animation(.easeInOut(duration: 0.22), value: saveError != nil)
        }
        .background(.clear)
        .onAppear { loadFromProfile(); loadIntegrations() }
        .onChange(of: photoItem) { _, item in handlePhotoPick(item) }
        .sheet(item: $activeSheet, content: makeSheet)
        .alert("Log Out", isPresented: $showLogout) {
            Button("Log Out", role: .destructive) { auth.signOut() }
            Button("Cancel", role: .cancel) {}
        } message: { Text("You'll need to sign in again to access your data.") }
        .alert("Delete Account", isPresented: $showDelete) {
            Button("Delete Account", role: .destructive) { Task { await auth.deleteAccount() } }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Permanently deletes your account and all data. This cannot be undone.") }
    }

    // MARK: Header

    private var headerSection: some View {
        VStack(spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                avatarView
                    .overlay(isUploadingPhoto ? ZStack {
                        Circle().fill(Color.black.opacity(0.6))
                        ProgressView().tint(.white)
                    } : nil)

                PhotosPicker(selection: $photoItem, matching: .images) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                        .frame(width: 30, height: 30)
                        .background(Color.arPrimary).clipShape(Circle())
                        .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
                }
                .disabled(isUploadingPhoto).offset(x: 2, y: 2)
            }
            VStack(spacing: 4) {
                Text(name.isEmpty ? "Your Name" : name).font(.arTitle()).foregroundColor(.arText)
                if let email = auth.profile?.email {
                    Text(email).font(.arCaption()).foregroundColor(.arTextSub)
                }
                if !memberSince.isEmpty {
                    Text(memberSince).font(.arMicro()).foregroundColor(.arTextMuted)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var avatarView: some View {
        Group {
            if let img = localPhoto {
                Image(uiImage: img).resizable().scaledToFill()
                    .frame(width: 96, height: 96).clipShape(Circle())
            } else if let urlStr = auth.profile?.avatar_url, let url = URL(string: urlStr) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: initialsCircle
                    }
                }
                .frame(width: 96, height: 96).clipShape(Circle())
            } else {
                initialsCircle
            }
        }
        .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1.5))
        .shadow(color: .black.opacity(0.4), radius: 10, y: 4)
    }

    private var initialsCircle: some View {
        ZStack {
            if initials.isEmpty {
                Circle().fill(Color(hex: "1e1e1e"))
                Image(systemName: "person.fill").font(.system(size: 38)).foregroundColor(.arTextMuted)
            } else {
                Circle().fill(LinearGradient(
                    colors: [Color.arPrimary, Color(hex: "005fe0")],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                Text(initials).font(.system(size: 34, weight: .semibold)).foregroundColor(.white)
            }
        }
        .frame(width: 96, height: 96)
    }

    // MARK: Save bar

    private var saveBar: some View {
        HStack(spacing: 10) {
            Image(systemName: saveSuccess ? "checkmark.circle.fill" : "pencil.circle.fill")
                .foregroundColor(saveSuccess ? Color.arSuccess : Color.arWarning)
            Text(saveSuccess ? "Changes saved!" : "Unsaved changes")
                .font(.arBodyMed())
                .foregroundColor(saveSuccess ? Color.arSuccess : Color.arWarning)
            Spacer()
            if !saveSuccess {
                Button { Task { await saveProfile() } } label: {
                    HStack(spacing: 6) {
                        if isSaving { ProgressView().tint(.white).scaleEffect(0.75) }
                        Text(isSaving ? "Saving…" : "Save Changes")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(Color.arPrimary).clipShape(Capsule())
                }
                .disabled(isSaving).buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(saveSuccess ? Color.arSuccess.opacity(0.08) : Color.arWarning.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(
            saveSuccess ? Color.arSuccess.opacity(0.2) : Color.arWarning.opacity(0.2), lineWidth: 1
        ))
    }

    // MARK: Sections

    private var sectionPersonal: some View {
        ListSection(title: "Personal") {
            ListRow("Name",   value: name.isEmpty   ? "Add name"   : name,   dim: name.isEmpty)   { openEdit(.name) }
            RowDiv()
            ListRow("Age",    value: age.isEmpty    ? "Add age"    : "\(age) yrs", dim: age.isEmpty)  { openEdit(.age) }
            RowDiv()
            ListRow("Gender", value: gender.rawValue)                                              { openEdit(.gender) }
            RowDiv()
            ListRow("Weight", value: weight.isEmpty ? "Add weight" : "\(weight) \(weightUnit.rawValue)", dim: weight.isEmpty) { openEdit(.weight) }
            RowDiv()
            ListRow("Height", value: height.isEmpty ? "Add height" : "\(height) \(heightUnit.rawValue)", dim: height.isEmpty) { openEdit(.height) }
        }
    }

    private var sectionDietLifestyle: some View {
        ListSection(title: "Diet & Lifestyle") {
            ListRow("Food Preferences", value: foodPrefsLabel)     { openEdit(.foodPrefs) }
            RowDiv()
            ListRow("Activity Level",   value: lifestyle.rawValue) { openEdit(.activityLevel) }
        }
    }

    private var sectionIntegrations: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Integrations")
                    .font(.arLabel()).foregroundColor(.arTextSub)
                    .kerning(0.5).textCase(.uppercase)
                    .padding(.horizontal, 4)
                Spacer()
                Button { activeSheet = .integrationPicker } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.arPrimary)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 4)
            }

            if connectedIntegrations.isEmpty {
                EmptyIntegrationsCard { activeSheet = .integrationPicker }
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(connectedIntegrations.enumerated()), id: \.element.id) { idx, conn in
                        if let svc = IntegrationService(rawValue: conn.id) {
                            ConnectedServiceRow(service: svc, connection: conn) {
                                activeSheet = .integrationDetail(conn.id)
                            }
                            if idx < connectedIntegrations.count - 1 { RowDiv() }
                        }
                    }
                }
                .background(Color(hex: "181818"))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
            }
        }
    }

    private var sectionAccount: some View {
        VStack(spacing: 10) {
            AccountBtn(label: "Log Out",        icon: "rectangle.portrait.and.arrow.right", color: .arWarning)    { showLogout = true }
            AccountBtn(label: "Delete Account", icon: "trash",                               color: .arDestructive) { showDelete = true }
        }
    }

    // MARK: Sheet factory

    @ViewBuilder
    private func makeSheet(_ sheet: ProfileSheet) -> some View {
        switch sheet {
        case .editField(let f):
            makeEditSheet(f)

        case .integrationPicker:
            IntegrationPickerSheet(connectedIds: Set(connectedIntegrations.map(\.id))) { svc in
                addIntegration(svc)
            }

        case .integrationDetail(let serviceId):
            if let svc = IntegrationService(rawValue: serviceId),
               let conn = connectedIntegrations.first(where: { $0.id == serviceId }) {
                IntegrationDetailSheet(service: svc, connection: conn) {
                    disconnectIntegration(serviceId)
                }
            } else {
                EmptyView()
            }
        }
    }

    @ViewBuilder
    private func makeEditSheet(_ field: EditField) -> some View {
        switch field {
        case .name:          NameEditSheet(value: $draftName)      { name = draftName }
        case .age:           AgeEditSheet(value: $draftAge)        { age = draftAge }
        case .gender:        GenderEditSheet(value: $draftGender)  { gender = draftGender }
        case .weight:        WeightEditSheet(value: $draftWeight, unit: $draftWeightUnit) { weight = draftWeight; weightUnit = draftWeightUnit }
        case .height:        HeightEditSheet(value: $draftHeight, unit: $draftHeightUnit) { height = draftHeight; heightUnit = draftHeightUnit }
        case .foodPrefs:     FoodPrefsEditSheet(selection: $draftFoodPrefs) { foodPrefs = draftFoodPrefs }
        case .activityLevel: ActivityEditSheet(value: $draftLifestyle) { lifestyle = draftLifestyle }
        }
    }

    // MARK: Actions

    private func openEdit(_ field: EditField) {
        switch field {
        case .name:          draftName = name
        case .age:           draftAge = age
        case .gender:        draftGender = gender
        case .weight:        draftWeight = weight;  draftWeightUnit = weightUnit
        case .height:        draftHeight = height;  draftHeightUnit = heightUnit
        case .foodPrefs:     draftFoodPrefs = foodPrefs
        case .activityLevel: draftLifestyle = lifestyle
        }
        activeSheet = .editField(field)
    }

    private func saveProfile() async {
        isSaving = true; saveError = nil
        let wKg = Double(weight).map { weightUnit == .lbs ? $0 / 2.20462 : $0 }
        let hCm = Double(height).map { heightUnit == .ft  ? $0 * 30.48   : $0 }
        let ok = await auth.updateProfile(
            name: name, age: Int(age), gender: gender.apiValue,
            weightKg: wKg, heightCm: hCm, activityLevel: lifestyle.apiValue,
            foodPrefs: foodPrefs.filter { $0 != .noPreference }.map(\.rawValue)
        )
        isSaving = false
        if ok {
            saveSuccess = true; snapshotState()
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { saveSuccess = false }
        } else {
            saveError = auth.errorMessage ?? "Save failed. Try again."
        }
    }

    private func loadFromProfile() {
        guard let p = auth.profile else { return }
        // Fall back to Firebase displayName (set at email signup or from OAuth provider)
        // when the backend hasn't stored a custom name yet
        name = p.display_name.isEmpty ? (auth.user?.displayName ?? "") : p.display_name
        age    = p.body.age.map(String.init) ?? ""
        weight = p.body.weight_kg.map { String(format: "%.1f", $0) } ?? ""
        height = p.body.height_cm.map { String(format: "%.0f", $0) } ?? ""
        switch p.body.gender {
        case "male":   gender = .male;   case "female":            gender = .female
        case "other":  gender = .nonBinary; case "prefer_not_to_say": gender = .preferNot
        default: break
        }
        switch p.activity_level {
        case "sedentary":         lifestyle = .sedentary
        case "lightly_active":    lifestyle = .lightlyActive
        case "moderately_active": lifestyle = .moderatelyActive
        case "very_active":       lifestyle = .veryActive
        case "extremely_active":  lifestyle = .extremelyActive
        default: break
        }
        if let prefs = p.food_preferences, !prefs.isEmpty {
            let mapped = prefs.compactMap { r in FoodPref.allCases.first { $0.rawValue.lowercased() == r.lowercased() } }
            foodPrefs = Set(mapped.isEmpty ? [.noPreference] : mapped)
        }
        snapshotState()
    }

    private func snapshotState() {
        snapName = name; snapAge = age; snapGender = gender
        snapWeight = weight; snapWeightUnit = weightUnit
        snapHeight = height; snapHeightUnit = heightUnit
        snapFoodPrefs = foodPrefs; snapLifestyle = lifestyle
    }

    private func handlePhotoPick(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let ui = UIImage(data: data) else { return }
            localPhoto = ui
            isUploadingPhoto = true
            await auth.uploadProfilePhoto(ui.jpegData(compressionQuality: 0.75) ?? data)
            isUploadingPhoto = false
        }
    }

    // MARK: Integration helpers

    private func addIntegration(_ svc: IntegrationService) {
        guard !connectedIntegrations.contains(where: { $0.id == svc.rawValue }) else { return }
        connectedIntegrations.append(ConnectedIntegration(id: svc.rawValue, connectedAt: .now))
        persistIntegrations()
        // TODO: PATCH /users/me/integrations to sync to backend
    }

    private func disconnectIntegration(_ serviceId: String) {
        connectedIntegrations.removeAll { $0.id == serviceId }
        persistIntegrations()
        // TODO: DELETE /users/me/integrations/{serviceId}
    }

    private func loadIntegrations() {
        guard let data = UserDefaults.standard.data(forKey: "arfit.integrations"),
              let decoded = try? JSONDecoder().decode([ConnectedIntegration].self, from: data)
        else { return }
        connectedIntegrations = decoded
    }

    private func persistIntegrations() {
        if let encoded = try? JSONEncoder().encode(connectedIntegrations) {
            UserDefaults.standard.set(encoded, forKey: "arfit.integrations")
        }
    }
}

// MARK: - List section

private struct ListSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.arLabel()).foregroundColor(.arTextSub)
                .kerning(0.5).textCase(.uppercase).padding(.horizontal, 4)
            VStack(spacing: 0) { content() }
                .background(Color(hex: "181818"))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
        }
    }
}

private struct ListRow: View {
    let label: String; let value: String; var dim: Bool = false; let action: () -> Void
    init(_ label: String, value: String, dim: Bool = false, action: @escaping () -> Void) {
        self.label = label; self.value = value; self.dim = dim; self.action = action
    }
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(label).font(.arBody()).foregroundColor(.arText)
                Spacer()
                Text(value).font(.arBody())
                    .foregroundColor(dim ? .arTextMuted : .arTextSub)
                    .lineLimit(1).truncationMode(.tail).frame(maxWidth: 190, alignment: .trailing)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold)).foregroundColor(.arTextMuted)
            }
            .padding(.horizontal, 16).padding(.vertical, 14).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct RowDiv: View {
    var body: some View {
        Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1).padding(.leading, 16)
    }
}

private struct InlineBanner: View {
    let message: String; let color: Color
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(color)
            Text(message).font(.arCaption()).foregroundColor(color)
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(color.opacity(0.2), lineWidth: 1))
    }
}

private struct AccountBtn: View {
    let label: String; let icon: String; let color: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            Label(label, systemImage: icon).font(.arBodyMed()).foregroundColor(color)
                .frame(maxWidth: .infinity).padding(.vertical, 14)
                .background(color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Integration: Connected row

private struct ConnectedServiceRow: View {
    let service: IntegrationService
    let connection: ConnectedIntegration
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Image(systemName: service.icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(service.iconColor)
                    .frame(width: 36, height: 36)
                    .background(service.iconColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 9))

                VStack(alignment: .leading, spacing: 3) {
                    Text(service.displayName).font(.arBodyMed()).foregroundColor(.arText)
                    Text("Connected \(connection.connectedAt.formatted(.relative(presentation: .named)))")
                        .font(.arMicro()).foregroundColor(.arTextSub)
                }
                Spacer()

                HStack(spacing: 5) {
                    Circle().fill(Color.arSuccess).frame(width: 6, height: 6)
                    Text("Active").font(.arMicro()).foregroundColor(.arSuccess)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold)).foregroundColor(.arTextMuted)
            }
            .padding(.horizontal, 16).padding(.vertical, 13).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Integration: Empty state

private struct EmptyIntegrationsCard: View {
    let onAdd: () -> Void
    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "link.badge.plus")
                .font(.system(size: 30, weight: .light))
                .foregroundColor(.arTextMuted)
            VStack(spacing: 6) {
                Text("No integrations connected")
                    .font(.arBodyMed()).foregroundColor(.arTextSub)
                Text("Connect health apps and wearables to sync your data automatically.")
                    .font(.arCaption()).foregroundColor(.arTextMuted)
                    .multilineTextAlignment(.center)
            }
            Button(action: onAdd) {
                Label("Add Integration", systemImage: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.arPrimary)
                    .padding(.horizontal, 20).padding(.vertical, 10)
                    .background(Color.arPrimary.opacity(0.1))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.arPrimary.opacity(0.3), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 28).padding(.horizontal, 16)
        .background(Color(hex: "181818"))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(
            Color.white.opacity(0.07), style: StrokeStyle(lineWidth: 1, dash: [6, 4])
        ))
    }
}

// MARK: - Integration: Picker sheet

struct IntegrationPickerSheet: View {
    let connectedIds: Set<String>
    let onConnect: (IntegrationService) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var navPath = NavigationPath()

    var body: some View {
        NavigationStack(path: $navPath) {
            List {
                ForEach(IntegrationService.Category.allCases, id: \.self) { cat in
                    let services = IntegrationService.allCases.filter { $0.category == cat }
                    Section {
                        ForEach(services) { svc in
                            let isConnected = connectedIds.contains(svc.rawValue)
                            Button { if !isConnected { navPath.append(svc) } } label: {
                                PickerServiceRow(service: svc, isConnected: isConnected)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(Color(hex: "1c1c1c"))
                        }
                    } header: {
                        Text(cat.rawValue)
                            .font(.arLabel()).foregroundColor(.arTextMuted)
                            .textCase(nil)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(hex: "111111"))
            .navigationTitle("Add Integration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "111111"), for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(.arTextSub)
                }
            }
            .navigationDestination(for: IntegrationService.self) { svc in
                IntegrationConnectView(service: svc) { success in
                    if success { onConnect(svc); dismiss() }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(hex: "111111"))
    }
}

private struct PickerServiceRow: View {
    let service: IntegrationService
    let isConnected: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: service.icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(isConnected ? .arTextMuted : service.iconColor)
                .frame(width: 44, height: 44)
                .background((isConnected ? Color.white : service.iconColor).opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 11))

            VStack(alignment: .leading, spacing: 4) {
                Text(service.displayName)
                    .font(.arBodyMed())
                    .foregroundColor(isConnected ? .arTextMuted : .arText)
                Text(service.tagline)
                    .font(.arMicro()).foregroundColor(.arTextMuted).lineLimit(2)
            }
            Spacer()
            if isConnected {
                Text("Connected")
                    .font(.arLabel()).foregroundColor(.arSuccess)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.arSuccess.opacity(0.1)).clipShape(Capsule())
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold)).foregroundColor(.arTextMuted)
            }
        }
        .padding(.vertical, 6)
        .opacity(isConnected ? 0.6 : 1)
    }
}

// MARK: - Integration: Connect view (pushed inside picker NavigationStack)

struct IntegrationConnectView: View {
    let service: IntegrationService
    let onConnect: (Bool) -> Void

    @State private var isConnecting = false
    @State private var isSuccess    = false
    @State private var errorMsg:    String? = nil

    private let hkStore = HKHealthStore()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                // Hero
                VStack(spacing: 12) {
                    Image(systemName: service.icon)
                        .font(.system(size: 36, weight: .medium))
                        .foregroundColor(service.iconColor)
                        .frame(width: 80, height: 80)
                        .background(service.iconColor.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        .shadow(color: service.iconColor.opacity(0.25), radius: 16, y: 6)

                    Text(service.displayName)
                        .font(.system(size: 22, weight: .bold)).foregroundColor(.arText)
                    Text(service.tagline)
                        .font(.arBody()).foregroundColor(.arTextSub)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

                // Data points
                VStack(alignment: .leading, spacing: 0) {
                    Text("What's synced")
                        .font(.arLabel()).foregroundColor(.arTextSub)
                        .kerning(0.5).textCase(.uppercase)
                        .padding(.horizontal, 16).padding(.bottom, 10)

                    VStack(spacing: 0) {
                        ForEach(Array(service.dataPoints.enumerated()), id: \.offset) { idx, point in
                            HStack(spacing: 12) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(service.iconColor)
                                    .font(.system(size: 16))
                                Text(point).font(.arBody()).foregroundColor(.arText)
                                Spacer()
                            }
                            .padding(.horizontal, 16).padding(.vertical, 12)
                            if idx < service.dataPoints.count - 1 {
                                Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1).padding(.leading, 16)
                            }
                        }
                    }
                    .background(Color(hex: "1c1c1c"))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.07), lineWidth: 1))
                }

                // System permission note
                if service.usesSystemPermission {
                    HStack(spacing: 10) {
                        Image(systemName: "lock.shield.fill")
                            .foregroundColor(.arPrimary).font(.system(size: 15))
                        Text("ArFit only reads data. It never writes to Apple Health.")
                            .font(.arCaption()).foregroundColor(.arTextSub)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.arPrimary.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // Error
                if let err = errorMsg {
                    InlineBanner(message: err, color: .arDestructive)
                }

                // CTA button
                Button { connectTapped() } label: {
                    HStack(spacing: 8) {
                        if isConnecting {
                            ProgressView().tint(.white).scaleEffect(0.85)
                        } else if isSuccess {
                            Image(systemName: "checkmark").font(.system(size: 14, weight: .bold))
                        } else {
                            Image(systemName: service.usesSystemPermission ? "heart.fill" : "arrow.right.circle.fill")
                        }
                        Text(isConnecting ? "Connecting…" : isSuccess ? "Connected!" : connectLabel)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 15)
                    .background(isSuccess ? Color.arSuccess : service.iconColor)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .animation(.easeInOut(duration: 0.2), value: isSuccess)
                }
                .buttonStyle(.plain)
                .disabled(isConnecting || isSuccess)
            }
            .padding(20)
        }
        .background(Color(hex: "111111"))
        .navigationTitle("Connect")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(hex: "111111"), for: .navigationBar)
    }

    private var connectLabel: String {
        service.usesSystemPermission ? "Authorize with Apple Health" : "Connect \(service.displayName)"
    }

    private func connectTapped() {
        errorMsg = nil
        if service.usesSystemPermission {
            authorizeHealthKit()
        } else {
            Task { await simulateOAuth() }
        }
    }

    private func authorizeHealthKit() {
        guard HKHealthStore.isHealthDataAvailable() else {
            errorMsg = "Apple Health is not available on this device."
            return
        }
        let types: Set<HKObjectType> = [
            HKQuantityType(.stepCount),      HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.heartRate),      HKQuantityType(.bodyMass),
            HKQuantityType(.height),
        ]
        isConnecting = true
        hkStore.requestAuthorization(toShare: nil, read: types) { granted, error in
            DispatchQueue.main.async {
                isConnecting = false
                if granted {
                    isSuccess = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { onConnect(true) }
                } else {
                    errorMsg = "Health access denied. Go to Settings → Privacy → Health to allow ArFit."
                }
            }
        }
    }

    private func simulateOAuth() async {
        // TODO: Replace with actual OAuth flow for \(service.displayName)
        isConnecting = true
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        isConnecting = false
        isSuccess    = true
        try? await Task.sleep(nanoseconds: 900_000_000)
        onConnect(true)
    }
}

// MARK: - Integration: Detail sheet (manage connected service)

struct IntegrationDetailSheet: View {
    let service:      IntegrationService
    let connection:   ConnectedIntegration
    let onDisconnect: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showDisconnectAlert = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Hero
                    VStack(spacing: 12) {
                        ZStack(alignment: .bottomTrailing) {
                            Image(systemName: service.icon)
                                .font(.system(size: 32, weight: .medium))
                                .foregroundColor(service.iconColor)
                                .frame(width: 72, height: 72)
                                .background(service.iconColor.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 20))

                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.arSuccess)
                                .background(Circle().fill(Color(hex: "111111")).padding(1))
                                .offset(x: 4, y: 4)
                        }

                        Text(service.displayName)
                            .font(.system(size: 20, weight: .bold)).foregroundColor(.arText)

                        HStack(spacing: 6) {
                            Circle().fill(Color.arSuccess).frame(width: 7, height: 7)
                            Text("Connected \(connection.connectedAt.formatted(.relative(presentation: .named)))")
                                .font(.arCaption()).foregroundColor(.arSuccess)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 5)
                        .background(Color.arSuccess.opacity(0.08))
                        .clipShape(Capsule())
                    }
                    .frame(maxWidth: .infinity).padding(.top, 8)

                    // Data syncing
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Syncing")
                            .font(.arLabel()).foregroundColor(.arTextSub)
                            .kerning(0.5).textCase(.uppercase)
                            .padding(.horizontal, 16).padding(.bottom, 10)

                        VStack(spacing: 0) {
                            ForEach(Array(service.dataPoints.enumerated()), id: \.offset) { idx, pt in
                                HStack(spacing: 12) {
                                    Image(systemName: "arrow.down.circle.fill")
                                        .foregroundColor(service.iconColor).font(.system(size: 14))
                                    Text(pt).font(.arBody()).foregroundColor(.arText)
                                    Spacer()
                                }
                                .padding(.horizontal, 16).padding(.vertical, 12)
                                if idx < service.dataPoints.count - 1 {
                                    Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1).padding(.leading, 16)
                                }
                            }
                        }
                        .background(Color(hex: "1c1c1c"))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.07), lineWidth: 1))
                    }

                    // Disconnect
                    Button { showDisconnectAlert = true } label: {
                        Label("Disconnect \(service.displayName)", systemImage: "xmark.circle")
                            .font(.arBodyMed()).foregroundColor(.arDestructive)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(Color.arDestructive.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.arDestructive.opacity(0.25), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
            .background(Color(hex: "111111"))
            .navigationTitle(service.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "111111"), for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold).foregroundColor(.arPrimary)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(hex: "111111"))
        .alert("Disconnect \(service.displayName)?", isPresented: $showDisconnectAlert) {
            Button("Disconnect", role: .destructive) { onDisconnect(); dismiss() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("ArFit will stop syncing data from this integration.")
        }
    }
}

// MARK: - Edit sheet container

private struct EditSheetContainer<Content: View>: View {
    let title: String; let onCommit: () -> Void
    @Environment(\.dismiss) private var dismiss
    @ViewBuilder let content: () -> Content

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) { content().padding(.top, 4) }
                    .padding(.horizontal, 20).padding(.bottom, 32)
            }
            .background(Color(hex: "111111"))
            .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "111111"), for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(.arTextSub)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { onCommit(); dismiss() }
                        .fontWeight(.semibold).foregroundColor(.arPrimary)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(hex: "111111"))
    }
}

// MARK: - Edit sheets

private struct NameEditSheet: View {
    @Binding var value: String; let onCommit: () -> Void
    var body: some View {
        EditSheetContainer(title: "Full Name", onCommit: onCommit) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Full Name").font(.arLabel()).foregroundColor(.arTextSub)
                TextField("Your full name", text: $value)
                    .font(.arBody()).foregroundColor(.arText).padding(14)
                    .background(Color.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.1), lineWidth: 1))
            }
        }
    }
}

private struct AgeEditSheet: View {
    @Binding var value: String; let onCommit: () -> Void
    var body: some View {
        EditSheetContainer(title: "Age", onCommit: onCommit) {
            VStack(spacing: 8) {
                Text("Age (years)").font(.arLabel()).foregroundColor(.arTextSub)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TextField("28", text: $value)
                    .font(.system(size: 44, weight: .semibold, design: .rounded))
                    .foregroundColor(.arText).keyboardType(.numberPad)
                    .multilineTextAlignment(.center).padding(.vertical, 16).frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
            }
        }
    }
}

private struct GenderEditSheet: View {
    @Binding var value: Gender; let onCommit: () -> Void
    var body: some View {
        EditSheetContainer(title: "Gender", onCommit: onCommit) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(Gender.allCases, id: \.self) { g in
                    let on = value == g
                    Button { value = g } label: {
                        Text(g.rawValue).font(.arBodyMed())
                            .foregroundColor(on ? .white : .arTextSub)
                            .lineLimit(1).minimumScaleFactor(0.75)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(on ? Color.arSuccess : Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                .stroke(on ? Color.arSuccess : Color.white.opacity(0.1), lineWidth: 1))
                            .animation(.easeInOut(duration: 0.15), value: on)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct WeightEditSheet: View {
    @Binding var value: String; @Binding var unit: WeightUnit; let onCommit: () -> Void
    var body: some View {
        EditSheetContainer(title: "Weight", onCommit: onCommit) {
            VStack(spacing: 20) {
                unitToggle(cases: WeightUnit.allCases, current: $unit) { convertWeight(to: $0) }
                numericField(value: $value, unitLabel: unit.rawValue, keyboard: .decimalPad)
            }
        }
    }
    private func convertWeight(to u: WeightUnit) {
        guard unit != u, let v = Double(value) else { unit = u; return }
        value = String(format: "%.1f", u == .lbs ? v * 2.20462 : v / 2.20462); unit = u
    }
}

private struct HeightEditSheet: View {
    @Binding var value: String; @Binding var unit: HeightUnit; let onCommit: () -> Void
    var body: some View {
        EditSheetContainer(title: "Height", onCommit: onCommit) {
            VStack(spacing: 20) {
                unitToggle(cases: HeightUnit.allCases, current: $unit) { convertHeight(to: $0) }
                numericField(value: $value, unitLabel: unit.rawValue, keyboard: .decimalPad)
            }
        }
    }
    private func convertHeight(to u: HeightUnit) {
        guard unit != u, let v = Double(value) else { unit = u; return }
        value = String(format: u == .ft ? "%.2f" : "%.0f", u == .ft ? v / 30.48 : v * 30.48); unit = u
    }
}

// Shared unit toggle + numeric input helpers

private func unitToggle<U: RawRepresentable & Hashable & CaseIterable>(
    cases: U.AllCases, current: Binding<U>, onChange: @escaping (U) -> Void
) -> some View where U.RawValue == String {
    HStack(spacing: 2) {
        ForEach(Array(cases), id: \.self) { u in
            let on = current.wrappedValue == u
            Button { onChange(u) } label: {
                Text(u.rawValue).font(.arBodyMed())
                    .foregroundColor(on ? .white : .arTextSub)
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(on ? Color.arPrimary : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .animation(.easeInOut(duration: 0.15), value: on)
            }
            .buttonStyle(.plain)
        }
    }
    .padding(4).background(Color.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 10))
}

private func numericField(value: Binding<String>, unitLabel: String, keyboard: UIKeyboardType) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 8) {
        TextField("0", text: value)
            .font(.system(size: 52, weight: .bold, design: .rounded))
            .foregroundColor(.arText).keyboardType(keyboard)
            .multilineTextAlignment(.center).frame(maxWidth: .infinity)
        Text(unitLabel).font(.system(size: 22, weight: .medium)).foregroundColor(.arTextSub)
    }
}

private struct FoodPrefsEditSheet: View {
    @Binding var selection: Set<FoodPref>; let onCommit: () -> Void
    var body: some View {
        EditSheetContainer(title: "Food Preferences", onCommit: onCommit) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(FoodPref.allCases) { pref in
                    let on = selection.contains(pref)
                    Button { toggle(pref) } label: {
                        Text(pref.rawValue).font(.arCaption())
                            .foregroundColor(on ? .white : .arTextSub)
                            .lineLimit(1).minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity).padding(.vertical, 13)
                            .background(on ? Color.arPurple : Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                .stroke(on ? Color.arPurple : Color.white.opacity(0.1), lineWidth: 1))
                            .animation(.easeInOut(duration: 0.15), value: on)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    private func toggle(_ p: FoodPref) {
        if p == .noPreference { selection = [.noPreference] }
        else if selection.contains(p) { selection.remove(p); if selection.isEmpty { selection = [.noPreference] } }
        else { selection.remove(.noPreference); selection.insert(p) }
    }
}

private struct ActivityEditSheet: View {
    @Binding var value: Lifestyle; let onCommit: () -> Void
    var body: some View {
        EditSheetContainer(title: "Activity Level", onCommit: onCommit) {
            VStack(spacing: 0) {
                ForEach(Array(Lifestyle.allCases.enumerated()), id: \.element) { idx, opt in
                    let on = value == opt
                    Button { value = opt } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle().stroke(on ? Color.arPink : Color.white.opacity(0.25), lineWidth: 2).frame(width: 22, height: 22)
                                if on { Circle().fill(Color.arPink).frame(width: 10, height: 10) }
                            }
                            .animation(.easeInOut(duration: 0.15), value: on)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(opt.rawValue).font(.arBodyMed()).foregroundColor(on ? .arText : .arTextSub)
                                Text(opt.detail).font(.arMicro()).foregroundColor(.arTextMuted)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 14).padding(.horizontal, 14).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if idx < Lifestyle.allCases.count - 1 {
                        Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1).padding(.leading, 14)
                    }
                }
            }
            .background(Color.white.opacity(0.04)).clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.08), lineWidth: 1))
        }
    }
}

#Preview {
    ZStack {
        LinearGradient.arBg.ignoresSafeArea()
        ProfileView()
    }
}
