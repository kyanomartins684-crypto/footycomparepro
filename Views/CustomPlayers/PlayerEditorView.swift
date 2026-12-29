//
//  PlayerEditorView.swift
//  FootyComparePro
//

import SwiftUI

/// Full custom player editor, used for both creation and editing.
struct PlayerEditorView: View {

    let player: Player?

    @Environment(AppContainer.self) private var container
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CustomPlayerViewModel?
    @State private var isConfirmingLowPotential = false

    var body: some View {
        Group {
            if let viewModel {
                editorContent(viewModel)
            } else {
                LoadingView(title: "Preparing editor…")
            }
        }
        .frame(minWidth: 620, minHeight: 640)
        .onAppear {
            if viewModel == nil {
                viewModel = CustomPlayerViewModel(container: container, player: player)
            }
        }
        .onChange(of: viewModel?.isDismissed) { _, isDismissed in
            if isDismissed == true {
                dismiss()
            }
        }
        .confirmationDialog(
            "Lower potential below overall?",
            isPresented: $isConfirmingLowPotential,
            titleVisibility: .visible
        ) {
            Button("Set Potential Lower") {
                _ = viewModel?.save(allowLowPotential: true)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Potential is usually equal to or higher than Overall. You can still save a player with a lower ceiling if that is what you want.")
        }
    }

    // MARK: - Content

    private func editorContent(_ viewModel: CustomPlayerViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return VStack(spacing: 0) {
            HStack {
                Text(viewModel.isEditing ? "Edit Player" : "Create Custom Player")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                if viewModel.isEditing {
                    Button(role: .destructive) {
                        viewModel.confirmDeleteInEditor()
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                Button("Cancel") {
                    dismiss()
                }
                Button("Save Player") {
                    if viewModel.save() {
                        return
                    }
                    if viewModel.consumePotentialConfirmation() {
                        isConfirmingLowPotential = true
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accentGreen)
                .keyboardShortcut(.defaultAction)
                .platformHelp("Validate and save this player")
            }
            .padding(16)

            Divider()

            if let errorMessage = viewModel.errorMessage {
                ErrorBannerView(message: errorMessage, severity: .error) {
                    viewModel.errorMessage = nil
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }

            Form {
                identitySection(viewModel)
                ratingsSection(viewModel)
                profileSection(viewModel)
                biographySection(viewModel)
            }
            .formStyle(.grouped)
            .padding(.bottom, 8)
        }
        .background(AppTheme.appBackground)
    }

    // MARK: - Identity

    private func identitySection(_ viewModel: CustomPlayerViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return Section("Identity") {
            HStack {
                TextField("First name", text: $viewModel.form.firstName)
                TextField("Last name", text: $viewModel.form.lastName)
            }
            HStack {
                TextField("Nationality", text: $viewModel.form.nationality)
                TextField("Flag emoji", text: $viewModel.form.nationalityFlagEmoji)
                    .frame(width: 90)
            }
            HStack {
                TextField("Club", text: $viewModel.form.clubName)
                TextField("League", text: $viewModel.form.leagueName)
            }
            HStack {
                Stepper("Age: \(viewModel.form.age)", value: $viewModel.form.age, in: 16...45)
                Stepper("Shirt #: \(viewModel.form.shirtNumber)", value: $viewModel.form.shirtNumber, in: 1...99)
            }
            HStack {
                Picker("Primary Position", selection: $viewModel.form.primaryPosition) {
                    Text("Select…").tag(PlayerPosition?.none)
                    ForEach(PlayerPosition.allCases) { position in
                        Text(position.displayName).tag(PlayerPosition?.some(position))
                    }
                }
                Picker("Secondary Position", selection: $viewModel.form.secondaryPosition) {
                    Text("None").tag(PlayerPosition?.none)
                    ForEach(PlayerPosition.allCases) { position in
                        Text(position.displayName).tag(PlayerPosition?.some(position))
                    }
                }
            }
            HStack {
                Picker("Preferred Foot", selection: $viewModel.form.preferredFoot) {
                    Text("Right").tag("Right")
                    Text("Left").tag("Left")
                    Text("Both").tag("Both")
                }
                Picker("Profile Icon", selection: $viewModel.form.profileSymbolName) {
                    ForEach(Constants.profileSymbolChoices, id: \.self) { symbol in
                        Label(symbol, systemImage: symbol).tag(symbol)
                    }
                }
            }
            HStack {
                Stepper("Height: \(viewModel.form.heightCentimeters) cm", value: $viewModel.form.heightCentimeters, in: 150...220)
                Stepper("Weight: \(viewModel.form.weightKilograms) kg", value: $viewModel.form.weightKilograms, in: 45...120)
            }
            ColorPicker("Club Color", selection: Binding(
                get: { Color(hex: viewModel.form.clubColorHex) },
                set: { newColor in
                    viewModel.form.clubColorHex = newColor.hexString
                }
            ), supportsOpacity: false)
        }
    }

    // MARK: - Ratings

    private func ratingsSection(_ viewModel: CustomPlayerViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return Section("Ratings") {
            AttributeEditorView(
                title: "Overall Rating",
                value: $viewModel.form.overallRating,
                range: 1...99,
                color: AppTheme.color(for: viewModel.form.overallRating)
            )
            AttributeEditorView(
                title: "Potential Rating",
                value: $viewModel.form.potentialRating,
                range: 1...99,
                color: AppTheme.color(for: viewModel.form.potentialRating)
            )
            AttributeEditorView(title: "Pace", value: $viewModel.form.pace, range: 1...99, color: AppTheme.attributeColor(viewModel.form.pace))
            AttributeEditorView(title: "Shooting", value: $viewModel.form.shooting, range: 1...99, color: AppTheme.attributeColor(viewModel.form.shooting))
            AttributeEditorView(title: "Passing", value: $viewModel.form.passing, range: 1...99, color: AppTheme.attributeColor(viewModel.form.passing))
            AttributeEditorView(title: "Dribbling", value: $viewModel.form.dribbling, range: 1...99, color: AppTheme.attributeColor(viewModel.form.dribbling))
            AttributeEditorView(title: "Defending", value: $viewModel.form.defending, range: 1...99, color: AppTheme.attributeColor(viewModel.form.defending))
            AttributeEditorView(title: "Physical", value: $viewModel.form.physical, range: 1...99, color: AppTheme.attributeColor(viewModel.form.physical))
            AttributeEditorView(title: "Goalkeeping", value: $viewModel.form.goalkeeping, range: 1...99, color: AppTheme.attributeColor(viewModel.form.goalkeeping))
        }
    }

    // MARK: - Profile

    private func profileSection(_ viewModel: CustomPlayerViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return Section("Profile Tags") {
            TextField("Strengths (comma separated)", text: $viewModel.strengthsText)
            TextField("Weaknesses (comma separated)", text: $viewModel.weaknessesText)
            TextField("Play style tags (comma separated)", text: $viewModel.playStyleTagsText)
        }
    }

    // MARK: - Biography

    private func biographySection(_ viewModel: CustomPlayerViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return Section("Biography") {
            TextEditor(text: $viewModel.form.biography)
                .frame(minHeight: 90)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(AppTheme.separatorColor, lineWidth: 1)
                )
        }
    }
}

#Preview {
    PlayerEditorView(player: nil)
        .frame(width: 700, height: 700)
}