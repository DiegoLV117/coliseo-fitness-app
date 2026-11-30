package com.coliseo.gym.repository;

import com.coliseo.gym.model.MedidaCorporal;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface MedidaCorporalRepository extends JpaRepository<MedidaCorporal, Long> {
    List<MedidaCorporal> findByUsuarioIdAndFechaGreaterThanEqualOrderByFechaAsc(Long usuarioId, LocalDate desde);
    Optional<MedidaCorporal> findByUsuarioIdAndFecha(Long usuarioId, LocalDate fecha);
}
