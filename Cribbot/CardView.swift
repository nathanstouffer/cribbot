import SwiftUI

struct CardView: View {
  // Publicly accessible dimensions
  static let width: CGFloat = 80
  static let height: CGFloat = 120
  static var size: CGSize { CGSize(width: width, height: height) }

  var card: Card
  var isFaceUp: Bool

  init(_ card: Card, isFaceUp: Bool = false) {
    self.card = card
    self.isFaceUp = isFaceUp
  }

  var body: some View {
    ZStack {
      front.opacity(isFaceUp ? 1 : 0)
      CardView.back().opacity(isFaceUp ? 0 : 1)
    }
    .frame(width: Config.cardWidth, height: Config.cardHeight)
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(.isButton)
    .accessibilityLabel("\(card.rank.display) of \(String(describing: card.suit))")
  }

  static func back(shadowRadius: CGFloat = Config.backShadowRadius) -> some View {
    ZStack {
      RoundedRectangle(cornerRadius: Config.cornerRadius)
        .fill(Config.cardBackgroundColor)
        .frame(width: Config.cardWidth, height: Config.cardHeight)
      RoundedRectangle(cornerRadius: Config.innerCornerRadius)
        .fill(
          LinearGradient(
            colors: Config.backGradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          )
        )
        .frame(
          width: Config.cardWidth - (Config.backInset * 2),
          height: Config.cardHeight - (Config.backInset * 2)
        )
        .shadow(radius: shadowRadius)
    }
  }

  private var front: some View {
    ZStack {
      RoundedRectangle(cornerRadius: Config.cornerRadius)
        .fill(Config.cardBackgroundColor)
        .shadow(
          color: Config.frontShadowColor,
          radius: Config.frontShadowRadius
        )
      indexes
      pips
    }
  }

  private var indexes: some View {
    VStack {
      HStack {  // top left
        index
        Spacer()
      }
      Spacer()
      HStack {  // bottom right
        Spacer()
        index
          .rotationEffect(Angle(degrees: Config.upsideDownAngle))
      }
    }
  }

  private var index: some View {
    VStack(alignment: .leading, spacing: Config.indexSpacing) {
      Text("\(card.rank == Card.Rank.ten ? "" : " ")\(card.rank.display)")
        .font(.caption)
        .bold()
        .foregroundColor(card.suit.color)
      Text(card.suit.symbol)
        .font(.caption2)
    }
    .padding(Config.indexPadding)
  }

  private var pips: some View {
    Text("\(card.rank.display)\(card.suit.symbol)")
      .bold()
      .font(.title2)
      .foregroundStyle(card.suit.color)
  }

  private struct Config {
    // Dimensions
    static let cardWidth: CGFloat = CardView.width
    static let cardHeight: CGFloat = CardView.height
    static let backInset: CGFloat = 4

    // Shapes & Corners
    static let cornerRadius: CGFloat = 10
    static let innerCornerRadius: CGFloat = 5

    // Spacing & Padding
    static let indexPadding: CGFloat = 6
    static let indexSpacing: CGFloat = 0

    // Shadows
    static let frontShadowRadius: CGFloat = 2
    static let backShadowRadius: CGFloat = 4
    static let frontShadowColor: Color = .black.opacity(0.5)

    // Colors
    static let cardBackgroundColor: Color = .white
    static let backGradientColors: [Color] = [.orange, .orange]

    // Geometry
    static let upsideDownAngle: Double = 180
  }
}

#Preview("Grid of cards") {
  ScrollView {
    LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 4)) {
      ForEach(Card.fullDeckByRank) { card in
        CardView(card, isFaceUp: true)
      }
    }
    .padding()
  }
}
