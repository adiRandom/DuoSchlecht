//
//  GameScreen.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 01.02.2025.
//

import Combine
import DotLottie
import SwiftData
import SwiftUI

struct GameScreen: View {
    private let wordCount: Int?
    private let gameMode: GameMode

    @State private var imageLoader: UnsplashImageLoader = .init()

    @Environment(NavController.self) private var navController: NavController
    @State var gameLexemes: GameLexemes
    @State var showCloseAlert: Bool = false
    @State var points: Points
    @State var elapsedTime: Int = 0
    @State var timeAttackTimer: TimeAttackTimer? = nil

    @State var image: UnsplashImage? = nil

    @State var lexemTester: LexemTestingCoordinator = .init()
    @State var presentTimerEndScreen: Bool = false

    init(wordCount: Int, gameMode: GameMode, knownWordsOnly: Bool) {
        self.wordCount = wordCount
        self.gameMode = gameMode
        self.points = Points(gameMode: gameMode)

        let gameLexemes = GameLexemes(testedLexemes: wordCount, knownWordsOnly: knownWordsOnly)
        self.gameLexemes = gameLexemes
    }

    init(time: Int, gameMode: GameMode, knownWordsOnly: Bool) {
        self.gameMode = gameMode
        self.wordCount = nil
        self.points = Points(gameMode: gameMode)

        let gameLexemes = GameLexemes(knownWordsOnly: knownWordsOnly)
        self.gameLexemes = gameLexemes
        self._timeAttackTimer = State(initialValue: TimeAttackTimer(time: time))
    }

    init(gameMode: GameMode, knownWordsOnly: Bool) {
        self.gameMode = gameMode
        self.wordCount = nil
        self.points = Points(gameMode: gameMode)

        let gameLexemes = GameLexemes(knownWordsOnly: knownWordsOnly)
        self.gameLexemes = gameLexemes
    }

    private func onAnswer(gender: Gender) {
        lexemTester.onAnswer(answer: gender, lexemes: gameLexemes, points: points)
    }

    private func onFinish() {
        if points.points == 0 {
            navController.navigateBack()
            return
        }

        navController.navigateTo(data: NavPaths.EndGame(points: points))
    }

    private func loadImage(lexem: Lexem?, index: Int) {
        Task {
            let unsplashImage = await lexem?.getImage()

            await MainActor.run {
                image = unsplashImage
            }
        }
    }

    private func onContinue() {
        lexemTester.reset()
        gameLexemes.advance()
    }

    private func onNewLexem() {
        imageLoader.preloadPage(currentLexemIndex: gameLexemes.currentLexemIndex)
        loadImage(lexem: gameLexemes.currentLexem, index: gameLexemes.currentLexemIndex)
        points.startTimer()
    }

    private func onTestedLexemesChange(lexemes: [Lexem]) {
        imageLoader.updateLexemes(lexemes: lexemes, currentLexemIndex: gameLexemes.currentLexemIndex)
    }

    var body: some View {
        return ZStack {
            if gameLexemes.finished.not() {
                GameScreenUi(
                    showCloseAlert: $showCloseAlert,
                    shouldHighlightButtons: $lexemTester.highlightAnswers,
                    showContinueButton: lexemTester.showContinueButton,
                    timer: timeAttackTimer,
                    points: points,
                    gameLexemes: gameLexemes,
                    gameMode: gameMode,
                    onAnswer: onAnswer,
                    onFinish: onFinish,
                    onContinue: onContinue,
                    image: image
                )
            }

            if presentTimerEndScreen {
                TimeAttackOverlay(onDone: onFinish)
            }
        }
        .modelContainer(DatabaseManager.shared.container)
        .onAppear {
            onNewLexem()
            onTestedLexemesChange(lexemes: gameLexemes.testedLexemes)
        }
        .onChange(of: gameLexemes.testedLexemes) { _, testedLexemes in
            onTestedLexemesChange(lexemes: testedLexemes)
        }
        .onChange(of: gameLexemes.currentLexem) {
            onNewLexem()
        }
        .onChange(of: gameLexemes.finished) { _, finished in
            if finished {
                onFinish()
            }
        }
        .onReceive(timeAttackTimer?.timeElapsed ?? PassthroughSubject<Void, Never>()) { _ in
            presentTimerEndScreen = true
        }
    }
}

struct GameScreenUi: View {
    @Environment(\.dismiss) var dismiss
    @Binding var showCloseAlert: Bool
    @Binding var shouldHighlightButtons: Bool

    @State var displayTranslationAlert: Bool = false

    let showContinueButton: Bool
    let timer: TimeAttackTimer?
    let points: Points
    let gameLexemes: GameLexemes
    let gameMode: GameMode
    let onAnswer: (Gender) -> Void
    let onFinish: () -> Void
    let onContinue: () -> Void
    let image: UnsplashImage?

    var backgroundColor: Color {
        if showContinueButton {
            return .errorBackground
        } else if shouldHighlightButtons {
            return .correctBackground
        } else {
            return .backgroundAccent
        }
    }

    var pulseColor: Color {
        if showContinueButton {
            return .errorPulse
        } else if shouldHighlightButtons {
            return .correctPulse
        } else {
            return .accent
        }
    }

    var showCorrectArticle: Bool {
        return shouldHighlightButtons
    }
    
    

    var body: some View {
        return ZStack {
            GlowingBackground(baseColor: backgroundColor, pulseColor: pulseColor)

            VStack(alignment: .leading) {
                GameScreenHeader(
                    correctAnswers: points.correctAnswers,
                    answeredQuetions: gameLexemes.currentLexemIndex,
                    totalQuetions: gameLexemes.lexemCount,
                    gameMode: gameMode,
                    timeAttackTimer: timer,
                    points: points.points
                )

                if let currentLexem = gameLexemes.currentLexem {
                    VStack(alignment: .center, spacing: 8.0) {
                        VStack {}
                            .frame(maxHeight: 128.0)

                        ImageCard(imageURL: URL(string: image?.url ?? ""))

                        if let image = image {
                            UnsplashCredits(unsplashImage: image)
                                .padding([.bottom], 4.0)
                        }
                        HStack {
                            Text(
                                showCorrectArticle ? gameLexemes.rightAnswer.article : "..."
                            )
                            .font(.system(size: 20, weight: Font.Weight.bold))
                            .foregroundStyle(.accent)
                            

                            Text(
                                currentLexem.word
                            )
                            .font(.system(size: 20, weight: Font.Weight.semibold))
                        }
                        .padding(.bottom)

                        TranslationLabel {
                            displayTranslationAlert = true
                        }
                        .padding([.bottom], 64.0)

                        Spacer()
                        GenderButtonBar(
                            correctAnswer: gameLexemes.rightAnswer,
                            shouldHighlightButtons: shouldHighlightButtons
                        ) { gender in
                            onAnswer(gender)
                        }

                        if showContinueButton {
                            PrimaryButton("Continue") {
                                onContinue()
                            }.padding([.top], 16.0)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding([.leading, .trailing], 16.0)
                    .padding([.bottom], showContinueButton ? 40 : 128)
                    .alert(
                        gameLexemes.currentLexem?.word ?? "",
                        isPresented: $displayTranslationAlert,
                        actions: {
                            Button("Ok") {}
                        },
                        message: {
                            Text(gameLexemes.currentLexem?.translations.joined(separator: ", ") ?? "")
                        }
                    )
                }
            }
        }

        .alert("Are you sure you want to end the game? Your score will not be saved", isPresented: $showCloseAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Close", role: .destructive) {
                dismiss()
            }
        }
        .navigationBarBackButtonHidden(true)
        .showToolbar(showCloseAlert: $showCloseAlert, gameMode: gameMode) {
            onFinish()
        }
    }
}

private struct TranslationLabel: View {
    let onClick: () -> Void
    var body: some View {
        HStack {
            Image(systemName: "info.circle")
                .resizable()
                .frame(width: 18, height: 18)
                .foregroundStyle(.accent)
            Text("Translation")
                .foregroundStyle(.gray)
        }
        .onTapGesture {
            onClick()
        }
    }
}

private extension View {
    private func onXBtnPress(showCloseAlert: Binding<Bool>, gameMode: GameMode, onFinishGame: @escaping () -> Void) {
        if gameMode == .Infinite {
            onFinishGame()
        } else {
            showCloseAlert.wrappedValue = true
        }
    }

    func showToolbar(showCloseAlert: Binding<Bool>, gameMode: GameMode, onFinishGame: @escaping () -> Void) -> some View {
        let title = switch gameMode {
        case .Quick: "Quick Game"
        case .TimeAttack: "Time Attack"
        case .Infinite: "Infinite Run"
        }

        return toolbar {
            ToolbarItem(placement: .principal) {
                Text("🇩🇪 \(title)").font(.system(size: 20.0, weight: Font.Weight.medium))
            }

            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    onXBtnPress(showCloseAlert: showCloseAlert, gameMode: gameMode, onFinishGame: onFinishGame)
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.accent)
                }
            }
        }
    }
}

private struct TimeAttackOverlay: View {
    private let onDone: () -> Void

    @State private var isPresented: Bool = false

    init(onDone: @escaping () -> Void) {
        self.onDone = onDone
    }

    private class LottieObserver: Observer {
        init(onDone: @escaping () -> Void) {
            self.onDone = onDone
        }

        func onFrame(frameNo: Float) {}

        func onLoad() {}

        func onLoadError() {}

        func onLoop(loopCount: UInt32) {}

        func onPause() {}

        func onPlay() {}

        func onRender(frameNo: Float) {}

        func onStop() {}

        private let onDone: () -> Void

        func onComplete() {
            onDone()
        }
    }

    var body: some View {
        let lottie = DotLottieView(
            dotLottie: DotLottieAnimation(
                fileName: "timer",
                config: AnimationConfig(
                    autoplay: true,
                    width: 160,
                    height: 160
                )
            ))
        lottie.subscribe(observer: LottieObserver(onDone: onDone))

        return ZStack {
            Color.black.opacity(0.5)
                .edgesIgnoringSafeArea(.all)

            if isPresented {
                lottie
                    .transition(.opacity)
            }
        }.onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation {
                    isPresented = true
                }
            }
        }
    }
}
