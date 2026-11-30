package com.coliseo.gym.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "entrenamientos")
@Getter
@Setter
@NoArgsConstructor
public class Entrenamiento {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "usuario_id")
    private Usuario usuario;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "rutina_id")
    private Rutina rutina;

    @Column(nullable = false)
    private LocalDateTime fecha;

    @Column(name = "duracion_min")
    private Integer duracionMin;

    @OneToMany(mappedBy = "entrenamiento", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("id ASC")
    private List<SerieRegistrada> series = new ArrayList<>();

    public void agregarSerie(Ejercicio ejercicio, int numeroSerie, int repeticiones, double peso) {
        SerieRegistrada s = new SerieRegistrada();
        s.setEntrenamiento(this);
        s.setEjercicio(ejercicio);
        s.setNumeroSerie(numeroSerie);
        s.setRepeticiones(repeticiones);
        s.setPeso(peso);
        series.add(s);
    }
}
