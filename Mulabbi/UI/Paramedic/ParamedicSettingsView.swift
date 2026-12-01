import SwiftUI

private enum ParamedicSettingsRoute {
    case overview
    case profile
    case caseHistory
}

struct ParamedicSettingsView: View {
    let onLogout: () -> Void
    
    @ObservedObject var emergencyStore: EmergencyStore
    
    @State private var route: ParamedicSettingsRoute = .overview
    
    @State private var paramedicProfile: ParamedicProfileData
    @StateObject private var settingsStore = ParamedicSettingsStore()
    @State private var settingsError: String?
    
    
    init(
        emergencyStore: EmergencyStore = EmergencyStore(),
        onLogout: @escaping () -> Void = {}
    ) {
        
        self._emergencyStore = ObservedObject(
            wrappedValue: emergencyStore
        )
        
        self.onLogout = onLogout
        
        _paramedicProfile = State(
            initialValue: ParamedicProfileData(
                username: emergencyStore.currentParamedicUsername,
                age: "",
                firstName: "",
                lastName: "",
                password: "",
                email: "",
                certificateFileName: ""
            )
        )
    }
    
    
    var body: some View {
        
        Group {
            
            switch route {
                
            case .overview:
                
                SettingsMainView(
                    fullName:
                        paramedicProfile.fullName.isEmpty
                        ? emergencyStore.currentParamedicUsername
                        : paramedicProfile.fullName,
                    onEditProfile: {
                        route = .profile
                    },
                    onEditMedicalRecord: {
                        route = .caseHistory
                    },
                    onLogout: onLogout,
                    secondaryTitle: "Case History",
                    secondaryIcon: "clipboard",
                    rowBorderColor:
                        Color.gray.opacity(0.6)
                )

                
            case .profile:
                
                ParamedicEditProfileView(
                    profile: paramedicProfile,
                    onBack: {
                        route = .overview
                    },
                    onSave: { updatedProfile in
                        saveProfile(updatedProfile)
                    }
                )

                
            case .caseHistory:
                
                CaseHistoryListView(
                    emergencyStore: emergencyStore,
                    onBack: {
                        route = .overview
                    }
                )
            }
        }
        .task {
            await fetchSettings()
        }
        .alert(
            "Settings",
            isPresented: isShowingSettingsError
        ) {
            
            Button(
                "OK",
                role: .cancel
            ) { }
            
        } message: {
            
            Text(
                settingsError ?? ""
            )
        }
    }

    
    private func fetchSettings() async {
        
        await settingsStore.fetch()
        
        guard settingsStore.errorMessage == nil else {
            settingsError = settingsStore.errorMessage
            return
        }

        let storedProfile =
            settingsStore.profile
        
        paramedicProfile =
            ParamedicProfileData(
                username:
                    storedProfile.username,
                age:
                    String(storedProfile.age),
                firstName:
                    storedProfile.firstName,
                lastName:
                    storedProfile.lastName,
                password: "",
                email:
                    storedProfile.email,
                certificateFileName:
                    storedProfile.certificateFileName
            )
    }

    
    private func saveProfile(
        _ updatedProfile: ParamedicProfileData
    ) {
        
        settingsStore.profile =
            ParamedicProfileSettings(
                username:
                    updatedProfile.username,
                age:
                    Int(updatedProfile.age) ?? 0,
                firstName:
                    updatedProfile.firstName,
                lastName:
                    updatedProfile.lastName,
                email:
                    updatedProfile.email,
                certificateFileName:
                    paramedicProfile.certificateFileName
            )

        Task {
            
            if await settingsStore.saveProfile(
                newPassword:
                    updatedProfile.password
            ) {
                
                var savedProfile =
                    updatedProfile
                
                savedProfile.username = updatedProfile.username.trimmingCharacters(in: .whitespacesAndNewlines)
                savedProfile.password = ""
                
                savedProfile.certificateFileName =
                    paramedicProfile
                        .certificateFileName
                
                paramedicProfile =
                    savedProfile
                
                emergencyStore.updateParamedicUsername(savedProfile.username)
                route = .overview
                
            } else {
                
                settingsError =
                    settingsStore.errorMessage
            }
        }
    }

    
    private var isShowingSettingsError:
        Binding<Bool> {
        
        Binding(
            get: {
                settingsError != nil
            },
            set: {
                if !$0 {
                    settingsError = nil
                }
            }
        )
    }
}

#Preview {
    
    NavigationStack {
        
        ParamedicSettingsView(
            emergencyStore: EmergencyStore()
        )
    }
}
