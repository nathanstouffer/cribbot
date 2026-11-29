import SwiftUI

struct MenuView: View {

  @StateObject var game = GameViewModel()
  @State private var isPlaying = false

  var body: some View {
    NavigationStack {
      ZStack {
        background
        VStack(spacing: 20) {
          Spacer()

          Text("Cribbot")
            .font(.largeTitle.bold())
            .foregroundStyle(.white)

          Spacer()

          Button("New Game") {
            game.reset()
            isPlaying = true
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
      .navigationDestination(isPresented: $isPlaying) {
        GameView(game)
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
  MenuView()
}
