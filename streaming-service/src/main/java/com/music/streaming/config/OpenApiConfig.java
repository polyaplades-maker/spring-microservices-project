package com.music.streaming.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.servers.Server;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.List;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI openAPI() {
        return new OpenAPI()
                .info(new Info()
                        .title("Streaming Service API")
                        .version("1.0")
                        .description("Прослушивания и история"))
<<<<<<< HEAD
                .servers(List.of(new Server().url("/").description("gateway")));
=======
                .servers(List.of(
                        new Server().url("http://localhost:8090").description("gateway"),
                        new Server().url("http://localhost:8094").description("напрямую")));
>>>>>>> 2a4c8cd55fcb2e3bd5640c810fc6604e39a46c2b
    }
}
