package com.coliseo.gym.repository;

import com.coliseo.gym.model.SerieRegistrada;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface SerieRegistradaRepository extends JpaRepository<SerieRegistrada, Long> {

    @Query("select max(s.peso) from SerieRegistrada s " +
           "where s.entrenamiento.usuario.id = :usuarioId and s.ejercicio.nombre = :nombre")
    Double pesoMaximo(@Param("usuarioId") Long usuarioId, @Param("nombre") String nombre);
}
