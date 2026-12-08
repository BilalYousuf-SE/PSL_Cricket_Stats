package com.cricket.stats.service;

import com.cricket.stats.entity.*;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;
import static org.assertj.core.api.Assertions.*;

class ScorecardCalculatorTest {
    final ScorecardCalculator calculator = new ScorecardCalculator();
    final Match match = new Match();

    @Test
    void excludesIllegalBallsByesAndRunOutsFromBowlingFigures() {
        Delivery wide = ball(1, "wides", null, 0, 1);
        Delivery noBall = ball(2, "no_ball", null, 4, 1);
        Delivery legBye = ball(3, "leg_byes", null, 0, 2);
        Delivery penalty = ball(4, "penalty", null, 0, 5);
        Delivery runOut = ball(5, null, "run_out", 0, 0);
        List<Delivery> balls = List.of(wide, noBall, legBye, penalty, runOut);
        ScorecardBowler row = calculator.bowling(match, balls).get(0);
        assertThat(row.getOversBowled()).isEqualByComparingTo("0.3");
        assertThat(row.getRunsConceded()).isEqualTo(6);
        assertThat(row.getWickets()).isZero();
        assertThat(row.getMaidens()).isZero();
        assertThat(row.getEconomy()).isEqualByComparingTo("12.00");
        ScorecardBatter batting = calculator.batting(match, balls).get(0);
        assertThat(batting.getBallsFaced()).isEqualTo(4);
        assertThat(batting.getFours()).isEqualTo(1);
    }

    @Test
    void matchesMatchupWicketRulesOnWidesAndNoBalls() {
        Delivery stumpedOffWide = ball(1, "wide", "stumped", 0, 1);
        stumpedOffWide.setPlayerDismissed(player(1));
        Delivery caughtOffWide = ball(2, "wide", "caught", 0, 1);
        caughtOffWide.setPlayerDismissed(player(1));
        Delivery bowledOffNoBall = ball(3, "no_ball", "bowled", 0, 1);
        bowledOffNoBall.setPlayerDismissed(player(1));
        Delivery stumpedOffNoBall = ball(4, "no-ball", "stumped", 0, 1);
        stumpedOffNoBall.setPlayerDismissed(player(1));
        Delivery hitWicketLegal = ball(5, null, "hit wicket", 0, 0);
        hitWicketLegal.setPlayerDismissed(player(1));

        ScorecardBowler row = calculator.bowling(match,
                List.of(stumpedOffWide, caughtOffWide, bowledOffNoBall, stumpedOffNoBall, hitWicketLegal)).get(0);
        assertThat(row.getWickets()).isEqualTo(2);
    }

    @Test
    void preservesNonStrikerOpenerBattingPositionBeforeFacingABall() {
        Delivery firstBall = ball(1, null, "bowled", 0, 0);
        firstBall.setBatter(player(10));
        firstBall.setNonStriker(player(20));
        firstBall.setPlayerDismissed(player(10));

        Delivery secondBall = ball(2, null, null, 4, 0);
        secondBall.setBatter(player(30)); // No. 3 batter faces ball 2 before non-striker opener faces a ball
        secondBall.setNonStriker(player(20));

        List<ScorecardBatter> rows = calculator.batting(match, List.of(firstBall, secondBall));
        assertThat(rows).extracting(r -> r.getPlayer().getId()).containsExactly(10L, 20L, 30L);
        assertThat(rows).extracting(ScorecardBatter::getBattingPosition).containsExactly(1, 2, 3);
    }

    @Test
    void onlyACompleteZeroRunOverIsAMaiden() {
        List<Delivery> balls = new ArrayList<>();
        for (int i = 1; i <= 6; i++) balls.add(ball(i, null, null, 0, 0));
        assertThat(calculator.bowling(match, balls.subList(0, 5)).get(0).getMaidens()).isZero();
        assertThat(calculator.bowling(match, balls).get(0).getMaidens()).isEqualTo(1);
        balls.add(ball(7, "wide", null, 0, 1));
        assertThat(calculator.bowling(match, balls).get(0).getMaidens()).isZero();
    }

    @Test
    void includesANonStrikerDismissedBeforeFacingABall() {
        Delivery delivery = ball(1, null, "run out", 0, 0);
        delivery.setPlayerDismissed(player(3));
        List<ScorecardBatter> rows = calculator.batting(match, List.of(delivery));
        assertThat(rows).hasSize(2);
        assertThat(rows.get(1).getPlayer().getId()).isEqualTo(3L);
        assertThat(rows.get(1).getBallsFaced()).isZero();
        assertThat(rows.get(1).getIsOut()).isTrue();
        assertThat(calculator.bowling(match, List.of(delivery)).get(0).getWickets()).isZero();
    }

    @Test
    void blankWicketsAreIgnoredAndCaughtWicketsAreCredited() {
        Delivery blank = ball(1, null, " ", 0, 0);
        Delivery caught = ball(2, null, "caught", 0, 0);
        caught.setPlayerDismissed(player(1));
        assertThat(calculator.bowling(match, List.of(blank, caught)).get(0).getWickets()).isEqualTo(1);
        assertThat(calculator.batting(match, List.of(blank)).get(0).getIsOut()).isFalse();
    }

    @Test
    void formatsCricketDismissalDescriptionsWithFielderAndBowlerNames() {
        Player batter = namedPlayer(10, "Fakhar Zaman");
        Player bowler = namedPlayer(20, "RP Meredith");
        Player fielder = namedPlayer(30, "Azam Khan");

        Delivery caught = ball(1, null, "caught", 0, 0);
        caught.setBatter(batter);
        caught.setBowler(bowler);
        caught.setFielder(fielder);
        caught.setPlayerDismissed(batter);

        Player batter2 = namedPlayer(11, "Babar Azam");
        Delivery cAndB = ball(2, null, "caught", 0, 0);
        cAndB.setBatter(batter2);
        cAndB.setBowler(bowler);
        cAndB.setFielder(bowler);
        cAndB.setPlayerDismissed(batter2);

        Player batter3 = namedPlayer(12, "Saim Ayub");
        Delivery runOut = ball(3, null, "run out", 0, 0);
        runOut.setBatter(batter3);
        runOut.setBowler(bowler);
        runOut.setFielder(fielder);
        runOut.setPlayerDismissed(batter3);

        List<ScorecardBatter> rows = calculator.batting(match, List.of(caught, cAndB, runOut));
        assertThat(rows).extracting(ScorecardBatter::getOutDescription)
                .containsExactly("c Azam Khan b RP Meredith", "c & b RP Meredith", "run out (Azam Khan)");
    }

    @Test
    void comboNoballAndLegbyesOnlyChargesNoballToBowler() {
        Delivery combo = ball(1, "noballs", null, 0, 5);
        combo.setRunsNoball(1);
        combo.setRunsLegbye(4);
        combo.setIsLegalBall(false);

        List<ScorecardBowler> bowling = calculator.bowling(match, List.of(combo));
        assertThat(bowling).hasSize(1);
        assertThat(bowling.get(0).getRunsConceded()).isEqualTo(1);
        assertThat(bowling.get(0).getOversBowled()).isEqualByComparingTo("0.0");
    }

    @Test
    void nonBoundaryFourCountsRunsButNotFours() {
        Delivery allRunFour = ball(1, null, null, 4, 0);
        allRunFour.setIsNonBoundary(true);
        Delivery realFour = ball(2, null, null, 4, 0);
        realFour.setIsNonBoundary(false);

        List<ScorecardBatter> batting = calculator.batting(match, List.of(allRunFour, realFour));
        assertThat(batting).hasSize(1);
        assertThat(batting.get(0).getRuns()).isEqualTo(8);
        assertThat(batting.get(0).getFours()).isEqualTo(1);
    }

    private Player namedPlayer(long id, String fullName) {
        Player p = player(id);
        p.setFullName(fullName);
        return p;
    }

    private Delivery ball(int number, String extra, String wicket, int runs, int extras) {
        Delivery delivery = new Delivery();
        delivery.setMatch(match);
        delivery.setBatter(player(1));
        delivery.setBowler(player(2));
        delivery.setInnings(1);
        delivery.setOverNum(0);
        delivery.setBallNum(number);
        delivery.setRunsBatter(runs);
        delivery.setRunsExtras(extras);
        delivery.setExtraType(extra);
        delivery.setWicketType(wicket);
        return delivery;
    }

    private Player player(long id) {
        Player player = new Player();
        player.setId(id);
        return player;
    }
}
