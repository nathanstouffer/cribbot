import SwiftUI

struct MenuView: View {

  @ObservedObject private var game: GameViewModel

  init(game: GameViewModel) {
    self.game = game
  }

  var body: some View {
    ZStack {
      background
      NavigationStack {
        ZStack {
          background
          VStack(spacing: 20) {
            Spacer()
            Text("Cribbot")
              .font(.largeTitle.bold())
              .foregroundStyle(.white)
            Spacer()
            NavigationLink("New Game") {
              GameView(game)
            }
            .buttonStyle(.borderedProminent)
            NavigationLink("Stats") {
              //StatsView()
            }
            .buttonStyle(.bordered)
            Spacer()
            Spacer()
          }
        }
      }
    }
  }

  private var background: some View {
    Rectangle()
      .fill(.green)
      .ignoresSafeArea()
  }
}

#Preview {
  MenuView(game: GameViewModel())
}
