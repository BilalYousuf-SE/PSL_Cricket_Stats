package com.cricket.stats.dto;

import com.cricket.stats.entity.ScorecardBowler;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class BowlingStatsDTO {
    private Long totalWickets;
    private Long totalRunsConceded;
    private Long totalMaidens;
    private Integer bestWickets;
    private Long innings;
    private Long ballsBowled;
    /** Cricket notation, e.g. 15.3 means 15 overs and 3 balls. */
    private String overs;
    /** Best single-innings figures as wickets/runs, e.g. "4/18". */
    private String bestFigures;
    private BigDecimal economy;
    /** Runs per wicket; null when the player has no wickets. */
    private BigDecimal average;
    /** Balls per wicket; null when the player has no wickets. */
    private BigDecimal strikeRate;

    public static BowlingStatsDTO from(List<ScorecardBowler> rows) {
        long wickets = 0, runs = 0, maidens = 0, balls = 0;
        ScorecardBowler best = null;
        for (ScorecardBowler row : rows) {
            wickets += BattingStatsDTO.value(row.getWickets());
            runs += BattingStatsDTO.value(row.getRunsConceded());
            maidens += BattingStatsDTO.value(row.getMaidens());
            balls += ballsFromOvers(row.getOversBowled());
            if (best == null || isBetter(row, best)) best = row;
        }
        return new BowlingStatsDTO(wickets, runs, maidens,
                best == null ? null : BattingStatsDTO.value(best.getWickets()),
                (long) rows.size(), balls, (balls / 6) + "." + (balls % 6),
                best == null ? null : BattingStatsDTO.value(best.getWickets()) + "/"
                        + BattingStatsDTO.value(best.getRunsConceded()),
                BattingStatsDTO.rate(runs, balls, 6), BattingStatsDTO.rate(runs, wickets, 1),
                BattingStatsDTO.rate(balls, wickets, 1));
    }

    /** Converts stored cricket-notation overs (3.4 = 3 overs 4 balls) to balls. */
    public static long ballsFromOvers(BigDecimal overs) {
        if (overs == null) return 0;
        BigDecimal whole = overs.setScale(0, RoundingMode.DOWN);
        return whole.longValueExact() * 6 + overs.subtract(whole).movePointRight(1).setScale(0, RoundingMode.HALF_UP).longValue();
    }

    private static boolean isBetter(ScorecardBowler candidate, ScorecardBowler best) {
        int wickets = BattingStatsDTO.value(candidate.getWickets());
        int bestWickets = BattingStatsDTO.value(best.getWickets());
        return wickets > bestWickets || (wickets == bestWickets
                && BattingStatsDTO.value(candidate.getRunsConceded()) < BattingStatsDTO.value(best.getRunsConceded()));
    }
}
