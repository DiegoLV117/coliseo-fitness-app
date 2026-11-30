package com.coliseo.gym.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "ejercicios")
@Getter
@Setter
@NoArgsConstructor
public class Ejercicio {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 100)
    private String nombre;

    @Column(name = "grupo_muscular", nullable = false, length = 50)
    private String grupoMuscular;

    @Column(length = 1000)
    private String descripcion;

    @Column(length = 200)
    private String musculos;

    @Column(length = 80)
    private String equipamiento;

    @Column(name = "series_sugeridas")
    private Integer seriesSugeridas = 4;

    @Column(name = "repeticiones_sugeridas")
    private Integer repeticionesSugeridas = 10;

    @Column(name = "imagen_url", length = 300)
    private String imagenUrl;
}
