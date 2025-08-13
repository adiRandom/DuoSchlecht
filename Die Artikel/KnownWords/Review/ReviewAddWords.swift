//
//  ReviewAddWords.swift
//  Die Artikel
//
//  Created by Adrian Pascu on 12.05.2025.
//

import DotLottie
import SwiftUI

struct ReviewAddWords: View {
    @State var viewModel: ReviewAddWordsViewModel
    @Environment(\.modelContext) var modelContext
    @Binding var isPresented: Bool

    init(words: [Lexem], isPresented: Binding<Bool>) {
        _viewModel = State(initialValue: ReviewAddWordsViewModel(words: words))
        self._isPresented = isPresented
    }

    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.words.isEmpty {
                    VStack {
                        DotLottieAnimation(fileName: "not_found", config: AnimationConfig(
                            autoplay: true,
                            loop: true,
                            speed: 1,
                        )).view()
                            .frame(width: 64, height: 64)
                            .padding(.bottom, 8)
                        Text("No Words Found")
                            .font(.system(size: 24, weight: .bold))
                    }
                }

                if viewModel.words.isEmpty.not() {
                    VStack {
                        List {
                            ForEach(viewModel.words) { lexem in
                                ReviewWordCell(
                                    lexem: lexem,
                                    isIncluded: viewModel.includedWords.contains {
                                        $0 == lexem
                                    }
                                ) { include in
                                    viewModel.onPress(lexem: lexem, include: include)
                                }
                            }
                        }
                        
                        PrimaryButton("Save \(viewModel.includedWords.count) Words") {
                            viewModel.onSave(modelContext: modelContext)
                            isPresented.toggle()
                        }.disabled(viewModel.includedWords.isEmpty)
                    }
                }
            }
            .tint(.accent)
            .navigationTitle("Review New Words")
            .toolbar {
                ToolbarItem(placement: viewModel.words.isEmpty ? .topBarTrailing : .topBarLeading) {
                    Button(viewModel.words.isEmpty ? "Done" : "Cancel") {
                        isPresented.toggle()
                    }
                }
            }
        }
    }
}
