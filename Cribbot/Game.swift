import Foundation

struct Game {

  enum Player: CaseIterable {
    case ada
    case bob

    func opponent() -> Player {
      if self == .ada {
        return .bob
      } else {
        return .ada
      }
    }

    mutating func toggle() {
      self = opponent()
    }
  }

  struct ScoringProgress {
    var pegging = false
    var nondealerHand = false
    var dealerHand = false
    var crib = false

    var onCrib: Bool {
      pegging && nondealerHand && dealerHand && !crib
    }

    var isDone: Bool {
      pegging && nondealerHand && dealerHand && crib
    }
  }

  struct Hand {

    let hand: [CribbageCard]

    init(_ hand: [CribbageCard]) {
      self.hand = hand
    }

    var cards: [Card] {
      hand.map { $0.card }
    }

    var layed: [Card] {
      hand.filter { $0.layed }.map { $0.card }
    }

    var unlayed: [Card] {
      hand.filter { !$0.layed }.map { $0.card }
    }

    var allLayed: Bool {
      hand.allSatisfy { $0.layed }
    }

  }

  struct Score: Equatable {
    private(set) var value = 0
    private(set) var tracker = 0

    mutating func add(_ delta: Int) {
      value += delta
      if value > 121 {
        value = 121
      }
      tracker += 1
    }

    static func == (lhs: Score, rhs: Int) -> Bool {
      lhs.value == rhs
    }

    static func += (lhs: inout Score, rhs: Int) {
      lhs.add(rhs)
    }

    static func - (lhs: Score, rhs: Score) -> Int {
      lhs.value - rhs.value
    }

  }

  private(set) var adaScore = Score()
  private(set) var bobScore = Score()

  private(set) var cribOwner = Player.allCases.randomElement()!
  private(set) var pegging: Pegging

  private(set) var cards = CribbageCard.fullDeckByRank

  private(set) var scoringProgress = ScoringProgress()

  init() {
    pegging = Pegging(turn: cribOwner.opponent())
  }

  var winner: Player? {
    if adaScore == 121 {
      .ada
    } else if bobScore == 121 {
      .bob
    } else {
      nil
    }
  }

  var deck: [Card] {
    cards.filter { $0.owner == .deck }.map { $0.card }
  }

  var adaHand: Hand {
    Hand(cards.filter { $0.owner == .ada })
  }

  var bobHand: Hand {
    Hand(cards.filter { $0.owner == .bob })
  }

  var crib: [Card] {
    cards.filter { $0.owner == .crib }.map { $0.card }
  }

  var flipped: Card? {
    cards.first(where: { $0.owner == .flip })?.card
  }

  var allLayed: Bool {
    adaHand.allLayed && bobHand.allLayed
  }

  var isCribLocked: Bool {
    crib.count == 4
  }

  var isPegging: Bool {
    isCribLocked && !scoringProgress.pegging
  }

  var adaPeggingStalled: Bool {
    isPegging && adaHand.unlayed.filter { pegging.allows(card: $0) }.isEmpty
  }

  var bobPeggingStalled: Bool {
    isPegging && bobHand.unlayed.filter { pegging.allows(card: $0) }.isEmpty
  }

  var peggingStalled: Bool {
    isPegging && (pegging.stack.sum() == 31 || (adaPeggingStalled && bobPeggingStalled) || allLayed)
  }

  mutating func toggleCrib() {
    cribOwner.toggle()
    pegging = Pegging(turn: cribOwner.opponent())
  }

  mutating func shuffle() {
    cards = CribbageCard.fullDeckByRank
    cards.shuffle()
    scoringProgress = ScoringProgress()
  }

  mutating func deal() {
    precondition(deck.count == 52, "Deck has not been reset")
    for i in 0..<6 {
      cards[2 * i + 0].owner = .ada
      cards[2 * i + 1].owner = .bob
    }
  }

  mutating func flip() {
    precondition(crib.count == 4, "Crib has not been selected")
    let selected = deck.randomElement()!
    let i = findIndex(selected)
    cards[i].owner = .flip
    if selected.rank == .jack {
      if cribOwner == .ada {
        adaScore += 2
      } else if cribOwner == .bob {
        bobScore += 2
      }
    }
  }

  mutating func toss(_ left: Card, _ right: Card, by: Player) {
    precondition(find(left).owner == by && find(right).owner == by, "Tossing unowned cards to crib")
    precondition(crib.count <= 2, "Crib will exceed max size")
    toss(left)
    toss(right)
  }

  func canLay(_ card: Card) -> Bool {
    !find(card).layed && pegging.stack.allows(card: card)
  }

  mutating func go(by: Player) {
    precondition(flipped != nil, "Flipped card has not been selected")
    precondition(pegging.noGo, "Go as already been assigned")
    precondition(pegging.turn == by, "Player is out of order")
    if by == .ada {
      pegging.adaGo = true
    } else if by == .bob {
      pegging.bobGo = true
    }
    if peggingStalled {
      if by == .ada {
        bobScore += 1
      } else if by == .bob {
        adaScore += 1
      }
    } else {
      pegging.turn.toggle()
    }
  }

  mutating func lay(_ card: Card, by: Player) {
    precondition(flipped != nil, "Flipped card has not been selected")
    precondition(pegging.turn == by, "Player is out of order")
    precondition(pegging.stack.allows(card: card), "Card would exceed 31")
    precondition(find(card).owner == by, "Card is not owned by player")
    precondition(!find(card).layed, "Card has already been layed")
    let i = findIndex(card)
    cards[i].layed = true
    var score = peg(played: pegging.stack.cards, playing: card)
    pegging.stack.push(card: card, by: by)

    if pegging.stack.sum() != 31 && pegging.hasGo && peggingStalled {
      score += 1
    }

    if score != 0 {
      if by == .ada {
        adaScore += score
      } else if by == .bob {
        bobScore += score
      }
    }

    if pegging.stack.sum() != 31 && pegging.noGo {
      pegging.turn.toggle()
    }
  }

  mutating func clearPeggingStack() {
    precondition(pegging.stack.sum() == 31 || pegging.hasGo, "Go point has not been assigned")

    // set turn order by last card played
    if let last = pegging.stack.last {
      if last.by == .ada {
        pegging = Pegging(turn: .bob)
      } else if last.by == .bob {
        pegging = Pegging(turn: .ada)
      }
    }

    // if the assigned player has no cards, flip
    if pegging.turn == .ada && adaHand.unlayed.isEmpty {
      pegging.turn = .bob
    }
    if pegging.turn == .bob && bobHand.unlayed.isEmpty {
      pegging.turn = .ada
    }

    // check if pegging is over
    if adaHand.allLayed && bobHand.allLayed {
      pegging = Pegging(turn: cribOwner.opponent())
      scoringProgress.pegging = true
    }
  }

  // MARK: - Scoring functions

  mutating func scoreNondealer() {
    precondition(scoringProgress.pegging, "Pegging has not been completed")
    precondition(flipped != nil, "Flipped card has not been selected")
    precondition(
      !scoringProgress.crib && !scoringProgress.dealerHand, "Nondealer must be scored first")
    if cribOwner == .ada {
      bobScore += score(hand: bobHand.cards, flip: flipped!, isCrib: false)
    }
    if cribOwner == .bob {
      adaScore += score(hand: adaHand.cards, flip: flipped!, isCrib: false)
    }
    scoringProgress.nondealerHand = true
  }

  mutating func scoreDealer() {
    precondition(flipped != nil, "Flipped card has not been selected")
    precondition(scoringProgress.nondealerHand, "Nondealer hand must be scored before dealer")
    if cribOwner == .ada {
      adaScore += score(hand: adaHand.cards, flip: flipped!, isCrib: false)
    }
    if cribOwner == .bob {
      bobScore += score(hand: bobHand.cards, flip: flipped!, isCrib: false)
    }
    scoringProgress.dealerHand = true
  }

  mutating func scoreCrib() {
    precondition(flipped != nil, "Flipped card has not been selected")
    precondition(scoringProgress.dealerHand, "Dealer hand must be scored before crib")
    if cribOwner == .ada {
      adaScore += score(hand: crib, flip: flipped!, isCrib: true)
    }
    if cribOwner == .bob {
      bobScore += score(hand: crib, flip: flipped!, isCrib: true)
    }
    scoringProgress.crib = true
  }

  // MARK: - Private helpers
  private func find(_ card: Card) -> CribbageCard {
    cards[findIndex(card)]
  }

  private func findIndex(_ card: Card) -> Int {
    guard let i = cards.firstIndex(where: { $0.id == card.id }) else {
      fatalError("Searching for card that does not exist")
    }
    return i
  }

  private mutating func toss(_ card: Card) {
    let i = findIndex(card)
    cards[i].owner = .crib
  }

  private mutating func retarget(cards arr: [Card], to owner: CribbageCard.Owner) {
    for i in cards.indices {
      if arr.contains(cards[i].card) {
        cards[i].owner = owner
      }
    }
  }
}

// MARK: - Equality operators

func == (_ lhs: Game.Player, _ rhs: CribbageCard.Owner) -> Bool {
  switch lhs {
  case .ada: return rhs == CribbageCard.Owner.ada
  case .bob: return rhs == CribbageCard.Owner.bob
  }
}

func == (_ lhs: CribbageCard.Owner, _ rhs: Game.Player) -> Bool {
  return rhs == lhs
}

func != (_ lhs: Game.Player, _ rhs: CribbageCard.Owner) -> Bool {
  return !(lhs == rhs)
}

func != (_ lhs: CribbageCard.Owner, _ rhs: Game.Player) -> Bool {
  return !(lhs == rhs)
}
