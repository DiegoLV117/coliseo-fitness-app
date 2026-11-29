package com.coliseo.gym;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
@ActiveProfiles("h2")
class GymApplicationTests {

    @Test
    void contextLoads() {
        // Verifica que la aplicación arranca (con H2) y que los datos iniciales se cargan sin errores.
    }
}
