package com.cricket.stats.service;

import com.cricket.stats.dto.BattingStatsDTO;
import com.cricket.stats.dto.BowlingStatsDTO;
import com.cricket.stats.dto.PlayerMatchDTO;
import com.cricket.stats.entity.*;
import com.cricket.stats.mapper.PlayerMatchMapper;
import com.cricket.stats.repository.SeasonRepository;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import static org.assertj.core.api.Assertions.*;
import static org.mockito.Mockito.when;

class CareerAndStandingsStatsTest {

    @Test
    void battingAverageDividesByDismissalsAndHandlesUnbeatenBatters() {
        ScorecardBatter inn1 = batterRow(55, 35, 6, 2, true);
        ScorecardBatter inn2 = batterRow(45, 25, 4, 2, false); // not out
        ScorecardBatter inn3 = batterRow(20, 20, 1, 0, true);

        BattingStatsDTO dto = BattingStatsDTO.from(List.of(inn1, inn2, inn3));
        assertThat(dto.getTotalRuns()).isEqualTo(120L);
        assertThat(dto.getTotalBallsFaced()).isEqualTo(80L);
        assertThat(dto.getInnings()).isEqualTo(3L);
        assertThat(dto.getDismissals()).isEqualTo(2L);
        assertThat(dto.getNotOuts()).isEqualTo(1L);
        assertThat(dto.getHighestScore()).isEqualTo(55);
        assertThat(dto.getAverage()).isEqualByComparingTo("60.00"); // 120 / 2 outs, NOT 120 / 3 innings
        assertThat(dto.getStrikeRate()).isEqualByComparingTo("150.00");

        BattingStatsDTO unbeaten = BattingStatsDTO.from(List.of(batterRow(42, 21, 5, 1, false)));
        assertThat(unbeaten.getDismissals()).isZero();
        assertThat(unbeaten.getNotOuts()).isEqualTo(1L);
        assertThat(unbeaten.getAverage()).isNull();
    }

    @Test
    void careerBowlingConvertsCricketOversToBaseSixBallsAndComputesRates() {
        // 3.4 overs (22 balls) + 2.5 overs (17 balls) = 39 balls = 6.3 overs
        ScorecardBowler spell1 = bowlerRow("3.4", 1, 24, 3);
        ScorecardBowler spell2 = bowlerRow("2.5", 0, 18, 3);

        BowlingStatsDTO dto = BowlingStatsDTO.from(List.of(spell1, spell2));
        assertThat(dto.getBallsBowled()).isEqualTo(39L);
        assertThat(dto.getOvers()).isEqualTo("6.3");
        assertThat(dto.getTotalWickets()).isEqualTo(6L);
        assertThat(dto.getTotalRunsConceded()).isEqualTo(42L);
        assertThat(dto.getTotalMaidens()).isEqualTo(1L);
        assertThat(dto.getBestFigures()).isEqualTo("3/18");
        assertThat(dto.getEconomy()).isEqualByComparingTo("6.46"); // 42 * 6 / 39
        assertThat(dto.getAverage()).isEqualByComparingTo("7.00"); // 42 / 6
        assertThat(dto.getStrikeRate()).isEqualByComparingTo("6.50"); // 39 / 6
    }

    @Test
    void seasonWinnerHandlesDoubleHeadersTiedSuperOversAndNoResults() {
        SeasonRepository repo = Mockito.mock(SeasonRepository.class, Mockito.CALLS_REAL_METHODS);
        Team lahore = team(1, "Lahore Qalandars");
        Team multan = team(2, "Multan Sultans");

        // Tied final + super-over decider on the same date
        Match superOver = match(35, "2025-03-18", MatchFormat.SUPEROVER, ResultType.runs, lahore);
        Match tiedFinal = match(34, "2025-03-18", MatchFormat.T20, ResultType.tie, null);
        when(repo.findSeasonMatchesLatestFirst(2025)).thenReturn(List.of(superOver, tiedFinal));
        assertThat(repo.findSeasonWinner(2025)).contains(lahore);

        // Washed-out final does not crown the qualifier winner from an earlier match
        Match washedFinal = match(34, "2025-03-18", MatchFormat.T20, ResultType.no_result, null);
        Match qualifier = match(33, "2025-03-16", MatchFormat.T20, ResultType.wickets, multan);
        when(repo.findSeasonMatchesLatestFirst(2026)).thenReturn(List.of(washedFinal, qualifier));
        assertThat(repo.findSeasonWinner(2026)).isEmpty();

        // Stage-labelled Final determines the champion; an in-progress season with only League/Qualifier returns empty
        Match finalMatch = match(34, "2025-05-25", MatchFormat.T20, ResultType.wickets, lahore);
        finalMatch.setStage("Final");
        Match qualifierMatch = match(31, "2025-05-21", MatchFormat.T20, ResultType.runs, multan);
        qualifierMatch.setStage("Qualifier");
        when(repo.findSeasonMatchesLatestFirst(2027)).thenReturn(List.of(finalMatch, qualifierMatch));
        assertThat(repo.findSeasonWinner(2027)).contains(lahore);

        when(repo.findSeasonMatchesLatestFirst(2028)).thenReturn(List.of(qualifierMatch));
        assertThat(repo.findSeasonWinner(2028)).isEmpty();
    }

    @Test
    void playerMatchMapperLeavesWinnerNullWhenMatchHasNoWinner() {
        Team a = team(1, "Islamabad United");
        Team b = team(2, "Peshawar Zalmi");
        Match m = match(10, "2025-02-20", MatchFormat.T20, ResultType.no_result, null);
        m.setTeamA(a);
        m.setTeamB(b);
        MatchSquad sq = new MatchSquad();
        sq.setMatch(m);
        sq.setTeam(a);

        PlayerMatchDTO dto = PlayerMatchMapper.toDTO(sq);
        assertThat(dto.getWinnerName()).isNull();
        assertThat(dto.getResultType()).isEqualTo("no_result");
    }

    private static ScorecardBatter batterRow(int runs, int balls, int fours, int sixes, boolean out) {
        ScorecardBatter row = new ScorecardBatter();
        row.setRuns(runs);
        row.setBallsFaced(balls);
        row.setFours(fours);
        row.setSixes(sixes);
        row.setIsOut(out);
        return row;
    }

    private static ScorecardBowler bowlerRow(String overs, int maidens, int runs, int wickets) {
        ScorecardBowler row = new ScorecardBowler();
        row.setOversBowled(new BigDecimal(overs));
        row.setMaidens(maidens);
        row.setRunsConceded(runs);
        row.setWickets(wickets);
        return row;
    }

    private static Team team(int id, String name) {
        Team t = new Team();
        t.setTeamId(id);
        t.setTeamName(name);
        return t;
    }

    private static Match match(int id, String date, MatchFormat format, ResultType resultType, Team winner) {
        Match m = new Match();
        m.setMatchId(id);
        m.setMatchDate(LocalDate.parse(date));
        m.setFormat(format);
        m.setResultType(resultType);
        m.setWinner(winner);
        return m;
    }
}
