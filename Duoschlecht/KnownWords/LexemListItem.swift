//
//  LexemListItem.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

import SwiftUI

struct LexemListItem: View {
	private let lexem: Lexem
	
	@State private var showAddButton: Bool

	@Environment(\.modelContext) private var modelContext

	init(lexem: Lexem, isInitialySaved: Bool) {
		self.lexem = lexem
		self._showAddButton = State(initialValue: isInitialySaved.not())
	}

	@State private var isExpanded = false

	private func onAdd() {
		withAnimation {
			showAddButton.toggle()
		}

		try? Lexem.insert(lexem: lexem, modelContext: modelContext, autoSave: false)
		UserDefaultsWrapper.lastSyncTime = Date()
	}

	private func genderText() -> some View {
		var text = ""
		var color: Color = .green

		switch lexem.gender {
		case .Male:
			text = "M"
			color = .blue
		case .Female:
			text = "F"
			color = .pink
		case .Neuter:
			text = "N"
			color = .green
		case .none:
			text = "N"
			color = .green
		}

		return Text(text).font(.system(size: 20)).foregroundStyle(color)
	}

	var body: some View {
		HStack {
			if showAddButton {
				Button(action: onAdd) {
					Image(systemName: "plus.circle")
						.resizable()
						.frame(width: 20, height: 20)
						.foregroundStyle(.accent)
				}
				.padding(.trailing)
				.animation(.easeInOut, value: showAddButton)
				.transition(.move(edge: .leading))
			}

			VStack(alignment: .leading, spacing: 2) {
				HStack {
					genderText().padding(.trailing, 8)
					Text(lexem.word)
						.font(.system(size: 20, weight: .semibold))
					Spacer()
					Image(systemName: "chevron.down")
						.rotationEffect(.degrees(isExpanded ? 180 : 0))
						.animation(.easeInOut, value: isExpanded)
				}
				Text(lexem.translations.joined(separator: ", "))
					.font(.system(size: 16))
					.foregroundStyle(.gray)
					.multilineTextAlignment(.leading)
					.lineLimit(isExpanded ? nil : 1)
					.truncationMode(.tail)
					.onTapGesture {
						isExpanded.toggle()
					}
					.animation(.easeInOut, value: isExpanded)
			}
		}
		.padding(.vertical, 4)
	}
}
