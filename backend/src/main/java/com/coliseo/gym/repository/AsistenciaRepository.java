package com.coliseo.gym.repository;

import com.coliseo.gym.model.Asistencia;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;

public interface AsistenciaRepository extends JpaRepository<Asistencia, Long> {
    boolean existsByUsuarioIdAndFecha(Long usuarioId, LocalDate fecha);
    List<Asistencia> findByUsuarioIdAndFechaGreaterThanEqualOrderByFechaDesc(Long usuarioId, LocalDate desde);
    List<Asistencia> findByUsuarioIdOrderByFechaDescHoraDesc(Long usuarioId);
}
