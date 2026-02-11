package com.example.demo;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest(classes = com.susanavenda.demo.DemoApplication.class)
@ActiveProfiles("test")
class DemoApplicationTests {

    @Test
    void contextLoads() {
        // Verify Spring context loads successfully
    }

    @Test
    void applicationStarts() {
        // Basic smoke test
        assert true;
    }
}
