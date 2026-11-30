package com.coliseo.gym.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

/** Rutina semanal asignada a un cliente por el administrador/entrenador. */
@Entity
@Table(name = "rutinas")
@Getter
@Setter
@NoArgsConstructor
public class Rutina {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "usuario_id")
    private Usuario usuario;

    @Column(nullable = false, length = 80)
    private String nombre;

    @OneToMany(mappedBy = "rutina", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("dia ASC, id ASC")
    private List<RutinaEjercicio> items = new ArrayList<>();

    public void agregar(Ejercicio ejercicio, int dia, Integer series, Integer repeticiones) {
        RutinaEjercicio re = new RutinaEjercicio();
        re.setRutina(this);
        re.setEjercicio(ejercicio);
        re.setDia(dia);
        re.setSeries(series != null ? series : ejercicio.getSeriesSugeridas());
        re.setRepeticiones(repeticiones != null ? repeticiones : ejercicio.getRepeticionesSugeridas());
        items.add(re);
    }
}
