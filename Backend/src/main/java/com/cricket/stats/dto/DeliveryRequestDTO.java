package com.cricket.stats.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

@Data
public class DeliveryRequestDTO {
    @NotNull @Min(1)
    private Integer innings;
    @NotNull @Min(0)
    private Integer overNum;
    @NotNull @Min(1)
    private Integer ballNum;
    @NotNull
    private Long batterId;
    private Long nonStrikerId;
    @NotNull
    private Long bowlerId;
    @Min(0)
    private Integer runsBatter;
    @Min(0)
    private Integer runsExtras;
    private String extraType;
    @Min(0)
    private Integer runsWide;
    @Min(0)
    private Integer runsNoball;
    @Min(0)
    private Integer runsBye;
    @Min(0)
    private Integer runsLegbye;
    @Min(0)
    private Integer runsPenalty;
    private Boolean isNonBoundary;
    private Integer reviewByTeamId;
    private String reviewDecision;
    private Boolean reviewUmpiresCall;
    private String wicketType;
    private Long playerDismissedId; // nullable
    private Long fielderId;         // nullable (caught, stumped, run out)
}
