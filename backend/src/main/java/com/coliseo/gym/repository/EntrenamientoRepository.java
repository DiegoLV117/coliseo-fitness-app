package com.coliseo.gym.repository;

import com.coliseo.gym.model.Entrenamiento;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDateTime;
import java.util.List;

public interface EntrenamientoRepository extends JpaRepository<Entrenamiento, Long> {
    List<Entrenamiento> findByUsuarioIdOrderByFechaDesc(Long usuarioId);
    List<Entrenamiento> findByUsuarioIdAndFechaGreaterThanEqualOrderByFechaAsc(Long usuarioId, LocalDateTime desde);
    List<Entrenamiento> findByRutinaId(Long rutinaId);
}
