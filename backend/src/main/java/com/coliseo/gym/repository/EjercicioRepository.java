package com.coliseo.gym.repository;

import com.coliseo.gym.model.Ejercicio;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface EjercicioRepository extends JpaRepository<Ejercicio, Long> {
    List<Ejercicio> findAllByOrderByNombreAsc();
    Optional<Ejercicio> findByNombre(String nombre);
}
