//
//  LexemListItem.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 13.03.2025.
//

import SwiftUI

struct LexemListItem: View {
	private let lexem: Lexem
	private let showAddButton: Bool

	@Environment(\.modelContext) private var modelContext

	init(lexem: Lexem, showAddButton: Bool) {
		self.lexem = lexem
		self.showAddButton = showAddButton
	}

	@State private var isExpanded = false

	private func onAdd() {
		try? Lexem.save(lexem: lexem, modelContext: modelContext)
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
				Button(action: {
					withAnimation {
						onAdd()
					}
				}) {
					Image(systemName: "plus.circle")
						.resizable()
						.frame(width: 20, height: 20)
						.foregroundStyle(.accent)
				}
				.transition(.move(edge: .leading))
				.padding(.trailing)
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
			.animation(.easeInOut, value: showAddButton)
		}
		.padding(.vertical, 4)
	}
}
