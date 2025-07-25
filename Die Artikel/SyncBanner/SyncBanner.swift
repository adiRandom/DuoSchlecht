//
//  SyncBanner.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 14.03.2025.
//

import SwiftUI

struct SyncBanner: View {
    let knownLexemes: [Lexem]
    @State var presentAddWordBottomSheet = false
    @State private var reviewAddWordsState: ReviewAddWordState = .init()

    private var daysSinceLastSync: Int? {
        let lastSyncTime = UserDefaultsWrapper.lastSyncTime
        let now = Date()

        if lastSyncTime == nil {
            return nil
        }
        return Int(now.timeIntervalSince(lastSyncTime!) / (60*60*24))
    }

    private var label: String {
        return daysSinceLastSync == nil ? "Bring your known words to start playing" : "You last added words \(daysSinceLastSync!) \(daysSinceLastSync == 1 ? "day" : "days") ago"
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .foregroundStyle(
                    Color(hex: 0xFDD232)
                        .shadow(
                            .inner(color: Color.black.opacity(0.25), radius: 10, x: -2, y: -4)
                        )
                        .shadow(
                            .inner(color: Color(hex: 0xFFE480).opacity(0.7), radius: 10, x: 2, y: 4)
                        )
                )
                .frame(maxWidth: .infinity, maxHeight: 128)
            HStack {
                Image(systemName: "character.book.closed")
                    .resizable()
                    .frame(width: 48, height: 60)
                    .foregroundStyle(.accent)
                    .padding([.trailing], 8)
                VStack(alignment: .leading) {
                    Text(label)
                        .multilineTextAlignment(.leading)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)

                    HStack {
                            PrimarySmallButton("Add words") {
                                presentAddWordBottomSheet = true
                            }
                            .padding(.trailing)
                    }
                }
                Spacer()
            }
            .padding([.top, .bottom], 16)
            .padding([.leading, .trailing], 12)
            .frame(maxWidth: .infinity)
        }

        .sheet(isPresented: $presentAddWordBottomSheet) {
            AddLexemSheet(
                isPresented: $presentAddWordBottomSheet,
                knownLexemes: knownLexemes,
                onImportFromGalleryDone: reviewAddWordsState.onGalleryImportDone
            )
        }
        .sheet(isPresented: $reviewAddWordsState.showReviewSheet, onDismiss: reviewAddWordsState.onDismissReview) {
            ReviewAddWords(
                words: reviewAddWordsState.lexemesForReview ?? [],
                isPresented: $reviewAddWordsState.showReviewSheet,
            )
        }
        .sheet(isPresented: $reviewAddWordsState.showImportErrorSheet) {
            ErrorBottomSheet()
        }
        .isHidden(daysSinceLastSync == 0)
    }
}
