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
