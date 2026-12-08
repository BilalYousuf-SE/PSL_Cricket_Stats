package com.cricket.stats.entity;

import jakarta.persistence.*;
import lombok.Data;

@Data
@Entity
@Table(name = "deliveries", indexes = {
        @Index(name = "idx_delivery_matchup_batter_bowler", columnList = "batter_id,bowler_id,match_id"),
        @Index(name = "idx_delivery_matchup_bowler_batter", columnList = "bowler_id,batter_id,match_id")
})
public class Delivery {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "delivery_id")
    private Long deliveryId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "match_id")
    private Match match;

    @Column(name = "innings")
    private Integer innings;

    @Column(name = "over_num")
    private Integer overNum;

    @Column(name = "ball_num")
    private Integer ballNum;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "batter_id")
    private Player batter;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "non_striker_id")
    private Player nonStriker;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "bowler_id")
    private Player bowler;

    @Column(name = "runs_batter")
    private Integer runsBatter = 0;

    @Column(name = "runs_extras")
    private Integer runsExtras = 0;

    @Column(name = "extra_type", length = 50)
    private String extraType;

    @Column(name = "runs_wide")
    private Integer runsWide = 0;

    @Column(name = "runs_noball")
    private Integer runsNoball = 0;

    @Column(name = "runs_bye")
    private Integer runsBye = 0;

    @Column(name = "runs_legbye")
    private Integer runsLegbye = 0;

    @Column(name = "runs_penalty")
    private Integer runsPenalty = 0;

    @Column(name = "is_legal_ball")
    private Boolean isLegalBall = true;

    @Column(name = "is_non_boundary")
    private Boolean isNonBoundary = false;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "review_by_team_id")
    private Team reviewByTeam;

    @Column(name = "review_decision", length = 30)
    private String reviewDecision;

    @Column(name = "review_umpires_call")
    private Boolean reviewUmpiresCall;

    @Column(name = "wicket_type", length = 50)
    private String wicketType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "player_dismissed_id")
    private Player playerDismissed;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "fielder_id")
    private Player fielder;
}
