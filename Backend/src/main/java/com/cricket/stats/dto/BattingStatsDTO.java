package com.cricket.stats.dto;

import com.cricket.stats.entity.ScorecardBatter;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class BattingStatsDTO {
    private Long totalRuns;
    private Long totalBallsFaced;
    private Long totalFours;
    private Long totalSixes;
    private Integer highestScore;
    private Long innings;
    private Long dismissals;
    private Long notOuts;
    /** Runs per dismissal; null when the player has never been dismissed. */
    private BigDecimal average;
    private BigDecimal strikeRate;

    public static BattingStatsDTO from(List<ScorecardBatter> rows) {
        long runs = 0, balls = 0, fours = 0, sixes = 0, outs = 0;
        Integer highest = null;
        for (ScorecardBatter row : rows) {
            int r = value(row.getRuns());
            runs += r;
            balls += value(row.getBallsFaced());
            fours += value(row.getFours());
            sixes += value(row.getSixes());
            if (Boolean.TRUE.equals(row.getIsOut())) outs++;
            if (highest == null || r > highest) highest = r;
        }
        long innings = rows.size();
        return new BattingStatsDTO(runs, balls, fours, sixes, highest, innings, outs, innings - outs,
                rate(runs, outs, 1), rate(runs, balls, 100));
    }

    static int value(Integer value) {
        return value == null ? 0 : value;
    }

    static BigDecimal rate(long numerator, long denominator, int multiplier) {
        return denominator == 0 ? null : BigDecimal.valueOf(numerator)
                .multiply(BigDecimal.valueOf(multiplier))
                .divide(BigDecimal.valueOf(denominator), 2, RoundingMode.HALF_UP);
    }
}
