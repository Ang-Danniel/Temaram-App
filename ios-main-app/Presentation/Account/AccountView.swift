//
//  AccountView.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 04/11/26.
//

import SwiftUI

/// View responsible for displaying user account details and management actions.
///
/// Designed as a passive view residing directly inside the root `NavigationStack` hierarchy.
struct AccountView: View {
    
    // MARK: - Body
    
    var body: some View {
        List {
            profileSection
            
            Section {
                LogoutButton()
            }
        }
        .navigationTitle("Akun")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Subviews
    
    private var profileSection: some View {
        Section("Profile Detail") {
            HStack(spacing: 16) {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .frame(width: 52, height: 52)
                    .foregroundStyle(.secondary)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Nazwa Sapta Pradana")
                        .font(.headline)
                    Text("sapta@gmail.com")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

// MARK: - Preview

#Preview {
    AccountView()
}
