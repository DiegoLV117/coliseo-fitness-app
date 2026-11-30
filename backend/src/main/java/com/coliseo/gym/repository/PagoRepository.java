package com.coliseo.gym.repository;

import com.coliseo.gym.model.Pago;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;

public interface PagoRepository extends JpaRepository<Pago, Long> {

    List<Pago> findByUsuarioIdOrderByFechaDescIdDesc(Long usuarioId);

    @Query("select coalesce(sum(p.monto), 0) from Pago p where p.fecha >= :desde and p.fecha <= :hasta")
    Double totalEntre(@Param("desde") LocalDate desde, @Param("hasta") LocalDate hasta);
}
