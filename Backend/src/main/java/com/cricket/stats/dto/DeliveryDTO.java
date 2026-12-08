package com.cricket.stats.dto;

import lombok.Data;

@Data
public class DeliveryDTO {
    private Long batterId;
    private Long nonStrikerId;
    private Long bowlerId;
    private Long playerDismissedId;
    private Long fielderId;
    private Long deliveryId;
    private Integer matchId;
    private Integer innings;
    private Integer overNum;
    private Integer ballNum;

    // Player names instead of full objects
    private String batterName;
    private String nonStrikerName;
    private String bowlerName;

    private Integer runsBatter;
    private Integer runsExtras;
    private Integer totalRuns;

    private String extrasType;
    private Integer runsWide;
    private Integer runsNoball;
    private Integer runsBye;
    private Integer runsLegbye;
    private Integer runsPenalty;
    private Boolean isLegalBall;
    private Boolean isNonBoundary;

    private Integer reviewByTeamId;
    private String reviewByTeamName;
    private String reviewDecision;
    private Boolean reviewUmpiresCall;

    private String wicketType;
    private String playerDismissedName;
    private String fielderName;
}
