import SwiftUI

struct ScoreState {
    let myPoints: Int
    let opponentPoints: Int
    let myGames: Int
    let opponentGames: Int
    let isFinalGame: Bool
    let isMyServe: Bool
}

struct ContentView: View {

    @State private var showMatchView = false

    @State private var selectedMatchType = 7
    @State private var selectedFirstServe = true

    var body: some View {

        NavigationStack {

            if showMatchView {

                MatchView(
                    matchType: selectedMatchType,
                    isMyServe: selectedFirstServe,
                    showMatchView: $showMatchView
                )

            } else {

                VStack(spacing: 30) {

                    Text("🎾 ソフトテニス")
                        .font(.largeTitle)
                        .bold()

                    VStack {

                        Text("試合形式")
                            .font(.headline)

                        Picker(
                            "試合形式",
                            selection: $selectedMatchType
                        ) {

                            Text("3ゲーム")
                                .tag(3)

                            Text("5ゲーム")
                                .tag(5)

                            Text("7ゲーム")
                                .tag(7)
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack {

                        Text("最初のサーブ")
                            .font(.headline)

                        Picker(
                            "サーブ",
                            selection: $selectedFirstServe
                        ) {

                            Text("自分")
                                .tag(true)

                            Text("相手")
                                .tag(false)
                        }
                        .pickerStyle(.segmented)
                    }

                    Button {

                        showMatchView = true

                    } label: {

                        Text("試合開始")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Spacer()
                }
                .padding()
            }
        }
    }
}

struct MatchView: View {

    let matchType: Int

    @State var isMyServe: Bool

    @Binding var showMatchView: Bool

    @State private var myPoints = 0
    @State private var opponentPoints = 0

    @State private var myGames = 0
    @State private var opponentGames = 0

    @State private var matchFinished = false
    @State private var isFinalGame = false

    @State private var history: [ScoreState] = []

    var body: some View {

        VStack(spacing: 25) {

            Text("🎾 ソフトテニス")
                .font(.largeTitle)
                .bold()

            Text(
                isMyServe
                ? "🎾 自分サーブ"
                : "🎾 相手サーブ"
            )
            .font(.title3)
            .foregroundStyle(.blue)

            VStack {

                Text("ゲーム")
                    .font(.headline)

                Text("\(myGames) - \(opponentGames)")
                    .font(.system(size: 60, weight: .bold))
            }

            if isFinalGame {

                Text("ファイナルゲーム")
                    .foregroundStyle(.red)
                    .font(.headline)
            }

            VStack {

                Text("ポイント")
                    .font(.headline)

                Text(pointDisplay())
                    .font(.system(size: 28, weight: .bold))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.5)
            }

            if matchFinished {

                Text(myWinner() ? "🏆 勝利！" : "😢 敗戦")
                    .font(.largeTitle)

                Button("設定画面へ戻る") {

                    showMatchView = false
                }
                .buttonStyle(.borderedProminent)

            } else {

                Button("自分＋") {

                    pointWon(byMe: true)
                }
                .buttonStyle(.borderedProminent)

                Button("相手＋") {

                    pointWon(byMe: false)
                }
                .buttonStyle(.bordered)
            }

            Button("取り消し") {

                undo()
            }
            .disabled(history.isEmpty)

            Spacer()
        }
        .padding()
    }

    // MARK: 保存

    func saveState() {

        history.append(
            ScoreState(
                myPoints: myPoints,
                opponentPoints: opponentPoints,
                myGames: myGames,
                opponentGames: opponentGames,
                isFinalGame: isFinalGame,
                isMyServe: isMyServe
            )
        )
    }

    // MARK: Undo

    func undo() {

        guard let last = history.popLast() else {
            return
        }

        myPoints = last.myPoints
        opponentPoints = last.opponentPoints

        myGames = last.myGames
        opponentGames = last.opponentGames

        isFinalGame = last.isFinalGame
        isMyServe = last.isMyServe

        matchFinished = false
    }

    // MARK: 得点

    func pointWon(byMe: Bool) {

        guard !matchFinished else {
            return
        }

        saveState()

        if byMe {
            myPoints += 1
        } else {
            opponentPoints += 1
        }

        checkGameWinner()
    }

    func checkGameWinner() {

        // ファイナルゲーム

        if isFinalGame {

            guard myPoints >= 7 ||
                    opponentPoints >= 7 else {
                return
            }

            let diff = abs(
                myPoints - opponentPoints
            )

            guard diff >= 2 else {
                return
            }

            matchFinished = true
            return
        }

        // 通常ゲーム

        guard myPoints >= 4 ||
                opponentPoints >= 4 else {
            return
        }

        let diff = abs(
            myPoints - opponentPoints
        )

        guard diff >= 2 else {
            return
        }

        if myPoints > opponentPoints {

            myGames += 1

        } else {

            opponentGames += 1
        }

        myPoints = 0
        opponentPoints = 0

        isMyServe.toggle()

        checkMatchWinner()
    }

    func checkMatchWinner() {

        let targetGames =
        matchType / 2 + 1

        if myGames == targetGames - 1 &&
            opponentGames == targetGames - 1 {

            isFinalGame = true

            myPoints = 0
            opponentPoints = 0

            return
        }

        if myGames >= targetGames {

            matchFinished = true
        }

        if opponentGames >= targetGames {

            matchFinished = true
        }
    }

    // MARK: 表示

    func pointDisplay() -> String {

        // ファイナルゲーム
        if isFinalGame {

            // 6-6以降はデュース方式で表示

            if myPoints >= 6 && opponentPoints >= 6 {

                if myPoints == opponentPoints {
                    return "デュース"
                }

                if myPoints == opponentPoints + 1 {
                    return "アドバンテージ\n自分"
                }

                if opponentPoints == myPoints + 1 {
                    return "アドバンテージ\n相手"
                }
            }

            return "\(myPoints) - \(opponentPoints)"
        }

        // 通常ゲーム

        let scores = [
            "0",
            "15",
            "30",
            "40"
        ]

        if myPoints >= 3 &&
           opponentPoints >= 3 {

            if myPoints == opponentPoints {
                return "デュース"
            }

            if myPoints == opponentPoints + 1 {
                return "アドバンテージ\n自分"
            }

            if opponentPoints == myPoints + 1 {
                return "アドバンテージ\n相手"
            }
        }

        return "\(scores[min(myPoints, 3)]) - \(scores[min(opponentPoints, 3)])"
    }

    func myWinner() -> Bool {

        if isFinalGame {

            return myPoints > opponentPoints
        }

        return myGames > opponentGames
    }
}

#Preview {
    ContentView()
}
