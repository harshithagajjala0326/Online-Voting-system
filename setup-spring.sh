#!/bin/bash
mkdir -p voting-backend/src/main/resources
mkdir -p voting-backend/src/main/java/com/voting/config
mkdir -p voting-backend/src/main/java/com/voting/model
mkdir -p voting-backend/src/main/java/com/voting/repository
mkdir -p voting-backend/src/main/java/com/voting/controller

cat << 'EOF' > voting-backend/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.3</version>
        <relativePath/>
    </parent>
    <groupId>com.voting</groupId>
    <artifactId>voting-backend</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>voting-backend</name>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>com.mysql</groupId>
            <artifactId>mysql-connector-j</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
    </dependencies>
</project>
EOF

cat << 'EOF' > voting-backend/src/main/resources/application.properties
spring.application.name=voting-backend
spring.datasource.url=jdbc:mysql://localhost:3306/voting_db?createDatabaseIfNotExist=true
spring.datasource.username=root
spring.datasource.password=root
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver

spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.MySQLDialect

server.port=8080
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/VotingApplication.java
package com.voting;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class VotingApplication {
    public static void main(String[] args) {
        SpringApplication.run(VotingApplication.class, args);
    }
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/config/CorsConfig.java
package com.voting.config;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class CorsConfig implements WebMvcConfigurer {
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/**").allowedOrigins("*").allowedMethods("*");
    }
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/model/User.java
package com.voting.model;
import jakarta.persistence.*;
import lombok.Data;

@Data
@Entity
@Table(name = "users")
public class User {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(unique = true, nullable = false)
    private String username;
    @Column(nullable = false)
    private String password;
    private String role = "USER";
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/model/Election.java
package com.voting.model;
import jakarta.persistence.*;
import lombok.Data;
import java.util.List;

@Data
@Entity
@Table(name = "elections")
public class Election {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String title;
    private String description;
    private String startDate;
    private String endDate;
    private String status;
    @OneToMany(mappedBy = "election", cascade = CascadeType.ALL)
    private List<Candidate> candidates;
    @Transient
    private Boolean hasVoted = false;
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/model/Candidate.java
package com.voting.model;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.Data;

@Data
@Entity
@Table(name = "candidates")
public class Candidate {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String name;
    private String description;
    private Integer voteCount = 0;
    @ManyToOne @JoinColumn(name = "election_id") @JsonIgnore
    private Election election;
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/model/Vote.java
package com.voting.model;
import jakarta.persistence.*;
import lombok.Data;

@Data
@Entity
@Table(name = "votes", uniqueConstraints = {@UniqueConstraint(columnNames = {"user_id", "election_id"})})
public class Vote {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(name = "user_id")
    private Long userId;
    @Column(name = "election_id")
    private Long electionId;
    @Column(name = "candidate_id")
    private Long candidateId;
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/repository/UserRepository.java
package com.voting.repository;
import com.voting.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
public interface UserRepository extends JpaRepository<User, Long> {
    User findByUsername(String username);
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/repository/ElectionRepository.java
package com.voting.repository;
import com.voting.model.Election;
import org.springframework.data.jpa.repository.JpaRepository;
public interface ElectionRepository extends JpaRepository<Election, Long> {}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/repository/CandidateRepository.java
package com.voting.repository;
import com.voting.model.Candidate;
import org.springframework.data.jpa.repository.JpaRepository;
public interface CandidateRepository extends JpaRepository<Candidate, Long> {}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/repository/VoteRepository.java
package com.voting.repository;
import com.voting.model.Vote;
import org.springframework.data.jpa.repository.JpaRepository;
public interface VoteRepository extends JpaRepository<Vote, Long> {
    boolean existsByUserIdAndElectionId(Long userId, Long electionId);
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/controller/AuthController.java
package com.voting.controller;
import com.voting.model.User;
import com.voting.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    @Autowired private UserRepository userRepository;

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody User loginReq) {
        User user = userRepository.findByUsername(loginReq.getUsername());
        if (user == null || !user.getPassword().equals(loginReq.getPassword())) {
            return ResponseEntity.badRequest().body("Invalid credentials");
        }
        Map<String, Object> response = new HashMap<>();
        response.put("user", user);
        response.put("token", "dummy-jwt-token");
        return ResponseEntity.ok(response);
    }

    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody User user) {
        if (userRepository.findByUsername(user.getUsername()) != null) {
            return ResponseEntity.badRequest().body("Username already exists");
        }
        user.setRole("USER");
        userRepository.save(user);
        Map<String, Object> response = new HashMap<>();
        response.put("user", user);
        response.put("token", "dummy-jwt-token");
        return ResponseEntity.ok(response);
    }
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/controller/ElectionController.java
package com.voting.controller;
import com.voting.model.Election;
import com.voting.model.Candidate;
import com.voting.repository.ElectionRepository;
import com.voting.repository.VoteRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/elections")
public class ElectionController {
    @Autowired private ElectionRepository electionRepository;
    @Autowired private VoteRepository voteRepository;

    @GetMapping
    public List<Election> getAllElections(@RequestParam(required = false) Long userId) {
        List<Election> elections = electionRepository.findAll();
        if (userId != null) {
            for (Election e : elections) {
                e.setHasVoted(voteRepository.existsByUserIdAndElectionId(userId, e.getId()));
                if ("ACTIVE".equals(e.getStatus()) && !e.getHasVoted()) {
                    for(Candidate c : e.getCandidates()) {
                        c.setVoteCount(null);
                    }
                }
            }
        }
        return elections;
    }

    @GetMapping("/{id}")
    public Election getElectionById(@PathVariable Long id, @RequestParam(required = false) Long userId) {
        Election e = electionRepository.findById(id).orElseThrow();
        if (userId != null) {
            e.setHasVoted(voteRepository.existsByUserIdAndElectionId(userId, id));
        }
        if ("ACTIVE".equals(e.getStatus()) && !e.getHasVoted()) {
             for(Candidate c : e.getCandidates()) {
                 c.setVoteCount(null);
             }
        }
        return e;
    }
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/controller/VoteController.java
package com.voting.controller;
import com.voting.model.Vote;
import com.voting.model.Candidate;
import com.voting.repository.VoteRepository;
import com.voting.repository.CandidateRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/votes")
public class VoteController {
    @Autowired private VoteRepository voteRepository;
    @Autowired private CandidateRepository candidateRepository;

    @PostMapping
    public ResponseEntity<?> castVote(@RequestBody Vote vote) {
        if (voteRepository.existsByUserIdAndElectionId(vote.getUserId(), vote.getElectionId())) {
            return ResponseEntity.badRequest().body("You have already voted in this election");
        }
        voteRepository.save(vote);
        Candidate c = candidateRepository.findById(vote.getCandidateId()).orElseThrow();
        c.setVoteCount(c.getVoteCount() + 1);
        candidateRepository.save(c);
        return ResponseEntity.ok().build();
    }
}
EOF

cat << 'EOF' > voting-backend/src/main/java/com/voting/config/DatabaseSeeder.java
package com.voting.config;
import com.voting.model.Election;
import com.voting.model.Candidate;
import com.voting.repository.ElectionRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import java.util.Arrays;

@Component
public class DatabaseSeeder implements CommandLineRunner {
    @Autowired private ElectionRepository electionRepository;

    @Override
    public void run(String... args) throws Exception {
        if (electionRepository.count() == 0) {
            Election e1 = new Election();
            e1.setTitle("Student Council President 2026");
            e1.setDescription("Vote for the next student council president.");
            e1.setStartDate("2026-07-15T00:00:00.000Z");
            e1.setEndDate("2026-07-20T00:00:00.000Z");
            e1.setStatus("ACTIVE");

            Candidate c1 = new Candidate();
            c1.setName("Alice Smith");
            c1.setDescription("Experience and dedication.");
            c1.setElection(e1);

            Candidate c2 = new Candidate();
            c2.setName("Bob Jones");
            c2.setDescription("A new voice for students.");
            c2.setElection(e1);

            e1.setCandidates(Arrays.asList(c1, c2));
            electionRepository.save(e1);
        }
    }
}
EOF
