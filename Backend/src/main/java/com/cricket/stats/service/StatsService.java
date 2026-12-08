package com.cricket.stats.service;

import com.cricket.stats.dto.PlayerOfMatchDTO;
import com.cricket.stats.dto.RunScorerDTO;
import com.cricket.stats.dto.ScorecardBatterDTO;
import com.cricket.stats.dto.ScorecardBowlerDTO;
import com.cricket.stats.dto.StrikeRateDTO;
import com.cricket.stats.dto.TeamLeaderboardDTO;
import com.cricket.stats.dto.WicketTakerDTO;
import com.cricket.stats.entity.ScorecardBatter;
import com.cricket.stats.entity.ScorecardBowler;
import com.cricket.stats.mapper.ScorecardBatterMapper;
import com.cricket.stats.mapper.ScorecardBowlerMapper;
import com.cricket.stats.repository.PlayerRepository;
import com.cricket.stats.repository.ScorecardBatterRepository;
import com.cricket.stats.repository.ScorecardBowlerRepository;
import com.cricket.stats.repository.TeamRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StatsService {

    private static final Pageable TOP_RECORDS = PageRequest.of(0, 10);

    private static final String INNINGS_NRR_SQL = """
            SELECT m.match_id, m.format, m.team_a_id, m.team_b_id, m.toss_winner_id, m.toss_decision,
                   d.innings,
                   MAX(ms.team_id) AS squad_batting_team_id,
                   SUM(COALESCE(d.runs_batter, 0) + COALESCE(d.runs_extras, 0)) AS runs,
                   SUM(CASE WHEN COALESCE(d.is_legal_ball, TRUE) = FALSE
                              OR COALESCE(d.runs_wide, 0) > 0
                              OR COALESCE(d.runs_noball, 0) > 0
                              OR LOWER(COALESCE(d.extra_type, '')) LIKE '%wide%'
                              OR REPLACE(REPLACE(REPLACE(LOWER(COALESCE(d.extra_type, '')), ' ', ''), '_', ''), '-', '') LIKE '%noball%'
                            THEN 0 ELSE 1 END) AS legal_balls,
                   SUM(CASE WHEN d.wicket_type IS NOT NULL AND TRIM(d.wicket_type) <> ''
                             AND REPLACE(REPLACE(REPLACE(LOWER(TRIM(d.wicket_type)), ' ', ''), '_', ''), '-', '') <> 'retiredhurt'
                            THEN 1 ELSE 0 END) AS wickets
            FROM deliveries d
            JOIN matches m ON m.match_id = d.match_id
            LEFT JOIN season s ON s.season_id = m.season_id
            LEFT JOIN match_squads ms ON ms.match_id = d.match_id AND ms.player_id = d.batter_id
            WHERE d.innings IN (1, 2)
              AND (m.format IS NULL OR m.format <> 'SUPEROVER')
              AND (m.result_type IS NULL OR m.result_type <> 'no_result')
              AND (m.winner_id IS NOT NULL OR m.result_type = 'tie')
            """;

    private final PlayerRepository playerRepository;
    private final TeamRepository teamRepository;
    private final ScorecardBatterRepository batterRepository;
    private final ScorecardBowlerRepository bowlerRepository;
    private final NamedParameterJdbcTemplate jdbc;

    public List<RunScorerDTO> getTopRunScorers() {
        return playerRepository.findTopRunScorers();
    }

    public List<WicketTakerDTO> getTopWicketTakers() {
        return playerRepository.findTopWicketTakers();
    }

    public List<PlayerOfMatchDTO> getPlayerOfMatchLeaders() {
        return playerRepository.findPlayerOfMatchAwards();
    }

    public List<TeamLeaderboardDTO> getTeamWinLeaderboard() {
        List<TeamLeaderboardDTO> rows = new ArrayList<>(teamRepository.findAllTimeLeaderboard());
        enrichNetRunRates(rows, null);
        rows.sort(Comparator.comparing(TeamLeaderboardDTO::getWins, Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(TeamLeaderboardDTO::getPoints, Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(TeamLeaderboardDTO::getNetRunRate, Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(TeamLeaderboardDTO::getTeamName, Comparator.nullsLast(String::compareToIgnoreCase)));
        return rows;
    }

    public List<RunScorerDTO> getSeasonTopRunScorers(Integer year) {
        return batterRepository.findTopRunScorersBySeason(year);
    }

    public List<WicketTakerDTO> getSeasonTopWicketTakers(Integer year) {
        return bowlerRepository.findTopWicketTakersBySeason(year);
    }

    public List<ScorecardBatterDTO> getHighestScores() {
        List<ScorecardBatter> result = batterRepository.findHighestScores(TOP_RECORDS);
        return result.stream()
                .map(ScorecardBatterMapper::toDTO)
                .toList();
    }

    public List<ScorecardBatterDTO> getHighestScores(Integer year) {
        List<ScorecardBatter> result = batterRepository.findHighestScoresBySeason(year, TOP_RECORDS);
        return result.stream()
                .map(ScorecardBatterMapper::toDTO)
                .toList();
    }

    public List<ScorecardBowlerDTO> getBestBowlingFigures() {
        List<ScorecardBowler> result = bowlerRepository.findBestBowlingFigures(TOP_RECORDS);
        return result.stream()
                .map(ScorecardBowlerMapper::toDTO)
                .toList();
    }

    public List<ScorecardBowlerDTO> getBestBowlingFigures(Integer year) {
        List<ScorecardBowler> result = bowlerRepository.findBestBowlingFiguresBySeason(year, TOP_RECORDS);
        return result.stream()
                .map(ScorecardBowlerMapper::toDTO)
                .toList();
    }

    public List<TeamLeaderboardDTO> getSeasonTeamLeaderboard(Integer year) {
        List<TeamLeaderboardDTO> rows = new ArrayList<>(teamRepository.findTeamLeaderboardBySeason(year));
        enrichNetRunRates(rows, year);
        rows.sort(Comparator.comparing(TeamLeaderboardDTO::getPoints, Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(TeamLeaderboardDTO::getNetRunRate, Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(TeamLeaderboardDTO::getWins, Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(TeamLeaderboardDTO::getTeamName, Comparator.nullsLast(String::compareToIgnoreCase)));
        return rows;
    }

    // Returns season-aggregated strike rates (one row per player, summed across every
    // innings they played that season) rather than a single best innings.
    public List<StrikeRateDTO> getTopStrikeRates(Integer year) {
        return batterRepository.findTopStrikeRatesBySeason(year, TOP_RECORDS);
    }

    private void enrichNetRunRates(List<TeamLeaderboardDTO> rows, Integer year) {
        if (rows.isEmpty()) return;
        var params = new MapSqlParameterSource();
        String sql = INNINGS_NRR_SQL
                + (year != null ? "  AND s.season_year = :year\n  AND (m.stage IS NULL OR LOWER(m.stage) = 'league')\n" : "")
                + "GROUP BY m.match_id, m.format, m.team_a_id, m.team_b_id, m.toss_winner_id, m.toss_decision, d.innings";
        if (year != null) params.addValue("year", year);

        Map<Integer, NrrTotals> totals = new HashMap<>();
        jdbc.query(sql, params, rs -> {
            Integer teamA = rs.getObject("team_a_id", Integer.class);
            Integer teamB = rs.getObject("team_b_id", Integer.class);
            if (teamA == null || teamB == null) return;
            int innings = rs.getInt("innings");
            Integer squadTeam = rs.getObject("squad_batting_team_id", Integer.class);
            Integer battingTeam = (squadTeam != null && (squadTeam.equals(teamA) || squadTeam.equals(teamB)))
                    ? squadTeam
                    : resolveBattingTeamFromToss(teamA, teamB,
                            rs.getObject("toss_winner_id", Integer.class),
                            rs.getString("toss_decision"), innings);
            Integer bowlingTeam = battingTeam.equals(teamA) ? teamB : teamA;

            long runs = rs.getLong("runs");
            long legalBalls = rs.getLong("legal_balls");
            long wickets = rs.getLong("wickets");
            long quota = quotaBalls(rs.getString("format"));
            long effectiveBalls = (wickets >= 10 && quota > 0) ? Math.max(legalBalls, quota) : legalBalls;
            if (effectiveBalls <= 0) return;

            totals.computeIfAbsent(battingTeam, k -> new NrrTotals()).addBatting(runs, effectiveBalls);
            totals.computeIfAbsent(bowlingTeam, k -> new NrrTotals()).addBowling(runs, effectiveBalls);
        });

        for (TeamLeaderboardDTO row : rows) {
            NrrTotals t = totals.get(row.getTeamId());
            if (t != null && t.ballsFaced > 0 && t.ballsBowled > 0) {
                double nrr = (t.runsFor * 6.0 / t.ballsFaced) - (t.runsAgainst * 6.0 / t.ballsBowled);
                row.setNetRunRate(BigDecimal.valueOf(nrr).setScale(3, RoundingMode.HALF_UP).doubleValue());
            } else {
                row.setNetRunRate(0.0);
            }
        }
    }

    static Integer resolveBattingTeamFromToss(Integer teamA, Integer teamB,
                                              Integer tossWinner, String tossDecision, int innings) {
        Integer firstBat;
        if (tossWinner == null || (!tossWinner.equals(teamA) && !tossWinner.equals(teamB))) {
            firstBat = teamA;
        } else if (tossDecision != null && tossDecision.trim().equalsIgnoreCase("bat")) {
            firstBat = tossWinner;
        } else {
            firstBat = tossWinner.equals(teamA) ? teamB : teamA;
        }
        return innings == 1 ? firstBat : (firstBat.equals(teamA) ? teamB : teamA);
    }

    private static long quotaBalls(String format) {
        if (format == null) return 0;
        return switch (format.trim().toUpperCase()) {
            case "T20" -> 120L;
            case "ODI" -> 300L;
            default -> 0L;
        };
    }

    private static final class NrrTotals {
        long runsFor, ballsFaced, runsAgainst, ballsBowled;
        void addBatting(long runs, long balls) { runsFor += runs; ballsFaced += balls; }
        void addBowling(long runs, long balls) { runsAgainst += runs; ballsBowled += balls; }
    }
}
