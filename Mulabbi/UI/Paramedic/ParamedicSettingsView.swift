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




struct EditProfileIcon: Shape {
    
    func path(
        in rect: CGRect
    ) -> Path {
        
        var path = Path()
        
        let centerX =
            rect.midX
        
        let headRadius =
            rect.width * 0.16
        
        path.addEllipse(
            in: CGRect(
                x:
                    centerX - headRadius,
                y:
                    rect.height * 0.05,
                width:
                    headRadius * 2,
                height:
                    headRadius * 2
            )
        )
        
        
        path.move(
            to: CGPoint(
                x:
                    rect.width * 0.18,
                y:
                    rect.height * 0.93
            )
        )
        
        path.addLine(
            to: CGPoint(
                x:
                    rect.width * 0.18,
                y:
                    rect.height * 0.76
            )
        )
        
        path.addCurve(
            to: CGPoint(
                x:
                    rect.width * 0.82,
                y:
                    rect.height * 0.76
            ),
            control1: CGPoint(
                x:
                    rect.width * 0.25,
                y:
                    rect.height * 0.52
            ),
            control2: CGPoint(
                x:
                    rect.width * 0.75,
                y:
                    rect.height * 0.52
            )
        )
        
        path.addLine(
            to: CGPoint(
                x:
                    rect.width * 0.82,
                y:
                    rect.height * 0.93
            )
        )
        
        return path
    }
}




struct LogoutIcon: Shape {
    
    func path(
        in rect: CGRect
    ) -> Path {
        
        var path = Path()
        
        path.addArc(
            center: CGPoint(
                x:
                    rect.width * 0.43,
                y:
                    rect.height * 0.50
            ),
            radius:
                rect.height * 0.40,
            startAngle:
                .degrees(55),
            endAngle:
                .degrees(305),
            clockwise:
                false
        )
        
        
        path.move(
            to: CGPoint(
                x:
                    rect.width * 0.36,
                y:
                    rect.height * 0.50
            )
        )
        
        path.addLine(
            to: CGPoint(
                x:
                    rect.width * 0.92,
                y:
                    rect.height * 0.50
            )
        )
        
        
        path.move(
            to: CGPoint(
                x:
                    rect.width * 0.72,
                y:
                    rect.height * 0.27
            )
        )
        
        path.addLine(
            to: CGPoint(
                x:
                    rect.width * 0.92,
                y:
                    rect.height * 0.50
            )
        )
        
        
        path.addLine(
            to: CGPoint(
                x:
                    rect.width * 0.72,
                y:
                    rect.height * 0.73
            )
        )
        
        return path
    }
}




#Preview {
    
    NavigationStack {
        
        ParamedicSettingsView(
            emergencyStore: EmergencyStore()
        )
    }
}
