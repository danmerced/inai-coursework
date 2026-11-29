import java.util.*;

public class FoolGame {
    enum Suit { CLUBS, DIAMONDS, HEARTS, SPADES }

    record Card(Suit suit, int rank) {
        boolean beats(Card attack, Suit trump) {
            return (suit == attack.suit && rank > attack.rank)
                    || (suit == trump && attack.suit != trump);
        }
        @Override public String toString() {
            String[] names = {"6", "7", "8", "9", "10", "J", "Q", "K", "A"};
            return names[rank - 6] + " " + suit;
        }
    }

    static final class Deck {
        private final Deque<Card> cards;
        final Suit trump;
        Deck(Random random) {
            List<Card> shuffled = new ArrayList<>();
            for (Suit suit : Suit.values())
                for (int rank = 6; rank <= 14; rank++)
                    shuffled.add(new Card(suit, rank));
            Collections.shuffle(shuffled, random);
            trump = shuffled.get(shuffled.size() - 1).suit();
            cards = new ArrayDeque<>(shuffled);
        }
        void refill(Player player) {
            while (player.hand.size() < 6 && !cards.isEmpty())
                player.hand.add(cards.removeFirst());
        }
        boolean isEmpty() { return cards.isEmpty(); }
    }

    static final class Player {
        final String name;
        final boolean human;
        private final List<Card> hand = new ArrayList<>();
        Player(String name, boolean human) { this.name = name; this.human = human; }

        Card choose(Card attack, Suit trump, Scanner input) {
            if (!human) {
                return hand.stream()
                    .filter(c -> attack == null || c.beats(attack, trump))
                    .min(Comparator.comparingInt(c -> c.rank() + (c.suit() == trump ? 20 : 0)))
                    .map(c -> { hand.remove(c); return c; }).orElse(null);
            }
            while (true) {
                System.out.println("Your hand:");
                for (int i = 0; i < hand.size(); i++)
                    System.out.println((i + 1) + ". " + hand.get(i));
                System.out.print(attack == null ? "Attack: " : "Defend (0 = take): ");
                if (!input.hasNextLine()) throw new IllegalStateException("Input closed");
                try {
                    int choice = Integer.parseInt(input.nextLine().trim());
                    if (choice == 0 && attack != null) return null;
                    if (choice < 1 || choice > hand.size()) continue;
                    Card card = hand.get(choice - 1);
                    if (attack != null && !card.beats(attack, trump)) {
                        System.out.println("That card cannot beat the attack.");
                        continue;
                    }
                    return hand.remove(choice - 1);
                } catch (NumberFormatException e) {
                    System.out.println("Enter a card number.");
                }
            }
        }
    }

    public static void main(String[] args) {
        boolean demo = Arrays.asList(args).contains("--demo");
        Random random = demo ? new Random(42) : new Random();
        Deck deck = new Deck(random);
        Player first = new Player("Player", !demo);
        Player second = new Player("Computer", false);
        Scanner input = new Scanner(System.in);
        System.out.println("Trump: " + deck.trump);
        deck.refill(first);
        deck.refill(second);
        Player attacker = first;
        Player defender = second;
        int rounds = 0;
        try {
            while (!(deck.isEmpty() && (first.hand.isEmpty() || second.hand.isEmpty()))) {
                if (++rounds > 1000) {
                    System.out.println("Round limit reached: draw.");
                    return;
                }
                Card attack = attacker.choose(null, deck.trump, input);
                if (attack == null) break;
                System.out.println(attacker.name + " attacks with " + attack);
                Card defense = defender.choose(attack, deck.trump, input);
                if (defense == null) {
                    defender.hand.add(attack);
                    System.out.println(defender.name + " takes the card.");
                } else {
                    System.out.println(defender.name + " defends with " + defense);
                }
                deck.refill(attacker);
                deck.refill(defender);
                if (defense != null) {
                    Player temp = attacker;
                    attacker = defender;
                    defender = temp;
                }
            }
            if (first.hand.isEmpty() && second.hand.isEmpty()) System.out.println("Draw.");
            else if (first.hand.isEmpty()) System.out.println(first.name + " wins.");
            else if (second.hand.isEmpty()) System.out.println(second.name + " wins.");
            else System.out.println("Game ended.");
        } catch (IllegalStateException e) {
            System.out.println("Game ended: " + e.getMessage());
        }
    }
}
