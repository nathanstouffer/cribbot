import SwiftUI

struct MenuView: View {

  @StateObject var game = GameViewModel()
  @State private var fresh = true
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
            fresh = false
            game.reset()
            isPlaying = true
          }
          .buttonStyle(.borderedProminent)
          
          Button("Continue Game") {
            isPlaying = true
          }
          .buttonStyle(.borderedProminent)
          .disabled(fresh || game.winner != nil)

          NavigationLink("Stats") {
            //StatsView()
          }
          .buttonStyle(.borderedProminent)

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
