package com.cricket.stats.service;

import com.cricket.stats.entity.Delivery;
import com.cricket.stats.entity.Match;
import com.cricket.stats.entity.Player;
import com.cricket.stats.entity.ScorecardBatter;
import com.cricket.stats.entity.ScorecardBowler;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Locale;
import java.util.Set;
import org.springframework.stereotype.Component;

/** Calculates match/player aggregates without performing database writes. */
@Component
public class ScorecardCalculator {
    // Credited to the bowler on any delivery except a no-ball.
    private static final Set<String> BOWLER_WICKETS_ANY_BALL = Set.of("stumped", "hitwicket");
    // Credited to the bowler only on a legal delivery (impossible off a wide or no-ball).
    private static final Set<String> BOWLER_WICKETS_LEGAL_BALL = Set.of(
            "bowled", "caught", "caughtandbowled", "caught&bowled", "lbw");

    public List<ScorecardBatter> batting(Match match, List<Delivery> deliveries) {
        Map<Long, Batting> players = new LinkedHashMap<>();
        for (Delivery delivery : deliveries) {
            // Register the striker first, then the non-striker, so an opener who starts at
            // the non-striker's end keeps his batting position.
            if (delivery.getBatter() != null) {
                players.computeIfAbsent(delivery.getBatter().getId(), id -> new Batting(delivery.getBatter()));
            }
            if (delivery.getNonStriker() != null) {
                players.computeIfAbsent(delivery.getNonStriker().getId(), id -> new Batting(delivery.getNonStriker()));
            }
            if (delivery.getBatter() != null) {
                Batting stats = players.computeIfAbsent(delivery.getBatter().getId(),
                        id -> new Batting(delivery.getBatter()));
                int runs = runs(delivery.getRunsBatter());
                stats.runs += runs;
                if (!isWide(delivery)) stats.balls++;
                boolean nonBoundary = Boolean.TRUE.equals(delivery.getIsNonBoundary());
                if (runs == 4 && !nonBoundary) stats.fours++;
                if (runs == 6 && !nonBoundary) stats.sixes++;
            }
            // A run-out can dismiss the non-striker, even before they face a ball.
            if (!normalized(delivery.getWicketType()).isEmpty()
                    && !normalized(delivery.getWicketType()).equals("retiredhurt")
                    && delivery.getPlayerDismissed() != null) {
                players.computeIfAbsent(delivery.getPlayerDismissed().getId(),
                        id -> new Batting(delivery.getPlayerDismissed())).dismissal = formatDismissal(delivery);
            }
        }
        int position = 1;
        for (Batting stats : players.values()) stats.position = position++;
        return players.values().stream().map(stats -> {
            ScorecardBatter row = new ScorecardBatter();
            row.setMatch(match);
            row.setPlayer(stats.player);
            row.setRuns(stats.runs);
            row.setBallsFaced(stats.balls);
            row.setFours(stats.fours);
            row.setSixes(stats.sixes);
            row.setBattingPosition(stats.position);
            row.setIsOut(stats.dismissal != null);
            row.setOutDescription(stats.dismissal);
            return row;
        }).toList();
    }

    public List<ScorecardBowler> bowling(Match match, List<Delivery> deliveries) {
        Map<Long, Bowling> players = new LinkedHashMap<>();
        for (Delivery delivery : deliveries) {
            if (delivery.getBowler() == null) continue;
            Bowling stats = players.computeIfAbsent(delivery.getBowler().getId(),
                    id -> new Bowling(delivery.getBowler()));
            boolean wide = isWide(delivery);
            boolean noBall = isNoBall(delivery);
            boolean legal = !wide && !noBall;
            // Only wides and no-balls are charged to the bowler; byes, leg-byes and
            // penalty runs are not (including combo deliveries like no-ball + leg-byes).
            int charged = runs(delivery.getRunsBatter()) + bowlerChargedExtras(delivery, wide, noBall);
            stats.runs += charged;
            if (legal) stats.balls++;
            if (isBowlerWicket(delivery, legal, noBall)) stats.wickets++;
            Over over = stats.overs.computeIfAbsent(
                    new OverKey(delivery.getInnings(), delivery.getOverNum()), key -> new Over());
            over.runs += charged;
            if (legal) over.balls++;
        }
        return players.values().stream().map(stats -> {
            ScorecardBowler row = new ScorecardBowler();
            row.setMatch(match);
            row.setPlayer(stats.player);
            row.setOversBowled(BigDecimal.valueOf(stats.balls / 6)
                    .add(BigDecimal.valueOf(stats.balls % 6, 1)));
            row.setMaidens((int) stats.overs.values().stream()
                    .filter(over -> over.balls == 6 && over.runs == 0).count());
            row.setRunsConceded(stats.runs);
            row.setWickets(stats.wickets);
            row.setEconomy(stats.balls == 0 ? BigDecimal.ZERO
                    : BigDecimal.valueOf(stats.runs).multiply(BigDecimal.valueOf(6))
                            .divide(BigDecimal.valueOf(stats.balls), 2, RoundingMode.HALF_UP));
            return row;
        }).toList();
    }

    /**
     * Same rule as MatchupRepository's bowler_wicket column: the striker must be the batter
     * dismissed (or the dismissed player is unrecorded), never off a no-ball, and
     * bowled/caught/lbw only off a legal delivery.
     */
    static boolean isBowlerWicket(Delivery delivery, boolean legal, boolean noBall) {
        String wicket = normalized(delivery.getWicketType());
        if (wicket.isEmpty() || noBall) return false;
        Player dismissed = delivery.getPlayerDismissed();
        if (dismissed != null && delivery.getBatter() != null
                && !dismissed.getId().equals(delivery.getBatter().getId())) return false;
        return BOWLER_WICKETS_ANY_BALL.contains(wicket)
                || (legal && BOWLER_WICKETS_LEGAL_BALL.contains(wicket));
    }

    /**
     * Builds standard cricket scorecard dismissal text (e.g. "c Azam Khan b RP Meredith",
     * "st Mohammad Rizwan b Usama Mir", "c & b Shadab Khan", "run out (SA Abbott)") while
     * falling back to the raw wicketType when player names are absent.
     */
    static String formatDismissal(Delivery delivery) {
        String raw = delivery.getWicketType();
        String kind = normalized(raw);
        String bowlerName = displayName(delivery.getBowler());
        String fielderName = displayName(delivery.getFielder());
        boolean sameFielderAndBowler = delivery.getFielder() != null && delivery.getBowler() != null
                && java.util.Objects.equals(delivery.getFielder().getId(), delivery.getBowler().getId());

        return switch (kind) {
            case "caughtandbowled", "caught&bowled" -> bowlerName != null ? "c & b " + bowlerName : raw;
            case "caught" -> {
                if (sameFielderAndBowler && bowlerName != null) yield "c & b " + bowlerName;
                if (fielderName != null && bowlerName != null) yield "c " + fielderName + " b " + bowlerName;
                if (bowlerName != null) yield "c ? b " + bowlerName;
                yield raw;
            }
            case "stumped" -> {
                if (fielderName != null && bowlerName != null) yield "st " + fielderName + " b " + bowlerName;
                if (bowlerName != null) yield "st b " + bowlerName;
                yield raw;
            }
            case "bowled" -> bowlerName != null ? "b " + bowlerName : raw;
            case "lbw" -> bowlerName != null ? "lbw b " + bowlerName : raw;
            case "hitwicket" -> bowlerName != null ? "hit wicket b " + bowlerName : raw;
            case "runout" -> fielderName != null ? "run out (" + fielderName + ")" : "run out";
            default -> raw;
        };
    }

    private static String displayName(Player player) {
        if (player == null) return null;
        if (player.getFullName() != null && !player.getFullName().isBlank()) return player.getFullName().trim();
        String combined = (java.util.Objects.toString(player.getFirstName(), "") + " "
                + java.util.Objects.toString(player.getLastName(), "")).trim();
        return combined.isEmpty() ? null : combined;
    }

    private static boolean isWide(Delivery delivery) {
        return runs(delivery.getRunsWide()) > 0 || normalized(delivery.getExtraType()).contains("wide");
    }

    private static boolean isNoBall(Delivery delivery) {
        return runs(delivery.getRunsNoball()) > 0 || normalized(delivery.getExtraType()).contains("noball");
    }

    private static int bowlerChargedExtras(Delivery delivery, boolean wide, boolean noBall) {
        int breakdownSum = runs(delivery.getRunsWide()) + runs(delivery.getRunsNoball())
                + runs(delivery.getRunsBye()) + runs(delivery.getRunsLegbye()) + runs(delivery.getRunsPenalty());
        if (breakdownSum > 0) {
            return runs(delivery.getRunsWide()) + runs(delivery.getRunsNoball());
        }
        return (wide || noBall) ? runs(delivery.getRunsExtras()) : 0;
    }

    private static String normalized(String value) {
        return value == null ? "" : value.toLowerCase(Locale.ROOT).replaceAll("[\\s_-]+", "");
    }

    private static int runs(Integer value) {
        return value == null ? 0 : value;
    }

    private static class Batting {
        final Player player;
        int runs, balls, fours, sixes, position;
        String dismissal;
        Batting(Player player) { this.player = player; }
    }

    private static class Bowling {
        final Player player;
        int runs, balls, wickets;
        final Map<OverKey, Over> overs = new LinkedHashMap<>();
        Bowling(Player player) { this.player = player; }
    }

    private record OverKey(Integer innings, Integer number) {}
    private static class Over { int runs, balls; }
}
