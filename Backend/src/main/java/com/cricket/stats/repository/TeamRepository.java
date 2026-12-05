package com.cricket.stats.repository;

import com.cricket.stats.dto.TeamLeaderboardDTO;
import com.cricket.stats.entity.Team;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface TeamRepository extends JpaRepository<Team, Integer> {

    String NON_SUPEROVER = "(m.format IS NULL OR m.format <> com.cricket.stats.entity.MatchFormat.SUPEROVER)";
    String LEAGUE_STAGE = "(m.stage IS NULL OR LOWER(m.stage) = 'league')";

    // True when a regulation tied match `m` has NO deciding SUPEROVER row on the same date between the same teams.
    String UNDECIDED_TIE_OR_NR =
            "(" + NON_SUPEROVER + " AND m.winner IS NULL AND (" +
            "  m.resultType = com.cricket.stats.entity.ResultType.no_result OR (" +
            "    m.resultType = com.cricket.stats.entity.ResultType.tie AND NOT EXISTS (" +
            "      SELECT 1 FROM Match so WHERE so.format = com.cricket.stats.entity.MatchFormat.SUPEROVER " +
            "      AND so.matchDate = m.matchDate AND so.winner IS NOT NULL " +
            "      AND ((so.teamA.teamId = m.teamA.teamId AND so.teamB.teamId = m.teamB.teamId) " +
            "        OR (so.teamA.teamId = m.teamB.teamId AND so.teamB.teamId = m.teamA.teamId))" +
            "    )" +
            "  )" +
            "))";

    // Counts regulation wins + SUPEROVER tie-breaker wins (where the regulation match had winner IS NULL).
    String VALID_DECIDED_MATCH =
            "(" + NON_SUPEROVER + " OR EXISTS (" +
            "  SELECT 1 FROM Match reg WHERE reg.format <> com.cricket.stats.entity.MatchFormat.SUPEROVER " +
            "  AND reg.matchDate = m.matchDate AND reg.winner IS NULL " +
            "  AND ((reg.teamA.teamId = m.teamA.teamId AND reg.teamB.teamId = m.teamB.teamId) " +
            "    OR (reg.teamA.teamId = m.teamB.teamId AND reg.teamB.teamId = m.teamA.teamId))" +
            "))";

    // --- Derived Queries ---

    Optional<Team> findByTeamName(String teamName);

    List<Team> findByTeamNameContainingIgnoreCase(String name);

    List<Team> findAllByOrderByTeamNameAsc();

    // --- JPQL Queries ---

    // Total regulation matches played by a team (SUPEROVER tie-breakers are part of the regulation fixture)
    @Query("SELECT COUNT(m) FROM Match m " +
            "WHERE " + NON_SUPEROVER + " " +
            "AND (m.winner IS NOT NULL OR m.resultType IN (com.cricket.stats.entity.ResultType.tie, com.cricket.stats.entity.ResultType.no_result)) " +
            "AND (m.teamA.teamId = :teamId OR m.teamB.teamId = :teamId)")
    Long countMatchesPlayedByTeam(@Param("teamId") Integer teamId);

    // Total matches won by a team (including tied matches won via SUPEROVER)
    @Query("SELECT COUNT(m) FROM Match m " +
            "WHERE " + VALID_DECIDED_MATCH + " AND m.winner.teamId = :teamId")
    Long countMatchesWonByTeam(@Param("teamId") Integer teamId);

    @Query("SELECT DISTINCT t FROM Team t " +
            "JOIN Match m ON (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId) " +
            "WHERE m.season.year = :year " +
            "ORDER BY t.teamName ASC")
    List<Team> findTeamsBySeasonYear(@Param("year") Integer year);

    // All-time leaderboard across all completed matches (including Super Over wins).
    @Query("SELECT new com.cricket.stats.dto.TeamLeaderboardDTO(" +
        "t.teamId, t.teamName, " +
        "(SELECT COUNT(m) FROM Match m WHERE " + VALID_DECIDED_MATCH + " AND m.winner.teamId = t.teamId), " +
        "(SELECT COUNT(m) FROM Match m WHERE " + VALID_DECIDED_MATCH + " AND m.winner IS NOT NULL " +
        "   AND m.winner.teamId <> t.teamId AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)), " +
        "(SELECT COUNT(m) FROM Match m WHERE " + UNDECIDED_TIE_OR_NR + " " +
        "   AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)), " +
        "(SELECT COUNT(m) FROM Match m WHERE " + NON_SUPEROVER + " " +
        "   AND (m.winner IS NOT NULL OR m.resultType IN (com.cricket.stats.entity.ResultType.tie, com.cricket.stats.entity.ResultType.no_result)) " +
        "   AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)), " +
        "(SELECT COUNT(m) FROM Match m WHERE " + VALID_DECIDED_MATCH + " AND m.winner.teamId = t.teamId) * 2L + " +
        "(SELECT COUNT(m) FROM Match m WHERE " + UNDECIDED_TIE_OR_NR + " " +
        "   AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)), " +
        "0.0) " +
        "FROM Team t " +
        "WHERE EXISTS (SELECT 1 FROM Match m WHERE " + NON_SUPEROVER + " AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)) " +
        "ORDER BY t.teamName ASC")
    List<TeamLeaderboardDTO> findAllTimeLeaderboard();

    // Season points table: League-stage matches only (excludes Qualifier/Eliminator/Final playoffs),
    // crediting Super Over winners with the 2 points and keeping Played at the regulation fixture count.
    @Query("SELECT new com.cricket.stats.dto.TeamLeaderboardDTO(" +
        "t.teamId, t.teamName, " +
        "(SELECT COUNT(m) FROM Match m WHERE m.season.year = :year AND " + LEAGUE_STAGE + " AND " + VALID_DECIDED_MATCH + " AND m.winner.teamId = t.teamId), " +
        "(SELECT COUNT(m) FROM Match m WHERE m.season.year = :year AND " + LEAGUE_STAGE + " AND " + VALID_DECIDED_MATCH + " AND m.winner IS NOT NULL " +
        "   AND m.winner.teamId <> t.teamId AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)), " +
        "(SELECT COUNT(m) FROM Match m WHERE m.season.year = :year AND " + LEAGUE_STAGE + " AND " + UNDECIDED_TIE_OR_NR + " " +
        "   AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)), " +
        "(SELECT COUNT(m) FROM Match m WHERE m.season.year = :year AND " + LEAGUE_STAGE + " AND " + NON_SUPEROVER + " " +
        "   AND (m.winner IS NOT NULL OR m.resultType IN (com.cricket.stats.entity.ResultType.tie, com.cricket.stats.entity.ResultType.no_result)) " +
        "   AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)), " +
        "(SELECT COUNT(m) FROM Match m WHERE m.season.year = :year AND " + LEAGUE_STAGE + " AND " + VALID_DECIDED_MATCH + " AND m.winner.teamId = t.teamId) * 2L + " +
        "(SELECT COUNT(m) FROM Match m WHERE m.season.year = :year AND " + LEAGUE_STAGE + " AND " + UNDECIDED_TIE_OR_NR + " " +
        "   AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)), " +
        "0.0) " +
        "FROM Team t " +
        "WHERE EXISTS (SELECT 1 FROM Match m WHERE m.season.year = :year AND " + NON_SUPEROVER + " " +
        "   AND (m.teamA.teamId = t.teamId OR m.teamB.teamId = t.teamId)) " +
        "ORDER BY t.teamName ASC")
    List<TeamLeaderboardDTO> findTeamLeaderboardBySeason(@Param("year") Integer year);
}
