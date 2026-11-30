package com.coliseo.gym.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;

@Entity
@Table(name = "usuarios")
@Getter
@Setter
@NoArgsConstructor
public class Usuario {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String nombre;

    @Column(nullable = false, unique = true, length = 150)
    private String email;

    @Column(nullable = false)
    private String password; // hash BCrypt

    @Column(length = 20)
    private String telefono;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    private Rol rol = Rol.CLIENTE;

    @Column(length = 100)
    private String entrenador;

    private Integer edad;
    private Double peso;    // kg
    private Double altura;  // cm

    @Column(nullable = false)
    private boolean notificaciones = true;

    /** Membresía mensual: primer día y último día cubierto. Null = aún no ha pagado. */
    @Column(name = "membresia_inicio")
    private LocalDate membresiaInicio;

    @Column(name = "membresia_fin")
    private LocalDate membresiaFin;
}
