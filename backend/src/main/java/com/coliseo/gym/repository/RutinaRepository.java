package com.coliseo.gym.repository;

import com.coliseo.gym.model.Rutina;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface RutinaRepository extends JpaRepository<Rutina, Long> {
    Optional<Rutina> findFirstByUsuarioIdOrderByIdAsc(Long usuarioId);
}
