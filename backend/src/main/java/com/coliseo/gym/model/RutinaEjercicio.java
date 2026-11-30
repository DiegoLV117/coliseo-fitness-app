package com.coliseo.gym.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "rutina_ejercicios")
@Getter
@Setter
@NoArgsConstructor
public class RutinaEjercicio {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "rutina_id")
    private Rutina rutina;

    @ManyToOne(fetch = FetchType.EAGER, optional = false)
    @JoinColumn(name = "ejercicio_id")
    private Ejercicio ejercicio;

    /** Día de la semana: 1 = lunes ... 7 = domingo */
    @Column(nullable = false)
    private Integer dia;

    private Integer series = 4;
    private Integer repeticiones = 10;
}
