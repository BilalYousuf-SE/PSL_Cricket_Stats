package com.cricket.stats.repository;

import com.cricket.stats.entity.Match;
import com.cricket.stats.entity.ResultType;
import com.cricket.stats.entity.Season;
import com.cricket.stats.entity.Team;
import java.time.LocalDate;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface SeasonRepository extends JpaRepository<Season, Integer> {

    // Find all seasons ordered by year descending
    List<Season> findAllByOrderByYearDesc();

    // Find season by year e.g. 2023
    Optional<Season> findByYear(Integer year);

    // Check if a season exists
    boolean existsByYear(Integer year);

    @Query("SELECT m FROM Match m " +
            "LEFT JOIN FETCH m.winner " +
            "WHERE m.season.year = :year " +
            "ORDER BY m.matchDate DESC, " +
            "CASE WHEN m.format = com.cricket.stats.entity.MatchFormat.SUPEROVER THEN 0 ELSE 1 END ASC, " +
            "m.matchId DESC")
    List<Match> findSeasonMatchesLatestFirst(@Param("year") Integer year);

    /**
     * Resolves the season champion using the 'Final' stage label when present; if matches in
     * the season are stage-labelled without a 'Final' yet, treats the season as in-progress
     * (empty / TBD). Falls back to the final match date only when no stages are labelled.
     */
    default Optional<Team> findSeasonWinner(Integer year) {
        List<Match> matches = findSeasonMatchesLatestFirst(year);
        if (matches.isEmpty()) return Optional.empty();

        List<Match> finals = matches.stream()
                .filter(m -> m.getStage() != null && m.getStage().trim().equalsIgnoreCase("final"))
                .toList();
        if (!finals.isEmpty()) {
            LocalDate finalDate = finals.get(0).getMatchDate();
            List<Match> finalDayMatches = matches.stream()
                    .filter(m -> Objects.equals(m.getMatchDate(), finalDate)
                            && ((m.getStage() != null && m.getStage().trim().equalsIgnoreCase("final"))
                                || m.getFormat() == com.cricket.stats.entity.MatchFormat.SUPEROVER))
                    .toList();
            return resolveDayWinner(finalDayMatches, finalDate);
        }

        boolean anyStageLabelled = matches.stream()
                .anyMatch(m -> m.getStage() != null && !m.getStage().isBlank());
        if (anyStageLabelled) return Optional.empty();

        return resolveDayWinner(matches, matches.get(0).getMatchDate());
    }

    private static Optional<Team> resolveDayWinner(List<Match> matches, LocalDate targetDate) {
        for (Match match : matches) {
            if (!Objects.equals(match.getMatchDate(), targetDate)) break;
            if (match.getWinner() != null) return Optional.of(match.getWinner());
            if (match.getResultType() != ResultType.tie) return Optional.empty();
        }
        return Optional.empty();
    }
}
