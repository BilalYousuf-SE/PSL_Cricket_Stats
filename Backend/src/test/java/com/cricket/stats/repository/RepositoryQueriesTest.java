package com.cricket.stats.repository;

import com.cricket.stats.entity.Delivery;
import com.cricket.stats.entity.Match;
import com.cricket.stats.entity.MatchSquad;
import com.cricket.stats.entity.Partnership;
import com.cricket.stats.entity.Player;
import com.cricket.stats.entity.ScorecardBatter;
import com.cricket.stats.entity.ScorecardBowler;
import com.cricket.stats.entity.Season;
import com.cricket.stats.entity.Team;
import org.hibernate.SessionFactory;
import org.hibernate.boot.MetadataSources;
import org.hibernate.boot.registry.StandardServiceRegistryBuilder;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

class RepositoryQueriesTest {
    @ParameterizedTest
    @ValueSource(strings = {"org.hibernate.dialect.MySQLDialect", "org.hibernate.dialect.PostgreSQLDialect"})
    void allRepositoryJpqlQueriesResolveAgainstTheEntityMappings(String dialect) {
        // Validate JPQL with Hibernate itself; no connection or database is needed.
        var registry = new StandardServiceRegistryBuilder()
                .applySetting("hibernate.dialect", dialect)
                .applySetting("hibernate.temp.use_jdbc_metadata_defaults", "false")
                .applySetting("hibernate.hbm2ddl.auto", "none")
                .build();
        try (SessionFactory factory = new MetadataSources(registry)
                .addAnnotatedClass(Delivery.class)
                .addAnnotatedClass(Match.class)
                .addAnnotatedClass(MatchSquad.class)
                .addAnnotatedClass(Partnership.class)
                .addAnnotatedClass(Player.class)
                .addAnnotatedClass(ScorecardBatter.class)
                .addAnnotatedClass(ScorecardBowler.class)
                .addAnnotatedClass(Season.class)
                .addAnnotatedClass(Team.class)
                .buildMetadata().buildSessionFactory();
             var session = factory.openSession()) {
            for (Class<?> repository : new Class<?>[]{
                    MatchSquadRepository.class,
                    PartnershipRepository.class,
                    ScorecardBatterRepository.class,
                    ScorecardBowlerRepository.class,
                    TeamRepository.class,
                    SeasonRepository.class,
                    DeliveryRepository.class,
                    MatchRepository.class,
                    PlayerRepository.class
            }) {
                for (var method : repository.getDeclaredMethods()) {
                    Query query = method.getAnnotation(Query.class);
                    if (query == null) continue;
                    if (method.isAnnotationPresent(Modifying.class)) {
                        session.createMutationQuery(query.value());
                    } else {
                        session.createQuery(query.value(), Object.class);
                    }
                }
            }
        } finally {
            StandardServiceRegistryBuilder.destroy(registry);
        }
    }
}
