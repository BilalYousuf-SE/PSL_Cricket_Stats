package com.cricket.stats.dto;

import java.time.LocalDate;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class PlayerMatchDTO {
    private Integer matchId;
    private LocalDate matchDate;
    private String venue;
    private String format;
    private String stage;
    private String teamAName;
    private String teamBName;
    private String winnerName;
    private String resultType;
    private String playerTeam;
    private Integer seasonYear;
}
